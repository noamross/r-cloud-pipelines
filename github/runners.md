# Runners and minutes

**Use `ubuntu-latest`. A public repository [pays nothing](https://docs.github.com/en/billing/concepts/product-billing/github-actions) for standard runners.** In a private one, work that keeps processors busy is usually a little cheaper on `ubuntu-24.04-arm`: by an estimate from 3 runs, \$0.044 for 10,000 tasks of model fitting, against \$0.050 on `ubuntu-latest` (medians). It [depends on the processor that you get](#processors).

| Job                                                 | `runs-on`                                                                    |
| --------------------------------------------------- | ---------------------------------------------------------------------------- |
| Most things                                         | `ubuntu-latest`                                                              |
| Private repository, work that keeps processors busy | `ubuntu-24.04-arm`. x64 and arm can differ in the last digits of results     |
| One script, a label, a message                      | `ubuntu-slim`: one processor, no Docker                                      |
| The package must work there                         | `macos-latest`, `windows-latest`, on pull requests rather than on every push |

: Which runner {.caption-top .table}

`ubuntu-slim` is the cheapest per minute and enough for one script, but it is slow: 10,000 of those tasks cost \$0.053 there, more than on the other two.

## Copy these limits

A job without `timeout-minutes` can hang for [6 hours](https://docs.github.com/en/actions/reference/limits#existing-system-limits). `concurrency` stops a run that a newer push replaced.

```{.yaml .code-overflow-wrap}
on:
  push:
    branches: ['**']
    paths-ignore: ['**.md']
permissions:
  contents: read
concurrency:
  group: ${{ github.workflow }}-${{ github.event_name }}-${{ github.ref }}
  cancel-in-progress: true
jobs:
  test:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v6
      - uses: noamross/r-cloud-pipelines/actions/setup-r@main
      - run: Rscript -e 'testthat::test_local()'
```

Do not cancel a run that keeps results or publishes something. Leave `paths-ignore` out if Markdown files are inputs of the job, and never put it on an event whose check is required: a skipped workflow [stays pending](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#onpushpull_requestpull_request_targetpathspaths-ignore), and the pull request cannot be merged.

## Sizes and prices

::: {layout-align="left"}

::: {.cell-output-display}

| Runner             | Public repository                                                                                                                                                                                                                                                                       | Private repository                                                                                                                                                                                                                                                                         | Price per minute, private                                                      |
| :----------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -----------------------------------------------------------------------------: |
| `ubuntu-latest`    | [4](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories) CPUs, [16](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories) GB | [2](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for--private-repositories) CPUs, [8](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for--private-repositories) GB | [\$0.006](https://docs.github.com/en/billing/reference/actions-runner-pricing) |
| `ubuntu-24.04-arm` | [4](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories) CPUs, [16](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories) GB | [2](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for--private-repositories) CPUs, [8](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for--private-repositories) GB | [\$0.005](https://docs.github.com/en/billing/reference/actions-runner-pricing) |
| `ubuntu-slim`      | [1](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories) CPU, [5](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories) GB   | the same                                                                                                                                                                                                                                                                                   | [\$0.002](https://docs.github.com/en/billing/reference/actions-runner-pricing) |
| `windows-latest`   | as `ubuntu-latest`                                                                                                                                                                                                                                                                      | as `ubuntu-latest`                                                                                                                                                                                                                                                                         | [\$0.010](https://docs.github.com/en/billing/reference/actions-runner-pricing) |
| `macos-latest`     | [3](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) CPUs, [7](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) GB                                                                                                                | the same                                                                                                                                                                                                                                                                                   | [\$0.062](https://docs.github.com/en/billing/reference/actions-runner-pricing) |

: Standard runners, from GitHub's pages on 2026-12-25. {.caption-top .table}

:::

:::

* Linux runners have [14 GB](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories) of disk.
* Each job is [rounded up to a whole minute](https://docs.github.com/en/billing/reference/actions-runner-pricing).
* [Larger runners](https://docs.github.com/en/billing/reference/actions-runner-pricing#points-to-note-about-rates-for-runners) are billed in public repositories too.
* The Free plan includes [\$12](https://docs.github.com/en/billing/concepts/product-billing/github-actions#included-compute-usage-and-storage) a month, about 2,000 minutes of `ubuntu-latest`; Pro includes [\$18](https://docs.github.com/en/billing/concepts/product-billing/github-actions#included-compute-usage-and-storage) and Team [\$18](https://docs.github.com/en/billing/concepts/product-billing/github-actions#included-compute-usage-and-storage).
* A script that starts as many processes as the runner has processors must count them with `parallelly::availableCores()`, because private repositories get fewer.

## What is on a runner

::: {layout-align="left"}

::: {.cell-output-display}

| Runner             | System             | R   | Quarto | Pandoc | C compiler | zip | Node |
| :----------------- | :----------------- | :-- | :----- | :----- | :--------- | :-- | :--- |
| `ubuntu-slim`      | Ubuntu 24.04.5 LTS | no  | no     | no     | yes        | yes | yes  |
| `ubuntu-latest`    | Ubuntu 26.04.1 LTS | no  | no     | no     | yes        | yes | yes  |
| `ubuntu-24.04-arm` | Ubuntu 24.04.5 LTS | no  | no     | no     | yes        | yes | yes  |

: What the bare runners had. Source: GitHub Actions run [51825045721](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51825045721.txt), 2026-12-25; [`machines.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/results/machines.csv). {.caption-top .table}

:::

:::

* [One step](index.md) installs R. Quarto and Pandoc need steps of their own.
* `ubuntu-slim` is a [container without privileges](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#single-cpu-runners), so Docker does not run in it.
* Nothing outside can connect to a server that you start on a runner. Test it from a second process in the same job. For runners that talk to each other, see [tunnels](../pipelines/tunnels.md).

## Processors

::: {layout-align="left"}

::: {.cell-output-display}

| Runner             | Processor          | Tasks per minute, public repository | Limited to 2 processors, as private ones | USD per 10,000 tasks, private repository |
| :----------------- | :----------------- | ----------------------------------: | ---------------------------------------: | ---------------------------------------: |
| `ubuntu-24.04-arm` | Neoverse-N2        | 2148 to 2245                        | 1088 to 1146                             | 0.044 to 0.046                           |
| `ubuntu-24.04-arm` | Neoverse-V3        | 3457                                | 1798                                     | 0.028                                    |
| `ubuntu-latest`    | AMD EPYC 7763      | 1264                                | 627                                      | 0.096                                    |
| `ubuntu-latest`    | AMD EPYC 9V45      | 2365                                | 1206                                     | 0.050                                    |
| `ubuntu-latest`    | Intel Xeon 6975P-C | 1864                                | 1567                                     | 0.038                                    |
| `ubuntu-slim`      | AMD EPYC 7763      | 359 to 379                          | 359 to 379                               | 0.053 to 0.056                           |

: Model fits and matrix algebra, one R process per processor (two on `ubuntu-slim`, which has one processor in both), `OMP_NUM_THREADS=1`. Source: measurements `runners/cpu.csv`, GitHub Actions, 2026-12-25. Logs of the runs: [51841296246](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51841296246.txt), [51842242617](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51842242617.txt), [51848426708](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51848426708.txt). {.caption-top .table}

:::

:::

The prices are **an estimate**. Only public runners were measured, with the number of processors that private ones have. On arm the price varied from \$0.028 to \$0.046, on `ubuntu-latest` from \$0.038 to \$0.096.

* **You cannot choose the processor.** `ubuntu-latest` did from 1264 to 2365 tasks per minute, depending on the model that a run got.
* **Arm runners have real cores.** Going from two to four R processes gave 1.9 to 2.0 times the speed there, but only 1.1 to 1.2 times on x64, where two processors share a core. From one to four, it was 3.8 and 2.1 to 2.5 times. One R process per processor was still the best choice on both.
* **On `ubuntu-slim`, two R processes did 1.2 to 1.5 times as much as one**, although it has a single processor.
* **Set `OMP_NUM_THREADS=1` when you start several R processes.** Without it, each of four processes also starts four threads for matrix algebra. On `ubuntu-latest` they then did 233 tasks per minute instead of 2365, and on arm 1375 instead of 2245 (one run each).

## Installing packages takes longer on a small runner

::: {layout-align="left"}

::: {.cell-output-display}

| Runner                                                        | R and tool | Packages | Runs |
| :------------------------------------------------------------ | ---------: | -------: | ---: |
| `ubuntu-24.04-arm`, 4 CPUs                                    | 2.5 s      | 2.7 s    | 5    |
| `ubuntu-latest`, 4 CPUs                                       | 3.0 s      | 3.2 s    | 3    |
| `ubuntu-latest`, limited to 2 CPUs as in private repositories | 3.2 s      | 4.2 s    | 3    |
| `ubuntu-slim`, 1 CPU                                          | 4.0 s      | 22 s     | 5    |

: rig installing R and 146 packages. Medians. Source: GitHub Actions runs [51832562882](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51832562882.txt), [51834705024](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51834705024.txt), [51850132988](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51850132988.txt), [51850834860](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51850834860.txt), [51850991847](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51850991847.txt), 2026-12-25; [`installs.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/install/results/installs.csv). {.caption-top .table}

:::

:::

## Use fewer billed minutes

None of these changes what is tested on the pull request that you merge.

1.  **Install faster**, with [one step](index.md). A job that takes seconds is billed one minute.
2.  **Fewer jobs, not more.** 10 jobs of 20 seconds are billed 10 minutes; the same work in one job, 4 minutes or fewer, because R is set up once. Split only when a job would take much more than a minute and somebody waits for it. [Several runners for one pipeline](../pipelines/several.md) measures what they save and cost.
3.  **Stop replaced runs**, with `concurrency` as [above](#copy-these-limits).
4.  **Check on macOS and Windows only for pull requests that are ready.** See [package checks](packages.md).
5.  **Set `timeout-minutes`** on every job.
6.  **Keep less.** Artifacts and caches have their own [included amounts](https://docs.github.com/en/billing/concepts/product-billing/github-actions#included-compute-usage-and-storage); set `retention-days` on uploads.

## Limits

| Limit                                                | Value                                                                                                              |
| ---------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| Jobs at once, for the whole account: Free, Pro, Team | [20](https://docs.github.com/en/actions/reference/limits#job-concurrency-limits-for-github-hosted-runners), 40, 60 |
| Of these on macOS, on each of the three              | [5](https://docs.github.com/en/actions/reference/limits)                                                           |
| Time of a job                                        | [6 hours](https://docs.github.com/en/actions/reference/limits#existing-system-limits)                              |
| Time of a job on `ubuntu-slim`                       | [15 minutes](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#usage-limits)              |

: Limits of standard runners {.caption-top .table}

All repositories of an account share the jobs, so a large matrix delays everything else. `strategy: max-parallel:` limits one matrix. For scheduled runs, see [a pipeline on one runner](../pipelines/index.md).
