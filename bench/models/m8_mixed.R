# Logistic regression with random effects: which function, and how far are the estimates from those of lme4::glmer()?
# Run from bench/: Rscript run_capped.R models/m8_mixed.R      (about 4 minutes: bam() is slow with random slopes)
# Writes models/results/mixed.csv. One thread each, unless the method names more.
# nAGQ = 1 is the Laplace approximation, as in glmer() and glmmTMB(). turboglmm() without it fits again with more points
# where it finds that approximation too rough.
# Same result: every fixed effect within 0.1 of its standard error of glmer() (max_gap_se), and every standard
# deviation of a random effect within 10% (max_gap_sd). identical_to_ref is TRUE when both hold.
source("models/_models.R")
OUT <- "models/results/mixed.csv"
PKGS <- c("lme4", "glmmTMB", "turboglmm", "mgcv")
if (!requireNamespace("lme4", quietly = TRUE)) { message("skipping: lme4 is not installed"); quit(save = "no") }
suppressPackageStartupMessages(library(mgcv))
N <- 50000
set.seed(1)
d <- data.frame(g = factor(sample(1000, N, TRUE)), h = factor(sample(100, N, TRUE)), x1 = rnorm(N), x2 = rnorm(N), x3 = rnorm(N))
eta <- -0.5 + 0.8 * d$x1 - 0.4 * d$x2 + rnorm(1000, 0, 0.8)[d$g]
d$y <- rbinom(N, 1, plogis(eta))
d$y_crossed <- rbinom(N, 1, plogis(eta + rnorm(100, 0, 0.5)[d$h]))
d$y_slope <- rbinom(N, 1, plogis(eta + rnorm(1000, 0, 0.4)[d$g] * d$x1))

# Each model for the packages that take lme4 formulas, and for mgcv
MODELS <- list(
  "logistic, 50,000 rows, random intercept for 1,000 groups" = list(
    y ~ x1 + x2 + x3 + (1 | g), y ~ x1 + x2 + x3 + s(g, bs = "re")),
  "logistic, 50,000 rows, crossed random intercepts (1,000 and 100 groups)" = list(
    y_crossed ~ x1 + x2 + x3 + (1 | g) + (1 | h), y_crossed ~ x1 + x2 + x3 + s(g, bs = "re") + s(h, bs = "re")),
  "logistic, 50,000 rows, random intercept and slope for 1,000 groups" = list(
    y_slope ~ x1 + x2 + x3 + (1 | g) + (0 + x1 | g), y_slope ~ x1 + x2 + x3 + s(g, bs = "re") + s(g, x1, bs = "re")))
# Fixed effects and standard deviations of the random effects, in the order of the formula
estimates <- function(fit) {
  if (inherits(fit, "bam")) {
    utils::capture.output(v <- gam.vcomp(fit))
    return(list(beta = coef(fit)[1:4], sd = unname(if (is.list(v)) v$vc[, 1] else if (is.matrix(v)) v[, 1] else v)))
  }
  if (inherits(fit, "glmmTMB")) return(list(beta = glmmTMB::fixef(fit)$cond, sd = unlist(lapply(glmmTMB::VarCorr(fit)$cond, \(m) sqrt(diag(m))), use.names = FALSE)))
  list(beta = nlme::fixef(fit), sd = unlist(lapply(nlme::VarCorr(fit), \(m) sqrt(diag(m))), use.names = FALSE))
}
turbo <- function(f, nAGQ, threads) turboglmm::turboglmm(f, d, binomial, nAGQ = nAGQ, control = turboglmm::turboglmm_control(threads = threads))
for (task in names(MODELS)) {
  message(task)
  f <- MODELS[[task]][[1]]; f_gam <- MODELS[[task]][[2]]
  first <- lme4::glmer(f, d, binomial)
  se <- sqrt(diag(as.matrix(vcov(first)))); sd_ref <- estimates(first)$sd
  found <- list()
  methods <- list(
    "lme4::glmer()" = \() lme4::glmer(f, d, binomial),
    "lme4::glmer(nAGQ = 0)" = \() lme4::glmer(f, d, binomial, nAGQ = 0),
    "glmmTMB::glmmTMB()" = \() glmmTMB::glmmTMB(f, data = d, family = binomial),
    "turboglmm::turboglmm(nAGQ = 1)" = \() turbo(f, 1, 1L),
    "turboglmm::turboglmm(nAGQ = 1), up to 4 threads" = \() turbo(f, 1, T4),
    "turboglmm::turboglmm()" = \() turbo(f, "auto", 1L),
    "mgcv::bam(s(g, bs = \"re\"), discrete = TRUE)" = \() bam(f_gam, data = d, family = binomial, discrete = TRUE, nthreads = 1))
  # the value of a method: fixed effects in standard errors of glmer(), standard deviations relative to its own
  i <- 0
  out <- time_methods("models", task, N, methods, tempfile(), PKGS, tolerance = 0.1, value = \(fit) {
    e <- estimates(fit); v <- c(unname(e$beta) / se, e$sd / sd_ref); found[[length(found) + 1]] <<- v; v
  })
  gap <- function(v, which) max(abs(v - found[[1]])[which])
  out$max_gap_se <- vapply(found, gap, 0, which = 1:4)
  # fixed effects that are clearly not zero, as a share of those of glmer(): below 1 means pulled towards zero
  clear <- which(abs(found[[1]][1:4]) > 3)
  out$ratio_low <- vapply(found, \(v) min(v[clear] / found[[1]][clear]), 0)
  out$ratio_high <- vapply(found, \(v) max(v[clear] / found[[1]][clear]), 0)
  out$max_gap_sd <- vapply(found, \(v) gap(v, -(1:4)), 0)
  write_result(cbind(out, bench_env()), OUT)
}
