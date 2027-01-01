# compat_report.R finds what changed between two runs, reasons that nothing needs any more, failures without a reason,
# and repairs that fail or have no probe. On made-up results, then on the committed ones.
# Run from bench/: Rscript tests/test_compat.R   (prints "ok" or stops; needs no network)
Sys.setenv(COMPAT_REPORT_TEST = "1")
suppressPackageStartupMessages(source("compat_report.R"))

started <- as.POSIXct("2026-01-01", tz = "UTC") + 86400 * 0:2
probe <- function(run, probe, result, label = "Box", source = "rig") {
  tibble(run_id = as.character(run), started = started[run], source, label, probe, result)
}
seen <- bind_rows(
  probe(1, c("a", "b", "c", "d", "d_fixed", "e"), c("ok", "fail", "fail", "fail", "ok", "ok")),
  probe(2, c("a", "b", "c", "d", "d_fixed", "e"), c("fail", "ok", "crash", "fail", "fail", "ok")),
  probe(3, "a", "ok", label = "Other box") # a run of another environment is not "the run before"
)

changed <- changes(seen, c("source", "label", "probe"))
stopifnot(
  setequal(changed$probe, c("a", "b", "d_fixed")), # "crash" after "fail" is still a failure
  changed$now[changed$probe == "b"] == "passes",
  all(changed$now[changed$probe != "b"] == "fails"),
  nrow(changes(filter(seen, run_id == "1"), c("source", "label", "probe"))) == 0
)

rules <- tribble(
  ~probe, ~source, ~label, ~why, ~fix, ~fix_probe,
  "b|c", "rig", "Box", "b and c", "do this", NA,
  "d", "rig", "Box", "d", "do that", "d_fixed",
  "z", "rig", "Nowhere", "z", NA, NA
)
found <- check_reasons(seen, rules)
stopifnot(
  setequal(found$no_reason$probe, c("a", "d_fixed")),
  setequal(found$not_needed$probe, c("b", "z")),
  found$not_needed$history[found$not_needed$probe == "b"] == "failed in 1 of 2 runs",
  found$not_needed$history[found$not_needed$probe == "z"] == "not measured",
  identical(found$repair_fails$fix_probe, "d_fixed"),
  identical(found$no_probe$probe, "b|c")
)

# The page stops when two rules explain the same failure
twice <- check_reasons(seen, bind_rows(rules, tibble(probe = "d", source = "rig", label = "B", why = "again")))
stopifnot(identical(twice$two_reasons$probe, "d"), nrow(found$two_reasons) == 0)

notes <- tibble(way = c("rig", "slim", "conda"), packages = c("p|q", "p", "r"), reason = "x", fix = "y")
status <- tribble(
  ~way, ~package, ~status,
  "github", "p", "runs", "arm", "p", "runs", "slim", "p", "does not load", "conda", "p", "runs",
  "github", "q", "runs", "arm", "q", "runs in part", "slim", "q", "runs", "conda", "q", "no binary",
  "github", "r", "runs", "arm", "r", "runs", "slim", "r", "runs", "conda", "r", "runs"
)
unused <- unused_notes(status, notes)
stopifnot(identical(unused$packages, "r"), unused$way == "conda")
without <- package_problems(status, notes)
stopifnot(nrow(without) == 0, setequal(package_problems(status, notes[3, ])$package, c("p", "q")))
stopped <- \(code) inherits(try(code, silent = TRUE), "try-error")
stopifnot(stopped(unused_notes(status, mutate(notes, way = "alpine"))), stopped(unused_notes(status, mutate(notes, packages = "typo"))))
later <- mutate(status, status = if_else(package == "p", "runs", status))
stopifnot(identical(package_changes(status, later)$now, "runs"), nrow(package_changes(status, status)) == 0)

# The same tool with two versions in the repository shows
lines <- c("x:https://github.com/a/tool/releases/download/v1.2.0/f.tgz", 'y:get "a/tool/releases/download/v1.3.0/f"', "z:b/other/releases/download/0.7/f")
stopifnot(identical(pins(lines), tibble(repo = c("a/tool", "b/other"), pinned = c("1.2.0, 1.3.0", "0.7"))))

# The committed tables: every probe that a rule or a repair names exists
rules <- read_rules()
known <- read_csv(file.path(root, "site/reference/probes.csv"), show_col_types = FALSE)$probe
named <- c(unlist(str_split(rules$probe, fixed("|"))), na.omit(rules$fix_probe))
stopifnot(all(named %in% known), nrow(check_reasons(probe_results(), rules)$no_reason) == 0)

# capabilities.sh, with a stand-in for Rscript: a probe that dies counts as a crash, also if it has printed its result
if (nzchar(Sys.which("timeout")) && nzchar(Sys.which("bash")) && .Platform$OS.type != "windows") {
  stand_in <- tempfile()
  writeLines(c(
    "#!/bin/bash",
    "[ $# -gt 1 ] || { printf '%s\\n' fine late silent; exit; }",
    "[ $2 = silent ] || echo \"CAP|$2|ok|0.1|\"",
    "[ $2 != late ] || kill -KILL $$"
  ), stand_in)
  Sys.chmod(stand_in, "0755")
  out <- system2("bash", c("environments/smoke/capabilities.sh", stand_in), stdout = TRUE, stderr = FALSE)
  stopifnot(identical(sub("^CAP[|]([a-z]+[|][a-z]+)[|].*", "\\1", out), c("fine|ok", "late|crash", "silent|crash")))
}

cat("ok\n")
