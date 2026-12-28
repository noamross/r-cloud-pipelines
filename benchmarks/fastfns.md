# Fast functions

Replacements for common base R and dplyr operations: grouped statistics, matrix row and column statistics, sorting, unique values, matching, joins, conditional and lagged columns, and how the threaded ones scale.

**How to read the charts.** Each panel is one task, at the largest size each platform ran. Each row is one method, with the fastest at the top. Each dot is one platform, placed at that method's time divided by the fastest method's time on the same platform, so 1x is the fastest and 10x took ten times as long. The black bar and the number beside the method name give the median across platforms. Dots close together mean the ranking holds everywhere; dots spread apart mean it depends on the platform. The scale is logarithmic. Absolute times are not shown because the runners are shared virtual machines of different speeds.

† This method's output was not identical to the reference method's on at least one platform (for example different attributes, ordering, type or rounding), so check what differs before you use it as a replacement. Model fits count as identical when they agree within the tolerance given with each benchmark.

Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).

## Grouped sums, means, medians and quantiles

Times a grouped statistic (sum, mean, median or 90th percentile) of a random numeric column, on 1e3, 1e5 and 1e7 rows. Task names read grouped\_\<stat\>\_\<key type\>\_\<groups\>: int or chr is whether the grouping key is an integer or a character string; few means 10 groups and many means about n/10 groups. Methods compare base R (rowsum, tapply, aggregate), dplyr, data.table, collapse (also with a precomputed GRP object, and without sorting groups), and Rfast.

