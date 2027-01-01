# mgcv, and what starts from a gam() fit. Sourced by _gams.R
mgcv_family <- function(p) switch(p$family, "yes/no" = binomial(), "negative binomial" = mgcv::nb(), "Tweedie" = mgcv::tw(), "beta" = mgcv::betar(),
  "ordered, 4 levels" = mgcv::ocat(R = 4), "Student t" = mgcv::scat(), "Gaussian, smooth sd" = mgcv::gaulss(), "Poisson with a hurdle" = mgcv::ziplss())
mgcv_formula <- function(p) if (has_second(p)) list(formula_of(p), second_of(p)) else formula_of(p)
EXTENDED <- c("yes/no", "negative binomial", "Tweedie", "beta", "ordered, 4 levels", "Student t")
ALL_FAMILIES <- names(FAMILIES)

mgcv_aux <- function(b, p) {
  th <- if (!is.null(b$family$getTheta)) b$family$getTheta(TRUE)
  switch(p$family, "negative binomial" = c(theta = th), "Tweedie" = c(power = th, phi = b$sig2), "beta" = c(phi = th),
    "ordered, 4 levels" = c(gap2 = th[2] - th[1], gap3 = th[3] - th[1]), "Student t" = c(sigma = th[2], nu = th[1]), numeric())
}
# mgcv's linear predictors in the definition of FAMILIES: value and derivative
mgcv_to_ours <- function(p, i, v) {
  if (p$family == "ordered, 4 levels") return(list(value = -1 - v, slope = -1)) # the first cut point of ocat() is -1
  if (p$family == "Gaussian, smooth sd" && i == 2) return(list(value = log(exp(v) + 0.01), slope = exp(v) / (exp(v) + 0.01))) # link "logb"
  if (p$family == "Poisson with a hurdle" && i == 2) { zero <- exp(-exp(v)); return(list(value = log(zero) - log1p(-zero), slope = -exp(v) / (1 - zero))) } # cloglog of P(y > 0)
  list(value = v, slope = 1)
}
read_gam <- function(b, p, ...) {
  q <- predict(b, p$new, type = "link", se.fit = TRUE, ...); fit <- as.matrix(q$fit); se <- as.matrix(q$se.fit)
  list(eta = lapply(seq_along(p$truth), \(i) { o <- mgcv_to_ours(p, i, fit[, i]); from_se(o$value, abs(o$slope) * se[, i]) }), aux = mgcv_aux(b, p))
}
# draws: coefficients, a row per draw
read_coef_draws <- function(b, p, draws) {
  X <- predict(b, p$new, type = "lpmatrix"); lpi <- attr(X, "lpi"); if (is.null(lpi)) lpi <- list(seq_len(ncol(X)))
  list(eta = lapply(seq_along(p$truth), \(i) from_draws(mgcv_to_ours(p, i, draws[, lpi[[i]]] %*% t(X[, lpi[[i]]]))$value)), aux = mgcv_aux(b, p))
}
fit_gam <- function(p, ready, ...) mgcv::gam(mgcv_formula(p), family = mgcv_family(p), data = p$data, method = "REML", ...)
both <- c("main", "curves")
engine("mgcv::gam(method = \"REML\")", "mgcv", ALL_FAMILIES, fit_gam, read_gam, "penalized likelihood", both)
engine("mgcv::gam(optimizer = \"efs\")", "mgcv", ALL_FAMILIES, \(p, ready) fit_gam(p, optimizer = "efs"), read_gam, "penalized likelihood", both)
engine("mgcv::gam(), unconditional = TRUE", "mgcv", ALL_FAMILIES, fit_gam, \(b, p) read_gam(b, p, unconditional = TRUE), "penalized likelihood", both)
fit_bam <- function(p, threads) mgcv::bam(mgcv_formula(p), family = mgcv_family(p), data = p$data, discrete = TRUE, nthreads = threads)
engine("mgcv::bam(discrete = TRUE)", "mgcv", EXTENDED, \(p, ready) fit_bam(p, 1), read_gam, "penalized likelihood", both)
