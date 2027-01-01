# Known failures of R on short-lived machines

**When this matters.** A job fails, hangs or gives a wrong result on a runner, in an agent's session, in a container or in WebAssembly. Search this page for the error text. The first section has the failures that say nothing.

"Seen" says where it was met. "Imitated" means a container with the platform's limits and network rules, not an account on the platform. "Docker here" means one computer (Apple, arm64, OrbStack), December 2026.

## Silent: no error text

| Symptom | Cause | Repair | Seen |
|----|----|----|----|
| `st_area()` says 0, or shapes come back empty after `sf::st_transform()` | conda-forge's PROJ looks for grid files on the network, and the host is blocked | `sf::sf_proj_network(FALSE)`, or `PROJ_NETWORK = "OFF"` under `[activation.env]` in `pixi.toml`. A plain environment variable does not help: conda's environment sets it again | conda-forge, agents' default network, imitated |
| `terra::writeRaster()` never returns | GDAL waits for threads, which WebAssembly does not have | Always `writeRaster(..., gdal = "NUM_THREADS=1")`: a tiny raster may be written without it, a larger one is not | webR in Node |
| A server in a container stops answering, also to quick requests. The container stays up and no message is written | Too little memory, but no process was killed: the system drops R's files from memory and reads them again without end. `docker stats` shows memory at the limit and `BLOCK I/O` that grows by gigabytes (237 GB in less than a minute[^1]) | Raise the memory limit. An exit code never comes, so check the server with a request that has a time limit | Docker here |
| A container ends with exit code 137 or 255 and R wrote nothing | The memory limit: the system killed R | Raise the memory limit. `docker inspect -f '{{.State.OOMKilled}}' <name>` says `true` | Docker here |
| A background task of a Cloud Run service stalls after the response was sent | With request-based billing, the default, the service has processors only while it handles requests | `--no-cpu-throttling`, or do the work in the request or in a job | Cloud Run's documentation, not tried |
| `R CMD check` of a package that starts processes fails only in the check | On Linux it hides `Rscript`, and with `--as-cran` it allows two processors | Undo both in the tests | GitHub runners |

## Containers and Linux without a full system

