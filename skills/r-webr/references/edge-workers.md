# R in edge workers

**When this matters.** A function close to the visitor calls R, with no server of yours. The code is bundled with R and the packages, because a Worker cannot download or compile WebAssembly.[^1] The limits of WebAssembly in `node-deno-bun.md` hold here too.

**Nothing here ran on a real account** of Cloudflare, Deno or Supabase. Cloudflare's Worker ran in `wrangler dev`, Supabase's function in its open-source runtime. Say so when you report to the user.

## Cloudflare Workers

Use the template (`node-deno-bun.md` has the copy command and how to put your function in). Then:

``` sh
npm run dev       # the Worker on your computer
# npm run deploy  # needs `npx wrangler login` once and a paid plan; ask the user first
```

It needs the paid plan: the free plan allows 10 ms of CPU time for a request[^2], and starting R takes about 0.7 s. The paid plan costs at least 5 USD a month[^3], and more for much use. The template sets a limit of CPU time for a request, `cpu_ms`, in `wrangler.jsonc`.

A deployed Worker is public, and the template has no login: anyone who knows the address can call it, on the user's bill.

### Memory

R and JavaScript together have 128 MB[^4], and the bundle may have 64 MiB[^5]. So use few packages. A Worker over the memory limit is replaced after its running requests[^6], and the next request starts R again.

| Packages | Fits | Memory | Bundle | R starts | First call | Later calls |
|:---|:---|:---|:---|:---|:---|:---|
| jsonlite | yes | 92 MB | 24 MiB | 0.9 s | 0.1 s | 19 ms |
| mirai (only loaded) | yes | 92 MB | 24 MiB | 1.2 s | 0.3 s | 17 ms |
| R alone | yes | 102 MB | 23 MiB | 0.7 s | 43 ms | 14 ms |
| data.table | yes | 103 MB | 24 MiB | 0.7 s | 0.6 s | 22 ms |
| nanoparquet | yes | 108 MB | 26 MiB | 0.7 s | 0.1 s | 39 ms |
| s2 | yes | 116 MB | 32 MiB | 0.8 s | 1.0 s | 16 ms |
| dplyr | yes | 120 MB | 27 MiB | 0.9 s | 2.4 s | 18 ms |
| shiny (only loaded) | no: memory | 143 MB | 50 MiB | 0.8 s | 2.0 s | 8 ms |
| targets | no: memory | 143 MB | 37 MiB | 0.7 s | 3.2 s | 0.1 s |
| leaflet | no: memory and size | 150 MB | 132 MiB | 0.8 s | 1.2 s | 11 ms |
| sf | no: memory and size | 153 MB | 68 MiB | 0.7 s | 2.1 s | 10 ms |
| readr with tidyr | no: memory and size | 157 MB | 65 MiB | 0.8 s | 3.4 s | 23 ms |
| ggplot2 | no: memory | 159 MB | 29 MiB | 1.0 s | 3.2 s | 0.4 s |
| duckdb | no: memory | 175 MB | 61 MiB | 0.7 s | 2.2 s | 64 ms |
| terra | no: memory | 176 MB | 62 MiB | 0.7 s | 20 s | 87 ms |
| plumber | no: memory and size | 213 MB | 71 MiB | 0.8 s | 2.0 s | 25 ms |
| stars | no: memory and size | 216 MB | 72 MiB | 0.9 s | 3.2 s | 0.3 s |

Source: measurements `wasm/workers.csv`, GitHub Actions, 2026-12-25. Cloudflare's local platform, which does not enforce the limits. Memory is that of R and JavaScript after one small task with the package. A set that comes close needs a test on a real account.

- R's memory grows in large steps, so a few more objects can add much, and small differences in the table say nothing about the packages.
- Data counts too: the request, the result and what R keeps between requests.
- Your own function: the build prints `r_memory_mib`, R's memory after one run of `example.R`. Add what JavaScript needs, 31 to 100 MiB in the table above. The sum must stay under 122 MiB, which is the limit. Both can grow with use.
- Size of your own bundle: the build prints `bundle_mib`, and `npx wrangler deploy --dry-run` the upload.
- The template does not report the memory of a running Worker. In the source repository, `check/wasm/worker.mjs` answers `GET /memory` with R's part, and `check/wasm/heap.mjs` reads the JavaScript part from `wrangler dev`.

One try with a model: `mgcv::gam` on 200 rows.[^7] After the start, R had 95.8 MiB and JavaScript 35.3 MiB.[^8] After 500 requests, they had 115 and 29.2 MiB.[^9] Both sums are over the limit. Fitting the model before the build saved no memory.

### What the template does about memory

| Measure | Where |
|----|----|
| Help pages, tests and docs of packages are left out of the bundle | `webr/build.mjs` |
| R's files are handed to its file system without a second copy | `webr/host.mjs` |
| One started R serves all requests of the isolate | `handler.mjs` |
| In Node and Deno only: V8 compiles R once, not twice | `saveMemory()`, `server.mjs` |

### Rules for the handler

- Check each parameter against a list or a length.
- Give R request text as data in a file, never as code.
- No `await` between writing that file and the R call: requests share the file.
- Start R at the first request, not in the global scope, which has 1 s.[^10]
- Workers have no threads.[^11]

## Supabase Edge Functions

