# known_faults.R: what counts as "still there" and "repaired", and that the CSV covers every fault.
# Run from bench/: Rscript tests/test_known_faults.R   (prints "ok" or stops)
source("known_faults.R")
if (!requireNamespace("callr", quietly = TRUE)) { cat("ok (skipped: no callr)\n"); quit(save = "no") }
fake <- function(run) run_fault(list(package = "stats", fault = "made up", run = run), timeout = 5)
stopifnot(
  fake(function() list(control = TRUE, there = TRUE, repaired = FALSE, seen = "a"))$result == "still there",
  fake(function() list(control = TRUE, there = FALSE, repaired = TRUE, seen = "b"))$result == "repaired",
  fake(function() list(control = FALSE, there = FALSE, repaired = TRUE, seen = "c"))$result == "could not tell",
  fake(function() list(control = TRUE, there = FALSE, repaired = FALSE, seen = "d"))$result == "could not tell",
  run_fault(list(package = "no.such.package", fault = "made up"))$result == "not installed")
broken <- fake(function() stop("broke"))
slow <- run_fault(list(package = "stats", fault = "made up", run = function() Sys.sleep(60)), timeout = 2)
stopifnot(broken$result == "could not tell", grepl("broke", broken$seen), slow$result == "could not tell", slow$seen == "stopped after 2 s")

# A run replaces the rows of the same version and keeps the others
f <- tempfile(fileext = ".csv")
save_rows(broken, f); save_rows(transform(broken, version = "0.1"), f); save_rows(transform(broken, result = "repaired"), f)
d <- read.csv(f, colClasses = "character")
stopifnot(nrow(d) == 2, d$result[d$version == broken$version] == "repaired", d$result[d$version == "0.1"] == "could not tell")

d <- read.csv("known_faults.csv", colClasses = "character")
for (x in FAULTS) stopifnot(any(d$package == x$package & d$fault == x$fault & d$source == "CRAN"))
cat("ok\n")
