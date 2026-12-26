# bench/cloud_data.R loads from every folder that renders pages, takes no name of references/_helpers.R,
# and gives the values that base R reads from the same files.
# Run from bench/: Rscript tests/test_cloud_data.R   (prints "ok" or stops; needs the packages of site/)
setwd("..")
rscript <- file.path(R.home("bin"), "Rscript")
# As the pages load it. In references/, pick() of _helpers.R must win over dplyr's.
loads <- c(
  `.` = "source('bench/cloud_data.R')",
  site = "source('../bench/cloud_data.R')",
  references = "source('_helpers.R'); source('../bench/cloud_data.R'); stopifnot(pick(data.frame(a = 1, median_s = 2), a = 1) == 2)",
  `bench/runners` = "source('../cloud_data.R')"
)
for (folder in names(loads)) {
  code <- sprintf("setwd('%s'); %s; stopifnot(nrow(tools) > 0, !'package:ggplot2' %%in%% search()); cat(measured(store_keep, 'keep.csv'))", folder, loads[[folder]])
  out <- system2(rscript, c("-e", shQuote(code, "cmd")), stdout = TRUE, stderr = FALSE)
  if (!is.null(attr(out, "status")) || !any(grepl("^Source: measurements `stores/keep.csv`, GitHub Actions, \\d{4}-", out))) {
    stop("cloud_data.R does not load from ", folder, call. = FALSE)
  }
}

helpers <- new.env(); sys.source("references/_helpers.R", helpers, chdir = TRUE)
cloud <- new.env(); suppressPackageStartupMessages(sys.source("bench/cloud_data.R", cloud))
taken <- intersect(ls(helpers, all.names = TRUE), ls(cloud, all.names = TRUE))
if (length(taken)) stop("names of _helpers.R that cloud_data.R defines too: ", toString(taken))

read <- \(file) utils::read.csv(file.path("bench", file))
# Median seconds of the pipeline's packages with rig on a GitHub runner, later runs only
installs <- read("install/results/installs.csv"); runs <- read("logs/results/runs.csv")
later <- runs$run_id[as.POSIXct(runs$started, "UTC", "%Y-%m-%dT%H:%M:%SZ") > as.POSIXct("2026-12-25 18:55", tz = "UTC")]
rows <- subset(installs, run_id %in% later & set == "pipeline" & where == "ubuntu-latest" & recipe == "rig")
found <- cloud$tools[cloud$tools$recipe == "rig", ]
stopifnot(nrow(rows) > 0, all.equal(sort(found$packages_s), sort(rows$packages_s)))
wall <- subset(read("runners/results/pipeline_runs.csv"), label == "F-fixed")
stopifnot(all.equal(cloud$pipeline("F-fixed")$took, wall$end - wall$start))
first <- utils::read.csv("data/sources/values_cloud.csv")[1, ]
stopifnot(grepl(first$source_url, cloud$published(first$key), fixed = TRUE), grepl(first$value, cloud$published(first$key, first$value), fixed = TRUE))
# A key names one row in all files of a kind: pages stop at a key that occurs twice, but only when they use it
for (kind in list(cloud$published_values, cloud$published_facts)) stopifnot("a key occurs twice" = !anyDuplicated(kind$key))
cat("ok\n")