| Symptom | Cause | Repair | Seen |
|----|----|----|----|
| Accents and other letters print as `<U+00EB>` or as numbers such as `\303\253` | The image sets no language, so R runs in the `C` locale | `ENV LANG=C.UTF-8` in the `Dockerfile` | Docker here, `debian:trixie-slim` |
| `Failed to start container` with status 500 from Cloudflare | R did not answer on its port within about 20 seconds | A larger `instance_type`, fewer packages at the start | Source code of `@cloudflare/containers`, not tried |
| `g++: not found` while the image installs packages | `rproj.lock` has no binaries for the processor of the build, so they compile | Set `platforms` under `[tool.rig]` in `rproj.toml` as in `templates/app`, then `rig proj lock` | Docker here, a lock made on an Apple computer |
| `cannot create dir '/opt/r/.cache', reason 'Permission denied'` (bslib, in the log of an app) | The user `nobody` cannot write to the home folder | `ENV R_USER_CACHE_DIR=/tmp/r-cache` in the `Dockerfile` | Docker here |
| `there is no package called` in a container, though `rproj.lock` has the package | `.Renviron` or `.rvenvlib/` is not in the image, or renv's `.Rprofile` is and hides the library | Copy the first two; name `.Rprofile` in `.dockerignore` or set `RENV_CONFIG_AUTOLOADER_ENABLED=FALSE` | Docker here: the `.Rprofile` ran. The rest is from the documentation of rig and renv |
| `callr subprocess failed: could not start R, exited with non-zero status, has crashed or was killed` | `{targets}` or a report needs a second R process, and the memory limit has no room for it | Raise the memory limit | Docker here, a pipeline with a Quarto report |
| `exited with code <signal 11>`, from `rig` while an image is built for `linux/amd64` on an Apple computer | rig's R for x86-64 crashes under Rosetta | Build on an x86-64 machine: a GitHub runner or the platform's build service. `skill r-containers` | Docker here |
| `Unable to locate an installed version of R` from `quarto render` | rig keeps the R of a project in `.rvenv/`, and Quarto looks for `R` on the `PATH` | `QUARTO_R="$PWD/.rvenv/bin/Rscript" quarto render`, or a named script for `rig run` | Docker here |
| `'qpdf' is needed for checks on size reduction of PDFs`, a warning of `R CMD check` | The machine has no qpdf, and `inst/doc` has a PDF file | `apt-get install qpdf`. `actions/check-package` leaves out this one check | GitHub runner, Docker here |
| `Fatal error: cannot create 'R_TempDir'` | The disk is read-only and no writable `/tmp` is mounted | Give the container a writable `/tmp`. On Lambda it is there | Docker here, `--read-only` |
| `failed to map segment from shared object` when a package loads from `/tmp` | `docker run --tmpfs /tmp` mounts `/tmp` without the right to run programs | For a test, mount a volume instead: `--mount type=volume,dst=/tmp` | Docker here |
| `Failed to save workbook` (openxlsx2) | Portable R expects `/usr/bin/zip`, which slim images do not have | Add the package `zip` and set `options(openxlsx2.no_utils_zip = TRUE)`, or `apt-get install zip` | Slim containers, Claude, imitated |
| `Could not find tools necessary to compile a package`, or `This version of R is not set up to install source packages` | No compiler in a slim image (polars, `devtools::load_all()`, `R CMD check`, inline, pkgbuild) | `apt-get install build-essential` in the image, or compile on a machine that has it | Slim containers, imitated |
| `rJava` does not load | The image has no Java | `apt-get install default-jre-headless` and add `$JAVA_HOME/lib/server` to `LD_LIBRARY_PATH` | Slim image |
| `rgl` does not load | The image has no OpenGL | `RGL_USE_NULL=TRUE`; plots then go to `rglwidget()` | Slim image |
| `coordinate transformation failed` (gdalcubes) | It does not find PROJ's database | Set `PROJ_DATA` to `system.file("proj", package = "sf")` | rig's binaries |
| `NonconformingDrawingPrimitiveDefinition` when magick draws text | The portable binary cannot draw text | Draw text with ggplot2 or ragg | rig's binaries |
| `library(text2vec)` fails in `dyn.load` | The portable binary of its dependency rsparse does not load | Compile rsparse, or use another package | GitHub runner |
| `Error loading shared library libstdc++.so.6` or `__sched_cpufree: symbol not found`: portable binaries do not load on Alpine or FreeBSD | They need glibc, and Alpine uses musl | Use `debian:trixie-slim`, or on Alpine binaries from rpkgs.com (`packages-by-platform.md`) | Alpine image; FreeBSD virtual machine |
| `cannot create region ... out of space` (mori, mizu) | They write to `/dev/shm`, and Docker gives a container 64 MB[^2] | `docker run --shm-size=1g`; on a platform that has no such setting, pass data another way | Docker here, not on a platform |
| `mori: cannot create region` or `mizu: cannot create pool region`, `an unexpected error occurred` | There is no `/dev/shm`. AWS Lambda has none[^3]. On Cloudflare Containers one user reports none for images that do not run as root[^4]; our imitation has Docker's default, which says nothing about the real platform. For Cloud Run nobody has measured it, and no volume can be mounted there[^5] | Workers of mirai or crew without shared memory, or files in `/tmp`. Check a machine with `df -h /dev/shm` or with the script `machine_profile.R` of `targets-performance`. On Cloudflare, the report says that a root image can create the folder (not tried here) | Lambda, imitated; Cloudflare, one user's report |

## Claude and Copilot in the cloud

| Symptom | Cause | Repair | Seen |
|----|----|----|----|
| `CONNECT tunnel failed, response 403` for `p3m.dev` or another host | The default network rules block the hosts of R and its packages | Allow the hosts (skill `r-cloud-agents`), or use conda-forge | Imitated |
| `trying to use CRAN without setting a mirror`, or `there is no package called` mori, mizu or polars | conda-forge does not have the package | Use rig with the hosts allowed | conda-forge, imitated |
| `Failed to download extension "httpfs"` or `"spatial"` (DuckDB), `HTTP 403` | DuckDB downloads extensions from `extensions.duckdb.org` | Allow that host, or read files with arrow or nanoparquet | Imitated |
| Certificate errors from pixi or from conda-forge's GDAL | Claude's machine sends traffic through a proxy with its own certificate | `SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt` | Claude, imitated |
| Certificate errors from rig | The certificates in rig's archive hide the proxy's | Unpack only `bin/rig`, as the templates' `setup.sh` does | Claude, imitated |
| `cannot open this file as a SpatRaster: /vsicurl/...` (terra), in some runs only | Unknown. Seen with conda-forge's packages, never with rig's | Download the file first, or try again | Copilot's sandbox, imitated |
| `rig proj sync` tries `r-lib.github.io` and it is blocked | rig also tries to install pak | Nothing: it does no harm | Imitated |

