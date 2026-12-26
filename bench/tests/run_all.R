# Run every test in an R session of its own: one line per test (what it ran or skipped), the last lines of output for a failure.
# From bench/: Rscript tests/run_all.R [pattern]   (pattern: a regular expression on the file names)
# The tests run at the same time, except those that start run_suite.R: it refuses to run beside another benchmark.
pattern <- commandArgs(trailingOnly = TRUE)
tests <- list.files("tests", "^test_.*\\.R$", full.names = TRUE)
if (length(pattern)) tests <- grep(pattern[1], tests, value = TRUE)
if (!length(tests)) stop("no tests found; run this from bench/", call. = FALSE)
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
alone <- grepl("run_suite.R", vapply(tests, \(test) paste(readLines(test), collapse = "\n"), ""), fixed = TRUE)
failed <- 0
run <- function(tests) {
  logs <- vapply(tests, \(test) tempfile(basename(test)), "")
  running <- Map(\(test, log) processx::process$new(rscript, test, stdout = log, stderr = "2>&1"), tests, logs)
  began <- proc.time()[["elapsed"]]
  while (length(running)) {
    for (test in names(Filter(\(p) !p$is_alive(), running))) {
      bad <- !identical(running[[test]]$get_exit_status(), 0L)
      last <- c(grep("^ok", utils::tail(readLines(logs[[test]], warn = FALSE), 1), value = TRUE), "ok")[[1]]
      cat(sprintf("%-28s %s (%.0f s)\n", basename(test), if (bad) "FAILED" else trimws(last), proc.time()[["elapsed"]] - began))
      if (bad) {
        failed <<- failed + 1
        cat(paste0("    ", utils::tail(readLines(logs[[test]], warn = FALSE), 15), "\n"), sep = "")
      }
      running[[test]] <- NULL
    }
    Sys.sleep(0.1)
  }
}
run(tests[!alone])
for (test in tests[alone]) run(test)
if (failed) stop(failed, " of ", length(tests), " tests failed", call. = FALSE)
