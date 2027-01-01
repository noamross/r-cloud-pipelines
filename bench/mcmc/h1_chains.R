# Several chains of mgcv::gam.mh() at once: what does it cost to give each process the model, and how much memory
# is saved when the model and the model matrix are in shared memory (mori)?
# Run from bench/: Rscript run_capped.R mcmc/h1_chains.R      (all parts, about 2 minutes)
#                  Rscript mcmc/h1_chains.R memory            (the memory case only, e.g. in a Linux container)
# Writes mcmc/results/chains.csv (time), chains_diag.csv (diagnostics, normal approximation) and the memory case to
# chains_linux.csv. Only Linux lets a process read the private (uss) and proportional (pss) memory of another one,
# so the memory case is skipped elsewhere: use a container.
# Same result: every chain has its own stream of random numbers, so the draws of all ways must be identical().
source("models/_models.R") # one thread in this process and in all that it starts
source("targets_mech/_tm.R") # pss_mb()
suppressPackageStartupMessages(library(mgcv))
for (p in c("mirai", "mori", "posterior", "ps", "processx")) if (!requireNamespace(p, quietly = TRUE)) { message("skipping: ", p, " is not installed"); quit(save = "no") }
CHAINS <- 4L
PKGS <- c("mgcv", "mori", "mirai", "posterior")

streams <- function(chains = CHAINS, seed = 1) {
  old <- get0(".Random.seed", globalenv(), inherits = FALSE); kind <- RNGkind()
  on.exit({ RNGkind(kind[1], kind[2]); if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, envir = globalenv()) })
  RNGkind("L'Ecuyer-CMRG")
  set.seed(seed)
  Reduce(\(s, i) parallel::nextRNGStream(s), seq_len(chains - 1), .Random.seed, accumulate = TRUE)
}
# Runs in a worker, so it uses nothing from this script
one_chain <- function(stream, b, ns, burn) {
  # gam.mh() calls model.matrix(b): this method returns the matrix that the object carries, if it has the class
  registerS3method("model.matrix", "gam_shared_X", function(object, ...) object$X_shared, envir = asNamespace("stats"))
  old <- get0(".Random.seed", globalenv(), inherits = FALSE); kind <- RNGkind()
  on.exit({ RNGkind(kind[1], kind[2]); if (is.null(old)) rm(".Random.seed", envir = globalenv()) else assign(".Random.seed", old, envir = globalenv()) })
  assign(".Random.seed", stream, envir = globalenv())
  mgcv::gam.mh(b, ns = ns, burn = burn)
}
environment(one_chain) <- globalenv()
# What gam.mh() reads of a model (with vcov(), lpl(), devg() and bSb() of mgcv 1.9)
USED <- c("coefficients", "Vp", "edf", "sig2", "smooth", "sp", "full.sp", "family", "y", "offset", "prior.weights", "X_shared")
with_matrix <- function(b, cut = FALSE) {
  b$X_shared <- model.matrix(b)
  kind <- c("gam_shared_X", class(b))
  if (cut) b <- unclass(b)[intersect(USED, names(b))]
  structure(b, class = kind)
}
WAYS <- list(
  "model sent" = identity,
  "model shared" = \(b) mori::share(b),
  "model and model matrix shared" = \(b) mori::share(with_matrix(b)),
  "shared, model cut down to what gam.mh() reads" = \(b) mori::share(with_matrix(b, cut = TRUE)))
NAMES <- c("gam.mh(), one chain after the other",
  paste0("4 mirai workers, ", names(WAYS)), "parallel::mclapply(), 4 forked processes", "parallel::mclapply(), model matrix built and gc() before the fork")

in_turn <- function(b, ns, burn) {
  lapply(streams(), one_chain, b = b, ns = ns, burn = burn)
}
# mirai() with named objects, not mirai_map(.args = ): an error in a worker then does not put the model into the message
on_workers <- function(b, ns, burn) {
  jobs <- lapply(streams(), \(s) mirai::mirai(one_chain(stream, b, ns, burn), one_chain = one_chain, stream = s, b = b, ns = ns, burn = burn, .compute = "h1"))
  lapply(jobs, \(j) { out <- j[]; if (mirai::is_error_value(out)) stop("a chain failed: ", out); out })
}
in_pool <- function(b, ns, burn) {
  mirai::daemons(CHAINS, .compute = "h1"); on.exit(mirai::daemons(0, .compute = "h1"))
  on_workers(b, ns, burn)
}
forked <- function(b, ns, burn) parallel::mclapply(streams(), one_chain, b = b, ns = ns, burn = burn, mc.cores = CHAINS, mc.set.seed = FALSE)

