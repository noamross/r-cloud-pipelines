# Do these results hold on my machine?

The benchmarks run on 9 platforms: Linux, macOS and Windows, on Intel/AMD (x64) and ARM processors, with several linear algebra libraries. This page shows how often they agree.

## How often the ranking changes

190 tasks ran on more than one platform. The function that was fastest overall was also the fastest on every platform where it ran in 104 of them (55%), and within 1.5 times the fastest on every platform in 172 (91%).

A big advantage carries over; a small one does not. For every pair of functions that do the same task:

::: {}

::: {.cell-output-display}

| Median advantage of the faster one | Pairs | Same order on every platform |
| :--------------------------------- | :---- | :--------------------------- |
| less than 1.2x                     | 648   | 14%                          |
| 1.2x to 1.5x                       | 460   | 53%                          |
| 1.5x to 2x                         | 490   | 74%                          |
| 2x to 3x                           | 466   | 83%                          |
| 3x or more                         | 1,540 | 97%                          |

:::

:::

Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389). Percentages are shares of the pairs in each row. Pipeline benchmarks are left out.

## Where they disagree most

Tasks in which the overall winner was slow on some platform:

::: {}

::: {.cell-output-display}

| Benchmark                                                                | Task                             | Fastest overall                  | Slow on              | Slower than the best there | Best there                        |
| :----------------------------------------------------------------------- | :------------------------------- | :------------------------------- | :------------------- | :------------------------- | :-------------------------------- |
| [Linear regression by the shape of the data](../benchmarks/models.md)    | dense, 30,000 rows x 200 columns | collapse::flm(method = \"chol\") | macos-arm64          | 18x                        | RcppEigen::fastLmPure(method = 2) |
| [Linear regression by the shape of the data](../benchmarks/models.md)    | dense, 2,000 rows x 800 columns  | Rfast::lmfit()                   | macos-arm64          | 14x                        | RcppEigen::fastLmPure(method = 2) |
| [Writing and reading data in file formats](../benchmarks/storage.md)     | c\_listcol\_read                 | rws\_compact                     | rocker-x64-reference | 11x                        | rws\_none                         |
| [Writing and reading data in file formats](../benchmarks/storage.md)     | c\_listdf\_read                  | rws\_compact                     | linux-x64-devel      | 10x                        | rws\_none                         |
| [Writing and reading data in file formats](../benchmarks/storage.md)     | a\_numdf\_write                  | qs2\_t4\_l1                      | macos-x64            | 3.1x                       | rws\_none                         |
| [Writing and reading data in file formats](../benchmarks/storage.md)     | d\_matrix\_read                  | qd\_t4                           | macos-x64            | 2.9x                       | qs2\_t4                           |
| [Writing and reading data in file formats](../benchmarks/storage.md)     | d\_matrix\_write                 | qs2\_t4\_l1                      | macos-x64            | 2.6x                       | rws\_none                         |
| [Writing and reading data in file formats](../benchmarks/storage.md)     | b\_chartbl\_threads\_write       | np\_zstd †                       | rocker-x64-reference | 2.3x                       | qs2\_t4                           |
| [Writing and reading data in file formats](../benchmarks/storage.md)     | f\_shared10\_write               | rws\_fast                        | macos-x64            | 2.3x                       | rws\_none                         |
| [Writing and reading data in file formats](../benchmarks/storage.md)     | a\_numdf\_read                   | rws\_none                        | linux-x64-devel      | 2.3x                       | np\_zstd †                        |
| [Filter, join and aggregate order in pipelines](../benchmarks/remote.md) | a2b\_join\_filter\_dim           | dt\_good                         | macos-x64            | 2.3x                       | duckplyr\_bad                     |
| [Filter, join and aggregate order in pipelines](../benchmarks/remote.md) | a2c\_join\_agg                   | dt\_good                         | macos-arm64          | 2.2x                       | duckplyr\_good                    |

:::

:::

Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).

## Why platforms differ

**Adding up numbers.** Base R's `sum()`, `rowSums()` and similar functions use a more precise number type where the processor has one^1^. On some platforms that type is slow. How many times faster `Rfast::rowsums(m)` was than `rowSums(m)`:

::: {}

::: {.cell-output-display}

| Platform               | Times faster |
| :--------------------- | :----------- |
| macos-arm64-accelerate | 1.0x         |
| macos-arm64            | 1.0x         |
| macos-x64              | 2.6x         |
| linux-x64              | 5.6x         |
| rocker-x64-openblas    | 5.7x         |
| linux-x64-devel        | 5.8x         |
| windows-x64            | 5.9x         |
| rocker-x64-reference   | 6.1x         |
| linux-arm64            | 31x          |

:::

:::

Source: [`fastfns/results/b2_matrix.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/fastfns/results/b2_matrix.csv): 9 platforms, run 2026-12-23, 2026-12-28.

**Linear algebra.** Matrix products, `lm()` and `svd()` use the BLAS library that R is linked to. The library can matter more than the choice of function; see [Linear algebra](../benchmarks/blas.md).

**Cores and threads.** Functions that use several threads gain little on a machine with few cores, or inside a parallel pipeline that already uses all of them. Some packages, such as `kit`, are built without thread support on macOS.

## Test it yourself

Time both versions on your own data, with the sizes you really use, and compare the results:

```{.r .code-overflow-wrap}
bench::mark(
  base = rowSums(m),
  Rfast = Rfast::rowsums(m),
  min_iterations = 5
)
```

`bench::mark()` stops if the two results are not equal. The scripts behind these pages are in [`bench/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench) and run on Linux, macOS and Windows with `Rscript run_suite.R topics=fastfns`.

## Footnotes

1.  [https://stat.ethz.ch/R-manual/R-devel/library/base/html/sum.html](https://stat.ethz.ch/R-manual/R-devel/library/base/html/sum.html){.uri}, retrieved 2026-12-22: "Where possible extended-precision accumulators are used, typically well supported with C99 and newer, but possibly platform-dependent."
