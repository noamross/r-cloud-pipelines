# Packages

**Most packages just work.** Of the 480 packages tried, 472 worked from portable binaries on a GitHub runner, 439 from conda-forge, and 370 in webR, which runs R as WebAssembly. Search the [table of all packages](#all-packages) for yours.

"Worked" means that a package installed, loaded and ran up to eight examples from its help pages. The list has the 300 most downloaded packages of CRAN and those that matter for the topics on this site.

::: {layout-align="left"}

::: {.cell-output-display}

| Environment                       | All examples run | Loads, has no examples to run | Some examples fail | All examples fail | Does not load | No binary | Crashed |
| :-------------------------------- | ---------------: | ----------------------------: | -----------------: | ----------------: | ------------: | --------: | ------: |
| Portable binaries, GitHub x86-64  | 434              | 38                            | 3                  | 0                 | 0             | 5         | 0       |
| Portable binaries, GitHub arm64   | 434              | 38                            | 3                  | 0                 | 0             | 5         | 0       |
| Portable binaries, slim container | 431              | 38                            | 3                  | 1                 | 2             | 5         | 0       |
| conda-forge                       | 400              | 39                            | 11                 | 2                 | 0             | 28        | 0       |
| webR in Node                      | 337              | 33                            | 53                 | 10                | 25            | 21        | 1       |

: Packages out of 480. Source: GitHub Actions runs [51845067113](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51845067113.txt), [51847581826](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51847581826.txt), [51849566276](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51849566276.txt), 2026-12-25; [`packages.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/packages/results/packages.csv). {.caption-top .table}

:::

:::

An example counts if it passes in at least one environment. The others need a key, a screen or a package that none of them has. The slim container is `debian:trixie-slim` with R and the packages, without a compiler.

## Packages without a binary

::: {layout-align="left"}

::: {.cell-output-display}

| Source                            | Of the 480 packages on this site | Of 400 random CRAN packages |
| :-------------------------------- | -------------------------------: | --------------------------: |
| r2u, for Ubuntu 24.04             | 479                              | 399                         |
| Posit's binaries for Ubuntu 24.04 | 478                              | 394                         |
| Portable Linux binaries, x86-64   | 473                              | 384                         |
| Portable Linux binaries, arm64    | 472                              | 381                         |
| webR's repository (WebAssembly)   | 459                              | 358                         |
| conda-forge, R 4.5 or older       | 452                              | 54                          |
| conda-forge, R 4.6                | 414                              | 45                          |
| Ubuntu 24.04's own packages       | 344                              | 9                           |
| FreeBSD's own packages            | 276                              | 7                           |

: Packages that need no compiling. As of 2026-12-25, from the repositories\' indexes; [`coverage.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/install/results/coverage.csv). {.caption-top .table}

:::

:::

The index of the portable binaries changes from day to day. It had none of EpiNow2 and prophet that day. rig looks further back, and installed the binaries of an earlier date.

rig compiles what has no binary at all, if the machine has a compiler. These 5 of the site's packages have no portable binary for Linux:

::: {layout-align="left"}

::: {.cell-output-display}

| Package    | Result       | Compiled in | Ubuntu packages added | Note                                                            |
| :--------- | :----------- | ----------: | --------------------: | :-------------------------------------------------------------- |
| rayshader  | works        | 5 min       | 89                    |                                                                 |
| gdalraster | works        | 35 s        | 157                   |                                                                 |
| geotargets | works        | 7.0 s       | 23                    |                                                                 |
| rjags      | [fails]{.no} |             |                       | Needs the JAGS library first                                    |
| text2vec   | [fails]{.no} |             |                       | Its dependency rsparse has a portable binary that does not load |

: Compiling on a GitHub runner. Source: GitHub Actions run [51845067113](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51845067113.txt), 2026-12-25; [`compiled.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/packages/results/compiled.csv). {.caption-top .table}

:::

:::

If your packages are missing elsewhere, start from an [r2u image](../containers/index.md): it has 399 of the 400 random packages.

conda-forge does not have adbcdrivermanager, archdata, btw, CoordinateCleaner, crew.aws.batch, elevatr, EpiEstim, EpiNow2, fiery, geos, geotargets, incidence2, keras3, mapgl, mapsf, mcptools, Microsoft365R, mizu, mori, osrm, outbreaker2, plumber2, ragnar, sfnetworks, shinylive, shinytest2, tidyterra, watcher. 62 other packages were older there than on CRAN.

## Packages that work only in part {#portable-binaries-and-conda-forge}

::: {layout-align="left"}

::: {.cell-output-display}

| Package      | Where                  | Examples that fail | Why                                                                                  | What to do                                                                          |
| :----------- | :--------------------- | -----------------: | :----------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------- |
| forcats      | GitHub                 | 1 of 8             | The example draws random numbers and fails by chance, not because of the environment |                                                                                     |
| gdalcubes    | GitHub, Slim container | 7 of 8             | Does not find PROJ's database                                                        | Set `PROJ_DATA` to `system.file("proj", package = "sf")`                            |
| inline       | Slim container         | 2 of 2             | The slim image has no compiler                                                       | Install `build-essential`                                                           |
| magick       | GitHub, Slim container | 1 of 8             | Cannot draw text                                                                     | Draw text with ggplot2 or ragg                                                      |
| pkgbuild     | Slim container         | 2 of 5             | The slim image has no compiler                                                       | Install `build-essential`                                                           |
| rJava        | Slim container         | 7 of 7             | The slim image has no Java                                                           | Install `default-jre-headless` and add `$JAVA_HOME/lib/server` to `LD_LIBRARY_PATH` |
| rgl          | Slim container         | 8 of 8             | The slim image has no OpenGL                                                         | Set `RGL_USE_NULL=TRUE`. Plots then go to `rglwidget()`                             |
| glmmTMB      | conda-forge            | 1 of 8             | Version 1.1.14, without what the newer examples use                                  |                                                                                     |
| goodpractice | conda-forge            | 5 of 8             | Version 1.0.5, without what the newer examples use                                   |                                                                                     |
| gtsummary    | conda-forge            | 1 of 8             | Version 2.6.1, without what the newer examples use                                   |                                                                                     |
| highcharter  | conda-forge            | 2 of 8             | The example reads a file from the network that did not arrive                        |                                                                                     |
| leafgl       | conda-forge            | 1 of 3             | Version 0.2.2, without what the newer examples use                                   |                                                                                     |
| pdftools     | conda-forge            | 1 of 1             | The example reads a manual that conda-forge's R does not include                     |                                                                                     |
| selectr      | conda-forge            | 2 of 2             | Version 0.6.0, without what the newer examples use                                   |                                                                                     |
| spdep        | conda-forge            | 2 of 8             | Version 1.4.2, without what the newer examples use                                   |                                                                                     |
| stars        | conda-forge            | 1 of 8             | The example for `aggregate()` crashed or ran out of time                             |                                                                                     |
| tidygraph    | conda-forge            | 1 of 8             | Version 1.3.0, without what the newer examples use                                   |                                                                                     |
| tinytable    | conda-forge            | 4 of 8             | Version 0.19.0, without what the newer examples use                                  |                                                                                     |
| units        | conda-forge            | 1 of 8             | Version 1.0.1, without what the newer examples use                                   |                                                                                     |
| vapour       | conda-forge            | 1 of 8             | Version 0.16.0, without what the newer examples use                                  |                                                                                     |

: Every package that loads or runs only in part. Source: GitHub Actions runs [51845067113](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51845067113.txt), [51847581826](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51847581826.txt), 2026-12-25; [`packages.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/packages/results/packages.csv). {.caption-top .table}

:::

:::

## webR

R in WebAssembly cannot start other processes, and some packages crash there. [R in JavaScript runtimes](../wasm/index.md) says what webR is good for, and [What works where](capabilities.md#why) what to use in place of what fails.

::: {layout-align="left"}

::: {.cell-output-display}

| First problem                                      | Nothing works                                                                           | Some examples fail                                                                                                |
| -------------------------------------------------- | --------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------- |
| Crashes or stops with an internal error            | devtools, exactextractr, geos, h3jsr, pkgload, ranger, rmapshaper, V8                   | datawizard, e1071, flextable, igraph, mirai, mori, nanonext, pbkrtest, plotly, xts                                |
| Starts another process                             | crew.aws.batch, fiery, inline, paws, paws.storage, plumber2, sys                        | brew, future, litedown, pkgbuild, processx, psych, ragnar, withr, xfun, zip                                       |
| Older version, without what the newer examples use | languageserver                                                                          | covr, gdtools, gtsummary, haven, jose, mizu, mvtnorm, rvest, S7, secretbase, spdep, textshaping, tinytable, units |
| Compiled code does not load                        | gdalraster, lightgbm, lwgeom, phytools, quanteda, RCurl, RSQLite, shinymanager, xgboost |                                                                                                                   |
| A package that it needs is missing or too old      | chromote, fst, glmmTMB, rayshader, text2vec, tidync, tmap, webshot2                     |                                                                                                                   |
| Reads a file or the network in a way webR cannot   | doParallel                                                                              | digest, gert, highcharter, iterators, readr, sodium                                                               |
| Takes over a minute                                |                                                                                         | mnormt                                                                                                            |
| Other error                                        | carrier, fasterize                                                                      | caret, dbplyr, dismo, dplyr, forcats, hdf5r, listenv, officer, parallelly, progressr, rnaturalearth, vroom        |

: Packages that do not run fully in webR 0.6.1 on Node, by their first error. Source: GitHub Actions run [51849566276](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51849566276.txt), 2026-12-25; [`packages.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/packages/results/packages.csv). {.caption-top .table}

:::

:::

webR's repository has no binary of arrow, clustermq, EpiNow2, gdalcubes, landscapemetrics, ncdf4, odbc, pak, prophet, qs2, rjags, rJava, RMariaDB, RNetCDF, RPostgres, rstan, rstanarm, vapour, watcher, websocket, XML.

## All packages

::: {layout-align="left"}

::: {.cell-output-display}

:::

:::

"runs": all examples pass. "loads": the package loads and has no examples that can run by themselves. The search box looks through all columns, so "geospatial" or "no binary" work too. The same table with versions and error messages is [`bench/packages/results/packages.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/packages/results/packages.csv); [`bench/packages/results/examples.csv.gz`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/packages/results/examples.csv.gz) has every example.
