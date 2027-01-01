# Which packages work where

**When this matters.** Before you choose how R and packages get onto a machine, and when a package is missing or fails there. Tested: 480 packages, the most downloaded of CRAN and some for special topics, with up to 8 examples from their help pages.

## In short

- **R on a machine, in an image or on a runner:** Posit binaries, with rig or `actions/setup-r`. Almost every package works, also in a slim image. mori and mizu also need shared memory, which not every container platform has (`known-failures.md`).
- **The network blocks their hosts:** conda-forge. Fewer packages, and some are older.
- **The image must be small:** Alpine with binaries from rpkgs.com. More packages work than in webR, fewer than from conda-forge.
- **R inside JavaScript:** webR. Look up each package below.

| Way | Works | Examples fail | Does not load | No binary | Older than on CRAN |
|:---|---:|---:|---:|---:|---:|
| rig's R, Posit binaries, x86-64 | 472 | 3 | 0 | 5 | 0 |
| the same, arm64 | 472 | 3 | 0 | 5 | 0 |
| the same, slim container | 469 | 4 | 2 | 5 | 0 |
| conda-forge | 439 | 13 | 0 | 28 | 62 |
| rpkgs.com on Alpine, `rhub/r-minimal:4.5` | 420 | 17 | 32 | 11 | 3 |
| the same, `rhub/r-minimal:4.6` | 385 | 23 | 54 | 18 | 10 |
| the same, Alpine 3.24 with its own R 4.6 | 422 | 22 | 27 | 9 | 12 |
| the same, `devxygmbh/r-alpine:4.6` | 297 | 10 | 154 | 19 | 14 |
| webR | 370 | 63 | 26 | 21 | 140 |

Source: measurements `packages/packages.csv`, GitHub Actions, 2026-12-25 to 2026-12-29. Counts out of 480 packages per way. "Works": it loads, and all examples that were tried ran (with Posit binaries 38 packages have none). "Examples fail": at least one. "Does not load" includes crashes. "Older" compares with rig's version in the same runs.

A package that is not in this list was not tested.

## Posit binaries (rig, `actions/setup-r`, slim containers)

No binary, so it is compiled or cannot be installed: gdalraster, geotargets, rayshader, rjags, text2vec.

| Package | Where | Why | What to do |
|:---|:---|:---|:---|
| forcats | also with a full system | The example draws random numbers and fails by chance, not because of the environment |  |
| gdalcubes | also with a full system | Does not find PROJ's database | Set `PROJ_DATA` to `system.file("proj", package = "sf")` |
| magick | also with a full system | Cannot draw text | Draw text with ggplot2 or ragg |
| inline | slim container only | The slim image has no compiler | Install `build-essential` |
| pkgbuild | slim container only | The slim image has no compiler | Install `build-essential` |
| rJava | slim container only | The slim image has no Java | Install `default-jre-headless` and add `$JAVA_HOME/lib/server` to `LD_LIBRARY_PATH` |
| rgl | slim container only | The slim image has no OpenGL | Set `RGL_USE_NULL=TRUE`. Plots then go to `rglwidget()` |

Outside the tables: polars is not on CRAN and needs a compiler or its own repository. openxlsx2 writes files with `/usr/bin/zip`, which slim images do not have: add the package zip and set `options(openxlsx2.no_utils_zip = TRUE)`.

A slim image has no compiler, no Java and no OpenGL: add them when you build the image, not when it starts.

## conda-forge

Use it where the other hosts are blocked (how: skill `r-cloud-agents`).

- **Not there:** adbcdrivermanager, archdata, btw, CoordinateCleaner, crew.aws.batch, elevatr, EpiEstim, EpiNow2, fiery, geos, geotargets, incidence2, keras3, mapgl, mapsf, mcptools, Microsoft365R, mizu, mori, osrm, outbreaker2, plumber2, ragnar, sfnetworks, shinylive, shinytest2, tidyterra, watcher.
- **Older than on CRAN:** arrow, bookdown, colorspace, curl, Deriv, glmmTMB, glmnet, goodpractice, gstat, gtsummary, highcharter, Hmisc, jpeg, lava, lavaan, leafgl, litedown, markdown, Matrix, mgcv, mvtnorm, nlme, openssl, openxlsx2, paws, paws.storage, pbapply, purrr, qs2, quanteda, QuickJSR, RcppParallel, RCurl, reticulate, roxygen2, RPostgres, rstan, rstantools, s2, selectr, Seurat, sf, shiny, shinystan, sp, spatstat, spdep, StanHeaders, survival, terra, tidycensus, tidygraph, tidymodels, tinytable, tinytex, tm, units, vapour, vegan, vetiver, xfun, zoo. Examples that use newer functions fail.
- **Examples fail:** glmmTMB, goodpractice, gtsummary, highcharter, leafgl, pdftools, selectr, spdep, stars, tidygraph, tinytable, units, vapour. For pdftools and highcharter only the example is at fault: it needs a manual that is not there, or a file from the network.

