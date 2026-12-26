# A job in a container: script, pipeline or function

**When this matters.** R runs once, on a schedule or for an event, and the container is gone afterwards. So are its files: keep results elsewhere (skill `targets-cloud-cas` for a `{targets}` pipeline).

## The image

`templates/pipeline` has a `{targets}` pipeline that ends in a Quarto report, and a `Dockerfile` that installs R, the packages and Quarto with `setup.sh`, then copies the code.

``` sh
mkdir -p myjob && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C myjob --strip-components=3 r-cloud-pipelines-main/templates/pipeline
```

``` sh
docker build -t myjob .
docker run --rm --memory 1g myjob                  # the pipeline, `rig run make`
# one script of the project instead: docker run --rm --memory 1g myjob rig run script.R
```

## Memory and processors

Give it 1 GiB or more. In the imitation of Cloud Run with its default of 512 MiB, the template's pipeline passed 2 of 7 runs. Source: measurements `environments/environments.csv`, GitHub Actions, 2026-12-25. It fails like this, or with exit code 137 or 255 and no text:

```text
callr subprocess failed: could not start R, exited with non-zero status, has crashed or was killed
```

`{targets}` runs the pipeline in a second R process, and Quarto starts more. Workers add one R each. The template starts as many workers as `NPROC` says, one by default. R does not see a container's processor limit by itself, so set both:

``` sh
docker run --rm --memory 2g --cpus 2 -e NPROC=2 myjob
```

## Cloud Run jobs (not tried on an account)

``` sh
gcloud run jobs deploy myjob --source . --region us-central1 --memory 1Gi --task-timeout 30m --max-retries 0
gcloud run jobs execute myjob --region us-central1 --wait
# with workers: --cpu 2 --memory 2Gi --set-env-vars NPROC=2
```

- A task may run for 10 minutes unless `--task-timeout` says more[^1], at most [168 hours](https://docs.cloud.google.com/run/quotas).
- A job that fails is tried again unless `--max-retries 0`.
- The job must exit with 0 when it succeeded. `Rscript` exits with 1 after an error.

## Lambda (not tried on an account)

Lambda does not run a script: it sends events to a program in the image. For R that is the package lambdr[^2]. The image must work on a read-only disk with only `/tmp` writable[^3], as an ordinary user[^4].

Start from the project on the page `container-web-apps` (your function in `R/functions.R`), add lambdr:

``` sh
rig proj add lambdr
```

and write `lambda.R`:

``` r
source("R/functions.R")
handler <- function(species) mass_model(species)
lambdr::start_lambda(lambdr::lambda_config(handler = handler))
```

The fields of the event become the arguments of `handler()`; its value is sent back as JSON. `Dockerfile.lambda` is the app's `Dockerfile` with another last part (add `!lambda.R` to `.dockerignore`):

``` dockerfile
FROM debian:trixie-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates
ENV HOME=/opt/r
WORKDIR /app
COPY setup.sh rproj.toml rproj.lock ./
RUN bash setup.sh && rm -rf "$HOME/.cache" setup.sh

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
  && rm -rf /var/lib/apt/lists/*
ENV HOME=/opt/r LANG=C.UTF-8
COPY --from=build /opt/r/.local/share/rig /opt/r/.local/share/rig
COPY --from=build /app /app
WORKDIR /app
COPY .Renviron lambda.R ./
COPY .rvenvlib .rvenvlib
COPY R R
ENTRYPOINT ["/app/.rvenv/bin/Rscript", "lambda.R"]
```

``` sh
docker build -f Dockerfile.lambda -t myfunction .
# for an x86-64 function, on an x86-64 machine; on an Apple computer choose arm64 for the function
```

Test it without an account: a few lines of Node stand in for Lambda's [runtime API](https://docs.aws.amazon.com/lambda/latest/dg/runtimes-api.html). Save them as `runtime.mjs`:

``` js
import http from "node:http";
let asked = false;
http.createServer((req, res) => {
  if (req.url.endsWith("/invocation/next")) {
    if (asked) return; // the second request waits
    asked = true;
    res.writeHead(200, { "Lambda-Runtime-Aws-Request-Id": "1", "Lambda-Runtime-Deadline-Ms": String(Date.now() + 60000) });
    return res.end(JSON.stringify({ species: "Gentoo" }));
  }
  let body = "";
  req.on("data", (d) => (body += d));
  req.on("end", () => { console.log(req.url, body); res.writeHead(202).end(); process.exit(); });
}).listen(19001);
```

``` sh
node runtime.mjs & docker run -d --name fn --read-only --tmpfs /tmp --user 993:990 -e HOME=/tmp --add-host host.docker.internal:host-gateway -e AWS_LAMBDA_RUNTIME_API=host.docker.internal:19001 -e LAMBDA_TASK_ROOT=/app myfunction; wait; docker rm -f fn
```

It prints `/2018-06-01/runtime/invocation/1/response` and the JSON.

- Memory also sets the processor: [1 vCPU at 1769 MB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html)[^5].
- A call may run for [30 min](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) at most, and `/tmp` holds [512 MB](https://docs.aws.amazon.com/lambda/latest/api/API_EphemeralStorage.html) unless you raise it.
- The start of the container has [10 s](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtime-environment.html), so load little outside the handler.
- A pipeline: the project in the image is read-only. The handler copies it to `/tmp` and runs it there with `HOME=/tmp`, for example `system("cp -R /app /tmp/work && cd /tmp/work && HOME=/tmp rig run make")`. The copy and the run worked under these limits in Docker; the handler around them was not tried.

## Traps

- A container keeps nothing. Store results before it exits.
- Secrets go in the platform's secret store, not into the image or `.Renviron`.
- `_targets/` in the image would be copied from your computer; the template's `.dockerignore` keeps it out.

[^1]: Source: <https://docs.cloud.google.com/run/docs/create-jobs> (retrieved 2026-12-26; By default, each task runs for a maximum of 10 minutes.).

[^2]: Source: <https://github.com/mdneuzerling/lambdr> (retrieved 2026-12-25; but not for R.).

[^3]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/images-create.html> (retrieved 2026-12-26; The container image must be able to run on a read-only file system.).

[^4]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/images-create.html#images-reqs> (retrieved 2026-12-25; defining a default Linux user with least-privileged permissions).

[^5]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/configuration-memory.html> (retrieved 2026-12-26; Lambda allocates CPU power in proportion to the amount of memory configured.).
