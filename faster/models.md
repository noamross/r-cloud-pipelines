# Fitting models faster

Try these in order: fit fewer rows, reuse the work that several fits share, then choose a faster function. Each step below was timed on one thread unless a table says otherwise, and the results were compared with those of the usual function.

**Missing values.** `lm()` and `glm()` leave out rows with missing values. Most of the faster functions and the code on this page do not, so drop those rows first:

```{.r .code-overflow-wrap}
d <- d[complete.cases(d), ]  # d holds only the columns that the model uses
```

## Fit fewer rows: collapse identical rows and use weights

When many rows have the same values, many models need each distinct row only once, with a weight that says how often it occurs. That is common with categories, counts, ages, years and rounded measurements.

For a yes/no outcome, count the distinct rows, with the outcome as one of the columns:

```{.r .code-overflow-wrap}
u <- collapse::fcount(d, f1, f2, f3, y, name = "n")
fit <- glm(y ~ f1 + f2 + f3, family = binomial, data = u, weights = n)
```

Without the collapse package, `aggregate(n ~ f1 + f2 + f3 + y, data = transform(d, n = 1), FUN = sum)` makes the same table, more slowly. With 500,000 rows and 400 distinct ones the model was 209x faster, counting with `fcount()` included:

::: {}

::: {.cell-output-display}

| Function                                                           | Time   | Compared with glm() on all rows | Range over platforms (times faster) | Same result |
| :----------------------------------------------------------------- | :----- | :------------------------------ | :---------------------------------- | :---------- |
| glm() on all rows                                                  | 1.5 s  |                                 |                                     | yes         |
| fastglm::fastglm() on all rows                                     | 457 ms | 3.4x faster                     | 2.3x to 4.4x                        | yes         |
| glm(cbind(yes, no)) on counts, counted with aggregate()            | 289 ms | 4.9x faster                     | 3.4x to 6.5x                        | yes         |
| glm(weights = n) on distinct rows, counted with aggregate()        | 288 ms | 5.0x faster                     | 3.4x to 6.6x                        | yes         |
| glm(weights = n) on distinct rows, counted with collapse::fcount() | 7 ms   | 209x faster                     | 146x to 261x                        | yes         |

:::

:::

Source: [`models/results/weights.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/weights.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

A path of 50 lasso fits with `glmnet::glmnet(weights = u$n)` on the same data was 705x faster.

For a numeric outcome the rows differ in the outcome, so keep the mean of the outcome for each combination of predictors, and the number of rows behind it:

```{.r .code-overflow-wrap}
g <- collapse::GRP(d, c("f1", "f2", "x"))
u <- data.frame(g$groups, n = g$group.sizes, y = collapse::fmean(d$y, g, use.g.names = FALSE))
fit <- lm(y ~ f1 + f2 + x, data = u, weights = n)
```

This was 53x faster for 1,000,000 rows with 1,000 combinations of predictors. With base R's `aggregate()` in place of collapse it was 1.9x faster.

What stays the same and what does not:

::: {}

::: {.cell-output-display}

| Model    | Fit                                            | Rows fitted | Largest change in a coefficient | Standard errors, collapsed / full | Difference in AIC |
| :------- | :--------------------------------------------- | :---------- | :------------------------------ | :-------------------------------- | :---------------- |
| logistic | glm(weights = n) on distinct rows              | 400         | 3e-12                           | 1.0000                            | 0                 |
| logistic | glm(cbind(yes, no)) on counts                  | 200         | 8e-13                           | 1.0000                            | -580,578          |
| linear   | lm(weights = n) on group means, as printed     | 1,000       | 3e-13                           | 0.9962                            | -2,840,066        |
| linear   | the same, with the residual variance corrected | 1,000       | 3e-13                           | 1.0000                            | -2,840,066        |

:::

:::

Source: [`models/results/weights_check.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/weights_check.csv): 9 platforms, run 2026-12-23.

* Coefficients agree to rounding error. So do the standard errors of the logistic model.

