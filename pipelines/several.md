# Several runners for one pipeline

Extra runners help when **many tasks can run at the same time and together take more than a few minutes**. In a test of [crew.gha](https://github.com/noamross/crew.gha), our R package for this, 48 tasks of 20 s took 242 s on one runner and 94 s with three more, [2.6 times as fast](https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md). They save time, not billed minutes. They do not help with one long target, a chain of targets or a short pipeline.

## Set it up

crew.gha starts runners while tasks wait and lets them go when there is nothing left. It is young and not on CRAN. On your own computer the same code uses local workers.

1.  On your computer, write the two workflows:

    ```{.r .code-overflow-wrap}
    # pak::pak("noamross/crew.gha")
    crew.gha::use_crew_gha()
    ```

2.  Set the controller:

    ```{.r .code-overflow-wrap}
    # _targets.R
    library(targets)
    tar_option_set(
      controller = crew.gha::crew_controller_gha(workers = 16),
      storage = "main",
      retrieval = "main"
    )
    ```

3.  Add crew.gha to what the runners install. With an `rproj.lock`:

    ```{.sh .code-overflow-wrap}
    rig proj add noamross/crew.gha
    ```

    With an `renv.lock`, install the package and run `renv::snapshot()`. Without a lock file, add `crew.gha` to `Imports:` and `noamross/crew.gha` to `Remotes:` in `DESCRIPTION`. If there is a lock file, `DESCRIPTION` is not read.

4.  Commit both files to the default branch, because GitHub [starts a workflow by hand](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflow_dispatch) only if its file is there. Start "Pipeline" on the page "Actions".

**If you have a workflow for the pipeline already**, do not add a second one: two of them can run at once, and the results of one are lost. Write into an empty folder with `use_crew_gha(path = "new-workflows")`, copy only `crew-worker.yml` into `.github/workflows/`, and add these lines to your own workflow:

| Lines                                                                   | Without them                              |
| ----------------------------------------------------------------------- | ----------------------------------------- |
| `permissions:` with `actions: write` beside `contents: read`            | GitHub refuses to start the extra runners |
| `env: GH_TOKEN: ${{ github.token }}` on the step that runs `tar_make()` | no extra runners, with a warning          |
| `timeout-minutes` on that step, `if: always()` on the save              | results are lost at the time limit        |

: What the workflow of the pipeline needs {.caption-top .table}

Without the first or the second, the pipeline ends well and is only slow, so read the warnings of the run. The written workflow keeps only `_targets/` and has no schedule: see [One runner](index.md) for `also` and `schedule`.

## What a pipeline has to change

* **Results go through the runner of the pipeline.** Set `storage = "main"` and `retrieval = "main"`, because the other runners do not share its disk. A store that all runners reach, such as one of [tarchive](../results/stores.md), is the other way.

* **Targets that write or read files need `deployment = "main"`**, also reports. A file written on another runner is lost, and `tar_make()` stops after about a minute with "does not exist or has incorrect hash". It does not happen on your computer. Targets that only name a file of the repository need nothing.

  ```{.r .code-overflow-wrap}
  tar_target(plot_file, save_plot(model), format = "file", deployment = "main")
  tarchetypes::tar_quarto(report, "report.qmd", deployment = "main")
  ```

* **Keep large branches a list** (`iteration = "list"`). In [two](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51848192062.txt) [early tests](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51848881088.txt), one step merged up to 500 MB of results into one vector, and GitHub shut the runner down, probably for lack of memory.

* **Lock the packages**, so that all runners have the same versions.

* **Environment variables and secrets of the pipeline step are not on the extra runners**, and neither are system tools that further steps install. Put what tasks need into `crew-worker.yml`:

  ```{.yaml .code-overflow-wrap}
      - uses: noamross/crew.gha/worker@main
        env:
          API_KEY: ${{ secrets.API_KEY }}
  ```

* **Set `OMP_NUM_THREADS: 1`** on the step, as the written workflow does. With four R processes, model fits and matrix algebra then ran 10.2 times as fast on `ubuntu-latest` and 1.6 times on `ubuntu-24.04-arm`, so it changes what an extra runner is worth. Which processors are fast and what minutes cost is on [Runners and minutes](../github/runners.md).

`workers` is the largest number at once, on all runners together. Only whole runners are added. `local` and `processes` are the workers on the first runner and on each extra one, by default one per processor.

## When extra workers pay {#when}

A worker needs time to start, and a runner much more. They pay when the tasks take much longer than that.

* **Small pipeline: no gain.** A test pipeline that ran once in 8.8 to 37 s with one worker took 0.85 to 1.43 times as long with three crew workers on the same runner: no faster in 4 of 6 combinations of runner and Quarto version. Source: GitHub Actions run [51825045721](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51825045721.txt), 2026-12-25; [`workflows.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/results/workflows.csv).
* **Many tasks of some seconds: large gain.** A pipeline of 97 tasks, 6:22 min on one runner, was 2.8 times as fast with three more runners, in the table below.

## Speed and cost

These runs and the chart were made with an earlier version of the method: crew's launcher for Slurm clusters, with a script that started runners in place of Slurm's `sbatch`. crew.gha does the same work now and has [live runs of its own](https://github.com/noamross/crew.gha/blob/main/docs/architecture.md). Use crew.gha.

::: {layout-align="left"}

::: {.cell-output-display}

| Setup                                                                                                                                         | R workers | Pipeline (min:s) | Runner minutes | Minutes billed | Processor time used |
| :-------------------------------------------------------------------------------------------------------------------------------------------- | --------: | ---------------: | -------------: | -------------: | ------------------: |
| [One runner](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51850938793.txt)                                  | 4         | 6:22             | 6.5            | 7              | 90%                 |
| [Three more, fixed pool](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51850989033.txt)                      | 16        | 2:07             | 9.2            | 12             | 66%                 |
| [Three more on demand, stop after 120 s idle](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51851160512.txt) | 16        | 2:17             | 8.8            | 12             | 66%                 |
| [Three more on demand, stop after 15 s idle](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51851113051.txt)  | 16        | 2:38             | 9.1            | 12             | 66%                 |
| [Three more on demand, plain mirai script](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51851285445.txt)    | 16        | 2:13             | 9.0            | 12             | 65%                 |
| [Three more on demand, all `ubuntu-latest`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51851514456.txt)   | 16        | 2:30             | 9.8            | 12             | 68%                 |
| [Twelve `ubuntu-slim` on demand](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51851689256.txt)              | 16        | 3:15             | 39.8           | 52             | 59%                 |

: The same 97 tasks in seven setups: 48 of 15 s, one of 30 s, then 48 of 15 s again. One run each, on `ubuntu-24.04-arm` unless stated. Each job is billed in whole minutes; public repositories pay nothing. Processor time used is the time spent on tasks as a share of all processor time of the runners. Source: measurements `runners/pipeline_runs.csv`, GitHub Actions, 2026-12-25. {.caption-top .table}

:::

:::

::: {#fig-timeline}

::: {layout-align="left"}

::: {.cell-output-display}

![](several_files/figure-html/fig-timeline-1.svg){fig-alt="Timeline in three panels. On one runner, four rows of tasks fill more than six minutes. With a fixed pool, sixteen rows finish in about two minutes, and most rows are empty in the middle while a single task runs. On demand, the twelve rows of the extra runners begin later than the four of the main runner."}

:::

:::

Figure 1: When each R worker had work, in three setups. Each row is one worker, each bar one task, and a grey band shows how long a runner was paid for. Source: measurements `runners/pipeline_tasks.csv`, GitHub Actions, 2026-12-25.

:::

* **Extra runners arrive about half a minute late.** With crew.gha, their first tasks began [31 to 36 s](https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md) after the first task of the pipeline. In the earlier version, a runner had its first task 16 s after it was asked for (median): GitHub started the job after 7 to 9 s, and the rest was R, the packages and the tunnel.
* **Runners that stop too soon cost time.** With a limit of 15 s without tasks, the extra runners stopped during the single task of 30 s and had to be started again. The pipeline took 21 s longer than with 120 s, for the same billed minutes.
* **The limit is `seconds_idle`, 60 s by default.** Where minutes cost money, take 30 to 60 s: in a [simple model](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/runners/idle_model.R) with the start times of the earlier version, that is never more than 0.9 billed minutes per runner worse than the best choice, and five minutes can be 4.8 worse. In a public repository, take a long limit.
* **Twelve `ubuntu-slim` runners were slower** than three arm runners with as many processors.

## Three ways to arrange it

|                                  | One runner                            | Fixed pool                             | On demand                                  |
| -------------------------------- | ------------------------------------- | -------------------------------------- | ------------------------------------------ |
| Extra runners                    | none                                  | a job matrix in the same workflow      | started by the pipeline while tasks wait   |
| Suits                            | short pipelines, few outdated targets | many tasks at once nearly all the time | work that varies, or is often up to date   |
| When nothing is outdated         | cheap                                 | all runners start for nothing          | no extra runner starts                     |
| When extra runners are cancelled |                                       | the pool stays smaller                 | crew starts new ones, plain mirai does not |
| Token permission                 | read                                  | read                                   | `actions: write`                           |
| Logs of the workers              | in the run                            | in the run                             | in separate runs                           |

: Three setups for the same pipeline code. crew.gha does on demand; the fixed pool was only tried {.caption-top .table}

With crew, on demand took 11 s to 31 s longer than the fixed pool here. With an up-to-date store it started no extra runner, and [the whole job](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51854838462.txt) took 15 s.

A job matrix does not put runners closer together: two runners of the same matrix were in the same region in 11% of 724 pairs, other runners with the same label in 11% of 19306 pairs.

## How it works

1.  While tasks wait, crew asks its launcher for workers. The launcher of crew.gha starts them on the first runner while there is room.
2.  For more, a script beside the pipeline opens a [tunnel](tunnels.md), once, and starts `crew-worker.yml` with the address and the commit.
3.  Each extra runner checks out that commit, installs R and the packages, and starts workers that connect through the tunnel. To them it is a local port.
4.  Results go back to the first runner, so there is nothing to merge at the end. A worker without work stops, and a runner without workers ends.

## Large results

All results pass through the runner of the pipeline. If all runners reach a store, the workers read and write there instead. Two small comparisons did not show that this is worth the trouble at 10 MB per result:

* With crew.gha, a run with 48 results of 10 MB took 112 s through the tunnel. With a store it took [107 s](https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md), and in that time it also built one more target for each result, which read it. One run each.
* In the earlier test, the target that needed all results started 3.7 s after the last was done with the tunnel, and 25 s after with the cache as the store.

For larger data, give all workers the input files through the cache or an artifact, keep tables as Parquet and [read only the parts that you need](https://duckdb.org/docs/2.0/core_extensions/httpfs/https) with DuckDB, or [keep large targets in a store](../results/index.md). Using the disk of the first runner as a network disk was not tested and is not recommended.

## When something breaks {#breaks}

::: {layout-align="left"}

::: {.cell-output-display}

| What happened                                                                                                                              | What followed                                                                                                                                                                                                                                                                                                                               |
| ------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Extra runners were cancelled                                                                                                               | With crew, their tasks ran again elsewhere and new runners started. All 97 tasks finished in 2:56 min                                                                                                                                                                                                                                       |
| The same with a plain mirai script                                                                                                         | The script sent the lost tasks again, but no new runners started. The first runner finished alone, in 4:47 min                                                                                                                                                                                                                              |
| The whole run was cancelled                                                                                                                | The store was saved, and the extra runners stopped 4.0 s after the first one. The next run did only the other 49 tasks                                                                                                                                                                                                                      |
| The pipeline step reached its time limit                                                                                                   | The store was saved, and the next run did the other 49 tasks                                                                                                                                                                                                                                                                                |
| The next run started before the store was saved                                                                                            | It found no store and did all 97 tasks again. A `concurrency` group prevents this                                                                                                                                                                                                                                                           |
| Another test used up the upload quota of the cache                                                                                         | The store of [two](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51848897382.txt) [runs](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51849746323.txt) was not saved, although the step stayed green. Our `save` step now checks that the entry exists, and fails if not |
| A worker process was killed                                                                                                                | Noticed after 10 ms, on one computer                                                                                                                                                                                                                                                                                                        |
| A runner vanished without closing its connections                                                                                          | With Cloudflare's tunnel the first runner still waited after 10 minutes. The pipeline step needs a time limit, and the next run continues from the store                                                                                                                                                                                    |
| A new address of the tunnel [never worked](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51854191834.txt) | The setup waited without end. crew.gha opens another tunnel after 30 s                                                                                                                                                                                                                                                                      |
| The account already ran as many jobs as it may                                                                                             | The extra runners came 29 to 87 s after the request                                                                                                                                                                                                                                                                                         |

: Failures, most of them on purpose, in the earlier version of the method, one run or test each. Source: measurements `runners/pipeline_runs.csv`, GitHub Actions, 2026-12-25. Source: measurements `runners/silence.csv`, GitHub Actions, 2026-12-25. Source: measurements `runners/local_checks.csv`, one computer, 2026-12-25. {.caption-top .table}

:::

:::

crew.gha was tried too: after its extra runners were cancelled, [new ones started and all targets were built](https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md). A pipeline [continues from the saved store](index.md) after a cancelled run or a time limit.

## Logs

\{targets\} reports its progress in the log of the first runner, whichever runner does the work. The extra runners are workflow runs of their own, named "Extra runners for run" and the number of the first run. The `save` step of the store writes built and failed targets and their times on the page of the run.

## Limits

::: {layout-align="left"}

::: {.cell-output-display}

| Limit                                              | Value                                                                                                                                                                                     |
| -------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Jobs at once, whole account                        | [20](https://docs.github.com/en/actions/reference/limits#job-concurrency-limits-for-github-hosted-runners) (Free), 40 (Pro), 60 (Team)                                                    |
| Length of a job                                    | [6 hours](https://docs.github.com/en/actions/reference/limits#existing-system-limits), 15 minutes on `ubuntu-slim`                                                                        |
| Memory and disk of a runner                        | [16 GB](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories) and 14 GB; 8 and 14 GB in a private repository |
| Requests at once through a Cloudflare quick tunnel | [200](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/do-more-with-tunnels/trycloudflare/)                                                         |
| Most R workers tested together                     | 16                                                                                                                                                                                        |

: Limits that matter for a pool of runners {.caption-top .table}

:::

:::

* GitHub's terms allow Actions only for work [related to the software project of the repository](https://docs.github.com/en/site-policy/github-terms/github-terms-for-additional-products-and-features#actions). Large computations for their own sake are a risk.
* Pull requests from forks get [a token that can only read](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflows-in-forked-repositories), so they cannot start runners.
* In a private repository a runner has 2 processors instead of 4, and every extra one is billed.
* All results pass through the first runner, so its memory and the tunnel limit large data. Many small tasks are limited by the number of jobs: 20 jobs give at most 80 workers.

## Same results, and upkeep

* R and package versions are the same on every runner, and \{targets\} gives each target a seed made from its name, so the number of runners does not change results. A plain mirai script must set seeds itself. Processors differ, and arm and x64 can differ in the last digits: keep one store for each. Results of different processors were not compared.
* The upkeep is a free tunnel service and our two young packages. crew.gha is its own launcher for crew. The store in the cache with one entry per target, in [tarchive](../results/stores.md), relies on a GitHub interface that is not documented for this use. The plain cache folder of [one runner](index.md) depends on none of these.

## Not tested

More than 16 workers, private repositories, extra runners on macOS or Windows (they need Linux, or `cloudflared` installed before), Tailscale, and S3 storage with several runners.
