# All benchmarks, and whether they worked

43 benchmarks compare ways to do the same job in R, for 247 tasks on 9 platforms. They run once a month if R or a package has a new version. In the last full run, every script that ran passed.

## Topics

::: {}

::: {.cell-output-display}

| Topic                                 | What it compares                                                                                                                                                                                                                                     | Benchmarks | Tasks |
| :------------------------------------ | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------: | ----: |
| [Fast functions](fastfns.md)          | Replacements for common base R and dplyr operations: grouped statistics, matrix row and column statistics, sorting, unique values, matching, joins, conditional and lagged columns, and how the threaded ones scale.                                 | 6          | 72    |
| [Vectorization](vectorize.md)         | R-level loops (lapply, map, apply, Reduce, do.call(rbind)) against vectorized equivalents, plus text-processing shortcuts.                                                                                                                           | 8          | 44    |
| [Storage formats](storage.md)         | Writing and reading R objects in formats a targets store can use (rds, qs2, parquet and others), with threads, and reading only some columns or rows.                                                                                                | 3          | 42    |
| [Pipeline mechanics](targets_mech.md) | Small targets pipelines built end to end, where the methods are mostly pipeline settings (worker counts, memory and storage options, branching and batching) and the time is the wall time of one build; plus parallel loops inside a single target. | 17         | 49    |
| [Query order](remote.md)              | The same query written in different orders, such as filtering before or after a join, on several back ends.                                                                                                                                          | 2          | 8     |
| [Linear algebra (BLAS)](blas.md)      | Matrix operations under the BLAS library that each runner's R is linked to. Each platform has one BLAS, so the comparison is between platforms.                                                                                                      | 1          | 8     |
| [Model fitting](models.md)            | Linear, logistic and penalized (lasso) models by the size and shape of the data, fitting on collapsed rows with weights, and many fits that share work.                                                                                              | 5          | 20    |
| [Text files](textfiles.md)            | Reading and writing CSV files, whole or some columns, and turning text into dates.                                                                                                                                                                   | 1          | 4     |

: A task is one job on one shape of data: [how to read the results](../faster/index.md#how-to-read). Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389). {.caption-top .table}

:::

:::

The advice that follows from them is in the [guides](../faster/index.md).

## Did every script run?

::: {#fig-status}

::: {}

::: {.cell-output-display}

![](index_files/figure-html/fig-status-1.png){fig-alt="Grid of 66 scripts by 9 platforms. 619 of 630 runs are ok, 11 were skipped, 0 failed or were stopped."}

:::

:::

Figure 1: Each script on each platform in the last full run. Some scripts hold several benchmarks, and some only check something and take no times. Skipped: the machine has fewer cores or less memory than the script needs, or the script does not run on Windows. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).

:::

## How long a run takes

::: {#fig-times}

::: {}

::: {.cell-output-display}

![](index_files/figure-html/fig-times-1.png){fig-alt="Minutes of each run by date, one line per platform. The last full run took 84 minutes on macos-arm64 and 178 on macos-x64."}

:::

:::

Figure 2: Sum of the times of all scripts, by platform. "Partial" runs repeat only some scripts. Source: bench-results branch, `runs/` and `index.csv`, last run 2026-12-28.

:::

## What changed since the run before

Two full runs are compared. Each time is judged against the rest of its topic on the same machine, because the machines differ from run to run. 9 changes appeared on more than half of the platforms. Another 2,024 appeared on fewer, which is mostly chance, and are not listed. Downloads are not compared, because their time depends on the network.

`a: x0.50` means that method a took half the time it took before; `a -> b (x1.50)` that b is now the fastest method and a takes 1.5 times as long; `all methods: x2.00` that the whole topic took twice the time. "No time any more" means that a method in the named results file ran before and did not run, or did not finish, this time.

| Topic     | Task                                | Change              | Platforms |
| :-------- | :---------------------------------- | :------------------ | :-------- |
| storage   | e\_model\_read 1                    | rws: x0.69          | 6 of 7    |
| vectorize | pairwise min 1e+05                  | kit\_iif: x0.73     | 6 of 9    |
| storage   | c\_listcol\_read 1e+05              | qs2\_t1: x4.24      | 5 of 7    |
| storage   | c\_listdf\_read 1e+05               | rws\_compact: x0.16 | 5 of 7    |
| vectorize | pairwise min 1e+05                  | fifelse: x0.56      | 5 of 9    |
| vectorize | row mean/sum of 10-col matrix 1e+06 | reduce\_plus: x0.62 | 5 of 9    |
| vectorize | scalar op over vector 1e+05         | vec\_fifelse: x0.63 | 5 of 9    |
| vectorize | scalar op over vector 1e+06         | map\_dbl: x0.69     | 5 of 9    |
| vectorize | scalar op over vector 1e+06         | vapply: x0.65       | 5 of 9    |

## Package versions tested

::: {}

::: {.cell-output-display}

| package       | version   | remote\_sha | r\_version | platform             | tested     |
| :------------ | :-------- | :---------- | :--------- | :------------------- | :--------- |
| targets       | 1.12.1    |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| tarchetypes   | 0.14.2    |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| crew          | 1.3.3     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| mirai         | 2.7.4     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| mizu          | 0.1.1     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| qs2           | 0.5.0     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| mori          | 0.3.0     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| rws           | 0.3.0     | ed78d10     | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| nanoparquet   | 0.5.2     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| arrow         | 26.0.1.1  |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| duckdb        | 2.0.1     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| duckplyr      | 1.2.2     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| dbplyr        | 2.6.1     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| collapse      | 2.1.9     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| data.table    | 1.18.6.1  |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| kit           | 0.0.21    |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| Rfast         | 2.1.5.2   |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| Rfast2        | 0.1.5.6   |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| fastverse     | 0.3.4     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| stringi       | 1.8.9     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| vctrs         | 0.7.4     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| purrr         | 1.3.0     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| dplyr         | 1.2.1     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| curl          | 8.3.0     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| httr2         | 1.3.0     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| bench         | 1.1.4     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| butcher       | 0.4.0     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| ggplot2       | 4.0.5     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| terra         | 1.9.67    |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| geotargets    | 0.3.1     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| Rcpp          | 1.1.2     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| readr         | 2.2.0     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| lubridate     | 1.9.5     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| glmnet        | 5.2       |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| RcppEigen     | 0.5.0.1.1 |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| RcppArmadillo | 15.8.1.1  |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| fixest        | 0.14.2    |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| fastglm       | 0.1.5     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| speedglm      | 0.3.5     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| parglm        | 0.2.1     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| adelie        | 1.0.10    |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| biglasso      | 1.7.2     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| ncvreg        | 3.16.0    |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| oem           | 2.1.1     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |
| picasso       | 2.0.1     |             | 4.6.2      | x86\_64-pc-linux-gnu | 2026-12-28 |

:::

:::

## Where to find it

Scripts: [`bench/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench). List of scripts with their limits: [`bench/suite.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/suite.csv). Workflow: [`benchmarks.yml`](https://github.com/noamross/r-cloud-pipelines/blob/main/.github/workflows/benchmarks.yml). Results and logs: the branch [`bench-results`](https://github.com/noamross/r-cloud-pipelines/tree/bench-results/latest).
