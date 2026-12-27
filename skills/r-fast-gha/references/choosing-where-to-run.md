# Choose where to run

**When this matters.** Before anything is set up: a job has to run somewhere that is not your computer. It compares GitHub's runners, agent sessions, container platforms and WebAssembly runtimes.

## By job

| Job | Where, the simplest first | Watch for |
|----|----|----|
| One script, on a schedule or a push | GitHub Actions, `ubuntu-slim` | the job limit of the slim runner |
| One script, on a web request | WebAssembly in an edge worker, if its packages have builds; else a container | no R processes or ports in WebAssembly |
| `targets` pipeline, Quarto report | GitHub Actions, with `_targets/` kept between runs | memory in small containers |
| API (plumber, plumber2) | a container platform that stops idle containers | start time; nothing outside can reach a runner |
| Shiny app | the same containers | one session is one long connection |
| Very many packages | install at the start of the job; an image only for packages that compile | disk of small containers |
| Geospatial | runners or containers; sf and terra binaries include GDAL | hosts for grids and extensions |
| Package development, work by an agent | runners or an agent session: they have a compiler | slim images have none |

A Claude or Copilot session is a place to work on code, not to run a service or to keep results. Results of a pipeline are gone with the machine: see the skill `targets-cloud-cas`.

## Limits