For a package that is not there, use rig, or compile it with the compiler packages of conda-forge.

## Alpine (binaries from rpkgs.com)

Posit's portable binaries do not load on Alpine. [rpkgs.com](https://rpkgs.com) builds binaries for it, on x86-64 and arm64[^1]. Use it for a small API or job in a small image. For everything else a slim Debian image is safer. The counts above are from x86-64, in images that also got make, time zones, fonts and every system library that the binaries name, but no compiler. The commands and errors below were tried by hand on 2026-12-29.

- **Take `rhub/r-minimal:4.5`.** plumber, shiny, dplyr, data.table, ggplot2, targets, crew, arrow and duckdb work there. sf, terra and what needs them do not: its Alpine 3.22 has an older GDAL than their binaries need.
- **For geospatial packages take `alpine:3.24` with `apk add R`,** which is R 4.6. It needs the two settings below, and sf and terra need `apk add gdal geos proj onetbb udunits` (tried on arm64, 2026-12-29). nlme and duckdb have no binary there. mgcv, lme4, ape and what needs them (brms, caret) need nlme: compile it first (`apk add R-dev gcc g++ gfortran musl-dev openblas-dev gettext-dev`, then install it from CRAN; tried on arm64, 2026-12-29).
- **R 4.6:** ragg draws nothing (`Graphics API version mismatch`), because its binary, like almost all of them, was built with R 4.5[^2]. So `rhub/r-minimal:4.6` is a worse choice than 4.5.
- **`devxygmbh/r-alpine:4.6`,** from the makers of rpkgs.com, has Alpine 3.25. The index for it had no Rcpp and no digest for R 4.6, so most apps fail.
- No binary for `r-minimal:4.5`: devtools, doBy, hdf5r, hexbin, pdftools, rjags, rJava, rmapshaper, rnaturalearth, sfnetworks, spatialreg.
- Does not load there: CoordinateCleaner, dismo, EpiNow2, exactextractr, fasterize, gdalcubes, gdalraster, ggspatial, h3jsr, Hmisc, leafem, lidR, lwgeom, mapgl, mapsf, mapview, osrm, plumber2, prophet, raster, rstac, rstanarm, sf, spatialsample, spdep, stars, terra, tidycensus, tidyterra, tigris, tmap, vapour.

``` dockerfile
FROM rhub/r-minimal:4.5
RUN apk add --no-cache libstdc++ icu-libs libcurl libsodium libuv \
  && R -s -e 'install.packages("plumber", repos = "https://cran.rpkgs.com/amd64/alpine323/latest"); library(plumber); loadNamespace("httpuv")'
```

- The binaries need libraries of the system. If one is missing, `library()` names it (`Error loading shared library libuv.so.1`), and `apk add so:libuv.so.1` finds the package. For `libopenblas.so.3` add `openblas`.

- **R 4.6** has to say its version, or it gets binaries for R 4.5, and rlang and data.table do not load (`SET_GROWABLE_BIT: symbol not found`). `options(HTTPUserAgent = )` did not help. This did (on arm64, write `arm64` for `amd64`):

  ``` r
  agent <- c("User-Agent" = sprintf("R (%s %s)", getRversion(), R.version$platform))
  options(repos = "https://cran.rpkgs.com/amd64/alpine324/latest")
  install.packages("plumber", available = available.packages(headers = agent), headers = agent)
  ```

- **Alpine's own R** (`apk add R`): `libintl_dgettext: symbol not found` goes away with `apk add libintl` and `ENV LD_PRELOAD=/usr/lib/libintl.so.8`.

- **rig** installs R on Alpine, but then takes Posit's binaries for glibc. It says `Installed`, and compiled packages do not load (rig 0.12.1).

- There is no lock file, old releases of Alpine disappear[^3], and all users share one monthly download limit[^4]. Keep the finished image.

## webR

webR has its own repository of WebAssembly builds. A package is missing, loads and fails, or works. First what to use instead:

| You need | Not in webR, or broken | Use |
|----|----|----|
| Parquet | arrow | nanoparquet, or duckdb |
| Save objects fast | qs2 | `saveRDS()` |
| SQL | RSQLite (does not load) | duckdb, without downloaded extensions |
| Data frames | polars (needs a compiler) | dplyr, data.table |
| Maps | tmap (needs XML) | ggplot2 with `geom_sf()` |
| Geometry | lwgeom | sf, s2 |
| H3 cells | h3jsr (crashes Node, because of V8), h3o (fails at the first call) | h3r |
| Parallel work | crew, mirai workers, `future` | one R; `tar_make(callr_function = NULL)` |
| Web server | plumber, plumber2, Shiny server | a handler in JavaScript |
| Documents | Quarto, rmarkdown (pandoc) | knitr, litedown |
| Package development | devtools (`evaluation nested too deeply` from pkgload) | a native R. For a small test: `library(pkgload)` first, on its own line. devtools then loads, and `testthat::test_local()` and `roxygen2::roxygenise()` run |