Time is the median of repeated runs on 7 platforms. Scripts: [`bench/fastfns/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/fastfns). Results file [`fastfns/results/b1_grouped.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/fastfns/results/b1_grouped.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [fast-functions](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/fast-functions.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                           | n          | Fastest                                     | Next                     | Slowest                   |
| :----------------------------- | :--------- | :------------------------------------------ | :----------------------- | :------------------------ |
| grouped\_sum\_chr\_few         | 100,000    | collapse\_GRP (fastest on 7 of 7)           | collapse, 3.9x           | base\_aggregate †, 283x   |
| grouped\_mean\_chr\_few        | 100,000    | collapse\_GRP † (fastest on 7 of 7)         | collapse †, 3.6x         | base\_tapply, 41x         |
| grouped\_median\_chr\_few      | 100,000    | collapse\_GRP (fastest on 7 of 7)           | collapse, 1.5x           | base\_tapply, 4.4x        |
| grouped\_quantile90\_chr\_few  | 100,000    | collapse\_fnth\_GRP † (fastest on 7 of 7)   | collapse\_fnth †, 1.6x   | base\_tapply, 5.9x        |
| grouped\_sum\_chr\_many        | 100,000    | collapse\_GRP (fastest on 7 of 7)           | collapse, 13x            | base\_aggregate †, 892x   |
| grouped\_mean\_chr\_many       | 100,000    | collapse\_GRP † (fastest on 7 of 7)         | collapse †, 13x          | dplyr, 598x               |
| grouped\_median\_chr\_many     | 100,000    | collapse\_GRP (fastest on 7 of 7)           | collapse, 2.5x           | dplyr, 213x               |
| grouped\_quantile90\_chr\_many | 100,000    | collapse\_fnth\_GRP † (fastest on 7 of 7)   | collapse\_fnth †, 2.6x   | dplyr, 927x               |
| grouped\_sum\_int\_few         | 10,000,000 | collapse\_GRP (fastest on 7 of 7)           | collapse, 4.0x           | base\_aggregate †, 353x   |
| grouped\_mean\_int\_few        | 10,000,000 | collapse\_GRP † (fastest on 7 of 7)         | collapse †, 5.8x         | base\_tapply, 58x         |
| grouped\_median\_int\_few      | 10,000,000 | collapse\_GRP (fastest on 7 of 7)           | collapse, 1.5x           | base\_tapply, 4.0x        |
| grouped\_quantile90\_int\_few  | 10,000,000 | collapse\_fnth\_GRP † (fastest on 7 of 7)   | collapse\_fnth †, 1.5x   | base\_tapply, 5.4x        |
| grouped\_sum\_int\_many        | 10,000,000 | collapse\_GRP (fastest on 7 of 7)           | collapse\_nosort, 8.4x   | dplyr †, 141x             |
| grouped\_mean\_int\_many       | 10,000,000 | collapse\_GRP † (fastest on 7 of 7)         | collapse †, 6.8x         | dplyr, 183x               |
| grouped\_median\_int\_many     | 10,000,000 | collapse\_GRP (fastest on 7 of 7)           | collapse, 1.7x           | dplyr, 82x                |
| grouped\_quantile90\_int\_many | 10,000,000 | collapse\_fnth\_GRP † (fastest on 7 of 7)   | collapse\_fnth †, 1.7x   |                           |

![Grouped sums, means, medians and quantiles, part 1 of 2. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b1_grouped-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from fastfns/results/b1_grouped.csv"}

![Grouped sums, means, medians and quantiles, part 2 of 2. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b1_grouped-2.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from fastfns/results/b1_grouped.csv"}

## Row and column statistics of a matrix

Times row and column sums, means, variances and medians of a random numeric matrix with 1e3, 1e5 and 1e7 cells (10 columns for the smallest, 100 columns otherwise), plus a column-means case where 1% of the values are NA. Task names read matrix\_\<function\>. Methods compare base R (rowSums, colMeans, or apply for variance), Rfast, collapse (fsum, fmean, fvar, fmedian, sometimes on the transposed matrix) and kit (psum for row sums).

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/fastfns/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/fastfns). Results file [`fastfns/results/b2_matrix.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/fastfns/results/b2_matrix.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [fast-functions](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/fast-functions.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                 | n          | Fastest                          | Next                           | Slowest              |
| :------------------- | :--------- | :------------------------------- | :----------------------------- | :------------------- |
| matrix\_colMeans\_NA | 100,000    | collapse † (fastest on 8 of 9)   | Rfast\_nonNA\_unsafe †, 1.2x   | base, 5.0x           |
| matrix\_rowSums      | 10,000,000 | Rfast † (fastest on 8 of 9)      | base, 5.7x                     | kit\_psum †, 34x     |
| matrix\_rowMeans     | 10,000,000 | Rfast † (fastest on 7 of 9)      | base, 5.9x                     | collapse\_t †, 12x   |
| matrix\_colSums      | 10,000,000 | collapse † (fastest on 9 of 9)   | Rfast †, 1.2x                  | base, 4.2x           |
| matrix\_colMeans     | 10,000,000 | collapse † (fastest on 5 of 9)   | Rfast †, 1.0x                  | base, 3.7x           |
| matrix\_colVar       | 10,000,000 | Rfast † (fastest on 7 of 9)      | collapse †, 2.0x               | base\_apply, 11x     |
| matrix\_rowVar       | 10,000,000 | Rfast † (fastest on 9 of 9)      | collapse\_t †, 2.8x            | base\_apply, 38x     |
| matrix\_colMedian    | 10,000,000 | Rfast (fastest on 7 of 9)        | collapse, 1.1x                 | base\_apply, 2.5x    |
| matrix\_rowMedian    | 10,000,000 | Rfast † (fastest on 9 of 9)      | collapse\_t †, 1.4x            | base\_apply, 19x     |

![Row and column statistics of a matrix, part 1 of 2. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b2_matrix-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from fastfns/results/b2_matrix.csv"}

![Row and column statistics of a matrix, part 2 of 2. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b2_matrix-2.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from fastfns/results/b2_matrix.csv"}

## Sorting, unique values, matching and counting

Times sorting and set-style operations on a random vector of 1e3, 1e5 or 1e7 values (2e6 for character), with about n/10 distinct values. Task names read su\_\<operation\>\_\<type\>: operation is order, sort, unique, uniqueN (count distinct), duplicated, match, in (membership, %in%), or count (frequency table); type is int, dbl (numbers rounded to 3 digits) or chr (random 6-letter strings). Methods compare base R, data.table, collapse, kit and Rfast; match and in look up against a table of up to 1e5 values.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/fastfns/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/fastfns). Results file [`fastfns/results/b3_sortuniq.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/fastfns/results/b3_sortuniq.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [fast-functions](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/fast-functions.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                | n          | Fastest                                             | Next                           | Slowest                               |
| :------------------ | :--------- | :-------------------------------------------------- | :----------------------------- | :------------------------------------ |
| su\_order\_int      | 10,000,000 | collapse\_radixorder † (fastest on 4 of 9)          | base, 1.0x                     | Rfast\_Order\_stable, 18x             |
| su\_sort\_int       | 10,000,000 | collapse\_idx (fastest on 8 of 9)                   | kit\_psort, 1.3x               | Rfast\_Sort, 2.7x                     |
| su\_unique\_int     | 10,000,000 | Rfast\_sort\_unique\_SORTED † (fastest on 9 of 9)   | collapse\_funique, 6.9x        | base, 17x                             |
| su\_uniqueN\_int    | 10,000,000 | collapse\_fnunique (fastest on 5 of 9)              | kit\_uniqLen, 1.0x             | base, 2.4x                            |
| su\_duplicated\_int | 10,000,000 | kit\_fduplicated (fastest on 7 of 9)                | collapse\_fduplicated, 1.0x    | base, 2.3x                            |
| su\_match\_int      | 10,000,000 | collapse\_fmatch (fastest on 9 of 9)                | base, 1.5x                     | Rfast\_Match\_NOT\_dropin †, 13x      |
| su\_in\_int         | 10,000,000 | collapse\_fmatch\_in (fastest on 9 of 9)            | base, 1.4x                     |                                       |
| su\_count\_int      | 10,000,000 | collapse\_fcount (fastest on 9 of 9)                | collapse\_qtab, 1.6x           | Rfast\_Table, 16x                     |
| su\_order\_dbl      | 10,000,000 | collapse\_radixorder † (fastest on 8 of 9)          | base\_radix, 1.0x              | Rfast\_Order\_stable, 5.6x            |
| su\_sort\_dbl       | 10,000,000 | collapse\_idx (fastest on 5 of 9)                   | Rfast\_Sort, 1.0x              | DT\_forder\_idx, 1.5x                 |
| su\_unique\_dbl     | 10,000,000 | kit\_funique † (fastest on 5 of 9)                  | collapse\_funique †, 1.0x      | Rfast\_sort\_unique\_SORTED †, 5.4x   |
| su\_uniqueN\_dbl    | 10,000,000 | collapse\_fnunique (fastest on 9 of 9)              | kit\_uniqLen †, 1.4x           | DT\_uniqueN, 7.7x                     |
| su\_duplicated\_dbl | 10,000,000 | collapse\_fduplicated † (fastest on 7 of 9)         | kit\_fduplicated †, 1.1x       | base, 1.9x                            |
| su\_match\_dbl      | 10,000,000 | collapse\_fmatch (fastest on 9 of 9)                | base, 2.5x                     | Rfast\_Match\_NOT\_dropin †, 41x      |
| su\_in\_dbl         | 10,000,000 | collapse\_fmatch\_in (fastest on 9 of 9)            | base, 2.2x                     |                                       |
| su\_count\_dbl      | 10,000,000 | collapse\_fcount (fastest on 6 of 9)                | kit\_countOccur †, 1.3x        | base\_table, 41x                      |
| su\_order\_chr      | 2,000,000  | base\_radix † (fastest on 6 of 9)                   | collapse\_radixorder †, 1.1x   | base, 198x                            |
| su\_sort\_chr       | 2,000,000  | collapse\_idx † (fastest on 6 of 9)                 | base\_radix †, 1.1x            | base, 67x                             |
| su\_unique\_chr     | 2,000,000  | collapse\_funique (fastest on 7 of 9)               | kit\_funique, 1.0x             | DT\_unique, 6.4x                      |
| su\_uniqueN\_chr    | 2,000,000  | kit\_uniqLen (fastest on 8 of 9)                    | collapse\_fnunique, 1.2x       | DT\_uniqueN, 9.8x                     |
| su\_duplicated\_chr | 2,000,000  | kit\_fduplicated (fastest on 8 of 9)                | collapse\_fduplicated, 1.0x    | base, 4.6x                            |
| su\_match\_chr      | 2,000,000  | collapse\_fmatch (fastest on 9 of 9)                | DT\_chmatch, 1.7x              | base, 3.2x                            |
| su\_in\_chr         | 2,000,000  | collapse\_fmatch\_in (fastest on 9 of 9)            | DT\_chin, 1.5x                 | base, 3.0x                            |
| su\_count\_chr      | 2,000,000  | collapse\_fcount (fastest on 6 of 9)                | kit\_countOccur, 1.1x          | base\_table, 40x                      |

![Sorting, unique values, matching and counting, part 1 of 3. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b3_sortuniq-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from fastfns/results/b3_sortuniq.csv"}

![Sorting, unique values, matching and counting, part 2 of 3. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b3_sortuniq-2.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from fastfns/results/b3_sortuniq.csv"}

![Sorting, unique values, matching and counting, part 3 of 3. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b3_sortuniq-3.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from fastfns/results/b3_sortuniq.csv"}

## If-else, case\_when, lag and grouped cumsum

Times conditional recoding and ordered-vector operations on a random numeric vector of 1e3, 1e5 or 1e7 values: ifelse2 is a two-way if-else, case3 is a three-way recode into text labels, lag\_ungrouped and lag\_grouped shift values by one row (grouped uses sorted groups of about 100 rows), and cumsum\_grouped is a cumulative sum within groups. Methods compare base R, dplyr (if\_else, case\_when, lag), data.table (fifelse, fcase, shift), kit (iif, nif) and collapse (flag, fcumsum).

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/fastfns/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/fastfns). Results file [`fastfns/results/b4_ifelse_lag.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/fastfns/results/b4_ifelse_lag.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [fast-functions](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/fast-functions.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task            | n                       | Fastest                                   | Next                    | Slowest                |
| :-------------- | :---------------------- | :---------------------------------------- | :---------------------- | :--------------------- |
| ifelse2         | 2,000,000 to 10,000,000 | kit\_iif (fastest on 7 of 9)              | dplyr\_if\_else, 1.0x   | base\_ifelse, 4.9x     |
| case3           | 2,000,000 to 10,000,000 | kit\_nif (fastest on 8 of 9)              | dplyr\_case\_when, 1.1x | base\_nested, 5.3x     |
| lag\_ungrouped  | 2,000,000 to 10,000,000 | DT\_shift (fastest on 6 of 9)             | collapse\_flag, 1.2x    | base, 3.7x             |
| lag\_grouped    | 2,000,000 to 10,000,000 | collapse\_flag (fastest on 9 of 9)        | DT, 3.3x                | dplyr, 43x             |
| cumsum\_grouped | 2,000,000 to 10,000,000 | collapse\_fcumsum † (fastest on 9 of 9)   | DT, 3.7x                | base\_ave\_cumsum, 29x |

![If-else, case\_when, lag and grouped cumsum. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b4_ifelse_lag-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 5 tasks from fastfns/results/b4_ifelse_lag.csv"}

## Left joins on one key

Times a left join of a table x (n rows: key and a random number) to a lookup table y, with n of 1e3, 1e5 and 2e6. join\_left\_m1 uses a y with n/10 unique keys, so each x row matches at most one y row; join\_left\_dupkeys uses a y where 1000 keys each appear twice, so matching rows multiply. Methods compare dplyr left\_join, data.table keyed join, collapse::join and base merge.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/fastfns/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/fastfns). Results file [`fastfns/results/b4_join.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/fastfns/results/b4_join.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [fast-functions](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/fast-functions.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                | n         | Fastest                                      | Next         | Slowest          |
| :------------------ | :-------- | :------------------------------------------- | :----------- | :--------------- |
| join\_left\_m1      | 2,000,000 | collapse (fastest on 9 of 9)                 | DT †, 3.1x   | base\_merge, 76x |
| join\_left\_dupkeys | 2,000,000 | collapse\_multiple\_TRUE (fastest on 9 of 9) | DT †, 3.4x   | dplyr, 5.6x      |

![Left joins on one key. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b4_join-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 2 tasks from fastfns/results/b4_join.csv"}

## Thread-count scaling of fast functions

Times the same operation with 1, 2, 4 and 8 threads on 1e7 random values (a 1e5 x 100 matrix for the matrix tasks, 1000 groups for the grouped tasks). Task names combine the package and the operation, for example DT\_groupby\_sum (data.table), collapse\_fmedian\_grouped, kit\_iif, kit\_psort\_dbl, Rfast\_colMedians. Methods are threads\_1, threads\_2, threads\_4 and threads\_8, the thread setting passed to the package.

Each method is a thread count for the same function and package; a lower time means that thread count finished faster, and the speedup over threads\_1 shows how well the function scales.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/fastfns/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/fastfns). Results file [`fastfns/results/b6_threads.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/fastfns/results/b6_threads.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [fast-functions](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/fast-functions.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                            | n          | Fastest                        | Next             | Slowest          |
| :------------------------------ | :--------- | :----------------------------- | :--------------- | :--------------- |
| DT\_groupby\_sum                | 10,000,000 | threads\_4 (fastest on 6 of 9) | threads\_3, 1.0x | threads\_1, 1.7x |
| DT\_groupby\_mean               | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.0x | threads\_1, 1.7x |
| DT\_forder\_dbl                 | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.0x | threads\_1, 1.5x |
| DT\_forder\_int                 | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.0x | threads\_1, 2.3x |
| DT\_uniqueN\_int                | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.0x | threads\_1, 2.3x |
| collapse\_fsum\_matrix\_cols    | 10,000,000 | threads\_4 (fastest on 6 of 9) | threads\_3, 1.0x | threads\_1, 1.8x |
| collapse\_fmean\_matrix\_cols   | 10,000,000 | threads\_4 (fastest on 6 of 9) | threads\_3, 1.0x | threads\_1, 2.1x |
| collapse\_fsum\_grouped\_vec    | 10,000,000 | threads\_4 (fastest on 6 of 9) | threads\_1, 1.0x | threads\_3, 1.0x |
| collapse\_fmedian\_grouped      | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.1x | threads\_1, 1.7x |
| collapse\_fnth90\_grouped       | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.0x | threads\_1, 1.6x |
| collapse\_fmedian\_matrix\_cols | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.0x | threads\_1, 3.4x |
| kit\_iif                        | 10,000,000 | threads\_4 (fastest on 6 of 9) | threads\_3, 1.0x | threads\_1, 3.3x |
| kit\_psort\_dbl                 | 10,000,000 | threads\_4 (fastest on 4 of 9) | threads\_3, 1.0x | threads\_2, 1.0x |
| Rfast\_colMedians               | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.0x | threads\_1, 3.6x |
| Rfast\_colVars                  | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.0x | threads\_1, 3.0x |
| Rfast\_colsums                  | 10,000,000 | threads\_4 (fastest on 7 of 9) | threads\_3, 1.0x | threads\_1, 2.5x |

![Thread-count scaling of fast functions, part 1 of 2. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b6_threads-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from fastfns/results/b6_threads.csv"}

![Thread-count scaling of fast functions, part 2 of 2. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/fastfns-results-b6_threads-2.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from fastfns/results/b6_threads.csv"}
