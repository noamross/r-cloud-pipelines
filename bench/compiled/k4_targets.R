# How does a compiled function get into a {targets} pipeline with crew workers?
# Run from bench/: Rscript run_capped.R compiled/k4_targets.R
# Tasks (results/targets.csv), one row per way, from small pipelines in scratch folders. Columns:
#   runs_main      the two targets that call the function are built without workers
#   runs_worker    they are built on a crew worker
#   skips          a second tar_make() without a change builds nothing
#   reruns         after a change of the compiled code only, the targets are built again and give the new value
#   older_file     the same when the changed file of C++ has an older time than the last build, as from an archive or a
#                  synced folder (only for the ways with such a file)
#   worker_compiles  which of the two targets on one worker had to compile: "both", "the first", "none"
#   next_run_compiles  the same after tar_invalidate() and another tar_make(), with a new worker
#   error          the error on the worker, if any
source("_common.R")
OUT <- "compiled/results/targets.csv"
PKGS <- c("targets", "crew", "Rcpp", "quickr")
for (p in c(PKGS, "callr")) if (!skip_msg(requireNamespace(p, quietly = TRUE), "k4_targets", paste(p, "not installed"))) quit(save = "no")
Sys.setenv(TAR_ASK = "false")

cpp <- function(times, name = "total") sprintf("double %s(NumericVector x) { double s = 0; for (R_xlen_t i = 0; i < x.size(); i++) s += x[i]; return %d * s; }", name, times)
quick <- function(times) sprintf("function(x) {\n  declare(type(x = double(NA)))\n  s <- 0\n  for (i in seq_along(x)) s <- s + x[i]\n  s <- %d * s\n  s\n}", times)

# A package with the function, installed into a library of its own
work <- bench_scratch("compiled-targets"); unlink(work, recursive = TRUE); dir.create(file.path(work, "lib"), recursive = TRUE)
lib <- normalizePath(file.path(work, "lib"), "/")
Sys.setenv(R_LIBS = paste(c(lib, .libPaths()), collapse = .Platform$path.sep)) # for the pipeline and its workers
install_package <- function(dir, times) {
  dir.create(file.path(dir, "totalpkg", "src"), recursive = TRUE, showWarnings = FALSE); pkg <- file.path(dir, "totalpkg")
  writeLines(c("Package: totalpkg", "Version: 0.1.0", "Title: One Function", "Description: One compiled function.", "License: MIT", "LinkingTo: Rcpp", "Imports: Rcpp"), file.path(pkg, "DESCRIPTION"))
  writeLines(c("useDynLib(totalpkg, .registration = TRUE)", "importFrom(Rcpp, sourceCpp)", "export(total)"), file.path(pkg, "NAMESPACE"))
  writeLines(c("#include <Rcpp.h>", "using namespace Rcpp;", "// [[Rcpp::export]]", cpp(times)), file.path(pkg, "src", "total.cpp"))
  Rcpp::compileAttributes(pkg)
  # --preclean: build all of src/ again
  callr::rcmd("INSTALL", c("--preclean", paste0("--library=", lib), pkg), fail_on_status = TRUE)
}

# Each way: the lines of _targets.R before the list of targets, the call in the targets, more targets, and what
# has to happen in the folder when the code is changed
way <- function(define = function(times) character(), call = "total(x)", targets = NULL, change = function(dir, times) NULL) list(define = define, call = call, targets = targets, change = change)
package <- function(define = character(), call = "totalpkg::total(x)", targets = NULL) way(function(times) define, call, targets, install_package)
cpp_file <- function(folder) way(
  function(times) c("total <- function(x, file) {", "  env <- new.env()", sprintf("  Rcpp::sourceCpp(file, env = env, cacheDir = %s)", folder), "  env$total(x)", "}"),
  call = "total(x, total_cpp)", targets = 'tar_target(total_cpp, "total.cpp", format = "file")',
  change = function(dir, times) writeLines(c("#include <Rcpp.h>", "using namespace Rcpp;", "// [[Rcpp::export]]", cpp(times)), file.path(dir, "total.cpp")))
ways <- list(
  "Rcpp::cppFunction() at the top of _targets.R" = way(function(times) sprintf("Rcpp::cppFunction(%s)", deparse1(cpp(times)))),
  "quickr::quick() at the top of _targets.R" = way(function(times) paste("total <- quickr::quick(", quick(times), ")")),
  "a function that calls cppFunction() itself" = way(function(times) c("total <- function(x) {", sprintf("  f <- Rcpp::cppFunction(%s)", deparse1(cpp(times, "f"))), "  f(x)", "}")),
  "code in a file target, sourceCpp() with a cache folder" = cpp_file('"cpp_cache"'),
  "code in a file target, sourceCpp() with a cache folder per content" = cpp_file('file.path("cpp_cache", tools::md5sum(file))'),
  "a package" = package(),
  "a package, tar_option_set(imports = )" = package('tar_option_set(imports = "totalpkg")', "total(x)"),
  "a package, its src/ folder as a file target" = package(call = "{ total_src; totalpkg::total(x) }", targets = 'tar_target(total_src, list.files("totalpkg/src", "[.](cpp|h)$", full.names = TRUE), format = "file")'),
  "quickr::quick() inside the function" = way(function(times) c("total <- function(x) {", paste("  f <- quickr::quick(", quick(times), ")"), "  f(x)", "}")))
