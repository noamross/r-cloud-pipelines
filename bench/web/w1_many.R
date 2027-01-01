# What is the fastest way to send many small requests, and does waiting need more processes?
# Run from bench/: Rscript run_capped.R web/w1_many.R
# All requests go to a server on this computer that waits 100 ms before it answers.
# Writes web/results/many.csv (seconds), web/results/memory.csv (peak memory of all processes of one run, in a fresh
# R process), web/results/server.csv (the check of the server) and web/results/at_once.csv (most requests that the server had open at one time).
# Same result: the 200 values are identical() to those of the first method.
source("_common.R"); source("web/_web.R")
web_needs(c("webfakes", "httr2", "curl", "jsonlite", "mirai", "targets", "crew", "processx", "ps"))
source("targets_mech/_tm.R")
PKGS <- c("httr2", "curl", "jsonlite", "mirai", "webfakes")
OUT <- "web/results/many.csv"
N <- 200; WAIT <- 0.1
srv <- web_server()
urls <- sprintf("%s/item/%d?wait=%s", srv$url, seq_len(N), WAIT)

# The server must not be the limit: 50 requests at once must take not much more than one.
invisible(curl::curl_fetch_memory(urls[1]))
s <- system.time({
  pool <- curl::new_pool(total_con = 50, host_con = 50, multiplex = FALSE) # with multiplex, libcurl waits for the first answer before it opens the others
  for (u in urls[1:50]) curl::multi_add(curl::new_handle(url = u), done = identity, pool = pool)
  curl::multi_run(pool = pool)
})[["elapsed"]]
message(sprintf("server check: 50 requests of 100 ms at once took %.2f s", s))
write_result(cbind(data.frame(topic = "web", task = "server check: 50 requests of 100 ms at once", n = 50, method = "curl::multi_run(), 50 connections",
  median_s = s, packages = pkg_versions(c("curl", "webfakes"))), bench_env()), "web/results/server.csv")
stopifnot("the server is too slow for this benchmark" = s < 1)

# Each method is a function of the addresses. The mirai ones use workers that already run.
one_by_one <- list(
  "jsonlite::fromJSON(url) in a loop" = function(u) vapply(u, \(x) jsonlite::fromJSON(x)$value, 0, USE.NAMES = FALSE),
  "httr2::req_perform() in a loop" = function(u) vapply(u, \(x) httr2::resp_body_json(httr2::req_perform(httr2::request(x)))$value + 0, 0, USE.NAMES = FALSE),
  "httr2::req_perform_parallel(), 10 at once (default)" = function(u) vapply(httr2::req_perform_parallel(lapply(u, httr2::request), progress = FALSE), \(r) httr2::resp_body_json(r)$value + 0, 0),
  "httr2::req_perform_parallel(max_active = 50)" = function(u) vapply(httr2::req_perform_parallel(lapply(u, httr2::request), max_active = 50, progress = FALSE), \(r) httr2::resp_body_json(r)$value + 0, 0),
  "get_all() of the page, 10 requests per second" = local({
    get_all <- page_function("get_all")
    function(u) vapply(get_all(u), function(x) jsonlite::fromJSON(x)$value + 0, 0, USE.NAMES = FALSE)
  }),
  "curl::multi_download()" = function(u) {
    files <- tempfile(rep("item", length(u))); on.exit(unlink(files))
    res <- curl::multi_download(u, files, progress = FALSE); stopifnot(res$success, res$status_code == 200)
    vapply(files, \(f) jsonlite::fromJSON(f)$value + 0, 0, USE.NAMES = FALSE)
  },
  "download.file(method = \"libcurl\") with all addresses" = function(u) {
    files <- tempfile(rep("item", length(u))); on.exit(unlink(files))
    utils::download.file(u, files, method = "libcurl", quiet = TRUE)
    vapply(files, \(f) jsonlite::fromJSON(f)$value + 0, 0, USE.NAMES = FALSE)
  })
workers <- list(
  "4 mirai workers, 1 request at a time in each" = function(u) unlist(mirai::mirai_map(u, \(x) httr2::resp_body_json(httr2::req_perform(httr2::request(x)))$value + 0)[], use.names = FALSE),
  "4 mirai workers, 10 at once in each" = function(u) unlist(mirai::mirai_map(split(u, rep(1:4, each = length(u) / 4)), \(v)
    vapply(httr2::req_perform_parallel(lapply(v, httr2::request), progress = FALSE), \(r) httr2::resp_body_json(r)$value + 0, 0))[], use.names = FALSE))

