# Runs the code blocks of the skill r-cloud-agents that readers copy, without Docker and without a cloud:
# the loop that copies the template's files (from this checkout instead of GitHub), the guard for renv, the
# hooks on an ordinary computer, the lock file from nothing, and the workflow (actionlint).
# Run from bench/: Rscript tests/test_r-cloud-agents.R   (prints "ok" or stops; cases whose programs are missing are skipped)
source("tests/_blocks.R")
repo <- normalizePath("..")
template <- file.path(repo, "templates/pipeline")
project <- \() { d <- tempfile("cloud"); dir.create(d); setwd(d); d }
sh <- function(code, env = character()) {
  script <- tempfile(); writeLines(c("set -euo pipefail", code), script)
  out <- suppressWarnings(system2("bash", script, stdout = TRUE, stderr = TRUE, env = env))
  if (!is.null(attr(out, "status"))) stop(paste(out, collapse = "\n"), call. = FALSE)
  out
}
skipped <- character()

# The files: every one arrives, and one that is there is left alone
project()
dir.create(".claude"); writeLines("{}", ".claude/settings.json")
copy <- block("r-cloud-agents", "for f in setup.sh", "sh")
url <- "https://raw.githubusercontent.com/noamross/r-cloud-pipelines/main/templates/pipeline"
stopifnot(any(grepl(url, copy, fixed = TRUE)))
out <- sh(sub(url, paste0("file://", template), copy, fixed = TRUE))
files <- c("setup.sh", ".github/hooks/setup.json", ".github/workflows/copilot-setup-steps.yml")
stopifnot(tools::md5sum(files) == tools::md5sum(file.path(template, files)), readLines(".claude/settings.json") == "{}", any(grepl("settings.json exists", out)))

# The hooks do nothing on the user's computer, and the setup script is quiet on standard output
hooks <- c(
  jsonlite::read_json(file.path(template, ".claude/settings.json"))$hooks$SessionStart[[1]]$hooks[[1]]$command,
  jsonlite::read_json(file.path(template, ".github/hooks/setup.json"))$hooks$sessionStart[[1]]$bash
)
writeLines("touch ran", "setup.sh")
for (hook in hooks) sh(hook, c("CLAUDE_CODE_REMOTE=", "COPILOT_AGENT_PROMPT=", "CLAUDE_PROJECT_DIR=."))
stopifnot(!file.exists("ran"))
for (hook in hooks) { unlink("ran"); sh(hook, c("CLAUDE_CODE_REMOTE=true", "COPILOT_AGENT_PROMPT=x", "CLAUDE_PROJECT_DIR=.")); stopifnot(file.exists("ran")) }
stopifnot(any(grepl("^exec >&2", readLines(file.path(template, "setup.sh")))))
# The hook that the Copilot page shows is the template's
shown <- jsonlite::fromJSON(paste(block("copilot-sessions", "sessionStart", "json"), collapse = "\n"), simplifyVector = FALSE)
stopifnot(identical(shown, jsonlite::read_json(file.path(template, ".github/hooks/setup.json"))))

# renv's activation runs without rig and pixi, and not with them
project()
dir.create("renv"); writeLines("file.create('renv-ran')", "renv/activate.R")
guard <- block("r-cloud-agents", "renv/activate.R")
eval(parse(text = guard)); stopifnot(file.exists("renv-ran"))
for (dir in c(".rvenv", ".pixi")) { unlink("renv-ran"); dir.create(dir); eval(parse(text = guard)); stopifnot(!file.exists("renv-ran")); unlink(dir, recursive = TRUE) }

# The hosts that the user is asked to allow are those of the imitated environments
hosts <- readLines(file.path(repo, "check/domains-r.txt"))
stopifnot(setequal(block("r-cloud-agents", "p3m.dev", "text"), hosts[!grepl("^#", hosts)]))

# A script and nothing else: the lock file, with the platforms of the skill (needs rig and its hosts)
if (nzchar(Sys.which("rig"))) {
  project()
  writeLines("library(nanoparquet)", "analysis.R")
  lock <- block("r-cloud-agents", "rig proj renv import", "sh")
  stopifnot(any(grepl("^# rig proj init --scan", lock)))
  sh(sub("^# (rig proj init --scan).*", "\\1", lock[!grepl("^rig proj renv", lock)]))
  write(c("", "[tool.rig]", block("r-cloud-agents", "platforms = [\"x86_64", "toml")), "rproj.toml", append = TRUE)
  sh("rig proj lock")
  stopifnot(any(grepl("nanoparquet", readLines("rproj.toml"))), any(grepl("x86_64-unknown-linux-gnu", readLines("rproj.lock"))),
    any(grepl("commit rproj.lock: yes", readLines(".gitignore"))))
} else skipped <- "rig"

if (nzchar(Sys.which("actionlint"))) {
  workflow <- tempfile(fileext = ".yml"); writeLines(block("trying-environments", "r-env-check.yml", "yaml"), workflow)
  sh(paste("actionlint", shQuote(workflow)))
} else skipped <- c(skipped, "actionlint")

# The names of environments in the skill exist
named <- unlist(lapply(c("r-cloud-agents", "trying-environments"), \(p) regmatches(.pages[[p]], regexpr("(?<=check\\.sh )[a-z-]+", .pages[[p]], perl = TRUE))))
stopifnot(named %in% names(jsonlite::read_json(file.path(repo, "check/environments.json"))))
cat("ok", if (length(skipped)) paste("(skipped:", toString(skipped), ")"), "\n")
