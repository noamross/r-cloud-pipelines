# Compiled code

**When this matters.** A profile shows a loop in R in which each step needs the step before, or which works on one value at a time, and no function does the whole job.

## Choose

Try these first: a function that exists (`fast-functions.md`) and vectorized code (`vectorization.md`). If the loop is still the slow part:

| The loop works on | Use | Because |
|----|----|----|
| many small strings | `stringi` first (nothing to compile), then `Rcpp` | `cpp11` took longer: its classes for single strings cost the time |
| numbers and logicals only, no missing values, a Fortran compiler is there | `quickr` | the source is R[^1]; returns one vector or array |
| lists, data frames, factors, vectors in shared memory | `cpp11` | a write to an argument does not compile[^2]; `writable` can still write to a column or list element (below) |
| the same, and you want more helpers and examples | `Rcpp` | but it can write to its input[^3] |
| linear algebra, or code in Rust (neither tested here) | `RcppArmadillo` or `RcppEigen` for the first[^4], `rextendr` for the second[^5] |  |

**When compiling pays.** Against the best plain R no task below pays back in one call: a call saves at most 343 ms, and the first compilation takes 844 ms to 1.3 s. Against the loop in R a call saves 72 ms to 1.1 s. Compile when the loop takes longer than that in all calls of a session (on Windows and on an Intel Mac compiling took twice as long or more), or put the function into a package, so that later sessions only load it.

## How much it gains

| task                     | loop in R | passes | best plain R | Rcpp  | cpp11  | quickr |
|:-------------------------|:----------|:-------|:-------------|:------|:-------|:-------|
| events, 10 per person    | 77 ms     | 29 ms  | 32 ms        | 2 ms  | 2 ms   | 1 ms   |
| events, 1,000 per person | 73 ms     | 1.4 s  | 32 ms        | 2 ms  | 2 ms   | 1 ms   |
| time warping             | 1.1 s     | \-     | 128 ms       | 16 ms | 18 ms  | 6 ms   |
| epidemics                | 107 ms    | \-     | 8 ms         | 11 ms | 11 ms  | 13 ms  |
| pairs                    | 363 ms    | \-     | 359 ms       | 15 ms | 15 ms  | 68 ms  |
| strings                  | 999 ms    | \-     | 234 ms       | 64 ms | 579 ms | \-     |

Source: benchmark results `compiled/loops.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). One thread. Compiling is not included. All methods gave the same result. Data: 1,000,000 events; two series of 2,000 values; 2,000 runs of 300 days; 100 answers of each person; strings such as `a=1;b=2`.

- The loop in R reads single values into local variables and compares them with `!=`; for time warping it keeps two columns. For the events, the best plain R looks up the next event to keep with `findInterval()` and jumps for all persons at once. Passes with `collapse::ffirst()`, one per kept event, were slower than the loop with many events per person (1.4 s against 73 ms).
- A loop over time that is vectorized over many runs (epidemics) needs no compiled code. Its uniform numbers were drawn in R before the loop.
- `declare(parallel())` asks `quickr` for OpenMP[^6]. With up to 4 threads the pairs took 1.1x the time of one thread, and there was no message either way. On macOS it can compile without OpenMP: measure before you rely on it.

## Time to have a function ready

| way | first time | again, same session | new session | new session, kept cache |
|:---|:---|:---|:---|:---|
| `cppFunction()` | 1.3 s | 2 ms | 1.2 s | 36 ms |
| `cpp_function()` | 902 ms | 749 ms | 892 ms | no cache |
| `quick()` | 844 ms | 693 ms | 830 ms | no cache |
| `a package` | 2.6 s | 26 µs | 37 ms | 36 ms |

Source: benchmark results `compiled/compile.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). One function that sums a vector. The package was installed once; later sessions only load it.

## Where the code lives, in a pipeline with workers

Do not compile at the top of `_targets.R`: the targets ran without workers, but on a crew worker they stopped with `NULL value passed as symbol address`. The compiled function holds a memory address[^7]. Two ways that work:

**A function that compiles itself.** The C++ is part of the function, so a change makes its targets run again[^8]. Each new worker compiles once.

``` r
total <- function(x) {  # in R/, read with tar_source()
  f <- Rcpp::cppFunction("double f(NumericVector x) {
    double s = 0; for (R_xlen_t i = 0; i < x.size(); i++) s += x[i];
    return s; }")  # compiles once in each R session
  f(x)
}
```

