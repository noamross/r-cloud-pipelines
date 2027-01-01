# Are the faults that we know in other packages still there?
# Run from bench/: Rscript known_faults.R [lib=<folder>] [only=<package>,<package>]
#   lib    a library that is searched before the others
# Writes known_faults.csv, one row per package version and fault; a run replaces the rows of the same version.
# result: "still there", "repaired", "could not tell" (the control failed, or neither behaviour was seen) or
# "not installed". Needs callr; some faults need webfakes, a C++ compiler or a Fortran compiler.
# Each fault runs in a new R process. It returns `control` (the form that works did work), `there`, `repaired` and
# `seen`. It uses nothing from this script.

# name = list(package, fault, run, timed). A timed fault runs alone.
FAULTS <- list()
add_fault <- function(package, fault, run, timed = FALSE) FAULTS[[length(FAULTS) + 1]] <<- list(package = package, fault = fault, run = run, timed = timed)

add_fault("targets", "tar_repository_cas(consistent = FALSE, list = ) remembers the first 'not there'", function() {
  make <- function(with_list) {
    dir <- tempfile(); dir.create(dir); setwd(dir)
    writeLines(c('library(targets)', 'dir.create("cas", FALSE); dir.create("asked", FALSE)',
      'store <- tar_repository_cas(',
      '  upload = function(key, path) file.copy(path, file.path("cas", key)),',
      '  download = function(key, path) file.copy(file.path("cas", key), path),',
      '  exists = function(key) { before <- file.exists(file.path("asked", key)); file.create(file.path("asked", key)); before && file.exists(file.path("cas", key)) },',
      if (with_list) '  list = function(keys) keys[file.exists(file.path("cas", keys))],',
      '  consistent = FALSE)',
      'tar_option_set(repository = store, resources = tar_resources(network = tar_resources_network(seconds_timeout = 2, seconds_interval = 0.2)))',
      'list(tar_target(x, 1))'), "_targets.R")
    tryCatch({ targets::tar_make(reporter = "silent", callr_arguments = list(stderr = NULL)); "built" }, error = function(e) "failed")
  }
  without <- make(FALSE); with <- make(TRUE)
  list(control = without == "built", there = with == "failed", repaired = with == "built",
    seen = sprintf("an object that shows on the second look, time limit 2 s: target %s with list, %s without", with, without))
})

add_fault("crew", "a task over seconds_timeout ends with \"object 'status' not found\"", function() {
  x <- crew::crew_controller_local(workers = 1)
  x$start(); on.exit(x$terminate())
  pop <- function(...) tryCatch({
    x$push(...)
    x$wait(seconds_timeout = 20)
    task <- x$pop()
    list(status = task$status, error = as.character(task$error))
  }, error = function(e) list(failed = conditionMessage(e)))
  ok <- pop(command = 1 + 1, name = "quick")
  slow <- pop(command = Sys.sleep(10), name = "slow", seconds_timeout = 0.5)
  list(control = identical(ok$status, "success"), there = isTRUE(grepl("object 'status' not found", slow$failed)),
    repaired = grepl("time", toString(c(slow$status, slow$error))),
    seen = if (is.null(slow$failed)) sprintf("pop() returned status %s: %s", toString(slow$status), toString(slow$error)) else paste("pop() stopped:", slow$failed))
})

add_fault("httr2", "req_throttle(capacity = 1, fill_time_s = 0.1) sends less than 10 requests per second", function() {
  source("web/_web.R", local = FALSE)
  srv <- web_server(); on.exit(srv$stop())
  n <- 8
  seconds <- function(realm, parallel) {
    reqs <- lapply(sprintf("%s/item/%d", srv$url, seq_len(n)), function(u) {
      req <- httr2::request(u)
      if (is.null(realm)) req else httr2::req_throttle(req, capacity = 1, fill_time_s = 0.1, realm = realm)
    })
    system.time(if (parallel) httr2::req_perform_parallel(reqs, progress = FALSE) else for (r in reqs) httr2::req_perform(r))[["elapsed"]]
  }
  free <- seconds(NULL, TRUE)
  rate <- (n - 1) / c(parallel = seconds("a", TRUE), loop = seconds("b", FALSE))
  list(control = free < 0.5, there = any(rate < 6.5), repaired = all(rate > 7.5 & rate < 13),
    seen = sprintf("asked for 10 per second: %.1f with req_perform_parallel(), %.1f in a loop", rate[1], rate[2]))
}, timed = TRUE)

