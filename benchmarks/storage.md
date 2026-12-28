# Storage formats

Writing and reading R objects in formats a targets store can use (rds, qs2, parquet and others), with threads, and reading only some columns or rows.

**How to read the charts.** Each panel is one task, at the largest size each platform ran. Each row is one method, with the fastest at the top. Each dot is one platform, placed at that method's time divided by the fastest method's time on the same platform, so 1x is the fastest and 10x took ten times as long. The black bar and the number beside the method name give the median across platforms. Dots close together mean the ranking holds everywhere; dots spread apart mean it depends on the platform. The scale is logarithmic. Absolute times are not shown because the runners are shared virtual machines of different speeds.

† This method's output was not identical to the reference method's on at least one platform (for example different attributes, ordering, type or rounding), so check what differs before you use it as a replacement. Model fits count as identical when they agree within the tolerance given with each benchmark.

Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).

## Fitted models and plots: what gets stored

Times writing and reading a fitted lm and glm (200,000 rows, 4 predictors) with qs2, stored as fitted inside a function and after four ways of shrinking the object. Task names read \<model\>\_\<write\|read\>. Methods: as\_fitted, axe\_env and butcher (the butcher package), clean\_formula\_env (the formula is built with an environment other than the fitting function), and clean\_formula\_env\_model\_FALSE (also without the stored model frame). The ggmeans (bar chart of 5 group means) and ggpoints (scatter of all rows) tasks store a ggplot built inside the data-preparation function, built by a small plotting function, the plot data alone, and a PNG file written with ggsave().

