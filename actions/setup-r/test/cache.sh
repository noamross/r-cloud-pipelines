#!/usr/bin/env bash
# When rig.sh restores and saves the cache, and what changes its key. Needs jq, no network: rig is replaced.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d) && mkdir "$work/bin" "$work/project"
cat >"$work/bin/rig" <<'R'
#!/bin/sh
case "$*" in *dirs*) echo '{"cache_dir":"/c"}' ;; *platform*) echo '{"platform":"p"}' ;; esac
R
for name in curl tar; do printf '#!/bin/sh\n' >"$work/bin/$name"; done
command -v sha256sum >/dev/null || printf '#!/bin/sh\nshasum -a 256 "$@"\n' >"$work/bin/sha256sum"
# The checksum of the replaced download cannot be right, so leave out the comparison
# shellcheck disable=SC2016 # the text of rig.sh
sed 's/^(cd "$RUNNER_TEMP" .*sha256sum -c -)$/:/' "$here/rig.sh" >"$work/rig.sh"
grep -q '^:$' "$work/rig.sh" && cp "$here/on_path.sh" "$work/"
chmod +x "$work"/bin/*

run() { # run <cache> <runner> <event> <ref> <r-version>: prints restore, save and the key
  : >"$work/out"
  env PATH="$work/bin:$PATH" HOME="$work" RUNNER_OS=Linux RUNNER_ARCH=X64 RUNNER_TEMP="$work" GITHUB_PATH=/dev/null \
    GITHUB_OUTPUT="$work/out" DIR="$work/project" PACKAGES="${PACKAGES:-}" DEFAULT_BRANCH=main \
    CACHE="$1" RUNNER_ENVIRONMENT="$2" GITHUB_EVENT_NAME="$3" GITHUB_REF="$4" R_VERSION="${5:-}" bash "$work/rig.sh" >/dev/null
  sed -n 's/^restore=//p; s/^save=//p' "$work/out" | paste -sd' ' -
}
key() { sed -n 's/^key=//p' "$work/out"; }
is() { [ "$1" = "$2" ] || { echo "expected '$2', got '$1'" >&2; exit 1; }; }

is "$(run auto github-hosted push refs/heads/main)" 'true true'
is "$(run auto github-hosted schedule refs/heads/main)" 'true true'
is "$(run auto github-hosted push refs/heads/other)" 'true false'
is "$(run auto github-hosted pull_request refs/pull/1/merge)" 'true false'
is "$(run auto github-hosted push refs/tags/v1)" 'false false'
for event in release pull_request_target workflow_run; do is "$(run auto github-hosted $event refs/heads/main)" 'false false'; done
for event in issue_comment issues fork; do is "$(run auto github-hosted $event refs/heads/main)" 'true false'; done
is "$(run auto self-hosted push refs/heads/main)" 'false false'
is "$(run true self-hosted push refs/heads/other)" 'true true'
is "$(run false github-hosted push refs/heads/main)" 'false false'
is "$(run yes github-hosted push refs/heads/main 2>/dev/null)" ''

run auto github-hosted push refs/heads/main >/dev/null; first=$(key)
is "$(sed -n 's/^path=//p' "$work/out")" '/c/built/*/*/*/*.*'
[[ $first = "$(sed -n 's/^prefix=//p' "$work/out")"* ]]
echo 'Package: a' >"$work/project/DESCRIPTION"; run auto github-hosted push refs/heads/main >/dev/null; second=$(key)
[ "$first" != "$second" ]
PACKAGES=covr run auto github-hosted push refs/heads/main >/dev/null; [ "$second" != "$(key)" ]
# Builds for R-devel are not taken from an earlier week
run auto github-hosted push refs/heads/main devel >/dev/null
[[ $(sed -n 's/^prefix=//p' "$work/out") = *devel-"$(date -u +%GW%V)"- ]]
echo ok
