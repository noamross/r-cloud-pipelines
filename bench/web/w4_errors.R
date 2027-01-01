# What happens to 100 requests when 5 of them fail?
# Run from bench/: Rscript run_capped.R web/w4_errors.R
# The failing requests get 503 with "Retry-After: 1", either the first time only or always.
# Writes web/results/errors.csv: for each way the good answers that the caller holds after the call, whether an R error
# reached the caller, the requests that the server saw and the seconds. A way that has not ended after 15 seconds is
# stopped (ended = FALSE). Counts; the seconds are one run each and mostly waiting.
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
# What failed is sent again, at most `tries` times in all. No request retries by itself, so the loop always ends.
again <- function(u, tries = 3) {
  reqs <- lapply(u, function(x) httr2::req_retry(httr2::request(x), max_tries = 1, is_transient = function(resp) FALSE))
  out <- vector("list", length(u)); todo <- seq_along(u)
  for (try in seq_len(tries)) {
    out[todo] <- httr2::req_perform_parallel(reqs[todo], on_error = "continue", progress = FALSE)
    todo <- todo[!vapply(out[todo], inherits, NA, "httr2_response")]
    if (!length(todo) || try == tries) break
    Sys.sleep(1)
  }
  good(out)
}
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
  "req_retry(is_transient = never), on_error = \"continue\", and a loop over what failed" = function(u) again(u),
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
    list(f, urls, list(loop = loop, good = good, parallel = parallel, again = again, files_of = files_of, is_good = is_good)),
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
srv$stop()
