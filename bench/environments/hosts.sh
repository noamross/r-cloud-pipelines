#!/usr/bin/env bash
# Are the four hosts that the pages name enough to install from a lock file? Runs templates/pipeline in the imitated
# machines of Claude and of Copilot's sandbox with only these hosts added. check/domains-r.txt has two more.
# The second project keeps its results in a store of tarchive, a package that rig fetches from GitHub with git.
# Needs Docker and rig. From the root of the repository; it takes the template from the last commit:
#   bash bench/environments/hosts.sh > bench/environments/results/hosts.csv
set -euo pipefail
export EXTRA_DOMAINS="p3m.dev rspm-sync.rstudio.com cdn.posit.co api.r-hub.io"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git archive HEAD templates/pipeline | tar x -C "$work"
(
  cd "$work/templates/pipeline"
  rig proj add noamross/tarchive >&2
  perl -pi -e 's/^tar_option_set\($/tar_option_set(\n  repository = tarchive::tar_cas_layered(tarchive::cas_local()),/' _targets.R
  grep -q tarchive _targets.R
  git init -q
  git add -A
  git -c user.name=check -c user.email=check@example.org commit -qm "Template with tarchive"
)
echo '"date","machine","project","environment","hosts_added","status","setup_s","run_s","peak_mib","denied"'
try() { # <name of the project> <folder>
  for environment in claude copilot-cloud; do
    bash check/check.sh "$environment" "$2" "bash setup.sh" "rig run make" |
      jq -r --arg date "$(date +%F)" --arg machine "$(uname -m)" --arg project "$1" \
        '[$date, $machine, $project, .environment, env.EXTRA_DOMAINS, .status, .setup_s, .run_s, .peak_mib, (.denied | join(" "))] | @csv'
  done
}
try "template" templates/pipeline
try "template with tarchive" "$work/templates/pipeline"
