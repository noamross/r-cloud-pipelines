# The parts of bench/wasm/speed/ that need no webR: the packages that a script names, the lines that say what did not
# run, and the answers of compare.R on made-up results. Run from bench/: Rscript tests/test_wasm_speed.R
source("platform_results.R")
source("wasm/speed/compare.R")

stopifnot(identical(wasm_verdict(c(2, 1.5, 1.4, 1, 0.7, 0.5, NA)),
  c("holds", "holds", "no gain", "no gain", "no gain", "the other way round", "could not be tried")))

timed <- function(task, method, seconds, n = 100, label = "speed", file = "a/results/x.csv") {
  data.frame(label = label, task = task, n = n, method = method, seconds = seconds, file = file, dir = "a")
}
webr <- rbind(timed("up", c("slow", "fast"), c(1, 0.1)), timed("down", c("slow", "fast"), c(0.1, 1)),
  timed("same", c("slow", "fast"), c(1, 1)), timed("gone", "slow", 1))
platforms <- do.call(rbind, lapply(c("one", "two"), \(l) do.call(rbind, lapply(c("up", "down", "same", "gone"), \(t)
  rbind(timed(t, c("slow", "fast"), c(3, 1), label = l), timed(t, c("slow", "fast"), c(100, 1), n = 1000, label = l))))))
swaps <- data.frame(section = "s", instead_of = "`slow`", use = c("`f`", "`f`", "`f`", "`pkg::fast(x)`"),
  file = "a/results/x.csv", task = c("up", "down", "same", "gone"), slow = "slow", fast = "fast")
s <- wasm_swaps(swaps, webr, platforms, data.frame(package = "pkg", webr_version = NA))
stopifnot(s$verdict == c("holds", "the other way round", "no gain", "could not be tried"),
  s$platforms[1:3] == 3, s$n[1:3] == 100, # the platforms at the size that webR ran
  s$why[4] == "pkg is not in webR's repository")

w <- wasm_winners(webr, platforms)
stopifnot(setequal(w$task, c("up", "down", "same")), w$loses[w$task == "down"] == 10, w$loses[w$task == "up"] == 1,
  wasm_exceptions(w)$task == "down")
b <- wasm_behind(webr, platforms) # "down": 10 times the fastest in webR, the fastest elsewhere
stopifnot(b$task == "down", b$method == "fast", b$behind == 10, b$fastest == "slow")
stopifnot(all.equal(sort(wasm_slowdown(webr, platforms[platforms$label == "one", ])), sort(c(mean(c(1/3, 0.1)), mean(c(1/30, 1)), mean(c(1/3, 1)), 1/3))))

# A method that fails is left out in webR only
source("_common.R")
stops <- \(expr) inherits(tryCatch(expr, error = identity), "error")
stopifnot(stops(failed_methods("t", c(m = "boom"), webr = FALSE)), !stops(suppressMessages(failed_methods("t", c(m = "boom"), webr = TRUE))),
  !stops(failed_methods("t", character(), webr = FALSE)),
  used_pkgs(c("stats", "no.such.pkg"), webr = FALSE) == c("stats", "no.such.pkg"), used_pkgs(c("stats", "no.such.pkg"), webr = TRUE) == "stats")
# and through bm() of the vectorize scripts
if (requireNamespace("bench", quietly = TRUE) && requireNamespace("rlang", quietly = TRUE)) {
  source("vectorize/_h.R")
  stopifnot(stops(bm("t", 1, tempfile(), "stats", a = 1, b = stop("boom"))))
}

node <- Sys.which("node")
if (nzchar(node)) {
  run <- \(...) processx::run(node, c("wasm/speed/run.mjs", ...))$stdout
  found <- strsplit(run("--packages", "vectorize/b3_elementwise.R"), "\n")[[1]]
  stopifnot(c("purrr", "collapse", "Rfast", "data.table", "bench") %in% found, !"base" %in% found)
  log <- tempfile()
  writeLines(c("MISSING|Rfast", "skipping oem: too big", "  task / m() failed: boom", "SCRIPT ERROR|broke", "ok 1"), log)
  rows <- strsplit(run("--not-run", log), "\n")[[1]]
  stopifnot(length(rows) == 4, "task / m()\tboom" %in% rows, "rest of the script\tbroke" %in% rows)
} else message("no node: the runner's search was not tested")
cat("ok\n")
