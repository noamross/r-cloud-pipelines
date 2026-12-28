# Model fitting

Linear, logistic and penalized (lasso) models by the size and shape of the data, fitting on collapsed rows with weights, and many fits that share work.

**How to read the charts.** Each panel is one task, at the largest size each platform ran. Each row is one method, with the fastest at the top. Each dot is one platform, placed at that method's time divided by the fastest method's time on the same platform, so 1x is the fastest and 10x took ten times as long. The black bar and the number beside the method name give the median across platforms. Dots close together mean the ranking holds everywhere; dots spread apart mean it depends on the platform. The scale is logarithmic. Absolute times are not shown because the runners are shared virtual machines of different speeds.

† This method's output was not identical to the reference method's on at least one platform (for example different attributes, ordering, type or rounding), so check what differs before you use it as a replacement. Model fits count as identical when they agree within the tolerance given with each benchmark.

Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).

## Logistic regression packages

Times logistic regression on 300,000 rows and 20 columns with glm() and packages that replace it.

Same result means coefficients within 1e-6 of glm(). When rows repeat, fitting on collapsed rows (see the next benchmarks) saves more than any package here.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/models/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/models). Results file [`models/results/glm.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/models/results/glm.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [Fitting models faster](../faster/models.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                | n       | Fastest                                                   | Next                               | Slowest     |
| :---------------------------------- | :------ | :-------------------------------------------------------- | :--------------------------------- | :---------- |
| logistic, 300,000 rows x 20 columns | 300,000 | parglm::parglm.fit(), up to 4 threads (fastest on 5 of 9) | fastglm::fastglm(method = 2), 1.0x | glm(), 6.3x |

![Logistic regression packages. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/models-results-glm-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 1 tasks from models/results/glm.csv"}

## Linear regression by the shape of the data

Times functions that fit the same linear model: dense data with many rows, with more columns and nearly square; 2,000 small fits in a loop; factors with many levels (only the slopes of the two numeric predictors are compared); and model matrices in which 1% or 0.2% of the cells are filled. One thread unless the name says otherwise.

A method counts as giving the same result when every coefficient is within 1e-6 of the first method's. lm() also builds its model frame; the other dense methods start from a finished model matrix. The ranking depends on the BLAS library. glmnet(lambda = 0) is right on this data but wrong when two columns are similar; the guide shows how much accuracy each function loses then.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/models/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/models). Results file [`models/results/linear.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/models/results/linear.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [Fitting models faster](../faster/models.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                                  | n         | Fastest                                               | Next                                         | Slowest                                         |
| :---------------------------------------------------- | :-------- | :---------------------------------------------------- | :------------------------------------------- | :---------------------------------------------- |
| dense, 1,000,000 rows x 10 columns                    | 1,000,000 | RcppEigen::fastLmPure(method = 2) (fastest on 6 of 9) | collapse::flm(method = \"chol\"), 1.3x       | lm(), 15x                                       |
| dense, 30,000 rows x 200 columns                      | 30,000    | collapse::flm(method = \"chol\") (fastest on 2 of 9)  | RcppEigen::fastLmPure(method = 2), 1.0x      | fixest::feols.fit(), 21x                        |
| dense, 2,000 rows x 800 columns                       | 2,000     | Rfast::lmfit() (fastest on 5 of 9)                    | RcppEigen::fastLmPure(method = 2), 1.1x      | fixest::feols.fit(), 23x                        |
| 2,000 separate fits of 100 rows x 5 columns           | 100       | .lm.fit() (fastest on 8 of 9)                         | chol() of crossprod(X), 1.7x                 | fixest::feols.fit(), 374x                       |
| one factor with 200 levels, 100,000 rows              | 100,000   | collapse::fwithin() + flm() (fastest on 9 of 9)       | fixest::feols(y \~ x1 + x2 \| f), 3.1x       | lm(), 488x                                      |
| two factors with 5,000 and 100 levels, 1,000,000 rows | 1,000,000 | fixest::feols(), up to 4 threads (fastest on 8 of 9)  | fixest::feols(y \~ x1 + x2 \| f1 + f2), 1.3x | sparse.model.matrix() + Cholesky (Matrix), 5.8x |
| 1% of cells filled, 20,000 rows x 400 columns         | 20,000    | Cholesky of crossprod(X) (Matrix) (fastest on 9 of 9) | glmnet::glmnet(lambda = 0), 6.9x             | qr() of the sparse matrix (Matrix), 133x        |
| 0.2% of cells filled, 300,000 rows x 2,000 columns    | 300,000   | glmnet::glmnet(lambda = 0) (fastest on 9 of 9)        | Cholesky of crossprod(X) (Matrix), 28x       |                                                 |

![Linear regression by the shape of the data. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/models-results-linear-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 8 tasks from models/results/linear.csv"}

## Lasso paths by the shape of the data

Times a lasso fit at 100 penalties, the same ones for every package, on data with many rows, a square shape, many columns, and a sparse matrix.

Same result means fitted values within 1% of the standard deviation of the outcome at three penalties. oem appears only where rows far outnumber columns, which is what it is made for.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/models/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/models). Results file [`models/results/penalized.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/models/results/penalized.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [Fitting models faster](../faster/models.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                                        | n       | Fastest                                                   | Next                                       | Slowest                              |
| :---------------------------------------------------------- | :------ | :-------------------------------------------------------- | :----------------------------------------- | :----------------------------------- |
| lasso path, dense, 100,000 rows x 200 columns               | 100,000 | oem::oem() (fastest on 9 of 9)                            | glmnet::glmnet(), 1.4x                     | biglasso::biglasso(), 7.8x           |
| lasso path, dense, 5,000 rows x 5,000 columns               | 5,000   | glmnet::glmnet() (fastest on 6 of 9)                      | picasso::picasso(), 1.0x                   | biglasso::biglasso(), 3.1x           |
| lasso path, dense, 1,000 rows x 20,000 columns              | 1,000   | glmnet::glmnet() (fastest on 9 of 9)                      | picasso::picasso(), 1.2x                   | biglasso::biglasso(), 2.7x           |
| lasso path, 1% of cells filled, 50,000 rows x 5,000 columns | 50,000  | glmnet::glmnet() on the sparse matrix (fastest on 9 of 9) | adelie::grpnet() on the sparse matrix, 13x | oem::oem() on the sparse matrix, 36x |

![Lasso paths by the shape of the data. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/models-results-penalized-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 4 tasks from models/results/penalized.csv"}

## Many fits that share work

Times 200 linear models with the same predictors and different outcomes, and 500 refits on resampled rows, one at a time or sharing the common part.

Same result means coefficients within 1e-6.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/models/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/models). Results file [`models/results/repeated.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/models/results/repeated.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [Fitting models faster](../faster/models.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                       | n      | Fastest                                                     | Next                                                      | Slowest                       |
| :----------------------------------------- | :----- | :---------------------------------------------------------- | :-------------------------------------------------------- | :---------------------------- |
| 200 outcomes, same predictors, 20,000 rows | 20,000 | one .lm.fit() with a matrix of outcomes (fastest on 9 of 9) | one lm() with a matrix of outcomes, 4.8x                  | one lm() per outcome, 7.7x    |
| 500 refits on resampled rows, 2,000 rows   | 2,000  | row weights and crossprod(X, w \* X) (fastest on 9 of 9)    | model.matrix() once, then .lm.fit(X\[i, \], y\[i\]), 1.6x | lm(formula, data\[i, \]), 17x |

![Many fits that share work. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/models-results-repeated-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 2 tasks from models/results/repeated.csv"}

## Fitting on collapsed rows with weights

Times models on all rows against the same models on distinct rows with a weight for each (logistic, lasso and linear), on predictors rounded to a grid, and smooth terms with mgcv. The time to collapse the rows is included.

Same result means coefficients within 1e-6 where the collapse is exact, within 0.01 for predictors on a grid, and fitted probabilities within 0.005 for smooth terms.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/models/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/models). Results file [`models/results/weights.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/models/results/weights.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [Fitting models faster](../faster/models.md).

Fastest method per task, with the median time of the next fastest and the slowest relative to it:

| Task                                                                       | n         | Fastest                                                           | Next                                                | Slowest                      |
| :------------------------------------------------------------------------- | :-------- | :---------------------------------------------------------------- | :-------------------------------------------------- | :--------------------------- |
| logistic, 500,000 rows of which 400 are distinct                           | 500,000   | glm(weights = n) on distinct rows (fastest on 9 of 9)             | glm(weights = n) on distinct rows, aggregate(), 45x | glm() on all rows, 200x      |
| lasso logistic path, same data                                             | 500,000   | glmnet::glmnet(weights = n) on distinct rows (fastest on 9 of 9)  | glmnet::glmnet() on all rows, 693x                  |                              |
| linear, 1,000,000 rows, 1,000 distinct predictor rows                      | 1,000,000 | lm(weights = n) on group means (fastest on 9 of 9)                | lm(weights = n) on group means, aggregate(), 30x    | lm() on all rows, 54x        |
| logistic, 2 continuous predictors, 500,000 rows                            | 500,000   | 10 bins per predictor, glm(weights = n) † (fastest on 5 of 9)     | 50 bins per predictor, glm(weights = n), 1.2x       | glm() on all rows, 15x       |
| logistic with 2 smooth terms, 100,000 rows (compares fitted probabilities) | 100,000   | mgcv::gam(weights = n), 30 bins per predictor (fastest on 9 of 9) | mgcv::bam(discrete = TRUE), 3.7x                    | mgcv::gam() on all rows, 65x |

![Fitting on collapsed rows with weights. Source: bench-results branch, latest/ (runs 2026-12-28, 2026-12-23; commits 147ffb8, 65db389).](figures/models-results-weights-1.png){fig-alt="Dot plots of method time relative to the fastest method, by platform, for 5 tasks from models/results/weights.csv"}
