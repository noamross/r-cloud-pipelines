# Two problems where a general optimizer may be the wrong tool: a problem with structure, and one with several optima.
# Run from bench/: Rscript run_capped.R optimize/o4_special.R
# Writes optimize/results/special.csv.
# Raking: survey weights for 20 bootstrap samples, adjusted to 5 margins. Same result: every margin within 1e-6 of
# its target and no weight more than 0.01% from the weight of the first method.
# Several optima: waves in a noisy series, 20 seeds. A seed counts as found when the sum of squares is within 1e-6
# (relative) of the best known one; a result is the same when all seeds found it. median_s is the time of one seed.
source("optimize/_optimize.R")
OUT <- "optimize/results/special.csv"
PKGS <- c("collapse", "ipfp", "nloptr", "lbfgs", "DEoptim")
unlink(OUT)

## Raking -----
set.seed(1)
levels <- c(52, 40, 60, 48, 30); cells <- 9000
g <- lapply(levels, \(k) sample(k, cells, TRUE)); stopifnot(vapply(g, \(x) length(unique(x)), 0) == levels)
first <- cumsum(c(0, levels[-5])); at <- Map(`+`, g, first) # row of each cell in the vector of all totals
base <- 1 + rpois(cells, 20)
# targets from a population that differs from the sample in every category, so that they agree with each other
population <- base * exp(Reduce(`+`, Map(\(x, k) rnorm(k, 0, 0.2)[x], g, levels)) + rnorm(cells, 0, 0.3))
sums <- function(w, k) if (requireNamespace("collapse", quietly = TRUE)) collapse::fsum(w, groups[[k]], use.g.names = FALSE) else as.vector(rowsum(w, g[[k]]))
groups <- if (requireNamespace("collapse", quietly = TRUE)) lapply(g, \(x) collapse::GRP(factor(x, seq_len(max(x))))) else g
totals <- lapply(seq_along(g), \(k) as.vector(rowsum(population, g[[k]])))
y <- unlist(totals)
boot <- rmultinom(20, sum(base), base) + 0
sweeps <- NULL
margin_error <- function(w) max(vapply(seq_along(g), \(k) max(abs(as.vector(rowsum(w, g[[k]])) / totals[[k]] - 1)), 0))
rake <- function(w, tol = 1e-8, maxit = 1000) {
  for (i in seq_len(maxit)) {
    off <- 0
    for (k in seq_along(g)) { r <- totals[[k]] / sums(w, k); off <- max(off, abs(r - 1)); w <- w * r[g[[k]]] }
    if (off < tol) break
  }
  sweeps <<- c(sweeps, i)
  w
}
# The same solution as w0 * exp(sum of one term per margin), found with a general optimizer on those 230 terms
dual <- function(w0, start, solve) {
  weights <- function(l) w0 * exp(Reduce(`+`, lapply(at, \(i) l[i])))
  size <- sum(w0)
  f <- function(l) (sum(weights(l)) - sum(y * l)) / size
  grad <- function(l) { w <- weights(l); (unlist(lapply(seq_along(g), \(k) sums(w, k))) - y) / size }
  l <- solve(start, f, grad)
  list(w = weights(l), l = l)
}
nloptr_solve <- function(l, f, grad) nloptr::nloptr(l, f, grad, opts = list(algorithm = "NLOPT_LD_LBFGS", ftol_rel = 1e-16, xtol_rel = 1e-12, maxeval = 5000))$solution
lbfgs_solve <- function(l, f, grad) lbfgs::lbfgs(f, grad, l, invisible = 1, epsilon = 1e-9)$par
# Full sample first: its weights (or terms) are the start of every bootstrap sample
full <- function() rake(as.numeric(base))
all_samples <- function(f) function() apply(boot, 2, f)
methods <- list(
  "loop over margins with collapse::fsum(), warm start" = function() { ratio <- full() / base; apply(boot, 2, \(n) rake(n * ratio)) },
  "the same loop, cold start" = all_samples(\(n) rake(n)),
  "ipfp::ipfp()" = function() { A <- do.call(rbind, lapply(seq_along(g), \(k) 1 * outer(seq_len(levels[k]), g[[k]], `==`))); apply(boot, 2, \(n) ipfp::ipfp(y, A, n, tol = 1e-10, maxit = 10000)) },
  "dual with nloptr LBFGS, warm start" = function() { l <- dual(base, numeric(length(y)), nloptr_solve)$l; apply(boot, 2, \(n) dual(n, l, nloptr_solve)$w) },
  "dual with lbfgs::lbfgs(), warm start" = function() { l <- dual(base, numeric(length(y)), lbfgs_solve)$l; apply(boot, 2, \(n) dual(n, l, lbfgs_solve)$w) })
