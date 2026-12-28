# Reading, writing and storing data

## Reading a CSV file

A file of 500,000 rows and 6 columns (25 MB):

::: {}

::: {.cell-output-display}

| Function                                       | Time   | Compared with read.csv() | Range over platforms (times faster) | Same result |
| :--------------------------------------------- | :----- | :----------------------- | :---------------------------------- | :---------- |
| read.csv()                                     | 1.5 s  |                          |                                     | yes         |
| duckdb: read\_csv() in SQL, up to 4 threads    | 363 ms | 4.5x faster              | 4.2x to 5.4x                        | yes         |
| readr::read\_csv(), up to 4 threads            | 262 ms | 6.1x faster              | 5.2x to 8.3x                        | yes         |
| data.table::fread(), 1 thread                  | 138 ms | 11x faster               | 7.8x to 14x                         | yes         |
| arrow::read\_csv\_arrow(), up to 4 threads     | 124 ms | 13x faster               | 6.9x to 16x                         | yes         |
| data.table::fread(), up to 4 threads           | 118 ms | 14x faster               | 11x to 23x                          | yes         |
| nanoparquet::read\_parquet() of a parquet copy | 90 ms  | 18x faster               | 14x to 22x                          | yes         |

:::

:::

Source: [`textfiles/results/text.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/textfiles/results/text.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

Same result: the same number of rows, column sums, text lengths and groups.

If you need only some columns, say so. With 2 of the 6 columns:

::: {}

::: {.cell-output-display}

| Function                                          | Time   | Compared with read.csv() | Range over platforms (times faster) | Same result |
| :------------------------------------------------ | :----- | :----------------------- | :---------------------------------- | :---------- |
| read.csv(colClasses = \"NULL\")                   | 526 ms |                          |                                     | yes         |
| duckdb: read\_csv() in SQL, up to 4 threads       | 216 ms | 2.6x faster              | 2.3x to 3.4x                        | yes         |
| readr::read\_csv(col\_select = ), up to 4 threads | 99 ms  | 5.5x faster              | 4.2x to 6.7x                        | yes         |
| data.table::fread(select = ), up to 4 threads     | 36 ms  | 19x faster               | 8.2x to 26x                         | yes         |
| nanoparquet::read\_parquet() of a parquet copy    | 16 ms  | 31x faster               | 29x to 44x                          | yes         |

:::

:::

If you read the same file more than a few times, make a parquet copy once and read that. The copy keeps the column types, so they no longer have to be guessed, and it is smaller (14 MB). It also needs only one thread to be quick: reading it took 90 ms for the whole table and 16 ms for two columns; `fread()` with up to 4 threads took 118 ms and 36 ms.

```{.r .code-overflow-wrap}
d <- data.table::fread("in.csv")
nanoparquet::write_parquet(d, "in.parquet")
d2 <- nanoparquet::read_parquet("in.parquet", col_select = c("g", "x"))
```

## Writing a CSV file

::: {}

::: {.cell-output-display}

| Function                              | Time   | Compared with write.csv() | Range over platforms (times faster) | Same result |
| :------------------------------------ | :----- | :------------------------ | :---------------------------------- | :---------- |
| write.csv()                           | 883 ms |                           |                                     | yes         |
| data.table::fwrite(), 1 thread        | 145 ms | 6.1x faster               | 3.8x to 29x                         | yes         |
| readr::write\_csv(), up to 4 threads  | 102 ms | 7.7x faster               | 4.7x to 36x                         | yes         |
| data.table::fwrite(), up to 4 threads | 61 ms  | 14x faster                | 6.1x to 65x                         | yes         |

:::

:::

Source: [`textfiles/results/text.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/textfiles/results/text.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

## Turning text into dates

Long columns often hold few distinct dates. Convert each distinct value once:

```{.r .code-overflow-wrap}
u <- unique(x)
dates <- as.Date(u)[match(x, u)]
```

::: {}

::: {.cell-output-display}

| Function                                  | Time   | Compared with as.Date(x) | Range over platforms (times faster) | Same result |
| :---------------------------------------- | :----- | :----------------------- | :---------------------------------- | :---------- |
| as.Date(x)                                | 1.8 s  |                          |                                     | yes         |
| as.Date(x, format = \"%Y-%m-%d\")         | 1.8 s  | 1.0x faster              | 0.6x to 1.1x                        | yes         |
| readr::parse\_date(x)                     | 117 ms | 15x faster               | 2.0x to 21x                         | yes         |
| lubridate::ymd(x)                         | 63 ms  | 28x faster               | 4.4x to 41x                         | yes         |
| as.Date(unique(x))\[match(x, unique(x))\] | 20 ms  | 60x faster               | 11x to 95x                          | yes         |

:::

:::

Source: [`textfiles/results/text.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/textfiles/results/text.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

The same trick works for any slow function that is applied to a long vector with few distinct values.

## Saving R objects

How many times faster than `saveRDS()` and `readRDS()`:

::: {}

::: {.cell-output-display}

| Function                       | Numbers: write | Numbers: read | Numbers: file | Text: write | Text: read | Text: file |
| :----------------------------- | :------------- | :------------ | :------------ | :---------- | :--------- | :--------- |
| `saveRDS()`                    |                |               | 102 MB        |             |            | 29 MB      |
| `saveRDS(compress = FALSE)`    | 20x            | 5.0x          | 134 MB        | 15x         | 2.6x       | 88 MB      |
| `qs2::qs_save()`, 1 thread     | 12x            | 5.0x          | 94 MB         | 5.8x        | 2.2x       | 25 MB      |
| `qs2::qs_save()`, 4 threads    | 14x            | 12x           | 94 MB         | 14x         | 3.3x       | 25 MB      |
| `nanoparquet::write_parquet()` | 9.4x           | 7.5x          | 122 MB        | 7.7x        | 2.2x       | 43 MB      |
| `arrow::write_parquet()`       | 9.6x           | 7.4x          | 131 MB        | 6.8x        | 2.7x       | 43 MB      |

:::

:::

Source: [`storage/results/storage.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/storage/results/storage.csv): 9 platforms, run 2026-12-23, 2026-12-28.

Numbers: 10 columns of random numbers and integers. Text: a table with a long text column.

* `qs2` stores any R object and is the simplest replacement for `saveRDS()`.
* Parquet stores tables only. In return, a reader can load some of the columns or rows, and other software can open the file.
* Without compression `saveRDS()` is much faster but makes larger files. That is fine for a local disk.

More formats and the effect of threads are on the [storage page](../benchmarks/storage.md).

## Which formats keep what

A column of each type was written and read again. "Yes" means that the result is identical to the original.

::: {}

::: {.cell-output-display}

| Type                          | saveRDS() | qs2::qs\_save() | nanoparquet                             | arrow (parquet)            | duckdb (parquet)                        | CSV, data.table                         | CSV, readr                              |
| :---------------------------- | :-------- | :-------------- | :-------------------------------------- | :------------------------- | :-------------------------------------- | :-------------------------------------- | :-------------------------------------- |
| whole numbers (integer)       | yes       | yes             | yes                                     | yes                        | yes                                     | yes                                     | **becomes numeric**                     |
| decimal numbers               | yes       | yes             | yes                                     | yes                        | yes                                     | yes, but the last digits can differ     | yes                                     |
| text                          | yes       | yes             | yes                                     | yes                        | yes                                     | yes                                     | **empty text becomes missing**          |
| true/false                    | yes       | yes             | yes                                     | yes                        | yes                                     | yes                                     | yes                                     |
| factor                        | yes       | yes             | yes                                     | yes                        | **becomes character**                   | **becomes character**                   | **becomes character**                   |
| ordered factor                | yes       | yes             | **becomes factor**                      | yes                        | **becomes character**                   | **becomes character**                   | **becomes character**                   |
| date                          | yes       | yes             | yes, but stored as integer, not double  | yes                        | yes                                     | **becomes IDate**                       | yes                                     |
| date-time, UTC                | yes       | yes             | yes                                     | yes                        | yes                                     | yes                                     | **fractions of a second lost**          |
| date-time, other time zone    | yes       | yes             | **same instant, time zone becomes UTC** | yes                        | **same instant, time zone becomes UTC** | **same instant, time zone becomes UTC** | **same instant, time zone becomes UTC** |
| duration (difftime)           | yes       | yes             | yes, but unit becomes secs              | yes, but unit becomes secs | yes, but unit becomes secs              | **becomes numeric**                     | **becomes numeric**                     |
| 64-bit whole number (bit64)   | yes       | yes             | **becomes numeric**                     | yes                        | **becomes numeric**                     | yes                                     | **becomes numeric**                     |
| list of vectors               | yes       | yes             | yes                                     | **becomes arrow\_list**    | yes                                     | **becomes character**                   | **becomes logical**                     |
| column with a label attribute | yes       | yes             | **attribute lost: label**               | yes                        | **attribute lost: label**               | **attribute lost: label**               | **attribute lost: label**               |

:::

:::

Source: [`storage/results/types.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/storage/results/types.csv): 9 platforms, run 2026-12-23, 2026-12-28.

If a factor, a time zone or a label matters, check it after the first read, or store the table with `qs2`.
