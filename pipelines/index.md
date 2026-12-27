# One runner that keeps its results

Run the pipeline in one job and keep its `_targets/` folder in the cache of GitHub Actions. The next run then builds only what is out of date. With up to 477 MB of results and nothing to update, restoring the store, running \{targets\} and checking what to save took 3.9 to 5.7 s. [Setting up R](../github/index.md) comes on top. Start here, and add [more runners](several.md) only if this is too slow.

## The workflow

Save this as `.github/workflows/pipeline.yml` and commit it to the default branch. R and the packages come from `rproj.lock`, `renv.lock` or `DESCRIPTION`.

```{.yaml .code-overflow-wrap}
name: Pipeline
on:
  workflow_dispatch:
  schedule:
    - cron: '17 5 * * *' # every day at 05:17 UTC

permissions:
  contents: read

concurrency: # one run at a time, so that each builds on the results of the last one
  group: targets-${{ github.ref }}

jobs:
  pipeline:
    runs-on: ubuntu-latest
    timeout-minutes: 60 # up to 360
    steps:
      - uses: actions/checkout@v6
      - uses: noamross/r-cloud-pipelines/actions/setup-r@main
      # Quarto reports need Quarto: uses: quarto-dev/quarto-actions/setup@v2
      - uses: noamross/r-cloud-pipelines/actions/targets-store/restore@main
        with:
          also: output # what targets write outside _targets/
      - run: Rscript -e 'targets::tar_make()'
        timeout-minutes: 50 # less than the job has, so that there is time to save
      - uses: noamross/r-cloud-pipelines/actions/targets-store/save@main
        if: always()
        with:
          also: output
      - uses: actions/upload-artifact@v7
        with:
          name: output
          path: output
```

A [ready project](https://github.com/noamross/r-cloud-pipelines/tree/main/templates/pipeline) with such a workflow is there to copy.

| Part                          | Why                                                                                                                                                                                                                                                    |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `concurrency`                 | Two runs at once restore the same store, and the results of one are lost. A run that waits is [replaced by a newer one that waits](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency). |
| `timeout-minutes` on the step | A job that reaches its own limit may not get to the save. After a step reaches its limit, the save still runs.                                                                                                                                         |
| `if: always()` on the save    | Without it, a failed or cancelled run throws away everything that was built before.                                                                                                                                                                    |
| `also`                        | `save` keeps only `_targets/`. List every other file or folder that targets write, the same in both steps, or delete both blocks. A change of `also`, `path` or `name` means that the saved store is not found.                                        |
| `upload-artifact`             | Results for people. The cache cannot be downloaded from the page of the run.                                                                                                                                                                           |

: What the parts of the workflow are for {.caption-top .table}

The `save` step saves nothing if nothing was built or failed. It writes on the page of the run how many targets were built, which failed and which took longest.

## What a second run costs

::: {layout-align="left"}

::: {.cell-output-display}

| Results                      | First run | Nothing changed | Last step changed | First step changed |
| :--------------------------- | --------: | --------------: | ----------------: | -----------------: |
| 20 results of 25 MB          | 8.1 s     | 5.7 s           | 7.8 s             | 8.5 s              |
| 300 of 10 kB and 10 of 25 MB | 5.7 s     | 4.5 s           | 8.5 s             | 7.7 s              |
| 500 of 10 kB and 1 of 25 MB  | 4.3 s     | 3.9 s           | 3.6 s             | 7.6 s              |

: Time to restore the store, run the pipeline and save the store, on `ubuntu-latest`. The targets take almost no time. One run of each. Source: measurements `stores/keep.csv`, GitHub Actions, 2026-12-25. {.caption-top .table}

:::

:::

Public repositories [pay nothing for standard runners](https://docs.github.com/en/billing/concepts/product-billing/github-actions). A private one is billed for each job by the minute, also for a run with nothing to do: see [Runners and minutes](../github/runners.md).

On a runner with several processors, local workers of \{crew\} may be enough. They [pay only for slow targets](several.md#when).

## The store can expire

GitHub deletes cache entries that were not used for [7 days](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits), and a repository has [10 GB of cache](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits) in all. A pipeline that runs less often starts from nothing. Run it more often (a run with nothing to do still uses the entry), or [keep the results elsewhere](../results/index.md).

## Schedules

* A schedule [counts only on the default branch](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule).
* Runs can be [late or dropped](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule), mostly at the start of an hour. Choose an odd minute.
* A public repository without activity gets its [schedules switched off](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule).
* \{targets\} does not know that data on the web has changed. The scheduled run then does nothing, without an error. Give the target that fetches the data `cue = tar_cue(mode = "always")`: it runs every time, and what follows runs only if its value changed.

```{.r .code-overflow-wrap}
list(
  tar_target(raw, fetch_data(), cue = tar_cue(mode = "always")),
  tar_target(model, fit_model(raw))
)
```

## After a run that failed or was cancelled

The next run goes on from what was saved. In tests with [crew.gha](several.md) and a pipeline of 50 targets, the run after a [cancelled one](https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md) built 28, and the run after one that reached a [time limit](https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md) built 25. All [ways in which a run broke](several.md#breaks) are in one table.

If a run builds everything again, look at the step `restore` in its log and at `gh cache list --key targets--`:

| Cause                                                                    | How to tell                                                           | Repair                                                  |
| ------------------------------------------------------------------------ | --------------------------------------------------------------------- | ------------------------------------------------------- |
| The entry expired, or the repository has too much in its cache           | no entry of this name                                                 | run more often, or [another store](../results/index.md) |
| `also`, `path` or `name` changed, or differ between `restore` and `save` | there are entries, but `restore` finds none                           | the same values in both                                 |
| Another branch                                                           | the entry belongs to a branch that is not this one or the default one | run on the default branch first                         |
| The last run did not save                                                | the step `save` is missing, skipped or failed                         | `if: always()`, a time limit on the pipeline step       |
| Only some targets run each time                                          | they write files that are not in `also`                               | add them to `also`                                      |

: Why a run builds everything again {.caption-top .table}

A new branch starts with the store of the default branch, and [its saves are not seen there](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching).

## Keep deployments out of the pipeline

A target that uploads or sends something is skipped when its input did not change, and runs again when the store is lost. Put a step after `save` instead, and make it safe to repeat. Do not let it depend only on the output `saved` of the `save` step: after a deployment that failed, the next run builds nothing and would skip it.

```{.yaml .code-overflow-wrap}
      - run: Rscript deploy.R # safe to repeat
        if: github.ref == 'refs/heads/main'
```

## Who can read the results

In a public repository, anybody with a GitHub account can [download the uploaded output](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/download-workflow-artifacts), and whoever can open a pull request can [read the saved store](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching). Neither may hold confidential data or secrets, also not in the value of a target.
