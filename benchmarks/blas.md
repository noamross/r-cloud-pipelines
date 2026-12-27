# Linear algebra (BLAS)

Matrix operations under the BLAS library that each runner's R is linked to. Each platform has one BLAS, so the comparison is between platforms.

**How to read the charts.** Each panel is one task and each row is one platform, with the seconds it took. The runners are shared virtual machines of different speeds, so differences between platforms mix hardware and software.

Source: bench-results branch, latest/ (runs 2026-12-23; commits 65db389).

## Linear algebra under different BLAS libraries

Times eight linear algebra operations on random data: crossprod, matrix multiply, solve and Cholesky on 2000 x 2000 matrices, svd on a 1000 x 1000 block, qr, and least squares and logistic regression fits on a 2e5 x 51 design matrix (task names: crossprod, matmul, solve, chol, svd\_1000, qr, lm\_fit\_2e5x51, glm\_logit\_2e5x51). Each platform runs them with the BLAS library its R is linked to: the reference BLAS that ships with R, OpenBLAS, or Apple Accelerate.

Rows are platforms with the name of their BLAS library, and the bars are seconds, not ratios; a lower time means that platform and BLAS did the same linear algebra faster.

Time is the median of repeated runs on 9 platforms. Scripts: [`bench/blas/`](https://github.com/noamross/r-cloud-pipelines/tree/main/bench/blas). Results file [`blas/results/blas.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-arm64/blas/results/blas.csv) (shown for linux-arm64; one copy per platform); advice drawn from it is in [environment](https://github.com/noamross/r-cloud-pipelines/blob/main/skills/targets-performance/references/environment.md).

Fastest and slowest platform per task:

| Task               | n     | Fastest                                | Slowest                                     |
| :----------------- | :---- | :------------------------------------- | :------------------------------------------ |
| crossprod          | 2,000 | linux-x64 (libblas.so.3), 58 ms        | macos-arm64 (libRblas.0.dylib), 5.3 s (92x) |
| matmul             | 2,000 | linux-x64 (libblas.so.3), 90 ms        | macos-x64 (libRblas.0.dylib), 6.8 s (75x)   |
| solve              | 2,000 | linux-x64-devel (libblas.so.3), 197 ms | macos-x64 (libRblas.0.dylib), 7.6 s (38x)   |
| chol               | 2,000 | linux-x64 (libblas.so.3), 32 ms        | macos-arm64 (libRblas.0.dylib), 1.5 s (49x) |
| svd\_1000          | 2,000 | linux-x64 (libblas.so.3), 263 ms       | macos-x64 (libRblas.0.dylib), 3.5 s (13x)   |
| qr                 | 2,000 | linux-x64 (libblas.so.3), 986 ms       | macos-x64 (libRblas.0.dylib), 4.4 s (4.5x)  |
| lm\_fit\_2e5x51    | 2,000 | linux-arm64 (libblas.so.3), 113 ms     | macos-x64 (libRblas.0.dylib), 668 ms (5.9x) |
| glm\_logit\_2e5x51 | 2,000 | linux-arm64 (libblas.so.3), 1.7 s      | macos-x64 (libRblas.0.dylib), 12.1 s (7.3x) |

![Linear algebra under different BLAS libraries. Source: bench-results branch, latest/ (runs 2026-12-23; commits 65db389).](figures/blas-results-blas-1.png){fig-alt="Seconds per platform for 8 tasks from blas/results/blas.csv"}
