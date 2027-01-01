# Install the packages in extra_packages.csv: experimental, large, or used by a few methods only.
# Scripts skip the methods of a missing package, so a failed build never stops the suite.
# Usage (from bench/): Rscript install_extra.R [topics=models,textfiles] [scripts=models/m1_linear.R] [lib=.extralib] [dry=TRUE]
# scripts: the packages for the topics of these scripts. An empty topics= means all. dry: only list.
# Needs pak. Writes to `lib` (default: the first library path; _common.R also looks in .extralib).
args <- commandArgs(trailingOnly = TRUE)
kv <- function(key) sub("^[^=]+=", "", grep(paste0("^", key, "="), args, value = TRUE)[1])
d <- utils::read.csv("extra_packages.csv", stringsAsFactors = FALSE)
split_arg <- function(key) { x <- kv(key); if (is.na(x) || !nzchar(x)) character() else trimws(strsplit(x, ",")[[1]]) }
topics <- split_arg("topics"); scripts <- split_arg("scripts"); suite <- utils::read.csv("suite.csv")
if (length(unknown <- setdiff(scripts, suite$script))) stop("not in suite.csv: ", toString(unknown))
if (length(scripts)) topics <- suite$topic[suite$script %in% scripts]
if (length(topics)) d <- d[vapply(strsplit(d$topics, ";"), \(t) any(t %in% topics), NA), ]
lib <- kv("lib"); lib <- if (is.na(lib)) .libPaths()[1] else lib
missing <- d$package[!d$package %in% rownames(utils::installed.packages(c(.libPaths(), ".extralib")))]
cat(sprintf("%d extra packages: %s\nmissing here: %s\n", nrow(d), paste(d$package, collapse = " "), if (length(missing)) paste(missing, collapse = " ") else "none"))
if (!nrow(d) || identical(toupper(kv("dry")), "TRUE")) quit(save = "no")
dir.create(lib, showWarnings = FALSE, recursive = TRUE)
# Packages that are not on CRAN. On Linux the universe has binaries for some distributions and sends the source else.
universe <- "https://seantalts.r-universe.dev"
codename <- if (file.exists("/etc/os-release")) sub("^VERSION_CODENAME=", "", grep("^VERSION_CODENAME=", readLines("/etc/os-release"), value = TRUE))
if (length(codename) == 1) universe <- sprintf("%s/bin/linux/%s-%s/%s.%s", universe, codename, R.version$arch, R.version$major, sub("[.].*", "", R.version$minor))
options(repos = c(getOption("repos"), stanli = universe))
install <- function(ref) tryCatch({ pak::pkg_install(ref, lib = lib, ask = FALSE, upgrade = FALSE); "" }, error = function(e) gsub("\\s+", " ", conditionMessage(e)))
if (nzchar(install(d$ref))) for (i in seq_len(nrow(d))) { # one by one, so that one failure costs one package
  msg <- install(d$ref[i])
  if (nzchar(msg)) cat(sprintf("%s%s not installed: %s\n", if (nzchar(Sys.getenv("GITHUB_ACTIONS"))) "::warning::" else "", d$package[i], msg))
}
