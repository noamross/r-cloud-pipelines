# Optimizers: which function, and what matters more

**When this matters.** A profile shows `optim()`, `nlminb()`, `nls()`, a solver, or a loop that moves parameters until something stops changing. First ask whether a function fits this model already: `glm()`, `survival::survreg()`, `glmmTMB`, `mgcv`. If so, use it (`models.md`). Sampling from a posterior (MCMC) is a different job, with a page of its own.

## Choose

| Problem | First choice | Alternative | Avoid |
|----|----|----|----|
| Smooth function, such as a likelihood | `RTMB::MakeADFun()` for the gradient, then `nlminb()` | `optim(method = "BFGS")` with a hand-written gradient | `optim()` as it comes; own gradient descent or Newton loops |
| Many nonlinear least-squares fits | `minpack.lm::nlsLM()` | `gslnls::gsl_nls()` (needs the GSL library[^1]) | `nls()` without `tryCatch()`; `optim()` on the sum of squares |
| Linear or mixed integer | `highs::highs_solve()` | `Rglpk`, `lpSolve` for small or special problems | an integer problem without gap and time limit |
| Quadratic | `quadprog::solve.QP()` (dense), `highs`, `clarabel` | `osqp` with tight tolerances | `osqp` with its default tolerances when digits matter |
| Convex problem that is easier to state than to build | `CVXR` | `ROI` to switch solvers | `CVXR` where the time of each solve matters |
| Several optima | `DEoptim`, then `nlminb()` | many `nlminb()` starts | one run; `optim(method = "SANN")` |
| Weights to margins | iterative proportional fitting | `survey::rake()` (not tested) | a general optimizer |

## A smooth objective

1.  Make parameters unconstrained (`log()` of scales, `qlogis()` of shares; bounds are the second choice). Centre and scale the predictors. `parscale` only rescales; centring also undoes that a year column is nearly a copy of the intercept.
2.  Give a gradient. `RTMB` computes it from the R code of the objective[^2]; write one by hand only when RTMB cannot, and compare it with finite differences.
3.  At the end check the convergence code **and** the gradient. Start a second time from elsewhere.

``` r
Z <- scale(X[, -1])  # X: model matrix with the intercept first
nll <- function(p) {  # Weibull survival with censoring: logt, event (1 or 0)
  z <- (logt - drop(cbind(1, Z) %*% p$b)) / exp(p$logs)
  -sum(event * (z - p$logs) - exp(z))
}
obj <- RTMB::MakeADFun(nll, list(b = numeric(ncol(X)), logs = 0), silent = TRUE)
fit <- nlminb(obj$par, obj$fn, obj$gr, control = list(iter.max = 1000, eval.max = 1000))
stopifnot(fit$convergence == 0, max(abs(obj$gr(fit$par))) < 0.1)
b <- fit$par[seq_len(ncol(X))]  # back to the units of X
b <- c(b[1] - sum(b[-1] * attr(Z, "scaled:center") / attr(Z, "scaled:scale")), b[-1] / attr(Z, "scaled:scale"))
```

## What helps more: the evidence

Weibull survival regression with censoring. Each cell: time, and the largest distance of a parameter from the best fit, in standard errors. **Bold**: more than 0.01, so the fit is wrong or not finished. "says ok": the function reported success for such a fit.

| Method | 12 parameters, similar sizes | 50 parameters, as they are | 50 parameters, centred and scaled |
|:---|:---|:---|:---|
| `survival::survreg()` | 57 ms, 0 | 133 ms, 0 | 120 ms, 0 |
| `optim() as it comes (Nelder-Mead)` | 141 ms, **87** | 155 ms, **40** | 152 ms, **303** |
| `optim(method = "BFGS")` | 216 ms, 0.002 | 509 ms, **over 1,000** (says ok) | 2.3 s, **0.026** (says ok) |
| `optim(method = "BFGS"), gradient` | 53 ms, 0.002 | 254 ms, **0.3** | 192 ms, 0.001 |
| `optim(method = "BFGS"), gradient, parscale` | 54 ms, 0.002 | 213 ms, 0.009 | 194 ms, 0.001 |
| `optim(method = "L-BFGS-B"), gradient` | 20 ms, 0 | 173 ms, **36** | 30 ms, 0 |
| `nlminb()` | 85 ms, 0 | 1.4 s, **24** | 459 ms, 0 |
| `nlminb(), gradient` | 24 ms, 0 | 134 ms, **24** | 29 ms, 0 |
| `nlm()` | 109 ms, 0 | 162 ms, **37** (says ok) | 1.2 s, 0 |
| `ucminf::ucminf(), gradient` | 47 ms, 0 | 7 ms, **320** (says ok) | 152 ms, 0 |
| `nloptr LBFGS, gradient` | 30 ms, 0 | 17 ms, **320** | 51 ms, 0 |
| `lbfgs::lbfgs(), gradient, at most 1,000 iterations` | 37 ms, 0 | 1.2 s, **21** | 61 ms, 0 |
| `gradient descent, fixed step (hand-written)` | 97 ms, 0.001 | 943 ms, **over 1,000** | 173 ms, 0.001 |
| `Newton without safeguards (hand-written)` | 90 ms, **over 1,000** | 621 ms, **over 1,000** | 662 ms, **over 1,000** |
| `RTMB::MakeADFun() + nlminb()` | 177 ms, 0 | 859 ms, **24** | 257 ms, 0 |
| `RTMB::MakeADFun() + nlminb() with Hessian` | 558 ms, 0 | 4.6 s, 0 | 2.2 s, 0 |
| `optim(method = "BFGS"), Rcpp objective` | 202 ms, 0.002 | 451 ms, **over 1,000** (says ok) | 2.2 s, **0.026** (says ok) |
| `optim(method = "BFGS"), Rcpp objective and gradient` | 48 ms, 0.002 | 247 ms, **0.3** | 175 ms, 0.001 |
| `nlminb(), Rcpp objective and gradient` | 25 ms, 0 | 112 ms, **24** | 23 ms, 0 |