With a file of C++ and a cache folder that lasts[^9], a later worker does not compile again. Name the folder after the content of the file, because `sourceCpp()` compares file times only[^10]. With one folder for all versions, a changed file with an older time (from an archive, a synced folder) ran the old code, and {targets} kept that result. List headers of your own in the same file target: a change in a header that is not listed is not noticed. Two workers that compiled into one empty folder at the same time sometimes failed (`unable to load shared object`), so one target compiles first:

``` cpp
#include <Rcpp.h>  // the file src/total.cpp
// [[Rcpp::export]]
double total(Rcpp::NumericVector x) { double s = 0; for (double v : x) s += v; return s; }
```

``` r
library(targets)
compiled <- function(files) {  # one cache folder for each content of the files; gitignore cpp_cache/
  env <- new.env()
  Rcpp::sourceCpp(files[1], env = env, cacheDir = file.path("cpp_cache", rlang::hash(tools::md5sum(files))))
  env
}
sum_file <- function(x, files) compiled(files)$total(x)
list(
  tar_target(total_cpp, "src/total.cpp", format = "file"),  # and your own headers: c("src/total.cpp", "src/own.h")
  tar_target(total_ready, { compiled(total_cpp); total_cpp }, format = "file", cue = tar_cue("always")),
  tar_target(x, as.numeric(1:1000)),
  tar_target(sum_x, sum_file(x, total_ready))
)
```

**A package**, installed before the run (`R CMD INSTALL --preclean mypkg`). No worker compiles. {targets} does not see compiled code, also not with `tar_option_set(imports = )`[^11]. With only the sources as a file target, a forgotten install runs the targets with the old code and keeps that result, so stop the pipeline instead. This check goes by file times too: install again after you unpack or sync the sources. Do not install from a target: a worker that has loaded the package keeps the old version.

``` r
library(targets)
src <- list.files("mypkg/src", "[.](c|cc|cpp|h|hpp|f90)$", full.names = TRUE)
stopifnot("install mypkg first" = max(file.mtime(src)) <= file.mtime(system.file("DESCRIPTION", package = "mypkg")))
tar_option_set(packages = "mypkg", imports = "mypkg")
list(
  tar_target(mypkg_src, src, format = "file"),
  tar_target(x, as.numeric(1:1000)),
  tar_target(sum_x, { mypkg_src; mypkg::total(x) })
)
```

`quickr::quick()` inside the function of a target works too, but it compiles at every call of that function. A package can hold `quick()` functions[^12] (not tested here).

| way | on a worker | runs again after a code change | worker compiles in the next run |
|:---|:---|:---|:---|
| `Rcpp::cppFunction() at the top of _targets.R` | **no** | **no** | \- |
| `quickr::quick() at the top of _targets.R` | **no** | **no** | \- |
| `a function that calls cppFunction() itself` | yes | yes | the first |
| `code in a file target, sourceCpp() with a cache folder` | yes | yes, but **with the old code** if the file has an older time | none |
| `code in a file target, sourceCpp() with a cache folder per content` | yes | yes | none |
| `a package` | yes | **no** | none |
| `a package, tar_option_set(imports = )` | yes | **no** | none |
| `a package, its src/ folder as a file target` | yes | yes | none |
| `quickr::quick() inside the function` | yes | yes | both |

