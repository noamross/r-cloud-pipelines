# Shared by the optimizer benchmarks. Source from bench/: source("optimize/_optimize.R")
# BLAS libraries read the thread variables when R starts, so the script starts itself again with them set.
if (Sys.getenv("BENCH_ONE_THREAD") != "1") {
  Sys.setenv(BENCH_ONE_THREAD = "1", OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1", VECLIB_MAXIMUM_THREADS = "1", MKL_NUM_THREADS = "1")
  quit(save = "no", status = system2(file.path(R.home("bin"), "Rscript"), shQuote(c(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1]), commandArgs(TRUE)))))
}
source("_common.R")
BLAS <- basename(extSoftVersion()[["BLAS"]]); if (!nzchar(BLAS)) BLAS <- "built in"
have <- function(pkg, what) skip_msg(requireNamespace(pkg, quietly = TRUE), what, paste(pkg, "not installed"))

# Value of the last run and median seconds. A run shorter than 2 s is repeated 3 times, each timing at least 50 ms.
timed <- function(f) {
  gc(); value <- NULL
  g <- function() value <<- suppressWarnings(f())
  s <- clock(g)
  if (s < 2) { times <- max(1, ceiling(0.05 / max(s, 1e-4))); s <- stats::median(replicate(3, clock(g, times))) }
  list(value = value, seconds = s)
}
# One row of a results table. `...` are the columns of this table.
save_row <- function(file, task, n, method, seconds, same, pkgs, ...) {
  write_result(cbind(data.frame(topic = "optimize", task = task, n = n, method = method, median_s = seconds, identical_to_ref = same, ...,
    notes = paste("BLAS", BLAS), packages = pkg_versions(Filter(\(p) requireNamespace(p, quietly = TRUE), pkgs))), bench_env()), file)
}
