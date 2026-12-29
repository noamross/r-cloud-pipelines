# Environments

Where it ran, the template's targets pipeline and Quarto report took 9.3 to 29 s from a bare machine. It fails where R's hosts are blocked, on Alpine, in JavaScript runtimes, and in the smallest containers. GitHub's runners are real, and so are Node, Deno and Alpine, which ran in containers on them. The machines of all other platforms are [imitated](../methods.md#real-and-imitated).

## What ran where

::: {layout-align="left"}

::: {.cell-output-display}

| Environment                            | Machine  | Name in the check       | One script                             | targets and Quarto                                    | Developer tools | targets and Quarto, from conda-forge |
| :------------------------------------- | :------- | :---------------------- | -------------------------------------: | ----------------------------------------------------: | --------------: | -----------------------------------: |
| GitHub ubuntu-latest                   | real     | `github`                | 5.0 s                                  | 12 s                                                  | 21 s            | 20 s                                 |
| GitHub ubuntu-slim (1 CPU)             | real     | `github-slim`           | 6.2 s                                  | 29 s                                                  | 48 s            |                                      |
| GitHub ubuntu-24.04-arm                | real     | `github-arm`            | 5.1 s                                  | 9.3 s                                                 | 20 s            |                                      |
| Claude cloud, default network          | imitated | `claude`                | [no]{.no}: hosts blocked               | [no]{.no}: hosts blocked                              |                 | 14 s                                 |
| Claude cloud, R hosts allowed          | imitated | `claude-r`              | 5.8 s                                  | 15 s                                                  | 20 s            |                                      |
| Copilot agent on Actions               | imitated | `copilot-actions`       | 6.2 s                                  | 15 s                                                  | 24 s            |                                      |
| Copilot cloud sandbox, small           | imitated | `copilot-cloud`         | [no]{.no}: hosts blocked               | [no]{.no}: hosts blocked                              |                 | 13 s                                 |
| Copilot cloud sandbox, R hosts allowed | imitated | `copilot-r`             |                                        | [on one computer](../agents/index.md#allow-the-hosts) |                 |                                      |
| Cloudflare Container lite              | imitated | `cloudflare-lite`       | 7.8 s                                  | [no]{.no}: out of memory or CPU time                  |                 |                                      |
| Cloudflare Container basic             | imitated | `cloudflare-basic`      | 5.3 s                                  | 29 s                                                  |                 |                                      |
| Cloudflare Container standard-1        | imitated | `cloudflare-standard-1` | 5.4 s                                  | 19 s                                                  |                 |                                      |
| Cloudflare Container standard-2        | imitated | `cloudflare-standard-2` | 5.4 s                                  | 15 s                                                  |                 |                                      |
| AWS Lambda container (2 GB)            | imitated | `lambda`                | [no]{.no}: only /tmp is writable       | 13 s                                                  |                 |                                      |
| Cloud Run default (1 CPU, 512 MiB)     | imitated | `cloud-run`             | 5.4 s                                  | [2 of 7 runs]{.no}: too little memory                 |                 |                                      |
| webR in Node                           | real     | `webr-node`             | 12 s                                   | [no]{.no}: cannot start R processes                   |                 |                                      |
| webR in Deno                           | real     | `webr-deno`             | 11 s                                   | [no]{.no}: cannot start R processes                   |                 |                                      |
| webR in a Cloudflare Worker            | imitated | `cloudflare-worker`     | 7.9 s                                  | [no]{.no}: cannot start R processes                   |                 |                                      |
| webR in a Supabase Edge Function       | imitated | `supabase-edge`         | 7.3 s                                  | [no]{.no}: out of memory or CPU time                  |                 |                                      |
| Alpine container (musl)                | real     | `alpine`                | [no]{.no}: Posit's binaries need glibc | [no]{.no}: Posit's binaries need glibc                |                 |                                      |

: Time from a bare machine to the finished job in the newest run, or why it fails. Empty: not tried. Imitated: a container on a GitHub runner with the limits and network rules that the platform publishes. Container platforms build their image first, so there most of this time is spent once. Source: GitHub Actions run [51853032752](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51853032752.txt), 2026-12-25; [`environments.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/results/environments.csv). {.caption-top .table}

:::

:::

The jobs are small on purpose: a [script with one package](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/install/script_example), and the [template](setup.md). Use the names in the [workflow that checks your own repository](setup.md#check-your-repository).

## Limits and network rules

::: {layout-align="left"}

::: {.cell-output-display}

| Environment                            | CPUs   | Memory  | Disk    | Network                                               |
| :------------------------------------- | -----: | ------: | ------: | :---------------------------------------------------- |
| Claude cloud, default network          | 4      | 16 GiB  | 30.0 GB | Claude's default list                                 |
| Claude cloud, R hosts allowed          | 4      | 16 GiB  | 30.0 GB | Claude's default list and R's hosts                   |
| Copilot agent on Actions               | 2      | 8 GiB   | not set | open for the setup steps, then Copilot's default list |
| Copilot cloud sandbox, small           | 2      | 8 GiB   | not set | Copilot's default list                                |
| Copilot cloud sandbox, R hosts allowed | 2      | 8 GiB   | not set | Copilot's default list and R's hosts                  |
| Cloudflare Container lite              | 0.0625 | 256 MiB | 2.0 GB  | open                                                  |
| Cloudflare Container basic             | 0.25   | 1 GiB   | 4.0 GB  | open                                                  |
| Cloudflare Container standard-1        | 0.5    | 4 GiB   | 8.0 GB  | open                                                  |
| Cloudflare Container standard-2        | 1      | 6 GiB   | 12.0 GB | open                                                  |
| AWS Lambda container (2 GB)            | 1.16   | 2 GiB   | 10.0 GB | open                                                  |
| Cloud Run default (1 CPU, 512 MiB)     | 1      | 512 MiB | not set | open                                                  |
| webR in Node                           | 2      | 2 GiB   | not set | open                                                  |
| webR in Deno                           | 2      | 2 GiB   | not set | open                                                  |
| webR in a Cloudflare Worker            | 1      | 122 MiB | not set | open                                                  |
| webR in a Supabase Edge Function       | 1      | 256 MiB | not set | open                                                  |
| Alpine container (musl)                | 2      | 4 GiB   | not set | open                                                  |

: The limits and network rules of the imitated machines, as set in [`check/environments.json`](https://github.com/noamross/r-cloud-pipelines/blob/main/check/environments.json). The host lists are beside it. {.caption-top .table}

:::

:::

What the platforms themselves publish is on the page of each: [GitHub's runners](../github/runners.md), [Claude and Copilot](../agents/index.md), [container platforms](../containers/index.md), [web apps in containers](../containers/apps.md) and [JavaScript runtimes](../wasm/index.md).

## NearlyFreeSpeech.NET runs FreeBSD {#nearlyfreespeech}

Portable Linux binaries do not load into R on this web host. Three other ways to get packages worked without root in a test, so it suits a small script that serves or prepares a website, not a pipeline. The host's newest stable software collection has [R 4.6.1](https://2026q4.nfshost.com/) and [Node 24](https://2026q4.nfshost.com/). New production sites start with an older one, which has [R 4.5.2](https://2026q1.nfshost.com/), until you change it. The tests ran in a FreeBSD virtual machine on GitHub Actions, as an ordinary user, not on the service.

::: {layout-align="left"}

::: {.cell-output-display}

| How to get packages                                            | Result                                                              |
| -------------------------------------------------------------- | ------------------------------------------------------------------- |
| Portable Linux binaries in FreeBSD's R                         | [No]{.no}: they need Linux's C library                              |
| FreeBSD's own packages, unpacked into your folder without root | Works, in 41s                                                       |
| Compiling dplyr, readr, httr2 and jsonlite                     | Works, in 280s, with at most 5 minutes of CPU time for each package |
| webR in Node                                                   | Works, in 46s with downloads. It needs 2 GB of memory               |
| rig in FreeBSD's Linux emulation                               | Works, but turning on the emulation needs root                      |

: Source: GitHub Actions run [51824269896](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51824269896.txt), 2026-12-25; [`freebsd.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/results/freebsd.csv). {.caption-top .table}

:::

:::

FreeBSD has 276 of this site's 480 packages. Because the host limits commands to [two to five minutes of CPU time](https://www.nearlyfreespeech.net/help/faq), compile a few packages at a time. It does not [publish its memory limit](https://faq.nearlyfreespeech.net/section/programming/-).
