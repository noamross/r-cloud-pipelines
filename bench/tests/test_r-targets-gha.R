# Runs what readers of the skill r-targets-gha copy: workflows through actionlint, pipelines on this computer.
# Run from bench/: Rscript tests/test_r-targets-gha.R   (prints "ok" or stops; what misses a tool or package is skipped)
# Not run here: the workflows on GitHub, extra runners, the cache of GitHub Actions.
suppressPackageStartupMessages(library(targets))
source("tests/_blocks.R")
Sys.setenv(TAR_ASK = "false", R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep), GITHUB_ACTIONS = "") # in CI too, local workers
have <- \(...) all(vapply(c(...), requireNamespace, NA, quietly = TRUE))
skipped <- character()
in_new_folder <- function(code) {
  old <- setwd({ d <- tempfile("gha"); dir.create(d); d })
  on.exit(setwd(old))
  code
}
build <- function(...) {
  writeLines(c("library(targets)", ...), "_targets.R")
  utils::capture.output(tar_make(reporter = "silent"), type = "message")
  p <- tar_progress()
  stopifnot(p$progress %in% c("completed", "skipped"))
  p$name[p$progress == "completed"]
}
step <- \(code) paste0("      ", code) # block() takes the indent away from steps
lint <- function(...) {
  if (!nzchar(Sys.which("actionlint"))) return(skipped <<- union(skipped, "actionlint"))
  file <- tempfile(fileext = ".yml")
  writeLines(c(...), file)
  if (system2("actionlint", shQuote(file)) != 0) stop("actionlint: ", paste(c(...)[1:3], collapse = " / "))
}

workflow <- block("one-runner", "name: Pipeline", "yaml")
lint(workflow)
lint(workflow, step(block("one-runner", "Rscript deploy.R", "yaml")))
# The rules of the page, in the workflow of the page
stopifnot(
  any(grepl("^concurrency:", workflow)), any(grepl("if: always()", workflow, fixed = TRUE)),
  sum(grepl("also: output", workflow, fixed = TRUE)) == 2,
  diff(rev(as.numeric(sub("\\D*(\\d+).*", "\\1", grep("timeout-minutes", workflow, value = TRUE))))) > 0
)
for (page in c("one-runner", "several-runners")) {
  dcf <- read.dcf(textConnection(block(page, "Package: pipeline", "dcf")))
  stopifnot(grepl("targets", dcf[, "Imports"]))
}

# A target that always fetches runs again, what follows only if the value changed. A lost file is made again.
in_new_folder({
  code <- c("fetch_data <- function() 1:3; fit_model <- function(raw) sum(raw)", block("one-runner", "cue = tar_cue(mode"))
  build(code)
  stopifnot(identical(build(code), "raw"))
  code <- c("list(tar_target(f, { dir.create('output', showWarnings = FALSE); writeLines('a', 'output/a'); 'output/a' }, format = 'file'))")
  build(code)
  stopifnot(!length(build(code)))
  unlink("output", recursive = TRUE)
  stopifnot(identical(build(code), "f"))
})

lint(workflow, step(block("keeping-results", "name: targets-", "yaml")))
# A change of an own package is seen with `imports`, for a call without `::`, and not without it
source("stores/history/project.R")
in_new_folder({
  libraries <- file.path(getwd(), c("old", "new"))
  for (i in 1:2) install_own(state(c(1, 11)[i], tempfile()), libraries[i])
  option <- gsub("mypackage", "mypkg", block("keeping-results", 'imports = "mypackage"'))
  built <- function(option) {
    unlink("_targets", recursive = TRUE)
    writeLines(c("library(targets)", option, "f <- function() adjust(1)", "list(tar_target(a, f()))"), "_targets.R")
    vapply(libraries, \(library) make(getwd(), library)$built, 0)
  }
  stopifnot(built(option) == c(1, 1), built('tar_option_set(packages = "mypkg")') == c(1, 0))
  # But not a change of a method of S3
  for (i in 1:2) {
    dir.create("mypkg/R", recursive = TRUE, showWarnings = FALSE)
    writeLines(c("Package: mypkg", sprintf("Version: 0.%d", i)), "mypkg/DESCRIPTION")
    writeLines(c("export(adjust)", "S3method(adjust, default)"), "mypkg/NAMESPACE")
    writeLines(c('adjust <- function(x) UseMethod("adjust")', paste("adjust.default <- function(x) x +", i)), "mypkg/R/a.R")
    install_own(getwd(), libraries[i])
  }
  stopifnot(built(option) == c(1, 0))
})

