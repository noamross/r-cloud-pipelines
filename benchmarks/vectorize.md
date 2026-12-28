# Vectorization

R-level loops (lapply, map, apply, Reduce, do.call(rbind)) against vectorized equivalents, plus text-processing shortcuts.

**How to read the charts.** Each panel is one task, at the largest size each platform ran. Each row is one method, with the fastest at the top. Each dot is one platform, placed at that method's time divided by the fastest method's time on the same platform, so 1x is the fastest and 10x took ten times as long. The black bar and the number beside the method name give the median across platforms. Dots close together mean the ranking holds everywhere; dots spread apart mean it depends on the platform. The scale is logarithmic. Absolute times are not shown because the runners are shared virtual machines of different speeds.

† This method's output was not identical to the reference method's on at least one platform (for example different attributes, ordering, type or rounding), so check what differs before you use it as a replacement. Model fits count as identical when they agree within the tolerance given with each benchmark.

Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).

## Stacking many data frames

Times combining a list of data frames with the same three columns into one, in several shapes: 100, 1000 or 10000 frames of 10 rows, 100 frames of 1000 rows, 10 of 1e5 rows and 5 of 1e6 rows (task names read rbind \<frames\> dfs x \<rows\> rows). Methods compare do.call(rbind), Reduce(rbind), purrr list\_rbind, vctrs vec\_rbind, data.table rbindlist and collapse rowbind or unlist2d; \_1thread rows run on one thread.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/vectorize/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/vectorize). Results file [`vectorize/results/b1_rbind.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/vectorize/results/b1_rbind.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [vectorization](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/vectorization.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                       | n         | Fastest                               | Next                             | Slowest             |
| :------------------------- | :-------- | :------------------------------------ | :------------------------------- | :------------------ |
| rbind 100 dfs x 10 rows    | 1,000     | collapse\_rbind (fastest on 8 of 9)   | collapse\_rowbind, 1.1x          | Reduce\_rbind, 157x |
| rbind 1000 dfs x 10 rows   | 10,000    | collapse\_rbind (fastest on 4 of 9)   | collapse\_rowbind\_1thread, 1.1x | Reduce\_rbind, 535x |
| rbind 10000 dfs x 10 rows  | 100,000   | collapse\_rowbind (fastest on 4 of 9) | collapse\_rbind, 1.0x            | vec\_rbind, 104x    |
| rbind 100 dfs x 1000 rows  | 100,000   | collapse\_rowbind (fastest on 5 of 9) | collapse\_rbind, 1.0x            | Reduce\_rbind, 746x |
| rbind 10 dfs x 100000 rows | 1,000,000 | collapse\_rbind (fastest on 5 of 9)   | collapse\_rowbind, 1.0x          | Reduce\_rbind, 66x  |
| rbind 5 dfs x 1e+06 rows   | 5,000,000 | collapse\_rbind (fastest on 6 of 9)   | collapse\_rowbind, 1.0x          | Reduce\_rbind, 21x  |

![Stacking many data frames. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/vectorize-results-b1_rbind-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 6 tasks from vectorize/results/b1_rbind.csv"}

## Group means by splitting or grouping

Times the mean of a random column by group, for 1e3, 1e5 and 1e6 rows with either 10 groups or n/10 groups (task names read group mean, \<rows\> rows, \<groups\> groups). Methods compare splitting approaches (split then lapply, split of the data frame then purrr map\_dbl), tapply, rowsum, and grouped functions from collapse, data.table and dplyr; \_1thread and \_4threads rows fix the thread count.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/vectorize/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/vectorize). Results file [`vectorize/results/b2_groups.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/vectorize/results/b2_groups.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [vectorization](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/vectorization.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                  | n         | Fastest                                       | Next                            | Slowest             |
| :------------------------------------ | :-------- | :-------------------------------------------- | :------------------------------ | :------------------ |
| group mean, 1000 rows, 10 groups      | 1,000     | collapse\_fmean (fastest on 5 of 9)           | collapse\_fmean\_4threads, 1.0x | dplyr\_by, 179x     |
| group mean, 1000 rows, 100 groups     | 1,000     | collapse\_fmean\_3threads (fastest on 1 of 9) | collapse\_fmean\_1thread, 1.0x  | dplyr\_by, 206x     |
| group mean, 100000 rows, 10 groups    | 100,000   | collapse\_fmean\_1thread (fastest on 3 of 9)  | collapse\_fmean, 1.0x           | split\_df\_map, 16x |
| group mean, 100000 rows, 10000 groups | 100,000   | collapse\_fmean\_4threads (fastest on 4 of 9) | collapse\_fmean\_3threads, 1.0x | dplyr\_by, 107x     |
| group mean, 1e+06 rows, 10 groups     | 1,000,000 | collapse\_fmean\_4threads (fastest on 3 of 9) | collapse\_fmean\_1thread, 1.0x  | split\_df\_map, 15x |
| group mean, 1e+06 rows, 100000 groups | 1,000,000 | collapse\_fmean\_GRP (fastest on 6 of 9)      | collapse\_fmean\_3threads, 1.1x | dplyr\_by, 64x      |

![Group means by splitting or grouping. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/vectorize-results-b2_groups-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 6 tasks from vectorize/results/b2_groups.csv"}

## Loops over elements versus vector operations

Times four element-wise tasks at 1e3, 1e5 and 1e6 elements: applying a small if/else function to each value of a vector, sqrt over a vector, and the row mean/sum and row variance of a matrix with 10 columns. Methods range from per-element loops (sapply, vapply, purrr map\_dbl, lapply with unlist, apply over rows) to vectorised forms (ifelse, data.table fifelse, plain arithmetic, rowMeans, Rfast, collapse).

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/vectorize/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/vectorize). Results file [`vectorize/results/b3_elementwise.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/vectorize/results/b3_elementwise.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [vectorization](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/vectorization.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                          | n         | Fastest                             | Next                  | Slowest             |
| :---------------------------- | :-------- | :---------------------------------- | :-------------------- | :------------------ |
| scalar op over vector         | 1,000,000 | vec\_fifelse (fastest on 9 of 9)    | vec\_arith, 3.6x      | sapply, 115x        |
| sqrt over vector              | 1,000,000 | vectorized (fastest on 9 of 9)      | map\_dbl, 17x         | lapply\_unlist, 49x |
| row mean/sum of 10-col matrix | 1,000,000 | Rfast\_rowmeans (fastest on 7 of 9) | rowMeans, 2.6x        | apply\_mean, 442x   |
| row var of 10-col matrix      | 1,000,000 | Rfast\_rowVars (fastest on 9 of 9)  | vector\_formula, 4.6x | apply\_var, 421x    |

![Loops over elements versus vector operations. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/vectorize-results-b3_elementwise-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 4 tasks from vectorize/results/b3_elementwise.csv"}

## Pairwise min, flattening and recoding

Times four tasks at 1e3, 1e5 and 1e6 elements: the pairwise minimum of two vectors (mapply, purrr map2\_dbl, pmin, ifelse, fifelse, kit iif), flattening a list of single numbers (do.call(c), unlist, vctrs list\_unchop, purrr list\_c, sapply), and recoding a 3-level text vector (switch via sapply, case\_when, fcase, a named lookup vector, match indexing). Large sizes skip the slowest methods.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/vectorize/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/vectorize). Results file [`vectorize/results/b4_pairs.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/vectorize/results/b4_pairs.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [vectorization](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/vectorization.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                         | n         | Fastest                                | Next              | Slowest               |
| :--------------------------- | :-------- | :------------------------------------- | :---------------- | :-------------------- |
| pairwise min                 | 1,000,000 | kit\_iif\_4threads (fastest on 4 of 9) | fifelse, 1.3x     | ifelse, 6.2x          |
| pairwise min (map2 1e6 incl) | 1,000,000 | pmin (fastest on 9 of 9)               | map2\_dbl, 38x    |                       |
| flatten list of scalars      | 1,000,000 | unlist (fastest on 9 of 9)             | do\_call\_c, 5.7x | sapply\_identity, 23x |
| recode 3 levels              | 1,000,000 | match\_idx (fastest on 9 of 9)         | lookup, 1.2x      | sapply\_switch, 18x   |

![Pairwise min, flattening and recoding. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/vectorize-results-b4_pairs-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 4 tasks from vectorize/results/b4_pairs.csv"}

## Searching and replacing many terms in text

Times text operations on random documents of 40 lowercase words each (1e3, 1e4 and 1e5 documents) with a list of terms: detecting whether any of 10 terms occurs, counting occurrences of 200 terms, and replacing a 200-term dictionary. Methods compare looping over terms with stringi or stringr fixed matching, one combined regex alternation, base grepl or gsub with fixed = TRUE, a per-document map, and stringi vectorised over all terms.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/vectorize/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/vectorize). Results file [`vectorize/results/b5_text.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/vectorize/results/b5_text.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [vectorization](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/vectorization.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                              | n       | Fastest                                      | Next                          | Slowest                  |
| :-------------------------------- | :------ | :------------------------------------------- | :---------------------------- | :----------------------- |
| replace 200-term dictionary       | 10,000  | vectorize\_all\_FALSE (fastest on 9 of 9)    | base\_gsub\_fixed\_loop, 1.2x | purrr\_reduce, 1.4x      |
| any of 10 terms in text           | 100,000 | base\_grepl\_fixed\_loop (fastest on 4 of 9) | stri\_fixed\_outer, 1.1x      | alternation\_regex, 7.0x |
| count 200 terms (per-term totals) | 100,000 | one\_collapsed\_text (fastest on 9 of 9)     | loop\_count, 3.4x             |                          |

![Searching and replacing many terms in text. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/vectorize-results-b5_text-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 3 tasks from vectorize/results/b5_text.csv"}

## Text-matching shortcuts on larger documents

Times pre-filtering and pre-processing tricks for stringi text matching on 1e4 and 1e5 random documents of about 230 words. The G prefixes label the trick: G1 filters with a fixed-string search before running a regex (for a rare or a common literal), G2 runs the regex only in a window around a rare token, G4 lowercases once instead of matching case-insensitively per term, G5 applies a function to unique strings and maps back (at 10%, 50% and 90% duplicated strings, with stri\_trans\_general or an R-level function), G6 removes characters with a character class, fixed string or regex, and G9 handles non-ASCII text with a fixed table first. Each task compares the plain approach with the trick.

Methods are the plain approach (for example regex\_only, full\_regex, regex\_case\_insensitive) against the trick (for example fixed\_prefilter, windowed, lowercase\_once); a lower time means the trick pays off.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/vectorize/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/vectorize). Results file [`vectorize/results/b6_text_tricks.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/vectorize/results/b6_text_tricks.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [vectorization](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/vectorization.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                                     | n       | Fastest                                               | Next                                     | Slowest                       |
| :------------------------------------------------------- | :------ | :---------------------------------------------------- | :--------------------------------------- | :---------------------------- |
| G1 fixed prefilter, rare literal (hit \~1%)              | 10,000  | fixed\_prefilter (fastest on 9 of 9)                  | regex\_only, 8.6x                        |                               |
| G1 fixed prefilter, common literal (hit \~50-90%)        | 10,000  | fixed\_prefilter (fastest on 7 of 9)                  | regex\_only, 1.0x                        |                               |
| G2 windowed regex anchored on rare token                 | 10,000  | windowed (fastest on 9 of 9)                          | full\_regex, 6.5x                        |                               |
| G4 lowercase once vs case\_insensitive per term          | 10,000  | lowercase\_once † (fastest on 9 of 9)                 | lowercase\_once\_base\_tolower †, 1.5x   | fixed\_case\_insensitive, 19x |
| G5 unique-then-match, dup rate 10% stri\_trans\_general  | 100,000 | unique\_match (fastest on 9 of 9)                     | direct, 1.1x                             |                               |
| G5 unique-then-match, dup rate 10% R-level per-string fn | 100,000 | unique\_match (fastest on 9 of 9)                     | direct, 1.1x                             |                               |
| G5 unique-then-match, dup rate 50% stri\_trans\_general  | 100,000 | unique\_match (fastest on 9 of 9)                     | direct, 1.9x                             |                               |
| G5 unique-then-match, dup rate 50% R-level per-string fn | 100,000 | unique\_match (fastest on 9 of 9)                     | direct, 1.9x                             |                               |
| G5 unique-then-match, dup rate 90% stri\_trans\_general  | 100,000 | unique\_match (fastest on 9 of 9)                     | direct, 8.9x                             |                               |
| G5 unique-then-match, dup rate 90% R-level per-string fn | 100,000 | unique\_match (fastest on 9 of 9)                     | direct, 8.9x                             |                               |
| G6 remove punct+digits: charclass vs regex               | 50,000  | charclass (fastest on 9 of 9)                         | regex\_posix, 1.8x                       | regex, 1.9x                   |
| G6 remove single char \',\': fixed vs charclass vs regex | 50,000  | fixed (fastest on 9 of 9)                             | base\_gsub, 1.6x                         | regex, 3.3x                   |
| G6 collapse whitespace runs: charclass vs regex          | 50,000  | charclass\_merge (fastest on 9 of 9)                  | regex\_trim, 1.9x                        | regex, 2.9x                   |
| G9 to\_ascii: fixed table first, trans only on remaining | 50,000  | fixed\_then\_trans\_on\_remaining (fastest on 9 of 9) | trans\_general\_all, 59x                 |                               |

![Text-matching shortcuts on larger documents, part 1 of 2. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/vectorize-results-b6_text_tricks-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from vectorize/results/b6_text_tricks.csv"}

![Text-matching shortcuts on larger documents, part 2 of 2. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/vectorize-results-b6_text_tricks-2.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 6 tasks from vectorize/results/b6_text_tricks.csv"}

## Combining many tables by key

Times building one wide table from several tables that share an id column and each hold one value column. Tasks read combine \<tables\> tables x \<keys\> keys, from 5 tables of 1000 keys to 100 tables of 10000 keys. Methods compare repeated merge or left\_join with Reduce (base, dplyr, data.table, collapse::join), stacking and reshaping with dcast, and binding columns directly (cbind, unlist of columns, vctrs vec\_cbind) when the keys are in the same order.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/vectorize/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/vectorize). Results file [`vectorize/results/b7_join_cbind.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/vectorize/results/b7_join_cbind.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [vectorization](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/vectorization.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                            | n         | Fastest                            | Next               | Slowest                  |
| :------------------------------ | :-------- | :--------------------------------- | :----------------- | :----------------------- |
| combine 5 tables x 1000 keys    | 5,000     | collapse\_join (fastest on 6 of 9) | vec\_cbind, 1.1x   | reduce\_left\_join, 48x  |
| combine 5 tables x 100000 keys  | 500,000   | cbind\_cols (fastest on 9 of 9)    | unlist\_cols, 2.6x | reduce\_merge, 3,634x    |
| combine 20 tables x 10000 keys  | 200,000   | cbind\_cols (fastest on 9 of 9)    | vec\_cbind, 1.1x   | reduce\_merge, 294x      |
| combine 100 tables x 1000 keys  | 100,000   | vec\_cbind (fastest on 7 of 9)     | cbind\_cols, 1.0x  | reduce\_merge, 85x       |
| combine 100 tables x 10000 keys | 1,000,000 | cbind\_cols (fastest on 9 of 9)    | vec\_cbind, 1.9x   | reduce\_left\_join, 181x |

![Combining many tables by key. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/vectorize-results-b7_join_cbind-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 5 tasks from vectorize/results/b7_join_cbind.csv"}

## Loops that need the previous step

Times two calculations over 1,000,000 steps in which each step needs the result of the one before: a running total that never drops below zero, and exponential smoothing.

Rcpp rows appear where a compiler is available; compiling is not included. Same result means within 1e-9.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/vectorize/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/vectorize). Results file [`vectorize/results/b8_sequential.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/vectorize/results/b8_sequential.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [Common replacements](../faster/swaps.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                      | n         | Fastest                           | Next                                        | Slowest                         |
| :---------------------------------------- | :-------- | :-------------------------------- | :------------------------------------------ | :------------------------------ |
| running total that never drops below zero | 1,000,000 | Rcpp function (fastest on 9 of 9) | for loop, 74x                               | Reduce(accumulate = TRUE), 445x |
| exponential smoothing                     | 1,000,000 | Rcpp function (fastest on 9 of 9) | stats::filter(method = \"recursive\"), 6.7x | for loop, 23x                   |

![Loops that need the previous step. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/vectorize-results-b8_sequential-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 2 tasks from vectorize/results/b8_sequential.csv"}
