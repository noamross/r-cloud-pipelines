# tarchive and crew.gha

**When this matters.** Results of a {targets} pipeline should be shared between computers or runs ([tarchive](https://github.com/noamross/tarchive)), or its tasks should run on several runners of GitHub Actions ([crew.gha](https://github.com/noamross/crew.gha)). Each works without the other. Both are our own young packages, not on CRAN.

| Package | Does | Does not |
|----|----|----|
| tarchive | keeps every result under a hash of its content in several places: a folder, S3, a GitHub release, the cache of GitHub Actions | run anything; move the metadata `_targets/meta/meta`, which says which result belongs to which code |
| crew.gha | starts more runners while tasks wait, as a controller of {crew}; local workers elsewhere | keep results between runs; give runners a common disk |

## The least code: tarchive

``` r
# _targets.R
library(targets)
tar_option_set(
  repository = tarchive::tar_cas_layered(
    tarchive::cas_local(),
    tarchive::cas_actions_cache() # left out, with a message, outside GitHub Actions
  )
)
list(tar_target(x, 1:10), tar_target(total, sum(x)))
```

Install with `Remotes: noamross/tarchive` in `DESCRIPTION`, or `rig proj add noamross/tarchive`. S3 also needs the package paws.storage, releases need gh. Targets that only name a file that you edit need `repository = "local"`, and a target cannot return a folder. A change of the layers builds everything again, unless `cue = tar_cue(repository = FALSE)` is set. So name all of them from the start.

The cache of GitHub Actions is visible only to actions. In a workflow, `cache-token: 'true'` on our `targets-store/restore` passes it on to later steps, which can then read and write the caches of the branch:

``` yaml
      - uses: noamross/r-cloud-pipelines/actions/targets-store/restore@main
        with:
          cache-token: 'true'
```

On one runner this is rarely worth it: leave `cas_actions_cache()` out, and `targets-store` keeps the whole store. One entry for each target was far slower than one entry for the whole store when results are many and small: 3 min against 4.3 s for a first run. Source: measurements `stores/keep.csv`, GitHub Actions, 2026-12-25. Which store for which case: `keeping-results.md`.

## The least code: crew.gha

``` r
# _targets.R
library(targets)
tar_option_set(
  controller = crew.gha::crew_controller_gha(workers = 16),
  storage = "main",
  retrieval = "main"
)
list(tar_target(n, 1:4), tar_target(square, n^2, pattern = map(n)))
```

`crew.gha::use_crew_gha()` writes the two workflows. It stops if there is a `pipeline.yml` already. Targets that write files need `deployment = "main"`. The setup is in the skill `r-targets-gha`, if it is installed.

## Both together

With a store that all runners reach, workers read and write results themselves, so large results do not all pass through the runner of the pipeline:

``` r
# _targets.R
library(targets)
tar_option_set(
  controller = crew.gha::crew_controller_gha(workers = 16),
  repository = tarchive::tar_cas_layered(
    tarchive::cas_local("~/targets-cas"), # outside _targets/, see below
    tarchive::cas_actions_cache(),
    upload = "now" # other runners need the results at once
  ),
  storage = "worker",
  retrieval = "worker"
)
list(tar_target(n, 1:4), tar_target(square, n^2, pattern = map(n)))
```

- Both workflows need the token of the cache. In `pipeline.yml` set `cache-token: 'true'` on `restore`. In `crew-worker.yml` add this step before the step of crew.gha:

``` yaml
      - uses: actions/github-script@v9
        with:
          script: |
            core.setSecret(process.env.ACTIONS_RUNTIME_TOKEN)
            for (const name of ['ACTIONS_RUNTIME_TOKEN', 'ACTIONS_RESULTS_URL']) core.exportVariable(name, process.env[name])
```

- Keep `targets-store`: it carries the metadata from run to run. **Give `cas_local()` a folder outside `_targets/`.** Without one it uses `_targets/cas`, and `targets-store` saves all results a second time, again in every run that builds something. That fills the cache. With a folder outside, each runner fetches only the results that it needs.
- Do not expect speed at first. With 48 results of 10 MB it took 107 s with the common store and 112 s without, in one run each. The run with the store also had 48 more targets, which read the results.[^1]
- GitHub takes 200 new cache entries per minute and repository.[^2] A pipeline with thousands of targets waits.

## Not tested

- tarchive with Amazon S3 or Cloudflare R2 themselves (tested with the S3 server versitygw).
- crew.gha with Tailscale, with macOS or Windows as extra runners, in private repositories, in runs for pull requests.
- Both together with another layer than the cache of GitHub Actions. With `cas_local()` outside `_targets/` they were tried on one computer; the runs on GitHub used `_targets/cas`.

## Traps

- The default tunnel of crew.gha is not for confidential data. In a public repository the cache is not either: whoever can open a pull request can read it.[^3]
- Reading an R object can run code. Use only stores and metadata of people you trust. Scripts that read results outside a pipeline need the environment variable `TAR_ASK=false`.
- The cache deletes what was not used for 7 days.[^4] For results that must last, add a layer after it.

[^1]: Source: <https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md> (retrieved 2026-12-26; \| the same, workers use a common store \| \[51892620476\](https://github.com/noamross/crew.gha/actions/runs/51892620476) \| 99 \| 0 \| 107 \| 48 more targets read the results, 16 of them on another runner \|).

[^2]: Source: <https://docs.github.com/en/actions/reference/limits#existing-system-limits> (retrieved 2026-12-25; Uploads per minute 200 per minute).

[^3]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching> (retrieved 2026-12-26; Anyone who can open a pull request against your repository can read the contents of caches in the base branch.).

[^4]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits> (retrieved 2026-12-25; remove any cache entries that have not been accessed in over 7 days).
