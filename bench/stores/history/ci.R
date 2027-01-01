# One step of project.R in one job of GitHub Actions: see the job "history" in .github/workflows/bench-stores.yml.
# Run from the root of the repository:
#   Rscript bench/stores/history/ci.R write <step>          writes the project into hist-project/
#   Rscript bench/stores/history/ci.R make <way> <step>     runs it, after the store was restored
# `make` prints HIST|way|step|built|skipped|failed|wrong|MB of the store, and warns if another number of targets was
# built than replay.R counted. bench/logs/collect.R reads the lines.

source("bench/stores/history/project.R")
args <- commandArgs(TRUE)
project <- "hist-project"
library_of_run <- file.path(Sys.getenv("RUNNER_TEMP", tempdir()), "hist-lib")
Sys.setenv(HIST_REPO = "", TAR_ASK = "false")

if (args[[1]] == "write") {
  state(as.integer(args[[2]]), project)
  install_own(project, library_of_run)
} else {
  way <- args[[2]]
  step <- as.integer(args[[3]])
  clean <- clean_build(step, tempfile(), library_of_run)
  if (way == "cas_cache") Sys.setenv(HIST_REPO = "actions")
  run <- make(project, library_of_run)
  # Reading a result from a store may need the package of the layer and the token of this step
  wrong <- count_wrong(project, run, clean)
  cat(
    "HIST", way, step, run$built, run$skipped, run$failed, wrong, sprintf("%.2f", size_mb(file.path(project, "_targets"))),
    sep = "|", fill = TRUE
  )
  local <- utils::read.csv("bench/stores/results/history.csv")
  expected <- local$built[local$way == way & local$step == step]
  if (length(expected) != 1 || run$built != expected) {
    cat(sprintf("::warning::%s, step %d: built %d targets, the local replay built %s\n", way, step, run$built, toString(expected)))
  }
  write(paste0("failed=", run$failed), Sys.getenv("GITHUB_OUTPUT", nullfile()), append = TRUE)
}
