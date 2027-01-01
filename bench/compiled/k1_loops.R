# Is compiled code worth it, and which tool: loops in R, the best version in plain R, Rcpp, cpp11 and quickr.
# Run from bench/: Rscript run_capped.R compiled/k1_loops.R
# Tasks (results/loops.csv). Same result means identical() to the loop in R (the shares of equal answers: within 1e-12).
# The loops do not handle missing values. results/missing.csv: what each of them returns when one is there.
# Compiling is not timed here (k2_compile.R does that). Methods of a missing package or compiler are left out.
# One thread, unless the method name says otherwise: BLAS and OpenMP read these variables when R starts.
if (Sys.getenv("BENCH_ONE_THREAD") != "1") {
  Sys.setenv(BENCH_ONE_THREAD = "1", OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1", VECLIB_MAXIMUM_THREADS = "1", MKL_NUM_THREADS = "1")
  quit(save = "no", status = system2(file.path(R.home("bin"), "Rscript"), shQuote(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]))))
}
source("_common.R")
source("compiled/_kernels.R")
if (requireNamespace("collapse", quietly = TRUE)) collapse::set_collapse(nthreads = 1)
OUT <- "compiled/results/loops.csv"
PKGS <- c("Rcpp", "cpp11", "quickr", "collapse", "stringi")
cpp <- compile_all()
q <- compile_quickr()
T4 <- min(4L, bench_cores())
BLAS <- basename(extSoftVersion()[["BLAS"]]); if (!nzchar(BLAS)) BLAS <- "built in"
run <- function(task, n, methods, tolerance = 0) { message(task); time_methods("compiled", task, n, Filter(Negate(is.null), methods), OUT, PKGS, tolerance = tolerance, slow_s = 1.5, notes = paste("BLAS", BLAS)) }
when <- function(f, x) if (!is.null(f)) x

for (s in list(c(persons = 1e5, each = 10), c(persons = 1000, each = 1000))) {
  d <- events(s[["persons"]], s[["each"]]); person <- d$person; day <- d$day
  run(sprintf("events 30 days apart, %s persons with %s events each", fmt(s[["persons"]]), fmt(s[["each"]])), length(day), list(
    "loop in R" = \() keep_r(person, day, 30L),
    "next event by findInterval(), all persons at once" = \() keep_jump(person, day, 30L),
    "collapse::ffirst() in passes over all persons" = \() keep_collapse(person, day, 30L),
    "Rcpp" = when(cpp$rcpp, \() cpp$rcpp$keep_rcpp(person, day, 30L)),
    "cpp11" = when(cpp$cpp11, \() cpp$cpp11$keep_cpp11(person, day, 30L)),
    "quickr" = when(q$keep, \() q$keep(person, day, 30L))))
}

set.seed(2); a <- cumsum(rnorm(2000)); b <- cumsum(rnorm(2000))
run("dynamic time warping, two series of 2,000 values", 2000, list(
  "loop in R" = \() dtw_r(a, b),
  "vectorized along the diagonals" = \() dtw_diag(a, b),
  "Rcpp" = when(cpp$rcpp, \() cpp$rcpp$dtw_rcpp(a, b)),
  "cpp11" = when(cpp$cpp11, \() cpp$cpp11$dtw_cpp11(a, b)),
  "quickr" = when(q$dtw, \() q$dtw(a, b))))

set.seed(3); u1 <- matrix(runif(300 * 2000), 300); u2 <- matrix(runif(300 * 2000), 300)
run("2,000 epidemics over 300 days", 2000, list(
  "loop in R" = \() sir_r(u1, u2, 1000, 0.3, 0.1),
  "loop over days, all runs at once" = \() sir_days(u1, u2, 1000, 0.3, 0.1),
  "Rcpp" = when(cpp$rcpp, \() cpp$rcpp$sir_rcpp(u1, u2, 1000, 0.3, 0.1)),
  "cpp11" = when(cpp$cpp11, \() cpp$cpp11$sir_cpp11(u1, u2, 1000, 0.3, 0.1)),
  "quickr" = when(q$sir, \() q$sir(u1, u2, 1000, 0.3, 0.1))))

# One column per person, so that the answers of one person are next to each other in memory
set.seed(4); ans <- matrix(sample(5L, 100 * 1500, TRUE), 100)
omp <- if (!is.null(q$pairs_parallel)) "quickr with OpenMP, up to 4 threads" # the same name on every platform
run("share of equal answers, all pairs of 1,500 people", 1500, c(list(
  "one colSums() per person" = \() pairs_r(ans),
  "one crossprod() per answer level" = \() pairs_crossprod(ans),
  "Rcpp" = when(cpp$rcpp, \() cpp$rcpp$pairs_rcpp(ans)),
  "cpp11" = when(cpp$cpp11, \() cpp$cpp11$pairs_cpp11(ans)),
  "quickr" = when(q$pairs, \() q$pairs(ans))),
  if (!is.null(omp)) stats::setNames(list(\() parallel_quickr(ans, T4)), omp)), tolerance = 1e-12)

