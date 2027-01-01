# The functions that k1_loops.R compares: in R, in C++ (kernels_rcpp.cpp and kernels_cpp11.cpp) and for quickr.
fmt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)

# Data ----
events <- function(persons, each) {
  set.seed(1)
  person <- rep(seq_len(persons), each = each)
  gap <- 1L + stats::rpois(persons * each, 9)
  data.frame(person = person, day = as.integer(cumsum(gap) - rep(cumsum(gap)[seq(1, persons * each, each)], each = each)))
}
strings <- function(n) {
  set.seed(5)
  k <- sample(1:4, n, TRUE)
  pair <- paste0(sample(letters[1:8], sum(k), TRUE), "=", sample(999L, sum(k), TRUE))
  vapply(split(pair, rep.int(seq_len(n), k)), paste, "", collapse = ";", USE.NAMES = FALSE)
}

# Keep an event if it is `gap` days or more after the last one kept. Sorted by person and day. ----
keep_r <- function(person, day, gap) {
  out <- logical(length(person)); who <- 0L; last <- 0L  # person ids are positive
  for (i in seq_along(person)) {
    p <- person[i]; d <- day[i]
    if (p != who || d - last >= gap) { out[i] <- TRUE; who <- p; last <- d }
  }
  out
}
# Look up the next event to keep after each event, then go from kept event to kept event for all persons at once.
# One sorted number per event, in which the persons do not overlap; as doubles, so that it cannot overflow.
keep_jump <- function(person, day, gap) {
  out <- logical(length(person))
  if (!length(person)) return(out)
  day <- day - min(day)
  key <- as.double(person) * (max(day) + gap + 1) + day
  nxt <- findInterval(key + gap - 0.5, key) + 1L
  at <- which(!duplicated(person))
  while (length(at)) {
    out[at] <- TRUE
    to <- nxt[at]; inside <- to <= length(person); at <- at[inside]; to <- to[inside]
    at <- to[person[to] == person[at]]
  }
  out
}
keep_collapse <- function(person, day, gap) {
  out <- logical(length(person)); rest <- seq_along(person)
  while (length(rest)) {
    p <- person[rest]
    out[rest[!collapse::fduplicated(p)]] <- TRUE
    rest <- rest[collapse::ffirst(day[rest], p, TRA = "-") >= gap]
  }
  out
}

# Dynamic time warping: cost of the best alignment of two series ----
# Only the column before and the current one are needed
dtw_r <- function(x, y) {
  before <- c(0, rep(Inf, length(x)))
  for (j in seq_along(y)) {
    now <- c(Inf, numeric(length(x))); last <- Inf; yj <- y[j]
    for (i in seq_along(x)) {
      last <- abs(x[i] - yj) + min(before[i + 1L], last, before[i])
      now[i + 1L] <- last
    }
    before <- now
  }
  before[length(x) + 1L]
}
# The cells with the same i + j do not depend on each other
dtw_diag <- function(x, y) {
  n <- length(x); m <- length(y); rows <- n + 1
  d <- matrix(Inf, rows, m + 1); d[1, 1] <- 0
  for (k in 2:(n + m)) {
    i <- max(1, k - m):min(n, k - 1); j <- k - i
    at <- i + 1 + j * rows
    d[at] <- abs(x[i] - y[j]) + pmin.int(d[at - 1], d[at - rows], d[at - rows - 1])
  }
  d[rows, m + 1]
}

# Stochastic epidemics: the number of infected per day and run. The uniform numbers round the expected counts. ----
sir_r <- function(u1, u2, pop, beta, gamma) {
  out <- matrix(0, nrow(u1), ncol(u1))
  for (r in seq_len(ncol(u1))) {
    s <- pop - 10; i <- 10
    for (d in seq_len(nrow(u1))) {
      new <- floor(s * (1 - exp(-beta * i / pop)) + u1[d, r]); gone <- floor(i * gamma + u2[d, r])
      s <- s - new; i <- i + new - gone; out[d, r] <- i
    }
  }
  out
}
sir_days <- function(u1, u2, pop, beta, gamma) {
  out <- matrix(0, nrow(u1), ncol(u1)); s <- rep(pop - 10, ncol(u1)); i <- rep(10, ncol(u1))
  for (d in seq_len(nrow(u1))) {
    new <- floor(s * (1 - exp(-beta * i / pop)) + u1[d, ]); gone <- floor(i * gamma + u2[d, ])
    s <- s - new; i <- i + new - gone; out[d, ] <- i
  }
  out
}

# Share of equal answers for all pairs of people; `a` has one row per question and one column per person ----
pairs_r <- function(a) {
  out <- matrix(0, ncol(a), ncol(a))
  for (i in seq_len(ncol(a))) out[, i] <- colSums(a == a[, i]) / nrow(a)
  out
}
pairs_crossprod <- function(a) Reduce(`+`, lapply(sort(unique(as.vector(a))), function(level) crossprod((a == level) + 0))) / nrow(a)

