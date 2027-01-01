# Shared by the benchmarks of additive models. Source from bench/: source("gams/_gams.R")
#
# A problem is a data set with a known truth: p$data to fit, p$new (other rows, same groups) to score, p$truth there.
# An engine fits it: `fit(p, ready)` returns the fitted object, where `ready` is what `prepare(p)` returned (a compiled
# model, for the engines that compile; their time is measured apart). `read(fit, p)` returns
#   eta   a list with a matrix for each linear predictor of the family, a row per row of p$new, columns mean, se, low, high
#         (from_se() and from_draws() make it)
#   aux   the other parameters of the family, named as in FAMILIES
#   info  optional named numbers: rhat, ess (chain_info() makes both), divergent, khat
# The linear predictors have one definition for all engines: see `predictors` in FAMILIES.
source("models/_models.R") # one thread in this process and in all that it starts
suppressPackageStartupMessages(library(mgcv))

# True smooth functions, mean about 0. x3 has no effect.
TRUE_SMOOTH <- list(x0 = \(x) 1.3 * sin(pi * x) - 0.83, x1 = \(x) exp(2 * x) / 3 - 1.06,
  x2 = \(x) (0.2 * x^11 * (10 * (1 - x))^6 + 10 * (10 * x)^3 * (1 - x)^10) / 4 - 0.84)
wave <- function(x) sin(2 * pi * x)
log1m_exp <- function(a) ifelse(a > 0.7, log1p(-exp(-a)), log(-expm1(-a))) # log(1 - exp(-a))
# Zero-truncated Poisson: the inverse of its distribution function at a uniform number above P(0)
rpois_above_0 <- function(mu) stats::qpois(stats::runif(length(mu), exp(-mu), 1), mu)

# predictors: what the first and the second linear predictor mean. logdens(y, eta, aux): eta is a list of vectors.
# size: a factor for all effects, where they would otherwise push the values to the edge of their range.
FAMILIES <- list(
  "yes/no" = list(predictors = "logit of P(y = 1)", intercept = -1.5, aux = numeric(),
    draw = \(eta, aux) stats::rbinom(length(eta[[1]]), 1, stats::plogis(eta[[1]])),
    logdens = \(y, eta, aux) stats::dbinom(y, 1, stats::plogis(eta[[1]]), log = TRUE)),
  "negative binomial" = list(predictors = "log of the mean", intercept = 1, aux = c(theta = 2),
    draw = \(eta, aux) stats::rnbinom(length(eta[[1]]), size = aux[["theta"]], mu = exp(eta[[1]])),
    logdens = \(y, eta, aux) stats::dnbinom(y, size = aux[["theta"]], mu = exp(eta[[1]]), log = TRUE)),
  "Tweedie" = list(predictors = "log of the mean", intercept = 0.5, aux = c(power = 1.5, phi = 1.5),
    draw = \(eta, aux) mgcv::rTweedie(exp(eta[[1]]), aux[["power"]], aux[["phi"]]),
    logdens = \(y, eta, aux) mgcv::ldTweedie(y, exp(eta[[1]]), aux[["power"]], aux[["phi"]])[, 1]),
  "beta" = list(predictors = "logit of the mean", intercept = 0, size = 0.5, aux = c(phi = 8),
    draw = \(eta, aux) { m <- stats::plogis(eta[[1]]); pmin(pmax(stats::rbeta(length(m), m * aux[["phi"]], (1 - m) * aux[["phi"]]), 1e-6), 1 - 1e-6) },
    logdens = \(y, eta, aux) { m <- stats::plogis(eta[[1]]); stats::dbeta(y, m * aux[["phi"]], (1 - m) * aux[["phi"]], log = TRUE) }),
  # gap2 and gap3: how far the second and the third cut point lie above the first
  "ordered, 4 levels" = list(predictors = "logit of P(y = 1), the lowest level", intercept = -1, aux = c(gap2 = 1.5, gap3 = 3),
    draw = \(eta, aux) { u <- stats::runif(length(eta[[1]])); 1L + (u > stats::plogis(eta[[1]])) + (u > stats::plogis(eta[[1]] + aux[["gap2"]])) + (u > stats::plogis(eta[[1]] + aux[["gap3"]])) },
    logdens = \(y, eta, aux) { upto <- cbind(0, stats::plogis(eta[[1]]), stats::plogis(eta[[1]] + aux[["gap2"]]), stats::plogis(eta[[1]] + aux[["gap3"]]), 1)
      i <- seq_along(y); log(upto[cbind(i, y + 1)] - upto[cbind(i, y)]) }),
  "Student t" = list(predictors = "mean", intercept = 0, aux = c(sigma = 0.6, nu = 4),
    draw = \(eta, aux) eta[[1]] + aux[["sigma"]] * stats::rt(length(eta[[1]]), aux[["nu"]]),
    logdens = \(y, eta, aux) stats::dt((y - eta[[1]]) / aux[["sigma"]], aux[["nu"]], log = TRUE) - log(aux[["sigma"]])),
  "Gaussian, smooth sd" = list(predictors = c("mean", "log of the standard deviation"), intercept = 0, aux = numeric(),
    second = \(x) -0.4 + 0.6 * wave(x),
    draw = \(eta, aux) stats::rnorm(length(eta[[1]]), eta[[1]], exp(eta[[2]])),
    logdens = \(y, eta, aux) stats::dnorm(y, eta[[1]], exp(eta[[2]]), log = TRUE)),
  "Poisson with a hurdle" = list(predictors = c("log of the Poisson mean above zero", "logit of P(y = 0)"), intercept = 1, aux = numeric(),
    second = \(x) -0.5 + wave(x),
    draw = \(eta, aux) ifelse(stats::runif(length(eta[[1]])) < stats::plogis(eta[[2]]), 0, rpois_above_0(exp(eta[[1]]))),
    logdens = \(y, eta, aux) ifelse(y == 0, stats::plogis(eta[[2]], log.p = TRUE),
      stats::plogis(-eta[[2]], log.p = TRUE) + stats::dpois(pmax(y, 1), exp(eta[[1]]), log = TRUE) - log1m_exp(exp(eta[[1]])))))