mirai::daemons(4)
invisible(mirai::everywhere({ library(httr2) })[])
methods <- lapply(c(one_by_one, workers), \(f) { force(f); \() f(urls) })
time_methods("web", "200 requests of 100 ms", N, methods, OUT, PKGS, reps = 3, slow_s = 3)
mirai::daemons(0)

# Memory: each method once in a fresh R process, with the workers that it needs. The same run counts the most requests
# that the server had open at one time. A loop reaches its peak early, so it runs on the first 40 addresses, as does get_all(),
# which waits for its limit.
peak_mb <- function(f, u, n_workers) {
  marker <- ps::ps_mark_tree()
  p <- callr::r_bg(function(f, u, n_workers) {
    if (n_workers) mirai::daemons(n_workers)
    f(u)
    Sys.sleep(0.5)
  }, list(f, u, n_workers), libpath = .libPaths())
  rss <- 0; pss <- if (Sys.info()[["sysname"]] == "Linux") 0 else NA_real_
  while (p$is_alive()) {
    hs <- ps::ps_find_tree(marker)
    rss <- max(rss, sum(vapply(hs, \(h) tryCatch(ps::ps_memory_info(h)[["rss"]], error = \(e) 0), 0)) / 2^20)
    pss <- max(pss, pss_mb(hs))
    Sys.sleep(0.02)
  }
  p$get_result()
  c(rss = rss, pss = pss)
}
for (m in names(methods)) {
  f <- c(one_by_one, workers)[[m]]
  srv$reset()
  mem <- peak_mb(f, if (grepl("in a loop|get_all", m)) urls[1:40] else urls, if (m %in% names(workers)) 4 else 0)
  write_result(cbind(data.frame(topic = "web", task = "200 requests of 100 ms", n = N, method = m, at_once = srv$stats()$most,
    packages = pkg_versions(PKGS)), bench_env()), "web/results/at_once.csv")
  message(sprintf("  memory %-52s %5.0f MB", m, if (is.na(mem[["pss"]])) mem[["rss"]] else mem[["pss"]]))
  write_result(cbind(data.frame(topic = "web", task = "200 requests of 100 ms", n = N, method = m, rss_mb = mem[["rss"]], pss_mb = mem[["pss"]],
    packages = pkg_versions(PKGS)), bench_env()), "web/results/memory.csv")
}

# The same requests in a pipeline: the time of one tar_make() that builds everything
fetch <- "get_values <- function(u, at_once = 10) vapply(httr2::req_perform_parallel(lapply(u, httr2::request), max_active = at_once, progress = FALSE), function(r) httr2::resp_body_json(r)$value + 0, 0)"
head_of <- function(nproc) c(tm_prelude(nproc = nproc), sprintf("urls <- sprintf('%s/item/%%d?wait=%s', seq_len(%d))", srv$url, WAIT, N), fetch)
pipelines <- list(
  "one target, 50 at once" = list(head_of(1), "list(tar_target(values, get_values(urls, 50)))"),
  "20 branches of 10 requests, 4 crew workers" = list(head_of(NP4), "list(tar_target(group, split(urls, rep(1:20, each = 10)), iteration = 'list'), tar_target(values, get_values(unlist(group)), pattern = map(group)))"),
  "one branch per request, 4 crew workers" = list(head_of(NP4), "list(tar_target(url, urls), tar_target(values, get_values(url), pattern = map(url)))"))
in_pipeline <- lapply(pipelines, function(p) { force(p); function() {
  r <- tm_run("web1", paste(c(p[[1]], p[[2]]), collapse = "\n"), after = "res$values <- unname(unlist(tar_read(values)))", timeout = 300)
  if (isTRUE(r$capped)) stop("stopped at the memory cap")
  mem <- c(rss = r$peak_rss_mb, pss = if (Sys.info()[["sysname"]] == "Linux") r$pss_peak_mb else NA)
  write_result(cbind(data.frame(topic = "web", task = "200 requests of 100 ms in a pipeline", n = N, method = current, rss_mb = mem[["rss"]], pss_mb = mem[["pss"]],
    packages = pkg_versions(c("targets", "crew", "httr2"))), bench_env()), "web/results/memory.csv")
  structure(r$values, seconds = r$wall)
} })
# the name of the running method, for its memory row
named <- Map(function(m, f) { force(m); force(f); function() { current <<- m; f() } }, names(in_pipeline), in_pipeline)
time_methods("web", "200 requests of 100 ms in a pipeline", N, named, OUT, c("targets", "crew", "httr2"), reps = 3, slow_s = 3)
srv$stop()
