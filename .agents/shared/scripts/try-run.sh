#!/usr/bin/env bash
# Do the pages hold with the results of a run of benchmarks.yml that `latest/` does not have, for example the run of a
# branch with a new topic? Lays its results over a copy of the branch bench-results, renders references/ and site/ of
# the last commit with them, and prints the statements that fail. Writes to a temporary folder only.
# usage: try-run.sh <run id>...      (a later run goes over an earlier one; KEEP=<folder> keeps the copy)
# Needs gh, q2, and the R packages of bench/ and site/.
set -euo pipefail
[ $# -gt 0 ] || { sed -n '2,6p' "$0"; exit 2; }
root=$(git rev-parse --show-toplevel)
work=${KEEP:-}
[ -n "$work" ] || { work=$(mktemp -d); trap 'rm -rf "$work"' EXIT; }
mkdir -p "$work/results" "$work/tree"
work=$(cd "$work" && pwd)
libraries() { (cd "$root/$1" && Rscript -e 'cat(.libPaths(), sep = .Platform$path.sep)' 2>/dev/null); }
R_LIBS="$(libraries bench):$(libraries site)"
export R_LIBS
commit() { git -C "$1" init -q && git -C "$1" add -A && git -C "$1" -c user.name=try -c user.email=try@example.org commit -qm "$2"; }

git -C "$root" fetch -q origin bench-results:refs/remotes/origin/bench-results || echo "not fetched: taking origin/bench-results as it is here" >&2
git -C "$root" archive origin/bench-results | tar xf - -C "$work/results"
for run in "$@"; do
  (cd "$root" && gh run download "$run" -p 'bench-*' -D "$work/artifacts/$run")
  for from in "$work/artifacts/$run"/bench-*-s*/; do
    label=$(basename "$from" | sed -E 's/^bench-(.*)-s[0-9]+$/\1/')
    mkdir -p "$work/results/latest/$label"
    for results in "$from"*/results; do
      mkdir -p "$work/results/latest/$label/${results#"$from"}"
      cp -R "$results/." "$work/results/latest/$label/${results#"$from"}/"
    done
  done
done
commit "$work/results" "with the results of $*"
git -C "$root" archive HEAD | tar xf - -C "$work/tree"
commit "$work/tree" "$(git -C "$root" rev-parse HEAD)"

cd "$work/tree"
failed=()
(cd bench && Rscript ci_results.R "repo=$work/results" ref=HEAD fetch=FALSE) >"$work/import.log" 2>&1 || failed+=(import)
Rscript references/render.R >"$work/references.log" 2>&1 || failed+=(references)
BENCH_RESULTS="$work/results" CI_FLAGS="$work/tree/bench/ci-results/flags.csv" Rscript site/render.R >"$work/site.log" 2>&1 || failed+=(site)
if [ ${#failed[@]} -eq 0 ]; then
  echo "ok: all pages hold with the results of $*"
else
  for part in "${failed[@]}"; do
    echo "== $part"
    grep -E -A1 '^error: while rendering|^Error \[Q' "$work/$part.log" | sed "s|$work/tree/||" | cut -c1-300 || tail -5 "$work/$part.log"
  done
  exit 1
fi
