# Common replacements

Slow R code often uses a general function, or a loop, where a specific function exists. The tables show pairs that do the same job, and how many times faster the second one was. The first number is the median over all platforms that ran the test, on tables and vectors with 10,000 to 10,000,000 elements.

## Groups

| Instead of                                                 | Use                                     | Times faster | Range over platforms | What to know                                                                                     |
| :--------------------------------------------------------- | :-------------------------------------- | :----------- | :------------------- | :----------------------------------------------------------------------------------------------- |
| `dplyr`: `summarise(mean(x), .by = g)`, 100,000 groups     | `collapse::fmean(x, g)`                 | 52x          | 38x to 95x           | skips missing values unless `na.rm = FALSE`; returns a named vector sorted by group              |
| `ave(x, g, FUN = cumsum)`                                  | `collapse::fcumsum(x, g)`               | 29x          | 16x to 51x           | last digits can differ; carries on after a missing value instead of returning `NA` from there on |
| `dplyr`: `summarise(median(x), .by = g)`, 1,000,000 groups | `data.table`: `DT[, median(x), by = g]` | 24x          | 21x to 30x           | call the statistic directly inside the brackets                                                  |
| `lapply(split(x, g), mean)`, 100,000 groups                | `rowsum(x, g) / tabulate(g)`, base R    | 3.9x         | 2.7x to 5.4x         | groups must be numbered 1, 2, 3 without gaps                                                     |

## Rows and columns of a matrix

| Instead of            | Use                    | Times faster | Range over platforms | What to know                            |
| :-------------------- | :--------------------- | :----------- | :------------------- | :-------------------------------------- |
| `apply(m, 1, mean)`   | `rowMeans(m)`, base R  | 150x         | 37x to 570x          |                                         |
| `apply(m, 1, median)` | `Rfast::rowMedians(m)` | 19x          | 15x to 36x           | last digits can differ; drops the names |
| `apply(m, 2, var)`    | `Rfast::colVars(m)`    | 9.7x         | 4.3x to 91x          | last digits can differ; drops the names |

## Loops over elements

| Instead of                                             | Use                                     | Times faster | Range over platforms | What to know                                                                       |
| :----------------------------------------------------- | :-------------------------------------- | :----------- | :------------------- | :--------------------------------------------------------------------------------- |
| `mapply(min, a, b)`                                    | `pmin(a, b)`, base R                    | 117x         | 76x to 162x          |                                                                                    |
| `sapply(x, function(v) if (v > 0.5) v * 2 else v + 1)` | `ifelse(x > 0.5, x * 2, x + 1)`, base R | 20x          | 8.3x to 34x          |                                                                                    |
| `sapply(x, switch, ...)` to recode values              | `new[match(x, old)]`, base R            | 18x          | 13x to 39x           | values that are not in `old` become `NA`                                           |
| `ifelse(test, a, b)`                                   | `data.table::fifelse(test, a, b)`       | 4.5x         | 3.2x to 7.1x         | keeps dates as dates; stops when one of `a` and `b` is text and the other a number |

## Combining tables

| Instead of                                  | Use                              | Times faster | Range over platforms | What to know                                                                            |
| :------------------------------------------ | :------------------------------- | :----------- | :------------------- | :-------------------------------------------------------------------------------------- |
| `Reduce(rbind, dfs)`, 1,000 pieces          | `purrr::list_rbind(dfs)`         | 68x          | 52x to 99x           |                                                                                         |
| `Reduce(merge, tables)`, 20 tables          | `Reduce(collapse::join, tables)` | 30x          | 22x to 60x           | a left join unless `how = "inner"`; keeps only the first match unless `multiple = TRUE` |
| `do.call(rbind, dfs)`, 1,000 pieces         | `data.table::rbindlist(dfs)`     | 28x          | 21x to 37x           | matches columns by position unless `use.names = TRUE`; returns a data.table             |
| `dplyr::left_join(x, y)`, one match per row | `collapse::join(x, y)`           | 6.4x         | 5.2x to 7.7x         | keeps only the first match unless `multiple = TRUE`                                     |

## Sorting and matching

