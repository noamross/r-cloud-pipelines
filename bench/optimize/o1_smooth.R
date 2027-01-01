# Which optimizer for a smooth likelihood, and what helps more: the optimizer, a gradient, a compiled objective or scaling?
# Run from bench/: Rscript run_capped.R optimize/o1_smooth.R
# Writes optimize/results/smooth.csv. The model is a Weibull survival regression with censoring; the reference is
# survival::survreg(). A fit is right when no parameter is more than 0.1 standard errors from the best fit that any
# method found, not finished from 0.1 to 0.5, and wrong above 0.5. All methods may run 10,000 iterations and 100,000
# evaluations; the rows "default limits" keep the limits of the function. The last tasks ask from how many parameters
# RTMB pays. The columns loglik_gap and max_se say how far it is from that fit; code is what the function
# reports, and says_converged is what that code means in the help page of the function (the codes differ).
source("optimize/_optimize.R")
suppressPackageStartupMessages(library(survival))
OUT <- "optimize/results/smooth.csv"
PKGS <- c("survival", "ucminf", "nloptr", "lbfgs", "RTMB", "Rcpp")

# log T = X b + s W. Parameters: b, then log(s).
make_data <- function(n, X) {
  beta <- c(3, rnorm(ncol(X) - 1, 0, 0.1) / apply(X[, -1, drop = FALSE], 2, sd))
  beta[1] <- 3 - sum(colMeans(X)[-1] * beta[-1])
  logt <- drop(X %*% beta) + 0.7 * log(rexp(n))
  logc <- 3.5 + 0.7 * log(rexp(n))
  list(X = X, logt = pmin(logt, logc), event = as.numeric(logt <= logc))
}
nll <- function(p, d) {
  k <- ncol(d$X); z <- (d$logt - drop(d$X %*% p[-(k + 1)])) / exp(p[k + 1])
  -sum(d$event * (z - p[k + 1]) - exp(z))
}
gradient <- function(p, d) {
  k <- ncol(d$X); s <- exp(p[k + 1]); z <- (d$logt - drop(d$X %*% p[-(k + 1)])) / s; r <- d$event - exp(z)
  c(drop(crossprod(d$X, r)) / s, sum(r * z + d$event))
}
numeric_gradient <- function(f, p, h) vapply(seq_along(p), \(i) { e <- replace(numeric(length(p)), i, h[i]); (f(p + e) - f(p - e)) / (2 * h[i]) }, 0)

