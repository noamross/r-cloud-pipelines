---
name: r-webr
description: "Runs an R function as WebAssembly (webR) inside JavaScript: Node, Deno, Bun, a Cloudflare Worker or a Supabase Edge Function, without an R installation or a container. Use when a JavaScript or TypeScript app or backend needs to call R, when someone wants R in an edge worker or serverless function, asks whether an R package works in webR or WebAssembly, or sees webR hang, run out of memory, 'there is no package called', ERR_WORKER_PATH or a worker over 128 MB. Also covers which R packages are missing or fail in WebAssembly, and what to use instead. Keywords: webR, WebAssembly, wasm, Node, Deno, Bun, Cloudflare Workers, wrangler, Supabase Edge Functions, edge, serverless, JavaScript, repo.r-wasm.org."
argument-hint: "[path to the repository] [goal]"
---

## Environment

- **With a shell and Node:** copy the template, build and test on this computer. The build downloads from `repo.r-wasm.org` and npm. No account is needed until a deploy.
- **claude.ai or no shell:** read the pages, give the user the files and commands, and interpret what they paste back. Do not invent output.

## Find out first

In the repository: the JavaScript runtime (`package.json`, `deno.json`, `wrangler.jsonc`), the R code to be called and every package it uses, what data it reads, whether it starts processes, threads or a server.

Then ask, in one batch: where it must run, how large a request and result are, how often it is called, and for Cloudflare whether there is a paid plan.

## Choose

| Situation | Set up | Page |
|---|---|---|
| A script or job in Node, Deno or Bun; trying a package | the `webr` package from npm | `references/node-deno-bun.md` |
| A function behind a web address in Node or Deno | the template `webr-function` | `references/node-deno-bun.md` |
| A route in a Node server that exists already | `webr/`, `build.sh`, `R/` and `example.R` of the template | `references/node-deno-bun.md`, "In a server that exists already" |
| The same in a Cloudflare Worker | the template, a few packages, the paid plan | `references/edge-workers.md` |
| Supabase or another edge platform | read what fits before writing code | `references/edge-workers.md` |
| Is a package there | | `references/packages-by-platform.md` |
| Another platform; limits and prices | | `references/choosing-where-to-run.md` |

**Do not use webR** for a plumber or Shiny server, Quarto reports, parallel work, much memory or long runs. Use a container (skill `r-containers`, if installed) or GitHub's runners (`r-targets-gha` for a {targets} pipeline, `r-fast-gha` for scripts). If R is installed on the server already, call it instead.

## Steps

1. Check each package: `references/packages-by-platform.md`. Works when each one loads in webR and the needed call returns.
2. Look for what cannot work: other processes (`callr`, `system()`, crew, mirai workers), threads, listening ports, network from R (only httr2 worked, with the npm package in Node and Deno). `tar_make()` becomes `tar_make(callr_function = NULL)`. `terra::writeRaster()` always needs `gdal = "NUM_THREADS=1"`. Works when none is left.
3. Copy the template (the command is in `references/node-deno-bun.md`, heading "The template") and run it unchanged: `npm ci && npm test`. Works when both lines start with `ok`.
4. Put the function in: delete `R/slope.R`, add yours, change `handler.mjs`, `example.R` and `test.mjs`. Files that it reads go into `data/`. Works when `npm test` passes with the user's answers. For a server that exists already, see the row in "Choose".
5. For Cloudflare: check `bundle_mib` in the build output and the memory: `r_memory_mib` of the build output plus what JavaScript needs. Works when both are under the limits in `references/edge-workers.md`, heading "Memory", which says how to add them.
6. Deploy only after the user's yes. Then call the real address and read its logs.

## When something goes wrong

| Symptom | Cause | Page |
|---|---|---|
| `there is no package called` in the build | no WebAssembly build, or the package is named only in a string | `packages-by-platform.md`, `node-deno-bun.md` |
| `writeRaster()` never returns | GDAL waits for threads | `node-deno-bun.md` |
| `unsupported under Emscripten`, `Cannot find R executable`, `Out of memory` from mirai or crew | R tries to start a process | `node-deno-bun.md` |
| `randomPort` or `startDaemonizedServer` not exported | no listening ports | `node-deno-bun.md` |
| `ERR_WORKER_PATH` | the package V8, or h3jsr, which uses it, ends the Node process | `packages-by-platform.md` |
| `No prebuilt JavaScript for:` or `No prebuilt wrapper for signature:` | `example.R` did not reach that code | `edge-workers.md` |
| `Exactly one file in R/ must define answer()` | the example `R/slope.R` is still there, or no file defines `answer()` | `node-deno-bun.md` |
| Node uses very much memory | V8 flags are missing | `node-deno-bun.md` |
| Other errors by their text | | `known-failures.md` |

## Guardrails

- Ask before `npm run deploy` or `wrangler login`: both use the user's account, and the paid plan costs money. A Worker is public and the template has no login: do not put a function over confidential data there without adding one.
- Secrets go into the platform's secret store, never into R files or the bundle.
- Request text reaches R as data in a file, never as code. R's error text stays in the log.
- Nothing was run on a real account of Cloudflare, Deno or Supabase. Local tests do not enforce their limits. Say so; do not promise that a deploy works.

## Other skills

- `r-containers`: R with any package, plumber, Shiny, more memory.
- `r-fast-gha`: R and packages on GitHub's runners.
- `r-targets-gha`: a `{targets}` pipeline in GitHub Actions.
- `targets-performance`: a pipeline that is slow.

## Subagents

| Step | Tier | Effort |
|---|---|---|
| Check which packages have WebAssembly builds | small (haiku) | low |
| Copy the template, put the function in, run the tests | mid (sonnet) | medium |
| Choose between webR and a container | main session | |

## Keeping this skill current

Edit it in its source repository, <https://github.com/noamross/r-cloud-pipelines>. When webR, wrangler or a platform's limits change: the version in the template's `package.json`, the repository URL with its R version, the measurements in `bench/wasm/` and `bench/packages/`, and the values in `data/sources/`.
