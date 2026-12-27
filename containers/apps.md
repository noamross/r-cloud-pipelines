# APIs and Shiny apps in containers

**Give an app 1 GiB of memory or more, keep two workers for slow requests, and use plumber unless you need plumber2.** In a container with a quarter of a CPU, plumber answered 6.5 s after the container started, plumber2 after 12 s and Shiny after 7.7 s.

The times come from containers on a GitHub runner with the CPU and memory of Cloudflare's instance sizes. Nothing ran on an account of Cloudflare or Google. Images, jobs and Lambda are on [their own page](index.md).

## Start from the template

[`templates/app/`](https://github.com/noamross/r-cloud-pipelines/tree/main/templates/app) has a plumber API, a Shiny app and one image for both. `SERVE=api` or `SERVE=app` chooses.

```{.bash .code-overflow-wrap}
mkdir -p myapp && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C myapp --strip-components=3 r-cloud-pipelines-main/templates/app
cd myapp
docker build -t myapp .
docker run --rm -p 8080:8080 -e SERVE=api --memory 1g --memory-swap 1g myapp
```

R answers one request at a time, so the template starts [mirai](https://mirai.r-lib.org) workers:

::: {layout-align="left"}

::: {.code-with-filename}

```{.r .code-overflow-wrap filename="templates/app/serve.R"}
# Usage: Rscript serve.R [api|app]
# Without an argument, the environment variable SERVE chooses, then "api".
what <- c(commandArgs(trailingOnly = TRUE), Sys.getenv("SERVE", "api"))[[1]]
stopifnot(what %in% c("api", "app"))
port <- as.integer(Sys.getenv("PORT", "8080"))
# Each worker is one more R process, and runs one slow task at a time.
mirai::daemons(as.integer(Sys.getenv("WORKERS", "2")))

if (what == "api") {
  plumber::pr("api.R") |>
    plumber::pr_run(host = "0.0.0.0", port = port, docs = FALSE)
} else {
  shiny::runApp("app.R", host = "0.0.0.0", port = port, launch.browser = FALSE)
}
```

:::

:::

A slow route hands its work to a worker and returns. A worker knows only what is passed to it:

::: {layout-align="left"}

::: {.code-with-filename}

```{.r .code-overflow-wrap filename="templates/app/api.R"}
# Sys.sleep stands for slow work. A mirai worker does it, so that the server
# answers other requests meanwhile.
#* @get /slow
#* @serializer unboxedJSON
function(res, species = "") {
  if (!isTRUE(species %in% species_names)) {
    return(bad_species(res))
  }
  mirai::mirai(
    {
      Sys.sleep(3)
      flipper_slope(species)
    },
    flipper_slope = flipper_slope,
    species_names = species_names,
    species = species
  )
}
```

:::

:::

In plumber2 the same is `@async`, and in Shiny `ExtendedTask`, as in the template's [`app.R`](https://github.com/noamross/r-cloud-pipelines/blob/main/templates/app/app.R). A request that runs R code in the server process still blocks every other one. For your own function and packages, see the [instructions for agents](https://github.com/noamross/r-cloud-pipelines/blob/main/references/container-web-apps.qmd).

::: {layout-align="left"}

::: {.code-with-filename}

```{.dockerfile .code-overflow-wrap filename="templates/app/Dockerfile"}
# R and the packages are installed in one stage and copied into a clean one.
FROM debian:trixie-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates
ENV HOME=/opt/r
WORKDIR /app
COPY setup.sh rproj.toml rproj.lock ./
RUN bash setup.sh && rm -rf "$HOME/.cache" setup.sh

FROM debian:trixie-slim
# R as the first process of a container ignores SIGTERM, so tini is first.
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates tini \
  && rm -rf /var/lib/apt/lists/*
ENV HOME=/opt/r LANG=C.UTF-8 R_USER_CACHE_DIR=/tmp/r-cache
COPY --from=build /opt/r/.local/share/rig /opt/r/.local/share/rig
COPY --from=build /app /app
WORKDIR /app
COPY .Renviron serve.R api.R app.R ./
COPY .rvenvlib .rvenvlib
COPY R R
USER nobody
EXPOSE 8080
ENTRYPOINT ["tini", "--", ".rvenv/bin/Rscript", "serve.R"]
```

:::

:::

## Too little memory gives no error

In one test of the template on a computer with Docker (arm64), with two workers and four slow requests at once:

* At 220 MiB **no request was answered**, not even the quick ones, and no message was written. The container stayed up and had read 237 GB from disk after about 40 s: the system kept dropping R's files from memory and reading them again.
* At 230 MiB the container was killed, with exit code 137.
* At 256 MiB every request was answered.

That is for a few lines of code and a data set of R. Your data and packages come on top, once in the server and again in each worker. Try your limit with `docker run`, with the same value for `--memory` and `--memory-swap`, before you deploy, and check a server with a request that has a time limit.

## More CPU starts the app sooner

::: {#fig-start}

::: {layout-align="left"}

::: {.cell-output-display}

![](apps_files/figure-html/fig-start-1.svg){fig-alt="Start time by instance size for plumber2, Shiny and plumber, one dot per run. All three fall with every larger size, from 11 to 21 s on lite to 1.1 to 2.2 s on standard-3. plumber is lowest."}

:::

:::

Figure 1: Seconds from starting a container to the first answer of the app, by the Cloudflare size it imitates. Dots are runs, lines join medians. Source: GitHub Actions runs [51832565574](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51832565574.txt), [51839153811](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51839153811.txt), [51845077900](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51845077900.txt), [51846764947](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51846764947.txt), 2026-12-25; [`containers.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/containers/results/containers.csv).

:::

* `basic` (0.25 CPU, 1 GiB) holds an API and four workers: no app used more than 439 MiB. It is the size to start with.
* `lite` was tried with one worker only. The apps used 180 to 212 MiB of its 256 MiB. plumber2 needed 18 to 24 s to start, and Cloudflare waits about 20 s for an answer, so do not put it there.
* Move to `standard-2` (1 CPU) if visitors would notice the start.
* A platform's own time to find a machine and fetch the image comes on top. Cloudflare says [often one to three seconds](https://developers.cloudflare.com/containers/faq/).

## Slow requests leave quick ones alone

Four requests at once that each take one second, handed to workers that had loaded their packages, finished in 1.1 s with plumber2 on `basic`, and a quick request was answered in 3 ms meanwhile. With plumber2, the first four after a start took 13 s, because each worker first had to load its packages. With plumber they took 1.1 s. For Shiny the four tasks came from four sessions.

::: {layout-align="left"}

::: {.cell-output-display}

| App      | Size       | CPUs   | Memory  | Workers | Starts | Four slow requests | Quick request meanwhile | First four after a start | Memory used | Runs |
| :------- | :--------- | -----: | ------: | ------: | -----: | -----------------: | ----------------------: | -----------------------: | ----------: | ---: |
| Shiny    | lite       | 0.0625 | 256 MiB | 1       | 13 s   | 4.4 s              | 50 ms                   | 4.7 s                    | 197 MiB     | 3    |
| Shiny    | basic      | 0.25   | 1 GiB   | 4       | 7.7 s  | 1.2 s              | 5 ms                    | 1.3 s                    | 380 MiB     | 3    |
| Shiny    | standard-1 | 0.5    | 4 GiB   | 4       | 3.7 s  | 1.1 s              | 6 ms                    | 1.1 s                    | 381 MiB     | 3    |
| Shiny    | standard-2 | 1      | 6 GiB   | 4       | 2.1 s  | 1.1 s              | 6 ms                    | 1.1 s                    | 381 MiB     | 3    |
| Shiny    | standard-3 | 2      | 8 GiB   | 4       | 1.4 s  | 1.1 s              | 5 ms                    | 1.1 s                    | 381 MiB     | 3    |
| plumber  | lite       | 0.0625 | 256 MiB | 1       | 11 s   | 4.0 s              | 3 ms                    | 4.0 s                    | 180 MiB     | 4    |
| plumber  | basic      | 0.25   | 1 GiB   | 4       | 6.5 s  | 1.1 s              | 3 ms                    | 1.1 s                    | 367 MiB     | 4    |
| plumber  | standard-1 | 0.5    | 4 GiB   | 4       | 3.2 s  | 1.1 s              | 3 ms                    | 1.1 s                    | 367 MiB     | 4    |
| plumber  | standard-2 | 1      | 6 GiB   | 4       | 1.9 s  | 1.1 s              | 3 ms                    | 1.1 s                    | 367 MiB     | 4    |
| plumber  | standard-3 | 2      | 8 GiB   | 4       | 1.1 s  | 1.1 s              | 3 ms                    | 1.1 s                    | 367 MiB     | 4    |
| plumber2 | lite       | 0.0625 | 256 MiB | 1       | 21 s   | 4.1 s              | 3 ms                    | 15 s                     | 212 MiB     | 4    |
| plumber2 | basic      | 0.25   | 1 GiB   | 4       | 12 s   | 1.1 s              | 3 ms                    | 13 s                     | 438 MiB     | 4    |
| plumber2 | standard-1 | 0.5    | 4 GiB   | 4       | 6.2 s  | 1.1 s              | 3 ms                    | 6.7 s                    | 439 MiB     | 4    |
| plumber2 | standard-2 | 1      | 6 GiB   | 4       | 3.4 s  | 1.1 s              | 3 ms                    | 3.6 s                    | 439 MiB     | 4    |
| plumber2 | standard-3 | 2      | 8 GiB   | 4       | 2.2 s  | 1.1 s              | 3 ms                    | 2.3 s                    | 439 MiB     | 4    |

: Small test apps under load, by imitated instance size. Medians. "First four after a start" is from one run with an earlier version of the test. Source: GitHub Actions runs [51832565574](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51832565574.txt), [51839153811](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51839153811.txt), [51845077900](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51845077900.txt), [51846764947](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51846764947.txt), 2026-12-25; [`containers.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/containers/results/containers.csv). {.caption-top .table}

:::

:::

The [test apps](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/containers/apps) are a few lines each. Their image holds R, both plumber packages, Shiny, targets and mirai: a 281 MB download and 685 MB on disk.

## Deploy

The platform has to route to `0.0.0.0` on the port in `PORT`, which the template reads. A platform that stops idle containers costs only while the app works, and then the first request waits for the whole start.

### Cloud Run

```{.bash .code-overflow-wrap}
gcloud run deploy myapp --source . --region us-central1 --memory 1Gi --max-instances 1 --set-env-vars SERVE=api
# Shiny: --set-env-vars SERVE=app --session-affinity --timeout 3600
# public, for everybody: add --allow-unauthenticated
```

* `--source .` [uploads the folder](https://docs.cloud.google.com/sdk/gcloud/reference/run/deploy): keep secrets and private data out with `.gcloudignore` or `.gitignore`.
* A Shiny session is one long connection, which [ends at the request timeout](https://docs.cloud.google.com/run/docs/triggering/websockets). Session affinity is [best effort](https://docs.cloud.google.com/run/docs/configuring/session-affinity), so one instance is the safe choice. An open page [is billed all the time](https://docs.cloud.google.com/run/docs/triggering/websockets).
* Work that goes on after a response [gets no CPU](https://docs.cloud.google.com/run/docs/configuring/billing-settings) unless you set `--no-cpu-throttling`.

### Cloudflare Containers

```{.bash .code-overflow-wrap}
cd cloudflare && npm ci && npx wrangler deploy   # needs Docker, on x86-64, and a paid Workers plan
```

* **The address is public** [unless you protect it](https://developers.cloudflare.com/workers/configuration/routing/workers-dev/), with Cloudflare Access for example.
* A container [stops when it is idle](https://developers.cloudflare.com/containers/faq/), and its disk is new at each start. An open Shiny page keeps it running.
* It has about [20 seconds](https://github.com/cloudflare/containers/blob/main/src/lib/container.ts) to answer on its port. There is [no swap](https://developers.cloudflare.com/containers/faq/).
* An hour of `basic` with a busy CPU costs about \$0.028 at the [published prices](https://developers.cloudflare.com/containers/platform/pricing/), on top of the plan.

All three test apps also ran in `wrangler dev`, Cloudflare's local platform, Shiny's WebSocket through the Worker included. The first answer through the Worker took 1.3 to 8.4 s in 3 runs. The [example](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/containers/cloudflare) has the Worker.

::: {layout-align="left"}

Source: GitHub Actions runs [51828185056](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51828185056.txt), [51845077900](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51845077900.txt), [51846764947](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51846764947.txt), 2026-12-25; [`container_dev.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/containers/results/container_dev.csv).

:::

## When you need no server

* **One small function:** call R from an [edge worker](../wasm/index.md).
* **A Shiny app without server code or secrets** can run in the visitor's browser with [shinylive](https://posit-dev.github.io/r-shinylive/). This was not tested.
