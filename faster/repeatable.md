# Results that change by themselves

The same code and data can give a slightly different result on the next run or on another machine. That matters when a pipeline tool compares results to decide what to rerun, when you compare two versions of a function, or when others should be able to reproduce your numbers. The usual causes are row order in SQL, sums of decimal numbers on several threads, random numbers in parallel code, and differences between machines.

## Row order in SQL

A query without `ORDER BY` may return its rows in any order^1^. How often the order changed in repeated runs with several threads:

::: {}

::: {.cell-output-display}

| Code          | Different results (worst platform) |
| :------------ | :--------------------------------- |
| `no ORDER BY` | 8 in 8 runs                        |
| `ORDER BY k`  | none in 8 runs                     |

:::

:::

Source: [`repeatable/results/runs.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/repeatable/results/runs.csv): 9 platforms, run 2026-12-23, 2026-12-28.

End every query whose result you keep with `ORDER BY` over columns that identify a row.

## Sums and averages of decimal numbers

Adding decimal numbers in a different order changes the last digits. Several threads add in a different order each time^2^. In duckdb, with `ORDER BY` in place:

::: {}

::: {.cell-output-display}

| Code                    | Different results (worst platform) | Largest difference |
| :---------------------- | :--------------------------------- | :----------------- |
| `sum(x)`                | 8 in 8 runs                        | 6e-09              |
| `avg(x)`                | 8 in 8 runs                        | 2e-12              |
| `round(sum(x), 6)`      | 7 in 8 runs                        | 1e-06              |
| `fsum(x)`               | none in 8 runs                     |                    |
| `favg(x)`               | none in 8 runs                     |                    |
| `sum(x::DECIMAL(18,6))` | none in 8 runs                     |                    |
| `stddev(x)`             | 8 in 8 runs                        | 7e-13              |
| `count(*)`              | none in 8 runs                     |                    |
| `sum(x), 1 thread`      | none in 8 runs                     |                    |
| `stddev(x), 1 thread`   | none in 8 runs                     |                    |

:::

:::

* `fsum()` and `favg()` add more exactly^3^. They are the simplest cure. A few equal runs do not prove that no data will ever show a difference, but the remaining differences are far smaller.
* A sum of `DECIMAL` or integer values is exact, so its result cannot change. It suits money and counts.
* One thread (`SET threads = 1`) adds in the same order on every run. This is also the way for `stddev()` and other statistics that have no exact version.
* `round()` is not a cure. Some values lie next to a rounding boundary and still flip.

The same question in R, while the number of threads changes from run to run. First a sum for each group:

::: {}

::: {.cell-output-display}

| Code                                 | Different results (worst platform) |
| :----------------------------------- | :--------------------------------- |
| `data.table: D[, sum(x), keyby = g]` | none in 6 runs                     |
| `collapse::fsum(x, g)`               | none in 6 runs                     |
| `base::rowsum()`                     | none in 6 runs                     |

:::

:::

Then one sum over 4,000,000 numbers:

::: {}

::: {.cell-output-display}

| Code                             | Different results (worst platform) | Largest difference |
| :------------------------------- | :--------------------------------- | :----------------- |
| `collapse::fsum(x, nthreads = )` | 3 in 6 runs                        | 5e-05              |
| `arrow: sum(table$x)`            | none in 6 runs                     |                    |
| `base::sum(x)`                   | none in 6 runs                     |                    |

:::

:::

A function that shares one sum between threads adds in an order that depends on their number. Set the number of threads yourself where the last digits matter.

Source: [`repeatable/results/runs.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/repeatable/results/runs.csv): 9 platforms, run 2026-12-23, 2026-12-28.

## Random numbers in parallel code

