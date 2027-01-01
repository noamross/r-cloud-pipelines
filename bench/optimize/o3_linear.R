# Linear, integer and quadratic problems: which solver, and what does a modelling layer cost?
# Run from bench/: Rscript run_capped.R optimize/o3_linear.R
# Writes optimize/results/linear.csv. build_s is the time to make the input of the solver, solve_s the time of the
# solver call; median_s is their sum. In CVXR the solver call includes its translation of the problem. gap is the
# relative distance of the objective from the best value (for the integer problem: from the best lower bound), and
# violation the largest amount by which a constraint is broken. Same result: feasible (violation below 1e-6) and a
# gap below 1e-6, or at most 1% for the integer problem, where every solver that can set it gets this gap.
source("optimize/_optimize.R")
suppressPackageStartupMessages(library(Matrix))
OUT <- "optimize/results/linear.csv"
PKGS <- c("highs", "Rglpk", "lpSolve", "ROI", "ROI.plugin.highs", "CVXR", "quadprog", "osqp", "clarabel")
LIMIT <- 10 # seconds for one solver call

# In CVXR 1.9 the sums over the columns form a row: they are compared with t(demand). With demand itself, every column
# is compared with every demand, without a message.
# Every method: build() makes the input, solve(input) returns the solution as a plain vector
run_task <- function(task, n, methods, judge, ok) {
  message(task)
  res <- list()
  for (m in names(methods)) {
    x <- methods[[m]]
    if (!all(vapply(x$pkg, have, NA, what = m))) next
    r <- tryCatch({
      b <- timed(x$build)
      s <- timed(function() x$solve(b$value))
      list(build = b$seconds, solve = s$seconds, value = as.numeric(s$value))
    }, error = function(e) { message("  ", m, " failed: ", substr(gsub("\\s+", " ", conditionMessage(e)), 1, 200)); NULL })
    if (!is.null(r)) res[[m]] <- r
  }
  j <- judge(lapply(res, `[[`, "value"))
  for (m in names(res)) {
    r <- res[[m]]
    message(sprintf("  %-44s build %7.3f  solve %7.3f  gap %9.2g  violation %9.2g", m, r$build, r$solve, j$gap[[m]], j$violation[[m]]))
    save_row(OUT, task, n, m, r$build + r$solve, isTRUE(ok(j$gap[[m]], j$violation[[m]])), PKGS, build_s = r$build, solve_s = r$solve, gap = j$gap[[m]], violation = j$violation[[m]])
  }
}
unlink(OUT)

