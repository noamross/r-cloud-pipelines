# Text that R writes into a page, in a form that Quarto 2 reads. For references/ and site/.
# A code span whose content is computed: Quarto 2 cannot read inline R inside a code span
code <- function(text) paste0("`", text, "`")
outside_code <- function(text, change) {
  spans <- gregexpr("`[^`]+`", text)
  regmatches(text, spans, invert = TRUE) <- lapply(regmatches(text, spans, invert = TRUE), change)
  text
}
# Text that is to be shown as it stands, such as a quotation: markup outside code spans gets a backslash
verbatim <- function(text) outside_code(text, \(part) gsub("([][\\\\_*{}$<>~^`@])", "\\\\\\1", part))
# Quotation marks stay straight, for text that holds code outside code spans: with curly ones it does not run
straight <- function(text) outside_code(text, \(part) gsub("'", "&#39;", gsub("\"", "&quot;", part)))
# A table with a caption, in a form that both versions of Quarto read
table_md <- function(data, caption, align = NULL) {
  table <- knitr::kable(data, format = "pipe", align = align, row.names = FALSE)
  knitr::asis_output(paste(c("", table, "", paste(":", caption), ""), collapse = "\n"))
}
