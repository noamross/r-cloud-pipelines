# How does a pipeline notice that data on a server have changed, and what does each way cost?
# Run from bench/: Rscript run_capped.R web/w3_changes.R
# Writes web/results/changes.csv: for each way and situation the requests and megabytes that the server saw, the
# targets that ran after the one that holds the download, whether the pipeline then has the data of the server, and
# whether tar_make() stopped. Counts, no times. The data are a CSV file of about 2 MB.
source("_common.R"); source("web/_web.R")
web_needs(c("webfakes", "curl", "jsonlite", "httr2", "targets", "tarchetypes", "callr"))
PKGS <- c("targets", "tarchetypes", "httr2", "curl", "webfakes")
OUT <- file.path(getwd(), "web/results/changes.csv") # the loop changes the folder
unlink(OUT)
AGE <- 15 # seconds after which tar_age() fetches again

fetch <- "fetch <- function(u) httr2::resp_body_string(httr2::req_perform(httr2::request(u)))"
cached <- function(on_error) sprintf("fetch_cached <- function(u) httr2::resp_body_string(httr2::req_perform(httr2::req_cache(httr2::request(u), 'http-cache', use_on_error = %s)))", on_error)
# Each way: definitions and the targets that hold the download, which is called `raw`
ways <- list(
  "plain target" = c(fetch, "tar_target(raw, fetch(URL))"),
  "tar_cue(mode = \"always\"), full download" = c(fetch, "tar_target(raw, fetch(URL), cue = tar_cue(mode = 'always'))"),
  "format = \"url\" and a target that downloads" = c(fetch, "tar_target(remote, URL, format = 'url'), tar_target(raw, fetch(remote))"),
  "tarchetypes::tar_download()" = c("", "tar_download(raw, URL, 'data.csv')"),
  "tar_cue(mode = \"always\") with httr2::req_cache()" = c(cached("FALSE"), "tar_target(raw, fetch_cached(URL), cue = tar_cue(mode = 'always'))"),
  "the same, req_cache(use_on_error = TRUE)" = c(cached("TRUE"), "tar_target(raw, fetch_cached(URL), cue = tar_cue(mode = 'always'))"),
  "tarchetypes::tar_age()" = c(fetch, sprintf("tar_age(raw, fetch(URL), age = as.difftime(%d, units = 'secs'))", AGE)))
holds <- c("raw", "raw_url", "remote") # targets of the download itself

# The version of the data that the target `rows` was built from
version_of <- "function(x) { if (length(x) == 1 && file.exists(x)) x <- readChar(x, 100) ; as.numeric(sub('\\\\D*?(\\\\d+),.*', '\\\\1', substr(x, 1, 100))) }"

for (w in names(ways)) {
  srv <- web_server()
  dir <- file.path(bench_scratch("web"), "w3"); unlink(dir, recursive = TRUE); dir.create(dir)
  script <- function(url) writeLines(c("library(targets); library(tarchetypes)", sprintf("URL <- Sys.getenv('URL', '%s')", url), ways[[w]][1],
    paste0("version_of <- ", version_of), "list(", ways[[w]][2], ", tar_target(rows, version_of(raw)))"), file.path(dir, "_targets.R"))
  make <- function(situation) {
    down <- situation == "the server is down"
    if (!down) srv$reset()
    failed <- inherits(try(targets::tar_make(reporter = "silent", callr_arguments = list(show = FALSE)), silent = TRUE), "try-error")
    st <- if (down) list(requests = NA, bytes = NA) else srv$stats(); p <- targets::tar_progress()
    has <- if (down) NA else tryCatch(targets::tar_read(rows) == st$version, error = function(e) FALSE)
    row <- data.frame(topic = "web", task = situation, n = 1, method = w, requests = st$requests, mb_moved = st$bytes / 1e6,
      downstream_ran = sum(p$progress == "completed" & !p$name %in% holds), has_new_data = has, stopped = failed, packages = pkg_versions(PKGS))
    write_result(cbind(row, bench_env()), OUT)
    message(sprintf("  %-46s %-34s requests %s, %.1f MB, downstream %d, new data %s, stopped %s", w, situation,
      format(row$requests), row$mb_moved, row$downstream_ran, has, failed))
  }
  old <- setwd(dir)
  # With validators (ETag and Last-Modified)
  srv$set("version=1&validators=1"); script(paste0(srv$url, "/data.csv"))
  make("first run"); make("nothing changed")
  srv$set("version=2"); make("the data changed")
  if (grepl("tar_age", w)) { Sys.sleep(AGE + 1); make("the data changed, and the age has passed") }
  # Without them: a pipeline of its own
  unlink(c("_targets", "http-cache", "data.csv"), recursive = TRUE); srv$set("version=1&validators=0")
  make("no ETag, no Last-Modified: first run")
  srv$set("version=2"); make("no ETag, no Last-Modified: the data changed")
  # The server is down, after a run that worked
  unlink(c("_targets", "http-cache", "data.csv"), recursive = TRUE); srv$set("version=2&validators=1")
  invisible(targets::tar_make(reporter = "silent"))
  if (grepl("tar_age", w)) Sys.sleep(AGE + 1)
  srv$stop(); make("the server is down") # the port of the stopped server refuses connections
  setwd(old)
}
