# R in Node, Deno and Bun

**When this matters.** A program in JavaScript needs a small piece of R, and you do not want a container or an installation of R. [webR](https://docs.r-wasm.org/webr/latest/) is R compiled to WebAssembly. For Cloudflare and Supabase see `edge-workers.md`.

## What cannot work

R is alone inside the JavaScript process. No setting changes this:

| Not there | So | Instead |
|----|----|----|
| Other processes (`system()`, `callr`, `processx`) | no `tar_make()` with its default, no crew or mirai workers, no `future` sessions | `tar_make(callr_function = NULL)`; loops in one R |
| Threads | a package that starts them hangs or crashes | ask for one thread |
| Listening ports | no plumber or Shiny server | a handler in JavaScript that calls an R function |
| Network from R, mostly | in the bundle R has none; with the npm package httr2 worked in Node and Deno, not in Bun | download in JavaScript, give R a file |
| Quarto, pandoc, TeX | they are separate programs | knitr, litedown |

For any of these, use a container or a runner: with the skill `r-containers` or `r-targets-gha` if installed. Which packages are missing: `packages-by-platform.md`.

## Two ways

| Way | R and packages | Use it for |
|----|----|----|
| Bundle (the template) | built once, with your function; starts without network | a service: the same code runs in a Cloudflare Worker |
| `webr` package from npm | R in a second thread; packages downloaded when the script asks | a script or a job; trying a package |

## The template

Copy it into an empty folder (hidden files included), then build and test:

``` sh
mkdir -p webr-function && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C webr-function --strip-components=3 r-cloud-pipelines-main/templates/webr-function
```

``` sh
cd webr-function && npm ci && npm test   # builds, then asks Node and wrangler dev for answers
# npm start                              # Node, port 8000 or $PORT
```

`npm ci` warns about install scripts that it did not run; this is harmless. The template needs bash, Node 22.19.0 or later (for wrangler) and access to `repo.r-wasm.org`. Deno serves the same build:

``` sh
deno run -A --node-modules-dir=manual --v8-flags=--liftoff-only,--no-wasm-tier-up,--no-wasm-dynamic-tiering server.mjs
```

### Put your function in

1.  Delete `R/slope.R` and write your own file. All files in `R/` are loaded, in the order of their names, and exactly one of them defines `answer()`: with two, the build stops.
2.  Write `package::function()` or `library(package)`. The build finds packages in that form. A package that is named only in a string goes into `WASM_PACKAGES="a b" npm run build`.
3.  Change `handler.mjs` (which parameters are allowed), `example.R` (one call that reaches every package and branch) and the expected answers in `test.mjs`.

For example, with data.table in place of the model:

``` r
# The request is read from a file, so request text is never part of R code.
answer <- function(file) {
  request <- jsonlite::read_json(file)
  d <- data.table::as.data.table(datasets::penguins)
  one <- d[species == request$species, .(n = .N, mass_g = round(mean(body_mass, na.rm = TRUE)))]
  jsonlite::toJSON(c(list(species = request$species), as.list(one), list(label = request$label)), auto_unbox = TRUE)
}
```

A missing package stops the build with `there is no package called 'x'`.

**Data.** The build copies `R/`, `example.R` and a folder `data/`, if there is one, and nothing else. In Node, Deno and the Worker, R reads such a file by its full path, `read.csv("/repo/data/harvest.csv")`. All of `data/` goes into the bundle, so keep only what the function reads there.

Never put text from a request into code that `R.eval()` runs. Keep R's error text out of answers.

### In a server that exists already

Copy the template into a folder of its own in the repository, here `rfun/`, so that its `R/` and `data/` do not mix with yours. Keep `webr/`, `build.sh`, `R/`, `example.R` and `.gitignore`; put your data into `rfun/data/`. In the repository, run `npm install webr@0.6.1`, and `bash rfun/build.sh` before the server starts and after each change to `R/` or `data/`. Then add `rfun/call.mjs`:

``` javascript
import fs from "node:fs";
import { saveMemory, startR } from "./webr/kit.mjs";

saveMemory();
const generated = new URL("webr/generated/", import.meta.url);
const run = (R, code) => {
  const out = R.eval(code);
  if (out.startsWith("ERROR:")) throw new Error(out);
  return out;
};
let ready;
const start = async () => {
  const R = await startR((name) => fs.promises.readFile(new URL(name, generated)));
  run(R, 'invisible(lapply(list.files("/repo/R", full.names = TRUE), source))');
  return R;
};

export async function callR(input) {
  try {
    const R = await (ready ??= start());
    // Request values go in a file, never into code. No await until R has read it.
    R.Module.FS.writeFile("/tmp/request.json", JSON.stringify(input));
    return { status: 200, body: run(R, 'cat(answer("/tmp/request.json"))') };
  } catch (error) {
    ready = undefined; // the next call starts a new R
    console.error(error);
    return { status: 500, body: "R failed\n" };
  }
}
```

In your route, check the input first, as `handler.mjs` of the template does, then send `status` and `body` of `await callR(input)`. In Express: `const { status, body } = await callR(input); res.status(status).type(status === 200 ? "json" : "text").send(body);`.

## A script with the npm package

`npm install webr@0.6.1`, then `run.mjs`:

``` javascript
import { WebR } from "webr";

const webR = new WebR({ interactive: false });
await webR.init();
await webR.installPackages(["data.table"], { quiet: true });
console.log(await webR.evalRString(`
  d <- data.table::as.data.table(mtcars)
  paste(d[, round(mean(mpg), 1), by = cyl][order(cyl)]$V1, collapse = " ")
`));
await webR.close();
```

``` sh
node --liftoff-only --no-wasm-tier-up --no-wasm-dynamic-tiering run.mjs
# deno run -A --node-modules-dir=manual --v8-flags=--liftoff-only,--no-wasm-tier-up,--no-wasm-dynamic-tiering run.mjs
# bun run run.mjs
```

## Code that needs a change

{targets} starts a second R by default. There is none:

``` r
targets::tar_make(callr_function = NULL)
```

terra and GDAL wait for threads that never start, and `writeRaster()` does not return. Always set this option. Do not test without it: a tiny raster may be written all the same.

``` r
terra::writeRaster(r, f, gdal = "NUM_THREADS=1")
```

Files: R sees a file system of its own, in memory. JavaScript writes into it with `webR.FS.writeFile()` (npm package) or `R.Module.FS.writeFile()` (bundle).

## Which fast functions stay fast

The common replacements for slow code also pay in webR: all 17 that ran there were at least 1.5 times faster (base R, `collapse`, `data.table`, `purrr::list_rbind()`). Measured in Node on one computer; compare which function wins, not the times.

- `Rfast`, `qs2` and `arrow` are not in webR's package repository. Use `collapse` or base R for matrices and `saveRDS()` for objects.
- Parquet: to select columns, `nanoparquet` was faster than duckdb (64 ms against 208 ms). To read a filtered part of a sorted file, duckdb was faster (50 ms against 241 ms).
- Grouped lag: use `DT[, l := shift(x), by = g]`, which keeps the order of the rows. (`DT[, shift(x), by = g]` returns them in the order of the groups.) With 2,000,000 rows `collapse::flag()` took 3.3 times as long as `shift()` by group; with 1,000 rows `flag()` was 11 times faster.

These methods were at least 5 times further from the fastest one in webR than on other platforms, and more than 50 ms behind it:

| Method | Task | Times the fastest in webR | Elsewhere | Fastest in webR |
|:---|:---|:---|:---|:---|
| `collapse_flag` | lag_ungrouped | 34x | 1.3x | `DT_shift` |
| `fixest::feols.fit()` | dense, 30,000 rows x 200 columns | 483x | 25x | `RcppEigen::fastLmPure(method = 2)` |
| `for loop` | exponential smoothing | 41x | 2.5x | `stats::filter(method = "recursive")` |
| `duckdb: read_csv() in SQL, up to 4 threads` | read 2 of the 6 columns | 147x | 12x | `nanoparquet::read_parquet() of a parquet copy` |
| `base_apply` | matrix_colVar | 64x | 5.7x | `collapse` |
| `fixest::feglm.fit()` | logistic, 300,000 rows x 20 columns | 41x | 5.1x | `speedglm::speedglm.wfit()` |
| `base_tapply` | grouped_quantile90_int_many | 6,170x | 804x | `collapse_fnth_GRP` |
| `rowsum_tabulate` | group mean, 1e+06 rows, 100000 groups | 86x | 14x | `collapse_fmean_GRP` |
| `Reduce_rbind` | rbind 5 dfs x 1e+06 rows | 151x | 26x | `collapse_rowbind` |
| `split_lapply` | group mean, 1e+06 rows, 100000 groups | 288x | 50x | `collapse_fmean_GRP` |
| `do_call_rbind` | rbind 5 dfs x 1e+06 rows | 81x | 15x | `collapse_rowbind` |
| `tapply` | group mean, 1e+06 rows, 10 groups | 58x | 11x | `collapse_fmean_1thread` |

Names are those of the scripts in `bench/`; each method is shown with its worst task.

## V8 flags save memory, not time

Without the flags, V8 compiles R a second time in the background. With the flags, the process took 49% to 62% less memory with the bundle and 28% to 36% less with the npm package. R started in about the same time. The first dplyr call took 1.5x to 1.6x as long with the npm package, and 1.0x to 1.2x with the bundle. Bun has another engine and does not need the flags.

| Runtime | Way    | Flags | Memory | R starts | First dplyr call |
|:--------|:-------|:------|:-------|:---------|:-----------------|
| Node 24 | bundle | yes   | 230 MB | 0.8 s    | 2.2 s            |
| Node 24 | bundle | no    | 447 MB | 1.0 s    | 2.1 s            |
| Node 24 | npm    | yes   | 357 MB | 6.0 s    | 2.2 s            |
| Node 24 | npm    | no    | 562 MB | 6.0 s    | 1.4 s            |
| Deno 2  | bundle | yes   | 234 MB | 1.1 s    | 3.7 s            |
| Deno 2  | bundle | no    | 612 MB | 1.3 s    | 3.1 s            |
| Deno 2  | npm    | yes   | 391 MB | 8.4 s    | 3.6 s            |
| Deno 2  | npm    | no    | 542 MB | 7.5 s    | 2.3 s            |

Source: measurements `wasm/js_runtimes.csv`, GitHub Actions, 2026-12-25. Containers with 2 CPUs and 1 GB. Memory is that of the whole process.

In a long-running server that computes much, measure without the flags too, if the machine has the memory. `saveMemory()` in `webr/kit.mjs` sets them from inside Node, before R starts. `npm start` passes them on the command line.

## Time and memory

| Runtime           | Way    | R starts | dplyr, first call | Later calls | Memory |
|:------------------|:-------|:---------|:------------------|:------------|:-------|
| Node 24           | bundle | 0.6 s    | 2.5 s             | 13 ms       | 230 MB |
| Node 24           | npm    | 0.7 s    | 7.5 s             | 15 ms       | 357 MB |
| Deno 2            | bundle | 0.8 s    | 4.0 s             | 22 ms       | 234 MB |
| Deno 2            | npm    | 1.0 s    | 11 s              | 21 ms       | 391 MB |
| Bun 1             | bundle | 0.5 s    | 1.7 s             | 11 ms       | 242 MB |
| Bun 1             | npm    | 0.6 s    | 4.6 s             | 15 ms       | 478 MB |
| AWS Lambda, 1 CPU | bundle | 1.2 s    | 2.2 s             | 14 ms       | 236 MB |

Source: measurements `wasm/js_runtimes.csv`, GitHub Actions, 2026-12-25. Containers with 2 CPUs and 1 GB, Node and Deno with the flags. For npm the first call includes the download of the packages. Lambda was tried in AWS's image for Node with the memory that gives one CPU[^1], not on an AWS account.

Start R once and keep it: the template's handler holds it for later requests and starts a new one after a failure. Requests to one R run one after another. For more at once, run more processes.

Deno itself has an end date: its makers stop its development after another year.[^2] Take Node or Bun for something new.

## Traps

- V8 and h3jsr, which uses it, end the Node process: `ERR_WORKER_PATH`. h3r loaded and returned a cell index in one call.
- A package can load and still fail at a call. Call what you need, in webR, before you build on it.
- The build takes the newest package versions from `repo.r-wasm.org`. `rproj.lock` and `renv.lock` play no part.
- `webr/.cache/` keeps the downloads. Delete it to update.
- Bun was tried with the npm way and the server of the template, not with `npm test`.

[^1]: Source: <https://docs.aws.amazon.com/lambda/latest/dg/gettingstarted-limits.html> (retrieved 2026-12-25; At 1,769 MB, a function has the equivalent of one vCPU.).

[^2]: Source: <https://deno.com/blog/cloudflare> (retrieved 2026-12-25; After that year we will end our development of the Deno runtime.).
