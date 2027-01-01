# Runs the code blocks of the skill's references that readers copy, on small data.
# Run from bench/: Rscript tests/test_references.R   (prints "ok" or stops; cases whose packages are missing are skipped)
source("_common.R")
suppressPackageStartupMessages(library(targets)); set.seed(1)
Sys.setenv(TAR_ASK = "false", R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep)) # workers find the optional packages too
skill <- normalizePath("../skills/targets-performance", "/")
source("tests/_blocks.R")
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
