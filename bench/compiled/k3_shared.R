# Does a compiled function read a vector in shared memory (mori, mizu) without a copy, and what does a write do?
# Run from bench/: Rscript run_capped.R compiled/k3_shared.R
# Tasks (results/shared.csv), one row per function, each in an R process of its own because some crash. Columns:
#   happened     reading: "no copy" or "copied". Writing: "copied" (it wrote to a copy of its own), "changed the
#                argument" (the vector that the function got now holds 42; the sharer's data do not), "changed the
#                shared data" (every process sees it), "crashed" or "does not compile"
#   private_mb   reading: private memory (uss) that the process has gained after the call; the vector has 153 MB
#   value_right  reading: the sum is right. Writing: the function saw its 42 and the data that were shared did not change
#   seconds      the call, without compiling
source("_common.R")
OUT <- "compiled/results/shared.csv"
PKGS <- c("mori", "mizu", "Rcpp", "cpp11", "quickr")
for (p in c("mori", "mirai", "callr", "ps")) if (!skip_msg(requireNamespace(p, quietly = TRUE), "k3_shared", paste(p, "not installed"))) quit(save = "no")
N <- 2e7
if (!skip_msg(fits(N * 8 / 2^20, 4), "k3_shared", "not enough memory")) quit(save = "no")

# Without a Fortran compiler quickr compiles nothing: that is not a result about a function
quickr_works <- requireNamespace("quickr", quietly = TRUE) && tryCatch({
  quickr::quick(function(x) { declare(type(x = double(NA))); out <- x[1]; out }); TRUE }, error = function(e) FALSE)
loop <- "double s = 0; for (R_xlen_t i = 0; i < x.size(); i++) s += %s[i]; return s;"
put <- "%s[0] = 42; return %s[0];"
rcpp <- function(arg, body) list(pkg = "Rcpp", code = sprintf("double f(%s) { %s }", arg, body))
cpp11 <- function(arg, body) list(pkg = "cpp11", code = sprintf("double f(%s) { %s }", arg, body))
quickr <- function(f) list(pkg = "quickr", code = f)
# The function gets a data frame with the vector as its column `a`
column <- function(take) c(cpp11("cpp11::data_frame x", paste(take, sprintf(put, "v", "v"))), df = TRUE)
reads <- list(
  "Rcpp, NumericVector" = rcpp("NumericVector x", sprintf(loop, "x")),
  "cpp11, doubles" = cpp11("cpp11::doubles x", sprintf(loop, "x")),
  "cpp11, doubles read through REAL_RO()" = cpp11("cpp11::doubles x", paste("const double* p = REAL_RO(x);", sprintf(loop, "p"))),
  "quickr" = quickr(function(x) {
    declare(type(x = double(NA)))
    s <- 0
    for (i in seq_along(x)) s <- s + x[i]
    s
  }))
writes <- list(
  "Rcpp, NumericVector" = rcpp("NumericVector x", sprintf(put, "x", "x")),
  "Rcpp, const NumericVector& and then NumericVector y = x" = rcpp("const NumericVector& x", paste("NumericVector y = x;", sprintf(put, "y", "y"))),
  "Rcpp, NumericVector y = Rcpp::clone(x)" = rcpp("NumericVector x", paste("NumericVector y = Rcpp::clone(x);", sprintf(put, "y", "y"))),
  "Rcpp, const double* p = REAL_RO(x)" = rcpp("SEXP x", paste("const double* p = REAL_RO(x);", sprintf(put, "p", "p"))),
  "cpp11, doubles" = cpp11("cpp11::doubles x", sprintf(put, "x", "x")),
  "cpp11, writable::doubles" = cpp11("cpp11::writable::doubles x", sprintf(put, "x", "x")),
  "cpp11, writable::doubles v(x[\"a\"]) of a data_frame" = column("cpp11::writable::doubles v(x[\"a\"]);"),
  "cpp11, doubles r(x[\"a\"]) first, then writable::doubles v(r)" = column("cpp11::doubles r(x[\"a\"]); cpp11::writable::doubles v(r);"),
  "quickr, returns x" = quickr(function(x) {
    declare(type(x = double(NA)))
    x[1] <- 42
    x
  }),
  "quickr, y <- x and then changes y" = quickr(function(x) {
    declare(type(x = double(NA)))
    y <- x
    y[1] <- 42
    y
  }),
  "quickr, returns one value of x" = quickr(function(x) {
    declare(type(x = double(NA)))
    x[1] <- 42
    out <- x[1]
    out
  }))

# In the child: compile, then call on x and see what the process holds afterwards
measure <- function(fn, x) {
  compile <- function() switch(fn$pkg,
    Rcpp = Rcpp::cppFunction(fn$code, env = environment()),
    cpp11 = { cpp11::cpp_function(fn$code, env = environment()); f },
    quickr = quickr::quick(fn$code))
  log <- file(nullfile(), "w"); sink(log); sink(log, type = "message")
  f <- tryCatch(compile(), error = function(e) NULL, finally = { sink(type = "message"); sink(); close(log) })
  if (is.null(f)) return(list(compiled = FALSE))
  uss <- function() { gc(); ps::ps_memory_full_info()[["uss"]] / 2^20 }
  first <- function() if (is.data.frame(x)) x$a[1] else x[1]
  force(first()); before <- uss()
  seconds <- system.time(value <- f(x))[["elapsed"]]
  list(compiled = TRUE, value = value[1], seconds = seconds, private_mb = uss() - before, argument = first())
}

