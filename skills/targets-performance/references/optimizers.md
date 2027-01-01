# Optimizers: which function, and what matters more

**When this matters.** A profile shows `optim()`, `nlminb()`, `nls()`, a solver, or a loop that moves parameters until something stops changing. First ask whether a function fits this model already: `glm()`, `survival::survreg()`, `glmmTMB`, `mgcv`. If so, use it (`models.md`). Sampling from a posterior (MCMC) is a different job, with a page of its own.

## Choose

| Problem | First choice | Alternative | Avoid |
|----|----|----|----|
| Smooth function, such as a likelihood | `RTMB::MakeADFun()` for the gradient, then `nlminb()` | `optim(method = "BFGS")` with a hand-written gradient | `optim()` as it comes; own gradient descent or Newton loops |
| Many nonlinear least-squares fits | `minpack.lm::nlsLM()` | `gslnls::gsl_nls()` (needs the GSL library[^1]) | `nls()` without `tryCatch()`; `optim()` on the sum of squares |
| Linear or mixed integer | `highs::highs_solve()` | `Rglpk`, `lpSolve` for small or special problems | an integer problem without gap and time limit |
| Quadratic | up to about 100 variables `quadprog::solve.QP()`, above `highs::highs_solve()` (table below) | `clarabel`; `osqp` with tight tolerances | `osqp` with its default tolerances when digits matter |
| Convex problem that is easier to state than to build | `CVXR` | `ROI` to switch solvers | `CVXR` where the time of each solve matters |
| Several optima | `DEoptim`, then `nlminb()` | many `nlminb()` starts | one run; `optim(method = "SANN")`, also with `nlminb()` after it |
| Weights to margins | iterative proportional fitting | `survey::rake()` (not tested) | a general optimizer |

## A smooth objective

1.  Make parameters unconstrained (`log()` of scales, `qlogis()` of shares; bounds are the second choice). Centre and scale the predictors. `parscale` only rescales; centring also undoes that a year column is nearly a copy of the intercept.
2.  Give a gradient. `RTMB` computes it from the R code of the objective[^2]; write one by hand only when RTMB cannot, and compare it with finite differences. RTMB pays in time from about 50 to 100 parameters, depending on the computer (10,000 rows): with 100, 611 ms against 2.0 s for `nlminb()` alone; with 12, 85 ms against 61 ms. A gradient by hand was faster at every size (61 ms with 100). With fewer, take RTMB to save the work and the mistakes of your own gradient, not for speed.
3.  At the end check the convergence code **and** the gradient. Start a second time from elsewhere.

``` r
Z <- scale(X[, -1])  # X: model matrix with the intercept first
nll <- function(p) {  # Weibull survival with censoring: logt, event (1 or 0)
  z <- (logt - drop(cbind(1, Z) %*% p$b)) / exp(p$logs)
  -sum(event * (z - p$logs) - exp(z))
}
obj <- RTMB::MakeADFun(nll, list(b = numeric(ncol(X)), logs = 0), silent = TRUE)
fit <- nlminb(obj$par, obj$fn, obj$gr, control = list(iter.max = 10000, eval.max = 100000))
stopifnot(fit$convergence == 0, max(abs(obj$gr(fit$par))) < 0.1)
b <- fit$par[seq_len(ncol(X))]  # back to the units of X
b <- c(b[1] - sum(b[-1] * attr(Z, "scaled:center") / attr(Z, "scaled:scale")), b[-1] / attr(Z, "scaled:scale"))
```

## What helps more: the evidence

Weibull survival regression with censoring. Each cell: time, and the largest distance of a parameter from the best fit, in standard errors. **right**: below 0.1, where a 95% interval still holds the true value in 94.9% of cases; **not finished**: 0.1 to 0.5, down to 92.1%; **wrong**: above 0.5. "says it converged": the function reported success for a fit that is not right. "Default limits": as most people write the call; all other rows may run 10,000 iterations.

