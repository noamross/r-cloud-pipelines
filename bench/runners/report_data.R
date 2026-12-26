# What findings.qmd adds to ../cloud_data.R. Writes nothing.
library(ggplot2)
source("../cloud_data.R")
results <- \(name) result(sub("\\.csv$", "", name))

# Sources: value("key") is a number from the web, link("key", "text") points to where it is from.
sources <- list.files(file.path(root, "data/sources"), "_(cloud|runners)\\.csv$", full.names = TRUE) |>
  lapply(read.csv, colClasses = "character") |>
  bind_rows()
source_row <- function(name) {
  row <- filter(sources, key == name)
  stopifnot("no such source" = nrow(row) == 1)
  row
}
value <- \(name) as.numeric(source_row(name)$value)
link <- \(name, text) sprintf("[%s](%s)", text, source_row(name)$source_url)

minutes <- function(x) sprintf("%d:%02d", round(x) %/% 60L, round(x) %% 60L)
span <- function(x, digits = 0) {
  ends <- unique(format(round(range(x), digits), nsmall = digits, trim = TRUE))
  paste(ends, collapse = "–")
}
percent <- \(x) paste0(round(100 * x), "%")

jobs <- pipeline_jobs
tasks <- pipeline_tasks
launches <- pipeline_launches
mains <- pipeline_mains
runs <- pipelines
run <- pipeline
