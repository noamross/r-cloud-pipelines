# Runs the code blocks of the pages of targets-cloud-cas with two checkouts and a local S3 server (versitygw).
# Nothing leaves this computer. GitHub releases and the Actions cache need the services and are not run.
# Run from bench/: Rscript tests/test_targets-cloud-cas.R   (prints "ok" or stops; skips what is not installed)
source("tests/_blocks.R")
missing <- Filter(\(p) !requireNamespace(p, quietly = TRUE), c("targets", "tarchive", "paws.storage", "processx", "httpuv", "curl"))
if (length(missing)) { message("skipping: missing ", paste(missing, collapse = ", ")); cat("ok, skipped\n"); quit() }
suppressPackageStartupMessages(library(targets))
top <- tempfile("cas"); dir.create(top); top <- normalizePath(top, "/")
Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep), HOME = top, TAR_ASK = "false", AWS_REGION = "us-east-1", GIT_CONFIG_GLOBAL = "/dev/null", GIT_CONFIG_NOSYSTEM = "1")
Sys.unsetenv(c("AWS_SESSION_TOKEN", "AWS_PROFILE", "TARCHIVE_OFFLINE"))
rscript <- file.path(R.home("bin"), "Rscript")
# A new R session in the current folder, as a reader has. Returns its output; stops if it fails unless `fails`.
r <- function(code, fails = FALSE, env = character()) {
  out <- processx::run(rscript, c("-e", code), error_on_status = FALSE, stderr_to_stdout = TRUE, env = c("current", env))
  if ((out$status != 0) != fails) stop("R ended with ", out$status, ": ", code, "\n", out$stdout)
  out$stdout
}
built <- \() { p <- tar_progress(); p$name[p$progress == "completed"] }
make <- \() { r("targets::tar_make()"); built() }
outdated <- \() tar_outdated(reporter = "silent")
checkout <- \(name, from = NULL) {
  dir <- file.path(top, name)
  if (is.null(from)) dir.create(dir) else stopifnot(system2("git", c("clone", "-q", file.path(top, from), dir)) == 0)
  setwd(dir)
}
commit <- \() stopifnot(system2("git", c("add", "-A")) == 0, system2("git", c("-c", "user.name=t", "-c", "user.email=t@example.org", "commit", "-qm", "run")) == 0)
git_files <- \() system2("git", "ls-files", stdout = TRUE)
definition <- block("cas-stores", "data_file, \"data.csv\"")
write_data <- \() write.csv(data.frame(x = 1:5, y = c(2, 4, 5, 4, 6)), "data.csv", row.names = FALSE)

# Two checkouts, one shared folder, metadata in git ----
checkout("one")
stopifnot(system2("git", c("init", "-q")) == 0)
writeLines("_targets/", ".gitignore"); write_data()
local_only <- sub("tarchive::cas_local(),", 'tarchive::cas_local("~/targets-cas")', definition, fixed = TRUE)
writeLines(local_only[!grepl("cas_s3", local_only)], "_targets.R")
stopifnot(setequal(make(), c("data_file", "data", "model")))
commit(); stopifnot(!any(grepl("^_targets/", git_files()))) # the ignored folder hides the metadata
writeLines(block("cas-stores", "!_targets/meta/meta", "sh"), ".gitignore")
writeLines(block("cas-stores", "merge=union", "sh"), ".gitattributes")
commit(); stopifnot(identical(grep("^_targets/", git_files(), value = TRUE), c("_targets/.gitignore", "_targets/meta/meta")))
checkout("two", "one")
stopifnot(!length(outdated()), !length(make()))

# The upload and the limits of a layer are not part of the definition; the path is
text <- readLines("_targets.R")
writeLines(sub('cas_local("~/targets-cas")', 'cas_local("~/targets-cas", max_n = 100), upload = "now"', text, fixed = TRUE), "_targets.R")
stopifnot(!length(outdated()))
writeLines(sub("targets-cas", "other-folder", text), "_targets.R")
stopifnot("model" %in% outdated())

# An input file in the store: an edit goes unnoticed, and a reader puts the old version back ----
checkout("trap"); write_data()
writeLines(c('library(targets)', 'tar_option_set(repository = tar_repository_cas_local("cas"))', 'list(tar_target(f, "data.csv", format = "file"), tar_target(n, nrow(read.csv(f))))'), "_targets.R")
invisible(make()); write.csv(data.frame(x = 1, y = 1), "data.csv", row.names = FALSE)
stopifnot(!length(outdated()))
r("targets::tar_invalidate(n)"); invisible(make()); stopifnot(nrow(read.csv("data.csv")) == 5)