| Method | 12 parameters, similar sizes | 50 parameters, as they are | 50 parameters, centred and scaled |
|:---|:---|:---|:---|
| `survival::survreg()` | 104 ms, 0 | 104 ms, 0 | 167 ms, 0 |
| `optim() as most write it, default limits` | 122 ms, 87 **wrong** | 147 ms, 40 **wrong** | 148 ms, 303 **wrong** |
| `optim(method = "BFGS") as most write it, default limits` | 217 ms, 0.002 | 445 ms, over 1,000 **wrong** (says it converged) | 2.2 s, 0.026 |
| `nlminb() as most write it, default limits` | 84 ms, 0 | 1.2 s, 24 **wrong** | 445 ms, 0 |
| `optim(method = "Nelder-Mead")` | 1.5 s, 45 **wrong** (says it converged) | 25 s, 30 **wrong** (says it converged) | 22 s, 22 **wrong** (says it converged) |
| `optim(method = "BFGS")` | 205 ms, 0.002 | 449 ms, over 1,000 **wrong** (says it converged) | 2.2 s, 0.026 |
| `optim(method = "BFGS"), gradient` | 50 ms, 0.002 | 258 ms, 0.138 **not finished** (says it converged) | 194 ms, 0.001 |
| `optim(method = "BFGS"), gradient, parscale` | 50 ms, 0.002 | 218 ms, 0.009 | 186 ms, 0.001 |
| `optim(method = "L-BFGS-B"), gradient` | 19 ms, 0 | 2.4 s, 22 **wrong** (says it converged) | 29 ms, 0 |
| `nlminb()` | 81 ms, 0 | 9.2 s, 0 | 448 ms, 0 |
| `nlminb(), gradient` | 23 ms, 0 | 874 ms, 0 | 28 ms, 0 |
| `nlm()` | 100 ms, 0 | 158 ms, 37 **wrong** (says it converged) | 1.2 s, 0 |
| `ucminf::ucminf(), gradient` | 44 ms, 0 | 7 ms, 320 **wrong** (says it converged) | 152 ms, 0 |
| `nloptr LBFGS, gradient` | 25 ms, 0 | 16 ms, 320 **wrong** | 49 ms, 0 |
| `lbfgs::lbfgs(), gradient` | 36 ms, 0 | 1.1 s, 21 **wrong** | 61 ms, 0 |
| `gradient descent, fixed step (hand-written)` | 91 ms, 0.001 | 8.8 s, over 1,000 **wrong** | 168 ms, 0.001 |
| `Newton without safeguards (hand-written)` | 82 ms, over 1,000 **wrong** | 601 ms, over 1,000 **wrong** | 645 ms, over 1,000 **wrong** |
| `RTMB::MakeADFun() + nlminb()` | 164 ms, 0 | 4.3 s, 0 | 253 ms, 0 |
| `RTMB::MakeADFun() + nlminb() with Hessian` | 483 ms, 0 | 4.6 s, 0 | 2.2 s, 0 |
| `optim(method = "BFGS"), Rcpp objective` | 186 ms, 0.002 | 536 ms, over 1,000 **wrong** (says it converged) | 2.2 s, 0.026 |
| `optim(method = "BFGS"), Rcpp objective and gradient` | 44 ms, 0.002 | 270 ms, 0.142 **not finished** (says it converged) | 170 ms, 0.001 |
| `nlminb(), Rcpp objective and gradient` | 19 ms, 0 | 675 ms, 0 | 24 ms, 0 |

