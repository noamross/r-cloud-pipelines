# Runs every R example of the site's guides (```r blocks of site/faster/*.qmd) on small data.
# Run from bench/: Rscript tests/test_guides.R   (prints "ok" or stops; blocks whose packages are missing are skipped)
source("_common.R")
Sys.setenv(TAR_ASK = "false")
pages <- setdiff(Sys.glob("../site/faster/*.qmd"), "../site/faster/index.qmd")
blocks <- function(f) {
  l <- readLines(f); open <- grep("^\\s*```r\\s*$", l); if (!length(open)) return(list())
  lapply(open, \(i) { end <- i + which(grepl("^\\s*```\\s*$", l[(i + 1):length(l)]))[1]; pad <- sub("\\S.*", "", l[i]); sub(paste0("^", pad), "", l[(i + 1):(end - 1)]) })
}
# Code run before a block (data it needs) and after it (what must be true). Named page.block-number.
set.seed(1); n <- 5000
yesno <- quote({ d <- data.frame(f1 = sample(letters[1:3], n, TRUE), f2 = sample(letters[1:3], n, TRUE), f3 = sample(letters[1:4], n, TRUE)); d$y <- rbinom(n, 1, 0.3 + 0.2 * (d$f1 == "a")) })
numeric_y <- quote({ d <- data.frame(f1 = sample(letters[1:3], n, TRUE), f2 = sample(letters[1:3], n, TRUE), x = sample(5, n, TRUE)); d$y <- d$x + rnorm(n) })
pipeline <- function(prelude) function(code) {
  writeLines(c("library(targets)", prelude, code), "_targets.R")
  utils::capture.output(targets::tar_make(reporter = "silent"), type = "message"); stopifnot(all(targets::tar_progress()$progress == "completed"))
}
before <- list(models.1 = quote(d <- data.frame(y = c(1, NA, 3), x = 1:3)), models.2 = yesno, models.3 = numeric_y, models.6 = quote({ d <- data.frame(x1 = rnorm(500), x2 = rnorm(500), x3 = rnorm(500)); d$y <- rnorm(500); Y <- matrix(rnorm(1500), 500) }),
  models.8 = quote({ d <- data.frame(x1 = rnorm(500), x2 = rnorm(500), f1 = factor(sample(20, 500, TRUE)), y = rnorm(500)) }),
  "shared-data.4" = quote(nanoparquet::write_parquet(data.frame(id = 1:3, x = 1:3, y = 0.5), "big.parquet")),
  iteration.3 = quote(make_table <- function() data.frame(x = 1:3)), files.1 = quote(data.table::fwrite(data.frame(g = c("a", "b"), x = 1:2, z = 3:4), "in.csv")),
  files.2 = quote(x <- rep(c("2024-01-01", "2024-02-29"), 5)), swaps.1 = quote({ x <- runif(1000); g <- sample(letters, 1000, TRUE) }),
  optimizers.1 = quote({ X <- cbind(1, runif(2000), sample(2000:2024, 2000, TRUE)); logt <- drop(X %*% c(-37, 0.5, 0.02)) + 0.7 * log(rexp(2000)); logc <- 3.5 + 0.7 * log(rexp(2000)); event <- as.numeric(logt <= logc); logt <- pmin(logt, logc) }),
  optimizers.3 = quote({ occurs <- matrix(rbinom(1000, 1, 0.2), 10); cost <- runif(100, 1, 2); target <- ceiling(0.2 * rowSums(occurs)) }),
  optimizers.5 = quote({ f <- function(p) sum((p - 1)^2); lower <- c(-3, -3); upper <- c(3, 3) }), platforms.1 = quote(m <- matrix(runif(1000), 100)))