if (have("crew.gha")) {
  in_new_folder({
    utils::capture.output(crew.gha::use_crew_gha(), type = "message")
    pipeline <- readLines(".github/workflows/pipeline.yml")
    worker <- readLines(".github/workflows/crew-worker.yml")
    # What the pages say about the written files
    stopifnot(
      any(grepl("actions: write", pipeline)), any(grepl("GH_TOKEN", pipeline)), any(grepl("OMP_NUM_THREADS: 1", pipeline)),
      any(grepl("concurrency:", pipeline)), !any(grepl("schedule:|also:", pipeline))
    )
    lint(pipeline)
    lint(worker)
    at <- max(grep("^      - ", worker)) # the last step starts the workers
    lint(append(worker, step(block("tarchive-and-crew-gha", "core.setSecret", "yaml")), at - 1))
    at <- grep("targets-store/restore@", pipeline)
    token <- block("tarchive-and-crew-gha", "cache-token: 'true'", "yaml")
    lint(append(pipeline[-at], step(token), at - 1))
  })
  # An existing workflow stays as it is, and another folder gets the new files
  in_new_folder({
    dir.create(".github/workflows", recursive = TRUE)
    writeLines("mine", ".github/workflows/pipeline.yml")
    stopifnot(inherits(try(crew.gha::use_crew_gha(), silent = TRUE), "try-error"), !file.exists(".github/workflows/crew-worker.yml"))
    utils::capture.output(eval(parse(text = block("several-runners", "path = \"new-workflows\""))), type = "message")
    stopifnot(readLines(".github/workflows/pipeline.yml") == "mine")
    worker <- readLines("new-workflows/.github/workflows/crew-worker.yml")
    lint(worker, step(paste0("  ", block("several-runners", "API_KEY", "yaml"))))
  })
  # Quoted messages
  stopifnot(any(grepl("Workers on other runners cannot use the files of this one.", deparse(crew.gha:::check_storage), fixed = TRUE)))
  in_new_folder({
    build(sub("library(targets)", "", block("tarchive-and-crew-gha", "storage = \"main\""), fixed = TRUE))
    stopifnot(identical(unname(unlist(tar_read(square))), (1:4)^2))
  })
  in_new_folder({ # random numbers do not depend on the workers
    code <- "list(tar_target(n, 1:4), tar_target(r, rnorm(1), pattern = map(n)))"
    build(code)
    one <- tar_read(r)
    unlink("_targets", recursive = TRUE)
    build("tar_option_set(controller = crew.gha::crew_controller_gha(workers = 2), storage = 'main', retrieval = 'main')", code)
    stopifnot(identical(tar_read(r), one))
  })
} else skipped <- c(skipped, "crew.gha")

if (have("tarchive")) {
  in_new_folder({
    build(block("tarchive-and-crew-gha", "# left out, with a message"))
    stopifnot(tar_read(total) == 55, length(list.files("_targets/cas")) > 0)
  })
  if (have("crew.gha")) in_new_folder({
    home <- Sys.getenv("HOME") # the example keeps results in ~/targets-cas
    dir.create("home")
    Sys.setenv(HOME = normalizePath("home"))
    on.exit(Sys.setenv(HOME = home), add = TRUE)
    build(block("tarchive-and-crew-gha", "upload = \"now\""))
    stopifnot(length(list.files("home/targets-cas")) > 0, !dir.exists("_targets/cas"))
    stopifnot(identical(unname(unlist(tar_read(square))), (1:4)^2))
  })
} else skipped <- c(skipped, "tarchive")

cat("ok", if (length(skipped)) paste("; skipped:", toString(skipped)), "\n")
