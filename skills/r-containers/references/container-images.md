# Images for R

**When this matters.** A platform runs your image, or you want a job or an app to start with R and packages already there.

## Base image

Start from `debian:trixie-slim` and let [rig](https://github.com/r-lib/rig) install R and the packages of `rproj.lock` as portable binaries. They need no system libraries. The files and the `setup.sh` that do this are in the templates `app` and `pipeline` of <https://github.com/noamross/r-cloud-pipelines/tree/main/templates>.

Do not start from a `rocker` image to save installing: pulling it takes longer than installing.

| What | Download, compressed | Time on a GitHub runner |
|:---|:---|:---|
| Pull `rocker/r-ver` (R, no packages) | 435 MB | 8.3 s |
| Pull `rocker/tidyverse` | 1.2 GB | 24 s |
| rig: R and 146 packages (tidyverse, targets, sf, arrow, duckdb) |  | 5.9 s |
| rig: R and 204 packages (tidyverse, tidymodels, devtools) |  | 6.3 s |
| Your own image with those 204 packages | 551 MB |  |

Source: measurements `containers/pulls.csv`, GitHub Actions, 2026-12-25. The installs and the image are from `install/prebuilt.csv`, same run.

**Alpine only for a small image with few packages.** Portable binaries do not run there. rpkgs.com has others, of which more fail: section "Alpine" in `packages-by-platform.md`.

A `rocker` or `r2u` image is right when a package has no portable binary and compiling it needs much of a system. Whether to build an image at all or to install at the start of each job: `setting-up-r.md`.

## Order of the layers

Copy the lock file and install first. Copy the code last. A change of code then does not install the packages again.

``` dockerfile
FROM debian:trixie-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates
ENV HOME=/opt/r
WORKDIR /app
COPY setup.sh rproj.toml rproj.lock ./
RUN bash setup.sh && rm -rf "$HOME/.cache" setup.sh

FROM debian:trixie-slim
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

- Copy `.Renviron` and `.rvenvlib/` with the code, as here: rig writes them so that R finds the project's packages.
- `nobody` cannot write to the home folder. Without `R_USER_CACHE_DIR`, bslib warns `cannot create dir '/opt/r/.cache'` and compiles its styles into a temporary folder.
- R as the first process ignores SIGTERM, so `tini` goes first and `docker stop` ends the container at once.
- `.dockerignore` of the template lets in only the files named (`**`, then `!R`, `!api.R`, ...). A new file needs a line there and a `COPY`, or the build or the server misses it.

## Size

Lambda and Cloudflare limit the size (`choosing-where-to-run.md`). On Cloud Run it [does not change the start time](https://docs.cloud.google.com/run/docs/tips/general). What makes an image smaller:

1.  A second stage (above), so that `curl`, caches and `setup.sh` stay behind.
2.  Only the packages the server or job needs in `rproj.toml`. `devtools` and `testthat` go to rig's `tools` library (`bash setup.sh dev`), not into the image.
3.  No Quarto where no report is rendered: in the pipeline's `setup.sh`, delete its Quarto lines and the line with `wait`.

``` sh
docker images myapp
```

## Build time

| Packages | Build an image | Compressed | Unpacked |
|---------:|:---------------|:-----------|:---------|
|       32 | 43 s           | 303 MB     | 576 MB   |
|      146 | 60 s           | 600 MB     | 1.3 GB   |
|      204 | 66 s           | 551 MB     | 1.1 GB   |
|      269 | 80 s           | 678 MB     | 1.5 GB   |
|      514 | 3 min          | 1.5 GB     | 3.7 GB   |

Source: measurements `install/prebuilt.csv`, GitHub Actions, 2026-12-25. Images of `debian:trixie-slim` with rig, R and the packages.

A package without a binary compiles, which can take longer than all the others together, and needs `build-essential` in the build stage. A system library that it links to must be in the last stage too.

## The processor type

| Platform | Build for |
|----|----|
| Cloud Run | [linux/amd64](https://docs.cloud.google.com/run/docs/container-contract) |
| Cloudflare Containers | [linux/amd64](https://developers.cloudflare.com/containers/concepts/architecture/) |
| Lambda | `linux/amd64` or `linux/arm64`, one per image[^1]; choose the same in the function |

On an x86-64 computer, on a GitHub runner (`ubuntu-latest`) and for arm64 on an Apple computer, plain `docker build` is enough.

**On an Apple computer you test an arm64 build.** The x86-64 image that Google or a runner builds stays untested until it is deployed.

**On an Apple computer you cannot build the x86-64 image.** `docker build --platform linux/amd64` runs rig's R under Rosetta, where it crashes with `exited with code <signal 11>`. Build where the processor is x86-64:

``` sh
gcloud run deploy myapp --source . --region us-central1   # Cloud Run builds the Dockerfile itself (not tried here)
# Cloudflare: run `npx wrangler deploy` in a job on ubuntu-latest (it needs Docker and an API token; not tried here)
# Lambda: choose arm64 and build on the Apple computer
```

## Traps

- A tag such as `debian:trixie-slim` moves. Pin a digest if two builds must be equal.
- Build when the code or the lock file changes, not in every run.

[^1]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/images-create.html> (retrieved 2026-12-26; Lambda does not support functions that use multi-architecture container images.).
