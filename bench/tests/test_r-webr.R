# Runs the code blocks of the pages of the skill r-webr that readers copy.
# Run from bench/: Rscript tests/test_r-webr.R   (prints "ok" or stops)
# The JavaScript blocks need webR: `npm ci` in templates/webr-function or check/wasm, and the network.
source("tests/_blocks.R")
template <- normalizePath("../templates/webr-function")
modules <- Filter(\(d) dir.exists(file.path(d, "webr")), c(file.path(template, "node_modules"), normalizePath("../check/wasm/node_modules", mustWork = FALSE)))
skipped <- character()
skip <- \(what) skipped <<- c(skipped, what)
has <- \(...) all(vapply(c(...), requireNamespace, NA, quietly = TRUE))
online <- !inherits(try(suppressWarnings(readLines("https://repo.r-wasm.org/bin/emscripten/contrib/4.6/PACKAGES", n = 1)), silent = TRUE), "try-error")
dir.create(work <- tempfile("webr"))
setwd(work)
run <- function(command, args) {
  out <- suppressWarnings(system2(command, args, stdout = TRUE, stderr = TRUE, timeout = 60))
  if (!is.null(attr(out, "status"))) stop(command, " failed:\n", paste(utils::tail(out, 15), collapse = "\n"))
  out
}
answer_code <- block("node-deno-bun", "answer <- function(file)")

if (has("data.table", "jsonlite")) {
  eval(parse(text = answer_code))
  writeLines('{"species": "Gentoo", "label": "x"}', "request.json")
  got <- jsonlite::fromJSON(answer("request.json"))
  stopifnot(got$n == 124, got$mass_g == 5076, got$label == "x")
} else skip("function")

if (has("targets")) {
  writeLines("list(targets::tar_target(x, 6 * 7))", "_targets.R")
  invisible(utils::capture.output(eval(parse(text = block("node-deno-bun", "tar_make(callr_function = NULL)"))), type = "message"))
  stopifnot(targets::tar_read(x) == 42)
} else skip("targets")

# The page asks the same repository as the template's build
address <- regmatches(b <- paste(block("packages-by-platform", "contrib/4.6"), collapse = "\n"), regexpr("https://[^\"]+", b))
stopifnot(any(grepl(address, readLines(file.path(template, "webr/build.mjs")), fixed = TRUE)))

if (online) {
  e <- new.env()
  out <- eval(parse(text = block("packages-by-platform", "contrib/4.6")), e)
  stopifnot(identical(eval(parse(text = block("packages-by-platform", "contrib/4.6"))[[2]], e), c(TRUE, FALSE)))
  repos <- options(repos = c(CRAN = "https://cloud.r-project.org"))
  install <- block("packages-by-platform", "lib <- tempfile()")
  invisible(utils::capture.output(eval(parse(text = install), new.env()), type = "message"))
  options(repos)
  if (nzchar(Sys.which("curl")) && .Platform$OS.type != "windows") {
    ask <- \(mark) run("sh", c("-c", shQuote(paste(block("packages-by-platform", mark, "sh"), collapse = "\n"))))
    stopifnot(identical(ask("Package: h3r"), "Package: h3r"), any(grepl(",webr,sf,", ask("packages.csv"), fixed = TRUE)))
    curl <- block("packages-by-platform", "api.anaconda.org", "sh")
    stopifnot(run("sh", c("-c", shQuote(paste(curl, collapse = "\n")))) == "200")
  } else skip("conda-forge query")
} else skip("package queries (offline)")

node <- Sys.which("node")
if (online && nzchar(node) && length(modules) && file.symlink(modules[[1]], "node_modules")) {
  flags <- c("--liftoff-only", "--no-wasm-tier-up", "--no-wasm-dynamic-tiering")
  writeLines(block("node-deno-bun", "data.table::as.data.table(mtcars)", "javascript"), "run.mjs")
  stopifnot("26.7 19.7 15.1" %in% run(node, c(flags, "run.mjs")))
  writeLines(block("packages-by-platform", "latLngToCell", "javascript"), "h3.mjs")
  stopifnot(any(grepl("872a1072dffffff", run(node, c(flags, "h3.mjs")))))
  if (nzchar(Sys.which("deno"))) {
    stopifnot("26.7 19.7 15.1" %in% run("deno", c("run", "-A", "--node-modules-dir=manual", paste0("--v8-flags=", paste(flags, collapse = ",")), "run.mjs")))
  } else skip("deno")
  # terra in webR, about 15 s more: without the option this raster is never written
  if (nzchar(Sys.getenv("WEBR_TERRA"))) {
  writeLines(c('import { WebR } from "webr";', 'const webR = new WebR({ interactive: false });', 'await webR.init();',
    'await webR.installPackages(["terra"], { quiet: true });', 'console.log(await webR.evalRString(`',
    '  library(terra); r <- rast(nrows = 600, ncols = 600, vals = 1:360000); f <- tempfile(fileext = ".tif")',
    block("node-deno-bun", "NUM_THREADS=1"), '  paste("cells", ncell(rast(f)))', '`));', 'await webR.close();'), "terra.mjs")
  stopifnot(any(grepl("cells 360000", run(node, c(flags, "terra.mjs")), fixed = TRUE)))
  } else skip("terra (WEBR_TERRA=1)")
  # The template with the page's function in place of its own
  if (identical(modules[[1]], file.path(template, "node_modules")) && nzchar(Sys.which("bash"))) {
    file.copy(setdiff(list.files(template, full.names = TRUE), modules), ".", recursive = TRUE)
    unlink("R/slope.R")
    writeLines(answer_code, "R/answer.R")
    # A file in data/ is read under /repo/data/, by the build and by the page's server code
    dir.create("data")
    writeLines("x\n1", "data/one.csv")
    writeLines('stopifnot(read.csv("/repo/data/one.csv")$x == 1)', "R/data.R")
    stopifnot(any(grepl('"n":124,"mass_g":5076', run("bash", "build.sh"), fixed = TRUE)))
    writeLines(block("node-deno-bun", "export async function callR", "javascript"), "call.mjs")
    writeLines(c('import { callR } from "./call.mjs";', 'console.error = () => {};',
      'for (const s of ["Gentoo", null, "Gentoo"]) {', '  const { status, body } = await callR(s && { species: s, label: "x" });',
      '  console.log(status, body.trim());', '}'), "ask.mjs")
    got <- run(node, "ask.mjs")
    stopifnot(grepl('^200 .*"n":124', got[[1]]), got[[2]] == "500 R failed", identical(got[[3]], got[[1]]))
  } else skip("template build")
} else skip("JavaScript blocks")

cat("ok", if (length(skipped)) paste("- skipped:", paste(skipped, collapse = ", ")), "\n")
