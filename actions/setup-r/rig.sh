#!/usr/bin/env bash
# Run by action.yml. Installs rig, and says where the cache of compiled packages is and what its key is.
set -euo pipefail

# GitHub shows the checksum of every file beside it on the release page.
version=0.12.1
checksums="
690c8554dbc41c64f7eb9690df9a7cc9280f6e074327e2832ad3961ff18a2c5d  rig-linux-x86_64-$version.tar.gz
260ebc81d6c34efa43e94d28eed5f430eae04ac654b20799bc29506fece59cf1  rig-linux-aarch64-$version.tar.gz
94e0767f7c2d27fa87ce9c8eb93764fea748616890e6fd42d9c279cfe54610bc  rig-macos-x86_64-$version.tar.gz
63b697664cc5318d95a3c984a6cb250bbfaaaddbc6df7cc0e50c277e1b5c9c35  rig-macos-arm64-$version.tar.gz
e0645f3d871944c50806fe750524b5ed984b6d83292f5970f1d9f48a58a2cedc  rig-windows-x86_64-$version.zip
9ce6260669f485d07311a45d515c0677ff9672aa475a7f9450aba350a73c5eef  rig-windows-arm64-$version.zip"

case $RUNNER_OS-$RUNNER_ARCH in
Linux-X64) file=rig-linux-x86_64-$version.tar.gz ;;
Linux-ARM64) file=rig-linux-aarch64-$version.tar.gz ;;
macOS-X64) file=rig-macos-x86_64-$version.tar.gz ;;
macOS-ARM64) file=rig-macos-arm64-$version.tar.gz ;;
Windows-X64) file=rig-windows-x86_64-$version.zip ;;
Windows-ARM64) file=rig-windows-arm64-$version.zip ;;
*) echo "::error::setup-r has no rig for $RUNNER_OS on $RUNNER_ARCH" && exit 1 ;;
esac
if [[ $RUNNER_OS = Linux && $(ldd --version 2>&1 || true) = *musl* ]]; then
  echo "::error::setup-r needs Linux with glibc, because the binary packages do not load on Alpine. Use an image based on Debian or Ubuntu." && exit 1
fi

# shellcheck source=actions/setup-r/on_path.sh
. "$(dirname "$0")/on_path.sh"

tools=$HOME/.local
archive=$RUNNER_TEMP/$file
mkdir -p "$tools"
curl -fsSL --retry 3 "https://github.com/r-lib/rig/releases/download/v$version/$file" -o "$archive"
(cd "$RUNNER_TEMP" && grep "  $file\$" <<<"$checksums" | sha256sum -c -)
case $file in
*.zip) "$(cygpath -u "$SYSTEMROOT")/System32/tar.exe" xf "$(cygpath -w "$archive")" -C "$(cygpath -w "$tools")" bin ;;
*) tar xzf "$archive" -C "$tools" bin/rig ;;
esac
on_path "$tools/bin"
rig config set mode=user # R goes into the home folder and needs no administrator


# The path below names the archives of what rig compiled, without the copies that it unpacks beside them.
# Only that is worth a cache: binaries install as fast as a cache is restored.
dir=$(rig system dirs --json | jq -r .cache_dir | tr -d '\r')
platform=$(rig system detect-platform --json | jq -r .platform | tr -d '\r')
files=$(cd "$DIR" && cat DESCRIPTION rproj.lock renv.lock 2>/dev/null || true)
# shortcut: old builds stay in later caches; delete the caches of the repository if they get large
hash=$(printf '%s\n' "$files" "$PACKAGES" | sha256sum | cut -c1-16)
prefix=setup-r-1-$platform-${R_VERSION:-locked}-
# R-devel changes, so what was compiled for it is used for a week only.
[ "$R_VERSION" != devel ] || prefix=$prefix$(date -u +%GW%V)-
key=$prefix$hash- # the number of the run follows, because GitHub cannot change a cache that exists

restore=false save=false
case $CACHE in
true) restore=true save=true ;;
false) ;;
auto)
  # Not on machines that keep their files, and not where a release is made or a stranger's code may run with more rights.
  case $RUNNER_ENVIRONMENT-$GITHUB_EVENT_NAME-$GITHUB_REF in
  github-hosted-release-* | github-hosted-pull_request_target-* | github-hosted-workflow_run-* | *-refs/tags/*) ;;
  github-hosted-*)
    restore=true
    # A comment or an issue also starts runs on the default branch, and anybody can write one.
    case $GITHUB_EVENT_NAME-$GITHUB_REF in
    "push-refs/heads/$DEFAULT_BRANCH" | "schedule-refs/heads/$DEFAULT_BRANCH" | "workflow_dispatch-refs/heads/$DEFAULT_BRANCH") save=true ;;
    esac
    ;;
  esac
  ;;
*) echo "::error::cache must be auto, true or false, not '$CACHE'" && exit 1 ;;
esac
cat >>"$GITHUB_OUTPUT" <<END
path=$dir/built/*/*/*/*.*
key=$key
prefix=$prefix
restore=$restore
save=$save
END