ways[["a package, tar_option_set(imports = )"]]$define <- function(times) c('library(totalpkg)', 'tar_option_set(imports = "totalpkg")')

one <- function(w) {
  project <- function(workers) {
    dir <- tempfile("way", work); dir.create(dir); w$change(dir, 1L); dir
  }
  write <- function(dir, times, workers) {
    controller <- if (workers) "tar_option_set(controller = crew::crew_controller_local(workers = 1))" else character()
    # A compiled library that was not there before the call shows that this process compiled
    libs <- 'libs <- function() list.files(c(tempdir(), "cpp_cache"), "[.](so|dll)$", recursive = TRUE, full.names = TRUE)'
    target <- sprintf('tar_target(%s, { x <- c(1.5, 2, 3); before <- libs(); value <- %s; list(value = value, compiled = length(setdiff(libs(), before)) > 0) })', c("a", "b"), w$call)
    writeLines(c("library(targets)", controller, libs, w$define(times), "list(", paste(c(w$targets, target), collapse = ",\n"), ")"), file.path(dir, "_targets.R"))
  }
  # Names of the targets that were built, or the error
  make <- function(dir) tryCatch(callr::r(function(dir) {
    setwd(dir); targets::tar_make(reporter = "silent")
    p <- targets::tar_progress(); list(built = p$name[p$progress == "completed"])
  }, list(dir), libpath = c(lib, .libPaths())), error = function(e) {
    while (!is.null(e$parent)) e <- e$parent
    list(error = gsub("\\s+", " ", conditionMessage(e)))
  })
  read <- function(dir, name) targets::tar_read_raw(name, store = file.path(dir, "_targets"))

  main <- project(FALSE); write(main, 1L, FALSE); first <- make(main)
  worker <- project(TRUE); write(worker, 1L, TRUE); remote <- make(worker)
  row <- data.frame(runs_main = is.null(first$error), runs_worker = is.null(remote$error), skips = NA, reruns = NA, older_file = NA, worker_compiles = "-", next_run_compiles = "-",
    error = substr(c(remote$error, "")[1], 1, 160))
  compiled <- function() {
    did <- c(read(worker, "a")$compiled, read(worker, "b")$compiled)
    if (all(did)) "both" else if (any(did)) "the first" else "none"
  }
  if (row$runs_worker) {
    row$worker_compiles <- compiled()
    callr::r(function(dir) { setwd(dir); targets::tar_invalidate(c(a, b)) }, list(worker), libpath = .libPaths())
    make(worker)
    row$next_run_compiles <- compiled()
  }
  if (row$runs_main) {
    row$skips <- !any(c("a", "b") %in% make(main)$built)
    old <- read(main, "a")$value
    w$change(main, 2L); write(main, 2L, FALSE); again <- make(main)
    row$reruns <- all(c("a", "b") %in% again$built) && read(main, "a")$value == 2 * old
    if (file.exists(source <- file.path(main, "total.cpp"))) {
      w$change(main, 3L); Sys.setFileTime(source, Sys.time() - 86400); again <- make(main)
      row$older_file <- all(c("a", "b") %in% again$built) && read(main, "a")$value == 3 * old
    }
  }
  row
}

# Without a Fortran compiler quickr compiles nothing: that is not a result about a function
quickr_works <- requireNamespace("quickr", quietly = TRUE) && tryCatch({
  quickr::quick(function(x) { declare(type(x = double(NA))); out <- x[1]; out }); TRUE }, error = function(e) FALSE)
if (!quickr_works) { message("skipping quickr: it cannot compile here"); ways <- ways[!grepl("quickr", names(ways))] }
rows <- list()
for (m in names(ways)) {
  message(m)
  r <- one(ways[[m]])
  message("  ", paste(names(r), unlist(r), sep = " ", collapse = " | "))
  rows[[m]] <- cbind(topic = "compiled", task = "a compiled function in a pipeline", n = 2, method = m, r, packages = pkg_versions(PKGS))
}
write_result(cbind(do.call(rbind, rows), bench_env(), row.names = NULL), OUT)
unlink(work, recursive = TRUE)
