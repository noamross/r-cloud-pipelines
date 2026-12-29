# Images and jobs in containers

Build an image when the platform runs images, as Cloud Run, Cloudflare and Lambda do. Start it from `debian:trixie-slim`, let [rig](https://github.com/r-lib/rig) install R and your packages, and **give the job 1 GiB of memory or more**. Do not start from a large R image to save time: pulling `rocker/r-ver`, which has R and no packages, took 8.3 s on a GitHub runner, and installing R with 146 packages took 6.2 s.

Nothing here ran on an account of Cloudflare, Google or AWS. Platform limits come from their documentation, and "imitated" means a container on a GitHub runner with those limits. APIs and Shiny apps have [their own page](apps.md).

## A job in an image

[`templates/pipeline/`](https://github.com/noamross/r-cloud-pipelines/tree/main/templates/pipeline) is a small [\{targets\}](https://books.ropensci.org/targets/) pipeline that ends in a Quarto report. [`setup.sh`](../reference/setup.md) installs R, the packages of the lock file and Quarto. [Get a copy](../reference/setup.md#get-the-template) and build it:

::: {layout-align="left"}

::: {.code-with-filename}

```{.dockerfile .code-overflow-wrap filename="templates/pipeline/Dockerfile"}
FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates tini && rm -rf /var/lib/apt/lists/*
ENV LANG=C.UTF-8
WORKDIR /app
COPY setup.sh rproj.toml rproj.lock ./
RUN bash setup.sh && chmod 755 /root
COPY . .
ENTRYPOINT ["tini", "--"]
CMD ["rig", "run", "make"]
```

:::

:::

```{.bash .code-overflow-wrap}
docker build -t myjob .
docker run --rm --memory 1g --memory-swap 1g myjob                  # the whole pipeline
docker run --rm --memory 1g --memory-swap 1g myjob rig run script.R # or one script of the project
docker run --rm --memory 2g --memory-swap 2g --cpus 2 -e NPROC=2 myjob  # with two workers
```

`--memory-swap` keeps Docker from giving the container [as much swap again](https://docs.docker.com/engine/containers/resource_constraints/), which would hide that the memory is too small.

The lock file is copied and installed before the code, so a change of code does not install the packages again. R does not see a container's processor limit by itself, so `NPROC` says how many workers to start.

The container is gone when the job ends, and so are its files. [Keep the results elsewhere](../results/index.md).

## Give a job 1 GiB or more

Cloud Run's default is 512 MiB. In its imitation the template's pipeline passed 2 of 7 runs and ran out of memory in the others. With 1 GiB it passed all 7. `{targets}` runs the pipeline in a second R process, Quarto starts more, and each worker is one more. The message then says `callr subprocess failed: could not start R`, or there is only exit code 137 or 255 with no text.

::: {layout-align="left"}

::: {.cell-output-display}

| Job                           | Imitated platform                  | Passed | Peak memory, median | Highest  |
| :---------------------------- | :--------------------------------- | -----: | ------------------: | -------: |
| Pipeline with a Quarto report | Cloud Run, 512 MiB                 | 2 of 7 | 512 MiB             | 512 MiB  |
| Pipeline with a Quarto report | Cloudflare `basic`, 1 GiB          | 7 of 7 | 507 MiB             | 518 MiB  |
| Pipeline with a Quarto report | Lambda, 2 GB, only `/tmp` writable | 7 of 7 | 731 MiB             | 1161 MiB |
| One script                    | Cloud Run, 512 MiB                 | 3 of 3 | 71 MiB              | 71 MiB   |
| One script                    | Cloudflare `basic`, 1 GiB          | 3 of 3 | 71 MiB              | 71 MiB   |
| One script                    | Lambda, 2 GB, only `/tmp` writable | 0 of 3 |                     |          |

: The template in containers with the limits of three platforms, over all runs, with the template as it was then. A process can use more memory where there is more. On Lambda the script fails because `rig run script.R` has to write outside `/tmp`. Source: GitHub Actions runs [51832560560](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51832560560.txt), [51834478676](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51834478676.txt), [51845083124](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51845083124.txt), [51846871070](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51846871070.txt), [51847408886](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51847408886.txt), [51848541337](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51848541337.txt), [51853032752](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51853032752.txt), 2026-12-25; [`environments.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/environments/results/environments.csv). {.caption-top .table}

:::

:::

**Add the size of the files.** In the imitation of Cloud Run they went to a disk. On the real one they [use the job's memory](https://docs.cloud.google.com/run/docs/container-contract), so add the size of `_targets/`.

## What the platforms allow

| Platform              | Longest run                                                                                                                         | Largest machine                                                                                        | Image size                                                                       | Good to know                                                                                 |
| --------------------- | ----------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| AWS Lambda            | [30 min](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html)                                                   | [10 GB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html)                       | [10 GB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) | Only `/tmp` is writable                                                                      |
| Google Cloud Run      | [168 hours](https://docs.cloud.google.com/run/quotas) for jobs, [60 minutes](https://docs.cloud.google.com/run/quotas) for requests | [8 vCPU](https://docs.cloud.google.com/run/quotas), [32 GiB](https://docs.cloud.google.com/run/quotas) | no limit                                                                         | A size does not [change the start time](https://docs.cloud.google.com/run/docs/tips/general) |
| Cloudflare Containers | [none fixed](https://developers.cloudflare.com/containers/faq/)                                                                     | [8 vCPU / 24 GiB / 40 GB](https://developers.cloudflare.com/containers/platform/limits/)               | the instance's disk                                                              | A new disk after each pause                                                                  |
| Fly Machines          | not collected                                                                                                                       | not collected                                                                                          | [8 GB](https://fly.io/docs/getting-started/troubleshooting/#image-size-limit)    | Starts in [\<1 second](https://fly.io/docs/machines/overview/) once the image is there       |
| Modal                 | [24 hours](https://modal.com/docs/guide/sandbox-lifecycle) for sandboxes                                                            | not collected                                                                                          | not collected                                                                    | Can start from a memory snapshot                                                             |
| Vercel Sandbox        | [45 min Hobby; 24 h Pro/Ent](https://vercel.com/docs/sandbox/pricing)                                                               | [32 CPUs, 64 GB](https://vercel.com/docs/sandbox/pricing)                                              | not collected                                                                    | Takes your own image                                                                         |

: Container platforms, as published on 2026-12-25. Fly, Modal and Vercel were not tried at all. {.caption-top .table}

### Cloud Run jobs

```{.bash .code-overflow-wrap}
gcloud run jobs deploy myjob --source . --region us-central1 --memory 1Gi --task-timeout 30m --max-retries 0
gcloud run jobs execute myjob --region us-central1 --wait
```

A task may run for [10 minutes unless you raise the timeout](https://docs.cloud.google.com/run/docs/create-jobs), and a failed task is tried again, with [3 retries](https://docs.cloud.google.com/run/docs/configuring/max-retries) by default, each at a cost. `--source .` [uploads the folder](https://docs.cloud.google.com/sdk/gcloud/reference/run/deploy): keep secrets and private data out with `.gcloudignore` or `.gitignore`.

### AWS Lambda

Lambda does not run a script. It sends events to a program in the image, which for R is the package [lambdr](https://github.com/mdneuzerling/lambdr). With the function of [`templates/app/`](https://github.com/noamross/r-cloud-pipelines/tree/main/templates/app), after `rig proj add lambdr`:

```{.r .code-overflow-wrap}
# lambda.R: the fields of an event become the arguments of handler()
source("R/functions.R")
handler <- function(species) flipper_slope(species)
lambdr::start_lambda(lambdr::lambda_config(handler = handler))
```

* The image runs [read-only, with only /tmp writable](https://docs.aws.amazon.com/lambda/latest/dg/images-create.html), and [as another user](https://docs.aws.amazon.com/lambda/latest/dg/images-create.html#images-reqs), who must be able to read R's folder. A pipeline has to copy the project to `/tmp` and run it there with `HOME=/tmp`.
* Set memory and time: the defaults, [128 MB](https://docs.aws.amazon.com/lambda/latest/dg/configuration-memory.html) and [3 seconds](https://docs.aws.amazon.com/lambda/latest/dg/configuration-timeout.html), are too little for R.
* Build with `--provenance=false`, which [Lambda needs](https://docs.aws.amazon.com/lambda/latest/dg/nodejs-image.html), for one processor type.

The [instructions for agents](https://github.com/noamross/r-cloud-pipelines/blob/main/references/container-jobs.qmd) have the whole `Dockerfile`, a test with a stand-in for Lambda and the commands to deploy.

### Cloudflare Containers

A job saved its `_targets/` store to R2 object storage in `wrangler dev`, Cloudflare's local platform, which imitates R2. The first request took 3.4 to 3.5 s, and 2.1 to 2.2 s when nothing had changed (3 runs). The [example](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/containers/cloudflare) has the Worker and the `Dockerfile`.

::: {layout-align="left"}

Source: GitHub Actions runs [51828185056](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51828185056.txt), [51845077900](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51845077900.txt), [51846764947](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51846764947.txt), 2026-12-25; [`container_dev.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/containers/results/container_dev.csv).

:::

## When to build an image

On a GitHub runner you rarely need one: [installing at the start of each job](../github/install.md) took less time than pulling `rocker/r-ver` without packages. Build one when

* **the platform runs images.** Cloud Run and Cloudflare do, and Lambda for anything larger than [250 MB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) unpacked.
* **something has to compile.** One package without a binary can take longer than all the others together.
* **you need system programs** that take long to install, such as TeX or Java.
* **the network allows image registries but not R's hosts**, as the default rules of Claude and Copilot do for Docker Hub and GitHub's registry. This route was not tried.

Build it on GitHub Actions when the lock file changes, not in every run, and store it in GitHub's registry. How long building takes and how large the images are: [Install or prebuild](../github/install.md).

### Pulling a large image takes longer than installing

::: {layout-align="left"}

::: {.cell-output-display}

| Image                     | Contains                               | Download | Pulled in |
| :------------------------ | :------------------------------------- | -------: | --------: |
| `rhub/r-minimal:4.6`      | R on Alpine, no compiler               | 26 MB    | 1.6 s     |
| `debian:trixie-slim`      | No R                                   | 29 MB    | 1.9 s     |
| `rocker/r2u:24.04`        | R, and apt set up for all of CRAN      | 333 MB   | 6.6 s     |
| `rocker/r-ver:4.6.2`      | R and a compiler                       | 435 MB   | 8.3 s     |
| `rocker/tidyverse:4.6.2`  | R, tidyverse, devtools, RStudio Server | 1.2 GB   | 24 s      |
| `rocker/geospatial:4.6.2` | The same with GDAL, sf and terra       | 1.7 GB   | 32 s      |
| `rocker/verse:4.6.2`      | The same with TeX and Quarto           | 1.8 GB   | 32 s      |

: Public images pulled from Docker Hub on a GitHub runner, one pull each. Source: GitHub Actions run [51834701954](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51834701954.txt), 2026-12-25; [`pulls.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/containers/results/pulls.csv). {.caption-top .table}

:::

:::

As a job's `container:`, `rocker/r-ver` took 18 s to start and `ghcr.io/rocker-org/tidyverse` 37 s. Installing the 146 packages inside a public image took 16 s with r2u and 80 s with pak in `rocker/r-ver`, on two CPUs. Source: GitHub Actions run [51823803208](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/51823803208.txt), 2026-12-25; [`installs.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/install/results/installs.csv).

A `rocker` or `r2u` image is right when a package has no portable binary and compiling it needs much of a system.

## What makes an image large

* **Packages.** With R, the 269 packages of a large set (tidyverse, tidymodels, devtools, targets and what they suggest) take 1.5 GB unpacked, and 514 packages 3.7 GB.
* **Quarto** adds 420 MB. Leave it out of `setup.sh` where no report is rendered.
* **Build tools.** A second stage, as in the [app's Dockerfile](apps.md), leaves `curl`, caches and `setup.sh` behind.

On Cloudflare the image has to fit the instance's disk. `basic` has [4.0 GB](https://developers.cloudflare.com/containers/platform/limits/), too little for the 514 packages with Quarto: take `standard-1` or larger.

Build for [x86-64](https://docs.cloud.google.com/run/docs/container-contract) for Cloud Run and Cloudflare. **An Apple computer cannot build that image**: rig's R crashes under Rosetta with `exited with code <signal 11>`. Build on a GitHub runner or with the platform's own build service. A Lambda image can be [arm64 or x86-64](https://docs.aws.amazon.com/lambda/latest/dg/images-create.html).

## Use Alpine only for small images with few packages {#alpine}

Alpine uses another C library, musl. Posit's portable binaries do not load there. [rpkgs.com](https://rpkgs.com) [builds others](https://rpkgs.com/), of which [more fail](../reference/packages.md#alpine) than on Debian. With R 4.5 most of them work, except geospatial ones:

```{.dockerfile .code-overflow-wrap}
FROM rhub/r-minimal:4.5
RUN apk add --no-cache libstdc++ icu-libs libcurl libsodium libuv \
  && R -s -e 'install.packages("plumber", repos = "https://cran.rpkgs.com/amd64/alpine323/latest"); library(plumber); loadNamespace("httpuv")'
```

* If a library of the system is missing, `library()` names it, and `apk add so:libuv.so.1` finds its package.
* R 4.6 has to send its version: `agent <- c("User-Agent" = sprintf("R (%s %s)", getRversion(), R.version$platform))`, then `install.packages("plumber", available = available.packages(headers = agent), headers = agent)`. Otherwise it gets binaries that do not load.
* sf and terra work on `alpine:3.24` with `apk add R libintl` and `ENV LD_PRELOAD=/usr/lib/libintl.so.8`, not in `r-minimal`. R is 4.6 there, so it has to send its version too.
* There is no lock file, and all users of rpkgs.com [share a monthly download limit](https://rpkgs.com/). Keep the finished image.

Without these binaries everything compiles. The 32 packages of a small set took 3 min to install in `rhub/r-minimal` on two CPUs, against 1.3 s as binaries on a GitHub runner. The 146 packages had not finished when the job was stopped after 100 min.

The result is small: a 26 MB download, plus packages that take 87 MB on disk. That is worth it for one image with few packages that many machines pull often. `debian:trixie-slim` is a 29 MB download too, and runs all portable binaries.

Other base images, by the download size that their registry states:

::: {layout-align="left"}

::: {.cell-output-display}

| Image                                           | Download |
| :---------------------------------------------- | -------: |
| `busybox:glibc`                                 | 2 MB     |
| `alpine:3.22`                                   | 4 MB     |
| `cgr.dev/chainguard/wolfi-base:latest`          | 8 MB     |
| `gcr.io/distroless/cc-debian13:latest`          | 11 MB    |
| `ubuntu:24.04`                                  | 30 MB    |
| `node:22-alpine`                                | 62 MB    |
| `ghcr.io/prefix-dev/pixi:latest`                | 66 MB    |
| `node:22-slim`                                  | 80 MB    |
| `nixos/nix:latest`                              | 171 MB   |
| `rocker/r2u:26.04`                              | 362 MB   |
| `posit/r-base:4.6-noble`                        | 402 MB   |
| `r-base:4.6.2`                                  | 405 MB   |
| `ghcr.io/r-lib/rig/ubuntu-24.04-release:latest` | 421 MB   |
| `ghcr.io/r-wasm/webr:v0.6.1`                    | 2.0 GB   |

: Compressed size of x86-64 images, not pulled. Read from the registries on 2026-12-25; [`image_sizes.csv`](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/containers/results/image_sizes.csv). {.caption-top .table}

:::

:::
