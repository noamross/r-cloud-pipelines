# The code blocks of the skill r-fast-gha and of its pages, and what they say about the actions.
# Run from bench/: Rscript tests/test_r-fast-gha.R   (needs actionlint and bash; prints "ok" or stops)
source("tests/_blocks.R")
pages <- c("r-fast-gha", "setting-up-r", "runners-minutes", "package-checks", "from-r-lib-actions")
blocks <- function(page, language) {
  l <- .pages[[page]]
  open <- grep(sprintf("^\\s*```%s\\s*$", language), l)
  lapply(open, \(i) {
    b <- l[(i + 1):(i + which(grepl("^\\s*```\\s*$", l[-seq_len(i)]))[1] - 1)]
    substring(b, min(nchar(sub("\\S.*", "", b[nzchar(b)]))) + 1)
  })
}
checked <- function(command, code, extension) {
  file <- tempfile(fileext = extension)
  writeLines(code, file)
  out <- suppressWarnings(system2(command[1], c(command[-1], file), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(out, "status"))) stop(paste(c(code, out), collapse = "\n"), call. = FALSE)
}
stopifnot("actionlint is missing" = nzchar(Sys.which("actionlint")))
workflows <- unlist(lapply(pages, blocks, "yaml"), recursive = FALSE)
scripts <- unlist(c(lapply(pages, blocks, "sh"), lapply(pages, blocks, "bash")), recursive = FALSE)
for (code in workflows) checked("actionlint", code, ".yml")
for (code in scripts) checked(c("bash", "-n"), code, ".sh")

read <- \(...) paste(readLines(file.path("..", ...)), collapse = "\n")
setup <- read("actions/setup-r/setup.sh")
rig <- read("actions/setup-r/rig.sh")
action <- read("actions/setup-r/action.yml")
check <- read(".github/workflows/r-check.yml")
page <- \(name) paste(.pages[[name]], collapse = "\n")
# rig is the version that the action installs
versions <- unlist(regmatches(page("setting-up-r"), gregexpr("rig/releases/download/v[0-9.]+", page("setting-up-r"))))
stopifnot(length(versions) > 0, endsWith(versions, sub("(?s).*\nversion=([0-9.]+).*", "\\1", rig, perl = TRUE)))
# The errors that SKILL.md lists are the action's
for (error in c("has rproj.toml and no rproj.lock", "r-version takes the packages from DESCRIPTION")) {
  stopifnot(grepl(error, page("r-fast-gha"), fixed = TRUE), grepl(error, setup, fixed = TRUE))
}
# The inputs and their defaults are those of r-check.yml
inputs <- yaml::yaml.load(check, handlers = list("float#fix" = identity, "bool#yes" = \(x) if (x == "on") x else TRUE))$on$workflow_call$inputs
for (name in names(inputs)) {
  value <- inputs[[name]]$default
  row <- sprintf("| `%s` | %s |", name, if (nzchar(value)) sprintf("`%s`", value) else "none")
  stopifnot(grepl(row, page("package-checks"), fixed = TRUE))
}
stopifnot(length(gregexpr("- {name:", check, fixed = TRUE)[[1]]) == 4) # "all five" with Linux
# The action installs no Quarto and caches only what rig compiled, as the skill says
stopifnot(!grepl("quarto|pandoc", paste(setup, rig, action), ignore.case = TRUE), grepl("path=$dir/built", rig, fixed = TRUE))
# The page has a row for each input
for (input in names(yaml::yaml.load(action)$inputs)) stopifnot(grepl(sprintf("| `%s` |", input), page("setting-up-r"), fixed = TRUE))
cat("ok,", length(workflows), "workflows,", length(scripts), "shell blocks\n")
