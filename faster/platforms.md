# Do these results hold on my machine?

The benchmarks run on 9 platforms: Linux, macOS and Windows, on Intel/AMD (x64) and ARM processors, with several linear algebra libraries. This page shows how often they agree.

## How often the ranking changes

190 tasks ran on more than one platform. The function that was fastest overall was also the fastest on every platform where it ran in 104 of them (55%), and within 1.5 times the fastest on every platform in 167 (88%).

A big advantage carries over; a small one does not. For every pair of functions that do the same task:

::: {}

::: {.cell-output-display}

| Median advantage of the faster one | Pairs | Same order on every platform |
| :--------------------------------- | :---- | :--------------------------- |
| less than 1.2x                     | 651   | 14%                          |
| 1.2x to 1.5x                       | 486   | 53%                          |
| 1.5x to 2x                         | 457   | 75%                          |
| 2x to 3x                           | 480   | 86%                          |
| 3x or more                         | 1,530 | 97%                          |

:::

:::

Source: bench-results branch, latest/ (runs 2026-12-23; commits 65db389). Percentages are shares of the pairs in each row. Pipeline benchmarks are left out.

## Where they disagree most

Tasks in which the overall winner was slow on some platform:

::: {}

::: {.cell-output-display}

| Benchmark                                                                 | Task                             | Fastest overall                   | Slow on             | Slower than the best there | Best there                        |
| :------------------------------------------------------------------------ | :------------------------------- | :-------------------------------- | :------------------ | :------------------------- | :-------------------------------- |
| [Linear regression by the shape of the data](../benchmarks/models.md)     | dense, 2,000 rows x 800 columns  | Rfast::lmfit()                    | macos-arm64         | 15x                        | RcppEigen::fastLmPure(method = 2) |
| [Writing and reading data in file formats](../benchmarks/storage.md)      | c\_listcol\_read                 | rws\_compact                      | rocker-x64-openblas | 11x                        | rws\_none                         |
| [Writing and reading data in file formats](../benchmarks/storage.md)      | c\_listdf\_read                  | rws\_none                         | linux-x64           | 8.5x                       | rws\_compact                      |
| [Sorting, unique values, matching and counting](../benchmarks/fastfns.md) | su\_count\_chr                   | kit\_countOccur                   | macos-x64           | 4.4x                       | collapse\_fcount                  |
| [Linear regression by the shape of the data](../benchmarks/models.md)     | dense, 30,000 rows x 200 columns | RcppEigen::fastLmPure(method = 2) | rocker-x64-openblas | 3.4x                       | chol() of crossprod(X)            |
| [Writing and reading data in file formats](../benchmarks/storage.md)      | a\_numdf\_write                  | qs2\_t4\_l1                       | macos-x64           | 3.3x                       | rws\_none                         |
| [Writing and reading data in file formats](../benchmarks/storage.md)      | f\_shared10\_write               | rws                               | macos-x64           | 3.1x                       | rws\_none                         |
| [Combining many tables by key](../benchmarks/vectorize.md)                | combine 100 tables x 1000 keys   | vec\_cbind                        | windows-x64         | 2.5x                       | cbind\_cols                       |
| [Writing and reading data in file formats](../benchmarks/storage.md)      | d\_matrix\_write                 | qs2\_t4\_l1                       | macos-x64           | 2.4x                       | rws\_none                         |
| [Writing and reading data in file formats](../benchmarks/storage.md)      | a\_numdf\_read                   | rws\_none                         | linux-x64-devel     | 2.3x                       | np\_zstd †                        |
| [Writing and reading data in file formats](../benchmarks/storage.md)      | b\_chartbl\_threads\_write       | np\_zstd †                        | linux-x64           | 2.2x                       | qs2\_t4                           |
| [Stacking many data frames](../benchmarks/vectorize.md)                   | rbind 5 dfs x 1e+06 rows         | collapse\_rbind                   | linux-arm64         | 2.2x                       | collapse\_rowbind                 |

:::

:::

Source: bench-results branch, latest/ (runs 2026-12-23; commits 65db389).

## Why platforms differ

**Adding up numbers.** Base R's `sum()`, `rowSums()` and similar functions use a more precise number type where the processor has one^1^. On some platforms that type is slow. How many times faster `Rfast::rowsums(m)` was than `rowSums(m)`:

::: {}

::: {.cell-output-display}

| Platform               | Times faster |
| :--------------------- | :----------- |
| macos-arm64-accelerate | 0.7x         |
| macos-arm64            | 1.0x         |
| macos-x64              | 2.6x         |
| linux-x64-devel        | 5.8x         |
| rocker-x64-openblas    | 6.0x         |
| linux-x64              | 6.2x         |
| rocker-x64-reference   | 6.4x         |
| windows-x64            | 6.4x         |
| linux-arm64            | 35x          |

:::

:::

Source: [`fastfns/results/b2_matrix.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/fastfns/results/b2_matrix.csv): 9 platforms, run 2026-12-23.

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
