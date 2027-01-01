# Setting up R on an empty machine

**When this matters.** A runner, an agent's session or an image starts without R or without your packages. This happens in every job and every new session, so it should take seconds.

## What to use

| Where | What | R and packages come from |
|----|----|----|
| GitHub Actions | the step `actions/setup-r` | `rproj.lock`, `renv.lock` or `DESCRIPTION` |
| Agent session, image, other Linux | rig, in a `setup.sh` that you commit | the same |
| macOS or Windows computer | [install rig](https://github.com/r-lib/rig#installation), then the `rig` commands below, without `--platform` | the same |
| A network that blocks R's hosts | pixi with conda-forge | `pixi.toml`, `pixi.lock` |
| A platform that only runs images | `setup.sh` in a `Dockerfile` | built once, when the lock file changes |

rig installs R and portable binary packages without root and without system libraries. Its projects (`rig proj`, `rproj.toml`, `rproj.lock`) are new since September 2026[^1], so do not rely on what you remember about rig: run `rig proj --help`.

## On GitHub Actions

``` yaml
on: workflow_dispatch
permissions:
  contents: read
jobs:
  run:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v6
      - uses: noamross/r-cloud-pipelines/actions/setup-r@v0
      - run: Rscript -e 'sessionInfo()'
```

| Input | Meaning |
|----|----|
| `working-directory` | folder with the lock file or `DESCRIPTION` |
| `r-version` | `release`, `devel`, `oldrel` or a number such as `4.5`. **If it is set, lock files are ignored** and the packages come from `DESCRIPTION` |
| `packages` | more packages, from CRAN, Bioconductor or GitHub (`owner/repository`). Not pinned by the lock file |
| `cache` | `auto`: keep packages that had to be compiled for later runs. The default branch saves them, others only read them. `true`: save on every branch. `false`: no cache |

- Without `r-version`, the first of `rproj.lock`, `renv.lock`, `DESCRIPTION` that exists counts. The lock file also gives the version of R. With none of them, you get the current R and `packages`.
- With `DESCRIPTION`, `Suggests` are installed too. A suggested package without an installable version is left out without stopping the job.
- Only packages that had to be compiled are cached, such as those from GitHub. Do not add a cache for the others: it saves a few seconds at most (below).
- With `DESCRIPTION` or `packages`: if the newest version of a package has no binary yet, you get one of the two versions before it that has. To test against the newest versions, set `RIG_PREFER_BINARY: 'false'` under `env:` of the job. The reusable `r-check.yml` has no such switch.
- The action is for runners with glibc Linux, macOS and Windows. It works on `ubuntu-slim`. In a job with `container:`, the image needs `bash`, `curl` and `jq`, and must not be Alpine (below).

## On other Linux machines

Commit a `setup.sh` that skips what is there, and let the `Dockerfile` or the agent's hook run it (in the templates: `.claude/settings.json` for Claude, `.github/hooks/setup.json` and `.github/workflows/copilot-setup-steps.yml` for Copilot). Copy a tried one instead of writing it: [`templates/pipeline/setup.sh`](https://github.com/noamross/r-cloud-pipelines/blob/main/templates/pipeline/setup.sh) for a lock file (it also installs Quarto, and `bash setup.sh dev` adds developer tools), [`templates/package/setup.sh`](https://github.com/noamross/r-cloud-pipelines/blob/main/templates/package/setup.sh) for a `DESCRIPTION`. Both check what they download against checksums. By hand, the steps are:

``` sh
curl -fsSL "https://github.com/r-lib/rig/releases/download/v0.12.1/rig-linux-$(uname -m)-0.12.1.tar.gz" | sudo tar xz -C /usr/local bin/rig
rig config set mode=user
```

Unpack only `bin/rig`: the certificates in the archive would hide those of an agent's network proxy. Then, in the project, one of these.

With `rproj.lock`:

``` sh
rig proj sync --frozen
# then: rig run script.R
```

With `renv.lock` (this turns the folder into a rig project, with `rproj.toml`, `rproj.lock` and changes to `.Renviron` and `.gitignore`; the GitHub action does it in a copy):

``` sh
export RENV_CONFIG_AUTOLOADER_ENABLED=FALSE # renv's .Rprofile would hide the packages
rig proj renv import && rig proj sync
# then: rig run script.R
```

With `DESCRIPTION`:

``` sh
rig -q add release --without-pak
rig -q pkg install --dev --no-install-self --platform "$(uname -m)-unknown-linux-gnu" .
# then: rig run script.R
```

`Rscript` is not on `PATH` until you add `~/.local/bin`. `--platform` asks for portable binaries. Without it, a distribution can get binaries that need system packages, or sources.

### Hosts to allow

GitHub's runners reach any host. Agents' sessions do not. Allow `p3m.dev`, `rspm-sync.rstudio.com` (packages), `cdn.posit.co` (R) and `api.r-hub.io` (list of R versions); to add or lock packages, and to install from a `DESCRIPTION`, also `ppm.r-pkg.org` and `ppm-bioc.r-pkg.org`. With only the first four, the template `pipeline` ran in imitations of Claude's machine and of Copilot's sandbox (measurements `environments/hosts.csv`, one computer, 2026-12-26). Copilot's setup steps on GitHub Actions run before its firewall; its sandbox needs the hosts.

### If they cannot be allowed: conda-forge

[pixi](https://pixi.sh) installs R, packages and Quarto from conda-forge, which the imitations reached with their default rules. Fewer packages exist there, some in older versions, and new R versions arrive late: if a package is missing for R 4.6, set `r-base` to `4.5.*`. The page `packages-by-platform`, where the skill has it, says which work. List yours in `pixi.toml`, run `pixi lock`, and run commands with `pixi run`.

``` toml
[workspace]
name = "r-anywhere"
channels = ["conda-forge"]
platforms = ["linux-64", "osx-arm64"] # linux-aarch64 has no r-secretbase, which targets needs

[dependencies]
r-base = "4.6.*"
r-targets = "*"
r-tarchetypes = "*"
r-crew = "*"
r-dplyr = "*"
r-nanoparquet = "*"
r-knitr = "*"
r-rmarkdown = "*"
r-quarto = "*"
quarto = "*"

[tasks]
make = "Rscript make.R"
```

``` bash
#!/usr/bin/env bash
# Install pixi, then R, the packages and Quarto from conda-forge. After this, `pixi run make` works.
# For networks that block the hosts of rig and Posit Package Manager.
set -euo pipefail
[ "$(uname -s)" = Linux ] || { echo "On your computer, install pixi instead: https://pixi.sh" >&2; exit 1; }
cd "$(dirname "$0")"
prefix=/usr/local/bin && [ -w $prefix ] || prefix=$HOME/.local/bin
mkdir -p "$prefix" && export PATH="$prefix:$PATH"
if ! command -v pixi >/dev/null; then
  # GitHub shows the checksum of every file beside it on the release page.
  case $(uname -m) in
  x86_64) sum=8b101f60fcd7a3792e5788f92477f9e5d77ab7aa57f30ab25e244fbf7bac6aa7 ;;
  *) sum=d30d089b12d00802d01cb5c87a5a74b2259feee045b4fef75956249910c08f34 ;;
  esac
  file=$(mktemp)
  curl -fsSL --retry 3 "https://github.com/prefix-dev/pixi/releases/download/v0.87.0/pixi-$(uname -m)-unknown-linux-musl.tar.gz" -o "$file"
  sha256sum -c - <<<"$sum  $file" >&2
  tar xzf "$file" -C "$prefix"
  rm "$file"
fi
# pixi has its own certificates. An agent's network proxy needs the system's.
export SSL_CERT_FILE=${SSL_CERT_FILE:-/etc/ssl/certs/ca-certificates.crt}
# So do programs from conda-forge that download, for the rest of a Claude session.
[ -z "${CLAUDE_ENV_FILE:-}" ] || echo "export SSL_CERT_FILE=$SSL_CERT_FILE" >>"$CLAUDE_ENV_FILE"
pixi install -q --frozen || pixi install -q --frozen # a download may fail once
```

## Install or prebuild

Install at the start of each job or session.

| Tool                                       | R and packages | Runs |
|:-------------------------------------------|:---------------|-----:|
| rig                                        | 6.2 s          |    3 |
| pixi, conda-forge                          | 10 s           |    5 |
| rv                                         | 14 s           |    4 |
| install.packages() in rig's R              | 21 s           |    5 |
| install.packages() in Posit's standalone R | 27 s           |    5 |
| pak                                        | 42 s           |    5 |
| renv::restore()                            | 57 s           |    5 |
| r-lib/actions, later runs (cache)          | 102 s          |    2 |
| r-lib/actions, first run                   | 3 min          |    2 |

146 packages of a typical pipeline on `ubuntu-latest`, medians. Source: measurements `install/installs.csv`, GitHub Actions, 2026-12-25 to 2027-01-01.

A cache of R and the library saves a few seconds at most. Restoring it took 3 s for 146 packages, against 5.9 s to install R and the packages; for 269, 8 s against 7.5 s; for 514, 25 s against 21 s (one run each). Saving it took 3 to 10 s more, and it counts toward the repository's limit. Source: measurements `install/prebuilt.csv`, GitHub Actions, 2026-12-25.

Build an image instead when the platform runs only images, when a package has to compile, when you need large system programs (TeX, Java), or when the network allows registries but not R's hosts (this last route was not tried). Build it when the lock file changes, not in every run. The [template's `Dockerfile`](https://github.com/noamross/r-cloud-pipelines/blob/main/templates/pipeline/Dockerfile) uses the same `setup.sh` and lock file:

``` dockerfile
FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates tini && rm -rf /var/lib/apt/lists/*
ENV LANG=C.UTF-8
WORKDIR /app
COPY setup.sh rproj.toml rproj.lock ./
RUN bash setup.sh && chmod 755 /root
COPY . .
ENTRYPOINT ["tini", "--"]
CMD ["rig", "run", "make"]
```

## Binaries and system libraries

- **Portable binaries** (Posit Package Manager) carry their libraries inside[^2]. Do not add `apt-get install lib...-dev` steps for them. Their libraries get security fixes only when the package is installed again[^3], so move `exclude-newer` in `rproj.toml` forward from time to time.
- A few packages still want a program or a setting (`zip` for openxlsx2, Java for rJava, `RGL_USE_NULL=TRUE` for rgl where there is no display). The page `packages-by-platform`, where the skill has it, lists them.
- A package **without a binary** is compiled. That needs a compiler and sometimes a system library (JAGS for rjags), and can take longer than everything else together. rig keeps the result in its cache (`rig cache info`), and `actions/setup-r` hands it to later runs.
- **Alpine** uses musl, for which these binaries are not made[^4]. `actions/setup-r` stops in an Alpine container. Installed by hand, compiled packages fail at `library()` (`Error loading shared library libstdc++.so.6`, `__sched_cpufree: symbol not found`; tried on arm64, 2026-12-26). Use a Debian or Ubuntu image. For Alpine, rpkgs.com has other binaries (page `packages-by-platform`, where the skill has it). Without them everything compiles: `rhub/r-minimal` took 2 min for 32 packages, against 1.3 s for portable binaries on a runner. Source: measurements `install/installs.csv`, GitHub Actions, 2027-01-01.
- **R-devel** has no binaries at Posit. `actions/setup-r` takes them from R-universe when the runner's Ubuntu release is the one that R-universe builds for, and adds the system libraries that they need with `apt-get`. On 2026-12-26 that release was 26.04[^5], and `ubuntu-latest` was the same[^6]. rig's log calls these binaries `source`. On another release, such as `ubuntu-24.04`, everything is compiled, and you have to add the system libraries.
- **Windows:** binaries need no Rtools. With `DESCRIPTION` and a `src/` folder the action adds Rtools. It does not add it for a lock file, or for a dependency that has to compile; add `run: rig add rtools` if a job asks for `make` (not tried).
- **macOS:** CRAN's binaries; a package that has to compile uses the runner's tools.

## Quarto and Pandoc

`actions/setup-r` installs neither. The R package `quarto` is not the program. For a `.qmd`, add the step `quarto-dev/quarto-actions/setup@v2`; for R Markdown, `r-lib/actions/setup-pandoc@v2`. The template's `setup.sh` downloads Quarto itself, and its workflow therefore needs no extra step. pixi installs it as `quarto`.

In a rig project, Quarto called from a shell does not find R (`Unable to locate an installed version of R`). Write `QUARTO_R="$PWD/.rvenv/bin/Rscript" quarto render report.qmd`. Called from R, by `quarto::quarto_render()` or `tar_quarto()`, it does.

## Traps

- `rig proj sync` also tries to fetch pak from `r-lib.github.io`. Where that host is blocked, the message does no harm.
- `rproj.toml` without `rproj.lock` stops the action: run `rig proj lock` and commit the lock file.
- Set `r-version` and you lose the pins of the lock file, silently if there is a `DESCRIPTION`.
- A repository with `renv.lock` has an `.Rprofile` that loads renv and hides other libraries. The action turns that off (`RENV_CONFIG_AUTOLOADER_ENABLED=FALSE`). In a script of your own, set it in the same shell that runs R. For the sessions of an agent that is not enough: change the line in `.Rprofile` (skill `r-cloud-agents`).
- Do not run `install.packages()` in a `rig proj` project. Use `rig proj add <package>` and commit both files.
- rig writes `.Renviron` and `.rvenvlib/`, and both belong in git. GitHub's `.gitignore` for R leaves `.Renviron` out. **If `.Renviron` was there before, rig keeps its lines: move keys and passwords to `.Renviron.rig`, which git ignores, before you commit it.**

[^1]: Source: <https://github.com/r-lib/rig/releases/tag/v0.10.0> (retrieved 2026-12-25; New and redesigned `rig proj` commands to manage isolated R projects and virtual environments).

[^2]: Source: <https://docs.posit.co/rspm/admin/serving-binaries.html> (retrieved 2026-12-25; Portable Linux binary packages leverage auditwheel).

[^3]: Source: <https://docs.posit.co/rspm/admin/serving-binaries.html> (retrieved 2026-12-25; users must reinstall the R package to receive the latest security updates).

[^4]: Source: <https://docs.posit.co/rspm/admin/serving-binaries.html> (retrieved 2026-12-25; musl libc library instead of glibc are not currently supported).

[^5]: Source: <https://cran.r-universe.dev/api/sysdeps> (retrieved 2026-12-26; "distro": "resolute").

[^6]: Source: <https://github.com/actions/runner-images/blob/main/README.md> (retrieved 2026-12-26; `ubuntu-latest` or `ubuntu-26.04`).