# A folder as a result, and tar_cue(repository = FALSE) after a change of layers ----
checkout("folder")
writeLines(c('library(targets)', 'tar_option_set(repository = tarchive::tar_cas_layered(tarchive::cas_local()))', 'list(tar_target(d, { dir.create("out"); writeLines("a", "out/a"); "out" }, format = "file"))'), "_targets.R")
stopifnot(grepl("stores single files", r("targets::tar_make()", fails = TRUE)))
checkout("cue"); dir.create("second")
cue <- \(layers, more = "") writeLines(c("library(targets)", sprintf("tar_option_set(repository = tarchive::tar_cas_layered(%s)%s)", layers, more), "list(tar_target(x, 1:3), tar_target(y, sum(x)))"), "_targets.R")
cue('tarchive::cas_local("first")'); invisible(make())
cue('tarchive::cas_local("first"), tarchive::cas_local("second")', ", cue = tar_cue(repository = FALSE)")
# Older versions stopped with the message that SKILL.md names. What was built stays in the first layer.
if (utils::packageVersion("tarchive") >= "0.0.0.9001") {
  stopifnot(!length(outdated()), !length(make()), !length(list.files("second")))
} else {
  stopifnot(grepl("'what' must be a function", r("targets::tar_make()", fails = TRUE)))
}

# The plain folder travels as it is ----
checkout("plain"); writeLines(c("library(targets)", "list(tar_target(x, 1:3))"), "_targets.R"); invisible(make())
dir.create(file.path(top, "moved")); stopifnot(all(file.copy(c("_targets", "_targets.R"), file.path(top, "moved"), recursive = TRUE)))
setwd(file.path(top, "moved")); stopifnot(!length(outdated()))

# A workflow is text that actionlint accepts ----
if (nzchar(Sys.which("actionlint"))) {
  file <- file.path(top, "workflow.yml"); writeLines(block("cas-stores", "name: Pipeline", "yaml"), file)
  stopifnot(system2("actionlint", file) == 0)
} else message("skipping actionlint: not installed")

# The S3 layer ----
if (!nzchar(Sys.which("versitygw"))) { message("skipping the S3 cases: versitygw is not installed"); cat("ok\n"); quit() }
dir.create(file.path(top, "s3", "my-bucket"), recursive = TRUE)
port <- httpuv::randomPort(); endpoint <- paste0("http://127.0.0.1:", port)
server <- processx::process$new(Sys.which("versitygw"), c("--port", paste0("127.0.0.1:", port), "--health", "/health", "posix", file.path(top, "s3")),
  env = c("current", ROOT_ACCESS_KEY = "tester", ROOT_SECRET_KEY = "not-a-secret"), stdout = NULL, stderr = NULL)
invisible(reg.finalizer(environment(), \(e) server$kill(), onexit = TRUE))
for (i in 1:100) { if (!inherits(try(curl::curl_fetch_memory(paste0(endpoint, "/health")), silent = TRUE), "try-error")) break; Sys.sleep(0.05) }
keys <- c(AWS_ACCESS_KEY_ID = "tester", AWS_SECRET_ACCESS_KEY = "not-a-secret")
do.call(Sys.setenv, as.list(keys))
# The pages name a bucket of Amazon; here it is on this computer
here <- \(code) {
  code <- gsub('prefix = "my-project")', sprintf('prefix = "my-project", endpoint = "%s")', endpoint), code, fixed = TRUE)
  aws <- grepl("tar_resources_aws", code)
  code[aws] <- sub("tar_resources_aws(", sprintf('tar_resources_aws(endpoint = "%s", region = "us-east-1", s3_force_path_style = TRUE, ', endpoint), code[aws], fixed = TRUE)
  code
}

checkout("s3-one"); stopifnot(system2("git", c("init", "-q")) == 0); write_data()
writeLines(block("cas-stores", "!_targets/meta/meta", "sh"), ".gitignore")
writeLines(here(definition), "_targets.R")
# A secret that is set but empty, as in a workflow without it: the run succeeds, cas_push() does not
empty <- c(AWS_ACCESS_KEY_ID = "", AWS_SECRET_ACCESS_KEY = "", AWS_SHARED_CREDENTIALS_FILE = file.path(top, "none"), AWS_CONFIG_FILE = file.path(top, "none"), AWS_EC2_METADATA_DISABLED = "true")
stopifnot(grepl("Going on without", r("targets::tar_make()", env = empty)))
invisible(r("tarchive::cas_push()", fails = TRUE, env = empty))
invisible(r(block("cas-upkeep", "cas_push()' #", "sh") |> sub(pattern = "^Rscript -e '(.*)'.*", replacement = "\\1")))
commit()
# The second computer: its own empty folder
checkout("s3-two", "s3-one")
stopifnot(!length(outdated()), !length(make()), isTRUE(all.equal(coef(tar_read(model)), c(`(Intercept)` = 1.8, x = 0.8))))

