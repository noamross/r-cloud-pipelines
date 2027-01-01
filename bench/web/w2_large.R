# What is the fastest way to fetch a few large files, and which ways leave half a file without an error?
# Run from bench/: Rscript run_capped.R web/w2_large.R
# The server sends each answer at 2.5 MB per second.
# Writes web/results/large.csv (seconds for 6 files of 5 MB) and web/results/broken.csv (what each way does when the
# connection breaks at 60% of a 20 MB file, and how many MB it takes until the file is complete).
# The server speaks HTTP/1.1. libcurl then lets the first download of a new pool finish before it starts the others,
# unless multiplexing or waiting for it is switched off; two of the methods do that.
# Same result: the checksums of all files are identical() to those of the first method.
source("_common.R"); source("web/_web.R")
web_needs(c("webfakes", "httr2", "curl", "jsonlite", "mirai"))
PKGS <- c("httr2", "curl", "mirai", "webfakes")
MB <- 5; K <- 6; N <- K * MB
options(timeout = 300)

srv <- web_server()
urls <- sprintf("%s/file/%d?mb=%d&rate=2.5", srv$url, seq_len(K), MB)
invisible(curl::curl_fetch_memory(urls[1])) # the server makes the bytes before the timing starts
paths <- file.path(bench_scratch("web"), paste0("file", seq_len(K)))
sums <- function() { s <- unname(tools::md5sum(paths)); unlink(paths); s }

mirai::daemons(K) # as many workers as files
methods <- list(
  "download.file(), one after the other" = function() { for (i in seq_len(K)) utils::download.file(urls[i], paths[i], mode = "wb", quiet = TRUE); sums() },
  "download.file(method = \"libcurl\") with all addresses" = function() { utils::download.file(urls, paths, method = "libcurl", mode = "wb", quiet = TRUE); sums() },
  "curl::multi_download()" = function() { curl::multi_download(urls, paths, progress = FALSE); sums() },
  "curl::multi_download(multiplex = FALSE)" = function() { curl::multi_download(urls, paths, progress = FALSE, multiplex = FALSE); sums() },
  "httr2::req_perform_parallel(paths = )" = function() { httr2::req_perform_parallel(lapply(urls, httr2::request), paths = paths, progress = FALSE); sums() },
  "httr2::req_perform_parallel(paths = ) with req_options(pipewait = 0)" = function() { httr2::req_perform_parallel(lapply(urls, \(u) httr2::req_options(httr2::request(u), pipewait = 0)), paths = paths, progress = FALSE); sums() },
  "6 mirai workers, download.file() in each" = function() { mirai::mirai_map(data.frame(u = urls, p = paths), \(u, p) utils::download.file(u, p, mode = "wb", quiet = TRUE))[mirai::.stop]; sums() })
time_methods("web", "6 files of 5 MB, 2.5 MB per second for each connection", N, methods, "web/results/large.csv", PKGS, slow_s = 1)
srv$stop()

# The connection breaks at 60% ----
MB <- 20
# Without keep-alive the server closes the connection when the answer ends.
cut_srv <- web_server(keep_alive = FALSE)
open_srv <- no_length_server(MB)
path <- file.path(bench_scratch("web"), "half")
one <- function(u, p) httr2::req_perform(httr2::request(u), path = p)
ways <- list(
  "download.file()" = function(u, p) utils::download.file(u, p, mode = "wb", quiet = TRUE),
  "download.file(method = \"libcurl\") with all addresses" = function(u, p) utils::download.file(c(u, paste0(u, "&again=1")), c(p, paste0(p, "2")), method = "libcurl", mode = "wb", quiet = TRUE),
  "curl::curl_download()" = function(u, p) curl::curl_download(u, p),
  "curl::multi_download()" = function(u, p) curl::multi_download(u, p, progress = FALSE),
  "curl::multi_download(resume = TRUE)" = function(u, p) curl::multi_download(u, p, resume = TRUE, progress = FALSE),
  "httr2::req_perform(path = )" = one,
  "httr2::req_perform_parallel(paths = )" = function(u, p) httr2::req_perform_parallel(list(httr2::request(u)), paths = p, progress = FALSE),
  "httr2::req_perform_parallel(paths = , on_error = \"continue\")" = function(u, p) httr2::req_perform_parallel(list(httr2::request(u)), paths = p, on_error = "continue", progress = FALSE),
  "download.file() in a mirai worker" = function(u, p) mirai::mirai(utils::download.file(u, p, mode = "wb", quiet = TRUE), u = u, p = p)[])

# What one call tells the caller: an R error, or else only a value that says that it failed, or nothing
attempt <- function(way, url) {
  warned <- FALSE
  value <- withCallingHandlers(tryCatch(way(url, path), error = \(e) e), warning = \(w) { warned <<- TRUE; invokeRestart("muffleWarning") })
  error <- inherits(value, "condition")
  in_value <- (is.data.frame(value) && !all(value$success %in% TRUE)) || mirai::is_error_value(value) ||
    (is.list(value) && !is.data.frame(value) && any(vapply(value, inherits, NA, "error"))) || any(attr(value, "retvals") != 0)
  list(error = error, told = if (error) "error" else if (in_value) "only in the value" else if (warned) "only a warning" else "nothing")
}
left <- function() if (file.exists(path)) file.size(path) / 1e6 else 0
broken <- function(way_name, server, url, expect_mb) {
  way <- ways[[way_name]]
  unlink(c(path, paste0(path, "2")))
  cut_srv$reset()
  a <- attempt(way, url); first_mb <- left()
  total <- NA_real_; complete <- NA
  if (server == "states the length") {
    # Call the same again, as a pipeline does that failed: how much does the server send in the two calls?
    attempt(way, url)
    st <- cut_srv$stats()
    total <- st$bytes / 1e6; complete <- left() == expect_mb
    if (way_name == "download.file(method = \"libcurl\") with all addresses") total <- total - 2 * expect_mb # the second file, whole in both calls
  }
  message(sprintf("  %-62s %-18s told: %-18s left %4.1f MB, sent in two calls %s", way_name, server, a$told, first_mb, format(total)))
  write_result(cbind(data.frame(topic = "web", task = paste("connection breaks at 60% of a 20 MB file; the server", server), n = expect_mb, method = way_name,
    r_error = a$error, told = a$told, file_mb_left = first_mb, silent_half_file = !a$error && first_mb > 0 && first_mb < expect_mb,
    sent_mb_until_complete = total, complete_after_second_call = complete, packages = pkg_versions(PKGS)), bench_env()), "web/results/broken.csv")
}
for (w in names(ways)) {
  key <- paste0("cut", match(w, names(ways)))
  broken(w, "states the length", sprintf("%s/file/%s?mb=%d&cut=0.6", cut_srv$url, key, MB), MB)
  broken(w, "states no length", open_srv$url, MB)
}
mirai::daemons(0)
unlink(c(path, paste0(path, "2")))
cut_srv$stop(); open_srv$stop()
