# Readers, formats and tables of the measurements about cloud machines, for site/, references/ and
# bench/runners/. Numbers come from bench/<topic>/results/ (measured; docs/architecture.md says by
# what) and data/sources/ (published, with URLs).
#
# Tables   result("installs") one results file by name; newest(data, by) newest run per group; value(data, column, ...) one value
#          runs, set_sizes, checks (a template in each environment), tools and installs (time to install, by tool),
#          in_images, prebuilt, pulls (images), apps and app_runs (web apps by size of the container)
#          pipelines, pipeline("F-one-runner") runs on several runners, with pipeline_jobs, pipeline_tasks, arrivals
#          store_keep, store_transfers (results between runs)
#          task_cost (model fitting on the runners of a private repository, in dollars)
# Text     seconds(), megabytes(), percent(), between() for a range, size_of(set), in_public(recipe)
# Sources  measured(data, "installs.csv") a source line without links, run_source() one with links;
#          published(key), limit_of(keys), source_url(key) from data/sources/
library(dplyr)
library(purrr)
library(readr)
library(stringr)
library(tidyr)

# The repository root, seen from any of the folders that render pages
root <- Find(\(dir) file.exists(file.path(dir, "bench/cloud_data.R")), c(".", "..", "../.."))
stopifnot(!is.null(root))
repo_url <- "https://github.com/noamross/r-cloud-pipelines"
# A results file by its name, in whichever of the topics about cloud machines it is
topics <- c("containers", "environments", "install", "logs", "packages", "runners", "stores", "wasm")
result_path <- function(file) {
  path <- file.path("bench", topics, "results", file) |>
    keep(\(path) file.exists(file.path(root, path)))
  stopifnot(length(path) == 1)
  path
}
result <- function(name) {
  file.path(root, result_path(paste0(name, ".csv"))) |>
    read_csv(show_col_types = FALSE, guess_max = Inf) |>
    mutate(across(any_of(c("run_id", "pipeline", "job_id")), as.character))
}
runs <- result("runs")

# Keep the rows from the newest run in which each combination of `by` was measured.
newest <- function(data, by) {
  data |>
    left_join(select(runs, run_id, started), join_by(run_id)) |>
    filter(started == max(started), .by = all_of(by)) |>
    select(-started)
}
# The single value of `column` in the rows that match. Stops if there is not exactly one.
value <- function(data, column, ...) {
  found <- filter(data, ...)[[column]]
  stopifnot(length(found) == 1)
  found
}

# Formats ----
seconds <- function(x) {
  case_when(
    is.na(x) ~ "",
    x < 0.0995 ~ sprintf("%.0f ms", x * 1000),
    x < 9.95 ~ sprintf("%.1f s", x),
    x < 120 ~ sprintf("%.0f s", x),
    .default = sprintf("%.0f min", x / 60)
  )
}
megabytes <- function(x) {
  case_when(
    is.na(x) ~ "",
    x >= 1000 ~ sprintf("%.1f GB", x / 1000),
    .default = sprintf("%.0f MB", x)
  )
}
percent <- function(x) sprintf("%.0f%%", 100 * x)
between <- function(x, format = seconds) {
  ends <- unique(format(range(x, na.rm = TRUE)))
  if (length(ends) == 1) {
    return(ends)
  }
  # "3.2 to 3.5 s": name the unit once if it is the same
  units <- str_extract(ends, "[A-Za-z]+$")
  if (isTRUE(units[[1]] == units[[2]])) {
    ends[[1]] <- str_remove(ends[[1]], " [A-Za-z]+$")
  }
  str_flatten(ends, " to ")
}

# Sources ----
# For captions: the saved lines of the runs that `data` comes from, linked, and the table with the numbers
run_source <- function(data, file) {
  used <- filter(runs, run_id %in% data$run_id)
  stopifnot(nrow(used) > 0)
  links <- sprintf(
    "[%s](%s/blob/main/bench/logs/raw/%s.txt)",
    used$run_id,
    repo_url,
    used$run_id
  )
  sprintf(
    "Source: GitHub Actions %s %s, %s; [`%s`](%s/blob/main/%s).",
    if (nrow(used) == 1) "run" else "runs",
    str_flatten_comma(links),
    str_flatten(
      unique(format(range(as.Date(used$started)), "%Y-%m-%d")),
      " to "
    ),
    file,
    repo_url,
    result_path(file)
  )
}
# run_source() without links, for the reference pages. Dates come from `runs`; else from a date column
# of `data` (tables of pipeline runs, checks); else from the first line of the saved log of each run.
measured <- function(data, file) {
  stopifnot(nrow(data) > 0)
  column <- intersect(c("started_at", "created_at", "date", "start", "asked_at", "run_date"), names(data))
  dates <- if ("run_id" %in% names(data) && all(data$run_id %in% runs$run_id)) {
    runs$started[runs$run_id %in% data$run_id]
  } else if (length(column)) {
    as.POSIXct(data[[column[[1]]]], tz = "UTC")
  } else {
    stopifnot("no dates for this table" = !is.null(data$run_id))
    logs <- file.path(root, "bench/logs/raw/runners", paste0(unique(data$run_id), ".txt"))
    map_chr(logs, \(log) str_extract(read_lines(log, n_max = 1), "\\d{4}-\\d{2}-\\d{2}"))
  }
  dates <- unique(format(range(as.Date(dates)), "%Y-%m-%d"))
  sprintf(
    "Source: measurements `%s`, %s, %s.",
    str_remove(str_remove(result_path(file), "^bench/"), "results/"),
    if (any(c("run_id", "pipeline") %in% names(data))) "GitHub Actions" else "one computer",
    str_flatten(dates, " to ")
  )
}
all_sources <- function(kind) {
  Sys.glob(file.path(root, "data/sources", paste0(kind, "_*.csv"))) |>
    map(\(file) read_csv(file, col_types = cols(.default = "c"))) |>
    list_rbind()
}
published_values <- all_sources("values")
published_facts <- all_sources("facts")
# When the limits of the platforms were read
retrieved <- read_csv(file.path(root, "data/sources/values_cloud.csv"), show_col_types = FALSE)$retrieved |>
  range() |>
  unique() |>
  str_flatten(" to ")
