# Do the methods that win on Linux, macOS and Windows also win in webR? Reads bench/wasm/results/speed/ (run.mjs)
# and the results of the platforms in bench/ci-results/. Each task is compared at the largest size that webR ran,
# with the platforms at the same size. Base R only; needs bench/platform_results.R sourced first.
#   x <- wasm_speed("<path of bench/>")

# One of the answers, from the time of the slow way divided by that of the fast way in webR
wasm_verdict <- function(ratio) {
  ifelse(is.na(ratio), "could not be tried", ifelse(ratio >= 1.5, "holds", ifelse(ratio > 1 / 1.5, "no gain", "the other way round")))
}

# Methods that use 4 threads by their name, and methods that give another result, are no candidates for "the winner"
WASM_NOT_COMPARED <- "_t4|_4threads|NOT_dropin|unsafe|SORTED"

# For each row of swaps.csv: the ratio slow/fast in webR, the median ratio over the platforms at the same size, and
# the answer. `why` says what was missing.
wasm_swaps <- function(swaps, webr, platforms, versions = data.frame(package = character(), webr_version = character())) {
  missing <- versions$package[is.na(versions$webr_version) | versions$webr_version == ""]
  rows <- lapply(seq_len(nrow(swaps)), function(i) {
    s <- swaps[i, ]
    pick <- \(d) d[d$file == s$file & d$task == s$task & d$method %in% c(s$slow, s$fast), ]
    ratio_at <- function(d, n) {
      d <- d[d$n == n, ]
      d$seconds[d$method == s$slow][1] / d$seconds[d$method == s$fast][1]
    }
    w <- pick(webr)
    both <- intersect(w$n[w$method == s$slow], w$n[w$method == s$fast])
    n <- if (length(both)) max(both) else NA
    here <- if (is.na(n)) NA_real_ else ratio_at(w, n)
    p <- pick(platforms)
    at <- if (!is.na(n)) n else if (nrow(p)) max(p$n) else NA
    there <- vapply(split(p, p$label), \(d) ratio_at(d, at), 0)
    gone <- Filter(\(m) grepl(paste0("(^|[^A-Za-z.])", gsub(".", "\\.", m, fixed = TRUE), "($|[^A-Za-z.])"), paste(s$instead_of, s$use)), missing)
    why <- if (!is.na(here)) "" else if (length(gone)) paste(paste(gone, collapse = ", "), "is not in webR's repository") else "not run in webR"
    data.frame(s[c("section", "instead_of", "use", "file", "task", "slow", "fast")], n = at, webr = here,
      platforms = stats::median(there, na.rm = TRUE), verdict = wasm_verdict(here), why = why)
  })
  do.call(rbind, rows)
}

# For every task that webR ran: the method that wins on the platforms at the same size, the one that wins in webR,
# and how much the first loses there. `loses` is NA when webR did not run it.
wasm_winners <- function(webr, platforms) {
  w <- webr[!grepl(WASM_NOT_COMPARED, webr$method) & webr$dir != "blas", ]
  w <- w[w$n == stats::ave(w$n, w$file, w$task, FUN = max), ]
  key <- \(d) paste(d$file, d$task, d$n)
  p <- platforms[key(platforms) %in% key(w) & !grepl(WASM_NOT_COMPARED, platforms$method), ]
  rows <- lapply(split(p, key(p)), function(d) {
    if (length(unique(d$label)) < 2) return(NULL)
    d$ratio <- d$seconds / stats::ave(d$seconds, d$label, FUN = min)
    score <- tapply(d$ratio, d$method, stats::median)
    # A method that only some platforms ran must not win for that reason
    ran <- tapply(d$label, d$method, \(l) length(unique(l)))
    score <- score[ran >= max(ran) / 2]
    elsewhere <- names(which.min(score))
    here <- w[key(w) == key(d)[1], ]
    if (nrow(here) < 2) return(NULL)
    i <- which.min(here$seconds)
    t <- here$seconds[match(elsewhere, here$method)]
    data.frame(file = d$file[1], task = d$task[1], n = d$n[1], elsewhere = elsewhere, webr = here$method[i],
      elsewhere_s = t, webr_s = here$seconds[i], loses = t / here$seconds[i])
  })
  do.call(rbind, rows)
}