# Status, sending again after a deletion, purge
unlink(file.path(top, "s3", "my-bucket", "my-project"), recursive = TRUE)
setwd(file.path(top, "s3-one"))
invisible(r(paste(block("cas-upkeep", "tarchive::cas_status()"), collapse = "\n")))
stopifnot(length(list.files(file.path(top, "s3", "my-bucket", "my-project"))) == 2)
purge <- block("cas-upkeep", "tarchive::cas_purge(folder)")
writeLines(c("old", "results"), "orphan"); r('tarchive::cas_upload("0123456789abcdef", "orphan", tarchive::cas_local("~/targets-cas"))')
stopifnot(grepl("Would delete 1 result", r(paste(purge, collapse = "\n"))), file.exists("~/targets-cas/0123456789abcdef"))

# Metadata in the bucket, for a job that cannot commit ----
bucket_job <- \(name, code) {
  checkout(name); write_data(); writeLines(here(code), "_targets.R")
  r("targets::tar_meta_download(); targets::tar_make()"); built()
}
meta <- c("library(targets)", block("cas-stores", "repository_meta"), "list(tar_target(x, 1:3), tar_target(y, sum(x)))")
meta <- gsub('"my-project"', '"meta-cas"', meta)
meta <- gsub('cas_s3("my-bucket", prefix = "meta-cas")', sprintf('cas_s3("my-bucket", prefix = "meta-cas", endpoint = "%s")', endpoint), meta, fixed = TRUE)
stopifnot(length(bucket_job("job-one", meta)) == 2, length(bucket_job("job-two", meta)) == 0)
# The cloud storage of targets itself
own <- c("library(targets)", block("keeping-results", "repository_meta"), "list(tar_target(x, 1:3), tar_target(y, sum(x)))")
own <- gsub('"my-project"', '"own"', own)
stopifnot(length(bucket_job("own-one", own)) == 2)
checkout("own-two"); writeLines(here(own), "_targets.R")
stopifnot(length(outdated()) == 2) # nothing is known before the download
invisible(r("targets::tar_meta_download()")); stopifnot(!length(outdated()), tar_read(y) == 6)

# An archive of code and store for a paper ----
# Packed on a second computer, which has read nothing yet. A secret, an old result and a removed target stay out.
checkout("paper"); stopifnot(system2("git", c("init", "-q")) == 0); write_data()
writeLines(c("_targets/*", "!_targets/meta", "_targets/meta/*", "!_targets/meta/meta", ".Renviron"), ".gitignore")
branches <- sub("tar_target(model, lm(y ~ x, data))", "tar_target(model, lm(y ~ x, data)), tar_target(i, 1:2), tar_target(b, i, pattern = map(i))", here(definition), fixed = TRUE)
writeLines(sub("tar_target(i, 1:2)", 'tar_target(i, 1:2), tar_target(removed, "private")', branches, fixed = TRUE), "_targets.R"); invisible(make())
removed <- tar_meta(removed)$data
writeLines(branches, "_targets.R"); invisible(make()); commit()
checkout("packer", "paper"); writeLines("SECRET=1", ".Renviron")
dir.create("_targets/cas"); writeLines("old", "_targets/cas/0123456789abcdef")
invisible(r(paste(here(block("cas-publishing", "cas_download")), collapse = "\n")))
stopifnot(system(block("cas-publishing", "tar czf", "sh")) == 0)
packed <- system("tar tzf ../results.tar.gz", intern = TRUE)
stopifnot(!any(grepl("Renviron|0123456789abcdef", packed)), !any(grepl(removed, packed)), sum(grepl("_targets/cas/", packed)) == 5)
dir.create(file.path(top, "reader")); stopifnot(utils::untar(file.path(top, "results.tar.gz"), exdir = file.path(top, "reader")) == 0)
setwd(file.path(top, "reader")); Sys.unsetenv(names(keys)) # a reader without credentials
do.call(Sys.setenv, as.list(empty))
stopifnot(!length(outdated()))
stopifnot(grepl("Coefficients", r(sub("^TAR_ASK=false Rscript -e '(.*)'$", "\\1", block("cas-publishing", "tar_read(model)", "sh")))))

server$kill()
cat("ok\n")