# 1800 seconds -> 30 min, 10240 MB -> 10 GB
readable <- function(value, unit) {
  x <- suppressWarnings(as.numeric(value))
  case_when(
    unit %in% c("s", "seconds") & x >= 120 ~ sprintf("%g min", x / 60),
    unit == "MB" & x >= 1024 ~ sprintf("%g GB", x / 1024),
    .default = str_trim(paste(value, coalesce(unit, "")))
  )
}
# A published value with its unit, as a link to the page it was read from
published <- function(key, text = NULL) {
  row <- filter(published_values, .data$key == .env$key)
  stopifnot(nrow(row) == 1)
  text <- text %||% readable(row$value, row$unit)
  sprintf("[%s](%s)", text, row$source_url)
}
# Published limits by their keys. Two keys with | between them: the usual value and the highest
limit_of <- \(key) map_chr(key, \(k) if (is.na(k)) "" else str_flatten(map_chr(str_split_1(k, fixed("|")), published), ", up to "))
# The page that a claim or a value was read from
source_url <- function(key) {
  url <- bind_rows(published_facts, published_values) |>
    filter(.data$key == .env$key) |>
    pull(source_url)
  stopifnot(length(url) == 1)
  url
}

# Data that several pages use ----
set_sizes <- result("set_sizes")
size_of <- function(set) value(set_sizes, "packages", .data$set == .env$set)
checks <- result("environments") |> newest(c("variant", "environment"))
# These ran in containers on a GitHub runner, with the platform's limits: see methods.qmd
imitated <- \(environment) str_detect(environment, "^(claude|copilot|cloudflare|lambda|cloud-run|supabase)")
# Web apps by container size. The first round of slow requests also waits for the workers to load
# their packages. Later versions of the test leave it out, so only the first run has it.
app_runs <- result("containers") |> filter(str_starts(result, "ok"))
first_round <- filter(app_runs, run_id == "51832565574")
apps <- app_runs |>
  summarise(
    start_s = median(start_s), runs = n(),
    across(c(four_tasks_s, latency_ms, peak_mib), \(x) median(x[run_id != "51832565574"])),
    .by = c(app, instance, vcpu, memory_mib, workers)
  )
prebuilt <- result("prebuilt") |>
  filter(seconds > 0 | !is.na(transfer_mb)) |>
  newest(c("set", "way"))
pulls <- result("pulls") |> newest(c("image", "way"))
# The recipes changed after the first run, so only later runs compare them fairly.
# Installs inside a public image
in_images <- result("installs") |>
  filter(str_detect(where, "/")) |>
  newest("recipe")
in_public <- function(recipe, column = "packages_s") {
  value(in_images, column, .data$recipe == .env$recipe)
}
installs <- result("installs") |>
  semi_join(
    filter(runs, started > as.POSIXct("2026-12-25 18:55", tz = "UTC")),
    join_by(run_id)
  )
recipe_names <- c(
  rig = "rig",
  pixi = "pixi, conda-forge",
  rv = "rv",
  snapshot = "install.packages() in rig's R",
  standalone = "install.packages() in Posit's standalone R",
  pak = "pak",
  renv = "renv::restore()",
  `r-lib-actions-empty` = "r-lib/actions, first run",
  `r-lib-actions-full` = "r-lib/actions, later runs (cache)"
)
tools <- installs |>
  filter(set == "pipeline", where == "ubuntu-latest") |>
  mutate(
    label = recipe_names[recipe],
    total_s = tools_s + r_s + packages_s
  )
stopifnot(!anyNA(tools$label))
# What bench/install/recipes/_run.sh found out about each install: links, caches, time to flush
install_facts <- result("machines") |>
  separate_wider_regex(
    job,
    c(
      "bare \\(",
      runner = "[^,]+",
      ", ",
      set = "[^,]+",
      ", ",
      recipe = "[^,)]+",
      cpus = ".*"
    ),
    too_few = "align_start"
  ) |>
  filter(
    set == "pipeline",
    cpus != ", 2)",
    fact %in%
      c("cache_before_mb", "flush_s", "hard_linked_files", "library_files")
  ) |>
  mutate(value = parse_number(value)) |>
  pivot_wider(names_from = fact, values_from = value)
