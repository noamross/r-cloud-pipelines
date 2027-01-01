# Runs the code blocks of the skill's references that readers copy, on small data.
# Run from bench/: Rscript tests/test_references.R   (prints "ok" or stops; cases whose packages are missing are skipped)
source("_common.R")
suppressPackageStartupMessages(library(targets)); set.seed(1)
Sys.setenv(TAR_ASK = "false", R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep)) # workers find the optional packages too
skill <- normalizePath("../skills/targets-performance", "/")
source("tests/_blocks.R")
bench <- getwd()
o4_script <- normalizePath("optimize/o4_special.R")
run <- function(code, ...) { e <- list2env(list(...), parent = globalenv()); out <- utils::capture.output(eval(parse(text = code, keep.source = FALSE), e)); e }
# Definitions first, then the targets of a block in a list
as_pipeline <- function(code) { x <- as.list(parse(text = code, keep.source = FALSE)); def <- vapply(x, \(e) identical(e[[1]], quote(`<-`)), NA); text <- \(e) paste(deparse(e), collapse = "\n"); c(vapply(x[def], text, ""), "list(", paste(vapply(x[!def], text, ""), collapse = ",\n"), ")") }
build <- function(...) {
  writeLines(c("library(targets)", ...), "_targets.R"); utils::capture.output(tar_make(reporter = "silent"), type = "message")
  p <- tar_progress(); stopifnot(p$progress %in% c("completed", "skipped")); p$name[p$progress == "completed"]
}
with_env <- function(name, value, expr) { do.call(Sys.setenv, stats::setNames(list(value), name)); on.exit(Sys.unsetenv(name)); expr }

