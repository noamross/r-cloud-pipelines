# Compiled code

**When this matters.** A profile shows a loop in R in which each step needs the step before, or which works on one value at a time, and no function does the whole job.

## Choose

Try these first: a function that exists (`fast-functions.md`) and vectorized code (`vectorization.md`). If the loop is still the slow part:

| The loop works on | Use | Because |
|----|----|----|
| numbers and logicals only, no missing values, a Fortran compiler is there | `quickr` | the source is R[^1]; returns one vector or array |
| strings, lists, factors, or vectors in shared memory | `cpp11` | an argument cannot be written to by accident[^2] |
| the same, and you want more helpers and examples | `Rcpp` | but it can write to its input[^3] |
| linear algebra | `RcppArmadillo` or `RcppEigen` (not tested here)[^4] |  |
| code in Rust | `rextendr` (not tested here)[^5] |  |

## How much it gains

| task                     | loop in R | best plain R | Rcpp  | cpp11  | quickr |
|:-------------------------|:----------|:-------------|:------|:-------|:-------|
| events, 10 per person    | 234 ms    | 34 ms        | 2 ms  | 2 ms   | 1 ms   |
| events, 1,000 per person | 229 ms    | 229 ms       | 2 ms  | 2 ms   | 1 ms   |
| time warping             | 1.4 s     | 154 ms       | 18 ms | 11 ms  | 6 ms   |
| epidemics                | 115 ms    | 10 ms        | 12 ms | 12 ms  | 13 ms  |
| pairs                    | 420 ms    | 408 ms       | 16 ms | 16 ms  | 105 ms |
| strings                  | 1.3 s     | 209 ms       | 60 ms | 575 ms | cannot |

Source: benchmark results `compiled/loops.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). One thread. Compiling is not included. All methods gave the same result. Data: 1,000,000 events; two series of 2,000 values; 2,000 runs of 300 days; 100 answers of each person; strings such as `a=1;b=2`.

- The best plain R for the events works in passes over all persons with `collapse::ffirst()`: one pass per kept event. With many events per person it is slower than the loop (1.6 s against 229 ms).
- A loop over time that is vectorized over many runs (epidemics) needs no compiled code. Its uniform numbers were drawn in R before the loop.
- `cpp11` made the many small character vectors of the strings task more slowly than `Rcpp`.
- `declare(parallel())` asks `quickr` for OpenMP[^6]. With up to 4 threads the pairs took 1.0x the time of one thread, and there was no message either way. On macOS it can compile without OpenMP: measure before you rely on it.

## Time to have a function ready

| way | first time | again, same session | new session | new session, kept cache |
|:---|:---|:---|:---|:---|
| `cppFunction()` | 2.1 s | 4 ms | 2.7 s | 83 ms |
| `cpp_function()` | 1.7 s | 1.5 s | 1.6 s | no cache |
| `quick()` | 1.3 s | 1.4 s | 2.1 s | no cache |
| `a package` | 4.2 s | 61 µs | 59 ms | 97 ms |

Source: benchmark results `compiled/compile.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). One function that sums a vector. The package was installed once; later sessions only load it.

## Where the code lives, in a pipeline with workers

Do not compile at the top of `_targets.R`: the targets ran without workers, but on a crew worker they stopped with `NULL value passed as symbol address`. The compiled function holds a memory address[^7]. Two ways that work:

**A function that compiles itself.** The C++ is part of the function, so a change makes its targets run again[^8]. Each new worker compiles once.

``` r
# R/total.R, read with tar_source()
total <- function(x) {
  f <- Rcpp::cppFunction("double f(NumericVector x) {
    double s = 0;
    for (R_xlen_t i = 0; i < x.size(); i++) s += x[i];
    return s;
  }")  # compiles once in each R session
  f(x)
}
```

With a file of C++ and a cache folder that lasts[^9], a later worker does not compile again:

``` r
library(targets)
sum_file <- function(x, file) {
  env <- new.env()
  Rcpp::sourceCpp(file, env = env, cacheDir = "cpp_cache")  # add cpp_cache/ to .gitignore
  env$total(x)
}
list(
  tar_target(total_cpp, "src/total.cpp", format = "file"),
  tar_target(x, as.numeric(1:1000)),
  tar_target(sum_x, sum_file(x, total_cpp))
)
```