Source: benchmark results `compiled/targets.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). Two targets that call one function, one crew worker.

## Vectors in shared memory (mori, mizu)

**Warning: a compiled function can change data that every process reads, without an error.** Rcpp may write to its input[^13], also through `const NumericVector&`. In `cpp11`, `writable::doubles v(x["a"])` on a column, or on a list element, does not copy. Copy in two steps:

``` cpp
// A copy of a column or of a list element takes two steps. One step writes into the caller's data.
double first_to_42(cpp11::data_frame d) {
  cpp11::doubles column(d["a"]);
  cpp11::writable::doubles copy(column);
  copy[0] = 42; return copy[0];
}
```

| function reads | mori, sharer | mori, worker | mizu, worker |
|:---|:---|:---|:---|
| `Rcpp, NumericVector` | no copy | no copy | no copy |
| `cpp11, doubles` | no copy | no copy | no copy |
| `cpp11, doubles read through REAL_RO()` | no copy | no copy | no copy |
| `quickr` | copied, 153 MB | copied, 153 MB | copied, 153 MB |

| function writes to its argument | ordinary vector | mori, sharer | mori, worker | mizu, worker |
|:---|:---|:---|:---|:---|
| `Rcpp, NumericVector` | **changed the argument** | **changed the shared data** | **crashed** | **changed the argument** |
| `Rcpp, const NumericVector& and then NumericVector y = x` | **changed the argument** | **changed the shared data** | **crashed** | **changed the argument** |
| `Rcpp, NumericVector y = Rcpp::clone(x)` | copied | copied | copied | copied |
| `Rcpp, const double* p = REAL_RO(x)` | does not compile | does not compile | does not compile | does not compile |
| `cpp11, doubles` | does not compile | does not compile | does not compile | does not compile |
| `cpp11, writable::doubles` | copied | copied | copied | copied |
| `cpp11, writable::doubles v(x["a"]) of a data_frame` | **changed the argument** | **changed the argument** | **changed the argument** | **changed the argument** |
| `cpp11, doubles r(x["a"]) first, then writable::doubles v(r)` | copied | copied | copied | copied |
| `quickr, returns x` | **changed the argument** | **changed the argument** | **changed the argument** | **changed the argument** |
| `quickr, y <- x and then changes y` | copied | copied | copied | copied |
| `quickr, returns one value of x` | does not compile | does not compile | does not compile | does not compile |

Source: benchmark results `compiled/shared.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). A vector of 153 MB.

- `mori` maps the data read-only in a worker[^14], so a write crashes it. The process that shared them can write.
- `quickr` asks for a writable pointer, and `mori` then copies the vector in the worker[^15]. Give it only the part that it needs, `x[i]`.
- `mizu_map()` gives its tasks one copy of a constant argument: when the first task wrote to it with `Rcpp`, the second was handed the changed value.
- Safe: `Rcpp::clone()` before a write; `const double* p = REAL_RO(x)` to read; `cpp11::writable::doubles` as the type of the argument, or the two steps above; in `quickr`, `y <- x` and then change `y`.

## Traps

