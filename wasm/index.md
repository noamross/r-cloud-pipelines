# R in JavaScript runtimes

R runs inside Node, Deno, Bun and Cloudflare Workers as [webR](https://docs.r-wasm.org/webr/latest/), R compiled to WebAssembly. There is no container to start and no R to install, and R alone started from a bundle in 0.5 to 0.8 s in Node, Deno and Bun. Use it for one small function that answers a request: a model prediction, a plot, a table from a Parquet file.

R is alone in there. It cannot start other processes, use threads or listen on a port. For `tar_make()` with workers, crew, plumber, Shiny or Quarto, use a [container](../containers/index.md) or a runner.

Nothing here ran on an account of Cloudflare, Supabase or AWS. Cloudflare's Worker ran in `wrangler dev`, its local platform.

## Run a script, or build a function

**The `webr` package from npm** starts R and downloads R packages when the script asks. Use it for a script or to try a package. After `npm install webr`:

```{.javascript .code-overflow-wrap}
// run.mjs
import { WebR } from "webr";

const webR = new WebR({ interactive: false });
await webR.init();
await webR.installPackages(["data.table"], { quiet: true });
console.log(await webR.evalRString(`
  d <- data.table::as.data.table(mtcars)
  paste(d[, round(mean(mpg), 1), by = cyl][order(cyl)]$V1, collapse = " ")
`));
await webR.close();
```

```{.bash .code-overflow-wrap}
node --liftoff-only --no-wasm-tier-up --no-wasm-dynamic-tiering run.mjs
# deno run -A --node-modules-dir=manual --v8-flags=--liftoff-only,--no-wasm-tier-up,--no-wasm-dynamic-tiering run.mjs
# bun run.mjs
```

**A bundle** holds R, the packages and your function, and starts without a network. Cloudflare Workers need one, because they do not let code [download or compile WebAssembly](https://developers.cloudflare.com/workers/runtime-apis/webassembly/). [`templates/webr-function/`](https://github.com/noamross/r-cloud-pipelines/tree/main/templates/webr-function) builds one:

```{.bash .code-overflow-wrap}
mkdir -p webr-function && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C webr-function --strip-components=3 r-cloud-pipelines-main/templates/webr-function
cd webr-function && npm ci && npm test   # builds, then asks Node and wrangler dev for answers
```

Your R function goes into `R/`. It reads the request from a file:

::: {layout-align="left"}

::: {.code-with-filename}

```{.r .code-overflow-wrap filename="templates/webr-function/R/slope.R"}
# Gain in body mass per millimetre of flipper, for one species.
# `file` holds the request as JSON: {"species": "...", "label": "..."}.
answer <- function(file) {
  request <- jsonlite::read_json(file)
  one <- datasets::penguins |> subset(species == request$species)
  fit <- lm(body_mass ~ flipper_len, data = one)
  jsonlite::toJSON(
    list(
      species = request$species,
      n = nobs(fit),
      grams_per_mm = round(unname(coef(fit)[2]), 1),
      label = request$label
    ),
    auto_unbox = TRUE
  )
}
```

:::

:::

**Never put text from a request into R code.** The template's [`handler.mjs`](https://github.com/noamross/r-cloud-pipelines/blob/main/templates/webr-function/handler.mjs) checks each parameter and writes it to the file.

## How fast it is

::: {layout-align="left"}

::: {.cell-output-display}

| Runtime                  | Way    | R starts | dplyr, first call | Later calls | Memory |
| :----------------------- | :----- | -------: | ----------------: | ----------: | -----: |
| Node 24                  | npm    | 0.7 s    | 7.5 s             | 15 ms       | 357 MB |
| Node 24                  | bundle | 0.6 s    | 2.5 s             | 13 ms       | 230 MB |
| Deno 2                   | npm    | 1.0 s    | 11 s              | 21 ms       | 391 MB |
| Deno 2                   | bundle | 0.8 s    | 4.0 s             | 22 ms       | 234 MB |
| Bun 1                    | npm    | 0.6 s    | 4.6 s             | 15 ms       | 478 MB |
| Bun 1                    | bundle | 0.5 s    | 1.7 s             | 11 ms       | 242 MB |
| AWS Lambda, 1 CPU        | bundle | 1.2 s    | 2.2 s             | 14 ms       | 236 MB |
| Cloudflare Worker, local | bundle | 0.9 s    | 2.4 s             | 18 ms       | 120 MB |

: Starting R and calling dplyr. For npm, the first call includes downloading the packages. Node, Deno and Bun in containers with 2 CPUs and 1 GB, Node and Deno with the flags above. Lambda in AWS's image for Node, not on AWS. Source: GitHub Actions runs [51846764947](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51846764947.txt), [51857555528](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51857555528.txt), 2026-12-25; [`js_runtimes.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/wasm/results/js_runtimes.csv). {.caption-top .table}

:::

:::

Keep R running between requests, as the template does. Requests to one R run one after another.

* **Memory.** With 256 MB the bundle called dplyr in all three runtimes, and the npm package ran out of memory.
* **Lambda** gives CPU in proportion to memory. With 512 MB instead of 1769 MB, R took 4.3 s to start and the first call 7.8 s.

## The flags of Node and Deno save memory, not time

Without the flags, V8 compiles R a second time in the background. With them, the process needed 49% to 62% less memory with the bundle and 28% to 36% less with npm, and R with dplyr was there in about the same time. The first dplyr call took 1.5 to 1.6 times as long with npm and 1.0 to 1.2 times with the bundle. A long-running server that computes much may do better without them. Bun needs none.

::: {layout-align="left"}

::: {.cell-output-display}

| Runtime | Way    | Flags | Memory | R and dplyr there | First dplyr call |
| :------ | :----- | :---- | -----: | ----------------: | ---------------: |
| Node 24 | bundle | yes   | 230 MB | 0.8 s             | 2.2 s            |
| Node 24 | bundle | no    | 447 MB | 1.0 s             | 2.1 s            |
| Node 24 | npm    | yes   | 357 MB | 6.0 s             | 2.2 s            |
| Node 24 | npm    | no    | 562 MB | 6.0 s             | 1.4 s            |
| Deno 2  | bundle | yes   | 234 MB | 1.1 s             | 3.7 s            |
| Deno 2  | bundle | no    | 612 MB | 1.3 s             | 3.1 s            |
| Deno 2  | npm    | yes   | 391 MB | 8.4 s             | 3.6 s            |
| Deno 2  | npm    | no    | 542 MB | 7.5 s             | 2.3 s            |

: With and without the flags. "R and dplyr there" includes the download of the packages for npm, which the first table counts with the first call. Memory is that of the whole process. Source: GitHub Actions run [51857555528](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51857555528.txt), 2026-12-25; [`js_runtimes.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/wasm/results/js_runtimes.csv). {.caption-top .table}

:::

:::

## A Cloudflare Worker holds a few packages

A Worker has [128 MB](https://developers.cloudflare.com/workers/platform/limits/#memory) of memory for R and JavaScript together, and its files may have [64 MiB](https://developers.cloudflare.com/workers/platform/limits/#worker-size). R alone takes 102 MB of that. R's memory grows in large steps, so small differences between sets say little about the packages. The free plan's CPU time, [10 ms](https://developers.cloudflare.com/workers/platform/limits/#cpu-time), is too short to start R: a Worker with R needs the paid plan.

::: {#fig-worker}

::: {layout-align="left"}

::: {.cell-output-display}

![](index_files/figure-html/fig-worker-1.svg){fig-alt="Stacked bars of memory by package set, split into R and JavaScript. Under the 128 MB line: jsonlite, mirai (only loaded), R alone, data.table, nanoparquet, s2, dplyr. Over it: shiny (only loaded), targets, leaflet, sf, readr, tidyr, ggplot2, duckdb, terra, plumber, stars."}

:::

:::

Figure 1: Memory of R and JavaScript after one small task with each set of packages in a Worker, on Cloudflare's local platform. The line is the limit of 128 MB. Source: GitHub Actions run [51846764947](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51846764947.txt), 2026-12-25; [`workers.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/wasm/results/workers.csv).

:::

::: {layout-align="left"}

::: {.cell-output-display}

| Packages            | Fits                       | Bundle  | R starts | First call | Later calls |
| :------------------ | :------------------------- | ------: | -------: | ---------: | ----------: |
| jsonlite            | yes                        | 24 MiB  | 0.9 s    | 0.1 s      | 19 ms       |
| mirai (only loaded) | yes                        | 24 MiB  | 1.2 s    | 0.3 s      | 17 ms       |
| R alone             | yes                        | 23 MiB  | 0.7 s    | 43 ms      | 14 ms       |
| data.table          | yes                        | 24 MiB  | 0.7 s    | 0.6 s      | 22 ms       |
| nanoparquet         | yes                        | 26 MiB  | 0.7 s    | 0.1 s      | 39 ms       |
| s2                  | yes, close to the limit    | 32 MiB  | 0.8 s    | 1.0 s      | 16 ms       |
| dplyr               | yes, close to the limit    | 27 MiB  | 0.9 s    | 2.4 s      | 18 ms       |
| shiny (only loaded) | [no]{.no}: memory          | 50 MiB  | 0.8 s    | 2.0 s      | 8 ms        |
| targets             | [no]{.no}: memory          | 37 MiB  | 0.7 s    | 3.2 s      | 0.1 s       |
| leaflet             | [no]{.no}: memory and size | 132 MiB | 0.8 s    | 1.2 s      | 11 ms       |
| sf                  | [no]{.no}: memory and size | 68 MiB  | 0.7 s    | 2.1 s      | 10 ms       |
| readr, tidyr        | [no]{.no}: memory and size | 65 MiB  | 0.8 s    | 3.4 s      | 23 ms       |
| ggplot2             | [no]{.no}: memory          | 29 MiB  | 1.0 s    | 3.2 s      | 0.4 s       |
| duckdb              | [no]{.no}: memory          | 61 MiB  | 0.7 s    | 2.2 s      | 64 ms       |
| terra               | [no]{.no}: memory          | 62 MiB  | 0.7 s    | 20 s       | 87 ms       |
| plumber             | [no]{.no}: memory and size | 71 MiB  | 0.8 s    | 2.0 s      | 25 ms       |
| stars               | [no]{.no}: memory and size | 72 MiB  | 0.9 s    | 3.2 s      | 0.3 s       |

: The same sets: size, and time on Cloudflare's local platform. Source: GitHub Actions run [51846764947](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51846764947.txt), 2026-12-25; [`workers.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/wasm/results/workers.csv). {.caption-top .table}

:::

:::

The local platform does not enforce the memory limit, so a set that comes close needs a test on a real account. When many functions with different packages share one Worker, it can also [load packages at run time](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/wasm/worker_loader) into a new isolate. The first call then took 1.1 to 3.6 s (jsonlite, dplyr, nanoparquet).

## Which packages run where

::: {layout-align="left"}

::: {.cell-output-display}

| Packages            | Node, Deno, Bun                   | Cloudflare Worker     | Supabase                   |
| ------------------- | --------------------------------- | --------------------- | -------------------------- |
| R alone             | yes                               | yes                   | yes                        |
| data.table          | yes                               | yes                   | yes                        |
| dplyr               | yes                               | yes                   | [no]{.no}: over its limits |
| duckdb              | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |
| ggplot2             | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |
| httr2               | npm package in Node and Deno only | [no]{.no}: no network | [no]{.no}: over its limits |
| jsonlite            | yes                               | yes                   | yes                        |
| leaflet             | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |
| mirai (only loaded) | yes                               | yes                   | yes                        |
| nanoparquet         | yes                               | yes                   | yes                        |
| plumber             | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |
| readr, tidyr        | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |
| s2                  | yes                               | yes                   | [no]{.no}: over its limits |
| sf                  | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |
| shiny (only loaded) | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |
| stars               | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |
| targets             | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |
| terra               | yes                               | [no]{.no}: too large  | [no]{.no}: over its limits |

: One small task with each set of packages. "Node, Deno, Bun": npm package and bundle. Source: GitHub Actions runs [51846764947](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51846764947.txt), [51857555528](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51857555528.txt), 2026-12-25; [`js_runtimes.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/wasm/results/js_runtimes.csv). {.caption-top .table}

:::

:::

On Supabase, s2 ran in an earlier test and not in the newest, so it is at the limit. [Each task](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/wasm/edge/sets.json) is one line of R. Which of many more packages run their examples in webR: [Packages](../reference/packages.md#webr).

## Which edge platforms

::: {layout-align="left"}

::: {.cell-output-display}

| Platform                | Verdict                     | Memory                                                                                                             | CPU or run time                                                                                                                                                 | Size of the code                                                                                                    | Why                                                                                                                                                                                               |
| ----------------------- | --------------------------- | ------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Cloudflare Workers      | Works for small sets        | [128 MB](https://developers.cloudflare.com/workers/platform/limits/#memory)                                        | [30 s](https://developers.cloudflare.com/workers/platform/limits/#cpu-time), up to [5 min](https://developers.cloudflare.com/workers/platform/limits/#cpu-time) | [64 MiB](https://developers.cloudflare.com/workers/platform/limits/#worker-size)                                    | Tested on its local platform. Needs the paid plan: the free one allows 10 ms of CPU time                                                                                                          |
| Supabase Edge Functions | Works for the smallest sets | [256 MB](https://supabase.com/docs/guides/functions/limits)                                                        | [2 s](https://supabase.com/docs/guides/functions/limits)                                                                                                        | [20 MB](https://supabase.com/docs/guides/functions/limits)                                                          | Tested with its open-source runtime. R before compression is larger than the size limit, and Supabase does not say which size counts. If it does not fit, the function has to load R from storage |
| AWS Lambda, Node        | Works                       | [10 GB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html)                                   | [30 min](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html)                                                                               | [250 MB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html)                                   | Tested with AWS's image for Node                                                                                                                                                                  |
| Vercel Functions, Node  | Should work                 | [4 GB](https://vercel.com/docs/functions/limitations#memory-size-limits)                                           | [5 min](https://vercel.com/docs/functions/limitations#max-duration)                                                                                             | [250 MB](https://vercel.com/docs/functions/limitations#bundle-size-limits)                                          | Not tested. The same Node as elsewhere                                                                                                                                                            |
| Netlify Functions       | Should work                 | [4 GB](https://docs.netlify.com/build/functions/configuration/)                                                    | [60 s](https://docs.netlify.com/build/functions/configuration/)                                                                                                 | [250 MB](https://docs.netlify.com/build/frameworks/framework-setup-guides/nextjs/legacy-runtime/troubleshooting.md) | Not tested. The same Node as elsewhere                                                                                                                                                            |
| Deno Deploy             | Do not start there          | [768 MB](https://deno.com/deploy/pricing)                                                                          |                                                                                                                                                                 | [1 GB](https://docs.deno.com/deploy/pricing_and_limits/)                                                            | [Deno is joining Cloudflare](https://deno.com/blog/cloudflare), and Deploy shuts down in April 2027                                                                                               |
| Bunny Edge Scripting    | [No]{.no}                   | [128 MB](https://bunny.net/docs/scripting/limits)                                                                  | [30 s](https://bunny.net/docs/scripting/limits)                                                                                                                 | [10 MB](https://bunny.net/docs/scripting/limits)                                                                    | R alone is larger than the size limit                                                                                                                                                             |
| Netlify Edge Functions  | [No]{.no}                   | [512 MB](https://docs.netlify.com/build/edge-functions/limits/)                                                    | [50 ms](https://docs.netlify.com/build/edge-functions/limits/)                                                                                                  | [20 MB](https://docs.netlify.com/build/edge-functions/limits/)                                                      | R needs more CPU time than that to start                                                                                                                                                          |
| Fastly Compute          | [No]{.no}                   | [128 MB](https://docs.fastly.com/products/compute-resource-limits)                                                 | [50 ms](https://docs.fastly.com/products/compute-resource-limits)                                                                                               | [100 MB](https://docs.fastly.com/products/compute-resource-limits)                                                  | R needs more CPU time than that to start                                                                                                                                                          |
| Vercel Edge Functions   | [No]{.no}                   |                                                                                                                    |                                                                                                                                                                 | [2 MB](https://vercel.com/docs/functions/runtimes/edge#code-size-limit)                                             | R alone is larger than the size limit                                                                                                                                                             |
| Akamai EdgeWorkers      | [No]{.no}                   | [4 MB](https://techdocs.akamai.com/edgeworkers/docs/resource-tier-limitations)                                     | [70 ms](https://techdocs.akamai.com/edgeworkers/docs/resource-tier-limitations)                                                                                 | [1 MB](https://techdocs.akamai.com/edgeworkers/docs/limitations)                                                    | R alone is larger than the size limit                                                                                                                                                             |
| CloudFront Functions    | [No]{.no}                   | [2 MB](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cloudfront-limits.html#limits-functions) |                                                                                                                                                                 | [10 KB](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cloudfront-limits.html#limits-functions) | R alone is larger than the size limit                                                                                                                                                             |

: Limits of the largest or usual paid plan, as published on 2026-12-25. R alone is a bundle of 23 MiB. {.caption-top .table}

:::

:::

Deno itself has an end date: its makers [stop its development after another year](https://deno.com/blog/cloudflare). Take Node or Bun for something new.

## What to do differently

* **Files:** write Parquet with nanoparquet. arrow and qs2 have no WebAssembly build.
* **targets:** run `tar_make(callr_function = NULL)`. There is no second R process.
* **Network:** let JavaScript download the data and give R a file. In the bundle, R has no network.
* **terra:** write GeoTIFF files with `gdal = "NUM_THREADS=1"`. Otherwise `writeRaster()` may never return.
* **Documents:** knitr and litedown work. Quarto, pandoc and TeX are separate programs, and there are none.
