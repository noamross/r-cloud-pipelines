---
name: r-containers
description: "R in containers that a platform starts: Google Cloud Run (services and jobs), AWS Lambda, Cloudflare Containers or any Docker host. Use when somebody asks whether or how an R script, targets pipeline, plumber API or Shiny app can run on one of them, also on a schedule, how much memory or time it gets, or what it costs (these limits changed in 2026, so do not answer from memory); wants a Dockerfile for R; or when an image is huge or slow to build, packages install again after each change, a container is killed or hangs without a message, a Shiny session drops, R crashes while building for linux/amd64 on a Mac, or Lambda cannot write files. Covers small images with rig and portable binaries, order of layers, memory and processors, web apps, jobs, and lambdr. Keywords: R, Docker, Dockerfile, container, rocker, rig, Cloud Run, Lambda, lambdr, Cloudflare Containers, plumber, Shiny, API, job, memory, deploy."
argument-hint: "[path to the repository] [goal]"
---

## Environment

- **With a shell and Docker:** everything below.
- **Without Docker** (claude.ai, some agent sessions): write the files, give the user the commands and read what they paste back. Do not say that an image builds or runs before it did.

## Find out first

In the repository: `Dockerfile`, `rproj.lock`, `renv.lock` or `DESCRIPTION`, how the code is started (script, `_targets.R`, plumber file, `app.R`), packages that need system programs, files the code reads and writes, secrets it needs.

Then ask in one batch, only what the repository does not say: which platform (or which they have an account for), how often it runs and for how long, how many users at once, how much data, and whether the computer that builds is an Apple one.

## Choose

| Situation | What to set up | Page in `references/` |
|---|---|---|
| Any of these | An image: `debian:trixie-slim`, rig, lock file first, code last | `container-images.md` |
| A script or a `{targets}` pipeline | The template `pipeline`; Cloud Run jobs | `container-jobs.md` |
| Data that a job writes and a service reads (a nightly refresh for an app) | One image, a Cloud Run service and a job, a bucket that both mount | `container-jobs.md` |
| A function called for each event | Lambda with lambdr | `container-jobs.md` |
| An API or a Shiny app | The template `app`; Cloud Run or Cloudflare Containers | `container-web-apps.md` |
| Something fails or hangs | Search the error text | `known-failures.md` |

A scheduled script in a repository on GitHub may need no container: GitHub Actions runs it (skills `r-fast-gha` and `r-targets-gha`). Which platform fits which job, with limits and prices: `choosing-where-to-run.md`. How R and packages get onto a machine: `setting-up-r.md`. Which packages work there: `packages-by-platform.md`.

## Steps

1. Make sure there is a lock file: `rig proj init --scan` (or `rig proj renv import`), then set `platforms` under `[tool.rig]` in `rproj.toml` as in `templates/app/rproj.toml`, then `rig proj lock`. See that `rproj.lock` names `aarch64-unknown-linux-gnu` and `x86_64-unknown-linux-gnu`. Keep renv's `.Rprofile` out of the image: it hides the installed packages.
2. Copy the template and put the user's code in (an app that exists: `container-web-apps.md`). See that `rig run` works on their computer, if R is there.
3. Build the image. Change a line of code and build again: the step that installs packages must say `CACHED`.
4. Run it with the memory and processors of the platform (`docker run --memory 1g --memory-swap 1g --cpus 1`), and call it as the platform will. See the answer, or exit code 0.
5. For the platform, give the user the deploy command from the page, say what it uploads, makes public and costs, and say that it was not tried on an account.

## Rules that are often broken

- Do not start from a `rocker` image to save installing: it is larger and takes longer to pull.
- Alpine only if the image must be small and has few packages: Posit's binaries do not load there. Those of rpkgs.com do, with gaps (`references/packages-by-platform.md`, "Alpine").
- R answers one request at a time. Plan workers, and memory for each.
- Too little memory gives no R error.
- Listen on `0.0.0.0` and on `PORT`.
- On an Apple computer, x86-64 images with rig's R do not build. Cloud Run and Cloudflare need x86-64.
- A container keeps no files. Results of a pipeline: skill `targets-cloud-cas`.

## When something goes wrong

| Symptom | Cause | Page |
|---|---|---|
| A server stops answering, no message | Memory | `known-failures.md` |
| Exit code 137 or 255, no text | Memory | `known-failures.md` |
| `callr subprocess failed` | Memory, in a second R process | `container-jobs.md` |
| `exited with code <signal 11>` while building | Rosetta | `container-images.md` |
| `cannot create 'R_TempDir'` | Read-only disk without `/tmp` | `known-failures.md` |
| `g++: not found` while building | The lock has no binaries for this processor | `known-failures.md` |
| `there is no package called` in the running container | The package is not in `rproj.lock`: add it with `rig proj add` and build again | `container-web-apps.md` |

## Guardrails

- Ask before anything that creates or changes something on a platform (`gcloud ... deploy`, `wrangler deploy`, pushing an image), and before pushing to git or starting a workflow.
- Ask before anything becomes public: `--allow-unauthenticated` on Cloud Run, and every `wrangler deploy`, whose address is open to everybody.
- All of these can cost money. Say so.
- Secrets never go into an image, `.Renviron` or the repository. Never print them. Before `gcloud ... --source` or a build with `COPY . .`, check that `.gitignore` or `.gcloudignore`, and `.dockerignore`, name them.
- Remove only the images and containers that you made.
- Do not claim that it works on Cloud Run, Lambda or Cloudflare: these pages were tried with Docker, not on accounts.

## Other skills

- `targets-cloud-cas`: keep the results of a pipeline outside the container.
- `r-fast-gha`: R on GitHub's runners, and how packages get onto a machine.
- `r-webr`: a small R function as WebAssembly in a JavaScript edge worker, without a container.
- `targets-performance`: the pipeline is slow.

## Subagents

| Step | Tier | Effort |
|---|---|---|
| Find entry points, packages and files in the repository | small (haiku) | low |
| Write the Dockerfile from a template, build and test it | mid (sonnet) | medium |
| Review secrets and what is made public | top (opus) | medium |

## Keeping this skill current

Edit it in its source repository, <https://github.com/noamross/r-cloud-pipelines>. When versions change, check: the templates' Debian and rig versions against the page `container-images`; the platform limits in `data/sources/`; whether rig's x86-64 R still crashes under Rosetta; lambdr's `lambda_config()`.