run_with <- list("shared-data.1" = pipeline("make_big_table <- function() data.frame(key = rep(c('a', 'b'), 5), x1 = 1:10, x2 = 1, other = 'z')"),
  "shared-data.2" = pipeline("make_big_table <- function() data.frame(key = 'a', x1 = 1:10, x2 = 2)"),
  iteration.1 = pipeline("make_table <- function() data.frame(x = 1:3, y = 'a'); fit_model <- function(d) sum(d$x)"),
  iteration.2 = pipeline(NULL) |> (\(f) \(code) f(c(code, "list(tar_target(a, 1), tar_target(b, a + 1))")))(),
  optimizers.2 = pipeline("curves <- do.call(rbind, lapply(1:40, \\(i) data.frame(id = i, x = 0:11, y = if (i == 1) 0 else 100 / (1 + exp(5 - 0:11)) + sin(0:11 + i))))"))
# Chains of gam.mh(): the functions of the second block, for the pipelines of the third and fourth
chains <- paste(blocks("../site/faster/mcmc.qmd")[[2]], collapse = "\n")
gam_data <- "set.seed(2); d <- data.frame(x0 = runif(300), x1 = runif(300)); d$y <- rpois(300, 3)"
formats <- normalizePath("../skills/targets-performance/scripts/formats.R", "/")
groups <- quote({ d <- data.frame(g = factor(rep(1:20, 30)), x1 = rnorm(600), x2 = rnorm(600), x3 = rnorm(600)); d$y <- rbinom(600, 1, plogis(d$x1 + rnorm(20)[d$g])) })
before <- c(before, list(models.9 = groups, models.10 = groups,
  mcmc.1 = quote({ writeLines("data { int N; array[N] int y; } parameters { real<lower=0, upper=1> p; } model { y ~ bernoulli(p); }", "model.stan"); stan_data <- list(N = 10L, y = rep(0:1, 5)) })))
run_with <- c(run_with, list(mcmc.3 = pipeline(c(chains, gam_data)),
  mcmc.4 = pipeline(c(chains, gam_data, sprintf("source(%s)", deparse(formats))))))
after <- list(optimizers.1 = quote(stopifnot(abs(b - coef(survival::survreg(survival::Surv(exp(logt), event) ~ X - 1))) < c(1, 0.01, 0.001))),
  optimizers.2 = quote(stopifnot(identical(targets::tar_read(failed)$id, 1L))), optimizers.3 = quote(stopifnot(rowSums(occurs[, chosen, drop = FALSE]) >= target)),
  optimizers.4 = quote(stopifnot(all.equal(rake(c(1, 1, 1), list(c("apple", "Banana", "cherry")), list(c(cherry = 30, apple = 50, Banana = 100))), c(50, 100, 30)))), optimizers.5 = quote(stopifnot(max(abs(fit$par - 1)) < 1e-4)),
  models.1 = quote(stopifnot(nrow(d) == 2)), models.2 = quote(stopifnot(all.equal(coef(fit), coef(glm(y ~ f1 + f2 + f3, binomial, d)), tolerance = 1e-6))),
  models.3 = quote(stopifnot(all.equal(coef(fit), coef(lm(y ~ f1 + f2 + x, d))))), models.4 = quote(stopifnot(all.equal(se, sqrt(diag(vcov(lm(y ~ f1 + f2 + x, d))))))),
  models.5 = quote(stopifnot(length(unique(to_grid(d$y, 20))) <= 20, max(abs(to_grid(d$y, 20) - d$y)) <= diff(range(d$y)) / 40 + 1e-12)),
  models.6 = quote(stopifnot(dim(boot) == c(4, 500), !anyNA(boot))), models.7 = quote(stopifnot(all.equal(as.vector(b), unname(coef(lm(y ~ x1 + x2 + x3, d)))), all.equal(as.vector(b), as.vector(RcppEigen::fastLmPure(X, d$y, method = 2)$coefficients)),
    vapply(list(sum = X[, 2] + X[, 3], copy = X[, 2], groups = diag(3)[sample(3, nrow(X), TRUE), ]), \(more) rcond(crossprod(cbind(X, more))) < 1e-10, NA))),
  models.8 = quote(stopifnot(all.equal(as.vector(b)[2:3], unname(coef(lm(y ~ x1 + x2 + f1, d))[2:3])))),
  "shared-data.1" = quote(stopifnot(identical(unname(targets::tar_read(total_a)[["x1"]]), 25))), "shared-data.2" = quote(stopifnot(identical(targets::tar_read(means), c(x1 = 5.5, x2 = 2)))),
  "shared-data.4" = quote(stopifnot(nrow(nanoparquet::read_parquet(write_query("big.parquet", "out.parquet"))) == 3)),
  iteration.2 = quote(stopifnot(length(list.files("cas")) == 2)), iteration.3 = quote(stopifnot(file.exists(p <- write_big(data.frame(x = 1:3))), p == write_big(data.frame(x = 1:3)), length(list.files("data")) == 1)),
  repeatable.1 = quote({ first <- unlist(res); mirai::daemons(2, seed = 42); again <- unlist(mirai::mirai_map(chunks, \(ids) vapply(ids, \(i) mean(rnorm(100)), 0))[]); mirai::daemons(0); stopifnot(identical(first, again)) }),
  files.1 = quote(stopifnot(identical(names(d2), c("g", "x")))), files.2 = quote(stopifnot(identical(dates, as.Date(x)))), swaps.1 = quote(stopifnot(isTRUE(all.equal(c(old), new)))), swaps.2 = quote(stopifnot(running_total(c(1, -3, 2)) == c(1, 0, 2))), models.9 = quote(stopifnot(inherits(fit, "glmmTMB"))), models.10 = quote(stopifnot(all.equal(nlme::fixef(fit), glmmTMB::fixef(glmmTMB::glmmTMB(y ~ x1 + x2 + x3 + (1 | g), data = d, family = binomial))$cond, tolerance = 0.01))),
  mcmc.1 = quote(stopifnot(abs(mean(draws[, , "p"]) - 0.5) < 0.1)), mcmc.2 = quote({ d <- data.frame(x = runif(300)); d$y <- rpois(300, 3); r <- gam_mh_chains(mgcv::gam(y ~ s(x), family = poisson, data = d), chains = 2, ns = 100, burn = 50); stopifnot(nrow(r$diagnostics) == 10) }),
  mcmc.3 = quote(stopifnot(nrow(targets::tar_read(mh)$diagnostics) > 10)), mcmc.4 = quote(stopifnot(dim(targets::tar_read(draws))[2] == 4)))