# Transport: `from` sources with a supply, `to` sinks with a demand, cost is the distance. x[i, j] by columns.
set.seed(1); from <- 100; to <- 200
a <- matrix(runif(2 * from), from); b <- matrix(runif(2 * to), to)
cost <- as.vector(sqrt(outer(a[, 1], b[, 1], "-")^2 + outer(a[, 2], b[, 2], "-")^2))
demand <- sample(10:50, to, TRUE); supply <- sample(20:100, from, TRUE); supply <- ceiling(supply * 1.1 * sum(demand) / sum(supply))
nv <- from * to; dirs <- c(rep("<=", from), rep(">=", to)); rhs <- c(supply, demand)
rows <- function() rbind(kronecker(t(rep(1, to)), Diagonal(from)), kronecker(Diagonal(to), t(rep(1, from))))
A <- as(rows(), "CsparseMatrix")
simple <- function(A) { s <- as(A, "TsparseMatrix"); slam::simple_triplet_matrix(s@i + 1L, s@j + 1L, s@x, nrow(A), ncol(A)) }
highs_input <- function(A, obj, dirs, rhs, ...) list(L = obj, A = A, lhs = ifelse(dirs == ">=", rhs, -Inf), rhs = ifelse(dirs == "<=", rhs, Inf), ...)
run_highs <- function(p, ...) { r <- do.call(highs::highs_solve, c(p, list(control = highs::highs_control(threads = 1, time_limit = LIMIT, ...)))); r$primal_solution }
run_task("transport, 100 sources and 200 sinks (linear, 20,000 variables)", nv, list(
  "highs::highs_solve()" = list(pkg = "highs", build = \() highs_input(as(rows(), "CsparseMatrix"), cost, dirs, rhs, lower = rep(0, nv), upper = rep(Inf, nv)), solve = \(p) run_highs(p)),
  "Rglpk::Rglpk_solve_LP()" = list(pkg = "Rglpk", build = \() simple(as(rows(), "CsparseMatrix")), solve = \(A) Rglpk::Rglpk_solve_LP(cost, A, dirs, rhs)$solution),
  "lpSolve::lp()" = list(pkg = "lpSolve", build = \() { s <- as(as(rows(), "CsparseMatrix"), "TsparseMatrix"); cbind(s@i + 1, s@j + 1, s@x) },
    solve = \(d) lpSolve::lp("min", cost, dense.const = d, const.dir = dirs, const.rhs = rhs)$solution),
  "lpSolve::lp.transport()" = list(pkg = "lpSolve", build = \() matrix(cost, from), solve = \(C) lpSolve::lp.transport(C, "min", rep("<=", from), supply, rep(">=", to), demand)$solution),
  "ROI::ROI_solve() with highs" = list(pkg = c("ROI", "ROI.plugin.highs"), build = \() ROI::OP(cost, ROI::L_constraint(simple(as(rows(), "CsparseMatrix")), dirs, rhs)),
    solve = \(p) ROI::solution(ROI::ROI_solve(p, solver = "highs"))),
  "CVXR::psolve(), default solver" = list(pkg = "CVXR", build = \() {
    v <- CVXR::Variable(c(from, to), nonneg = TRUE)
    list(v = v, p = CVXR::Problem(CVXR::Minimize(CVXR::sum_entries(matrix(cost, from) * v)),
      list(CVXR::sum_entries(v, axis = 1) <= supply, CVXR::sum_entries(v, axis = 2) >= t(demand))))
  }, solve = \(p) { CVXR::psolve(p$p); CVXR::value(p$v) })),
  judge = function(x) {
    obj <- vapply(x, \(v) sum(cost * v), 0); viol <- vapply(x, \(v) max(0, -v, drop(as.matrix(A %*% v))[seq_len(from)] - supply, demand - drop(as.matrix(A %*% v))[-seq_len(from)]), 0)
    best <- min(obj[viol < 1e-6]); list(gap = as.list(abs(obj - best) / best), violation = as.list(viol))
  }, ok = \(gap, viol) gap < 1e-6 && viol < 1e-6)

# Reserve selection: buy the cheapest set of sites that holds a fifth of the sites of each of 50 species
set.seed(1); sites <- 1000; species <- 50
occurs <- matrix(rbinom(species * sites, 1, rep(runif(species, 0.02, 0.3), sites)), species)
price <- round(rlnorm(sites, log(100), 0.5)); target <- ceiling(0.2 * rowSums(occurs))
S <- as(occurs, "CsparseMatrix"); ge <- rep(">=", species)
bound <- NA
run_task("reserve selection, 1,000 sites and 50 species (integer)", sites, list(
  "highs::highs_solve(), gap 1%" = list(pkg = "highs", build = \() highs_input(as(occurs, "CsparseMatrix"), price, ge, target, lower = rep(0, sites), upper = rep(1, sites), types = rep("I", sites)),
    solve = \(p) { r <- do.call(highs::highs_solve, c(p, list(control = highs::highs_control(threads = 1, time_limit = LIMIT, mip_rel_gap = 0.01)))); bound <<- r$info$mip_dual_bound; r$primal_solution }),
  "Rglpk::Rglpk_solve_LP(), no gap to set, 10 s limit" = list(pkg = "Rglpk", build = \() simple(S), solve = \(A) Rglpk::Rglpk_solve_LP(price, A, ge, target, types = rep("B", sites), control = list(tm_limit = LIMIT * 1000))$solution),
  "lpSolve::lp(), no gap to set, 10 s limit" = list(pkg = "lpSolve", build = \() occurs, solve = \(m) { r <- lpSolve::lp("min", price, m, ge, target, all.bin = TRUE, timeout = LIMIT); r$solution }),
  "ROI::ROI_solve() with highs, gap 1%" = list(pkg = c("ROI", "ROI.plugin.highs"), build = \() ROI::OP(price, ROI::L_constraint(simple(S), ge, target), types = rep("B", sites)),
    solve = \(p) ROI::solution(ROI::ROI_solve(p, solver = "highs", control = list(threads = 1, time_limit = LIMIT, mip_rel_gap = 0.01)))),
  "CVXR::psolve() with highs, gap 1%" = list(pkg = c("CVXR", "highs"), build = \() { v <- CVXR::Variable(sites, boolean = TRUE); list(v = v, p = CVXR::Problem(CVXR::Minimize(CVXR::sum_entries(price * v)), list(occurs %*% v >= target))) },
    solve = \(p) { CVXR::psolve(p$p, solver = "HIGHS", threads = 1, time_limit = LIMIT, mip_rel_gap = 0.01); CVXR::value(p$v) })),
  judge = function(x) {
    obj <- vapply(x, \(v) sum(price * v), 0); viol <- vapply(x, \(v) max(0, target - drop(occurs %*% v), abs(v - round(v))), 0)
    # the bound comes from highs; without it there is no gap
    list(gap = as.list(ifelse(viol < 1e-6, (obj - bound) / obj, NA)), violation = as.list(viol)) # no gap for a solution that breaks a constraint
  }, ok = \(gap, viol) gap <= 0.01 + 1e-9 && viol < 1e-6)