**A package**, installed before the run (`R CMD INSTALL --preclean mypkg`). No worker compiles. {targets} does not see compiled code, also not with `tar_option_set(imports = )`[^10]: track the source files yourself, and install before `tar_make()`.

``` r
library(targets)
tar_option_set(packages = "mypkg")
list(
  tar_target(mypkg_src, list.files("mypkg/src", "[.](c|cpp|h|f90)$", full.names = TRUE), format = "file"),
  tar_target(x, as.numeric(1:1000)),
  tar_target(sum_x, { mypkg_src; mypkg::total(x) })
)
```

`quickr::quick()` inside the function of a target works too, but it compiles at every call of that function. A package can hold `quick()` functions[^11] (not tested here).

| way | on a worker | runs again after a code change | worker compiles in the next run |
|:---|:---|:---|:---|
| `Rcpp::cppFunction() at the top of _targets.R` | **no** | **no** | \- |
| `quickr::quick() at the top of _targets.R` | **no** | **no** | \- |
| `a function that calls cppFunction() itself` | yes | yes | the first |
| `code in a file target, sourceCpp() with a cache folder` | yes | yes | none |
| `a package` | yes | **no** | none |
| `a package, tar_option_set(imports = )` | yes | **no** | none |
| `a package, its src/ folder as a file target` | yes | yes | none |
| `quickr::quick() inside the function` | yes | yes | both |

Source: benchmark results `compiled/targets.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). Two targets that call one function, one crew worker.

## Vectors in shared memory (mori, mizu)

**Warning: a compiled function can change data that every process reads, without an error.** Rcpp gets the data without a copy and may then write to them[^12]. This holds for `const NumericVector&` too.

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
| `quickr, returns x` | **changed the argument** | **changed the argument** | **changed the argument** | **changed the argument** |
| `quickr, y <- x and then changes y` | copied | copied | copied | copied |
| `quickr, returns one value of x` | does not compile | does not compile | does not compile | does not compile |

Source: benchmark results `compiled/shared.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). A vector of 153 MB.

- `mori` maps the data read-only in a worker[^13], so a write crashes it. The process that shared them can write.
- `quickr` asks for a writable pointer, and `mori` then copies the vector in the worker[^14]. Give it only the part that it needs, `x[i]`.
- `mizu_map()` gives its tasks one copy of a constant argument: when the first task wrote to it with `Rcpp`, the second was handed the changed value.
- Safe: `Rcpp::clone()` before a write; `const double* p = REAL_RO(x)` to read (a write does not compile); `cpp11::writable::doubles`, which copies; in `quickr`, `y <- x` and then change `y`.

## Traps

- **`quickr` 0.3.0 can change the caller's vector.** A function that assigns elements of an argument (`x[i] <- ...`) and returns it changed the vector of the caller. Assign to a new name first: `y <- x`. When the changed argument is not returned, the function did not compile.
- **Missing values do not stop compiled loops.** With a missing value, the C++ and `quickr` loops returned an answer where R stops or returns `NA` (`quickr` has no `NA`)[^15]. Check with `stopifnot(!anyNA(x))` before the call. The plain R code that works in passes never ended with a missing day.
- **Integer and double.** `cpp11` and `quickr` stop on the wrong type. `Rcpp` converts, which copies the vector[^16].
- In long C++ loops call `Rcpp::checkUserInterrupt()` or `cpp11::check_user_interrupt()`, so that the loop can be stopped (not tested here).
- **Compilers.** A C file compiled on GitHub's Ubuntu runners and in sessions of Claude and Copilot. It did not in the tested containers of AWS Lambda and Cloudflare (skill `r-containers`, if installed). `quickr` also needs Fortran[^17], which `ubuntu-slim` does not have. Not tested: Fortran in agents' sessions, compilers on macOS and Windows runners, Windows, and several workers that fill one cache folder at the same time.

[^1]: Source: <https://github.com/cran/quickr/blob/0.3.0/README.md#L135-L139> (retrieved 2027-01-01; The return value must be an atomic array (e.g., not a list)).

