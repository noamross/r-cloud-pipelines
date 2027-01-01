# How long does it take to have one compiled function ready? Rcpp, cpp11, quickr and a small package that holds it.
# Run from bench/: Rscript run_capped.R compiled/k2_compile.R
# Tasks (results/compile.csv, seconds): the first time; the same code again in the same session; in a new session;
# in a new session with a cache folder that lasts. Each case runs in R processes of its own, and R's start is not
# counted. Same result means that the function, called once, returns identical() sums.
source("_common.R")
OUT <- "compiled/results/compile.csv"
PKGS <- c("Rcpp", "cpp11", "quickr", "callr")
if (!skip_msg(requireNamespace("callr", quietly = TRUE), "k2_compile", "callr not installed")) quit(save = "no")

cpp_rcpp <- "double total(NumericVector x) { double s = 0; for (R_xlen_t i = 0; i < x.size(); i++) s += x[i]; return s; }"
cpp_cpp11 <- "double total(cpp11::doubles x) { double s = 0; for (double v : x) s += v; return s; }"
# Each way: R code that defines total(); `cache` is a folder or NULL
make <- list(
  "Rcpp::cppFunction()" = function(cache) {
    if (is.null(cache)) Rcpp::cppFunction(code$rcpp, env = environment()) else Rcpp::cppFunction(code$rcpp, env = environment(), cacheDir = cache)
    total
  },
  "cpp11::cpp_function()" = function(cache) { cpp11::cpp_function(code$cpp11, env = environment()); total },
  "quickr::quick()" = function(cache) quickr::quick(function(x) {
    declare(type(x = double(NA)))
    s <- 0
    for (i in seq_along(x)) s <- s + x[i]
    s
  }),
  "a package: R CMD INSTALL, then library()" = function(cache) { library(totalpkg, lib.loc = code$lib); totalpkg::total })

# A package with the same function, written by hand
work <- tempfile("compile"); dir.create(file.path(work, "lib"), recursive = TRUE); lib <- normalizePath(file.path(work, "lib"), "/")
write_package <- function(dir) {
  dir.create(file.path(dir, "src"), recursive = TRUE)
  writeLines(c("Package: totalpkg", "Version: 0.1.0", "Title: One Function", "Description: One compiled function.", "License: MIT",
    "LinkingTo: Rcpp", "Imports: Rcpp"), file.path(dir, "DESCRIPTION"))
  writeLines(c("useDynLib(totalpkg, .registration = TRUE)", "importFrom(Rcpp, sourceCpp)", "export(total)"), file.path(dir, "NAMESPACE"))
  writeLines(c("#include <Rcpp.h>", "using namespace Rcpp;", "// [[Rcpp::export]]", cpp_rcpp), file.path(dir, "src", "total.cpp"))
  Rcpp::compileAttributes(dir)
}
code <- list(rcpp = cpp_rcpp, cpp11 = cpp_cpp11, lib = lib)

# Runs in a new R process: build the function `times` times and time the last one
child <- function(make, code, cache, times, install) {
  environment(make) <- list2env(list(code = code), parent = globalenv())
  clock <- function(expr) { t0 <- Sys.time(); force(expr); as.numeric(Sys.time() - t0, units = "secs") }  # finer than system.time()
  seconds <- 0
  Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep)) # R CMD INSTALL has to find Rcpp; on Windows it did not
  if (!is.null(install)) seconds <- clock({
    out <- suppressWarnings(system2(file.path(R.home("bin"), "R"), c("CMD", "INSTALL", paste0("--library=", shQuote(code$lib)), shQuote(install)), stdout = TRUE, stderr = TRUE))
    if (!is.null(attr(out, "status"))) stop(paste(out, collapse = "\n"))
  })
  for (i in seq_len(times - 1)) f <- make(cache)
  seconds <- seconds + clock({ f <- make(cache); value <- f(c(1.5, 2, 3)) })
  list(value = value, seconds = seconds)
}
fresh <- function(m, cache = NULL, times = 1, install = NULL) callr::r(child, list(make[[m]], code, cache, times, install), libpath = .libPaths())
timed <- function(m, ..., before = function() NULL) function() {
  r <- lapply(1:2, function(k) { arg <- before(); fresh(m, cache = arg$cache, install = arg$install, ...) })
  structure(r[[1]]$value, seconds = vapply(r, `[[`, 0, "seconds"))
}
new_package <- function() { dir <- tempfile("pkg", work); write_package(dir); list(install = dir) }
have <- function(pkg) requireNamespace(pkg, quietly = TRUE)
ways <- names(make)
usable <- ways[c(have("Rcpp"), have("cpp11") && have("decor") && have("brio") && have("desc"), have("quickr"), have("Rcpp"))]
for (m in setdiff(ways[1:3], usable)) message("skipping ", m, ": a package that it needs is not installed")
usable <- Filter(function(m) tryCatch({ fresh(m, install = if (m == ways[4]) new_package()$install); TRUE },
  error = function(e) { message("skipping ", m, ": ", gsub("\\s+", " ", conditionMessage(e))); FALSE }), usable)
run <- function(task, methods) { message(task); time_methods("compiled", task, 1, methods, OUT, PKGS) }
each <- function(f) stats::setNames(lapply(usable, f), usable)

run("one function, the first time", each(function(m) timed(m, before = if (m == ways[4]) new_package else function() NULL)))
# The package stays installed from here on
run("the same code again in the same session", each(function(m) timed(m, times = 2)))
run("the same function in a new session", each(function(m) timed(m)))
cache <- file.path(work, "cache"); dir.create(cache)
kept <- intersect(c("Rcpp::cppFunction()", ways[4]), usable)
if ("Rcpp::cppFunction()" %in% kept) invisible(fresh("Rcpp::cppFunction()", cache = cache))
run("in a new session, with a cache folder that lasts", stats::setNames(lapply(kept, function(m) timed(m, before = function() list(cache = cache))), kept))
unlink(work, recursive = TRUE)