# The right sides of the formulas. `mgcv` has the group effects as a smooth, `bars` as (1 | g).
# "curves": one curve per group, the model of a hierarchical GAM.
STRUCTURES <- list(
  main = list(mgcv = "s(x0) + s(x1) + s(x2, k = 20) + s(x3) + s(g, bs = \"re\")", bars = "s(x0) + s(x1) + s(x2, k = 20) + s(x3) + (1 | g)", second = "s(x1)"),
  curves = list(mgcv = "s(x0) + s(x1) + s(x0, g, bs = \"fs\", m = 1)", bars = "s(x0) + s(x1) + s(x0, g, bs = \"fs\", m = 1)"))

make_problem <- function(family, n = 2000, seed = 1, groups = 20, structure = "main", n_new = 1000) {
  f <- FAMILIES[[family]]; old <- .Random.seed; on.exit(assign(".Random.seed", old, envir = globalenv())); set.seed(seed)
  rows <- function(n) data.frame(x0 = stats::runif(n), x1 = stats::runif(n), x2 = stats::runif(n), x3 = stats::runif(n),
    g = factor(sample(rep_len(seq_len(groups), n)), levels = seq_len(groups)))
  b <- stats::rnorm(groups, 0, 0.4); shift <- stats::runif(groups); size <- if (is.null(f$size)) 1 else f$size
  truth <- function(d) {
    effects <- TRUE_SMOOTH$x0(d$x0) + TRUE_SMOOTH$x1(d$x1) + b[d$g]
    effects <- effects + if (structure == "curves") 0.5 * sin(2 * pi * (d$x0 + shift[d$g])) else TRUE_SMOOTH$x2(d$x2)
    c(list(f$intercept + size * effects), if (!is.null(f$second)) list(f$second(d$x1)))
  }
  data <- rows(n); new <- rows(n_new)
  data$y <- f$draw(truth(data), f$aux)
  truth_new <- truth(new); y_new <- f$draw(truth_new, f$aux)
  list(family = family, n = n, seed = seed, structure = structure, data = data, new = new, truth = truth_new, aux = f$aux, y_new = y_new,
    task = sprintf("%s, %s rows, %s", family, fmt_int(n), if (structure == "main") sprintf("4 smooths and %s groups", fmt_int(groups)) else sprintf("one curve for each of %s groups", fmt_int(groups))))
}
rhs <- function(p, kind) STRUCTURES[[p$structure]][[kind]]
formula_of <- function(p, kind = "mgcv") stats::as.formula(paste("y ~", rhs(p, kind)), env = globalenv())
second_of <- function(p) stats::as.formula(paste("~", STRUCTURES$main$second), env = globalenv())
has_second <- function(p) !is.null(FAMILIES[[p$family]]$second)

