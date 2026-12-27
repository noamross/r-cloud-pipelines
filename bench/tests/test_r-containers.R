# The code blocks of the pages of the skill r-containers, and what they say about the templates and the
# measured errors. Without Docker: images and containers were tried by hand, as the pages say.
# Run from bench/: Rscript tests/test_r-containers.R
source("tests/_blocks.R")
app <- "../templates/app"
read <- \(...) readLines(file.path(...), encoding = "UTF-8")
pages <- c("container-images", "container-web-apps", "container-jobs")

# Without a chunk of R, a page is copied with its inline code
for (page in Sys.glob("../skills/r-containers/references/*.md")) stopifnot(!grepl("`r ", read(page), fixed = TRUE))

# Shell blocks are valid shell
for (page in pages) {
  l <- .pages[[page]]
  for (i in grep("^```sh", l)) {
    end <- i + which(l[-seq_len(i)] == "```")[1]
    stopifnot(system2("bash", "-n", input = l[(i + 1):(end - 1)]) == 0)
  }
}

# What the walkthrough says to change is in the template
for (file in c("api.R", "app.R")) stopifnot(any(grepl("flipper_slope", read(app, file))))
stopifnot(any(grepl('"grams_per_mm":', read(app, "test.sh"), fixed = TRUE)), any(grepl('"species":"Adelie"', read(app, "test.sh"), fixed = TRUE)))
if (requireNamespace("broom", quietly = TRUE)) {
  e <- new.env()
  eval(parse(text = block("container-web-apps", "mass_model <- function")), e)
  eval(parse(text = block("container-web-apps", "describe <- function")), e)
  stopifnot(grepl("^slope [0-9.]+, from [0-9.]+ to [0-9.]+$", e$describe(e$mass_model("Gentoo"))))
} else message("skipping the example function: broom is missing")
invisible(parse(text = block("container-jobs", "start_lambda")))

# The refresh script keeps the old file after a bad download, and replaces it after a good one
d <- tempfile()
dir.create(file.path(d, "data"), recursive = TRUE)
writeLines(block("container-jobs", "SOURCE_URL"), file.path(d, "refresh.R"))
writeLines(c("state", "A", "B"), file.path(d, "data", "stations.csv"))
refresh <- \(rows) {
  writeLines(c("state", rows), file.path(d, "new"))
  old <- setwd(d)
  on.exit(setwd(old))
  system2(file.path(R.home("bin"), "Rscript"), "refresh.R", stdout = FALSE, stderr = FALSE,
    env = paste0("SOURCE_URL=file://", normalizePath("new", "/")))
}
stopifnot(refresh(character()) != 0, identical(read(d, "data", "stations.csv"), c("state", "A", "B")))
stopifnot(refresh(c("C", "D")) == 0, identical(read(d, "data", "stations.csv"), c("state", "C", "D")))
stopifnot(identical(list.files(file.path(d, "data")), "stations.csv"))

# The platforms and COPY lines for an existing app fit the template
platforms <- grep("^platforms", read(app, "rproj.toml"), value = TRUE)
stopifnot(identical(block("container-web-apps", "platforms = ", "toml")[2], platforms))

# The Dockerfiles of the pages are the template's: the same build stage, nothing that it does not have
template <- grep("^\\s*(#|$)", read(app, "Dockerfile"), value = TRUE, invert = TRUE)
stopifnot(identical(grep("^$", block("container-images", "ENTRYPOINT", "dockerfile"), value = TRUE, invert = TRUE), template))
lambda <- block("container-jobs", "lambda.R\"]", "dockerfile")
stage <- \(x) x[seq_len(grep("^FROM", x)[2] - 1)]
stopifnot(identical(grep("^$", stage(lambda), value = TRUE, invert = TRUE), stage(template)))
stopifnot(setequal(setdiff(grep("^$", lambda, value = TRUE, invert = TRUE), template), c(
  "RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \\", "COPY .Renviron lambda.R ./",
  "ENTRYPOINT [\"/app/.rvenv/bin/Rscript\", \"lambda.R\"]")))

# Both templates install the packages before they copy the code
for (file in c("../templates/app/Dockerfile", "../templates/pipeline/Dockerfile")) {
  l <- read(file)
  stopifnot(grep("^RUN bash setup.sh", l)[1] < min(grep("^COPY (\\. |R |\\.Renviron)", l)))
}

# The stand-in for Lambda's runtime API hands out one event and prints the answer
if (nzchar(Sys.which("node")) && nzchar(Sys.which("curl"))) {
  js <- tempfile(fileext = ".mjs")
  out <- tempfile()
  writeLines(block("container-jobs", "createServer", "js"), js)
  system2("node", js, stdout = out, wait = FALSE)
  api <- "http://127.0.0.1:19001/2018-06-01/runtime/invocation"
  event <- system2("curl", c("-s", "--retry", "20", "--retry-connrefused", "--retry-delay", "1", paste0(api, "/next")), stdout = TRUE)
  invisible(system2("curl", c("-s", "-d", "done", paste0(api, "/1/response")), stdout = TRUE))
  Sys.sleep(0.5)
  stopifnot(grepl("Gentoo", event), any(grepl("/1/response done", read(out), fixed = TRUE)))
} else message("skipping the stand-in for Lambda: node or curl is missing")

# Error texts of known-failures that were measured by the runs of this repository are in their results
page <- paste(.pages[["known-failures"]], collapse = "\n")
results <- paste(c(
  read.csv("environments/results/capabilities.csv")$detail, read.csv("packages/results/packages.csv")$error,
  read.csv("environments/results/environments.csv")$note
), collapse = "\n")
for (text in c(
  "Failed to save workbook", "CONNECT tunnel failed, response 403", "trying to use CRAN without setting a mirror",
  "Failed to download extension", "Could not find tools necessary to compile a package",
  "This version of R is not set up to install source packages", "Cannot find R executable at", "Out of memory",
  "function is unsupported under Emscripten", "quarto is not on PATH", "evaluation nested too deeply: infinite recursion",
  "resolved is not a function", "coordinate transformation failed", "NonconformingDrawingPrimitiveDefinition",
  "cannot open this file as a SpatRaster"
)) stopifnot("in the page" = grepl(text, page, fixed = TRUE), "in the results" = grepl(text, gsub("‘|’", "'", results), fixed = TRUE))
cat("ok\n")