[^2]: Source: <https://github.com/r-lib/cpp11/blob/7d0e4ac1127905fde7fbe8f41ba7344e2ddd1679/vignettes/FAQ.Rmd#L312> (retrieved 2027-01-01; `cpp11::writable` classes always copy their data when constructed.).

[^3]: Source: <https://github.com/r-lib/cpp11/blob/7d0e4ac1127905fde7fbe8f41ba7344e2ddd1679/vignettes/motivations.Rmd#L100> (retrieved 2027-01-01; Rcpp uses copy-by-reference by default (even if you pass a Rcpp vector class by value).).

[^4]: Source: <https://crandb.r-pkg.org/RcppArmadillo> (retrieved 2027-01-01; 'Armadillo' is a templated C++ linear algebra library).

[^5]: Source: <https://crandb.r-pkg.org/rextendr> (retrieved 2027-01-01; powered by the 'Rust' programming language using the 'extendr' Rust crate.).

[^6]: Source: <https://github.com/t-kalinowski/quickr/blob/2e2c648b15bf2242a60cecb17327ad417c8033e3/README.md#L557> (retrieved 2027-01-01; Use `declare(parallel())` to annotate the next `for` loop or `sapply()`).

[^7]: Source: <https://github.com/RcppCore/Rcpp/blob/60c96a2dd10ae3e243ee0cd6064b564b2a23f2b0/R/Attributes.R#L678> (retrieved 2027-01-01; body\[\[2L\]\] \<- getNativeSymbolInfo(symbol, dll)\$address).

[^8]: Source: <https://github.com/ropensci-books/targets/blob/f490fb625d341f64ab3322c31dd03d6cfeda5f3a/functions.qmd#L183> (retrieved 2027-01-01; functions created by `Rcpp::cppFunction()` do not show the state of the underlying C++ code.).

[^9]: Source: <https://github.com/RcppCore/Rcpp/blob/60c96a2dd10ae3e243ee0cd6064b564b2a23f2b0/R/Attributes.R#L27> (retrieved 2027-01-01; cacheDir = getOption("rcpp.cache.dir", tempdir()),).

[^10]: Source: <https://github.com/ropensci/targets/blob/56317c894ba7fdda6866251f758a774a1c89c7f8/R/tar_option_set.R#L56-L57> (retrieved 2027-01-01; It not account for low-level compiled code).

[^11]: Source: <https://github.com/t-kalinowski/quickr/blob/2e2c648b15bf2242a60cecb17327ad417c8033e3/R/compile-package.R#L1-L6> (retrieved 2027-01-01; This will compile all `quick()` functions in an R package, and).

[^12]: Source: <https://github.com/RcppCore/Rcpp/blob/60c96a2dd10ae3e243ee0cd6064b564b2a23f2b0/src/barrier.cpp#L78-L81> (retrieved 2027-01-01; return const_cast\<void\*\>(DATAPTR_RO(x));).

[^13]: Source: <https://github.com/shikokuchuo/mori/blob/bb3cd2a814858a672385c9ae351c4c759ff7058f/README.md#L199> (retrieved 2027-01-01; Consumers map the shared data read-only. This prevents corruption of the).

[^14]: Source: <https://github.com/shikokuchuo/mori/blob/bb3cd2a814858a672385c9ae351c4c759ff7058f/src/altrep.c#L719-L722> (retrieved 2027-01-01; memcpy(p, v-\>data, (size_t) n \* mori_sizeof_elt(type));).

[^15]: Source: <https://github.com/t-kalinowski/quickr/blob/2e2c648b15bf2242a60cecb17327ad417c8033e3/vignettes/quickr-semantics.Rmd#L341> (retrieved 2027-01-01; `NA` values are not supported, in inputs or as literals.).

[^16]: Source: <https://github.com/RcppCore/Rcpp/blob/60c96a2dd10ae3e243ee0cd6064b564b2a23f2b0/inst/include/Rcpp/r_cast.h#L66> (retrieved 2027-01-01; return Rf_coerceVector(x, RTYPE);).

[^17]: Source: <https://github.com/t-kalinowski/quickr/blob/2e2c648b15bf2242a60cecb17327ad417c8033e3/README.md#L643-L660> (retrieved 2027-01-01; You will also need a C and Fortran compiler, preferably the same ones).