# Runs in a new R process (the one that shares), which starts a worker when the case asks for one
case <- function(fn, n, where, measure) {
  x <- seq_len(n) / 7  # one allocation: a freed vector could hide a copy
  total <- sum(x)
  first <- x[1]
  environment(measure) <- globalenv()
  df <- isTRUE(fn$df)
  if (df) x <- data.frame(a = x)
  head1 <- function(v) if (is.data.frame(v)) v$a[1] else v[1]
  if (startsWith(where, "mizu")) {
    p <- mizu::mizu_pool(1L); on.exit(mizu::mizu_pool_stop(p))
    if (where == "mizu, one argument for two tasks") {
      # The first task writes, the second only reads the same argument
      task <- function(i, big, fn, measure) if (i == 1) measure(fn, big) else big[[1]][1]
      r <- tryCatch(mizu::mizu_collect(mizu::mizu_map(p, 1:2, task, big = x, fn = fn, measure = measure, .n_chunks = 2L), timeout = 120), error = function(e) conditionMessage(e))
      if (is.character(r)) return(list(crashed = r))
      return(c(r[[1]], list(total = total, unchanged = r[[2]] == first)))
    }
    r <- tryCatch(mizu::mizu_collect(mizu::mizu_submit(p, measure(fn, x), x = x, fn = fn, measure = measure), timeout = 120), error = function(e) conditionMessage(e))
    if (is.character(r)) return(list(crashed = r))
    return(c(r, list(total = total, unchanged = head1(x) == first)))
  }
  if (where == "ordinary") return(c(measure(fn, x), list(total = total, unchanged = head1(x) == first)))
  # The sharer keeps the ordinary vector: freed memory would take in a copy without a trace
  plain <- x; on.exit(stopifnot(NROW(plain) == n), add = TRUE)
  x <- mori::share(plain)
  if (where == "sharer") {
    r <- measure(fn, x)
    # What does another process see that maps the same memory now?
    seen <- callr::r(function(name) { v <- mori::map_shared(name); if (is.data.frame(v)) v$a[1] else v[1] }, list(mori::shared_name(x)), libpath = .libPaths())
    return(c(r, list(total = total, unchanged = seen == first)))
  }
  mirai::daemons(1); on.exit(mirai::daemons(0), add = TRUE)
  r <- mirai::mirai(measure(fn, x), x = x, fn = fn, measure = measure)[]
  if (mirai::is_error_value(r) || mirai::is_mirai_error(r)) return(list(crashed = paste(format(r), collapse = " ")))
  c(r, list(total = total, unchanged = head1(x) == first))
}

rows <- list()
run <- function(task, method, fn, where, write) {
  if (!requireNamespace(fn$pkg, quietly = TRUE) || (fn$pkg == "cpp11" && !requireNamespace("decor", quietly = TRUE)) || (fn$pkg == "quickr" && !quickr_works)) {
    message("skipping ", method, ": ", fn$pkg, " cannot compile here"); return(invisible())
  }
  r <- tryCatch(callr::r(case, list(fn, N, where, measure), libpath = .libPaths()), error = function(e) list(crashed = conditionMessage(e)))
  if (!is.null(r$crashed)) { happened <- "crashed"; mb <- s <- right <- NA
  } else if (!r$compiled) { happened <- "does not compile"; mb <- s <- right <- NA
  } else {
    mb <- round(r$private_mb); s <- r$seconds
    right <- if (write) isTRUE(r$value == 42 && r$unchanged) else isTRUE(all.equal(r$value, r$total))
    happened <- if (!write) { if (mb > N * 8 / 2^20 / 20) "copied" else "no copy"
    } else if (!r$unchanged && where != "ordinary") "changed the shared data" else if (r$argument == 42) "changed the argument" else "copied"
    if (write) mb <- NA  # a copy that a write made may be freed again: memory says nothing here
  }
  message(sprintf("  %-44s %-58s %-24s %5s MB  right %s", task, method, happened, mb, right))
  rows[[length(rows) + 1]] <<- data.frame(topic = "compiled", task = task, n = N, method = method, happened = happened,
    private_mb = mb, value_right = right, seconds = s, packages = pkg_versions(Filter(\(p) requireNamespace(p, quietly = TRUE), PKGS)))
}

for (op in c("reads", "writes")) {
  fns <- if (op == "reads") reads else writes
  write <- op == "writes"
  for (m in names(fns)) run(paste("mori", op, "in the process that shares", sep = ", "), m, fns[[m]], "sharer", write)
  for (m in names(fns)) run(paste("mori", op, "in a worker", sep = ", "), m, fns[[m]], "worker", write)
}
for (m in names(writes)) run("ordinary vector, writes", m, writes[[m]], "ordinary", TRUE)
if (requireNamespace("mizu", quietly = TRUE)) {
  for (m in names(reads)) run("mizu, reads, in a worker", m, reads[[m]], "mizu", FALSE)
  for (m in names(writes)) run("mizu, writes, in a worker", m, writes[[m]], "mizu", TRUE)
  for (m in grep("^Rcpp, Num|writable::doubles", names(writes), value = TRUE)) run("mizu, one argument for two tasks of mizu_map()", m, writes[[m]], "mizu, one argument for two tasks", TRUE)
} else message("skipping mizu: not installed")
write_result(cbind(do.call(rbind, rows), bench_env()), OUT)