# The same two functions in C++
compiled <- tryCatch({
  Rcpp::sourceCpp(code = '
    #include <Rcpp.h>
    using namespace Rcpp;
    // [[Rcpp::export]]
    double nll_cpp(NumericVector p, NumericMatrix X, NumericVector logt, NumericVector event) {
      int n = X.nrow(), k = X.ncol(); double s = std::exp(p[k]), out = 0; std::vector<double> eta(n, 0.0);
      for (int j = 0; j < k; j++) { const double *x = &X(0, j); for (int i = 0; i < n; i++) eta[i] += x[i] * p[j]; }
      for (int i = 0; i < n; i++) { double z = (logt[i] - eta[i]) / s; out -= event[i] * (z - p[k]) - std::exp(z); }
      return out;
    }
    // [[Rcpp::export]]
    NumericVector gradient_cpp(NumericVector p, NumericMatrix X, NumericVector logt, NumericVector event) {
      int n = X.nrow(), k = X.ncol(); double s = std::exp(p[k]); std::vector<double> eta(n, 0.0), r(n); NumericVector g(k + 1);
      for (int j = 0; j < k; j++) { const double *x = &X(0, j); for (int i = 0; i < n; i++) eta[i] += x[i] * p[j]; }
      for (int i = 0; i < n; i++) { double z = (logt[i] - eta[i]) / s; r[i] = event[i] - std::exp(z); g[k] += r[i] * z + event[i]; }
      for (int j = 0; j < k; j++) { const double *x = &X(0, j); double sum = 0; for (int i = 0; i < n; i++) sum += x[i] * r[i]; g[j] = sum / s; }
      return g;
    }')
  TRUE
}, error = function(e) { message("skipping compiled objective: ", conditionMessage(e)); FALSE })

# The limits of every method
ITER <- 1e4; EVAL <- 1e5
LIMITS <- list(iter.max = ITER, eval.max = EVAL)

# Loops as they are often written: a fixed step, or a full Newton step without any check
descent <- function(p, f, g, n, rate = 0.1, tol = 1e-6, maxit = ITER) {
  for (i in seq_len(maxit)) {
    step <- rate * g(p) / n
    if (!all(is.finite(step))) return(list(par = p, code = "not finite"))
    p <- p - step
    if (max(abs(step)) < tol) return(list(par = p, code = "0"))
  }
  list(par = p, code = "1")
}
newton <- function(p, f, g, tol = 1e-8, maxit = ITER) {
  for (i in seq_len(maxit)) {
    g0 <- g(p)
    step <- tryCatch({
      H <- vapply(seq_along(p), \(j) (g(replace(p, j, p[j] + 1e-7)) - g0) / 1e-7, g0)
      solve(H, g0)
    }, error = function(e) NULL)
    if (is.null(step) || !all(is.finite(step))) return(list(par = p, code = "not finite"))
    p <- p - step
    if (max(abs(step)) < tol) return(list(par = p, code = "0"))
  }
  list(par = p, code = "1")
}

# What a function reports as success: its code is one of `ok`
said <- function(par, code, ok = 0) list(par = par, code = as.character(code), says_converged = code %in% ok)

# Each method gets the start, objective and gradient and returns said()
methods_for <- function(d, parscale) {
  optim_as <- function(method, gr = TRUE, control = list()) function(p, f, g) {
    # for Nelder-Mead maxit counts evaluations
    o <- optim(p, f, if (gr) g, method = method, control = c(list(maxit = if (method == "Nelder-Mead") EVAL else ITER), control)); said(o$par, o$convergence)
  }
  nlminb_as <- function(gr) function(p, f, g) { o <- nlminb(p, f, if (gr) g, control = LIMITS); said(o$par, o$convergence) }
  rtmb <- function(hessian) function(p, f, g) {
    X <- d$X; logt <- d$logt; event <- d$event; k <- ncol(X)
    obj <- RTMB::MakeADFun(function(par) {
      "[<-" <- RTMB::ADoverload("[<-")
      z <- (logt - drop(X %*% par$b)) / exp(par$logs)
      -sum(event * (z - par$logs) - exp(z))
    }, list(b = p[-(k + 1)], logs = p[k + 1]), silent = TRUE)
    o <- nlminb(obj$par, \(q) { n_fn <<- n_fn + 1; obj$fn(q) }, \(q) { n_gr <<- n_gr + 1; obj$gr(q) }, if (hessian) obj$he, control = LIMITS)
    said(unname(o$par), o$convergence)
  }
  m <- list(
    "optim() as most write it, default limits" = list(run = function(p, f, g) { o <- optim(p, f); said(o$par, o$convergence) }),
    "optim(method = \"BFGS\") as most write it, default limits" = list(run = function(p, f, g) { o <- optim(p, f, method = "BFGS"); said(o$par, o$convergence) }),
    "nlminb() as most write it, default limits" = list(run = function(p, f, g) { o <- nlminb(p, f); said(o$par, o$convergence) }),
    "optim(method = \"Nelder-Mead\")" = list(run = optim_as("Nelder-Mead", gr = FALSE)),
    "optim(method = \"BFGS\")" = list(run = optim_as("BFGS", gr = FALSE)),
    "optim(method = \"BFGS\"), gradient" = list(run = optim_as("BFGS")),
    "optim(method = \"BFGS\"), gradient, parscale" = list(run = optim_as("BFGS", control = list(parscale = parscale))),
    "optim(method = \"L-BFGS-B\"), gradient" = list(run = optim_as("L-BFGS-B")),
    "nlminb()" = list(run = nlminb_as(FALSE)),
    "nlminb(), gradient" = list(run = nlminb_as(TRUE)),
    "nlm()" = list(run = function(p, f, g) { o <- nlm(f, p, iterlim = ITER); said(o$estimate, o$code, 1:2) }),
    "ucminf::ucminf(), gradient" = list(pkg = "ucminf", run = function(p, f, g) { o <- ucminf::ucminf(p, f, g, control = list(maxeval = EVAL)); said(o$par, o$convergence, c(1, 2, 4)) }),
    "nloptr LBFGS, gradient" = list(pkg = "nloptr", run = function(p, f, g) { o <- nloptr::nloptr(p, f, g, opts = list(algorithm = "NLOPT_LD_LBFGS", xtol_rel = 1e-8, maxeval = EVAL)); said(o$solution, o$status, 1:4) }),
    "lbfgs::lbfgs(), gradient" = list(pkg = "lbfgs", run = function(p, f, g) { o <- lbfgs::lbfgs(f, g, p, invisible = 1, max_iterations = ITER); said(o$par, o$convergence, 0:2) }),
    "gradient descent, fixed step (hand-written)" = list(run = function(p, f, g) { o <- descent(p, f, g, nrow(d$X)); said(o$par, o$code, "0") }),
    "Newton without safeguards (hand-written)" = list(run = function(p, f, g) { o <- newton(p, f, g); said(o$par, o$code, "0") }),
    "RTMB::MakeADFun() + nlminb()" = list(pkg = "RTMB", run = rtmb(FALSE)),
    "RTMB::MakeADFun() + nlminb() with Hessian" = list(pkg = "RTMB", run = rtmb(TRUE)))
  if (compiled) m <- c(m, list(
    "optim(method = \"BFGS\"), Rcpp objective" = list(cpp = TRUE, run = optim_as("BFGS", gr = FALSE)),
    "optim(method = \"BFGS\"), Rcpp objective and gradient" = list(cpp = TRUE, run = optim_as("BFGS")),
    "nlminb(), Rcpp objective and gradient" = list(cpp = TRUE, run = nlminb_as(TRUE))))
  Filter(\(x) is.null(x$pkg) || have(x$pkg, x$pkg), m)
}

# Runs all methods on one data set. `to_scaled` maps the parameters of a method to those of the scaled columns,
# where standard errors are comparable (the same slopes; the intercept at the mean of the predictors).
run_task <- function(task, d, to_scaled, reference_data, parscale, only = NULL) {
  message(task)
  ref <- survreg(Surv(exp(logt), event) ~ X - 1, data = reference_data, dist = "weibull")
  best <- c(unname(coef(ref)), log(ref$scale))
  se <- sqrt(diag(vcov(ref)))
  start <- numeric(ncol(d$X) + 1)
  # the hand-written gradient against finite differences, in the scaled parameters
  at <- best + 0.01
  fd <- numeric_gradient(\(q) nll(q, reference_data), at, rep(1e-6, length(at)))
  stopifnot(max(abs(fd - gradient(at, reference_data)) / pmax(1, abs(fd))) < 1e-4)
  if (compiled) stopifnot(all.equal(nll_cpp(at, d$X, d$logt, d$event), nll(at, d)), all.equal(gradient_cpp(at, d$X, d$logt, d$event), gradient(at, d)))

  res <- if (!is.null(only)) list() else list("survival::survreg()" = c(timed(function() {
    s <- survreg(Surv(exp(logt), event) ~ X - 1, data = d, dist = "weibull")
    said(c(unname(coef(s)), log(s$scale)), as.integer(s$iter >= survreg.control()$iter.max))
  }), list(n_fn = NA, n_gr = NA)))
  n_fn <- n_gr <- 0
  all_methods <- methods_for(d, parscale)
  for (m in if (is.null(only)) names(all_methods) else intersect(only, names(all_methods))) {
    x <- all_methods[[m]]
    f <- if (isTRUE(x$cpp)) function(p) { n_fn <<- n_fn + 1; nll_cpp(p, d$X, d$logt, d$event) } else function(p) { n_fn <<- n_fn + 1; nll(p, d) }
    g <- if (isTRUE(x$cpp)) function(p) { n_gr <<- n_gr + 1; gradient_cpp(p, d$X, d$logt, d$event) } else function(p) { n_gr <<- n_gr + 1; gradient(p, d) }
    environment(x$run)$n_fn <- 0; environment(x$run)$n_gr <- 0 # counters of the RTMB methods
    r <- tryCatch(timed(function() {
      n_fn <<- n_gr <<- 0
      env <- environment(x$run); env$n_fn <- env$n_gr <- 0
      out <- x$run(start, f, g)
      out$counts <- c(n_fn + env$n_fn, n_gr + env$n_gr)
      out
    }), error = function(e) { message("  ", m, " failed: ", conditionMessage(e)); list(value = list(par = rep(NA_real_, length(start)), code = "error", says_converged = FALSE, counts = c(NA, NA)), seconds = NA_real_) })
    res[[m]] <- c(r, list(n_fn = r$value$counts[1], n_gr = r$value$counts[2]))
  }
  # log-likelihood and distance in the scaled parameters
  ll <- vapply(res, \(r) { v <- -nll(to_scaled(r$value$par), reference_data); if (is.finite(v)) v else -Inf }, 0)
  top <- max(ll, -nll(best, reference_data)); at_top <- if (top > -nll(best, reference_data)) to_scaled(res[[which.max(ll)]]$value$par) else best
  for (m in names(res)) {
    r <- res[[m]]
    dist <- max(abs(to_scaled(r$value$par) - at_top) / se)
    if (!is.finite(dist)) dist <- Inf
    message(sprintf("  %-52s %8.3f s  gap %9.3g  se %9.3g  fn %5s gr %5s  code %s", m, r$seconds, top - ll[[m]], dist, r$n_fn, r$n_gr, r$value$code))
    save_row(OUT, task, nrow(d$X), m, r$seconds, dist < 0.1, PKGS, quality = if (dist < 0.1) "right" else if (dist <= 0.5) "not finished" else "wrong", loglik_gap = top - ll[[m]], max_se = dist, evals_fn = r$n_fn, evals_gr = r$n_gr, code = r$value$code, says_converged = r$value$says_converged)
  }
}

unlink(OUT)
set.seed(1); n <- 2e4
# A: 12 parameters, predictors of similar size
X <- cbind(1, matrix(rnorm(n * 10), n)); a <- make_data(n, X)
run_task("Weibull, 20,000 rows, 12 parameters, predictors of similar size", a, identity, a, rep(1, 12))

# B: fewer rows, so that the script stays short. 50 parameters; a share (0 to 1), an income and a year, 16 of each, plus the intercept
n <- 1e4
X <- cbind(1, matrix(unlist(lapply(1:16, \(i) list(runif(n), rlnorm(n, log(100), 0.6), sample(2000:2024, n, TRUE) + 0))), n))
b <- make_data(n, X)
centre <- c(0, colMeans(X)[-1]); spread <- c(1, apply(X[, -1], 2, sd))
scaled <- b; scaled$X <- sweep(sweep(X, 2, centre), 2, spread, "/")
to_scaled <- function(p) { k <- length(spread); c(p[1] + sum(p[2:k] * centre[-1]), p[2:k] * spread[-1], p[k + 1]) }
run_task("Weibull, 10,000 rows, 50 parameters, predictors as they are", b, to_scaled, scaled, c(1 / spread, 1))
run_task("Weibull, 10,000 rows, 50 parameters, predictors centred and scaled", scaled, identity, scaled, rep(1, 50))

# From how many parameters does RTMB pay? The same model, predictors of similar size
for (k in c(5, 12, 25, 50, 100)) {
  set.seed(1); X <- cbind(1, matrix(rnorm(1e4 * (k - 2)), 1e4)); d <- make_data(1e4, X)
  run_task(sprintf("Weibull, 10,000 rows, %d parameters, by size", k), d, identity, d, rep(1, k), only = c("nlminb()", "nlminb(), gradient", "RTMB::MakeADFun() + nlminb()"))
}
