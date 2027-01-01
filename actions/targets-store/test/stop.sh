#!/usr/bin/env bash
# Does ../save/stop.sh end a pipeline whose step was killed, and nothing else? Needs R with targets.
set -euo pipefail
stop=$(cd "$(dirname "$0")" && pwd)/../save/stop.sh
folder=$(mktemp -d)
trap 'kill "${other:-}" 2>/dev/null || true; rm -rf "$folder"' EXIT
cd "$folder"
touch before # as ../restore does
cat >_targets.R <<'END'
library(targets)
if (nzchar(Sys.getenv("WORKERS"))) {
  tar_option_set(controller = crew::crew_controller_local(workers = 2), storage = "main", retrieval = "main")
}
list(tar_target(i, 1:60), tar_target(slow, { Sys.sleep(1); i }, pattern = map(i)))
END
built() { find _targets/objects -type f 2>/dev/null | wc -l; }
gone() { if kill -0 "$1" 2>/dev/null; then return 1; fi; }
quiet() { [ -z "$(bash "$stop" _targets "$1")" ]; }

sleep 1 # so that the files of the pipeline are newer
bash -c 'Rscript -e "targets::tar_make(reporter = \"silent\")" 2>/dev/null; true' &
step=$!
until [ "$(built)" -ge 4 ]; do sleep 0.2; done
kill "$step"
wait "$step" 2>/dev/null || true
pid=$(awk -F'|' '$1 == "pid" {print $2}' _targets/meta/process)
kill -0 "$pid"
echo "ok    the pipeline outlives its step"

said=$(bash "$stop" _targets before)
[[ $said == ::notice::* ]]
gone "$pid"
count=$(built)
sleep 2
[ "$(built)" -eq "$count" ]
echo "ok    it is stopped and builds nothing more"
Rscript -e 'left <- targets::tar_outdated(reporter = "silent", branches = TRUE)' \
  -e "stopifnot(sum(startsWith(left, 'slow_')) == 61 - $count)"
echo "ok    the next run keeps all that was built"

quiet before
echo "ok    nothing to do after that"
sleep 60 &
other=$!
printf 'name|value\npid|%s\n' "$other" >_targets/meta/process
quiet before
kill -0 "$other"
echo "ok    other programs are left alone"
