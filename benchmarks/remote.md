# Query order

The same query written in different orders, such as filtering before or after a join, on several back ends.

**How to read the charts.** Each panel is one task, at the largest size each platform ran. Each row is one method, with the fastest at the top. Each dot is one platform, placed at that method's time divided by the fastest method's time on the same platform, so 1x is the fastest and 10x took ten times as long. The black bar and the number beside the method name give the median across platforms. Dots close together mean the ranking holds everywhere; dots spread apart mean it depends on the platform. The scale is logarithmic. Absolute times are not shown because the runners are shared virtual machines of different speeds.

Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).

## Storing the result of an SQL query

Times a duckdb query on a parquet file of 5,000,000 rows whose result is stored: fetched into R and then written, or written by duckdb itself.

The gain depends on the size of the result, so there are two tasks: a large result and a small one.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/remote/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/remote). Results file [`remote/results/copy.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/remote/results/copy.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [One big table that many steps use](../faster/shared-data.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                       | n         | Fastest                                                   | Next                                     | Slowest                                               |
| :----------------------------------------- | :-------- | :-------------------------------------------------------- | :--------------------------------------- | :---------------------------------------------------- |
| filter and compute, half of 5,000,000 rows | 5,000,000 | COPY (...) TO, duckdb writes the file (fastest on 9 of 9) | COPY (...) TO, all on 1 thread, 2.3x     | dbGetQuery(), then arrow::write\_parquet(), 3.6x      |
| aggregate 5,000,000 rows to 50,000 groups  | 5,000,000 | COPY (...) TO, duckdb writes the file (fastest on 5 of 9) | dbGetQuery(), then qs2::qs\_save(), 1.0x | dbGetQuery(), then nanoparquet, all on 1 thread, 2.4x |

![Storing the result of an SQL query. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/remote-results-copy-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 2 tasks from remote/results/copy.csv"}

## Filter, join and aggregate order in pipelines

Times pairs of pipelines that give the same result with the steps in a different order, on a synthetic 2e6-row table (an id, a group key, a code, two numbers and a text column) and a 1000-row lookup table. Tasks: a1\_mutate\_filter (expensive regex mutate before or after a filter), a2a\_join\_filter\_fact and a2b\_join\_filter\_dim (join before or after filtering the fact or the lookup table), a2c\_join\_agg (join before or after aggregating), a3a\_arrange\_early (sort before or after filtering) and a3b\_distinct\_first (compute on all rows or only on distinct values). Each is written for dplyr, data.table, duckplyr and dbplyr on DuckDB.

Methods are named \<framework\>\_bad or \<framework\>\_good: \_bad is the order that does the costly step on all rows, \_good is the order that shrinks the data first, so compare each \_bad with the \_good of the same framework (dplyr\_semi is a semi-join variant); a lower time means less work.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/remote/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/remote). Results file [`remote/results/ordering.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/remote/results/ordering.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [query-order](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/query-order.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                    | n         | Fastest                           | Next                 | Slowest          |
| :---------------------- | :-------- | :-------------------------------- | :------------------- | :--------------- |
| a1\_mutate\_filter      | 2,000,000 | duckplyr\_bad (fastest on 6 of 9) | duckplyr\_good, 1.1x | dt\_bad, 16x     |
| a2a\_join\_filter\_fact | 2,000,000 | dt\_good (fastest on 9 of 9)      | dplyr\_good, 1.6x    | dt\_bad, 20x     |
| a2b\_join\_filter\_dim  | 2,000,000 | dt\_good (fastest on 5 of 9)      | duckplyr\_good, 1.2x | dt\_bad, 7.9x    |
| a2c\_join\_agg          | 2,000,000 | dt\_good (fastest on 5 of 9)      | duckplyr\_good, 1.1x | dt\_bad, 8.2x    |
| a3a\_arrange\_early     | 2,000,000 | dt\_good (fastest on 5 of 9)      | duckplyr\_good, 1.1x | dplyr\_bad, 5.1x |
| a3b\_distinct\_first    | 2,000,000 | dplyr\_good (fastest on 9 of 9)   | dt\_good, 2.1x       | dt\_bad, 19x     |

![Filter, join and aggregate order in pipelines. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/remote-results-ordering-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 6 tasks from remote/results/ordering.csv"}
