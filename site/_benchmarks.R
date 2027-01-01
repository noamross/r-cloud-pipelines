# Readers for the bench-results branch checkout (BENCH_RESULTS), shared by the site pages.
library(ggplot2)
.root <- Find(\(dir) file.exists(file.path(dir, "bench/platform_results.R")), c(".", "..", "../.."))
source(file.path(.root, "bench/platform_results.R"))
source(file.path(.root, "bench/markdown.R"))
.table <- \(file) utils::read.csv(file.path(.root, "site", file), stringsAsFactors = FALSE)

br <- Sys.getenv("BENCH_RESULTS")
if (!nzchar(br) || !file.exists(file.path(br, "index.csv"))) {
  stop("set BENCH_RESULTS to a checkout of the bench-results branch", call. = FALSE)
}
index <- utils::read.csv(file.path(br, "index.csv"), stringsAsFactors = FALSE)
labels <- sort(list.dirs(file.path(br, "latest"), recursive = FALSE, full.names = FALSE))
latest_run <- function(label) {
  rows <- index[index$label == label & index$scope == "full", ]
  rows[order(rows$run, decreasing = TRUE)[1], ]
}
src <- local({
  runs <- do.call(rbind, lapply(labels, latest_run))
  sprintf(
    "Source: bench-results branch, latest/ (runs %s; commits %s).",
    paste(unique(runs$date), collapse = ", "),
    paste(unique(substr(runs$sha, 1, 7)), collapse = ", ")
  )
})

read_runlog <- function(dir, label) {
  f <- file.path(dir, "ci", "run_log.csv")
  if (!file.exists(f)) return(NULL)
  d <- utils::read.csv(f, stringsAsFactors = FALSE)
  d$label <- label
  d
}
status_name <- function(status, killed) {
  killed[is.na(killed)] <- ""
  ifelse(status == 0, "ok",
    ifelse(status == -1, "skipped",
      ifelse(killed == "memory", "killed: memory",
        ifelse(killed == "timeout", "killed: timeout", "failed"))))
}

# Results of every platform (platform_results.R), with the operating system for the colours
read_results <- function(stopped = FALSE) {
  d <- platform_results(file.path(br, "latest"), labels, stopped)
  d$os <- os_family(d$label)
  d
}

diff_note <- "† This method's output was not identical to the reference method's on at least one platform (for example different attributes, ordering, type or rounding), so check what differs before you use it as a replacement. Model fits count as identical when they agree within the tolerance given with each benchmark."

os_family <- function(label) {
  factor(ifelse(grepl("^macos", label), "macOS", ifelse(grepl("^windows", label), "Windows", "Linux")),
         levels = c("Linux", "macOS", "Windows"))
}
os_cols <- c(Linux = "#257de0", macOS = "#f47230", Windows = "#00b894")

topics <- .table("benchmarks/topics.csv")
# Descriptions of each results file; files without a row fall back to their name.
file_info <- function(file) {
  d <- .table("benchmarks/files.csv")
  hit <- d[d$file == file, ]
  if (nrow(hit) == 1) return(as.list(hit))
  list(file = file, title = sub("\\.csv$", "", basename(file)), compares = "", read_as = "", reference = "", by_platform = FALSE)
}
# A table whose cells hold Markdown. Names of methods and tasks are often code, so their quotation marks stay straight.
md_table <- function(d, ..., caption = NULL) {
  d[] <- lapply(d, \(column) if (is.character(column)) straight(column) else column)
  if (length(caption)) table_md(d, caption, ...) else knitr::kable(d, format = "pipe", row.names = FALSE, ...)
}
repo_url <- "https://github.com/noamross/r-cloud-pipelines"
# Links to the benchmark scripts' folder and to a results file as stored for one platform.
scripts_link <- function(file) sprintf("[`bench/%s/`](%s/tree/main/bench/%s)", sub("/.*", "", file), repo_url, sub("/.*", "", file))
results_link <- function(file, label) sprintf("[`%s`](%s/blob/bench-results/latest/%s/%s)", file, repo_url, label, file)
ref_link <- function(ref) {
  if (is.na(ref) || !nzchar(ref)) return("")
  if (startsWith(ref, "guide-")) return(local({ g <- .table("faster/guides.csv"); sprintf("[%s](/faster/%s.qmd)", g$title[g$file == ref], sub("guide-", "", ref)) }))
  sprintf("[%s](%s/blob/main/skills/targets-performance/references/%s.md)", ref, repo_url, ref)
}

