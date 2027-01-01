#!/usr/bin/env bash
# Run by action.yml after rig.sh. Installs R and the packages of the project in $DIR, and puts R on PATH.
# shellcheck disable=SC2016 # the dollar signs belong to R
set -euo pipefail

# shellcheck source=actions/setup-r/on_path.sh
. "$(dirname "$0")/on_path.sh"
# An older version with a binary instead of the newest one, if that would have to be compiled.
export RIG_PREFER_BINARY=${RIG_PREFER_BINARY:-true}
builds=$(rig system dirs --json | jq -r .cache_dir | tr -d '\r')/built
[ "$RUNNER_OS" != Windows ] || builds=$(cygpath -u "$builds")
compiled() { if [ -d "$builds" ]; then find "$builds" -mindepth 3 -maxdepth 3 -type d | wc -l; else echo 0; fi; } # one folder for each
before=$(compiled)

cd "$DIR"
locked=''
if [ -f rproj.lock ] || [ -f renv.lock ]; then
  if [ -z "$R_VERSION" ]; then
    locked=yes
  elif [ ! -f DESCRIPTION ]; then
    echo "::error::r-version takes the packages from DESCRIPTION, and $DIR has none. Leave r-version empty to use the lock file." && exit 1
  fi
elif [ ! -f DESCRIPTION ]; then
  if [ -f rproj.toml ]; then
    echo "::error::$DIR has rproj.toml and no rproj.lock. Run 'rig proj lock' there and commit rproj.lock." && exit 1
  fi
  echo "::notice::No rproj.lock, renv.lock or DESCRIPTION in $DIR: only R (and packages) is installed."
fi
if [ -n "$locked" ]; then
  if [ ! -f rproj.lock ]; then
    project=$(mktemp -d "$RUNNER_TEMP/r-project.XXXXXX") # one for each call
    cp renv.lock "$project/"
    cd "$project"
    rig -q proj renv import
    echo RENV_CONFIG_AUTOLOADER_ENABLED=FALSE >>"$GITHUB_ENV"
  fi
  rig -q proj sync --frozen
  config() { sed -n "s/^$1 = //p" .rvenv/rvenv.cfg | tr -d '\r' | sed 's|\\|/|g'; }
  on_path "$(dirname "$(config r-binary)")"
  options=(-l tools -r "$(config r-version)") # rig adds the library of this name to every project
  [ -z "$PACKAGES" ] || rig -q library add tools -r "$(config r-version)" || true # it may exist
  # So that R finds the packages from any folder.
  Rscript --vanilla -e 'cat("R_LIBS_USER=", paste(commandArgs(TRUE), collapse = .Platform$path.sep), "\n", sep = "")' \
    "$PWD/.rvenv/lib" "$(config tools-lib)" >>"$GITHUB_ENV"
  echo SETUP_R_LOCKED=yes >>"$GITHUB_ENV"
else
  # renv's .Rprofile would hide the packages that are installed here.
  if [ -f renv.lock ]; then
    export RENV_CONFIG_AUTOLOADER_ENABLED=FALSE
    echo RENV_CONFIG_AUTOLOADER_ENABLED=FALSE >>"$GITHUB_ENV"
  fi
  previous=${SETUP_R_LOCKED:-}
  [ -z "$previous" ] || unset R_LIBS_USER # it names the library of an earlier call with a lock file
  name=$(rig -q add "${R_VERSION:-release}" --without-pak --json | jq -r .name) # 4.5.3 for 4.5
  rig -q default "$name"
  # GITHUB_ENV cannot unset a variable, so later steps get R's own user library by name.
  [ -z "$previous" ] ||
    Rscript --vanilla -e 'cat("R_LIBS_USER=", Sys.getenv("R_LIBS_USER"), "\n", sep = "")' >>"$GITHUB_ENV"
  options=(-r "$name")
  if [ -f DESCRIPTION ]; then
    PACKAGES=". $PACKAGES"
    options+=(--no-install-self --dev --ignore-unavailable)
    [ "$RUNNER_OS" != Windows ] || [ ! -d src ] || rig -q add rtools
  fi
fi

universe=''
if [ "$RUNNER_OS" = Linux ]; then
  if [ "${name:-}" = devel ]; then
    # Package Manager has no binaries for R-devel. R-universe has, for one release of Ubuntu.
    curl -fsSL --retry 3 https://cran.r-universe.dev/api/sysdeps -o "$RUNNER_TEMP/sysdeps.json"
    # shellcheck source=/dev/null
    codename=$(. /etc/os-release && echo "${VERSION_CODENAME:-}")
    release=$(jq -r '.[0].distro' "$RUNNER_TEMP/sysdeps.json")
    if [ "$release" = "$codename" ]; then
      universe=$codename-$(uname -m)
    else
      echo "::notice::Packages for R-devel are compiled here and need their system libraries. Binaries exist for the Ubuntu release $release."
    fi
  fi
  if [ -n "$universe" ]; then
    minor=$(Rscript --vanilla -e 'cat(R.version$major, sub("[.].*", "", R.version$minor), sep = ".")')
    rig -q repos add universe "https://cran.r-universe.dev/bin/linux/$universe/$minor" --type cran-like --force
    options+=(--without-repos --with-repos=universe)
  elif [ "${name:-}" != devel ]; then
    options+=(--platform "$(uname -m)-unknown-linux-gnu") # portable binaries, which need no system packages
  fi
fi
if [ -n "$PACKAGES" ]; then
  read -ra packages <<<"${PACKAGES//$'\n'/ }"
  rig -q pkg install "${options[@]}" "${packages[@]}"
fi
if [ -n "$universe" ]; then
  # These binaries use Ubuntu's own libraries, and rig does not know which.
  missing=$(Rscript --vanilla -e '
    files <- list.files(.libPaths()[1], "[.]so$", recursive = TRUE, full.names = TRUE)
    incomplete <- \(file) any(grepl("not found", system2("ldd", file, stdout = TRUE)))
    cat(basename(dirname(dirname(Filter(incomplete, files)))))')
  system=$(jq -r --arg missing "$missing" '($missing | split(" ")) as $missing
    | [.[] | select(any(.usedby[]; .package | IN($missing[]))) | .packages[]] | unique | join(" ")' "$RUNNER_TEMP/sysdeps.json")
  if [ -n "$system" ]; then
    read -ra system <<<"$system"
    sudo apt-get update -qq
    sudo apt-get install -qq -y --no-install-recommends "${system[@]}"
  fi
fi

echo "r-version=$(Rscript --vanilla -e 'cat(as.character(getRversion()))')" | tee -a "$GITHUB_OUTPUT"
echo "compiled=$(($(compiled) - before))" | tee -a "$GITHUB_OUTPUT"
