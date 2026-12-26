# Renders the website with Quarto 2 (q2). The results of the benchmarks come from the branch bench-results, as git has it
# here: `git fetch origin` first for the newest ones.
# From the root of the repository:
#   Rscript site/render.R                           all pages, into site/_site/
#   Rscript site/render.R faster/models wasm/index  only these
# BENCH_RESULTS=<folder> uses a checkout of the branch instead. QUARTO=quarto renders with Quarto 1, to compare the two.
stopifnot("run this from the root of the repository" = file.exists("site/render.R"))
pages <- commandArgs(trailingOnly = TRUE)
results <- Sys.getenv("BENCH_RESULTS")
if (!nzchar(results)) {
  results <- tempfile("bench-results-")
  dir.create(results)
  tar <- paste0(results, ".tar")
  if (system2("git", c("archive", "--format=tar", "-o", tar, "origin/bench-results"))) stop("no branch bench-results: git fetch origin")
  utils::untar(tar, exdir = results)
}
# From nothing, as on a new machine: what an earlier render left would hide that something is missing
if (!length(pages)) unlink(c("site/_site", Sys.glob(c("site/*_files", "site/*/*_files"))), recursive = TRUE)
flags <- Sys.getenv("CI_FLAGS", normalizePath("bench/ci-results/flags.csv", mustWork = FALSE))
quarto <- Sys.getenv("QUARTO", "q2")
status <- system2(quarto, c("render", if (length(pages)) file.path("site", paste0(pages, ".qmd")) else "site", if (quarto == "q2") "--strict"),
  env = c(paste0("BENCH_RESULTS=", shQuote(normalizePath(results))), paste0("CI_FLAGS=", if (file.exists(flags)) shQuote(flags))))
quit(status = status)
