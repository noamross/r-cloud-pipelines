# Renders the reference pages of the skills. The header of each page names the skills that ship it,
# `skills: [r-fast-gha, r-containers]`, and each of these gets a copy in its folder references/.
# From the root of the repository:
#   Rscript references/render.R                 all pages; also removes copies that no page asks for
#   Rscript references/render.R memory models   only these pages
#   Rscript references/render.R check           changes nothing, fails if a copy is out of date
# Needs Quarto 2 (q2) and Pandoc 3.13 or newer. QUARTO=quarto renders with Quarto 1, to compare the two.
stopifnot("run this from the root of the repository" = file.exists("references/render.R"))
args <- commandArgs(trailingOnly = TRUE)
check <- "check" %in% args
asked <- setdiff(args, "check")
quarto <- Sys.getenv("QUARTO", "q2")

source_of <- \(page) file.path("references", paste0(page, ".qmd"))
pages <- sub("\\.qmd$", "", list.files("references", "\\.qmd$"))
unknown <- setdiff(asked, pages)
if (length(unknown)) stop("no such page: ", toString(unknown), call. = FALSE)
skills <- lapply(stats::setNames(nm = pages), \(page) rmarkdown::yaml_front_matter(source_of(page))$skills)
# Not written yet. Delete this line and its two uses when all are there.
planned <- c("targets-cloud-cas", "r-fast-gha", "r-targets-gha", "r-cloud-agents", "r-containers", "r-webr")
for (page in pages) {
  missing <- skills[[page]][!file.exists(file.path("skills", skills[[page]], "SKILL.md"))]
  skills[[page]] <- setdiff(skills[[page]], intersect(missing, planned))
  missing <- setdiff(missing, planned)
  if (!length(skills[[page]])) stop(source_of(page), " does not name its skills in the header", call. = FALSE)
  if (length(missing)) stop(source_of(page), " names a skill that does not exist: ", toString(missing), call. = FALSE)
}

run <- function(command, args) {
  out <- suppressWarnings(system2(command, args, stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(out, "status"))) {
    stop(command, " failed:\n", paste(utils::tail(out, 40), collapse = "\n"), call. = FALSE)
  }
  out
}
unlink("references/_output", recursive = TRUE)
invisible(run(quarto, c("render", if (length(asked)) source_of(asked) else "references", if (quarto == "q2") "--strict")))

# A second pass through Pandoc keeps each paragraph on one line and quotes straight, which Quarto 2 has no setting for.
# So a phrase can be searched for, and a changed number changes one line. Pandoc 3.15 drops the backslash of a pipe in
# the code of a table cell, and the row falls apart: a mark stands in for it. After "e.g." it writes a hard space.
one_line_paragraphs <- function(file) {
  mark <- "\u2063"
  writeLines(gsub("\\|", mark, readLines(file, encoding = "UTF-8"), fixed = TRUE), file, useBytes = TRUE)
  text <- enc2utf8(run("pandoc", c("--from=gfm-autolink_bare_uris", "--to=gfm+smart", "--wrap=none", file)))
  gsub("\u00a0", " ", gsub(mark, "\\|", text, fixed = TRUE), fixed = TRUE)
}

stale <- character()
for (page in if (length(asked)) asked else pages) {
  text <- one_line_paragraphs(file.path("references/_output", paste0(page, ".md")))
  for (copy in file.path("skills", skills[[page]], "references", paste0(page, ".md"))) {
    if (file.exists(copy) && identical(readLines(copy, encoding = "UTF-8"), text)) next
    stale <- c(stale, copy)
    if (check) next
    dir.create(dirname(copy), showWarnings = FALSE)
    writeLines(text, copy, useBytes = TRUE)
  }
}
if (!length(asked)) {
  wanted <- unlist(lapply(pages, \(page) file.path("skills", skills[[page]], "references", paste0(page, ".md"))))
  extra <- setdiff(Sys.glob("skills/*/references/*"), wanted)
  if (!check) unlink(extra)
  stale <- c(stale, extra)
}
if (check && length(stale)) stop("out of date, run Rscript references/render.R:\n", paste(stale, collapse = "\n"), call. = FALSE)
cat("references:", length(if (length(asked)) asked else pages), "pages,", length(stale), "copies changed\n")