# "a=1;b=2" to c(a = "1", b = "2") ----
parse_r <- function(s) lapply(strsplit(s, ";", fixed = TRUE), function(p) {
  kv <- strsplit(p, "=", fixed = TRUE)
  stats::setNames(vapply(kv, `[`, "", 2), vapply(kv, `[`, "", 1))
})
parse_stringi <- function(s) {
  pairs <- stringi::stri_split_fixed(s, ";", omit_empty = TRUE)
  kv <- stringi::stri_split_fixed(unlist(pairs), "=", n = 2, simplify = TRUE)
  value <- kv[, 2]; names(value) <- kv[, 1]
  group <- factor(rep.int(seq_along(s), lengths(pairs)), levels = seq_along(s))
  unname(split(value, group))
}

# quickr: the R function is the source. declare() gives the type and shape of each argument. ----
keep_q <- function(person, day, gap) {
  declare(type(person = integer(n)), type(day = integer(n)), type(gap = integer(1)))
  out <- logical(length(person)); who <- 0L; last <- 0L
  for (i in seq_along(person)) {
    if (i == 1L || person[i] != who || day[i] - last >= gap) { out[i] <- TRUE; who <- person[i]; last <- day[i] }
  }
  out
}
dtw_q <- function(x, y) {
  declare(type(x = double(n)), type(y = double(m)))
  d <- matrix(1e300, length(x) + 1L, length(y) + 1L); d[1, 1] <- 0  # quickr has no Inf
  for (j in seq_along(y)) for (i in seq_along(x)) d[i + 1L, j + 1L] <- abs(x[i] - y[j]) + min(d[i, j + 1L], d[i + 1L, j], d[i, j])
  out <- d[length(x) + 1L, length(y) + 1L]
  out
}
sir_q <- function(u1, u2, pop, beta, gamma) {
  declare(type(u1 = double(days, runs)), type(u2 = double(days, runs)), type(pop = double(1)), type(beta = double(1)), type(gamma = double(1)))
  out <- matrix(0, nrow(u1), ncol(u1))
  for (r in seq_len(ncol(u1))) {
    s <- pop - 10; i <- 10
    for (d in seq_len(nrow(u1))) {
      new <- floor(s * (1 - exp(-beta * i / pop)) + u1[d, r]); gone <- floor(i * gamma + u2[d, r])
      s <- s - new; i <- i + new - gone; out[d, r] <- i
    }
  }
  out
}
pairs_q <- function(a) {
  declare(type(a = integer(q, n)))
  out <- matrix(0, ncol(a), ncol(a))
  for (j in seq_len(ncol(a))) for (i in seq_len(ncol(a))) {
    same <- 0L
    for (k in seq_len(nrow(a))) if (a[k, i] == a[k, j]) same <- same + 1L
    out[i, j] <- same / nrow(a)
  }
  out
}
pairs_q_parallel <- function(a) {
  declare(type(a = integer(q, n)))
  out <- matrix(0, ncol(a), ncol(a))
  declare(parallel())
  for (j in seq_len(ncol(a))) for (i in seq_len(ncol(a))) {
    same <- 0L
    for (k in seq_len(nrow(a))) if (a[k, i] == a[k, j]) same <- same + 1L
    out[i, j] <- same / nrow(a)
  }
  out
}

# Compile ----
# The same loops in both C++ files, with the types of Rcpp or of cpp11
compile_all <- function() {
  one <- function(pkg, compile) {
    if (!requireNamespace(pkg, quietly = TRUE)) { message("skipping ", pkg, ": not installed"); return(NULL) }
    e <- new.env()
    tryCatch({ compile(e); e }, error = function(err) { message("skipping ", pkg, ": ", conditionMessage(err)); NULL })
  }
  list(rcpp = one("Rcpp", function(e) Rcpp::sourceCpp("compiled/kernels_rcpp.cpp", env = e)),
    cpp11 = one("cpp11", function(e) cpp11::cpp_source("compiled/kernels_cpp11.cpp", env = e)))
}
compile_quickr <- function() {
  if (!requireNamespace("quickr", quietly = TRUE)) { message("skipping quickr: not installed"); return(list()) }
  one <- function(f) tryCatch(quickr::quick(f), error = function(e) { message("quickr did not compile: ", conditionMessage(e)); NULL })
  list(keep = one(keep_q), dtw = one(dtw_q), sir = one(sir_q), pairs = one(pairs_q), pairs_parallel = one(pairs_q_parallel))
}
# OpenMP reads the number of threads when R starts: compile and time in a session of its own
parallel_quickr <- function(a, threads) {
  callr::r(function(a, f) {
    g <- quickr::quick(f); value <- g(a)
    structure(value, seconds = replicate(5, system.time(for (i in 1:3) g(a))[["elapsed"]] / 3))
  }, list(a, pairs_q_parallel), libpath = .libPaths(), env = c(callr::rcmd_safe_env(), OMP_NUM_THREADS = as.character(threads)))
}
