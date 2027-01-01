# brms: smooths set up by mgcv, fitted by Stan. Sourced by _gams.R. brms has no Tweedie family.
BRMS <- setdiff(names(FAMILIES), "Tweedie")
brms_family <- function(p) switch(p$family, "yes/no" = brms::bernoulli(), "negative binomial" = brms::negbinomial(), "beta" = brms::Beta(),
  "ordered, 4 levels" = brms::cumulative(), "Student t" = brms::student(), "Gaussian, smooth sd" = stats::gaussian(), "Poisson with a hurdle" = brms::hurdle_poisson())
brms_formula <- function(p) {
  f <- formula_of(p, "bars")
  switch(p$family, "Gaussian, smooth sd" = brms::bf(f, sigma ~ s(x1)), "Poisson with a hurdle" = brms::bf(f, hu ~ s(x1)), brms::bf(f))
}
brm_quiet <- function(p, ...) {
  utils::capture.output(fit <- suppressWarnings(suppressMessages(brms::brm(brms_formula(p), p$data, brms_family(p), refresh = 0, silent = 2, seed = 1, ...))))
  fit
}
# The first predictor of ordered levels is the first cut point minus the linear predictor of brms
read_brms <- function(fit, p, chains = 1L) {
  d <- posterior::as_draws_matrix(fit); one <- \(v) mean(d[, v]); eta <- brms::posterior_linpred(fit, newdata = p$new)
  if (p$family == "ordered, 4 levels") eta <- as.vector(d[, "b_Intercept[1]"]) - eta
  second <- switch(p$family, "Gaussian, smooth sd" = "sigma", "Poisson with a hurdle" = "hu")
  aux <- switch(p$family, "negative binomial" = c(theta = one("shape")), "beta" = c(phi = one("phi")), "Student t" = c(sigma = one("sigma"), nu = one("nu")),
    "ordered, 4 levels" = c(gap2 = one("b_Intercept[2]") - one("b_Intercept[1]"), gap3 = one("b_Intercept[3]") - one("b_Intercept[1]")), numeric())
  info <- if (chains > 1) { np <- brms::nuts_params(fit); c(chain_info(eta, chains), divergent = sum(np$Value[np$Parameter == "divergent__"])) }
  list(eta = c(list(from_draws(eta)), if (!is.null(second)) list(from_draws(brms::posterior_linpred(fit, newdata = p$new, dpar = second)))), aux = aux, info = info)
}
has_stanli <- function() stanli::stanli_runtime_info()$available
has_cmdstan <- function() nzchar(cmdstanr::cmdstan_path())
nuts <- function(backend) function(p, ready) brm_quiet(p, backend = backend, chains = CHAINS, cores = min(CHAINS, bench_cores()), warmup = WARMUP, iter = WARMUP + DRAWS)
both <- c("main", "curves")
engine("brms NUTS, stanli", c("brms", "stanli"), BRMS, nuts("stanli"), \(b, p) read_brms(b, p, CHAINS), "MCMC", both, CHAINS, works = has_stanli)
# chains = 0 only compiles; brm() finds the program again in the same session
engine("brms NUTS, CmdStan", c("brms", "cmdstanr"), BRMS, nuts("cmdstanr"), \(b, p) read_brms(b, p, CHAINS), "MCMC", both, CHAINS,
  prepare = \(p) brm_quiet(p, backend = "cmdstanr", chains = 0), works = has_cmdstan)
for (a in c("pathfinder", "laplace", "meanfield", "fullrank")) local({
  a <- a; label <- c(pathfinder = "Pathfinder", laplace = "Laplace at the joint mode", meanfield = "mean-field ADVI", fullrank = "full-rank ADVI")[[a]]
  engine(sprintf("brms %s, stanli", label), c("brms", "stanli"), BRMS, \(p, ready) brm_quiet(p, backend = "stanli", algorithm = a), read_brms, "approximate posterior", both, works = has_stanli)
  engine(sprintf("brms %s, CmdStan", label), c("brms", "cmdstanr"), BRMS, \(p, ready) brm_quiet(p, backend = "cmdstanr", algorithm = a), read_brms, "approximate posterior", both,
    prepare = \(p) brm_quiet(p, backend = "cmdstanr", chains = 0), works = has_cmdstan)
})