add_fault("httr2", "req_perform_parallel() repeats an always-503 request past req_retry(max_tries = 3)", function() {
  source("web/_web.R", local = FALSE)
  srv <- web_server(); on.exit(srv$stop())
  url <- paste0(srv$url, "/item/10?fail=always") # the server answers 503 with "Retry-After: 1"
  req <- httr2::req_retry(httr2::request(url), max_tries = 3)
  try(httr2::req_perform(req), silent = TRUE)
  loop <- srv$stats()$requests
  srv$reset()
  ended <- tryCatch({
    callr::r(function(req) { httr2::req_perform_parallel(list(req), on_error = "continue", progress = FALSE); TRUE },
      list(req), libpath = .libPaths(), timeout = 8)
  }, callr_timeout_error = function(e) FALSE)
  sent <- srv$stats()$requests
  list(control = loop == 3, there = sent > 3, repaired = ended && sent == 3,
    seen = sprintf("max_tries = 3: %d requests, %s (req_perform(): %d)", sent, if (ended) "ended" else "not ended after 8 s", loop))
})

add_fault("httr2", "req_perform_parallel(max_active = n) opens n + 1 requests", function() {
  source("web/_web.R", local = FALSE)
  srv <- web_server(); on.exit(srv$stop())
  urls <- sprintf("%s/item/%d?wait=0.3", srv$url, 1:9)
  pool <- curl::new_pool(total_con = 3, host_con = 3, multiplex = FALSE)
  for (u in urls) curl::multi_add(curl::new_handle(url = u), done = identity, pool = pool)
  curl::multi_run(pool = pool)
  curl_most <- srv$stats()$most
  srv$reset()
  done <- httr2::req_perform_parallel(lapply(urls, httr2::request), max_active = 3, progress = FALSE)
  most <- srv$stats()$most
  list(control = curl_most == 3 && length(done) == 9, there = most > 3, repaired = most == 3,
    seen = sprintf("max_active = 3: %d requests open at once (curl with 3 connections: %d)", most, curl_most))
})

add_fault("mirai", "the error of a task with a large object in .args arrives late", function() {
  mirai::daemons(1); on.exit(mirai::daemons(0))
  invisible(mirai::everywhere(NULL)[])
  fail <- function(i, b) stop("boom")
  environment(fail) <- globalenv()
  wait <- function(n, args) {
    big <- runif(n)
    s <- system.time(out <- if (args) mirai::mirai_map(1, fail, .args = list(b = big))[] else mirai::mirai_map(1, fail, b = big)[])[["elapsed"]]
    c(s, grepl("boom", paste(unlist(out), collapse = " ")))
  }
  by_name <- wait(3e5, FALSE); small <- wait(1e5, TRUE); large <- wait(3e5, TRUE)
  list(control = all(by_name[2], small[2], large[2]) && by_name[1] < 0.3,
    there = large[1] > 1 && large[1] > 4 * small[1], repaired = large[1] < 0.3,
    seen = sprintf("error after %.2f s with 1e5 numbers, %.2f s with 3e5 (passed by name: %.3f s)", small[1], large[1], by_name[1]))
}, timed = TRUE)

add_fault("Rcpp", "sourceCpp(cacheDir = ) runs old code when a changed file has an older or the same time", function() {
  file <- tempfile(fileext = ".cpp"); cache <- tempfile()
  build <- function(value, time) {
    writeLines(c("#include <Rcpp.h>", "// [[Rcpp::export]]", sprintf("int value() { return %d; }", value)), file)
    Sys.setFileTime(file, time)
    Sys.sleep(1.5) # make compares times in whole seconds: builds that follow too closely keep the old object file
    # a new process, so that only the cache folder remembers the build before
    callr::r(function(file, cache) { Rcpp::sourceCpp(file, cacheDir = cache); value() }, list(file, cache), libpath = .libPaths())
  }
  first <- build(1, Sys.time()); older <- build(2, Sys.time() - 86400); newer <- build(3, Sys.time() + 60)
  list(control = first == 1 && newer == 3, there = older == 1, repaired = older == 2,
    seen = sprintf("file changed from 1 to 2 with an older time: %d; to 3 with a newer time: %d", older, newer))
})

add_fault("cpp11", "writable::doubles v(x[\"a\"]) on a data frame column changes the caller's data", function() {
  run <- function(take) {
    cpp11::cpp_function(sprintf("double f(cpp11::data_frame x) { %s v[0] = 42; return v[0]; }", take), env = environment())
    df <- data.frame(a = c(1, 2, 3) + 0)
    c(returned = f(df), caller = df$a[1])
  }
  direct <- run('cpp11::writable::doubles v(x["a"]);')
  via <- run('cpp11::doubles r(x["a"]); cpp11::writable::doubles v(r);')
  list(control = all(via == c(42, 1)), there = all(direct == c(42, 42)), repaired = all(direct == c(42, 1)),
    seen = sprintf("the caller's value 1 is %g after the call (with an extra cpp11::doubles step: %g)", direct[["caller"]], via[["caller"]]))
})