* `summary()` of the linear model on group means estimates the residual variance from the differences between groups only. With many groups that is close. With few it is not: with 6 groups the standard errors were less than 0.45 or more than 1.53 times the right ones in a tenth of 200 simulated data sets. To get the standard errors of the full fit, add the spread inside the groups back in:

  ```{.r .code-overflow-wrap}
  rss <- sum(u$n * residuals(fit)^2) + sum(d$y^2) - sum(u$n * u$y^2)
  s2 <- rss / (nrow(d) - length(coef(fit)))
  se <- sqrt(diag(summary(fit)$cov.unscaled) * s2)
  ```

* R², residual degrees of freedom and residual plots describe the collapsed rows. AIC and BIC [need care](#aic-and-bic).

* For cross-validation or the bootstrap, split or resample the original rows first and collapse each part afterwards.

### Check that the function reads weights as counts

In some functions a weight of 10 does not mean "ten such rows". The same models on all rows of a small data set, and on its distinct rows with counts as weights:

::: {}

::: {.cell-output-display}

| Function                                      | Coefficients or predictions              | Standard errors              |
| :-------------------------------------------- | :--------------------------------------- | :--------------------------- |
| `glm(family = binomial)`                      | same                                     | same                         |
| `glm(family = poisson)`                       | same                                     | same                         |
| `glm(family = quasipoisson)`                  | same                                     | **up to 6 times too large**  |
| `lm()`                                        | same                                     | **up to 6 times too large**  |
| `nls()`                                       | same                                     | **up to 6 times too large**  |
| `loess()`                                     | same                                     | **up to 12 times too large** |
| `glmnet::glmnet(family = "binomial")`         | same                                     | has none                     |
| `mgcv::gam(family = binomial)`                | nearly the same                          | same                         |
| `mgcv::gam(family = gaussian)`                | **differ**, by up to 5.7 standard errors | **up to 3 times too large**  |
| `mgcv::gam(family = gaussian) on group means` | nearly the same                          | nearly the same              |
| `survival::coxph()`                           | nearly the same                          | same                         |
| `survival::coxph(ties = "breslow")`           | same                                     | same                         |
| `MASS::rlm()`                                 | **differ**, by up to 0.4 standard errors | **up to 7 times too large**  |
| `MASS::rlm(wt.method = "case")`               | nearly the same                          | same                         |
| `rpart::rpart()`                              | **differ**                               | has none                     |
| `rpart::rpart(minsplit = 2, minbucket = 1)`   | same                                     | has none                     |
| `sandwich::vcovHC() of a glm`                 | same                                     | **up to 11 times too large** |

:::

:::

Source: [`models/results/counts.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/counts.csv): 9 platforms, run 2026-12-23.

* `lm()`, `nls()` and every `glm()` family with an estimated dispersion (gaussian, Gamma, quasi) take the number of distinct rows for the number of observations. If the outcome is one of the columns that define a row, only that number is wrong, and `se * sqrt(df.residual(fit) / (sum(u$n) - length(coef(fit))))` puts it right.
* `gam()` with a numeric outcome also uses that number to choose how smooth the curve is, so the curve itself changes. Fit group means, or all rows with `bam(discrete = TRUE)`.
* Of `loess()`, use the curve only.
* `MASS::rlm()` needs `wt.method = "case"`.
* `rpart()` applies `minsplit` and `minbucket` to rows, not weights, so on distinct rows it can stop splitting too early. With both set low, as in the table, the tree was the same. Then check yourself that no end group holds too few of the original rows.
* Robust (sandwich) standard errors need the original rows.

### AIC and BIC

By how much each criterion favours a model with a second predictor over the model without it. The outcome is one of the columns that define a row:

::: {}

::: {.cell-output-display}

| Function                 | AIC, all rows | AIC, distinct rows | BIC, all rows | BIC, distinct rows |
| :----------------------- | :------------ | :----------------- | :------------ | :----------------- |
| `glm(family = binomial)` | 119.9         | 119.9              | 113.4         | 118.2              |
| `glm(family = poisson)`  | 362.4         | 362.4              | 355.9         | 359.5              |
| `lm()`                   | 1,306.2       | 32.5               | 1,299.7       | 29.7               |

:::

:::

Source: [`models/results/criteria.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/criteria.csv): 9 platforms, run 2026-12-23.

* For `glm()` with a yes/no outcome or counts, AIC is right. BIC is not, because its penalty depends on the number of rows. `AIC(fit, k = log(sum(u$n)))` gives the right one.
* For `lm()` on distinct rows neither can be used: they see far too little support for a predictor that matters. Fit group means. AIC and BIC then compare models that are fitted to the same group means, but not with models fitted to all rows.

### Round continuous predictors first

Continuous predictors rarely repeat, but they do after rounding. The fit is then an approximation, and the width of the grid decides how good it is. Judge the change against the standard error, not against zero:

::: {}

::: {.cell-output-display}

| Fit                    | Rows fitted | Time   | Largest shift of a coefficient, in standard errors |
| :--------------------- | :---------- | :----- | :------------------------------------------------- |
| all rows               | 500,000     | 432 ms |                                                    |
| 200 bins per predictor | 43,837      | 84 ms  | 0.05                                               |
| 50 bins per predictor  | 3,662       | 39 ms  | 0.58                                               |
| 10 bins per predictor  | 185         | 33 ms  | 12.41                                              |

:::

:::

Source: [`models/results/weights.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/weights.csv), [`models/results/weights_check.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/weights_check.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

```{.r .code-overflow-wrap}
to_grid <- function(v, bins) {
  r <- range(v); width <- diff(r) / bins
  r[1] + width * (pmin(floor((v - r[1]) / width), bins - 1) + 0.5)  # centre of the bin
}
```

Fit with one grid and again with bins half as wide. If the coefficients move by a small part of a standard error, the first grid was fine enough. More rows need a finer grid: standard errors shrink as rows are added, while the rounding error stays the same.

For models with smooth terms, `mgcv::bam(discrete = TRUE)` does the rounding itself^1^. Only the name of the function and one argument change (here `gam()` used `method = "REML"`, not its default):

::: {}

::: {.cell-output-display}

| Function                                       | Time   | Compared with mgcv::gam() on all rows | Range over platforms (times faster) | Same result |
| :--------------------------------------------- | :----- | :------------------------------------ | :---------------------------------- | :---------- |
| mgcv::gam() on all rows                        | 2.8 s  |                                       |                                     | yes         |
| mgcv::gam(weights = n), 100 bins per predictor | 278 ms | 9.9x faster                           | 8.3x to 12x                         | yes         |
| mgcv::bam(discrete = TRUE)                     | 164 ms | 17x faster                            | 10x to 41x                          | yes         |
| mgcv::gam(weights = n), 30 bins per predictor  | 46 ms  | 64x faster                            | 60x to 115x                         | yes         |

:::

:::

Source: [`models/results/weights.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/weights.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

Same result: fitted probabilities within 0.005 everywhere.

## Reuse the work that several fits share

::: {}

::: {.cell-output-display}

| Job                               | Instead of                     | Use                                                 | Faster |
| :-------------------------------- | :----------------------------- | :-------------------------------------------------- | :----- |
| 200 outcomes, the same predictors | one `lm()` per outcome         | one `.lm.fit()` with a matrix of outcomes           | 7.8x   |
| 200 outcomes, the same predictors | one `lm()` per outcome         | one `lm()` with a matrix of outcomes                | 1.8x   |
| 500 refits on resampled rows      | `lm(y ~ x1 + x2 + x3, d[i, ])` | `model.matrix()` once, then `.lm.fit(X[i, ], y[i])` | 11x    |

:::

:::

Source: [`models/results/repeated.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/repeated.csv): 9 platforms, run 2026-12-23.

```{.r .code-overflow-wrap}
X <- model.matrix(~ x1 + x2 + x3, data = d)

fit <- .lm.fit(X, Y)  # Y is a matrix with one column per outcome
stopifnot(fit$rank == ncol(X))
b <- fit$coefficients  # rows in the order of colnames(X); the same as coef(lm(Y ~ x1 + x2 + x3, data = d))

boot <- replicate(500, {
  i <- sample(nrow(X), replace = TRUE)
  fit <- .lm.fit(X[i, ], d$y[i])
  if (fit$rank < ncol(X)) rep(NA, ncol(X)) else fit$coefficients
})
```

* With a matrix of outcomes, `lm()` leaves out every row in which any of the outcomes is missing, and `.lm.fit()` stops. Fit outcomes with different gaps separately.
* `.lm.fit()` does no checks. When one column is a copy or a sum of others, which happens easily when a resample misses a level of a factor, it returns the coefficients in a different order, without a warning. That is what the test of `rank` is for.

## Linear models: choose by the shape of the data

The fastest function depends on how many rows and columns there are, on whether most cells of the model matrix are zero and, for dense data, on the linear algebra library (BLAS) that your R uses. RcppEigen brings its own fast routines, while `lm()`, collapse and most other packages use the library of R.

**Dense data.** How many times faster than `lm()`:

::: {}

::: {.cell-output-display}

| Data                           | Tested                      | R uses                               | `RcppEigen::fastLmPure(method = 2)` | `collapse::flm(method = "chol")` |
| :----------------------------- | :-------------------------- | :----------------------------------- | :---------------------------------- | :------------------------------- |
| Many rows, few columns         | 1,000,000 rows x 10 columns | reference BLAS (4 platforms)         | 15x                                 | 6.0x                             |
| Many rows, few columns         | 1,000,000 rows x 10 columns | OpenBLAS or Accelerate (5 platforms) | 14x                                 | 16x                              |
| More columns                   | 30,000 rows x 200 columns   | reference BLAS (4 platforms)         | 11x                                 | 1.7x                             |
| More columns                   | 30,000 rows x 200 columns   | OpenBLAS or Accelerate (5 platforms) | 7.8x                                | 16x                              |
| Nearly as many columns as rows | 2,000 rows x 800 columns    | reference BLAS (4 platforms)         | 4.6x                                | 1.0x                             |
| Nearly as many columns as rows | 2,000 rows x 800 columns    | OpenBLAS or Accelerate (5 platforms) | 1.8x                                | 4.3x                             |

:::

:::

Source: [`models/results/linear.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/linear.csv): 9 platforms, run 2026-12-23.

With the reference BLAS, which R for Windows and R for macOS use unless you change it^2^^,^^3^, take RcppEigen. With OpenBLAS or Accelerate take collapse. On Linux and macOS `sessionInfo()` shows the file of the library: `openblas` or `Accelerate` in its path means a fast one, and `libRblas.0.dylib` or `blas/libblas.so.3.12.1` at its end the reference BLAS. With many columns, a fast library speeds up `lm()` too, without a change to your code; see [Linear algebra](../benchmarks/blas.md).

All functions were given a finished model matrix. If you start from a data frame, `model.matrix()` takes time as well, so the gain is smaller.

```{.r .code-overflow-wrap}
X <- model.matrix(~ x1 + x2 + x3, data = d)
stopifnot(rcond(crossprod(X)) > 1e-10)                       # if this stops, use lm()
b <- RcppEigen::fastLmPure(X, d$y, method = 2)$coefficients  # reference BLAS
b <- collapse::flm(d$y, X, method = "chol")                  # OpenBLAS or Accelerate
```

**Other shapes.**

::: {}

::: {.cell-output-display}

| Data                              | Tested                                                | Usual function                                      | Fastest                                    | Faster |
| :-------------------------------- | :---------------------------------------------------- | :-------------------------------------------------- | :----------------------------------------- | :----- |
| Many small fits                   | 2,000 separate fits of 100 rows x 5 columns           | `lm()`, 671 ms                                      | `.lm.fit()`, 14 ms                         | 48x    |
| A factor with many levels         | one factor with 200 levels, 100,000 rows              | `lm()`, 1.4 s                                       | `collapse::fwithin() + flm()`, 4 ms        | 536x   |
| Two factors with very many levels | two factors with 5,000 and 100 levels, 1,000,000 rows | `sparse.model.matrix() + Cholesky (Matrix)`, 819 ms | `fixest::feols(), up to 4 threads`, 126 ms | 6.0x   |
| Mostly zeros                      | 1% of cells filled, 20,000 rows x 400 columns         | `lm.fit() on the dense matrix`, 905 ms              | `Cholesky of crossprod(X) (Matrix)`, 23 ms | 61x    |

:::

:::

Source: [`models/results/linear.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/linear.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

Only functions whose coefficients agreed to within 1e-6 on this data are considered. With factors, only the slopes of the two numeric predictors were compared. `.lm.fit()` needs the check of `rank` shown above.

### Check the columns before using a fast solver

`lm()` and `.lm.fit()` use a QR decomposition. Most of the fast functions solve the normal equations with a Cholesky decomposition, which loses accuracy when columns are nearly copies of each other. The table shows the largest error in any coefficient when the right answer is known:

::: {}

::: {.cell-output-display}

| Function                            | Condition number 2.6 | Condition number 2,000 | Condition number 2,000,000 |
| :---------------------------------- | :------------------- | :--------------------- | :------------------------- |
| `lm.fit()`                          | 4e-16                | 4e-15                  | 2e-12                      |
| `.lm.fit()`                         | 4e-16                | 4e-15                  | 2e-12                      |
| `RcppEigen::fastLmPure(method = 0)` | 2e-15                | 4e-15                  | 3e-12                      |
| `RcppArmadillo::fastLmPure()`       | 2e-16                | 5e-15                  | 1e-11                      |
| `RcppEigen::fastLmPure(method = 2)` | 9e-16                | 3e-10                  | **1e-04**                  |
| `Rfast::lmfit()`                    | 4e-16                | 6e-10                  | **2e-04**                  |
| `chol() of crossprod(X)`            | 4e-16                | 6e-10                  | **3e-04**                  |
| `collapse::flm(method = "chol")`    | 4e-16                | 6e-10                  | **3e-04**                  |
| `fixest::feols.fit()`               | 1e-14                | 4e-09                  | **8e-03**                  |
| `glmnet::glmnet(lambda = 0)`        | 1e-07                | did not converge       | **5e-01**                  |

:::

:::

Source: [`models/results/accuracy.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/accuracy.csv): 9 platforms, run 2026-12-23.

Errors above 1e-6 are bold.

`rcond(crossprod(X))` is a quick check. It was 1e-01, 2e-07, 2e-13 for the three cases above. Below about 1e-10, use `lm()`, `.lm.fit()` or `RcppEigen::fastLmPure(X, y, method = 0)`. Putting columns on a similar scale helps too.

The same check finds a column that is exactly a copy or a sum of others, such as an intercept next to a 0/1 column for every group. `lm()` returns `NA` for such a column. The fast functions either stop or return other coefficients, often without a warning.

`glmnet::glmnet(lambda = 0)` was fast on very sparse data, but it is not made for unpenalized fits: with two similar columns it stops early or returns wrong coefficients. It is left out of the table of fastest functions.

### Factors and sparse data

* When you do not need the coefficients of a factor with many levels, let `fixest::feols(y ~ x1 + x2 | f1 + f2, d)` remove its effect instead of building a column for every level. Fitting 1,000,000 rows with two factors took 263 ms; the dense model matrix that `lm()` would build has 5,101 columns and needs about 41 GB.

* When you do need them, or most cells are zero for another reason, keep the model matrix sparse:

  ```{.r .code-overflow-wrap}
  library(Matrix)
  X <- sparse.model.matrix(~ x1 + x2 + f1, data = d)
  b <- solve(crossprod(X), crossprod(X, d$y))
  ```

## Lasso and other penalized models

All packages fitted the same 100 penalties. Fitted values agreed to within 1% of the standard deviation of the outcome.

::: {}

::: {.cell-output-display}

| Function                            | 100,000 x 200 | 5,000 x 5,000 | 1,000 x 20,000 |
| :---------------------------------- | :------------ | :------------ | :------------- |
| `glmnet::glmnet()`                  | 457 ms        | 2.7 s         | 999 ms         |
| `adelie::grpnet()`                  | 1.8 s         | 3.3 s         | 1.8 s          |
| `biglasso::biglasso()`              | 2.7 s         | 7.9 s         | 2.6 s          |
| `oem::oem()`                        | 347 ms        | not run\*     | not run\*      |
| `picasso::picasso()`                | 596 ms        | 2.9 s         | 1.2 s          |
| `ncvreg::ncvreg(penalty = "lasso")` | 2.7 s         | 5.3 s         | 2.5 s          |

:::

:::

Source: [`models/results/penalized.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/penalized.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

\*`oem` works on `crossprod(X)`, so it suits data with many more rows than columns. It was left out where that is not the case.

On these three shapes `glmnet` took at most 1.5x the time of the fastest package, so it is a good first choice. It also reads sparse matrices directly. With 1% of cells filled, 859 ms was enough for 50,000 rows and 5,000 columns. The other packages are worth a test when they do something that `glmnet` does not, such as group penalties (`adelie`)^4^ or data larger than memory (`biglasso`)^5^.

## Logistic regression

If rows repeat, collapse them first. That saves more than changing the package. Otherwise:

::: {}

::: {.cell-output-display}

| Function                              | Time   | Compared with glm() | Range over platforms (times faster) | Same result |
| :------------------------------------ | :----- | :------------------ | :---------------------------------- | :---------- |
| glm()                                 | 1.1 s  |                     |                                     | yes         |
| fixest::feglm.fit()                   | 1.1 s  | 1.2x faster         | 0.9x to 1.9x                        | yes         |
| glm.fit()                             | 832 ms | 1.2x faster         | 1.1x to 1.4x                        | yes         |
| Rfast::glm\_logistic()                | 736 ms | 1.5x faster         | 1.2x to 1.8x                        | yes         |
| speedglm::speedglm.wfit()             | 408 ms | 2.5x faster         | 1.6x to 3.2x                        | yes         |
| parglm::parglm.fit(), up to 4 threads | 200 ms | 4.9x faster         | 3.3x to 6.6x                        | yes         |
| fastglm::fastglm(method = 2)          | 213 ms | 5.5x faster         | 2.7x to 10x                         | yes         |

:::

:::

Source: [`models/results/glm.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/models/results/glm.csv): 9 platforms, run 2026-12-23; seconds are from linux-x64.

## In a \{targets\} pipeline

* Put many quick fits into one target. Each target costs time of its own; see [Pipeline mechanics](../benchmarks/targets_mech.md).
* Return what later steps use, such as coefficients and predictions. A fitted `lm` or `glm` also carries its data; see [Storage formats](../benchmarks/storage.md).
* Keep each fit on one thread when several workers run at the same time.

## Footnotes

1.  [https://stat.ethz.ch/R-manual/R-devel/library/mgcv/html/bam.html](https://stat.ethz.ch/R-manual/R-devel/library/mgcv/html/bam.html){.uri}, retrieved 2026-12-22: "When discrete=TRUE the covariate data are first discretized."

2.  [https://cran.r-project.org/bin/windows/base/rw-FAQ.html\#Can-I-use-a-fast-BLAS\_003f](https://cran.r-project.org/bin/windows/base/rw-FAQ.html#Can-I-use-a-fast-BLAS_003f){.uri}, retrieved 2026-12-22: "BLAS support is supplied by the single DLL R\_HOME\\bin\\x64\\Rblas.dll, and you can add a fast BLAS just by replacing that."

3.  [https://cran.r-project.org/bin/macosx/RMacOSX-FAQ.html\#Which-BLAS-is-used-and-how-can-it-be-changed\_003f](https://cran.r-project.org/bin/macosx/RMacOSX-FAQ.html#Which-BLAS-is-used-and-how-can-it-be-changed_003f){.uri}, retrieved 2026-12-22: "Currently the default is to use the R BLAS: this is recommended for precision."

4.  [https://arxiv.org/abs/2405.08631](https://arxiv.org/abs/2405.08631){.uri}, retrieved 2026-12-22: "solve the group lasso and the group elastic net for generalized linear models along a regularization path"

5.  [https://journal.r-project.org/articles/RJ-2021-001/index.html](https://journal.r-project.org/articles/RJ-2021-001/index.html){.uri}, retrieved 2026-12-22: "It utilizes memory-mapped files to store the massive data on the disk, only reading data into memory when necessary during model fitting."
