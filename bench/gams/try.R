# Try some engines while writing them: Rscript gams/try.R <pattern of engine names> [families, separated by ;] [main or curves] [rows]
# One time each, on a computer that may be busy. Writes nothing.
source("gams/_gams.R")
a <- commandArgs(TRUE); part <- function(i, default) if (length(a) >= i) a[i] else default
for (family in strsplit(part(2, paste(names(FAMILIES), collapse = ";")), ";")[[1]]) {
  p <- make_problem(family, structure = part(3, "main"), n = as.numeric(part(4, 2000))); cat(p$task, "\n")
  for (e in ENGINES[grepl(a[1], names(ENGINES))]) if (can(e, p)) tryCatch({
    t0 <- system.time(ready <- if (!is.null(e$prepare)) e$prepare(p))[[3]]
    t1 <- system.time(b <- suppressWarnings(e$fit(p, ready)))[[3]]; t2 <- system.time(r <- e$read(b, p))[[3]]; s <- score(r, p)
    cat(sprintf("  %-50s %6.1f + %6.2f + %5.2f s  ", e$name, t0, t1, t2), sprintf("%s %.3f", names(s), unlist(s))[!is.na(unlist(s))], " ", sprintf("%s %.3g", names(c(r$aux, r$info)), c(r$aux, r$info)), "\n")
  }, error = \(err) cat("  ", e$name, "FAILED:", gsub("\\s+", " ", conditionMessage(err)), "\n")) else if (p$family %in% e$families && p$structure %in% e$structures) cat("  ", e$name, "not installed\n")
}
