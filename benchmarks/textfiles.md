# Text files

Reading and writing CSV files, whole or some columns, and turning text into dates.

**How to read the charts.** Each panel is one task, at the largest size each platform ran. Each row is one method, with the fastest at the top. Each dot is one platform, placed at that method's time divided by the fastest method's time on the same platform, so 1x is the fastest and 10x took ten times as long. The black bar and the number beside the method name give the median across platforms. Dots close together mean the ranking holds everywhere; dots spread apart mean it depends on the platform. The scale is logarithmic. Absolute times are not shown because the runners are shared virtual machines of different speeds.

Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).

## Reading and writing CSV files

Times reading a CSV of 500,000 rows and 6 columns, reading 2 of its columns, writing it, and turning a text column of dates into dates.

The comparison checks the number of rows, column sums, text length and number of groups. Reading a parquet copy of the same table is included for scale.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/textfiles/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/textfiles). Results file [`textfiles/results/text.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/textfiles/results/text.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [Reading, writing and storing data](../faster/files.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                                  | n       | Fastest                                                            | Next                                                | Slowest                                |
| :---------------------------------------------------- | :------ | :----------------------------------------------------------------- | :-------------------------------------------------- | :------------------------------------- |
| read the whole CSV                                    | 500,000 | nanoparquet::read\_parquet() of a parquet copy (fastest on 7 of 9) | data.table::fread(), up to 4 threads, 1.3x          | read.csv(), 18x                        |
| read 2 of the 6 columns                               | 500,000 | nanoparquet::read\_parquet() of a parquet copy (fastest on 9 of 9) | data.table::fread(select = ), up to 4 threads, 1.7x | read.csv(colClasses = \"NULL\"), 31x   |
| write the CSV                                         | 500,000 | data.table::fwrite(), up to 4 threads (fastest on 9 of 9)          | readr::write\_csv(), up to 4 threads, 1.6x          | write.csv(), 14x                       |
| turn 500,000 date strings (1,500 distinct) into dates | 500,000 | as.Date(unique(x))\[match(x, unique(x))\] (fastest on 9 of 9)      | lubridate::ymd(x), 2.2x                             | as.Date(x, format = \"%Y-%m-%d\"), 78x |

![Reading and writing CSV files. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/textfiles-results-text-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 4 tasks from textfiles/results/text.csv"}
