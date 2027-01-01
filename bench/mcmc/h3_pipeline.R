# Chains of mgcv::gam.mh() in a {targets} pipeline: one target that runs all chains, or one branch per chain. How long
# does tar_make() take, how much memory, and what runs again after one chain failed or when more chains are asked for?
# Run from bench/: Rscript run_capped.R mcmc/h3_pipeline.R 5      (about 2 minutes, needs about 3.5 GB)
# Writes mcmc/results/pipeline.csv. Memory with shared pages counted once (pss_peak_mb) is only known on Linux.
# Same result: every chain has its own stream of random numbers, so the draws of all layouts must be identical().
source("targets_mech/_tm.R")
for (p in c("targets", "crew", "mirai", "mori", "qs2")) if (!requireNamespace(p, quietly = TRUE)) { message("skipping: ", p, " is not installed"); quit(save = "no") }
Sys.setenv(OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1", VECLIB_MAXIMUM_THREADS = "1") # for the processes that run the pipelines
OUT <- "mcmc/results/pipeline.csv"
FORMATS <- normalizePath("../skills/targets-performance/scripts/formats.R", "/")

pipeline <- function(layout, n, draws) {
  common <- sprintf('library(targets)
source("%s")
n_rows <- %d
draws <- %d
n_chains <- as.integer(Sys.getenv("N_CHAINS", "4"))
fit_model <- function(n) {
  set.seed(1); d <- mgcv::gamSim(1, n = n, verbose = FALSE)
  mgcv::gam(y ~ s(x0, bs = "cr") + s(x1, bs = "cr") + s(x2, bs = "cr") + s(x3, bs = "cr"), data = d)
}
with_matrix <- function(b) {
  loadNamespace("mgcv") # a model read from the store does not load it, and model.matrix() then builds another matrix
  b$X_shared <- model.matrix(b)
  structure(b, class = c("gam_shared_X", class(b)))
}
stream <- function(chain) {
  old <- get0(".Random.seed", globalenv(), inherits = FALSE); kind <- RNGkind()
  on.exit({ RNGkind(kind[1], kind[2]); if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, envir = globalenv()) })
  RNGkind("L\'Ecuyer-CMRG")
  set.seed(1); s <- .Random.seed
  for (i in seq_len(chain - 1)) s <- parallel::nextRNGStream(s)
  s
}
# One chain. A file "fail" makes the third chain stop; chains.log counts the chains that were computed.
task <- function(chain) list(chain = chain, seed = stream(chain))
one_chain <- function(task, b, draws) {
  library(mgcv)
  chain <- task$chain
  registerS3method("model.matrix", "gam_shared_X", function(object, ...) object$X_shared, envir = asNamespace("stats"))
  if (chain == 3 && file.exists("fail")) stop("this chain fails")
  old <- get0(".Random.seed", globalenv(), inherits = FALSE); kind <- RNGkind()
  on.exit({ RNGkind(kind[1], kind[2]); if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, envir = globalenv()) })
  assign(".Random.seed", task$seed, envir = globalenv())
  out <- gam.mh(b, ns = draws, burn = draws / 4)$bs
  cat(chain, mori::is_shared(model.matrix(b)), "\\n", file = "chains.log", append = TRUE)
  out
}
environment(one_chain) <- globalenv()
in_turn <- function(b, chains, draws) lapply(lapply(seq_len(chains), task), one_chain, b = b, draws = draws)
in_pool <- function(b, chains, draws) {
  shared <- mori::share(with_matrix(b))
  mirai::daemons(4, .compute = "mh"); on.exit(mirai::daemons(0, .compute = "mh"))
  jobs <- lapply(lapply(seq_len(chains), task), \\(t) mirai::mirai(one_chain(task, b, draws), one_chain = one_chain, task = t, b = shared, draws = draws, .compute = "mh"))
  lapply(jobs, \\(j) { out <- j[]; if (mirai::is_error_value(out)) stop("a chain failed: ", out); out })
}
tar_option_set(error = "continue") # the chains that work are kept when another fails
', FORMATS, n, draws)
  crew <- 'tar_option_set(controller = crew::crew_controller_local(workers = 4))\n'
  fit <- "tar_target(fit, fit_model(n_rows))"
  branch <- 'tar_target(chain, seq_len(n_chains), deployment = "main"),\n  tar_target(draw, one_chain(task(chain), %s, draws), pattern = map(chain), iteration = "list"%s)'
  targets <- switch(layout,
    "one target, chains one after the other" = c("", "tar_target(draw, in_turn(fit, n_chains, draws))"),
    "one target, 4 processes inside, shared memory" = c("", "tar_target(draw, in_pool(fit, n_chains, draws))"),
    "one branch per chain, model an ordinary target" = c(crew, sprintf(branch, "fit", "")),
    "one branch per chain, model and matrix in a shared-memory target" = c(crew, paste0(
      'tar_target(fit_shared, mori::share(with_matrix(fit)), format = format_qs_shared,\n    memory = "persistent", deployment = "main", storage = "main", retrieval = "main"),\n  ',
      sprintf(branch, "fit_shared", ', retrieval = "main"'))))
  paste0(common, targets[1], "list(\n  ", fit, ",\n  ", targets[2], ")\n")
}
LAYOUTS <- c("one target, chains one after the other", "one target, 4 processes inside, shared memory",
  "one branch per chain, model an ordinary target", "one branch per chain, model and matrix in a shared-memory target")

# Time and memory of the first build, and how many chains each later build computed
AFTER <- "res$draw <- unname(unlist(tar_read(draw), recursive = FALSE)); res$log <- readLines(file.path(dir, 'chains.log'))"
BETWEEN <- "l <- if (file.exists('chains.log')) length(readLines('chains.log')) else 0L; res$done <- c(res$done, l); if (k == 1) unlink('fail') else Sys.setenv(N_CHAINS = '8')"
rows <- list(); ref <- NULL
n <- 3e5; draws <- 200
for (layout in LAYOUTS) {
  src <- pipeline(layout, n, draws)
  r <- tm_run("h3", src, after = AFTER, timeout = 900)
  if (isTRUE(r$capped)) { message("skipping ", layout, ": needs more memory than the cap of this run"); next }
  if (r$errors > 0) stop(layout, ": the pipeline failed")
  if (is.null(ref)) ref <- r$draw
  # again on little data: a failed third chain, then the repair, then 8 chains instead of 4
  small <- tm_run("h3-again", sub("\nlist(", "\nif (!file.exists('chains.log') && !file.exists('fail.made')) file.create('fail', 'fail.made')\nlist(", pipeline(layout, 2000L, 100L), fixed = TRUE),
    makes = 3L, between = BETWEEN, after = AFTER, timeout = 900)
  done <- c(small$done, length(small$log))
  rows[[layout]] <- data.frame(topic = "mcmc", task = "4 chains in a pipeline, Gaussian GAM, 300,000 rows", n = n, method = layout,
    wall_s = r$wall[1], peak_rss_mb = r$peak_rss_mb, pss_peak_mb = r$pss_peak_mb,
    computed_first = done[1], computed_after_failure = done[2] - done[1], computed_for_4_more = done[3] - done[2],
    matrix_shared = all(grepl("TRUE", r$log)), identical_to_ref = identical(ref, r$draw), packages = pkg_versions(c("targets", "crew", "mirai", "mori", "mgcv")))
  print(rows[[layout]][c("method", "wall_s", "pss_peak_mb", "computed_first", "computed_after_failure", "computed_for_4_more", "matrix_shared", "identical_to_ref")])
}
if (length(rows)) write_result(cbind(do.call(rbind, rows), bench_env()), OUT)
