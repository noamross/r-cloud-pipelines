# A job in a container: script, pipeline or function

**When this matters.** R runs once, on a schedule or for an event, and the container is gone afterwards. So are its files: keep results elsewhere (skill `targets-cloud-cas` for a `{targets}` pipeline).

## The image

`templates/pipeline` has a `{targets}` pipeline that ends in a Quarto report, and a `Dockerfile` that installs R, the packages and Quarto with `setup.sh`, then copies the code.

``` sh
mkdir -p myjob && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C myjob --strip-components=3 r-cloud-pipelines-main/templates/pipeline
```

If the `Dockerfile` has no line `ENV LANG=C.UTF-8`, add it below `FROM`: without it R prints accents wrongly.

``` sh
docker build -t myjob .
docker run --rm --memory 1g myjob                  # the pipeline, `rig run make`
# one script of the project instead: docker run --rm --memory 1g myjob rig run script.R
```

## Memory and processors

Give it 1 GiB or more. With Cloud Run's default of 512 MiB, the template's pipeline failed in most runs of an imitation (counts: `choosing-where-to-run.md`). It fails like this, or with exit code 137 or 255 and no text:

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
- A task that fails is tried again, 3 times by default[^2], and each try costs. `--max-retries 0` turns this off.
- Files written use the job's memory[^3]: add the size of `_targets/` and of downloads to `--memory`.
- `--source .` uploads the folder: see `container-web-apps.md` for what to keep out.
- On a schedule: a Cloud Scheduler job calls it. Google's page has [the command](https://docs.cloud.google.com/run/docs/execute/jobs-on-schedule).
- The job must exit with 0 when it succeeded. `Rscript` exits with 1 after an error.

## Lambda (not tried on an account)

Lambda does not run a script: it sends events to a program in the image. For R that is the package lambdr[^4]. The image must work on a read-only disk with only `/tmp` writable[^5], as an ordinary user[^6].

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
docker build --provenance=false -f Dockerfile.lambda -t myfunction .
# for an x86-64 function, on an x86-64 machine; on an Apple computer choose arm64 for the function
```

Lambda needs `--provenance=false` when the image is built[^7].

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
node runtime.mjs & docker run -d --name fn --read-only --tmpfs /tmp --user 993:990 --add-host host.docker.internal:host-gateway -e AWS_LAMBDA_RUNTIME_API=host.docker.internal:19001 -e LAMBDA_TASK_ROOT=/app myfunction; wait; docker rm -f fn
```

It prints `/2018-06-01/runtime/invocation/1/response` and the JSON.

To deploy, with an [execution role](https://docs.aws.amazon.com/lambda/latest/dg/lambda-intro-execution-role.html) that the user has (not tried):

``` sh
registry=123456789012.dkr.ecr.us-east-1.amazonaws.com   # account and region of the user
role=arn:aws:iam::123456789012:role/my-lambda-role
aws ecr create-repository --repository-name myfunction --region us-east-1
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin "$registry"
docker tag myfunction "$registry/myfunction:latest" && docker push "$registry/myfunction:latest"
aws lambda create-function --function-name myfunction --region us-east-1 --package-type Image \
  --code ImageUri="$registry/myfunction:latest" --role "$role" --architectures arm64 --memory-size 1024 --timeout 60
# an x86-64 image: --architectures x86_64
```

- Always set memory and time: the defaults, 128 MB[^8] and 3 seconds[^9], are too little for R.
- On a schedule: [EventBridge Scheduler](https://docs.aws.amazon.com/lambda/latest/dg/with-eventbridge-scheduler.html) sends the function the event that you write there, here `{"species": "Gentoo"}`.
- Memory also sets the processor: [1 vCPU at 1769 MB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html)[^10].
- A call may run for [30 min](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) at most, and `/tmp` holds [512 MB](https://docs.aws.amazon.com/lambda/latest/api/API_EphemeralStorage.html) unless you raise it.
- The start of the container has [10 s](https://docs.aws.amazon.com/lambda/latest/dg/lambda-runtime-environment.html), so load little outside the handler.
- A pipeline: build from the `Dockerfile` of the template `pipeline`, which has rig and Quarto, with lambdr added and `lambda.R` as entry point. The project in the image is read-only, so the handler copies it to `/tmp` and runs it there: `stopifnot(system("rm -rf /tmp/work && cp -R /app /tmp/work && cd /tmp/work && HOME=/tmp rig run make") == 0)`. The copy and the run worked under these limits in Docker, the handler around them was not tried.

## Traps

- A container keeps nothing. Store results before it exits.
- Secrets go in the platform's secret store, not into the image or `.Renviron`.
- The pipeline's `Dockerfile` copies the whole folder except what `.dockerignore` names (`_targets/`, `.env*`, ...). Add key files and private data there before you push the image.
- The image starts without `tini`, so `docker stop` waits ten seconds and then kills R. `docker run --init` avoids that.

[^1]: Source: <https://docs.cloud.google.com/run/docs/create-jobs> (retrieved 2026-12-26; By default, each task runs for a maximum of 10 minutes.).

[^2]: Source: <https://docs.cloud.google.com/run/docs/configuring/max-retries> (retrieved 2026-12-26; The default is 3. This setting applies per-task, not per-job.).

[^3]: Source: <https://docs.cloud.google.com/run/docs/container-contract> (retrieved 2026-12-26; It is an in-memory file system, so writing to it uses the instance's memory.).

[^4]: Source: <https://github.com/mdneuzerling/lambdr> (retrieved 2026-12-25; but not for R.).

[^5]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/images-create.html> (retrieved 2026-12-26; The container image must be able to run on a read-only file system.).

[^6]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/images-create.html#images-reqs> (retrieved 2026-12-25; defining a default Linux user with least-privileged permissions).

[^7]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/nodejs-image.html> (retrieved 2026-12-26; To make your image compatible with Lambda, you must use the --provenance=false option.).

[^8]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/configuration-memory.html> (retrieved 2026-12-26; The default setting, 128 MB, is the lowest possible setting.).

[^9]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/configuration-timeout.html> (retrieved 2026-12-26; The default value for this setting is 3 seconds).

[^10]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/configuration-memory.html> (retrieved 2026-12-26; Lambda allocates CPU power in proportion to the amount of memory configured.).
