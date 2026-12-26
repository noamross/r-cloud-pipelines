# An API or a Shiny app in a container

**When this matters.** R has to answer requests or serve a Shiny app from a container that a platform starts and stops.

## Start from the template

`templates/app` has a plumber API (`api.R`), a Shiny app (`app.R`), one image for both, and slow work in mirai workers. `SERVE=api` or `SERVE=app` chooses.

``` sh
mkdir -p myapp && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C myapp --strip-components=3 r-cloud-pipelines-main/templates/app
```

## Put your own function in

Here the slope of the example becomes a model summary with one more package, broom. In `myapp`, with [rig](https://github.com/r-lib/rig#installation) installed:

``` sh
rig proj add broom
```

It updates `rproj.toml` and `rproj.lock`, for Linux too. Then `R/functions.R`:

``` r
species_names <- levels(datasets::penguins$species)

# Coefficients of body mass on flipper length in one species
mass_model <- function(species) {
  species <- match.arg(species, species_names)
  birds <- datasets::penguins[datasets::penguins$species == species, ]
  fit <- lm(body_mass ~ flipper_len, birds)
  broom::tidy(fit, conf.int = TRUE)
}
```

Then, in `api.R` and `app.R`, rename every `flipper_slope` to `mass_model`, also in the arguments of `mirai::mirai()`: a worker knows only what is passed to it. In `app.R`, `describe()` reads the new columns:

``` r
describe <- function(x) {
  sprintf("slope %.1f, from %.1f to %.1f", x$estimate[2], x$conf.low[2], x$conf.high[2])
}
```

In `test.sh`, expect `"estimate":` instead of `"grams_per_mm":`, and `"term":"flipper_len"` instead of `"species":"Adelie"`. Then build and test both, which needs Docker:

``` sh
bash test.sh
```

It ends with `ok: stopped` twice.

## One request at a time

One R process answers one request at a time. Every other request waits. Two ways out:

| Way | When | Cost |
|----|----|----|
| Slow work in mirai workers, as the template does (`ExtendedTask` in Shiny, a returned `mirai` in plumber, `@async` in plumber2) | Some requests or sessions are slow | Each worker is one more R process with its own copy of the packages |
| More instances of the container | All requests are slow | Each instance costs its full memory; a Shiny session has to stay with its instance. Cloud Run sends up to 80 requests per processor to one instance before it must start another[^1]: lower `--concurrency` and raise `--max-instances` |

`WORKERS` sets the number of workers (2 in the template). A request that runs R code in the server process still blocks it.

## Memory

Set 1 GiB and keep 2 workers. Too little memory does not give an R error: the server stops answering, or the container is killed (see `known-failures`).

| App      | Workers | Memory used, at most |
|:---------|--------:|:---------------------|
| plumber2 |       4 | 438 MiB              |
| shiny    |       4 | 380 MiB              |
| plumber  |       4 | 367 MiB              |

Test apps in an image with `plumber`, `plumber2`, `shiny`, `targets` and `mirai`, while four one-second tasks ran at once; medians. Source: measurements `containers/containers.csv`, GitHub Actions, 2026-12-25.

Your data and packages come on top, once in the server and again in each worker that loads them. Try your limit before you deploy:

``` sh
docker run --rm -p 8080:8080 -e SERVE=api --memory 1g --memory-swap 1g $(docker build -q .)
# or -e SERVE=app for the Shiny app
```

## The port

Listen on `0.0.0.0` and on the port in `PORT`. `serve.R` of the template does: `as.integer(Sys.getenv("PORT", "8080"))`. Cloud Run sets `PORT`[^2]. The Cloudflare Worker of the template expects 8080.

## Start time and processors

| App      | basic (1/4 CPU) | standard-2 (1 CPU) |
|:---------|:----------------|:-------------------|
| plumber2 | 12 s            | 3.4 s              |
| shiny    | 7.7 s           | 2.1 s              |
| plumber  | 6.5 s           | 1.9 s              |

Time from starting the container to the first answer, medians, sizes of Cloudflare's instances imitated with Docker's limits. Source: measurements `containers/containers.csv`, GitHub Actions, 2026-12-25. The platform's own time to find a machine and fetch the image comes on top. More processor shortens the start. plumber started faster than plumber2: take plumber unless you need plumber2.

## Cloud Run (not tried on an account)

``` sh
gcloud run deploy myapp --source . --region us-central1 --memory 1Gi --max-instances 1 --set-env-vars SERVE=api
# Shiny: --set-env-vars SERVE=app --session-affinity --timeout 3600
# open it yourself while it is private: gcloud run services proxy myapp --region us-central1
# public, for everybody: add --allow-unauthenticated
```

- `--source .` builds the `Dockerfile` on Google's x86-64 machines. It first uploads the folder, without what `.gcloudignore` names, or `.gitignore` if there is none[^3]. `.dockerignore` does not limit the upload, so see that secrets and private data are in one of the two, and that `.Renviron` and `.rvenvlib/`, which the image needs, are not.
- A Shiny session is a WebSocket, which ends at the request timeout[^4], so raise `--timeout`. Session affinity is only best effort[^5]: with more than one instance a session can lose its R. `--max-instances 1` avoids that. An open page counts as an active request and is billed all the time[^6].
- Processors are available only while a request is handled[^7]. Work that goes on after the response needs `--no-cpu-throttling`, which is billed for the whole life of the instance.
- Files written use the instance's memory[^8].

## Cloudflare Containers (not tried on an account)

`cloudflare/` holds the Worker in front of the container. `instance_type` is `basic` (1 GiB) and `max_instances` is 1; set `SERVE` in `wrangler.jsonc`. It needs Docker and a paid Workers plan. **The deployed address is public**[^9]: put Cloudflare Access in front of it if not everybody may use it.

``` sh
cd cloudflare && npm ci && npx wrangler deploy
```

- The image is `linux/amd64`, so on an Apple computer this cannot build it (see the page `container-images`).
- The container stops after the time in `sleepAfter` without requests, and starts with a [new disk](https://developers.cloudflare.com/containers/faq/).
- An open Shiny page keeps the container running, and costing, until it is closed.
- R has about 20 seconds to answer on its port[^10]. If your packages load for longer, choose a larger `instance_type`: more processor shortens the start.
- There is no swap[^11].
- The template's apps have run in `wrangler dev`, Cloudflare's local platform, WebSocket included.

## Lambda

Lambda calls a function for each event and does not run a web server. For R there, see the page `container-jobs`.

## Traps

- `sleepAfter` or a scale to zero means that the first request waits for the whole start.
- A worker's first task also loads its packages, so the first slow requests are slower than later ones.
- Send nothing from a request to `eval()` or a file path: check inputs, as `api.R` checks `species`.

[^1]: Source: <https://docs.cloud.google.com/run/docs/about-concurrency> (retrieved 2026-12-26; By default, Cloud Run instances deployed using Google Cloud CLI or Terraform have a maximum concurrency that is 80 times the number of vCPUs.).

[^2]: Source: <https://docs.cloud.google.com/run/docs/container-contract> (retrieved 2026-12-26; Cloud Run injects the PORT environment variable into the ingress container.).

[^3]: Source: <https://docs.cloud.google.com/sdk/gcloud/reference/run/deploy> (retrieved 2026-12-26; If a .gcloudignore file is absent and a .gitignore file is present in the local source directory, gcloud will use a generated Git-compatible .gcloudignore file that respects your .gitignored files.).

[^4]: Source: <https://docs.cloud.google.com/run/docs/triggering/websockets> (retrieved 2026-12-26; They are subject to request timeouts (currently up to 60 minutes and defaults to 5 minutes)).

[^5]: Source: <https://docs.cloud.google.com/run/docs/configuring/session-affinity> (retrieved 2026-12-26; Due to the autoscaling behavior of Cloud Run, session affinity is best effort affinity.).

[^6]: Source: <https://docs.cloud.google.com/run/docs/triggering/websockets> (retrieved 2026-12-26; A Cloud Run instance that has any open WebSocket connection is considered active, so CPU is allocated and the service is billed as instance-based billing.).

[^7]: Source: <https://docs.cloud.google.com/run/docs/configuring/billing-settings> (retrieved 2026-12-26; request-based billing, CPU is only allocated during request processing.).

[^8]: Source: <https://docs.cloud.google.com/run/docs/container-contract> (retrieved 2026-12-26; It is an in-memory file system, so writing to it uses the instance's memory.).

[^9]: Source: <https://developers.cloudflare.com/workers/configuration/routing/workers-dev/> (retrieved 2026-12-26; When enabled, your workers.dev URL is available publicly.).

[^10]: Source: <https://github.com/cloudflare/containers/blob/main/src/lib/container.ts> (retrieved 2026-12-26; const TIMEOUT_TO_GET_PORTS_MS = 20_000;).

[^11]: Source: <https://developers.cloudflare.com/containers/faq/> (retrieved 2026-12-26; Containers do not use swap memory.).
