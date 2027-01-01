# What works where, compared with what the repository says about it. Reads the committed results of bench-cloud.yml.
#
#   Rscript compat_report.R [ref=HEAD] [pins=TRUE]      from bench/, after logs/collect.R or packages/collect.R
#
# ref=    the commit whose bench/packages/results/packages.csv is the run before (that file holds only the newest run)
# pins=   also ask GitHub for the newest release of each tool that the repository downloads (needs gh)
#
# Prints: when each environment was measured, what fails now, what changed since the run before, failures without a
# reason and reasons that nothing needs any more (site/reference/failures.csv, package_notes.csv), repairs that fail
# or that no probe tries, and tools with a newer release. Writes nothing.
suppressPackageStartupMessages(source("cloud_data.R"))

# Newest result against the one before, for each combination of `by`. A crash is a failure.
changes <- function(data, by) {
  data |>
    mutate(ok = result %in% c("ok", "pass")) |>
    arrange(started) |>
    summarise(before = nth(ok, -2L), now = last(ok), date = as.Date(last(started)), .by = all_of(by)) |>
    filter(before != now) |>
    mutate(now = if_else(now, "passes", "fails"), before = NULL)
}
package_changes <- function(before, after) {
  inner_join(before, after, join_by(way, package), suffix = c("_before", "")) |>
    filter(status_before != status) |>
    select(way, package, before = status_before, now = status)
}

# Rules match as in site/reference/capabilities.qmd: whole names of probe and source, any part of the label.
covered <- function(data, rule) {
  whole <- \(text, pattern) str_detect(text, sprintf("^(%s)$", pattern))
  filter(data, whole(probe, rule$probe), whole(source, rule$source), str_detect(label, rule$label))
}
check_reasons <- function(data, rules) {
  now <- filter(data, started == max(started), .by = c(source, label, probe))
  by_rule <- map(seq_len(nrow(rules)), \(i) {
    rule <- rules[i, ]
    failing <- covered(now, rule) |> filter(result != "ok")
    not_needed <- tibble(probe = setdiff(str_split_1(rule$probe, fixed("|")), failing$probe)) |>
      mutate(source = rule$source, label = rule$label, fix = rule$fix, history = map_chr(probe, \(name) {
        runs <- covered(data, mutate(rule, probe = name)) |> summarise(failed = any(result != "ok"), .by = run_id)
        if (nrow(runs)) sprintf("failed in %d of %d runs", sum(runs$failed), nrow(runs)) else "not measured"
      }))
    repair <- if (is.na(rule$fix_probe)) NULL else {
      semi_join(now, failing, join_by(source, label)) |> filter(probe == rule$fix_probe, result != "ok") |>
        select(fix_probe = probe, source, label)
    }
    list(explained = failing, not_needed = not_needed, repair_fails = repair)
  })
  part <- \(name) list_rbind(map(by_rule, name))
  list(
    no_reason = filter(now, result != "ok") |> anti_join(part("explained"), join_by(source, label, probe)),
    two_reasons = count(part("explained"), probe, source, label) |> filter(n > 1),
    not_needed = part("not_needed"),
    repair_fails = part("repair_fails"),
    no_probe = filter(rules, !is.na(fix), is.na(fix_probe))
  )
}
# The ways in packages.csv that a note in package_notes.csv is about
places <- list(rig = c("github", "arm", "slim"), slim = "slim", conda = "conda")
works <- c("runs", "loads, no examples")
# Notes about packages that work now in every environment that the note is about
unused_notes <- function(packages, notes) {
  notes <- separate_longer_delim(notes, packages, "|")
  stopifnot(notes$way %in% names(places), notes$packages %in% packages$package)
  problem <- filter(packages, !status %in% works)
  filter(notes, !map2_lgl(way, packages, \(w, p) any(problem$way %in% places[[w]] & problem$package == p)))
}
# Packages that fail in one of these ways, have no note, and are not only older than what their examples need
package_problems <- function(packages, notes) {
  noted <- notes |> separate_longer_delim(packages, "|") |> mutate(places = places[way]) |> unnest_longer(places)
  packages |>
    filter(way %in% unlist(places), !status %in% c(works, "no binary")) |>
    anti_join(noted, join_by(way == places, package == packages))
}
# Versions in the addresses of GitHub releases, one row for each tool
pins <- function(lines) {
  str_match(lines, "([\\w.-]+/[\\w.-]+)/releases/download/v?([0-9][0-9.]*)/") |>
    as.data.frame() |>
    filter(!is.na(V1)) |>
    summarise(pinned = str_flatten_comma(sort(unique(V3))), .by = V2) |>
    arrange(V2) |>
    transmute(repo = V2, pinned) |>
    as_tibble()
}

