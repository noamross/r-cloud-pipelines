# Nonlinear least squares for many curves: which function, and how many curves end in the wrong place?
# Run from bench/: Rscript run_capped.R optimize/o2_curves.R
# Writes optimize/results/curves.csv. 1,000 logistic curves of 12 points; a tenth stop before the curve levels off.
# For each curve the best sum of squares that any method found is the reference. A curve is `failed` when the method
# stops with an error. The distance of a fit from the best one, in standard errors, is the square root of
# (its sum of squares - the best) / (the best / (12 - 3)): how far the parameters are apart together. A curve is right
# below 0.1, `unfinished` from 0.1 to 0.5 and `wrong` above 0.5. A result is the same when every curve is right.
# `converged_not_right` counts unfinished and wrong curves that the method reported as converged.
source("optimize/_optimize.R")
OUT <- "optimize/results/curves.csv"
PKGS <- c("minpack.lm", "gslnls")

set.seed(1); curves <- 1000; points <- 12
late <- seq_len(curves) %% 10 == 0
asym <- exp(rnorm(curves, log(100), 0.4)); mid <- ifelse(late, runif(curves, 9, 11), runif(curves, 3, 8)); scal <- runif(curves, 0.6, 1.6)
x <- as.numeric(0:(points - 1))
Y <- t(vapply(seq_len(curves), \(i) asym[i] / (1 + exp((mid[i] - x) / scal[i])) + rnorm(points, 0, 0.03 * asym[i]), x))
data <- lapply(seq_len(curves), \(i) data.frame(x = x, y = Y[i, ]))
start <- c(Asym = 100, xmid = 6, scal = 1)
model <- y ~ Asym / (1 + exp((xmid - x) / scal))
curve_of <- function(p) p[1] / (1 + exp((p[2] - x) / p[3]))
sse <- function(p, y) sum((y - curve_of(p))^2)

# A method for one curve returns c(Asym, xmid, scal, converged); an error makes the curve a failure
fitted_by <- function(fit) function() t(vapply(seq_len(curves), \(i)
  tryCatch(fit(data[[i]], Y[i, ]), error = function(e) rep(NA_real_, 4)), numeric(4)))
of_nls <- function(fit) c(coef(fit)[1:3], fit$convInfo$isConv)

# Levenberg-Marquardt for all curves at once: each row of Y is a curve, each row of P its parameters
all_at_once <- function(Y, x, start, maxit = 100, tol = 1e-10) {
  n <- nrow(Y); P <- matrix(start, n, 3, byrow = TRUE); lambda <- rep(1e-3, n); done <- rep(FALSE, n)
  X <- matrix(x, n, length(x), byrow = TRUE)
  residual <- function(P) Y - P[, 1] / (1 + exp((P[, 2] - X) / P[, 3]))
  ss <- rowSums(residual(P)^2)
  for (i in seq_len(maxit)) {
    q <- 1 / (1 + exp((P[, 2] - X) / P[, 3])); slope <- P[, 1] * q * (1 - q) / P[, 3]
    J <- list(q, -slope, -slope * (X - P[, 2]) / P[, 3]); r <- residual(P)
    g <- sapply(J, \(j) rowSums(j * r))
    h <- function(a, b) rowSums(J[[a]] * J[[b]])
    a <- h(1, 1) * (1 + lambda); b <- h(1, 2); c <- h(1, 3); d <- h(2, 2) * (1 + lambda); e <- h(2, 3); f <- h(3, 3) * (1 + lambda)
    # solve the 3 x 3 system of each curve with the adjugate
    A <- d * f - e * e; B <- c * e - b * f; C <- b * e - c * d; D <- a * f - c * c; E <- b * c - a * e; G <- a * d - b * b
    det <- a * A + b * B + c * C
    step <- cbind(A * g[, 1] + B * g[, 2] + C * g[, 3], B * g[, 1] + D * g[, 2] + E * g[, 3], C * g[, 1] + E * g[, 2] + G * g[, 3]) / det
    new <- P + step; ss_new <- rowSums(residual(new)^2)
    better <- !done & is.finite(ss_new) & ss_new <= ss
    done <- done | (better & ss - ss_new <= tol * ss)
    P[better, ] <- new[better, ]; ss[better] <- ss_new[better]
    lambda <- ifelse(better, lambda / 10, lambda * 10)
    if (all(done)) break
  }
  cbind(P, done)
}

methods <- list(
  "nls() with SSlogis()" = fitted_by(\(d, y) { f <- nls(y ~ SSlogis(x, Asym, xmid, scal), d); c(coef(f), f$convInfo$isConv) }),
  "nls(), one start for all curves" = fitted_by(\(d, y) of_nls(nls(model, d, start = start))),
  "minpack.lm::nlsLM(), same start" = fitted_by(\(d, y) of_nls(minpack.lm::nlsLM(model, d, start = start))),
  "gslnls::gsl_nls(), same start" = fitted_by(\(d, y) of_nls(gslnls::gsl_nls(model, data = d, start = start))),
  "optim() on the sum of squares, same start" = fitted_by(\(d, y) { o <- optim(start, sse, y = y); c(o$par, o$convergence == 0) }),
  "optim(method = \"BFGS\") on the sum of squares" = fitted_by(\(d, y) { o <- optim(start, sse, y = y, method = "BFGS"); c(o$par, o$convergence == 0) }),
  "Levenberg-Marquardt, all curves as matrices (hand-written)" = function() all_at_once(Y, x, start))
methods <- methods[vapply(names(methods), \(m) !grepl("::", m) || have(sub("::.*", "", m), m), NA)]

unlink(OUT)
task <- "1,000 logistic curves of 12 points"
res <- lapply(methods, timed)
ss <- sapply(res, \(r) vapply(seq_len(curves), \(i) sse(r$value[i, 1:3], Y[i, ]), 0))
best <- apply(ss, 1, min, na.rm = TRUE)
for (m in names(res)) {
  failed <- !is.finite(ss[, m]); away <- sqrt(pmax(0, ss[, m] - best) / (best / (points - 3)))
  unfinished <- !failed & away >= 0.1 & away <= 0.5; wrong <- !failed & away > 0.5; converged <- res[[m]]$value[, 4] %in% 1
  message(sprintf("  %-60s %7.3f s  failed %4d  unfinished %4d  wrong %4d  converged but not right %4d", m, res[[m]]$seconds, sum(failed), sum(unfinished), sum(wrong), sum((unfinished | wrong) & converged)))
  save_row(OUT, task, curves, m, res[[m]]$seconds, !any(failed | unfinished | wrong), PKGS,
    failed = sum(failed), unfinished = sum(unfinished), wrong = sum(wrong), converged_not_right = sum((unfinished | wrong) & converged), late_curves = sum(late))
}
