# R on a GitHub runner in seconds

**Add one step to your job.** On `ubuntu-latest`, the commands that it runs installed R and the 146 packages of a typical targets pipeline in 6.2 s (median of 3 runs), with no cache. With `r-lib/actions`, the usual way, a later run with a full cache took 102 s.

## Copy this step

```{.yaml .code-overflow-wrap}
on: workflow_dispatch
permissions:
  contents: read
jobs:
  run:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v6
      - uses: noamross/r-cloud-pipelines/actions/setup-r@v0
      - run: Rscript -e 'sessionInfo()'
```

The step installs [rig](https://github.com/r-lib/rig), then R and binary packages. It takes the first of these files that it finds:

| In your repository | You get                                                      |
| ------------------ | ------------------------------------------------------------ |
| `rproj.lock`       | the version of R and of the packages in the file             |
| `renv.lock`        | the same                                                     |
| `DESCRIPTION`      | the current R and the packages that it lists, `Suggests` too |
| none of them       | the current R, and what you name in `packages`               |

: What the step installs {.caption-top .table}

| Input               | Meaning                                                                                                                                                             |
| ------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `working-directory` | folder with the lock file or `DESCRIPTION`                                                                                                                          |
| `r-version`         | `release`, `devel`, `oldrel` or a number such as `4.5`. **If it is set, lock files are ignored** and the packages come from `DESCRIPTION`                           |
| `packages`          | more packages, from CRAN, Bioconductor or GitHub (`owner/repository`), not pinned by the lock file                                                                  |
| `cache`             | `auto`: keep packages that had to be compiled for later runs. The default branch saves them, others only read them. `true`: save on every branch. `false`: no cache |

: The inputs of the step {.caption-top .table}

* It works on Linux with glibc, macOS and Windows, and on `ubuntu-slim`. It stops on Alpine. In a job with `container:`, the image needs `bash`, `curl` and `jq`.
* It installs neither Quarto nor Pandoc. For a `.qmd` add `quarto-dev/quarto-actions/setup@v2`, for R Markdown `r-lib/actions/setup-pandoc@v2`.
* It caches only packages that had to be compiled, such as those from GitHub. For the others, [a cache saves a few seconds at most](install.md#install-or-prebuild).
* With `DESCRIPTION` or `packages`, a package whose newest version has no binary yet comes in one of the two versions before it. To test against the newest versions, set `RIG_PREFER_BINARY: 'false'` under `env:` of the job. The reusable workflow for package checks has no such switch.
* It is new and still beta. The tag `v0` moves to newer releases, which may change something. To pin it, put a commit SHA in place of `v0`.

[Set up a repository](../reference/setup.md) shows the lock file and the other files around it. To check a package, use [the workflow for package checks](packages.md).

## rig was the fastest of the install tools tried

::: {#fig-tools}

::: {layout-align="left"}

::: {.cell-output-display}

![](index_files/figure-html/fig-tools-1.svg){fig-alt="Bar chart of the time to install R and the packages, by tool: rig 6 s, pixi, conda-forge 10 s, rv 14 s, install.packages() in rig's R 21 s, install.packages() in Posit's standalone R 27 s, pak 42 s, renv::restore() 57 s, r-lib/actions, later runs (cache) 102 s, r-lib/actions, first run 209 s."}

:::

:::

Figure 1: Seconds from a bare `ubuntu-latest` runner to R and the 146 packages. Bars are medians, dots single runs. Source: GitHub Actions runs [51832562882](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51832562882.txt), [51834705024](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51834705024.txt), [51847093221](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51847093221.txt), [51848308306](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51848308306.txt), [51850132988](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51850132988.txt), [51850834860](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51850834860.txt), [51850991847](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51850991847.txt), 2026-12-25; [`installs.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/install/results/installs.csv).

:::

The step does what "rig" did here. The times are those of the tools\' commands, not of the action as a whole. [Install or prebuild](install.md) has the download and disk sizes, and compares this with caches and images.

## Larger package sets take seconds too

::: {layout-align="left"}

::: {.cell-output-display}

| What is in the set                                                                | Packages | Installed in | Download | Disk   |
| :-------------------------------------------------------------------------------- | -------: | -----------: | -------: | -----: |
| dplyr, readr, httr2, jsonlite                                                     | 32       | 1.3 s        | 23 MB    | 49 MB  |
| tidyverse, targets, tarchetypes, crew, duckdb, arrow, sf, gt, quarto and six more | 146      | 3.0 s        | 319 MB   | 773 MB |
| tidyverse, tidymodels, devtools, usethis, targets, tarchetypes                    | 204      | 3.3 s        | 271 MB   | 573 MB |
| The six of the row above, with what they suggest                                  | 269      | 5.1 s        | 398 MB   | 993 MB |
| The same, with what the parts of tidyverse and tidymodels suggest too             | 514      | 18 s         | 1.2 GB   | 3.1 GB |

: Installing each set of packages with rig on a GitHub runner, without R itself. One run each. Source: GitHub Actions run [51834701954](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51834701954.txt), 2026-12-25; [`prebuilt.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/install/results/prebuilt.csv). {.caption-top .table}

:::

:::

## One script, without a project

A single script can list its packages at its top. `rig run` installs R and the packages the first time and reuses them after that.

::: {layout-align="left"}

::: {.code-with-filename}

```{.r .code-overflow-wrap filename="bench/install/script_example/answer.R"}
# /// script
# [dependencies]
# R = ">= 4.6"
# jsonlite = ">= 2.0"
#
# [tool.rig]
# exclude-newer = "2026-12-24"
# platforms = ["x86_64-unknown-linux-gnu", "aarch64-unknown-linux-gnu", "aarch64-apple-darwin"]
# ///

# A small answer as JSON. Runs with `rig run answer.R`, and in WebAssembly.
source("R/slope.R")
cat(jsonlite::toJSON(lapply(c("Adelie", "Gentoo"), slope), auto_unbox = TRUE), "\n")
```

:::

::: {.code-with-filename}

```{.r .code-overflow-wrap filename="bench/install/script_example/R/slope.R"}
# How fast body mass rises with flipper length in one species of penguin
slope <- function(species) {
  fit <- lm(body_mass ~ flipper_len, datasets::penguins[datasets::penguins$species == species, ])
  list(species = species, n = nobs(fit), grams_per_mm = round(coef(fit)[["flipper_len"]], 1))
}
```

:::

:::

On Linux:

```{.bash .code-overflow-wrap}
curl -fsSL "https://github.com/r-lib/rig/releases/download/v0.12.1/rig-linux-$(uname -m)-0.12.1.tar.gz" | sudo tar xz -C /usr/local bin/rig
rig config set mode=user
rig run answer.R
```

On a bare GitHub runner the first run took 4.9 s, installation of rig, R and the package included, and the second 0.1 s. `rig proj lock --script answer.R` writes a lock file next to the script. Source: GitHub Actions run [51853032752](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51853032752.txt), 2026-12-25; [`environments.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/results/environments.csv).

## If you use r-lib/actions

One step replaces `r-lib/actions/setup-r`, `setup-r-dependencies` and `setup-renv`. Keep them if setup is a small part of your job, if packages have to compile and [need system libraries](https://github.com/r-lib/actions/blob/v2/setup-r-dependencies/README.md), or if you rely on [Config/Needs fields](https://github.com/r-lib/actions/blob/v2/setup-r-dependencies/README.md). For a package check, see [the changes](packages.md#coming-from-r-libactions).