probe_results <- function() {
  result("capabilities") |>
    filter(result != "info", !str_starts(label, "workflows")) |>
    left_join(select(runs, run_id, started), join_by(run_id))
}
read_rules <- function() read_csv(file.path(root, "site/reference/failures.csv"), show_col_types = FALSE)

show <- function(title, data, none = "none") {
  cat("\n", title, "\n", sep = "")
  cells <- mutate(data, across(everything(), \(x) coalesce(as.character(x), "")))
  if (nrow(data)) cat(paste0("  ", do.call(paste, c(unname(as.list(cells)), sep = " | "))), sep = "\n") else cat("  ", none, "\n", sep = "")
}
main <- function() {
  args <- commandArgs(trailingOnly = TRUE)
  option <- \(name, default) c(str_remove(str_subset(args, paste0("^", name, "=")), "^[^=]+="), default)[[1]]
  git <- \(...) system2("git", c("-C", shQuote(root), ...), stdout = TRUE)
  packages <- result("packages")
  probed <- probe_results()
  tried <- result("environments") |>
    rename(result = status) |>
    left_join(select(runs, run_id, started), join_by(run_id))

  cat("Newest results\n")
  newest_of <- \(data, what, ...) summarise(data, what = what, date = as.Date(max(started)), .by = c(...))
  known <- names(jsonlite::read_json(file.path(root, "check/environments.json")))
  bind_rows(
    newest_of(filter(tried, variant == "check"), "template", environment) |> rename(where = environment),
    newest_of(probed, "probes", source, label) |> unite("where", source, label, sep = ", "),
    left_join(packages, runs, join_by(run_id)) |> newest_of("packages", way) |> rename(where = way)
  ) |>
    summarise(where = str_flatten(where, "; "), .by = c(what, date)) |>
    select(date, what, where) |> arrange(what, date) |> show(title = "Measured on")
  show("Environments of check/environments.json where the template has no result", tibble(name = setdiff(known, tried$environment[tried$variant == "check"])))

  show("Template and scripts: fail now", tried |>
    filter(started == max(started), .by = c(variant, environment)) |>
    filter(result != "pass") |> select(variant, environment, denied, note))
  show("Packages: ways, that work, with a problem, without a binary", packages |>
    summarise(ok = sum(status %in% works), problem = sum(!status %in% c(works, "no binary")), none = sum(status == "no binary"), .by = way))

  show("Template and scripts: changed since the run before", changes(tried, c("variant", "environment")))
  show("Probes: changed since the run before", changes(probed, c("source", "label", "probe")))
  ref <- option("ref", "HEAD")
  before <- read_csv(I(git("show", paste0(ref, ":bench/packages/results/packages.csv"))), show_col_types = FALSE)
  show(sprintf("Packages: changed since %s", ref), package_changes(before, packages))

  reasons <- check_reasons(probed, read_rules())
  show("Failures without a row in failures.csv", select(reasons$no_reason, probe, source, label, detail))
  show("Failures with two rows in failures.csv", reasons$two_reasons)
  show("Rows of failures.csv for probes that pass now: is the repair still needed?", reasons$not_needed)
  notes <- read_csv(file.path(root, "site/reference/package_notes.csv"), show_col_types = FALSE)
  show("Packages with a problem and no row in package_notes.csv (from rig, slim, conda-forge)", filter(package_problems(packages, notes), !coalesce(older, FALSE)) |> select(way, package, status, error))
  show("Rows of package_notes.csv for packages that work now", unused_notes(packages, notes))
  show("Repairs whose own probe fails", reasons$repair_fails)
  show("Repairs that no probe tries (column fix_probe is empty)", select(reasons$no_probe, probe, source, label, fix))

  if (option("pins", "TRUE") == "TRUE") {
    code <- c(".github", "actions", "bench", "check", "references", "templates")
    found <- pins(git("grep", "-hE", shQuote("/releases/download/v?[0-9]"), "--", code, shQuote(":!bench/logs/raw"), shQuote(":!bench/tests")))
    release <- \(repo) {
      tag <- suppressWarnings(system2("gh", c("release", "view", "-R", repo, "--json", "tagName,publishedAt", "--jq", shQuote('.tagName + " of " + .publishedAt[:10]')), stdout = TRUE, stderr = FALSE))
      if (length(tag)) str_remove(tag[[1]], "^v") else "not found"
    }
    found <- mutate(found, newest = map_chr(repo, release))
    stopifnot("no address of a release found" = nrow(found) > 0)
    show(sprintf("Tools with another newest release than the version here, of %d", nrow(found)), filter(found, str_remove(newest, " of .*") != pinned))
  }
}
if (Sys.getenv("COMPAT_REPORT_TEST") != "1") main()
