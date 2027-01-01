# What happens to kept results over many runs of one project, for several ways to keep them? This replays the
# steps of project.R on this computer. Each run starts in an empty folder, as on a new runner.
# Run from bench/: Rscript stores/history/replay.R
# Writes stores/results/history.csv (one row per way and step), history_need.csv (what has to be built at each
# step) and history_prune.csv (size of a kept folder with and without tar_prune()).
# Same result: a value identical() to that of a clean build of the same step.
# Needs targets and git; tarchive for its two ways; versitygw and paws.storage for the cloud storage of targets.

source("_common.R")
source("stores/history/project.R")
source("stores/history/cache.R")

ways <- c(
  nothing = "nothing", folder = "one folder, never lost", fixed = "actions/cache, one fixed key",
  hash = "actions/cache, key from file hashes", restore_keys = "file hashes and restore-keys",
  store = "actions/targets-store", store_lock = "targets-store, lock file in name",
  aws = "cloud storage of targets", cas_cache = "tarchive, metadata in the cache", cas_git = "tarchive, metadata in git"
)
scope <- \(step) switch(as.character(step), `12` = c("refs/pull/1/merge", "main"), `14` = c("refs/tags/v1", "main"), "main")

file_hash <- \(files) {
  text <- tempfile()
  writeLines(unname(tools::md5sum(files)), text)
  substr(unname(tools::md5sum(text)), 1, 16)
}
code_and_data <- \(dir) {
  files <- c(list.files(dir, "[.]R$", recursive = TRUE), file.path("data", list.files(file.path(dir, "data"), recursive = TRUE)))
  file_hash(file.path(dir, sort(files)))
}

git <- function(dir, ...) {
  args <- c("-C", shQuote(dir), "-c", "user.name=ci", "-c", "user.email=ci@example.org", "-c", "commit.gpgsign=false",
            "-c", "init.defaultBranch=main", ...)
  out <- suppressWarnings(system2("git", args, stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(out, "status"))) stop(paste(c(paste("git", ...), out), collapse = "\n"))
  out
}
commit <- function(dir, message) {
  git(dir, "add", "-A")
  if (length(git(dir, "status", "--porcelain"))) git(dir, "commit", "-q", "-m", shQuote(message))
}
# The checkout of step `step`, from a repository beside it
checkout <- function(step, dir, origin) {
  if (step == 1) {
    dir.create(origin)
    git(origin, "init", "-q", "--bare")
  }
  git(dirname(dir), "clone", "-q", shQuote(origin), shQuote(dir))
  if (step == 12) git(dir, "checkout", "-q", "-b", "pr")
  if (step == 13) git(dir, "merge", "-q", "--no-ff", "--no-edit", "origin/pr")
  if (step == 14) git(dir, "checkout", "-q", "v1")
  if (step == 1) {
    writeLines(c("_targets/*", "!_targets/meta", "_targets/meta/*", "!_targets/meta/meta"), file.path(dir, ".gitignore"))
    writeLines("_targets/meta/meta merge=union", file.path(dir, ".gitattributes"))
  }
}

start_s3 <- function(folder) {
  dir.create(file.path(folder, "history"), recursive = TRUE) # a folder is a bucket
  port <- httpuv::randomPort()
  server <- processx::process$new(
    Sys.which("versitygw"), c("--port", paste0("127.0.0.1:", port), "--health", "/health", "posix", folder),
    env = c("current", ROOT_ACCESS_KEY = "tester", ROOT_SECRET_KEY = "not-a-secret"), stdout = NULL, stderr = NULL
  )
  Sys.setenv(AWS_ACCESS_KEY_ID = "tester", AWS_SECRET_ACCESS_KEY = "not-a-secret", HIST_ENDPOINT = paste0("http://127.0.0.1:", port))
  Sys.unsetenv(c("AWS_SESSION_TOKEN", "AWS_PROFILE", "AWS_REGION"))
  for (i in 1:100) {
    up <- try(curl::curl_fetch_memory(paste0(Sys.getenv("HIST_ENDPOINT"), "/health")), silent = TRUE)
    if (!inherits(up, "try-error")) break
    Sys.sleep(0.05)
  }
  server
}