add_fault("quickr", "a function that changes an argument changes the caller's vector", function() {
  direct <- quickr::quick(function(x) {
    declare(type(x = double(NA)))
    x[1] <- 42
    x
  })
  copy <- quickr::quick(function(x) {
    declare(type(x = double(NA)))
    y <- x
    y[1] <- 42
    y
  })
  run <- function(f) { x <- c(1, 2, 3) + 0; c(returned = f(x)[1], caller = x[1]) }
  via <- unname(run(copy)); got <- unname(run(direct))
  list(control = all(via == c(42, 1)), there = all(got == c(42, 42)), repaired = all(got == c(42, 1)),
    seen = sprintf("the caller's value 1 is %g after the call (with y <- x first: %g)", got[2], via[2]))
})

# TRUE only for a single TRUE: a missing or odd value never counts
verdict <- function(x) {
  if (!isTRUE(x$control) || isTRUE(x$there) == isTRUE(x$repaired)) "could not tell" else if (isTRUE(x$there)) "still there" else "repaired"
}

source_of <- function(d) {
  if (identical(d$RemoteType, "github")) sprintf("%s/%s@%s", d$RemoteUsername, d$RemoteRepo, substr(d$RemoteSha, 1, 10))
  else if (identical(d$Repository, "CRAN")) "CRAN" else "unknown"
}

# One row for one fault, with the first version of the package in .libPaths()
run_fault <- function(f, timeout = 120) {
  row <- function(version, source, result, seen) data.frame(package = f$package, version = version, source = source, fault = f$fault,
    result = result, seen = substr(gsub("\\s+", " ", seen), 1, 250), run_date = format(Sys.Date()))
  if (!nzchar(system.file(package = f$package, lib.loc = .libPaths()))) return(row("", "", "not installed", ""))
  d <- utils::packageDescription(f$package, lib.loc = .libPaths())
  run <- f$run; environment(run) <- globalenv()
  x <- tryCatch(callr::r(run, libpath = .libPaths(), timeout = timeout, env = c(callr::rcmd_safe_env(), TAR_ASK = "false", no_proxy = "127.0.0.1,localhost")),
    callr_timeout_error = function(e) list(seen = sprintf("stopped after %g s", timeout)),
    error = function(e) {
      while (!is.null(e$parent)) e <- e$parent
      list(seen = paste("error:", conditionMessage(e)))
    })
  row(d$Version, source_of(d), verdict(x), x$seen)
}

save_rows <- function(rows, file) {
  if (file.exists(file)) {
    old <- utils::read.csv(file, colClasses = "character")
    key <- function(d) paste(d$package, d$version, d$source, d$fault)
    rows <- rbind(old[!key(old) %in% key(rows), ], rows)
  }
  utils::write.csv(rows[order(rows$package, rows$fault, rows$source), ], file, row.names = FALSE)
}

main <- function(args) {
  value <- function(name) sub("^[^=]*=", "", grep(paste0("^", name, "="), args, value = TRUE))
  unknown <- args[!grepl("^(lib|only)=.", args)]
  if (length(unknown)) stop("unknown argument: ", toString(unknown), call. = FALSE)
  if (length(lib <- value("lib"))) {
    if (!dir.exists(lib)) stop("no such library: ", lib, call. = FALSE)
    .libPaths(c(lib, .libPaths()))
  }
  faults <- FAULTS
  if (length(only <- value("only"))) {
    only <- strsplit(only, ",")[[1]]
    missing <- setdiff(only, vapply(FAULTS, `[[`, "", "package"))
    if (length(missing)) stop("no fault for: ", toString(missing), call. = FALSE)
    faults <- Filter(function(f) f$package %in% only, FAULTS)
  }
  timed <- vapply(faults, `[[`, NA, "timed")
  rows <- c(parallel::mclapply(faults[!timed], run_fault, mc.cores = if (.Platform$OS.type == "windows") 1L else 2L, mc.preschedule = FALSE),
    lapply(faults[timed], run_fault))
  rows <- do.call(rbind, rows)
  for (i in seq_len(nrow(rows))) with(rows[i, ], cat(sprintf("%-8s %-11s %-14s %s: %s\n", package, version, result, fault, seen)))
  save_rows(rows, "known_faults.csv")
}

if (sys.nframe() == 0L) main(commandArgs(trailingOnly = TRUE))