Source: benchmark results `optimize/smooth.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). The start is zero for every parameter. The hand-written methods are named as such.

- **A gradient helps most.** With 50 scaled parameters, BFGS became 12x faster with a hand-written gradient. The same objective in Rcpp, without a gradient, made it only 1.1x faster than in R: this objective is already vectorized. For an objective that loops over rows, compiled code can gain much more[^3] (not tested here).
- **Scaling decides whether the answer is right.** With predictors as they are, `optim(method = "BFGS")` reported success 1,018 standard errors from the fit. Its finite differences use a step of 1e-3 in every parameter[^4].
- **A fitting function is safest.** `survreg()` was right on all three.
- **Own routines fail quietly or loudly.** A Newton loop without safeguards broke down on all three. Gradient descent with a fixed step was near the fit on scaled data and far from it on data as they are.
- To compare many solvers on one problem: `optimx::opm()` does that[^5]. Nash recommends `optimx` or a successor over the defaults that `optim()` has[^6] (not timed here).

## Many curves

| Method | Time | Stopped with an error | Ended elsewhere | of these, said converged |
|:---|:---|---:|---:|---:|
| `nls() with SSlogis()` | 2.2 s | 26 | 0 | 0 |
| `nls(), one start for all curves` | 1.1 s | 31 | 0 | 0 |
| `minpack.lm::nlsLM(), same start` | 1.2 s | 0 | 1 | 0 |
| `gslnls::gsl_nls(), same start` | 1.2 s | 0 | 2 | 2 |
| `optim() on the sum of squares, same start` | 520 ms | 0 | 14 | 13 |
| `optim(method = "BFGS") on the sum of squares` | 699 ms | 0 | 155 | 48 |
| `Levenberg-Marquardt, all curves as matrices (hand-written)` | 114 ms | 0 | 2 | 1 |

Source: benchmark results `optimize/curves.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). 1,000 logistic curves of 12 points; 100 stop before the curve levels off. "Ended elsewhere": sum of squares more than 0.01% above the best that any method found. The matrix version (`all_at_once()` in `bench/optimize/o2_curves.R` of the source repository) is worth its 30 lines only when the fits are a large part of the run.

## Linear, integer, quadratic

| Problem | Method | Time | Result |
|:---|:---|:---|:---|
| transport (linear) | `highs::highs_solve()` | 25 ms | right |
| transport (linear) | `Rglpk::Rglpk_solve_LP()` | 88 ms | right |
| transport (linear) | `lpSolve::lp()` | 59 ms | right |
| transport (linear) | `lpSolve::lp.transport()` | 48 ms | right |
| transport (linear) | `ROI::ROI_solve() with highs` | 30 ms | right |
| transport (linear) | `CVXR::psolve(), default solver` | 131 ms | right |
| reserve sites (integer) | `highs::highs_solve(), gap 1%` | 640 ms | right |
| reserve sites (integer) | `Rglpk::Rglpk_solve_LP(), no gap to set, 10 s limit` | 9.9 s | right |
| reserve sites (integer) | `lpSolve::lp(), no gap to set, 10 s limit` | 10 s | **no solution** |
| reserve sites (integer) | `ROI::ROI_solve() with highs, gap 1%` | 653 ms | right |
| reserve sites (integer) | `CVXR::psolve() with highs, gap 1%` | 653 ms | right |
| portfolio (quadratic) | `quadprog::solve.QP()` | 61 ms | right |
| portfolio (quadratic) | `osqp::solve_osqp(), default tolerances` | 14 ms | **breaks a constraint by 2e-04** |
| portfolio (quadratic) | `osqp::solve_osqp(), tolerances 1e-9` | 42 ms | right |
| portfolio (quadratic) | `clarabel::clarabel()` | 48 ms | right |
| portfolio (quadratic) | `highs::highs_solve()` | 8 ms | right |
| portfolio (quadratic) | `CVXR::psolve(), default solver` | 32 ms | right |