stopifnot(nrow(install_facts) > 0, install_facts$cache_before_mb <= 1)

# Several runners, and keeping results ----
# One row per pipeline run: how long it took and what it cost.
pipeline_jobs <- result("pipeline_jobs") |>
  mutate(across(c(created_at, started_at, completed_at), as.numeric))
pipeline_tasks <- result("pipeline_tasks") |>
  filter(kind == "task") |>
  mutate(
    across(c(start, end), as.numeric),
    group = sub("_[0-9a-f]+$", "", name)
  )
pipeline_launches <- result("pipeline_tasks") |>
  filter(kind == "launch") |>
  mutate(
    pipeline,
    asked_at = as.numeric(start),
    runners = as.integer(sub(".*runners ", "", name)),
    .keep = "none"
  )
pipeline_mains <- pipeline_jobs |>
  filter(job == "main") |>
  select(pipeline, zero = started_at, main = runner)
pipelines <- result("pipeline_runs") |>
  left_join(
    pipeline_jobs |>
      mutate(busy_for = completed_at - started_at) |>
      summarise(
        jobs = n(),
        runner_minutes = sum(busy_for) / 60,
        billed_minutes = sum(ceiling(busy_for / 60)),
        paid_seconds = sum(
          busy_for * if_else(runner_label == "ubuntu-slim", 1, 4)
        ),
        .by = pipeline
      ),
    by = "pipeline"
  ) |>
  left_join(
    pipeline_tasks |>
      summarise(tasks = n(), task_seconds = sum(end - start), .by = pipeline),
    by = "pipeline"
  ) |>
  mutate(took = end - start, used = task_seconds / paid_seconds)
pipeline <- function(label) {
  row <- filter(pipelines, .data$label == .env$label)
  stopifnot("no such run" = nrow(row) == 1)
  row
}

# Seconds from asking for more runners until the first task on each of them.
arrivals <- pipeline_tasks |>
  left_join(pipeline_mains, by = "pipeline") |>
  filter(runner != main) |>
  summarise(first_task = min(start), .by = c(pipeline, runner)) |>
  left_join(
    select(pipeline_jobs, pipeline, runner, runner_label, created_at, started_at),
    by = c("pipeline", "runner")
  ) |>
  left_join(
    filter(pipeline_launches, runners > 0),
    join_by(pipeline, closest(started_at >= asked_at))
  ) |>
  select(
    pipeline,
    runner,
    runner_label,
    asked_at,
    created_at,
    started_at,
    first_task
  )

# What model fitting costs in a private repository, whose runners have two processors, ubuntu-slim one. The public
# runners were limited to two for these rows.
task_cost <- result("cpu") |>
  filter(threads == "1", processes == 2, cpus_allowed == if_else(label == "ubuntu-slim", 1, 2)) |>
  mutate(
    price_key = c(`ubuntu-24.04-arm` = "gha_price_linux_arm64_2core", `ubuntu-latest` = "gha_price_linux_x64_2core", `ubuntu-slim` = "gha_price_slim")[label],
    usd = 10000 / tasks_per_minute * as.numeric(published_values$value[match(price_key, published_values$key)])
  )
stopifnot(!anyNA(task_cost$usd))

# Ways to keep the store of a pipeline between runs, and to move results
store_keep <- result("keep") |> mutate(total = restore_s + pipeline_s + save_s)
store_transfers <- result("store")

# The same project over 14 runs: what each way to keep results built, and where its results were wrong
history <- result("history")
history_need <- result("history_need")
history_prune <- result("history_prune")
# The first steps on GitHub itself. The pages say that the imitation gave the same numbers.
history_github <- result("history_github")
with(
  inner_join(history_github, history, by = c("way", "step"), suffix = c("_github", "_imitated")),
  stopifnot(length(way) == nrow(history_github), built_github == built_imitated, wrong_github == wrong_imitated)
)
# The processors on which a kept result had other last digits than a new one
other_digits_on <- unique(filter(history_github, other_digits > 0)$processor)
# The value of `column` for one way at one step
at_step <- \(way, step, column = "built") value(history, column, .data$way == .env$way, .data$step == .env$step)
# One row per step and one column per way of `ways` (names: ways, values: column titles). A cell is the number
# of targets built, and how many results were wrong. "Needed" counts what has to be built by somebody who
# remembers every result made before / only the newest one of each target.
history_table <- function(ways) {
  history |>
    filter(way %in% names(ways)) |>
    mutate(cell = paste0(built, if_else(wrong > 0, paste0(", ", wrong, " wrong"), ""))) |>
    select(step, change, way, cell) |>
    pivot_wider(names_from = way, values_from = cell) |>
    left_join(transmute(history_need, step, needed = paste(ever, "/", newest)), by = "step") |>
    arrange(step) |>
    select(`What changed` = change, Needed = needed, all_of(set_names(names(ways), ways))) |>
    mutate(`What changed` = paste0(history_need$step, ". ", `What changed`))
}
