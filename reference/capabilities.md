# What works where

51 small tests, each in its own process, in 11 environments. The machines of Claude and Copilot and the slim containers, which stand for Cloudflare Containers and AWS Lambda, are [imitations](../methods.md#real-and-imitated). Environments with the same results share a column. "no" links to the reason and a way around it.

On GitHub's runners everything works. Elsewhere, most failures come from a blocked host, from packages that conda-forge does not have, or from an image without a compiler. webR in Node passes 16 of the 51.

Source: GitHub Actions run [51857557829](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51857557829.txt), 2026-12-25; [`capabilities.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/results/capabilities.csv). The [code of the tests](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/smoke/capabilities.R) is short enough to read.

## Documents

::: {layout-align="left"}

::: {.cell-output-display}

| Test                             | GitHub's runners | Claude, R hosts allowed | Copilot on GitHub Actions | Slim containers | GitHub, conda-forge | Claude and Copilot, conda-forge | webR in Node    |
| :------------------------------- | :--------------- | :---------------------- | :------------------------ | :-------------- | :------------------ | :------------------------------ | :-------------- |
| ggplot2: save a PNG              | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| knitr: run chunks and plots      | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| rmarkdown: render to HTML        | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| Quarto: render to HTML           | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| Quarto: render to PDF with Typst | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| Quarto 2 preview: render to HTML | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |

:::

:::

## targets

::: {layout-align="left"}

::: {.cell-output-display}

| Test                              | GitHub's runners | Claude, R hosts allowed | Copilot on GitHub Actions | Slim containers | GitHub, conda-forge | Claude and Copilot, conda-forge | webR in Node    |
| :-------------------------------- | :--------------- | :---------------------- | :------------------------ | :-------------- | :------------------ | :------------------------------ | :-------------- |
| tar\_make(), in a child process   | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| tar\_make(callr\_function = NULL) | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| tar\_make() with crew workers     | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |

:::

:::

## Parallel work

::: {layout-align="left"}

::: {.cell-output-display}

| Test                                 | GitHub's runners | Claude, R hosts allowed | Copilot on GitHub Actions | Slim containers | GitHub, conda-forge | Claude and Copilot, conda-forge | webR in Node    |
| :----------------------------------- | :--------------- | :---------------------- | :------------------------ | :-------------- | :------------------ | :------------------------------ | :-------------- |
| mirai: run code in worker processes  | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| mori: share memory between processes | yes              | yes                     | yes                       | yes             | [no](#why){.no}     | [no](#why){.no}                 | [no](#why){.no} |
| mizu: worker pool                    | yes              | yes                     | yes                       | yes             | [no](#why){.no}     | [no](#why){.no}                 | [no](#why){.no} |
| crew: local controller               | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |

:::

:::

## Web apps

::: {layout-align="left"}

::: {.cell-output-display}

| Test                                 | GitHub's runners | Claude, R hosts allowed | Copilot on GitHub Actions | Slim containers | GitHub, conda-forge | Claude and Copilot, conda-forge | webR in Node    |
| :----------------------------------- | :--------------- | :---------------------- | :------------------------ | :-------------- | :------------------ | :------------------------------ | :-------------- |
| plumber: four slow requests at once  | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| plumber2: four slow requests at once | yes              | yes                     | yes                       | yes             | [no](#why){.no}     | [no](#why){.no}                 | [no](#why){.no} |
| Shiny: serve an app                  | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| Shiny: ExtendedTask with mirai       | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |

:::

:::

## Data

::: {layout-align="left"}

::: {.cell-output-display}

| Test                                            | GitHub's runners | Claude, R hosts allowed | Copilot on GitHub Actions | Slim containers | GitHub, conda-forge | Claude and Copilot, conda-forge | webR in Node    |
| :---------------------------------------------- | :--------------- | :---------------------- | :------------------------ | :-------------- | :------------------ | :------------------------------ | :-------------- |
| arrow: write and read a Parquet file            | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| arrow: S3 support built in                      | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| nanoparquet: write and read a Parquet file      | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| duckdb: run a query                             | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| duckdb: query a Parquet file                    | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| duckdb: install the httpfs extension            | yes              | [no](#why){.no}         | [no](#why){.no}           | yes             | yes                 | [no](#why){.no}                 | [no](#why){.no} |
| qs2: save and read an object                    | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| openxlsx2: write and read a workbook            | yes              | [no](#why){.no}         | yes                       | [no](#why){.no} | yes                 | yes                             | yes             |
| openxlsx2: the same, set to use the zip package | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| polars: query a data frame                      | yes              | [no](#why){.no}         | [no](#why){.no}           | [no](#why){.no} | yes                 | [no](#why){.no}                 | [no](#why){.no} |

:::

:::

## Geospatial

::: {layout-align="left"}

::: {.cell-output-display}

| Test                                            | GitHub's runners | Claude, R hosts allowed | Copilot on GitHub Actions | Slim containers | GitHub, conda-forge | Claude and Copilot, conda-forge | webR in Node    |
| :---------------------------------------------- | :--------------- | :---------------------- | :------------------------ | :-------------- | :------------------ | :------------------------------ | :-------------- |
| sf: read a shapefile and transform coordinates  | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| sf: write, read and query a GeoPackage          | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| s2 and lwgeom: distances and valid shapes       | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| terra: project, write and extract from a raster | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| terra: read a raster over the network           | yes              | yes                     | yes                       | yes             | yes                 | [some runs](#why){.no}          | [no](#why){.no} |
| stars: read and warp a raster                   | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| exactextractr: zonal statistics                 | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| spdep and gstat: neighbours and kriging         | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| tmap: draw a map to PNG                         | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| leaflet: save a map as HTML                     | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| duckdb: install the spatial extension           | yes              | [no](#why){.no}         | [no](#why){.no}           | yes             | yes                 | [no](#why){.no}                 | [no](#why){.no} |

:::

:::

The portable packages contain GDAL 3.8.5, PROJ 9.6.2, GEOS 3.14.1. conda-forge has GDAL 3.13.3, PROJ 9.9.0, GEOS 3.14.1, without Parquet. webR has GDAL 3.8.1, PROJ 9.2.0, GEOS 3.11.2, without Parquet, netCDF, HDF5. The test looked for ten common drivers: GeoPackage, GeoJSON, FlatGeobuf, Parquet, OpenFileGDB, netCDF, HDF5, COG, Zarr and PMTiles.

## Developing packages

::: {layout-align="left"}

::: {.cell-output-display}

| Test                              | GitHub's runners | Claude, R hosts allowed | Copilot on GitHub Actions | Slim containers | GitHub, conda-forge | Claude and Copilot, conda-forge | webR in Node    |
| :-------------------------------- | :--------------- | :---------------------- | :------------------------ | :-------------- | :------------------ | :------------------------------ | :-------------- |
| Compile C code                    | yes              | yes                     | yes                       | [no](#why){.no} | yes                 | yes                             | [no](#why){.no} |
| testthat: run tests               | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| roxygen2: write documentation     | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| devtools: load\_all() with C code | yes              | yes                     | yes                       | [no](#why){.no} | yes                 | yes                             | [no](#why){.no} |
| R CMD check                       | yes              | yes                     | yes                       | [no](#why){.no} | yes                 | yes                             | [no](#why){.no} |
| covr: test coverage               | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| pkgdown: build a site             | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| lintr                             | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| styler                            | yes              | yes                     | yes                       | yes             | yes                 | yes                             | yes             |
| air (formatter)                   | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| jarl (linter)                     | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |
| panache (Quarto formatter)        | yes              | yes                     | yes                       | yes             | yes                 | yes                             | [no](#why){.no} |

:::

:::

## Network

::: {layout-align="left"}

::: {.cell-output-display}

| Test                           | GitHub's runners | Claude, R hosts allowed | Copilot on GitHub Actions | Slim containers | GitHub, conda-forge | Claude and Copilot, conda-forge | webR in Node |
| :----------------------------- | :--------------- | :---------------------- | :------------------------ | :-------------- | :------------------ | :------------------------------ | :----------- |
| Download over HTTPS with httr2 | yes              | yes                     | [no](#why){.no}           | yes             | yes                 | [no](#why){.no}                 | yes          |

:::

:::

## Why

::: {layout-align="left"}

::: {.cell-output-display}

| Test                                                                                                                                                                                              | Where                                                                               | Why                                                                                                      | What to do                                                                                                                |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| Compile C code                                                                                                                                                                                    | Slim containers                                                                     | The slim image has no compiler                                                                           | Install build-essential in the image, if you compile there                                                                |
| devtools: load\_all() with C code; R CMD check                                                                                                                                                    | Slim containers                                                                     | The slim image has no compiler                                                                           | Develop on a machine with a compiler: GitHub, Claude and Copilot have one                                                 |
| polars: query a data frame                                                                                                                                                                        | Slim containers                                                                     | polars is not on CRAN and has to be compiled                                                             | Install it while building the image                                                                                       |
| polars: query a data frame                                                                                                                                                                        | Claude, R hosts allowed; Copilot on GitHub Actions; Claude and Copilot, conda-forge | polars comes from community.r-multiverse.org                                                             | Allow that host                                                                                                           |
| duckdb: install the httpfs extension; duckdb: install the spatial extension                                                                                                                       | Claude, R hosts allowed; Copilot on GitHub Actions; Claude and Copilot, conda-forge | DuckDB downloads extensions from extensions.duckdb.org                                                   | Allow that host, or read files with arrow or nanoparquet                                                                  |
| Download over HTTPS with httr2                                                                                                                                                                    | Copilot on GitHub Actions; Claude and Copilot, conda-forge                          | The probe asks p3m.dev                                                                                   | Allow the hosts that your code calls                                                                                      |
| openxlsx2: write and read a workbook                                                                                                                                                              | Claude, R hosts allowed; Slim containers                                            | Portable R expects /usr/bin/zip. Slim images do not have it, and Claude's list of tools does not name it | Add the package zip and set options(openxlsx2.no\_utils\_zip = TRUE) in .Rprofile, or run apt-get install zip in setup.sh |
| mori: share memory between processes; mizu: worker pool; plumber2: four slow requests at once                                                                                                     | GitHub, conda-forge; Claude and Copilot, conda-forge                                | conda-forge does not have the package                                                                    | Use rig                                                                                                                   |
| terra: read a raster over the network                                                                                                                                                             | Claude and Copilot, conda-forge                                                     | It failed in some runs and passed in others. This site did not find out why                              | Download the file first, or try again                                                                                     |
| arrow: write and read a Parquet file; arrow: S3 support built in; qs2: save and read an object                                                                                                    | webR in Node                                                                        | No WebAssembly binary                                                                                    | Use nanoparquet                                                                                                           |
| tmap: draw a map to PNG                                                                                                                                                                           | webR in Node                                                                        | No WebAssembly binary of XML, which tmap needs                                                           | Use ggplot2 with geom\_sf()                                                                                               |
| polars: query a data frame                                                                                                                                                                        | webR in Node                                                                        | No WebAssembly binary                                                                                    | Use dplyr, data.table or duckdb                                                                                           |
| Compile C code; devtools: load\_all() with C code; R CMD check                                                                                                                                    | webR in Node                                                                        | WebAssembly cannot start programs                                                                        |                                                                                                                           |
| Quarto: render to HTML; Quarto: render to PDF with Typst; Quarto 2 preview: render to HTML; rmarkdown: render to HTML; air (formatter); jarl (linter); panache (Quarto formatter)                 | webR in Node                                                                        | WebAssembly cannot start programs                                                                        | Use knitr or litedown for documents                                                                                       |
| mizu: worker pool                                                                                                                                                                                 | webR in Node                                                                        | webR has an old version without worker pools                                                             |                                                                                                                           |
| tar\_make(), in a child process; tar\_make() with crew workers; crew: local controller; mirai: run code in worker processes; mori: share memory between processes; Shiny: ExtendedTask with mirai | webR in Node                                                                        | WebAssembly cannot start other R processes                                                               | Run targets with callr\_function = NULL                                                                                   |
| Shiny: serve an app; plumber: four slow requests at once; plumber2: four slow requests at once                                                                                                    | webR in Node                                                                        | webR cannot listen on a port                                                                             | Use a container                                                                                                           |
| duckdb: install the httpfs extension; duckdb: install the spatial extension                                                                                                                       | webR in Node                                                                        | DuckDB has no extensions for webR's R                                                                    |                                                                                                                           |
| terra: read a raster over the network                                                                                                                                                             | webR in Node                                                                        | GDAL cannot use the network in WebAssembly                                                               | Download the file first                                                                                                   |
| terra: project, write and extract from a raster                                                                                                                                                   | webR in Node                                                                        | terra writes GeoTIFF files with threads, which hangs                                                     | `writeRaster(..., gdal = "NUM_THREADS=1")`                                                                                |
| s2 and lwgeom: distances and valid shapes; exactextractr: zonal statistics                                                                                                                        | webR in Node                                                                        | The WebAssembly builds of lwgeom and exactextractr do not work                                           | Use sf, s2, stars and terra without them                                                                                  |
| testthat: run tests; roxygen2: write documentation; covr: test coverage; pkgdown: build a site                                                                                                    | webR in Node                                                                        | pkgload does not load from inside another call in webR 0.6.1, and these packages call it                 | Put `library(pkgload)` first, on its own line                                                                             |

: Every failure above, with its reason. {.caption-top .table}

:::

:::

## Whole pipelines

One pipeline puts most of this together: it downloads a file, writes Parquet with arrow and nanoparquet, queries it with DuckDB, runs branches on crew workers, uses mirai, mori and mizu inside targets, and renders four reports.

::: {layout-align="left"}

::: {.cell-output-display}

| Runner                    | Quarto 1, 1 process | Quarto 1, 3 workers | Quarto 2 preview, 1 process | Quarto 2 preview, 3 workers |
| :------------------------ | ------------------: | ------------------: | --------------------------: | --------------------------: |
| ubuntu-slim (1 CPU)       | 37 s                | 43 s                | 15 s                        | 22 s                        |
| ubuntu-latest (2 CPUs)    | 16 s                | 17 s                | 8.8 s                       | 9.2 s                       |
| ubuntu-24.04-arm (2 CPUs) | 20 s                | 17 s                | 9.8 s                       | 9.0 s                       |

: Time for the first run. Every second run skipped all targets. These runners had 2 CPUs, as in private repositories; in public ones they have 4. Source: GitHub Actions run [51825045721](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51825045721.txt), 2026-12-25; [`workflows.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/results/workflows.csv). {.caption-top .table}

:::

:::

Quarto 2 is a preview. It has no `quarto inspect`, which `tar_quarto()` needs, and it ignores `-P` for parameters. The [test pipeline](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/workflow/_targets.R) shows a way to call it from targets. It also needs `QUARTO_R` set to `Rscript` when R is not on the `PATH`, as in a rig project.
