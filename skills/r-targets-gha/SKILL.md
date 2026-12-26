---
name: r-targets-gha
description: "Run an R {targets} pipeline in GitHub Actions so that each run builds only what is out of date: one runner that restores and saves its store, on a schedule or by hand, or several runners with crew.gha when one is too slow. Use when the user wants a pipeline to run every night or from the Actions page, a workflow rebuilds every target, a job is stopped at the time limit, results or files are lost between runs, extra runners do not start, or a target fails with \"does not exist or has incorrect hash\". Also covers schedules, time limits, concurrency, what runners cost, and tarchive with crew.gha. Keywords: targets, tar_make, GitHub Actions, workflow, schedule, cron, cache, targets store, timeout, concurrency, crew, crew.gha, parallel runners, tarchive."
argument-hint: "[path to the repository] [goal]"
---

## Environment

- **With a shell** (Claude Code, Codex, Positron): write the files, check workflows with `actionlint` if it is installed, run the pipeline locally, and read runs with `gh run view <id> --log` and `gh cache list`.
- **In claude.ai or without a shell**: give the user the complete files and the commands, say where each file goes, and ask them to paste the log and the warnings of the run. Do not claim that a workflow works before they have run it.

## Find out first

Look in the repository:
- `_targets.R`: controller, `repository`, `format = "file"`, reports, targets that fetch from the web, targets that deploy, send or upload.
- Folders and files that targets write outside `_targets/`.
- `rproj.lock`, `renv.lock` or `DESCRIPTION`; `.github/workflows/`; the default branch; whether the repository is public or private (`gh repo view --json visibility,defaultBranchRef`).
- If there is a store: how many targets and how long they take (`tar_meta(fields = seconds)`), and how many could run at once (`tar_manifest()`, branches).

Then ask, in one batch, only what is still open: when it should run; how long a full run takes; whether any data is confidential; whether something should happen with the results (deploy, commit, mail).

## Choose

| Situation | Set up | Page |
|---|---|---|
| Any pipeline, to begin with | one runner that keeps its store: `actions/setup-r`, `actions/targets-store/restore` and `save` | `references/one-runner.md` |
| One runner with several processors is idle but for one | local workers of crew | `references/one-runner.md` |
| Many tasks that can run at once, together more than a few minutes, or over the time limit of a job | several runners with crew.gha | `references/several-runners.md` |
| One long target, or a chain | make the code faster first (skill `targets-performance`, if installed) | |
| Results also for colleagues, laptops or longer than the cache keeps them | another store | `references/keeping-results.md`, `references/tarchive-and-crew-gha.md` |

How R and packages get onto the runner: `references/setting-up-r.md`.

## Steps

1. Run the pipeline on this computer, or read `tar_manifest()`. Ask before running one with side effects. *Worked:* `tar_make()` ends, or the user says that it does.
2. Make the runner able to install: a lock file or `DESCRIPTION` that names `targets` and every package. *Worked:* every `library()` and `::` of the pipeline is listed.
3. Write the workflow from `references/one-runner.md`: `concurrency`, a `timeout-minutes` on the pipeline step below that of the job, `if: always()` on the save, `also` for files outside `_targets/`. Move deployments behind the pipeline. *Worked:* `actionlint` says nothing.
4. For several runners, only if the choice says so: `crew-worker.yml` from `crew.gha::use_crew_gha()` (only this file, if there is a workflow for the pipeline already, whatever its name), the controller, `storage = "main"`, `retrieval = "main"`, `deployment = "main"` on targets that write files or read those of other targets, and in the workflow of the pipeline `actions: write` and `GH_TOKEN`. One workflow per pipeline, not one for each setup. *Worked:* the pipeline runs on this computer (local workers) and `actionlint` says nothing.
5. With the user's yes: commit, push, and get the files **onto the default branch**, or nothing can start them. *Worked:* `gh workflow list` shows them.
6. Start a run, then a second one. *Worked:* the second says `0 built` on its page, or builds only what changed.

## When something goes wrong

| Symptom | Cause | Page |
|---|---|---|
| No button "Run workflow", or the schedule never fires | the file is not on the default branch | `references/one-runner.md` |
| `pipeline.yml exists already` from `use_crew_gha()` | there is a workflow from the one-runner setup: keep it, take only `crew-worker.yml` | `references/several-runners.md` |
| Every run builds everything | store expired, `also` changed or differs, other branch, no save | `references/runs-that-break.md` |
| A scheduled run does nothing, but the data on the web is new | no `cue` on the target that fetches | `references/one-runner.md` |
| `does not exist or has incorrect hash` | a file target ran on an extra runner: `deployment = "main"` | `references/several-runners.md` |
| `Workers on other runners cannot use the files of this one.` | `storage` and `retrieval` are not `"main"` | `references/several-runners.md` |
| Green run, but no extra runners; warnings from crew.gha | no `GH_TOKEN`, no `actions: write`, or `crew-worker.yml` not on the default branch | `references/several-runners.md` |
| Cancelled at the time limit, nothing saved | no `timeout-minutes` on the step, or no `if: always()` | `references/runs-that-break.md` |

## Guardrails

- Ask before: pushing or merging to the default branch, starting a workflow, adding a schedule (it runs from then on without anyone), extra runners in a private repository (each is billed), deleting caches or stores, adding secrets.
- **No confidential data through the default tunnel of crew.gha** (Cloudflare), **nor in the cache or the uploaded files of a public repository**: others can read them (`references/one-runner.md`).
- Do not promise a speed-up: say which numbers were measured, and on what.
- Say what is not tested: Tailscale, macOS and Windows as extra runners, private repositories, runs for pull requests.

## Other skills

- `targets-performance`: the pipeline is slow on any machine.
- `targets-cloud-cas`: results outside one computer, in S3, releases or for publication.
- `r-fast-gha`: only R and packages on runners are slow, package checks.
- `r-containers`: the pipeline runs on Cloud Run, Lambda or Cloudflare instead.

## Subagents

| Step | Tier | Effort |
|---|---|---|
| Find file targets, side effects and written paths in the code | small (haiku) | low |
| Read the logs of runs | small (haiku) | low |
| Write the workflows from the pages | mid (sonnet) | low |

## Keeping this skill current

Edit it in its source repository, <https://github.com/noamross/r-cloud-pipelines>; the pages come from `references/*.qmd` there. Check when versions change: the inputs of `actions/setup-r` and `actions/targets-store`, the workflows that `crew.gha::use_crew_gha()` writes, the limits of the GitHub Actions cache, the arguments of `crew_controller_gha()` and `tar_cas_layered()`.
