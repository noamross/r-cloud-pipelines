# The project of the history test: a small {targets} pipeline in 14 states, and what one run of it did.
# Used by replay.R (this computer) and ci.R (GitHub Actions).

steps <- c(
  "First run", "Same commit again", "Data file changed", "Comment in a function", "Function changed",
  "Target added", "Target removed", "Function changed back", "A target fails", "The repair",
  "Own package and lock file changed", "Pull request changes a function", "Merged, default branch runs",
  "Old commit of step 5"
)

# Writes the files of one step into `dir`.
state <- function(step, dir) {
  i <- if (step == 14) 5 else step
  write <- function(file, ...) {
    dir.create(dirname(file.path(dir, file)), recursive = TRUE, showWarnings = FALSE)
    writeLines(c(...), file.path(dir, file))
  }
  values <- (1:400 * 37) %% 101 + if (i >= 3) 1 else 0
  write("data/input.csv", "g,x", paste(rep(1:4, 100), values, sep = ","))
  write(
    "R/line_a.R",
    "weight <- function(x) {",
    if (i >= 4) "  # Large values count less.",
    sprintf("  x / %d", if (i >= 5 && i < 8) 3 else 2),
    "}",
    sprintf(
      "summarise_group <- function(x) c(mean = mean(weight(x)), n = length(x)%s)",
      if (i >= 12) ", max = max(x), min = min(x)" else if (i >= 9) ", max = max(x)" else ""
    ),
    if (i == 9) {
      "make_table_a <- function(groups) stop(\"broken on purpose\")"
    } else {
      "make_table_a <- function(groups) do.call(rbind, groups)"
    },
    "make_big_a <- function(x) rnorm(250000, mean(weight(x)))",
    "make_extra <- function(data) range(data$x)"
  )
  write(
    "R/line_b.R",
    "simulate_b <- function(n) mypkg::adjust(runif(n))",
    "make_big_b <- function(sim) rnorm(250000, mean(sim))",
    "fit_b <- function(sim) coef(lm(sim ~ seq_along(sim)))",
    "make_table_b <- function(fit) round(fit, 6)",
    "combine <- function(a, b) list(a = a, b = b)"
  )
  write(
    "_targets.R",
    "library(targets)",
    "tar_source(\"R\")",
    "tar_option_set(error = if (nzchar(Sys.getenv(\"HIST_ERROR\"))) Sys.getenv(\"HIST_ERROR\") else \"stop\")",
    "# Where the results go, if not into _targets/",
    "repo <- Sys.getenv(\"HIST_REPO\")",
    "if (repo == \"shared\") {",
    "  tar_option_set(repository = tarchive::tar_cas_layered(tarchive::cas_local(Sys.getenv(\"HIST_SHARED\"))))",
    "}",
    "if (repo == \"actions\") {",
    "  tar_option_set(repository = tarchive::tar_cas_layered(tarchive::cas_actions_cache()))",
    "}",
    "if (repo == \"aws\") {",
    "  tar_option_set(repository = \"aws\", repository_meta = \"aws\", resources = tar_resources(",
    "    aws = tar_resources_aws(",
    "      bucket = \"history\", prefix = \"project\", endpoint = Sys.getenv(\"HIST_ENDPOINT\"),",
    "      region = \"us-east-1\", s3_force_path_style = TRUE",
    "    )",
    "  ))",
    "}",
    "list(",
    "  tar_target(data_file, \"data/input.csv\", format = \"file\", repository = \"local\"),",
    "  tar_target(data, read.csv(data_file)),",
    "  tar_target(groups, split(data$x, data$g), iteration = \"list\"),",
    "  tar_target(by_group, summarise_group(groups), pattern = map(groups), iteration = \"list\"),",
    "  tar_target(table_a, make_table_a(by_group)),",
    "  tar_target(big_a, make_big_a(data$x)),",
    if (i >= 6) "  tar_target(extra, make_extra(data)),",
    "  tar_target(params, 1000),",
    "  tar_target(sim, simulate_b(params)),",
    if (i < 7) "  tar_target(big_b, make_big_b(sim)),",
    "  tar_target(fit, fit_b(sim)),",
    "  tar_target(table_b, make_table_b(fit)),",
    "  tar_target(report, combine(table_a, table_b))",
    ")"
  )
  version <- if (i >= 11) "0.2.0" else "0.1.0"
  write("mypkg/DESCRIPTION", "Package: mypkg", "Title: Own Package", paste("Version:", version), "License: MIT")
  write("mypkg/NAMESPACE", "export(adjust)")
  write("mypkg/R/adjust.R", sprintf("adjust <- function(x) x * %d", if (i >= 11) 3 else 2))
  write("rproj.lock", paste("mypkg", version))
  invisible(dir)
}

