# The same Stan models with rstan, cmdstanr and stanli, and a brms model with two backends: how long until the model
# is ready, how long sampling takes, and do the posteriors agree?
# Run from bench/: Rscript run_capped.R mcmc/h2_stan.R      (about 5 minutes: rstan and cmdstanr compile C++)
# Writes mcmc/results/stan.csv. Each package runs in an R session of its own, twice: the first time with nothing
# built, and again in a new session in the same folder. 4 chains of 1,000 warmup and 1,000 kept draws, up to 4 cores.
# Same result: posterior means differ from those of rstan by less than 0.2 posterior standard deviations (chance alone
# gives some hundredths with these numbers of draws). Where rstan did not run, nothing is compared (NA).
source("models/_models.R") # one thread in this process and in all that it starts
OUT <- "mcmc/results/stan.csv"
CHAINS <- 4L
SCHOOLS <- "
data { int<lower=0> J; vector[J] y; vector<lower=0>[J] sigma; }
parameters { real mu; real<lower=0> tau; vector[J] z; }
transformed parameters { vector[J] theta = mu + tau * z; }
model { mu ~ normal(0, 5); tau ~ cauchy(0, 5); z ~ std_normal(); y ~ normal(theta, sigma); }
"
LOGISTIC <- "
data { int<lower=0> N; int<lower=1> G; int<lower=0> K; array[N] int<lower=1, upper=G> g; matrix[N, K] X; array[N] int<lower=0, upper=1> y; }
parameters { real alpha; vector[K] beta; real<lower=0> tau; vector[G] z; }
model {
  alpha ~ normal(0, 2); beta ~ normal(0, 1); tau ~ normal(0, 1); z ~ std_normal();
  y ~ bernoulli_logit_glm(X, alpha + tau * z[g], beta);
}
"
logistic_rows <- function() {
  set.seed(1); N <- 5000; G <- 50
  d <- data.frame(g = sample(G, N, TRUE), x1 = rnorm(N), x2 = rnorm(N), x3 = rnorm(N))
  d$y <- rbinom(N, 1, plogis(-0.5 + 0.8 * d$x1 - 0.4 * d$x2 + rnorm(G, 0, 0.7)[d$g]))
  d
}
MODELS <- list(
  "8 schools" = list(code = SCHOOLS, n = 8, data = list(J = 8L, y = c(28, 8, -3, 7, -1, 1, 18, 12), sigma = c(15, 10, 16, 11, 9, 11, 10, 18))),
  "hierarchical logistic regression, 5,000 rows, 50 groups" = list(code = LOGISTIC, n = 5000, data = local({
    d <- logistic_rows(); list(N = nrow(d), G = 50L, K = 3L, g = d$g, X = as.matrix(d[c("x1", "x2", "x3")]), y = d$y)
  })),
  "brms: y ~ x1 + x2 + x3 + (1 | g), 5,000 rows" = list(n = 5000))
WAYS <- list("8 schools" = c("rstan", "cmdstanr", "stanli"), "hierarchical logistic regression, 5,000 rows, 50 groups" = c("rstan", "cmdstanr", "stanli"),
  "brms: y ~ x1 + x2 + x3 + (1 | g), 5,000 rows" = c("rstan", "stanli"))
LABEL <- c(rstan = "rstan", cmdstanr = "cmdstanr (CmdStan)", stanli = "stanli")

# One package in one session: prints nothing, saves times and the draws of the parameters
fit_once <- function(way, task, dir, out) {
  m <- MODELS[[task]]; cores <- min(CHAINS, bench_cores()); file <- file.path(dir, "model.stan")
  if (!is.null(m$code) && !file.exists(file)) writeLines(m$code, file)
  t0 <- proc.time()[[3]]
  if (is.null(m$code)) { # brms does both steps in one call
    suppressPackageStartupMessages(library(brms))
    if (way == "rstan") rstan::rstan_options(auto_write = TRUE)
    fit <- brm(y ~ x1 + x2 + x3 + (1 | g), data = logistic_rows(), family = bernoulli(), backend = way, chains = CHAINS,
      cores = cores, iter = 2000, warmup = 1000, seed = 1, refresh = 0, silent = 2)
    t1 <- NA; draws <- posterior::as_draws_array(fit)
    np <- brms::nuts_params(fit); divergent <- sum(np$Value[np$Parameter == "divergent__"])
  } else if (way == "rstan") {
    rstan::rstan_options(auto_write = TRUE) # keeps the compiled model beside the .stan file
    mod <- rstan::stan_model(file); t1 <- proc.time()[[3]]
    fit <- rstan::sampling(mod, data = m$data, chains = CHAINS, cores = cores, iter = 2000, warmup = 1000, seed = 1, refresh = 0)
    draws <- posterior::as_draws_array(as.array(fit))
    divergent <- sum(rstan::get_divergent_iterations(fit))
  } else if (way == "cmdstanr") {
    mod <- cmdstanr::cmdstan_model(file); t1 <- proc.time()[[3]]
    fit <- mod$sample(data = m$data, chains = CHAINS, parallel_chains = cores, iter_warmup = 1000, iter_sampling = 1000, seed = 1,
      refresh = 0, show_messages = FALSE, show_exceptions = FALSE)
    draws <- fit$draws() # reads the CSV files of the chains
    divergent <- sum(fit$diagnostic_summary(quiet = TRUE)$num_divergent)
  } else {
    mod <- stanli::stanli_model(file = file, data = m$data); t1 <- proc.time()[[3]]
    fit <- stanli::sample_model(mod, chains = CHAINS, parallel_chains = cores, warmup = 1000, samples = 1000, seed = 1, refresh = 0, show_messages = FALSE)
    draws <- posterior::as_draws_array(fit)
    divergent <- sum(posterior::as_draws_array(fit, include_sampler = TRUE)[, , "divergent__"])
  }
  t2 <- proc.time()[[3]]
  vars <- setdiff(posterior::variables(draws), c("lp__", "lprior"))
  saveRDS(list(ready = t1 - t0, sample = t2 - t1, total = t2 - t0, draws = posterior::subset_draws(draws, variable = vars),
    version = as.character(packageVersion(way)), divergent = divergent), out)
}
args <- commandArgs(TRUE)
if (identical(args[1], "fit")) { fit_once(args[2], MODELS_TASK <- names(MODELS)[as.integer(args[3])], args[4], args[5]); quit(save = "no") }

