# run.mjs sources this inside webR before a script. webR's clock counts in steps of 1 ms, so short calls would read
# as 0: time comes from JavaScript's performance.now() instead. bench::mark() times single calls, so it is replaced
# by the rule of time_methods() in _common.R: calls are repeated until one timing takes 50 ms, the median of five
# such timings is kept, and a call slower than 4 s runs once. Memory is not measured.
utils::assignInNamespace("hires_time", function() as.numeric(webr::eval_js("performance.now()")) / 1000, "bench")
utils::assignInNamespace("mark", function(..., exprs = NULL, env = parent.frame()) {
  dots <- as.list(substitute(list(...)))[-1]
  given <- dots[intersect(names(dots), c("min_iterations", "max_iterations", "min_time", "iterations", "check", "memory", "filter_gc"))]
  exprs <- c(dots[setdiff(seq_along(dots), which(names(dots) %in% names(given)))], exprs)
  names <- if (is.null(names(exprs))) rep("", length(exprs)) else names(exprs)
  names[!nzchar(names)] <- vapply(exprs[!nzchar(names)], \(e) paste(deparse(e), collapse = " "), "")
  one <- function(e) {
    invisible(gc())
    batch <- function(k) { t0 <- bench::hires_time(); for (i in seq_len(k)) eval(e, env); bench::hires_time() - t0 }
    k <- 1; t <- batch(1)
    if (t >= 4) return(c(t, 1))
    while (t < 0.05 && k < 1e6) { k <- k * max(2, min(100, ceiling(0.06 / max(t, 1e-4)))); t <- batch(k) }
    times <- c(t, replicate(4, batch(k)))
    c(stats::median(times) / k, 5 * k)
  }
  done <- vapply(exprs, one, numeric(2))
  data.frame(expression = names, median = done[1, ], mem_alloc = NA_real_, n_itr = done[2, ], row.names = NULL)
}, "bench")