names(methods)[1:2] <- if (requireNamespace("collapse", quietly = TRUE)) names(methods)[1:2] else c("loop over margins with rowsum(), warm start", "the same loop, cold start")
task <- "raking, 9,000 cells, 230 totals, 20 bootstrap samples"
message(task)
pkg_of <- c("", "", "ipfp", "nloptr", "lbfgs")
ref <- NULL
for (i in seq_along(methods)) {
  m <- names(methods)[i]
  if (nzchar(pkg_of[i]) && !have(pkg_of[i], m)) next
  r <- timed(methods[[i]]); w <- r$value
  sweeps <- NULL; invisible(methods[[i]]()); per_sample <- if (length(sweeps)) mean(utils::tail(sweeps, 20)) else NA
  if (is.null(ref)) ref <- w
  margin <- max(apply(w, 2, margin_error)); diff <- max(abs(w - ref) / pmax(ref, 1))
  message(sprintf("  %-52s %8.3f s  margin error %8.1e  weight difference %8.1e  sweeps %s", m, r$seconds, margin, diff, per_sample))
  save_row(OUT, task, cells, m, r$seconds, margin < 1e-6 && diff < 1e-4, PKGS, margin_error = margin, max_diff = diff, sweeps = per_sample, found = NA, seeds = NA)
}

## Several optima -----
# y = two waves + noise. Parameters: for each wave a sine part, a cosine part and a frequency.
set.seed(2); t <- 1:100
waves <- function(p) { out <- 0; for (j in seq(1, length(p), 3)) out <- out + p[j] * sin(2 * pi * p[j + 2] * t) + p[j + 1] * cos(2 * pi * p[j + 2] * t); out }
problem <- function(truth) {
  obs <- waves(truth) + rnorm(length(t), 0, 0.5); k <- length(truth) / 3
  sse <- function(p) sum((obs - waves(p))^2)
  list(sse = sse, lower = rep(c(-3, -3, 0.01), k), upper = rep(c(3, 3, 0.5), k),
    best = nlminb(truth, sse, control = list(rel.tol = 1e-12))$objective)
}
problems <- list("one wave in a noisy series (3 parameters), 20 seeds" = problem(c(1, 0.5, 0.11)),
  "two waves in a noisy series (6 parameters), 20 seeds" = problem(c(1, 0.5, 0.11, 0.7, -0.6, 0.27)))
for (task in names(problems)) {
  q <- problems[[task]]; message(task)
  random_start <- function() runif(length(q$lower), q$lower, q$upper)
  local <- function(p) nlminb(p, q$sse, lower = q$lower, upper = q$upper)
  # Each method starts from the same random point of the seed (DEoptim and CRS2 draw their own points)
  methods <- list(
    "optim() once, from a random point" = \(p) optim(p, q$sse)$value,
    "nlminb() once, from a random point" = \(p) local(p)$objective,
    "best of 20 nlminb() starts" = \(p) min(local(p)$objective, replicate(19, local(random_start())$objective)),
    "best of 200 nlminb() starts" = \(p) min(local(p)$objective, replicate(199, local(random_start())$objective)),
    "optim(method = \"SANN\")" = \(p) optim(p, q$sse, method = "SANN")$value,
    "DEoptim::DEoptim(), then nlminb()" = \(p) { d <- DEoptim::DEoptim(q$sse, q$lower, q$upper, DEoptim::DEoptim.control(trace = FALSE)); local(unname(d$optim$bestmem))$objective },
    "nloptr CRS2 (global), then nlminb()" = \(p) { o <- nloptr::nloptr(p, q$sse, lb = q$lower, ub = q$upper, opts = list(algorithm = "NLOPT_GN_CRS2_LM", maxeval = 5000, xtol_rel = 1e-6, ranseed = sample.int(1e6, 1))); local(o$solution)$objective })
  for (m in names(methods)) {
    pkg <- if (grepl("^DEoptim", m)) "DEoptim" else if (grepl("^nloptr", m)) "nloptr"
    if (!is.null(pkg) && !have(pkg, m)) next
    s <- numeric(20); v <- numeric(20)
    for (seed in 1:20) { set.seed(seed); p <- random_start(); gc(FALSE); s[seed] <- clock(function() v[seed] <<- methods[[m]](p)) }
    found <- sum(v <= q$best * (1 + 1e-6))
    message(sprintf("  %-40s %8.3f s  found %2d of 20", m, median(s), found))
    save_row(OUT, task, length(t), m, median(s), found == 20, PKGS, margin_error = NA, max_diff = NA, sweeps = NA, found = found, seeds = 20)
  }
}
