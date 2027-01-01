#!/bin/sh
# Install the packages of the matrix from rpkgs.com and run the examples of one shard, in a container with Alpine.
# Usage: alpine.sh <examples.rds> <shard> <shards>    from the root of the repository; rows for collect.R go to stdout
# The binaries need libraries of the system. ldd says which, and apk finds a package by the name of a library.
set -eu
{
  command -v R || apk add --no-cache R
  apk add --no-cache make tzdata fontconfig font-dejavu openblas # apk does not find openblas by its library
  R -s -f bench/packages/rpkgs.R
  library=$(R -s -e 'cat(.libPaths()[1])')
  find "$library" -name '*.so' -exec ldd {} \; 2>&1 | sed -n 's/^Error loading shared library \([^:]*\):.*/\1/p' |
    grep -v '^libR' | sort -u >/tmp/missing # R brings its own
  added='' absent=''
  while read -r name; do
    if apk add --no-cache "so:$name" >/dev/null 2>&1; then added="$added $name"; else absent="$absent $name"; fi
  done </tmp/missing
  echo "LIBS|added:$added|not in this Alpine:$absent"
} >&2
# Binaries with translated messages expect that R has loaded libintl. Alpine's own R does not.
if ! ldd "$(R RHOME)/lib/libR.so" 2>/dev/null | grep -q libintl; then
  apk add --no-cache libintl >&2
  export LD_PRELOAD=/usr/lib/libintl.so.8
  echo "PRELOAD|$LD_PRELOAD" >&2
fi
[ "$1" = none ] || "$(R RHOME)/bin/Rscript" bench/packages/run.R "$@"
