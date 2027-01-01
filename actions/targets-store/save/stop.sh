#!/usr/bin/env bash
# Ends a pipeline that goes on although its step is over. GitHub ends only the program of a step that is cancelled or
# over its time limit, and tar_make() works in a process of its own. What is built after the store was packed is lost,
# and a folder that changes while it is packed may not arrive.
# On Windows it finds no process, because the numbers of Git Bash are not those of Windows.
# Usage: stop.sh <store> <file that is older than this run>
set -euo pipefail
process=$1/meta/process
[ "$process" -nt "$2" ] || exit 0 # from an earlier run, on another machine
pid=$(awk -F'|' '$1 == "pid" {print $2}' "$process")
# Slim images have no ps, macOS has no /proc
program=$(cat "/proc/$pid/comm" 2>/dev/null || ps -o comm= -p "$pid" 2>/dev/null) || exit 0
[[ $program == *R ]] || exit 0
echo "::notice::The pipeline still ran after its step had ended. It is stopped now, and what it has built is saved."
# Not SIGINT: with workers of crew, targets goes on after it.
kill "$pid"
for _ in $(seq 50); do
  kill -0 "$pid" 2>/dev/null || exit 0
  sleep 0.2
done
kill -KILL "$pid" 2>/dev/null || true