Not in the template. A hosted function has 256 MB of memory[^12], 2 s of CPU time[^13] and 20 MB of code[^14]. R alone is a bundle of 23 MiB before compression, and Supabase's page does not say which size counts. If it does not fit, the function has to load R from storage first. Neither was tried.

In the local runtime with the memory and CPU limits, these ran: nanoparquet, R alone, data.table, mirai (only loaded), jsonlite. These exceeded the limits: dplyr, sf, readr with tidyr, ggplot2, httr2, terra, stars, s2, targets, duckdb, shiny (only loaded), plumber, leaflet. s2 ran in an earlier test, so it is at the limit. Source: measurements `wasm/js_runtimes.csv`, GitHub Actions, 2026-12-25. The code is in [`check/wasm/supabase/`](https://github.com/noamross/r-cloud-pipelines/tree/main/check/wasm/supabase).

## Other platforms

| Platform | Verdict | Size limit | Why |
|:---|:---|:---|:---|
| AWS Lambda, Node | Works | [250 MB](https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html) | Tested with AWS's image for Node |
| Vercel Functions, Node | Should work | [250 MB](https://vercel.com/docs/functions/limitations#bundle-size-limits) | Not tested. The same Node as elsewhere |
| Netlify Functions | Should work | [250 MB](https://docs.netlify.com/build/frameworks/framework-setup-guides/nextjs/legacy-runtime/troubleshooting.md) | Not tested. The same Node as elsewhere |

Limits as published on 2026-12-25. "Should work" means not tested.

- **Do not start on Deno Deploy:** it shuts down in April 2027.[^15]
- **R does not run on** Bunny Edge Scripting, Netlify Edge Functions, Fastly Compute, Vercel Edge Functions, Akamai EdgeWorkers, CloudFront Functions: it is too large, or needs more CPU time to start than they allow.

Prices and time limits: `choosing-where-to-run.md`.

## When not to use an edge worker

A plot-heavy or spatial package set, a model that needs more memory than above, anything that runs for minutes, plumber or Shiny: use a container (skill `r-containers`, if installed) or a runner (skill `r-targets-gha` for a pipeline, `r-fast-gha` for a script).

## Traps

- `wrangler dev` passes although the deployed Worker may not: it does not enforce memory or CPU limits.
- What `example.R` does not reach may be missing in the Worker only. It fails with `No prebuilt JavaScript for:` or `No prebuilt wrapper for signature:`.
- R has no network in a Worker. Fetch in JavaScript.
- `webr::eval_js()` is not available in the bundle.

[^1]: Source: <https://developers.cloudflare.com/workers/runtime-apis/webassembly/> (retrieved 2026-12-25; only supports pre-compiled modules).

[^2]: Source: <https://developers.cloudflare.com/workers/platform/limits/#cpu-time> (retrieved 2026-12-25; CPU time per HTTP request \| 10 ms \| 5 min (default: 30 seconds)).

[^3]: Source: <https://developers.cloudflare.com/workers/platform/pricing/> (retrieved 2026-12-26; minimum charge of \$5 USD per month for an account).

[^4]: Source: <https://developers.cloudflare.com/workers/platform/limits/#memory> (retrieved 2026-12-25; Memory per isolate \| 128 MB).

[^5]: Source: <https://developers.cloudflare.com/workers/platform/limits/#worker-size> (retrieved 2026-12-25; Worker size (uncompressed) \| 64 MiB \| 64 MiB).

[^6]: Source: <https://developers.cloudflare.com/workers/platform/limits/#memory> (retrieved 2026-12-26; the Workers runtime lets in-flight requests complete and creates a new isolate for subsequent requests).

[^7]: Source: one computer, macOS, wrangler dev (retrieved 2026-12-26; one try: mgcv::gam fitted on a CSV file of 200 rows in the template's Worker, wrangler dev, Mac).

[^8]: Source: one computer, macOS, wrangler dev (retrieved 2026-12-26; one try: mgcv::gam fitted on a CSV file of 200 rows in the template's Worker, wrangler dev, Mac).

[^9]: Source: one computer, macOS, wrangler dev (retrieved 2026-12-26; one try: mgcv::gam fitted on a CSV file of 200 rows in the template's Worker, wrangler dev, Mac).

[^10]: Source: <https://developers.cloudflare.com/workers/platform/limits/#worker-startup-time> (retrieved 2026-12-25; A Worker must parse and execute its global scope (top-level code outside of handlers) within 1 second.).

[^11]: Source: <https://developers.cloudflare.com/workers/runtime-apis/webassembly/> (retrieved 2026-12-25; Threading is not possible in Workers. Each Worker runs in a single thread).

[^12]: Source: <https://supabase.com/docs/guides/functions/limits> (retrieved 2026-12-25; Maximum memory \| 256MB).

[^13]: Source: <https://supabase.com/docs/guides/functions/limits> (retrieved 2026-12-25; Maximum CPU time \| 2s ... The amount of actual time spent on the CPU per worker.).

[^14]: Source: <https://supabase.com/docs/guides/functions/limits> (retrieved 2026-12-25; Maximum function size \| 20MB bundled locally with the CLI, or 5MB bundled server-side).

[^15]: Source: <https://docs.deno.com/deploy/> (retrieved 2026-12-25; Deno Deploy will be sunset in April 2027).