cases <- list(
  "collapse: models, identical rows and weights" = function() {
    code <- block("models", "collapse::GRP"); second <- grep("^# numeric outcome", code); n <- 5000
    d <- data.frame(f1 = sample(letters[1:3], n, TRUE), f2 = sample(letters[1:3], n, TRUE), x = sample(5, n, TRUE)); d$y <- stats::rbinom(n, 1, 0.3 + 0.2 * (d$f1 == "a"))
    e <- run(code[seq_len(second - 1)], d = d); full <- glm(y ~ f1 + f2, binomial, d)
    stopifnot(all.equal(coef(e$fit), coef(full), tolerance = 1e-6), all.equal(vcov(e$fit), vcov(full), tolerance = 1e-3))
    d$y <- d$x + stats::rnorm(n); e <- run(code[second:length(code)], d = d); full <- lm(y ~ f1 + x, d)
    stopifnot(all.equal(coef(e$fit), coef(full)), all.equal(e$se, sqrt(diag(vcov(full)))))
  },
  "nanoparquet, duckdb: shared-inputs, one parquet file" = function() {
    build("make_big <- function() data.frame(id = 1:10, key = rep(c('a', 'b'), 5), x1 = 1:10, x2 = 1, other = 'z')", block("shared-inputs", "read_part(big_file"))
    stopifnot(tar_read(total_a)[["x1"]] == 25, identical(names(tar_read(cols)), c("x1", "x2")))
  },
  "mori, qs2: shared-inputs, shared memory" = function() {
    build("make_big <- function() data.frame(x = 1:1e5 / 7); summarise_a <- function(d) sum(d$x); summarise_b <- function(d) transform(d, z = 1)", sub("R/formats.R", file.path(skill, "scripts/formats.R"), block("shared-inputs", "format_qs_shared,"), fixed = TRUE))
    read <- callr::r(\(d) { setwd(d); list(targets::tar_read(a), targets::tar_read(b)$x) }, list(getwd()), env = c(callr::rcmd_safe_env(), TAR_ASK = "false")) # a new session: real data, not the name of a region
    stopifnot(identical(read[[2]], 1:1e5 / 7), identical(read[[1]], sum(1:1e5 / 7)))
  },
  "Rcpp: compiled-code, a function that compiles itself" = function() {
    build(block("compiled-code", "compiles once in each R session"), "list(tar_target(a, total(c(1.5, 2, 3))))"); stopifnot(tar_read(a) == 6.5)
  },
  "Rcpp: compiled-code, code in a file and a cache folder" = function() {
    dir.create("src"); source_of <- \(times) writeLines(sub("return s;", sprintf("return %d * s;", times), block("compiled-code", "src/total.cpp", "cpp"), fixed = TRUE), "src/total.cpp")
    source_of(1); code <- block("compiled-code", "sum_file <- function"); build(code); stopifnot(tar_read(sum_x) == sum(1:1000))
    source_of(2); stopifnot("sum_x" %in% build(code), tar_read(sum_x) == 2 * sum(1:1000), !"sum_x" %in% build(code))
    source_of(3); Sys.setFileTime("src/total.cpp", Sys.time() - 86400); stopifnot("sum_x" %in% build(code), tar_read(sum_x) == 3 * sum(1:1000))
    header <- function(times, code) { writeLines(sprintf("#define TIMES %d", times), "src/own.h"); build(sub('"src/total.cpp"', 'c("src/total.cpp", "src/own.h")', code, fixed = TRUE)) }
    writeLines(c('#include "own.h"', sub("return s;", "return TIMES * s;", block("compiled-code", "src/total.cpp", "cpp"), fixed = TRUE)), "src/total.cpp")
    header(4, code); stopifnot(tar_read(sum_x) == 4 * sum(1:1000)); stopifnot("sum_x" %in% header(5, code), tar_read(sum_x) == 5 * sum(1:1000))
  },
  "cpp11, decor, brio, desc: compiled-code, a copy of a column in two steps" = function() {
    code <- paste(block("compiled-code", "first_to_42", "cpp"), collapse = "\n")
    e <- new.env(); cpp11::cpp_function(code, env = e); d <- data.frame(a = c(1, 2)); stopifnot(e$first_to_42(d) == 42, d$a == c(1, 2))
    cpp11::cpp_function(sub("cpp11::data_frame d", "cpp11::list d", sub('d["a"]', "d[0]", code, fixed = TRUE), fixed = TRUE), env = e)
    l <- list(c(1, 2)); stopifnot(e$first_to_42(l) == 42, l[[1]] == c(1, 2))
  },
  "Rcpp: compiled-code, a package and its sources" = function() {
    dir.create("mypkg/src", recursive = TRUE); dir.create("lib")
    writeLines(c("Package: mypkg", "Version: 0.1.0", "Title: One", "Description: One.", "License: MIT", "LinkingTo: Rcpp", "Imports: Rcpp"), "mypkg/DESCRIPTION")
    writeLines(c("useDynLib(mypkg, .registration = TRUE)", "importFrom(Rcpp, sourceCpp)", "export(total)"), "mypkg/NAMESPACE")
    write <- function(times) writeLines(c("#include <Rcpp.h>", "// [[Rcpp::export]]", sprintf("double total(Rcpp::NumericVector x) { double s = 0; for (double v : x) s += v; return %d * s; }", times)), "mypkg/src/total.cpp")
    write(1); Rcpp::compileAttributes("mypkg")
    install <- function() callr::rcmd("INSTALL", c("--preclean", paste0("--library=", normalizePath("lib")), "mypkg"), fail_on_status = TRUE)
    libs <- paste(c(normalizePath("lib"), .libPaths()), collapse = .Platform$path.sep); code <- block("compiled-code", "mypkg_src")
    old <- .libPaths(); env <- Sys.getenv("R_LIBS"); on.exit({ .libPaths(old); Sys.setenv(R_LIBS = env) })
    .libPaths(c(normalizePath("lib"), old)); Sys.setenv(R_LIBS = libs) # tar_make() and R CMD INSTALL find mypkg
    install(); build(code); stopifnot(tar_read(sum_x) == sum(1:1000))
    Sys.sleep(1.1); write(2)  # file times in whole seconds on some systems
    stopifnot(inherits(try(build(code), silent = TRUE), "try-error"), tar_read(sum_x) == sum(1:1000))
    install(); stopifnot("sum_x" %in% build(code), tar_read(sum_x) == 2 * sum(1:1000))
  },
  "nanoparquet: iteration, content hash in the file name" = function() {
    code <- as_pipeline(block("iteration", "tools::md5sum")); build("make_big <- function() data.frame(x = 1:3)", code); one <- tar_read(big_file)
    build("make_big <- function() data.frame(x = 1:4)", code); stopifnot(file.exists(one), tar_read(big_file) != one, length(list.files("data")) == 2)
  },
  "tarchetypes: iteration, fetch on request" = function() {
    code <- \(v) c(sprintf("download_data <- function(as_of) %d", v), "list(", block("iteration", "tar_cue_force"), ")")
    build(code(1)); stopifnot(!length(build(code(2))), tar_read(raw) == 1)
    stopifnot(with_env("UPDATE", "1", "raw" %in% build(code(2))), tar_read(raw) == 2)
  },
  "duckdb, nanoparquet: query-order, COPY" = function() {
    nanoparquet::write_parquet(data.frame(id = 3:1, x = 1:3, y = 0.5), "big.parquet")
    stopifnot(nanoparquet::read_parquet(run(block("query-order", "COPY (SELECT"))$write_query("big.parquet", "out.parquet"))$id == 1:3)
  },
  "mirai: parallelism, random numbers in chunks" = function() {
    code <- c("simulate_one <- function(id, lookup) stats::rnorm(1) + lookup[[id]]", block("parallelism", "simulate_all <- function"), "list(tar_target(lookup, as.list(1:120)), tar_target(sims, simulate_all(seq_along(lookup), lookup)))")
    r <- lapply(c("1", "2"), \(w) { unlink("_targets", recursive = TRUE); with_env("NPROC_INNER", w, build(code)); tar_read(sims) })
    stopifnot(length(r[[1]]) == 120, identical(r[[1]], r[[2]]))
  },
  "mizu: parallelism, pool in a target" = function() {
    code <- c("score_one <- function(id, lookup) id * lookup", block("parallelism", "score_all <- function"), "list(tar_target(s, score_all(1:50 + 0, 2)))")
    r <- lapply(c("1", "2"), \(w) { unlink("_targets", recursive = TRUE); with_env("NPROC_INNER", w, build(code)); tar_read(s) })
    stopifnot(identical(r[[1]], 1:50 * 2), identical(r[[1]], r[[2]]))
  },
  "crew: parallelism, worker count from the environment" = function() {
    code <- c(block("parallelism", "crew_controller_local(workers = nproc"), "list(tar_target(who, Sys.getpid()), tar_target(main, Sys.getenv('MAIN_PID')))")
    with_env("NPROC", "2", build("Sys.setenv(MAIN_PID = Sys.getpid())", code)); stopifnot(tar_read(who) != as.integer(tar_read(main)))
    unlink("_targets", recursive = TRUE); build("Sys.setenv(MAIN_PID = Sys.getpid())", code); stopifnot(tar_read(who) == as.integer(tar_read(main)))
  },
  "crew, autometric: memory, backup controller and memory log" = function() {
    build(block("memory", "crew_options_metrics"), "list(tar_target(a, { Sys.sleep(2.5); 1 }))"); stopifnot(length(list.files("logs", recursive = TRUE)) > 0)
  },
  "nanoparquet, tarchetypes: storage-formats, partial load from the store" = function() {
    build("make_big <- function() data.frame(x1 = 1:3, x2 = 4:6, z = 'a')", as_pipeline(block("storage-formats", "tar_path_target(big, store"))); stopifnot(identical(names(tar_read(two_cols)), c("x1", "x2")))
  },
  "webfakes, httr2: web-requests, all answers or an error that ends" = function() {
    source(file.path(bench, "web", "_web.R"), local = TRUE); srv <- web_server(); on.exit(srv$stop())
    get_all <- run(block("web-requests", "get_all <- function"))$get_all
    it <- \(i, q = "") sprintf("%s/item/%d%s", srv$url, i, q)
    # the limit: not faster than it allows, and not much slower (httr2 counts in whole seconds)
    httr2:::throttle_reset(); s <- system.time(a <- get_all(it(1:60), per_second = 20))[["elapsed"]]
    stopifnot(grepl('"id"', a), length(a) == 60, s > 0.9, s < 6)
    srv$reset(); a <- get_all(it(1:30, "?fail=once"), per_second = 100); stopifnot(grepl('"id"', a), srv$stats()$requests == 32)
    warned <- character()
    a <- withCallingHandlers(get_all(c(it(1:3), paste0(srv$url, "/nothing"), it(5)), per_second = 100), warning = \(w) { warned <<- c(warned, conditionMessage(w)); invokeRestart("muffleWarning") })
    stopifnot(identical(is.na(a), c(FALSE, FALSE, FALSE, TRUE, FALSE)), length(warned) == 1, grepl("^nothing at 1 of 5 addresses", warned))
    r <- tryCatch(get_all(it(1:30, "?fail=always"), per_second = 100), error = conditionMessage); stopifnot(grepl("^2 of 30 requests failed", r))
    stopifnot(grepl("^1 of 1 requests failed", tryCatch(get_all("http://127.0.0.1:9/x", tries = 1), error = conditionMessage)))
    stopifnot(identical(get_all(character()), character()), identical(get_all(it(1)), '{"id":1,"value":2}'))
    # 400: asking again does not help, so it is sent once
    app <- webfakes::new_app(); app$locals$n <- 0
    app$get("/bad", function(req, res) { req$app$locals$n <- req$app$locals$n + 1; res$set_status(400)$send("bad") })
    app$get("/n", function(req, res) res$send(as.character(req$app$locals$n)))
    p <- webfakes::new_app_process(app); on.exit(p$stop(), add = TRUE)
    r <- tryCatch(get_all(p$url("/bad")), error = conditionMessage)
    stopifnot(grepl("400", r), rawToChar(curl::curl_fetch_memory(p$url("/n"))$content) == "1")
  },
  "webfakes, curl: web-requests, whole files or none" = function() {
    source(file.path(bench, "web", "_web.R"), local = TRUE); srv <- web_server(keep_alive = FALSE); on.exit(srv$stop())
    fetch_files <- run(block("web-requests", "fetch_files <- function"))$fetch_files
    failed <- \(...) tryCatch({ fetch_files(...); "no error" }, error = conditionMessage)
    u <- paste0(srv$url, c("/file/a?mb=1&cut=0.6", "/file/b?mb=1"))
    stopifnot(grepl("^1 of 2 downloads failed", failed(u, c("a", "b"))), !file.exists("a"), file.size("a.part") == 6e5, file.size("b") == 1e6)
    stopifnot(identical(fetch_files(u[1], "a"), "a"), file.size("a") == 1e6, !file.exists("a.part"), unname(tools::md5sum("a")) == unname(tools::md5sum("b")))
    stopifnot(grepl("downloads failed", failed(u[2], "d", sizes = 2e6)), !file.exists("d"), !file.exists("d.part"), identical(fetch_files(character(), character()), character()))
  },
  "webfakes, curl: web-requests, servers that compress or ignore Range" = function() {
    fetch_files <- run(block("web-requests", "fetch_files <- function"))$fetch_files
    body <- charToRaw(paste(sample(letters, 2e5, TRUE), collapse = ""))
    app <- webfakes::new_app(); app$locals$body <- body; app$locals$small <- memCompress(body, "gzip")
    # compressed when asked for it (memCompress writes zlib, "deflate" in HTTP); honours Range on what it sends
    app$get("/z", function(req, res) {
      b <- req$app$locals$body; enc <- req$get_header("Accept-Encoding")
      if (!is.null(enc) && grepl("deflate", enc)) { b <- req$app$locals$small; res$set_header("Content-Encoding", "deflate") }
      r <- req$get_header("Range")
      if (!is.null(r)) {
        from <- as.numeric(sub("bytes=([0-9]+)-.*", "\\1", r)); if (from >= length(b)) return(res$set_status(416)$send("no"))
        res$set_status(206)$set_header("Content-Range", sprintf("bytes %.0f-%.0f/%.0f", from, length(b) - 1, length(b))); b <- b[(from + 1):length(b)]
      }
      res$set_header("Content-Type", "text/plain")$send(b)
    })
    app$get("/norange", function(req, res) res$set_header("Content-Type", "text/plain")$send(req$app$locals$body))
    p <- webfakes::new_app_process(app); on.exit(p$stop())
    failed <- \(...) tryCatch({ fetch_files(...); "no error" }, error = conditionMessage)
    whole <- \(path) identical(readBin(path, "raw", 1e6), body) && !file.exists(paste0(path, ".part"))
    writeBin(body[1:60000], "a.part"); fetch_files(p$url("/z"), "a"); stopifnot(whole("a"))
    # half a file and no Range, or a whole file left as .part: one call fails and clears it, the next one works
    writeBin(body[1:60000], "b.part"); writeBin(body, "c.part")
    stopifnot(grepl("downloads failed", failed(p$url("/norange"), "b")), !file.exists("b.part"), grepl("status 416", failed(p$url("/z"), "c")), !file.exists("c.part"))
    fetch_files(p$url("/norange"), "b"); fetch_files(p$url("/z"), "c"); stopifnot(whole("b"), whole("c"))
    for (i in 1:2) stopifnot(grepl("status 404", failed(p$url("/none"), "d")), !file.exists("d"), !file.exists("d.part"))
    stopifnot(grepl("downloads failed", failed("http://127.0.0.1:9/x", "e")), !file.exists("e"), !file.exists("e.part"))
    stopifnot(grepl("^1 of 2", failed(c(p$url("/z"), p$url("/none")), c("f", "g"))), whole("f"), !file.exists("g"), !file.exists("g.part"))
  },
  "webfakes, httr2: web-requests, groups of requests in branches" = function() {
    source(file.path(bench, "web", "_web.R"), local = TRUE); srv <- web_server(); on.exit(srv$stop())
    code <- sub("https://example.org", srv$url, block("web-requests", "iteration = \"list\""), fixed = TRUE)
    build(block("web-requests", "get_all <- function"), code); stopifnot(length(tar_read(found)) == 200, length(tar_read(answers)) == 200, grepl('"id":200,', tar_read(answers)[200]))
  },
  "webfakes, httr2, tarchetypes: web-requests, data that change" = function() {
    source(file.path(bench, "web", "_web.R"), local = TRUE); srv <- web_server(); on.exit(srv$stop())
    here <- \(mark) sub("https://example.org", srv$url, block("web-requests", mark), fixed = TRUE)
    for (mark in c("tar_download(raw", "get_cached <- function", "tar_age(raw")) {
      unlink(c("_targets", "http-cache", "data.csv"), recursive = TRUE); srv$set("version=1")
      code <- c(block("web-requests", "get_all <- function"), here(mark))
      build(code); stopifnot(tar_read(rows)$version[1] == 1); srv$set("version=2")
      ran <- build(code); stopifnot(tar_read(rows)$version[1] == if (mark == "tar_age(raw") 1 else 2, ("rows" %in% ran) == (mark != "tar_age(raw"))
    }
  },
  "stats: storage-formats, small model object" = function() {
    raw <- data.frame(x1 = stats::rnorm(1e5), x2 = stats::rnorm(1e5)); raw$y <- raw$x1 + stats::rnorm(1e5); fit <- run(block("storage-formats", "fit_model <- function(raw)"), prepare = identity)$fit_model(raw)
    full <- lm(y ~ x1 + x2, raw); stopifnot(all.equal(coef(fit), coef(full)), all.equal(predict(fit, raw[1:5, ]), predict(full, raw[1:5, ])), is.null(fit$model), length(serialize(fit, NULL)) < 0.7 * length(serialize(full, NULL)))
  },
  "ggplot2: storage-formats, plot late" = function() stopifnot(ggplot2::is_ggplot(run(grep("^(plot_means|  ggplot2::ggplot|\\})", block("storage-formats", "plot_means <- function"), value = TRUE)[1:3])$plot_means(data.frame(g = 1:2, y = 1:2)))),
  "RTMB, survival: optimizers, gradient from RTMB" = function() {
    n <- 2000; X <- cbind(1, stats::runif(n), sample(2000:2024, n, TRUE)); logt <- drop(X %*% c(-37, 0.5, 0.02)) + 0.7 * log(stats::rexp(n)); logc <- 3.5 + 0.7 * log(stats::rexp(n))
    event <- as.numeric(logt <= logc); logt <- pmin(logt, logc); e <- run(block("optimizers", "RTMB::MakeADFun(nll"), X = X, logt = logt, event = event)
    ref <- survival::survreg(survival::Surv(exp(logt), event) ~ X - 1); stopifnot(abs(e$b - coef(ref)) < 0.01 * sqrt(diag(vcov(ref)))[1:3])
  },
  "collapse: optimizers, raking to margins" = function() {
    rake <- run(block("optimizers", "rake <- function(w, g, totals"))$rake
    # names decide, not the order: collapse sorts capital letters first, sort() does not
    g <- list(c("apple", "Banana", "cherry"), c("x", "y", "y")); totals <- list(c(cherry = 30, apple = 50, Banana = 100), c(y = 130, x = 50))
    stopifnot(all.equal(rake(c(1, 1, 1), g, totals), c(50, 100, 30)))
    fails <- function(message, w = c(1, 1, 1), groups = g, t = totals, ...) { e <- try(rake(w, groups, t, ...), silent = TRUE); stopifnot(inherits(e, "try-error"), grepl(message, e)) }
    fails("names of the totals", t = list(c(50, 100, 30), totals[[2]]))
    fails("names of the totals", t = list(totals[[1]][-1], totals[[2]]))
    fails("names of the totals", t = list(c(totals[[1]], date = 1), totals[[2]]))
    fails("NA in a margin", groups = list(c("apple", NA, "cherry"), g[[2]]))
    fails("same total", t = list(totals[[1]], c(y = 130, x = 51)))
    fails("no weight", w = c(0, 1, 1))
    fails("did not converge", groups = list(c("a", "a", "b"), c("x", "y", "y")), t = list(c(a = 2, b = 1), c(x = 1.5, y = 1.5)), maxit = 1)
    # the benchmark measures the code of the page
    o4 <- Filter(\(e) identical(e[[1]], quote(`<-`)) && identical(e[[2]], quote(rake)), as.list(parse(o4_script, keep.source = FALSE)))
    stopifnot(identical(deparse(eval(o4[[1]][[3]])), deparse(eval(parse(text = deparse(rake), keep.source = FALSE)[[1]]))))
  },
  "highs, Matrix: optimizers, cheapest sites" = function() {
    occurs <- matrix(stats::rbinom(10 * 100, 1, 0.2), 10); cost <- stats::runif(100, 1, 2); target <- ceiling(0.2 * rowSums(occurs))
    e <- run(block("optimizers", "highs::highs_solve(L = cost"), occurs = occurs, cost = cost, target = target)
    stopifnot(length(e$chosen) > 0, rowSums(occurs[, e$chosen, drop = FALSE]) >= target)
    occurs[1, 1] <- NA; stopifnot(inherits(try(run(block("optimizers", "highs::highs_solve(L = cost"), occurs = occurs, cost = cost, target = target), silent = TRUE), "try-error"))
  },
  "minpack.lm: optimizers, many curves in a pipeline" = function() {
    # curve 1 is flat; curve 2 misses one value
    make <- "curves <- do.call(rbind, lapply(1:40, \\(i) data.frame(id = i, x = 0:11, y = if (i == 1) 0 else replace(100 / (1 + exp((5 - 0:11) / 1)) + sin(0:11 + i), if (i == 2) 3 else 0, NA))))"
    build(make, block("optimizers", "fit_one <- function(d)")); stopifnot(nrow(tar_read(fits)) == 40, identical(tar_read(failed)$id, 1L))
    unlink("_targets", recursive = TRUE); build(make, "curves$x <- curves$x * 3600 # x in seconds", block("optimizers", "fit_one <- function(d)")); stopifnot(identical(tar_read(failed)$id, 1L))
  },
  "stats: optimizers, what an optimizer does with NaN and with no data" = function() {
    f <- function(p) if (p[1] > 2) NaN else sum((p - c(3, 1))^2); stops <- \(m) inherits(try(optim(c(0, 0), f, method = m), silent = TRUE), "try-error")
    inf <- \(m) inherits(try(optim(c(0, 0), \(p) { v <- f(p); if (is.nan(v)) Inf else v }, method = m), silent = TRUE), "try-error")
    stopifnot(stops("BFGS"), stops("L-BFGS-B"), inf("BFGS"), inf("L-BFGS-B"), grepl("false convergence", suppressWarnings(nlminb(c(0, 0), f))$message), optim(1, \(p) sum((numeric(0) - p)^2), method = "BFGS")$convergence == 0)
  },
  "utils: diagnose, profile one function" = function() {
    dir.create("R"); writeLines("slow_function <- function(x) {\n  for (i in 1:60) y <- sort(stats::runif(2e5))\n  y\n}", "R/slow.R"); build("tar_source()", "list(tar_target(input, 1:10))")
    old <- options(keep.source = FALSE); on.exit(options(old)); s <- run(block("diagnose", "Rprof(f, "))$s; stopifnot(any(grepl("slow.R#2", rownames(s$by.total), fixed = TRUE)))
  },
  "mgcv, mori, mirai, posterior: mcmc, chains of gam.mh with the model in shared memory" = function() {
    e <- run(block("mcmc", "gam_mh_chains <- function")); d <- data.frame(x = stats::runif(300)); d$y <- stats::rpois(300, exp(sin(6 * d$x)))
    b <- mgcv::gam(y ~ s(x), family = poisson, data = d); saveRDS(b, "b.rds")
    r <- e$gam_mh_chains(b, chains = 2, ns = 100, burn = 50)
    # the same draws as gam.mh() gives for each stream here, without shared memory
    kind <- RNGkind(); alone <- lapply(e$mh_streams(2), function(s) { assign(".Random.seed", s, envir = globalenv()); mgcv::gam.mh(b, ns = 100, burn = 50)$bs }); RNGkind(kind[1])
    stopifnot(identical(unname(unclass(r$draws)[, 1, ]), unname(alone[[1]])), identical(unname(unclass(r$draws)[, 2, ]), unname(alone[[2]])),
      nrow(r$diagnostics) == length(coef(b)), length(r$rw_accept) == 2, identical(e$mh_streams(2), e$mh_streams(4)[1:2]),
      mori::is_shared(e$gam_shared(b)$X_shared))
    # the random numbers of the caller stay as they were, also with another kind of generator
    for (k in c("Mersenne-Twister", "Wichmann-Hill")) {
      old <- RNGkind(k); set.seed(9); a <- stats::runif(1); invisible(e$mh_streams(4)); after <- stats::runif(1); set.seed(9); stopifnot(identical(c(a, after), stats::runif(2)))
      set.seed(9); a <- stats::runif(1); invisible(e$gam_mh_chain(e$mh_streams(1)[[1]], b, 20, 10)); after <- stats::runif(1); set.seed(9); stopifnot(identical(c(a, after), stats::runif(2))); RNGkind(old[1])
    }
  },
  "mgcv, mori, mirai, posterior: mcmc, offset, weights, by= factor and gaulss" = function() {
    e <- run(block("mcmc", "gam_mh_chains <- function")); suppressPackageStartupMessages(library(mgcv))
    d <- data.frame(x = stats::runif(300), f = factor(rep(c("a", "b"), 150)), o = stats::runif(300), w = sample(3, 300, TRUE)); d$y <- stats::rpois(300, exp(sin(6 * d$x) + d$o)); d$z <- sin(6 * d$x) + stats::rnorm(300, 0, exp(d$x - 1))
    models <- list(offset = gam(y ~ s(x) + offset(o), family = poisson, data = d), weights = gam(y ~ s(x), family = poisson, data = d, weights = w),
      by = gam(y ~ f + s(x, by = f), family = poisson, data = d), gaulss = gam(list(z ~ s(x), ~ s(x)), family = gaulss(), data = d))
    for (what in names(models)) {
      b <- models[[what]]; r <- e$gam_mh_chains(b, chains = 2, ns = 40, burn = 20)
      alone <- lapply(e$mh_streams(2), function(s) { kind <- RNGkind(); assign(".Random.seed", s, envir = globalenv()); out <- gam.mh(b, ns = 40, burn = 20)$bs; RNGkind(kind[1]); out })
      if (!identical(unname(unclass(r$draws)[, 1, ]), unname(alone[[1]])) || !identical(unname(unclass(r$draws)[, 2, ]), unname(alone[[2]]))) stop("draws differ with ", what)
    }
  },
  "mgcv, mori, mirai, posterior, crew, qs2: mcmc, chains in a pipeline" = function() {
    setup <- c(sprintf("source(%s)", deparse(file.path(skill, "scripts/formats.R"))), block("mcmc", "gam_mh_chains <- function"),
      "set.seed(2); d <- data.frame(x0 = runif(300), x1 = runif(300)); d$y <- rpois(300, 3)")
    small <- function(code) gsub("ns = 10000, burn = 1000", "ns = 100, burn = 50", code, fixed = TRUE)
    build(setup, sub("gam_mh_chains(fit)", "gam_mh_chains(fit, ns = 100, burn = 50)", block("mcmc", "tar_target(mh, gam_mh_chains"), fixed = TRUE))
    stopifnot(nrow(tar_read(mh)$diagnostics) > 10); env <- list2env(list(), parent = globalenv()); sys.source("_targets.R", env); one <- env$gam_mh_chains(tar_read(fit), ns = 100, burn = 50)$draws; unlink("_targets", recursive = TRUE)
    build(setup, "tar_option_set(controller = crew::crew_controller_local(workers = 2))", small(block("mcmc", "tar_target(fit_shared")))
    stopifnot(identical(unname(unclass(tar_read(draws))), unname(unclass(one))))
  },
  "glmmTMB, lme4: models, random effects" = function() {
    d <- data.frame(g = factor(rep(1:20, 30)), x1 = stats::rnorm(600), x2 = stats::rnorm(600), x3 = stats::rnorm(600))
    d$y <- stats::rbinom(600, 1, stats::plogis(d$x1 + stats::rnorm(20)[d$g]))
    e <- run(block("models", "glmmTMB::glmmTMB("), d = d)
    stopifnot(all.equal(unname(glmmTMB::fixef(e$fit)$cond), unname(lme4::fixef(lme4::glmer(y ~ x1 + x2 + x3 + (1 | g), d, binomial))), tolerance = 0.01))
  },
  "turboglmm, lme4: models, turboglmm" = function() {
    d <- data.frame(g = factor(rep(1:20, 30)), x1 = stats::rnorm(600), x2 = stats::rnorm(600), x3 = stats::rnorm(600))
    d$y <- stats::rbinom(600, 1, stats::plogis(d$x1 + stats::rnorm(20)[d$g]))
    e <- run(block("models", "turboglmm::turboglmm("), d = d)
    stopifnot(all.equal(nlme::fixef(e$fit), lme4::fixef(lme4::glmer(y ~ x1 + x2 + x3 + (1 | g), d, binomial)), tolerance = 0.01))
  },
  "stanli, posterior: mcmc, stanli" = function() {
    if (!stanli::stanli_runtime_info()$available) return(message("stanli has no runtime here"))
    writeLines("data { int N; array[N] int y; } parameters { real<lower=0, upper=1> p; } model { y ~ bernoulli(p); }", "model.stan")
    code <- grep("^(m|fit|draws) <- ", block("mcmc", "stanli::stanli_model"), value = TRUE)
    e <- run(code, stan_data = list(N = 10L, y = rep(0:1, 5))); stopifnot(abs(mean(e$draws[, , "p"]) - 0.5) < 0.1)
  }
)
skipped <- 0
for (what in names(cases)) {
  missing <- Filter(\(p) !requireNamespace(p, quietly = TRUE), strsplit(sub(":.*", "", what), ", ")[[1]])
  if (length(missing)) { message("skipping ", what, ": missing ", paste(missing, collapse = ", ")); skipped <- skipped + 1; next }
  old <- setwd({ d <- tempfile("ref"); dir.create(d); d })
  tryCatch(cases[[what]](), error = \(e) { setwd(old); stop("reference example '", what, "' failed: ", conditionMessage(e), call. = FALSE) }); setwd(old)
}
cat("ok,", length(cases) - skipped, "examples,", skipped, "skipped\n")
