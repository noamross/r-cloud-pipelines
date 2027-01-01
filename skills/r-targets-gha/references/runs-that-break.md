# Runs that break, and runs that build everything again

**When this matters.** A run failed, was cancelled or reached its time limit, or it built what an earlier run had built already.

## What survives

Tried on purpose on GitHub, with crew.gha, `actions/targets-store` and a pipeline of 50 targets, one run for each case:

| What happened | What followed |
|----|----|
| The whole run was cancelled | the store was saved; the next run built 28 targets. 25 were built before, and a few of the last ones were built again[^1] |
| The step of the pipeline reached `timeout-minutes` | the store was saved; the next run built the other 25 targets[^2] |
| Extra runners were cancelled | their tasks ran again elsewhere, new runners came, and all targets were built[^3] |

After a cancelled step, or one over its time limit, the process of the pipeline can go on. `save` stops it first, so that the folder does not change while it is packed (on Linux and macOS, not on Windows). What was not finished runs again next time.

Without `concurrency` it can go wrong. In an earlier test, before crew.gha existed, the next run started before the store was saved. It found nothing and did all 97 tasks again. Source: measurements `runners/pipeline_runs.csv`, GitHub Actions, 2026-12-25.

A runner that vanishes without closing its connection may not be noticed. The `timeout-minutes` of the step ends such a run, and the next one continues.

## It built everything again

Look at the step `restore` in the log of the run, and at what is saved:

``` sh
gh cache list --key targets--
```

| Cause | How to tell | Repair |
|----|----|----|
| The entry was not used for 7 days, or the repository went over its 10 GB[^4] | no entry of this name in the list | run more often, or another store (`keeping-results.md`) |
| `also`, `path` or `name` changed, or differ between `restore` and `save` | entries exist, `restore` finds none | the same values in both; one full run after a change |
| Another branch | the entry belongs to a branch that is not this one or the default one | run on the default branch first |
| The last run did not save | the step `save` is missing, skipped or failed | `if: always()`, a time limit on the pipeline step |
| Only some targets run each time | they write files that are not in `also` | add the folders to `also` |
| {targets} itself finds them out of date | `tar_outdated()` on your computer lists them too | not a matter of the workflow |

## Messages of the actions

- `There is a saved store, but its download failed. Run the job again.` The `restore` step stops so that a full run does not hide the store that exists.
- `The store was not saved. The warnings above say why.` Often too many uploads in a minute, or a run that may only read the cache (`pull_request_target`, `issue_comment`, `workflow_run`).
- `No _targets/meta/progress, so nothing is saved.` `path` does not point to the store, or the pipeline never ran.

The page of the run says how many targets were built, which failed and why, and which took longest.

## Start from nothing on purpose

Delete the saved stores, **only after the user said yes**: they may hold results that cannot be made again.

``` sh
gh cache list --key targets-- --json key --jq '.[].key'
# gh cache delete <key>
```

## Traps

- A run that ends well can still have warnings that matter: no extra runners, no saved store.
- `tar_make()` stops at the first error by default, and what waits is not built. `tar_option_set(error = "null")` builds the rest, but the run then ends well: check `tar_meta(fields = error)`.

[^1]: Source: <https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md> (retrieved 2026-12-26; \| continued \| \[51897365302\](https://github.com/noamross/crew.gha/actions/runs/51897365302) \| 28 \| 22 \| 74 \| \|).

[^2]: Source: <https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md> (retrieved 2026-12-26; \| continued \| \[51891300603\](https://github.com/noamross/crew.gha/actions/runs/51891300603) \| 25 \| 25 \| 60 \| \|).

[^3]: Source: <https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md> (retrieved 2026-12-26; \| the same, commit `4c2bf0a` \| \[51899512596\](https://github.com/noamross/crew.gha/actions/runs/51899512596) \| 50 \| 0 \| 133 \| three new ones, their first tasks 38 s after the loss \|).

[^4]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits> (retrieved 2026-12-25; remove any cache entries that have not been accessed in over 7 days).