Source: benchmark results `optimize/linear.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). Transport: 100 sources, 200 sinks. Sites: 1,000 sites, 50 species, every solver that can set it may stop 1% above the best bound. Portfolio: 300 assets. "Time" includes building the input.

- `highs` brings its solver with it; `Rglpk` needs the GLPK library[^7]. Commercial solvers (CPLEX, Gurobi, MOSEK) are installed separately[^8], and in the benchmark of `prioritizr` CPLEX and Gurobi tended to be fastest[^9] (not tested here).
- CVXR 1.9: `sum_entries(v, axis = 2)` is a row. Compare it with `t(demand)`. With `demand` itself every column is compared with every demand, and there is no message.

``` r
# The cheapest sites that hold at least target[i] sites of species i; occurs: species x sites, 0 or 1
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
| `loop over margins with collapse::fsum(), warm start` | 23 ms | 3e-10 |
| `the same loop, cold start` | 24 ms | 2e-10 |
| `ipfp::ipfp()` | 1.5 s | 6e-15 |
| `dual with nloptr LBFGS, warm start` | 170 ms | 7e-07 |
| `dual with lbfgs::lbfgs(), warm start` | 279 ms | 2e-07 |

Source: benchmark results `optimize/special.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). A warm start (begin from the weights of the full sample) changed little: 8 sweeps instead of 9.

``` r
# g: one vector of categories per margin; totals: target per category, in the sorted order of the categories
rake <- function(w, g, totals, tol = 1e-8, maxit = 1000) {
  g <- lapply(g, collapse::GRP)
  for (i in seq_len(maxit)) { off <- 0; for (k in seq_along(g)) {
      r <- totals[[k]] / collapse::fsum(w, g[[k]], use.g.names = FALSE); stopifnot(is.finite(r))  # r: no weight in a category
      off <- max(off, abs(r - 1)); w <- w * r[g[[k]]$group.id] }
    if (off < tol) return(w) }
  stop("raking did not converge")
}
```

Several optima: waves with unknown frequency in a noisy series. Seeds, of 20, that reached the best known sum of squares, and time per seed:

| Method                                | 3 parameters | 6 parameters |
|:--------------------------------------|:-------------|:-------------|
| `optim() once, from a random point`   | 4, 2 ms      | 0, 5 ms      |
| `nlminb() once, from a random point`  | 1, 704 µs    | 0, 3 ms      |
| `best of 20 nlminb() starts`          | 8, 23 ms     | 0, 101 ms    |
| `best of 200 nlminb() starts`         | 20, 221 ms   | 5, 984 ms    |
| `optim(method = "SANN")`              | 0, 96 ms     | 0, 113 ms    |
| `DEoptim::DEoptim(), then nlminb()`   | 20, 61 ms    | 20, 159 ms   |
| `nloptr CRS2 (global), then nlminb()` | 8, 21 ms     | 4, 61 ms     |

Use `d <- DEoptim::DEoptim(f, lower, upper, DEoptim::DEoptim.control(trace = FALSE))` under `set.seed()`, then `nlminb(d$optim$bestmem, f, lower = lower, upper = upper)`. A global search cannot prove that it found the best point: run it twice with other seeds.

## In a {targets} pipeline

Split many fits into a few chunks (`branching.md`, `parallelism.md`), keep the convergence code next to the estimate, and make failures a target that you can read.

``` r
fit_one <- function(d) {
  f <- tryCatch(minpack.lm::nlsLM(y ~ Asym / (1 + exp((xmid - x) / scal)), d, start = list(Asym = max(d$y), xmid = mean(d$x), scal = 1)), error = \(e) NULL)
  p <- if (is.null(f)) c(Asym = NA, xmid = NA, scal = NA) else coef(f)
  data.frame(id = d$id[1], t(p), converged = !is.null(f) && f$convInfo$isConv)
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
- An objective that returns `NaN`: `optim(method = "BFGS")` and `"L-BFGS-B"` stop with an error; `nlminb()` can report "false convergence" at a point that is not the best. Return `Inf`, or better, change the parameters so that it cannot happen.
- A sum over zero rows is 0: an objective on empty data "converges" at the start values. Check the number of rows first.
- `nloptr` stops after 100 evaluations by default: set `maxeval` and `xtol_rel`.
- The help page of `nlminb()` calls it kept for historical reasons[^13]; on scaled data it was among the best here.

**Not tested:** objectives that loop over rows in R; more than 50 parameters for smooth functions; constraints other than bounds for smooth functions; `trust`, `marqLevAlg`, `roptim`; commercial solvers; `survey::rake()`; expensive black-box functions; several threads.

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