# Memory case: one way in a process of its own ----
# The process prepares, writes the ids of its workers to `ready`, waits for `go`, runs the chains and ends.
args <- commandArgs(TRUE)
if (identical(args[1], "one-way")) {
  way <- as.integer(args[2]); dir <- args[3]
  b <- readRDS(file.path(dir, "model.rds")); ns <- 80; burn <- 20
  pids <- integer(); sent <- 0
  if (way >= 2 && way <= 5) {
    mirai::daemons(CHAINS, .compute = "h1")
    pids <- vapply(mirai::everywhere({ library(mgcv); library(mori); Sys.getpid() }, .compute = "h1")[], as.integer, 0L)
    b <- WAYS[[way - 1]](b) # the private copy of this process is replaced by the shared one
    sent <- length(serialize(list(b = b), NULL))
  }
  invisible(gc())
  writeLines(as.character(pids), file.path(dir, "tmp")); file.rename(file.path(dir, "tmp"), file.path(dir, "ready"))
  while (!file.exists(file.path(dir, "go"))) Sys.sleep(0.05)
  out <- if (way == 1) in_turn(b, ns, burn) else if (way == 6) forked(b, ns, burn) else if (way == 7) {
    b <- with_matrix(b); invisible(gc()); forked(b, ns, burn)
  } else on_workers(b, ns, burn)
  saveRDS(list(sent = sent, draws = lapply(out, `[[`, "bs")), file.path(dir, "out.rds"))
  quit(save = "no")
}

# Sizes in MB: the private memory (uss) of the processes that run chains, and the proportional set size of all
memory_of <- function(way, dir) {
  unlink(file.path(dir, c("ready", "go", "out.rds")))
  p <- processx::process$new(rscript_bin(), c("mcmc/h1_chains.R", "one-way", way, dir),
    env = c("current", R_LIBS = tm_libs()), stdout = "", stderr = "")
  on.exit(p$kill_tree())
  while (!file.exists(file.path(dir, "ready"))) { if (!p$is_alive()) stop("way ", way, " failed"); Sys.sleep(0.05) }
  pids <- as.integer(readLines(file.path(dir, "ready")))
  top <- p$as_ps_handle()
  # mirai workers are not children of the process that starts them, so they are found by their ids
  daemons <- lapply(pids, ps::ps_handle)
  # Private (uss) and proportional (pss) memory of every process, from one reading each; forked processes are
  # children that appear while the chains run
  sample_now <- function() {
    forks <- if (way >= 6) tryCatch(ps::ps_children(top, recursive = TRUE), error = function(e) list()) else list()
    hs <- c(list(top), daemons, forks)
    m <- vapply(hs, function(h) tryCatch(ps::ps_memory_full_info(h)[c("uss", "pss")], error = function(e) c(uss = NA, pss = NA)) / 2^20, c(uss = 0, pss = 0))
    work <- if (way == 1) 1L else seq_along(hs)[-1]
    list(uss = stats::setNames(m["uss", work], vapply(hs[work], function(h) as.character(ps::ps_pid(h)), "")), pss = sum(m["pss", ], na.rm = TRUE))
  }
  now <- sample_now()
  idle <- if (way >= 6) 0 else mean(now$uss)
  peak <- numeric(); total <- 0
  file.create(file.path(dir, "go"))
  while (p$is_alive()) {
    now <- sample_now()
    for (id in names(now$uss)) if (!is.na(now$uss[id])) peak[id] <- max(peak[id], now$uss[id], na.rm = TRUE) # a new id starts at NA
    total <- max(total, now$pss)
    Sys.sleep(0.02)
  }
  if (p$get_exit_status() != 0) stop("way ", way, " failed")
  res <- readRDS(file.path(dir, "out.rds"))
  top_peaks <- utils::head(sort(peak, decreasing = TRUE), if (way == 1) 1 else CHAINS)
  list(draws = res$draws, row = data.frame(sent_mb = res$sent / 2^20, idle_mb = idle, peak_mb = mean(top_peaks),
    added_mb = mean(top_peaks) - idle, total_mb = total))
}