- **`quickr` 0.3.0 can change the caller's vector** when a function assigns elements of an argument (`x[i] <- ...`) and returns it; when it does not return it, the function does not compile. Assign to a new name first. The development version says that this is repaired[^16], so the next release should not have it (not tested here).
- **Missing values.** With a missing day the compiled event loops returned an answer where the loop in R stops. The C++ and `quickr` loops for the pairs counted two missing answers as equal. For time warping the C++ loops returned `NA`. `quickr` returned `1e300` on arm64 and `NA` on x86-64 ([results of eight platforms](https://github.com/noamross/r-cloud-pipelines/tree/bench-results/runs/2027-01-01-193923-1baf7da)). The C++ parsers stop on a missing string, and the code with `stringi` returns an empty one for it. `quickr` does not support missing values[^17]: check with `stopifnot(!anyNA(x))` before the call.
- **Integer and double.** `cpp11` and `quickr` stop on the wrong type. `Rcpp` converts, which copies the vector[^18].
- In long C++ loops call `Rcpp::checkUserInterrupt()` or `cpp11::check_user_interrupt()` (not tested here). **Compilers.** A C file compiled on GitHub's Ubuntu runners and in sessions of Claude and Copilot. It did not in the tested containers of AWS Lambda and Cloudflare (skill `r-containers`, if installed). `quickr` also needs Fortran[^19], which `ubuntu-slim` does not have. Not tested: Fortran in agents' sessions, compilers on macOS and Windows runners, and Windows.

[^1]: Source: <https://github.com/cran/quickr/blob/0.3.0/README.md#L135-L139> (retrieved 2027-01-01; The return value must be an atomic array (e.g., not a list)).

[^2]: Source: <https://github.com/r-lib/cpp11/blob/7d0e4ac1127905fde7fbe8f41ba7344e2ddd1679/vignettes/FAQ.Rmd#L312> (retrieved 2027-01-01; `cpp11::writable` classes always copy their data when constructed.).

[^3]: Source: <https://github.com/r-lib/cpp11/blob/7d0e4ac1127905fde7fbe8f41ba7344e2ddd1679/vignettes/motivations.Rmd#L100> (retrieved 2027-01-01; Rcpp uses copy-by-reference by default (even if you pass a Rcpp vector class by value).).

[^4]: Source: <https://crandb.r-pkg.org/RcppArmadillo> (retrieved 2027-01-01; 'Armadillo' is a templated C++ linear algebra library).

[^5]: Source: <https://crandb.r-pkg.org/rextendr> (retrieved 2027-01-01; powered by the 'Rust' programming language using the).

[^6]: Source: <https://github.com/t-kalinowski/quickr/blob/2e2c648b15bf2242a60cecb17327ad417c8033e3/README.md#L557> (retrieved 2027-01-01; Use `declare(parallel())` to annotate the next `for` loop or `sapply()`).

[^7]: Source: <https://github.com/RcppCore/Rcpp/blob/60c96a2dd10ae3e243ee0cd6064b564b2a23f2b0/R/Attributes.R#L678> (retrieved 2027-01-01; body\[\[2L\]\] \<- getNativeSymbolInfo(symbol, dll)\$address).

[^8]: Source: <https://github.com/ropensci-books/targets/blob/f490fb625d341f64ab3322c31dd03d6cfeda5f3a/functions.qmd#L183> (retrieved 2027-01-01; functions created by `Rcpp::cppFunction()` do not show the state of the underlying C++ code.).

[^9]: Source: <https://github.com/RcppCore/Rcpp/blob/60c96a2dd10ae3e243ee0cd6064b564b2a23f2b0/R/Attributes.R#L27> (retrieved 2027-01-01; cacheDir = getOption("rcpp.cache.dir", tempdir()),).

[^10]: Source: <https://github.com/RcppCore/Rcpp/blob/60c96a2dd10ae3e243ee0cd6064b564b2a23f2b0/src/attributes.cpp#L3265-L3269> (retrieved 2027-01-01; if (FileInfo(cppSourcePath\_).lastModified() \>).

[^11]: Source: <https://github.com/ropensci/targets/blob/56317c894ba7fdda6866251f758a774a1c89c7f8/R/tar_option_set.R#L56-L57> (retrieved 2027-01-01; It not account for low-level compiled code).

[^12]: Source: <https://github.com/t-kalinowski/quickr/blob/2e2c648b15bf2242a60cecb17327ad417c8033e3/R/compile-package.R#L1-L6> (retrieved 2027-01-01; This will compile all `quick()` functions in an R package, and).

[^13]: Source: <https://github.com/RcppCore/Rcpp/blob/60c96a2dd10ae3e243ee0cd6064b564b2a23f2b0/src/barrier.cpp#L78-L81> (retrieved 2027-01-01; return const_cast\<void\*\>(DATAPTR_RO(x));).

[^14]: Source: <https://github.com/shikokuchuo/mori/blob/bb3cd2a814858a672385c9ae351c4c759ff7058f/README.md#L199> (retrieved 2027-01-01; Consumers map the shared data read-only. This prevents corruption of the).

[^15]: Source: <https://github.com/shikokuchuo/mori/blob/bb3cd2a814858a672385c9ae351c4c759ff7058f/src/altrep.c#L719-L722> (retrieved 2027-01-01; memcpy(p, v-\>data, (size_t) n \* mori_sizeof_elt(type));).

[^16]: Source: <https://github.com/t-kalinowski/quickr/blob/main/NEWS.md> (retrieved 2027-01-01; Subscript replacement (`x[i] <- value`) now preserves the caller's input array and other arguments that share it.).

[^17]: Source: <https://github.com/t-kalinowski/quickr/blob/2e2c648b15bf2242a60cecb17327ad417c8033e3/vignettes/quickr-semantics.Rmd#L341> (retrieved 2027-01-01; `NA` values are not supported, in inputs or as literals.).

[^18]: Source: <https://github.com/RcppCore/Rcpp/blob/60c96a2dd10ae3e243ee0cd6064b564b2a23f2b0/inst/include/Rcpp/r_cast.h#L66> (retrieved 2027-01-01; return Rf_coerceVector(x, RTYPE);).

[^19]: Source: <https://github.com/t-kalinowski/quickr/blob/2e2c648b15bf2242a60cecb17327ad417c8033e3/README.md#L643-L660> (retrieved 2027-01-01; You will also need a C and Fortran compiler, preferably the same ones).
