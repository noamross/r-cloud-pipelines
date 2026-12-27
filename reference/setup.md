# Set up a repository

Copy [`templates/pipeline/`](https://github.com/noamross/r-cloud-pipelines/tree/main/templates/pipeline), list your packages, and `rig run make` then works on your computer, on GitHub Actions, in a container and in agents\' cloud sessions. From a bare GitHub runner to the finished report took 12 s, and 15 s in an [imitation](../methods.md#real-and-imitated) of Claude's machine with [R's hosts allowed](../agents/index.md#allow-the-hosts). The template's example is a small targets pipeline that ends in a Quarto report.

| File                                                     | What it does                                                                         |
| -------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| `rproj.toml`, `rproj.lock`                               | The packages you use, and the exact versions of everything for each operating system |
| `make.R`                                                 | The script that builds everything. Here: `targets::tar_make()`                       |
| `_targets.R`, `R/`, `report.qmd`                         | The example pipeline: replace with yours                                             |
| `.Renviron`, `.rvenvlib/`                                | Written by rig, so that R, RStudio and Positron use the project's packages           |
| `setup.sh`                                               | Installs rig, Quarto, R and the packages, if they are missing                        |
| `.github/workflows/run.yml`                              | Runs `setup.sh` and the workflow on GitHub Actions, and keeps the results            |
| `.claude/settings.json`                                  | Runs `setup.sh` when a Claude cloud session starts                                   |
| `.github/workflows/copilot-setup-steps.yml`              | The same for Copilot on GitHub Actions, with the developer tools                     |
| `.github/hooks/setup.json`                               | The same for Copilot's cloud sandbox                                                 |
| [`AGENTS.md`](../agents/index.md#agents-md), `CLAUDE.md` | What an agent cannot find out by itself. `CLAUDE.md` only points to `AGENTS.md`      |
| `Dockerfile`, `.dockerignore`                            | Only for platforms that run images                                                   |
| `.gitignore`, `README.md`                                | What stays out of git, and the same instructions for people                          |

: The files of the template {.caption-top .table tbl-colwidths="[38,62]"}

## Get the template

```{.bash .code-overflow-wrap}
mkdir -p mypipeline && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C mypipeline --strip-components=3 r-cloud-pipelines-main/templates/pipeline
```

For a new project, start from this folder. For one that exists, take the files from it that your repository does not have.

## Add it to a repository

**1. List your packages.** [Install rig](https://github.com/r-lib/rig#installation) and [Quarto](https://quarto.org/docs/get-started/) on your computer. Then, in the repository, one of:

```{.bash .code-overflow-wrap}
rig proj init --scan       # lists the packages that your code uses
# rig proj renv import     # there is an renv.lock: same versions
```

Add a package later with `rig proj add <package>`, not `install.packages()`.

**2. Give the workflow a name,** and name the platforms of the lock file. The last lines of the template's `rproj.toml` make `rig run make` run `make.R`, so that people, GitHub Actions and agents use one command. Add the `platforms` line and the `[[bin]]` entry to yours, then run `rig proj lock`.

::: {layout-align="left"}

::: {.code-with-filename}

```{.toml .code-overflow-wrap filename="templates/pipeline/rproj.toml"}
[project]
name = "r-anywhere"
version = "0.1.0"
type = "project"

[dependencies]
R = ">= 4.6"
targets = ">= 1.12"
tarchetypes = ">= 0.14"
crew = ">= 1.3"
dplyr = ">= 1.2"
nanoparquet = ">= 0.5"
knitr = ">= 1.53"
rmarkdown = ">= 2.33"
quarto = ">= 1.5"

[tool.rig]
r-versions = ["4.6.2"]
exclude-newer = "2026-12-24"
platforms = ["x86_64-unknown-linux-gnu", "aarch64-unknown-linux-gnu", "aarch64-apple-darwin", "x86_64-apple-darwin", "x86_64-w64-mingw32"]

[[bin]]
name = "make"
path = "make.R"
description = "Build everything that is out of date"
```

:::

:::

`exclude-newer` fixes the date: newer versions of packages stay invisible until you move it.

**3. Copy the files.** `setup.sh` needs only bash and curl. Without Quarto documents, delete its lines for Quarto. For agents, [one command copies the files](../agents/index.md#copy-the-setup).

::: {layout-align="left"}

::: {.code-with-filename}

```{.bash .code-overflow-wrap filename="templates/pipeline/setup.sh"}
#!/usr/bin/env bash
# Install rig and Quarto, then R and the packages in rproj.lock. After this, `rig run make` works.
# For GitHub Actions and for Claude and Copilot in the cloud. Skips what is already there.
#
# setup.sh        what the workflow needs
# setup.sh dev    also devtools, testthat, lintr, air and jarl, to work on the code
set -euo pipefail
[ "$(uname -s)" = Linux ] || { echo "On your computer, install rig and Quarto instead: see README.md" >&2; exit 1; }
exec >&2 # what a hook prints to stdout goes into Claude's context
cd "$(dirname "$0")"
arch=$(uname -m)
deb=amd64 && [ "$arch" = x86_64 ] || deb=arm64
prefix=/usr/local && [ -w $prefix ] || prefix=$HOME/.local
mkdir -p "$prefix/bin" && export PATH="$prefix/bin:$PATH"

# GitHub shows the checksum of every file beside it on the release page.
checksums='
690c8554dbc41c64f7eb9690df9a7cc9280f6e074327e2832ad3961ff18a2c5d  rig-linux-x86_64-0.12.1.tar.gz
260ebc81d6c34efa43e94d28eed5f430eae04ac654b20799bc29506fece59cf1  rig-linux-aarch64-0.12.1.tar.gz
23e95cb200c729f2b3b73269da21cc6e01e8c267c072bb5a19c1977b87bf591c  quarto-1.11.10-linux-amd64.tar.gz
aec481379d209d2f26278caabebf099cd5d54ee571fe49038fe5481a79b94e45  quarto-1.11.10-linux-arm64.tar.gz
3909b12870df0b6a44e3f40376cd59aca373791c0abedd02dcbda7b136e4573c  air-x86_64-unknown-linux-gnu.tar.gz
73edf12b8c21f4499257ca8008e6ebbb039d7709891ecd01305d5c42d37c2654  air-aarch64-unknown-linux-gnu.tar.gz
5aba4e47baec90cecb4aa4fc11ab71ca3d177d0265b3d7b6fe8cc54b7965b6a9  jarl-x86_64-unknown-linux-gnu.tar.gz
f961bd8f42d3eaf2857f233f2198af1aed51325791ef99527830ead9ffa0838d  jarl-aarch64-unknown-linux-gnu.tar.gz'

# Download a GitHub release, compare its checksum, unpack it: get <path> <folder> [tar options]
get() {
  local file sum
  file=$(mktemp)
  if sum=$(grep "  ${1##*/}\$" <<<"$checksums") &&
    curl -fsSL --retry 3 "https://github.com/$1" -o "$file" &&
    sha256sum -c - <<<"${sum%% *}  $file" >/dev/null &&
    tar xzf "$file" -C "$2" "${@:3}"; then rm "$file"; else echo "Could not install $1"; return 1; fi
}

if ! command -v rig >/dev/null; then
  # Only bin/rig: the certificates in the archive would hide those of an agent's network proxy.
  get "r-lib/rig/releases/download/v0.12.1/rig-linux-$arch-0.12.1.tar.gz" "$prefix" bin/rig
  rig config set mode=user # R goes into the home folder and needs no system packages
fi
# Downloads while R installs. Without Quarto documents, delete this and the line with `wait`.
{ command -v quarto >/dev/null ||
  get "quarto-dev/quarto-cli/releases/download/v1.11.10/quarto-1.11.10-linux-$deb.tar.gz" "$prefix" --strip-components=1; } &
rig -q proj sync --frozen
wait $! # stops here if the Quarto download failed

[ "${1:-}" = dev ] && ! command -v jarl >/dev/null || exit 0 # jarl is the last one below
rig -q library add tools 2>/dev/null || true # it may exist
# Naming the platform gets portable binaries, which need no system packages either.
rig -q pkg install -l tools --platform "$arch-unknown-linux-gnu" devtools testthat lintr
get "posit-dev/air/releases/download/0.13.0/air-$arch-unknown-linux-gnu.tar.gz" "$prefix/bin" --strip-components=1
get "etiennebacher/jarl/releases/download/0.7.1/jarl-$arch-unknown-linux-gnu.tar.gz" "$prefix/bin" --strip-components=1
```

:::

::: {.code-with-filename}

```{.r .code-overflow-wrap filename="templates/pipeline/make.R"}
targets::tar_make()
```

:::

::: {.code-with-filename}

```{.yaml .code-overflow-wrap filename="templates/pipeline/.github/workflows/run.yml"}
name: Run
on:
  workflow_dispatch:

permissions:
  contents: read

concurrency: # one run after the other, so that each builds on the results of the last one
  group: targets-${{ github.ref }}

jobs:
  run:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v6
      - run: bash setup.sh
      - uses: noamross/r-cloud-pipelines/actions/targets-store/restore@main
        with:
          also: | # files that targets write outside _targets/
            output
            report.html
            report_files
      - run: rig run make
        timeout-minutes: 20 # less than the job has, so that there is time to save what is finished
        env:
          NPROC: 2
      - uses: noamross/r-cloud-pipelines/actions/targets-store/save@main
        if: always()
        with:
          also: | # files that targets write outside _targets/
            output
            report.html
            report_files
      - uses: actions/upload-artifact@v7
        with:
          name: output
          path: |
            output
            report.html
```

:::

::: {.code-with-filename}

```{.json .code-overflow-wrap filename="templates/pipeline/.claude/settings.json"}
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|resume",
        "hooks": [
          {
            "type": "command",
            "command": "[ \"$CLAUDE_CODE_REMOTE\" != true ] || bash \"$CLAUDE_PROJECT_DIR/setup.sh\"",
            "timeout": 600
          }
        ]
      }
    ]
  }
}
```

:::

::: {.code-with-filename}

```{.yaml .code-overflow-wrap filename="templates/pipeline/.github/workflows/copilot-setup-steps.yml"}
# Runs before Copilot starts work in a GitHub Actions session, outside its firewall.
# It must be on the default branch, and the job name is fixed.
name: Copilot setup steps
on:
  workflow_dispatch:

jobs:
  copilot-setup-steps:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    permissions:
      contents: read
    steps:
      - uses: actions/checkout@v6
      - run: bash setup.sh dev
```

:::

::: {.code-with-filename}

```{.json .code-overflow-wrap filename="templates/pipeline/.github/hooks/setup.json"}
{
  "version": 1,
  "hooks": {
    "sessionStart": [
      {
        "type": "command",
        "bash": "[ -z \"${COPILOT_AGENT_PROMPT:-}\" ] || bash setup.sh",
        "cwd": ".",
        "timeoutSec": 600
      }
    ]
  }
}
```

:::

::: {.code-with-filename}

```{.dockerfile .code-overflow-wrap filename="templates/pipeline/Dockerfile"}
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

:::

::: {.code-with-filename}

```{.default .code-overflow-wrap filename="templates/pipeline/.dockerignore"}
.git
.rvenv
_targets
output
report.html
report_files
.quarto
# Secrets and history
**/.Renviron.rig
**/.env*
**/.Rhistory
```

:::

::: {.code-with-filename}

```{.default .code-overflow-wrap filename="templates/pipeline/.gitignore"}
_targets/
output/
report.html
report_files/
.quarto/

# rig rvenv start
# rig: commit rproj.lock: yes
# Everything in .rvenv is machine-specific output of `rig proj sync`; it can
# be deleted and rebuilt at any time.
/.rvenv/
# Project environment variables that must not be committed, e.g. secrets.
/.Renviron.rig
# rig rvenv end
```

:::

:::

The conditions in the two hooks keep them from running on your own computer, where Claude Code and Copilot's command line read the same files.

**4. Fix what would break.**

* **renv:** if `.Rprofile` sources `renv/activate.R`, renv hides rig's packages. Change the line to `if (!dir.exists(".rvenv") && !dir.exists(".pixi")) source("renv/activate.R")`. After a change of one lock file, update the other (`rig proj renv import --dependencies` or `rig proj renv export`).
* **Quarto from a shell:** write `QUARTO_R="$PWD/.rvenv/bin/Rscript" quarto render report.qmd`. `quarto::quarto_render()` and `tar_quarto()` find R by themselves.
* **A few packages** [want a setting or a system program](packages.md#portable-binaries-and-conda-forge). `openxlsx2`, for example, looks for a `zip` program that Claude's machine may not have: add the package `zip` to `rproj.toml`, and in `.Rprofile` set `options(openxlsx2.no_utils_zip = TRUE)`.

**5. Commit all of these files,** `.Renviron` and `.rvenvlib/` too, and merge them into the default branch: Copilot reads its setup steps only there. GitHub's standard `.gitignore` for R [lists .Renviron](https://github.com/github/gitignore/blob/main/R.gitignore), so remove that line. **First look at `.Renviron`: lines outside the `rig rvenv` markers may be keys. Move them to `~/.Renviron` or to `.Renviron.rig`, which git ignores.**

**6. [Allow the hosts](#allow-the-hosts)** for agents, and **[check it](#check-your-repository)** in every environment you care about.

## Allow the hosts

GitHub's runners reach any host. Claude's and Copilot's machines block R's hosts: [which to allow, and where](../agents/index.md#allow-the-hosts).

## How long it takes

::: {layout-align="left"}

::: {.cell-output-display}

| Environment                        | Machine  | Result       | Setup | Pipeline and report | Memory   | Note                                                  |
| :--------------------------------- | :------- | :----------- | ----: | ------------------: | -------: | :---------------------------------------------------- |
| GitHub ubuntu-24.04-arm            | real     | works        | 4.7 s | 4.6 s               |          |                                                       |
| GitHub ubuntu-latest               | real     | works        | 6.2 s | 5.4 s               |          |                                                       |
| AWS Lambda container (2 GB)        | imitated | works        | 6.8 s | 5.9 s               | 735 MiB  |                                                       |
| Claude cloud, R hosts allowed      | imitated | works        | 8.0 s | 6.7 s               | 1741 MiB |                                                       |
| Copilot agent on Actions           | imitated | works        | 8.0 s | 7.1 s               | 1785 MiB |                                                       |
| Cloudflare Container standard-2    | imitated | works        | 7.9 s | 7.3 s               | 521 MiB  |                                                       |
| Cloudflare Container standard-1    | imitated | works        | 6.6 s | 12 s                | 524 MiB  |                                                       |
| GitHub ubuntu-slim (1 CPU)         | real     | works        | 14 s  | 15 s                |          |                                                       |
| Cloudflare Container basic         | imitated | works        | 5.1 s | 24 s                | 518 MiB  |                                                       |
| Cloud Run default (1 CPU, 512 MiB) | imitated | [fails]{.no} | 7.1 s |                     |          | Out of memory at 512 MiB                              |
| Cloudflare Container lite          | imitated | [fails]{.no} | 7.5 s |                     |          | Out of memory at 256 MiB                              |
| Claude cloud, default network      | imitated | [fails]{.no} | 2.5 s |                     |          | Blocked: api.r-hub.io, p3m.dev                        |
| Copilot cloud sandbox, small       | imitated | [fails]{.no} | 2.6 s |                     |          | Blocked: api.r-hub.io, p3m.dev                        |
| Alpine container (musl)            | real     | [fails]{.no} | 2.9 s |                     |          | Alpine's C library cannot run rig's portable packages |

: Setting up the template from nothing, then running it once. The newest run of each. Source: GitHub Actions run [51853032752](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51853032752.txt), 2026-12-25; [`environments.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/results/environments.csv). {.caption-top .table}

:::

:::

A second run rebuilds only what changed. In a container platform, the setup happens once, when you build the image.

## Keep it small

[Even hundreds of packages install quickly](../github/index.md), so split an environment only when it helps. What does help:

* Leave devtools, usethis and testthat out of `rproj.toml`. `setup.sh dev` installs them into a library of their own that every project sees.
* Add a suggested package only when your code uses it.
* Give a job that needs three packages [a script that lists them itself](../github/index.md#one-script-without-a-project). `rig run` installs them, without a project.

## Check your repository

This workflow tries a repository in the environments you name and fails if one of the `required` ones does. The [imitated machines](../methods.md#real-and-imitated) have the platform's CPU, memory and disk, and block the hosts that Claude and Copilot block. Claude's and Copilot's hooks run instead of the `setup` command, and container platforms build your `Dockerfile`, if the repository has them.

```{.yaml .code-overflow-wrap}
# .github/workflows/environments.yml
name: Environments
on: workflow_dispatch
permissions:
  contents: read
jobs:
  environments:
    uses: noamross/r-cloud-pipelines/.github/workflows/r-env-check.yml@main
    with:
      environments: github claude claude-r copilot-actions copilot-r
      required: github claude-r copilot-actions copilot-r
      setup: bash setup.sh
      run: rig run make
```

It starts by hand, once the file is on the default branch. [Environments](environments.md) lists the other names, such as `lambda` or `cloudflare-worker`; the ones that run R as WebAssembly take a script in `wasm-script`. `claude-r` is Claude and `copilot-r` Copilot's sandbox with the R hosts allowed, and `extra-domains` allows more.
