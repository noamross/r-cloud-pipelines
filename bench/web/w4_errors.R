# What happens to 100 requests when 5 of them fail?
# Run from bench/: Rscript run_capped.R web/w4_errors.R
# The failing requests get 503 with "Retry-After: 1", either the first time only or always.
# Writes web/results/errors.csv: for each way the good answers that the caller holds after the call, whether an R error
# reached the caller, the requests that the server saw and the seconds. A way that has not ended after 15 seconds is
# stopped (ended = FALSE). Counts; the seconds are one run each and mostly waiting.
# Writes web/results/rate.csv: how many requests per second two ways of writing the same limit let through, with
# parallel requests and in a loop.
source("_common.R"); source("web/_web.R")
web_needs(c("webfakes", "curl", "jsonlite", "httr2", "callr"))
PKGS <- c("httr2", "curl", "webfakes")
OUT <- "web/results/errors.csv"
N <- 100; LIMIT <- 15

# Each way returns the number of good answers; an error is caught by the caller below
loop <- function(u, retry) {
  kept <- 0
  tryCatch(for (x in u) {
    req <- httr2::request(x)
    if (retry) req <- httr2::req_retry(req, max_tries = 3)
    httr2::req_perform(req); kept <- kept + 1
  }, error = function(e) kept <<- structure(kept, error = TRUE))
  kept
}
good <- function(resps) sum(vapply(resps, inherits, NA, "httr2_response"))
parallel <- function(u, ..., retry = NULL) {
  reqs <- lapply(u, httr2::request)
  if (!is.null(retry)) reqs <- lapply(reqs, function(r) do.call(httr2::req_retry, c(list(r), retry)))
  good(httr2::req_perform_parallel(reqs, progress = FALSE, ...))
}
get_all <- page_function("get_all") # the code of the page
files_of <- function(u) tempfile(rep("item", length(u)))
is_good <- function(files) sum(vapply(files, function(f) file.exists(f) && isTRUE(startsWith(readChar(f, 6, useBytes = TRUE), "{\"id\":")), NA))
ways <- list(
  "a loop of req_perform()" = function(u) loop(u, FALSE),
  "a loop with req_retry(max_tries = 3)" = function(u) loop(u, TRUE),
  "req_perform_parallel(), defaults" = function(u) parallel(u),
  "req_perform_parallel(on_error = \"continue\")" = function(u) parallel(u, on_error = "continue"),
  "req_perform_parallel() with req_retry(max_tries = 3)" = function(u) parallel(u, retry = list(max_tries = 3)),
  "req_perform_parallel() with req_retry(max_seconds = 5)" = function(u) parallel(u, retry = list(max_seconds = 5)),
  "req_perform_parallel() with req_retry(max_tries = 3, failure_threshold = 3)" = function(u) parallel(u, retry = list(max_tries = 3, failure_threshold = 3)),
  "get_all() of the page, 100 requests per second" = function(u) tryCatch(length(get_all(u, per_second = 100)), error = function(e) structure(0, error = TRUE)),
  "curl::multi_download()" = function(u) {
    f <- files_of(u); res <- curl::multi_download(u, f, progress = FALSE)
    structure(is_good(f), marked_ok = sum(res$success %in% TRUE & res$status_code >= 400))
  },
  "download.file(method = \"libcurl\") with all addresses" = function(u) {
    f <- files_of(u); failed <- FALSE
    tryCatch(utils::download.file(u, f, method = "libcurl", quiet = TRUE), error = function(e) failed <<- TRUE)
    structure(is_good(f), error = failed)
  })

srv <- web_server()
for (fail in c("once", "always")) for (w in names(ways)) {
  srv$reset()
  urls <- sprintf("%s/item/%d?fail=%s", srv$url, seq_len(N), fail)
  f <- ways[[w]]; environment(f) <- globalenv()
  s <- system.time(res <- tryCatch(callr::r(function(f, u, helpers) { list2env(helpers, globalenv()); suppressWarnings(f(u)) },
    list(f, urls, list(loop = loop, good = good, parallel = parallel, get_all = get_all, files_of = files_of, is_good = is_good)),
    libpath = .libPaths(), timeout = LIMIT), error = function(e) e))[["elapsed"]]
  ended <- !inherits(res, "callr_timeout_error")
  error <- ended && (inherits(res, "error") || isTRUE(attr(res, "error")))
  kept <- if (!ended || inherits(res, "error")) 0 else as.vector(res)
  row <- data.frame(topic = "web", task = paste("100 requests, 5 fail", fail), n = N, method = w, results_kept = kept, r_error = error,
    requests = srv$stats()$requests, ended = ended, seconds = s, marked_ok = if (is.numeric(res) && !is.null(attr(res, "marked_ok"))) attr(res, "marked_ok") else NA,
    packages = pkg_versions(PKGS))
  write_result(cbind(row, bench_env()), OUT)
  message(sprintf("  %-8s %-80s kept %3d, error %-5s requests %3d, ended %-5s %.1f s", fail, w, kept, error, row$requests, ended, s))
}

# "10 requests per second", written in two ways, each in a fresh process
limited <- function(u, capacity, fill_time_s, parallel) {
  reqs <- lapply(u, function(x) httr2::req_throttle(httr2::request(x), capacity = capacity, fill_time_s = fill_time_s))
  system.time(if (parallel) httr2::req_perform_parallel(reqs, progress = FALSE) else for (r in reqs) httr2::req_perform(r))[["elapsed"]]
}
n_rate <- 20
for (parallel in c(TRUE, FALSE)) for (limit in list(c(10, 1), c(1, 0.1))) {
  s <- callr::r(limited, list(sprintf("%s/item/%d", srv$url, seq_len(n_rate)), limit[1], limit[2], parallel), libpath = .libPaths())
  w <- sprintf("%s, capacity = %g, fill_time_s = %g", if (parallel) "req_perform_parallel()" else "a loop of req_perform()", limit[1], limit[2])
  write_result(cbind(data.frame(topic = "web", task = "20 requests, at most 10 per second", n = n_rate, method = w, seconds = s, per_second = n_rate / s,
    packages = pkg_versions(PKGS)), bench_env()), "web/results/rate.csv")
  message(sprintf("  %-60s %.1f requests per second", w, n_rate / s))
}
srv$stop()
