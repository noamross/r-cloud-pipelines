# Install or prebuild

**Install at the start of each job, with rig.** R and 146 packages took 6.2 s on `ubuntu-latest`. Restoring them from a cache saved a few seconds at most, and pulling the `rocker/tidyverse` image took 24 s. [The step to copy](index.md#copy-this-step) does the installation.

## Which tool

::: {layout-align="left"}

::: {.cell-output-display}

| Tool                                       | R and tool | Packages | Total | Then to disk | Download | Disk   | Runs |
| :----------------------------------------- | ---------: | -------: | ----: | -----------: | -------: | -----: | ---: |
| rig                                        | 3.0 s      | 3.2 s    | 6.2 s | 9.3 s        | 448 MB   | 1.5 GB | 3    |
| pixi, conda-forge                          | 3.4 s      | 7.1 s    | 10 s  | 8.6 s        | 759 MB   | 2.9 GB | 5    |
| rv                                         | 2.6 s      | 12 s     | 14 s  | 8.4 s        | 436 MB   | 1.1 GB | 4    |
| install.packages() in rig's R              | 2.6 s      | 18 s     | 21 s  | 4.3 s        | 419 MB   | 1.1 GB | 5    |
| install.packages() in Posit's standalone R | 1.4 s      | 26 s     | 27 s  | 2.7 s        | 396 MB   | 956 MB | 5    |
| pak                                        | 3.1 s      | 39 s     | 42 s  | 7.0 s        | 438 MB   | 2.0 GB | 5    |
| renv::restore()                            | 3.3 s      | 54 s     | 57 s  | 1.9 s        | 446 MB   | 2.2 GB | 5    |
| r-lib/actions, later runs (cache)          | 28 s       | 74 s     | 102 s |              |          |        | 2    |
| r-lib/actions, first run                   | 23 s       | 3 min    | 3 min |              |          |        | 2    |

: From a bare GitHub runner to R and 146 packages: tidyverse, targets, arrow, duckdb, sf, quarto and what they need. Medians; "Then to disk" is from 2 runs. Source: GitHub Actions runs [51832562882](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51832562882.txt), [51834705024](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51834705024.txt), [51847093221](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51847093221.txt), [51848308306](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51848308306.txt), [51850132988](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51850132988.txt), [51850834860](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51850834860.txt), [51850991847](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51850991847.txt), 2026-12-25; [`installs.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/install/results/installs.csv). {.caption-top .table}

:::

:::

* Each run started on a new machine, and all but those marked "cache" without any cache, so everything was downloaded and unpacked within these times.
* All tools up to `renv::restore()` in the table took the same portable binaries from [Posit Package Manager](https://p3m.dev), except pixi, which uses conda-forge. Among those, the difference is the tool.
* r-lib/actions uses Posit's binaries for the runner's Ubuntu version. Those need system libraries, which each run installs with `apt-get`, with or without the cache.
* rig, rv and pixi unpack each file into their own cache and hard-link it into the library, which saves writing it twice.
* A fast tool finishes while part of the files is still in memory. R can use them at once. "Then to disk" is how long it took to write the rest, which a machine with little memory has to do during the installation. With it, rig took 16 s and `install.packages()` 25 s.
* rig and renv read a lock file. The others also work out the versions in that time.

### What each locks

::: {layout-align="left"}

::: {.cell-output-display}

| Tool                                    | Lock file    | Installs R                   | System programs                                 | Operating systems   | Fixes the date                             |
| --------------------------------------- | ------------ | ---------------------------- | ----------------------------------------------- | ------------------- | ------------------------------------------ |
| [rig](https://rig.r-lib.org/)           | `rproj.lock` | Yes                          | No, but portable binaries bring their libraries | Several in one file | Yes: `exclude-newer`                       |
| [pixi](https://pixi.sh/)                | `pixi.lock`  | Yes                          | Yes, from conda-forge                           | Several in one file | Yes: `exclude-newer`                       |
| [rv](https://a2-ai.github.io/rv-docs/)  | `rv.lock`    | No                           | No, but lists those that Ubuntu packages need   | One file for all    | Through the repository's URL               |
| [renv](https://rstudio.github.io/renv/) | `renv.lock`  | No, only records its version | No                                              | One file for all    | Through the repository's URL               |
| [pak](https://pak.r-lib.org/)           | `pkg.lock`   | No                           | Yes, with apt or dnf                            | One file for each   | No: made for caches in CI, not for keeping |

: What each tool's lock file covers, from the tools\' documentation on 2026-12-25. {.caption-top .table}

:::

:::

Use rig for a new project. If a project already has an `renv.lock`, the [step](index.md) reads it, and `rig proj renv import` makes an `rproj.toml` from it. pixi is the choice when the network of an [agent's machine](../agents/index.md) cannot be changed, or when you need system programs with fixed versions.

### All the ways, for and against

::: {layout-align="left"}

::: {.cell-output-display}

| Option                         | For it                                                                                                   | Against it                                                                                                                                         |
| ------------------------------ | -------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| rig with portable binaries     | Fastest install. No root, no system libraries. One lock file covers R and packages on Linux and macOS    | New: rig projects came in September 2026. Needs glibc 2.28, so not Alpine. A few packages have no portable binary. Agents need extra hosts allowed |
| pixi with conda-forge          | Allowed by the default network of Claude and Copilot. Also locks system programs such as GDAL and Quarto | Fewer packages, some versions older. Twice the disk space                                                                                          |
| rv                             | Fast. One lock file for all systems                                                                      | Does not install R. Few users so far                                                                                                               |
| renv or pak                    | Widely known. Work with the same portable binaries                                                       | Many times slower to install. Neither installs R                                                                                                   |
| r-lib/actions                  | The standard on GitHub, and the simplest way to run R CMD check                                          | Only for GitHub Actions. Slower even with its cache                                                                                                |
| rocker images                  | R, tidyverse, geospatial or Quarto ready to use                                                          | Pulling takes longer than installing. GitHub's smallest runner has no Docker                                                                       |
| r2u images                     | Nearly all of CRAN as Ubuntu packages, system libraries included                                         | Only Ubuntu. No lock file: you get today's versions                                                                                                |
| Posit's standalone R           | A folder to unpack, for any Linux with glibc 2.28                                                        | Installs R only. rig unpacks the same one for you                                                                                                  |
| Alpine and r-minimal           | The smallest image. rpkgs.com has binary packages for it                                                 | More packages fail than on Debian, and R 4.6 needs extra settings. No lock file. Posit's binaries do not load                                      |
| webR                           | Runs where nothing else does: edge workers, browsers, Node. No container to start                        | No processes, ports or threads. A few MB per package to download or bundle. Some packages missing                                                  |
| FreeBSD (NearlyFreeSpeech.NET) | R is there already, and it is cheap                                                                      | Linux binaries do not load. Compile, or unpack FreeBSD's packages by hand. Short CPU limits                                                        |

: What each way of getting R offers and costs, also outside GitHub. For images see [Containers](../containers/index.md), for webR [R in JavaScript runtimes](../wasm/index.md). {.caption-top .table}

:::

:::

## Install or prebuild

::: {layout-align="left"}

::: {.cell-output-display}

| Packages       | Install R and packages | Restore both from a cache | Build an image | Image, compressed | Image, unpacked |
| :------------- | ---------------------: | ------------------------: | -------------: | ----------------: | --------------: |
| 32 (small)     | 3.7 s                  | 1 s                       | 43 s           | 303 MB            | 576 MB          |
| 146 (pipeline) | 5.9 s                  | 3 s                       | 60 s           | 600 MB            | 1.3 GB          |
| 204 (tidy)     | 6.3 s                  | not tested                | 66 s           | 551 MB            | 1.1 GB          |
| 269 (large)    | 7.5 s                  | 8 s                       | 80 s           | 678 MB            | 1.5 GB          |
| 514 (huge)     | 21 s                   | 25 s                      | 3 min          | 1.5 GB            | 3.7 GB          |

: Getting R and packages onto a GitHub runner. One run each. Images: `debian:trixie-slim` with rig, R and the packages. [The sets](index.md#larger-package-sets-take-seconds-too). Source: GitHub Actions runs [51834701954](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51834701954.txt), [51835051471](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51835051471.txt), 2026-12-25; [`prebuilt.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/install/results/prebuilt.csv). {.caption-top .table}

:::

:::

**A cache is not worth a step.** It saved two or three seconds for the small and the pipeline set and nothing for the large ones. Saving it took 3 to 10 s more each time the lock file changed, and it counts toward the repository's [10 GB of caches](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits). Use the cache for [the results of a pipeline](../results/index.md) instead.

**A large image does not start faster**, because the runner has to pull it first. The images in the table were built and not pulled. The public `rocker/tidyverse`, a 1.2 GB download, took 24 s to pull. Source: GitHub Actions run [51834701954](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51834701954.txt), 2026-12-25; [`pulls.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/containers/results/pulls.csv).

Prebuild when something has to compile, or when you need system programs that take long to install, such as TeX or Java. Platforms that run only images need one anyway. [Containers](../containers/index.md) says when to build an image and how.

## Packages without a binary

rig compiles what has no binary, if the machine has a compiler. One such package can take longer than all the others together: rayshader took 5 min. Of the packages that this site tested, gdalraster, geotargets and rayshader have no portable binary, but compiled and worked. rjags and text2vec did not. [Packages](../reference/packages.md#packages-without-a-binary) has the times and the system libraries that they needed.

## Portable binaries need no system libraries

Portable binaries [carry the libraries they need](https://docs.posit.co/rspm/admin/serving-binaries.html) inside each package. That makes them larger, but they work on Linux with glibc 2.28 (2018) or newer, without root and without `apt-get`, so a new Ubuntu release on the runner changes nothing. [Alpine is not supported](https://docs.posit.co/rspm/admin/serving-binaries.html).

Take them unless a package misbehaves. [A few](../reference/packages.md) lack something: magick cannot draw text, for example. Security updates to the libraries inside them [arrive only when the package is installed again from a new build](https://docs.posit.co/rspm/admin/serving-binaries.html), so move `exclude-newer` in `rproj.toml` forward from time to time.
