# mark_clean(): every repetition counts, with the garbage collections that it causes, and what ran before does not matter.
# Run from bench/: Rscript tests/test_storage_timing.R   (prints "ok" or stops)
source("storage/_storage.R")
in_function <- function() { here <- 0.05; runs <- 0; list(mark_clean(list(sleep = quote({ runs <- runs + 1; Sys.sleep(here) }), nothing = quote(NULL))), runs) }
r <- in_function()
stopifnot(r[[2]] == 3, identical(r[[1]]$expression, c("sleep", "nothing")), r[[1]]$median[1] > 0.04, r[[1]]$median[2] < 0.02, r[[1]]$n_itr == 3)
# A collection takes long while many small objects are alive. bench::mark() would drop it if one repetition had none.
many <- lapply(seq_len(2e6), function(i) c(i, i))
n <- 0
m <- mark_clean(list(quiet = quote(NULL), one_in_three = quote({ n <- n + 1; if (n != 2) gc(full = TRUE) })))
alone <- min(replicate(3, clock(function() gc(full = TRUE))))
stopifnot(m$median[1] < 0.2 * alone, m$median[2] > 0.5 * alone)
# record_mark() takes the result
f <- tempfile(fileext = ".csv"); invisible(record_mark(m, "storage", "t", 1, f, "bench")); d <- read.csv(f)
stopifnot(nrow(d) == 2, d$ratio_to_fastest[1] == 1, d$n_itr == 3)
cat("ok\n")