## GitHub Actions

| Symptom | Cause | Repair | Seen |
|----|----|----|----|
| A workflow cannot be started by hand | Its file is not on the default branch | Merge the file; `--ref <branch>` then runs the branch's version | GitHub |
| A job that uses an action from another repository stops before its first step | A link in that repository leads nowhere | Remove the link | GitHub |
| Results or logs of an old run are gone | GitHub deletes artifacts and logs, by default after 90 days | Keep results elsewhere | GitHub |

## WebAssembly

| Symptom | Cause | Repair | Seen |
|----|----|----|----|
| `Cannot find R executable at` (targets, crew) | WebAssembly cannot start other R processes | `tar_make(callr_function = NULL)`, no workers | webR |
| `Out of memory` from mirai, mori or Shiny's `ExtendedTask` | The same | Run the work in the one process | webR |
| `'randomPort' is not an exported object from 'namespace:httpuv'` | webR cannot listen on a port | Use a container | webR |
| `function is unsupported under Emscripten`, or `quarto is not on PATH` | WebAssembly cannot start programs | Use knitr or litedown for documents | webR |
| `evaluation nested too deeply: infinite recursion` from pkgload (testthat, roxygen2, covr, pkgdown, devtools) | pkgload loads at the top level, but not from inside another call | `library(pkgload)` first, on its own line, or a native R | webR 0.6.1 |
| `resolved is not a function` (lwgeom, exactextractr) | Their WebAssembly builds do not work | Use sf, s2, stars and terra without them | webR |
| `there is no package called` arrow, qs2, polars or XML (tmap needs XML) | No WebAssembly binary | nanoparquet; dplyr, data.table or duckdb; ggplot2 with `geom_sf()` | webR |
| DuckDB cannot download an extension | DuckDB has none for webR's R | Do without | webR |
| `terra` cannot read a remote file | GDAL cannot use the network | Download the file first | webR |
| `ERR_WORKER_PATH`, and Node ends (V8, h3jsr) | The package V8, which h3jsr uses, starts a worker that Node refuses | Do without; h3r for H3 cells | webR in Node |
| `Cannot find module` for `webr-worker.js` after bundling | The bundler left out webR's worker script | Ship webR unbundled, for example as a Lambda layer[^6] | A report of a user, not tried |

## Traps

- A row that says "imitated" or "Docker here" has not been seen on the platform itself.
- What is not on this page: which packages exist where (`packages-by-platform`) and the limits of the platforms (`choosing-where-to-run`).

[^1]: Source: one computer, Docker, templates/app (retrieved 2026-12-26; docker stats: 219.3MiB / 220MiB, BLOCK I/O 237GB / 0B).

[^2]: Source: <https://docs.docker.com/engine/containers/run/> (retrieved 2026-12-26; If you omit the size entirely, the system uses 64m.).

[^3]: Source: <https://aws.amazon.com/blogs/compute/parallel-processing-in-python-with-aws-lambda/> (retrieved 2027-01-01; Due to the Lambda execution environment not having /dev/shm (shared memory for processes) support, you can't use multiprocessing.Queue or multiprocessing.Pool. Post of 2017-09-11; archived at http://web.archive.org/web/20261106074510/https://aws.amazon.com/blogs/compute/parallel-processing-in-python-with-aws-lambda/).

[^4]: Source: <https://github.com/cloudflare/containers/issues/252> (retrieved 2027-01-01; The later `devtmpfs` on `/dev` shadows everything under the earlier `/dev` mount. Issue of one user, opened 2026-09-07, open with no answer).

[^5]: Source: <https://docs.cloud.google.com/run/docs/configuring/services/in-memory-volume-mounts> (retrieved 2027-01-01; Cloud Run does not allow you to mount a volume at /dev, /proc, and /sys, or on their subdirectories.).

[^6]: Source: <https://github.com/r-wasm/webr/issues/478> (retrieved 2026-12-25; Cannot find module '/var/task/webr-worker.js').