install_own <- function(dir, library) {
  dir.create(library, recursive = TRUE, showWarnings = FALSE)
  log <- suppressWarnings(system2(
    file.path(R.home("bin"), "R"),
    c("CMD", "INSTALL", paste0("--library=", shQuote(library)), shQuote(file.path(dir, "mypkg"))),
    stdout = TRUE, stderr = TRUE
  ))
  if (!is.null(attr(log, "status"))) stop(paste(log, collapse = "\n"))
}

# Runs the pipeline in `dir`, in a new R process. Returns how many stems and branches were built, up to date and
# failed, and the names of all targets that the run built or found up to date.
make <- function(dir, library) {
  old <- setwd(dir)
  paths <- .libPaths()
  on.exit({
    setwd(old)
    .libPaths(paths)
  })
  .libPaths(c(library, paths))
  unlink("_targets/meta/progress") # a restored store has the one of the last run
  error <- tryCatch(
    {
      targets::tar_make(reporter = "silent")
      NULL
    },
    error = conditionMessage
  )
  # A run that fails before the first target is a fault of the test, not a result
  if (!file.exists("_targets/meta/progress")) stop(error)
  progress <- utils::read.delim("_targets/meta/progress", sep = "|")
  one <- progress[progress$type != "pattern", ]
  list(
    built = sum(one$progress == "completed"),
    skipped = sum(one$progress == "skipped"),
    failed = sum(one$progress == "errored"),
    names = progress$name[progress$progress %in% c("completed", "skipped")]
  )
}

# The values of the targets `names` of the store in `dir`; a dynamic target is a list of its branches.
values_of <- function(dir, names) {
  old <- setwd(dir)
  on.exit(setwd(old))
  sapply(names, \(name) tryCatch(targets::tar_read_raw(name), error = \(e) conditionMessage(e)), simplify = FALSE)
}

# A clean build of one step: the right values, and the hash of each result.
clean_build <- function(step, dir, library) {
  state(step, dir)
  saved <- Sys.getenv(c("HIST_REPO", "HIST_ERROR"))
  on.exit(do.call(Sys.setenv, as.list(saved)))
  Sys.setenv(HIST_REPO = "", HIST_ERROR = "continue") # also build what does not depend on a failed target
  run <- make(dir, library)
  meta <- targets::tar_meta(fields = c("type", "parent", "data"), store = file.path(dir, "_targets"))
  meta <- meta[meta$name %in% run$names, ]
  one <- meta[meta$type %in% c("stem", "branch"), ]
  list(
    values = values_of(dir, meta$name[meta$type %in% c("stem", "pattern")]),
    hashes = data.frame(name = ifelse(is.na(one$parent), one$name, one$parent), hash = one$data)
  )
}

# How many of the results that the run vouches for differ from those of the clean build. `same` compares two results.
count_wrong <- function(dir, run, clean, same = identical) {
  names <- intersect(names(clean$values), run$names)
  mine <- values_of(dir, names)
  sum(vapply(names, function(name) {
    right <- clean$values[[name]]
    got <- mine[[name]]
    if (same(got, right)) return(0L)
    if (name != "by_group" || !is.list(got) || length(got) != length(right)) return(1L)
    sum(!mapply(same, unname(got), unname(right)))
  }, integer(1)))
}

size_mb <- function(...) sum(file.size(list.files(c(...), recursive = TRUE, full.names = TRUE, all.files = TRUE))) / 1e6
