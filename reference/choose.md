# Choose where to run

Start from the job. A pipeline or a script belongs on GitHub Actions; an API or an app needs a container platform; a Claude or Copilot session is a place to work on code, not to run a service or keep results. The columns for Claude, Copilot and container platforms rest on [imitations](../methods.md#real-and-imitated) of their machines.

## By job

::: {layout-align="left"}

::: {.cell-output-display}

| Job                                                              | GitHub Actions                                          | Claude or Copilot (imitated)           | Container platforms (imitated)                                    | JavaScript runtimes (webR)                                                     |
| ---------------------------------------------------------------- | ------------------------------------------------------- | -------------------------------------- | ----------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| [One script](../github/index.md)                                 | **Yes**. The cheapest runner, `ubuntu-slim`, is enough  | **Yes**, once the R hosts are allowed  | **Yes**, with R and the packages in the image                     | **Yes**, if its packages have WebAssembly builds and R itself needs no network |
| [A targets pipeline with a Quarto report](../pipelines/index.md) | **Yes**. Keep `_targets/` in a cache                    | **Yes**                                | **Yes**, with 1 GiB of memory or more                             | **Only** targets, in the same process. No Quarto                               |
| [An API: plumber or plumber2](../containers/apps.md)             | **Only** to test it: nothing outside can reach a runner | **Only** to test it                    | **Yes**                                                           | **No** server. The runtime can call an R function for each request             |
| [A Shiny app](../containers/apps.md)                             | **Only** to test it                                     | **Only** to test it                    | **Yes**                                                           | **No**                                                                         |
| [200 packages or more](../github/install.md)                     | **Yes**                                                 | **Not tried**                          | **Not tried**. Images above 2 GB need more than the smallest size | **No**                                                                         |
| [Geospatial work](choose.md#geospatial-work)                     | **Yes**. The sf and terra binaries include GDAL         | **Yes**                                | **Yes**                                                           | sf, terra, stars and s2 run in Node, Deno and Bun. Only s2 fits into a Worker  |
| [Developing a package](../github/packages.md)                    | **Yes**                                                 | **Yes**. `setup.sh dev` adds the tools | **No**: small images have no compiler                             | **No**                                                                         |

: Recommendations. Container platforms: Cloudflare Containers, AWS Lambda, Google Cloud Run. Each job links to the page with its numbers. {.caption-top .table}

:::

:::

* **A script on a schedule** fits the smallest runner, `ubuntu-slim`: the example took 6.2 s, installing R included. A minute costs [\$0.002](https://docs.github.com/en/billing/reference/actions-runner-pricing) against [\$0.006](https://docs.github.com/en/billing/reference/actions-runner-pricing) for the usual runner, and [public repositories pay nothing](https://docs.github.com/en/billing/concepts/product-billing/github-actions). Jobs end after [15 minutes](https://docs.github.com/en/actions/reference/runners/github-hosted-runners).
* **A function on a web request** can run as WebAssembly in an edge worker. In Cloudflare's local test platform, calls after the first took 14 to 39 ms, with the sets of packages that fit.
* **A pipeline with a report:** the Actions cache keeps `_targets/`, but [entries expire after days without use](../pipelines/index.md#the-store-can-expire). Quarto 2, a preview, ran [the same pipeline](capabilities.md#whole-pipelines) in 41% to 54% of the time of Quarto 1.
* **Many slow targets** can use [several runners](../pipelines/several.md).

## Geospatial work

The portable binaries of sf and terra contain GDAL, PROJ and GEOS, so they need no system libraries. The spatial tests with rig passed on GitHub's runners, in the imitated agent machines and in containers; DuckDB's extension is the exception.

* **Remote rasters:** GDAL reads them over the network. Allow their host.
* **PROJ grids:** PROJ can fetch precise transformation grids from `cdn.proj.org`, which agents block by default.
* **conda-forge:** turn PROJ's downloads off unless `cdn.proj.org` is allowed. Otherwise transformations [can return empty shapes without an error](failures.md).
* **DuckDB's spatial extension** comes from `extensions.duckdb.org`. Agents need that host allowed.
* **WebAssembly:** [which spatial packages run where](../wasm/index.md).