h3r, h3o and the row on package development were tried with one small case each in Node, outside the tables.

- **No binary:** arrow, clustermq, EpiNow2, gdalcubes, landscapemetrics, ncdf4, odbc, pak, prophet, qs2, rjags, rJava, RMariaDB, RNetCDF, RPostgres, rstan, rstanarm, vapour, watcher, websocket, XML.
- **Does not load, or crashes:** chromote, crew.aws.batch, devtools, fiery, fst, gdalraster, geos, glmmTMB, h3jsr, lightgbm, lwgeom, paws, paws.storage, phytools, pkgload, plumber2, quanteda, rayshader, RCurl, RSQLite, shinymanager, text2vec, tidync, tmap, webshot2, xgboost.
- **Loads, but all examples fail:** carrier, doParallel, exactextractr, fasterize, inline, languageserver, ranger, rmapshaper, sys, V8.
- **Some examples fail, others run:** brew, caret, covr, datawizard, dbplyr, digest, dismo, dplyr, e1071, flextable, forcats, future, gdtools, gert, gtsummary, haven, hdf5r, highcharter, igraph, iterators, jose, listenv, litedown, mirai, mizu, mnormt, mori, mvtnorm, nanonext, officer, parallelly, pbkrtest, pkgbuild, plotly, processx, progressr, psych, ragnar, readr, rnaturalearth, rvest, S7, secretbase, sodium, spdep, textshaping, tinytable, units, vroom, withr, xfun, xts, zip. Often one function is the reason: dplyr ran 7 of 8, litedown 7 of 8.
- **Older than on CRAN:** 140 packages; the file has the versions.

callr, crew, plumber and shiny are not in these lists: they load, and the examples that were tried ran. Starting a process or a server fails all the same.

GDAL in webR cannot use the network: download the file first. `terra::writeRaster()` needs `gdal = "NUM_THREADS=1"`.

The full table, with versions and error messages, is [`bench/packages/results/packages.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/packages/results/packages.csv).

## Check another package

webR, is there a build? Ask the index of the binaries:

``` r
index <- available.packages(contriburl = "https://repo.r-wasm.org/bin/emscripten/contrib/4.6")
c("h3r", "arrow") %in% rownames(index)
```

`4.6` is the R version of webR. Do not use `repos = "https://repo.r-wasm.org"`: that lists source packages, arrow among them.

webR, does it work? Load it and call what you need, in Node (`npm install webr`):

``` javascript
import { WebR } from "webr";

const webR = new WebR({ interactive: false });
await webR.init();
await webR.installPackages(["h3r"]);
console.log(await webR.evalRString("library(h3r); format(latLngToCell(lat = 40.7, lng = -74, resolution = 7))"));
await webR.close();
```

Without R, ask for the file `PACKAGES` of the same repository with `curl`. A line is printed for each package that has a build:

``` sh
curl -fsSL https://repo.r-wasm.org/bin/emscripten/contrib/4.6/PACKAGES | grep -x -e 'Package: h3r' -e 'Package: arrow'
```

Was it among the packages that we tested? Look for it in the table of results; no line means not tested:

``` sh
curl -fsSL https://raw.githubusercontent.com/noamross/r-cloud-pipelines/main/bench/packages/results/packages.csv | grep -F ',webr,sf,'
```

conda-forge, is there a build? The name is `r-` and the package in lower case; `404` means no:

``` sh
curl -s -o /dev/null -w '%{http_code}\n' https://api.anaconda.org/package/conda-forge/r-arrow
```

Posit binaries: install in the same kind of machine or image, into a scratch library, and load it. The output says `installing *binary* package`, or `*source*` if it had to compile. rig sets the repository; with another R on Linux, set `repos` to one with binaries for your system.

``` r
lib <- tempfile()
dir.create(lib)
install.packages("jsonlite", lib = lib)
library("jsonlite", lib.loc = lib)
```

## Traps

- Loading is not working. Call the function that you need.
- A small input can hide a hang: `writeRaster()` returned in webR for a tiny raster and not for a larger one.
- A missing package can be a missing dependency: tmap fails for want of XML.
- Versions change daily in all these repositories. These results have the date above.

[^1]: Source: <https://rpkgs.com/> (retrieved 2026-12-29; Binaries are built for R 4.4, 4.5 and 4.6 where the build succeeds.).

[^2]: Source: <https://cran.rpkgs.com/amd64/alpine324/latest/src/contrib/PACKAGES.gz> (retrieved 2026-12-29; Package: ragg; Built: R 4.5.3; x86_64-pc-linux-musl. Asked with the header User-Agent: R (4.6.2 x86_64-pc-linux-musl x86_64 linux-musl)).

[^3]: Source: <https://rpkgs.com/> (retrieved 2026-12-29; Retired: Alpine 3.22 and Alpine 3.21. Their binaries have been removed.).

[^4]: Source: <https://rpkgs.com/> (retrieved 2026-12-29; The public repository has a download limit of 50 TB a month in total.).