s <- strings(2e5)
run("split 200,000 strings into named vectors", length(s), list(
  "strsplit() and lapply()" = \() parse_r(s),
  "stringi, one split of all strings" = if (requireNamespace("stringi", quietly = TRUE)) \() parse_stringi(s),
  "Rcpp" = when(cpp$rcpp, \() cpp$rcpp$parse_rcpp(s)),
  "cpp11" = when(cpp$cpp11, \() cpp$cpp11$parse_cpp11(s))))

# The same answers on awkward input
for (f in list(cpp$rcpp$keep_rcpp, cpp$cpp11$keep_cpp11, q$keep)) if (!is.null(f)) stopifnot(
  identical(f(integer(), integer(), 30L), logical()), identical(f(c(1L, 1L, 1L, 2L), c(0L, 0L, 30L, 0L), 30L), c(TRUE, FALSE, TRUE, TRUE)))
stopifnot(identical(keep_jump(integer(), integer(), 30L), logical()), identical(keep_jump(c(1L, 1L, 1L, 2L), c(0L, 0L, 30L, 0L), 30L), c(TRUE, FALSE, TRUE, TRUE)), identical(keep_collapse(c(1L, 1L, 1L, 2L), c(0L, 0L, 30L, 0L), 30L), c(TRUE, FALSE, TRUE, TRUE)))
# All agree, except for a value that is empty: "b=" gives NA with strsplit() and "" with the others
odd <- c("a=1", "", "c=3;", "x=\u00e9")
for (f in list(cpp$rcpp$parse_rcpp, cpp$cpp11$parse_cpp11, if (requireNamespace("stringi", quietly = TRUE)) parse_stringi)) if (!is.null(f)) stopifnot(identical(f(odd), parse_r(odd)), identical(f("b="), list(c(b = ""))))

# Missing values: what comes back. It is written down, not expected: quickr gives a number on one platform and NA on another
gives <- function(f, ...) {
  v <- tryCatch(f(...), error = function(e) "stops")
  if (identical(v, "stops")) v else if (anyNA(v)) "missing" else if (length(v) == 1) format(v) else "an answer"
}
pair <- function(f) function(answers) f(answers)[1, 2]
two <- matrix(c(1L, NA, 1L, 1L), 2); both <- matrix(c(1L, NA, 1L, NA), 2)
shares <- list("loop in R" = pairs_r, "Rcpp" = cpp$rcpp$pairs_rcpp, "cpp11" = cpp$cpp11$pairs_cpp11, "quickr" = q$pairs)
missing <- list(
  "a missing day, events 30 days apart" = lapply(list("loop in R" = keep_r, "Rcpp" = cpp$rcpp$keep_rcpp, "cpp11" = cpp$cpp11$keep_cpp11, "quickr" = q$keep),
    \(f) if (!is.null(f)) gives(f, c(1L, 1L, 1L), c(0L, NA, 50L), 30L)),
  "a missing value, dynamic time warping" = lapply(list("loop in R" = dtw_r, "Rcpp" = cpp$rcpp$dtw_rcpp, "cpp11" = cpp$cpp11$dtw_cpp11, "quickr" = q$dtw),
    \(f) if (!is.null(f)) gives(f, c(1, NA, 3), c(1, 2))),
  "a missing answer, share of equal answers" = lapply(shares, \(f) if (!is.null(f)) gives(pair(f), two)),
  "both answers missing, share of equal answers" = lapply(shares, \(f) if (!is.null(f)) gives(pair(f), both)),
  "a missing string, split into named vectors" = lapply(list("strsplit() and lapply()" = parse_r, "stringi, one split of all strings" = if (requireNamespace("stringi", quietly = TRUE)) parse_stringi,
    "Rcpp" = cpp$rcpp$parse_rcpp, "cpp11" = cpp$cpp11$parse_cpp11), \(f) if (!is.null(f)) gives(f, c("a=1", NA))))
rows <- lapply(names(missing), \(task) { r <- unlist(missing[[task]]); data.frame(topic = "compiled", task = task, n = 3, method = names(r), with_missing = unname(r)) })
rows <- cbind(do.call(rbind, rows), packages = pkg_versions(Filter(\(p) requireNamespace(p, quietly = TRUE), PKGS)), bench_env())
print(rows[c("task", "method", "with_missing")])
stopifnot(rows$with_missing[rows$method == "loop in R"] == c("stops", "missing", "missing", "missing"))
write_result(rows, "compiled/results/missing.csv")