Source: benchmark results `optimize/smooth.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). The start is zero for every parameter. The hand-written methods are named as such.

- **A gradient helps most.** With 50 scaled parameters, BFGS became 11x faster with a hand-written gradient. The same objective in Rcpp, without a gradient, gained almost nothing (1.0x): this objective is already vectorized. For an objective that loops over rows, compiled code can gain much more[^3] (not tested here).
- **Limits alone repair some fits.** With predictors as they are, `nlminb()` with its default limits was wrong (24 standard errors). With 10,000 iterations it was right, in 9.2 s against 448 ms on scaled data.
- **Scaling repairs what limits do not.** `optim(method = "BFGS")` stopped by its own test, said it converged and was 1,018 standard errors away: its finite differences use a step of 1e-3 in every parameter[^4]. `L-BFGS-B` with a gradient stayed wrong with more iterations and was right on scaled data.
- **A fitting function is safest:** `survreg()` was right on all three. **Own routines fail:** a Newton loop without safeguards broke down on all three. Gradient descent with a fixed step was right on scaled data and wrong on data as they are.
- To compare many solvers on one problem: `optimx::opm()` does that[^5]. Nash recommends `optimx` or a successor over the defaults that `optim()` has[^6] (not timed here).

## Many curves

| Method | Time | Stopped with an error | Not finished | Wrong | Not right, but said converged |
|:---|:---|---:|---:|---:|---:|
| `nls() with SSlogis()` | 1.3 s | 26 | 0 | 0 | 0 |
| `nls(), one start for all curves` | 445 ms | 31 | 0 | 0 | 0 |
| `minpack.lm::nlsLM(), same start` | 335 ms | 0 | 1 | 0 | 0 |
| `gslnls::gsl_nls(), same start` | 466 ms | 0 | 0 | 2 | 2 |
| `optim() on the sum of squares, same start` | 235 ms | 0 | 2 | 9 | 10 |
| `optim(method = "BFGS") on the sum of squares` | 386 ms | 0 | 0 | 154 | 48 |
| `Levenberg-Marquardt, all curves as matrices (hand-written)` | 53 ms | 0 | 1 | 1 | 1 |

Source: benchmark results `optimize/curves.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). 1,000 logistic curves of 12 points; 100 stop before the curve levels off. The same three words as above: the distance of a curve is the square root of (its excess sum of squares / (the best sum / 9)), in standard errors, so 0.1 and 0.5 are 0.11% and 2.8% above the best sum of squares. The matrix version (`all_at_once()` in `bench/optimize/o2_curves.R` of the source repository) is worth its 30 lines only when the fits are a large part of the run.

## Linear, integer, quadratic

| Problem | Method | Time | Result |
|:---|:---|:---|:---|
| transport (linear) | `highs::highs_solve()` | 26 ms | right |
| transport (linear) | `Rglpk::Rglpk_solve_LP()` | 90 ms | right |
| transport (linear) | `lpSolve::lp()` | 61 ms | right |
| transport (linear) | `lpSolve::lp.transport()` | 50 ms | right |
| transport (linear) | `ROI::ROI_solve() with highs` | 39 ms | right |
| transport (linear) | `CVXR::psolve(), default solver` | 134 ms | right |
| reserve sites (integer) | `highs::highs_solve(), gap 1%` | 617 ms | right |
| reserve sites (integer) | `Rglpk::Rglpk_solve_LP(), no gap to set, 10 s limit` | 9.9 s | right |
| reserve sites (integer) | `lpSolve::lp(), no gap to set, 10 s limit` | 11 s | **no solution** |
| reserve sites (integer) | `ROI::ROI_solve() with highs, gap 1%` | 612 ms | right |
| reserve sites (integer) | `CVXR::psolve() with highs, gap 1%` | 602 ms | right |

| Quadratic: portfolio | 30 assets | 100 assets | 300 assets |
|:---|:---|:---|:---|
| `quadprog::solve.QP()` | 55 µs | 2 ms | 57 ms |
| `osqp::solve_osqp(), default tolerances` | 351 µs, **breaks a constraint by 7e-04** | 1 ms, **breaks a constraint by 2e-04** | 14 ms, **breaks a constraint by 2e-04** |
| `osqp::solve_osqp(), tolerances 1e-9` | 389 µs | 3 ms | 36 ms |
| `clarabel::clarabel()` | 428 µs | 3 ms | 42 ms |
| `highs::highs_solve()` | 538 µs | 2 ms | 6 ms |
| `CVXR::psolve(), default solver` | 1 ms | 3 ms | 28 ms |

Source: benchmark results `optimize/linear.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). Transport: 100 sources, 200 sinks. Sites: 1,000 sites, 50 species, every solver that can set it may stop 1% above the best bound. Portfolio: every solver, three sizes. "Time" includes building the input.

- `highs` brings its solver with it; `Rglpk` needs the GLPK library[^7]. Commercial solvers (CPLEX, Gurobi, MOSEK) are installed separately[^8], and in the benchmark of `prioritizr` CPLEX and Gurobi tended to be fastest[^9] (not tested here).
- CVXR 1.9: `sum_entries(v, axis = 2)` is a row. Compare it with `t(demand)`. With `demand` itself every column is compared with every demand, and there is no message.

``` r
# The cheapest sites that hold at least target[i] sites of species i; occurs: species x sites, 0 or 1
stopifnot(!anyNA(occurs), !anyNA(cost), !anyNA(target))  # highs() takes NA without a message
r <- highs::highs_solve(L = cost, A = Matrix::Matrix(occurs, sparse = TRUE), lhs = target, rhs = rep(Inf, nrow(occurs)),
  lower = rep(0, ncol(occurs)), upper = rep(1, ncol(occurs)), types = rep("I", ncol(occurs)),
  control = highs::highs_control(threads = 1, mip_rel_gap = 0.01, time_limit = 60))
