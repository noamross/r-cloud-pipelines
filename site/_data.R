# What all pages of the site load. Numbers come from bench/<topic>/results/ (measured;
# docs/architecture.md says by what) and data/sources/ (published, with URLs).
# The readers, formats and data are in bench/cloud_data.R; here is what concerns the look.
library(ggplot2)
source(file.path(if (dir.exists("bench")) "." else "..", "bench/cloud_data.R"))

table_md <- function(data, caption, align = NULL) {
  knitr::kable(
    data,
    format = "pipe",
    caption = caption,
    align = align,
    row.names = FALSE
  )
}

# Show a file of the repository in a code block. Use in a chunk with `output: asis`.
show_file <- function(path, language, lines = TRUE) {
  text <- read_lines(file.path(root, path))[lines]
  cat(
    sprintf("```{.%s filename=\"%s\"}", language, path),
    text,
    "```",
    "",
    sep = "\n"
  )
}

# Charts ----
ink <- c(primary = "#191919", secondary = "#5f6368", grid = "#e4e4e4")
series <- c("#257de0", "#f47230", "#00b894")
theme_set(
  theme_minimal(base_size = 12) +
    theme(
      text = element_text(colour = ink[["primary"]]),
      axis.text = element_text(colour = ink[["primary"]]),
      axis.title = element_text(colour = ink[["secondary"]]),
      panel.grid.major = element_line(colour = ink[["grid"]], linewidth = 0.3),
      panel.grid.minor = element_blank(),
      legend.position = "top",
      legend.justification = "left",
      legend.title = element_blank()
    )
)
knitr::opts_chunk$set(dev = "svglite", fig.align = "left")