fmt_x <- function(r) ifelse(is.na(r), "not measured", ifelse(r < 0.095, paste0(signif(r, 1), "x"), ifelse(r < 9.95, sprintf("%.1fx", r), paste0(format(round(r), big.mark = ",", trim = TRUE), "x"))))
fmt_n <- function(n) ifelse(n == 0, "", format(n, big.mark = ",", scientific = FALSE, trim = TRUE))
fmt_s <- function(s) ifelse(s < 1, sprintf("%.0f ms", s * 1e3), sprintf("%.1f s", s))

# files.csv marks files whose methods are tied to the platform (by_platform):
# the comparison is then between platforms in seconds, not between methods.
by_platform <- function(file) isTRUE(as.logical(file_info(file)$by_platform))

# Per task and method: median ratio across platforms and how often it was fastest.
method_stats <- function(d) {
  a <- stats::aggregate(ratio ~ task + method, d, stats::median)
  w <- stats::aggregate(cbind(wins = ratio == 1) ~ task + method, d, sum)
  merge(a, w)
}

# How far the slowest method of each task is behind the fastest, the largest gap first. Not for files
# that compare platforms, nor for tasks with one method. Two ways to store a plot are left out, because they do another
# job than the rest: one saves only the data of the plot, the other draws a picture.
method_gaps <- function(d) {
  other_job <- grepl("^(plot_data_only_drawn_later|png_file)\\b", d$method)
  # only right fits and solutions count: the others did not do the job
  other_job <- other_job | (d$dir == "optimize" & grepl(DIFF_MARK, d$method, fixed = TRUE))
  several <- d[!d$file %in% Filter(by_platform, unique(d$file)) & !other_job, ]
  stats <- do.call(rbind, lapply(split(several, several$file), \(f) cbind(file = f$file[1], method_stats(f))))
  gaps <- do.call(rbind, lapply(split(stats, paste(stats$file, stats$task)), function(s) {
    s <- s[order(s$ratio, -s$wins), ]
    data.frame(dir = sub("/.*", "", s$file[1]), task = s$task[1], fastest = s$method[1], slowest = s$method[nrow(s)], gap = s$ratio[nrow(s)])
  }))
  gaps <- gaps[gaps$fastest != gaps$slowest, ]
  gaps[order(-gaps$gap), ]
}

# One row per task: which method is fastest, on how many platforms, and how far behind the rest are.
summary_table <- function(d) {
  st <- method_stats(d)
  tasks <- unique(d$task)
  out <- lapply(tasks, function(t) {
    s <- st[st$task == t, ]; s <- s[order(s$ratio, -s$wins), ]
    np <- length(unique(d$label[d$task == t]))
    data.frame(
      Task = t, n = { nn <- range(d$n[d$task == t]); if (nn[1] == nn[2]) fmt_n(nn[2]) else paste(fmt_n(nn[1]), "to", fmt_n(nn[2])) },
      Fastest = sprintf("%s (fastest on %d of %d)", s$method[1], s$wins[1], np),
      `Next` = if (nrow(s) > 1) sprintf("%s, %s", s$method[2], fmt_x(s$ratio[2])) else "",
      Slowest = if (nrow(s) > 2) sprintf("%s, %s", s$method[nrow(s)], fmt_x(s$ratio[nrow(s)])) else "",
      check.names = FALSE)
  })
  do.call(rbind, out)
}
platform_table <- function(d) {
  out <- lapply(unique(d$task), function(t) {
    s <- d[d$task == t, ]; s <- s[order(s$seconds), ]; who <- ifelse(s$method == "(unnamed)", s$label, paste0(s$label, " (", s$method, ")"))
    data.frame(Task = t, n = fmt_n(max(s$n)),
      Fastest = sprintf("%s, %s", who[1], fmt_s(s$seconds[1])),
      Slowest = sprintf("%s, %s (%s)", who[nrow(s)], fmt_s(s$seconds[nrow(s)]), fmt_x(s$seconds[nrow(s)] / s$seconds[1])),
      check.names = FALSE)
  })
  do.call(rbind, out)
}

