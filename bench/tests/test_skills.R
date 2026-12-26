# Rules that every skill keeps: header, sections, pages that exist, copies that are up to date.
# Run from bench/: Rscript tests/test_skills.R   (prints "ok" or stops; without Quarto 2 the pages are not rendered again)
setwd("..")
# Shared pages that are not written yet. Delete this line and its use when all are there.
planned <- paste0(c("setting-up-r", "choosing-where-to-run", "known-failures", "packages-by-platform", "keeping-results", "tarchive-and-crew-gha"), ".md")
problems <- character()
problem <- \(...) problems <<- c(problems, paste0(...))
for (skill in list.files("skills")) {
  file <- file.path("skills", skill, "SKILL.md")
  text <- readLines(file, encoding = "UTF-8")
  head <- rmarkdown::yaml_front_matter(file)
  if (length(extra <- setdiff(names(head), c("name", "description", "argument-hint")))) problem(skill, ": unknown fields in the header: ", toString(extra))
  if (!identical(head$name, skill)) problem(skill, ": the name is not that of the folder")
  size <- nchar(head$description)
  if (size > 1024) problem(skill, ": the description has ", size, " characters, 1024 are allowed")
  if (!grepl("Use when", head$description) || !grepl("Keywords: .+\\.$", head$description)) problem(skill, ": the description needs \"Use when\" and ends with \"Keywords: ... .\"")
  sections <- sub("^## ", "", grep("^## ", text, value = TRUE))
  if (sections[1] != "Environment" || utils::tail(sections, 1) != "Keeping this skill current") problem(skill, ": the first section is Environment, the last one Keeping this skill current")
  for (needed in setdiff(c("Guardrails", "Subagents"), sections)) problem(skill, ": no section ", needed)
  if (length(text) > 250) problem(skill, ": SKILL.md has ", length(text), " lines, move detail into references/")
  # Every page is named in SKILL.md, so that an agent finds it, and every page that is named anywhere exists
  pages <- list.files(file.path("skills", skill, "references"))
  for (page in pages[!vapply(pages, \(p) any(grepl(p, text, fixed = TRUE)), NA)]) problem(skill, ": SKILL.md does not name references/", page)
  docs <- c(file, file.path("skills", skill, "references", pages))
  for (doc in docs) {
    lines <- readLines(doc, encoding = "UTF-8")
    named <- unlist(regmatches(lines, gregexpr("`(references/)?[a-z0-9-]+\\.md`", lines)))
    named <- setdiff(gsub("`|references/", "", named), c("news.md", "readme.md", pages, planned))
    for (page in named) problem(doc, ": there is no page ", page, " in this skill")
    if (any(grepl("](../", lines, fixed = TRUE))) problem(doc, ": a link leads out of the folder of the skill")
  }
}
# A page that several skills ship is the same in all of them
copies <- split(Sys.glob("skills/*/references/*.md"), basename(Sys.glob("skills/*/references/*.md")))
for (page in names(copies)) if (length(unique(tools::md5sum(copies[[page]]))) > 1) problem(page, " differs between ", toString(dirname(dirname(copies[[page]]))))
if (nzchar(Sys.which("q2"))) {
  out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c("references/render.R", "check"), stdout = TRUE, stderr = TRUE,
    env = c("R_LIBS_USER=", "R_LIBS_SITE=")))
  if (!is.null(attr(out, "status"))) problem(paste(utils::tail(out, 12), collapse = "\n"))
} else message("skipping: Quarto 2 (q2) is missing, so the pages are not compared with their sources")
if (length(problems)) stop(length(problems), " problems:\n", paste(problems, collapse = "\n"), call. = FALSE)
cat("ok,", length(list.files("skills")), "skills\n")
