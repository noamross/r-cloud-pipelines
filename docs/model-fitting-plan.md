# Plan: a skill for fitting models, and additive models in different engines

In work on branch `topic-model-fitting`, started on 2027-01-01. When it is done, what stays true moves to `architecture.md` and the pages, and this file goes.

## What the maintainer asked for (2027-01-01)

1. Explore the options for complex GAMs with different distribution families: smooth terms set up by mgcv and fitted by brms, by brms with stanli, by TMB and its relatives, by Stan's variational inference and other approximate engines. Compare them with `gam()`, `bam()` and `gam.mh()`, and compare the quality of the fits.
2. Model fitting can be a skill of its own.
3. Memory use matters as much as time, for larger data and many random effects.
4. The demanding case: a spline by MRF interaction, for time series across many locations.

## What is there

- `bench/gams/_gams.R`: simulated data with a known truth for eight families (yes/no, negative binomial, Tweedie, beta, ordered, Student t, Gaussian with a smooth sd, Poisson with a hurdle) and two structures (`main`: 4 smooths and a random intercept; `curves`: one curve per group). The interface of an engine is described at its top: `prepare()`, `fit()`, `read()`. `score()` compares with the truth (error and coverage of the linear predictors, lost log density on new data), `against()` with a reference posterior.
- `bench/gams/engines_mgcv.R`: `gam()` with REML, with `efs` and with `unconditional = TRUE`, and `bam(discrete = TRUE)`. All tried.
- `bench/gams/engines_stan.R`: brms with stanli and with CmdStan: NUTS, Pathfinder, Laplace, mean-field and full-rank ADVI. Tried with stanli only, NUTS and ADVI only on the negative binomial.
- `bench/gams/engines_tmb.R`: `glmmTMB` on seven families, tried. `turboglmm`, `sdmTMB`, `RTMB`, `SparseNUTS` and `tmbstan` are missing. It has no ordered family yet; `glmmTMB` 1.1.15 has one.
- `bench/gams/try.R <pattern> [families] [structure] [rows]`: tries engines while you write them.
- `data/sources/facts_gams.csv`: 271 facts about the engines, with sources. The reports behind them, with calls that nobody has run yet, are in the private folder `notes/gam-research/` of the main checkout (`stan.md`, `other.md`).

First numbers, one Mac, one data set, only for orientation (negative binomial, 2,000 rows, 4 smooths, 20 groups; script and log in `notes/gam-research/`). Gap: mean difference of the linear predictor from the NUTS chains of CmdStan, in posterior standard deviations.

| Engine | Time | Gap | sd / sd of NUTS |
|---|---|---|---|
| `gam(method = "REML")` | 1.7 s | 0.09 | 0.95 |
| brms, NUTS, stanli, 4 chains | 25 s | 0.02 | 1.00 |
| brms, NUTS, CmdStan, 4 chains | 31 s to compile, 124 s | 0 | 1 |
| brms, Pathfinder, stanli (1 path) / CmdStan (4 paths, resampled) | 1.6 s / 11 s | 0.42 / 0.82 | 1.16 / 0.18 |
| brms, Laplace, stanli / CmdStan | 1.0 s / 2.0 s | 1.0 / 1.0 | 8.3 / 8.3 |
| brms, mean-field ADVI, stanli / CmdStan | 1.1 s / 1.6 s | 2.2 / 0.9 | 2.3 / 1.2 |
| brms, full-rank ADVI, stanli / CmdStan | 1.1 s / 2.3 s | 2.0 / 12.8 | 1.9 / 19 |

One data set for each family, 2,000 rows, times taken while other programs ran:

- Pathfinder with stanli: the error against the truth was 1.1 to 1.6 times that of `gam()` for five families. For the two families with a second smooth predictor it was wrong: 95% intervals covered the truth at 52% and 23% of the points.
- Laplace at the joint mode (brms with stanli): intervals 9 to 23 times as wide as those of `gam()`, and a stop for the hurdle model (the Hessian was not positive definite).
- `glmmTMB(REML = TRUE)`: the error of `gam()`, 4 to 7 s to fit and 5 to 13 s to predict 1,000 rows with standard errors.

