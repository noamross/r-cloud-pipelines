# Faster pipelines

The way that you write a step often decides how long it takes. We timed several ways to do the same job for 230 jobs. In 99 of them the slowest way took at least ten times as long as the fastest, and in 186 at least twice as long. These pages say which way to take, and whether it gives the same result.

## Guides

Each has a recommendation, the numbers behind it, and code to copy. They are for anyone who uses R; two are about pipelines built with [\{targets\}](https://books.ropensci.org/targets/).

::: {}

::: {.cell-output-display}

| Page                                                        | What it covers                                                                                                                           |
| :---------------------------------------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------- |
| [Common replacements](swaps.md)                             | Which slow idioms have a faster function that does the same job, and what to watch for.                                                  |
| [Fitting models faster](models.md)                          | Collapsing identical rows and using weights, reusing work between fits, and which package to use for dense, sparse and penalized models. |
| [Reading, writing and storing data](files.md)               | CSV, parquet, qs2 and rds: speed, file size, and which column types survive.                                                             |
| [One big table that many steps use](shared-data.md)         | For \{targets\} pipelines: how to store a table so that each step loads only what it needs. Also rasters and results of SQL queries.     |
| [Changing code without rebuilding everything](iteration.md) | For \{targets\} pipelines: quick small rebuilds, and keeping results when you switch between versions of the code.                       |
| [Results that change by themselves](repeatable.md)          | Row order in SQL, sums of decimal numbers, random numbers in parallel code, and differences between machines.                            |
| [Do these results hold on my machine?](platforms.md)        | How often the ranking changes between operating systems and processors, and why.                                                         |

:::

:::

If you work with an agent such as Claude Code, the skill `targets-performance` [does this work with you](../index.md#let-an-agent-do-the-work): it finds the slow steps of a pipeline and applies these guides.

## The largest differences {#largest-gaps}

The names of tasks and methods are those in the scripts. The page of each topic explains them.

::: {}

::: {.cell-output-display}

| Topic                                       | Task                                        | Ratio  | Fastest                                      | Slowest                         |
| :------------------------------------------ | :------------------------------------------ | -----: | :------------------------------------------- | :------------------------------ |
| [Vectorization](../benchmarks/vectorize.md) | combine 5 tables x 100000 keys              | 3,634x | cbind\_cols                                  | reduce\_merge                   |
| [Storage formats](../benchmarks/storage.md) | ggmeans\_read                               | 1,647x | plot\_built\_by\_small\_function             | plot\_built\_in\_data\_function |
| [Fast functions](../benchmarks/fastfns.md)  | grouped\_quantile90\_chr\_many              | 927x   | collapse\_fnth\_GRP †                        | dplyr                           |
| [Fast functions](../benchmarks/fastfns.md)  | grouped\_sum\_chr\_many                     | 892x   | collapse\_GRP                                | base\_aggregate †               |
| [Vectorization](../benchmarks/vectorize.md) | rbind 100 dfs x 1000 rows                   | 746x   | collapse\_rowbind                            | Reduce\_rbind                   |
| [Model fitting](../benchmarks/models.md)    | lasso logistic path, same data              | 693x   | glmnet::glmnet(weights = n) on distinct rows | glmnet::glmnet() on all rows    |
| [Fast functions](../benchmarks/fastfns.md)  | grouped\_mean\_chr\_many                    | 598x   | collapse\_GRP †                              | dplyr                           |
| [Vectorization](../benchmarks/vectorize.md) | rbind 1000 dfs x 10 rows                    | 535x   | collapse\_rbind                              | Reduce\_rbind                   |
| [Model fitting](../benchmarks/models.md)    | one factor with 200 levels, 100,000 rows    | 488x   | collapse::fwithin() + flm()                  | lm()                            |
| [Vectorization](../benchmarks/vectorize.md) | running total that never drops below zero   | 445x   | Rcpp function                                | Reduce(accumulate = TRUE)       |
| [Vectorization](../benchmarks/vectorize.md) | row mean/sum of 10-col matrix               | 442x   | Rfast\_rowmeans                              | apply\_mean                     |
| [Vectorization](../benchmarks/vectorize.md) | row var of 10-col matrix                    | 421x   | Rfast\_rowVars                               | apply\_var                      |
| [Model fitting](../benchmarks/models.md)    | 2,000 separate fits of 100 rows x 5 columns | 374x   | .lm.fit()                                    | fixest::feols.fit()             |
| [Fast functions](../benchmarks/fastfns.md)  | grouped\_sum\_int\_few                      | 353x   | collapse\_GRP                                | base\_aggregate †               |
| [Storage formats](../benchmarks/storage.md) | ggmeans\_write                              | 311x   | plot\_built\_by\_small\_function             | plot\_built\_in\_data\_function |

: The 15 tasks with the largest ratio of the slowest to the fastest method. Medians over the platforms. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389). {.caption-top .table}

:::

:::

† This method's output was not identical to the reference method's on at least one platform (for example different attributes, ordering, type or rounding), so check what differs before you use it as a replacement. Model fits count as identical when they agree within the tolerance given with each benchmark.

## How to read the numbers {#how-to-read}

* **A task** is one job on one shape of data, for example a grouped mean over a million rows. **A method** is one way to do it, for example `dplyr`, `data.table` or `collapse`.
* **Ratios, not seconds.** The tests ran on 9 platforms whose speed differs: Linux, macOS and Windows, x64 and arm64 processors, several linear algebra (BLAS) libraries, the release and the development version of R. So each time is divided by that of the fastest method for the same task on the same platform. 1x is the fastest, 10x took ten times as long.
* **A method that is fastest everywhere is a safe choice.** One whose rank changes from platform to platform is not: [Do these results hold on my machine?](platforms.md)
* **† marks a method whose result was not identical** to that of the reference method on at least one platform. Pipeline benchmarks do not record this.

All results by topic, and whether the last run worked, are in the [benchmarks](../benchmarks/index.md). [How it was measured](../methods.md#benchmarks) has the rest.