| Machine | CPUs, memory, disk | Longest run | Network |
|:---|:---|:---|:---|
| GitHub `ubuntu-latest`, public repository | [4 vCPU / 16 GB / 14 GB SSD](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) | [6 hours](https://docs.github.com/en/actions/reference/limits) | open |
| GitHub `ubuntu-latest`, private repository | [2 vCPU / 8 GB / 14 GB SSD](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) | [6 hours](https://docs.github.com/en/actions/reference/limits) | open |
| GitHub `ubuntu-slim` | [1 vCPU / 5 GB / 14 GB SSD](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) | [15 minutes](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) | open |
| Claude cloud session | [4 vCPU](https://code.claude.com/docs/en/cloud-environments#resource-limits), [16 GB](https://code.claude.com/docs/en/cloud-environments#resource-limits), [30 GB](https://code.claude.com/docs/en/cloud-environments#resource-limits) | a session pauses when idle | allowed hosts only |
| Copilot on GitHub Actions | a runner, as above | 59 minutes[^1] | setup steps open, then firewall |
| Copilot cloud sandbox | 2 to 8 vCPU, 8 to 32 GB[^2] | not published | firewall |
| AWS Lambda | memory [10 GB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html), only `/tmp` writable | [30 min](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) | open |
| Google Cloud Run | [8 vCPU](https://docs.cloud.google.com/run/quotas), [32 GiB](https://docs.cloud.google.com/run/quotas) | [168 hours](https://docs.cloud.google.com/run/quotas) jobs, [60 minutes](https://docs.cloud.google.com/run/quotas) requests | open |
| Cloudflare Containers | [8 vCPU / 24 GiB / 40 GB](https://developers.cloudflare.com/containers/platform/limits/) | [none fixed](https://developers.cloudflare.com/containers/faq/) | open |

Claude's and Copilot's machines block the hosts of R and its packages until you add them (skill `r-cloud-agents`). Image limits: Lambda [10 GB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html); Cloud Run has no direct limit; Cloudflare's image must fit the instance's disk. Cloudflare containers lose their disk after each pause[^3].

### WebAssembly hosts

| Platform | Memory | CPU or wall time | Size | Verdict | Why |
|:---|:---|:---|:---|:---|:---|
| Cloudflare Workers | [128 MB](https://developers.cloudflare.com/workers/platform/limits/#memory) | [30 s](https://developers.cloudflare.com/workers/platform/limits/#cpu-time), up to [5 min](https://developers.cloudflare.com/workers/platform/limits/#cpu-time) | [64 MiB](https://developers.cloudflare.com/workers/platform/limits/#worker-size) | Works for small sets | Tested on its local platform. Needs the paid plan: the free one allows 10 ms of CPU time |
| Supabase Edge Functions | [256 MB](https://supabase.com/docs/guides/functions/limits) | [2 s](https://supabase.com/docs/guides/functions/limits) | [20 MB](https://supabase.com/docs/guides/functions/limits) | Works for the smallest sets | Tested with its open-source runtime. R before compression is larger than the size limit, and Supabase does not say which size counts. If it does not fit, the function has to load R from storage |
| AWS Lambda, Node | [10 GB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) | [30 min](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) | [250 MB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) | Works | Tested with AWS's image for Node |
| Vercel Functions, Node | [4 GB](https://vercel.com/docs/functions/limitations#memory-size-limits) | [5 min](https://vercel.com/docs/functions/limitations#max-duration) | [250 MB](https://vercel.com/docs/functions/limitations#bundle-size-limits) | Should work | Not tested. The same Node as elsewhere |
| Netlify Functions | [4 GB](https://docs.netlify.com/build/functions/configuration/) | [60 s](https://docs.netlify.com/build/functions/configuration/) | [250 MB](https://docs.netlify.com/build/frameworks/framework-setup-guides/nextjs/legacy-runtime/troubleshooting.md) | Should work | Not tested. The same Node as elsewhere |
| Deno Deploy | [768 MB](https://deno.com/deploy/pricing) |  | [1 GB](https://docs.deno.com/deploy/pricing_and_limits/) | Do not start there | [Deno is joining Cloudflare](https://deno.com/blog/cloudflare), and Deploy shuts down in April 2027 |
| Bunny Edge Scripting | [128 MB](https://bunny.net/docs/scripting/limits) | [30 s](https://bunny.net/docs/scripting/limits) | [10 MB](https://bunny.net/docs/scripting/limits) | No | R alone is larger than the size limit |
| Netlify Edge Functions | [512 MB](https://docs.netlify.com/build/edge-functions/limits/) | [50 ms](https://docs.netlify.com/build/edge-functions/limits/) | [20 MB](https://docs.netlify.com/build/edge-functions/limits/) | No | R needs more CPU time than that to start |
| Fastly Compute | [128 MB](https://docs.fastly.com/products/compute-resource-limits) | [50 ms](https://docs.fastly.com/products/compute-resource-limits) | [100 MB](https://docs.fastly.com/products/compute-resource-limits) | No | R needs more CPU time than that to start |
| Vercel Edge Functions |  |  | [2 MB](https://vercel.com/docs/functions/runtimes/edge#code-size-limit) | No | R alone is larger than the size limit |
| Akamai EdgeWorkers | [4 MB](https://techdocs.akamai.com/edgeworkers/docs/resource-tier-limitations) | [70 ms](https://techdocs.akamai.com/edgeworkers/docs/resource-tier-limitations) | [1 MB](https://techdocs.akamai.com/edgeworkers/docs/limitations) | No | R alone is larger than the size limit |
| CloudFront Functions | [2 MB](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cloudfront-limits.html#limits-functions) |  | [10 KB](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cloudfront-limits.html#limits-functions) | No | R alone is larger than the size limit |

R in WebAssembly has no processes, ports or threads. What runs where is in `packages-by-platform.md`.

## Prices

| What | Price |
|----|----|
| Standard runners, public repositories | free |
| `ubuntu-latest`, private repositories | [0.006 USD/min](https://docs.github.com/en/billing/reference/actions-runner-pricing) |
| `ubuntu-slim`, private repositories | [0.002 USD/min](https://docs.github.com/en/billing/reference/actions-runner-pricing) |
| Copilot cloud sandbox | 0.000024 USD per vCPU-second and 0.000003 per GiB-second[^4] |
| AWS Lambda | [0.0000166667 USD/GB-s](https://aws.amazon.com/lambda/pricing/), and [0.20 USD/1M](https://aws.amazon.com/lambda/pricing/) requests |
| Cloud Run service, request-based billing (the default) | 0.000024 USD per vCPU-second and 0.0000025 per GiB-second while it handles requests[^5], and 0.4 per million requests |
| Cloud Run service with instance-based billing, and jobs | 0.000018 USD per vCPU-second and 0.000002 per GiB-second for the whole life of the instance[^6] |
| Cloudflare Containers | [0.000020 USD/vCPU-second](https://developers.cloudflare.com/containers/platform/pricing/), [0.0000025 USD/GiB-second](https://developers.cloudflare.com/containers/platform/pricing/), on the paid Workers plan |
| Fly Machines, smallest | [2.19 USD/month](https://fly.io/docs/about/pricing/) |

Cloud Run is free each month, per billing account and counted at the prices of us-central1, up to 180,000 vCPU-seconds, 360,000 GiB-seconds and 2,000,000 requests with request-based billing[^7], and up to 240,000 vCPU-seconds and 450,000 GiB-seconds with instance-based billing and jobs[^8]. A job counts at least 1 minute[^9].

Beside it: Cloud Scheduler has 3 jobs free, then 0.1 USD per job per 31 days[^10]. Artifact Registry has 0.5 GiB free, then 0.000136986 USD per GiB-hour, and old images add up[^11]. A bucket has 5 GB-months free in some US regions, us-central1 among them[^12].

"Free" is from GitHub's billing page[^13]. Copilot and Actions compute draw on the same allowance of the account[^14]. Claude cloud sessions need a paid plan[^15] and count toward its usage limits; the machine has no price of its own[^16].

## What the same pipeline took

The template pipeline with a Quarto report, from a bare machine. Agent sessions and container platforms are imitations on GitHub runners with the published limits and network rules. No real Claude or Copilot session and no real container account was used.

| Environment                        | Result | Setup | Run   | Blocked               |
|:-----------------------------------|:-------|:------|:------|:----------------------|
| GitHub ubuntu-24.04-arm            | works  | 4.7 s | 4.6 s |                       |
| GitHub ubuntu-latest               | works  | 6.2 s | 5.4 s |                       |
| AWS Lambda container (2 GB)        | works  | 6.8 s | 5.9 s |                       |
| Claude cloud, R hosts allowed      | works  | 8.0 s | 6.7 s |                       |
| Copilot agent on Actions           | works  | 8.0 s | 7.1 s |                       |
| Cloudflare Container standard-2    | works  | 7.9 s | 7.3 s |                       |
| Cloudflare Container standard-1    | works  | 6.6 s | 12 s  |                       |
| GitHub ubuntu-slim (1 CPU)         | works  | 14 s  | 15 s  |                       |
| Cloudflare Container basic         | works  | 5.1 s | 24 s  |                       |
| Cloud Run default (1 CPU, 512 MiB) | fails  | 7.1 s |       |                       |
| Cloudflare Container lite          | fails  | 7.5 s |       |                       |
| Claude cloud, default network      | fails  | 2.5 s |       | api.r-hub.io, p3m.dev |
| Copilot cloud sandbox, small       | fails  | 2.6 s |       | api.r-hub.io, p3m.dev |
| Alpine container (musl)            | fails  | 2.9 s |       |                       |

Source: measurements `environments/environments.csv`, GitHub Actions, 2026-12-25.

In a container platform, the setup is done once, when the image is built. A single script on `ubuntu-slim`, R included, took 6.2 s.

## Traps

- **Memory, not time, ends small containers.** At the default of Cloud Run the template passed 2 of 7 runs. Source: measurements `environments/environments.csv`, GitHub Actions, 2026-12-25.
- **Lambda** can write only to `/tmp`, so R's project cannot be installed at run time: build it into the image. Lambda runs images as another user[^17].
- **A runner cannot be reached from outside.** Test an API there from a second process of the same job.
- **Images for Cloud Run and Cloudflare are x86-64**[^18][^19]. An Apple Silicon Mac builds arm64 images, and with `--platform linux/amd64` rig's R crashes there. Build them on `ubuntu-latest` or with the build service of the platform.
- **Deno Deploy is shutting down**[^20].

[^1]: Source: <https://docs.github.com/en/copilot/concepts/agents/cloud-agent/about-cloud-agent> (retrieved 2026-12-26; Each Copilot session that runs on GitHub Actions has a maximum execution time of 59 minutes.).

[^2]: Source: <https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes> (retrieved 2026-12-26; Small (default) \| 2 \| 8 GB).

[^3]: Source: <https://developers.cloudflare.com/containers/faq/> (retrieved 2026-12-25; When a Container instance goes to sleep, the next time it starts, it uses a fresh disk from the container image.).

[^4]: Source: <https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes> (retrieved 2026-12-26; vCPU second \| \$0.000024).

[^5]: Source: <https://cloud.google.com/run/pricing> (retrieved 2026-12-26; CPU (per vCPU-second) \| Active time \| \$0.000024).

[^6]: Source: <https://cloud.google.com/run/pricing> (retrieved 2026-12-26; CPU (per vCPU-second) \| \$0.000018).

[^7]: Source: <https://cloud.google.com/run/pricing> (retrieved 2026-12-26; CPU - First 180,000 vCPU-seconds free per month).

[^8]: Source: <https://cloud.google.com/run/pricing> (retrieved 2026-12-26; CPU - First 240,000 vCPU-seconds free per month).

[^9]: Source: <https://cloud.google.com/run/pricing> (retrieved 2026-12-26; Cloud Run jobs are billed at the Instance-based billing rate, for the entire lifetime of any instance started, with a minimum of 1 minute.).

[^10]: Source: <https://cloud.google.com/scheduler/pricing> (retrieved 2026-12-26; Each Google billing account gets 3 jobs per month free.).

[^11]: Source: <https://cloud.google.com/artifact-registry/pricing> (retrieved 2026-12-26; 0.5 gibibyte month and above \$0.000136986 / 1 gibibyte hour).

[^12]: Source: <https://cloud.google.com/storage/pricing> (retrieved 2026-12-26; Cloud Storage Always Free quotas apply to usage in US-WEST1, US-CENTRAL1, and US-EAST1 regions.).

[^13]: Source: <https://docs.github.com/en/billing/concepts/product-billing/github-actions> (retrieved 2026-12-25; Standard GitHub-hosted runners in public repositories.).

[^14]: Source: <https://docs.github.com/en/copilot/concepts/agents/cloud-agent/about-cloud-agent> (retrieved 2026-12-26; cloud and GitHub Actions compute draw on the same monthly GitHub account allowance, separate from AI credits).

[^15]: Source: <https://code.claude.com/docs/en/cloud-environments> (retrieved 2026-12-26; which are available on Pro, Max, Ultra, and Team plans).

[^16]: Source: <https://code.claude.com/docs/en/web-quickstart> (retrieved 2026-12-26; there's no separate charge for the cloud VM).

[^17]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/images-create.html#images-reqs> (retrieved 2026-12-25; defining a default Linux user with least-privileged permissions).

[^18]: Source: <https://developers.cloudflare.com/containers/concepts/architecture/> (retrieved 2026-12-25; Containers should be built for the linux/amd64 architecture).

[^19]: Source: <https://docs.cloud.google.com/run/docs/container-contract> (retrieved 2026-12-25; Cloud Run specifically supports the Linux x86_64 ABI format.).

[^20]: Source: <https://deno.com/blog/cloudflare> (retrieved 2026-12-25; We will provide migration support for paying customers moving to Cloudflare Workers).
