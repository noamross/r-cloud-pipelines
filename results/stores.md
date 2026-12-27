# Stores in layers with tarchive

[tarchive](https://github.com/noamross/tarchive) keeps each result of a [\{targets\}](https://books.ropensci.org/targets/) pipeline under a hash of its content in several places at once: a folder, an S3 bucket, a GitHub release, the cache of GitHub Actions. Another computer takes finished results from there and builds only what changed: in a test with [15 small results](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests) and one of [30 MB](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests), a machine that had only the metadata was done in [0.7 to 1.9 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests) from the Actions cache and [1.7 to 3.0 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests) from a release.

It begins where results have to leave one computer. For branches and worktrees on one computer, [the store of \{targets\} itself](../faster/iteration.md#going-back-to-an-earlier-version) is enough, and [another page](index.md) compares all the ways. tarchive is a young package of ours, on GitHub and not on CRAN.

## What others can read

In a public repository, `cas_release()` publishes every result as soon as it is uploaded, also the results of targets that only read raw data. Whoever can open a pull request can [read the Actions caches](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching) of the base branch. A target whose result must stay private gets `repository = "local"`; keep confidential results out of both places.

Reading an R object can run code: use only stores and metadata of people you trust.

## The smallest definition

```{.r .code-overflow-wrap}
pak::pak("noamross/tarchive")
# for S3:       install.packages("paws.storage")
# for releases: install.packages("gh")
```

Put both, tarchive and the package for your store, into the lock file too, or the next machine installs tarchive alone and the store stops. In a rig project, `rig proj add noamross/tarchive paws.storage` does all of it.

```{.r .code-overflow-wrap}
# _targets.R
library(targets)
tar_option_set(
  repository = tarchive::tar_cas_layered(
    tarchive::cas_local(), # the folder cas/ in the store
    tarchive::cas_s3("my-bucket", prefix = "my-project")
  )
)
list(
  tar_target(data_file, "data.csv", format = "file", repository = "local"), # a file you edit
  tar_target(data, read.csv(data_file)),
  tar_target(model, lm(y ~ x, data))
)
```

`tar_make()` works as before. **Every file that you edit yourself needs `repository = "local"`.** Otherwise \{targets\} does not notice your edits, and can write the old version over them. A target cannot return a folder.

## How layers are read and written

| Layer                 | Who can use it                                                      | It needs                    |
| --------------------- | ------------------------------------------------------------------- | --------------------------- |
| `cas_local()`         | you, or all with access to the folder                               | nothing                     |
| `cas_s3()`            | all with credentials, Amazon S3 or a compatible service             | a bucket and `paws.storage` |
| `cas_release()`       | all who can read the repository, without an account if it is public | `gh`, and a token to store  |
| `cas_actions_cache()` | runs of GitHub Actions in the repository                            | one setting in the workflow |

: The four layers {.caption-top .table}

* `cas_local("~/targets-cas")` shares one folder between copies of a project.
* A release takes at most [1000 files](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas), each under [2 GiB](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas). Without a token, GitHub allows [60 requests per hour](https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api).
* A result is read from the first layer that has it, so name the nearest first. What comes from farther away is checked against its hash, and the local folder keeps a copy.
* Put `cas_local()` before any remote layer: results wait there until they are sent.
* A layer that you cannot use where you are (no credentials, not in GitHub Actions) is left out with a message. So one definition serves a laptop, a colleague and CI. Credentials that are there but do not work stop the pipeline; `TARCHIVE_OFFLINE=true` works without the remote layers.
* In the cloud sessions of Claude and Copilot, the host of a store [may have to be allowed](../agents/index.md#start-with-finished-results) first.
* **Name all layers from the start.** \{targets\} compares the definition as text, so a changed layer, path, bucket or prefix builds everything again. (Changing only `repository` to `"local"` did that in a test; the same store in another folder did not.) `upload =` and the limits of a layer can change at any time.
* To add a layer later without that, set `cue = tar_cue(repository = FALSE)` (tarchive 0.0.0.9001 or later). The results that exist are not sent to the new layer.
* Put no secret into the definition: its text is in the metadata that you share.

For S3, credentials come from where Amazon's tools look (`AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`, `~/.aws`, the machine's role). For Cloudflare R2 add `endpoint = "https://<account id>.r2.cloudflarestorage.com"`; for Tigris `endpoint = "https://t3.storage.dev", region = "auto"`.

## Metadata {#metadata}

The layers hold results. The file `_targets/meta/meta` says which result belongs to which target, so it has to travel too: send the results first (`tarchive::cas_push()`), then commit and push the file. A line `_targets/` in `.gitignore` hides it, so replace that line:

```{.sh .code-overflow-wrap}
# .gitignore
_targets/*
!_targets/meta
_targets/meta/*
!_targets/meta/meta
```

```{.sh .code-overflow-wrap}
# .gitattributes: no conflict when two branches both built something
_targets/meta/meta merge=union
```

The first time, commit the file only after a build with the new store: older metadata names results that no layer has. To check the whole setup, run `Rscript -e 'targets::tar_outdated()'` in a second, empty checkout. `character(0)` means that nothing has to be built. Scripts that read results outside a pipeline need `TAR_ASK=false`.

A job that cannot commit, such as a scheduled container, can keep the metadata in the bucket too:

```{.r .code-overflow-wrap}
tar_option_set(
  repository = tarchive::tar_cas_layered(
    tarchive::cas_local(),
    tarchive::cas_s3("my-bucket", prefix = "my-project"),
    upload = "now" # results are in the bucket before the metadata names them
  ),
  repository_meta = "aws",
  resources = tar_resources(aws = tar_resources_aws(bucket = "my-bucket", prefix = "my-project"))
)
```

The job runs `targets::tar_meta_download()` before `tar_make()`. Run one job at a time, and do not commit the metadata as well. For a service other than Amazon's, `tar_resources_aws()` also needs `endpoint`, `region` and `s3_force_path_style = TRUE`.

## Uploads and the time of the pipeline

| `upload =`          | Results are sent                                                 | For                                                            |
| ------------------- | ---------------------------------------------------------------- | -------------------------------------------------------------- |
| `"after"` (default) | at the end of `tar_make()`, also if a target failed              | most projects                                                  |
| `"background"`      | by another process while the pipeline works, the rest at the end | long runs, large results                                       |
| `"now"`             | inside each target, which waits                                  | workers on other computers, machines that can stop at any time |
| `"manual"`          | when you call `cas_push()`                                       | slow or metered connections                                    |

: When results are sent {.caption-top .table}

All but `"now"` need `cas_local()` as the first place, where results wait. Without it `"now"` is the default.

**An upload that fails does not fail `tar_make()`.** What is left stays on a list in the store. In CI, and before you share metadata, run `Rscript -e 'tarchive::cas_push()'`: it stops with an error if something could not be sent. On a machine that disappears, do it before it does.

| Seconds for                                                | Actions cache                                                                                                                        | Release                                                                                                                                     |
| ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------- |
| `tar_make()` with `upload = "manual"`, which sends nothing | [8.6 to 9.4 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests)   | [9.3 to 12.3 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests)         |
| `cas_push()` after it                                      | [2.1 to 5.7 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests)   | [6.0 to 7.4, once 80 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests) |
| `tar_make()` with `"after"`                                | [10.8 to 14.1 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests) | [14.3 to 32.2 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests)        |
| `tar_make()` with `"background"`                           | [9.9 to 17.1 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests)  | [20.6 to 28.5 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests)        |
| `tar_make()` with `"now"`                                  | [12.2 to 21.0 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests) | [22.9 to 39.9 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests)        |
| Another machine: `tar_make()` with nothing to build        | [0.7 to 1.9 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests)   | [1.7 to 3.0 s](https://github.com/noamross/tarchive/blob/959adaeebb4e481d41aa8d5f1268f1298d8aede9/docs/architecture.md#live-tests)          |

: 15 small results and one of 30 MB on GitHub's runners, lowest and highest of 4 runs, with the first version of tarchive. Each entry links to the page that lists the runs {.caption-top .table}

The first row is a run that sends nothing: what the other ways of `tar_make()` take beyond it is the price of uploading during the run. GitHub takes files for a release with very different speed.

## In GitHub Actions

With a bucket or a release, put a `cas_push()` step between the run and [the steps that keep `_targets/`](index.md#copy-the-two-steps), which carry the metadata and the list of what still has to be sent:

```{.yaml .code-overflow-wrap}
      - run: Rscript -e 'targets::tar_make()'
        timeout-minutes: 300
      - run: Rscript -e 'tarchive::cas_push()'
        if: always()
```

Both R steps need the credentials in `env:`: `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` from secrets, or `GITHUB_PAT: ${{ secrets.GITHUB_TOKEN }}` with `permissions: contents: write` for a release. Pull requests from forks get no secrets, so exclude them from the `cas_push()` step.

The layer `cas_actions_cache()` needs `cache-token: 'true'` on the `restore` step. Every later step can then read and write the caches of the branch, so leave it out with other layers. Give `cas_local()` a folder outside `_targets/`, or all results are saved twice.

[On several runners](../pipelines/several.md) with a common layer, set `upload = "now"`, `storage = "worker"` and `retrieval = "worker"`, and give the workers the same access as the pipeline.

## When one entry per target pays

On one runner, mostly it does not: keep [`_targets/` as one entry](index.md#what-each-way-costs-in-seconds).

::: {layout-align="left"}

::: {.cell-output-display}

| Results                      | Kept as                     | First run  | Nothing changed | Last step changed | First step changed |
| :--------------------------- | :-------------------------- | ---------: | --------------: | ----------------: | -----------------: |
| 20 of 25 MB                  | Folder in the cache         | 8.1 s      | 5.7 s           | 7.8 s             | 8.5 s              |
| 20 of 25 MB                  | Folder as artifact          | 8.4 s      | 11 s            | 22 s              | 14 s               |
| 20 of 25 MB                  | One entry per target        | 71 to 85 s | 3.0 to 3.5 s    | 3.6 to 4.8 s      | 12 to 38 s         |
| 300 of 10 kB and 10 of 25 MB | Folder in the cache         | 5.7 s      | 4.5 s           | 8.5 s             | 7.7 s              |
| 300 of 10 kB and 10 of 25 MB | Large targets one per entry | 14 to 50 s | 4.0 to 4.2 s    | 2.7 to 6.7 s      | 9.3 to 24 s        |
| 500 of 10 kB and 1 of 25 MB  | Folder in the cache         | 4.3 s      | 3.9 s           | 3.6 s             | 7.6 s              |
| 500 of 10 kB and 1 of 25 MB  | Folder as artifact          | 5.1 s      | 5.0 s           | 6.1 s             | 6.5 s              |
| 500 of 10 kB and 1 of 25 MB  | One entry per target        | 3 min      | 5.3 s           | 4.8 s             | 3 min              |

: Time to restore the store, run a pipeline whose targets take almost no time, and save, on `ubuntu-latest`. One or two runs of each; a range covers two runs, between which the upload code changed. "First step changed" changes one small and one large result. The entries per target were made with test functions, before tarchive existed. Source: measurements `stores/keep.csv`, GitHub Actions, 2026-12-25. {.caption-top .table}

:::

:::

* **The upload quota can be used up.** GitHub takes [200 new entries per minute](https://docs.github.com/en/actions/reference/limits#existing-system-limits) and repository, shared with every job that saves a cache. A burst of 320 entries went through in 23 s to 2 min, over 3 runs. Source: measurements `stores/store.csv`, GitHub Actions, 2026-12-25. In two pipeline runs, while another test had used up the quota, the store was not saved although the step stayed green (runs [51848897382](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51848897382.txt) and [51849746323](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/logs/raw/runners/51849746323.txt)). The `save` action now fails then.
* More entries than the quota allows wait, so the first run of a pipeline with thousands of targets is slow. Keep small targets in the folder with `repository = "local"`.

## Results with a paper {#results-with-a-paper}

**An archive of code and store** needs no service later and no account to read:

1.  Run `tar_make()` and check that `tar_outdated()` is empty.
2.  Pack what git tracks, `_targets/meta/meta`, `_targets/objects/` and the current results from `_targets/cas/`. With a content-addressed store, results that are only in another layer have to be fetched first. Do not pack the whole folder: ignored files can hold secrets, and `_targets/cas` holds old results too.
3.  Read the list of files. **The archive holds the result of every target**, also of those that only read raw data.
4.  Unpack into an empty folder and run `tar_outdated()` there without credentials.

Readers need the same packages, so ship the lock file, and run `TAR_ASK=false Rscript -e 'targets::tar_read(model)'`, which runs code from your metadata. Put the main results beside the archive as plain files (`.rds`, CSV) too.

**For a DOI,** upload the archive to Zenodo, which [registers one](https://help.zenodo.org/docs/deposit/about-records/) for each record: up to [50 GB per record](https://help.zenodo.org/docs/deposit/manage-files/) and [100 files per record](https://help.zenodo.org/docs/deposit/manage-files/), changeable for [30 days](https://help.zenodo.org/docs/deposit/manage-files/). Its GitHub connection archives [only the source code](https://github.com/zenodo/zenodo/issues/1235) of a release, not the store.

**Readers who take results one by one:** with `cas_release("owner/name")` in the definition from the first build on, whoever has the code, the metadata and access to the repository gets results as they are read. Keep the release, and put no limits on it. Reading without a token is not tested against GitHub. A repository with [immutable releases](https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases) does not allow files to be added later, so this is not expected to work there. A bucket through `cas_s3()` does not serve readers without credentials.

## Upkeep

Each new version of a result is one more file. Nothing is deleted unless you ask:

```{.r .code-overflow-wrap}
folder <- tarchive::cas_local("~/targets-cas")
tarchive::cas_purge(folder) # a dry run: lists what no target of this store uses
# tarchive::cas_purge(folder, dry_run = FALSE) # deletes it
# tarchive::cas_status() # per layer: results named, stored, waiting
```

* **A purge deletes all that the named stores do not use**, by default only the current one. In a shared folder or bucket that includes what other branches and projects use. Name their stores in `keep =`.
* Get the newest metadata first, purge after a run without errors, and not while a pipeline runs. With `error = "null"`, the last good result of a failed target goes too.
* Limits delete by themselves at the end of a run that built something: `cas_local(max_size = 20e9)`, `cas_s3(..., max_days = 90)`, `cas_release(..., max_n = 900)`. What the running pipeline uses or still has to send stays, but other projects\' results do not count: set limits generously in a shared place.
* A [lifecycle rule](https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lifecycle-mgmt.html) of a bucket also deletes files that are in use. They are built again.
* The Actions cache deletes what was unused for [7 days](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits) and keeps [10 GB per repository](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits) by default, so a weekly pipeline can lose results. A run [sees only](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching) the entries of its own branch and of the default branch. `cas_purge()` does not delete there.
* `targets::tar_repository_cas_local_gc()`, for the folder of \{targets\} itself, looks at one checkout only and deletes without a dry run.

## What is not tested

* **The S3 layer is tested with the local server [versitygw](https://github.com/versity/versitygw) only, not with Amazon S3, Cloudflare R2, Tigris or MinIO.** A [container job that kept its store in R2](../containers/index.md#cloudflare-containers) ran against `wrangler dev`, Cloudflare's local imitation, without tarchive and not against R2 itself.
* The release and Actions cache layers were tested on GitHub. The workflow steps above were not run as written.
* Reading a public release without a token.

The package may still change. Its [README](https://github.com/noamross/tarchive) has the current arguments.
