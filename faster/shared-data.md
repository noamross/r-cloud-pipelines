# One big table that many steps use

This page is for pipelines built with [\{targets\}](https://books.ropensci.org/targets/), where one step (a *target*) makes a big table and several later steps each need some of its columns or rows. By default every later step loads the whole table. With parallel *workers* (background R processes), each worker loads its own copy.

## Which layout to use

| Situation                                                        | Store the table as                                                                                                              |
| ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| The usual case                                                   | one parquet file; each step reads only its columns and rows                                                                     |
| New data arrives for a few keys, and the steps are slow          | one parquet file per key, so that only the steps for those keys rerun                                                           |
| Many steps on one machine use most of the table, in one long run | shared memory ([mori](https://github.com/r-lib/mori), [example](#shared-memory))                                                |
| Very many steps of a few milliseconds each                       | anything, with the steps grouped into a few targets, because each target [costs time of its own](../benchmarks/targets_mech.md) |
| Only one step uses the table, or it is small                     | an ordinary target                                                                                                              |

One parquet file also keeps the pipeline short: one target for the file, no branches, and any tool can open it.

```{.r .code-overflow-wrap}
# _targets.R
library(targets)

write_big <- function(d, path) {
  nanoparquet::write_parquet(d, path)
  path
}
read_part <- function(path, id) {
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  DBI::dbExecute(con, "SET threads = 1")  # the workers already use the cores
  DBI::dbGetQuery(con, "SELECT x1, x2 FROM read_parquet(?) WHERE key = ?", params = list(path, id))
}

list(
  tar_target(big_file, write_big(make_big_table(), "big.parquet"), format = "file"),
  tar_target(total_a, colSums(read_part(big_file, "a"))),
  tar_target(total_b, colSums(read_part(big_file, "b")))
)
```

`format = "file"` makes \{targets\} track the content of the file, so the readers rerun when it changes.

## Measured

A table of 1,200,000 rows and 12 columns, two of them text. Eight readers each use 2 columns and one of 8 keys, and then work for 0.2 seconds.

::: {}

::: {.cell-output-display}

| Layout                                    | Build everything | Edit all 8 readers | Edit one reader | New data for one key |
| :---------------------------------------- | :--------------- | :----------------- | :-------------- | :------------------- |
| whole object, qs format                   | 11.7 s           | 8.7 s              | 4.5 s           | 12.1 s               |
| one parquet file, readers use nanoparquet | 7.0 s            | 4.1 s              | 3.1 s           | 7.4 s                |
| one parquet file, readers use duckdb      | 6.8 s            | 4.0 s              | 2.8 s           | 7.2 s                |
| shared memory (mori)                      | 7.5 s            | 5.4 s              | 4.3 s           | 7.6 s                |
| tar\_group branches                       | 10.8 s           | 6.6 s              | 4.8 s           | 8.9 s                |
| one parquet file per key                  | 7.7 s            | 3.7 s              | 2.7 s           | 6.2 s                |
| one target, inner pool (mizu)             | 8.9 s            | 6.7 s              | 6.8 s           | 9.2 s                |

:::

:::

Source: [`targets_mech/results/c11_partial_readers.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/targets_mech/results/c11_partial_readers.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

Seconds for one `tar_make()` with up to 3 workers, start-up included.

Number of targets that ran:

::: {}

::: {.cell-output-display}

| Layout                                    | Build everything | Edit all 8 readers | Edit one reader | New data for one key |
| :---------------------------------------- | :--------------- | :----------------- | :-------------- | :------------------- |
| whole object, qs format                   | 9                | 8                  | 1               | 9                    |
| one parquet file, readers use nanoparquet | 9                | 8                  | 1               | 9                    |
| one parquet file, readers use duckdb      | 9                | 8                  | 1               | 9                    |
| shared memory (mori)                      | 9                | 8                  | 1               | 9                    |
| tar\_group branches                       | 9                | 8                  | 1               | 2                    |
| one parquet file per key                  | 17               | 8                  | 1               | 3                    |
| one target, inner pool (mizu)             | 2                | 1                  | 1               | 2                    |

:::

:::

* Against storing the whole object, one parquet file was 1.7x faster for the full build and 2.2x faster after editing the readers.
* Shared memory saves reading the table again for each reader, but every new R session has to load and share it again, however little has to run.
* One file per key adds targets to the full build (7.7 s, against 6.8 s with one file) and reruns fewer of them when one key changes (6.2 s against 7.2 s). The longer the readers take, the more it saves.
* Branches from `tar_group` rerun the fewest targets, but the whole table is still stored as one object first, and that slows down every step.
* Parquet keeps numbers, text, dates and logicals, but not every R class. See [which formats keep what](files.md#which-formats-keep-what).

## Shared memory {#shared-memory}

This layout pays when the steps use most of the table, so that a parquet file would be read almost whole each time. The main process reads the table once and all workers on the machine use that one copy:

```{.r .code-overflow-wrap}
shared <- tar_format(
  read = function(path) { x <- mori::share(qs2::qs_read(path)); gc(); x },
  write = function(object, path) { qs2::qs_save(rlang::duplicate(object), path); gc() }  # store the data, not its address
)
list(
  tar_target(big, mori::share(make_big_table()), format = shared, memory = "persistent",
    deployment = "main", storage = "main", retrieval = "main"),
  tar_target(means, colMeans(big[c("x1", "x2")]), retrieval = "main")  # the worker gets only the address
)
```

`gc()` frees the private copies that are left in the main process. One shared copy saves more memory the more workers there are. Against a copy in each worker, the peak for a 300 MB table was 6% lower with 3 workers and 19% lower with 6.

Source: [`targets_mech/results/c5_mori_linux.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/targets_mech/results/c5_mori_linux.csv): one machine (Linux aarch64, 6 cores, R 4.6.2), run 2026-12-23; not yet run on the other platforms.

Shared memory does not work across machines. A script that reads such a target with `tar_read()` has to set `Sys.setenv(TAR_ASK = "false")` first, because \{targets\} asks before it runs the code of a custom format.

## Branches that each filter the same table

A common pattern maps over keys and filters a big table in each branch:

```{.r .code-overflow-wrap}
tar_target(part, summarise_key(big[big$key == keys, ]), pattern = map(keys))
```

With parallel workers and the default settings, the main R process reads the table once for each branch and sends it to a worker. With 12 branches:

::: {}

::: {.cell-output-display}

| Setting                                     | Time   | Peak memory of all processes | Reads of the whole table |
| :------------------------------------------ | :----- | :--------------------------- | :----------------------- |
| whole table, default retrieval              | 25.5 s | 1.7 GB                       | 12                       |
| whole table, retrieval = \"worker\"         | 10.8 s | 1.2 GB                       | 12                       |
| one parquet file, each branch reads its key | 4.0 s  | 0.9 GB                       | 0                        |

:::

:::

Source: [`targets_mech/results/c12_keys_filter.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/targets_mech/results/c12_keys_filter.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

Adding `retrieval = "worker"` to the branched target is the quick fix (2.3x faster here). This table has text columns, which are slow to read and to send. With numbers only, expect the gain in memory rather than in time. Reading each key from a parquet file is better (6.2x), because no worker has to hold the whole table, and the main process does not send it.

## Rasters

The same idea works for a big raster: store it as a GeoTIFF and let each step read only its window, for example with `terra::values(r, row = 1, nrows = 250)`. Either use a `format = "file"` target and call `terra::rast(path)` in each step, or let `geotargets::tar_terra_rast()` store the file and hand each step an open raster.

::: {}

::: {.cell-output-display}

| Layout                                               | Build everything | Edit all 8 readers | Peak memory of all processes |
| :--------------------------------------------------- | :--------------- | :----------------- | :--------------------------- |
| terra::wrap(), stored as qs                          | 12.4 s           | 8.9 s              | 2.2 GB                       |
| GeoTIFF as a file target                             | 11.4 s           | 7.6 s              | 1.4 GB                       |
| geotargets::tar\_terra\_rast()                       | 13.4 s           | 9.7 s              | 1.5 GB                       |
| geotargets::tar\_terra\_rast(), retrieval = \"main\" | 17.5 s           | 17.3 s             | 2.7 GB                       |

:::

:::

Source: [`targets_mech/results/c15_rasters.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/targets_mech/results/c15_rasters.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

Eight readers each use an eighth of the rows of a raster with 16,000,000 values (128 MB in memory).

What a file saves is mostly memory: `terra::wrap()` copies the whole raster into the store, and back into memory for every step. `retrieval = "main"` makes the main process read the whole raster and send it to each worker, so leave it at the default, or set `"worker"` for branches.

An ordinary target cannot store a `SpatRaster` at all: the object only holds a pointer to memory outside R, which is lost when it is saved.

## Big results of an SQL query

If a query makes the table, let duckdb write the file. The rows then never pass through R:

```{.r .code-overflow-wrap}
write_query <- function(input, output) {
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
  sql <- "COPY (SELECT id, x + y AS z FROM '%s' ORDER BY id) TO '%s' (FORMAT parquet)"
  DBI::dbExecute(con, sprintf(sql, input, output))
  output
}

tar_target(result, write_query(big_file, "result.parquet"), format = "file")
```

Pass the input file as an argument, as here. \{targets\} finds dependencies by the names in the command. If the file name stands only inside the SQL text, the query does not run again when the file changes. `ORDER BY` keeps the output [the same on every run](repeatable.md).

::: {}

::: {.cell-output-display}

| How the result is stored                         | 2,500,000 rows of result | 50,000 rows of result |
| :----------------------------------------------- | :----------------------- | :-------------------- |
| dbGetQuery(), then nanoparquet::write\_parquet() | 939 ms                   | 161 ms                |
| dbGetQuery(), then arrow::write\_parquet()       | 986 ms                   | 169 ms                |
| dbGetQuery(), then qs2::qs\_save()               | 777 ms                   | 161 ms                |
| COPY (...) TO, duckdb writes the file            | 273 ms                   | 159 ms                |
| COPY (...) TO, all on 1 thread                   | 631 ms                   | 383 ms                |
| dbGetQuery(), then nanoparquet, all on 1 thread  | 941 ms                   | 382 ms                |

:::

:::

Source: [`remote/results/copy.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/remote/results/copy.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

The query ran on up to 4 threads where the table does not say 1.

Part of the gain comes from threads: duckdb writes the file with several, the R packages with one. With everything on one thread, `COPY` was 1.4x faster for the big result. It also needs less memory, because R never holds the rows. For the small result, `COPY` took 159 ms and the way through R 161 ms.
