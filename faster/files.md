# Reading, writing and storing data

## Reading a CSV file

A file of 500,000 rows and 6 columns (25 MB):

::: {}

::: {.cell-output-display}

| Function                                       | Time   | Compared with read.csv() | Range over platforms (times faster) | Same result |
| :--------------------------------------------- | :----- | :----------------------- | :---------------------------------- | :---------- |
| read.csv()                                     | 1.6 s  |                          |                                     | yes         |
| duckdb: read\_csv() in SQL, up to 4 threads    | 330 ms | 4.3x faster              | 3.6x to 5.5x                        | yes         |
| readr::read\_csv(), up to 4 threads            | 230 ms | 5.9x faster              | 4.4x to 7.5x                        | yes         |
| data.table::fread(), 1 thread                  | 132 ms | 11x faster               | 8.5x to 12x                         | yes         |
| data.table::fread(), up to 4 threads           | 107 ms | 13x faster               | 12x to 19x                          | yes         |
| arrow::read\_csv\_arrow(), up to 4 threads     | 97 ms  | 13x faster               | 6.5x to 16x                         | yes         |
| nanoparquet::read\_parquet() of a parquet copy | 76 ms  | 17x faster               | 14x to 21x                          | yes         |

:::

:::

Source: [`textfiles/results/text.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/textfiles/results/text.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

Same result: the same number of rows, column sums, text lengths and groups.

If you need only some columns, say so. With 2 of the 6 columns:

::: {}

::: {.cell-output-display}

| Function                                          | Time   | Compared with read.csv() | Range over platforms (times faster) | Same result |
| :------------------------------------------------ | :----- | :----------------------- | :---------------------------------- | :---------- |
| read.csv(colClasses = \"NULL\")                   | 446 ms |                          |                                     | yes         |
| duckdb: read\_csv() in SQL, up to 4 threads       | 174 ms | 2.6x faster              | 2.3x to 3.4x                        | yes         |
| readr::read\_csv(col\_select = ), up to 4 threads | 72 ms  | 5.5x faster              | 4.2x to 6.6x                        | yes         |
| data.table::fread(select = ), up to 4 threads     | 27 ms  | 16x faster               | 15x to 28x                          | yes         |
| nanoparquet::read\_parquet() of a parquet copy    | 17 ms  | 31x faster               | 26x to 43x                          | yes         |

:::

:::

If you read the same file more than a few times, make a parquet copy once and read that. The copy keeps the column types, so they no longer have to be guessed, and it is smaller (14 MB). It also needs only one thread to be quick: reading it took 76 ms for the whole table and 17 ms for two columns; `fread()` with up to 4 threads took 107 ms and 27 ms.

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
| write.csv()                           | 801 ms |                           |                                     | yes         |
| data.table::fwrite(), 1 thread        | 206 ms | 5.8x faster               | 3.8x to 28x                         | yes         |
| readr::write\_csv(), up to 4 threads  | 165 ms | 7.8x faster               | 4.7x to 27x                         | yes         |
| data.table::fwrite(), up to 4 threads | 130 ms | 13x faster                | 6.1x to 73x                         | yes         |

:::

:::

Source: [`textfiles/results/text.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/textfiles/results/text.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

## Turning text into dates

Long columns often hold few distinct dates. Convert each distinct value once:

```{.r .code-overflow-wrap}
u <- unique(x)
dates <- as.Date(u)[match(x, u)]
```

::: {}

::: {.cell-output-display}

| Function                                  | Time  | Compared with as.Date(x) | Range over platforms (times faster) | Same result |
| :---------------------------------------- | :---- | :----------------------- | :---------------------------------- | :---------- |
| as.Date(x)                                | 1.6 s |                          |                                     | yes         |
| as.Date(x, format = \"%Y-%m-%d\")         | 1.6 s | 1.0x faster              | 0.6x to 1.1x                        | yes         |
| readr::parse\_date(x)                     | 96 ms | 13x faster               | 2.0x to 21x                         | yes         |
| lubridate::ymd(x)                         | 45 ms | 28x faster               | 4.4x to 41x                         | yes         |
| as.Date(unique(x))\[match(x, unique(x))\] | 16 ms | 77x faster               | 11x to 111x                         | yes         |

:::

:::

Source: [`textfiles/results/text.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/textfiles/results/text.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

The same trick works for any slow function that is applied to a long vector with few distinct values.

## Saving R objects

How many times faster than `saveRDS()` and `readRDS()`:

::: {}

::: {.cell-output-display}

| Function                       | Numbers: write | Numbers: read | Numbers: file | Text: write | Text: read | Text: file |
| :----------------------------- | :------------- | :------------ | :------------ | :---------- | :--------- | :--------- |
| `saveRDS()`                    |                |               | 102 MB        |             |            | 29 MB      |
| `saveRDS(compress = FALSE)`    | 15x            | 5.3x          | 134 MB        | 12x         | 2.5x       | 88 MB      |
| `qs2::qs_save()`, 1 thread     | 13x            | 4.7x          | 94 MB         | 5.6x        | 2.4x       | 25 MB      |
| `qs2::qs_save()`, 4 threads    | 17x            | 11x           | 94 MB         | 13x         | 3.2x       | 25 MB      |
| `nanoparquet::write_parquet()` | 9.5x           | 6.8x          | 122 MB        | 8.7x        | 2.2x       | 43 MB      |
| `arrow::write_parquet()`       | 7.9x           | 7.4x          | 131 MB        | 7.0x        | 2.6x       | 43 MB      |

:::

:::

Source: [`storage/results/storage.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/storage/results/storage.csv): 9 platforms, run 2026-12-23.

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

Source: [`storage/results/types.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/storage/results/types.csv): 9 platforms, run 2026-12-23.

If a factor, a time zone or a label matters, check it after the first read, or store the table with `qs2`.