# Portfolio: the weights (not negative, sum 1) with the best return for their risk
for (assets in c(30, 100, 300)) {
set.seed(1)
load <- matrix(rnorm(assets * 5, 0, 0.1), assets); covariance <- tcrossprod(load) + diag(runif(assets, 0.01, 0.05)); returns <- runif(assets, 0, 0.1); risk <- 5
P <- risk * covariance
cons <- function() rbind(rep(1, assets), diag(assets))
lower <- c(1, rep(0, assets)); upper <- c(1, rep(Inf, assets))
osqp_run <- function(p, ...) osqp::solve_osqp(p$P, -returns, p$A, lower, upper, osqp::osqpSettings(verbose = FALSE, ...))$x
qp_input <- function() list(P = as(P, "CsparseMatrix"), A = as(cons(), "CsparseMatrix"))
run_task(sprintf("portfolio of %d assets (quadratic)", assets), assets, list(
  "quadprog::solve.QP()" = list(pkg = "quadprog", build = \() t(cons()), solve = \(At) quadprog::solve.QP(P, returns, At, lower, meq = 1)$solution),
  "osqp::solve_osqp(), default tolerances" = list(pkg = "osqp", build = qp_input, solve = \(p) osqp_run(p)),
  "osqp::solve_osqp(), tolerances 1e-9" = list(pkg = "osqp", build = qp_input, solve = \(p) osqp_run(p, eps_abs = 1e-9, eps_rel = 1e-9, max_iter = 100000L)),
  "clarabel::clarabel()" = list(pkg = "clarabel", build = \() list(P = as(P, "CsparseMatrix"), A = as(rbind(rep(1, assets), -diag(assets)), "CsparseMatrix")),
    solve = \(p) clarabel::clarabel(A = p$A, b = c(1, rep(0, assets)), q = -returns, P = p$P, cones = list(z = 1L, l = assets), control = list(verbose = FALSE))$x),
  "highs::highs_solve()" = list(pkg = "highs", build = \() highs_input(as(t(rep(1, assets)), "CsparseMatrix"), -returns, "<=", 1, lower = rep(0, assets), upper = rep(Inf, assets), Q = as(as(P, "CsparseMatrix"), "generalMatrix")),
    solve = \(p) { p$lhs <- 1; run_highs(p) }),
  "CVXR::psolve(), default solver" = list(pkg = "CVXR", build = \() { v <- CVXR::Variable(assets, nonneg = TRUE)
    list(v = v, p = CVXR::Problem(CVXR::Minimize(CVXR::quad_form(v, P) / 2 - CVXR::sum_entries(returns * v)), list(CVXR::sum_entries(v) == 1))) },
    solve = \(p) { CVXR::psolve(p$p); CVXR::value(p$v) })),
  judge = function(x) {
    obj <- vapply(x, \(v) drop(crossprod(v, P %*% v)) / 2 - sum(returns * v), 0); viol <- vapply(x, \(v) max(0, -v, abs(sum(v) - 1)), 0)
    best <- min(obj[viol < 1e-6]); list(gap = as.list((obj - best) / abs(best)), violation = as.list(viol))
  }, ok = \(gap, viol) abs(gap) < 1e-6 && viol < 1e-6)
}