stopifnot(r$status_message == "Optimal")  # stops also when the time limit ended the search
chosen <- which(r$primal_solution > 0.5)
```

## Structure, and several optima

Raking is a smooth convex problem with 230 unknowns, and still the simple loop wins:

| Method | Time | Largest error of a margin |
|:---|:---|:---|
| `loop over margins with collapse::fsum(), warm start` | 29 ms | 3e-10 |
| `the same loop, cold start` | 30 ms | 2e-10 |
| `ipfp::ipfp()` | 1.3 s | 6e-15 |
| `dual with nloptr LBFGS, warm start` | 153 ms | 7e-07 |
| `dual with lbfgs::lbfgs(), warm start` | 259 ms | 2e-07 |

Source: benchmark results `optimize/special.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). A warm start (begin from the weights of the full sample) changed the time little.

``` r
# g: one vector of categories per margin; totals: one vector per margin, named by category
rake <- function(w, g, totals, tol = 1e-8, maxit = 1000) {
  stopifnot("totals for each margin" = length(g) == length(totals), "NA in a margin" = !anyNA(g, recursive = TRUE), "NA in the weights" = !anyNA(w))
  g <- lapply(g, collapse::GRP)
  totals <- Map(function(group, total) {
    category <- as.character(group$groups[[1]])
    if (is.null(names(total)) || !identical(sort(names(total)), sort(category))) stop("the names of the totals must be the categories of the margin: ", toString(category))
    unname(total[category]) }, g, totals)
  sums <- vapply(totals, sum, 0)
  if (!all(is.finite(sums)) || diff(range(sums)) > 1e-6 * max(sums)) stop("the margins do not sum to the same total: ", toString(sums))
  for (i in seq_len(maxit)) {
    off <- 0
    for (k in seq_along(g)) { r <- totals[[k]] / collapse::fsum(w, g[[k]], use.g.names = FALSE)
      if (!all(is.finite(r))) stop("a category has no weight, for example in a bootstrap sample")
      off <- max(off, abs(r - 1)); w <- w * r[g[[k]]$group.id] }
    if (off < tol) return(w) }
  stop("raking did not converge in ", maxit, " iterations")
}
```

Several optima: waves with unknown frequency in a noisy series. Seeds, of 20, that reached the best known sum of squares, and time per seed:

| Method                                  | 3 parameters | 6 parameters |
|:----------------------------------------|:-------------|:-------------|
| `optim() once, from a random point`     | 4, 2 ms      | 0, 5 ms      |
| `nlminb() once, from a random point`    | 1, 698 µs    | 0, 3 ms      |
| `best of 20 nlminb() starts`            | 8, 20 ms     | 0, 91 ms     |
| `best of 200 nlminb() starts`           | 20, 200 ms   | 5, 875 ms    |
| `optim(method = "SANN"), then nlminb()` | 6, 90 ms     | 1, 117 ms    |
| `DEoptim::DEoptim(), then nlminb()`     | 20, 57 ms    | 20, 143 ms   |
| `nloptr CRS2 (global), then nlminb()`   | 8, 19 ms     | 4, 58 ms     |

Use `d <- DEoptim::DEoptim(f, lower, upper, DEoptim::DEoptim.control(trace = FALSE))` under `set.seed()`, then `nlminb(d$optim$bestmem, f, lower = lower, upper = upper)`. A global search cannot prove that it found the best point: run it twice with other seeds.

## In a {targets} pipeline

Split many fits into a few chunks (`branching.md`, `parallelism.md`), keep the convergence code next to the estimate, and make failures a target that you can read.