`set.seed()` in the main session does not reach other R processes. With [mirai](https://mirai.r-lib.org), pass the seed to `daemons()`. Each task then gets its own stream of random numbers^4^, so the result depends on how the work is cut into tasks:

::: {}

::: {.cell-output-display}

| Code                         | Different results (worst platform) |
| :--------------------------- | :--------------------------------- |
| `no seed`                    | 4 in 4 runs                        |
| `seed, one chunk per worker` | 2 in 4 runs                        |
| `seed, always 4 chunks`      | none in 4 runs                     |

:::

:::

Source: [`repeatable/results/runs.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/repeatable/results/runs.csv): 9 platforms, run 2026-12-23, 2026-12-28.

Cut the work into a fixed number of chunks, not into one chunk per worker. The result is then the same with 2 workers or 20:

```{.r .code-overflow-wrap}
chunks <- split(1:1000, rep(1:20, each = 50))  # always 20 tasks
mirai::daemons(4, seed = 42)
res <- mirai::mirai_map(chunks, \(ids) vapply(ids, \(i) mean(rnorm(100)), 0))[]
mirai::daemons(0)
```

In a \{targets\} pipeline each target already has its own fixed seed. Workers that you start inside a target do not know it, so hand it on: `mirai::daemons(4, seed = targets::tar_seed_get())`.

## Different machines

9 platforms computed the same values from the same input. 14 of the 25 computations gave exactly the same bits everywhere.

| Computation                      | Code                          | Exactly the same | Platforms that differ from the majority                                                           |
| :------------------------------- | :---------------------------- | :--------------- | :------------------------------------------------------------------------------------------------ |
| sum of 100,000 decimals          | `sum(x)`                      | **no**           | macos-arm64, macos-arm64-accelerate                                                               |
| sum of 100,000 decimals          | `collapse::fsum(x)`           | **no**           | macos-arm64, macos-arm64-accelerate, macos-x64                                                    |
| sum of 100,000 decimals          | `Rfast::colsums(matrix)`      | yes              |                                                                                                   |
| mean                             | `mean(x)`                     | yes              |                                                                                                   |
| mean                             | `collapse::fmean(x)`          | yes              |                                                                                                   |
| variance                         | `var(x)`                      | **no**           | macos-arm64, macos-arm64-accelerate                                                               |
| variance                         | `collapse::fvar(x)`           | **no**           | linux-arm64, macos-arm64, macos-arm64-accelerate                                                  |
| row sums                         | `rowSums(m)`                  | **no**           | macos-arm64, macos-arm64-accelerate                                                               |
| row sums                         | `Rfast::rowsums(m)`           | yes              |                                                                                                   |
| running total                    | `cumsum(x)`                   | **no**           | macos-arm64, macos-arm64-accelerate; linux-arm64                                                  |
| running total                    | `collapse::fcumsum(x)`        | yes              |                                                                                                   |
| exponential and logarithm        | `exp(x / 50)`                 | **no**           | macos-arm64, macos-arm64-accelerate; windows-x64; macos-x64                                       |
| exponential and logarithm        | `log(x + 1)`                  | **no**           | macos-arm64, macos-arm64-accelerate, macos-x64; windows-x64                                       |
| exponential and logarithm        | `sqrt(x)`                     | yes              |                                                                                                   |
| linear model                     | `coef(lm(y ~ m))`             | **no**           | linux-arm64; rocker-x64-openblas; macos-arm64-accelerate; linux-x64; macos-arm64; linux-x64-devel |
| linear model                     | `crossprod(m)`                | **no**           | linux-x64-devel, rocker-x64-openblas; macos-arm64-accelerate; macos-arm64; linux-arm64; linux-x64 |
| quantiles                        | `quantile(x)`                 | yes              |                                                                                                   |
| sort text                        | `sort(txt)`                   | yes              |                                                                                                   |
| sort text                        | `sort(txt, method = "radix")` | yes              |                                                                                                   |
| sort text                        | `dplyr::arrange()`            | yes              |                                                                                                   |
| random numbers after set.seed(1) | `runif(1000)`                 | yes              |                                                                                                   |
| random numbers after set.seed(1) | `rnorm(1000)`                 | **no**           | linux-arm64, macos-arm64, macos-arm64-accelerate                                                  |
| random numbers after set.seed(1) | `sample(1000)`                | yes              |                                                                                                   |
| row sums                         | `signif(rowSums(m), 10)`      | yes              |                                                                                                   |
| linear model                     | `signif(coef(lm(y ~ m)), 10)` | yes              |                                                                                                   |

Source: [`repeatable/results/platforms.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/repeatable/results/platforms.csv): 9 platforms, run 2026-12-23, 2026-12-28.

Typical causes are the type R uses to add up numbers in `sum()`, `rowSums()` and similar functions (it holds more digits on some processors^5^), the system's own code for `exp()` and `log()`, and the linear algebra library. The sort order of text can differ as well, because it depends on the language settings of the machine.

* Compare numbers from two machines with a tolerance, `all.equal(a, b)`, not with `identical(a, b)`.
* Sort text with `sort(x, method = "radix")` or `dplyr::arrange()` when the order has to be the same everywhere.
* Do not use a rounded value to decide whether something changed, for the same reason that `round()` did not help above.

## Footnotes

1.  [https://duckdb.org/docs/2.0/sql/dialect/order\_preservation.html](https://duckdb.org/docs/2.0/sql/dialect/order_preservation.html){.uri}, retrieved 2026-12-22: "The following operations do not guarantee that the row order is preserved: (list includes JOIN and GROUP BY)"

2.  [https://duckdb.org/docs/2.0/sql/functions/aggregates.html](https://duckdb.org/docs/2.0/sql/functions/aggregates.html){.uri}, retrieved 2026-12-22: "The floating-point versions of this function are affected by ordering."

3.  [https://duckdb.org/docs/2.0/sql/functions/aggregates.html](https://duckdb.org/docs/2.0/sql/functions/aggregates.html){.uri}, retrieved 2026-12-22: "Calculates the sum using a more accurate floating point summation (Kahan Sum)."

4.  [https://mirai.r-lib.org/reference/daemons.html](https://mirai.r-lib.org/reference/daemons.html){.uri}, retrieved 2026-12-22: "An integer value instead initializes a stream per mirai, allowing reproducible results independent of which daemon evaluates it."

5.  [https://stat.ethz.ch/R-manual/R-devel/library/base/html/sum.html](https://stat.ethz.ch/R-manual/R-devel/library/base/html/sum.html){.uri}, retrieved 2026-12-22: "Where possible extended-precision accumulators are used, typically well supported with C99 and newer, but possibly platform-dependent."
