# R in the cloud sessions of Claude and Copilot

Out of the box, R does not work in Claude's cloud: it is not installed, and the hosts of R and its packages are blocked. Commit a `setup.sh` and a hook that runs it, and allow [four more hosts](https://code.claude.com/docs/en/cloud-environments#allow-specific-domains). The template's targets pipeline and Quarto report then take 15 s from a bare machine. Copilot's cloud sandbox needs the same, and an imitation of it passed too, on one computer. Copilot on GitHub Actions installs before its firewall starts, so it needs no hosts for that, and took 15 s, also imitated.

**No real Claude or Copilot session was used.** "Imitated" means a container on a GitHub runner with the CPUs, memory, disk and network rules that the platform publishes ([how](../methods.md#real-and-imitated)). "Documented" means the platform's own pages say so.

## What works out of the box

|                                      | Claude                                                               | Copilot on GitHub Actions                                   | Copilot cloud sandbox                 |
| ------------------------------------ | -------------------------------------------------------------------- | ----------------------------------------------------------- | ------------------------------------- |
| R at the start                       | documented: [no](https://code.claude.com/docs/en/cloud-environments) | GitHub's runners [have none](../github/runners.md)          | not tried                             |
| rig and `setup.sh`, default rules    | imitated: [fails]{.no}, hosts blocked                                | imitated: works, 15 s (setup steps run before the firewall) | imitated: [fails]{.no}, hosts blocked |
| The same, R hosts allowed            | imitated: works, 15 s                                                | not needed to install                                       | imitated on one computer: works, 13 s |
| conda-forge with pixi, default rules | imitated: works, 14 s                                                | not tried                                                   | imitated: works, 13 s                 |

: The template's targets pipeline and Quarto report, setup and run from a bare machine. Source: measurements `environments/environments.csv`, GitHub Actions, 2026-12-25. {.caption-top .table}

## Copy the setup

First the repository needs a lock file, `rproj.lock`: see [Set up a repository](../reference/setup.md), which also covers `renv.lock` and shows each file. Then, from the root of the repository:

```{.sh .code-overflow-wrap}
base=https://raw.githubusercontent.com/noamross/r-cloud-pipelines/main/templates/pipeline
for f in setup.sh .claude/settings.json .github/hooks/setup.json .github/workflows/copilot-setup-steps.yml; do
  if [ -e "$f" ]; then echo "$f exists: compare it with $base/$f"
  else mkdir -p "$(dirname "$f")" && curl -fsSL "$base/$f" -o "$f"; fi
done
```

| File                                        | Runs `setup.sh`                                                      |
| ------------------------------------------- | -------------------------------------------------------------------- |
| `.claude/settings.json`                     | when a Claude cloud session starts or resumes                        |
| `.github/workflows/copilot-setup-steps.yml` | before Copilot starts on GitHub Actions. It adds the developer tools |
| `.github/hooks/setup.json`                  | when a Copilot cloud sandbox starts                                  |

: The three ways in. Copy only the ones for the agent you use {.caption-top .table}

Then allow the hosts, merge into the default branch and start a new session.

### Claude

* The hook runs [at every start and resume](https://code.claude.com/docs/en/cloud-environments#limitations-in-cloud-sessions), so `setup.sh` skips what is there. It does nothing on your own computer: the command [stops unless the session is remote](https://code.claude.com/docs/en/cloud-environments#limitations-in-cloud-sessions).
* A hook is cancelled after [10 min](https://code.claude.com/docs/en/cloud-environments#time-limits) unless it sets a `timeout`. The template sets one.
* What a hook prints to standard output [goes into Claude's context](https://code.claude.com/docs/en/hooks). `setup.sh` sends its output to standard error for this reason.
* A session with several repositories [loads no hooks](https://code.claude.com/docs/en/cloud-environments#limitations-in-cloud-sessions), and neither does a [cloud thread of a project](https://code.claude.com/docs/en/cloud-environments#limitations-in-cloud-sessions). The environment's setup script is needed there.
* **For a faster start, use the setup script as well.** It lives in Claude's settings: open the environment and put in `cd <repository> && bash setup.sh dev || true` (`templates/package` has no `dev`). Later sessions [start from a snapshot](https://code.claude.com/docs/en/cloud-environments#environment-caching) of its disk with [a fresh clone](https://code.claude.com/docs/en/cloud-environments#what-carries-over-from-your-setup). The hook then fills the project library from rig's cache in the home folder and downloads only what is new, so do not call `rig cache clean` there. Tried in a container that was treated like a session, not in a real one.
* Claude [clones before it runs the setup script](https://code.claude.com/docs/en/web-quickstart); in which folder that starts was not tried. Its result is cached [if it takes about 5 minutes or less](https://code.claude.com/docs/en/cloud-environments#script-requirements). If it exits with an error, [the session fails or starts without what it installs](https://code.claude.com/docs/en/cloud-environments#script-requirements). This is what `|| true` is for.
* Traffic goes through a proxy with its own certificate. A program that brings its own list of certificates fails with `self signed certificate in certificate chain`. Set `SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt` for it.

### Copilot

* Copilot reads `copilot-setup-steps.yml` [only on the default branch](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/customize-the-agent-environment). It [applies only to sessions on GitHub Actions](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes), and the sandbox is [the default where both are offered](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes). So set up both.
* If a setup step fails, [Copilot starts anyway](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/customize-the-agent-environment#customizing-copilots-development-environment-with-copilot-setup-steps). A broken setup then looks like missing R. Start the workflow by hand after the merge and read its log.
* A sandbox hook has a default timeout of [30 seconds](https://docs.github.com/en/copilot/reference/hooks-reference), too short to install. Keep `timeoutSec`. A hook that fails is [only logged](https://docs.github.com/en/copilot/reference/hooks-reference).
* The hook's condition keeps it from running in Copilot CLI on your computer. It needs `COPILOT_AGENT_PROMPT`, which [GitHub documents for jobs in the cloud](https://docs.github.com/en/copilot/reference/hooks-reference#cloud-agent-execution-environment). A sandbox that you open with `copilot --cloud` has no prompt, so the hook may do nothing there (not tried).

## Allow the hosts {#allow-the-hosts}

Claude's default rules allow GitHub, conda-forge, PyPI, npm and Ubuntu's archives, [but not R's hosts](https://code.claude.com/docs/en/cloud-environments#access-levels). Copilot's recommended list [has nothing for R](https://docs.github.com/en/copilot/reference/copilot-allowlist-reference).

| Host                    | What comes from it           | Needed to                                                                |
| ----------------------- | ---------------------------- | ------------------------------------------------------------------------ |
| `p3m.dev`               | packages                     | install from a lock file                                                 |
| `rspm-sync.rstudio.com` | packages                     | install from a lock file                                                 |
| `cdn.posit.co`          | R                            | install from a lock file                                                 |
| `api.r-hub.io`          | the list of R versions       | install from a lock file                                                 |
| `ppm.r-pkg.org`         | package index                | add or lock packages, `setup.sh dev`, and always for `templates/package` |
| `ppm-bioc.r-pkg.org`    | Bioconductor's package index | the same                                                                 |

: Hosts to add for rig {.caption-top .table}

The template ran with only the first four allowed, in imitations of Claude's machine and of Copilot's sandbox. Source: measurements `environments/hosts.csv`, one computer, 2026-12-26. The times in this page are from runs with all six.

Also add the hosts that your code gets data from, and those that reports load scripts from (tables of tinytable and modelsummary: `cdn.jsdelivr.net`). Some [spatial tools](../reference/choose.md#geospatial-work) need more.

* **Claude:** at claude.ai/code, open the [environment selector](https://code.claude.com/docs/en/cloud-environments#configure-your-environment) under the message box, then the environment's settings icon and **Network access**. Choose **Limited**, keep **Allow package managers** checked, and add the hosts under [Allowed domains](https://code.claude.com/docs/en/cloud-environments#allow-specific-domains), one per line. A running session follows [within about a minute](https://code.claude.com/docs/en/cloud-environments#network-access); run `bash setup.sh` in it. For an environment that an organization shares, only an Owner can change this.
* **Copilot:** repository **Settings**, **Copilot**, [Internet access](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall), section **Copilot in the cloud**, **Custom allowlist**. A running sandbox [keeps the old list](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes). An organization [can forbid rules of repositories](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall).

## What lasts between sessions

A Claude session starts a new Ubuntu 24.04 machine with a fresh clone, [4 vCPU](https://code.claude.com/docs/en/cloud-environments#resource-limits), [16 GB](https://code.claude.com/docs/en/cloud-environments#resource-limits) of memory and [30 GB](https://code.claude.com/docs/en/cloud-environments#resource-limits) of disk.

| What                                            | In the next session                                                                                                                                                                                        |
| ----------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Commits that were pushed                        | yes                                                                                                                                                                                                        |
| Claude: files that the setup script wrote       | yes, while its cache lives. It is [rebuilt](https://code.claude.com/docs/en/cloud-environments#environment-caching) when the script or the hosts change and when it expires, not when `rproj.lock` changes |
| Claude: files of a session that paused          | yes, in the same session, until the machine is [reclaimed](https://code.claude.com/docs/en/cloud-environments#time-limits)                                                                                 |
| Copilot sandbox that stopped                    | the session resumes from a [snapshot](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes)                                                          |
| Copilot on GitHub Actions                       | no                                                                                                                                                                                                         |
| `_targets/` and other results, in a new session | no                                                                                                                                                                                                         |

: What survives, as documented {.caption-top .table}

A Copilot session on GitHub Actions ends after [59 minutes](https://docs.github.com/en/copilot/concepts/agents/cloud-agent/about-cloud-agent). Claude waits 2 minutes for a command by default and can ask for up to [10 minutes](https://code.claude.com/docs/en/cloud-environments#time-limits).

`setup.sh` must not need a secret. Anyone who uses a Claude environment [can read its variables](https://code.claude.com/docs/en/cloud-environments#set-environment-variables).

### Start with finished results

Without a store, every new session builds the whole pipeline again. With one [outside the machine](../results/index.md) it takes the finished results, if it has the metadata and can reach the store. The metadata comes with the clone (`_targets/meta/meta` in git), or `targets::tar_meta_download()` fetches it from the bucket.

| Where the results are                                                                                                        | Claude, default list                                                                                       | Copilot, recommended list                                                                                                                                       |
| ---------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Amazon S3 (`*.amazonaws.com`), Cloudflare R2 (`*.r2.cloudflarestorage.com`), Google Cloud Storage (`storage.googleapis.com`) | [allowed](https://code.claude.com/docs/en/cloud-environments#default-allowed-domains)                      | [add the host](https://docs.github.com/en/copilot/reference/copilot-allowlist-reference)                                                                        |
| Tigris                                                                                                                       | add `t3.storage.dev`                                                                                       | add `t3.storage.dev`                                                                                                                                            |
| GitHub release, to read                                                                                                      | allowed for [repositories of the session](https://code.claude.com/docs/en/cloud-environments#github-proxy) | not named, but [some hosts of GitHub](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall) are always allowed |
| GitHub release, to send                                                                                                      | add `uploads.github.com`                                                                                   | add `uploads.github.com`                                                                                                                                        |

: Hosts of stores, from the published lists. Not tried in a real session {.caption-top .table}

[tarchive](../results/stores.md) installs with the four hosts above, because rig fetches it from GitHub with git. Source: measurements `environments/hosts.csv`, one computer, 2026-12-26. The key for a bucket is a variable that the agent can read, so make one that reaches only this bucket.

## If hosts cannot be allowed: conda-forge

conda-forge is on the default lists. [pixi](https://pixi.sh) installs R, the packages and Quarto from it. Use the same hooks, with these two files: `setup.sh` in place of rig's, and `pixi.toml` with your packages.

::: {layout-align="left"}

::: {.code-with-filename}

```{.toml .code-overflow-wrap filename="bench/install/pixi_template/pixi.toml"}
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

:::

::: {.code-with-filename}

```{.bash .code-overflow-wrap filename="bench/install/pixi_template/setup.sh"}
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

:::

:::

Run `pixi lock`, add `.pixi/` to `.gitignore`, commit `pixi.toml` and `pixi.lock`, and write `pixi run make` into `AGENTS.md`.

In the imitations with default rules, this took 14 s for Claude and 13 s for a small Copilot sandbox. The price is choice. Of the 480 packages in [this site's table](../reference/packages.md), conda-forge has 452 for R 4.5, some in older versions, and 414 for R 4.6. If yours are missing for 4.6, set `r-base` to `4.5.*`. PROJ from conda-forge [needs a setting](../reference/choose.md#geospatial-work) for spatial work.

## Try it before you rely on it

The [environment check](https://github.com/noamross/r-cloud-pipelines/tree/main/check) copies your last commit into an imitated machine, lets through only the allowed hosts and runs your hooks. It needs Docker, `jq` and `perl`.

```{.bash .code-overflow-wrap}
mkdir -p /tmp/rcheck && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C /tmp/rcheck --strip-components=1 r-cloud-pipelines-main/check
bash /tmp/rcheck/check/check.sh claude-r . "bash setup.sh" "rig run make"
bash /tmp/rcheck/check/check.sh copilot-r . "bash setup.sh" "rig run make"
```

Each prints one line of JSON with `status`, the seconds, and `denied`, the hosts that were refused. Read `denied` also when the run passed. Without Docker, run the [same check as a GitHub workflow](../reference/setup.md#check-your-repository).

It does not show the real image, whether the agent reads `AGENTS.md`, or anything about your account. For `copilot-actions` only the setup command runs, not the hook. On an arm64 computer it tests arm64, but both clouds are x86-64. Only your first real session shows that it works there.

## What to tell the agent {#agents-md}

::: {layout-align="left"}

::: {.code-with-filename}

```{.markdown .code-overflow-wrap filename="templates/pipeline/AGENTS.md"}
# Penguin body mass
A `targets` workflow in R: how fast body mass rises with flipper length, by species.

## Use it
`rig run make` builds what is out of date and writes:
- `output/slopes.parquet`: `species`, `n`, `grams_per_mm`
- `report.html`: the same as a table

If `rig` is missing, run `bash setup.sh` first. Do not edit files or install packages.

## Change it
- Run `bash setup.sh dev` once for devtools, testthat, lintr, `air` and `jarl`.
- Run R as `rig run script.R` or `rig run -e '...'`, so that it uses this project's packages.
- Add a package with `rig proj add <package>`, never `install.packages()`. Commit `rproj.toml` and `rproj.lock`.
- Before you finish: `air format .`, `jarl check .`, `rig run make`.
```

:::

:::

Claude reads it through `CLAUDE.md`, which holds the line `@AGENTS.md`. The two parts match the two jobs of an agent:

* **Use the workflow** to answer a question or to produce a file: one command, where the results are, and the rule to leave the code alone.
* **Change the code:** the developer tools, how to add a package, and the check that shows it is done. Installing the tools, checking the code and running the pipeline took 20 s in the imitation of Claude. When an agent runs testthat, it [prints a compact report](https://testthat.r-lib.org/reference/LlmReporter.html).

Every line costs tokens in every session. The file above has 123 words; its tokens were not measured. Keep it to what the agent [cannot find by reading the repository](https://code.claude.com/docs/en/best-practices#tell-claude-what-it-cant-see): in one study, context files raised the cost of an agent's work by [over 20%](https://arxiv.org/html/2602.11988v3) on average, without a clear gain in the tasks it solved.