# All steps of one way. `work` is its own folder; `clean` the clean builds; `libs` the own package per step.
replay <- function(way, work, clean, libs) {
  dir.create(work)
  cache <- file.path(work, "cache")
  shared <- file.path(work, "shared") # stands for a bucket
  kept <- file.path(work, "kept")
  Sys.setenv(HIST_REPO = "", HIST_SHARED = shared, TAR_ASK = "false")
  if (way %in% c("cas_cache", "cas_git")) Sys.setenv(HIST_REPO = "shared")
  if (way == "aws") {
    server <- start_s3(shared)
    on.exit(server$kill())
    Sys.setenv(HIST_REPO = "aws")
  }
  prune <- NULL
  rows <- lapply(seq_along(steps), function(step) {
    dir <- file.path(work, paste0("machine", step))
    if (way == "cas_git") checkout(step, dir, file.path(work, "origin")) else dir.create(dir)
    state(step, dir)
    if (way == "cas_git" && step != 14) commit(dir, steps[[step]])
    store <- file.path(dir, "_targets")
    before <- size_mb(shared)
    restored <- 0
    saved <- 0
    entry <- NULL
    # Restore ----
    lock <- file_hash(file.path(dir, "rproj.lock"))
    name <- switch(way, store_lock = paste0("targets-", lock), "targets")
    if (way %in% c("fixed", "hash", "restore_keys", "store", "store_lock", "cas_cache")) {
      key <- switch(way, fixed = "targets", hash = , restore_keys = paste0("targets-", code_and_data(dir)), paste0(name, "--newest"))
      others <- switch(way, restore_keys = "targets-", store = , store_lock = , cas_cache = paste0(name, "--"), character())
      entry <- cache_find(cache, scope(step), key, others)
      if (!is.null(entry)) {
        restored <- size_mb(file.path(cache, entry$id))
        cache_restore(cache, entry, store)
      }
    }
    if (way == "folder" && dir.exists(kept)) file.copy(kept, dir, recursive = TRUE) && file.rename(file.path(dir, "kept"), store)
    if (way == "cas_git" && dir.exists(store)) restored <- size_mb(store)
    if (way == "aws" && step > 1) {
      old <- setwd(dir)
      targets::tar_meta_download()
      setwd(old)
    }
    # Run ----
    run <- make(dir, libs[[step]])
    # Save ----
    success <- run$failed == 0
    if (way %in% c("fixed", "hash", "restore_keys") && success && !identical(entry$key, key)) {
      if (cache_save(cache, scope(step)[[1]], key, store)) saved <- size_mb(store)
    }
    # targets-store saves when something was built or failed
    if (way %in% c("store", "store_lock", "cas_cache") && run$built + run$failed > 0) {
      stopifnot(cache_save(cache, scope(step)[[1]], paste0(name, "--", step), store))
      saved <- size_mb(store)
    }
    if (way == "folder") {
      unlink(kept, recursive = TRUE)
      dir.create(kept)
      file.copy(list.files(store, full.names = TRUE), kept, recursive = TRUE)
      if (step == 13) {
        before_prune <- size_mb(store)
        old <- setwd(dir)
        targets::tar_prune()
        setwd(old)
        prune <<- data.frame(step = step, mb = before_prune, mb_pruned = size_mb(store))
      }
    }
    if (way == "cas_git" && step != 14) {
      meta <- file.path(store, "meta/meta")
      commit(dir, paste("Metadata:", steps[[step]]))
      if (step == 5) git(dir, "tag", "v1")
      git(dir, "push", "-q", "--tags", "origin", if (step == 12) "pr" else "main")
      saved <- size_mb(meta)
    }
    wrong <- count_wrong(dir, run, clean[[step]])
    saved <- saved + size_mb(shared) - before
    total <- switch(way, folder = size_mb(kept), nothing = 0, cas_git = size_mb(shared, file.path(store, "meta/meta")), size_mb(cache, shared) - size_mb(file.path(cache, "index.rds")))
    unlink(dir, recursive = TRUE)
    data.frame(
      way = way, label = ways[[way]], step = step, change = steps[[step]],
      built = run$built, skipped = run$skipped, failed = run$failed, wrong = wrong,
      mb_restored = if (way == "aws") NA else round(restored, 2), mb_saved = round(max(saved, 0), 2),
      mb_total = round(total, 2), entries = if (way %in% c("nothing", "folder", "aws", "cas_git")) NA else nrow(cache_entries(cache))
    )
  })
  list(rows = do.call(rbind, rows), prune = prune)
}

