# Do the right skills load? Gives each question in prompts.csv to a new session of Claude Code and looks which skills
# it calls. `loads` must be called, `never` must not be, others may. The answer must match each pattern in `answer`:
# for questions that touch two skills, because each skill should be enough on its own.
# From the root of the repository: Rscript evals/run.R [pattern on the names] [runs=1] [model=sonnet] [at_once=4]
# The sessions use your own account. They see a copy of this plugin and nothing else of yours, and may only call skills.
args <- commandArgs(trailingOnly = TRUE)
option <- \(name, default) { hit <- grep(paste0("^", name, "="), args, value = TRUE); if (length(hit)) sub(".*=", "", hit) else default }
pattern <- c(grep("=", args, value = TRUE, invert = TRUE), ".")[1]
prompts <- read.csv("evals/prompts.csv", colClasses = "character")
prompts <- prompts[grepl(pattern, prompts$name), ]
words <- \(text) strsplit(text, " ")[[1]]
missing <- setdiff(unlist(lapply(c(prompts$loads, prompts$never), words)), list.files("skills"))
if (length(missing)) stop("prompts.csv names skills that do not exist: ", toString(missing), call. = FALSE)

copy <- file.path(tempfile("evals-"), "r-cloud-pipelines") # the repository has too many files for the evaluation
dir.create(copy, recursive = TRUE)
stopifnot(file.copy(c(".claude-plugin", "skills"), copy, recursive = TRUE))
grader <- \(skill, min, max) list(name = paste(if (min) "loads" else "leaves", skill), type = "tool_used", tool = "Skill",
  input_match = sprintf('"skill"\\s*:\\s*"(?:[\\w-]+:)?%s"', skill), min = min, max = max)
says <- \(pattern) list(name = paste("says", pattern), type = "regex", pattern = pattern, flags = "i", match = "contains", target = "last_message")
for (i in seq_len(nrow(prompts))) {
  p <- prompts[i, ]
  dir.create(folder <- file.path(copy, "evals", p$name), recursive = TRUE)
  yaml::write_yaml(list(schema_version = "1.1", name = p$name,
    execution = list(prompt = p$prompt, max_turns = if (nzchar(p$answer)) 20L else 8L, timeout_seconds = 240L,
      allowed_tools = list("Skill", "Read", "Glob", "Grep")),
    graders = c(lapply(words(p$loads), grader, min = 1L, max = 20L), lapply(words(p$never), grader, min = 0L, max = 0L), lapply(words(p$answer), says))),
    file.path(folder, "case.yaml"))
}
json <- file.path(copy, "results.json")
system2("claude", c("plugin", "eval", copy, "--ablation", "none", "--no-publish", "--trust-plugin", "--runs", option("runs", "1"),
  "--model", option("model", "sonnet"), "-j", option("at_once", "4"), "--json", json), stdout = FALSE, stderr = FALSE)
if (!file.exists(json)) stop("claude plugin eval gave no result; see ", copy, call. = FALSE)

result <- jsonlite::fromJSON(json, simplifyVector = FALSE)
stopifnot("not every question was asked" = length(result$cases) == nrow(prompts))
wrong <- 0
for (case in result$cases) for (run in case$arms$with) {
  bad <- vapply(Filter(\(g) !g$passed, run$graders), \(g) g$name, "")
  if (length(run$error)) bad <- c(bad, run$error)
  if (length(bad)) wrong <- wrong + 1
  cat(sprintf("%-26s %s\n", case$name, if (length(bad)) paste("WRONG, not true:", toString(bad)) else "ok"))
}
cat(sprintf("%d wrong, %.0f s, %.2f dollars at API prices\n", wrong, result$durationSeconds, result$costUsd))
if (wrong) quit(status = 1)
