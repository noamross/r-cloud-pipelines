# Runs that break, and runs that build everything again

**When this matters.** A run failed, was cancelled or reached its time limit, or it built what an earlier run had built already.

## What survives

Tried on purpose with a pipeline of 97 tasks on several runners, with a version of the workflows that kept the store in the same way:

| What happened | What followed |
|----|----|
| The whole run was cancelled | the store was saved; the next run did the other 49 tasks |
| The step of the pipeline reached `timeout-minutes` | the store was saved; the next run did the other 49 tasks |
| Extra runners were cancelled | their tasks ran again elsewhere, and new runners came |
| The next run started before the store was saved | it found nothing and did all 97 tasks. `concurrency` prevents this |

Source: measurements `runners/pipeline_runs.csv`, GitHub Actions, 2026-12-25.

A runner that vanishes without closing its connection may not be noticed. The `timeout-minutes` of the step ends such a run, and the next one continues.

## It built everything again

Look at the step `restore` in the log of the run, and at what is saved:

``` sh
gh cache list --key targets--
```

| Cause | How to tell | Repair |
|----|----|----|
| The entry was not used for 7 days, or the repository went over its 10 GB[^1] | no entry of this name in the list | run more often, or another store (`keeping-results.md`) |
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

[^1]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits> (retrieved 2026-12-25; remove any cache entries that have not been accessed in over 7 days).