# "  (n = ...)" per row of d: the size each task ran at, or the range when
# memory-limited platforms ran a smaller size than the others. Nothing when the task's name says it.
n_label <- function(d) {
  lo <- stats::ave(d$n, d$task, FUN = min); hi <- stats::ave(d$n, d$task, FUN = max)
  named <- lo == hi & mapply(grepl, sprintf("(^|[^0-9,])%s([^0-9,]|$)", fmt_n(hi)), d$task)
  ifelse(hi == 0 | named, "", ifelse(lo == hi, paste0("  (n\u00a0=\u00a0", fmt_n(hi), ")"),
                             paste0("  (n\u00a0=\u00a0", fmt_n(lo), " to ", fmt_n(hi), ", by platform)")))
}
PANEL_WIDTH <- c(75, 31) # characters per line of a panel title, with one panel or two side by side; longer lines do not fit
wrap <- function(x, width) vapply(x, \(s) paste(strwrap(s, width), collapse = "\n"), "")
theme_site <- function() {
  theme_minimal(base_size = 10) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
          panel.grid.major.x = element_line(colour = "#e6e6e6", linewidth = 0.3),
          strip.text = element_text(face = "bold", hjust = 0, size = 9.5), strip.clip = "off",
          axis.text.y = element_text(colour = "#191919", lineheight = 0.85), axis.title = element_text(colour = "#666666", size = 9),
          legend.position = "top", legend.justification = "left", plot.title.position = "plot")
}

# Panels stand side by side if the names beside them are short enough to leave room for the dots.
panel_columns <- \(d) if (max(nchar(unlist(strsplit(wrap(unique(d$method), 42), "\n")))) > 26) 1 else 2

# Dot plot for some tasks of one results file: one row per method (fastest at
# the top), one dot per platform, a black bar at the median across platforms.
plot_methods <- function(d) {
  st <- method_stats(d); ncol <- panel_columns(d)
  d <- merge(d, stats::setNames(st[, c("task", "method", "ratio")], c("task", "method", "med")))
  d$panel <- wrap(paste0(d$task, n_label(d)), PANEL_WIDTH[ncol])
  d$row <- paste0(d$panel, "\r", wrap(d$method, 42), "   ", fmt_x(d$med))
  d$row <- stats::reorder(d$row, -d$med)
  med <- unique(d[, c("panel", "row", "med")])
  top <- max(d$ratio)
  ggplot(d, aes(ratio, row)) +
    geom_point(aes(fill = os), shape = 21, size = 2.3, colour = "white", stroke = 0.4, alpha = 0.9) +
    geom_point(data = med, aes(med, row), shape = "|", size = 4.5, colour = "#191919") +
    scale_fill_manual(values = os_cols, drop = FALSE, name = "One dot per platform:") +
    scale_x_log10(labels = \(x) paste0(format(x, big.mark = ",", scientific = FALSE, drop0trailing = TRUE, trim = TRUE), "x"),
                  limits = c(1, max(2, top)), expand = expansion(mult = c(0.03, 0.06))) +
    scale_y_discrete(labels = \(x) sub("^[^\r]*\r", "", x)) +
    facet_wrap(~panel, ncol = ncol, scales = "free_y", space = if (ncol == 1) "free_y" else "fixed") +
    labs(x = "Time relative to the fastest method on the same platform (1x = fastest; log scale)", y = NULL) +
    guides(fill = guide_legend(override.aes = list(size = 3))) +
    theme_site()
}
plot_height <- function(d, ncol = panel_columns(d)) {
  per <- tapply(paste(d$method), d$task, \(m) sum(lengths(strsplit(wrap(unique(m), 42), "\n"))))
  rows <- ceiling(length(per) / ncol)
  title <- max(lengths(strsplit(wrap(unique(paste0(d$task, n_label(d))), PANEL_WIDTH[ncol]), "\n")))
  1.3 + rows * (0.45 + 0.16 * title) + 0.19 * (if (ncol == 1) sum(per) else rows * max(per))
}

# One method per platform: seconds per platform, one panel per task.
plot_platforms <- function(d) {
  d$panel <- wrap(paste0(d$task, n_label(d)), PANEL_WIDTH[2])
  d$label <- ifelse(d$method == "(unnamed)", d$label, paste0(d$label, " (", d$method, ")"))
  d$label <- factor(d$label, levels = rev(sort(unique(d$label))))
  ggplot(d, aes(seconds, label)) +
    geom_segment(aes(x = 0, xend = seconds, yend = label, colour = os), linewidth = 0.5) +
    geom_point(aes(fill = os), shape = 21, size = 2.5, colour = "white", stroke = 0.4) +
    geom_text(aes(label = fmt_s(seconds)), hjust = -0.25, size = 2.8, colour = "#191919") +
    scale_fill_manual(values = os_cols, drop = FALSE, name = NULL) +
    scale_colour_manual(values = os_cols, drop = FALSE, guide = "none") +
    scale_x_continuous(expand = expansion(mult = c(0, 0.25))) +
    facet_wrap(~panel, ncol = 2, scales = "free_x") +
    labs(x = "Seconds (lower is faster)", y = NULL) +
    theme_site()
}
