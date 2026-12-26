#!/usr/bin/env bash
# Writes webr/generated/ from R/ and example.R, and fails if example.R fails.
set -euo pipefail
cd "$(dirname "$0")"
files=$(grep -lE '^answer *(<-|=)' R/* || true)
if [ "$(grep -c . <<<"$files")" != 1 ]; then
  echo "Exactly one file in R/ must define answer(). Found: ${files//$'\n'/, }" >&2
  exit 1
fi
log=$(mktemp)
stage=$PWD/stage
trap 'rm -rf "$log" "$stage"' EXIT
rm -rf "$stage"
mkdir stage
cp -R R example.R stage/
cd webr
status=0
node build.mjs --repo ../stage --script example.R 2>"$log" || status=$?
cat "$log" >&2
[ "$status" = 0 ] || exit "$status"
if grep -q '^ERROR:' "$log"; then exit 1; fi