OUT <- "mcmc/results/chains.csv"
DIAG <- "mcmc/results/chains_diag.csv"
MEM <- "mcmc/results/chains_linux.csv"
here <- function(i) .Platform$OS.type != "windows" || i < 6

if (!identical(args[1], "memory")) {
  # Time: a model of moderate size, and enough draws for some seconds per chain
  set.seed(1); d <- gamSim(1, n = 1e4, verbose = FALSE); d$y <- rpois(nrow(d), exp(d$f / 7))
  b <- gam(y ~ s(x0) + s(x1) + s(x2) + s(x3), family = poisson, data = d, method = "REML")
  ns <- 1000; burn <- 200
  task <- "4 chains of 1,000 draws, Poisson GAM, 10,000 rows"
  kept <- list()
  methods <- setNames(list(
    \() in_turn(b, ns, burn),
    \() in_pool(WAYS[[1]](b), ns, burn),
    \() in_pool(WAYS[[2]](b), ns, burn),
    \() in_pool(WAYS[[3]](b), ns, burn),
    \() in_pool(WAYS[[4]](b), ns, burn),
    \() forked(b, ns, burn),
    \() { x <- with_matrix(b); invisible(gc()); forked(x, ns, burn) }), NAMES)[vapply(seq_along(NAMES), here, NA)]
  time_methods("mcmc", task, 1e4, methods, OUT, PKGS, slow_s = 0,
    value = \(out) { kept <<- out; unlist(lapply(out, `[[`, "bs")) }, notes = paste("each time includes starting the workers; BLAS", BLAS))

  # Diagnostics, and what the cheap normal approximation leaves out
  # How long until the error of a worker arrives, when the worker was given a large object
  mirai::daemons(1, .compute = "h1"); invisible(mirai::everywhere(NULL, .compute = "h1")[])
  waited <- function(job) system.time(job[])[["elapsed"]]
  fail <- function(i, b) stop("boom")
  environment(fail) <- globalenv()
  for (n in c(2e5, 4e5)) {
    big <- runif(n)
    write_result(cbind(data.frame(topic = "mcmc", task = "error in a worker that was given a large object", n = n,
        method = c("mirai::mirai_map(.args = )", "mirai::mirai_map(), object passed by name", "mirai::mirai()"),
        seconds = c(waited(mirai::mirai_map(1, fail, .args = list(b = big), .compute = "h1")),
          waited(mirai::mirai_map(1, fail, b = big, .compute = "h1")),
          waited(mirai::mirai(f(1, b), f = fail, b = big, .compute = "h1"))), packages = pkg_versions("mirai")), bench_env()),
      "mcmc/results/chains_errors.csv")
  }
  mirai::daemons(0, .compute = "h1")

  compare <- function(task, b, d, ns, burn) {
    t_mh <- system.time(out <- in_turn(b, ns, burn))[["elapsed"]]
    t_diag <- system.time({
      draws <- posterior::as_draws_array(lapply(out, `[[`, "bs"))
      s <- posterior::summarise_draws(draws, "rhat", "ess_bulk")
    })[["elapsed"]]
    mh <- do.call(rbind, lapply(out, `[[`, "bs"))
    set.seed(2); t_norm <- system.time(normal <- mgcv::rmvn(nrow(mh), coef(b), vcov(b)))[["elapsed"]]
    X <- model.matrix(b)[unique(round(seq(1, nrow(d), length.out = 200))), ]
    gap <- function(draws, against = mh) { # in the standard deviations of `against`
      eta <- X %*% t(draws); ref <- X %*% t(against); sd_ref <- apply(ref, 1, stats::sd)
      q <- function(m) apply(m, 1, stats::quantile, c(0.025, 0.975))
      data.frame(mean_gap_sd = max(abs(rowMeans(eta) - rowMeans(ref)) / sd_ref), end_gap_sd = max(abs(t(q(eta) - q(ref))) / sd_ref),
        sd_ratio_low = min(apply(eta, 1, stats::sd) / sd_ref), sd_ratio_high = max(apply(eta, 1, stats::sd) / sd_ref))
    }
    row <- function(method, seconds, gaps, rhat = NA, ess = NA, diag = NA, accept = NA, rw = NA)
      cbind(data.frame(topic = "mcmc", task = task, n = nrow(d), method = method, seconds = seconds, draws = nrow(mh),
        rhat_max = rhat, ess_min = ess, diag_seconds = diag, accept = accept, rw_accept = rw), gaps, packages = pkg_versions(PKGS))
    # Two of the chains against the other two: a gap of this size comes from chance alone
    half <- seq_len(nrow(mh) / 2)
    noise <- gap(mh[half, ], mh[-half, ])[1:2]; names(noise) <- c("halves_mean_gap_sd", "halves_end_gap_sd")
    # the covariance that also carries the uncertainty of the smoothing parameters
    set.seed(2); t_unc <- system.time(unc <- mgcv::rmvn(nrow(mh), coef(b), vcov(b, unconditional = TRUE)))[["elapsed"]]
    rows <- rbind(
      row("gam.mh(), 4 chains", t_mh, cbind(gap(mh), noise), max(s$rhat), min(s$ess_bulk), t_diag,
        mean(vapply(out, `[[`, 0, "accept")), mean(vapply(out, `[[`, 0, "rw.accept"))),
      row("mgcv::rmvn() from coef() and vcov()", t_norm, cbind(gap(normal), noise)),
      row("mgcv::rmvn() with vcov(unconditional = TRUE)", t_unc, cbind(gap(unc), noise)))
    print(rows[c("method", "seconds", "rhat_max", "ess_min", "mean_gap_sd", "end_gap_sd", "sd_ratio_low", "sd_ratio_high", "halves_mean_gap_sd", "halves_end_gap_sd")])
    write_result(cbind(rows, bench_env()), DIAG)
  }
  compare(sprintf("Poisson GAM, 10,000 rows, mean count %.1f", mean(d$y)), b, d, ns = 2500, burn = 500)
  set.seed(3); d2 <- data.frame(x = runif(200)); d2$y <- rbinom(200, 1, plogis(-3 + 2 * sin(6 * d2$x)))
  b2 <- gam(y ~ s(x), family = binomial, data = d2, method = "REML")
  compare(sprintf("yes/no GAM, 200 rows, %d of them yes", sum(d2$y)), b2, d2, ns = 20000, burn = 1000)
}