Methods are versions of the same fit, not competing functions; a lower time and a smaller file mean less is stored, and the reference page says which post-fit functions each version loses.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/storage/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/storage). Results file [`storage/results/models.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/storage/results/models.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [storage-formats](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/storage-formats.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task            | n       | Fastest                                               | Next                                   | Slowest                                 |
| :-------------- | :------ | :---------------------------------------------------- | :------------------------------------- | :-------------------------------------- |
| lm\_write       | 200,000 | clean\_formula\_env\_model\_FALSE (fastest on 9 of 9) | butcher, 1.6x                          | as\_fitted, 2.6x                        |
| lm\_read        | 200,000 | clean\_formula\_env\_model\_FALSE (fastest on 8 of 9) | clean\_formula\_env, 1.3x              | as\_fitted, 7.8x                        |
| glm\_write      | 200,000 | clean\_formula\_env\_model\_FALSE (fastest on 8 of 9) | clean\_formula\_env, 1.1x              | as\_fitted, 1.8x                        |
| glm\_read       | 200,000 | clean\_formula\_env\_model\_FALSE (fastest on 9 of 9) | clean\_formula\_env, 1.1x              | as\_fitted, 1.9x                        |
| ggmeans\_write  | 200,000 | plot\_data\_only\_drawn\_later (fastest on 9 of 9)    | plot\_built\_by\_small\_function, 34x  | png\_file, 317x                         |
| ggmeans\_read   | 200,000 | plot\_data\_only\_drawn\_later (fastest on 9 of 9)    | plot\_built\_by\_small\_function, 151x | plot\_built\_in\_data\_function, 1,647x |
| ggpoints\_write | 200,000 | plot\_data\_only\_drawn\_later (fastest on 9 of 9)    | plot\_built\_by\_small\_function, 4.7x | png\_file, 503x                         |
| ggpoints\_read  | 200,000 | plot\_data\_only\_drawn\_later (fastest on 9 of 9)    | plot\_built\_by\_small\_function, 5.6x | plot\_built\_in\_data\_function, 41x    |

![Fitted models and plots: what gets stored. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/storage-results-models-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from storage/results/models.csv"}

## Scatter plots with many points

Times drawing 500,000 points to a PNG file: as ordinary points, as single pixels, as counts in a grid, and as a sample of 20,000 points.

These are different pictures, so the faster ones are marked as not identical. Choose by what the reader has to see.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/storage/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/storage). Results file [`storage/results/plots.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/storage/results/plots.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [storage-formats](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/storage-formats.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                         | n       | Fastest                                                     | Next                              | Slowest            |
| :------------------------------------------- | :------ | :---------------------------------------------------------- | :-------------------------------- | :----------------- |
| scatter plot of 500,000 points to a PNG file | 500,000 | geom\_point() on a sample of 20,000 † (fastest on 8 of 9)   | geom\_bin2d(bins = 200) †, 1.7x   | geom\_point(), 20x |

![Scatter plots with many points. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/storage-results-plots-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from storage/results/plots.csv"}

## Writing and reading data in file formats

Times writing and reading objects in different file formats. Task names read \<object\>\_\<write\|read\> or \<object\>\_partial\_\*. Objects are a: 10-column numeric data frame (1e7 rows), b: table with a text column and ids (1e6 rows), c\_listdf and c\_listcol: 1e5 small data frames as a list or a list-column, d: 5000 x 5000 numeric matrix, e: a model object with a function and an environment, f\_shared10: a list of 10 elements that each hold the same data frame. The threads tasks repeat a and b at smaller sizes; partial tasks read only some columns (partial\_cols) or filter rows (partial\_filter\_rg\<row group size\>\_\<sorted\|unsorted\>) from a parquet file. Methods are format and setting combinations: rds, qs2, qd (qs2 data format), zap, rws, fst, nanoparquet (np), arrow and duckdb (duck), with codes such as \_t1/\_t4 (threads), \_l1 (compression level 1), snappy/zstd (compression).

Each method is a file format plus its settings, not a function for the same call; a lower time means faster writing or reading, and the partial tasks time reading only part of a stored file.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/storage/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/storage). Results file [`storage/results/storage.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/storage/results/storage.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [storage-formats](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/storage-formats.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                    | n          | Fastest                                          | Next                               | Slowest                            |
| :-------------------------------------- | :--------- | :----------------------------------------------- | :--------------------------------- | :--------------------------------- |
| a\_numdf\_write                         | 2,500,000  | qs2\_t4\_l1 (fastest on 4 of 7)                  | rws\_fast, 1.2x                    | rds\_gzip, 21x                     |
| a\_numdf\_read                          | 2,500,000  | rws\_none (fastest on 6 of 7)                    | np\_zstd †, 1.3x                   | rds\_gzip, 16x                     |
| b\_chartbl\_write                       | 100,000    | rws\_none (fastest on 4 of 7)                    | rws\_fast, 1.1x                    | rws\_compact, 40x                  |
| b\_chartbl\_read                        | 100,000    | rws\_none (fastest on 4 of 7)                    | qd\_t4, 1.1x                       | rds\_gzip, 13x                     |
| c\_listdf\_write                        | 100,000    | qd\_t4 (fastest on 6 of 7)                       | qs2\_t4\_l1, 1.0x                  | rds\_gzip, 6.9x                    |
| c\_listdf\_read                         | 100,000    | rws\_compact (fastest on 3 of 7)                 | rws, 1.0x                          | rds\_none, 10x                     |
| c\_listcol\_write                       | 100,000    | qd\_t4 (fastest on 6 of 7)                       | rws\_none, 1.1x                    | duck\_zstd †, 16x                  |
| c\_listcol\_read                        | 100,000    | rws\_compact (fastest on 4 of 7)                 | qs2\_t4, 1.6x                      | arrow\_zstd †, 28x                 |
| d\_matrix\_write                        | 25,000,000 | qs2\_t4\_l1 (fastest on 3 of 7)                  | qs2\_t4, 1.1x                      | rds\_gzip, 12x                     |
| d\_matrix\_read                         | 25,000,000 | qd\_t4 (fastest on 3 of 7)                       | qs2\_t4, 1.0x                      | rds\_gzip, 9.6x                    |
| e\_model\_write                         | 1          | qd\_t1 † (fastest on 7 of 7)                     | rws, 1.6x                          | rds\_gzip, 24x                     |
| e\_model\_read                          | 1          | qd\_t1 † (fastest on 7 of 7)                     | rws, 1.4x                          | rds\_gzip, 23x                     |
| f\_shared10\_write                      | 1,000,000  | rws\_fast (fastest on 1 of 7)                    | rws, 1.3x                          | qs2\_t1, 13x                       |
| f\_shared10\_read                       | 1,000,000  | rws\_none (fastest on 7 of 7)                    | rws\_fast, 2.9x                    | qs2\_t1, 29x                       |
| a\_numdf\_threads\_write                | 2,500,000  | qd\_t4 (fastest on 4 of 9)                       | qs2\_t4, 1.1x                      | duck\_zstd, 3.0x                   |
| a\_numdf\_threads\_read                 | 2,500,000  | qs2\_t4 (fastest on 4 of 9)                      | qd\_t4, 1.0x                       | duck\_zstd, 5.8x                   |
| b\_chartbl\_threads\_write              | 150,000    | np\_zstd † (fastest on 5 of 9)                   | qd\_t4, 1.1x                       | arrow\_zstd\_1t, 3.0x              |
| b\_chartbl\_threads\_read               | 150,000    | qd\_t4 (fastest on 7 of 9)                       | qd\_t1, 2.0x                       | duck\_zstd †, 5.8x                 |
| a\_partial\_cols                        | 2,500,000  | arrow\_col\_select (fastest on 8 of 9)           | arrow\_col\_select\_1t, 1.3x       | np\_full\_then\_subset, 5.9x       |
| a\_partial\_filter\_rg10000\_unsorted   | 2,500,000  | arrow\_open\_dataset\_filter (fastest on 8 of 9) | duck\_where\_1t, 1.6x              | np\_full\_then\_filter, 2.4x       |
| a\_partial\_filter\_rg10000\_sorted     | 2,500,000  | arrow\_open\_dataset\_filter (fastest on 9 of 9) | arrow\_filter\_1t, 1.2x            | np\_full\_then\_filter, 15x        |
| a\_partial\_filter\_rg122880\_unsorted  | 2,500,000  | qs2\_full\_then\_filter (fastest on 6 of 9)      | arrow\_open\_dataset\_filter, 1.3x | np\_full\_then\_filter, 3.8x       |
| a\_partial\_filter\_rg122880\_sorted    | 2,500,000  | arrow\_open\_dataset\_filter (fastest on 8 of 9) | arrow\_filter\_1t, 1.3x            | np\_full\_then\_filter, 12x        |
| a\_partial\_filter\_rg1000000\_unsorted | 2,500,000  | arrow\_open\_dataset\_filter (fastest on 8 of 9) | duck\_where\_1t, 2.0x              | np\_full\_then\_filter, 2.3x       |
| a\_partial\_filter\_rg1000000\_sorted   | 2,500,000  | arrow\_open\_dataset\_filter (fastest on 8 of 9) | duck\_where\_1t, 1.7x              | np\_full\_then\_filter, 4.3x       |
| b\_partial\_cols                        | 150,000    | np\_col\_select (fastest on 9 of 9)              | arrow\_col\_select\_1t, 3.0x       | qs2\_t1\_full\_then\_subset, 214x  |
| b\_partial\_filter\_rg10000\_unsorted   | 150,000    | arrow\_open\_dataset\_filter (fastest on 9 of 9) | arrow\_filter\_1t, 1.8x            | np\_full\_then\_filter, 5.2x       |
| b\_partial\_filter\_rg10000\_sorted     | 150,000    | arrow\_open\_dataset\_filter (fastest on 6 of 9) | arrow\_filter\_1t, 1.1x            | np\_full\_then\_filter, 17x        |
| b\_partial\_filter\_rg122880\_unsorted  | 150,000    | duck\_where\_1t (fastest on 6 of 9)              | duck\_where, 1.0x                  | qs2\_full\_then\_filter, 2.8x      |
| b\_partial\_filter\_rg122880\_sorted    | 150,000    | duck\_where\_1t (fastest on 5 of 9)              | duck\_where, 1.0x                  | np\_full\_then\_filter, 3.2x       |
| b\_partial\_filter\_rg1000000\_unsorted | 150,000    | duck\_where (fastest on 5 of 9)                  | duck\_where\_1t, 1.0x              | arrow\_open\_dataset\_filter, 4.2x |
| b\_partial\_filter\_rg1000000\_sorted   | 150,000    | duck\_where (fastest on 5 of 9)                  | duck\_where\_1t, 1.0x              | arrow\_open\_dataset\_filter, 4.3x |
| altrep\_qd\_b2e5                        | 200,000    | qd\_alt\_read\_touch\_1pct (fastest on 8 of 9)   | qd\_alt\_read, 1.2x                | qd\_noalt\_read\_then\_touch, 3.5x |

![Writing and reading data in file formats, part 1 of 5. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/storage-results-storage-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from storage/results/storage.csv"}

![Writing and reading data in file formats, part 2 of 5. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/storage-results-storage-2.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from storage/results/storage.csv"}

![Writing and reading data in file formats, part 3 of 5. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/storage-results-storage-3.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from storage/results/storage.csv"}

![Writing and reading data in file formats, part 4 of 5. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/storage-results-storage-4.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from storage/results/storage.csv"}

![Writing and reading data in file formats, part 5 of 5. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/storage-results-storage-5.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from storage/results/storage.csv"}
