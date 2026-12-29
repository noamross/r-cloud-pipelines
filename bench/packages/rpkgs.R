# Install the packages of the matrix as Alpine binaries from rpkgs.com. Run by alpine.sh.
# Without the header, rpkgs.com does not learn the version of R, and serves packages that R 4.6 cannot load.
packages <- readLines("bench/install/sets/matrix.txt")
release <- sub('.*=([0-9]+)[.]([0-9]+).*', "\\1\\2", grep("^VERSION_ID=", readLines("/etc/os-release"), value = TRUE))
if (release == "322") release <- "323" # 3.22 is retired there, and r-minimal still uses it
processor <- if (R.version$arch == "aarch64") "arm64" else "amd64"
agent <- c("User-Agent" = sprintf("R (%s %s %s %s)", getRversion(), R.version$platform, R.version$arch, R.version$os))
options(repos = c(rpkgs = sprintf("https://cran.rpkgs.com/%s/alpine%s/latest", processor, release)), timeout = 300)

# The index also lists sources, in rows without "Built"
binaries <- \(index) index[!is.na(index[, "Built"]), , drop = FALSE]
index <- available.packages(fields = "Built", headers = agent, filters = list("R_version", "OS_type", binaries, "duplicates"))
offered <- intersect(packages, rownames(index))
start <- proc.time()[["elapsed"]]
for (try in 1:3) { # a download may fail
  needed <- unique(c(offered, unlist(tools::package_dependencies(offered, index, recursive = TRUE))))
  left <- setdiff(intersect(needed, rownames(index)), rownames(installed.packages(noCache = TRUE)))
  if (!length(left)) break
  suppressWarnings(install.packages(left, available = index, headers = agent, dependencies = FALSE, Ncpus = parallel::detectCores(), quiet = TRUE))
}
cat(sprintf(
  "RPKGS|%s|%s|R %s|%d of %d offered|%.0f s|left: %s\n", getOption("repos"), R.version$arch, getRversion(), length(offered),
  length(packages), proc.time()[["elapsed"]] - start, paste(left, collapse = " ")
))
