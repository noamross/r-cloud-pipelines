# Laplace approximation with random effects: glmmTMB, turboglmm and sdmTMB. Sourced by _gams.R
# glmmTMB: s() only, without by; groups as (1 | g).
tmb_family <- function(p) switch(p$family, "yes/no" = stats::binomial(), "negative binomial" = glmmTMB::nbinom2(), "Tweedie" = glmmTMB::tweedie(), "beta" = glmmTMB::beta_family(),
  "Student t" = glmmTMB::t_family(), "Gaussian, smooth sd" = stats::gaussian(), "Poisson with a hurdle" = glmmTMB::truncated_poisson())
TMB_FAMILIES <- setdiff(names(FAMILIES), "ordered, 4 levels")
parts_of <- function(p) list(disp = if (p$family == "Gaussian, smooth sd") second_of(p) else ~ 1, zero = if (p$family == "Poisson with a hurdle") second_of(p) else ~ 0)
fit_glmmTMB <- function(p, ready) { o <- parts_of(p); glmmTMB::glmmTMB(formula_of(p, "bars"), data = p$data, family = tmb_family(p), dispformula = o$disp, ziformula = o$zero, REML = TRUE) }
read_glmmTMB <- function(fit, p) {
  one <- \(type) { q <- predict(fit, newdata = p$new, type = type, se.fit = TRUE); from_se(q$fit, q$se.fit) }
  second <- switch(p$family, "Poisson with a hurdle" = list(one("zlink")), "Gaussian, smooth sd" = { # the sd itself, here as its logarithm
    q <- predict(fit, newdata = p$new, type = "disp", se.fit = TRUE); list(from_se(log(q$fit), q$se.fit / q$fit)) })
  par <- glmmTMB::family_params(fit)
  aux <- switch(p$family, "negative binomial" = c(theta = stats::sigma(fit)), "Tweedie" = c(power = unname(par), phi = stats::sigma(fit)), "beta" = c(phi = stats::sigma(fit)),
    "Student t" = c(sigma = stats::sigma(fit), nu = unname(par)), numeric())
  list(eta = c(list(one("link")), second), aux = aux)
}
engine("glmmTMB::glmmTMB(REML = TRUE)", "glmmTMB", TMB_FAMILIES, fit_glmmTMB, read_glmmTMB, "penalized likelihood")
