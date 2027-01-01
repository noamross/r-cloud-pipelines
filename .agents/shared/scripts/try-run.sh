#!/usr/bin/env bash
# Do the pages hold with the results of a run of benchmarks.yml that `latest/` does not have, for example the run of a
# branch with a new topic? Lays its results over a copy of the branch bench-results, renders references/ and site/ of
# the last commit with them, and prints the statements that fail. Writes to a temporary folder only.
# usage: try-run.sh <run id>...      (KEEP=<new folder> keeps the copy)
# A run replaces the rows of the tasks that it ran, in the results of the runs before it and of the branch.
# Needs gh, q2, and the R packages of bench/ and site/. Ends with 0 if all pages hold and no script of the runs failed.
set -euo pipefail
[ $# -gt 0 ] || { sed -n '2,7p' "$0"; exit 2; }
root=$(git rev-parse --show-toplevel)
work=${KEEP:-}
[ -z "$work" ] || [ ! -e "$work" ] || { echo "$work is there already" >&2; exit 2; }
[ -n "$work" ] || { work=$(mktemp -d); trap 'rm -rf "$work"' EXIT; }
mkdir -p "$work/results" "$work/tree"
work=$(cd "$work" && pwd)
libraries() { (cd "$root/$1" && Rscript -e 'cat(.libPaths(), sep = .Platform$path.sep)' 2>/dev/null); }
R_LIBS="$(libraries bench):$(libraries site)"
export R_LIBS
commit() { git -C "$1" init -q && git -C "$1" add -A && git -C "$1" -c user.name=try -c user.email=try@example.org commit -qm "$2"; }

git -C "$root" fetch -q origin bench-results:refs/remotes/origin/bench-results || echo "not fetched: taking origin/bench-results as it is here" >&2
git -C "$root" archive origin/bench-results | tar xf - -C "$work/results"
touch "$work/scripts.tsv" "$work/missing.txt"
cat >"$work/lay_over.R" <<'END'
folders <- commandArgs(TRUE)
for (f in grep("/results/.*[.]csv$", list.files(folders[1], recursive = TRUE), value = TRUE)) {
  new <- read.csv(file.path(folders[1], f)); to <- file.path(folders[2], f)
  dir.create(dirname(to), recursive = TRUE, showWarnings = FALSE)
  if (file.exists(to) && "task" %in% names(new)) {
    old <- read.csv(to); old <- old[!old$task %in% new$task, , drop = FALSE]
    for (column in setdiff(names(new), names(old))) old[[column]] <- rep(NA, nrow(old))
    for (column in setdiff(names(old), names(new))) new[[column]] <- rep(NA, nrow(new))
    new <- rbind(old[names(new)], new)
  }
  write.csv(new, to, row.names = FALSE)
}
END
for run in "$@"; do
  (cd "$root" && gh run download "$run" -p 'bench-*' -D "$work/artifacts/$run")
  # A job that is still running, or whose machine was lost, has stored nothing
  (cd "$root" && gh run view "$run" --json jobs --jq '.jobs[].name | select(startswith("bench (")) | gsub("bench \\(|\\)"; "") | sub(", "; "-s")') |
    while read -r job; do [ -d "$work/artifacts/$run/bench-$job" ] || echo "$job: everything in run $run" >>"$work/missing.txt"; done
  for from in "$work/artifacts/$run"/bench-*-s*/; do
    label=$(basename "$from" | sed -E 's/^bench-(.*)-s[0-9]+$/\1/')
    awk -F, -v run="$run" -v label="$label" 'FNR > 1 {gsub(/"/, ""); print run "\t" label "\t" $1 "\t" $3}' "${from}ci/run_log.csv" >>"$work/scripts.tsv"
    Rscript --no-init-file "$work/lay_over.R" "$from" "$work/results/latest/$label"
  done
done
# A script counts as failed if it did in the last run that started it. A status below 0 means skipped.
awk -F'\t' '{k = $2 ": " $3} last[k] != $1 {last[k] = $1; bad[k] = 0} $4 > 0 {bad[k] = 1} END {for (k in bad) if (bad[k]) print k}' \
  "$work/scripts.tsv" | sort >>"$work/missing.txt"
commit "$work/results" "with the results of $*"
git -C "$root" archive HEAD | tar xf - -C "$work/tree"
commit "$work/tree" "$(git -C "$root" rev-parse HEAD)"

cd "$work/tree"
failed=()
(cd bench && Rscript ci_results.R "repo=$work/results" ref=HEAD fetch=FALSE) >"$work/import.log" 2>&1 || failed+=(import)
Rscript references/render.R >"$work/references.log" 2>&1 || failed+=(references)
BENCH_RESULTS="$work/results" CI_FLAGS="$work/tree/bench/ci-results/flags.csv" Rscript site/render.R >"$work/site.log" 2>&1 || failed+=(site)
if [ ${#failed[@]} -eq 0 ]; then
  echo "all pages hold with the results of $*"
else
  for part in "${failed[@]}"; do
    echo "== $part"
    grep -E -A1 '^error: while rendering|^Error \[Q' "$work/$part.log" | sed "s|$work/tree/||" | cut -c1-300 || tail -5 "$work/$part.log"
  done
fi
if [ -s "$work/missing.txt" ]; then
  echo "== no new results, so the pages were tried with older ones or none"
  cat "$work/missing.txt"
fi
[ ${#failed[@]} -eq 0 ] && [ ! -s "$work/missing.txt" ]