# The winners elsewhere that are more than 1.5 times and more than 50 ms behind in webR
wasm_exceptions <- function(winners) {
  ex <- winners[!is.na(winners$loses) & winners$loses > 1.5 & winners$elsewhere_s - winners$webr_s > 0.05, ]
  ex[order(-ex$loses), ]
}

# webR against one platform for the same method: one ratio of times for each task, the median over its methods
wasm_slowdown <- function(webr, reference) {
  key <- \(d) paste(d$file, d$task, d$n, d$method)
  w <- webr[!grepl("thread", webr$method) | grepl("\\b1 thread", webr$method), ]
  i <- match(key(w), key(reference))
  w$r <- w$seconds / reference$seconds[i]
  w <- w[!is.na(w$r) & w$dir != "blas", ]
  as.vector(tapply(w$r, paste(w$file, w$task), stats::median))
}

# Everything the page shows
wasm_speed <- function(bench) {
  res <- file.path(bench, "wasm/results/speed")
  read <- \(f) utils::read.csv(file.path(res, f), stringsAsFactors = FALSE)
  unmarked <- \(d) { d$method <- sub(DIFF_MARK, "", d$method, fixed = TRUE); d }
  webr <- unmarked(platform_results(file.path(bench, "wasm/results"), "speed", all_sizes = TRUE))
  ci <- file.path(bench, "ci-results")
  platforms <- unmarked(platform_results(ci, list.dirs(ci, recursive = FALSE, full.names = FALSE), all_sizes = TRUE))
  swaps <- utils::read.csv(file.path(bench, "../site/faster/swaps.csv"), stringsAsFactors = FALSE)
  runs <- read("runs.csv"); versions <- read("packages.csv")
  winners <- wasm_winners(webr, platforms)
  on_github <- all(grepl("^GitHub ubuntu.* x64$", runs$host))
  list(swaps = wasm_swaps(swaps, webr, platforms, versions), winners = winners, exceptions = wasm_exceptions(winners),
    behind = wasm_behind(webr, platforms),
    slowdown = if (on_github) wasm_slowdown(webr, platforms[platforms$label == "linux-x64", ]),
    runs = runs, versions = versions, skipped = read("skipped.csv"), webr = webr, platforms = platforms,
    platform_dates = range(unlist(lapply(unlist(lapply(c("fastfns", "vectorize", "storage", "models", "textfiles"), \(t) Sys.glob(file.path(ci, "*", t, "results/*.csv")))),
      \(f) utils::read.csv(f)$run_date))))
}

# Methods that are much further from the fastest one in webR than they are elsewhere: (time / fastest time) in webR,
# divided by the median of the same ratio on the platforms, for the same task and size. Only the methods that both
# ran count for "the fastest", and only the largest size of webR. Listed: at least `limit` times, and more than
# 50 ms behind the fastest.
wasm_behind <- function(webr, platforms, limit = 5) {
  w <- webr[!grepl(WASM_NOT_COMPARED, webr$method) & webr$dir != "blas", ]
  w <- w[w$n == stats::ave(w$n, w$file, w$task, FUN = max), ]
  key <- \(d) paste(d$file, d$task, d$n, d$method)
  task <- \(d) paste(d$file, d$task, d$n)
  p <- platforms[key(platforms) %in% key(w), ]
  w <- w[key(w) %in% key(p), ]
  p$ratio <- p$seconds / stats::ave(p$seconds, p$label, task(p), FUN = min)
  usual <- tapply(p$ratio, key(p), stats::median)
  w$usual <- as.vector(usual[key(w)])
  w$here <- w$seconds / stats::ave(w$seconds, task(w), FUN = min)
  w$behind <- w$here / w$usual
  w$fastest <- stats::ave(seq_len(nrow(w)), task(w), FUN = \(i) i[which.min(w$seconds[i])])
  w$fastest_s <- w$seconds[w$fastest]; w$fastest <- w$method[w$fastest]
  w <- w[w$behind >= limit & w$seconds - w$fastest_s > 0.05, c("file", "task", "n", "method", "seconds", "fastest", "fastest_s", "here", "usual", "behind")]
  w[order(-w$behind), ]
}
