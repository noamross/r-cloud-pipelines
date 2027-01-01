# Every row of the benchmark results: search, do not read

This file is hundreds of kilobytes long. Search it for a task, a method or a file (`grep -n "matrix_rowSums" benchmarks-full.md`), then read a few lines around the hit; `grep -n "^## "` lists the files. The column names stand in the first row of each table. Times are in seconds, from the machine named above the table; `benchmarks.md` describes the machines and says how far results carry over to others.

## blas/blas_diffs.csv

Source: benchmark results `blas/blas_diffs.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; not run on the CI platforms).

| task             | method     | ref_method       | max_rel_diff | identical |
|:-----------------|:-----------|:-----------------|:-------------|:----------|
| crossprod        | accelerate | libRblas.0.dylib | 3.802e-15    | FALSE     |
| matmul           | accelerate | libRblas.0.dylib | 3.631e-15    | FALSE     |
| solve            | accelerate | libRblas.0.dylib | 2.681e-13    | FALSE     |
| chol             | accelerate | libRblas.0.dylib | 1.892e-14    | FALSE     |
| svd_1000         | accelerate | libRblas.0.dylib | 1.035e-14    | FALSE     |
| qr               | accelerate | libRblas.0.dylib | 2.716e-16    | FALSE     |
| lm_fit_2e5x51    | accelerate | libRblas.0.dylib | 2.064e-14    | FALSE     |
| glm_logit_2e5x51 | accelerate | libRblas.0.dylib | 1.963e-14    | FALSE     |

## blas/blas_dt_linux.csv

Source: benchmark results `blas/blas_dt_linux.csv` (Linux aarch64, 12 cores, R 4.6.2; run 2026-11-03; not run on the CI platforms).

| task                    |    n | method            | median_s |
|:------------------------|-----:|:------------------|---------:|
| dt_alone                | 1500 | pthread\|OB=6,OMP=6 |    0.073 |
| blas_alone              | 1500 | pthread\|OB=6,OMP=6 |    0.021 |
| dt_plus_blas_sequential | 1500 | pthread\|OB=6,OMP=6 |    0.119 |
| fork_children_blas_s    | 1500 | pthread\|OB=6,OMP=6 |    0.030 |
| dt_alone                | 1500 | pthread\|OB=1,OMP=6 |    0.058 |
| blas_alone              | 1500 | pthread\|OB=1,OMP=6 |    0.061 |
| dt_plus_blas_sequential | 1500 | pthread\|OB=1,OMP=6 |    0.119 |
| fork_children_blas_s    | 1500 | pthread\|OB=1,OMP=6 |    0.065 |
| dt_alone                | 1500 | pthread\|OB=-,OMP=6 |    0.058 |
| blas_alone              | 1500 | pthread\|OB=-,OMP=6 |    0.015 |
| dt_plus_blas_sequential | 1500 | pthread\|OB=-,OMP=6 |    0.121 |
| fork_children_blas_s    | 1500 | pthread\|OB=-,OMP=6 |    0.030 |
| dt_alone                | 1500 | pthread\|OB=-,OMP=- |    0.058 |
| blas_alone              | 1500 | pthread\|OB=-,OMP=- |    0.021 |
| dt_plus_blas_sequential | 1500 | pthread\|OB=-,OMP=- |    0.163 |
| fork_children_blas_s    | 1500 | pthread\|OB=-,OMP=- |    0.040 |
| dt_alone                | 1500 | openmp\|OB=6,OMP=6  |    0.058 |
| blas_alone              | 1500 | openmp\|OB=6,OMP=6  |    0.014 |
| dt_plus_blas_sequential | 1500 | openmp\|OB=6,OMP=6  |    0.072 |
| fork_children_blas_s    | 1500 | openmp\|OB=6,OMP=6  |       NA |
| dt_alone                | 1500 | openmp\|OB=1,OMP=6  |    0.058 |
| blas_alone              | 1500 | openmp\|OB=1,OMP=6  |    0.014 |
| dt_plus_blas_sequential | 1500 | openmp\|OB=1,OMP=6  |    0.072 |
| fork_children_blas_s    | 1500 | openmp\|OB=1,OMP=6  |       NA |
| dt_alone                | 1500 | openmp\|OB=-,OMP=6  |    0.058 |
| blas_alone              | 1500 | openmp\|OB=-,OMP=6  |    0.014 |
| dt_plus_blas_sequential | 1500 | openmp\|OB=-,OMP=6  |    0.072 |
| fork_children_blas_s    | 1500 | openmp\|OB=-,OMP=6  |       NA |
| dt_alone                | 1500 | openmp\|OB=-,OMP=-  |    0.058 |
| blas_alone              | 1500 | openmp\|OB=-,OMP=-  |    0.020 |
| dt_plus_blas_sequential | 1500 | openmp\|OB=-,OMP=-  |    0.080 |
| fork_children_blas_s    | 1500 | openmp\|OB=-,OMP=-  |       NA |

## blas/blas_linux.csv

Source: benchmark results `blas/blas_linux.csv` (Linux aarch64, 12 cores, R 4.6.2; run 2026-11-03; not run on the CI platforms).

| task | n | method | median_s |
|:---|---:|:---|---:|
| crossprod | 2000 | reference\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 3.83000 |
| matmul | 2000 | reference\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 2.18300 |
| solve | 2000 | reference\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 2.50200 |
| chol | 2000 | reference\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 1.21000 |
| svd_1000 | 2000 | reference\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 1.85800 |
| qr | 2000 | reference\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 3.05300 |
| lm_fit_2e5x51 | 2000 | reference\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.37430 |
| glm_logit_2e5x51 | 2000 | reference\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 3.84300 |
| crossprod | 2000 | serial\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.14540 |
| matmul | 2000 | serial\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.28210 |
| solve | 2000 | serial\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.42120 |
| chol | 2000 | serial\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.05508 |
| svd_1000 | 2000 | serial\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.32860 |
| qr | 2000 | serial\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.91340 |
| lm_fit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.15310 |
| glm_logit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 1.73300 |
| crossprod | 2000 | serial\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.14690 |
| matmul | 2000 | serial\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.28180 |
| solve | 2000 | serial\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.42060 |
| chol | 2000 | serial\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.05504 |
| svd_1000 | 2000 | serial\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.32950 |
| qr | 2000 | serial\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.91870 |
| lm_fit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.15290 |
| glm_logit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 1.73300 |
| crossprod | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.14530 |
| matmul | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.28380 |
| solve | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.42260 |
| chol | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.05496 |
| svd_1000 | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.32790 |
| qr | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.92200 |
| lm_fit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.15280 |
| glm_logit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 1.73900 |
| crossprod | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.14580 |
| matmul | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.28170 |
| solve | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.42220 |
| chol | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.05504 |
| svd_1000 | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.32820 |
| qr | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.91500 |
| lm_fit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.15260 |
| glm_logit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 1.73000 |
| crossprod | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.14530 |
| matmul | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.28240 |
| solve | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.42070 |
| chol | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.05508 |
| svd_1000 | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.32740 |
| qr | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.91820 |
| lm_fit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.15250 |
| glm_logit_2e5x51 | 2000 | serial\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 1.73800 |
| crossprod | 2000 | pthread\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.14490 |
| matmul | 2000 | pthread\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.28080 |
| solve | 2000 | pthread\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.42400 |
| chol | 2000 | pthread\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.05519 |
| svd_1000 | 2000 | pthread\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.32670 |
| qr | 2000 | pthread\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.91790 |
| lm_fit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.15430 |
| glm_logit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 1.71000 |
| crossprod | 2000 | pthread\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.03041 |
| matmul | 2000 | pthread\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.05398 |
| solve | 2000 | pthread\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.09136 |
| chol | 2000 | pthread\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.01348 |
| svd_1000 | 2000 | pthread\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.18540 |
| qr | 2000 | pthread\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.92300 |
| lm_fit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.08877 |
| glm_logit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 1.13500 |
| crossprod | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.14600 |
| matmul | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.28190 |
| solve | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.42160 |
| chol | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.05503 |
| svd_1000 | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.32850 |
| qr | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.93010 |
| lm_fit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.15700 |
| glm_logit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 1.69600 |
| crossprod | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.03044 |
| matmul | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.05478 |
| solve | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.09126 |
| chol | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.01349 |
| svd_1000 | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.18520 |
| qr | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.92430 |
| lm_fit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.08863 |
| glm_logit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 1.13500 |
| crossprod | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.09141 |
| matmul | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.16680 |
| solve | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 1.42000 |
| chol | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.03875 |
| svd_1000 | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.55590 |
| qr | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.92290 |
| lm_fit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.20560 |
| glm_logit_2e5x51 | 2000 | pthread\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 1.96700 |
| crossprod | 2000 | openmp\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.08508 |
| matmul | 2000 | openmp\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.11310 |
| solve | 2000 | openmp\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.15420 |
| chol | 2000 | openmp\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.07627 |
| svd_1000 | 2000 | openmp\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.48660 |
| qr | 2000 | openmp\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.92430 |
| lm_fit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 0.87390 |
| glm_logit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=1,OMP_NUM_THREADS=- | 8.02600 |
| crossprod | 2000 | openmp\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.09105 |
| matmul | 2000 | openmp\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.11580 |
| solve | 2000 | openmp\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.18390 |
| chol | 2000 | openmp\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.09275 |
| svd_1000 | 2000 | openmp\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.49230 |
| qr | 2000 | openmp\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.92110 |
| lm_fit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 0.82360 |
| glm_logit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=6,OMP_NUM_THREADS=- | 7.99400 |
| crossprod | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.14490 |
| matmul | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.28120 |
| solve | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.42110 |
| chol | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.05535 |
| svd_1000 | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.32640 |
| qr | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.92610 |
| lm_fit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 0.15320 |
| glm_logit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=1 | 1.69500 |
| crossprod | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.03040 |
| matmul | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.05399 |
| solve | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.09307 |
| chol | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.01371 |
| svd_1000 | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.21920 |
| qr | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.92360 |
| lm_fit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 0.08833 |
| glm_logit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=6 | 1.16000 |
| crossprod | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.07769 |
| matmul | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.11820 |
| solve | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.13210 |
| chol | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.08461 |
| svd_1000 | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.46390 |
| qr | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.91940 |
| lm_fit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 0.87670 |
| glm_logit_2e5x51 | 2000 | openmp\|OPENBLAS_NUM_THREADS=-,OMP_NUM_THREADS=- | 8.06500 |

## blas/blas_workers_linux.csv

Source: benchmark results `blas/blas_workers_linux.csv` (Linux aarch64, 12 cores, R 4.6.2; run 2026-11-03; not run on the CI platforms).

| task        |   n | method            | median_s |
|:------------|----:|:------------------|---------:|
| W1_rt_none  |   6 | pthread\|OB=6,OMP=- |    3.053 |
| W3_rt_none  |   6 | pthread\|OB=6,OMP=- |    8.075 |
| W3_rt_none  |   6 | pthread\|OB=1,OMP=- |    2.947 |
| W3_rt_none  |   6 | pthread\|OB=2,OMP=- |    2.022 |
| W3_rt_none  |   6 | pthread\|OB=-,OMP=- |   40.300 |
| W3_rt_blas1 |   6 | pthread\|OB=-,OMP=- |    2.948 |
| W3_rt_blas2 |   6 | pthread\|OB=-,OMP=- |    1.981 |
| W3_rt_omp1  |   6 | pthread\|OB=-,OMP=- |   31.280 |
| W1_rt_none  |   6 | openmp\|OB=-,OMP=6  |    3.103 |
| W3_rt_none  |   6 | openmp\|OB=-,OMP=6  |    7.564 |
| W3_rt_none  |   6 | openmp\|OB=-,OMP=1  |    2.944 |
| W3_rt_none  |   6 | openmp\|OB=-,OMP=2  |    1.970 |
| W3_rt_none  |   6 | openmp\|OB=-,OMP=-  |   22.020 |
| W3_rt_blas1 |   6 | openmp\|OB=-,OMP=-  |   22.400 |
| W3_rt_omp1  |   6 | openmp\|OB=-,OMP=-  |    2.947 |
| W3_rt_omp2  |   6 | openmp\|OB=-,OMP=-  |    1.984 |
| W3_rt_both2 |   6 | openmp\|OB=-,OMP=-  |    1.983 |

## blas/blas.csv

Source: benchmark results `blas/blas.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task             |    n | method           | median_s |
|:-----------------|-----:|:-----------------|---------:|
| crossprod        | 2000 | libRblas.0.dylib |  4.11600 |
| matmul           | 2000 | libRblas.0.dylib |  2.18700 |
| solve            | 2000 | libRblas.0.dylib |  2.48800 |
| chol             | 2000 | libRblas.0.dylib |  1.25100 |
| svd_1000         | 2000 | libRblas.0.dylib |  1.85800 |
| qr               | 2000 | libRblas.0.dylib |  3.14700 |
| lm_fit_2e5x51    | 2000 | libRblas.0.dylib |  0.38080 |
| glm_logit_2e5x51 | 2000 | libRblas.0.dylib |  3.73000 |
| crossprod        | 2000 | accelerate       |  0.02338 |
| matmul           | 2000 | accelerate       |  0.04512 |
| solve            | 2000 | accelerate       |  0.14040 |
| chol             | 2000 | accelerate       |  0.01351 |
| svd_1000         | 2000 | accelerate       |  0.13580 |
| qr               | 2000 | accelerate       |  2.04900 |
| lm_fit_2e5x51    | 2000 | accelerate       |  0.15230 |
| glm_logit_2e5x51 | 2000 | accelerate       |  1.66000 |

## compiled/compile.csv

Source: benchmark results `compiled/compile.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| one function, the first time | 1 | Rcpp::cppFunction() | 1.2730000 | 1.509 | TRUE |
| one function, the first time | 1 | cpp11::cpp_function() | 0.9015000 | 1.069 | TRUE |
| one function, the first time | 1 | quickr::quick() | 0.8436000 | 1.000 | TRUE |
| one function, the first time | 1 | a package: R CMD INSTALL, then library() | 2.5700000 | 3.046 | TRUE |
| the same code again in the same session | 1 | Rcpp::cppFunction() | 0.0024530 | 93.960 | TRUE |
| the same code again in the same session | 1 | cpp11::cpp_function() | 0.7490000 | 28690.000 | TRUE |
| the same code again in the same session | 1 | quickr::quick() | 0.6934000 | 26560.000 | TRUE |
| the same code again in the same session | 1 | a package: R CMD INSTALL, then library() | 0.0000261 | 1.000 | TRUE |
| the same function in a new session | 1 | Rcpp::cppFunction() | 1.2190000 | 33.280 | TRUE |
| the same function in a new session | 1 | cpp11::cpp_function() | 0.8919000 | 24.360 | TRUE |
| the same function in a new session | 1 | quickr::quick() | 0.8298000 | 22.660 | TRUE |
| the same function in a new session | 1 | a package: R CMD INSTALL, then library() | 0.0366200 | 1.000 | TRUE |
| in a new session, with a cache folder that lasts | 1 | Rcpp::cppFunction() | 0.0364800 | 1.011 | TRUE |
| in a new session, with a cache folder that lasts | 1 | a package: R CMD INSTALL, then library() | 0.0361000 | 1.000 | TRUE |

## compiled/loops.csv

Source: benchmark results `compiled/loops.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| events 30 days apart, 100,000 persons with 10 events each | 1000000 | loop in R | 0.077200 | 66.260 | TRUE |
| events 30 days apart, 100,000 persons with 10 events each | 1000000 | next event by findInterval(), all persons at once | 0.032460 | 27.860 | TRUE |
| events 30 days apart, 100,000 persons with 10 events each | 1000000 | collapse::ffirst() in passes over all persons | 0.028810 | 24.730 | TRUE |
| events 30 days apart, 100,000 persons with 10 events each | 1000000 | Rcpp | 0.001996 | 1.713 | TRUE |
| events 30 days apart, 100,000 persons with 10 events each | 1000000 | cpp11 | 0.001928 | 1.655 | TRUE |
| events 30 days apart, 100,000 persons with 10 events each | 1000000 | quickr | 0.001165 | 1.000 | TRUE |
| events 30 days apart, 1,000 persons with 1,000 events each | 1000000 | loop in R | 0.073470 | 58.280 | TRUE |
| events 30 days apart, 1,000 persons with 1,000 events each | 1000000 | next event by findInterval(), all persons at once | 0.032150 | 25.500 | TRUE |
| events 30 days apart, 1,000 persons with 1,000 events each | 1000000 | collapse::ffirst() in passes over all persons | 1.368000 | 1085.000 | TRUE |
| events 30 days apart, 1,000 persons with 1,000 events each | 1000000 | Rcpp | 0.002103 | 1.669 | TRUE |
| events 30 days apart, 1,000 persons with 1,000 events each | 1000000 | cpp11 | 0.002116 | 1.679 | TRUE |
| events 30 days apart, 1,000 persons with 1,000 events each | 1000000 | quickr | 0.001261 | 1.000 | TRUE |
| dynamic time warping, two series of 2,000 values | 2000 | loop in R | 1.117000 | 190.500 | TRUE |
| dynamic time warping, two series of 2,000 values | 2000 | vectorized along the diagonals | 0.128300 | 21.880 | TRUE |
| dynamic time warping, two series of 2,000 values | 2000 | Rcpp | 0.016000 | 2.730 | TRUE |
| dynamic time warping, two series of 2,000 values | 2000 | cpp11 | 0.018340 | 3.128 | TRUE |
| dynamic time warping, two series of 2,000 values | 2000 | quickr | 0.005863 | 1.000 | TRUE |
| 2,000 epidemics over 300 days | 2000 | loop in R | 0.107400 | 13.150 | TRUE |
| 2,000 epidemics over 300 days | 2000 | loop over days, all runs at once | 0.008168 | 1.000 | TRUE |
| 2,000 epidemics over 300 days | 2000 | Rcpp | 0.010720 | 1.312 | TRUE |
| 2,000 epidemics over 300 days | 2000 | cpp11 | 0.010640 | 1.303 | TRUE |
| 2,000 epidemics over 300 days | 2000 | quickr | 0.012620 | 1.545 | TRUE |
| share of equal answers, all pairs of 1,500 people | 1500 | one colSums() per person | 0.363400 | 23.800 | TRUE |
| share of equal answers, all pairs of 1,500 people | 1500 | one crossprod() per answer level | 0.358600 | 23.480 | TRUE |
| share of equal answers, all pairs of 1,500 people | 1500 | Rcpp | 0.015490 | 1.014 | TRUE |
| share of equal answers, all pairs of 1,500 people | 1500 | cpp11 | 0.015270 | 1.000 | TRUE |
| share of equal answers, all pairs of 1,500 people | 1500 | quickr | 0.068400 | 4.479 | TRUE |
| share of equal answers, all pairs of 1,500 people | 1500 | quickr with OpenMP, up to 4 threads | 0.074670 | 4.890 | TRUE |
| split 200,000 strings into named vectors | 200000 | strsplit() and lapply() | 0.998900 | 15.670 | TRUE |
| split 200,000 strings into named vectors | 200000 | stringi, one split of all strings | 0.234500 | 3.679 | TRUE |
| split 200,000 strings into named vectors | 200000 | Rcpp | 0.063730 | 1.000 | TRUE |
| split 200,000 strings into named vectors | 200000 | cpp11 | 0.579500 | 9.092 | TRUE |

## compiled/missing.csv

Source: benchmark results `compiled/missing.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | with_missing |
|:---|:---|:---|:---|
| a missing day, events 30 days apart | 3 | loop in R | stops |
| a missing day, events 30 days apart | 3 | Rcpp | an answer |
| a missing day, events 30 days apart | 3 | cpp11 | an answer |
| a missing day, events 30 days apart | 3 | quickr | an answer |
| a missing value, dynamic time warping | 3 | loop in R | missing |
| a missing value, dynamic time warping | 3 | Rcpp | missing |
| a missing value, dynamic time warping | 3 | cpp11 | missing |
| a missing value, dynamic time warping | 3 | quickr | 1e+300 |
| a missing answer, share of equal answers | 3 | loop in R | missing |
| a missing answer, share of equal answers | 3 | Rcpp | 0.5 |
| a missing answer, share of equal answers | 3 | cpp11 | 0.5 |
| a missing answer, share of equal answers | 3 | quickr | 0.5 |
| both answers missing, share of equal answers | 3 | loop in R | missing |
| both answers missing, share of equal answers | 3 | Rcpp | 1 |
| both answers missing, share of equal answers | 3 | cpp11 | 1 |
| both answers missing, share of equal answers | 3 | quickr | 1 |
| a missing string, split into named vectors | 3 | strsplit() and lapply() | missing |
| a missing string, split into named vectors | 3 | stringi, one split of all strings | an answer |
| a missing string, split into named vectors | 3 | Rcpp | stops |
| a missing string, split into named vectors | 3 | cpp11 | stops |

## compiled/shared.csv

Source: benchmark results `compiled/shared.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | seconds |
|:---|---:|:---|---:|
| mori, reads, in the process that shares | 2e+07 | Rcpp, NumericVector | 0.106 |
| mori, reads, in the process that shares | 2e+07 | cpp11, doubles | 0.166 |
| mori, reads, in the process that shares | 2e+07 | cpp11, doubles read through REAL_RO() | 0.022 |
| mori, reads, in the process that shares | 2e+07 | quickr | 0.042 |
| mori, reads, in a worker | 2e+07 | Rcpp, NumericVector | 0.104 |
| mori, reads, in a worker | 2e+07 | cpp11, doubles | 0.170 |
| mori, reads, in a worker | 2e+07 | cpp11, doubles read through REAL_RO() | 0.021 |
| mori, reads, in a worker | 2e+07 | quickr | 0.054 |
| mori, writes, in the process that shares | 2e+07 | Rcpp, NumericVector | 0.000 |
| mori, writes, in the process that shares | 2e+07 | Rcpp, const NumericVector& and then NumericVector y = x | 0.000 |
| mori, writes, in the process that shares | 2e+07 | Rcpp, NumericVector y = Rcpp::clone(x) | 0.033 |
| mori, writes, in the process that shares | 2e+07 | Rcpp, const double\* p = REAL_RO(x) | NA |
| mori, writes, in the process that shares | 2e+07 | cpp11, doubles | NA |
| mori, writes, in the process that shares | 2e+07 | cpp11, writable::doubles | 0.030 |
| mori, writes, in the process that shares | 2e+07 | cpp11, writable::doubles v(x\["a"\]) of a data_frame | 0.015 |
| mori, writes, in the process that shares | 2e+07 | cpp11, doubles r(x\["a"\]) first, then writable::doubles v(r) | 0.038 |
| mori, writes, in the process that shares | 2e+07 | quickr, returns x | 0.023 |
| mori, writes, in the process that shares | 2e+07 | quickr, y \<- x and then changes y | 0.068 |
| mori, writes, in the process that shares | 2e+07 | quickr, returns one value of x | NA |
| mori, writes, in a worker | 2e+07 | Rcpp, NumericVector | NA |
| mori, writes, in a worker | 2e+07 | Rcpp, const NumericVector& and then NumericVector y = x | NA |
| mori, writes, in a worker | 2e+07 | Rcpp, NumericVector y = Rcpp::clone(x) | 0.035 |
| mori, writes, in a worker | 2e+07 | Rcpp, const double\* p = REAL_RO(x) | NA |
| mori, writes, in a worker | 2e+07 | cpp11, doubles | NA |
| mori, writes, in a worker | 2e+07 | cpp11, writable::doubles | 0.043 |
| mori, writes, in a worker | 2e+07 | cpp11, writable::doubles v(x\["a"\]) of a data_frame | 0.022 |
| mori, writes, in a worker | 2e+07 | cpp11, doubles r(x\["a"\]) first, then writable::doubles v(r) | 0.037 |
| mori, writes, in a worker | 2e+07 | quickr, returns x | 0.022 |
| mori, writes, in a worker | 2e+07 | quickr, y \<- x and then changes y | 0.067 |
| mori, writes, in a worker | 2e+07 | quickr, returns one value of x | NA |
| ordinary vector, writes | 2e+07 | Rcpp, NumericVector | 0.000 |
| ordinary vector, writes | 2e+07 | Rcpp, const NumericVector& and then NumericVector y = x | 0.000 |
| ordinary vector, writes | 2e+07 | Rcpp, NumericVector y = Rcpp::clone(x) | 0.021 |
| ordinary vector, writes | 2e+07 | Rcpp, const double\* p = REAL_RO(x) | NA |
| ordinary vector, writes | 2e+07 | cpp11, doubles | NA |
| ordinary vector, writes | 2e+07 | cpp11, writable::doubles | 0.026 |
| ordinary vector, writes | 2e+07 | cpp11, writable::doubles v(x\["a"\]) of a data_frame | 0.000 |
| ordinary vector, writes | 2e+07 | cpp11, doubles r(x\["a"\]) first, then writable::doubles v(r) | 0.032 |
| ordinary vector, writes | 2e+07 | quickr, returns x | 0.000 |
| ordinary vector, writes | 2e+07 | quickr, y \<- x and then changes y | 0.029 |
| ordinary vector, writes | 2e+07 | quickr, returns one value of x | NA |
| mizu, reads, in a worker | 2e+07 | Rcpp, NumericVector | 0.101 |
| mizu, reads, in a worker | 2e+07 | cpp11, doubles | 0.169 |
| mizu, reads, in a worker | 2e+07 | cpp11, doubles read through REAL_RO() | 0.021 |
| mizu, reads, in a worker | 2e+07 | quickr | 0.039 |
| mizu, writes, in a worker | 2e+07 | Rcpp, NumericVector | 0.000 |
| mizu, writes, in a worker | 2e+07 | Rcpp, const NumericVector& and then NumericVector y = x | 0.000 |
| mizu, writes, in a worker | 2e+07 | Rcpp, NumericVector y = Rcpp::clone(x) | 0.031 |
| mizu, writes, in a worker | 2e+07 | Rcpp, const double\* p = REAL_RO(x) | NA |
| mizu, writes, in a worker | 2e+07 | cpp11, doubles | NA |
| mizu, writes, in a worker | 2e+07 | cpp11, writable::doubles | 0.034 |
| mizu, writes, in a worker | 2e+07 | cpp11, writable::doubles v(x\["a"\]) of a data_frame | 0.022 |
| mizu, writes, in a worker | 2e+07 | cpp11, doubles r(x\["a"\]) first, then writable::doubles v(r) | 0.034 |
| mizu, writes, in a worker | 2e+07 | quickr, returns x | 0.030 |
| mizu, writes, in a worker | 2e+07 | quickr, y \<- x and then changes y | 0.072 |
| mizu, writes, in a worker | 2e+07 | quickr, returns one value of x | NA |
| mizu, one argument for two tasks of mizu_map() | 2e+07 | Rcpp, NumericVector | 0.000 |
| mizu, one argument for two tasks of mizu_map() | 2e+07 | Rcpp, NumericVector y = Rcpp::clone(x) | 0.018 |
| mizu, one argument for two tasks of mizu_map() | 2e+07 | cpp11, writable::doubles | 0.020 |
| mizu, one argument for two tasks of mizu_map() | 2e+07 | cpp11, writable::doubles v(x\["a"\]) of a data_frame | 0.000 |
| mizu, one argument for two tasks of mizu_map() | 2e+07 | cpp11, doubles r(x\["a"\]) first, then writable::doubles v(r) | 0.019 |

## compiled/targets.csv

Source: benchmark results `compiled/targets.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | runs_main | runs_worker | skips | reruns | older_file | worker_compiles | next_run_compiles | error |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|:---|:---|
| a compiled function in a pipeline | 2 | Rcpp::cppFunction() at the top of \_targets.R | TRUE | FALSE | TRUE | FALSE | NA | \- | \- | Error in tar_make(): NULL value passed as symbol address See https://books.ropensci.org/targets/debugging.html |
| a compiled function in a pipeline | 2 | quickr::quick() at the top of \_targets.R | TRUE | FALSE | TRUE | FALSE | NA | \- | \- | Error in tar_make(): NULL value passed as symbol address See https://books.ropensci.org/targets/debugging.html |
| a compiled function in a pipeline | 2 | a function that calls cppFunction() itself | TRUE | TRUE | TRUE | TRUE | NA | the first | the first |  |
| a compiled function in a pipeline | 2 | code in a file target, sourceCpp() with a cache folder | TRUE | TRUE | TRUE | TRUE | FALSE | the first | none |  |
| a compiled function in a pipeline | 2 | code in a file target, sourceCpp() with a cache folder per content | TRUE | TRUE | TRUE | TRUE | TRUE | the first | none |  |
| a compiled function in a pipeline | 2 | a package | TRUE | TRUE | TRUE | FALSE | NA | none | none |  |
| a compiled function in a pipeline | 2 | a package, tar_option_set(imports = ) | TRUE | TRUE | TRUE | FALSE | NA | none | none |  |
| a compiled function in a pipeline | 2 | a package, its src/ folder as a file target | TRUE | TRUE | TRUE | TRUE | NA | none | none |  |
| a compiled function in a pipeline | 2 | quickr::quick() inside the function | TRUE | TRUE | TRUE | TRUE | NA | both | both |  |

## docker/b7_duckdb_spill.csv

Source: benchmark results `docker/b7_duckdb_spill.csv` (Linux aarch64, R 4.6.2; run 2026-11-03; not run on the CI platforms).

| task | method | container_memory | runs | completed | oom_killed | stalled |
|:---|:---|:---|:---|:---|:---|:---|
| ORDER BY hash(i) over 1.5e8 rows (about 2.4 GB sort, spills) | default memory_limit | 2 GB | 5 | 1 | 3 | 1 |
| ORDER BY hash(i) over 1.5e8 rows (about 2.4 GB sort, spills) | SET threads=2 | 2 GB | 2 | 0 | 2 | 0 |
| ORDER BY hash(i) over 1.5e8 rows (about 2.4 GB sort, spills) | memory_limit = '1GB' | 2 GB | 2 | 2 | 0 | 0 |
| ORDER BY hash(i) over 1.5e8 rows (about 2.4 GB sort, spills) | memory_limit = '12GB' | 2 GB | 1 | 0 | 1 | 0 |

## fastfns/b1_grouped.csv

Source: benchmark results `fastfns/b1_grouped.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| grouped_sum_int_few | 1e+03 | base_rowsum | 2.420e-05 | 4.108 | TRUE |
| grouped_sum_int_few | 1e+03 | base_tapply | 5.990e-05 | 10.150 | TRUE |
| grouped_sum_int_few | 1e+03 | base_aggregate | 3.704e-04 | 62.740 | TRUE |
| grouped_sum_int_few | 1e+03 | dplyr | 8.158e-04 | 138.200 | TRUE |
| grouped_sum_int_few | 1e+03 | DT | 2.655e-04 | 44.960 | TRUE |
| grouped_sum_int_few | 1e+03 | collapse | 9.700e-06 | 1.642 | TRUE |
| grouped_sum_int_few | 1e+03 | collapse_GRP | 5.900e-06 | 1.000 | TRUE |
| grouped_sum_int_few | 1e+03 | collapse_nosort | 4.300e-05 | 7.285 | TRUE |
| grouped_sum_int_few | 1e+03 | Rfast_group | 7.600e-06 | 1.285 | TRUE |
| grouped_mean_int_few | 1e+03 | base_tapply | 1.371e-04 | 18.370 | TRUE |
| grouped_mean_int_few | 1e+03 | dplyr | 5.208e-04 | 69.790 | TRUE |
| grouped_mean_int_few | 1e+03 | DT | 2.737e-04 | 36.680 | FALSE |
| grouped_mean_int_few | 1e+03 | collapse | 2.080e-05 | 2.791 | FALSE |
| grouped_mean_int_few | 1e+03 | collapse_GRP | 1.280e-05 | 1.712 | FALSE |
| grouped_mean_int_few | 1e+03 | Rfast_group | 7.500e-06 | 1.000 | FALSE |
| grouped_median_int_few | 1e+03 | base_tapply | 1.553e-04 | 19.530 | TRUE |
| grouped_median_int_few | 1e+03 | dplyr | 5.886e-04 | 74.000 | TRUE |
| grouped_median_int_few | 1e+03 | DT | 2.332e-04 | 29.320 | TRUE |
| grouped_median_int_few | 1e+03 | collapse | 2.370e-05 | 2.985 | TRUE |
| grouped_median_int_few | 1e+03 | collapse_GRP | 8.000e-06 | 1.000 | TRUE |
| grouped_median_int_few | 1e+03 | Rfast_group | 1.010e-05 | 1.271 | TRUE |
| grouped_quantile90_int_few | 1e+03 | base_tapply | 8.866e-04 | 118.200 | TRUE |
| grouped_quantile90_int_few | 1e+03 | dplyr | 1.049e-03 | 139.900 | TRUE |
| grouped_quantile90_int_few | 1e+03 | DT | 1.237e-03 | 164.900 | TRUE |
| grouped_quantile90_int_few | 1e+03 | collapse_fnth | 1.830e-05 | 2.437 | FALSE |
| grouped_quantile90_int_few | 1e+03 | collapse_fnth_GRP | 7.500e-06 | 1.000 | FALSE |
| grouped_sum_chr_few | 1e+03 | base_rowsum | 2.530e-05 | 1.919 | TRUE |
| grouped_sum_chr_few | 1e+03 | base_tapply | 1.053e-04 | 7.989 | TRUE |
| grouped_sum_chr_few | 1e+03 | base_aggregate | 2.948e-03 | 223.700 | TRUE |
| grouped_sum_chr_few | 1e+03 | dplyr | 1.285e-03 | 97.460 | TRUE |
| grouped_sum_chr_few | 1e+03 | DT | 5.114e-04 | 38.800 | TRUE |
| grouped_sum_chr_few | 1e+03 | collapse | 3.030e-05 | 2.295 | TRUE |
| grouped_sum_chr_few | 1e+03 | collapse_GRP | 1.320e-05 | 1.000 | TRUE |
| grouped_sum_chr_few | 1e+03 | collapse_nosort | 5.870e-05 | 4.456 | TRUE |
| grouped_mean_chr_few | 1e+03 | base_tapply | 1.143e-04 | 18.470 | TRUE |
| grouped_mean_chr_few | 1e+03 | dplyr | 9.663e-04 | 156.100 | TRUE |
| grouped_mean_chr_few | 1e+03 | DT | 6.094e-04 | 98.430 | FALSE |
| grouped_mean_chr_few | 1e+03 | collapse | 1.150e-05 | 1.858 | FALSE |
| grouped_mean_chr_few | 1e+03 | collapse_GRP | 6.200e-06 | 1.000 | FALSE |
| grouped_median_chr_few | 1e+03 | base_tapply | 3.847e-04 | 42.370 | TRUE |
| grouped_median_chr_few | 1e+03 | dplyr | 1.323e-03 | 145.700 | TRUE |
| grouped_median_chr_few | 1e+03 | DT | 6.813e-04 | 75.020 | TRUE |
| grouped_median_chr_few | 1e+03 | collapse | 5.380e-05 | 5.923 | TRUE |
| grouped_median_chr_few | 1e+03 | collapse_GRP | 9.100e-06 | 1.000 | TRUE |
| grouped_quantile90_chr_few | 1e+03 | base_tapply | 5.178e-04 | 51.760 | TRUE |
| grouped_quantile90_chr_few | 1e+03 | dplyr | 1.164e-03 | 116.300 | TRUE |
| grouped_quantile90_chr_few | 1e+03 | DT | 9.735e-04 | 97.320 | TRUE |
| grouped_quantile90_chr_few | 1e+03 | collapse_fnth | 2.270e-05 | 2.270 | FALSE |
| grouped_quantile90_chr_few | 1e+03 | collapse_fnth_GRP | 1.000e-05 | 1.000 | FALSE |
| grouped_sum_int_many | 1e+03 | base_rowsum | 2.450e-05 | 4.061 | TRUE |
| grouped_sum_int_many | 1e+03 | base_tapply | 1.314e-04 | 21.810 | TRUE |
| grouped_sum_int_many | 1e+03 | base_aggregate | 6.708e-04 | 111.300 | TRUE |
| grouped_sum_int_many | 1e+03 | dplyr | 8.102e-04 | 134.400 | TRUE |
| grouped_sum_int_many | 1e+03 | DT | 2.921e-04 | 48.460 | TRUE |
| grouped_sum_int_many | 1e+03 | collapse | 1.170e-05 | 1.942 | TRUE |
| grouped_sum_int_many | 1e+03 | collapse_GRP | 6.000e-06 | 1.000 | TRUE |
| grouped_sum_int_many | 1e+03 | collapse_nosort | 5.680e-05 | 9.425 | TRUE |
| grouped_sum_int_many | 1e+03 | Rfast_group | 7.700e-06 | 1.282 | TRUE |
| grouped_mean_int_many | 1e+03 | base_tapply | 2.179e-04 | 35.910 | TRUE |
| grouped_mean_int_many | 1e+03 | dplyr | 1.367e-03 | 225.300 | TRUE |
| grouped_mean_int_many | 1e+03 | DT | 3.347e-04 | 55.150 | FALSE |
| grouped_mean_int_many | 1e+03 | collapse | 9.600e-06 | 1.578 | FALSE |
| grouped_mean_int_many | 1e+03 | collapse_GRP | 6.100e-06 | 1.000 | FALSE |
| grouped_mean_int_many | 1e+03 | Rfast_group | 2.270e-05 | 3.736 | FALSE |
| grouped_median_int_many | 1e+03 | base_tapply | 1.189e-03 | 143.600 | TRUE |
| grouped_median_int_many | 1e+03 | dplyr | 3.439e-03 | 415.300 | TRUE |
| grouped_median_int_many | 1e+03 | DT | 4.198e-04 | 50.690 | FALSE |
| grouped_median_int_many | 1e+03 | collapse | 2.030e-05 | 2.450 | FALSE |
| grouped_median_int_many | 1e+03 | collapse_GRP | 8.300e-06 | 1.000 | FALSE |
| grouped_median_int_many | 1e+03 | Rfast_group | 2.610e-05 | 3.146 | FALSE |
| grouped_quantile90_int_many | 1e+03 | base_tapply | 6.778e-03 | 847.800 | TRUE |
| grouped_quantile90_int_many | 1e+03 | dplyr | 7.474e-03 | 934.800 | TRUE |
| grouped_quantile90_int_many | 1e+03 | DT | 7.446e-03 | 931.300 | TRUE |
| grouped_quantile90_int_many | 1e+03 | collapse_fnth | 4.460e-05 | 5.572 | FALSE |
| grouped_quantile90_int_many | 1e+03 | collapse_fnth_GRP | 8.000e-06 | 1.000 | FALSE |
| grouped_sum_chr_many | 1e+03 | base_rowsum | 1.226e-04 | 21.350 | TRUE |
| grouped_sum_chr_many | 1e+03 | base_tapply | 1.949e-04 | 33.950 | TRUE |
| grouped_sum_chr_many | 1e+03 | base_aggregate | 1.248e-03 | 217.500 | TRUE |
| grouped_sum_chr_many | 1e+03 | dplyr | 1.002e-03 | 174.600 | TRUE |
| grouped_sum_chr_many | 1e+03 | DT | 4.530e-04 | 78.910 | TRUE |
| grouped_sum_chr_many | 1e+03 | collapse | 1.970e-05 | 3.432 | TRUE |
| grouped_sum_chr_many | 1e+03 | collapse_GRP | 5.700e-06 | 1.000 | TRUE |
| grouped_sum_chr_many | 1e+03 | collapse_nosort | 1.446e-04 | 25.190 | TRUE |
| grouped_mean_chr_many | 1e+03 | base_tapply | 3.142e-04 | 52.680 | TRUE |
| grouped_mean_chr_many | 1e+03 | dplyr | 1.156e-03 | 193.700 | TRUE |
| grouped_mean_chr_many | 1e+03 | DT | 5.141e-04 | 86.180 | FALSE |
| grouped_mean_chr_many | 1e+03 | collapse | 1.900e-05 | 3.189 | FALSE |
| grouped_mean_chr_many | 1e+03 | collapse_GRP | 6.000e-06 | 1.000 | FALSE |
| grouped_median_chr_many | 1e+03 | base_tapply | 1.903e-03 | 221.500 | TRUE |
| grouped_median_chr_many | 1e+03 | dplyr | 3.250e-03 | 378.400 | TRUE |
| grouped_median_chr_many | 1e+03 | DT | 8.308e-04 | 96.720 | FALSE |
| grouped_median_chr_many | 1e+03 | collapse | 3.200e-05 | 3.721 | FALSE |
| grouped_median_chr_many | 1e+03 | collapse_GRP | 8.600e-06 | 1.000 | FALSE |
| grouped_quantile90_chr_many | 1e+03 | base_tapply | 7.089e-03 | 1011.000 | TRUE |
| grouped_quantile90_chr_many | 1e+03 | dplyr | 9.461e-03 | 1349.000 | TRUE |
| grouped_quantile90_chr_many | 1e+03 | DT | 5.563e-03 | 793.500 | TRUE |
| grouped_quantile90_chr_many | 1e+03 | collapse_fnth | 2.450e-05 | 3.488 | FALSE |
| grouped_quantile90_chr_many | 1e+03 | collapse_fnth_GRP | 7.000e-06 | 1.000 | FALSE |
| grouped_sum_int_few | 1e+05 | base_rowsum | 1.032e-03 | 12.260 | TRUE |
| grouped_sum_int_few | 1e+05 | base_tapply | 2.179e-03 | 25.880 | TRUE |
| grouped_sum_int_few | 1e+05 | base_aggregate | 2.014e-02 | 239.200 | TRUE |
| grouped_sum_int_few | 1e+05 | dplyr | 1.083e-03 | 12.870 | TRUE |
| grouped_sum_int_few | 1e+05 | DT | 1.779e-03 | 21.130 | TRUE |
| grouped_sum_int_few | 1e+05 | collapse | 1.746e-04 | 2.074 | TRUE |
| grouped_sum_int_few | 1e+05 | collapse_GRP | 8.420e-05 | 1.000 | TRUE |
| grouped_sum_int_few | 1e+05 | collapse_nosort | 2.247e-04 | 2.669 | TRUE |
| grouped_sum_int_few | 1e+05 | Rfast_group | 1.657e-04 | 1.968 | TRUE |
| grouped_mean_int_few | 1e+05 | base_tapply | 2.084e-03 | 24.430 | TRUE |
| grouped_mean_int_few | 1e+05 | dplyr | 1.084e-03 | 12.710 | TRUE |
| grouped_mean_int_few | 1e+05 | DT | 1.709e-03 | 20.030 | FALSE |
| grouped_mean_int_few | 1e+05 | collapse | 1.808e-04 | 2.119 | FALSE |
| grouped_mean_int_few | 1e+05 | collapse_GRP | 8.530e-05 | 1.000 | FALSE |
| grouped_mean_int_few | 1e+05 | Rfast_group | 3.944e-04 | 4.622 | FALSE |
| grouped_median_int_few | 1e+05 | base_tapply | 2.998e-03 | 3.146 | TRUE |
| grouped_median_int_few | 1e+05 | dplyr | 2.707e-03 | 2.841 | TRUE |
| grouped_median_int_few | 1e+05 | DT | 2.797e-03 | 2.935 | TRUE |
| grouped_median_int_few | 1e+05 | collapse | 1.231e-03 | 1.292 | TRUE |
| grouped_median_int_few | 1e+05 | collapse_GRP | 9.530e-04 | 1.000 | TRUE |
| grouped_median_int_few | 1e+05 | Rfast_group | 1.214e-03 | 1.274 | TRUE |
| grouped_quantile90_int_few | 1e+05 | base_tapply | 3.418e-03 | 5.712 | TRUE |
| grouped_quantile90_int_few | 1e+05 | dplyr | 3.008e-03 | 5.027 | TRUE |
| grouped_quantile90_int_few | 1e+05 | DT | 2.109e-03 | 3.525 | TRUE |
| grouped_quantile90_int_few | 1e+05 | collapse_fnth | 9.743e-04 | 1.628 | FALSE |
| grouped_quantile90_int_few | 1e+05 | collapse_fnth_GRP | 5.983e-04 | 1.000 | FALSE |
| grouped_sum_chr_few | 1e+05 | base_rowsum | 1.029e-03 | 12.220 | TRUE |
| grouped_sum_chr_few | 1e+05 | base_tapply | 2.587e-03 | 30.700 | TRUE |
| grouped_sum_chr_few | 1e+05 | base_aggregate | 2.100e-02 | 249.200 | TRUE |
| grouped_sum_chr_few | 1e+05 | dplyr | 1.218e-03 | 14.460 | TRUE |
| grouped_sum_chr_few | 1e+05 | DT | 2.115e-03 | 25.110 | TRUE |
| grouped_sum_chr_few | 1e+05 | collapse | 1.927e-04 | 2.287 | TRUE |
| grouped_sum_chr_few | 1e+05 | collapse_GRP | 8.420e-05 | 1.000 | TRUE |
| grouped_sum_chr_few | 1e+05 | collapse_nosort | 2.262e-04 | 2.684 | TRUE |
| grouped_mean_chr_few | 1e+05 | base_tapply | 2.656e-03 | 31.280 | TRUE |
| grouped_mean_chr_few | 1e+05 | dplyr | 1.270e-03 | 14.950 | TRUE |
| grouped_mean_chr_few | 1e+05 | DT | 1.879e-03 | 22.120 | FALSE |
| grouped_mean_chr_few | 1e+05 | collapse | 1.876e-04 | 2.209 | FALSE |
| grouped_mean_chr_few | 1e+05 | collapse_GRP | 8.490e-05 | 1.000 | FALSE |
| grouped_median_chr_few | 1e+05 | base_tapply | 3.609e-03 | 4.155 | TRUE |
| grouped_median_chr_few | 1e+05 | dplyr | 3.059e-03 | 3.522 | TRUE |
| grouped_median_chr_few | 1e+05 | DT | 2.739e-03 | 3.153 | TRUE |
| grouped_median_chr_few | 1e+05 | collapse | 1.085e-03 | 1.249 | TRUE |
| grouped_median_chr_few | 1e+05 | collapse_GRP | 8.686e-04 | 1.000 | TRUE |
| grouped_quantile90_chr_few | 1e+05 | base_tapply | 4.572e-03 | 6.843 | TRUE |
| grouped_quantile90_chr_few | 1e+05 | dplyr | 2.916e-03 | 4.364 | TRUE |
| grouped_quantile90_chr_few | 1e+05 | DT | 2.277e-03 | 3.407 | TRUE |
| grouped_quantile90_chr_few | 1e+05 | collapse_fnth | 9.183e-04 | 1.374 | FALSE |
| grouped_quantile90_chr_few | 1e+05 | collapse_fnth_GRP | 6.681e-04 | 1.000 | FALSE |
| grouped_sum_int_many | 1e+05 | base_rowsum | 4.107e-03 | 68.890 | TRUE |
| grouped_sum_int_many | 1e+05 | base_tapply | 9.816e-03 | 164.700 | TRUE |
| grouped_sum_int_many | 1e+05 | base_aggregate | 6.787e-02 | 1139.000 | TRUE |
| grouped_sum_int_many | 1e+05 | dplyr | 1.850e-02 | 310.300 | TRUE |
| grouped_sum_int_many | 1e+05 | DT | 1.974e-03 | 33.110 | TRUE |
| grouped_sum_int_many | 1e+05 | collapse | 3.659e-04 | 6.138 | TRUE |
| grouped_sum_int_many | 1e+05 | collapse_GRP | 5.960e-05 | 1.000 | TRUE |
| grouped_sum_int_many | 1e+05 | collapse_nosort | 4.578e-04 | 7.680 | TRUE |
| grouped_sum_int_many | 1e+05 | Rfast_group | 1.736e-03 | 29.120 | FALSE |
| grouped_mean_int_many | 1e+05 | base_tapply | 3.542e-02 | 249.500 | TRUE |
| grouped_mean_int_many | 1e+05 | dplyr | 5.062e-02 | 356.500 | TRUE |
| grouped_mean_int_many | 1e+05 | DT | 3.668e-03 | 25.830 | FALSE |
| grouped_mean_int_many | 1e+05 | collapse | 1.845e-03 | 12.990 | FALSE |
| grouped_mean_int_many | 1e+05 | collapse_GRP | 1.420e-04 | 1.000 | FALSE |
| grouped_mean_int_many | 1e+05 | Rfast_group | 8.757e-03 | 61.680 | FALSE |
| grouped_median_int_many | 1e+05 | base_tapply | 2.196e-01 | 176.300 | TRUE |
| grouped_median_int_many | 1e+05 | dplyr | 2.506e-01 | 201.300 | TRUE |
| grouped_median_int_many | 1e+05 | DT | 8.484e-03 | 6.813 | FALSE |
| grouped_median_int_many | 1e+05 | collapse | 2.388e-03 | 1.918 | FALSE |
| grouped_median_int_many | 1e+05 | collapse_GRP | 1.245e-03 | 1.000 | FALSE |
| grouped_median_int_many | 1e+05 | Rfast_group | 1.147e-02 | 9.214 | FALSE |
| grouped_quantile90_int_many | 1e+05 | base_tapply | 6.627e-01 | 538.100 | TRUE |
| grouped_quantile90_int_many | 1e+05 | dplyr | 9.397e-01 | 763.000 | TRUE |
| grouped_quantile90_int_many | 1e+05 | DT | 1.278e+00 | 1038.000 | TRUE |
| grouped_quantile90_int_many | 1e+05 | collapse_fnth | 1.385e-03 | 1.125 | FALSE |
| grouped_quantile90_int_many | 1e+05 | collapse_fnth_GRP | 1.232e-03 | 1.000 | FALSE |
| grouped_sum_chr_many | 1e+05 | base_rowsum | 4.102e-02 | 712.700 | TRUE |
| grouped_sum_chr_many | 1e+05 | base_tapply | 3.656e-02 | 635.100 | TRUE |
| grouped_sum_chr_many | 1e+05 | base_aggregate | 1.268e-01 | 2203.000 | TRUE |
| grouped_sum_chr_many | 1e+05 | dplyr | 2.365e-02 | 410.800 | TRUE |
| grouped_sum_chr_many | 1e+05 | DT | 2.601e-03 | 45.190 | TRUE |
| grouped_sum_chr_many | 1e+05 | collapse | 1.167e-03 | 20.270 | TRUE |
| grouped_sum_chr_many | 1e+05 | collapse_GRP | 5.760e-05 | 1.000 | TRUE |
| grouped_sum_chr_many | 1e+05 | collapse_nosort | 1.127e-03 | 19.570 | TRUE |
| grouped_mean_chr_many | 1e+05 | base_tapply | 5.362e-02 | 537.300 | TRUE |
| grouped_mean_chr_many | 1e+05 | dplyr | 5.766e-02 | 577.800 | TRUE |
| grouped_mean_chr_many | 1e+05 | DT | 2.784e-03 | 27.900 | FALSE |
| grouped_mean_chr_many | 1e+05 | collapse | 1.201e-03 | 12.030 | FALSE |
| grouped_mean_chr_many | 1e+05 | collapse_GRP | 9.980e-05 | 1.000 | FALSE |
| grouped_median_chr_many | 1e+05 | base_tapply | 1.980e-01 | 210.800 | TRUE |
| grouped_median_chr_many | 1e+05 | dplyr | 1.760e-01 | 187.400 | TRUE |
| grouped_median_chr_many | 1e+05 | DT | 4.040e-03 | 4.301 | FALSE |
| grouped_median_chr_many | 1e+05 | collapse | 2.462e-03 | 2.622 | FALSE |
| grouped_median_chr_many | 1e+05 | collapse_GRP | 9.392e-04 | 1.000 | FALSE |
| grouped_quantile90_chr_many | 1e+05 | base_tapply | 8.133e-01 | 865.500 | TRUE |
| grouped_quantile90_chr_many | 1e+05 | dplyr | 8.666e-01 | 922.200 | TRUE |
| grouped_quantile90_chr_many | 1e+05 | DT | 7.042e-01 | 749.400 | TRUE |
| grouped_quantile90_chr_many | 1e+05 | collapse_fnth | 2.188e-03 | 2.329 | FALSE |
| grouped_quantile90_chr_many | 1e+05 | collapse_fnth_GRP | 9.397e-04 | 1.000 | FALSE |
| grouped_sum_chr_few | 1e+07 | base_rowsum | 1.502e-01 | 10.060 | TRUE |
| grouped_sum_chr_few | 1e+07 | base_tapply | 2.855e-01 | 19.120 | TRUE |
| grouped_sum_chr_few | 1e+07 | base_aggregate | 8.806e+00 | 589.700 | TRUE |
| grouped_sum_chr_few | 1e+07 | dplyr | 1.368e+00 | 91.590 | TRUE |
| grouped_sum_chr_few | 1e+07 | DT | 1.523e+00 | 102.000 | TRUE |
| grouped_sum_chr_few | 1e+07 | collapse | 2.468e-01 | 16.530 | TRUE |
| grouped_sum_chr_few | 1e+07 | collapse_GRP | 1.493e-02 | 1.000 | TRUE |
| grouped_sum_chr_few | 1e+07 | collapse_nosort | 4.662e-02 | 3.122 | TRUE |
| grouped_mean_chr_few | 1e+07 | base_tapply | 5.641e-01 | 32.450 | TRUE |
| grouped_mean_chr_few | 1e+07 | dplyr | 2.545e+00 | 146.400 | TRUE |
| grouped_mean_chr_few | 1e+07 | DT | 6.846e-01 | 39.380 | FALSE |
| grouped_mean_chr_few | 1e+07 | collapse | 4.826e-01 | 27.760 | FALSE |
| grouped_mean_chr_few | 1e+07 | collapse_GRP | 1.739e-02 | 1.000 | FALSE |
| grouped_median_chr_few | 1e+07 | base_tapply | 9.169e-01 | 3.881 | TRUE |
| grouped_median_chr_few | 1e+07 | dplyr | 5.552e-01 | 2.350 | TRUE |
| grouped_median_chr_few | 1e+07 | DT | 3.946e-01 | 1.670 | TRUE |
| grouped_median_chr_few | 1e+07 | collapse | 2.632e-01 | 1.114 | TRUE |
| grouped_median_chr_few | 1e+07 | collapse_GRP | 2.363e-01 | 1.000 | TRUE |
| grouped_quantile90_chr_few | 1e+07 | base_tapply | 5.840e+00 | 7.235 | TRUE |
| grouped_quantile90_chr_few | 1e+07 | dplyr | 2.035e+00 | 2.521 | TRUE |
| grouped_quantile90_chr_few | 1e+07 | DT | 3.174e+00 | 3.931 | TRUE |
| grouped_quantile90_chr_few | 1e+07 | collapse_fnth | 1.730e+00 | 2.143 | FALSE |
| grouped_quantile90_chr_few | 1e+07 | collapse_fnth_GRP | 8.073e-01 | 1.000 | FALSE |
| grouped_sum_int_few | 1e+07 | base_rowsum | 8.278e-02 | 10.800 | TRUE |
| grouped_sum_int_few | 1e+07 | base_tapply | 1.995e-01 | 26.040 | TRUE |
| grouped_sum_int_few | 1e+07 | base_aggregate | 1.326e+00 | 173.100 | TRUE |
| grouped_sum_int_few | 1e+07 | dplyr | 6.360e-02 | 8.300 | TRUE |
| grouped_sum_int_few | 1e+07 | DT | 1.398e-01 | 18.250 | TRUE |
| grouped_sum_int_few | 1e+07 | collapse | 1.513e-02 | 1.974 | TRUE |
| grouped_sum_int_few | 1e+07 | collapse_GRP | 7.662e-03 | 1.000 | TRUE |
| grouped_sum_int_few | 1e+07 | collapse_nosort | 1.516e-02 | 1.979 | TRUE |
| grouped_sum_int_few | 1e+07 | Rfast_group | 1.620e-02 | 2.114 | TRUE |
| grouped_mean_int_few | 1e+07 | base_tapply | 1.984e-01 | 25.740 | TRUE |
| grouped_mean_int_few | 1e+07 | dplyr | 6.668e-02 | 8.650 | TRUE |
| grouped_mean_int_few | 1e+07 | DT | 1.433e-01 | 18.590 | FALSE |
| grouped_mean_int_few | 1e+07 | collapse | 1.517e-02 | 1.968 | FALSE |
| grouped_mean_int_few | 1e+07 | collapse_GRP | 7.708e-03 | 1.000 | FALSE |
| grouped_mean_int_few | 1e+07 | Rfast_group | 3.827e-02 | 4.964 | FALSE |
| grouped_median_int_few | 1e+07 | base_tapply | 2.740e-01 | 3.346 | TRUE |
| grouped_median_int_few | 1e+07 | dplyr | 1.444e-01 | 1.764 | TRUE |
| grouped_median_int_few | 1e+07 | DT | 2.086e-01 | 2.548 | TRUE |
| grouped_median_int_few | 1e+07 | collapse | 1.069e-01 | 1.305 | TRUE |
| grouped_median_int_few | 1e+07 | collapse_GRP | 8.188e-02 | 1.000 | TRUE |
| grouped_median_int_few | 1e+07 | Rfast_group | 1.022e-01 | 1.248 | TRUE |
| grouped_quantile90_int_few | 1e+07 | base_tapply | 2.625e-01 | 3.917 | TRUE |
| grouped_quantile90_int_few | 1e+07 | dplyr | 1.298e-01 | 1.937 | TRUE |
| grouped_quantile90_int_few | 1e+07 | DT | 1.361e-01 | 2.031 | TRUE |
| grouped_quantile90_int_few | 1e+07 | collapse_fnth | 9.858e-02 | 1.471 | FALSE |
| grouped_quantile90_int_few | 1e+07 | collapse_fnth_GRP | 6.702e-02 | 1.000 | FALSE |
| grouped_sum_int_many | 1e+07 | base_rowsum | 4.025e-01 | 37.440 | TRUE |
| grouped_sum_int_many | 1e+07 | dplyr | 2.255e+00 | 209.700 | TRUE |
| grouped_sum_int_many | 1e+07 | DT | 3.483e-01 | 32.390 | TRUE |
| grouped_sum_int_many | 1e+07 | collapse | 1.000e-01 | 9.304 | TRUE |
| grouped_sum_int_many | 1e+07 | collapse_GRP | 1.075e-02 | 1.000 | TRUE |
| grouped_sum_int_many | 1e+07 | collapse_nosort | 8.383e-02 | 7.797 | TRUE |
| grouped_sum_int_many | 1e+07 | Rfast_group | 2.735e-01 | 25.440 | FALSE |
| grouped_mean_int_many | 1e+07 | base_tapply | 3.467e+00 | 179.200 | TRUE |
| grouped_mean_int_many | 1e+07 | dplyr | 4.657e+00 | 240.800 | TRUE |
| grouped_mean_int_many | 1e+07 | DT | 3.436e-01 | 17.760 | FALSE |
| grouped_mean_int_many | 1e+07 | collapse | 1.109e-01 | 5.731 | FALSE |
| grouped_mean_int_many | 1e+07 | collapse_GRP | 1.934e-02 | 1.000 | FALSE |
| grouped_mean_int_many | 1e+07 | Rfast_group | 1.206e+00 | 62.370 | FALSE |
| grouped_median_int_many | 1e+07 | DT | 6.090e-01 | 3.328 | TRUE |
| grouped_median_int_many | 1e+07 | dplyr | 1.394e+01 | 76.150 | FALSE |
| grouped_median_int_many | 1e+07 | collapse | 2.883e-01 | 1.575 | TRUE |
| grouped_median_int_many | 1e+07 | collapse_GRP | 1.830e-01 | 1.000 | TRUE |
| grouped_median_int_many | 1e+07 | Rfast_group | 1.476e+00 | 8.064 | FALSE |
| grouped_quantile90_int_many | 1e+07 | collapse_fnth | 2.478e-01 | 1.660 | TRUE |
| grouped_quantile90_int_many | 1e+07 | collapse_fnth_GRP | 1.492e-01 | 1.000 | TRUE |

## fastfns/b2_matrix.csv

Source: benchmark results `fastfns/b2_matrix.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| matrix_rowSums | 1e+03 | base | 0.0000026 | 2.207 | TRUE |
| matrix_rowSums | 1e+03 | Rfast | 0.0000012 | 1.000 | TRUE |
| matrix_rowSums | 1e+03 | collapse_t | 0.0000047 | 3.966 | FALSE |
| matrix_rowSums | 1e+03 | kit_psum | 0.0000151 | 12.690 | TRUE |
| matrix_rowMeans | 1e+03 | base | 0.0000024 | 1.526 | TRUE |
| matrix_rowMeans | 1e+03 | Rfast | 0.0000016 | 1.000 | TRUE |
| matrix_rowMeans | 1e+03 | collapse_t | 0.0000047 | 3.039 | FALSE |
| matrix_colSums | 1e+03 | base | 0.0000021 | 1.962 | TRUE |
| matrix_colSums | 1e+03 | Rfast | 0.0000011 | 1.000 | FALSE |
| matrix_colSums | 1e+03 | collapse | 0.0000048 | 4.415 | FALSE |
| matrix_colMeans | 1e+03 | base | 0.0000021 | 1.333 | TRUE |
| matrix_colMeans | 1e+03 | Rfast | 0.0000016 | 1.000 | FALSE |
| matrix_colMeans | 1e+03 | collapse | 0.0000021 | 1.308 | FALSE |
| matrix_colVar | 1e+03 | base_apply | 0.0000798 | 12.270 | TRUE |
| matrix_colVar | 1e+03 | Rfast | 0.0000065 | 1.000 | FALSE |
| matrix_colVar | 1e+03 | collapse | 0.0000081 | 1.249 | FALSE |
| matrix_rowVar | 1e+03 | base_apply | 0.0002992 | 123.700 | TRUE |
| matrix_rowVar | 1e+03 | Rfast | 0.0000024 | 1.000 | FALSE |
| matrix_rowVar | 1e+03 | collapse_t | 0.0000071 | 2.932 | FALSE |
| matrix_colMedian | 1e+03 | base_apply | 0.0002965 | 87.670 | TRUE |
| matrix_colMedian | 1e+03 | Rfast | 0.0000034 | 1.000 | TRUE |
| matrix_colMedian | 1e+03 | collapse | 0.0000044 | 1.309 | TRUE |
| matrix_rowMedian | 1e+03 | base_apply | 0.0011500 | 167.400 | TRUE |
| matrix_rowMedian | 1e+03 | Rfast | 0.0000140 | 2.045 | FALSE |
| matrix_rowMedian | 1e+03 | collapse_t | 0.0000069 | 1.000 | FALSE |
| matrix_colMeans_NA | 1e+03 | base | 0.0000027 | 1.558 | TRUE |
| matrix_colMeans_NA | 1e+03 | collapse | 0.0000020 | 1.116 | FALSE |
| matrix_colMeans_NA | 1e+03 | Rfast_nonNA_unsafe | 0.0000018 | 1.000 | FALSE |
| matrix_rowSums | 1e+05 | base | 0.0000173 | 1.048 | TRUE |
| matrix_rowSums | 1e+05 | Rfast | 0.0000165 | 1.000 | TRUE |
| matrix_rowSums | 1e+05 | collapse_t | 0.0003182 | 19.280 | FALSE |
| matrix_rowSums | 1e+05 | kit_psum | 0.0007722 | 46.790 | TRUE |
| matrix_rowMeans | 1e+05 | base | 0.0000176 | 1.007 | TRUE |
| matrix_rowMeans | 1e+05 | Rfast | 0.0000175 | 1.000 | TRUE |
| matrix_rowMeans | 1e+05 | collapse_t | 0.0001649 | 9.430 | FALSE |
| matrix_colSums | 1e+05 | base | 0.0001145 | 3.352 | TRUE |
| matrix_colSums | 1e+05 | Rfast | 0.0000342 | 1.000 | FALSE |
| matrix_colSums | 1e+05 | collapse | 0.0000719 | 2.106 | FALSE |
| matrix_colMeans | 1e+05 | base | 0.0000663 | 1.900 | TRUE |
| matrix_colMeans | 1e+05 | Rfast | 0.0000349 | 1.000 | FALSE |
| matrix_colMeans | 1e+05 | collapse | 0.0000368 | 1.054 | FALSE |
| matrix_colVar | 1e+05 | base_apply | 0.0009586 | 7.451 | TRUE |
| matrix_colVar | 1e+05 | Rfast | 0.0001287 | 1.000 | FALSE |
| matrix_colVar | 1e+05 | collapse | 0.0001963 | 1.526 | FALSE |
| matrix_rowVar | 1e+05 | base_apply | 0.0036600 | 13.750 | TRUE |
| matrix_rowVar | 1e+05 | Rfast | 0.0002661 | 1.000 | FALSE |
| matrix_rowVar | 1e+05 | collapse_t | 0.0003016 | 1.133 | FALSE |
| matrix_colMedian | 1e+05 | base_apply | 0.0027910 | 3.669 | TRUE |
| matrix_colMedian | 1e+05 | Rfast | 0.0007829 | 1.029 | TRUE |
| matrix_colMedian | 1e+05 | collapse | 0.0007608 | 1.000 | TRUE |
| matrix_rowMedian | 1e+05 | base_apply | 0.0141900 | 17.090 | TRUE |
| matrix_rowMedian | 1e+05 | Rfast | 0.0008305 | 1.000 | FALSE |
| matrix_rowMedian | 1e+05 | collapse_t | 0.0010630 | 1.280 | FALSE |
| matrix_colMeans_NA | 1e+05 | base | 0.0001932 | 2.860 | TRUE |
| matrix_colMeans_NA | 1e+05 | collapse | 0.0001001 | 1.482 | FALSE |
| matrix_colMeans_NA | 1e+05 | Rfast_nonNA_unsafe | 0.0000676 | 1.000 | FALSE |
| matrix_rowSums | 1e+07 | base | 0.0019740 | 1.031 | TRUE |
| matrix_rowSums | 1e+07 | Rfast | 0.0019150 | 1.000 | TRUE |
| matrix_rowSums | 1e+07 | collapse_t | 0.0253300 | 13.230 | FALSE |
| matrix_rowSums | 1e+07 | kit_psum | 0.1361000 | 71.080 | TRUE |
| matrix_rowMeans | 1e+07 | base | 0.0075950 | 1.426 | TRUE |
| matrix_rowMeans | 1e+07 | Rfast | 0.0053270 | 1.000 | TRUE |
| matrix_rowMeans | 1e+07 | collapse_t | 0.0356400 | 6.691 | FALSE |
| matrix_colSums | 1e+07 | base | 0.0120200 | 4.740 | TRUE |
| matrix_colSums | 1e+07 | Rfast | 0.0054030 | 2.131 | FALSE |
| matrix_colSums | 1e+07 | collapse | 0.0025360 | 1.000 | FALSE |
| matrix_colMeans | 1e+07 | base | 0.0157300 | 3.083 | TRUE |
| matrix_colMeans | 1e+07 | Rfast | 0.0051030 | 1.000 | FALSE |
| matrix_colMeans | 1e+07 | collapse | 0.0095550 | 1.873 | FALSE |
| matrix_colVar | 1e+07 | base_apply | 0.0999100 | 5.476 | TRUE |
| matrix_colVar | 1e+07 | Rfast | 0.0182500 | 1.000 | FALSE |
| matrix_colVar | 1e+07 | collapse | 0.0378800 | 2.076 | FALSE |
| matrix_rowVar | 1e+07 | base_apply | 0.5208000 | 24.800 | TRUE |
| matrix_rowVar | 1e+07 | Rfast | 0.0210000 | 1.000 | FALSE |
| matrix_rowVar | 1e+07 | collapse_t | 0.0417200 | 1.987 | FALSE |
| matrix_colMedian | 1e+07 | base_apply | 0.2198000 | 2.673 | TRUE |
| matrix_colMedian | 1e+07 | Rfast | 0.0822300 | 1.000 | TRUE |
| matrix_colMedian | 1e+07 | collapse | 0.0846600 | 1.030 | TRUE |
| matrix_rowMedian | 1e+07 | base_apply | 2.6450000 | 23.700 | TRUE |
| matrix_rowMedian | 1e+07 | Rfast | 0.1116000 | 1.000 | FALSE |
| matrix_rowMedian | 1e+07 | collapse_t | 0.1901000 | 1.703 | FALSE |

## fastfns/b3_sortuniq.csv

Source: benchmark results `fastfns/b3_sortuniq.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| su_order_int | 1e+03 | base | 0.0000086 | 2.609 | TRUE |
| su_order_int | 1e+03 | base_radix | 0.0000082 | 2.491 | TRUE |
| su_order_int | 1e+03 | forder | 0.0000161 | 4.870 | TRUE |
| su_order_int | 1e+03 | collapse_radixorder | 0.0000033 | 1.000 | FALSE |
| su_order_int | 1e+03 | Rfast_Order | 0.0000311 | 9.435 | FALSE |
| su_order_int | 1e+03 | Rfast_Order_stable | 0.0000699 | 21.170 | TRUE |
| su_sort_int | 1e+03 | base | 0.0000160 | 3.505 | TRUE |
| su_sort_int | 1e+03 | base_radix | 0.0000164 | 3.613 | TRUE |
| su_sort_int | 1e+03 | DT_forder_idx | 0.0000172 | 3.770 | TRUE |
| su_sort_int | 1e+03 | collapse_idx | 0.0000046 | 1.000 | TRUE |
| su_sort_int | 1e+03 | Rfast_Sort | 0.0000072 | 1.590 | TRUE |
| su_sort_int | 1e+03 | kit_psort | 0.0000338 | 7.423 | TRUE |
| su_unique_int | 1e+03 | base | 0.0000062 | 3.565 | TRUE |
| su_unique_int | 1e+03 | collapse_funique | 0.0000017 | 1.000 | TRUE |
| su_unique_int | 1e+03 | kit_funique | 0.0000019 | 1.094 | TRUE |
| su_unique_int | 1e+03 | DT_unique | 0.0000724 | 41.580 | TRUE |
| su_unique_int | 1e+03 | Rfast_sort_unique_SORTED | 0.0000019 | 1.082 | FALSE |
| su_uniqueN_int | 1e+03 | base | 0.0000066 | 5.458 | TRUE |
| su_uniqueN_int | 1e+03 | DT_uniqueN | 0.0000086 | 7.085 | TRUE |
| su_uniqueN_int | 1e+03 | collapse_fnunique | 0.0000013 | 1.051 | TRUE |
| su_uniqueN_int | 1e+03 | kit_uniqLen | 0.0000012 | 1.000 | TRUE |
| su_duplicated_int | 1e+03 | base | 0.0000065 | 4.609 | TRUE |
| su_duplicated_int | 1e+03 | collapse_fduplicated | 0.0000015 | 1.058 | TRUE |
| su_duplicated_int | 1e+03 | kit_fduplicated | 0.0000014 | 1.000 | TRUE |
| su_match_int | 1e+03 | base | 0.0000033 | 2.338 | TRUE |
| su_match_int | 1e+03 | collapse_fmatch | 0.0000014 | 1.000 | TRUE |
| su_match_int | 1e+03 | Rfast_Match_NOT_dropin | 0.0000074 | 5.338 | FALSE |
| su_in_int | 1e+03 | base | 0.0000041 | 1.623 | TRUE |
| su_in_int | 1e+03 | collapse_fmatch_in | 0.0000025 | 1.000 | TRUE |
| su_count_int | 1e+03 | base_table | 0.0000504 | 19.520 | TRUE |
| su_count_int | 1e+03 | collapse_qtab | 0.0000116 | 4.508 | TRUE |
| su_count_int | 1e+03 | collapse_fcount | 0.0000125 | 4.849 | TRUE |
| su_count_int | 1e+03 | kit_countOccur | 0.0000026 | 1.000 | TRUE |
| su_count_int | 1e+03 | DT_N_by | 0.0002142 | 82.930 | TRUE |
| su_count_int | 1e+03 | Rfast_Table | 0.0000278 | 10.770 | TRUE |
| su_order_int | 1e+05 | base | 0.0002034 | 1.007 | TRUE |
| su_order_int | 1e+05 | base_radix | 0.0002019 | 1.000 | TRUE |
| su_order_int | 1e+05 | forder | 0.0005478 | 2.713 | TRUE |
| su_order_int | 1e+05 | collapse_radixorder | 0.0002049 | 1.015 | FALSE |
| su_order_int | 1e+05 | Rfast_Order | 0.0082430 | 40.820 | FALSE |
| su_order_int | 1e+05 | Rfast_Order_stable | 0.0139800 | 69.220 | TRUE |
| su_sort_int | 1e+05 | base | 0.0004052 | 1.183 | TRUE |
| su_sort_int | 1e+05 | base_radix | 0.0004008 | 1.170 | TRUE |
| su_sort_int | 1e+05 | DT_forder_idx | 0.0007038 | 2.055 | TRUE |
| su_sort_int | 1e+05 | collapse_idx | 0.0003425 | 1.000 | TRUE |
| su_sort_int | 1e+05 | Rfast_Sort | 0.0012930 | 3.777 | TRUE |
| su_sort_int | 1e+05 | kit_psort | 0.0004166 | 1.216 | TRUE |
| su_unique_int | 1e+05 | base | 0.0016650 | 12.730 | TRUE |
| su_unique_int | 1e+05 | collapse_funique | 0.0010330 | 7.900 | TRUE |
| su_unique_int | 1e+05 | kit_funique | 0.0009735 | 7.442 | TRUE |
| su_unique_int | 1e+05 | DT_unique | 0.0009388 | 7.177 | TRUE |
| su_unique_int | 1e+05 | Rfast_sort_unique_SORTED | 0.0001308 | 1.000 | FALSE |
| su_uniqueN_int | 1e+05 | base | 0.0016420 | 2.969 | TRUE |
| su_uniqueN_int | 1e+05 | DT_uniqueN | 0.0005531 | 1.000 | TRUE |
| su_uniqueN_int | 1e+05 | collapse_fnunique | 0.0008788 | 1.589 | TRUE |
| su_uniqueN_int | 1e+05 | kit_uniqLen | 0.0009912 | 1.792 | TRUE |
| su_duplicated_int | 1e+05 | base | 0.0015890 | 1.723 | TRUE |
| su_duplicated_int | 1e+05 | collapse_fduplicated | 0.0009543 | 1.035 | TRUE |
| su_duplicated_int | 1e+05 | kit_fduplicated | 0.0009224 | 1.000 | TRUE |
| su_match_int | 1e+05 | base | 0.0013400 | 1.575 | TRUE |
| su_match_int | 1e+05 | collapse_fmatch | 0.0008503 | 1.000 | TRUE |
| su_match_int | 1e+05 | Rfast_Match_NOT_dropin | 0.0045090 | 5.302 | FALSE |
| su_in_int | 1e+05 | base | 0.0014210 | 1.488 | TRUE |
| su_in_int | 1e+05 | collapse_fmatch_in | 0.0009550 | 1.000 | TRUE |
| su_count_int | 1e+05 | base_table | 0.0046640 | 22.970 | TRUE |
| su_count_int | 1e+05 | collapse_qtab | 0.0004275 | 2.106 | TRUE |
| su_count_int | 1e+05 | collapse_fcount | 0.0002031 | 1.000 | TRUE |
| su_count_int | 1e+05 | kit_countOccur | 0.0011160 | 5.494 | TRUE |
| su_count_int | 1e+05 | DT_N_by | 0.0014110 | 6.949 | TRUE |
| su_count_int | 1e+05 | Rfast_Table | 0.0039110 | 19.260 | TRUE |
| su_order_int | 1e+07 | base | 0.0682600 | 1.000 | TRUE |
| su_order_int | 1e+07 | base_radix | 0.0685000 | 1.004 | TRUE |
| su_order_int | 1e+07 | forder | 0.2522000 | 3.694 | TRUE |
| su_order_int | 1e+07 | collapse_radixorder | 0.0975400 | 1.429 | FALSE |
| su_order_int | 1e+07 | Rfast_Order | 1.8380000 | 26.920 | FALSE |
| su_order_int | 1e+07 | Rfast_Order_stable | 1.9360000 | 28.360 | TRUE |
| su_sort_int | 1e+07 | base | 0.1572000 | 1.322 | TRUE |
| su_sort_int | 1e+07 | base_radix | 0.1570000 | 1.320 | TRUE |
| su_sort_int | 1e+07 | DT_forder_idx | 0.2999000 | 2.522 | TRUE |
| su_sort_int | 1e+07 | collapse_idx | 0.1189000 | 1.000 | TRUE |
| su_sort_int | 1e+07 | Rfast_Sort | 0.1769000 | 1.488 | TRUE |
| su_sort_int | 1e+07 | kit_psort | 0.1620000 | 1.363 | TRUE |
| su_unique_int | 1e+07 | base | 0.2587000 | 14.220 | TRUE |
| su_unique_int | 1e+07 | collapse_funique | 0.0783300 | 4.305 | TRUE |
| su_unique_int | 1e+07 | kit_funique | 0.0750100 | 4.123 | TRUE |
| su_unique_int | 1e+07 | DT_unique | 0.2761000 | 15.180 | TRUE |
| su_unique_int | 1e+07 | Rfast_sort_unique_SORTED | 0.0181900 | 1.000 | FALSE |
| su_uniqueN_int | 1e+07 | base | 0.2701000 | 4.250 | TRUE |
| su_uniqueN_int | 1e+07 | DT_uniqueN | 0.2648000 | 4.168 | TRUE |
| su_uniqueN_int | 1e+07 | collapse_fnunique | 0.0672600 | 1.059 | TRUE |
| su_uniqueN_int | 1e+07 | kit_uniqLen | 0.0635400 | 1.000 | TRUE |
| su_duplicated_int | 1e+07 | base | 0.2643000 | 3.790 | TRUE |
| su_duplicated_int | 1e+07 | collapse_fduplicated | 0.0697400 | 1.000 | TRUE |
| su_duplicated_int | 1e+07 | kit_fduplicated | 0.0710500 | 1.019 | TRUE |
| su_match_int | 1e+07 | base | 0.1126000 | 1.340 | TRUE |
| su_match_int | 1e+07 | collapse_fmatch | 0.0840700 | 1.000 | TRUE |
| su_match_int | 1e+07 | Rfast_Match_NOT_dropin | 0.9450000 | 11.240 | FALSE |
| su_in_int | 1e+07 | base | 0.1188000 | 1.276 | TRUE |
| su_in_int | 1e+07 | collapse_fmatch_in | 0.0931000 | 1.000 | TRUE |
| su_count_int | 1e+07 | base_table | 0.5854000 | 9.152 | TRUE |
| su_count_int | 1e+07 | collapse_qtab | 0.1119000 | 1.749 | TRUE |
| su_count_int | 1e+07 | collapse_fcount | 0.0639600 | 1.000 | TRUE |
| su_count_int | 1e+07 | kit_countOccur | 0.1316000 | 2.057 | TRUE |
| su_count_int | 1e+07 | DT_N_by | 0.4375000 | 6.841 | TRUE |
| su_count_int | 1e+07 | Rfast_Table | 1.0190000 | 15.930 | TRUE |
| su_order_dbl | 1e+03 | base | 0.0000177 | 1.552 | TRUE |
| su_order_dbl | 1e+03 | base_radix | 0.0000171 | 1.504 | TRUE |
| su_order_dbl | 1e+03 | forder | 0.0000807 | 7.083 | TRUE |
| su_order_dbl | 1e+03 | collapse_radixorder | 0.0000114 | 1.000 | FALSE |
| su_order_dbl | 1e+03 | Rfast_Order | 0.0000386 | 3.388 | FALSE |
| su_order_dbl | 1e+03 | Rfast_Order_stable | 0.0000721 | 6.329 | TRUE |
| su_sort_dbl | 1e+03 | base | 0.0000247 | 3.149 | TRUE |
| su_sort_dbl | 1e+03 | base_radix | 0.0000255 | 3.245 | TRUE |
| su_sort_dbl | 1e+03 | DT_forder_idx | 0.0000843 | 10.730 | TRUE |
| su_sort_dbl | 1e+03 | collapse_idx | 0.0000129 | 1.642 | TRUE |
| su_sort_dbl | 1e+03 | Rfast_Sort | 0.0000079 | 1.000 | TRUE |
| su_sort_dbl | 1e+03 | kit_psort | 0.0000426 | 5.426 | TRUE |
| su_unique_dbl | 1e+03 | base | 0.0000103 | 1.809 | TRUE |
| su_unique_dbl | 1e+03 | collapse_funique | 0.0000059 | 1.036 | TRUE |
| su_unique_dbl | 1e+03 | kit_funique | 0.0000057 | 1.000 | TRUE |
| su_unique_dbl | 1e+03 | DT_unique | 0.0001596 | 28.010 | TRUE |
| su_unique_dbl | 1e+03 | Rfast_sort_unique_SORTED | 0.0000089 | 1.558 | FALSE |
| su_uniqueN_dbl | 1e+03 | base | 0.0000090 | 5.176 | TRUE |
| su_uniqueN_dbl | 1e+03 | DT_uniqueN | 0.0000817 | 46.860 | TRUE |
| su_uniqueN_dbl | 1e+03 | collapse_fnunique | 0.0000017 | 1.000 | TRUE |
| su_uniqueN_dbl | 1e+03 | kit_uniqLen | 0.0000039 | 2.212 | TRUE |
| su_duplicated_dbl | 1e+03 | base | 0.0000101 | 2.325 | TRUE |
| su_duplicated_dbl | 1e+03 | collapse_fduplicated | 0.0000043 | 1.000 | TRUE |
| su_duplicated_dbl | 1e+03 | kit_fduplicated | 0.0000110 | 2.542 | TRUE |
| su_match_dbl | 1e+03 | base | 0.0000136 | 4.130 | TRUE |
| su_match_dbl | 1e+03 | collapse_fmatch | 0.0000033 | 1.000 | TRUE |
| su_match_dbl | 1e+03 | Rfast_Match_NOT_dropin | 0.0000092 | 2.789 | FALSE |
| su_in_dbl | 1e+03 | base | 0.0000145 | 3.179 | TRUE |
| su_in_dbl | 1e+03 | collapse_fmatch_in | 0.0000046 | 1.000 | TRUE |
| su_count_dbl | 1e+03 | base_table | 0.0005315 | 82.570 | TRUE |
| su_count_dbl | 1e+03 | collapse_qtab | 0.0000274 | 4.258 | TRUE |
| su_count_dbl | 1e+03 | collapse_fcount | 0.0000162 | 2.516 | TRUE |
| su_count_dbl | 1e+03 | kit_countOccur | 0.0000064 | 1.000 | TRUE |
| su_count_dbl | 1e+03 | DT_N_by | 0.0003055 | 47.450 | TRUE |
| su_count_dbl | 1e+03 | Rfast_Table | 0.0002152 | 33.430 | TRUE |
| su_order_dbl | 1e+05 | base | 0.0009477 | 1.028 | TRUE |
| su_order_dbl | 1e+05 | base_radix | 0.0009397 | 1.019 | TRUE |
| su_order_dbl | 1e+05 | forder | 0.0036500 | 3.959 | TRUE |
| su_order_dbl | 1e+05 | collapse_radixorder | 0.0009220 | 1.000 | FALSE |
| su_order_dbl | 1e+05 | Rfast_Order | 0.0070010 | 7.593 | FALSE |
| su_order_dbl | 1e+05 | Rfast_Order_stable | 0.0133700 | 14.500 | TRUE |
| su_sort_dbl | 1e+05 | base | 0.0011740 | 1.030 | TRUE |
| su_sort_dbl | 1e+05 | base_radix | 0.0011830 | 1.038 | TRUE |
| su_sort_dbl | 1e+05 | DT_forder_idx | 0.0039660 | 3.479 | TRUE |
| su_sort_dbl | 1e+05 | collapse_idx | 0.0011400 | 1.000 | TRUE |
| su_sort_dbl | 1e+05 | Rfast_Sort | 0.0012750 | 1.118 | TRUE |
| su_sort_dbl | 1e+05 | kit_psort | 0.0012510 | 1.097 | TRUE |
| su_unique_dbl | 1e+05 | base | 0.0007286 | 2.048 | TRUE |
| su_unique_dbl | 1e+05 | collapse_funique | 0.0003557 | 1.000 | FALSE |
| su_unique_dbl | 1e+05 | kit_funique | 0.0003738 | 1.051 | FALSE |
| su_unique_dbl | 1e+05 | DT_unique | 0.0042220 | 11.870 | TRUE |
| su_unique_dbl | 1e+05 | Rfast_sort_unique_SORTED | 0.0013160 | 3.699 | FALSE |
| su_uniqueN_dbl | 1e+05 | base | 0.0007891 | 5.026 | TRUE |
| su_uniqueN_dbl | 1e+05 | DT_uniqueN | 0.0038940 | 24.800 | TRUE |
| su_uniqueN_dbl | 1e+05 | collapse_fnunique | 0.0001570 | 1.000 | TRUE |
| su_uniqueN_dbl | 1e+05 | kit_uniqLen | 0.0003096 | 1.972 | FALSE |
| su_duplicated_dbl | 1e+05 | base | 0.0006830 | 2.161 | TRUE |
| su_duplicated_dbl | 1e+05 | collapse_fduplicated | 0.0003183 | 1.007 | FALSE |
| su_duplicated_dbl | 1e+05 | kit_fduplicated | 0.0003161 | 1.000 | FALSE |
| su_match_dbl | 1e+05 | base | 0.0010220 | 2.739 | TRUE |
| su_match_dbl | 1e+05 | collapse_fmatch | 0.0003733 | 1.000 | TRUE |
| su_match_dbl | 1e+05 | Rfast_Match_NOT_dropin | 0.0050870 | 13.630 | FALSE |
| su_in_dbl | 1e+05 | base | 0.0011050 | 2.428 | TRUE |
| su_in_dbl | 1e+05 | collapse_fmatch_in | 0.0004550 | 1.000 | TRUE |
| su_count_dbl | 1e+05 | base_table | 0.0279500 | 99.580 | TRUE |
| su_count_dbl | 1e+05 | collapse_qtab | 0.0013280 | 4.733 | FALSE |
| su_count_dbl | 1e+05 | collapse_fcount | 0.0002806 | 1.000 | TRUE |
| su_count_dbl | 1e+05 | kit_countOccur | 0.0004208 | 1.500 | FALSE |
| su_count_dbl | 1e+05 | DT_N_by | 0.0050410 | 17.960 | TRUE |
| su_count_dbl | 1e+05 | Rfast_Table | 0.0026640 | 9.492 | TRUE |
| su_order_dbl | 1e+07 | base | 0.2739000 | 1.009 | TRUE |
| su_order_dbl | 1e+07 | base_radix | 0.2841000 | 1.046 | TRUE |
| su_order_dbl | 1e+07 | forder | 0.3788000 | 1.395 | TRUE |
| su_order_dbl | 1e+07 | collapse_radixorder | 0.2716000 | 1.000 | FALSE |
| su_order_dbl | 1e+07 | Rfast_Order | 1.2610000 | 4.643 | FALSE |
| su_order_dbl | 1e+07 | Rfast_Order_stable | 1.5350000 | 5.654 | TRUE |
| su_sort_dbl | 1e+07 | base | 0.3715000 | 3.711 | TRUE |
| su_sort_dbl | 1e+07 | base_radix | 0.3785000 | 3.781 | TRUE |
| su_sort_dbl | 1e+07 | DT_forder_idx | 0.4255000 | 4.250 | TRUE |
| su_sort_dbl | 1e+07 | collapse_idx | 0.3278000 | 3.275 | TRUE |
| su_sort_dbl | 1e+07 | Rfast_Sort | 0.1001000 | 1.000 | TRUE |
| su_sort_dbl | 1e+07 | kit_psort | 0.3738000 | 3.734 | TRUE |
| su_unique_dbl | 1e+07 | base | 0.0815300 | 2.289 | TRUE |
| su_unique_dbl | 1e+07 | collapse_funique | 0.0367200 | 1.031 | FALSE |
| su_unique_dbl | 1e+07 | kit_funique | 0.0356300 | 1.000 | FALSE |
| su_unique_dbl | 1e+07 | DT_unique | 0.3364000 | 9.444 | TRUE |
| su_unique_dbl | 1e+07 | Rfast_sort_unique_SORTED | 0.1025000 | 2.877 | FALSE |
| su_uniqueN_dbl | 1e+07 | base | 0.0784900 | 4.350 | TRUE |
| su_uniqueN_dbl | 1e+07 | DT_uniqueN | 0.3551000 | 19.680 | TRUE |
| su_uniqueN_dbl | 1e+07 | collapse_fnunique | 0.0180400 | 1.000 | TRUE |
| su_uniqueN_dbl | 1e+07 | kit_uniqLen | 0.0328400 | 1.820 | FALSE |
| su_duplicated_dbl | 1e+07 | base | 0.0824200 | 2.535 | TRUE |
| su_duplicated_dbl | 1e+07 | collapse_fduplicated | 0.0325100 | 1.000 | FALSE |
| su_duplicated_dbl | 1e+07 | kit_fduplicated | 0.0325500 | 1.001 | FALSE |
| su_match_dbl | 1e+07 | base | 0.0411400 | 3.168 | TRUE |
| su_match_dbl | 1e+07 | collapse_fmatch | 0.0129800 | 1.000 | TRUE |
| su_match_dbl | 1e+07 | Rfast_Match_NOT_dropin | 0.7305000 | 56.260 | FALSE |
| su_in_dbl | 1e+07 | base | 0.0589100 | 1.969 | TRUE |
| su_in_dbl | 1e+07 | collapse_fmatch_in | 0.0299200 | 1.000 | TRUE |
| su_count_dbl | 1e+07 | base_table | 2.6230000 | 107.500 | TRUE |
| su_count_dbl | 1e+07 | collapse_qtab | 0.4072000 | 16.690 | FALSE |
| su_count_dbl | 1e+07 | collapse_fcount | 0.0244000 | 1.000 | TRUE |
| su_count_dbl | 1e+07 | kit_countOccur | 0.0359800 | 1.474 | FALSE |
| su_count_dbl | 1e+07 | DT_N_by | 0.4034000 | 16.530 | TRUE |
| su_count_dbl | 1e+07 | Rfast_Table | 0.0709500 | 2.907 | TRUE |
| su_order_chr | 1e+03 | base | 0.0007304 | 72.860 | TRUE |
| su_order_chr | 1e+03 | base_radix | 0.0000136 | 1.352 | FALSE |
| su_order_chr | 1e+03 | forder | 0.0000308 | 3.078 | FALSE |
| su_order_chr | 1e+03 | collapse_radixorder | 0.0000100 | 1.000 | FALSE |
| su_order_chr | 1e+03 | Rfast_Order | 0.0000761 | 7.595 | FALSE |
| su_order_chr | 1e+03 | Rfast_Order_stable | 0.0000827 | 8.249 | FALSE |
| su_sort_chr | 1e+03 | base | 0.0005668 | 41.150 | TRUE |
| su_sort_chr | 1e+03 | base_radix | 0.0000239 | 1.738 | FALSE |
| su_sort_chr | 1e+03 | DT_forder_idx | 0.0000360 | 2.612 | FALSE |
| su_sort_chr | 1e+03 | collapse_idx | 0.0000138 | 1.000 | FALSE |
| su_sort_chr | 1e+03 | Rfast_Sort | 0.0000531 | 3.854 | FALSE |
| su_sort_chr | 1e+03 | kit_psort | 0.0000149 | 1.085 | FALSE |
| su_unique_chr | 1e+03 | base | 0.0000088 | 4.685 | TRUE |
| su_unique_chr | 1e+03 | collapse_funique | 0.0000019 | 1.000 | TRUE |
| su_unique_chr | 1e+03 | kit_funique | 0.0000019 | 1.011 | TRUE |
| su_unique_chr | 1e+03 | DT_unique | 0.0000818 | 43.380 | TRUE |
| su_uniqueN_chr | 1e+03 | base | 0.0000086 | 7.518 | TRUE |
| su_uniqueN_chr | 1e+03 | DT_uniqueN | 0.0000229 | 19.930 | TRUE |
| su_uniqueN_chr | 1e+03 | collapse_fnunique | 0.0000013 | 1.125 | TRUE |
| su_uniqueN_chr | 1e+03 | kit_uniqLen | 0.0000011 | 1.000 | TRUE |
| su_duplicated_chr | 1e+03 | base | 0.0000082 | 5.542 | TRUE |
| su_duplicated_chr | 1e+03 | collapse_fduplicated | 0.0000015 | 1.000 | TRUE |
| su_duplicated_chr | 1e+03 | kit_fduplicated | 0.0000015 | 1.000 | TRUE |
| su_match_chr | 1e+03 | base | 0.0000074 | 4.415 | TRUE |
| su_match_chr | 1e+03 | collapse_fmatch | 0.0000017 | 1.000 | TRUE |
| su_match_chr | 1e+03 | DT_chmatch | 0.0000040 | 2.402 | TRUE |
| su_in_chr | 1e+03 | base | 0.0000084 | 3.000 | TRUE |
| su_in_chr | 1e+03 | collapse_fmatch_in | 0.0000028 | 1.000 | TRUE |
| su_in_chr | 1e+03 | DT_chin | 0.0000036 | 1.309 | TRUE |
| su_count_chr | 1e+03 | base_table | 0.0000959 | 43.710 | TRUE |
| su_count_chr | 1e+03 | collapse_qtab | 0.0000168 | 7.645 | TRUE |
| su_count_chr | 1e+03 | collapse_fcount | 0.0000133 | 6.084 | TRUE |
| su_count_chr | 1e+03 | kit_countOccur | 0.0000022 | 1.000 | TRUE |
| su_count_chr | 1e+03 | DT_N_by | 0.0002233 | 101.800 | TRUE |
| su_order_chr | 1e+05 | base | 0.1607000 | 163.700 | TRUE |
| su_order_chr | 1e+05 | base_radix | 0.0010110 | 1.030 | FALSE |
| su_order_chr | 1e+05 | forder | 0.0020440 | 2.083 | FALSE |
| su_order_chr | 1e+05 | collapse_radixorder | 0.0009813 | 1.000 | FALSE |
| su_order_chr | 1e+05 | Rfast_Order | 0.0059410 | 6.055 | FALSE |
| su_order_chr | 1e+05 | Rfast_Order_stable | 0.0072980 | 7.437 | FALSE |
| su_sort_chr | 1e+05 | base | 0.1389000 | 98.440 | TRUE |
| su_sort_chr | 1e+05 | base_radix | 0.0014820 | 1.050 | FALSE |
| su_sort_chr | 1e+05 | DT_forder_idx | 0.0024620 | 1.744 | FALSE |
| su_sort_chr | 1e+05 | collapse_idx | 0.0014110 | 1.000 | FALSE |
| su_sort_chr | 1e+05 | Rfast_Sort | 0.0114100 | 8.082 | FALSE |
| su_sort_chr | 1e+05 | kit_psort | 0.0014890 | 1.055 | FALSE |
| su_unique_chr | 1e+05 | base | 0.0008197 | 4.691 | TRUE |
| su_unique_chr | 1e+05 | collapse_funique | 0.0001936 | 1.108 | TRUE |
| su_unique_chr | 1e+05 | kit_funique | 0.0001747 | 1.000 | TRUE |
| su_unique_chr | 1e+05 | DT_unique | 0.0019190 | 10.980 | TRUE |
| su_uniqueN_chr | 1e+05 | base | 0.0008363 | 7.113 | TRUE |
| su_uniqueN_chr | 1e+05 | DT_uniqueN | 0.0021710 | 18.470 | TRUE |
| su_uniqueN_chr | 1e+05 | collapse_fnunique | 0.0001176 | 1.000 | TRUE |
| su_uniqueN_chr | 1e+05 | kit_uniqLen | 0.0001261 | 1.072 | TRUE |
| su_duplicated_chr | 1e+05 | base | 0.0007290 | 5.863 | TRUE |
| su_duplicated_chr | 1e+05 | collapse_fduplicated | 0.0001283 | 1.032 | TRUE |
| su_duplicated_chr | 1e+05 | kit_fduplicated | 0.0001243 | 1.000 | TRUE |
| su_match_chr | 1e+05 | base | 0.0009682 | 6.124 | TRUE |
| su_match_chr | 1e+05 | collapse_fmatch | 0.0001581 | 1.000 | TRUE |
| su_match_chr | 1e+05 | DT_chmatch | 0.0006188 | 3.914 | TRUE |
| su_in_chr | 1e+05 | base | 0.0010320 | 4.572 | TRUE |
| su_in_chr | 1e+05 | collapse_fmatch_in | 0.0002258 | 1.000 | TRUE |
| su_in_chr | 1e+05 | DT_chin | 0.0006114 | 2.708 | TRUE |
| su_count_chr | 1e+05 | base_table | 0.0142100 | 62.240 | TRUE |
| su_count_chr | 1e+05 | collapse_qtab | 0.0010860 | 4.758 | TRUE |
| su_count_chr | 1e+05 | collapse_fcount | 0.0002456 | 1.076 | TRUE |
| su_count_chr | 1e+05 | kit_countOccur | 0.0002283 | 1.000 | TRUE |
| su_count_chr | 1e+05 | DT_N_by | 0.0022860 | 10.010 | TRUE |
| su_order_chr | 2e+06 | base | 6.5650000 | 198.200 | TRUE |
| su_order_chr | 2e+06 | base_radix | 0.0331300 | 1.000 | FALSE |
| su_order_chr | 2e+06 | forder | 0.0851000 | 2.569 | FALSE |
| su_order_chr | 2e+06 | collapse_radixorder | 0.0334700 | 1.011 | FALSE |
| su_order_chr | 2e+06 | Rfast_Order | 0.1478000 | 4.462 | FALSE |
| su_order_chr | 2e+06 | Rfast_Order_stable | 0.1731000 | 5.224 | FALSE |
| su_sort_chr | 2e+06 | base | 4.7350000 | 76.590 | TRUE |
| su_sort_chr | 2e+06 | base_radix | 0.0618200 | 1.000 | FALSE |
| su_sort_chr | 2e+06 | DT_forder_idx | 0.1210000 | 1.958 | FALSE |
| su_sort_chr | 2e+06 | collapse_idx | 0.1077000 | 1.742 | FALSE |
| su_sort_chr | 2e+06 | Rfast_Sort | 0.3001000 | 4.855 | FALSE |
| su_sort_chr | 2e+06 | kit_psort | 0.0632800 | 1.024 | FALSE |
| su_unique_chr | 2e+06 | base | 0.0473100 | 3.213 | TRUE |
| su_unique_chr | 2e+06 | collapse_funique | 0.0150000 | 1.018 | TRUE |
| su_unique_chr | 2e+06 | kit_funique | 0.0147300 | 1.000 | TRUE |
| su_unique_chr | 2e+06 | DT_unique | 0.0769100 | 5.222 | TRUE |
| su_uniqueN_chr | 2e+06 | base | 0.0463400 | 1.885 | TRUE |
| su_uniqueN_chr | 2e+06 | DT_uniqueN | 0.1070000 | 4.353 | TRUE |
| su_uniqueN_chr | 2e+06 | collapse_fnunique | 0.0245900 | 1.000 | TRUE |
| su_uniqueN_chr | 2e+06 | kit_uniqLen | 0.0270900 | 1.102 | TRUE |
| su_duplicated_chr | 2e+06 | base | 0.0320300 | 6.035 | TRUE |
| su_duplicated_chr | 2e+06 | collapse_fduplicated | 0.0053080 | 1.000 | TRUE |
| su_duplicated_chr | 2e+06 | kit_fduplicated | 0.0054940 | 1.035 | TRUE |
| su_match_chr | 2e+06 | base | 0.0525400 | 3.003 | TRUE |
| su_match_chr | 2e+06 | collapse_fmatch | 0.0174900 | 1.000 | TRUE |
| su_match_chr | 2e+06 | DT_chmatch | 0.0221500 | 1.266 | TRUE |
| su_in_chr | 2e+06 | base | 0.0783100 | 3.992 | TRUE |
| su_in_chr | 2e+06 | collapse_fmatch_in | 0.0196200 | 1.000 | TRUE |
| su_in_chr | 2e+06 | DT_chin | 0.0246600 | 1.257 | TRUE |
| su_count_chr | 2e+06 | base_table | 0.5900000 | 51.320 | TRUE |
| su_count_chr | 2e+06 | collapse_qtab | 0.0380300 | 3.309 | TRUE |
| su_count_chr | 2e+06 | collapse_fcount | 0.0115000 | 1.000 | TRUE |
| su_count_chr | 2e+06 | kit_countOccur | 0.0140700 | 1.224 | TRUE |
| su_count_chr | 2e+06 | DT_N_by | 0.0972200 | 8.457 | TRUE |

## fastfns/b4_ifelse_lag.csv

Source: benchmark results `fastfns/b4_ifelse_lag.csv` (Darwin arm64, 12 cores, R 4.6.2/4.6.1; run 2026-11-03, 2026-12-20; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| ifelse2 | 1e+07 | base_ifelse | 0.1519000 | 12.950 | TRUE |
| ifelse2 | 1e+07 | dplyr_if_else | 0.0155500 | 1.326 | TRUE |
| ifelse2 | 1e+07 | DT_fifelse | 0.0162700 | 1.387 | TRUE |
| ifelse2 | 1e+07 | kit_iif | 0.0117200 | 1.000 | TRUE |
| case3 | 1e+07 | base_nested | 0.4592000 | 5.687 | TRUE |
| case3 | 1e+07 | dplyr_case_when | 0.1185000 | 1.467 | TRUE |
| case3 | 1e+07 | DT_fcase | 0.1151000 | 1.426 | TRUE |
| case3 | 1e+07 | kit_nif | 0.0807400 | 1.000 | TRUE |
| lag_ungrouped | 1e+07 | base | 0.0213100 | 11.980 | TRUE |
| lag_ungrouped | 1e+07 | dplyr_lag | 0.0127900 | 7.193 | TRUE |
| lag_ungrouped | 1e+07 | DT_shift | 0.0017780 | 1.000 | TRUE |
| lag_ungrouped | 1e+07 | collapse_flag | 0.0060580 | 3.406 | TRUE |
| lag_grouped | 1e+07 | dplyr | 1.8050000 | 73.540 | TRUE |
| lag_grouped | 1e+07 | DT | 0.1453000 | 5.923 | TRUE |
| lag_grouped | 1e+07 | collapse_flag | 0.0245400 | 1.000 | TRUE |
| lag_grouped | 1e+07 | base_ave | 1.7040000 | 69.450 | TRUE |
| cumsum_grouped | 1e+07 | base_ave_cumsum | 1.7250000 | 41.970 | TRUE |
| cumsum_grouped | 1e+07 | dplyr | 0.5251000 | 12.780 | TRUE |
| cumsum_grouped | 1e+07 | DT | 0.1236000 | 3.008 | TRUE |
| cumsum_grouped | 1e+07 | collapse_fcumsum | 0.0411000 | 1.000 | TRUE |
| ifelse2 | 1e+03 | base_ifelse | 0.0000163 | 4.072 | TRUE |
| ifelse2 | 1e+03 | dplyr_if_else | 0.0000049 | 1.220 | TRUE |
| ifelse2 | 1e+03 | DT_fifelse | 0.0000040 | 1.000 | TRUE |
| ifelse2 | 1e+03 | kit_iif | 0.0000040 | 1.010 | TRUE |
| case3 | 1e+03 | base_nested | 0.0000473 | 4.929 | TRUE |
| case3 | 1e+03 | dplyr_case_when | 0.0000474 | 4.940 | TRUE |
| case3 | 1e+03 | DT_fcase | 0.0000168 | 1.746 | TRUE |
| case3 | 1e+03 | kit_nif | 0.0000096 | 1.000 | TRUE |
| lag_ungrouped | 1e+03 | base | 0.0000035 | 1.000 | TRUE |
| lag_ungrouped | 1e+03 | dplyr_lag | 0.0000141 | 4.071 | TRUE |
| lag_ungrouped | 1e+03 | DT_shift | 0.0000054 | 1.568 | TRUE |
| lag_ungrouped | 1e+03 | collapse_flag | 0.0000035 | 1.024 | TRUE |
| lag_grouped | 1e+03 | dplyr | 0.0005772 | 92.620 | TRUE |
| lag_grouped | 1e+03 | DT | 0.0002242 | 35.970 | TRUE |
| lag_grouped | 1e+03 | collapse_flag | 0.0000062 | 1.000 | TRUE |
| lag_grouped | 1e+03 | base_ave | 0.0001225 | 19.660 | TRUE |
| cumsum_grouped | 1e+03 | base_ave_cumsum | 0.0001097 | 14.950 | TRUE |
| cumsum_grouped | 1e+03 | dplyr | 0.0004395 | 59.890 | TRUE |
| cumsum_grouped | 1e+03 | DT | 0.0001921 | 26.180 | TRUE |
| cumsum_grouped | 1e+03 | collapse_fcumsum | 0.0000073 | 1.000 | TRUE |
| ifelse2 | 1e+05 | base_ifelse | 0.0014560 | 7.666 | TRUE |
| ifelse2 | 1e+05 | dplyr_if_else | 0.0002084 | 1.097 | TRUE |
| ifelse2 | 1e+05 | DT_fifelse | 0.0002509 | 1.321 | TRUE |
| ifelse2 | 1e+05 | kit_iif | 0.0001899 | 1.000 | TRUE |
| case3 | 1e+05 | base_nested | 0.0045530 | 6.546 | TRUE |
| case3 | 1e+05 | dplyr_case_when | 0.0012140 | 1.745 | TRUE |
| case3 | 1e+05 | DT_fcase | 0.0011530 | 1.658 | TRUE |
| case3 | 1e+05 | kit_nif | 0.0006955 | 1.000 | TRUE |
| lag_ungrouped | 1e+05 | base | 0.0002535 | 13.300 | TRUE |
| lag_ungrouped | 1e+05 | dplyr_lag | 0.0001533 | 8.041 | TRUE |
| lag_ungrouped | 1e+05 | DT_shift | 0.0000191 | 1.000 | TRUE |
| lag_ungrouped | 1e+05 | collapse_flag | 0.0000626 | 3.286 | TRUE |
| lag_grouped | 1e+05 | dplyr | 0.0141200 | 68.050 | TRUE |
| lag_grouped | 1e+05 | DT | 0.0015070 | 7.262 | TRUE |
| lag_grouped | 1e+05 | collapse_flag | 0.0002075 | 1.000 | TRUE |
| lag_grouped | 1e+05 | base_ave | 0.0070810 | 34.120 | TRUE |
| cumsum_grouped | 1e+05 | base_ave_cumsum | 0.0067900 | 15.410 | TRUE |
| cumsum_grouped | 1e+05 | dplyr | 0.0029110 | 6.606 | TRUE |
| cumsum_grouped | 1e+05 | DT | 0.0014330 | 3.252 | TRUE |
| cumsum_grouped | 1e+05 | collapse_fcumsum | 0.0004406 | 1.000 | TRUE |
| ifelse2 | 2e+06 | base_ifelse | 0.0322400 | 13.420 | TRUE |
| ifelse2 | 2e+06 | dplyr_if_else | 0.0024340 | 1.013 | TRUE |
| ifelse2 | 2e+06 | DT_fifelse | 0.0033080 | 1.377 | TRUE |
| ifelse2 | 2e+06 | kit_iif | 0.0024020 | 1.000 | TRUE |
| case3 | 2e+06 | base_nested | 0.0932900 | 5.923 | TRUE |
| case3 | 2e+06 | dplyr_case_when | 0.0243700 | 1.547 | TRUE |
| case3 | 2e+06 | DT_fcase | 0.0261000 | 1.657 | TRUE |
| case3 | 2e+06 | kit_nif | 0.0157500 | 1.000 | TRUE |
| lag_ungrouped | 2e+06 | base | 0.0043000 | 12.030 | TRUE |
| lag_ungrouped | 2e+06 | dplyr_lag | 0.0026240 | 7.338 | TRUE |
| lag_ungrouped | 2e+06 | DT_shift | 0.0003575 | 1.000 | TRUE |
| lag_ungrouped | 2e+06 | collapse_flag | 0.0010600 | 2.965 | TRUE |
| lag_grouped | 2e+06 | dplyr | 0.3351000 | 66.940 | TRUE |
| lag_grouped | 2e+06 | DT | 0.0370600 | 7.403 | TRUE |
| lag_grouped | 2e+06 | collapse_flag | 0.0050060 | 1.000 | TRUE |
| lag_grouped | 2e+06 | base_ave | 0.2130000 | 42.540 | TRUE |
| cumsum_grouped | 2e+06 | base_ave_cumsum | 0.1992000 | 23.680 | TRUE |
| cumsum_grouped | 2e+06 | dplyr | 0.0625500 | 7.434 | TRUE |
| cumsum_grouped | 2e+06 | DT | 0.0303500 | 3.607 | TRUE |
| cumsum_grouped | 2e+06 | collapse_fcumsum | 0.0084140 | 1.000 | TRUE |

## fastfns/b4_join_rowcount.csv

Source: benchmark results `fastfns/b4_join_rowcount.csv` (run NA; CI platforms: ).

| task | n | dplyr | DT_default | DT_allow_cartesian | collapse_default | collapse_multiple_TRUE | x_rows |
|:---|:---|:---|:---|:---|:---|:---|:---|
| join_dupkeys_rowcount | 1000 | 1922 | ERROR allow.cartesian | 1922 | 1000 | 1922 | 1000 |
| join_dupkeys_rowcount | 1e+05 | 109000 | ERROR allow.cartesian | 109000 | 1e+05 | 109000 | 1e+05 |
| join_dupkeys_rowcount | 2e+06 | 2009000 | ERROR allow.cartesian | 2009000 | 2e+06 | 2009000 | 2e+06 |

## fastfns/b4_join.csv

Source: benchmark results `fastfns/b4_join.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-20; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| join_left_m1 | 1e+03 | dplyr | 0.0004593 | 36.310 | TRUE |
| join_left_m1 | 1e+03 | DT | 0.0002550 | 20.160 | FALSE |
| join_left_m1 | 1e+03 | collapse | 0.0000126 | 1.000 | TRUE |
| join_left_m1 | 1e+03 | base_merge | 0.0004116 | 32.540 | TRUE |
| join_left_dupkeys | 1e+03 | dplyr | 0.0048080 | 204.300 | TRUE |
| join_left_dupkeys | 1e+03 | DT | 0.0002639 | 11.210 | FALSE |
| join_left_dupkeys | 1e+03 | collapse_multiple_TRUE | 0.0000235 | 1.000 | TRUE |
| join_left_m1 | 1e+05 | dplyr | 0.0041290 | 16.040 | TRUE |
| join_left_m1 | 1e+05 | DT | 0.0032010 | 12.430 | FALSE |
| join_left_m1 | 1e+05 | collapse | 0.0002574 | 1.000 | TRUE |
| join_left_m1 | 1e+05 | base_merge | 0.0762500 | 296.200 | TRUE |
| join_left_dupkeys | 1e+05 | dplyr | 0.0078180 | 8.662 | TRUE |
| join_left_dupkeys | 1e+05 | DT | 0.0029460 | 3.264 | FALSE |
| join_left_dupkeys | 1e+05 | collapse_multiple_TRUE | 0.0009026 | 1.000 | TRUE |
| join_left_m1 | 2e+06 | dplyr | 0.2003000 | 7.332 | TRUE |
| join_left_m1 | 2e+06 | DT | 0.1277000 | 4.676 | FALSE |
| join_left_m1 | 2e+06 | collapse | 0.0273100 | 1.000 | TRUE |
| join_left_m1 | 2e+06 | base_merge | 2.4950000 | 91.330 | TRUE |
| join_left_dupkeys | 2e+06 | dplyr | 0.0732100 | 5.538 | TRUE |
| join_left_dupkeys | 2e+06 | DT | 0.0420600 | 3.182 | FALSE |
| join_left_dupkeys | 2e+06 | collapse_multiple_TRUE | 0.0132200 | 1.000 | TRUE |

## fastfns/b6_envworkers.csv

Source: benchmark results `fastfns/b6_envworkers.csv` (run 2026-11-03; CI platforms: 2026-12-23).

| engine | condition | OMP | RDT | MYVAR | dt_threads | dt_after_setDTthreads1 | run_date | parent_default_dt_threads |
|:---|:---|:---|:---|:---|---:|---:|:---|---:|
| mirai | none | \<unset\> | \<unset\> | \<unset\> | 6 | 1 | 2026-11-03 | 6 |
| crew | none | \<unset\> | \<unset\> | \<unset\> | 6 | 1 | 2026-11-03 | 6 |
| mirai | RDT1_only | \<unset\> | 1 | \<unset\> | 1 | 1 | 2026-11-03 | 6 |
| crew | RDT1_only | \<unset\> | 1 | \<unset\> | 1 | 1 | 2026-11-03 | 6 |
| mirai | OMP1_only | 1 | \<unset\> | \<unset\> | 1 | 1 | 2026-11-03 | 6 |
| crew | OMP1_only | 1 | \<unset\> | \<unset\> | 1 | 1 | 2026-11-03 | 6 |
| mirai | both_1_plus_MYVAR | 1 | 1 | hello | 1 | 1 | 2026-11-03 | 6 |
| crew | both_1_plus_MYVAR | 1 | 1 | hello | 1 | 1 | 2026-11-03 | 6 |
| crew | env set after worker already running (same worker reused) | \<unset\> | \<unset\> | \<unset\> | 1 | 1 | 2026-11-03 | 6 |

## fastfns/b6_identity.csv

Source: benchmark results `fastfns/b6_identity.csv` (run NA; CI platforms: ).

| id | section | claim | result | detail |
|:---|:---|:---|:---|:---|
| b_fmean | 6b | fmean(x) identical to mean(x), 20 seeds of rnorm(1e6) | 0/20 identical; all.equal 20/20 | max abs diff 9.01e-17 |
| b_fsum | 6b | fsum(x) identical to sum(x), 20 seeds | 0/20 identical |  |
| b_fmean_small | 6b | fmean vs mean on x=1:10+0.1 | FALSE |  |
| grp_sum_collapse | 1 | grouped sum: collapse vs base tapply (1e6 rows, 1e3 groups) | identical=1 all.equal=1 | max abs diff 0 |
| grp_sum_data.table | 1 | grouped sum: data.table vs base tapply (1e6 rows, 1e3 groups) | identical=1 all.equal=1 | max abs diff 0 |
| grp_sum_Rfast | 1 | grouped sum: Rfast vs base tapply (1e6 rows, 1e3 groups) | identical=1 all.equal=1 | max abs diff 0 |
| grp_mean_collapse | 1 | grouped mean: collapse vs base tapply (1e6 rows, 1e3 groups) | identical=0 all.equal=1 | max abs diff 2.64e-16 |
| grp_mean_data.table | 1 | grouped mean: data.table vs base tapply (1e6 rows, 1e3 groups) | identical=0 all.equal=1 | max abs diff 2.64e-16 |
| grp_mean_Rfast | 1 | grouped mean: Rfast vs base tapply (1e6 rows, 1e3 groups) | identical=0 all.equal=1 | max abs diff 1.3e-16 |
| grp_median_collapse | 1 | grouped median: collapse vs base tapply (1e6 rows, 1e3 groups) | identical=1 all.equal=1 | max abs diff 0 |
| grp_median_data.table | 1 | grouped median: data.table vs base tapply (1e6 rows, 1e3 groups) | identical=1 all.equal=1 | max abs diff 0 |
| grp_median_Rfast | 1 | grouped median: Rfast vs base tapply (1e6 rows, 1e3 groups) | identical=1 all.equal=1 | max abs diff 0 |
| grp_q90_collapse | 1 | grouped q90: collapse vs base tapply (1e6 rows, 1e3 groups) | identical=0 all.equal=1 | max abs diff 2.22e-16 |
| grp_q90_data.table | 1 | grouped q90: data.table vs base tapply (1e6 rows, 1e3 groups) | identical=1 all.equal=1 | max abs diff 0 |
| mat_colMeans_collapse | 2 | colMeans: collapse vs base | identical=FALSE all.equal=TRUE | attributes: base names=FALSE; fast names=FALSE |
| mat_colMeans_Rfast | 2 | colMeans: Rfast vs base | identical=FALSE all.equal=TRUE | attributes: base names=FALSE; fast names=FALSE |
| mat_colSums_collapse | 2 | colSums: collapse vs base | identical=FALSE all.equal=TRUE | attributes: base names=FALSE; fast names=FALSE |
| mat_colSums_Rfast | 2 | colSums: Rfast vs base | identical=FALSE all.equal=TRUE | attributes: base names=FALSE; fast names=FALSE |
| mat_colVar_collapse | 2 | colVar: collapse vs base | identical=FALSE all.equal=TRUE | attributes: base names=FALSE; fast names=FALSE |
| mat_colVar_Rfast | 2 | colVar: Rfast vs base | identical=FALSE all.equal=TRUE | attributes: base names=FALSE; fast names=FALSE |
| join_dt_cols | 4 | left join DT yd\[xd,on=\] column order vs dplyr | k,b,a | dplyr: k,a,b |
| join_dt_rows | 4 | DT join after reordering columns equals dplyr (row order kept) | TRUE |  |
| join_collapse_equal | 4 | collapse::join identical to dplyr left_join (unique y key) | TRUE |  |
| na_fsum | pitfall | fsum(c(NA,NA)) vs sum | fsum=NA sum=NA |  |
| na_fsum_na_rm | pitfall | fsum(c(NA,1)) / mean | fsum=1 sum=NA fmean=1 mean=NA |  |
| na_allNA_group | pitfall | all-NA group mean: base tapply vs fmean vs dplyr(na.rm=TRUE) | tapply(na.rm)=NaN,1.5 fmean=NA,1.5 dplyr=NaN,1.5 |  |
| na_fcumsum | pitfall | fcumsum(c(1,NA,3)) vs cumsum | fcumsum=1,NA,4 cumsum=1,NA,NA |  |
| int_overflow | pitfall | grouped fsum integer overflow | Integer overflow in one or more groups. Integers in R are bounded between 2,147,483,647 and -2,147,483,647. The sum within each group should be in that range. | base tapply: NA with warning |
| kit_iif_types | 5 | kit::iif(c(TRUE,FALSE), 1L, 2) type mix | ERROR: 'yes' is of type integer but 'no' is of type double. Please make sure that both arguments have the same type. | fifelse: |
| fifelse_types | 5 | fifelse(c(TRUE,FALSE), 1L, 2) | numeric |  |
| ifelse_date | 5 | base ifelse drops Date class; fifelse keeps | base=numeric fifelse=Date |  |
| rfast_rng | 6c | Rfast::Rnorm after set.seed(1) vs stats::rnorm | identical to rnorm: FALSE; reproducible under set.seed: FALSE; Rnorm(seed=1) == set.seed-run: FALSE | rnorm: -0.626 0.184 -0.836 1.595 0.33 \| Rnorm: -1.068 0.289 0.99 -0.512 -0.921 |
| rfast_shuffle | 6c | Rfast::colShuffle after set.seed(1) vs sample(10) | identical: FALSE |  |
| rfast_rng_seed_sensitive | 6c | Rfast::Rnorm responds to set.seed (different seeds differ) | TRUE |  |
| mask_before | 7 | dplyr summarise(sum(x), mean(x), .by=g) with NA | sum=NA,7 mean=NA,3.5 |  |
| mask_after_all | 7 | same after set_collapse(mask='all') (dplyr verb unchanged, sum-\>fsum) | sum=8,8,8,8 mean=2.66666666666667,2.66666666666667,2.66666666666667,2.66666666666667 | na.rm=TRUE default now applies silently |
| mask_order | 7 | group order: dplyr .by (first appearance) before/after mask |  | base tapply order: a,b,c |
| mask_fsum_default_sort | 7 | collapse::fsum(x, g) group order default | a,b,c | sort=TRUE default; dplyr .by keeps appearance order |

## fastfns/b6_threads_linux.csv

Source: benchmark results `fastfns/b6_threads_linux.csv` (Linux aarch64, 12 cores, R 4.6.2; run 2026-11-03; not run on the CI platforms).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| DT_groupby_sum | 1e+07 | threads_1 | 0.0825100 | 2.554 | TRUE |
| DT_groupby_sum | 1e+07 | threads_2 | 0.0526700 | 1.630 | TRUE |
| DT_groupby_sum | 1e+07 | threads_4 | 0.0374900 | 1.160 | TRUE |
| DT_groupby_sum | 1e+07 | threads_6 | 0.0323100 | 1.000 | TRUE |
| DT_forder_dbl | 1e+07 | threads_1 | 0.5647000 | 1.815 | TRUE |
| DT_forder_dbl | 1e+07 | threads_2 | 0.4125000 | 1.326 | TRUE |
| DT_forder_dbl | 1e+07 | threads_4 | 0.3550000 | 1.141 | TRUE |
| DT_forder_dbl | 1e+07 | threads_6 | 0.3111000 | 1.000 | TRUE |
| DT_forder_int | 1e+07 | threads_1 | 0.2735000 | 4.867 | TRUE |
| DT_forder_int | 1e+07 | threads_2 | 0.1465000 | 2.607 | TRUE |
| DT_forder_int | 1e+07 | threads_4 | 0.0786700 | 1.400 | TRUE |
| DT_forder_int | 1e+07 | threads_6 | 0.0561900 | 1.000 | TRUE |
| DT_uniqueN_int | 1e+07 | threads_1 | 0.2831000 | 4.864 | TRUE |
| DT_uniqueN_int | 1e+07 | threads_2 | 0.1483000 | 2.548 | TRUE |
| DT_uniqueN_int | 1e+07 | threads_4 | 0.0804700 | 1.383 | TRUE |
| DT_uniqueN_int | 1e+07 | threads_6 | 0.0582000 | 1.000 | TRUE |
| collapse_fsum_matrix_cols | 1e+07 | threads_1 | 0.0019180 | 3.135 | TRUE |
| collapse_fsum_matrix_cols | 1e+07 | threads_2 | 0.0009797 | 1.602 | TRUE |
| collapse_fsum_matrix_cols | 1e+07 | threads_4 | 0.0006117 | 1.000 | TRUE |
| collapse_fsum_matrix_cols | 1e+07 | threads_6 | 0.0006122 | 1.001 | TRUE |
| collapse_fsum_grouped_vec | 1e+07 | threads_1 | 0.0227900 | 1.009 | TRUE |
| collapse_fsum_grouped_vec | 1e+07 | threads_2 | 0.0226100 | 1.001 | TRUE |
| collapse_fsum_grouped_vec | 1e+07 | threads_4 | 0.0226100 | 1.001 | TRUE |
| collapse_fsum_grouped_vec | 1e+07 | threads_6 | 0.0225800 | 1.000 | TRUE |
| collapse_fmedian_grouped | 1e+07 | threads_1 | 0.2119000 | 1.982 | TRUE |
| collapse_fmedian_grouped | 1e+07 | threads_2 | 0.1445000 | 1.352 | TRUE |
| collapse_fmedian_grouped | 1e+07 | threads_4 | 0.1202000 | 1.124 | TRUE |
| collapse_fmedian_grouped | 1e+07 | threads_6 | 0.1069000 | 1.000 | TRUE |
| collapse_fnth90_grouped | 1e+07 | threads_1 | 0.1913000 | 1.838 | TRUE |
| collapse_fnth90_grouped | 1e+07 | threads_2 | 0.1404000 | 1.348 | TRUE |
| collapse_fnth90_grouped | 1e+07 | threads_4 | 0.1144000 | 1.099 | TRUE |
| collapse_fnth90_grouped | 1e+07 | threads_6 | 0.1041000 | 1.000 | TRUE |
| kit_iif | 1e+07 | threads_1 | 0.0294300 | 5.663 | TRUE |
| kit_iif | 1e+07 | threads_2 | 0.0149700 | 2.880 | TRUE |
| kit_iif | 1e+07 | threads_4 | 0.0076530 | 1.473 | TRUE |
| kit_iif | 1e+07 | threads_6 | 0.0051960 | 1.000 | TRUE |
| kit_psort_dbl | 1e+07 | threads_1 | 0.4803000 | 1.015 | TRUE |
| kit_psort_dbl | 1e+07 | threads_2 | 0.4859000 | 1.027 | TRUE |
| kit_psort_dbl | 1e+07 | threads_4 | 0.4945000 | 1.045 | TRUE |
| kit_psort_dbl | 1e+07 | threads_6 | 0.4732000 | 1.000 | TRUE |
| Rfast_colMedians | 1e+07 | threads_1 | 0.0729500 | 5.300 | TRUE |
| Rfast_colMedians | 1e+07 | threads_2 | 0.0372100 | 2.703 | TRUE |
| Rfast_colMedians | 1e+07 | threads_4 | 0.0188200 | 1.367 | TRUE |
| Rfast_colMedians | 1e+07 | threads_6 | 0.0137600 | 1.000 | TRUE |
| Rfast_colVars | 1e+07 | threads_1 | 0.0112700 | 4.446 | TRUE |
| Rfast_colVars | 1e+07 | threads_2 | 0.0058200 | 2.296 | TRUE |
| Rfast_colVars | 1e+07 | threads_4 | 0.0033940 | 1.339 | TRUE |
| Rfast_colVars | 1e+07 | threads_6 | 0.0025340 | 1.000 | TRUE |
| qs2_save_dbl | 1e+07 | threads_1 | 0.0679300 | 2.249 | TRUE |
| qs2_save_dbl | 1e+07 | threads_2 | 0.0510100 | 1.689 | TRUE |
| qs2_save_dbl | 1e+07 | threads_4 | 0.0323000 | 1.070 | TRUE |
| qs2_save_dbl | 1e+07 | threads_6 | 0.0302000 | 1.000 | TRUE |
| qs2_read_dbl | 1e+07 | threads_1 | 0.0276700 | 3.277 | TRUE |
| qs2_read_dbl | 1e+07 | threads_2 | 0.0240000 | 2.843 | TRUE |
| qs2_read_dbl | 1e+07 | threads_4 | 0.0087690 | 1.039 | TRUE |
| qs2_read_dbl | 1e+07 | threads_6 | 0.0084440 | 1.000 | TRUE |

## fastfns/b6_threads.csv

Source: benchmark results `fastfns/b6_threads.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| DT_groupby_sum | 1e+07 | threads_1 | 0.0689900 | 2.212 | TRUE |
| DT_groupby_sum | 1e+07 | threads_2 | 0.0439100 | 1.408 | TRUE |
| DT_groupby_sum | 1e+07 | threads_4 | 0.0328000 | 1.051 | TRUE |
| DT_groupby_sum | 1e+07 | threads_8 | 0.0311900 | 1.000 | TRUE |
| DT_groupby_mean | 1e+07 | threads_1 | 0.0672100 | 2.146 | TRUE |
| DT_groupby_mean | 1e+07 | threads_2 | 0.0444800 | 1.421 | TRUE |
| DT_groupby_mean | 1e+07 | threads_4 | 0.0327100 | 1.045 | TRUE |
| DT_groupby_mean | 1e+07 | threads_8 | 0.0313100 | 1.000 | TRUE |
| DT_forder_dbl | 1e+07 | threads_1 | 0.5916000 | 1.729 | TRUE |
| DT_forder_dbl | 1e+07 | threads_2 | 0.4518000 | 1.320 | TRUE |
| DT_forder_dbl | 1e+07 | threads_4 | 0.3606000 | 1.054 | TRUE |
| DT_forder_dbl | 1e+07 | threads_8 | 0.3422000 | 1.000 | TRUE |
| DT_forder_int | 1e+07 | threads_1 | 0.2520000 | 4.624 | TRUE |
| DT_forder_int | 1e+07 | threads_2 | 0.1406000 | 2.580 | TRUE |
| DT_forder_int | 1e+07 | threads_4 | 0.0759600 | 1.394 | TRUE |
| DT_forder_int | 1e+07 | threads_8 | 0.0544900 | 1.000 | TRUE |
| DT_uniqueN_int | 1e+07 | threads_1 | 0.2634000 | 3.238 | TRUE |
| DT_uniqueN_int | 1e+07 | threads_2 | 0.1435000 | 1.764 | TRUE |
| DT_uniqueN_int | 1e+07 | threads_4 | 0.0813400 | 1.000 | TRUE |
| DT_uniqueN_int | 1e+07 | threads_8 | 0.0838600 | 1.031 | TRUE |
| collapse_fsum_matrix_cols | 1e+07 | threads_1 | 0.0023770 | 3.251 | TRUE |
| collapse_fsum_matrix_cols | 1e+07 | threads_2 | 0.0012280 | 1.679 | TRUE |
| collapse_fsum_matrix_cols | 1e+07 | threads_4 | 0.0007311 | 1.000 | TRUE |
| collapse_fsum_matrix_cols | 1e+07 | threads_8 | 0.0008283 | 1.133 | TRUE |
| collapse_fmean_matrix_cols | 1e+07 | threads_1 | 0.0033530 | 3.686 | TRUE |
| collapse_fmean_matrix_cols | 1e+07 | threads_2 | 0.0017170 | 1.887 | TRUE |
| collapse_fmean_matrix_cols | 1e+07 | threads_4 | 0.0009685 | 1.065 | TRUE |
| collapse_fmean_matrix_cols | 1e+07 | threads_8 | 0.0009095 | 1.000 | TRUE |
| collapse_fsum_grouped_vec | 1e+07 | threads_1 | 0.0124800 | 1.024 | TRUE |
| collapse_fsum_grouped_vec | 1e+07 | threads_2 | 0.0122800 | 1.007 | TRUE |
| collapse_fsum_grouped_vec | 1e+07 | threads_4 | 0.0122400 | 1.004 | TRUE |
| collapse_fsum_grouped_vec | 1e+07 | threads_8 | 0.0121900 | 1.000 | TRUE |
| collapse_fmedian_grouped | 1e+07 | threads_1 | 0.1610000 | 2.318 | TRUE |
| collapse_fmedian_grouped | 1e+07 | threads_2 | 0.1085000 | 1.562 | TRUE |
| collapse_fmedian_grouped | 1e+07 | threads_4 | 0.0791000 | 1.139 | TRUE |
| collapse_fmedian_grouped | 1e+07 | threads_8 | 0.0694400 | 1.000 | TRUE |
| collapse_fnth90_grouped | 1e+07 | threads_1 | 0.1492000 | 2.155 | TRUE |
| collapse_fnth90_grouped | 1e+07 | threads_2 | 0.1030000 | 1.488 | TRUE |
| collapse_fnth90_grouped | 1e+07 | threads_4 | 0.0766000 | 1.106 | TRUE |
| collapse_fnth90_grouped | 1e+07 | threads_8 | 0.0692500 | 1.000 | TRUE |
| collapse_fmedian_matrix_cols | 1e+07 | threads_1 | 0.0762800 | 5.983 | TRUE |
| collapse_fmedian_matrix_cols | 1e+07 | threads_2 | 0.0394800 | 3.097 | TRUE |
| collapse_fmedian_matrix_cols | 1e+07 | threads_4 | 0.0204600 | 1.605 | TRUE |
| collapse_fmedian_matrix_cols | 1e+07 | threads_8 | 0.0127500 | 1.000 | TRUE |
| kit_iif | 1e+07 | threads_1 | 0.0070670 | 2.063 | TRUE |
| kit_iif | 1e+07 | threads_2 | 0.0034800 | 1.016 | TRUE |
| kit_iif | 1e+07 | threads_4 | 0.0035300 | 1.031 | TRUE |
| kit_iif | 1e+07 | threads_8 | 0.0034250 | 1.000 | TRUE |
| kit_psort_dbl | 1e+07 | threads_1 | 0.2834000 | 1.013 | TRUE |
| kit_psort_dbl | 1e+07 | threads_2 | 0.2798000 | 1.000 | TRUE |
| kit_psort_dbl | 1e+07 | threads_4 | 0.2811000 | 1.004 | TRUE |
| kit_psort_dbl | 1e+07 | threads_8 | 0.2830000 | 1.011 | TRUE |
| Rfast_colMedians | 1e+07 | threads_1 | 0.0728900 | 6.524 | TRUE |
| Rfast_colMedians | 1e+07 | threads_2 | 0.0365500 | 3.272 | TRUE |
| Rfast_colMedians | 1e+07 | threads_4 | 0.0191400 | 1.713 | TRUE |
| Rfast_colMedians | 1e+07 | threads_8 | 0.0111700 | 1.000 | TRUE |
| Rfast_colVars | 1e+07 | threads_1 | 0.0119300 | 4.554 | TRUE |
| Rfast_colVars | 1e+07 | threads_2 | 0.0062500 | 2.385 | TRUE |
| Rfast_colVars | 1e+07 | threads_4 | 0.0033220 | 1.268 | TRUE |
| Rfast_colVars | 1e+07 | threads_8 | 0.0026200 | 1.000 | TRUE |
| Rfast_colsums | 1e+07 | threads_1 | 0.0037180 | 4.522 | TRUE |
| Rfast_colsums | 1e+07 | threads_2 | 0.0019090 | 2.322 | TRUE |
| Rfast_colsums | 1e+07 | threads_4 | 0.0010350 | 1.259 | TRUE |
| Rfast_colsums | 1e+07 | threads_8 | 0.0008222 | 1.000 | TRUE |

## mcmc/chains_diag.csv

Source: benchmark results `mcmc/chains_diag.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | seconds |
|:---|---:|:---|---:|
| Poisson GAM, 10,000 rows, mean count 3.5 | 10000 | gam.mh(), 4 chains | 13.570 |
| Poisson GAM, 10,000 rows, mean count 3.5 | 10000 | mgcv::rmvn() from coef() and vcov() | 0.013 |
| Poisson GAM, 10,000 rows, mean count 3.5 | 10000 | mgcv::rmvn() with vcov(unconditional = TRUE) | 0.012 |
| yes/no GAM, 200 rows, 22 of them yes | 200 | gam.mh(), 4 chains | 5.084 |
| yes/no GAM, 200 rows, 22 of them yes | 200 | mgcv::rmvn() from coef() and vcov() | 0.023 |
| yes/no GAM, 200 rows, 22 of them yes | 200 | mgcv::rmvn() with vcov(unconditional = TRUE) | 0.022 |

## mcmc/chains_errors.csv

Source: benchmark results `mcmc/chains_errors.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | seconds |
|:---|---:|:---|---:|
| error in a worker that was given a large object | 2e+05 | mirai::mirai_map(.args = ) | 1.367 |
| error in a worker that was given a large object | 2e+05 | mirai::mirai_map(), object passed by name | 0.001 |
| error in a worker that was given a large object | 2e+05 | mirai::mirai() | 0.003 |
| error in a worker that was given a large object | 4e+05 | mirai::mirai_map(.args = ) | 4.951 |
| error in a worker that was given a large object | 4e+05 | mirai::mirai_map(), object passed by name | 0.004 |
| error in a worker that was given a large object | 4e+05 | mirai::mirai() | 0.004 |

## mcmc/chains_linux.csv

Source: benchmark results `mcmc/chains_linux.csv` (Linux aarch64, 4 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | identical_to_ref |
|:---|---:|:---|:---|
| memory: 4 chains, Gaussian GAM, 300,000 rows | 3e+05 | gam.mh(), one chain after the other | TRUE |
| memory: 4 chains, Gaussian GAM, 300,000 rows | 3e+05 | 4 mirai workers, model sent | TRUE |
| memory: 4 chains, Gaussian GAM, 300,000 rows | 3e+05 | 4 mirai workers, model shared | TRUE |
| memory: 4 chains, Gaussian GAM, 300,000 rows | 3e+05 | 4 mirai workers, model and model matrix shared | TRUE |
| memory: 4 chains, Gaussian GAM, 300,000 rows | 3e+05 | 4 mirai workers, shared, model cut down to what gam.mh() reads | TRUE |
| memory: 4 chains, Gaussian GAM, 300,000 rows | 3e+05 | parallel::mclapply(), 4 forked processes | TRUE |
| memory: 4 chains, Gaussian GAM, 300,000 rows | 3e+05 | parallel::mclapply(), model matrix built and gc() before the fork | TRUE |

## mcmc/chains.csv

Source: benchmark results `mcmc/chains.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| 4 chains of 1,000 draws, Poisson GAM, 10,000 rows | 10000 | gam.mh(), one chain after the other | 7.215 | 3.649 | TRUE |
| 4 chains of 1,000 draws, Poisson GAM, 10,000 rows | 10000 | 4 mirai workers, model sent | 2.833 | 1.433 | TRUE |
| 4 chains of 1,000 draws, Poisson GAM, 10,000 rows | 10000 | 4 mirai workers, model shared | 2.780 | 1.406 | TRUE |
| 4 chains of 1,000 draws, Poisson GAM, 10,000 rows | 10000 | 4 mirai workers, model and model matrix shared | 2.721 | 1.376 | TRUE |
| 4 chains of 1,000 draws, Poisson GAM, 10,000 rows | 10000 | 4 mirai workers, shared, model cut down to what gam.mh() reads | 2.835 | 1.434 | TRUE |
| 4 chains of 1,000 draws, Poisson GAM, 10,000 rows | 10000 | parallel::mclapply(), 4 forked processes | 2.026 | 1.025 | TRUE |
| 4 chains of 1,000 draws, Poisson GAM, 10,000 rows | 10000 | parallel::mclapply(), model matrix built and gc() before the fork | 1.977 | 1.000 | TRUE |

## mcmc/pipeline.csv

Source: benchmark results `mcmc/pipeline.csv` (Linux aarch64, 4 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | wall_s | peak_rss_mb | pss_peak_mb | identical_to_ref |
|:---|---:|:---|---:|---:|---:|:---|
| 4 chains in a pipeline, Gaussian GAM, 300,000 rows | 3e+05 | one target, chains one after the other | 19.750 | 1009 | 979.3 | TRUE |
| 4 chains in a pipeline, Gaussian GAM, 300,000 rows | 3e+05 | one target, 4 processes inside, shared memory | 9.921 | 2875 | 2383.0 | TRUE |
| 4 chains in a pipeline, Gaussian GAM, 300,000 rows | 3e+05 | one branch per chain, model an ordinary target | 11.930 | 3583 | 3476.0 | TRUE |
| 4 chains in a pipeline, Gaussian GAM, 300,000 rows | 3e+05 | one branch per chain, model and matrix in a shared-memory target | 12.160 | 3340 | 2831.0 | TRUE |

## mcmc/stan.csv

Source: benchmark results `mcmc/stan.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | identical_to_ref |
|:---|---:|:---|:---|
| 8 schools | 8 | rstan | TRUE |
| 8 schools | 8 | cmdstanr (CmdStan) | TRUE |
| 8 schools | 8 | stanli | TRUE |
| hierarchical logistic regression, 5,000 rows, 50 groups | 5000 | rstan | TRUE |
| hierarchical logistic regression, 5,000 rows, 50 groups | 5000 | cmdstanr (CmdStan) | TRUE |
| hierarchical logistic regression, 5,000 rows, 50 groups | 5000 | stanli | TRUE |
| brms: y \~ x1 + x2 + x3 + (1 \| g), 5,000 rows | 5000 | brms::brm(backend = "rstan") | TRUE |
| brms: y \~ x1 + x2 + x3 + (1 \| g), 5,000 rows | 5000 | brms::brm(backend = "stanli") | TRUE |

## models/accuracy.csv

Source: benchmark results `models/accuracy.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | condition | rcond | max_error | outcome |
|:---|:---|:---|:---|:---|:---|:---|
| two similar columns, condition number 3 | 10000 | lm.fit() | 2.6 | 0.11 | 4.108e-15 | fitted |
| two similar columns, condition number 3 | 10000 | .lm.fit() | 2.6 | 0.11 | 4.108e-15 | fitted |
| two similar columns, condition number 3 | 10000 | chol() of crossprod(X) | 2.6 | 0.11 | 1.11e-14 | fitted |
| two similar columns, condition number 3 | 10000 | RcppEigen::fastLmPure(method = 0) | 2.6 | 0.11 | 1.11e-15 | fitted |
| two similar columns, condition number 3 | 10000 | RcppEigen::fastLmPure(method = 2) | 2.6 | 0.11 | 6.661e-16 | fitted |
| two similar columns, condition number 3 | 10000 | RcppArmadillo::fastLmPure() | 2.6 | 0.11 | 7.994e-15 | fitted |
| two similar columns, condition number 3 | 10000 | Rfast::lmfit() | 2.6 | 0.11 | 1.155e-14 | fitted |
| two similar columns, condition number 3 | 10000 | collapse::flm(method = "chol") | 2.6 | 0.11 | 1.11e-14 | fitted |
| two similar columns, condition number 3 | 10000 | fixest::feols.fit() | 2.6 | 0.11 | 1.11e-14 | fitted |
| two similar columns, condition number 3 | 10000 | glmnet::glmnet(lambda = 0) | 2.6 | 0.11 | 9.929e-08 | fitted |
| two similar columns, condition number 2,000 | 10000 | lm.fit() | 2000 | 2.4e-07 | 4.308e-14 | fitted |
| two similar columns, condition number 2,000 | 10000 | .lm.fit() | 2000 | 2.4e-07 | 4.308e-14 | fitted |
| two similar columns, condition number 2,000 | 10000 | chol() of crossprod(X) | 2000 | 2.4e-07 | 3.446e-09 | fitted |
| two similar columns, condition number 2,000 | 10000 | RcppEigen::fastLmPure(method = 0) | 2000 | 2.4e-07 | 4.663e-15 | fitted |
| two similar columns, condition number 2,000 | 10000 | RcppEigen::fastLmPure(method = 2) | 2000 | 2.4e-07 | 1.947e-10 | fitted |
| two similar columns, condition number 2,000 | 10000 | RcppArmadillo::fastLmPure() | 2000 | 2.4e-07 | 6.201e-14 | fitted |
| two similar columns, condition number 2,000 | 10000 | Rfast::lmfit() | 2000 | 2.4e-07 | 3.374e-09 | fitted |
| two similar columns, condition number 2,000 | 10000 | collapse::flm(method = "chol") | 2000 | 2.4e-07 | 3.446e-09 | fitted |
| two similar columns, condition number 2,000 | 10000 | fixest::feols.fit() | 2000 | 2.4e-07 | 3.404e-09 | fitted |
| two similar columns, condition number 2,000 | 10000 | glmnet::glmnet(lambda = 0) | 2000 | 2.4e-07 | NA | did not converge |
| two similar columns, condition number 2,000,000 | 10000 | lm.fit() | 2e+06 | 2.4e-13 | 1.751e-12 | fitted |
| two similar columns, condition number 2,000,000 | 10000 | .lm.fit() | 2e+06 | 2.4e-13 | 1.751e-12 | fitted |
| two similar columns, condition number 2,000,000 | 10000 | chol() of crossprod(X) | 2e+06 | 2.4e-13 | 0.008471 | fitted |
| two similar columns, condition number 2,000,000 | 10000 | RcppEigen::fastLmPure(method = 0) | 2e+06 | 2.4e-13 | 1.933e-12 | fitted |
| two similar columns, condition number 2,000,000 | 10000 | RcppEigen::fastLmPure(method = 2) | 2e+06 | 2.4e-13 | 0.0002454 | fitted |
| two similar columns, condition number 2,000,000 | 10000 | RcppArmadillo::fastLmPure() | 2e+06 | 2.4e-13 | 4.673e-12 | fitted |
| two similar columns, condition number 2,000,000 | 10000 | Rfast::lmfit() | 2e+06 | 2.4e-13 | 0.008373 | fitted |
| two similar columns, condition number 2,000,000 | 10000 | collapse::flm(method = "chol") | 2e+06 | 2.4e-13 | 0.008471 | fitted |
| two similar columns, condition number 2,000,000 | 10000 | fixest::feols.fit() | 2e+06 | 2.4e-13 | 0.008407 | fitted |
| two similar columns, condition number 2,000,000 | 10000 | glmnet::glmnet(lambda = 0) | 2e+06 | 2.4e-13 | 0.5 | fitted |

## models/counts.csv

Source: benchmark results `models/counts.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | rows_fitted | max_diff | shift_in_se | se_low | se_high |
|:---|:---|:---|:---|:---|:---|:---|:---|
| counts as weights | 5000 | glm(family = binomial) | 40 | 1.552e-13 | 2.238e-12 | 1 | 1 |
| counts as weights | 5000 | glm(family = poisson) | 136 | 3.002e-14 | 8.441e-13 | 1 | 1 |
| counts as weights | 5000 | glm(family = quasipoisson) | 136 | 3.002e-14 | 8.599e-13 | 6.13 | 6.13 |
| counts as weights | 5000 | lm() | 132 | 6.706e-14 | 1.421e-12 | 6.224 | 6.224 |
| counts as weights | 5000 | nls() | 132 | 1.671e-14 | 1.292e-12 | 6.224 | 6.224 |
| counts as weights | 5000 | loess() | 41 | 1.155e-13 | 5.255e-12 | 11.53 | 11.53 |
| counts as weights | 5000 | glmnet::glmnet(family = "binomial") | 40 | 4.219e-15 | NA | NA | NA |
| counts as weights | 5000 | mgcv::gam(family = binomial) | 40 | 0.0001226 | 0.003026 | 0.9982 | 0.9999 |
| counts as weights | 5000 | mgcv::gam(family = gaussian) | 248 | 0.2818 | 5.679 | 1.91 | 3.197 |
| counts as weights | 5000 | mgcv::gam(family = gaussian) on group means | 41 | 0.001942 | 0.03359 | 1.037 | 1.046 |
| counts as weights | 5000 | survival::coxph() | 790 | 3.251e-05 | 0.002743 | 1 | 1 |
| counts as weights | 5000 | survival::coxph(ties = "breslow") | 790 | 1.171e-16 | 9.871e-15 | 1 | 1 |
| counts as weights | 5000 | MASS::rlm() | 132 | 0.003842 | 0.3961 | 6.631 | 6.631 |
| counts as weights | 5000 | MASS::rlm(wt.method = "case") | 132 | 1.924e-05 | 0.001389 | 1 | 1 |
| counts as weights | 5000 | rpart::rpart() | 40 | 0.1407 | NA | NA | NA |
| counts as weights | 5000 | rpart::rpart(minsplit = 2, minbucket = 1) | 40 | 0 | NA | NA | NA |
| counts as weights | 5000 | sandwich::vcovHC() of a glm | 40 | 1.552e-13 | 2.221e-12 | 10.09 | 10.58 |

## models/criteria.csv

Source: benchmark results `models/criteria.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | aic_all | aic_distinct | bic_all | bic_distinct | bic_repaired |
|:---|:---|:---|:---|:---|:---|:---|:---|
| criteria on distinct rows | 5000 | glm(family = binomial) | 119.9 | 119.9 | 113.4 | 118.2 | 113.4 |
| criteria on distinct rows | 5000 | glm(family = poisson) | 362.4 | 362.4 | 355.9 | 359.5 | 355.9 |
| criteria on distinct rows | 5000 | lm() | 1306 | 32.54 | 1300 | 29.65 | 26.02 |

## models/glm.csv

Source: benchmark results `models/glm.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| logistic, 300,000 rows x 20 columns | 3e+05 | glm() | 0.8544 | 6.841 | TRUE |
| logistic, 300,000 rows x 20 columns | 3e+05 | glm.fit() | 0.8463 | 6.776 | TRUE |
| logistic, 300,000 rows x 20 columns | 3e+05 | fastglm::fastglm(method = 2) | 0.1249 | 1.000 | TRUE |
| logistic, 300,000 rows x 20 columns | 3e+05 | speedglm::speedglm.wfit() | 0.5438 | 4.354 | TRUE |
| logistic, 300,000 rows x 20 columns | 3e+05 | fixest::feglm.fit() | 0.6344 | 5.080 | TRUE |
| logistic, 300,000 rows x 20 columns | 3e+05 | Rfast::glm_logistic() | 0.8712 | 6.976 | TRUE |
| logistic, 300,000 rows x 20 columns | 3e+05 | parglm::parglm.fit(), up to 4 threads | 0.1903 | 1.524 | TRUE |

## models/linear.csv

Source: benchmark results `models/linear.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| dense, 1,000,000 rows x 10 columns | 1e+06 | lm() | 0.244700 | 17.970 | TRUE |
| dense, 1,000,000 rows x 10 columns | 1e+06 | lm.fit() | 0.140100 | 10.290 | TRUE |
| dense, 1,000,000 rows x 10 columns | 1e+06 | .lm.fit() | 0.132100 | 9.700 | TRUE |
| dense, 1,000,000 rows x 10 columns | 1e+06 | chol() of crossprod(X) | 0.075680 | 5.557 | TRUE |
| dense, 1,000,000 rows x 10 columns | 1e+06 | RcppEigen::fastLmPure(method = 2) | 0.013620 | 1.000 | TRUE |
| dense, 1,000,000 rows x 10 columns | 1e+06 | RcppArmadillo::fastLmPure() | 0.168700 | 12.390 | TRUE |
| dense, 1,000,000 rows x 10 columns | 1e+06 | Rfast::lmfit() | 0.078360 | 5.753 | TRUE |
| dense, 1,000,000 rows x 10 columns | 1e+06 | collapse::flm(method = "chol") | 0.079310 | 5.823 | TRUE |
| dense, 1,000,000 rows x 10 columns | 1e+06 | fixest::feols.fit() | 0.206500 | 15.160 | TRUE |
| dense, 30,000 rows x 200 columns | 3e+04 | lm() | 0.873600 | 30.700 | TRUE |
| dense, 30,000 rows x 200 columns | 3e+04 | lm.fit() | 0.770500 | 27.080 | TRUE |
| dense, 30,000 rows x 200 columns | 3e+04 | .lm.fit() | 0.773400 | 27.180 | TRUE |
| dense, 30,000 rows x 200 columns | 3e+04 | chol() of crossprod(X) | 0.647000 | 22.740 | TRUE |
| dense, 30,000 rows x 200 columns | 3e+04 | RcppEigen::fastLmPure(method = 2) | 0.028460 | 1.000 | TRUE |
| dense, 30,000 rows x 200 columns | 3e+04 | RcppArmadillo::fastLmPure() | 1.599000 | 56.190 | TRUE |
| dense, 30,000 rows x 200 columns | 3e+04 | Rfast::lmfit() | 0.642900 | 22.590 | TRUE |
| dense, 30,000 rows x 200 columns | 3e+04 | collapse::flm(method = "chol") | 0.640100 | 22.490 | TRUE |
| dense, 30,000 rows x 200 columns | 3e+04 | fixest::feols.fit() | 0.667400 | 23.450 | TRUE |
| dense, 2,000 rows x 800 columns | 2e+03 | lm() | 0.659500 | 15.780 | TRUE |
| dense, 2,000 rows x 800 columns | 2e+03 | lm.fit() | 0.646600 | 15.470 | TRUE |
| dense, 2,000 rows x 800 columns | 2e+03 | .lm.fit() | 0.649800 | 15.540 | TRUE |
| dense, 2,000 rows x 800 columns | 2e+03 | chol() of crossprod(X) | 0.776400 | 18.570 | TRUE |
| dense, 2,000 rows x 800 columns | 2e+03 | RcppEigen::fastLmPure(method = 2) | 0.041800 | 1.000 | TRUE |
| dense, 2,000 rows x 800 columns | 2e+03 | RcppArmadillo::fastLmPure() | 2.056000 | 49.190 | TRUE |
| dense, 2,000 rows x 800 columns | 2e+03 | Rfast::lmfit() | 0.690100 | 16.510 | TRUE |
| dense, 2,000 rows x 800 columns | 2e+03 | collapse::flm(method = "chol") | 0.740900 | 17.720 | TRUE |
| dense, 2,000 rows x 800 columns | 2e+03 | fixest::feols.fit() | 0.937300 | 22.420 | TRUE |
| 2,000 separate fits of 100 rows x 5 columns | 1e+02 | lm() | 0.335800 | 28.960 | TRUE |
| 2,000 separate fits of 100 rows x 5 columns | 1e+02 | lm.fit() | 0.032420 | 2.796 | TRUE |
| 2,000 separate fits of 100 rows x 5 columns | 1e+02 | .lm.fit() | 0.011590 | 1.000 | TRUE |
| 2,000 separate fits of 100 rows x 5 columns | 1e+02 | chol() of crossprod(X) | 0.013350 | 1.151 | TRUE |
| 2,000 separate fits of 100 rows x 5 columns | 1e+02 | RcppEigen::fastLmPure(method = 2) | 0.013430 | 1.158 | TRUE |
| 2,000 separate fits of 100 rows x 5 columns | 1e+02 | RcppArmadillo::fastLmPure() | 0.020800 | 1.794 | TRUE |
| 2,000 separate fits of 100 rows x 5 columns | 1e+02 | Rfast::lmfit() | 0.017150 | 1.479 | TRUE |
| 2,000 separate fits of 100 rows x 5 columns | 1e+02 | collapse::flm(method = "chol") | 0.015330 | 1.323 | TRUE |
| 2,000 separate fits of 100 rows x 5 columns | 1e+02 | fixest::feols.fit() | 3.242000 | 279.600 | TRUE |
| one factor with 200 levels, 100,000 rows | 1e+05 | lm() | 2.752000 | 1244.000 | TRUE |
| one factor with 200 levels, 100,000 rows | 1e+05 | sparse.model.matrix() + Cholesky (Matrix) | 0.015740 | 7.119 | TRUE |
| one factor with 200 levels, 100,000 rows | 1e+05 | fixest::feols(y \~ x1 + x2 \| f) | 0.006435 | 2.910 | TRUE |
| one factor with 200 levels, 100,000 rows | 1e+05 | collapse::fwithin() + flm() | 0.002212 | 1.000 | TRUE |
| two factors with 5,000 and 100 levels, 1,000,000 rows | 1e+06 | sparse.model.matrix() + Cholesky (Matrix) | 0.357800 | 6.233 | TRUE |
| two factors with 5,000 and 100 levels, 1,000,000 rows | 1e+06 | fixest::feols(y \~ x1 + x2 \| f1 + f2) | 0.130700 | 2.277 | TRUE |
| two factors with 5,000 and 100 levels, 1,000,000 rows | 1e+06 | fixest::feols(), up to 4 threads | 0.057400 | 1.000 | TRUE |
| 1% of cells filled, 20,000 rows x 400 columns | 2e+04 | lm.fit() on the dense matrix | 2.029000 | 149.600 | TRUE |
| 1% of cells filled, 20,000 rows x 400 columns | 2e+04 | qr() of the sparse matrix (Matrix) | 2.195000 | 161.800 | TRUE |
| 1% of cells filled, 20,000 rows x 400 columns | 2e+04 | Cholesky of crossprod(X) (Matrix) | 0.013570 | 1.000 | TRUE |
| 1% of cells filled, 20,000 rows x 400 columns | 2e+04 | glmnet::glmnet(lambda = 0) | 0.072180 | 5.320 | TRUE |
| 0.2% of cells filled, 300,000 rows x 2,000 columns | 3e+05 | Cholesky of crossprod(X) (Matrix) | 0.675900 | 22.250 | TRUE |
| 0.2% of cells filled, 300,000 rows x 2,000 columns | 3e+05 | glmnet::glmnet(lambda = 0) | 0.030380 | 1.000 | TRUE |

## models/mixed_data.csv

Source: benchmark results `models/mixed_data.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| cbpp: binomial, one intercept | 56 | lme4::glmer() | 0.027630 | 10.320 | TRUE |
| cbpp: binomial, one intercept | 56 | turboglmm::turboglmm(nAGQ = 1) | 0.002677 | 1.000 | TRUE |
| VerbAgg: yes/no, crossed | 7584 | lme4::glmer() | 1.958000 | 47.690 | TRUE |
| VerbAgg: yes/no, crossed | 7584 | turboglmm::turboglmm(nAGQ = 1) | 0.041060 | 1.000 | TRUE |
| grouseticks: Poisson, three intercepts | 403 | lme4::glmer() | 0.233100 | 2.957 | TRUE |
| grouseticks: Poisson, three intercepts | 403 | turboglmm::turboglmm(nAGQ = 1) | 0.078830 | 1.000 | TRUE |
| sleepstudy: linear, correlated slope | 180 | lme4::lmer() | 0.005382 | 3.021 | TRUE |
| sleepstudy: linear, correlated slope | 180 | turboglmm::turboglmm(nAGQ = 1) | 0.001781 | 1.000 | TRUE |
| Penicillin: linear, crossed | 144 | lme4::lmer() | 0.006061 | 3.300 | TRUE |
| Penicillin: linear, crossed | 144 | turboglmm::turboglmm(nAGQ = 1) | 0.001837 | 1.000 | TRUE |
| Pastes: linear, nested | 60 | lme4::lmer() | 0.005566 | 2.896 | TRUE |
| Pastes: linear, nested | 60 | turboglmm::turboglmm(nAGQ = 1) | 0.001922 | 1.000 | TRUE |
| InstEval: linear, crossed, 73,421 rows | 73420 | lme4::lmer() | 6.763000 | 12.880 | TRUE |
| InstEval: linear, crossed, 73,421 rows | 73420 | turboglmm::turboglmm(nAGQ = 1) | 0.525300 | 1.000 | TRUE |
| Salamanders: negative binomial | 644 | glmmTMB::glmmTMB() | 0.102500 | 11.910 | TRUE |
| Salamanders: negative binomial | 644 | turboglmm::turboglmm(nAGQ = 1) | 0.008601 | 1.000 | TRUE |
| Salamanders: negative binomial with zero inflation | 644 | glmmTMB::glmmTMB() | 0.091720 | 2.187 | TRUE |
| Salamanders: negative binomial with zero inflation | 644 | turboglmm::turboglmm(nAGQ = 1) | 0.041930 | 1.000 | TRUE |
| Owls: negative binomial 1 with zero inflation | 599 | glmmTMB::glmmTMB() | 0.082870 | 3.755 | TRUE |
| Owls: negative binomial 1 with zero inflation | 599 | turboglmm::turboglmm(nAGQ = 1) | 0.022070 | 1.000 | TRUE |
| epil2: negative binomial, correlated slope | 236 | glmmTMB::glmmTMB() | 0.140900 | 14.230 | TRUE |
| epil2: negative binomial, correlated slope | 236 | turboglmm::turboglmm(nAGQ = 1) | 0.009897 | 1.000 | TRUE |
| InstEval: yes/no, crossed, 73,421 rows | 73420 | glmmTMB::glmmTMB() | 21.740000 | 15.970 | TRUE |
| InstEval: yes/no, crossed, 73,421 rows | 73420 | turboglmm::turboglmm(nAGQ = 1) | 1.362000 | 1.000 | TRUE |

## models/mixed.csv

Source: benchmark results `models/mixed.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| logistic, 50,000 rows, random intercept for 1,000 groups | 50000 | lme4::glmer() | 2.99900 | 49.000 | TRUE |
| logistic, 50,000 rows, random intercept for 1,000 groups | 50000 | lme4::glmer(nAGQ = 0) | 0.30080 | 4.914 | FALSE |
| logistic, 50,000 rows, random intercept for 1,000 groups | 50000 | glmmTMB::glmmTMB() | 1.83000 | 29.910 | TRUE |
| logistic, 50,000 rows, random intercept for 1,000 groups | 50000 | turboglmm::turboglmm(nAGQ = 1) | 0.09323 | 1.523 | TRUE |
| logistic, 50,000 rows, random intercept for 1,000 groups | 50000 | turboglmm::turboglmm(nAGQ = 1), up to 4 threads | 0.06121 | 1.000 | TRUE |
| logistic, 50,000 rows, random intercept for 1,000 groups | 50000 | turboglmm::turboglmm() | 0.18120 | 2.960 | TRUE |
| logistic, 50,000 rows, random intercept for 1,000 groups | 50000 | mgcv::bam(s(g, bs = "re"), discrete = TRUE) | 6.50900 | 106.300 | FALSE |
| logistic, 50,000 rows, crossed random intercepts (1,000 and 100 groups) | 50000 | lme4::glmer() | 8.78400 | 78.660 | TRUE |
| logistic, 50,000 rows, crossed random intercepts (1,000 and 100 groups) | 50000 | lme4::glmer(nAGQ = 0) | 1.02100 | 9.140 | FALSE |
| logistic, 50,000 rows, crossed random intercepts (1,000 and 100 groups) | 50000 | glmmTMB::glmmTMB() | 3.91600 | 35.070 | TRUE |
| logistic, 50,000 rows, crossed random intercepts (1,000 and 100 groups) | 50000 | turboglmm::turboglmm(nAGQ = 1) | 0.22690 | 2.032 | TRUE |
| logistic, 50,000 rows, crossed random intercepts (1,000 and 100 groups) | 50000 | turboglmm::turboglmm(nAGQ = 1), up to 4 threads | 0.11170 | 1.000 | TRUE |
| logistic, 50,000 rows, crossed random intercepts (1,000 and 100 groups) | 50000 | turboglmm::turboglmm() | 0.22710 | 2.033 | TRUE |
| logistic, 50,000 rows, crossed random intercepts (1,000 and 100 groups) | 50000 | mgcv::bam(s(g, bs = "re"), discrete = TRUE) | 7.98900 | 71.540 | FALSE |
| logistic, 50,000 rows, random intercept and slope for 1,000 groups | 50000 | lme4::glmer() | 6.74500 | 80.570 | TRUE |
| logistic, 50,000 rows, random intercept and slope for 1,000 groups | 50000 | lme4::glmer(nAGQ = 0) | 0.68500 | 8.183 | FALSE |
| logistic, 50,000 rows, random intercept and slope for 1,000 groups | 50000 | glmmTMB::glmmTMB() | 2.52700 | 30.180 | TRUE |
| logistic, 50,000 rows, random intercept and slope for 1,000 groups | 50000 | turboglmm::turboglmm(nAGQ = 1) | 0.16310 | 1.948 | TRUE |
| logistic, 50,000 rows, random intercept and slope for 1,000 groups | 50000 | turboglmm::turboglmm(nAGQ = 1), up to 4 threads | 0.08371 | 1.000 | TRUE |
| logistic, 50,000 rows, random intercept and slope for 1,000 groups | 50000 | turboglmm::turboglmm() | 0.50980 | 6.091 | TRUE |
| logistic, 50,000 rows, random intercept and slope for 1,000 groups | 50000 | mgcv::bam(s(g, bs = "re"), discrete = TRUE) | 40.67000 | 485.800 | FALSE |

## models/penalized.csv

Source: benchmark results `models/penalized.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| lasso path, dense, 100,000 rows x 200 columns | 1e+05 | glmnet::glmnet() | 0.1707 | 1.483 | TRUE |
| lasso path, dense, 100,000 rows x 200 columns | 1e+05 | adelie::grpnet() | 0.8418 | 7.313 | TRUE |
| lasso path, dense, 100,000 rows x 200 columns | 1e+05 | biglasso::biglasso() | 2.2150 | 19.240 | TRUE |
| lasso path, dense, 100,000 rows x 200 columns | 1e+05 | oem::oem() | 0.1151 | 1.000 | TRUE |
| lasso path, dense, 100,000 rows x 200 columns | 1e+05 | picasso::picasso() | 0.2362 | 2.052 | TRUE |
| lasso path, dense, 100,000 rows x 200 columns | 1e+05 | ncvreg::ncvreg(penalty = "lasso") | 1.9010 | 16.520 | TRUE |
| lasso path, dense, 5,000 rows x 5,000 columns | 5e+03 | glmnet::glmnet() | 1.0430 | 1.000 | TRUE |
| lasso path, dense, 5,000 rows x 5,000 columns | 5e+03 | adelie::grpnet() | 1.3480 | 1.293 | TRUE |
| lasso path, dense, 5,000 rows x 5,000 columns | 5e+03 | biglasso::biglasso() | 5.0360 | 4.829 | TRUE |
| lasso path, dense, 5,000 rows x 5,000 columns | 5e+03 | picasso::picasso() | 1.0640 | 1.021 | TRUE |
| lasso path, dense, 5,000 rows x 5,000 columns | 5e+03 | ncvreg::ncvreg(penalty = "lasso") | 3.2130 | 3.081 | TRUE |
| lasso path, dense, 1,000 rows x 20,000 columns | 1e+03 | glmnet::glmnet() | 0.4897 | 1.000 | TRUE |
| lasso path, dense, 1,000 rows x 20,000 columns | 1e+03 | adelie::grpnet() | 0.8057 | 1.645 | TRUE |
| lasso path, dense, 1,000 rows x 20,000 columns | 1e+03 | biglasso::biglasso() | 1.8360 | 3.750 | TRUE |
| lasso path, dense, 1,000 rows x 20,000 columns | 1e+03 | picasso::picasso() | 0.5467 | 1.116 | TRUE |
| lasso path, dense, 1,000 rows x 20,000 columns | 1e+03 | ncvreg::ncvreg(penalty = "lasso") | 1.6730 | 3.416 | TRUE |
| lasso path, 1% of cells filled, 50,000 rows x 5,000 columns | 5e+04 | glmnet::glmnet() on the sparse matrix | 0.5735 | 1.000 | TRUE |
| lasso path, 1% of cells filled, 50,000 rows x 5,000 columns | 5e+04 | adelie::grpnet() on the sparse matrix | 6.4200 | 11.190 | TRUE |
| lasso path, 1% of cells filled, 50,000 rows x 5,000 columns | 5e+04 | oem::oem() on the sparse matrix | 13.9100 | 24.260 | TRUE |

## models/repeated.csv

Source: benchmark results `models/repeated.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| 200 outcomes, same predictors, 20,000 rows | 20000 | one lm() per outcome | 0.23480 | 4.900 | TRUE |
| 200 outcomes, same predictors, 20,000 rows | 20000 | one lm() with a matrix of outcomes | 0.10720 | 2.238 | TRUE |
| 200 outcomes, same predictors, 20,000 rows | 20000 | one .lm.fit() with a matrix of outcomes | 0.04792 | 1.000 | TRUE |
| 500 refits on resampled rows, 2,000 rows | 2000 | lm(formula, data\[i, \]) | 0.27150 | 8.506 | TRUE |
| 500 refits on resampled rows, 2,000 rows | 2000 | model.matrix() once, then .lm.fit(X\[i, \], y\[i\]) | 0.04299 | 1.347 | TRUE |
| 500 refits on resampled rows, 2,000 rows | 2000 | row weights and crossprod(X, w \* X) | 0.03192 | 1.000 | TRUE |

## models/weights_check.csv

Source: benchmark results `models/weights_check.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | rows_fitted | max_coef_diff | max_shift_in_se | se_ratio | aic_diff | df_residual |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|
| logistic | 5e+05 | glm(weights = n) on distinct rows | 400 | 3.971e-12 | 2.725e-10 | 1 | 3.617e-07 | 383 |
| logistic | 5e+05 | glm(cbind(yes, no)) on counts | 200 | 8.731e-13 | 7.542e-11 | 1 | -580600 | 183 |
| linear | 1e+06 | lm(weights = n) on group means, as printed | 1000 | 1.217e-11 | 1.923e-09 | 0.9962 | -2840000 | 970 |
| linear | 1e+06 | the same, with the residual variance corrected | 1000 | 1.217e-11 | 1.923e-09 | 1 | -2840000 | 970 |
| linear, 6 groups | 3000 | as printed, lowest 5% of 200 data sets | 6 | NA | NA | 0.4502 | NA | 4 |
| linear, 6 groups | 3000 | as printed, highest 5% of 200 data sets | 6 | NA | NA | 1.53 | NA | 4 |
| logistic, 2 continuous predictors | 5e+05 | 200 bins per predictor, weights | 43840 | 0.000162 | 0.05113 | 1 | 14.12 | 43830 |
| logistic, 2 continuous predictors | 5e+05 | 50 bins per predictor, weights | 3662 | 0.001831 | 0.5781 | 1 | 123.7 | 3659 |
| logistic, 2 continuous predictors | 5e+05 | 10 bins per predictor, weights | 185 | 0.03933 | 12.41 | 0.9997 | 2583 | 182 |

## models/weights.csv

Source: benchmark results `models/weights.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| logistic, 500,000 rows of which 400 are distinct | 5e+05 | glm() on all rows | 1.011000 | 246.400 | TRUE |
| logistic, 500,000 rows of which 400 are distinct | 5e+05 | glm(weights = n) on distinct rows | 0.004102 | 1.000 | TRUE |
| logistic, 500,000 rows of which 400 are distinct | 5e+05 | glm(weights = n) on distinct rows, aggregate() | 0.212900 | 51.900 | TRUE |
| logistic, 500,000 rows of which 400 are distinct | 5e+05 | glm(cbind(yes, no)) on counts per combination | 0.212900 | 51.920 | TRUE |
| logistic, 500,000 rows of which 400 are distinct | 5e+05 | fastglm::fastglm() on all rows | 0.217300 | 52.970 | TRUE |
| lasso logistic path, same data | 5e+05 | glmnet::glmnet() on all rows | 2.790000 | 735.200 | TRUE |
| lasso logistic path, same data | 5e+05 | glmnet::glmnet(weights = n) on distinct rows | 0.003794 | 1.000 | TRUE |
| linear, 1,000,000 rows, 1,000 distinct predictor rows | 1e+06 | lm() on all rows | 0.865300 | 74.750 | TRUE |
| linear, 1,000,000 rows, 1,000 distinct predictor rows | 1e+06 | lm(weights = n) on group means | 0.011580 | 1.000 | TRUE |
| linear, 1,000,000 rows, 1,000 distinct predictor rows | 1e+06 | lm(weights = n) on group means, aggregate() | 0.328300 | 28.360 | TRUE |
| logistic, 2 continuous predictors, 500,000 rows | 5e+05 | glm() on all rows | 0.370000 | 20.660 | TRUE |
| logistic, 2 continuous predictors, 500,000 rows | 5e+05 | 200 bins per predictor, glm(weights = n) | 0.048070 | 2.684 | TRUE |
| logistic, 2 continuous predictors, 500,000 rows | 5e+05 | 50 bins per predictor, glm(weights = n) | 0.019780 | 1.105 | TRUE |
| logistic, 2 continuous predictors, 500,000 rows | 5e+05 | 10 bins per predictor, glm(weights = n) | 0.017910 | 1.000 | FALSE |
| logistic with 2 smooth terms, 100,000 rows (compares fitted probabilities) | 1e+05 | mgcv::gam() on all rows | 6.616000 | 143.700 | TRUE |
| logistic with 2 smooth terms, 100,000 rows (compares fitted probabilities) | 1e+05 | mgcv::gam(weights = n), 100 bins per predictor | 0.440700 | 9.575 | TRUE |
| logistic with 2 smooth terms, 100,000 rows (compares fitted probabilities) | 1e+05 | mgcv::gam(weights = n), 30 bins per predictor | 0.046020 | 1.000 | TRUE |
| logistic with 2 smooth terms, 100,000 rows (compares fitted probabilities) | 1e+05 | mgcv::bam(discrete = TRUE) | 0.128300 | 2.788 | TRUE |

## optimize/curves.csv

Source: benchmark results `optimize/curves.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | identical_to_ref |
|:---|---:|:---|---:|:---|
| 1,000 logistic curves of 12 points | 1000 | nls() with SSlogis() | 1.28400 | FALSE |
| 1,000 logistic curves of 12 points | 1000 | nls(), one start for all curves | 0.44500 | FALSE |
| 1,000 logistic curves of 12 points | 1000 | minpack.lm::nlsLM(), same start | 0.33520 | FALSE |
| 1,000 logistic curves of 12 points | 1000 | gslnls::gsl_nls(), same start | 0.46590 | FALSE |
| 1,000 logistic curves of 12 points | 1000 | optim() on the sum of squares, same start | 0.23510 | FALSE |
| 1,000 logistic curves of 12 points | 1000 | optim(method = "BFGS") on the sum of squares | 0.38620 | FALSE |
| 1,000 logistic curves of 12 points | 1000 | Levenberg-Marquardt, all curves as matrices (hand-written) | 0.05317 | FALSE |

## optimize/linear.csv

Source: benchmark results `optimize/linear.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | identical_to_ref |
|:---|---:|:---|---:|:---|
| transport, 100 sources and 200 sinks (linear, 20,000 variables) | 20000 | highs::highs_solve() | 2.609e-02 | TRUE |
| transport, 100 sources and 200 sinks (linear, 20,000 variables) | 20000 | Rglpk::Rglpk_solve_LP() | 9.003e-02 | TRUE |
| transport, 100 sources and 200 sinks (linear, 20,000 variables) | 20000 | lpSolve::lp() | 6.066e-02 | TRUE |
| transport, 100 sources and 200 sinks (linear, 20,000 variables) | 20000 | lpSolve::lp.transport() | 5.032e-02 | TRUE |
| transport, 100 sources and 200 sinks (linear, 20,000 variables) | 20000 | ROI::ROI_solve() with highs | 3.855e-02 | TRUE |
| transport, 100 sources and 200 sinks (linear, 20,000 variables) | 20000 | CVXR::psolve(), default solver | 1.336e-01 | TRUE |
| reserve selection, 1,000 sites and 50 species (integer) | 1000 | highs::highs_solve(), gap 1% | 6.168e-01 | TRUE |
| reserve selection, 1,000 sites and 50 species (integer) | 1000 | Rglpk::Rglpk_solve_LP(), no gap to set, 10 s limit | 9.852e+00 | TRUE |
| reserve selection, 1,000 sites and 50 species (integer) | 1000 | lpSolve::lp(), no gap to set, 10 s limit | 1.081e+01 | FALSE |
| reserve selection, 1,000 sites and 50 species (integer) | 1000 | ROI::ROI_solve() with highs, gap 1% | 6.118e-01 | TRUE |
| reserve selection, 1,000 sites and 50 species (integer) | 1000 | CVXR::psolve() with highs, gap 1% | 6.021e-01 | TRUE |
| portfolio of 30 assets (quadratic) | 30 | quadprog::solve.QP() | 5.450e-05 | TRUE |
| portfolio of 30 assets (quadratic) | 30 | osqp::solve_osqp(), default tolerances | 3.515e-04 | FALSE |
| portfolio of 30 assets (quadratic) | 30 | osqp::solve_osqp(), tolerances 1e-9 | 3.885e-04 | TRUE |
| portfolio of 30 assets (quadratic) | 30 | clarabel::clarabel() | 4.278e-04 | TRUE |
| portfolio of 30 assets (quadratic) | 30 | highs::highs_solve() | 5.382e-04 | TRUE |
| portfolio of 30 assets (quadratic) | 30 | CVXR::psolve(), default solver | 1.205e-03 | TRUE |
| portfolio of 100 assets (quadratic) | 100 | quadprog::solve.QP() | 1.767e-03 | TRUE |
| portfolio of 100 assets (quadratic) | 100 | osqp::solve_osqp(), default tolerances | 1.288e-03 | FALSE |
| portfolio of 100 assets (quadratic) | 100 | osqp::solve_osqp(), tolerances 1e-9 | 3.151e-03 | TRUE |
| portfolio of 100 assets (quadratic) | 100 | clarabel::clarabel() | 2.928e-03 | TRUE |
| portfolio of 100 assets (quadratic) | 100 | highs::highs_solve() | 1.850e-03 | TRUE |
| portfolio of 100 assets (quadratic) | 100 | CVXR::psolve(), default solver | 2.681e-03 | TRUE |
| portfolio of 300 assets (quadratic) | 300 | quadprog::solve.QP() | 5.682e-02 | TRUE |
| portfolio of 300 assets (quadratic) | 300 | osqp::solve_osqp(), default tolerances | 1.352e-02 | FALSE |
| portfolio of 300 assets (quadratic) | 300 | osqp::solve_osqp(), tolerances 1e-9 | 3.648e-02 | TRUE |
| portfolio of 300 assets (quadratic) | 300 | clarabel::clarabel() | 4.165e-02 | TRUE |
| portfolio of 300 assets (quadratic) | 300 | highs::highs_solve() | 6.285e-03 | TRUE |
| portfolio of 300 assets (quadratic) | 300 | CVXR::psolve(), default solver | 2.800e-02 | TRUE |

## optimize/smooth.csv

Source: benchmark results `optimize/smooth.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | identical_to_ref |
|:---|---:|:---|---:|:---|
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | survival::survreg() | 0.104300 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | optim() as most write it, default limits | 0.122300 | FALSE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | optim(method = "BFGS") as most write it, default limits | 0.216600 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | nlminb() as most write it, default limits | 0.084020 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | optim(method = "Nelder-Mead") | 1.516000 | FALSE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | optim(method = "BFGS") | 0.205500 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | optim(method = "BFGS"), gradient | 0.050380 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | optim(method = "BFGS"), gradient, parscale | 0.050340 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | optim(method = "L-BFGS-B"), gradient | 0.018800 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | nlminb() | 0.080840 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | nlminb(), gradient | 0.022600 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | nlm() | 0.099620 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | ucminf::ucminf(), gradient | 0.043830 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | nloptr LBFGS, gradient | 0.024890 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | lbfgs::lbfgs(), gradient | 0.035560 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | gradient descent, fixed step (hand-written) | 0.090920 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | Newton without safeguards (hand-written) | 0.082180 | FALSE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | RTMB::MakeADFun() + nlminb() | 0.163800 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | RTMB::MakeADFun() + nlminb() with Hessian | 0.483200 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | optim(method = "BFGS"), Rcpp objective | 0.186400 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | optim(method = "BFGS"), Rcpp objective and gradient | 0.044430 | TRUE |
| Weibull, 20,000 rows, 12 parameters, predictors of similar size | 20000 | nlminb(), Rcpp objective and gradient | 0.018550 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | survival::survreg() | 0.104400 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | optim() as most write it, default limits | 0.147400 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | optim(method = "BFGS") as most write it, default limits | 0.445400 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | nlminb() as most write it, default limits | 1.230000 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | optim(method = "Nelder-Mead") | 25.220000 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | optim(method = "BFGS") | 0.449000 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | optim(method = "BFGS"), gradient | 0.257600 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | optim(method = "BFGS"), gradient, parscale | 0.218200 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | optim(method = "L-BFGS-B"), gradient | 2.369000 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | nlminb() | 9.166000 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | nlminb(), gradient | 0.874300 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | nlm() | 0.158500 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | ucminf::ucminf(), gradient | 0.007078 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | nloptr LBFGS, gradient | 0.015710 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | lbfgs::lbfgs(), gradient | 1.149000 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | gradient descent, fixed step (hand-written) | 8.825000 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | Newton without safeguards (hand-written) | 0.600900 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | RTMB::MakeADFun() + nlminb() | 4.273000 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | RTMB::MakeADFun() + nlminb() with Hessian | 4.607000 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | optim(method = "BFGS"), Rcpp objective | 0.535700 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | optim(method = "BFGS"), Rcpp objective and gradient | 0.270300 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors as they are | 10000 | nlminb(), Rcpp objective and gradient | 0.674500 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | survival::survreg() | 0.167300 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | optim() as most write it, default limits | 0.147700 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | optim(method = "BFGS") as most write it, default limits | 2.193000 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | nlminb() as most write it, default limits | 0.444800 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | optim(method = "Nelder-Mead") | 21.620000 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | optim(method = "BFGS") | 2.227000 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | optim(method = "BFGS"), gradient | 0.194200 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | optim(method = "BFGS"), gradient, parscale | 0.186400 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | optim(method = "L-BFGS-B"), gradient | 0.028790 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | nlminb() | 0.447600 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | nlminb(), gradient | 0.027600 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | nlm() | 1.165000 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | ucminf::ucminf(), gradient | 0.151800 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | nloptr LBFGS, gradient | 0.048850 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | lbfgs::lbfgs(), gradient | 0.061410 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | gradient descent, fixed step (hand-written) | 0.167800 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | Newton without safeguards (hand-written) | 0.644800 | FALSE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | RTMB::MakeADFun() + nlminb() | 0.253100 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | RTMB::MakeADFun() + nlminb() with Hessian | 2.237000 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | optim(method = "BFGS"), Rcpp objective | 2.150000 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | optim(method = "BFGS"), Rcpp objective and gradient | 0.170200 | TRUE |
| Weibull, 10,000 rows, 50 parameters, predictors centred and scaled | 10000 | nlminb(), Rcpp objective and gradient | 0.023750 | TRUE |
| Weibull, 10,000 rows, 5 parameters, by size | 10000 | nlminb() | 0.017100 | TRUE |
| Weibull, 10,000 rows, 5 parameters, by size | 10000 | nlminb(), gradient | 0.007156 | TRUE |
| Weibull, 10,000 rows, 5 parameters, by size | 10000 | RTMB::MakeADFun() + nlminb() | 0.045040 | TRUE |
| Weibull, 10,000 rows, 12 parameters, by size | 10000 | nlminb() | 0.060580 | TRUE |
| Weibull, 10,000 rows, 12 parameters, by size | 10000 | nlminb(), gradient | 0.011070 | TRUE |
| Weibull, 10,000 rows, 12 parameters, by size | 10000 | RTMB::MakeADFun() + nlminb() | 0.085110 | TRUE |
| Weibull, 10,000 rows, 25 parameters, by size | 10000 | nlminb() | 0.169100 | TRUE |
| Weibull, 10,000 rows, 25 parameters, by size | 10000 | nlminb(), gradient | 0.022120 | TRUE |
| Weibull, 10,000 rows, 25 parameters, by size | 10000 | RTMB::MakeADFun() + nlminb() | 0.173400 | TRUE |
| Weibull, 10,000 rows, 50 parameters, by size | 10000 | nlminb() | 0.471100 | TRUE |
| Weibull, 10,000 rows, 50 parameters, by size | 10000 | nlminb(), gradient | 0.028540 | TRUE |
| Weibull, 10,000 rows, 50 parameters, by size | 10000 | RTMB::MakeADFun() + nlminb() | 0.277500 | TRUE |
| Weibull, 10,000 rows, 100 parameters, by size | 10000 | nlminb() | 1.971000 | TRUE |
| Weibull, 10,000 rows, 100 parameters, by size | 10000 | nlminb(), gradient | 0.060950 | TRUE |
| Weibull, 10,000 rows, 100 parameters, by size | 10000 | RTMB::MakeADFun() + nlminb() | 0.610600 | TRUE |

## optimize/special.csv

Source: benchmark results `optimize/special.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | identical_to_ref |
|:---|---:|:---|---:|:---|
| raking, 9,000 cells, 230 totals, 20 bootstrap samples | 9000 | loop over margins with collapse::fsum(), warm start | 0.0294400 | TRUE |
| raking, 9,000 cells, 230 totals, 20 bootstrap samples | 9000 | the same loop, cold start | 0.0297000 | TRUE |
| raking, 9,000 cells, 230 totals, 20 bootstrap samples | 9000 | ipfp::ipfp() | 1.3280000 | TRUE |
| raking, 9,000 cells, 230 totals, 20 bootstrap samples | 9000 | dual with nloptr LBFGS, warm start | 0.1528000 | TRUE |
| raking, 9,000 cells, 230 totals, 20 bootstrap samples | 9000 | dual with lbfgs::lbfgs(), warm start | 0.2594000 | TRUE |
| one wave in a noisy series (3 parameters), 20 seeds | 100 | optim() once, from a random point | 0.0022040 | FALSE |
| one wave in a noisy series (3 parameters), 20 seeds | 100 | nlminb() once, from a random point | 0.0006984 | FALSE |
| one wave in a noisy series (3 parameters), 20 seeds | 100 | best of 20 nlminb() starts | 0.0201500 | FALSE |
| one wave in a noisy series (3 parameters), 20 seeds | 100 | best of 200 nlminb() starts | 0.2004000 | TRUE |
| one wave in a noisy series (3 parameters), 20 seeds | 100 | optim(method = "SANN"), then nlminb() | 0.0900400 | FALSE |
| one wave in a noisy series (3 parameters), 20 seeds | 100 | DEoptim::DEoptim(), then nlminb() | 0.0566300 | TRUE |
| one wave in a noisy series (3 parameters), 20 seeds | 100 | nloptr CRS2 (global), then nlminb() | 0.0186600 | FALSE |
| two waves in a noisy series (6 parameters), 20 seeds | 100 | optim() once, from a random point | 0.0050580 | FALSE |
| two waves in a noisy series (6 parameters), 20 seeds | 100 | nlminb() once, from a random point | 0.0029870 | FALSE |
| two waves in a noisy series (6 parameters), 20 seeds | 100 | best of 20 nlminb() starts | 0.0912000 | FALSE |
| two waves in a noisy series (6 parameters), 20 seeds | 100 | best of 200 nlminb() starts | 0.8747000 | FALSE |
| two waves in a noisy series (6 parameters), 20 seeds | 100 | optim(method = "SANN"), then nlminb() | 0.1174000 | FALSE |
| two waves in a noisy series (6 parameters), 20 seeds | 100 | DEoptim::DEoptim(), then nlminb() | 0.1429000 | TRUE |
| two waves in a noisy series (6 parameters), 20 seeds | 100 | nloptr CRS2 (global), then nlminb() | 0.0575300 | FALSE |

## remote/b12.csv

Source: benchmark results `remote/b12.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task          | method                         | seconds | mb_fetched |
|:--------------|:-------------------------------|--------:|-----------:|
| b1_projection | 3 cols, filter DepDelay\>300   |   2.916 |     10.930 |
| b1_projection | 20 cols, filter DepDelay\>300  |   2.524 |     43.930 |
| b1_projection | all cols, filter DepDelay\>300 |  29.580 |    190.900 |
| b1_projection | count(\*) only (footer)        |   1.316 |      1.265 |
| b2_pruning    | 2 urls, Year = 2024 (hive)     |   2.981 |     12.390 |
| b2_pruning    | 2 urls, no Year filter         |   5.410 |     97.010 |
| b2_rowgroup   | filter FlightDate = one day    |   1.721 |      2.957 |
| b2_rowgroup   | filter Origin = 'JFK'          |   2.160 |     10.930 |
| b2_rowgroup   | no filter, 3 cols (count)      |   2.079 |      8.359 |

## remote/b3.csv

Source: benchmark results `remote/b3.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | method | seconds | mb_fetched |
|:---|:---|---:|---:|
| b3a_ext_cache | cache=TRUE run1 (cold) | 1.711 | 10.600 |
| b3a_ext_cache | cache=TRUE run2 same query | 0.368 | 0.000 |
| b3a_ext_cache | cache=TRUE run3 other cols | 0.673 | 7.465 |
| b3a_ext_cache | cache=FALSE run1 (cold) | 2.341 | 10.930 |
| b3a_ext_cache | cache=FALSE run2 same query | 1.913 | 10.930 |
| b3a_ext_cache | cache=FALSE run3 other cols | 1.888 | 18.200 |
| b3b_meta_cache | off run1 | 2.110 | 10.930 |
| b3b_meta_cache | off run2 other cols | 1.716 | 18.200 |
| b3b_meta_cache | http_meta on run1 | 2.052 | 10.930 |
| b3b_meta_cache | http_meta on run2 other cols | 1.446 | 18.200 |
| b3b_meta_cache | http_meta + parquet_meta on run1 | 2.154 | 10.300 |
| b3b_meta_cache | http_meta + parquet_meta on run2 other cols | 0.891 | 16.940 |
| b3c_cache_httpfs | session 1 (cold) | 2.659 | 82.750 |
| b3c_cache_httpfs | session 2 (warm, fresh R) | 0.660 | 0.000 |
| b3c_cache_httpfs | session 3 (warm, fresh R) | 0.623 | 0.000 |

## remote/b4.csv

Source: benchmark results `remote/b4.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; not run on the CI platforms).

| task        | method                            | seconds | mb_fetched |
|:------------|:----------------------------------|--------:|-----------:|
| b4_download | curl::multi_download              |   3.327 |         NA |
| b4_download | aria2c -x4 -s4                    |   1.233 |         NA |
| b4_query    | remote range-read, 3 cols         |   2.490 |      10.93 |
| b4_query    | local file, 3 cols                |   0.048 |         NA |
| b4_query    | remote range-read, 20 cols        |   2.449 |      43.93 |
| b4_query    | local file, 20 cols               |   0.154 |         NA |
| b4_query    | remote range-read, all cols (110) |  22.390 |     190.90 |
| b4_query    | local file, all cols (110)        |   0.811 |         NA |

## remote/b5.csv

Source: benchmark results `remote/b5.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task        | method                                         | seconds |
|:------------|:-----------------------------------------------|--------:|
| b5_frontend | duckplyr read_parquet_duckdb run1 cold         |   1.702 |
| b5_frontend | duckplyr read_parquet_duckdb run2 same session |   0.197 |
| b5_frontend | dbplyr tbl(sql read_parquet) run1 cold         |   2.354 |
| b5_frontend | dbplyr tbl(sql read_parquet) run2 same session |   0.687 |
| b5_frontend | dbplyr tbl(I(url)) run1 cold                   |      NA |
| b5_frontend | arrow open_dataset(https) run1 cold            |      NA |
| b5_frontend | arrow read_parquet(https) run1 cold            |   3.762 |
| b5_frontend | arrow read_parquet(https) run2 same session    |   4.096 |

## remote/b67.csv

Source: benchmark results `remote/b67.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | method | seconds | mb_fetched |
|:---|:---|---:|---:|
| b6_conn_reuse | new connection + INSTALL/LOAD httpfs + secret, SELECT 1 | 0.355 | NA |
| b6_conn_reuse | memoized connection, SELECT 1 | 0.024 | NA |
| b6_conn_reuse | new connection each call, remote count(\*) | 19.150 | NA |
| b6_conn_reuse | memoized connection, remote count(\*) | 6.885 | NA |
| b7_defaults | default threads/memory_limit | NA | NA |
| b7_threads_remote | threads 1 | 4.042 | 47.34 |
| b7_threads_remote | threads 2 | 3.201 | 45.50 |
| b7_threads_remote | threads 4 | 2.824 | 40.12 |
| b7_threads_remote | threads 12 | 2.184 | 10.93 |

## remote/copy.csv

Source: benchmark results `remote/copy.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| filter and compute, half of 5,000,000 rows | 5e+06 | dbGetQuery(), then nanoparquet::write_parquet() | 0.50980 | 4.095 | TRUE |
| filter and compute, half of 5,000,000 rows | 5e+06 | dbGetQuery(), then arrow::write_parquet() | 0.51710 | 4.154 | TRUE |
| filter and compute, half of 5,000,000 rows | 5e+06 | dbGetQuery(), then qs2::qs_save() | 0.43510 | 3.495 | TRUE |
| filter and compute, half of 5,000,000 rows | 5e+06 | COPY (...) TO, duckdb writes the file | 0.12450 | 1.000 | TRUE |
| filter and compute, half of 5,000,000 rows | 5e+06 | COPY (...) TO, all on 1 thread | 0.38490 | 3.092 | TRUE |
| filter and compute, half of 5,000,000 rows | 5e+06 | dbGetQuery(), then nanoparquet, all on 1 thread | 0.50190 | 4.032 | TRUE |
| aggregate 5,000,000 rows to 50,000 groups | 5e+06 | dbGetQuery(), then nanoparquet::write_parquet() | 0.06169 | 1.040 | TRUE |
| aggregate 5,000,000 rows to 50,000 groups | 5e+06 | dbGetQuery(), then arrow::write_parquet() | 0.06453 | 1.088 | TRUE |
| aggregate 5,000,000 rows to 50,000 groups | 5e+06 | dbGetQuery(), then qs2::qs_save() | 0.05932 | 1.000 | TRUE |
| aggregate 5,000,000 rows to 50,000 groups | 5e+06 | COPY (...) TO, duckdb writes the file | 0.05977 | 1.008 | TRUE |
| aggregate 5,000,000 rows to 50,000 groups | 5e+06 | COPY (...) TO, all on 1 thread | 0.15330 | 2.584 | TRUE |
| aggregate 5,000,000 rows to 50,000 groups | 5e+06 | dbGetQuery(), then nanoparquet, all on 1 thread | 0.16030 | 2.703 | TRUE |

## remote/ordering_store_size.csv

Source: benchmark results `remote/ordering_store_size.csv` (run 2026-11-03; CI platforms: ).

| object | rows | cols | ram_mb | qs2_mb | parquet_mb | as_of | notes |
|:---|---:|---:|---:|---:|---:|:---|:---|
| full | 2000000 | 6 | 224.1000 | 45.8800 | 68.5800 | 2026-11-03 | synthetic 2e6-row table; qs2 nthreads=1 default level; nanoparquet default |
| 3 cols | 2000000 | 3 | 30.5200 | 13.1600 | 23.2200 | 2026-11-03 | synthetic 2e6-row table; qs2 nthreads=1 default level; nanoparquet default |
| filtered 5% rows, all cols | 100100 | 6 | 12.6100 | 2.5070 | 3.3880 | 2026-11-03 | synthetic 2e6-row table; qs2 nthreads=1 default level; nanoparquet default |
| filtered 5% + 3 cols | 100100 | 3 | 1.9100 | 0.9210 | 1.1190 | 2026-11-03 | synthetic 2e6-row table; qs2 nthreads=1 default level; nanoparquet default |
| filtered 1% + 3 cols | 20040 | 3 | 0.3831 | 0.1754 | 0.2184 | 2026-11-03 | synthetic 2e6-row table; qs2 nthreads=1 default level; nanoparquet default |

## remote/ordering.csv

Source: benchmark results `remote/ordering.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| a1_mutate_filter | 2e+06 | dplyr_bad | 0.740 | 67.270 | TRUE |
| a1_mutate_filter | 2e+06 | dplyr_good | 0.049 | 4.455 | TRUE |
| a1_mutate_filter | 2e+06 | dt_bad | 0.751 | 68.270 | TRUE |
| a1_mutate_filter | 2e+06 | dt_good | 0.047 | 4.273 | TRUE |
| a1_mutate_filter | 2e+06 | duckplyr_bad | 0.013 | 1.182 | TRUE |
| a1_mutate_filter | 2e+06 | duckplyr_good | 0.011 | 1.000 | TRUE |
| a1_mutate_filter | 2e+06 | dbplyr_bad | 0.067 | 6.091 | TRUE |
| a1_mutate_filter | 2e+06 | dbplyr_good | 0.068 | 6.182 | TRUE |
| a2a_join_filter_fact | 2e+06 | dplyr_bad | 0.066 | 13.200 | TRUE |
| a2a_join_filter_fact | 2e+06 | dplyr_good | 0.008 | 1.600 | TRUE |
| a2a_join_filter_fact | 2e+06 | dt_bad | 0.093 | 18.600 | TRUE |
| a2a_join_filter_fact | 2e+06 | dt_good | 0.005 | 1.000 | TRUE |
| a2a_join_filter_fact | 2e+06 | duckplyr_bad | 0.008 | 1.600 | TRUE |
| a2a_join_filter_fact | 2e+06 | duckplyr_good | 0.008 | 1.600 | TRUE |
| a2a_join_filter_fact | 2e+06 | dbplyr_bad | 0.026 | 5.200 | TRUE |
| a2a_join_filter_fact | 2e+06 | dbplyr_good | 0.028 | 5.600 | TRUE |
| a2b_join_filter_dim | 2e+06 | dplyr_bad | 0.069 | 9.857 | TRUE |
| a2b_join_filter_dim | 2e+06 | dplyr_good | 0.021 | 3.000 | TRUE |
| a2b_join_filter_dim | 2e+06 | dplyr_semi | 0.020 | 2.857 | TRUE |
| a2b_join_filter_dim | 2e+06 | dt_bad | 0.093 | 13.290 | TRUE |
| a2b_join_filter_dim | 2e+06 | dt_good | 0.012 | 1.714 | TRUE |
| a2b_join_filter_dim | 2e+06 | duckplyr_bad | 0.008 | 1.143 | TRUE |
| a2b_join_filter_dim | 2e+06 | duckplyr_good | 0.007 | 1.000 | TRUE |
| a2b_join_filter_dim | 2e+06 | dbplyr_bad | 0.027 | 3.857 | TRUE |
| a2b_join_filter_dim | 2e+06 | dbplyr_good | 0.029 | 4.143 | TRUE |
| a2c_join_agg | 2e+06 | dplyr_bad | 0.092 | 10.220 | TRUE |
| a2c_join_agg | 2e+06 | dplyr_good | 0.023 | 2.556 | TRUE |
| a2c_join_agg | 2e+06 | dt_bad | 0.100 | 11.110 | TRUE |
| a2c_join_agg | 2e+06 | dt_good | 0.009 | 1.000 | TRUE |
| a2c_join_agg | 2e+06 | duckplyr_bad | 0.012 | 1.333 | TRUE |
| a2c_join_agg | 2e+06 | duckplyr_good | 0.009 | 1.000 | TRUE |
| a2c_join_agg | 2e+06 | dbplyr_bad | 0.023 | 2.556 | TRUE |
| a2c_join_agg | 2e+06 | dbplyr_good | 0.022 | 2.444 | TRUE |
| a3a_arrange_early | 2e+06 | dplyr_bad | 0.179 | 11.190 | TRUE |
| a3a_arrange_early | 2e+06 | dplyr_good | 0.055 | 3.437 | TRUE |
| a3a_arrange_early | 2e+06 | dt_bad | 0.133 | 8.312 | TRUE |
| a3a_arrange_early | 2e+06 | dt_good | 0.048 | 3.000 | TRUE |
| a3a_arrange_early | 2e+06 | duckplyr_bad | 0.032 | 2.000 | TRUE |
| a3a_arrange_early | 2e+06 | duckplyr_good | 0.016 | 1.000 | TRUE |
| a3a_arrange_early | 2e+06 | dbplyr_bad | 0.027 | 1.687 | TRUE |
| a3a_arrange_early | 2e+06 | dbplyr_good | 0.026 | 1.625 | TRUE |
| a3b_distinct_first | 2e+06 | dplyr_bad | 0.360 | 30.000 | TRUE |
| a3b_distinct_first | 2e+06 | dplyr_good | 0.012 | 1.000 | TRUE |
| a3b_distinct_first | 2e+06 | dt_bad | 0.365 | 30.420 | TRUE |
| a3b_distinct_first | 2e+06 | dt_good | 0.025 | 2.083 | TRUE |
| a3b_distinct_first | 2e+06 | duckplyr_bad | 0.045 | 3.750 | TRUE |
| a3b_distinct_first | 2e+06 | duckplyr_good | 0.013 | 1.083 | TRUE |
| a3b_distinct_first | 2e+06 | dbplyr_bad | 0.058 | 4.833 | TRUE |
| a3b_distinct_first | 2e+06 | dbplyr_good | 0.026 | 2.167 | TRUE |

## repeatable/platforms.csv

Source: benchmark results `repeatable/platforms.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | hash | value | locale | long_double_bytes |
|:---|:---|:---|:---|:---|:---|:---|
| sum of 100,000 decimals | 1 | sum(x) | 88a80a63aecee9f21caa0246d3f1acff | 5015119.1113339979 | C.UTF-8 | 8 |
| sum of 100,000 decimals | 1 | collapse::fsum(x) | 31cbae3fbb59471932948cfd7bd09e15 | 5015119.1113340035 | C.UTF-8 | 8 |
| sum of 100,000 decimals | 1 | Rfast::colsums(matrix) | 7af43d33d2395ba5d41ef6f726364007 | 5015119.1113340016 | C.UTF-8 | 8 |
| mean | 1 | mean(x) | 5bf64f8957180ad4f925c60e30465052 | 50.151191113340019 | C.UTF-8 | 8 |
| mean | 1 | collapse::fmean(x) | f4cd3060b1ee35d71dc332674155fb7a | 50.151191113340026 | C.UTF-8 | 8 |
| variance | 1 | var(x) | 65a5a24d1b6571941a48f2e0618c8c18 | 838.38505131859472 | C.UTF-8 | 8 |
| variance | 1 | collapse::fvar(x) | 991670944fc614c4f1ba7667922b39da | 838.38505131858994 | C.UTF-8 | 8 |
| row sums | 10000 | rowSums(m) | 179331c0c9480618137e39d3fa215e48 | 523.87161484453361 | C.UTF-8 | 8 |
| row sums | 10000 | Rfast::rowsums(m) | 179331c0c9480618137e39d3fa215e48 | 523.87161484453361 | C.UTF-8 | 8 |
| running total | 1e+05 | cumsum(x) | 1a2d0ad6c6b72fd7756de7757c77a616 | 7.9428284854563689 | C.UTF-8 | 8 |
| running total | 1e+05 | collapse::fcumsum(x) | 1a2d0ad6c6b72fd7756de7757c77a616 | 7.9428284854563689 | C.UTF-8 | 8 |
| exponential and logarithm | 1e+05 | exp(x / 50) | 93b12a067fa26857f254b0e3b0bec2f5 | 1.1721698099662614 | C.UTF-8 | 8 |
| exponential and logarithm | 1e+05 | log(x + 1) | e238fb6c78fd066cf28f2dc470948231 | 2.1908519245439213 | C.UTF-8 | 8 |
| exponential and logarithm | 1e+05 | sqrt(x) | de5d0628676ca3e6e0451907f01a4587 | 2.8183024119949174 | C.UTF-8 | 8 |
| linear model | 11 | coef(lm(y \~ m)) | 459b804b4cda350ca34e2430a106e5b4 | 512.97448145345459 | C.UTF-8 | 8 |
| linear model | 100 | crossprod(m) | 2c758aff88bdfe84cc70e108c0d2afd1 | 33535653.798033081 | C.UTF-8 | 8 |
| quantiles | 5 | quantile(x) | f4be848d4401a98107c786f35e92cad5 | 0.0010030090270812437 | C.UTF-8 | 8 |
| sort text | 15 | sort(txt) | 11c9122ed5d282e6b71ab890beff7600 | \_x 10 9 a A b | C.UTF-8 | 8 |
| sort text | 15 | sort(txt, method = "radix") | 2023c0adc9efaaf8f82a233ab19e81f3 | 10 9 A B C Zoe | C.UTF-8 | 8 |
| sort text | 15 | dplyr::arrange() | 2023c0adc9efaaf8f82a233ab19e81f3 | 10 9 A B C Zoe | C.UTF-8 | 8 |
| random numbers after set.seed(1) | 1000 | runif(1000) | f029a0bd691684e17afc4fab43d04694 | 0.26550866314209998 | C.UTF-8 | 8 |
| random numbers after set.seed(1) | 1000 | rnorm(1000) | b181dedcfa1871e7cd8d5ad47da5aae0 | -0.62645381074233242 | C.UTF-8 | 8 |
| random numbers after set.seed(1) | 1000 | sample(1000) | fb8aae2a2536b47b3d21a87d10f1315a | 836 | C.UTF-8 | 8 |
| row sums | 10000 | signif(rowSums(m), 10) | 612dc6336643b94f0b4dcb3bdd673c83 | 523.87161479999997 | C.UTF-8 | 8 |
| linear model | 11 | signif(coef(lm(y \~ m)), 10) | 06871482d77b8c0fecc1ed478751ddb1 | 512.97448150000002 | C.UTF-8 | 8 |

## repeatable/runs.csv

Source: benchmark results `repeatable/runs.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | runs | distinct | max_diff |
|:---|:---|:---|:---|:---|:---|
| duckdb: row order of GROUP BY, 100,000 groups | 8e+06 | no ORDER BY | 8 | 8 | 99700 |
| duckdb: row order of GROUP BY, 100,000 groups | 8e+06 | ORDER BY k | 8 | 1 | 0 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | sum(x) | 8 | 8 | 1.397e-09 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | avg(x) | 8 | 8 | 4.547e-13 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | round(sum(x), 6) | 8 | 6 | 1e-06 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | fsum(x) | 8 | 1 | 0 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | favg(x) | 8 | 1 | 0 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | sum(x::DECIMAL(18,6)) | 8 | 1 | 0 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | stddev(x) | 8 | 8 | 3.979e-13 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | count(\*) | 8 | 1 | 0 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | sum(x), 1 thread | 8 | 1 | 0 |
| duckdb: aggregates of decimal numbers, with ORDER BY | 8e+06 | stddev(x), 1 thread | 8 | 1 | 0 |
| grouped sum while the thread count changes | 4e+06 | data.table: D\[, sum(x), keyby = g\] | 6 | 1 | 0 |
| grouped sum while the thread count changes | 4e+06 | collapse::fsum(x, g) | 6 | 1 | 0 |
| sum of one column while the thread count changes | 4e+06 | collapse::fsum(x, nthreads = ) | 6 | 3 | 3.576e-06 |
| sum of one column while the thread count changes | 4e+06 | arrow: sum(table\$x) | 6 | 1 | 0 |
| sum of one column while the thread count changes | 4e+06 | base::sum(x) | 6 | 1 | 0 |
| grouped sum while the thread count changes | 4e+06 | base::rowsum() | 6 | 1 | 0 |
| random numbers in a parallel map, 2 and 4 workers | 8 | no seed | 4 | 4 | 2.539 |
| random numbers in a parallel map, 2 and 4 workers | 8 | seed, one chunk per worker | 4 | 2 | 2.05 |
| random numbers in a parallel map, 2 and 4 workers | 8 | seed, always 4 chunks | 4 | 1 | 0 |

## startup/oversubscribe.csv

Source: benchmark results `startup/oversubscribe.csv` (run 2026-11-03; CI platforms: ).

| setting            |  wall | threads | workers | ncpu | date       |
|:-------------------|------:|--------:|--------:|-----:|:-----------|
| default (50% each) | 2.078 |       6 |       6 |   12 | 2026-11-03 |
| 1 thread each      | 1.548 |       1 |       6 |   12 | 2026-11-03 |
| all cpus each      | 9.458 |      12 |       6 |   12 | 2026-11-03 |

## startup/pkg_load_time.csv

Source: benchmark results `startup/pkg_load_time.csv` (R 4.6.2; run 2026-11-03; CI platforms: ).

| pkg        | attach_s | namespace_s | attach2_s | bare_rscript_s | r_version | date       |
|:-----------|---------:|------------:|----------:|---------------:|:----------|:-----------|
| targets    |    0.252 |       0.252 |     0.245 |          0.144 | 4.6.2     | 2026-11-03 |
| crew       |    0.231 |       0.226 |     0.224 |          0.144 | 4.6.2     | 2026-11-03 |
| dplyr      |    0.145 |       0.153 |     0.150 |          0.144 | 4.6.2     | 2026-11-03 |
| tidyverse  |       NA |          NA |        NA |          0.144 | 4.6.2     | 2026-11-03 |
| ggplot2    |       NA |          NA |        NA |          0.144 | 4.6.2     | 2026-11-03 |
| arrow      |    0.171 |       0.153 |     0.171 |          0.144 | 4.6.2     | 2026-11-03 |
| duckdb     |    0.193 |       0.158 |     0.161 |          0.144 | 4.6.2     | 2026-11-03 |
| sf         |       NA |          NA |        NA |          0.144 | 4.6.2     | 2026-11-03 |
| data.table |    0.028 |       0.026 |     0.029 |          0.144 | 4.6.2     | 2026-11-03 |
| collapse   |    0.054 |       0.049 |     0.055 |          0.144 | 4.6.2     | 2026-11-03 |
| qs2        |    0.049 |       0.061 |     0.054 |          0.144 | 4.6.2     | 2026-11-03 |

## storage/fidelity.csv

Source: benchmark results `storage/fidelity.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; CI platforms: 2026-12-23).

| task                       |   n | method      | status    |
|:---------------------------|----:|:------------|:----------|
| fidelity_df_rownames_attrs |   1 | rds         | identical |
| fidelity_df_rownames_attrs |   1 | qs2         | identical |
| fidelity_df_rownames_attrs |   1 | qd          | identical |
| fidelity_df_rownames_attrs |   1 | zap         | identical |
| fidelity_df_rownames_attrs |   1 | rws         | identical |
| fidelity_df_rownames_attrs |   1 | nanoparquet | lossy     |
| fidelity_df_rownames_attrs |   1 | arrow       | lossy     |
| fidelity_df_rownames_attrs |   1 | duckdb      | lossy     |
| fidelity_tibble            |   1 | rds         | identical |
| fidelity_tibble            |   1 | qs2         | identical |
| fidelity_tibble            |   1 | qd          | identical |
| fidelity_tibble            |   1 | zap         | identical |
| fidelity_tibble            |   1 | rws         | identical |
| fidelity_tibble            |   1 | nanoparquet | lossy     |
| fidelity_tibble            |   1 | arrow       | identical |
| fidelity_tibble            |   1 | duckdb      | lossy     |
| fidelity_list_col          |   1 | rds         | identical |
| fidelity_list_col          |   1 | qs2         | identical |
| fidelity_list_col          |   1 | qd          | identical |
| fidelity_list_col          |   1 | zap         | identical |
| fidelity_list_col          |   1 | rws         | identical |
| fidelity_list_col          |   1 | nanoparquet | ERROR     |
| fidelity_list_col          |   1 | arrow       | ERROR     |
| fidelity_list_col          |   1 | duckdb      | ERROR     |
| fidelity_grouped_df        |   1 | rds         | identical |
| fidelity_grouped_df        |   1 | qs2         | identical |
| fidelity_grouped_df        |   1 | qd          | identical |
| fidelity_grouped_df        |   1 | zap         | identical |
| fidelity_grouped_df        |   1 | rws         | identical |
| fidelity_grouped_df        |   1 | nanoparquet | lossy     |
| fidelity_grouped_df        |   1 | arrow       | identical |
| fidelity_grouped_df        |   1 | duckdb      | lossy     |
| fidelity_difftime_cplx_raw |   1 | rds         | identical |
| fidelity_difftime_cplx_raw |   1 | qs2         | identical |
| fidelity_difftime_cplx_raw |   1 | qd          | identical |
| fidelity_difftime_cplx_raw |   1 | zap         | identical |
| fidelity_difftime_cplx_raw |   1 | rws         | identical |
| fidelity_difftime_cplx_raw |   1 | nanoparquet | ERROR     |
| fidelity_difftime_cplx_raw |   1 | arrow       | ERROR     |
| fidelity_difftime_cplx_raw |   1 | duckdb      | ERROR     |
| fidelity_named_list        |   1 | rds         | identical |
| fidelity_named_list        |   1 | qs2         | identical |
| fidelity_named_list        |   1 | qd          | identical |
| fidelity_named_list        |   1 | zap         | identical |
| fidelity_named_list        |   1 | rws         | identical |
| fidelity_named_list        |   1 | nanoparquet | ERROR     |
| fidelity_named_list        |   1 | arrow       | ERROR     |
| fidelity_named_list        |   1 | duckdb      | lossy     |
| fidelity_s4_object         |   1 | rds         | identical |
| fidelity_s4_object         |   1 | qs2         | identical |
| fidelity_s4_object         |   1 | qd          | lossy     |
| fidelity_s4_object         |   1 | zap         | identical |
| fidelity_s4_object         |   1 | rws         | identical |
| fidelity_s4_object         |   1 | nanoparquet | ERROR     |
| fidelity_s4_object         |   1 | arrow       | ERROR     |
| fidelity_s4_object         |   1 | duckdb      | ERROR     |
| fidelity_formula           |   1 | rds         | identical |
| fidelity_formula           |   1 | qs2         | identical |
| fidelity_formula           |   1 | qd          | lossy     |
| fidelity_formula           |   1 | zap         | identical |
| fidelity_formula           |   1 | rws         | identical |
| fidelity_formula           |   1 | nanoparquet | ERROR     |
| fidelity_formula           |   1 | arrow       | ERROR     |
| fidelity_formula           |   1 | duckdb      | ERROR     |
| fidelity_closure           |   1 | rds         | identical |
| fidelity_closure           |   1 | qs2         | identical |
| fidelity_closure           |   1 | qd          | lossy     |
| fidelity_closure           |   1 | zap         | identical |
| fidelity_closure           |   1 | rws         | identical |
| fidelity_closure           |   1 | nanoparquet | ERROR     |
| fidelity_closure           |   1 | arrow       | ERROR     |
| fidelity_closure           |   1 | duckdb      | ERROR     |
| fidelity_environment       |   1 | rds         | lossy     |
| fidelity_environment       |   1 | qs2         | lossy     |
| fidelity_environment       |   1 | qd          | lossy     |
| fidelity_environment       |   1 | zap         | lossy     |
| fidelity_environment       |   1 | rws         | lossy     |
| fidelity_environment       |   1 | nanoparquet | ERROR     |
| fidelity_environment       |   1 | arrow       | ERROR     |
| fidelity_environment       |   1 | duckdb      | ERROR     |

## storage/models.csv

Source: benchmark results `storage/models.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | file_mb | identical_to_ref |
|:---|---:|:---|---:|---:|---:|:---|
| lm_write | 2e+05 | as_fitted | 0.0388100 | 2.396 | 30.95000 | TRUE |
| lm_write | 2e+05 | axe_env | 0.0252300 | 1.558 | 16.11000 | TRUE |
| lm_write | 2e+05 | butcher | 0.0207000 | 1.278 | 14.82000 | TRUE |
| lm_write | 2e+05 | clean_formula_env | 0.0231800 | 1.431 | 16.11000 | TRUE |
| lm_write | 2e+05 | clean_formula_env_model_FALSE | 0.0161900 | 1.000 | 9.36000 | TRUE |
| lm_read | 2e+05 | as_fitted | 0.0242200 | 2.103 | 30.95000 | TRUE |
| lm_read | 2e+05 | axe_env | 0.0151600 | 1.317 | 16.11000 | TRUE |
| lm_read | 2e+05 | butcher | 0.0137500 | 1.195 | 14.82000 | TRUE |
| lm_read | 2e+05 | clean_formula_env | 0.0149200 | 1.296 | 16.11000 | TRUE |
| lm_read | 2e+05 | clean_formula_env_model_FALSE | 0.0115100 | 1.000 | 9.36000 | TRUE |
| glm_write | 2e+05 | as_fitted | 0.0567100 | 1.558 | 39.54000 | TRUE |
| glm_write | 2e+05 | axe_env | 0.0614600 | 1.688 | 39.59000 | TRUE |
| glm_write | 2e+05 | butcher | 0.0523600 | 1.438 | 31.65000 | TRUE |
| glm_write | 2e+05 | clean_formula_env | 0.0364100 | 1.000 | 24.67000 | TRUE |
| glm_write | 2e+05 | clean_formula_env_model_FALSE | 0.0366600 | 1.007 | 19.27000 | TRUE |
| glm_read | 2e+05 | as_fitted | 0.0309100 | 1.634 | 39.54000 | TRUE |
| glm_read | 2e+05 | axe_env | 0.0316900 | 1.675 | 39.59000 | TRUE |
| glm_read | 2e+05 | butcher | 0.0277700 | 1.468 | 31.65000 | TRUE |
| glm_read | 2e+05 | clean_formula_env | 0.0219100 | 1.158 | 24.67000 | TRUE |
| glm_read | 2e+05 | clean_formula_env_model_FALSE | 0.0189200 | 1.000 | 19.27000 | TRUE |
| ggmeans_write | 2e+05 | plot_built_in_data_function | 0.0390600 | 215.100 | 15.17000 | TRUE |
| ggmeans_write | 2e+05 | plot_built_by_small_function | 0.0049960 | 27.520 | 0.10340 | TRUE |
| ggmeans_write | 2e+05 | plot_data_only_drawn_later | 0.0001815 | 1.000 | 0.00021 | TRUE |
| ggmeans_write | 2e+05 | png_file | 0.0478200 | 263.400 | 0.00901 | NA |
| ggmeans_read | 2e+05 | plot_built_in_data_function | 0.0273700 | 268.600 | 15.17000 | TRUE |
| ggmeans_read | 2e+05 | plot_built_by_small_function | 0.0027180 | 26.670 | 0.10340 | TRUE |
| ggmeans_read | 2e+05 | plot_data_only_drawn_later | 0.0001019 | 1.000 | 0.00021 | TRUE |
| ggpoints_write | 2e+05 | plot_built_in_data_function | 0.0767000 | 31.140 | 29.02000 | TRUE |
| ggpoints_write | 2e+05 | plot_built_by_small_function | 0.0150200 | 6.096 | 8.26200 | TRUE |
| ggpoints_write | 2e+05 | plot_data_only_drawn_later | 0.0024630 | 1.000 | 2.71100 | TRUE |
| ggpoints_write | 2e+05 | png_file | 1.0090000 | 409.500 | 0.17850 | NA |
| ggpoints_read | 2e+05 | plot_built_in_data_function | 0.0484200 | 34.060 | 29.02000 | TRUE |
| ggpoints_read | 2e+05 | plot_built_by_small_function | 0.0065500 | 4.607 | 8.26200 | TRUE |
| ggpoints_read | 2e+05 | plot_data_only_drawn_later | 0.0014220 | 1.000 | 2.71100 | TRUE |

## storage/plots.csv

Source: benchmark results `storage/plots.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| scatter plot of 500,000 points to a PNG file | 5e+05 | geom_point() | 2.4870 | 17.020 | TRUE |
| scatter plot of 500,000 points to a PNG file | 5e+05 | geom_point(shape = ".") | 0.6678 | 4.571 | FALSE |
| scatter plot of 500,000 points to a PNG file | 5e+05 | geom_bin2d(bins = 200) | 0.2791 | 1.910 | FALSE |
| scatter plot of 500,000 points to a PNG file | 5e+05 | geom_point() on a sample of 20,000 | 0.1461 | 1.000 | FALSE |

## storage/storage_rss.csv

Source: benchmark results `storage/storage_rss.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; CI platforms: 2026-12-23).

| task | n | method | peak_rss_mb | net_rss_mb |
|:---|---:|:---|---:|---:|
| a_peak_rss_read | 2500000 | qs2_full@full.qs2 | 400.5 | 232.400 |
| a_peak_rss_read | 2500000 | qs2_full_cols@full.qs2 | 403.1 | 235.000 |
| a_peak_rss_read | 2500000 | qs2_full_cols_1t@full.qs2 | 303.9 | 135.700 |
| a_peak_rss_read | 2500000 | np_full@rg122880_unsorted.parquet | 380.1 | 212.000 |
| a_peak_rss_read | 2500000 | np_cols@rg122880_unsorted.parquet | 206.8 | 38.640 |
| a_peak_rss_read | 2500000 | arrow_full@rg122880_unsorted.parquet | 516.1 | 348.000 |
| a_peak_rss_read | 2500000 | arrow_cols@rg122880_unsorted.parquet | 239.3 | 71.140 |
| a_peak_rss_read | 2500000 | duck_cols@rg122880_unsorted.parquet | 285.6 | 117.500 |
| a_peak_rss_read | 2500000 | duck_cols_1t@rg122880_unsorted.parquet | 252.9 | 84.750 |
| a_peak_rss_read | 2500000 | arrow_cols_1t@rg122880_unsorted.parquet | 244.2 | 76.080 |
| a_peak_rss_read | 2500000 | arrow_filter@rg122880_unsorted.parquet | 440.3 | 272.200 |
| a_peak_rss_read | 2500000 | duck_filter@rg122880_unsorted.parquet | 430.8 | 262.700 |
| a_peak_rss_read | 2500000 | arrow_filter@rg122880_sorted.parquet | 196.8 | 28.690 |
| a_peak_rss_read | 2500000 | duck_filter@rg122880_sorted.parquet | 204.1 | 35.970 |
| a_peak_rss_read | 2500000 | np_full_filter@rg122880_sorted.parquet | 390.6 | 222.500 |
| a_peak_rss_read | 2500000 | qs2_full_filter@full.qs2 | 414.3 | 246.100 |
| b_peak_rss_read | 150000 | qs2_full@full.qs2 | 304.5 | 136.300 |
| b_peak_rss_read | 150000 | qs2_full_cols@full.qs2 | 320.9 | 152.700 |
| b_peak_rss_read | 150000 | qs2_full_cols_1t@full.qs2 | 202.8 | 34.560 |
| b_peak_rss_read | 150000 | np_full@rg122880_unsorted.parquet | 323.2 | 155.000 |
| b_peak_rss_read | 150000 | np_cols@rg122880_unsorted.parquet | 173.2 | 5.031 |
| b_peak_rss_read | 150000 | arrow_full@rg122880_unsorted.parquet | 714.3 | 546.100 |
| b_peak_rss_read | 150000 | arrow_cols@rg122880_unsorted.parquet | 174.0 | 5.781 |
| b_peak_rss_read | 150000 | duck_cols@rg122880_unsorted.parquet | 190.0 | 21.770 |
| b_peak_rss_read | 150000 | duck_cols_1t@rg122880_unsorted.parquet | 190.4 | 22.170 |
| b_peak_rss_read | 150000 | arrow_cols_1t@rg122880_unsorted.parquet | 171.7 | 3.484 |
| b_peak_rss_read | 150000 | arrow_filter@rg122880_unsorted.parquet | 599.5 | 431.300 |
| b_peak_rss_read | 150000 | duck_filter@rg122880_unsorted.parquet | 246.5 | 78.280 |
| b_peak_rss_read | 150000 | arrow_filter@rg122880_sorted.parquet | 541.1 | 372.900 |
| b_peak_rss_read | 150000 | duck_filter@rg122880_sorted.parquet | 221.8 | 53.580 |
| b_peak_rss_read | 150000 | np_full_filter@rg122880_sorted.parquet | 323.6 | 155.400 |
| b_peak_rss_read | 150000 | qs2_full_filter@full.qs2 | 323.0 | 154.800 |

## storage/storage.csv

Source: benchmark results `storage/storage.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | file_mb | identical_to_ref |
|:---|---:|:---|---:|---:|---:|:---|
| a_numdf_write | 2.5e+06 | rds_gzip | 5.830e+00 | 112.900 | 101.90 | TRUE |
| a_numdf_write | 2.5e+06 | rds_none | 9.974e-02 | 1.932 | 133.50 | TRUE |
| a_numdf_write | 2.5e+06 | qs2_t1 | 2.612e-01 | 5.058 | 94.06 | TRUE |
| a_numdf_write | 2.5e+06 | qs2_t4 | 8.984e-02 | 1.740 | 94.06 | TRUE |
| a_numdf_write | 2.5e+06 | qs2_t1_l1 | 1.683e-01 | 3.259 | 96.65 | TRUE |
| a_numdf_write | 2.5e+06 | qs2_t4_l1 | 5.163e-02 | 1.000 | 96.65 | TRUE |
| a_numdf_write | 2.5e+06 | qd_t1 | 2.833e-01 | 5.487 | 94.09 | TRUE |
| a_numdf_write | 2.5e+06 | qd_t4 | 8.230e-02 | 1.594 | 94.09 | TRUE |
| a_numdf_write | 2.5e+06 | zap | 1.773e-01 | 3.434 | 90.60 | TRUE |
| a_numdf_write | 2.5e+06 | rws | 9.850e-02 | 1.908 | 88.11 | TRUE |
| a_numdf_write | 2.5e+06 | rws_fast | 9.403e-02 | 1.821 | 88.11 | TRUE |
| a_numdf_write | 2.5e+06 | rws_compact | 3.373e-01 | 6.533 | 88.11 | TRUE |
| a_numdf_write | 2.5e+06 | rws_none | 5.699e-02 | 1.104 | 133.50 | TRUE |
| a_numdf_write | 2.5e+06 | np_snappy | 3.194e-01 | 6.187 | 122.00 | FALSE |
| a_numdf_write | 2.5e+06 | np_zstd | 2.633e-01 | 5.100 | 127.30 | FALSE |
| a_numdf_write | 2.5e+06 | arrow_snappy | 3.122e-01 | 6.046 | 130.60 | FALSE |
| a_numdf_write | 2.5e+06 | arrow_zstd | 3.724e-01 | 7.213 | 117.10 | FALSE |
| a_numdf_write | 2.5e+06 | duck_zstd | 4.339e-01 | 8.404 | 106.30 | TRUE |
| a_numdf_write | 2.5e+06 | arrow_zstd_1t | 3.883e-01 | 7.520 | 117.10 | FALSE |
| a_numdf_write | 2.5e+06 | duck_zstd_1t | 4.339e-01 | 8.404 | 106.30 | TRUE |
| a_numdf_read | 2.5e+06 | rds_gzip | 3.045e-01 | 16.420 | 101.90 | TRUE |
| a_numdf_read | 2.5e+06 | rds_none | 8.442e-02 | 4.553 | 133.50 | TRUE |
| a_numdf_read | 2.5e+06 | qs2_t1 | 9.353e-02 | 5.045 | 94.06 | TRUE |
| a_numdf_read | 2.5e+06 | qs2_t4 | 3.784e-02 | 2.041 | 94.06 | TRUE |
| a_numdf_read | 2.5e+06 | qs2_t1_l1 | 8.143e-02 | 4.392 | 96.65 | TRUE |
| a_numdf_read | 2.5e+06 | qs2_t4_l1 | 3.533e-02 | 1.906 | 96.65 | TRUE |
| a_numdf_read | 2.5e+06 | qd_t1 | 9.270e-02 | 5.000 | 94.09 | TRUE |
| a_numdf_read | 2.5e+06 | qd_t4 | 3.771e-02 | 2.034 | 94.09 | TRUE |
| a_numdf_read | 2.5e+06 | zap | 9.256e-02 | 4.992 | 90.60 | TRUE |
| a_numdf_read | 2.5e+06 | rws | 4.217e-02 | 2.275 | 88.11 | TRUE |
| a_numdf_read | 2.5e+06 | rws_fast | 4.255e-02 | 2.295 | 88.11 | TRUE |
| a_numdf_read | 2.5e+06 | rws_compact | 4.412e-02 | 2.380 | 88.11 | TRUE |
| a_numdf_read | 2.5e+06 | rws_none | 2.614e-02 | 1.410 | 133.50 | TRUE |
| a_numdf_read | 2.5e+06 | np_snappy | 5.601e-02 | 3.021 | 122.00 | FALSE |
| a_numdf_read | 2.5e+06 | np_zstd | 3.293e-02 | 1.776 | 127.30 | FALSE |
| a_numdf_read | 2.5e+06 | arrow_snappy | 1.854e-02 | 1.000 | 130.60 | FALSE |
| a_numdf_read | 2.5e+06 | arrow_zstd | 2.288e-02 | 1.234 | 117.10 | FALSE |
| a_numdf_read | 2.5e+06 | duck_zstd | 1.440e-01 | 7.766 | 106.30 | TRUE |
| a_numdf_read | 2.5e+06 | arrow_zstd_1t | 1.130e-01 | 6.094 | 117.10 | FALSE |
| a_numdf_read | 2.5e+06 | duck_zstd_1t | 1.424e-01 | 7.679 | 106.30 | TRUE |
| b_chartbl_write | 1.0e+05 | rds_gzip | 1.772e+00 | 167.700 | 29.26 | TRUE |
| b_chartbl_write | 1.0e+05 | rds_none | 7.058e-02 | 6.680 | 87.92 | TRUE |
| b_chartbl_write | 1.0e+05 | qs2_t1 | 3.011e-01 | 28.490 | 25.18 | TRUE |
| b_chartbl_write | 1.0e+05 | qs2_t4 | 8.384e-02 | 7.935 | 25.18 | TRUE |
| b_chartbl_write | 1.0e+05 | qs2_t1_l1 | 2.421e-01 | 22.910 | 28.13 | TRUE |
| b_chartbl_write | 1.0e+05 | qs2_t4_l1 | 7.214e-02 | 6.827 | 28.13 | TRUE |
| b_chartbl_write | 1.0e+05 | qd_t1 | 3.220e-01 | 30.470 | 25.00 | TRUE |
| b_chartbl_write | 1.0e+05 | qd_t4 | 8.270e-02 | 7.827 | 25.00 | TRUE |
| b_chartbl_write | 1.0e+05 | qd_t1_noalt | 2.928e-01 | 27.710 | 25.00 | TRUE |
| b_chartbl_write | 1.0e+05 | zap | 2.926e-01 | 27.690 | 22.51 | TRUE |
| b_chartbl_write | 1.0e+05 | rws | 5.102e-02 | 4.829 | 6.46 | TRUE |
| b_chartbl_write | 1.0e+05 | rws_fast | 4.913e-02 | 4.650 | 6.58 | TRUE |
| b_chartbl_write | 1.0e+05 | rws_compact | 1.305e+00 | 123.500 | 5.58 | TRUE |
| b_chartbl_write | 1.0e+05 | rws_none | 1.057e-02 | 1.000 | 19.42 | TRUE |
| b_chartbl_write | 1.0e+05 | np_snappy | 1.802e-01 | 17.060 | 43.03 | FALSE |
| b_chartbl_write | 1.0e+05 | np_zstd | 4.120e-02 | 3.899 | 86.60 | FALSE |
| b_chartbl_write | 1.0e+05 | arrow_snappy | 2.141e-01 | 20.260 | 42.74 | TRUE |
| b_chartbl_write | 1.0e+05 | arrow_zstd | 3.108e-01 | 29.410 | 28.40 | TRUE |
| b_chartbl_write | 1.0e+05 | duck_zstd | 1.285e-01 | 12.160 | 6.19 | FALSE |
| b_chartbl_write | 1.0e+05 | arrow_zstd_1t | 3.132e-01 | 29.640 | 28.40 | TRUE |
| b_chartbl_write | 1.0e+05 | duck_zstd_1t | 1.258e-01 | 11.900 | 6.19 | FALSE |
| b_chartbl_read | 1.0e+05 | rds_gzip | 2.797e-01 | 12.450 | 29.26 | TRUE |
| b_chartbl_read | 1.0e+05 | rds_none | 1.181e-01 | 5.257 | 87.92 | TRUE |
| b_chartbl_read | 1.0e+05 | qs2_t1 | 1.549e-01 | 6.895 | 25.18 | TRUE |
| b_chartbl_read | 1.0e+05 | qs2_t4 | 9.912e-02 | 4.413 | 25.18 | TRUE |
| b_chartbl_read | 1.0e+05 | qs2_t1_l1 | 1.618e-01 | 7.202 | 28.13 | TRUE |
| b_chartbl_read | 1.0e+05 | qs2_t4_l1 | 9.522e-02 | 4.240 | 28.13 | TRUE |
| b_chartbl_read | 1.0e+05 | qd_t1 | 6.648e-02 | 2.960 | 25.00 | TRUE |
| b_chartbl_read | 1.0e+05 | qd_t4 | 2.246e-02 | 1.000 | 25.00 | TRUE |
| b_chartbl_read | 1.0e+05 | qd_t1_noalt | 1.502e-01 | 6.688 | 25.00 | TRUE |
| b_chartbl_read | 1.0e+05 | zap | 1.976e-01 | 8.798 | 22.51 | TRUE |
| b_chartbl_read | 1.0e+05 | rws | 3.687e-02 | 1.642 | 6.46 | TRUE |
| b_chartbl_read | 1.0e+05 | rws_fast | 3.833e-02 | 1.707 | 6.58 | TRUE |
| b_chartbl_read | 1.0e+05 | rws_compact | 5.270e-02 | 2.347 | 5.58 | TRUE |
| b_chartbl_read | 1.0e+05 | rws_none | 2.545e-02 | 1.133 | 19.42 | TRUE |
| b_chartbl_read | 1.0e+05 | np_snappy | 1.460e-01 | 6.502 | 43.03 | FALSE |
| b_chartbl_read | 1.0e+05 | np_zstd | 1.089e-01 | 4.851 | 86.60 | FALSE |
| b_chartbl_read | 1.0e+05 | arrow_snappy | 3.368e-02 | 1.500 | 42.74 | TRUE |
| b_chartbl_read | 1.0e+05 | arrow_zstd | 6.446e-02 | 2.870 | 28.40 | TRUE |
| b_chartbl_read | 1.0e+05 | duck_zstd | 1.379e-01 | 6.138 | 6.19 | FALSE |
| b_chartbl_read | 1.0e+05 | arrow_zstd_1t | 7.078e-02 | 3.152 | 28.40 | TRUE |
| b_chartbl_read | 1.0e+05 | duck_zstd_1t | 1.334e-01 | 5.938 | 6.19 | FALSE |
| c_listdf_write | 1.0e+05 | rds_gzip | 8.711e-01 | 14.000 | 11.29 | TRUE |
| c_listdf_write | 1.0e+05 | rds_none | 2.293e-01 | 3.684 | 33.09 | TRUE |
| c_listdf_write | 1.0e+05 | qs2_t1 | 1.336e-01 | 2.146 | 10.38 | TRUE |
| c_listdf_write | 1.0e+05 | qs2_t4 | 7.652e-02 | 1.230 | 10.38 | TRUE |
| c_listdf_write | 1.0e+05 | qs2_t1_l1 | 1.202e-01 | 1.931 | 10.52 | TRUE |
| c_listdf_write | 1.0e+05 | qs2_t4_l1 | 7.434e-02 | 1.195 | 10.52 | TRUE |
| c_listdf_write | 1.0e+05 | qd_t1 | 8.847e-02 | 1.422 | 8.95 | TRUE |
| c_listdf_write | 1.0e+05 | qd_t4 | 6.358e-02 | 1.022 | 8.95 | TRUE |
| c_listdf_write | 1.0e+05 | zap | 4.871e-01 | 7.827 | 10.08 | TRUE |
| c_listdf_write | 1.0e+05 | rws | 1.170e-01 | 1.880 | 8.34 | TRUE |
| c_listdf_write | 1.0e+05 | rws_fast | 9.267e-02 | 1.489 | 10.14 | TRUE |
| c_listdf_write | 1.0e+05 | rws_compact | 1.290e-01 | 2.073 | 8.34 | TRUE |
| c_listdf_write | 1.0e+05 | rws_none | 6.223e-02 | 1.000 | 15.45 | TRUE |
| c_listdf_read | 1.0e+05 | rds_gzip | 2.996e-01 | 9.024 | 11.29 | TRUE |
| c_listdf_read | 1.0e+05 | rds_none | 2.362e-01 | 7.116 | 33.09 | TRUE |
| c_listdf_read | 1.0e+05 | qs2_t1 | 9.049e-02 | 2.726 | 10.38 | TRUE |
| c_listdf_read | 1.0e+05 | qs2_t4 | 7.321e-02 | 2.205 | 10.38 | TRUE |
| c_listdf_read | 1.0e+05 | qs2_t1_l1 | 8.931e-02 | 2.690 | 10.52 | TRUE |
| c_listdf_read | 1.0e+05 | qs2_t4_l1 | 7.383e-02 | 2.224 | 10.52 | TRUE |
| c_listdf_read | 1.0e+05 | qd_t1 | 7.145e-02 | 2.152 | 8.95 | TRUE |
| c_listdf_read | 1.0e+05 | qd_t4 | 6.219e-02 | 1.873 | 8.95 | TRUE |
| c_listdf_read | 1.0e+05 | zap | 1.742e-01 | 5.249 | 10.08 | TRUE |
| c_listdf_read | 1.0e+05 | rws | 4.049e-02 | 1.220 | 8.34 | TRUE |
| c_listdf_read | 1.0e+05 | rws_fast | 4.320e-02 | 1.301 | 10.14 | TRUE |
| c_listdf_read | 1.0e+05 | rws_compact | 3.916e-02 | 1.180 | 8.34 | TRUE |
| c_listdf_read | 1.0e+05 | rws_none | 3.320e-02 | 1.000 | 15.45 | TRUE |
| c_listcol_write | 1.0e+05 | rds_gzip | 9.251e-01 | 14.310 | 11.29 | TRUE |
| c_listcol_write | 1.0e+05 | rds_none | 2.302e-01 | 3.560 | 33.09 | TRUE |
| c_listcol_write | 1.0e+05 | qs2_t1 | 1.372e-01 | 2.121 | 10.38 | TRUE |
| c_listcol_write | 1.0e+05 | qs2_t4 | 7.729e-02 | 1.195 | 10.38 | TRUE |
| c_listcol_write | 1.0e+05 | qs2_t1_l1 | 1.229e-01 | 1.900 | 10.52 | TRUE |
| c_listcol_write | 1.0e+05 | qs2_t4_l1 | 7.789e-02 | 1.205 | 10.52 | TRUE |
| c_listcol_write | 1.0e+05 | qd_t1 | 9.252e-02 | 1.431 | 9.20 | TRUE |
| c_listcol_write | 1.0e+05 | qd_t4 | 6.555e-02 | 1.014 | 9.20 | TRUE |
| c_listcol_write | 1.0e+05 | zap | 4.884e-01 | 7.552 | 10.08 | TRUE |
| c_listcol_write | 1.0e+05 | rws | 1.143e-01 | 1.767 | 8.34 | TRUE |
| c_listcol_write | 1.0e+05 | rws_fast | 9.562e-02 | 1.479 | 10.14 | TRUE |
| c_listcol_write | 1.0e+05 | rws_compact | 1.295e-01 | 2.003 | 8.34 | TRUE |
| c_listcol_write | 1.0e+05 | rws_none | 6.466e-02 | 1.000 | 15.45 | TRUE |
| c_listcol_write | 1.0e+05 | arrow_zstd | 1.688e-01 | 2.610 | 9.44 | FALSE |
| c_listcol_write | 1.0e+05 | duck_zstd | 1.529e+00 | 23.640 | 8.99 | FALSE |
| c_listcol_read | 1.0e+05 | rds_gzip | 2.965e-01 | 8.769 | 11.29 | TRUE |
| c_listcol_read | 1.0e+05 | rds_none | 2.301e-01 | 6.806 | 33.09 | TRUE |
| c_listcol_read | 1.0e+05 | qs2_t1 | 9.075e-02 | 2.684 | 10.38 | TRUE |
| c_listcol_read | 1.0e+05 | qs2_t4 | 7.473e-02 | 2.210 | 10.38 | TRUE |
| c_listcol_read | 1.0e+05 | qs2_t1_l1 | 9.104e-02 | 2.693 | 10.52 | TRUE |
| c_listcol_read | 1.0e+05 | qs2_t4_l1 | 7.418e-02 | 2.194 | 10.52 | TRUE |
| c_listcol_read | 1.0e+05 | qd_t1 | 7.227e-02 | 2.137 | 9.20 | TRUE |
| c_listcol_read | 1.0e+05 | qd_t4 | 6.172e-02 | 1.825 | 9.20 | TRUE |
| c_listcol_read | 1.0e+05 | zap | 1.828e-01 | 5.405 | 10.08 | TRUE |
| c_listcol_read | 1.0e+05 | rws | 3.994e-02 | 1.181 | 8.34 | TRUE |
| c_listcol_read | 1.0e+05 | rws_fast | 4.325e-02 | 1.279 | 10.14 | TRUE |
| c_listcol_read | 1.0e+05 | rws_compact | 3.979e-02 | 1.177 | 8.34 | TRUE |
| c_listcol_read | 1.0e+05 | rws_none | 3.381e-02 | 1.000 | 15.45 | TRUE |
| c_listcol_read | 1.0e+05 | arrow_zstd | 6.897e-01 | 20.400 | 9.44 | FALSE |
| c_listcol_read | 1.0e+05 | duck_zstd | 2.689e-01 | 7.953 | 8.99 | FALSE |
| c_listcol_write | 1.0e+05 | np_zstd | NA | NA | NA | NA |
| d_matrix_write | 2.5e+07 | rds_gzip | 4.926e+00 | 114.700 | 183.10 | TRUE |
| d_matrix_write | 2.5e+07 | rds_none | 1.346e-01 | 3.135 | 190.70 | TRUE |
| d_matrix_write | 2.5e+07 | qs2_t1 | 1.430e-01 | 3.330 | 168.10 | TRUE |
| d_matrix_write | 2.5e+07 | qs2_t4 | 5.970e-02 | 1.390 | 168.10 | TRUE |
| d_matrix_write | 2.5e+07 | qs2_t1_l1 | 1.317e-01 | 3.066 | 168.20 | TRUE |
| d_matrix_write | 2.5e+07 | qs2_t4_l1 | 5.958e-02 | 1.387 | 168.20 | TRUE |
| d_matrix_write | 2.5e+07 | qd_t1 | 1.823e-01 | 4.243 | 168.10 | TRUE |
| d_matrix_write | 2.5e+07 | qd_t4 | 5.919e-02 | 1.378 | 168.10 | TRUE |
| d_matrix_write | 2.5e+07 | zap | 1.826e-01 | 4.251 | 170.00 | TRUE |
| d_matrix_write | 2.5e+07 | rws | 1.565e-01 | 3.644 | 168.30 | TRUE |
| d_matrix_write | 2.5e+07 | rws_fast | 1.472e-01 | 3.426 | 168.30 | TRUE |
| d_matrix_write | 2.5e+07 | rws_compact | 2.973e-01 | 6.921 | 168.30 | TRUE |
| d_matrix_write | 2.5e+07 | rws_none | 4.295e-02 | 1.000 | 190.70 | TRUE |
| d_matrix_write | 2.5e+07 | np_zstd_df | 1.022e+00 | 23.800 | 191.50 | FALSE |
| d_matrix_write | 2.5e+07 | arrow_zstd_df | 1.061e+00 | 24.700 | 222.40 | FALSE |
| d_matrix_read | 2.5e+07 | rds_gzip | 5.013e-01 | 12.480 | 183.10 | TRUE |
| d_matrix_read | 2.5e+07 | rds_none | 1.133e-01 | 2.821 | 190.70 | TRUE |
| d_matrix_read | 2.5e+07 | qs2_t1 | 8.662e-02 | 2.157 | 168.10 | TRUE |
| d_matrix_read | 2.5e+07 | qs2_t4 | 4.324e-02 | 1.077 | 168.10 | TRUE |
| d_matrix_read | 2.5e+07 | qs2_t1_l1 | 8.995e-02 | 2.240 | 168.20 | TRUE |
| d_matrix_read | 2.5e+07 | qs2_t4_l1 | 4.434e-02 | 1.104 | 168.20 | TRUE |
| d_matrix_read | 2.5e+07 | qd_t1 | 8.702e-02 | 2.167 | 168.10 | TRUE |
| d_matrix_read | 2.5e+07 | qd_t4 | 4.371e-02 | 1.088 | 168.10 | TRUE |
| d_matrix_read | 2.5e+07 | zap | 1.342e-01 | 3.342 | 170.00 | TRUE |
| d_matrix_read | 2.5e+07 | rws | 7.132e-02 | 1.776 | 168.30 | TRUE |
| d_matrix_read | 2.5e+07 | rws_fast | 7.085e-02 | 1.764 | 168.30 | TRUE |
| d_matrix_read | 2.5e+07 | rws_compact | 7.337e-02 | 1.827 | 168.30 | TRUE |
| d_matrix_read | 2.5e+07 | rws_none | 4.016e-02 | 1.000 | 190.70 | TRUE |
| d_matrix_read | 2.5e+07 | np_zstd_df | 1.155e-01 | 2.875 | 191.50 | FALSE |
| d_matrix_read | 2.5e+07 | arrow_zstd_df | 3.805e-01 | 9.473 | 222.40 | FALSE |
| e_model_write | 1.0e+00 | rds_gzip | 3.468e+00 | 41.070 | 94.69 | TRUE |
| e_model_write | 1.0e+00 | rds_none | 4.153e-01 | 4.918 | 114.40 | TRUE |
| e_model_write | 1.0e+00 | qs2_t1 | 2.494e-01 | 2.953 | 86.72 | TRUE |
| e_model_write | 1.0e+00 | qs2_t4 | 1.273e-01 | 1.508 | 86.72 | TRUE |
| e_model_write | 1.0e+00 | qd_t1 | 8.444e-02 | 1.000 | 33.77 | FALSE |
| e_model_write | 1.0e+00 | zap | 3.688e-01 | 4.368 | 88.86 | TRUE |
| e_model_write | 1.0e+00 | rws | 1.602e-01 | 1.898 | 40.48 | TRUE |
| e_model_read | 1.0e+00 | rds_gzip | 7.092e-01 | 17.550 | 94.69 | TRUE |
| e_model_read | 1.0e+00 | rds_none | 4.610e-01 | 11.410 | 114.40 | TRUE |
| e_model_read | 1.0e+00 | qs2_t1 | 2.099e-01 | 5.193 | 86.72 | TRUE |
| e_model_read | 1.0e+00 | qs2_t4 | 1.514e-01 | 3.748 | 86.72 | TRUE |
| e_model_read | 1.0e+00 | qd_t1 | 4.041e-02 | 1.000 | 33.77 | FALSE |
| e_model_read | 1.0e+00 | zap | 2.421e-01 | 5.991 | 88.86 | TRUE |
| e_model_read | 1.0e+00 | rws | 6.565e-02 | 1.625 | 40.48 | TRUE |
| e_model_write | 1.0e+00 | np_zstd | NA | NA | NA | NA |
| e_model_write | 1.0e+00 | arrow_zstd | NA | NA | NA | NA |
| f_shared10_write | 1.0e+06 | rds_none | 2.059e-01 | 17.050 | 267.00 | TRUE |
| f_shared10_write | 1.0e+06 | qs2_t1 | 2.553e-01 | 21.140 | 210.40 | TRUE |
| f_shared10_write | 1.0e+06 | qs2_t4 | 7.801e-02 | 6.460 | 210.40 | TRUE |
| f_shared10_write | 1.0e+06 | qd_t1 | 2.290e-01 | 18.960 | 209.70 | TRUE |
| f_shared10_write | 1.0e+06 | zap | 3.988e-01 | 33.020 | 213.00 | TRUE |
| f_shared10_write | 1.0e+06 | rws | 2.029e-02 | 1.680 | 21.00 | TRUE |
| f_shared10_write | 1.0e+06 | rws_fast | 1.956e-02 | 1.620 | 21.00 | TRUE |
| f_shared10_write | 1.0e+06 | rws_none | 1.208e-02 | 1.000 | 26.70 | TRUE |
| f_shared10_read | 1.0e+06 | rds_none | 1.681e-01 | 31.730 | 267.00 | TRUE |
| f_shared10_read | 1.0e+06 | qs2_t1 | 1.251e-01 | 23.610 | 210.40 | TRUE |
| f_shared10_read | 1.0e+06 | qs2_t4 | 5.647e-02 | 10.660 | 210.40 | TRUE |
| f_shared10_read | 1.0e+06 | qd_t1 | 1.138e-01 | 21.480 | 209.70 | TRUE |
| f_shared10_read | 1.0e+06 | zap | 2.040e-01 | 38.500 | 213.00 | TRUE |
| f_shared10_read | 1.0e+06 | rws | 1.026e-02 | 1.937 | 21.00 | TRUE |
| f_shared10_read | 1.0e+06 | rws_fast | 1.046e-02 | 1.973 | 21.00 | TRUE |
| f_shared10_read | 1.0e+06 | rws_none | 5.298e-03 | 1.000 | 26.70 | TRUE |
| a_numdf_threads_write | 2.5e+06 | qs2_t1 | 2.677e-01 | 3.452 | 94.06 | TRUE |
| a_numdf_threads_write | 2.5e+06 | qs2_t4 | 7.868e-02 | 1.014 | 94.06 | TRUE |
| a_numdf_threads_write | 2.5e+06 | qd_t1 | 2.730e-01 | 3.520 | 94.09 | TRUE |
| a_numdf_threads_write | 2.5e+06 | qd_t4 | 7.756e-02 | 1.000 | 94.09 | TRUE |
| a_numdf_threads_write | 2.5e+06 | arrow_zstd | 3.845e-01 | 4.957 | 117.10 | FALSE |
| a_numdf_threads_write | 2.5e+06 | arrow_zstd_1t | 3.951e-01 | 5.094 | 117.10 | FALSE |
| a_numdf_threads_write | 2.5e+06 | duck_zstd | 4.356e-01 | 5.616 | 106.30 | TRUE |
| a_numdf_threads_write | 2.5e+06 | duck_zstd_1t | 4.381e-01 | 5.648 | 106.30 | TRUE |
| a_numdf_threads_write | 2.5e+06 | np_zstd | 2.600e-01 | 3.352 | 127.30 | FALSE |
| a_numdf_threads_read | 2.5e+06 | qs2_t1 | 9.343e-02 | 3.753 | 94.06 | TRUE |
| a_numdf_threads_read | 2.5e+06 | qs2_t4 | 3.963e-02 | 1.592 | 94.06 | TRUE |
| a_numdf_threads_read | 2.5e+06 | qd_t1 | 9.320e-02 | 3.744 | 94.09 | TRUE |
| a_numdf_threads_read | 2.5e+06 | qd_t4 | 3.772e-02 | 1.515 | 94.09 | TRUE |
| a_numdf_threads_read | 2.5e+06 | arrow_zstd | 2.489e-02 | 1.000 | 117.10 | FALSE |
| a_numdf_threads_read | 2.5e+06 | arrow_zstd_1t | 1.140e-01 | 4.578 | 117.10 | FALSE |
| a_numdf_threads_read | 2.5e+06 | duck_zstd | 1.430e-01 | 5.743 | 106.30 | TRUE |
| a_numdf_threads_read | 2.5e+06 | duck_zstd_1t | 1.449e-01 | 5.820 | 106.30 | TRUE |
| a_numdf_threads_read | 2.5e+06 | np_zstd | 3.197e-02 | 1.284 | 127.30 | FALSE |
| b_chartbl_threads_write | 1.5e+05 | qs2_t1 | 4.552e-01 | 6.980 | 37.78 | TRUE |
| b_chartbl_threads_write | 1.5e+05 | qs2_t4 | 1.255e-01 | 1.924 | 37.78 | TRUE |
| b_chartbl_threads_write | 1.5e+05 | qd_t1 | 4.452e-01 | 6.826 | 37.50 | TRUE |
| b_chartbl_threads_write | 1.5e+05 | qd_t4 | 1.271e-01 | 1.949 | 37.50 | TRUE |
| b_chartbl_threads_write | 1.5e+05 | arrow_zstd | 4.708e-01 | 7.219 | 42.59 | TRUE |
| b_chartbl_threads_write | 1.5e+05 | arrow_zstd_1t | 4.822e-01 | 7.394 | 42.59 | TRUE |
| b_chartbl_threads_write | 1.5e+05 | duck_zstd | 2.124e-01 | 3.258 | 12.82 | FALSE |
| b_chartbl_threads_write | 1.5e+05 | duck_zstd_1t | 2.195e-01 | 3.366 | 12.82 | FALSE |
| b_chartbl_threads_write | 1.5e+05 | np_zstd | 6.521e-02 | 1.000 | 129.90 | FALSE |
| b_chartbl_threads_read | 1.5e+05 | qs2_t1 | 2.397e-01 | 7.166 | 37.78 | TRUE |
| b_chartbl_threads_read | 1.5e+05 | qs2_t4 | 1.471e-01 | 4.396 | 37.78 | TRUE |
| b_chartbl_threads_read | 1.5e+05 | qd_t1 | 9.980e-02 | 2.983 | 37.50 | TRUE |
| b_chartbl_threads_read | 1.5e+05 | qd_t4 | 3.345e-02 | 1.000 | 37.50 | TRUE |
| b_chartbl_threads_read | 1.5e+05 | arrow_zstd | 9.775e-02 | 2.922 | 42.59 | TRUE |
| b_chartbl_threads_read | 1.5e+05 | arrow_zstd_1t | 1.023e-01 | 3.059 | 42.59 | TRUE |
| b_chartbl_threads_read | 1.5e+05 | duck_zstd | 2.203e-01 | 6.585 | 12.82 | FALSE |
| b_chartbl_threads_read | 1.5e+05 | duck_zstd_1t | 2.123e-01 | 6.345 | 12.82 | FALSE |
| b_chartbl_threads_read | 1.5e+05 | np_zstd | 1.704e-01 | 5.092 | 129.90 | FALSE |
| a_partial_cols | 2.5e+06 | qs2_full_then_subset | 3.763e-02 | 2.075 | NA | TRUE |
| a_partial_cols | 2.5e+06 | qs2_t1_full_then_subset | 9.462e-02 | 5.217 | NA | TRUE |
| a_partial_cols | 2.5e+06 | np_full_then_subset | 1.348e-01 | 7.434 | NA | TRUE |
| a_partial_cols | 2.5e+06 | np_col_select | 2.799e-02 | 1.543 | NA | TRUE |
| a_partial_cols | 2.5e+06 | arrow_col_select | 1.814e-02 | 1.000 | NA | TRUE |
| a_partial_cols | 2.5e+06 | arrow_col_select_1t | 2.499e-02 | 1.378 | NA | TRUE |
| a_partial_cols | 2.5e+06 | duck_select | 3.474e-02 | 1.916 | NA | TRUE |
| a_partial_cols | 2.5e+06 | duck_select_1t | 3.498e-02 | 1.928 | NA | TRUE |
| a_partial_filter_rg10000_unsorted | 2.5e+06 | arrow_open_dataset_filter | 4.426e-02 | 1.000 | NA | TRUE |
| a_partial_filter_rg10000_unsorted | 2.5e+06 | arrow_filter_1t | 1.751e-01 | 3.956 | NA | TRUE |
| a_partial_filter_rg10000_unsorted | 2.5e+06 | duck_where | 1.359e-01 | 3.069 | NA | TRUE |
| a_partial_filter_rg10000_unsorted | 2.5e+06 | duck_where_1t | 1.348e-01 | 3.045 | NA | TRUE |
| a_partial_filter_rg10000_unsorted | 2.5e+06 | np_full_then_filter | 1.660e-01 | 3.750 | NA | TRUE |
| a_partial_filter_rg10000_sorted | 2.5e+06 | arrow_open_dataset_filter | 1.095e-02 | 1.000 | NA | TRUE |
| a_partial_filter_rg10000_sorted | 2.5e+06 | arrow_filter_1t | 1.229e-02 | 1.122 | NA | TRUE |
| a_partial_filter_rg10000_sorted | 2.5e+06 | duck_where | 1.583e-02 | 1.446 | NA | TRUE |
| a_partial_filter_rg10000_sorted | 2.5e+06 | duck_where_1t | 1.586e-02 | 1.449 | NA | TRUE |
| a_partial_filter_rg10000_sorted | 2.5e+06 | np_full_then_filter | 1.630e-01 | 14.890 | NA | TRUE |
| a_partial_filter_rg122880_unsorted | 2.5e+06 | arrow_open_dataset_filter | 3.194e-02 | 1.000 | NA | TRUE |
| a_partial_filter_rg122880_unsorted | 2.5e+06 | arrow_filter_1t | 1.447e-01 | 4.530 | NA | TRUE |
| a_partial_filter_rg122880_unsorted | 2.5e+06 | duck_where | 1.203e-01 | 3.766 | NA | TRUE |
| a_partial_filter_rg122880_unsorted | 2.5e+06 | duck_where_1t | 1.191e-01 | 3.729 | NA | TRUE |
| a_partial_filter_rg122880_unsorted | 2.5e+06 | np_full_then_filter | 1.504e-01 | 4.709 | NA | TRUE |
| a_partial_filter_rg122880_unsorted | 2.5e+06 | qs2_full_then_filter | 5.022e-02 | 1.572 | NA | TRUE |
| a_partial_filter_rg122880_sorted | 2.5e+06 | arrow_open_dataset_filter | 1.048e-02 | 1.000 | NA | TRUE |
| a_partial_filter_rg122880_sorted | 2.5e+06 | arrow_filter_1t | 1.467e-02 | 1.400 | NA | TRUE |
| a_partial_filter_rg122880_sorted | 2.5e+06 | duck_where | 1.494e-02 | 1.426 | NA | TRUE |
| a_partial_filter_rg122880_sorted | 2.5e+06 | duck_where_1t | 1.534e-02 | 1.464 | NA | TRUE |
| a_partial_filter_rg122880_sorted | 2.5e+06 | np_full_then_filter | 1.478e-01 | 14.110 | NA | TRUE |
| a_partial_filter_rg1000000_unsorted | 2.5e+06 | arrow_open_dataset_filter | 3.474e-02 | 1.000 | NA | TRUE |
| a_partial_filter_rg1000000_unsorted | 2.5e+06 | arrow_filter_1t | 1.479e-01 | 4.256 | NA | TRUE |
| a_partial_filter_rg1000000_unsorted | 2.5e+06 | duck_where | 1.299e-01 | 3.738 | NA | TRUE |
| a_partial_filter_rg1000000_unsorted | 2.5e+06 | duck_where_1t | 1.251e-01 | 3.599 | NA | TRUE |
| a_partial_filter_rg1000000_unsorted | 2.5e+06 | np_full_then_filter | 1.469e-01 | 4.229 | NA | TRUE |
| a_partial_filter_rg1000000_sorted | 2.5e+06 | arrow_open_dataset_filter | 2.368e-02 | 1.000 | NA | TRUE |
| a_partial_filter_rg1000000_sorted | 2.5e+06 | arrow_filter_1t | 6.181e-02 | 2.610 | NA | TRUE |
| a_partial_filter_rg1000000_sorted | 2.5e+06 | duck_where | 5.620e-02 | 2.373 | NA | TRUE |
| a_partial_filter_rg1000000_sorted | 2.5e+06 | duck_where_1t | 5.594e-02 | 2.363 | NA | TRUE |
| a_partial_filter_rg1000000_sorted | 2.5e+06 | np_full_then_filter | 1.454e-01 | 6.143 | NA | TRUE |
| b_partial_cols | 1.5e+05 | qs2_full_then_subset | 1.452e-01 | 170.600 | NA | TRUE |
| b_partial_cols | 1.5e+05 | qs2_t1_full_then_subset | 2.411e-01 | 283.300 | NA | TRUE |
| b_partial_cols | 1.5e+05 | np_full_then_subset | 8.907e-02 | 104.700 | NA | TRUE |
| b_partial_cols | 1.5e+05 | np_col_select | 8.509e-04 | 1.000 | NA | TRUE |
| b_partial_cols | 1.5e+05 | arrow_col_select | 2.296e-03 | 2.698 | NA | TRUE |
| b_partial_cols | 1.5e+05 | arrow_col_select_1t | 2.428e-03 | 2.853 | NA | TRUE |
| b_partial_cols | 1.5e+05 | duck_select | 8.919e-03 | 10.480 | NA | TRUE |
| b_partial_cols | 1.5e+05 | duck_select_1t | 9.399e-03 | 11.050 | NA | TRUE |
| b_partial_filter_rg10000_unsorted | 1.5e+05 | arrow_open_dataset_filter | 2.872e-02 | 1.000 | NA | TRUE |
| b_partial_filter_rg10000_unsorted | 1.5e+05 | arrow_filter_1t | 1.217e-01 | 4.237 | NA | TRUE |
| b_partial_filter_rg10000_unsorted | 1.5e+05 | duck_where | 1.247e-01 | 4.342 | NA | TRUE |
| b_partial_filter_rg10000_unsorted | 1.5e+05 | duck_where_1t | 1.140e-01 | 3.971 | NA | TRUE |
| b_partial_filter_rg10000_unsorted | 1.5e+05 | np_full_then_filter | 2.465e-01 | 8.583 | NA | TRUE |
| b_partial_filter_rg10000_sorted | 1.5e+05 | arrow_open_dataset_filter | 1.428e-02 | 1.006 | NA | TRUE |
| b_partial_filter_rg10000_sorted | 1.5e+05 | arrow_filter_1t | 1.419e-02 | 1.000 | NA | TRUE |
| b_partial_filter_rg10000_sorted | 1.5e+05 | duck_where | 1.867e-02 | 1.316 | NA | TRUE |
| b_partial_filter_rg10000_sorted | 1.5e+05 | duck_where_1t | 1.747e-02 | 1.231 | NA | TRUE |
| b_partial_filter_rg10000_sorted | 1.5e+05 | np_full_then_filter | 2.534e-01 | 17.850 | NA | TRUE |
| b_partial_filter_rg122880_unsorted | 1.5e+05 | arrow_open_dataset_filter | 4.199e-02 | 1.000 | NA | TRUE |
| b_partial_filter_rg122880_unsorted | 1.5e+05 | arrow_filter_1t | 6.317e-02 | 1.504 | NA | TRUE |
| b_partial_filter_rg122880_unsorted | 1.5e+05 | duck_where | 4.609e-02 | 1.098 | NA | TRUE |
| b_partial_filter_rg122880_unsorted | 1.5e+05 | duck_where_1t | 4.857e-02 | 1.157 | NA | TRUE |
| b_partial_filter_rg122880_unsorted | 1.5e+05 | np_full_then_filter | 9.161e-02 | 2.182 | NA | TRUE |
| b_partial_filter_rg122880_unsorted | 1.5e+05 | qs2_full_then_filter | 1.515e-01 | 3.609 | NA | TRUE |
| b_partial_filter_rg122880_sorted | 1.5e+05 | arrow_open_dataset_filter | 3.897e-02 | 1.470 | NA | TRUE |
| b_partial_filter_rg122880_sorted | 1.5e+05 | arrow_filter_1t | 4.051e-02 | 1.529 | NA | TRUE |
| b_partial_filter_rg122880_sorted | 1.5e+05 | duck_where | 2.650e-02 | 1.000 | NA | TRUE |
| b_partial_filter_rg122880_sorted | 1.5e+05 | duck_where_1t | 2.758e-02 | 1.041 | NA | TRUE |
| b_partial_filter_rg122880_sorted | 1.5e+05 | np_full_then_filter | 9.143e-02 | 3.450 | NA | TRUE |
| b_partial_filter_rg1000000_unsorted | 1.5e+05 | arrow_open_dataset_filter | 4.343e-02 | 1.491 | NA | TRUE |
| b_partial_filter_rg1000000_unsorted | 1.5e+05 | arrow_filter_1t | 4.778e-02 | 1.640 | NA | TRUE |
| b_partial_filter_rg1000000_unsorted | 1.5e+05 | duck_where | 3.103e-02 | 1.065 | NA | TRUE |
| b_partial_filter_rg1000000_unsorted | 1.5e+05 | duck_where_1t | 2.913e-02 | 1.000 | NA | TRUE |
| b_partial_filter_rg1000000_unsorted | 1.5e+05 | np_full_then_filter | 4.784e-02 | 1.642 | NA | TRUE |
| b_partial_filter_rg1000000_sorted | 1.5e+05 | arrow_open_dataset_filter | 4.388e-02 | 1.622 | NA | TRUE |
| b_partial_filter_rg1000000_sorted | 1.5e+05 | arrow_filter_1t | 4.683e-02 | 1.731 | NA | TRUE |
| b_partial_filter_rg1000000_sorted | 1.5e+05 | duck_where | 2.705e-02 | 1.000 | NA | TRUE |
| b_partial_filter_rg1000000_sorted | 1.5e+05 | duck_where_1t | 2.723e-02 | 1.007 | NA | TRUE |
| b_partial_filter_rg1000000_sorted | 1.5e+05 | np_full_then_filter | 4.737e-02 | 1.751 | NA | TRUE |
| a_numdf_write | 1.0e+07 | rds_gzip | 2.428e+01 | 193.300 | 407.70 | TRUE |
| a_numdf_write | 1.0e+07 | rds_none | 4.162e-01 | 3.313 | 534.10 | TRUE |
| a_numdf_write | 1.0e+07 | qs2_t1 | 1.070e+00 | 8.519 | 375.80 | TRUE |
| a_numdf_write | 1.0e+07 | qs2_t4 | 3.170e-01 | 2.523 | 375.80 | TRUE |
| a_numdf_write | 1.0e+07 | qs2_t1_l1 | 6.295e-01 | 5.011 | 386.10 | TRUE |
| a_numdf_write | 1.0e+07 | qs2_t4_l1 | 1.940e-01 | 1.544 | 386.10 | TRUE |
| a_numdf_write | 1.0e+07 | qd_t1 | 1.090e+00 | 8.679 | 376.00 | TRUE |
| a_numdf_write | 1.0e+07 | qd_t4 | 3.151e-01 | 2.508 | 376.00 | TRUE |
| a_numdf_write | 1.0e+07 | zap | 7.363e-01 | 5.861 | 362.40 | TRUE |
| a_numdf_write | 1.0e+07 | rws | 3.815e-01 | 3.037 | 352.40 | TRUE |
| a_numdf_write | 1.0e+07 | rws_fast | 3.451e-01 | 2.747 | 352.40 | TRUE |
| a_numdf_write | 1.0e+07 | rws_compact | 1.267e+00 | 10.080 | 352.40 | TRUE |
| a_numdf_write | 1.0e+07 | rws_none | 1.256e-01 | 1.000 | 534.10 | TRUE |
| a_numdf_write | 1.0e+07 | np_snappy | 1.261e+00 | 10.030 | 487.90 | FALSE |
| a_numdf_write | 1.0e+07 | np_zstd | 1.039e+00 | 8.267 | 509.20 | FALSE |
| a_numdf_write | 1.0e+07 | arrow_snappy | 1.236e+00 | 9.842 | 516.70 | FALSE |
| a_numdf_write | 1.0e+07 | arrow_zstd | 1.482e+00 | 11.800 | 462.90 | FALSE |
| a_numdf_write | 1.0e+07 | duck_zstd | 1.784e+00 | 14.200 | 425.30 | TRUE |
| a_numdf_write | 1.0e+07 | arrow_zstd_1t | 1.507e+00 | 12.000 | 462.90 | FALSE |
| a_numdf_write | 1.0e+07 | duck_zstd_1t | 1.725e+00 | 13.730 | 425.30 | TRUE |
| a_numdf_read | 1.0e+07 | rds_gzip | 1.265e+00 | 13.750 | 407.70 | TRUE |
| a_numdf_read | 1.0e+07 | rds_none | 3.399e-01 | 3.694 | 534.10 | TRUE |
| a_numdf_read | 1.0e+07 | qs2_t1 | 3.772e-01 | 4.099 | 375.80 | TRUE |
| a_numdf_read | 1.0e+07 | qs2_t4 | 1.492e-01 | 1.621 | 375.80 | TRUE |
| a_numdf_read | 1.0e+07 | qs2_t1_l1 | 3.271e-01 | 3.555 | 386.10 | TRUE |
| a_numdf_read | 1.0e+07 | qs2_t4_l1 | 1.336e-01 | 1.452 | 386.10 | TRUE |
| a_numdf_read | 1.0e+07 | qd_t1 | 3.731e-01 | 4.055 | 376.00 | TRUE |
| a_numdf_read | 1.0e+07 | qd_t4 | 1.582e-01 | 1.719 | 376.00 | TRUE |
| a_numdf_read | 1.0e+07 | zap | 3.651e-01 | 3.968 | 362.40 | TRUE |
| a_numdf_read | 1.0e+07 | rws | 1.818e-01 | 1.976 | 352.40 | TRUE |
| a_numdf_read | 1.0e+07 | rws_fast | 1.805e-01 | 1.962 | 352.40 | TRUE |
| a_numdf_read | 1.0e+07 | rws_compact | 1.820e-01 | 1.977 | 352.40 | TRUE |
| a_numdf_read | 1.0e+07 | rws_none | 1.063e-01 | 1.155 | 534.10 | TRUE |
| a_numdf_read | 1.0e+07 | np_snappy | 2.289e-01 | 2.488 | 487.90 | FALSE |
| a_numdf_read | 1.0e+07 | np_zstd | 1.287e-01 | 1.399 | 509.20 | FALSE |
| a_numdf_read | 1.0e+07 | arrow_snappy | 9.335e-02 | 1.014 | 516.70 | FALSE |
| a_numdf_read | 1.0e+07 | arrow_zstd | 9.202e-02 | 1.000 | 462.90 | FALSE |
| a_numdf_read | 1.0e+07 | duck_zstd | 5.555e-01 | 6.037 | 425.30 | TRUE |
| a_numdf_read | 1.0e+07 | arrow_zstd_1t | 4.508e-01 | 4.899 | 462.90 | FALSE |
| a_numdf_read | 1.0e+07 | duck_zstd_1t | 5.478e-01 | 5.953 | 425.30 | TRUE |
| b_chartbl_write | 3.0e+05 | rds_gzip | 5.529e+00 | 329.200 | 87.71 | TRUE |
| b_chartbl_write | 3.0e+05 | rds_none | 2.333e-01 | 13.890 | 263.70 | TRUE |
| b_chartbl_write | 3.0e+05 | qs2_t1 | 9.014e-01 | 53.660 | 75.43 | TRUE |
| b_chartbl_write | 3.0e+05 | qs2_t4 | 2.446e-01 | 14.560 | 75.43 | TRUE |
| b_chartbl_write | 3.0e+05 | qs2_t1_l1 | 7.284e-01 | 43.360 | 84.30 | TRUE |
| b_chartbl_write | 3.0e+05 | qs2_t4_l1 | 1.974e-01 | 11.750 | 84.30 | TRUE |
| b_chartbl_write | 3.0e+05 | qd_t1 | 8.886e-01 | 52.900 | 74.88 | TRUE |
| b_chartbl_write | 3.0e+05 | qd_t4 | 2.374e-01 | 14.130 | 74.88 | TRUE |
| b_chartbl_write | 3.0e+05 | qd_t1_noalt | 8.921e-01 | 53.110 | 74.88 | TRUE |
| b_chartbl_write | 3.0e+05 | zap | 9.090e-01 | 54.120 | 67.60 | TRUE |
| b_chartbl_write | 3.0e+05 | rws | 6.151e-02 | 3.662 | 8.48 | TRUE |
| b_chartbl_write | 3.0e+05 | rws_fast | 5.769e-02 | 3.435 | 8.84 | TRUE |
| b_chartbl_write | 3.0e+05 | rws_compact | 1.441e+00 | 85.810 | 7.49 | TRUE |
| b_chartbl_write | 3.0e+05 | rws_none | 1.680e-02 | 1.000 | 25.08 | TRUE |
| b_chartbl_write | 3.0e+05 | np_snappy | 5.559e-01 | 33.090 | 129.00 | FALSE |
| b_chartbl_write | 3.0e+05 | np_zstd | 1.198e-01 | 7.132 | 259.80 | FALSE |
| b_chartbl_write | 3.0e+05 | arrow_snappy | 6.592e-01 | 39.240 | 128.00 | TRUE |
| b_chartbl_write | 3.0e+05 | arrow_zstd | 9.364e-01 | 55.750 | 85.02 | TRUE |
| b_chartbl_write | 3.0e+05 | duck_zstd | 4.128e-01 | 24.580 | 25.64 | FALSE |
| b_chartbl_write | 3.0e+05 | arrow_zstd_1t | 9.237e-01 | 54.990 | 85.02 | TRUE |
| b_chartbl_write | 3.0e+05 | duck_zstd_1t | 4.139e-01 | 24.640 | 25.64 | FALSE |
| b_chartbl_read | 3.0e+05 | rds_gzip | 8.713e-01 | 22.920 | 87.71 | TRUE |
| b_chartbl_read | 3.0e+05 | rds_none | 3.661e-01 | 9.629 | 263.70 | TRUE |
| b_chartbl_read | 3.0e+05 | qs2_t1 | 4.730e-01 | 12.440 | 75.43 | TRUE |
| b_chartbl_read | 3.0e+05 | qs2_t4 | 2.929e-01 | 7.705 | 75.43 | TRUE |
| b_chartbl_read | 3.0e+05 | qs2_t1_l1 | 4.760e-01 | 12.520 | 84.30 | TRUE |
| b_chartbl_read | 3.0e+05 | qs2_t4_l1 | 2.880e-01 | 7.576 | 84.30 | TRUE |
| b_chartbl_read | 3.0e+05 | qd_t1 | 1.987e-01 | 5.227 | 74.88 | TRUE |
| b_chartbl_read | 3.0e+05 | qd_t4 | 6.664e-02 | 1.753 | 74.88 | TRUE |
| b_chartbl_read | 3.0e+05 | qd_t1_noalt | 4.599e-01 | 12.100 | 74.88 | TRUE |
| b_chartbl_read | 3.0e+05 | zap | 5.408e-01 | 14.220 | 67.60 | TRUE |
| b_chartbl_read | 3.0e+05 | rws | 5.035e-02 | 1.324 | 8.48 | TRUE |
| b_chartbl_read | 3.0e+05 | rws_fast | 4.873e-02 | 1.282 | 8.84 | TRUE |
| b_chartbl_read | 3.0e+05 | rws_compact | 7.188e-02 | 1.891 | 7.49 | TRUE |
| b_chartbl_read | 3.0e+05 | rws_none | 3.802e-02 | 1.000 | 25.08 | TRUE |
| b_chartbl_read | 3.0e+05 | np_snappy | 4.338e-01 | 11.410 | 129.00 | FALSE |
| b_chartbl_read | 3.0e+05 | np_zstd | 3.302e-01 | 8.685 | 259.80 | FALSE |
| b_chartbl_read | 3.0e+05 | arrow_snappy | 1.040e-01 | 2.735 | 128.00 | TRUE |
| b_chartbl_read | 3.0e+05 | arrow_zstd | 2.220e-01 | 5.841 | 85.02 | TRUE |
| b_chartbl_read | 3.0e+05 | duck_zstd | 4.127e-01 | 10.850 | 25.64 | FALSE |
| b_chartbl_read | 3.0e+05 | arrow_zstd_1t | 2.304e-01 | 6.060 | 85.02 | TRUE |
| b_chartbl_read | 3.0e+05 | duck_zstd_1t | 4.172e-01 | 10.970 | 25.64 | FALSE |
| altrep_qd_b2e5 | 2.0e+05 | qd_alt_read | 1.538e-01 | 1.079 | NA | NA |
| altrep_qd_b2e5 | 2.0e+05 | qd_noalt_read | 3.198e-01 | 2.243 | NA | NA |
| altrep_qd_b2e5 | 2.0e+05 | qd_alt_read_then_touch | 4.118e-01 | 2.889 | NA | NA |
| altrep_qd_b2e5 | 2.0e+05 | qd_noalt_read_then_touch | 4.152e-01 | 2.913 | NA | NA |
| altrep_qd_b2e5 | 2.0e+05 | qd_alt_read_touch_1pct | 1.426e-01 | 1.000 | NA | NA |
| b2e5_read_and_use_text | 2.0e+05 | arrow_snappy | 3.493e-01 | 1.158 | NA | NA |
| b2e5_read_and_use_text | 2.0e+05 | qs2_t1 | 4.172e-01 | 1.383 | NA | NA |
| b2e5_read_and_use_text | 2.0e+05 | qs2_t4 | 3.016e-01 | 1.000 | NA | NA |

## storage/targets_store.csv

Source: benchmark results `storage/targets_store.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; CI platforms: 2026-12-23).

| task | n | method | seconds_meta | bytes_meta | wall_tar_make_s | tar_read_s |
|:---|:---|:---|:---|:---|:---|:---|
| b_targets_store | 2e+05 | noop | 0 | 48 | 0.023 | NA |
| b_targets_store | 2e+05 | sav_qs | 0 | 52730000 | 1.025 | 0.332 |
| b_targets_store | 2e+05 | sav_qs4 | 0 | 52730000 | 0.519 | 0.319 |
| b_targets_store | 2e+05 | sav_qs4_l1 | 0 | 58940000 | 0.501 | 0.314 |
| b_targets_store | 2e+05 | sav_rds | 0 | 61310000 | 4.124 | 0.608 |
| b_targets_store | 2e+05 | sav_np | 0 | 90200000 | 0.723 | 0.301 |
| b_targets_store | 2e+05 | sav_fmt_np | 0 | 181600000 | 0.465 | 0.228 |
| b_targets_store | 2e+05 | sav_fmt_rws | 0 | 7865000 | 0.392 | 0.047 |
| b_targets_store | 2e+05 | d_qs | 0 | 51 | 0.346 | NA |
| b_targets_store | 2e+05 | d_qs4 | 0 | 51 | 0.212 | NA |
| b_targets_store | 2e+05 | d_qs4_l1 | 0 | 51 | 0.213 | NA |
| b_targets_store | 2e+05 | d_rds | 0 | 51 | 0.592 | NA |
| b_targets_store | 2e+05 | d_np | 0 | 51 | 0.35 | NA |
| b_targets_store | 2e+05 | d_fmt_np | 0 | 51 | 0.287 | NA |
| b_targets_store | 2e+05 | d_fmt_rws | 0 | 51 | 0.07 | NA |

## storage/types.csv

Source: benchmark results `storage/types.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; CI platforms: 2026-12-23).

| task | n | method | outcome | detail |
|:---|:---|:---|:---|:---|
| whole numbers (integer) | 5 | saveRDS() | same |  |
| whole numbers (integer) | 5 | qs2::qs_save() | same |  |
| whole numbers (integer) | 5 | nanoparquet | same |  |
| whole numbers (integer) | 5 | arrow (parquet) | same |  |
| whole numbers (integer) | 5 | duckdb (parquet) | same |  |
| whole numbers (integer) | 5 | CSV, data.table | same |  |
| whole numbers (integer) | 5 | CSV, readr | changed | becomes numeric |
| decimal numbers | 5 | saveRDS() | same |  |
| decimal numbers | 5 | qs2::qs_save() | same |  |
| decimal numbers | 5 | nanoparquet | same |  |
| decimal numbers | 5 | arrow (parquet) | same |  |
| decimal numbers | 5 | duckdb (parquet) | same |  |
| decimal numbers | 5 | CSV, data.table | same values | the last digits can differ |
| decimal numbers | 5 | CSV, readr | same |  |
| text | 5 | saveRDS() | same |  |
| text | 5 | qs2::qs_save() | same |  |
| text | 5 | nanoparquet | same |  |
| text | 5 | arrow (parquet) | same |  |
| text | 5 | duckdb (parquet) | same |  |
| text | 5 | CSV, data.table | same |  |
| text | 5 | CSV, readr | changed | empty text becomes missing |
| true/false | 5 | saveRDS() | same |  |
| true/false | 5 | qs2::qs_save() | same |  |
| true/false | 5 | nanoparquet | same |  |
| true/false | 5 | arrow (parquet) | same |  |
| true/false | 5 | duckdb (parquet) | same |  |
| true/false | 5 | CSV, data.table | same |  |
| true/false | 5 | CSV, readr | same |  |
| factor | 5 | saveRDS() | same |  |
| factor | 5 | qs2::qs_save() | same |  |
| factor | 5 | nanoparquet | same |  |
| factor | 5 | arrow (parquet) | same |  |
| factor | 5 | duckdb (parquet) | changed | becomes character |
| factor | 5 | CSV, data.table | changed | becomes character |
| factor | 5 | CSV, readr | changed | becomes character |
| ordered factor | 5 | saveRDS() | same |  |
| ordered factor | 5 | qs2::qs_save() | same |  |
| ordered factor | 5 | nanoparquet | changed | becomes factor |
| ordered factor | 5 | arrow (parquet) | same |  |
| ordered factor | 5 | duckdb (parquet) | changed | becomes character |
| ordered factor | 5 | CSV, data.table | changed | becomes character |
| ordered factor | 5 | CSV, readr | changed | becomes character |
| date | 5 | saveRDS() | same |  |
| date | 5 | qs2::qs_save() | same |  |
| date | 5 | nanoparquet | same values | stored as integer, not double |
| date | 5 | arrow (parquet) | same |  |
| date | 5 | duckdb (parquet) | same |  |
| date | 5 | CSV, data.table | changed | becomes IDate |
| date | 5 | CSV, readr | same |  |
| date-time, UTC | 5 | saveRDS() | same |  |
| date-time, UTC | 5 | qs2::qs_save() | same |  |
| date-time, UTC | 5 | nanoparquet | same |  |
| date-time, UTC | 5 | arrow (parquet) | same |  |
| date-time, UTC | 5 | duckdb (parquet) | same |  |
| date-time, UTC | 5 | CSV, data.table | same |  |
| date-time, UTC | 5 | CSV, readr | changed | fractions of a second lost |
| date-time, other time zone | 5 | saveRDS() | same |  |
| date-time, other time zone | 5 | qs2::qs_save() | same |  |
| date-time, other time zone | 5 | nanoparquet | changed | same instant, time zone becomes UTC |
| date-time, other time zone | 5 | arrow (parquet) | same |  |
| date-time, other time zone | 5 | duckdb (parquet) | changed | same instant, time zone becomes UTC |
| date-time, other time zone | 5 | CSV, data.table | changed | same instant, time zone becomes UTC |
| date-time, other time zone | 5 | CSV, readr | changed | same instant, time zone becomes UTC |
| duration (difftime) | 5 | saveRDS() | same |  |
| duration (difftime) | 5 | qs2::qs_save() | same |  |
| duration (difftime) | 5 | nanoparquet | same values | unit becomes secs |
| duration (difftime) | 5 | arrow (parquet) | same values | unit becomes secs |
| duration (difftime) | 5 | duckdb (parquet) | same values | unit becomes secs |
| duration (difftime) | 5 | CSV, data.table | changed | becomes numeric |
| duration (difftime) | 5 | CSV, readr | changed | becomes numeric |
| 64-bit whole number (bit64) | 5 | saveRDS() | same |  |
| 64-bit whole number (bit64) | 5 | qs2::qs_save() | same |  |
| 64-bit whole number (bit64) | 5 | nanoparquet | changed | becomes numeric |
| 64-bit whole number (bit64) | 5 | arrow (parquet) | same |  |
| 64-bit whole number (bit64) | 5 | duckdb (parquet) | changed | becomes numeric |
| 64-bit whole number (bit64) | 5 | CSV, data.table | same |  |
| 64-bit whole number (bit64) | 5 | CSV, readr | changed | becomes numeric |
| list of vectors | 5 | saveRDS() | same |  |
| list of vectors | 5 | qs2::qs_save() | same |  |
| list of vectors | 5 | nanoparquet | same |  |
| list of vectors | 5 | arrow (parquet) | changed | becomes arrow_list |
| list of vectors | 5 | duckdb (parquet) | same |  |
| list of vectors | 5 | CSV, data.table | changed | becomes character |
| list of vectors | 5 | CSV, readr | changed | becomes logical |
| column with a label attribute | 5 | saveRDS() | same |  |
| column with a label attribute | 5 | qs2::qs_save() | same |  |
| column with a label attribute | 5 | nanoparquet | changed | attribute lost: label |
| column with a label attribute | 5 | arrow (parquet) | same |  |
| column with a label attribute | 5 | duckdb (parquet) | changed | attribute lost: label |
| column with a label attribute | 5 | CSV, data.table | changed | attribute lost: label |
| column with a label attribute | 5 | CSV, readr | changed | attribute lost: label |

## targets_mech/c1_nproc.csv

Source: benchmark results `targets_mech/c1_nproc.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; `retrieval = "worker"`; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| 24x2s | 24 | nproc=1 (serial, no controller) | 50.320 | 337.2 | 0 |
| 24x2s | 24 | nproc=2 (crew) | 26.890 | 761.4 | 0 |
| 24x2s | 24 | nproc=4 (crew) | 14.870 | 1166.0 | 0 |
| 24x2s | 24 | nproc=6 (crew) | 10.960 | 1580.0 | 0 |
| 24x2s | 24 | nproc=1 crew 1 worker | 51.340 | 555.3 | 0 |
| 200x20ms | 200 | serial | 5.201 | 337.7 | 0 |
| 200x20ms | 200 | serial | 5.104 | 338.9 | 0 |
| 200x20ms | 200 | crew nproc=2 deployment worker | 4.515 | 758.7 | 0 |
| 200x20ms | 200 | crew nproc=4 deployment worker | 3.382 | 1168.0 | 0 |
| 200x20ms | 200 | crew nproc=6 deployment worker | 3.223 | 1574.0 | 0 |
| 200x20ms | 200 | crew nproc=4, deployment main for tiny targets | 5.244 | 339.7 | 0 |
| 200x20ms | 200 | crew 1 worker deployment worker | 7.124 | 555.9 | 0 |

## targets_mech/c10_mizu.csv

Source: benchmark results `targets_mech/c10_mizu.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-20; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| pool_start | 4 | mizu_pool | 0.196 | 1.000 | NA |
| pool_start | 4 | mirai daemons | 0.391 | 1.995 | NA |
| pool_start | 4 | parallel PSOCK cluster | 0.208 | 1.061 | NA |
| map_medium | 240 | lapply (serial) | 1.458 | 3.847 | NA |
| map_medium | 240 | mizu_map .template | 0.385 | 1.016 | TRUE |
| map_medium | 240 | mirai_map | 0.408 | 1.077 | TRUE |
| map_medium | 240 | parLapply (PSOCK, chunked) | 0.379 | 1.000 | TRUE |
| map_medium | 240 | mclapply (fork) | 0.432 | 1.140 | TRUE |
| map_skewed | 240 | lapply (serial) | 1.427 | 3.736 | NA |
| map_skewed | 240 | mizu_map .template | 0.382 | 1.000 | TRUE |
| map_skewed | 240 | mirai_map | 0.400 | 1.047 | TRUE |
| map_skewed | 240 | mirai_map over W chunks | 0.977 | 2.558 | TRUE |
| map_skewed | 240 | parLapply (PSOCK, chunked) | 0.974 | 2.550 | TRUE |
| map_skewed | 240 | parLapplyLB (PSOCK, load-balanced) | 0.656 | 1.717 | TRUE |
| map_skewed | 240 | mclapply (fork) | 0.428 | 1.120 | TRUE |
| map_bigconst | 19 | lapply (serial) | 0.187 | 3.400 | NA |
| map_bigconst | 19 | mclapply (fork) | 0.063 | 1.145 | TRUE |
| map_bigconst | 19 | mizu_map constant | 0.056 | 1.018 | TRUE |
| map_bigconst | 19 | mirai_map .args (copy per task) | 0.344 | 6.255 | TRUE |
| map_bigconst | 19 | mirai everywhere + mirai_map (copy per worker) | 0.139 | 2.527 | TRUE |
| map_bigconst | 19 | mori::share + mirai_map | 0.055 | 1.000 | TRUE |
| map_bigconst | 19 | clusterExport + parLapply (copy per worker) | 0.132 | 2.400 | TRUE |
| map_tiny | 100000 | lapply (serial) | 0.182 | 3.434 | NA |
| map_tiny | 100000 | mclapply (fork) | 0.079 | 1.491 | TRUE |
| map_tiny | 100000 | mizu_map .template | 0.053 | 1.000 | TRUE |
| map_tiny | 100000 | mizu_map list | 0.074 | 1.396 | TRUE |
| map_tiny | 100000 | mirai_map | 8.400 | 158.500 | TRUE |
| map_tiny | 100000 | mirai_map over W chunks | 0.066 | 1.245 | TRUE |
| map_tiny | 100000 | parLapply (PSOCK, chunked) | 0.065 | 1.226 | TRUE |
| in_target_main | 500000 | lapply (serial) | 0.990 | 2.152 | NA |
| in_target_main | 500000 | mizu pool in target | 0.460 | 1.000 | TRUE |
| in_target_main | 500000 | mirai daemons in target, W chunks | 0.710 | 1.543 | TRUE |
| in_target_crew_worker | 500000 | lapply (serial) | 1.078 | 2.214 | NA |
| in_target_crew_worker | 500000 | mizu pool in target | 0.487 | 1.000 | TRUE |
| in_target_crew_worker | 500000 | mirai daemons in target, W chunks | 0.705 | 1.448 | TRUE |

## targets_mech/c11_partial_readers.csv

Source: benchmark results `targets_mech/c11_partial_readers.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| build everything | 1200000 | whole object, qs format | 7.026 | 1819 | 0 |
| after editing every reader | 1200000 | whole object, qs format | 4.837 | NA | 0 |
| after editing one reader | 1200000 | whole object, qs format | 2.745 | NA | 0 |
| after new data for one key | 1200000 | whole object, qs format | 6.555 | NA | 0 |
| build everything | 1200000 | one parquet file, readers use nanoparquet | 4.484 | 1406 | 0 |
| after editing every reader | 1200000 | one parquet file, readers use nanoparquet | 2.593 | NA | 0 |
| after editing one reader | 1200000 | one parquet file, readers use nanoparquet | 1.962 | NA | 0 |
| after new data for one key | 1200000 | one parquet file, readers use nanoparquet | 4.405 | NA | 0 |
| build everything | 1200000 | one parquet file, readers use duckdb | 4.437 | 1276 | 0 |
| after editing every reader | 1200000 | one parquet file, readers use duckdb | 2.466 | NA | 0 |
| after editing one reader | 1200000 | one parquet file, readers use duckdb | 1.958 | NA | 0 |
| after new data for one key | 1200000 | one parquet file, readers use duckdb | 4.317 | NA | 0 |
| build everything | 1200000 | shared memory (mori) | 4.431 | 1426 | 0 |
| after editing every reader | 1200000 | shared memory (mori) | 3.287 | NA | 0 |
| after editing one reader | 1200000 | shared memory (mori) | 2.669 | NA | 0 |
| after new data for one key | 1200000 | shared memory (mori) | 4.326 | NA | 0 |
| build everything | 1200000 | tar_group branches | 6.499 | 1817 | 0 |
| after editing every reader | 1200000 | tar_group branches | 3.777 | NA | 0 |
| after editing one reader | 1200000 | tar_group branches | 2.936 | NA | 0 |
| after new data for one key | 1200000 | tar_group branches | 5.246 | NA | 0 |
| build everything | 1200000 | one parquet file per key | 5.015 | 1273 | 0 |
| after editing every reader | 1200000 | one parquet file per key | 2.354 | NA | 0 |
| after editing one reader | 1200000 | one parquet file per key | 1.844 | NA | 0 |
| after new data for one key | 1200000 | one parquet file per key | 3.926 | NA | 0 |
| build everything | 1200000 | one target, inner pool (mizu) | 5.647 | 3229 | 0 |
| after editing every reader | 1200000 | one target, inner pool (mizu) | 3.953 | NA | 0 |
| after editing one reader | 1200000 | one target, inner pool (mizu) | 3.922 | NA | 0 |
| after new data for one key | 1200000 | one target, inner pool (mizu) | 5.388 | NA | 0 |

## targets_mech/c12_keys_filter.csv

Source: benchmark results `targets_mech/c12_keys_filter.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| 12 branches, each filters one big table by key | 1200000 | whole table, default retrieval | 15.870 | 2684.0 | 12 |
| 12 branches, each filters one big table by key | 1200000 | whole table, retrieval = "worker" | 6.441 | 1331.0 | 12 |
| 12 branches, each filters one big table by key | 1200000 | one parquet file, each branch reads its key | 2.844 | 905.3 | 0 |

## targets_mech/c13_edit_loop.csv

Source: benchmark results `targets_mech/c13_edit_loop.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | wall_s |
|:---|---:|:---|---:|
| one changed target among 940 | 942 | tar_make() with a crew controller | 1.950 |
| one changed target among 940 | 942 | tar_make(use_crew = FALSE) | 0.962 |
| one changed target among 940 | 942 | tar_make(last, use_crew = FALSE, shortcut = TRUE) | 0.905 |
| one changed target among 940 | 942 | tar_make(use_crew = FALSE, callr_function = NULL) | 0.312 |

## targets_mech/c14_versions.csv

Source: benchmark results `targets_mech/c14_versions.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | wall_s |
|:---|---:|:---|---:|
| switch back to an earlier version | 4 | default store | 2.139 |
| switch back to an earlier version | 4 | default store + metadata in git | 2.141 |
| switch back to an earlier version | 4 | CAS | 2.097 |
| switch back to an earlier version | 4 | CAS + metadata in git | 0.506 |
| first build in a second checkout | 4 | empty store | 2.639 |
| first build in a second checkout | 4 | copied store | 0.488 |
| first build in a second checkout | 4 | shared CAS + metadata in git | 0.458 |
| switch back, one parquet file with 12 readers | 13 | file target in the CAS | 0.462 |
| switch back, one parquet file with 12 readers | 13 | local file, one fixed name | 1.622 |
| switch back, one parquet file with 12 readers | 13 | local file, content hash in its name | 0.417 |
| a step is edited, its result stays the same | 4 | 4 steps in a row, edit the second | 1.024 |
| a column that no step uses changes | 4 | 3 steps take the whole table | 0.425 |
| a column that no step uses changes | 5 | a small step picks the column first | 0.426 |
| a comment is added to the file of the functions | 3 | each function on its own | 0.438 |
| a comment is added to the file of the functions | 3 | functions in a list | 0.415 |
| a comment is added to the file of the functions | 3 | functions in an R6 class | 0.435 |

## targets_mech/c15_rasters.csv

Source: benchmark results `targets_mech/c15_rasters.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| build everything | 1.6e+07 | terra::wrap(), stored as qs | 6.586 | 2833 | 0 |
| after editing every reader | 1.6e+07 | terra::wrap(), stored as qs | 4.221 | 2540 | 0 |
| build everything | 1.6e+07 | geotargets::tar_terra_rast() | 6.635 | 1737 | 0 |
| after editing every reader | 1.6e+07 | geotargets::tar_terra_rast() | 4.813 | 1416 | 0 |
| build everything | 1.6e+07 | geotargets::tar_terra_rast(), retrieval = "main" | NA | 4285 | NA |
| after editing every reader | 1.6e+07 | geotargets::tar_terra_rast(), retrieval = "main" | NA | 4285 | NA |
| build everything | 1.6e+07 | GeoTIFF as a file target | 5.829 | 1654 | 0 |
| after editing every reader | 1.6e+07 | GeoTIFF as a file target | 4.602 | 1377 | 0 |

## targets_mech/c2_startup.csv

Source: benchmark results `targets_mech/c2_startup.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; `retrieval = "worker"`; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| 24x2s_nproc4 | 24 | packages global(6 heavy); tasks_max Inf | 15.130 | 1311 | 0 |
| 24x2s_nproc4 | 24 | packages global(6 heavy); tasks_max 1 | 21.030 | 1316 | 0 |
| 24x2s_nproc4 | 24 | packages per-target(2 targets); tasks_max Inf | 14.810 | 1235 | 0 |
| 24x2s_nproc4 | 24 | packages per-target(2 targets); tasks_max 1 | 19.620 | 1209 | 0 |
| 24x0.2s_nproc4 | 24 | packages global(6 heavy); tasks_max Inf | 3.589 | 1311 | 0 |
| 24x0.2s_nproc4 | 24 | packages global(6 heavy); tasks_max 1 | 9.349 | 1315 | 0 |
| 24x0.2s_nproc4 | 24 | packages per-target(2 targets); tasks_max Inf | 3.522 | 1230 | 0 |
| 24x0.2s_nproc4 | 24 | packages per-target(2 targets); tasks_max 1 | 6.723 | 1191 | 0 |

## targets_mech/c3_memory.csv

Source: benchmark results `targets_mech/c3_memory.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| big300_6consumers | 300 | serial memory=transient storage/retrieval=worker | 5.845 | 1679.0 | 6 |
| big300_6consumers | 300 | serial memory=transient storage/retrieval=main | 5.894 | 1680.0 | 6 |
| big300_6consumers | 300 | nproc=3 memory=transient storage/retrieval=worker | 6.289 | 3090.0 | 6 |
| big300_6consumers | 300 | nproc=3 memory=transient storage/retrieval=main | NA | 4238.0 | NA |
| big300_6consumers | 300 | serial memory=persistent storage/retrieval=worker | 5.837 | 2054.0 | 6 |
| big300_6consumers | 300 | serial memory=persistent storage/retrieval=main | 3.087 | 1593.0 | 0 |
| big300_6consumers | 300 | nproc=3 memory=persistent storage/retrieval=worker | 5.576 | 3266.0 | 6 |
| big300_6consumers | 300 | nproc=3 memory=persistent storage/retrieval=main | NA | 4220.0 | NA |
| big300_6consumers | 300 | serial memory=auto storage/retrieval=worker | 5.921 | 1684.0 | 6 |
| big300_6consumers | 300 | serial memory=auto storage/retrieval=main | 6.044 | 1680.0 | 6 |
| big300_6consumers | 300 | nproc=3 memory=auto storage/retrieval=worker | 5.930 | 3264.0 | 6 |
| big300_6consumers | 300 | nproc=3 memory=auto storage/retrieval=main | NA | 4253.0 | NA |
| big100_6consumers | 100 | serial memory=transient storage/retrieval=worker | 2.560 | 770.9 | 6 |
| big100_6consumers | 100 | serial memory=transient storage/retrieval=main | 2.546 | 764.9 | 6 |
| big100_6consumers | 100 | nproc=3 memory=transient storage/retrieval=worker | 3.571 | 1290.0 | 6 |
| big100_6consumers | 100 | nproc=3 memory=transient storage/retrieval=main | 3.864 | 2037.0 | 5 |
| big100_6consumers | 100 | serial memory=persistent storage/retrieval=worker | 2.573 | 991.0 | 6 |
| big100_6consumers | 100 | serial memory=persistent storage/retrieval=main | 1.543 | 647.7 | 0 |
| big100_6consumers | 100 | nproc=3 memory=persistent storage/retrieval=worker | 3.450 | 1436.0 | 6 |
| big100_6consumers | 100 | nproc=3 memory=persistent storage/retrieval=main | 3.149 | 2221.0 | 0 |
| big100_6consumers | 100 | serial memory=auto storage/retrieval=worker | 2.753 | 770.2 | 6 |
| big100_6consumers | 100 | serial memory=auto storage/retrieval=main | 2.712 | 765.4 | 6 |
| big100_6consumers | 100 | nproc=3 memory=auto storage/retrieval=worker | 3.611 | 1429.0 | 6 |
| big100_6consumers | 100 | nproc=3 memory=auto storage/retrieval=main | 3.752 | 2040.0 | 5 |
| big300_6consumers | 300 | serial memory=transient storage/retrieval=auto | 5.058 | 1678.0 | 6 |
| big300_6consumers | 300 | nproc=3 memory=transient storage/retrieval=auto | 5.202 | 3259.0 | 6 |
| big300_6consumers | 300 | serial memory=persistent storage/retrieval=auto | 5.112 | 2050.0 | 6 |
| big300_6consumers | 300 | nproc=3 memory=persistent storage/retrieval=auto | 5.212 | 3088.0 | 6 |
| big300_6consumers | 300 | serial memory=auto storage/retrieval=auto | 5.132 | 1678.0 | 6 |
| big300_6consumers | 300 | nproc=3 memory=auto storage/retrieval=auto | 5.254 | 3260.0 | 6 |

## targets_mech/c4_gc.csv

Source: benchmark results `targets_mech/c4_gc.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; `retrieval = "worker"`; CI platforms: 2026-12-23).

| task      |   n | method             | wall_s | peak_rss_mb | loads |
|:----------|----:|:-------------------|-------:|------------:|------:|
| big300_gc | 300 | serial gc=0 rep1   |  5.927 |        1685 |     6 |
| big300_gc | 300 | serial gc=1 rep1   |  5.996 |        1680 |     6 |
| big300_gc | 300 | serial gc=10 rep1  |  5.841 |        1680 |     6 |
| big300_gc | 300 | nproc=3 gc=0 rep1  |  5.771 |        3263 |     6 |
| big300_gc | 300 | nproc=3 gc=1 rep1  |  5.957 |        3268 |     6 |
| big300_gc | 300 | nproc=3 gc=10 rep1 |  5.827 |        3093 |     6 |
| big300_gc | 300 | serial gc=0 rep2   |  5.833 |        1677 |     6 |
| big300_gc | 300 | serial gc=1 rep2   |  6.073 |        1681 |     6 |
| big300_gc | 300 | serial gc=10 rep2  |  5.852 |        1681 |     6 |
| big300_gc | 300 | nproc=3 gc=0 rep2  |  6.309 |        3091 |     6 |
| big300_gc | 300 | nproc=3 gc=1 rep2  |  5.886 |        3260 |     6 |
| big300_gc | 300 | nproc=3 gc=10 rep2 |  5.826 |        3268 |     6 |
| big300_gc | 300 | serial gc=0 rep3   |  5.964 |        1681 |     6 |
| big300_gc | 300 | serial gc=1 rep3   |  6.148 |        1680 |     6 |
| big300_gc | 300 | serial gc=10 rep3  |  5.741 |        1682 |     6 |
| big300_gc | 300 | nproc=3 gc=0 rep3  |  5.943 |        3091 |     6 |
| big300_gc | 300 | nproc=3 gc=1 rep3  |  6.203 |        3262 |     6 |
| big300_gc | 300 | nproc=3 gc=10 rep3 |  5.891 |        3266 |     6 |

## targets_mech/c5_mori_linux.csv

Source: benchmark results `targets_mech/c5_mori_linux.csv` (Linux aarch64, 6 cores, R 4.6.2; run 2026-12-23; not run on the CI platforms).

| task | n | method | wall_s | peak_rss_mb | pss_peak_mb | loads |
|:---|---:|:---|---:|---:|---:|---:|
| a_big100_nproc3 | 100 | no mori, worker retrieval | 5.619 | 1429.0 | 1355.0 | 0 |
| a_big100_nproc3 | 100 | no mori, main retrieval (qs2) | 4.822 | 1903.0 | 1838.0 | 0 |
| a_big100_nproc3 | 100 | mori format_qs_shared, main retrieval | 4.615 | 1429.0 | 1261.0 | 0 |
| b_rerun_big100 | 100 | mori format_qs_shared: 2nd tar_make | 0.528 | 1429.0 | 1261.0 | 0 |
| a_big300_nproc3 | 300 | no mori, worker retrieval | 7.265 | 2320.0 | 2238.0 | 0 |
| a_big300_nproc3 | 300 | no mori, main retrieval (qs2) | 6.871 | 4489.0 | 4459.0 | 0 |
| a_big300_nproc3 | 300 | mori format_qs_shared, main retrieval | 6.162 | 2414.0 | 2094.0 | 0 |
| b_rerun_big300 | 300 | mori format_qs_shared: 2nd tar_make | 0.537 | 2414.0 | 2094.0 | 0 |
| a_big300_nproc6 | 300 | no mori, worker retrieval | 7.599 | 4322.0 | 4177.0 | 0 |
| a_big300_nproc6 | 300 | mori format_qs_shared, main retrieval | 6.400 | 3924.0 | 3383.0 | 0 |
| c_guard | 20 | mutate(big,z=1) result read in fresh session | 1.859 | 883.4 | 778.1 | 0 |
| d_antipattern | 20 | share() target cue always, memory=persistent | 3.129 | 790.1 | 706.7 | 0 |
| e_parquet | 20 | format_parquet_shared / unshared | 1.950 | 732.5 | 651.3 | 0 |

## targets_mech/c5_mori.csv

Source: benchmark results `targets_mech/c5_mori.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-23; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| a_big100_nproc3 | 100 | no mori, worker retrieval | 5.632 | 1854.0 | 0 |
| a_big100_nproc3 | 100 | no mori, main retrieval (qs2) | 4.950 | 3106.0 | 0 |
| a_big100_nproc3 | 100 | mori format_qs_shared, main retrieval | 4.770 | 1848.0 | 0 |
| b_rerun_big100 | 100 | mori format_qs_shared: 2nd tar_make | 0.585 | 1848.0 | 0 |
| a_big300_nproc3 | 300 | no mori, worker retrieval | 7.648 | 3333.0 | 0 |
| a_big300_nproc3 | 300 | no mori, main retrieval (qs2) | 7.747 | 4458.0 | 0 |
| a_big300_nproc3 | 300 | mori format_qs_shared, main retrieval | 6.306 | 3876.0 | 0 |
| b_rerun_big300 | 300 | mori format_qs_shared: 2nd tar_make | 0.584 | 3876.0 | 0 |
| a_big300_nproc6 | 300 | no mori, worker retrieval | 8.478 | 5778.0 | 0 |
| a_big300_nproc6 | 300 | mori format_qs_shared, main retrieval | 6.749 | 5801.0 | 0 |
| c_guard | 20 | mutate(big,z=1) result read in fresh session | 2.063 | 929.4 | 0 |
| d_antipattern | 20 | share() target cue always, memory=persistent | 3.242 | 799.0 | 0 |
| e_parquet | 20 | format_parquet_shared / unshared | 2.006 | 758.8 | 0 |

## targets_mech/c5b_mori_marshal.csv

Source: benchmark results `targets_mech/c5b_mori_marshal.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; not run on the CI platforms).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| e_marshal_100MB_nproc3 | 100 | (e0) format_qs_shared, consumers retrieval main rep1 | 4.733 | 1470.0 | 0 |
| e_marshal_100MB_nproc3 | 100 | \(e\) marshal format (plain object; share on ship), retrieval main rep1 | 4.599 | 1937.0 | 0 |
| e_marshal_100MB_nproc3 | 100 | \(f\) no mori, persistent, consumers deployment main rep1 | 7.584 | 730.6 | 0 |
| e_marshal_100MB_nproc3 | 100 | \(g\) retrieval worker, each consumer reads from disk rep1 | 5.663 | 1466.0 | 6 |
| e_marshal_100MB_nproc3 | 100 | (e0) format_qs_shared, consumers retrieval main rep2 | 4.538 | 1468.0 | 0 |
| e_marshal_100MB_nproc3 | 100 | \(e\) marshal format (plain object; share on ship), retrieval main rep2 | 4.559 | 1898.0 | 0 |
| e_marshal_100MB_nproc3 | 100 | \(f\) no mori, persistent, consumers deployment main rep2 | 7.603 | 709.4 | 0 |
| e_marshal_100MB_nproc3 | 100 | \(g\) retrieval worker, each consumer reads from disk rep2 | 5.584 | 1465.0 | 6 |
| e_marshal_300MB_nproc3 | 300 | (e0) format_qs_shared, consumers retrieval main | 5.916 | 2475.0 | 0 |
| e_marshal_300MB_nproc3 | 300 | \(e\) marshal format (plain object; share on ship), retrieval main | 5.799 | 3791.0 | 0 |
| e_marshal_300MB_nproc3 | 300 | \(f\) no mori, persistent, consumers deployment main | 8.806 | 1293.0 | 0 |
| e_marshal_rebuild_consumers | 100 | (e0) format_qs_shared, consumers retrieval main | 3.887 | 1526.0 | 0 |
| e_marshal_rebuild_consumers | 100 | \(e\) marshal format (plain object; share on ship), retrieval main | 3.920 | 1898.0 | 0 |

## targets_mech/c6_branching.csv

Source: benchmark results `targets_mech/c6_branching.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; `retrieval = "worker"`; CI platforms: 2026-12-23).

| task          |    n | method               | wall_s | peak_rss_mb | loads |
|:--------------|-----:|:---------------------|-------:|------------:|------:|
| 1e4rows_0.5ms |    1 | serial one target    |  5.896 |       340.3 |     0 |
| 1e4rows_0.5ms |   10 | serial list B=10     |  5.889 |       340.7 |     0 |
| 1e4rows_0.5ms |  100 | serial list B=100    |  6.142 |       345.4 |     0 |
| 1e4rows_0.5ms | 1000 | serial list B=1000   | 10.440 |       390.8 |     0 |
| 1e4rows_0.5ms |   10 | serial group B=10    |  5.819 |       341.0 |     0 |
| 1e4rows_0.5ms |  100 | serial group B=100   |  6.125 |       350.5 |     0 |
| 1e4rows_0.5ms | 1000 | serial group B=1000  |  8.523 |       433.6 |     0 |
| 1e4rows_0.5ms |    1 | nproc=4 one target   |  7.223 |       499.7 |     0 |
| 1e4rows_0.5ms |   10 | nproc=4 list B=10    |  3.941 |      1159.0 |     0 |
| 1e4rows_0.5ms |  100 | nproc=4 list B=100   |  3.758 |      1179.0 |     0 |
| 1e4rows_0.5ms | 1000 | nproc=4 list B=1000  |  6.092 |      1219.0 |     0 |
| 1e4rows_0.5ms |   10 | nproc=4 group B=10   |  3.881 |      1167.0 |     0 |
| 1e4rows_0.5ms |  100 | nproc=4 group B=100  |  4.089 |      1188.0 |     0 |
| 1e4rows_0.5ms | 1000 | nproc=4 group B=1000 |  5.416 |      1240.0 |     0 |

## targets_mech/c6b_tar_rep.csv

Source: benchmark results `targets_mech/c6b_tar_rep.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; `retrieval = "worker"`; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| 1000reps_20ms | 1000 | serial tar_rep batches=1000 reps=1 | 23.920 | 384.0 | 0 |
| 1000reps_20ms | 100 | serial tar_rep batches=100 reps=10 | 22.510 | 343.2 | 0 |
| 1000reps_20ms | 40 | serial tar_rep batches=40 reps=25 | 22.340 | 341.0 | 0 |
| 1000reps_20ms | 10 | serial tar_rep batches=10 reps=100 | 22.310 | 345.8 | 0 |
| 1000reps_20ms | 1000 | nproc=4 tar_rep batches=1000 reps=1 | 9.505 | 1184.0 | 0 |
| 1000reps_20ms | 100 | nproc=4 tar_rep batches=100 reps=10 | 7.678 | 1166.0 | 0 |
| 1000reps_20ms | 40 | nproc=4 tar_rep batches=40 reps=25 | 7.345 | 1166.0 | 0 |
| 1000reps_20ms | 10 | nproc=4 tar_rep batches=10 reps=100 | 8.308 | 1161.0 | 0 |
| 1000reps_20ms | 8 | nproc=4 tar_rep batches=8 reps=125 | 7.743 | 1160.0 | 0 |
| 1000reps_20ms | 4 | nproc=4 tar_rep batches=4 reps=250 | 7.764 | 1154.0 | 0 |
| 1000reps_20ms | 20 | nproc=4 tar_map_rep 2 values x 10 batches x 50 reps | 7.690 | 1170.0 | 0 |

## targets_mech/c6c_bigmap.csv

Source: benchmark results `targets_mech/c6c_bigmap.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| 6branches_200MB | 6 | serial \[retrieval=worker\]: A map over group-iterated big table target | 7.840 | 1507.0 | 6 |
| 6branches_200MB | 6 | nproc=3 \[retrieval=worker\]: A map over group-iterated big table target | 7.068 | 2793.0 | 7 |
| 6branches_200MB | 6 | serial \[retrieval=worker\]: B map over list-of-chunks target (one stored object) | 7.876 | 1518.0 | 6 |
| 6branches_200MB | 6 | nproc=3 \[retrieval=worker\]: B map over list-of-chunks target (one stored object) | 7.116 | 2163.0 | 7 |
| 6branches_200MB | 6 | serial \[retrieval=worker\]: C branches use the whole table as static dependency | 7.362 | 1147.0 | 6 |
| 6branches_200MB | 6 | nproc=3 \[retrieval=worker\]: C branches use the whole table as static dependency | 6.442 | 2081.0 | 6 |
| 6branches_200MB | 6 | serial \[retrieval=worker\]: D chunks produced per branch (dynamic chunk target) | 5.600 | 569.1 | 6 |
| 6branches_200MB | 6 | nproc=3 \[retrieval=worker\]: D chunks produced per branch (dynamic chunk target) | 4.204 | 1444.0 | 6 |
| 6branches_200MB | 6 | serial \[retrieval=auto\]: A map over group-iterated big table target | 5.468 | 1343.0 | 0 |
| 6branches_200MB | 6 | nproc=3 \[retrieval=auto\]: A map over group-iterated big table target | 5.623 | 2390.0 | 1 |
| 6branches_200MB | 6 | serial \[retrieval=auto\]: B map over list-of-chunks target (one stored object) | 5.298 | 1428.0 | 0 |
| 6branches_200MB | 6 | nproc=3 \[retrieval=auto\]: B map over list-of-chunks target (one stored object) | 5.595 | 1990.0 | 1 |
| 6branches_200MB | 6 | serial \[retrieval=auto\]: C branches use the whole table as static dependency | 6.942 | 1195.0 | 6 |
| 6branches_200MB | 6 | nproc=3 \[retrieval=auto\]: C branches use the whole table as static dependency | 6.003 | 3544.0 | 6 |
| 6branches_200MB | 6 | serial \[retrieval=auto\]: D chunks produced per branch (dynamic chunk target) | 5.427 | 563.7 | 6 |
| 6branches_200MB | 6 | nproc=3 \[retrieval=auto\]: D chunks produced per branch (dynamic chunk target) | 3.940 | 1445.0 | 6 |

## targets_mech/c7_static.csv

Source: benchmark results `targets_mech/c7_static.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; `retrieval = "worker"`; CI platforms: 2026-12-23).

| task            |   n | method              | wall_s | peak_rss_mb | loads |
|:----------------|----:|:--------------------|-------:|------------:|------:|
| n_x_50ms_serial |   6 | static tar_map rep1 |  0.975 |       341.0 |     0 |
| n_x_50ms_serial |   6 | dynamic map rep1    |  1.045 |       340.6 |     0 |
| n_x_50ms_serial |   6 | static tar_map rep2 |  0.949 |       341.1 |     0 |
| n_x_50ms_serial |   6 | dynamic map rep2    |  1.078 |       340.7 |     0 |
| n_x_50ms_serial |  60 | static tar_map rep1 |  3.849 |       340.8 |     0 |
| n_x_50ms_serial |  60 | dynamic map rep1    |  3.957 |       341.0 |     0 |
| n_x_50ms_serial |  60 | static tar_map rep2 |  3.847 |       340.8 |     0 |
| n_x_50ms_serial |  60 | dynamic map rep2    |  3.883 |       340.9 |     0 |
| n_x_50ms_serial | 300 | static tar_map rep1 | 16.840 |       340.7 |     0 |
| n_x_50ms_serial | 300 | dynamic map rep1    | 16.990 |       344.8 |     0 |
| n_x_50ms_serial | 300 | static tar_map rep2 | 17.040 |       337.6 |     0 |
| n_x_50ms_serial | 300 | dynamic map rep2    | 16.850 |       343.5 |     0 |

## targets_mech/c8_level.csv

Source: benchmark results `targets_mech/c8_level.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; `retrieval = "worker"`; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| dt_6jobs | 6 | 1 target, 6 jobs sequential, DT threads = 6 rep1 | 4.715 | 792.4 | 0 |
| dt_6jobs | 1 | 1 target, 6 jobs sequential, DT threads = 1 rep1 | 9.145 | 783.4 | 0 |
| dt_6jobs | 1 | 6 branches x 1 thread, NPROC=6 rep1 | 5.012 | 3350.0 | 0 |
| dt_6jobs | 2 | 6 branches x 2 threads, NPROC=6 (=12 threads) rep1 | 4.894 | 3347.0 | 0 |
| dt_6jobs | 6 | 6 branches x 6 threads, NPROC=6 (36 threads, oversubscribed) rep1 | 6.165 | 3383.0 | 0 |
| dt_6jobs | 12 | 6 branches x 12 threads, NPROC=6 (72 threads) rep1 | 11.400 | 3423.0 | 0 |
| dt_6jobs | 6 | 1 target, 6 jobs sequential, DT threads = 6 rep2 | 5.647 | 786.6 | 0 |
| dt_6jobs | 1 | 1 target, 6 jobs sequential, DT threads = 1 rep2 | 9.517 | 782.8 | 0 |
| dt_6jobs | 1 | 6 branches x 1 thread, NPROC=6 rep2 | 5.231 | 3366.0 | 0 |
| dt_6jobs | 2 | 6 branches x 2 threads, NPROC=6 (=12 threads) rep2 | 4.502 | 3346.0 | 0 |
| dt_6jobs | 6 | 6 branches x 6 threads, NPROC=6 (36 threads, oversubscribed) rep2 | 5.291 | 3375.0 | 0 |
| dt_6jobs | 12 | 6 branches x 12 threads, NPROC=6 (72 threads) rep2 | 13.490 | 3414.0 | 0 |

## targets_mech/c9_partial.csv

Source: benchmark results `targets_mech/c9_partial.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | wall_s | peak_rss_mb | loads |
|:---|---:|:---|---:|---:|---:|
| a_dependency | 5 | path via tar_path_target(big) symbol | 0.656 | 279.3 | 0 |
| a_dependency | 5 | if (FALSE) big | 0.679 | 280.1 | 0 |
| a_dependency | 5 | tar_target_raw(deps = 'big') | 0.653 | 288.3 | 0 |
| a_dependency | 5 | tar_read(big) in command (loads all) | NA | NA | NA |
| a_dependency | 5 | path string only (undeclared) | NA | NA | NA |
| b_serial_300MB | 300 | normal retrieval, then subset 2 cols (nanoparquet format) | 0.832 | 577.5 | 0 |
| b_serial_300MB | 300 | retrieval none + nanoparquet col_select 2 cols | 0.634 | 291.2 | 0 |
| b_serial_300MB | 300 | retrieval none + arrow open_dataset select 2 cols | 0.801 | 538.5 | 0 |
| b_serial_300MB | 300 | retrieval none + duckdb sum(x1),sum(x2) | 0.588 | 406.2 | 0 |
| b_serial_300MB | 300 | normal retrieval, then filter x1 \< 0.01 (1% rows) | 0.844 | 565.7 | 0 |
| b_serial_300MB | 300 | retrieval none + arrow filter x1 \< 0.01 | 0.636 | 322.5 | 0 |
| b_serial_300MB | 300 | retrieval none + duckdb filter x1 \< 0.01 | 0.589 | 315.8 | 0 |
| b_serial_300MB | 300 | qs2 format big: normal retrieval then subset | 1.072 | 549.3 | 0 |
| b_serial_300MB | 300 | qs2 format big: retrieval none + qs2::qs_read whole then subset | 1.071 | 551.2 | 0 |
| c_nproc3_300MB | 300 | nproc=3 normal retrieval=worker | 2.101 | 1813.0 | 0 |
| c_nproc3_300MB | 300 | nproc=3 normal retrieval=main (big shipped by main) | 2.396 | 4534.0 | 0 |
| c_nproc3_300MB | 300 | nproc=3 retrieval=none storage=worker, nanoparquet col_select | 1.892 | 763.6 | 0 |
| c_nproc3_300MB | 300 | nproc=3 retrieval=none storage=main, nanoparquet col_select | 1.913 | 1116.0 | 0 |
| c_nproc3_300MB | 300 | nproc=3 qs2 big, retrieval=none, qs_read whole then subset | 2.254 | 1664.0 | 0 |
| d_file_target_300MB | 300 | format = file parquet target; consumer reads path with col_select | 0.634 | 291.0 | 0 |
| d_file_target_300MB_uptodate | 300 | format = file: up-to-date make (rehashes file) | 0.429 | 1236.0 | 0 |
| d_file_target_300MB_uptodate | 300 | format parquet (nanoparquet) store target: up-to-date make | 0.437 | 1351.0 | 0 |
| t_store_arg | 5 | tar_make(store = 'alt_store'): tar_path_target(big) inside command | 0.651 | 274.8 | 0 |

## textfiles/text.csv

Source: benchmark results `textfiles/text.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| read the whole CSV | 5e+05 | read.csv() | 1.02400 | 20.020 | TRUE |
| read the whole CSV | 5e+05 | readr::read_csv(), up to 4 threads | 0.13380 | 2.616 | TRUE |
| read the whole CSV | 5e+05 | data.table::fread(), 1 thread | 0.08140 | 1.592 | TRUE |
| read the whole CSV | 5e+05 | data.table::fread(), up to 4 threads | 0.05115 | 1.000 | TRUE |
| read the whole CSV | 5e+05 | arrow::read_csv_arrow(), up to 4 threads | 0.06293 | 1.230 | TRUE |
| read the whole CSV | 5e+05 | duckdb: read_csv() in SQL, up to 4 threads | 0.17980 | 3.515 | TRUE |
| read the whole CSV | 5e+05 | nanoparquet::read_parquet() of a parquet copy | 0.05129 | 1.003 | TRUE |
| read 2 of the 6 columns | 5e+05 | read.csv(colClasses = "NULL") | 0.34960 | 29.740 | TRUE |
| read 2 of the 6 columns | 5e+05 | readr::read_csv(col_select = ), up to 4 threads | 0.05043 | 4.289 | TRUE |
| read 2 of the 6 columns | 5e+05 | data.table::fread(select = ), up to 4 threads | 0.01230 | 1.046 | TRUE |
| read 2 of the 6 columns | 5e+05 | duckdb: read_csv() in SQL, up to 4 threads | 0.10250 | 8.716 | TRUE |
| read 2 of the 6 columns | 5e+05 | nanoparquet::read_parquet() of a parquet copy | 0.01176 | 1.000 | TRUE |
| write the CSV | 5e+05 | write.csv() | 0.58380 | 21.460 | TRUE |
| write the CSV | 5e+05 | readr::write_csv(), up to 4 threads | 0.06152 | 2.261 | TRUE |
| write the CSV | 5e+05 | data.table::fwrite(), 1 thread | 0.07771 | 2.856 | TRUE |
| write the CSV | 5e+05 | data.table::fwrite(), up to 4 threads | 0.02721 | 1.000 | TRUE |
| turn 500,000 date strings (1,500 distinct) into dates | 5e+05 | as.Date(x) | 1.74400 | 108.900 | TRUE |
| turn 500,000 date strings (1,500 distinct) into dates | 5e+05 | as.Date(x, format = "%Y-%m-%d") | 1.15100 | 71.880 | TRUE |
| turn 500,000 date strings (1,500 distinct) into dates | 5e+05 | as.Date(unique(x))\[match(x, unique(x))\] | 0.01601 | 1.000 | TRUE |
| turn 500,000 date strings (1,500 distinct) into dates | 5e+05 | readr::parse_date(x) | 0.06337 | 3.957 | TRUE |

## vectorize/b1_rbind.csv

Source: benchmark results `vectorize/b1_rbind.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-02, 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| rbind 100 dfs x 10 rows | 1e+03 | do_call_rbind | 0.0015560 | 49.110 | TRUE |
| rbind 100 dfs x 10 rows | 1e+03 | list_rbind | 0.0002184 | 6.894 | TRUE |
| rbind 100 dfs x 10 rows | 1e+03 | rbindlist | 0.0001019 | 3.217 | TRUE |
| rbind 100 dfs x 10 rows | 1e+03 | collapse_rowbind | 0.0000341 | 1.076 | TRUE |
| rbind 100 dfs x 10 rows | 1e+03 | collapse_rbind | 0.0000317 | 1.000 | TRUE |
| rbind 100 dfs x 10 rows | 1e+03 | Reduce_rbind | 0.0044370 | 140.100 | TRUE |
| rbind 100 dfs x 10 rows | 1e+03 | vec_rbind | 0.0002332 | 7.364 | TRUE |
| rbind 1000 dfs x 10 rows | 1e+04 | do_call_rbind | 0.0160800 | 60.230 | TRUE |
| rbind 1000 dfs x 10 rows | 1e+04 | list_rbind | 0.0019800 | 7.416 | TRUE |
| rbind 1000 dfs x 10 rows | 1e+04 | rbindlist | 0.0005146 | 1.927 | TRUE |
| rbind 1000 dfs x 10 rows | 1e+04 | collapse_rowbind | 0.0002919 | 1.093 | TRUE |
| rbind 1000 dfs x 10 rows | 1e+04 | collapse_rbind | 0.0002670 | 1.000 | TRUE |
| rbind 1000 dfs x 10 rows | 1e+04 | Reduce_rbind | 0.1286000 | 481.600 | TRUE |
| rbind 1000 dfs x 10 rows | 1e+04 | vec_rbind | 0.0068730 | 25.740 | TRUE |
| rbind 10000 dfs x 10 rows | 1e+05 | do_call_rbind | 0.1988000 | 55.030 | TRUE |
| rbind 10000 dfs x 10 rows | 1e+05 | list_rbind | 0.0263700 | 7.301 | TRUE |
| rbind 10000 dfs x 10 rows | 1e+05 | rbindlist | 0.0080290 | 2.223 | TRUE |
| rbind 10000 dfs x 10 rows | 1e+05 | collapse_rowbind | 0.0040640 | 1.125 | TRUE |
| rbind 10000 dfs x 10 rows | 1e+05 | collapse_rbind | 0.0036120 | 1.000 | TRUE |
| rbind 10000 dfs x 10 rows | 1e+05 | vec_rbind | 0.9560000 | 264.600 | TRUE |
| rbind 100 dfs x 1000 rows | 1e+05 | do_call_rbind | 0.0084240 | 89.580 | TRUE |
| rbind 100 dfs x 1000 rows | 1e+05 | list_rbind | 0.0008424 | 8.958 | TRUE |
| rbind 100 dfs x 1000 rows | 1e+05 | rbindlist | 0.0006757 | 7.186 | TRUE |
| rbind 100 dfs x 1000 rows | 1e+05 | collapse_rowbind | 0.0000963 | 1.024 | TRUE |
| rbind 100 dfs x 1000 rows | 1e+05 | collapse_rbind | 0.0000940 | 1.000 | TRUE |
| rbind 100 dfs x 1000 rows | 1e+05 | Reduce_rbind | 0.1079000 | 1148.000 | TRUE |
| rbind 100 dfs x 1000 rows | 1e+05 | vec_rbind | 0.0012250 | 13.030 | TRUE |
| rbind 10 dfs x 100000 rows | 1e+06 | do_call_rbind | 0.0288100 | 63.930 | TRUE |
| rbind 10 dfs x 100000 rows | 1e+06 | list_rbind | 0.0061390 | 13.620 | TRUE |
| rbind 10 dfs x 100000 rows | 1e+06 | rbindlist | 0.0058020 | 12.880 | TRUE |
| rbind 10 dfs x 100000 rows | 1e+06 | collapse_rowbind | 0.0004673 | 1.037 | TRUE |
| rbind 10 dfs x 100000 rows | 1e+06 | collapse_rbind | 0.0004506 | 1.000 | TRUE |
| rbind 10 dfs x 100000 rows | 1e+06 | Reduce_rbind | 0.0812000 | 180.200 | TRUE |
| rbind 10 dfs x 100000 rows | 1e+06 | vec_rbind | 0.0095370 | 21.170 | TRUE |
| rbind 5 dfs x 1e+06 rows | 5e+06 | do_call_rbind | 0.1033000 | 40.810 | TRUE |
| rbind 5 dfs x 1e+06 rows | 5e+06 | list_rbind | 0.0334400 | 13.220 | TRUE |
| rbind 5 dfs x 1e+06 rows | 5e+06 | rbindlist | 0.0297400 | 11.750 | TRUE |
| rbind 5 dfs x 1e+06 rows | 5e+06 | collapse_rowbind | 0.0027440 | 1.084 | TRUE |
| rbind 5 dfs x 1e+06 rows | 5e+06 | collapse_rbind | 0.0025300 | 1.000 | TRUE |
| rbind 5 dfs x 1e+06 rows | 5e+06 | Reduce_rbind | 0.2197000 | 86.820 | TRUE |
| rbind 5 dfs x 1e+06 rows | 5e+06 | vec_rbind | 0.0488600 | 19.310 | TRUE |
| rbind 1000 dfs x 10 rows | 1e+04 | rbindlist_1thread | 0.0005472 | 1.924 | TRUE |
| rbind 1000 dfs x 10 rows | 1e+04 | collapse_rowbind_1thread | 0.0002844 | 1.000 | TRUE |
| rbind 100 dfs x 1000 rows | 1e+05 | rbindlist_1thread | 0.0007251 | 7.434 | TRUE |
| rbind 100 dfs x 1000 rows | 1e+05 | collapse_rowbind_1thread | 0.0000975 | 1.000 | TRUE |
| rbind 5 dfs x 1e+06 rows | 5e+06 | rbindlist_1thread | 0.0353600 | 11.500 | TRUE |
| rbind 5 dfs x 1e+06 rows | 5e+06 | collapse_rowbind_1thread | 0.0030750 | 1.000 | TRUE |

## vectorize/b2_groups.csv

Source: benchmark results `vectorize/b2_groups.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| group mean, 1000 rows, 10 groups | 1e+03 | split_lapply | 0.0000487 | 5.798 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | tapply | 0.0000644 | 7.666 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | split_df_map | 0.0001950 | 23.200 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | rowsum_tabulate | 0.0000438 | 5.212 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | collapse_fmean | 0.0000084 | 1.000 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | collapse_fmean_GRP | 0.0000179 | 2.134 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | dt_by | 0.0002915 | 34.680 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | dplyr_by | 0.0008145 | 96.900 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | dt_by_1thread | 0.0002227 | 26.500 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | collapse_fmean_1thread | 0.0000084 | 1.000 | TRUE |
| group mean, 1000 rows, 10 groups | 1e+03 | collapse_fmean_4threads | 0.0000082 | 1.000 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | split_lapply | 0.0001902 | 20.990 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | tapply | 0.0002019 | 22.280 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | split_df_map | 0.0013570 | 149.700 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | rowsum_tabulate | 0.0000456 | 5.027 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | collapse_fmean | 0.0000091 | 1.000 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | collapse_fmean_GRP | 0.0000175 | 1.928 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | dt_by | 0.0002944 | 32.490 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | dplyr_by | 0.0011150 | 123.100 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | dt_by_1thread | 0.0002192 | 25.280 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | collapse_fmean_1thread | 0.0000087 | 1.000 | TRUE |
| group mean, 1000 rows, 100 groups | 1e+03 | collapse_fmean_4threads | 0.0000087 | 1.000 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | split_lapply | 0.0013890 | 8.015 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | tapply | 0.0019740 | 11.400 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | split_df_map | 0.0036450 | 21.040 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | rowsum_tabulate | 0.0013560 | 7.829 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | collapse_fmean | 0.0001732 | 1.000 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | collapse_fmean_GRP | 0.0003145 | 1.815 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | dt_by | 0.0010950 | 6.323 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | dplyr_by | 0.0014260 | 8.233 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | dt_by_1thread | 0.0019560 | 10.680 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | collapse_fmean_1thread | 0.0001832 | 1.000 | TRUE |
| group mean, 100000 rows, 10 groups | 1e+05 | collapse_fmean_4threads | 0.0001892 | 1.000 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | split_lapply | 0.0259700 | 70.250 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | tapply | 0.0247400 | 66.950 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | rowsum_tabulate | 0.0055050 | 14.900 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | collapse_fmean | 0.0003696 | 1.000 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | collapse_fmean_GRP | 0.0004247 | 1.149 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | dt_by | 0.0010460 | 2.829 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | dplyr_by | 0.0398300 | 107.800 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | dt_by_1thread | 0.0014030 | 3.668 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | collapse_fmean_1thread | 0.0003825 | 1.000 | TRUE |
| group mean, 100000 rows, 10000 groups | 1e+05 | collapse_fmean_4threads | 0.0003659 | 1.000 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | split_lapply | 0.0142000 | 9.028 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | tapply | 0.0208200 | 13.240 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | split_df_map | 0.0290700 | 18.480 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | rowsum_tabulate | 0.0140000 | 8.897 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | collapse_fmean | 0.0015730 | 1.000 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | collapse_fmean_GRP | 0.0030350 | 1.929 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | dt_by | 0.0064680 | 4.111 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | dplyr_by | 0.0074200 | 4.717 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | dt_by_1thread | 0.0149800 | 9.549 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | collapse_fmean_1thread | 0.0015680 | 1.000 | TRUE |
| group mean, 1e+06 rows, 10 groups | 1e+06 | collapse_fmean_4threads | 0.0015710 | 1.000 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | split_lapply | 0.3462000 | 55.790 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | tapply | 0.3250000 | 52.380 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | rowsum_tabulate | 0.0916300 | 14.770 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | collapse_fmean | 0.0068840 | 1.109 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | collapse_fmean_GRP | 0.0062040 | 1.000 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | dt_by | 0.0116500 | 1.878 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | dplyr_by | 0.3435000 | 55.370 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | dt_by_1thread | 0.0238300 | 3.395 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | collapse_fmean_1thread | 0.0070190 | 1.000 | TRUE |
| group mean, 1e+06 rows, 100000 groups | 1e+06 | collapse_fmean_4threads | 0.0070760 | 1.000 | TRUE |

## vectorize/b3_elementwise.csv

Source: benchmark results `vectorize/b3_elementwise.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| scalar op over vector | 1e+03 | sapply | 0.0002810 | 50.390 | TRUE |
| scalar op over vector | 1e+03 | vapply | 0.0005334 | 95.670 | TRUE |
| scalar op over vector | 1e+03 | map_dbl | 0.0002859 | 51.280 | TRUE |
| scalar op over vector | 1e+03 | lapply_unlist | 0.0002657 | 47.650 | TRUE |
| scalar op over vector | 1e+03 | vectorized | 0.0000205 | 3.684 | TRUE |
| scalar op over vector | 1e+03 | vec_fifelse | 0.0000056 | 1.000 | TRUE |
| scalar op over vector | 1e+03 | vec_arith | 0.0000205 | 3.684 | TRUE |
| sqrt over vector | 1e+03 | lapply_unlist | 0.0002458 | 101.600 | TRUE |
| sqrt over vector | 1e+03 | map_dbl | 0.0001671 | 69.060 | TRUE |
| sqrt over vector | 1e+03 | vectorized | 0.0000024 | 1.000 | TRUE |
| scalar op over vector | 1e+05 | sapply | 0.1082000 | 131.000 | TRUE |
| scalar op over vector | 1e+05 | vapply | 0.0583500 | 70.630 | TRUE |
| scalar op over vector | 1e+05 | map_dbl | 0.0468400 | 56.700 | TRUE |
| scalar op over vector | 1e+05 | lapply_unlist | 0.0922800 | 111.700 | TRUE |
| scalar op over vector | 1e+05 | vectorized | 0.0019850 | 2.402 | TRUE |
| scalar op over vector | 1e+05 | vec_fifelse | 0.0008261 | 1.000 | TRUE |
| scalar op over vector | 1e+05 | vec_arith | 0.0027240 | 3.297 | TRUE |
| sqrt over vector | 1e+05 | lapply_unlist | 0.0257300 | 111.900 | TRUE |
| sqrt over vector | 1e+05 | map_dbl | 0.0244500 | 106.400 | TRUE |
| sqrt over vector | 1e+05 | vectorized | 0.0002298 | 1.000 | TRUE |
| scalar op over vector | 1e+06 | sapply | 0.8367000 | 81.740 | TRUE |
| scalar op over vector | 1e+06 | vapply | 0.5601000 | 54.710 | TRUE |
| scalar op over vector | 1e+06 | map_dbl | 0.5442000 | 53.160 | TRUE |
| scalar op over vector | 1e+06 | lapply_unlist | 0.9880000 | 96.520 | TRUE |
| scalar op over vector | 1e+06 | vectorized | 0.0596600 | 5.828 | TRUE |
| scalar op over vector | 1e+06 | vec_fifelse | 0.0102400 | 1.000 | TRUE |
| scalar op over vector | 1e+06 | vec_arith | 0.0387400 | 3.785 | TRUE |
| sqrt over vector | 1e+06 | lapply_unlist | 0.3484000 | 94.140 | TRUE |
| sqrt over vector | 1e+06 | map_dbl | 0.2495000 | 67.430 | TRUE |
| sqrt over vector | 1e+06 | vectorized | 0.0037010 | 1.000 | TRUE |
| row mean/sum of 10-col matrix | 1e+03 | apply_mean | 0.0035610 | 811.700 | TRUE |
| row mean/sum of 10-col matrix | 1e+03 | apply_sum_div | 0.0005412 | 123.400 | TRUE |
| row mean/sum of 10-col matrix | 1e+03 | rowMeans | 0.0000044 | 1.000 | TRUE |
| row mean/sum of 10-col matrix | 1e+03 | Rfast_rowmeans | 0.0000046 | 1.056 | TRUE |
| row mean/sum of 10-col matrix | 1e+03 | collapse_fmean_t | 0.0000345 | 7.860 | TRUE |
| row mean/sum of 10-col matrix | 1e+03 | reduce_plus | 0.0001283 | 29.250 | TRUE |
| row var of 10-col matrix | 1e+03 | apply_var | 0.0039250 | 291.000 | TRUE |
| row var of 10-col matrix | 1e+03 | Rfast_rowVars | 0.0000137 | 1.014 | TRUE |
| row var of 10-col matrix | 1e+03 | vector_formula | 0.0000135 | 1.000 | TRUE |
| row mean/sum of 10-col matrix | 1e+05 | apply_mean | 0.3655000 | 985.400 | TRUE |
| row mean/sum of 10-col matrix | 1e+05 | apply_sum_div | 0.1352000 | 364.600 | TRUE |
| row mean/sum of 10-col matrix | 1e+05 | rowMeans | 0.0003709 | 1.000 | TRUE |
| row mean/sum of 10-col matrix | 1e+05 | Rfast_rowmeans | 0.0009479 | 2.556 | TRUE |
| row mean/sum of 10-col matrix | 1e+05 | collapse_fmean_t | 0.0040790 | 11.000 | TRUE |
| row mean/sum of 10-col matrix | 1e+05 | reduce_plus | 0.0130100 | 35.080 | TRUE |
| row var of 10-col matrix | 1e+05 | apply_var | 0.5328000 | 508.700 | TRUE |
| row var of 10-col matrix | 1e+05 | Rfast_rowVars | 0.0012990 | 1.240 | TRUE |
| row var of 10-col matrix | 1e+05 | vector_formula | 0.0010470 | 1.000 | TRUE |
| row mean/sum of 10-col matrix | 1e+06 | apply_mean | 2.5750000 | 687.100 | TRUE |
| row mean/sum of 10-col matrix | 1e+06 | apply_sum_div | 1.3430000 | 358.500 | TRUE |
| row mean/sum of 10-col matrix | 1e+06 | rowMeans | 0.0037470 | 1.000 | TRUE |
| row mean/sum of 10-col matrix | 1e+06 | Rfast_rowmeans | 0.0048570 | 1.296 | TRUE |
| row mean/sum of 10-col matrix | 1e+06 | collapse_fmean_t | 0.0258800 | 6.906 | TRUE |
| row mean/sum of 10-col matrix | 1e+06 | reduce_plus | 0.2696000 | 71.950 | TRUE |
| row var of 10-col matrix | 1e+06 | apply_var | 6.6960000 | 285.500 | TRUE |
| row var of 10-col matrix | 1e+06 | Rfast_rowVars | 0.0234500 | 1.000 | TRUE |
| row var of 10-col matrix | 1e+06 | vector_formula | 0.0718600 | 3.064 | TRUE |

## vectorize/b4_pairs.csv

Source: benchmark results `vectorize/b4_pairs.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| pairwise min | 1e+03 | mapply_min | 0.0003832 | 42.880 | TRUE |
| pairwise min | 1e+03 | map2_dbl | 0.0003495 | 39.110 | TRUE |
| pairwise min | 1e+03 | pmin | 0.0000116 | 1.298 | TRUE |
| pairwise min | 1e+03 | ifelse | 0.0000290 | 3.245 | TRUE |
| pairwise min | 1e+03 | fifelse | 0.0000089 | 1.000 | TRUE |
| pairwise min | 1e+03 | kit_iif | 0.0000090 | 1.002 | TRUE |
| pairwise min (map2 1e6 incl) | 1e+03 | map2_dbl | 0.0003981 | 61.450 | TRUE |
| pairwise min (map2 1e6 incl) | 1e+03 | pmin | 0.0000065 | 1.000 | TRUE |
| flatten list of scalars | 1e+03 | do_call_c | 0.0000374 | 3.325 | TRUE |
| flatten list of scalars | 1e+03 | unlist | 0.0000112 | 1.000 | TRUE |
| flatten list of scalars | 1e+03 | vec_c | 0.0001113 | 9.905 | TRUE |
| flatten list of scalars | 1e+03 | purrr_list_c | 0.0001492 | 13.280 | TRUE |
| flatten list of scalars | 1e+03 | sapply_identity | 0.0002307 | 20.530 | TRUE |
| recode 3 levels | 1e+03 | sapply_switch | 0.0001991 | 18.890 | TRUE |
| recode 3 levels | 1e+03 | case_when | 0.0000622 | 5.903 | TRUE |
| recode 3 levels | 1e+03 | fcase | 0.0000204 | 1.938 | TRUE |
| recode 3 levels | 1e+03 | lookup | 0.0000134 | 1.272 | TRUE |
| recode 3 levels | 1e+03 | match_idx | 0.0000105 | 1.000 | TRUE |
| pairwise min | 1e+05 | mapply_min | 0.0872600 | 224.200 | TRUE |
| pairwise min | 1e+05 | map2_dbl | 0.0723000 | 185.800 | TRUE |
| pairwise min | 1e+05 | pmin | 0.0005643 | 1.450 | TRUE |
| pairwise min | 1e+05 | ifelse | 0.0018130 | 4.660 | TRUE |
| pairwise min | 1e+05 | fifelse | 0.0003891 | 1.000 | TRUE |
| pairwise min | 1e+05 | kit_iif | 0.0004345 | 1.116 | TRUE |
| pairwise min (map2 1e6 incl) | 1e+05 | map2_dbl | 0.0453400 | 21.420 | TRUE |
| pairwise min (map2 1e6 incl) | 1e+05 | pmin | 0.0021170 | 1.000 | TRUE |
| flatten list of scalars | 1e+05 | do_call_c | 0.0091000 | 5.744 | TRUE |
| flatten list of scalars | 1e+05 | unlist | 0.0015840 | 1.000 | TRUE |
| flatten list of scalars | 1e+05 | vec_c | 0.0131600 | 8.308 | TRUE |
| flatten list of scalars | 1e+05 | purrr_list_c | 0.0125100 | 7.897 | TRUE |
| flatten list of scalars | 1e+05 | sapply_identity | 0.0296800 | 18.730 | TRUE |
| recode 3 levels | 1e+05 | sapply_switch | 0.0211700 | 23.230 | TRUE |
| recode 3 levels | 1e+05 | case_when | 0.0021470 | 2.355 | TRUE |
| recode 3 levels | 1e+05 | fcase | 0.0023290 | 2.556 | TRUE |
| recode 3 levels | 1e+05 | lookup | 0.0013190 | 1.448 | TRUE |
| recode 3 levels | 1e+05 | match_idx | 0.0009114 | 1.000 | TRUE |
| pairwise min | 1e+06 | pmin | 0.0060800 | 4.300 | TRUE |
| pairwise min | 1e+06 | ifelse | 0.0146600 | 10.370 | TRUE |
| pairwise min | 1e+06 | fifelse | 0.0025420 | 1.798 | TRUE |
| pairwise min | 1e+06 | kit_iif | 0.0014140 | 1.000 | TRUE |
| pairwise min (map2 1e6 incl) | 1e+06 | map2_dbl | 0.3849000 | 46.030 | TRUE |
| pairwise min (map2 1e6 incl) | 1e+06 | pmin | 0.0083620 | 1.000 | TRUE |
| flatten list of scalars | 1e+06 | do_call_c | 0.0962900 | 5.572 | TRUE |
| flatten list of scalars | 1e+06 | unlist | 0.0172800 | 1.000 | TRUE |
| flatten list of scalars | 1e+06 | vec_c | 0.1307000 | 7.565 | TRUE |
| flatten list of scalars | 1e+06 | purrr_list_c | 0.1248000 | 7.219 | TRUE |
| flatten list of scalars | 1e+06 | sapply_identity | 0.2554000 | 14.780 | TRUE |
| recode 3 levels | 1e+06 | sapply_switch | 0.2286000 | 18.220 | TRUE |
| recode 3 levels | 1e+06 | case_when | 0.0235500 | 1.877 | TRUE |
| recode 3 levels | 1e+06 | fcase | 0.0270700 | 2.157 | TRUE |
| recode 3 levels | 1e+06 | lookup | 0.0162300 | 1.294 | TRUE |
| recode 3 levels | 1e+06 | match_idx | 0.0125500 | 1.000 | TRUE |
| pairwise min | 1e+05 | fifelse_1thread | 0.0002562 | 1.000 | TRUE |
| pairwise min | 1e+05 | kit_iif_1thread | 0.0003564 | 1.391 | TRUE |
| pairwise min | 1e+05 | kit_iif_4threads | 0.0001675 | 1.000 | TRUE |
| pairwise min | 1e+06 | fifelse_1thread | 0.0034560 | 1.396 | TRUE |
| pairwise min | 1e+06 | kit_iif_1thread | 0.0024760 | 1.000 | TRUE |
| pairwise min | 1e+06 | kit_iif_4threads | 0.0021730 | 1.000 | TRUE |

## vectorize/b5_text.csv

Source: benchmark results `vectorize/b5_text.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| any of 10 terms in text | 1e+03 | map_str_detect | 0.002187 | 1.077 | TRUE |
| any of 10 terms in text | 1e+03 | map_stri_fixed | 0.002033 | 1.001 | TRUE |
| any of 10 terms in text | 1e+03 | stri_fixed_outer | 0.002345 | 1.155 | TRUE |
| any of 10 terms in text | 1e+03 | stri_fixed_outer_loop | 0.002030 | 1.000 | TRUE |
| any of 10 terms in text | 1e+03 | alternation_regex | 0.008470 | 4.172 | TRUE |
| any of 10 terms in text | 1e+03 | base_grepl_fixed_loop | 0.002032 | 1.001 | TRUE |
| any of 10 terms in text | 1e+03 | per_doc_map | 0.003474 | 1.711 | TRUE |
| count 200 terms (per-term totals) | 1e+03 | loop_count | 0.040450 | 1.155 | TRUE |
| count 200 terms (per-term totals) | 1e+03 | one_collapsed_text | 0.035020 | 1.000 | TRUE |
| replace 200-term dictionary | 1e+03 | loop | 0.041320 | 1.101 | TRUE |
| replace 200-term dictionary | 1e+03 | vectorize_all_FALSE | 0.037520 | 1.000 | TRUE |
| replace 200-term dictionary | 1e+03 | purrr_reduce | 0.041820 | 1.115 | TRUE |
| replace 200-term dictionary | 1e+03 | base_gsub_fixed_loop | 0.042390 | 1.130 | TRUE |
| any of 10 terms in text | 1e+04 | map_str_detect | 0.020600 | 1.021 | TRUE |
| any of 10 terms in text | 1e+04 | map_stri_fixed | 0.020340 | 1.008 | TRUE |
| any of 10 terms in text | 1e+04 | stri_fixed_outer | 0.023600 | 1.170 | TRUE |
| any of 10 terms in text | 1e+04 | stri_fixed_outer_loop | 0.020180 | 1.000 | TRUE |
| any of 10 terms in text | 1e+04 | alternation_regex | 0.081490 | 4.038 | TRUE |
| any of 10 terms in text | 1e+04 | base_grepl_fixed_loop | 0.020710 | 1.026 | TRUE |
| any of 10 terms in text | 1e+04 | per_doc_map | 0.033090 | 1.639 | TRUE |
| count 200 terms (per-term totals) | 1e+04 | loop_count | 0.400800 | 1.146 | TRUE |
| count 200 terms (per-term totals) | 1e+04 | one_collapsed_text | 0.349900 | 1.000 | TRUE |
| replace 200-term dictionary | 1e+04 | loop | 0.418600 | 1.089 | TRUE |
| replace 200-term dictionary | 1e+04 | vectorize_all_FALSE | 0.384200 | 1.000 | TRUE |
| replace 200-term dictionary | 1e+04 | purrr_reduce | 0.417000 | 1.085 | TRUE |
| replace 200-term dictionary | 1e+04 | base_gsub_fixed_loop | 0.418100 | 1.088 | TRUE |
| any of 10 terms in text | 1e+05 | map_str_detect | 0.225400 | 1.054 | TRUE |
| any of 10 terms in text | 1e+05 | map_stri_fixed | 0.224500 | 1.050 | TRUE |
| any of 10 terms in text | 1e+05 | stri_fixed_outer | 0.245000 | 1.146 | TRUE |
| any of 10 terms in text | 1e+05 | stri_fixed_outer_loop | 0.213800 | 1.000 | TRUE |
| any of 10 terms in text | 1e+05 | alternation_regex | 0.907300 | 4.244 | TRUE |
| any of 10 terms in text | 1e+05 | base_grepl_fixed_loop | 0.231300 | 1.082 | TRUE |
| any of 10 terms in text | 1e+05 | per_doc_map | 0.350300 | 1.639 | TRUE |
| count 200 terms (per-term totals) | 1e+05 | loop_count | 4.500000 | 1.287 | TRUE |
| count 200 terms (per-term totals) | 1e+05 | one_collapsed_text | 3.497000 | 1.000 | TRUE |

## vectorize/b6_text_tricks.csv

Source: benchmark results `vectorize/b6_text_tricks.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| G1 fixed prefilter, rare literal (hit \~1%) | 1e+04 | regex_only | 1.33600 | 6.407 | TRUE |
| G1 fixed prefilter, rare literal (hit \~1%) | 1e+04 | fixed_prefilter | 0.20850 | 1.000 | TRUE |
| G1 fixed prefilter, common literal (hit \~50-90%) | 1e+04 | regex_only | 1.70700 | 1.037 | TRUE |
| G1 fixed prefilter, common literal (hit \~50-90%) | 1e+04 | fixed_prefilter | 1.64600 | 1.000 | TRUE |
| G2 windowed regex anchored on rare token | 1e+04 | full_regex | 1.32500 | 6.011 | TRUE |
| G2 windowed regex anchored on rare token | 1e+04 | windowed | 0.22040 | 1.000 | TRUE |
| G4 lowercase once vs case_insensitive per term | 1e+04 | fixed_case_insensitive | 5.68000 | 6.919 | TRUE |
| G4 lowercase once vs case_insensitive per term | 1e+04 | lowercase_once | 0.82090 | 1.000 | FALSE |
| G4 lowercase once vs case_insensitive per term | 1e+04 | lowercase_once_base_tolower | 0.99550 | 1.213 | FALSE |
| G4 lowercase once vs case_insensitive per term | 1e+04 | regex_case_insensitive | 5.88400 | 7.168 | TRUE |
| G1 fixed prefilter, rare literal (hit \~1%) | 1e+05 | regex_only | 13.27000 | 6.257 | TRUE |
| G1 fixed prefilter, rare literal (hit \~1%) | 1e+05 | fixed_prefilter | 2.12000 | 1.000 | TRUE |
| G1 fixed prefilter, common literal (hit \~50-90%) | 1e+05 | regex_only | 17.08000 | 1.035 | TRUE |
| G1 fixed prefilter, common literal (hit \~50-90%) | 1e+05 | fixed_prefilter | 16.51000 | 1.000 | TRUE |
| G2 windowed regex anchored on rare token | 1e+05 | full_regex | 13.33000 | 5.755 | TRUE |
| G2 windowed regex anchored on rare token | 1e+05 | windowed | 2.31600 | 1.000 | FALSE |
| G4 lowercase once vs case_insensitive per term | 1e+05 | fixed_case_insensitive | 57.05000 | 6.899 | TRUE |
| G4 lowercase once vs case_insensitive per term | 1e+05 | lowercase_once | 8.26900 | 1.000 | FALSE |
| G4 lowercase once vs case_insensitive per term | 1e+05 | lowercase_once_base_tolower | 10.19000 | 1.232 | FALSE |
| G4 lowercase once vs case_insensitive per term | 1e+05 | regex_case_insensitive | 58.98000 | 7.132 | TRUE |
| G5 unique-then-match, dup rate 10% stri_trans_general | 1e+05 | direct | 0.98420 | 1.062 | TRUE |
| G5 unique-then-match, dup rate 10% stri_trans_general | 1e+05 | unique_match | 0.92650 | 1.000 | TRUE |
| G5 unique-then-match, dup rate 10% R-level per-string fn | 1e+05 | direct | 0.70360 | 1.074 | TRUE |
| G5 unique-then-match, dup rate 10% R-level per-string fn | 1e+05 | unique_match | 0.65530 | 1.000 | TRUE |
| G5 unique-then-match, dup rate 50% stri_trans_general | 1e+05 | direct | 1.05100 | 2.047 | TRUE |
| G5 unique-then-match, dup rate 50% stri_trans_general | 1e+05 | unique_match | 0.51350 | 1.000 | TRUE |
| G5 unique-then-match, dup rate 50% R-level per-string fn | 1e+05 | direct | 0.67070 | 1.936 | TRUE |
| G5 unique-then-match, dup rate 50% R-level per-string fn | 1e+05 | unique_match | 0.34650 | 1.000 | TRUE |
| G5 unique-then-match, dup rate 90% stri_trans_general | 1e+05 | direct | 0.96910 | 8.977 | TRUE |
| G5 unique-then-match, dup rate 90% stri_trans_general | 1e+05 | unique_match | 0.10800 | 1.000 | TRUE |
| G5 unique-then-match, dup rate 90% R-level per-string fn | 1e+05 | direct | 0.64440 | 8.710 | TRUE |
| G5 unique-then-match, dup rate 90% R-level per-string fn | 1e+05 | unique_match | 0.07399 | 1.000 | TRUE |
| G6 remove punct+digits: charclass vs regex | 1e+04 | regex | 0.14520 | 2.459 | TRUE |
| G6 remove punct+digits: charclass vs regex | 1e+04 | charclass | 0.05905 | 1.000 | TRUE |
| G6 remove punct+digits: charclass vs regex | 1e+04 | regex_posix | 0.18400 | 3.115 | TRUE |
| G6 remove single char ',': fixed vs charclass vs regex | 1e+04 | regex | 0.11550 | 3.933 | TRUE |
| G6 remove single char ',': fixed vs charclass vs regex | 1e+04 | fixed | 0.02937 | 1.000 | TRUE |
| G6 remove single char ',': fixed vs charclass vs regex | 1e+04 | charclass | 0.04880 | 1.662 | TRUE |
| G6 remove single char ',': fixed vs charclass vs regex | 1e+04 | base_gsub | 0.04464 | 1.520 | TRUE |
| G6 collapse whitespace runs: charclass vs regex | 1e+04 | regex | 0.24260 | 3.072 | TRUE |
| G6 collapse whitespace runs: charclass vs regex | 1e+04 | regex_trim | 0.17120 | 2.168 | TRUE |
| G6 collapse whitespace runs: charclass vs regex | 1e+04 | charclass_merge | 0.07896 | 1.000 | TRUE |
| G9 to_ascii: fixed table first, trans only on remaining | 1e+04 | trans_general_all | 3.20300 | 37.400 | TRUE |
| G9 to_ascii: fixed table first, trans only on remaining | 1e+04 | fixed_then_trans_on_remaining | 0.08563 | 1.000 | TRUE |
| G6 remove punct+digits: charclass vs regex | 5e+04 | regex | 0.73060 | 2.438 | TRUE |
| G6 remove punct+digits: charclass vs regex | 5e+04 | charclass | 0.29970 | 1.000 | TRUE |
| G6 remove punct+digits: charclass vs regex | 5e+04 | regex_posix | 0.73330 | 2.447 | TRUE |
| G6 remove single char ',': fixed vs charclass vs regex | 5e+04 | regex | 0.57990 | 3.592 | TRUE |
| G6 remove single char ',': fixed vs charclass vs regex | 5e+04 | fixed | 0.16140 | 1.000 | TRUE |
| G6 remove single char ',': fixed vs charclass vs regex | 5e+04 | charclass | 0.24430 | 1.513 | TRUE |
| G6 remove single char ',': fixed vs charclass vs regex | 5e+04 | base_gsub | 0.22510 | 1.394 | TRUE |
| G6 collapse whitespace runs: charclass vs regex | 5e+04 | regex | 1.20400 | 3.115 | TRUE |
| G6 collapse whitespace runs: charclass vs regex | 5e+04 | regex_trim | 0.90180 | 2.333 | TRUE |
| G6 collapse whitespace runs: charclass vs regex | 5e+04 | charclass_merge | 0.38660 | 1.000 | TRUE |
| G9 to_ascii: fixed table first, trans only on remaining | 5e+04 | trans_general_all | 16.17000 | 37.450 | TRUE |
| G9 to_ascii: fixed table first, trans only on remaining | 5e+04 | fixed_then_trans_on_remaining | 0.43180 | 1.000 | TRUE |

## vectorize/b7_join_cbind.csv

Source: benchmark results `vectorize/b7_join_cbind.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2026-11-03; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| combine 5 tables x 1000 keys | 5e+03 | reduce_merge | 0.0013230 | 25.590 | TRUE |
| combine 5 tables x 1000 keys | 5e+03 | reduce_left_join | 0.0019790 | 38.290 | TRUE |
| combine 5 tables x 1000 keys | 5e+03 | reduce_dt_merge | 0.0021830 | 42.230 | TRUE |
| combine 5 tables x 1000 keys | 5e+03 | stack_dcast | 0.0017400 | 33.660 | TRUE |
| combine 5 tables x 1000 keys | 5e+03 | collapse_join | 0.0000517 | 1.000 | TRUE |
| combine 5 tables x 1000 keys | 5e+03 | cbind_cols | 0.0000621 | 1.201 | TRUE |
| combine 5 tables x 1000 keys | 5e+03 | unlist_cols | 0.0001748 | 3.381 | TRUE |
| combine 5 tables x 1000 keys | 5e+03 | vec_cbind | 0.0000567 | 1.096 | TRUE |
| combine 5 tables x 100000 keys | 5e+05 | reduce_merge | 0.3966000 | 5745.000 | TRUE |
| combine 5 tables x 100000 keys | 5e+05 | reduce_left_join | 0.0343300 | 497.200 | TRUE |
| combine 5 tables x 100000 keys | 5e+05 | reduce_dt_merge | 0.0214900 | 311.200 | TRUE |
| combine 5 tables x 100000 keys | 5e+05 | stack_dcast | 0.0473200 | 685.400 | TRUE |
| combine 5 tables x 100000 keys | 5e+05 | collapse_join | 0.0164400 | 238.100 | TRUE |
| combine 5 tables x 100000 keys | 5e+05 | cbind_cols | 0.0000690 | 1.000 | TRUE |
| combine 5 tables x 100000 keys | 5e+05 | unlist_cols | 0.0001624 | 2.353 | TRUE |
| combine 5 tables x 100000 keys | 5e+05 | vec_cbind | 0.0000906 | 1.312 | TRUE |
| combine 20 tables x 10000 keys | 2e+05 | reduce_merge | 0.0618800 | 340.100 | TRUE |
| combine 20 tables x 10000 keys | 2e+05 | reduce_left_join | 0.0170300 | 93.600 | TRUE |
| combine 20 tables x 10000 keys | 2e+05 | reduce_dt_merge | 0.0242200 | 133.100 | TRUE |
| combine 20 tables x 10000 keys | 2e+05 | stack_dcast | 0.0148000 | 81.340 | TRUE |
| combine 20 tables x 10000 keys | 2e+05 | collapse_join | 0.0010100 | 5.551 | TRUE |
| combine 20 tables x 10000 keys | 2e+05 | cbind_cols | 0.0001838 | 1.010 | TRUE |
| combine 20 tables x 10000 keys | 2e+05 | unlist_cols | 0.0005044 | 2.772 | TRUE |
| combine 20 tables x 10000 keys | 2e+05 | vec_cbind | 0.0001820 | 1.000 | TRUE |
| combine 100 tables x 1000 keys | 1e+05 | reduce_merge | 0.0740000 | 95.200 | TRUE |
| combine 100 tables x 1000 keys | 1e+05 | reduce_left_join | 0.0611400 | 78.660 | TRUE |
| combine 100 tables x 1000 keys | 1e+05 | reduce_dt_merge | 0.0457600 | 58.870 | TRUE |
| combine 100 tables x 1000 keys | 1e+05 | stack_dcast | 0.0127200 | 16.360 | TRUE |
| combine 100 tables x 1000 keys | 1e+05 | collapse_join | 0.0012360 | 1.590 | TRUE |
| combine 100 tables x 1000 keys | 1e+05 | cbind_cols | 0.0007773 | 1.000 | TRUE |
| combine 100 tables x 1000 keys | 1e+05 | unlist_cols | 0.0021290 | 2.739 | TRUE |
| combine 100 tables x 1000 keys | 1e+05 | vec_cbind | 0.0008754 | 1.126 | TRUE |
| combine 100 tables x 10000 keys | 1e+06 | reduce_left_join | 0.1145000 | 144.000 | TRUE |
| combine 100 tables x 10000 keys | 1e+06 | reduce_dt_merge | 0.2004000 | 252.000 | TRUE |
| combine 100 tables x 10000 keys | 1e+06 | stack_dcast | 0.0715600 | 89.990 | TRUE |
| combine 100 tables x 10000 keys | 1e+06 | collapse_join | 0.0055830 | 7.022 | TRUE |
| combine 100 tables x 10000 keys | 1e+06 | cbind_cols | 0.0007952 | 1.000 | TRUE |
| combine 100 tables x 10000 keys | 1e+06 | unlist_cols | 0.0022120 | 2.782 | TRUE |
| combine 100 tables x 10000 keys | 1e+06 | vec_cbind | 0.0010150 | 1.276 | TRUE |

## vectorize/b8_sequential.csv

Source: benchmark results `vectorize/b8_sequential.csv` (Darwin arm64, 12 cores, R 4.6.1; run 2026-12-22; CI platforms: 2026-12-23).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| running total that never drops below zero | 1e+06 | for loop | 0.185200 | 86.980 | TRUE |
| running total that never drops below zero | 1e+06 | Reduce(accumulate = TRUE) | 1.216000 | 570.900 | TRUE |
| running total that never drops below zero | 1e+06 | vapply() with \<\<- | 0.394500 | 185.300 | TRUE |
| running total that never drops below zero | 1e+06 | Rcpp function | 0.002129 | 1.000 | TRUE |
| exponential smoothing | 1e+06 | for loop | 0.064980 | 27.660 | TRUE |
| exponential smoothing | 1e+06 | stats::filter(method = "recursive") | 0.011700 | 4.983 | TRUE |
| exponential smoothing | 1e+06 | Rcpp function | 0.002349 | 1.000 | TRUE |

## web/at_once.csv

Source: benchmark results `web/at_once.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | at_once |
|:---|:---|:---|:---|
| 200 requests of 100 ms | 200 | jsonlite::fromJSON(url) in a loop | 1 |
| 200 requests of 100 ms | 200 | httr2::req_perform() in a loop | 1 |
| 200 requests of 100 ms | 200 | httr2::req_perform_parallel(), 10 at once (default) | 11 |
| 200 requests of 100 ms | 200 | httr2::req_perform_parallel(max_active = 50) | 51 |
| 200 requests of 100 ms | 200 | get_all() of the page, 10 requests per second | 10 |
| 200 requests of 100 ms | 200 | curl::multi_download() | 6 |
| 200 requests of 100 ms | 200 | download.file(method = "libcurl") with all addresses | 6 |
| 200 requests of 100 ms | 200 | 4 mirai workers, 1 request at a time in each | 4 |
| 200 requests of 100 ms | 200 | 4 mirai workers, 10 at once in each | 44 |

## web/broken.csv

Source: benchmark results `web/broken.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | r_error | told | file_mb_left | silent_half_file | sent_mb_until_complete | complete_after_second_call |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|
| connection breaks at 60% of a 20 MB file; the server states the length | 20 | download.file() | TRUE | error | 12 | FALSE | 32 | TRUE |
| connection breaks at 60% of a 20 MB file; the server states no length | 20 | download.file() | FALSE | nothing | 12 | TRUE | NA | NA |
| connection breaks at 60% of a 20 MB file; the server states the length | 20 | download.file(method = "libcurl") with all addresses | FALSE | only in the value | 12 | TRUE | 32 | TRUE |
| connection breaks at 60% of a 20 MB file; the server states no length | 20 | download.file(method = "libcurl") with all addresses | FALSE | nothing | 12 | TRUE | NA | NA |
| connection breaks at 60% of a 20 MB file; the server states the length | 20 | curl::curl_download() | TRUE | error | 0 | FALSE | 32 | TRUE |
| connection breaks at 60% of a 20 MB file; the server states no length | 20 | curl::curl_download() | FALSE | nothing | 12 | TRUE | NA | NA |
| connection breaks at 60% of a 20 MB file; the server states the length | 20 | curl::multi_download() | FALSE | only in the value | 12 | TRUE | 32 | TRUE |
| connection breaks at 60% of a 20 MB file; the server states no length | 20 | curl::multi_download() | FALSE | nothing | 12 | TRUE | NA | NA |
| connection breaks at 60% of a 20 MB file; the server states the length | 20 | curl::multi_download(resume = TRUE) | FALSE | only in the value | 12 | TRUE | 20 | TRUE |
| connection breaks at 60% of a 20 MB file; the server states no length | 20 | curl::multi_download(resume = TRUE) | FALSE | nothing | 12 | TRUE | NA | NA |
| connection breaks at 60% of a 20 MB file; the server states the length | 20 | httr2::req_perform(path = ) | TRUE | error | 12 | FALSE | 32 | TRUE |
| connection breaks at 60% of a 20 MB file; the server states no length | 20 | httr2::req_perform(path = ) | FALSE | nothing | 12 | TRUE | NA | NA |
| connection breaks at 60% of a 20 MB file; the server states the length | 20 | httr2::req_perform_parallel(paths = ) | TRUE | error | 12 | FALSE | 32 | TRUE |
| connection breaks at 60% of a 20 MB file; the server states no length | 20 | httr2::req_perform_parallel(paths = ) | FALSE | nothing | 12 | TRUE | NA | NA |
| connection breaks at 60% of a 20 MB file; the server states the length | 20 | httr2::req_perform_parallel(paths = , on_error = "continue") | FALSE | only in the value | 12 | TRUE | 32 | TRUE |
| connection breaks at 60% of a 20 MB file; the server states no length | 20 | httr2::req_perform_parallel(paths = , on_error = "continue") | FALSE | nothing | 12 | TRUE | NA | NA |
| connection breaks at 60% of a 20 MB file; the server states the length | 20 | download.file() in a mirai worker | FALSE | only in the value | 12 | TRUE | 32 | TRUE |
| connection breaks at 60% of a 20 MB file; the server states no length | 20 | download.file() in a mirai worker | FALSE | nothing | 12 | TRUE | NA | NA |

## web/changes.csv

Source: benchmark results `web/changes.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | requests | mb_moved | downstream_ran | has_new_data | stopped |
|:---|:---|:---|:---|:---|:---|:---|:---|
| first run | 1 | plain target | 1 | 2.139 | 1 | TRUE | FALSE |
| nothing changed | 1 | plain target | 0 | 0 | 0 | TRUE | FALSE |
| the data changed | 1 | plain target | 0 | 0 | 0 | FALSE | FALSE |
| no ETag, no Last-Modified: first run | 1 | plain target | 1 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: the data changed | 1 | plain target | 0 | 0 | 0 | FALSE | FALSE |
| the server is down | 1 | plain target | NA | NA | 0 | NA | FALSE |
| first run | 1 | tar_cue(mode = "always"), full download | 1 | 2.139 | 1 | TRUE | FALSE |
| nothing changed | 1 | tar_cue(mode = "always"), full download | 1 | 2.139 | 0 | TRUE | FALSE |
| the data changed | 1 | tar_cue(mode = "always"), full download | 1 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: first run | 1 | tar_cue(mode = "always"), full download | 1 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: the data changed | 1 | tar_cue(mode = "always"), full download | 1 | 2.139 | 1 | TRUE | FALSE |
| the server is down | 1 | tar_cue(mode = "always"), full download | NA | NA | 0 | NA | TRUE |
| first run | 1 | format = "url" and a target that downloads | 2 | 2.139 | 1 | TRUE | FALSE |
| nothing changed | 1 | format = "url" and a target that downloads | 1 | 0 | 0 | TRUE | FALSE |
| the data changed | 1 | format = "url" and a target that downloads | 3 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: first run | 1 | format = "url" and a target that downloads | 1 | 0 | 0 | FALSE | TRUE |
| no ETag, no Last-Modified: the data changed | 1 | format = "url" and a target that downloads | 1 | 0 | 0 | FALSE | TRUE |
| the server is down | 1 | format = "url" and a target that downloads | NA | NA | 0 | NA | TRUE |
| first run | 1 | tarchetypes::tar_download() | 2 | 2.139 | 1 | TRUE | FALSE |
| nothing changed | 1 | tarchetypes::tar_download() | 1 | 0 | 0 | TRUE | FALSE |
| the data changed | 1 | tarchetypes::tar_download() | 3 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: first run | 1 | tarchetypes::tar_download() | 1 | 0 | 0 | FALSE | TRUE |
| no ETag, no Last-Modified: the data changed | 1 | tarchetypes::tar_download() | 1 | 0 | 0 | FALSE | TRUE |
| the server is down | 1 | tarchetypes::tar_download() | NA | NA | 0 | NA | TRUE |
| first run | 1 | tar_cue(mode = "always") with httr2::req_cache() | 1 | 2.139 | 1 | TRUE | FALSE |
| nothing changed | 1 | tar_cue(mode = "always") with httr2::req_cache() | 1 | 0 | 0 | TRUE | FALSE |
| the data changed | 1 | tar_cue(mode = "always") with httr2::req_cache() | 1 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: first run | 1 | tar_cue(mode = "always") with httr2::req_cache() | 1 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: the data changed | 1 | tar_cue(mode = "always") with httr2::req_cache() | 1 | 2.139 | 1 | TRUE | FALSE |
| the server is down | 1 | tar_cue(mode = "always") with httr2::req_cache() | NA | NA | 0 | NA | TRUE |
| first run | 1 | the same, req_cache(use_on_error = TRUE) | 1 | 2.139 | 1 | TRUE | FALSE |
| nothing changed | 1 | the same, req_cache(use_on_error = TRUE) | 1 | 0 | 0 | TRUE | FALSE |
| the data changed | 1 | the same, req_cache(use_on_error = TRUE) | 1 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: first run | 1 | the same, req_cache(use_on_error = TRUE) | 1 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: the data changed | 1 | the same, req_cache(use_on_error = TRUE) | 1 | 2.139 | 1 | TRUE | FALSE |
| the server is down | 1 | the same, req_cache(use_on_error = TRUE) | NA | NA | 0 | NA | FALSE |
| first run | 1 | tarchetypes::tar_age() | 1 | 2.139 | 1 | TRUE | FALSE |
| nothing changed | 1 | tarchetypes::tar_age() | 0 | 0 | 0 | TRUE | FALSE |
| the data changed | 1 | tarchetypes::tar_age() | 0 | 0 | 0 | FALSE | FALSE |
| the data changed, and the age has passed | 1 | tarchetypes::tar_age() | 1 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: first run | 1 | tarchetypes::tar_age() | 1 | 2.139 | 1 | TRUE | FALSE |
| no ETag, no Last-Modified: the data changed | 1 | tarchetypes::tar_age() | 0 | 0 | 0 | FALSE | FALSE |
| the server is down | 1 | tarchetypes::tar_age() | NA | NA | 0 | NA | TRUE |

## web/errors.csv

Source: benchmark results `web/errors.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | seconds |
|:---|---:|:---|---:|
| 100 requests, 5 fail once | 100 | a loop of req_perform() | 0.304 |
| 100 requests, 5 fail once | 100 | a loop with req_retry(max_tries = 3) | 5.531 |
| 100 requests, 5 fail once | 100 | req_perform_parallel(), defaults | 5.510 |
| 100 requests, 5 fail once | 100 | req_perform_parallel(on_error = "continue") | 5.529 |
| 100 requests, 5 fail once | 100 | req_perform_parallel() with req_retry(max_tries = 3) | 5.540 |
| 100 requests, 5 fail once | 100 | req_perform_parallel() with req_retry(max_seconds = 5) | 5.593 |
| 100 requests, 5 fail once | 100 | req_perform_parallel() with req_retry(max_tries = 3, failure_threshold = 3) | 5.577 |
| 100 requests, 5 fail once | 100 | get_all() of the page, 100 requests per second | 1.452 |
| 100 requests, 5 fail once | 100 | curl::multi_download() | 0.197 |
| 100 requests, 5 fail once | 100 | download.file(method = "libcurl") with all addresses | 0.166 |
| 100 requests, 5 fail always | 100 | a loop of req_perform() | 0.282 |
| 100 requests, 5 fail always | 100 | a loop with req_retry(max_tries = 3) | 2.332 |
| 100 requests, 5 fail always | 100 | req_perform_parallel(), defaults | 15.140 |
| 100 requests, 5 fail always | 100 | req_perform_parallel(on_error = "continue") | 15.140 |
| 100 requests, 5 fail always | 100 | req_perform_parallel() with req_retry(max_tries = 3) | 15.140 |
| 100 requests, 5 fail always | 100 | req_perform_parallel() with req_retry(max_seconds = 5) | 15.140 |
| 100 requests, 5 fail always | 100 | req_perform_parallel() with req_retry(max_tries = 3, failure_threshold = 3) | 15.140 |
| 100 requests, 5 fail always | 100 | get_all() of the page, 100 requests per second | 3.549 |
| 100 requests, 5 fail always | 100 | curl::multi_download() | 0.190 |
| 100 requests, 5 fail always | 100 | download.file(method = "libcurl") with all addresses | 0.165 |

## web/large.csv

Source: benchmark results `web/large.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| 6 files of 5 MB, 2.5 MB per second for each connection | 30 | download.file(), one after the other | 13.090 | 5.889 | TRUE |
| 6 files of 5 MB, 2.5 MB per second for each connection | 30 | download.file(method = "libcurl") with all addresses | 4.408 | 1.984 | TRUE |
| 6 files of 5 MB, 2.5 MB per second for each connection | 30 | curl::multi_download() | 4.287 | 1.929 | TRUE |
| 6 files of 5 MB, 2.5 MB per second for each connection | 30 | curl::multi_download(multiplex = FALSE) | 2.231 | 1.004 | TRUE |
| 6 files of 5 MB, 2.5 MB per second for each connection | 30 | httr2::req_perform_parallel(paths = ) | 4.367 | 1.965 | TRUE |
| 6 files of 5 MB, 2.5 MB per second for each connection | 30 | httr2::req_perform_parallel(paths = ) with req_options(pipewait = 0) | 2.222 | 1.000 | TRUE |
| 6 files of 5 MB, 2.5 MB per second for each connection | 30 | 6 mirai workers, download.file() in each | 2.324 | 1.046 | TRUE |

## web/many.csv

Source: benchmark results `web/many.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s | ratio_to_fastest | identical_to_ref |
|:---|---:|:---|---:|---:|:---|
| 200 requests of 100 ms | 200 | jsonlite::fromJSON(url) in a loop | 21.8000 | 32.110 | TRUE |
| 200 requests of 100 ms | 200 | httr2::req_perform() in a loop | 22.1300 | 32.600 | TRUE |
| 200 requests of 100 ms | 200 | httr2::req_perform_parallel(), 10 at once (default) | 2.2900 | 3.373 | TRUE |
| 200 requests of 100 ms | 200 | httr2::req_perform_parallel(max_active = 50) | 0.6788 | 1.000 | TRUE |
| 200 requests of 100 ms | 200 | get_all() of the page, 10 requests per second | 18.7000 | 27.540 | TRUE |
| 200 requests of 100 ms | 200 | curl::multi_download() | 3.9290 | 5.788 | TRUE |
| 200 requests of 100 ms | 200 | download.file(method = "libcurl") with all addresses | 3.8370 | 5.653 | TRUE |
| 200 requests of 100 ms | 200 | 4 mirai workers, 1 request at a time in each | 5.7150 | 8.420 | TRUE |
| 200 requests of 100 ms | 200 | 4 mirai workers, 10 at once in each | 0.6919 | 1.019 | TRUE |
| 200 requests of 100 ms in a pipeline | 200 | one target, 50 at once | 1.2300 | 1.000 | TRUE |
| 200 requests of 100 ms in a pipeline | 200 | 20 branches of 10 requests, 4 crew workers | 3.6760 | 2.989 | TRUE |
| 200 requests of 100 ms in a pipeline | 200 | one branch per request, 4 crew workers | 8.0980 | 6.584 | TRUE |

## web/memory.csv

Source: benchmark results `web/memory.csv` (Linux aarch64, 4 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | rss_mb | pss_mb |
|:---|:---|:---|:---|:---|
| 200 requests of 100 ms | 200 | jsonlite::fromJSON(url) in a loop | 88.99 | 74.75 |
| 200 requests of 100 ms | 200 | httr2::req_perform() in a loop | 106.2 | 74.09 |
| 200 requests of 100 ms | 200 | httr2::req_perform_parallel(), 10 at once (default) | 91.85 | 73.74 |
| 200 requests of 100 ms | 200 | httr2::req_perform_parallel(max_active = 50) | 93.86 | 75.76 |
| 200 requests of 100 ms | 200 | get_all() of the page, 10 requests per second | 99.18 | 79.37 |
| 200 requests of 100 ms | 200 | curl::multi_download() | 100.7 | 80.97 |
| 200 requests of 100 ms | 200 | download.file(method = "libcurl") with all addresses | 95.05 | 77 |
| 200 requests of 100 ms | 200 | 4 mirai workers, 1 request at a time in each | 579.4 | 479 |
| 200 requests of 100 ms | 200 | 4 mirai workers, 10 at once in each | 508.8 | 409.6 |
| 200 requests of 100 ms in a pipeline | 200 | one target, 50 at once | 277.8 | 242 |
| 200 requests of 100 ms in a pipeline | 200 | 20 branches of 10 requests, 4 crew workers | 1037 | 904.4 |
| 200 requests of 100 ms in a pipeline | 200 | one branch per request, 4 crew workers | 1065 | 932.4 |

## web/rate.csv

Source: benchmark results `web/rate.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | seconds |
|:---|---:|:---|---:|
| 20 requests, at most 10 per second | 20 | req_perform_parallel(), capacity = 10, fill_time_s = 1 | 0.261 |
| 20 requests, at most 10 per second | 20 | req_perform_parallel(), capacity = 1, fill_time_s = 0.1 | 18.780 |
| 20 requests, at most 10 per second | 20 | a loop of req_perform(), capacity = 10, fill_time_s = 1 | 1.087 |
| 20 requests, at most 10 per second | 20 | a loop of req_perform(), capacity = 1, fill_time_s = 0.1 | 3.523 |

## web/server.csv

Source: benchmark results `web/server.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

| task | n | method | median_s |
|:---|---:|:---|---:|
| server check: 50 requests of 100 ms at once | 50 | curl::multi_run(), 50 connections | 0.137 |