# Memory: a large model, few draws. Cubic regression splines, because the default basis takes long to build on this many rows
set.seed(1); d <- gamSim(1, n = 3e5, verbose = FALSE)
b <- gam(y ~ s(x0, bs = "cr") + s(x1, bs = "cr") + s(x2, bs = "cr") + s(x3, bs = "cr"), data = d)
dir <- bench_scratch("mcmc"); saveRDS(b, file.path(dir, "model.rds"))
task <- "memory: 4 chains, Gaussian GAM, 300,000 rows"
size <- function(x) length(serialize(x, NULL)) / 2^20
message(sprintf("model %.0f MB, model matrix %.0f MB", size(b), as.numeric(object.size(model.matrix(b))) / 2^20))
if (Sys.info()[["sysname"]] != "Linux") { message("skipping the memory case: only Linux lets a process read the memory of another one"); quit(save = "no") }
ref <- NULL; rows <- list()
for (i in which(vapply(seq_along(NAMES), here, NA))) {
  r <- memory_of(i, dir)
  if (is.null(ref)) ref <- r$draws
  rows[[i]] <- cbind(data.frame(topic = "mcmc", task = task, n = 3e5, method = NAMES[i]), r$row,
    model_mb = size(b), matrix_mb = as.numeric(object.size(model.matrix(b))) / 2^20,
    identical_to_ref = identical(ref, r$draws), packages = pkg_versions(PKGS))
  message(sprintf("  %-70s sent %6.2f MB, worker +%4.0f MB (peak %4.0f), all %5.0f MB, same %s",
    NAMES[i], r$row$sent_mb, r$row$added_mb, r$row$peak_mb, r$row$total_mb, identical(ref, r$draws)))
}
unlink(file.path(dir, c("model.rds", "ready", "go", "out.rds")))
write_result(cbind(do.call(rbind, rows), bench_env()), MEM)