from_se <- function(mean, se) cbind(mean = as.vector(mean), se = as.vector(se), low = as.vector(mean - 1.96 * se), high = as.vector(mean + 1.96 * se))
# draws: a row per draw, a column per new row
from_draws <- function(draws) {
  q <- matrixStats::colQuantiles(draws, probs = c(0.025, 0.975))
  cbind(mean = colMeans(draws), se = matrixStats::colSds(draws), low = q[, 1], high = q[, 2])
}

# For draws that stand chain after chain, at 100 of the new rows: the largest R-hat and the smallest bulk ESS
chain_info <- function(draws, chains) {
  x <- draws[, seq_len(min(100, ncol(draws)))]; a <- array(x, c(nrow(x) / chains, chains, ncol(x)))
  s <- apply(a, 3, \(m) c(posterior::rhat(m), posterior::ess_bulk(m)))
  c(rhat = max(s[1, ]), ess = min(s[2, ]))
}
CHAINS <- 4L; WARMUP <- 1000L; DRAWS <- 1000L # per chain, for every sampler

# rmse and coverage of the first linear predictor, and rmse2 and coverage2 of the second, against the truth; lost: how much
# lower the mean log density of new observations is than with the true parameters (0 is best)
score <- function(r, p) {
  f <- FAMILIES[[p$family]]; r$eta <- lapply(r$eta, unname_rows)
  stopifnot(length(r$eta) == length(p$truth), setequal(names(r$aux), names(p$aux)), vapply(r$eta, nrow, 0L) == nrow(p$new), !anyNA(unlist(r$eta)))
  rmse <- \(i) if (i <= length(p$truth)) sqrt(mean((r$eta[[i]][, "mean"] - p$truth[[i]])^2)) else NA_real_
  coverage <- \(i) if (i <= length(p$truth)) mean(r$eta[[i]][, "low"] <= p$truth[[i]] & p$truth[[i]] <= r$eta[[i]][, "high"]) else NA_real_
  lost <- mean(f$logdens(p$y_new, p$truth, p$aux)) - mean(f$logdens(p$y_new, lapply(r$eta, \(e) e[, "mean"]), r$aux))
  data.frame(rmse = rmse(1), coverage = coverage(1), width = mean(r$eta[[1]][, "high"] - r$eta[[1]][, "low"]), rmse2 = rmse(2), coverage2 = coverage(2), lost = lost)
}
unname_rows <- function(m) { rownames(m) <- NULL; m }
# Against a reference, usually long NUTS chains: the mean difference of the means in its standard deviations, and the
# median ratio of the standard deviations
against <- function(r, ref) data.frame(gap_sd = mean(abs(r$eta[[1]][, "mean"] - ref$eta[[1]][, "mean"]) / ref$eta[[1]][, "se"]),
  sd_ratio = stats::median(r$eta[[1]][, "se"] / ref$eta[[1]][, "se"]))

ENGINES <- list()
# kind: "penalized likelihood", "MCMC" or "approximate posterior". cores: how many the engine uses at once.
# works: NULL, or a function that says whether what the package needs besides itself is here (a compiler, a runtime).
engine <- function(name, packages, families, fit, read, kind, structures = "main", cores = 1L, prepare = NULL, works = NULL) {
  ENGINES[[name]] <<- list(name = name, packages = packages, families = families, fit = fit, read = read, kind = kind, structures = structures, cores = cores, prepare = prepare, works = works)
}
for (f in sort(Sys.glob("gams/engines_*.R"))) source(f)
can <- function(e, p) p$family %in% e$families && p$structure %in% e$structures && all(vapply(e$packages, requireNamespace, NA, quietly = TRUE)) &&
  (is.null(e$works) || isTRUE(tryCatch(e$works(), error = \(err) FALSE)))
