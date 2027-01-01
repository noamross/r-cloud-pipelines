---
name: r-fast-gha
description: "Get R and packages onto GitHub Actions runners in seconds, pick the right runner, spend fewer billed minutes, and run R CMD check on several systems. Use when a workflow takes minutes to set up R or install packages, when a repository needs CI, a scheduled R script or a package check, when Actions minutes run out or jobs queue, when moving from r-lib/actions, or when installs fail on Windows, Alpine, R-devel or without Quarto. Covers actions/setup-r (rig, rproj.lock, renv.lock, DESCRIPTION), a reusable check workflow, prebuilt images and caches, and conda-forge with pixi. Keywords: GitHub Actions, CI, R CMD check, setup-r, r-lib/actions, rig, renv, pak, runner, ubuntu-slim, arm64, billed minutes, cron, cache."
argument-hint: "[path to the repository] [goal, e.g. 'faster checks' or 'cut billed minutes']"
---

## Environment

- **With a shell** (Claude Code, Codex, Positron Assistant): read the repository, edit workflows, run `actionlint` if it is there, read old runs with `gh run list` and `gh run view`.
- **claude.ai or without a shell:** ask for the workflow files, the output of the file list and a log of a slow run. Give complete files to commit, and say how to see on GitHub that they worked.

Do not invent timings or log lines. The measurements in the pages are from other repositories on their dates.

## Find out first

In the repository:

- `.github/workflows/`: which actions set up R, which events start jobs, which `runs-on`, how many jobs.
- `rproj.lock`, `rproj.toml`, `renv.lock`, `DESCRIPTION` (with `Remotes:` or `Config/Needs`), `src/`, `.qmd` and `.Rmd` files, `setup.sh`.
- Package, pipeline or script.
- From `gh run view <id>`: which step takes the time.

Then ask in one batch what the files do not say: public or private repository (`gh repo view --json visibility`), what must be checked (systems, R versions), and whether the goal is waiting time or cost.

## Choose

| Situation | Set up | Page |
|---|---|---|
| A job needs R and packages | the step `actions/setup-r` | `references/setting-up-r.md` |
| A package needs checks | the reusable workflow `r-check.yml` | `references/package-checks.md` |
| Checks with other systems or private dependencies | `setup-r` and `check-package` in your own workflow | `references/package-checks.md` |
| The repository uses `r-lib/actions` | change it step by step, or keep it | `references/from-r-lib-actions.md` |
| Minutes, price, queue, which runner, schedules | | `references/runners-minutes.md` |
| R outside Actions, Alpine, R-devel, system libraries, Quarto, images, blocked hosts | | `references/setting-up-r.md` |

The least that runs R on a runner:

```yaml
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
      - run: Rscript script.R
```

## What is easy to get wrong

- rig projects and `rproj.lock` are new (September 2026). Run `rig proj --help` instead of relying on memory.
- With `r-version` set, lock files are ignored and packages come from `DESCRIPTION`.
- `setup-r` caches only the packages that it had to compile. Do not add `actions/cache` for R or its library: that saves a few seconds at most and has to be kept up to date.
- `setup-r` installs neither Quarto nor Pandoc. `r-lib/actions/setup-r-dependencies` does, so a changed workflow may need a step for each.
- In the check workflow, a ready pull request runs all five checks, a draft from the same repository none. Warnings fail, notes do not.
- Private repositories get smaller runners than public ones and pay per started minute and job: many short jobs cost more than one. Public repositories pay nothing on standard runners.
- `ubuntu-slim` is cheapest per minute, but the same work takes longer.
- Schedules run only from the default branch.
- An account runs a limited number of jobs at once, across all repositories.

## Steps

1. Note how long the old run takes, per job (`gh run view <id>`). Done when you have the numbers, or know that there is no run yet.
2. Change setup first, then the check, then triggers and runners, on a branch. Done when `actionlint` says nothing.
3. Give every job `timeout-minutes` and `permissions: contents: read` unless it writes. Done when each job has both.
4. After the user's yes, push and open a pull request. Done when the run is green and `gh run view` shows the setup step taking seconds. A schedule or `workflow_dispatch` works only once the file is on the default branch.
5. Compare versions of R and packages and the check status with the old run. Report the differences.

## When something goes wrong

| Symptom | Cause | Page |
|---|---|---|
| `has rproj.toml and no rproj.lock` | the lock file is not committed | `references/setting-up-r.md` |
| `r-version takes the packages from DESCRIPTION, and ... has none` | `r-version` with a project that only has a lock file | `references/setting-up-r.md` |
| A package is missing although it is in the lock file | `r-version` is set | `references/setting-up-r.md` |
| `Error loading shared library libstdc++.so.6`, `symbol not found` | Alpine container | `references/setting-up-r.md` |
| A compiler or `make` error on Windows | Rtools is missing | `references/setting-up-r.md` |
| Vignettes or reports fail: Quarto or Pandoc not found | neither is installed | `references/setting-up-r.md` |
| A scheduled workflow never runs | not on the default branch, or switched off | `references/runners-minutes.md` |
| Jobs stay queued | the limit of jobs at once | `references/runners-minutes.md` |
| Marking a pull request ready starts nothing | the type `ready_for_review` is missing | `references/package-checks.md` |

More error texts: `references/known-failures.md`. Whether a package works on a system: `references/packages-by-platform.md`. Jobs that do not fit a runner (time, memory, disk): `references/choosing-where-to-run.md`.

## Guardrails

- Ask before you push, open pull requests, start workflows or change what runs on a schedule. A push can start paid jobs.
- Ask before larger runners, macOS or Windows jobs in a private repository: they cost more.
- Secrets go into GitHub's secrets by the user. Do not print them, and do not put them in workflow files. A project's `.Renviron` can hold keys: read `references/setting-up-r.md` ("Traps") before you commit it.
- The actions are still beta: their tag `v0` moves to newer releases, which may change something. Tell the user. In a job with secrets or write permission, put a commit SHA in place of `v0`.
- Do not delete caches, artifacts or workflows without a yes.
- Do not remove a check or a system to make a run faster without saying so.
- Do not promise the measured times for the user's repository.

## Other skills

- A `targets` pipeline in Actions, keeping its results, several runners: `r-targets-gha`.
- A pipeline that is slow on any machine: `targets-performance`.
- Results kept outside Actions: `targets-cloud-cas`.
- Claude or Copilot cloud sessions, and where to run which job: `r-cloud-agents`.
- Containers on Cloud Run, Lambda or Cloudflare: `r-containers`.
- R as WebAssembly: `r-webr`.

## Subagents

| Step | Tier | Effort |
|---|---|---|
| Read workflows and logs of old runs | small (haiku) | low |
| Change workflow files from a written plan | mid (sonnet) | low |
| Choose runners, triggers and what to check | main session | |
| Review of the changed workflows | mid (sonnet) | medium |

## Keeping this skill current

Edit it in its source repository, <https://github.com/noamross/r-cloud-pipelines>. When versions change, check: rig's version and commands (`actions/setup-r/setup.sh`), the inputs of the two actions and of `r-check.yml`, GitHub's runner labels, sizes and prices, the limit of jobs at once, and the release that the tag `v0` names.
