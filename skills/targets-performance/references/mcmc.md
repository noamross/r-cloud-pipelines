# MCMC and other slow fits

**When this matters.** A profile shows `brm()`, Stan, `gam.mh()` or another sampler, or a fit that takes minutes. First ask whether the answer needs MCMC at all. A cheaper method is a changed output and the user's decision.

| Instead of MCMC | Leaves out |
|----|----|
| `mgcv::rmvn(n, coef(b), vcov(b))` for a `gam`: a normal approximation, often accurate[^1] | skewness; uncertainty of the smoothing parameters, unless `vcov(b, unconditional = TRUE)`, which corrects for it[^2] |
| Laplace approximation: `glmmTMB`, or your own model in `RTMB` without compilation[^3] | priors (unless added), the shape of the posterior |
| Stan's `$laplace()`, a normal approximation at the mode[^4], or `$pathfinder()`, a variational method[^5] (neither measured here) | how good they are for your model: compare with a short MCMC run |

`gam.mh()` against the normal approximation, largest difference at 200 points of the linear predictor, in posterior standard deviations (in brackets: two chains against the other two, which is chance alone):

| model | means | ends of 95% intervals | time, gam.mh() | time, rmvn() |
|:---|:---|:---|:---|:---|
| Poisson GAM, 10,000 rows, mean count near 5 | 0.05 (0.08) | 0.15 (0.20) | 15 s | 12 ms |
| yes/no GAM, 200 rows, 22 of them yes | 0.68 (0.04) | 1.25 (0.28) | 5.3 s | 24 ms |

Source: benchmark results `mcmc/chains_diag.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). With many counts the approximation was enough, with few events not.

## Stan and brms: stanli

[stanli](https://github.com/seantalts/stanli) runs Stan models without a C++ compiler[^6]. Ask before you switch a project to it: it is young and its draws are not those of CmdStan. Install it from its R-universe[^7].

``` r
# once: install.packages("stanli", repos = c("https://seantalts.r-universe.dev", "https://cloud.r-project.org"))
stopifnot(stanli::stanli_runtime_info()$available)
m <- stanli::stanli_model(file = "model.stan", data = stan_data)
fit <- stanli::sample_model(m, chains = 4, warmup = 1000, samples = 1000, seed = 1)
draws <- posterior::as_draws_array(fit)
# brms 2.24 or later: fit <- brms::brm(formula, data = d, backend = "stanli", cores = 4, seed = 1)
```

Time from nothing to draws, 4 chains of 1,000 + 1,000 iterations, in a new R session:

| model | package | first time | again | min. bulk ESS | largest gap of a mean, in sd |
|:---|:---|:---|:---|---:|:---|
| 8 schools | rstan | 44 s | 2.4 s | 2241 | 0.00 |
| 8 schools | cmdstanr (CmdStan) | 65 s | 1.6 s | 1984 | 0.03 |
| 8 schools | stanli | 398 ms | 366 ms | 2350 | 0.04 |
| hierarchical logistic regression, 5,000 rows, 50 groups | rstan | 28 s | 8.1 s | 742 | 0.00 |
| hierarchical logistic regression, 5,000 rows, 50 groups | cmdstanr (CmdStan) | 38 s | 5.4 s | 919 | 0.05 |
| hierarchical logistic regression, 5,000 rows, 50 groups | stanli | 1.4 s | 1.4 s | 668 | 0.05 |
| brms: y \~ x1 + x2 + x3 + (1 \| g), 5,000 rows | brms::brm(backend = "rstan") | 31 s | 33 s | 905 | 0.00 |
| brms: y \~ x1 + x2 + x3 + (1 \| g), 5,000 rows | brms::brm(backend = "stanli") | 2.3 s | 2.6 s | 989 | 0.06 |

Source: benchmark results `mcmc/stan.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). Gaps are against rstan. Versions: rstan 2.39.1, cmdstanr 1.0.0.9000 ; CmdStan 2.40.0, stanli 0.48.1.

