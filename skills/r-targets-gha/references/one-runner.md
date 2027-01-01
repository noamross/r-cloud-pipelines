# One runner that keeps its results

**When this matters.** A {targets} pipeline has to run in GitHub Actions, on a schedule or by hand, and each run should build only what is out of date. Start here. Go to `several-runners.md` only if this is too slow.

## The workflow

`.github/workflows/pipeline.yml`:

``` yaml
name: Pipeline
on:
  workflow_dispatch:
  schedule:
    - cron: '17 5 * * *' # every day at 05:17 UTC

permissions:
  contents: read

concurrency: # one run at a time, so that each builds on the results of the last one
  group: targets-${{ github.ref }}

jobs:
  pipeline:
    runs-on: ubuntu-latest
    timeout-minutes: 60 # up to 360
    steps:
      - uses: actions/checkout@v6
      - uses: noamross/r-cloud-pipelines/actions/setup-r@v0
      # Quarto reports need Quarto: uses: quarto-dev/quarto-actions/setup@v2
      - uses: noamross/r-cloud-pipelines/actions/targets-store/restore@v0
        with:
          also: output # what targets write outside _targets/
      - run: Rscript -e 'targets::tar_make()'
        timeout-minutes: 50 # less than the job has, so that there is time to save
      - uses: noamross/r-cloud-pipelines/actions/targets-store/save@v0
        if: always()
        with:
          also: output
      - uses: actions/upload-artifact@v7
        with:
          name: output
          path: output
```

What each part is for:

- **`concurrency`**: two runs at once restore the same store, and one of the two sets of results is lost. A run that waits is replaced by a newer one that waits.[^1]
- **`timeout-minutes` on the step**: a job that reaches its own limit may not get to the save. When a step reaches its limit, later steps with `if: always()` still run. The pipeline may still run then, because `tar_make()` works in a process of its own: `save` stops that process, then saves (on Linux and macOS, not on Windows). For hours of work, take 360 for the job, the most that GitHub allows, and 330 for the step. The next run goes on where this one stopped.
- **`if: always()`** on the save: without it, a failed target throws away everything that was built before it.
- **`also`**: `save` keeps only `_targets/`. Name every other folder or file that targets write, the same in `restore` and `save`, one per line. Delete both blocks if there is none. A file that is not kept makes its target run again in every run. **A change of `also`, `path` or `name` means that the saved store is not found**, and the next run builds everything.
- **`upload-artifact`**: results for people. The cache cannot be downloaded from the page of the run.

R and the packages come from `rproj.lock`, `renv.lock` or `DESCRIPTION` (`setting-up-r.md`). The least that works is a `DESCRIPTION`:

```dcf
Package: pipeline
Version: 0.0.1
Imports:
    targets
```

The repository `r-cloud-pipelines` has a ready project in `templates/pipeline/`, which installs with `bash setup.sh` and runs with `rig run make`.

## Schedules

- A schedule counts only on the default branch.[^2] So does the button that starts a workflow by hand.[^3]
- Runs can be late or be dropped, mostly at the start of an hour.[^4] Choose an odd minute.
- A public repository without activity gets its schedules switched off.[^5] GitHub does not say whether commits made by a workflow count. Look at the page "Actions" from time to time.
- GitHub deletes cache entries that were not used for 7 days.[^6] A run less often than that starts from nothing. Run more often (a run with nothing to do still counts as use), or keep the results elsewhere (`keeping-results.md`). A repository has 10 GB of cache in all.[^7]
- **{targets} does not know that data on the web has changed.** A scheduled run then does nothing, without an error. Give the target that fetches the data `cue = tar_cue(mode = "always")`: it runs every time, and what follows runs only if its value changed.

``` r
list(
  tar_target(raw, fetch_data(), cue = tar_cue(mode = "always")),
  tar_target(model, fit_model(raw))
)
```

## Deploying and other side effects

Keep them out of the pipeline. A target that uploads or sends something is skipped when its input did not change, and runs again when the store is lost. Put a step after `save` instead. A step runs only if all steps before it ended well, unless its `if:` contains `always()` or `failure()`.

``` yaml
      - run: Rscript deploy.R # safe to repeat
        if: github.ref == 'refs/heads/main'
```

To keep results in the repository as well, commit them in a step after `save` and before a deployment. The job then needs `permissions:` with `contents: write`.

``` yaml
      - name: Commit the results
        if: github.ref == 'refs/heads/main'
        run: |
          git config user.name "github-actions[bot]"
          git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
          git add output
          git diff --cached --quiet && exit 0 # nothing new
          git commit -m "Results of the pipeline"
          git pull --rebase # somebody may have pushed during the run
          git push
```

The `save` step has an output `saved`, which is `true` if anything was built or failed. Do not make a deployment depend on it alone: after a deployment that failed, the next run builds nothing and would skip it.

## What it costs

| Run                | Seconds to restore, run and save |
|:-------------------|:---------------------------------|
| first              | 4.3 to 8.1 s                     |
| nothing changed    | 3.9 to 5.7 s                     |
| last step changed  | 3.6 to 8.5 s                     |
| first step changed | 7.6 to 8.5 s                     |

Stores of up to 501 MB, targets that take almost no time, `ubuntu-latest`. Setting up R comes on top. Source: measurements `stores/keep.csv`, GitHub Actions, 2026-12-25.

Public repositories pay nothing for standard runners.[^8] In a private one each job is billed by the minute, also a run with nothing to do.

## Traps

- One `concurrency` group and one store per pipeline. A second workflow that restores the same `name` needs the same group, whatever its file is called.
- A new branch starts with the store of the default branch, and its own saves are not seen there.[^9]
- **In a public repository others can read what a run leaves behind.** Anybody with a GitHub account can download the uploaded `output`,[^10] and whoever can open a pull request can read the saved store.[^11] Neither may hold confidential data or secrets, also not in the value of a target.
- Input files that are too large or too secret for git need another way onto the runner. The store is not for them.
- On a runner with several processors, local workers (`crew::crew_controller_local()`) are often enough. Try them before extra runners.

[^1]: Source: <https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency> (retrieved 2026-12-26; any existing `pending` job or workflow run in the same group is canceled and replaced.).

[^2]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule> (retrieved 2026-12-26; Scheduled workflows will only run on the default branch.).

[^3]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflow_dispatch> (retrieved 2026-12-25; This event will only trigger a workflow run if the workflow file exists on the default branch.).

[^4]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule> (retrieved 2026-12-26; If the load is sufficiently high enough, some queued jobs may be dropped.).

[^5]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule> (retrieved 2026-12-26; In a public repository, scheduled workflows are automatically disabled when no repository activity has occurred in 60 days.).

[^6]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits> (retrieved 2026-12-25; remove any cache entries that have not been accessed in over 7 days).

[^7]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits> (retrieved 2026-12-25; By default, the limit is 10 GB per repository).

[^8]: Source: <https://docs.github.com/en/billing/concepts/product-billing/github-actions> (retrieved 2026-12-25; Standard GitHub-hosted runners in public repositories.).

[^9]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching> (retrieved 2026-12-25; Workflow runs can restore caches created in either the current branch or the default branch).

[^10]: Source: <https://docs.github.com/en/actions/how-tos/manage-workflow-runs/download-workflow-artifacts> (retrieved 2026-12-26; People who are signed into GitHub and have read access to a repository can download workflow artifacts.).

[^11]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching> (retrieved 2026-12-26; Anyone who can open a pull request against your repository can read the contents of caches in the base branch.).