``` r
fit_one <- function(d) {
  id <- d$id[1]; d <- d[complete.cases(d$x, d$y), ]
  f <- tryCatch(minpack.lm::nlsLM(y ~ Asym / (1 + exp((xmid - x) / scal)), d, start = list(Asym = max(d$y), xmid = mean(d$x), scal = diff(range(d$x)) / 10)), error = \(e) NULL)
  p <- if (is.null(f)) c(Asym = NA, xmid = NA, scal = NA) else coef(f)
  data.frame(id = id, t(p), converged = !is.null(f) && f$convInfo$isConv)
}
list(tar_target(chunks, split(curves, curves$id %% 20), iteration = "list"),
  tar_target(fits, do.call(rbind, lapply(split(chunks, chunks$id), fit_one)), pattern = map(chunks)),
  tar_target(failed, fits[!fits$converged, ]))
```

A compiled objective in a worker: RTMB needs no compiler. Rcpp code has to be compiled in each R process, or live in a package (compiled code has a page of its own).

## Traps

- `optim()` stops after 100 iterations (500 for Nelder-Mead) and says so only in `$convergence` of the result[^10].
- `optim(method = "SANN")` always reports 0: it stops only at `maxit` evaluations[^11].
- `nls()` stops with an error on one bad curve and takes the loop with it. It also fails on data without noise, such as data made for a test[^12].
- An objective that returns `NaN` (or `Inf`): `optim(method = "BFGS")` and `"L-BFGS-B"` can stop with an error, and `nlminb()` can report "false convergence" at a point that is not the best. Returning `Inf` instead of `NaN` did not help in our test. Change the parameters so that the value cannot occur.
- A sum over zero rows is 0: an objective on empty data "converges" at the start values. Check the number of rows first.
- The help page of `nlminb()` calls it kept for historical reasons[^13]; on scaled data it was among the best here. `nloptr` stops after 100 evaluations by default: set `maxeval` and `xtol_rel`.

**Not tested:** objectives that loop over rows in R; more than 100 parameters for smooth functions; constraints other than bounds for smooth functions; `trust`, `marqLevAlg`, `roptim`; commercial solvers; `survey::rake()`; expensive black-box functions; several threads.

[^1]: Source: <https://cran.r-project.org/web/packages/gslnls/index.html> (retrieved 2027-01-01; GSL (\>= 2.3)).

[^2]: Source: <https://cran.r-project.org/web/packages/RTMB/index.html> (retrieved 2027-01-01; Automatic differentiation, to any order, is available for a rich subset of).

[^3]: Source: <https://www.jstatsoft.org/index.php/jss/article/view/v060i02/788> (retrieved 2027-01-01; usage, but using compiled languages for the objective function and gradient may give).

[^4]: Source: <https://stat.ethz.ch/R-manual/R-devel/library/stats/html/optim.html> (retrieved 2027-01-01; A vector of step sizes for the finite-difference approximation to the gradient, on par/parscale scale. Defaults to 1e-3.).

[^5]: Source: <https://search.r-project.org/CRAN/refmans/optimx/html/optimx-package.html> (retrieved 2027-01-01; opm() is the suggested replacement).

[^6]: Source: <https://www.jstatsoft.org/index.php/jss/article/view/v060i02/788> (retrieved 2027-01-01; that optimx(), or preferably an evolved replacement, be adopted by users for NLPE).

[^7]: Source: <https://cran.r-project.org/web/packages/Rglpk/index.html> (retrieved 2027-01-01; GLPK library package (e.g., libglpk-dev on Debian/Ubuntu)).

[^8]: Source: <https://cran.r-project.org/web/views/Optimization.html> (retrieved 2027-01-01; Typically, the corresponding libraries have to be installed separately.).

[^9]: Source: <https://cran.r-project.org/web/packages/prioritizr/vignettes/solver_benchmarks.html> (retrieved 2027-01-01; tend to be the fastest among the supported solvers.).

[^10]: Source: <https://stat.ethz.ch/R-manual/R-devel/library/stats/html/optim.html> (retrieved 2027-01-01; Defaults to 100 for the derivative-based methods, and 500 for).

[^11]: Source: <https://stat.ethz.ch/R-manual/R-devel/library/stats/html/optim.html> (retrieved 2027-01-01; maxit gives the total number of function evaluations: there is no other stopping criterion.).

[^12]: Source: <https://stat.ethz.ch/R-manual/R-devel/library/stats/html/nls.html> (retrieved 2027-01-01; The default settings of nls generally fail on artificial "zero-residual" data problems.).

[^13]: Source: <https://stat.ethz.ch/R-manual/R-devel/library/stats/html/nlminb.html> (retrieved 2027-01-01; For historical compatibility.).