| Instead of                            | Use                                  | Times faster | Range over platforms | What to know                                                        |
| :------------------------------------ | :----------------------------------- | :----------- | :------------------- | :------------------------------------------------------------------ |
| `order(x)` for text                   | `order(x, method = "radix")`, base R | 191x         | 116x to 353x         | another order: capitals come before small letters, on every machine |
| `table(x)` for text                   | `collapse::fcount(x)`                | 39x          | 31x to 56x           | returns a data frame, not a table; counts missing values too        |
| `match(x, table)` for decimal numbers | `collapse::fmatch(x, table)`         | 2.6x         | 2.2x to 3.5x         |                                                                     |
| `unique(x)` for whole numbers         | `collapse::funique(x)`               | 2.2x         | 1.5x to 5.0x         |                                                                     |

Source: [`vectorize/results/b2_groups.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/vectorize/results/b2_groups.csv), [`fastfns/results/b4_ifelse_lag.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/fastfns/results/b4_ifelse_lag.csv), [`vectorize/results/b3_elementwise.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/vectorize/results/b3_elementwise.csv), [`fastfns/results/b2_matrix.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/fastfns/results/b2_matrix.csv), [`vectorize/results/b4_pairs.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/vectorize/results/b4_pairs.csv), [`vectorize/results/b1_rbind.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/vectorize/results/b1_rbind.csv), [`fastfns/results/b4_join.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/fastfns/results/b4_join.csv), [`vectorize/results/b7_join_cbind.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/vectorize/results/b7_join_cbind.csv), [`fastfns/results/b3_sortuniq.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/fastfns/results/b3_sortuniq.csv): 9 platforms, run 2026-12-23; [`fastfns/results/b1_grouped.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/fastfns/results/b1_grouped.csv): 7 platforms, run 2026-12-23.

The topic pages compare more functions and sizes: [fast functions](../benchmarks/fastfns.md) and [vectorization](../benchmarks/vectorize.md).

## Before you replace anything

* Find out where the time goes first, for example with `profvis::profvis()`. A function that takes a millisecond is not worth replacing.

* Compare old and new results on your own data, including missing values, empty groups and the order of rows:

  ```{.r .code-overflow-wrap}
  old <- tapply(x, g, mean)
  new <- collapse::fmean(x, g)
  all.equal(c(old), new)
  bench::mark(tapply(x, g, mean), collapse::fmean(x, g), check = FALSE)
  ```

* A loop that needs the result of the step before cannot be vectorized, but it can be compiled. See below.

## Loops that depend on the previous step

::: {}

::: {.cell-output-display}

| Function                  | Time   | Compared with for loop | Range over platforms (times faster) | Same result |
| :------------------------ | :----- | :--------------------- | :---------------------------------- | :---------- |
| Reduce(accumulate = TRUE) | 1.2 s  | 6.2x slower            | 0.1x to 0.2x                        | yes         |
| vapply() with \<\<-       | 531 ms | 2.5x slower            | 0.2x to 0.5x                        | yes         |
| for loop                  | 199 ms |                        |                                     | yes         |
| Rcpp function             | 3 ms   | 70x faster             | 57x to 224x                         | yes         |

:::

:::

Source: [`vectorize/results/b8_sequential.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/vectorize/results/b8_sequential.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

1,000,000 steps.

`Reduce()` and `vapply()` are no shortcut: here they took 6.2x and 2.5x the time of a plain `for` loop that fills a vector of known length. For long vectors, use a few lines of C++:

```{.r .code-overflow-wrap}
Rcpp::cppFunction("
NumericVector running_total(NumericVector x) {
  int n = x.size(); NumericVector y(n); double s = 0;
  for (int i = 0; i < n; i++) { s = std::max(s + x[i], 0.0); y[i] = s; }
  return y;
}")
```

Compiling the two functions took 4 to 16 seconds, and every new R session has to do it again, so it pays for long loops or many calls. A compiled function cannot be sent to another R process: in parallel code, compile it on each worker or put it in a package. Check for a built-in function first: for exponential smoothing with weight `a` for the newest value, `stats::filter(a * x, 1 - a, method = "recursive", init = x[1])` was 2.5x faster than the loop, without a compiler.
