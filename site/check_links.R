# Checks the links of the rendered website: to its own pages and headings, and to files of this repository on GitHub.
# Other websites are not opened. From the root of the repository, after `Rscript site/render.R` for all pages:
#   Rscript site/check_links.R [folder]
site <- c(commandArgs(trailingOnly = TRUE), "site/_site")[1]
stopifnot("render the site first" = file.exists(file.path(site, "index.html")))
pages <- list.files(site, "\\.html$", recursive = TRUE)
html <- vapply(file.path(site, pages), \(f) paste(readLines(f, encoding = "UTF-8", warn = FALSE), collapse = "\n"), "")
names(html) <- pages
all_of <- function(pattern, text) unique(regmatches(text, gregexpr(pattern, text, perl = TRUE))[[1]])
headings <- lapply(html, \(text) all_of("(?<=\\sid=\")[^\"]+", text))

# "github/../faster/index.html" -> "faster/index.html"
simplify <- function(path) {
  while (grepl("[^/]+/\\.\\./", path)) path <- sub("[^/]+/\\.\\./", "", path)
  gsub("(^|/)\\./", "\\1", path)
}
check <- function(page) {
  links <- gsub("&amp;", "&", all_of("(?<=\\shref=\")[^\"]+", html[[page]]), fixed = TRUE)
  own <- grep("^([a-z][a-z+.-]*:|//|#$)", links, value = TRUE, invert = TRUE)
  path <- sub("[?#].*", "", own)
  target <- ifelse(path == "", page, vapply(file.path(dirname(page), path), simplify, ""))
  target <- sub("/$", "/index.html", target)
  heading <- ifelse(grepl("#", own), sub("^[^#]*#", "", own), "")
  no_page <- !file.exists(file.path(site, target))
  no_heading <- !no_page & nzchar(heading) & target %in% pages &
    !mapply(\(h, t) utils::URLdecode(h) %in% headings[[t]], heading, target)
  # Also in code blocks, where readers copy addresses. "$" is a variable of a shell script.
  ours <- all_of("https://(github\\.com/noamross/r-cloud-pipelines/(blob|tree)|raw\\.githubusercontent\\.com/noamross/r-cloud-pipelines)/main/[^\\s\"'<>#?&$]+(?![^\\s\"'<>#?&]*\\$)", html[[page]])
  file <- sub("^https://.*?/main/", "", ours, perl = TRUE)
  c(sprintf("no page: %s", own[no_page]), sprintf("no heading: %s", own[no_heading]), sprintf("not in the repository: %s", file[!file.exists(file)]))
}
broken <- Filter(length, sapply(pages, check, simplify = FALSE))
for (page in names(broken)) cat(page, paste0("  ", broken[[page]]), sep = "\n")
if (length(broken)) stop(sum(lengths(broken)), " broken links", call. = FALSE)
cat("The links of", length(pages), "pages are fine\n")
