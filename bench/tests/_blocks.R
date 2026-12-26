# Code blocks of the pages in references/ and of the skills, for tests that run what readers copy.
# source("tests/_blocks.R") from bench/
.pages <- c(Sys.glob("../references/*.qmd"), Sys.glob("../skills/*/SKILL.md"))
names(.pages) <- ifelse(basename(.pages) == "SKILL.md", basename(dirname(.pages)), sub("\\.qmd$", "", basename(.pages)))
.pages <- lapply(.pages, readLines, encoding = "UTF-8")
# The one block of `page` (its name, or that of a skill for its SKILL.md) in `language` that contains `mark`
block <- function(page, mark, language = "r") {
  l <- .pages[[page]]; open <- grep(sprintf("^\\s*```\\{?\\.?%s\\b", language), l)
  open <- open[!grepl("```{r", l[open], fixed = TRUE)] # a chunk that computes the page
  b <- lapply(open, \(i) { end <- i + which(grepl("^\\s*```\\s*$", l[(i + 1):length(l)]))[1]; l[(i + 1):(end - 1)] })
  hit <- Filter(\(x) any(grepl(mark, x, fixed = TRUE)), b)
  if (length(hit) != 1) stop(length(hit), " blocks of ", language, " in ", page, " contain: ", mark, call. = FALSE)
  indent <- min(nchar(sub("\\S.*", "", hit[[1]][nzchar(hit[[1]])])))
  substring(hit[[1]], indent + 1)
}
