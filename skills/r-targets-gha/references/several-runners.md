# Several runners

**When this matters.** One runner is too slow, or the job would reach the time limit of 6 hours.[^1] Our R package [crew.gha](https://github.com/noamross/crew.gha) starts more runners while tasks wait and lets them go when there is nothing left. It is young (not on CRAN).

## Does it pay?

It helps if there are **many tasks that can run at the same time, and together they take more than a few minutes**. It does not help with one long target, with a chain of targets, or with a short pipeline: an extra runner starts a job, installs R and the packages and connects before its first task.

- In a test of the same method before crew.gha existed, an extra runner had its first task 16 to 18 s after it was asked for. Source: measurements `runners/pipeline_tasks.csv`, GitHub Actions, 2026-12-25.
- With crew.gha, 48 tasks of 20 s took 242 s on one runner and 94 s with three more on demand.[^2] The first tasks of the extra runners began 31 to 36 s after the first one of the pipeline.
- It saves time, not minutes: 7 billed minutes on one runner, 12 with three more, for the same tasks, in that earlier test. Source: measurements `runners/pipeline_runs.csv`, GitHub Actions, 2026-12-25.

Extra runners are free in public repositories.[^3] In a private one each is billed by the minute (0.006 USD per minute for Linux x64),[^4] has 2 processors instead of 4,[^5] and counts against the included minutes. Ask the user before the first run there.

The jobs that run at once are limited per account, over all repositories: 20 with a free plan, 40 with Pro, 60 with Team.[^6] Beyond that the runners wait.

## Set it up

1.  Install crew.gha on your computer and write the two workflows:

``` r
# pak::pak("noamross/crew.gha")
crew.gha::use_crew_gha()
```

**If the repository has a workflow for the pipeline already**, for example from `one-runner.md`, do not add a second one. If yours is called `pipeline.yml`, the function stops with an error and writes nothing; do not use `overwrite = TRUE`, because your schedule, `also` and other steps would be gone. If it has another name, the function would write `pipeline.yml` beside it. In both cases write into an empty folder, copy only `crew-worker.yml` from there into `.github/workflows/`, and delete the folder:

``` r
crew.gha::use_crew_gha(path = "new-workflows")
```

2.  Set the controller in `_targets.R`. On your computer the same code uses local workers only.

``` r
library(targets)
tar_option_set(
  controller = crew.gha::crew_controller_gha(workers = 16),
  storage = "main",
  retrieval = "main"
)
```

3.  Add crew.gha to what the runners install. All of them install the same:

```dcf
Package: pipeline
Version: 0.0.1
Imports:
    crew.gha,
    targets
Remotes: noamross/crew.gha
```

``` sh
# instead, with a lock file: rig proj add noamross/crew.gha
# or with renv: Rscript -e 'renv::install("noamross/crew.gha"); renv::snapshot()'
```

4.  Change the workflow of the pipeline. Your own one needs the lines of the table below. The one that `use_crew_gha()` writes can only be started by hand and keeps only `_targets/`: add `schedule:` and `also:` as in `one-runner.md`. **Keep one workflow for the pipeline.** The written one has another `concurrency` group (`pipeline-...`) than that of `one-runner.md` (`targets-...`) but the same saved store. Two such workflows can run at once, and the results of one are lost.

5.  Commit both files **to the default branch**. GitHub starts a workflow by hand, and crew.gha can start `crew-worker.yml`, only if the file is there.[^7] Then start "Pipeline" on the page "Actions". The page of the run links the extra runners.

What the workflow of the pipeline needs:

| Lines | Without them |
|----|----|
| `permissions:` with `actions: write` beside `contents: read` | GitHub refuses to start the extra runners |
| `env: GH_TOKEN: ${{ github.token }}` on the step that runs `tar_make()` | no extra runners, with a warning |
| `timeout-minutes` on that step, `if: always()` on the save | results lost at the time limit |

**Without the first or the second, the pipeline ends well and is only slow**, as it is if `crew-worker.yml` is not on the default branch. Read the warnings of the run. Never give `crew-worker.yml` the `concurrency` group of the pipeline: its runners would wait for the pipeline to end.

## Files: `deployment = "main"`

Every runner has a disk of its own, with a checkout of your repository. **Every target that writes a file, also a report, and every target that reads a file which another target made, needs `deployment = "main"`.** It then runs on the runner of the pipeline. Targets that only name a file of the repository need nothing.

``` r
tar_target(plot_file, save_plot(model), format = "file", deployment = "main")
tarchetypes::tar_quarto(report, "report.qmd", deployment = "main")
```

It looks like this, about a minute after the target was built:

    Error hashing output: timed out after retrying for ... seconds. Path plot.txt does not exist or has incorrect hash. File sync timed out.

It does not happen on your computer, where all workers share one disk. Look for `format = "file"`, `tar_quarto()`, `tar_render()` and paths in commands before the first run.

`storage = "main"` and `retrieval = "main"` send every result through the runner of the pipeline. Without them crew.gha stops with `Workers on other runners cannot use the files of this one.` For large results a store that all runners reach is the other way (`tarchive-and-crew-gha.md`).

## Sizes

- `workers` is the largest number at once, on all runners together. Only whole runners are added.
- `local` and `processes` are the workers on the runner of the pipeline and on each extra one; both default to the number of processors.
- `seconds_idle` (default 60) is how long a worker without a task stays. Longer is better in public repositories; in private ones every idle minute is paid.
- Set `OMP_NUM_THREADS: 1` on the step, as the written workflow does. With four R processes on `ubuntu-latest`, model fits and matrix algebra were 10x as fast as without it. Source: measurements `runners/cpu.csv`, GitHub Actions, 2026-12-25.

## What differs on an extra runner

- **Environment variables and secrets of the step that runs the pipeline are not on the extra runners.** The same holds for further steps that install system tools. Put what tasks need into `crew-worker.yml` as well, and only that:

``` yaml
      - uses: noamross/crew.gha/worker@main
        env:
          API_KEY: ${{ secrets.API_KEY }}
```

- Random numbers do not differ: {targets} gives each target a seed made from its name, on any number of runners.
- The network does not differ for {targets}: a task reaches the internet from its runner as it would from the first one.
- Processors differ between runners, and arm and x64 can differ in the last digits (not compared here).

## Trust

The default connection is a free quick tunnel of Cloudflare, offered for testing.[^8] Traffic is encrypted from one R process to the other, and the address does not appear in the logs, but whoever got hold of it could join while the pipeline runs, would be given tasks, and could send back objects that run code. **Do not use it for confidential data**, and not if a secret is part of a target's code or value. `connect = "tailscale"` uses a private network instead; it has not been tested on GitHub.

## Not tested

Tailscale, macOS and Windows as extra runners (the runners need Linux, or `cloudflared` installed before), private repositories, runs for pull requests, more than 16 workers. A pull request from a fork gets a token that can only read,[^9] so it cannot start runners.

[^1]: Source: <https://docs.github.com/en/actions/reference/limits#existing-system-limits> (retrieved 2026-12-25; Each job in a workflow can run for up to 6 hours of execution time.).

[^2]: Source: <https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md> (retrieved 2026-12-26; \| on demand \| \[51897121423\](https://github.com/noamross/crew.gha/actions/runs/51897121423) \| 50 \| 0 \| 94 \| three more runners, their first tasks after 31 to 36 s \|).

[^3]: Source: <https://docs.github.com/en/billing/concepts/product-billing/github-actions> (retrieved 2026-12-25; Standard GitHub-hosted runners in public repositories.).

[^4]: Source: <https://docs.github.com/en/billing/reference/actions-runner-pricing> (retrieved 2026-12-25; Linux 2-core (x64) actions_linux \$0.006).

[^5]: Source: <https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for--private-repositories> (retrieved 2026-12-25; Linux 2 8 GB 14 GB x64 ubuntu-latest).

[^6]: Source: <https://docs.github.com/en/actions/reference/limits#job-concurrency-limits-for-github-hosted-runners> (retrieved 2026-12-25; Standard GitHub-hosted runner Free 20 5 Not applicable).

[^7]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflow_dispatch> (retrieved 2026-12-25; This event will only trigger a workflow run if the workflow file exists on the default branch.).

[^8]: Source: <https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/do-more-with-tunnels/trycloudflare/> (retrieved 2026-12-25; Quick Tunnels are for testing and development.).

[^9]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflows-in-forked-repositories> (retrieved 2026-12-25; The `GITHUB_TOKEN` has read-only permissions in pull requests from forked repositories.).