for (p in c("posterior", "processx")) if (!requireNamespace(p, quietly = TRUE)) { message("skipping: ", p, " is not installed"); quit(save = "no") }
has <- function(way) {
  ok <- requireNamespace(way, quietly = TRUE) && switch(way, rstan = nzchar(Sys.which("make")),
    cmdstanr = !is.null(tryCatch(cmdstanr::cmdstan_version(), error = function(e) NULL)), stanli = stanli::stanli_runtime_info()$available)
  skip_msg(isTRUE(ok), way, "the package, its compiler or its runtime is not here")
}
usable <- Filter(has, c("rstan", "cmdstanr", "stanli"))
libs <- paste(normalizePath(.libPaths()[dir.exists(.libPaths())]), collapse = .Platform$path.sep)
session <- function(way, i, dir) {
  out <- tempfile(); on.exit(unlink(out))
  r <- processx::run(rscript_bin(), c("mcmc/h2_stan.R", "fit", way, i, dir, out), env = c("current", R_LIBS = libs), error_on_status = FALSE)
  if (r$status != 0 || !file.exists(out)) { message(way, " failed: ", substr(gsub("\\s+", " ", r$stderr), 1, 400)); return(NULL) }
  readRDS(out)
}
for (i in seq_along(MODELS)) {
  task <- names(MODELS)[i]; message(task); ref <- NULL; rows <- list()
  for (way in intersect(WAYS[[task]], usable)) {
    if (task == names(MODELS)[3] && !requireNamespace("brms", quietly = TRUE)) next
    dir <- bench_scratch(paste0("stan-", i, "-", way)); unlink(list.files(dir, full.names = TRUE))
    first <- session(way, i, dir); if (is.null(first)) next
    again <- session(way, i, dir)
    s <- posterior::summarise_draws(first$draws, "mean", "sd", "rhat", "ess_bulk")
    if (way == "rstan") ref <- s
    both <- if (is.null(ref)) character() else intersect(ref$variable, s$variable)
    gap <- if (length(both)) max(abs(s$mean[match(both, s$variable)] - ref$mean[match(both, ref$variable)]) / ref$sd[match(both, ref$variable)]) else NA_real_
    label <- if (i == 3) sprintf("brms::brm(backend = \"%s\")", way) else LABEL[[way]]
    rows[[way]] <- data.frame(topic = "mcmc", task = task, n = MODELS[[i]]$n, method = label,
      ready_s = first$ready, sample_s = first$sample, total_s = first$total,
      again_ready_s = if (is.null(again)) NA else again$ready, again_total_s = if (is.null(again)) NA else again$total,
      ess_min = min(s$ess_bulk), ess_per_s = min(s$ess_bulk) / if (is.na(first$sample)) first$total else first$sample,
      rhat_max = max(s$rhat), divergent = first$divergent, compared = length(both), max_gap_sd = gap, identical_to_ref = gap < 0.2,
      packages = paste(way, first$version, if (way == "cmdstanr") paste0("; CmdStan ", cmdstanr::cmdstan_version()), if (i == 3) paste0("; ", pkg_versions("brms"))))
    message(sprintf("  %-32s ready %6.1f s, sample %6.1f s, total %6.1f s, again %6.1f s, ESS %5.0f, gap %.2f sd", label, first$ready, first$sample,
      first$total, rows[[way]]$again_total_s, min(s$ess_bulk), gap))
  }
  if (length(rows)) write_result(cbind(do.call(rbind, rows), bench_env()), OUT)
}