- `brms` has this backend from 2.24[^8]. Limits: the `future` argument of `brm()` is rejected[^9]; no standalone generated quantities and no CSV files per chain[^10]; seeded draws repeat only within one installation[^11].
- Agreement: run both backends once on the real model, and compare `posterior::summarise_draws()` of both: differences of means in posterior standard deviations, as above. Check R-hat below 1.01[^12] and bulk ESS above 100 per chain[^13].
- In a pipeline, return draws or summaries from the target, not the compiled model. A `brm()` target without `file=` compiled again in each new session with rstan (table). `file=` reuses a saved fit and by default never refits it, even when data change[^14]: leave it out under {targets}.

## Chains of `gam.mh()` in parallel, with model and data in shared memory

`mgcv::gam.mh()` runs one chain[^15] and builds the model matrix anew in each call. Put the fitted model **and** its model matrix in shared memory with [mori](https://cran.r-project.org/package=mori). Sharing the model alone saved nothing here, because the matrix is the large part.

``` r
# The model with its model matrix, once in shared memory. The object has to live until all chains are done.
gam_shared <- function(b) {
  stopifnot(inherits(b, "gam"), !inherits(b, "bam"))
  loadNamespace("mgcv")  # a model read from disk does not load it, and model.matrix() would build another matrix
  b$X_shared <- model.matrix(b)
  class(b) <- c("gam_shared_X", class(b))
  mori::share(b)
}
# One stream of random numbers per chain: chain i gets the same one however many chains there are
mh_streams <- function(chains, seed = 1) {
  old <- RNGkind("L'Ecuyer-CMRG"); on.exit(RNGkind(old[1]))
  set.seed(seed)
  s <- list(.Random.seed)
  for (i in seq_len(chains - 1)) s[[i + 1]] <- parallel::nextRNGStream(s[[i]])
  s
}
# Runs in a worker. model.matrix() of an object with this class returns the matrix that the object carries.
gam_mh_chain <- function(stream, b, ns, burn) {
  registerS3method("model.matrix", "gam_shared_X", function(object, ...) object$X_shared, envir = asNamespace("stats"))
  assign(".Random.seed", stream, envir = globalenv())
  mgcv::gam.mh(b, ns = ns, burn = burn)
}
gam_mh_chains <- function(b, chains = 4, ns = 10000, burn = 1000, seed = 1, workers = chains) {
  b <- gam_shared(b)
  mirai::daemons(workers, .compute = "gam_mh")
  on.exit(mirai::daemons(0, .compute = "gam_mh"))
  # mirai() with named objects, not mirai_map(.args = ): see the traps
  jobs <- lapply(mh_streams(chains, seed), function(s) mirai::mirai(gam_mh_chain(stream, b, ns, burn),
    gam_mh_chain = gam_mh_chain, stream = s, b = b, ns = ns, burn = burn, .compute = "gam_mh"))
  out <- lapply(jobs, function(j) { x <- j[]; if (mirai::is_error_value(x)) stop("a chain failed: ", x); x })
  draws <- posterior::as_draws_array(lapply(out, `[[`, "bs"))
  list(draws = draws, rw_accept = vapply(out, `[[`, 0, "rw.accept"),
    diagnostics = posterior::summarise_draws(draws, "mean", "sd", "rhat", "ess_bulk"))
}
```

In a pipeline the chains run in processes of their own inside one target. Run it in the main process, so that crew workers do not each start four more:

``` r
list(tar_target(fit, mgcv::gam(y ~ s(x0) + s(x1), family = poisson, data = d)),
  tar_target(mh, gam_mh_chains(fit), deployment = "main"))
```

| way | time, 10,000 rows | sent to a worker | added per worker | all processes |
|:---|:---|:---|:---|:---|
| gam.mh(), one chain after the other | 8.4 s | \- | \- | 828 MB |
| 4 mirai workers, model sent | 3.3 s | 30 MB | 623 MB | 3.1 GB |
| 4 mirai workers, model shared | 3.1 s | under 0.1 MB | 534 MB | 3.0 GB |
| 4 mirai workers, model and model matrix shared | 3.3 s | under 0.1 MB | 127 MB | 1.5 GB |
| 4 mirai workers, shared, model cut down to what gam.mh() reads | 3.1 s | under 0.1 MB | 130 MB | 1.5 GB |
| parallel::mclapply(), 4 forked processes | 2.8 s | \- | 683 MB | 3.0 GB |
| parallel::mclapply(), model matrix built before the fork | 2.6 s | \- | 578 MB | 3.0 GB |

Source: benchmark results `mcmc/chains.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms); `mcmc/chains_linux.csv` (Linux aarch64, 4 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). Memory: 300,000 rows (model 30 MB, matrix 103 MB), 100 iterations, Linux in a container, private memory per worker and proportional set size of all processes at their peaks. All ways gave identical draws.

- Sharing model and matrix: 2.0x less memory in all than sending the model; the time did not change. Forked processes (not on Windows) needed as much as workers with a copy each. The vectors that each step of a chain makes stay private.
- Cutting the model down to what `gam.mh()` reads gave no clear further gain. Not tested: families with several linear predictors (`gaulss()`), Windows.

## Branches or one target

4 chains, 300,000 rows, crew or mirai with 4 processes, Linux:

| layout | time | memory | chains computed again after one failed | chains computed when 8 are asked for instead of 4 |
|:---|:---|:---|---:|---:|
| one target, chains one after the other | 25 s | 1.0 GB | 4 | 8 |
| one target, 4 processes inside, shared memory | 11 s | 2.4 GB | 4 | 8 |
| one branch per chain, model an ordinary target | 15 s | 3.4 GB | 1 | 4 |
| one branch per chain, model and matrix in a shared-memory target | 15 s | 2.8 GB | 1 | 4 |

Source: benchmark results `mcmc/pipeline.csv` (Linux aarch64, 4 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). **Rule.** Chains that together take a few minutes: one target (`gam_mh_chains()`), which is the shortest code and needed the least memory of the parallel layouts. Chains that take so long that losing the finished ones hurts, or of which you may want more later: one branch per chain, with `error = "continue"`, and if memory is tight the model as a shared-memory target (`shared-inputs.md`):

``` r
list(
  tar_target(fit, mgcv::gam(y ~ s(x0) + s(x1), family = poisson, data = d)),
  tar_target(fit_shared, gam_shared(fit), format = format_qs_shared,
    memory = "persistent", deployment = "main", storage = "main", retrieval = "main"),
  tar_target(chain, 1:4),
  tar_target(chain_draws, gam_mh_chain(mh_streams(chain)[[chain]], fit_shared, ns = 10000, burn = 1000)$bs,
    pattern = map(chain), iteration = "list", retrieval = "main"),
  tar_target(draws, posterior::as_draws_array(chain_draws))
)
```

## Cores

- Processes that run at once: crew workers x chains at once x threads per chain, at most `parallelly::availableCores()`. Set BLAS threads to 1 for workers (`parallelism.md`).
- cmdstanr runs one chain at a time unless `parallel_chains` is set, and then uses chains x threads cores[^16]. stantargets puts all chains of a model in one target[^17]. When many fits already run at once, brms advises against any chain parallelism[^18].

## Traps

- `gam.mh()` starts every chain at the fitted coefficients and takes no start values[^19], so R-hat says less than with spread starts. Smoothing parameters are held fixed[^20]. `bam()` fits are not supported[^21].
- mori shares vectors and lists; functions, formulas and environments are copied to each process[^22]. The process that shared an object must keep it until all workers have it[^23]. A container has 64 MB of `/dev/shm` unless you raise it (`--shm-size`, `shared-inputs.md`).
- An error in a `mirai_map()` worker that was given a large object in `.args` takes very long to arrive: 1.6 s for 200,000 numbers, against 4 ms with `mirai()`. With a large model matrix it looks like a hang.
- `turboglmm` (fast mixed models, not on CRAN yet[^24]) was not tested. For mixed models see `models.md`.

[^1]: Source: <https://github.com/cran/mgcv/blob/master/man/gam.mh.Rd> (retrieved 2027-01-01; This approach is computationally very efficient.).

[^2]: Source: <https://github.com/cran/mgcv/blob/master/man/vcov.gam.Rd> (retrieved 2027-01-01; smoothing parameter uncertainty corrected covariance matrix is returned, if available.).

[^3]: Source: <https://github.com/kaskr/RTMB> (retrieved 2027-01-01; because no compilation is needed.).

[^4]: Source: <https://mc-stan.org/cmdstanr/reference/model-method-laplace.html> (retrieved 2027-01-01; sample from a normal approximation centered at the mode of a distribution).

[^5]: Source: <https://mc-stan.org/cmdstanr/reference/model-method-pathfinder.html> (retrieved 2027-01-01; Pathfinder is a variational method for).

[^6]: Source: <https://github.com/seantalts/stanli/blob/main/r/README.md> (retrieved 2027-01-01; Compile and sample Stan models in R with no C++ toolchain.).

[^7]: Source: <https://github.com/seantalts/stanli/blob/main/r/README.md> (retrieved 2027-01-01; \# Prebuilt binaries from R-universe (recommended)).

[^8]: Source: <https://github.com/paul-buerkner/brms/blob/master/NEWS.md> (retrieved 2027-01-01; Fit models with the new `stanli` backend (`backend = "stanli"`), which).

[^9]: Source: <https://github.com/paul-buerkner/brms/blob/master/R/backends.R> (retrieved 2027-01-01; Argument 'future' is not supported by backend 'stanli'.).

[^10]: Source: <https://github.com/seantalts/stanli/blob/main/r/README.md> (retrieved 2027-01-01; Standalone GQ over an earlier fit is not yet available, and draws are kept in memory rather than written to per-chain CSV files.).

[^11]: Source: <https://github.com/seantalts/stanli/blob/main/r/README.md> (retrieved 2027-01-01; hold within one installation (the same stanli version, runtime build and machine), not across upgrades.).

[^12]: Source: <https://mc-stan.org/learn-stan/diagnostics-warnings.html> (retrieved 2027-01-01; We recommend running at least four chains by default and in general only fully trust the sample if R-hat is less than 1.01.).

[^13]: Source: <https://mc-stan.org/learn-stan/diagnostics-warnings.html> (retrieved 2027-01-01; we recommend requiring that the bulk-ESS is greater than 100 times the number of chains).

[^14]: Source: <https://github.com/paul-buerkner/brms/blob/master/R/brm.R> (retrieved 2027-01-01; For \code{"never"} (default) the fit is always loaded if it).

[^15]: Source: <https://github.com/cran/mgcv/blob/master/R/mcmc.r> (retrieved 2027-01-01; alternating fixed proposal and random walk proposal, both based on Gaussian).

[^16]: Source: <https://mc-stan.org/cmdstanr/reference/model-method-sample.html> (retrieved 2027-01-01; The actual number of CPU cores used is parallel_chains\*threads_per_chain.).

[^17]: Source: <https://github.com/ropensci/stantargets/blob/main/R/tar_stan_mcmc.R> (retrieved 2027-01-01; `tar_stan_mcmc()` creates targets to run one MCMC).

[^18]: Source: <https://github.com/paul-buerkner/brms/blob/master/man-roxygen/parallelization.R> (retrieved 2027-01-01; neither chain nor within-chain).

[^19]: Source: <https://github.com/cran/mgcv/blob/master/R/mcmc.r> (retrieved 2027-01-01; bp\[1,\] \<- beta \## Don't change this after density step!!).

[^20]: Source: <https://github.com/cran/mgcv/blob/master/R/mcmc.r> (retrieved 2027-01-01; sp \<- if (is.null(b\$full.sp)) b\$sp else b\$full.sp).

[^21]: Source: <https://github.com/cran/mgcv/blob/master/man/gam.mh.Rd> (retrieved 2027-01-01; {\code{\link{bam}}} fits are not supported.).

[^22]: Source: <https://github.com/shikokuchuo/mori> (retrieved 2027-01-01; `share()` returns all other R objects (environments, closures, language objects) unchanged.).

[^23]: Source: <https://github.com/shikokuchuo/mori> (retrieved 2027-01-01; Keep the object returned by `share()` in the creating).

[^24]: Source: <https://github.com/jaredhuling/turboglmm> (retrieved 2027-01-01; Once the first release is available on CRAN).
