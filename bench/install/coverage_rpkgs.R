# Adds rpkgs.com to the tables of coverage.R, for the same packages. Run it after coverage.R, or alone for new rows of rpkgs.com.
#   Rscript bench/install/coverage_rpkgs.R      (six requests to cran.rpkgs.com)
# Changes: bench/install/results/availability.csv, bench/install/results/coverage.csv
library(dplyr)
library(purrr)

out <- "bench/install/results"
r_version <- "4.6.2"
places <- c("alpine323", "alpine324", "alpine325")
index_of <- function(place, processor) {
  arch <- c(amd64 = "x86_64", arm64 = "aarch64")[[processor]]
  # The server answers with the index for the version of R in this header
  agent <- c("User-Agent" = sprintf("R (%s %s-pc-linux-musl %s linux-musl)", r_version, arch, arch))
  file <- tempfile(fileext = ".gz")
  url <- sprintf("https://cran.rpkgs.com/%s/%s/latest/src/contrib/PACKAGES.gz", processor, place)
  download.file(url, file, headers = agent, quiet = TRUE, mode = "wb")
  index <- read.dcf(gzfile(file), c("Package", "Built")) # rows without "Built" are sources
  stopifnot(nrow(index) > 20000)
  unique(index[!is.na(index[, "Built"]), "Package"])
}
sources <- expand.grid(place = places, processor = c("amd64", "arm64"), stringsAsFactors = FALSE)
available <- read.csv(file.path(out, "availability.csv")) |> filter(!startsWith(source, "rpkgs_"))
packages <- distinct(available, set, package, compiled)
rpkgs <- pmap(sources, \(place, processor) {
  mutate(packages, source = sprintf("rpkgs_%s-%s", place, processor), binary = package %in% index_of(place, processor), mb = NA_real_)
}) |> list_rbind()
stopifnot(n_distinct(count(packages, set)$set) == 2)

read.csv(file.path(out, "availability.csv")) |>
  filter(!startsWith(source, "rpkgs_")) |>
  bind_rows(rpkgs) |>
  select(all_of(names(available))) |>
  write.csv(file.path(out, "availability.csv"), row.names = FALSE, na = "")
read.csv(file.path(out, "coverage.csv")) |>
  filter(!startsWith(source, "rpkgs_")) |>
  bind_rows(
    summarise(
      rpkgs, n = n(), n_binary = sum(binary), pct_binary = round(100 * mean(binary), 1), n_compiled = sum(compiled == "yes"),
      n_compiled_binary = sum(binary & compiled == "yes"), as_of = as.character(Sys.Date()), .by = c(set, source)
    )
  ) |>
  write.csv(file.path(out, "coverage.csv"), row.names = FALSE)
print(filter(read.csv(file.path(out, "coverage.csv")), startsWith(source, "rpkgs_"))[1:7])