done <- character()
for (f in pages) {
  page <- sub("\\.qmd$", "", basename(f)); b <- blocks(f); env <- new.env(parent = globalenv()); suppressPackageStartupMessages(library(targets))
  for (i in seq_along(b)) {
    id <- paste(page, i, sep = "."); code <- b[[i]]; done <- c(done, id)
    pk <- unique(sub("::.*", "", unlist(regmatches(code, gregexpr("[A-Za-z][A-Za-z0-9.]+::", code))))); pk <- setdiff(pk[!vapply(pk, requireNamespace, NA, quietly = TRUE)], "std")
    if (page == "mcmc") pk <- union(pk, Filter(\(p) !requireNamespace(p, quietly = TRUE), c("mori", "mirai", "posterior")))
    if (id == "mcmc.1" && requireNamespace("stanli", quietly = TRUE) && !stanli::stanli_runtime_info()$available) pk <- "the runtime of stanli"
    if (length(pk) || (id == "swaps.2" && !nzchar(Sys.which("make")))) { message("skipping ", id, ": missing ", paste(pk, collapse = ", ")); next }
    old <- setwd(tempfile(id) |> (\(d) { dir.create(d); d })())
    tryCatch({
      eval(before[[id]], env)
      if (!is.null(run_with[[id]])) run_with[[id]](code) else utils::capture.output(eval(parse(text = code), env))
      eval(after[[id]], env)
    }, error = \(e) { setwd(old); stop("example ", id, " in ", f, " failed: ", conditionMessage(e), call. = FALSE) })
    setwd(old)
  }
}
unused <- setdiff(c(names(before), names(run_with), names(after)), done); if (length(unused)) stop("no such example any more: ", paste(unused, collapse = ", "))
cat("ok,", length(done), "examples\n")
