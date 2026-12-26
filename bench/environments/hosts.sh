#!/usr/bin/env bash
# Are the four hosts that the pages name enough to install from a lock file? Runs templates/pipeline in the imitated
# machines of Claude and of Copilot's sandbox with only these hosts added. check/domains-r.txt has two more. Needs Docker.
# From the root of the repository; it takes the template from the last commit:
#   bash bench/environments/hosts.sh > bench/environments/results/hosts.csv
set -euo pipefail
export EXTRA_DOMAINS="p3m.dev rspm-sync.rstudio.com cdn.posit.co api.r-hub.io"
echo '"date","machine","environment","hosts_added","status","setup_s","run_s","peak_mib","denied"'
for environment in claude copilot-cloud; do
  bash check/check.sh "$environment" templates/pipeline "bash setup.sh" "rig run make" |
    jq -r --arg date "$(date +%F)" --arg machine "$(uname -m)" \
      '[$date, $machine, .environment, env.EXTRA_DOMAINS, .status, .setup_s, .run_s, .peak_mib, (.denied | join(" "))] | @csv'
done
