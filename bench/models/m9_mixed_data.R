# Do newer packages find the same mixed models as lme4 and glmmTMB on data sets that come with these two?
# Run from bench/: Rscript run_capped.R models/m9_mixed_data.R      (about 2 minutes: two models have 73,421 rows)
# Writes models/results/mixed_data.csv: for each model the reference (lme4, or glmmTMB for families that lme4 lacks) and
# turboglmm with the same approximation (Laplace, or REML for linear models). One thread each.
# Same result: every fixed effect, also those of the zero inflation, within 0.01 of its standard error of the reference
# (max_gap_se), the standard errors within 1% (max_gap_of_se, without zero inflation), every standard deviation of a random
# effect within 1% (max_gap_sd), and a log likelihood that is not lower by more than 0.01 (loglik_gap is the one of the
# method minus the one of the reference). identical_to_ref is TRUE when all hold.
source("models/_models.R")
OUT <- "models/results/mixed_data.csv"
PKGS <- c("lme4", "glmmTMB", "turboglmm")
for (p in PKGS) if (!requireNamespace(p, quietly = TRUE)) { message("skipping: ", p, " is not installed"); quit(save = "no") }
data(list = c("cbpp", "VerbAgg", "grouseticks", "sleepstudy", "Penicillin", "Pastes", "InstEval"), package = "lme4")
data(list = c("Salamanders", "Owls", "epil2"), package = "glmmTMB")
InstEval$good <- as.integer(InstEval$y >= 4)
nb1 <- glmmTMB::nbinom1(); nb2 <- glmmTMB::nbinom2()
# name of the model = list(formula, data, family, formula for zero inflation)
MODELS <- list(
  "cbpp: binomial, one intercept" = list(cbind(incidence, size - incidence) ~ period + (1 | herd), cbpp, binomial()),
  "VerbAgg: yes/no, crossed" = list(r2 ~ Anger + Gender + btype + situ + (1 | id) + (1 | item), VerbAgg, binomial()),
  "grouseticks: Poisson, three intercepts" = list(TICKS ~ YEAR + cHEIGHT + (1 | BROOD) + (1 | INDEX) + (1 | LOCATION), grouseticks, poisson()),
  "sleepstudy: linear, correlated slope" = list(Reaction ~ Days + (Days | Subject), sleepstudy, gaussian()),
  "Penicillin: linear, crossed" = list(diameter ~ 1 + (1 | plate) + (1 | sample), Penicillin, gaussian()),
  "Pastes: linear, nested" = list(strength ~ 1 + (1 | batch / cask), Pastes, gaussian()),
  "InstEval: linear, crossed, 73,421 rows" = list(y ~ service + (1 | s) + (1 | d) + (1 | dept:service), InstEval, gaussian()),
  "Salamanders: negative binomial" = list(count ~ spp * mined + (1 | site), Salamanders, nb2),
  "Salamanders: negative binomial with zero inflation" = list(count ~ spp + mined + (1 | site), Salamanders, nb2, ~ mined),
  "Owls: negative binomial 1 with zero inflation" = list(SiblingNegotiation ~ FoodTreatment * SexParent + offset(log(BroodSize)) + (1 | Nest), Owls, nb1, ~ 1),
  "epil2: negative binomial, correlated slope" = list(y ~ Base * trt + Age + Visit + (Visit | subject), epil2, nb2),
  "InstEval: yes/no, crossed, 73,421 rows" = list(good ~ service + (1 | s) + (1 | d) + (1 | dept:service), InstEval, binomial()))

reference <- function(m) {
  family <- m[[3]]$family; zi <- if (length(m) > 3) m[[4]] else ~ 0
  if (family == "gaussian") return(list("lme4::lmer()" = \() lme4::lmer(m[[1]], m[[2]])))
  # glmer() takes minutes for the large model
  if (family %in% c("binomial", "poisson") && nrow(m[[2]]) < 50000) return(list("lme4::glmer()" = \() lme4::glmer(m[[1]], m[[2]], m[[3]])))
  list("glmmTMB::glmmTMB()" = \() glmmTMB::glmmTMB(m[[1]], data = m[[2]], family = m[[3]], ziformula = zi))
}
turbo <- function(m) turboglmm::turboglmm(m[[1]], m[[2]], m[[3]], ziformula = if (length(m) > 3) m[[4]], nAGQ = 1, control = turboglmm::turboglmm_control(threads = 1L))
estimates <- function(fit) {
  tmb <- inherits(fit, "glmmTMB"); part <- \(x) if (tmb) x$cond else x
  b <- part(nlme::fixef(fit)); zi <- if (tmb) nlme::fixef(fit)$zi else if (inherits(fit, "turboglmm")) nlme::fixef(fit, component = "zi")
  list(beta = b, se = sqrt(diag(as.matrix(part(vcov(fit)))))[seq_along(b)], zi = zi, zi_se = if (tmb && length(zi)) sqrt(diag(vcov(fit)$zi)), loglik = as.numeric(logLik(fit)),
    sd = sort(unlist(lapply(part(nlme::VarCorr(fit)), \(v) sqrt(diag(v))), use.names = FALSE))) # the packages order the groups differently
}
for (task in names(MODELS)) {
  m <- MODELS[[task]]; found <- list()
  out <- time_methods("models", task, nrow(m[[2]]), c(reference(m), "turboglmm::turboglmm(nAGQ = 1)" = \() turbo(m)), tempfile(), PKGS, value = \(fit) {
    e <- estimates(fit); found[[length(found) + 1]] <<- e; e$loglik
  })
  ref <- found[[1]]
  out$max_gap_se <- vapply(found, \(e) max(abs(c(e$beta[names(ref$beta)], e$zi) - c(ref$beta, ref$zi)) / c(ref$se, ref$zi_se)), 0)
  out$max_gap_of_se <- vapply(found, \(e) max(abs(e$se[match(names(ref$beta), names(e$beta))] / ref$se - 1)), 0)
  out$max_gap_sd <- vapply(found, \(e) max(abs(e$sd / ref$sd - 1)), 0)
  out$loglik_gap <- vapply(found, \(e) e$loglik - ref$loglik, 0)
  out$identical_to_ref <- out$max_gap_se < 0.01 & out$max_gap_of_se < 0.01 & out$max_gap_sd < 0.01 & out$loglik_gap > -0.01
  write_result(cbind(out, bench_env()), OUT)
  message(sprintf("    gap: fixed effects %.1e se, their standard errors %.1e, standard deviations %.1e, log likelihood %.1e", out$max_gap_se[2], out$max_gap_of_se[2], out$max_gap_sd[2], out$loglik_gap[2]))
}
