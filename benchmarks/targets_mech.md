# Pipeline mechanics

Small targets pipelines built end to end, where the methods are mostly pipeline settings (worker counts, memory and storage options, branching and batching) and the time is the wall time of one build; plus parallel loops inside a single target.

**How to read the charts.** Each panel is one task, at the largest size each platform ran. Each row is one method, with the fastest at the top. Each dot is one platform, placed at that method's time divided by the fastest method's time on the same platform, so 1x is the fastest and 10x took ten times as long. The black bar and the number beside the method name give the median across platforms. Dots close together mean the ranking holds everywhere; dots spread apart mean it depends on the platform. The scale is logarithmic. Absolute times are not shown because the runners are shared virtual machines of different speeds.

Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).

## Worker count and per-target overhead

Times a whole tar\_make() on pipelines of many targets: 24 targets of 2 s of CPU each (24x2s) and 200 targets of 20 ms each (200x20ms), both ending in a combine target. Methods vary the number of workers (nproc, using crew) against a serial run, and for the tiny targets whether targets run on a worker or in the main process (deployment).

Each method is a pipeline configuration (serial or a number of crew workers, with or without main-process deployment), and the time is the wall-clock time of tar\_make(); a lower time means a faster pipeline.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c1_nproc.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c1_nproc.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [parallelism](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/parallelism.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task     | n   | Fastest                                            | Next                 | Slowest                               |
| :------- | :-- | :------------------------------------------------- | :------------------- | :------------------------------------ |
| 24x2s    | 24  | nproc=4 (crew) (fastest on 7 of 9)                 | nproc=3 (crew), 1.0x | nproc=1 crew 1 worker, 3.1x           |
| 200x20ms | 200 | crew nproc=4 deployment worker (fastest on 6 of 9) | serial, 1.1x         | crew 1 worker deployment worker, 1.7x |

![Worker count and per-target overhead. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c1_nproc-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 2 tasks from targets_mech/results/c1_nproc.csv"}

## Parallel maps inside one target with mizu

Times parallel loops on one machine with up to 4 workers, comparing mizu (shared-memory pool) with mirai, a PSOCK cluster, forking (mclapply) and serial lapply. Tasks: pool\_start (start workers, run trivial tasks, stop), map\_tiny (1e5 elements of a few microseconds), map\_medium and map\_skewed (240 elements; the skewed ones cost more at higher index), map\_bigconst (16 tasks that each scan a big data frame, with several ways of passing the data), and in\_target\_main and in\_target\_crew\_worker (500000 tiny elements inside one target, run in the main process or on a crew worker).

Methods are the tools and the way data is passed to workers, not pipeline settings; a lower time means a faster loop, and serial lapply is the baseline.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c10_mizu.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c10_mizu.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [parallelism](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/parallelism.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                     | n       | Fastest                                    | Next                                    | Slowest                                |
| :----------------------- | :------ | :----------------------------------------- | :-------------------------------------- | :------------------------------------- |
| pool\_start              | 3 to 4  | parallel PSOCK cluster (fastest on 9 of 9) | mizu\_pool, 1.2x                        | mirai daemons, 2.2x                    |
| map\_medium              | 240     | mizu\_map .template (fastest on 6 of 9)    | parLapply (PSOCK, chunked), 1.0x        | lapply (serial), 2.5x                  |
| map\_skewed              | 240     | mizu\_map .template (fastest on 7 of 9)    | mirai\_map, 1.0x                        | lapply (serial), 2.4x                  |
| map\_bigconst            | 19      | mizu\_map constant (fastest on 6 of 9)     | mclapply (fork), 1.1x                   | mirai\_map .args (copy per task), 2.5x |
| map\_tiny                | 100,000 | mizu\_map .template (fastest on 9 of 9)    | mirai\_map over W chunks, 1.2x          | mirai\_map, 86x                        |
| in\_target\_main         | 500,000 | mizu pool in target (fastest on 9 of 9)    | mirai daemons in target, W chunks, 1.3x | lapply (serial), 1.8x                  |
| in\_target\_crew\_worker | 500,000 | mizu pool in target (fastest on 9 of 9)    | mirai daemons in target, W chunks, 1.3x | lapply (serial), 1.9x                  |

![Parallel maps inside one target with mizu. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c10_mizu-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 7 tasks from targets_mech/results/c10_mizu.csv"}

## One big table and eight partial readers

Times a pipeline in which one target makes a table of 1,200,000 rows and 12 columns and eight targets each use 2 columns and one of 8 keys, for seven ways of storing the table. Tasks: the full build, and rebuilds after editing all readers, one reader, or the data of one key.

Methods are storage layouts. All give the same values. Rebuild times include starting the workers.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c11_partial_readers.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c11_partial_readers.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [One big table that many steps use](../faster/shared-data.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                       | n         | Fastest                                                  | Next                                            | Slowest                             |
| :------------------------- | :-------- | :------------------------------------------------------- | :---------------------------------------------- | :---------------------------------- |
| build everything           | 1,200,000 | one parquet file, readers use duckdb (fastest on 8 of 9) | one parquet file, readers use nanoparquet, 1.0x | whole object, qs format, 1.7x       |
| after editing every reader | 1,200,000 | one parquet file per key (fastest on 9 of 9)             | one parquet file, readers use duckdb, 1.1x      | whole object, qs format, 2.4x       |
| after editing one reader   | 1,200,000 | one parquet file per key (fastest on 7 of 9)             | one parquet file, readers use duckdb, 1.0x      | one target, inner pool (mizu), 2.4x |
| after new data for one key | 1,200,000 | one parquet file per key (fastest on 8 of 9)             | one parquet file, readers use duckdb, 1.1x      | whole object, qs format, 1.8x       |

![One big table and eight partial readers. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c11_partial_readers-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 4 tasks from targets_mech/results/c11_partial_readers.csv"}

## Branches that filter one big table

Times 12 dynamic branches that map over keys and each filter the same table, with the default settings, with worker retrieval, and reading from a parquet file.

The table is built before the clock starts.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c12_keys_filter.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c12_keys_filter.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [One big table that many steps use](../faster/shared-data.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                           | n         | Fastest                                                         | Next                                      | Slowest                              |
| :--------------------------------------------- | :-------- | :-------------------------------------------------------------- | :---------------------------------------- | :----------------------------------- |
| 12 branches, each filters one big table by key | 1,200,000 | one parquet file, each branch reads its key (fastest on 9 of 9) | whole table, retrieval = \"worker\", 2.7x | whole table, default retrieval, 6.2x |

![Branches that filter one big table. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c12_keys_filter-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from targets_mech/results/c12_keys_filter.csv"}

## The cost of a small edit

Times one tar\_make() call when a single quick target out of about 940 is out of date, with and without parallel workers and a separate R process.

Methods are ways of calling tar\_make(). The work itself takes almost no time, so this is the fixed cost of a rebuild.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c13_edit_loop.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c13_edit_loop.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [Changing code without rebuilding everything](../faster/iteration.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                         | n   | Fastest                                                                  | Next                                                      | Slowest                                  |
| :--------------------------- | :-- | :----------------------------------------------------------------------- | :-------------------------------------------------------- | :--------------------------------------- |
| one changed target among 940 | 942 | tar\_make(use\_crew = FALSE, callr\_function = NULL) (fastest on 9 of 9) | tar\_make(last, use\_crew = FALSE, shortcut = TRUE), 2.5x | tar\_make() with a crew controller, 4.9x |

![The cost of a small edit. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c13_edit_loop-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from targets_mech/results/c13_edit_loop.csv"}

## What reruns after an edit or a change of version

Times tar\_make() after an edit that does not change a result, after switching back to an earlier version of the code, and in a second checkout, for different kinds of store.

Methods are store setups. The number of targets that ran is on the guide page; time mostly follows from it.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c14_versions.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c14_versions.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [Changing code without rebuilding everything](../faster/iteration.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                            | n   | Fastest                                                  | Next                         | Slowest                               |
| :---------------------------------------------- | :-- | :------------------------------------------------------- | :--------------------------- | :------------------------------------ |
| switch back to an earlier version               | 4   | CAS + metadata in git (fastest on 9 of 9)                | default store, 3.3x          | default store + metadata in git, 3.4x |
| first build in a second checkout                | 4   | shared CAS + metadata in git (fastest on 5 of 9)         | copied store, 1.0x           | empty store, 4.1x                     |
| switch back, one parquet file with 12 readers   | 13  | local file, content hash in its name (fastest on 6 of 9) | file target in the CAS, 1.0x | local file, one fixed name, 2.6x      |
| a step is edited, its result stays the same     | 4   | 4 steps in a row, edit the second (fastest on 9 of 9)    |                              |                                       |
| a column that no step uses changes              | 5   | a small step picks the column first (fastest on 9 of 9)  |                              |                                       |
| a comment is added to the file of the functions | 3   | each function on its own (fastest on 7 of 9)             | functions in a list, 1.1x    | functions in an R6 class, 1.1x        |

![What reruns after an edit or a change of version. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c14_versions-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 6 tasks from targets_mech/results/c14_versions.csv"}

## One big raster and eight partial readers

Times a pipeline in which one target makes a raster and eight targets each read an eighth of its rows, for several ways of storing the raster.

Methods are storage layouts. All give the same values.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c15_rasters.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c15_rasters.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [One big table that many steps use](../faster/shared-data.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                       | n          | Fastest                                      | Next                              | Slowest                                                    |
| :------------------------- | :--------- | :------------------------------------------- | :-------------------------------- | :--------------------------------------------------------- |
| build everything           | 16,000,000 | GeoTIFF as a file target (fastest on 8 of 9) | terra::wrap(), stored as qs, 1.1x | geotargets::tar\_terra\_rast(), retrieval = \"main\", 1.5x |
| after editing every reader | 16,000,000 | GeoTIFF as a file target (fastest on 9 of 9) | terra::wrap(), stored as qs, 1.2x | geotargets::tar\_terra\_rast(), retrieval = \"main\", 2.2x |

![One big raster and eight partial readers. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c15_rasters-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 2 tasks from targets_mech/results/c15_rasters.csv"}

## Worker start-up and package loading

Times a tar\_make() with 4 crew workers on 22 independent targets plus two targets that use dplyr or arrow, where each target takes 2 s or 0.2 s (task names 24x2s\_nproc4 and 24x0.2s\_nproc4). Methods vary whether six heavy packages are loaded globally in every worker or only in the two targets that need them, and whether workers are long-lived (tasks\_max Inf) or fresh for every target (tasks\_max 1).

Each method is a pipeline configuration for package loading and worker lifetime, and the time is the wall-clock time of tar\_make(); a lower time means less start-up cost.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c2_startup.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c2_startup.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [parallelism](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/parallelism.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task            | n   | Fastest                                                            | Next                                                 | Slowest                                      |
| :-------------- | :-- | :----------------------------------------------------------------- | :--------------------------------------------------- | :------------------------------------------- |
| 24x2s\_nproc4   | 24  | packages per-target(2 targets); tasks\_max Inf (fastest on 7 of 7) | packages global(6 heavy); tasks\_max Inf, 1.0x       | packages global(6 heavy); tasks\_max 1, 1.7x |
| 24x0.2s\_nproc4 | 24  | packages per-target(2 targets); tasks\_max Inf (fastest on 7 of 7) | packages global(6 heavy); tasks\_max Inf, 1.1x       | packages global(6 heavy); tasks\_max 1, 3.6x |
| 24x2s\_nproc3   | 24  | packages per-target(2 targets); tasks\_max Inf (fastest on 1 of 2) | packages global(6 heavy); tasks\_max Inf, 1.0x       | packages global(6 heavy); tasks\_max 1, 1.5x |
| 24x0.2s\_nproc3 | 24  | packages global(6 heavy); tasks\_max Inf (fastest on 1 of 2)       | packages per-target(2 targets); tasks\_max Inf, 1.1x | packages global(6 heavy); tasks\_max 1, 3.3x |

![Worker start-up and package loading. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c2_startup-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 4 tasks from targets_mech/results/c2_startup.csv"}

## Memory settings and where data is loaded

Times a tar\_make() in which one big numeric data frame target (300 MB or 100 MB, task names big300\_6consumers and big100\_6consumers) is read by 6 consumer targets. Methods are combinations of serial or 3 workers, memory (transient, persistent or auto) and whether storage and retrieval happen on the workers, in the main process, or are set automatically.

Each method is a pipeline configuration (run mode, memory policy, storage and retrieval placement), and the time is the wall-clock time of tar\_make(); a lower time means a faster pipeline, and the peak memory column shows the cost in memory.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c3_memory.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c3_memory.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [memory](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/memory.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task               | n   | Fastest                                                             | Next                                                    | Slowest                                                 |
| :----------------- | :-- | :------------------------------------------------------------------ | :------------------------------------------------------ | :------------------------------------------------------ |
| big300\_6consumers | 300 | serial memory=persistent storage/retrieval=main (fastest on 9 of 9) | serial memory=auto storage/retrieval=main, 1.6x         | nproc=3 memory=transient storage/retrieval=worker, 1.9x |
| big100\_6consumers | 100 | serial memory=persistent storage/retrieval=main (fastest on 8 of 9) | serial memory=persistent storage/retrieval=worker, 1.5x | nproc=3 memory=transient storage/retrieval=main, 2.5x   |

![Memory settings and where data is loaded. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c3_memory-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 2 tasks from targets_mech/results/c3_memory.csv"}

## Garbage collection frequency in targets

Times the same 300 MB big-table pipeline with 6 consumers (big300\_gc) with the garbage\_collection option set to 0, 1 or 10, run serially and with 3 workers, repeated three times (rep1 to rep3).

Each method is a pipeline configuration (serial or 3 workers, garbage\_collection setting, repetition number), and the time is the wall-clock time of tar\_make(); a lower time means a faster pipeline.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c4_gc.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c4_gc.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [memory](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/memory.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task       | n   | Fastest                              | Next                   | Slowest                 |
| :--------- | :-- | :----------------------------------- | :--------------------- | :---------------------- |
| big300\_gc | 300 | serial gc=0 rep3 (fastest on 3 of 9) | serial gc=0 rep2, 1.0x | nproc=3 gc=1 rep1, 1.1x |

![Garbage collection frequency in targets. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c4_gc-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from targets_mech/results/c4_gc.csv"}

## Sharing big targets between workers with mori

Times pipelines where a big data frame target is read by two consumer targets per worker, with and without the mori shared-memory formats. Tasks: a\_big100 and a\_big300 (100 MB and 300 MB, with and without mori, worker or main retrieval; nproc is the number of workers), b\_rerun\_big100 and b\_rerun\_big300 (a second tar\_make with everything up to date), c\_guard (reading a modified result in a fresh session), d\_antipattern (a share() target with cue always) and e\_parquet (parquet-based shared formats). The c, d and e tasks check that the pipeline works, not speed.

Each method is a pipeline configuration (mori or not, worker or main retrieval), and the time is the wall-clock time of tar\_make(); a lower time means a faster pipeline.

Time is the wall time of one `tar_make()` on 8 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c5_mori.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c5_mori.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [shared-inputs](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/shared-inputs.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task              | n   | Fastest                                                          | Next                                | Slowest                             |
| :---------------- | :-- | :--------------------------------------------------------------- | :---------------------------------- | :---------------------------------- |
| a\_big100\_nproc3 | 100 | mori format\_qs\_shared, main retrieval (fastest on 7 of 8)      | no mori, main retrieval (qs2), 1.1x | no mori, worker retrieval, 1.2x     |
| b\_rerun\_big100  | 100 | mori format\_qs\_shared: 2nd tar\_make (fastest on 8 of 8)       |                                     |                                     |
| a\_big300\_nproc3 | 300 | mori format\_qs\_shared, main retrieval (fastest on 8 of 8)      | no mori, worker retrieval, 1.2x     | no mori, main retrieval (qs2), 1.2x |
| b\_rerun\_big300  | 300 | mori format\_qs\_shared: 2nd tar\_make (fastest on 8 of 8)       |                                     |                                     |
| a\_big300\_nproc4 | 300 | mori format\_qs\_shared, main retrieval (fastest on 5 of 5)      | no mori, worker retrieval, 1.2x     |                                     |
| c\_guard          | 20  | mutate(big,z=1) result read in fresh session (fastest on 8 of 8) |                                     |                                     |
| d\_antipattern    | 20  | share() target cue always, memory=persistent (fastest on 8 of 8) |                                     |                                     |
| e\_parquet        | 20  | format\_parquet\_shared / unshared (fastest on 8 of 8)           |                                     |                                     |

![Sharing big targets between workers with mori. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c5_mori-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from targets_mech/results/c5_mori.csv"}

## Cost of dynamic branching

Times processing a 1e4-row table at 0.5 ms of CPU per row (5 s in total) either as one target or as B branches (B = 10, 100 or 1000), serially and with 4 workers. Branches come from tar\_group\_count on the table (group) or from a list of chunks (list).

Each method is a pipeline configuration (serial or 4 workers, one target or B branches of a kind), and the time is the wall-clock time of tar\_make(); a lower time means a faster pipeline.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c6_branching.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c6_branching.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [branching](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/branching.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task           | n     | Fastest                                | Next                      | Slowest                    |
| :------------- | :---- | :------------------------------------- | :------------------------ | :------------------------- |
| 1e4rows\_0.5ms | 1,000 | serial list B=1000 (fastest on 4 of 9) | serial group B=1000, 1.0x | nproc=3 group B=1000, 1.2x |

![Cost of dynamic branching. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c6_branching-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from targets_mech/results/c6_branching.csv"}

## Batching simulations with tar\_rep

Times 1000 simulation reps of 20 ms each (1000reps\_20ms) with tarchetypes::tar\_rep, split into different numbers of batches (batches x reps per batch = 1000), serially and with 4 workers, plus one tar\_map\_rep run of 2 values x 10 batches x 50 reps.

Each method is a pipeline configuration (serial or 4 workers, batch count and reps per batch), and the time is the wall-clock time of tar\_make(); a lower time means less overhead.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c6b_tar_rep.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c6b_tar_rep.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [branching](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/branching.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task           | n     | Fastest                                                  | Next                                       | Slowest                                   |
| :------------- | :---- | :------------------------------------------------------- | :----------------------------------------- | :---------------------------------------- |
| 1000reps\_20ms | 1,000 | nproc=4 tar\_rep batches=1000 reps=1 (fastest on 7 of 9) | nproc=3 tar\_rep batches=1000 reps=1, 1.0x | serial tar\_rep batches=1000 reps=1, 1.7x |

![Batching simulations with tar\_rep. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c6b_tar_rep-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from targets_mech/results/c6b_tar_rep.csv"}

## Mapping over a big table

Times a map over 6 branches that each do about 0.5 s of work on a 200 MB table (6branches\_200MB), arranged four ways: A maps over a group-iterated table target, B maps over a target holding a list of chunks, C gives every branch the whole table as a dependency, and D builds each chunk inside its branch. Run serially and with 3 workers, with retrieval set to worker or auto.

Each method is a pipeline layout (A to D) plus run mode and retrieval setting, and the time is the wall-clock time of tar\_make(); a lower time means a faster pipeline.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c6c_bigmap.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c6c_bigmap.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [branching](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/branching.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task             | n   | Fastest                                                                                             | Next                                                                                 | Slowest                                                                               |
| :--------------- | :-- | :-------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------ |
| 6branches\_200MB | 6   | nproc=3 \[retrieval=auto\]: D chunks produced per branch (dynamic chunk target) (fastest on 8 of 9) | serial \[retrieval=auto\]: D chunks produced per branch (dynamic chunk target), 1.1x | nproc=3 \[retrieval=auto\]: C branches use the whole table as static dependency, 1.7x |

![Mapping over a big table. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c6c_bigmap-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from targets_mech/results/c6c_bigmap.csv"}

## Static versus dynamic branching overhead

Times a serial pipeline of 6, 60 or 300 targets that each do 50 ms of work (n\_x\_50ms\_serial), built with static branching (tar\_map) or dynamic branching (pattern = map), each run twice (rep1, rep2).

Each method is a branching style and repetition, and the time is the wall-clock time of tar\_make(); a lower time means less per-target overhead.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c7_static.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c7_static.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [branching](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/branching.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task               | n   | Fastest                              | Next                       | Slowest                |
| :----------------- | :-- | :----------------------------------- | :------------------------- | :--------------------- |
| n\_x\_50ms\_serial | 300 | dynamic map rep2 (fastest on 3 of 9) | static tar\_map rep1, 1.0x | dynamic map rep1, 1.0x |

![Static versus dynamic branching overhead. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c7_static-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from targets_mech/results/c7_static.csv"}

## Threads inside a target versus branches

Times 6 data.table jobs (grouped sum, mean and max on 4e6 rows with 4e5 groups, plus a sort) run as one target with 6 threads or 1 thread, or as 6 branches on up to 6 workers (fewer on runners with fewer cores) with several data.table thread counts each, including more threads in total than cores. Each is run twice (rep1, rep2).

Each method is a choice of where to parallelise (threads in one target or branches on workers) and the thread count, and the time is the wall-clock time of tar\_make(); a lower time means better use of the cores.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c8_level.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c8_level.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [parallelism](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/parallelism.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task      | n      | Fastest                                                               | Next                                                    | Slowest                                                 |
| :-------- | :----- | :-------------------------------------------------------------------- | :------------------------------------------------------ | :------------------------------------------------------ |
| dt\_6jobs | 6 to 8 | 6 branches x 8 threads, NPROC=4 (32 threads) rep1 (fastest on 4 of 9) | 6 branches x 8 threads, NPROC=4 (32 threads) rep2, 1.0x | 6 branches x 6 threads, NPROC=3 (18 threads) rep1, 1.1x |

![Threads inside a target versus branches. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c8_level-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from targets_mech/results/c8_level.csv"}

## Loading only part of a stored target

Times consumer targets that read only part of a stored big table by using retrieval = none and the store file path, against normal retrieval followed by subsetting. Tasks: a\_dependency (how the dependency is declared, on a small table), b\_serial\_300MB and c\_nproc3\_300MB (reading two columns or a 1% row filter from a 300 MB target, serially and with 3 workers, using nanoparquet, arrow, duckdb or qs2), d\_file\_target\_300MB and d\_file\_target\_300MB\_uptodate (a file-format target, including an up-to-date rebuild that rehashes the file), and t\_store\_arg (a custom store path).

Each method is a way of loading the data in a pipeline target (normal retrieval or retrieval none with a reader), and the time is the wall-clock time of tar\_make(); a lower time means less loading work.

Time is the wall time of one `tar_make()` on 9 platforms. Scripts: [`bench/targets_mech/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/targets_mech). Results file [`targets_mech/results/c9_partial.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/targets_mech/results/c9_partial.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [storage-formats](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/storage-formats.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                             | n   | Fastest                                                                                      | Next                                                                 | Slowest                                                                |
| :------------------------------- | :-- | :------------------------------------------------------------------------------------------- | :------------------------------------------------------------------- | :--------------------------------------------------------------------- |
| a\_dependency                    | 5   | tar\_target\_raw(deps = \'big\') (fastest on 5 of 9)                                         | if (FALSE) big, 1.0x                                                 | path via tar\_path\_target(big) symbol, 1.0x                           |
| b\_serial\_300MB                 | 300 | retrieval none + duckdb filter x1 \< 0.01 (fastest on 6 of 9)                                | retrieval none + duckdb sum(x1),sum(x2), 1.0x                        | qs2 format big: retrieval none + qs2::qs\_read whole then subset, 1.8x |
| c\_nproc3\_300MB                 | 300 | nproc=3 retrieval=none storage=main, nanoparquet col\_select (fastest on 6 of 9)             | nproc=3 retrieval=none storage=worker, nanoparquet col\_select, 1.0x | nproc=3 normal retrieval=main (big shipped by main), 1.8x              |
| d\_file\_target\_300MB           | 300 | format = file parquet target; consumer reads path with col\_select (fastest on 9 of 9)       |                                                                      |                                                                        |
| d\_file\_target\_300MB\_uptodate | 300 | format = file: up-to-date make (rehashes file) (fastest on 5 of 9)                           | format parquet (nanoparquet) store target: up-to-date make, 1.0x     |                                                                        |
| t\_store\_arg                    | 5   | tar\_make(store = \'alt\_store\'): tar\_path\_target(big) inside command (fastest on 9 of 9) |                                                                      |                                                                        |

![Loading only part of a stored target. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/targets_mech-results-c9_partial-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 6 tasks from targets_mech/results/c9_partial.csv"}