# What somebody has to build who remembers every result ever made, or only the newest one of each target
need <- function(clean) {
  ever <- character()
  newest <- c()
  do.call(rbind, lapply(seq_along(clean), function(step) {
    h <- clean[[step]]$hashes
    id <- paste(h$name, h$hash)
    # the branches of a target count one by one, so the newest of a name is a set
    new <- !id %in% paste(names(newest), newest)
    out <- data.frame(step = step, change = steps[[step]], targets = nrow(h), ever = sum(!id %in% ever), newest = sum(new))
    ever <<- union(ever, id)
    newest <<- c(newest[!names(newest) %in% h$name], stats::setNames(h$hash, h$name))
    out
  }))
}

if (!interactive()) {
  stopifnot(requireNamespace("targets", quietly = TRUE), nzchar(Sys.which("git")))
  has <- \(pkg) requireNamespace(pkg, quietly = TRUE)
  if (!has("tarchive")) ways <- ways[!names(ways) %in% c("cas_cache", "cas_git")]
  if (!nzchar(Sys.which("versitygw")) || !has("paws.storage")) ways <- ways[names(ways) != "aws"]
  scratch <- tempfile("history-")
  dir.create(scratch)
  # The two versions of the own package, each installed once
  versions <- c(old = 1, new = 11)
  for (v in names(versions)) install_own(state(versions[[v]], file.path(scratch, v)), file.path(scratch, paste0("lib-", v)))
  libs <- file.path(scratch, ifelse(seq_along(steps) %in% 11:13, "lib-new", "lib-old"))
  clean <- lapply(seq_along(steps), \(step) clean_build(step, file.path(scratch, paste0("clean", step)), libs[[step]]))

  cluster <- parallel::makePSOCKcluster(2)
  on.exit(parallel::stopCluster(cluster))
  parallel::clusterCall(cluster, \(paths) .libPaths(paths), .libPaths())
  parallel::clusterExport(cluster, ls())
  parallel::clusterEvalQ(cluster, {
    source("_common.R")
    source("stores/history/project.R")
    source("stores/history/cache.R")
  })
  done <- parallel::clusterApplyLB(cluster, names(ways), \(way) replay(way, file.path(scratch, way), clean, libs))

  rows <- do.call(rbind, lapply(done, `[[`, "rows"))
  needed <- need(clean)
  prune <- do.call(rbind, lapply(done, `[[`, "prune"))

  # Rules of the cache, and what must hold on every computer
  built <- \(way) rows$built[rows$way == way]
  wrong <- \(way) rows$wrong[rows$way == way]
  stopifnot(
    wrong("nothing") == 0,
    built("store")[1:12] == built("folder")[1:12], wrong("store") == wrong("folder"),
    built("fixed")[-1] > 0 | steps[-1] == steps[[2]]
  )

  env <- bench_env()
  dir.create("stores/results", showWarnings = FALSE)
  utils::write.csv(cbind(rows, env), "stores/results/history.csv", row.names = FALSE)
  utils::write.csv(cbind(needed, env), "stores/results/history_need.csv", row.names = FALSE)
  utils::write.csv(cbind(prune, env), "stores/results/history_prune.csv", row.names = FALSE)
  print(needed)
  for (column in c("built", "wrong")) print(stats::xtabs(stats::reformulate(c("step", "way"), column), rows))
}