`bam(discrete = TRUE)` needed 0.1 to 0.6 s where `gam()` needed 1.2 to 2.5 s, with the same error against the truth, for six families. It does not take the two families with a second smooth predictor.

## Next steps

0. **Pull request 41** (`topic-turboglmm`, draft): a clean review is done and its findings are repaired. Mark it ready when its checks pass. Run 53205451779 of `benchmarks.yml` tried `m8_mixed.R` and `m9_mixed_data.R` on all platforms, with the version of `m9` before the repair: look at it with `try-run.sh 53205451779`.
1. **Engines.** One file each, so that agents can write them at the same time:
   - `engines_stan.R`: try CmdStan and the other families. Report Pareto k where it exists.
   - `engines_tmb.R`: add `turboglmm` (`s`, `t2`, `by`, `fs`, `re`; no `te`), `sdmTMB` (`spatial = "off"`, no `bs = "re"`), a general function for `RTMB` with smooths from `mgcv::smoothCon()` and `smooth2random()`, and NUTS on it with `SparseNUTS` and `tmbstan`.
   - `engines_other.R`: `gam.mh()`, the compiled loop of `gratia` (`mh_backend = "gratia"`, takes `bam()` fits too), `ginla()`, `gamlss2` (r-universe only), `bamlss`, `rstanarm::stan_gamm4()`, `mvgam` (has Tweedie), INLA (own repository; smooths have to be passed by hand).
2. **Benchmarks.**
   - `g1`: every engine on every family, one data set: time, quality, distance from NUTS. On all platforms of CI.
   - `g2`: the same data sets simulated 10 to 20 times: error, coverage and log density with their spread. No times, so it can use all cores.
   - `g3`: growth with rows (2,000 to 1,000,000) and with groups (20 to 20,000): **time and peak memory**, each fit in a process of its own, on Linux in a container with `VmHWM`. `gam()` keeps a dense model matrix; `bam(discrete = TRUE)`, `turboglmm` and TMB do not.
   - `g4`: **space by time.** Counts for 50, 200 and 800 locations at 100 to 500 times. In mgcv `te(time, place, bs = c("cr", "mrf"), xt = list(time = NULL, place = list(nb = nb)))`, with full and with reduced rank of the MRF, also as `ti()` parts, `bam(discrete = TRUE)` with 1 and 4 threads. Against it: `RTMB` with a sparse precision (`dgmrf`, `dseparable`: random walk or spline in time by ICAR in space), INLA (`besag` with a `group` model), brms with `t2()` (the only tensor it takes), `turboglmm` with `cov_inverse` for the precision of the places, and a low-rank Gaussian process. Measure peak memory, time, error against the truth, coverage.
3. **Pages.** `references/gams.qmd` and `site/faster/gams.qmd`: choose by family, size and need (estimates, intervals, draws, priors); a table of time, memory and quality; what the approximations get wrong; code to change from mgcv to each engine; the space by time case. Memory belongs into the tables of `models.qmd` too.
4. **Skill.** `skills/r-model-fitting/`: owns `models`, `gams`, `mcmc`, `optimizers`; `targets-performance` names it in its table of symptoms. Also to change: `.agents/shared/context/writing-skills.md` (borders), `README.md`, `AGENTS.md` ("seven skills"), `site/index.qmd`, `.claude-plugin/` (texts and version), `evals/prompts.csv`, `bench/tests/test_r-model-fitting.R`. Perhaps one script: compare two fits on new data, as `score()` and `against()` do.
5. **MCMC page.** Compare `gratia::post_draws(method = "mh", mh_backend = "gratia", chains = 4, n_cores = 4)` with our chains of `gam.mh()` that share the model through {mori}: time and memory. If it is better, the recipe changes.

## For the session that continues

- Worktree `.worktrees/model-fitting`, branch `topic-model-fitting`, on top of `topic-turboglmm` (pull request 41). The next version is 0.9.11.
- The private folder `notes/handoff-2027-01-01/` of the main checkout has the helper scripts of the last session (checks, push, lock for timings, texts of pull requests and issues, task texts for agents) and the list of R packages in the library that made the measurements. The scripts name a temporary folder that may be gone: change the path first. Rebuild the library with `bench/install_extra.R` and the list.
- Scripts that measure time run alone on the computer. Agents write engines in files of their own and do not measure.
