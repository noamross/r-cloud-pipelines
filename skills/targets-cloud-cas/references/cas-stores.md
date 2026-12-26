# Setting up a store with tarchive

**When this matters.** `keeping-results.md` led to {tarchive}, or to `tar_repository_cas_local()` with a shared folder.

``` r
pak::pak("noamross/tarchive")
# for S3:       install.packages("paws.storage")
# for releases: install.packages("gh")
```

Add tarchive **and** the package for your store to the lock file too, or the next machine installs tarchive alone and the store stops: `DESCRIPTION` with `Remotes:`, or `renv.lock`. In a rig project, one command does all of it: `rig proj add noamross/tarchive paws.storage`.

## The definition

``` r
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

- **Name the nearest layer first**, and `cas_local()` before any remote one: results wait there until they are sent.
- **Name all layers from the start**, also those that this computer cannot use. A layer without credentials, or the Actions cache outside GitHub, is left out with a message. {targets} compares the definition as text: a changed layer, path, bucket or prefix rebuilds everything once. `upload =` and the limits of a layer are not in the text and can change at any time.
- **Put no secret in it.** The text is written into the metadata, which you share.
- **To add a layer later without that rebuild**, set `cue = tar_cue(repository = FALSE)`. The results that exist stay where they are and are not sent to the new layer, so everybody who needs them has to reach the old one. This takes tarchive 0.0.0.9001: before, `tar_make()` stopped with `'what' must be a function or character string`.
- **Every `format = "file"` target of a file that you write yourself needs `repository = "local"`.** Otherwise an edit of the file goes unnoticed, and the next target that reads it puts the old version back over your edit.
- **A target cannot return a folder.** Pack it into one file, or return the files with `tarchetypes::tar_files()`.

`cas_local("~/targets-cas")` shares one folder between several copies of a project. Use a path that works on every computer.

## Metadata in git

Commit `_targets/meta/meta` with the code. A line `_targets/` in `.gitignore` hides it, because git does not look into an ignored folder. Replace that line:

``` sh
# .gitignore
_targets/*
!_targets/meta
_targets/meta/*
!_targets/meta/meta
```

``` sh
# .gitattributes: no conflict when two branches both built something
_targets/meta/meta merge=union
```

Check: of the store, `git status` shows only `_targets/meta/meta` and the `_targets/.gitignore` that {targets} writes. Commit both.

- **The first time, commit the metadata only after the build with the new store and `cas_push()`.** Older metadata names results that no store has, and `git add -A` takes it along.
- Bring the definition and `.gitignore` into every branch in use before anybody builds there.
- A run that skips everything can still change the file. Then `git pull` and `git switch` stop with "local changes would be overwritten". If you built nothing, `git restore _targets/meta/meta` first.

## Metadata in the bucket

For a job that cannot commit (a container, a scheduled job), let {targets} keep the metadata in the same bucket. This works beside any store of {tarchive}:

``` r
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

The job runs `targets::tar_meta_download()` first, then `targets::tar_make()`. In the first run the download says that nothing is there. Tried with the S3 server versitygw.

- **One job at a time**, over all branches. If two overlap, the metadata of the one that ends last replaces the other's. No result is damaged, but the next job builds again what the lost metadata named (tried).
- **Do not commit `_targets/meta/meta` as well.** `tar_make()` takes the newer file, and a fresh checkout is always newer: without the download first, it replaces the metadata in the bucket with the old one from git (tried).

A service other than AWS needs `endpoint`, `region` and `s3_force_path_style = TRUE` in `tar_resources_aws()`.

## S3 and compatible services

Credentials come from where Amazon's tools look: `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY`, a profile in `~/.aws`, or the machine's role. The user sets them; do not ask to see them. They need `s3:GetObject`, `s3:PutObject`, `s3:ListBucket` and `s3:AbortMultipartUpload`, and `s3:DeleteObject` for clean-up. The bucket must exist.

| Service | `cas_s3()` arguments besides `bucket` |
|----|----|
| Amazon S3 | `region =`, or `AWS_REGION` |
| Cloudflare R2 | `endpoint = "https://<account id>.r2.cloudflarestorage.com"`; the region can stay empty[^1] |
| Tigris | `endpoint = "https://t3.storage.dev", region = "auto"`, one address for all[^2] |
| MinIO, versitygw | `endpoint =` the server's address |

Tested with the S3 server versitygw only. **Amazon S3, Cloudflare R2, Tigris and MinIO themselves are not tested.**

## GitHub release files

``` r
tarchive::cas_release("owner/name") # tag targets-cas, made by the first upload
```

- **In a public repository this publishes every result at once**, also of targets that only read raw data. Ask the user first. A target whose result must stay private gets `repository = "local"`.
- Reading a public repository needs no token; without one, GitHub allows 60 API requests per hour[^3]. Storing needs `GITHUB_PAT` or `GITHUB_TOKEN` that may write contents.
- At most 1000 files per release, each under 2 GiB[^4]: few or large results. `max_n =` keeps it below the limit.
- A repository with immutable releases does not allow files to change after publication[^5], so this layer is not expected to work there (not tried).

## In a cloud session of Claude or Copilot

A session starts from a clone of the repository, without results. To take them from the store it needs:

- **The metadata.** It comes with the clone if `_targets/meta/meta` is committed. If it is in the bucket, run `targets::tar_meta_download()` first.
- **A way to the store.** Its host has to be on the agent's list, see the table. Add a missing one where the hosts of R are added (skill `r-cloud-agents`).
- **Credentials**, set by the user as environment variables of the environment (Claude) or as agent secrets (Copilot). The agent can read them, and on Claude so can everybody who uses the environment[^6]. Use a key that reaches only this bucket.
- **tarchive.** rig gets it from GitHub with git, which worked in the imitations of both agents on 2026-12-26. Claude refuses the archives of other repositories that other tools download[^7].

| Store | Host | Claude, default list[^8] | Copilot, recommended list[^9] |
|----|----|----|----|
| Amazon S3 | `*.amazonaws.com` | allowed | add it |
| Cloudflare R2 | `*.r2.cloudflarestorage.com` | allowed | add it |
| Google Cloud Storage | `storage.googleapis.com` | allowed | add it |
| Tigris | `t3.storage.dev` | add it | add it |
| GitHub release, to read | `api.github.com` | allowed | not named, but some hosts of GitHub are always allowed[^10] |
| GitHub release, to send | `uploads.github.com` | add it | add it |

None of this was tried in a real session.

- Claude's proxy answers GitHub's API only for the repositories of the session. So name the session's own repository in `cas_release()`. There, `GITHUB_TOKEN` is `proxy-injected`, for which the proxy puts in the real token[^11]. {gh} takes this placeholder and warns about its format; that does no harm.
- To let only CI send results, set `upload = Sys.getenv("STORE_UPLOAD", "manual")` in `tar_cas_layered()`, and the variable `STORE_UPLOAD: after` in the workflow. Sessions and laptops then read from the store and keep what they build to themselves. This needs the metadata in git: with `repository_meta`, their `tar_make()` would send metadata that names results which nobody else has. Do not test for `CI` instead: Copilot's sessions on Actions have it too.

## GitHub Actions

For a pipeline with a bucket or a release. The Actions cache layer `tarchive::cas_actions_cache()` exists only here, and `cache-token: 'true'` gives R access to it. Leave that out with other layers: every later step could write to the caches.

``` yaml
name: Pipeline
on:
  workflow_dispatch:
permissions:
  contents: read # write only for cas_release()
concurrency:
  group: targets-${{ github.ref }} # the same in every workflow that uses this store
jobs:
  run:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v6
      - uses: noamross/r-cloud-pipelines/actions/setup-r@main
      - uses: noamross/r-cloud-pipelines/actions/targets-store/restore@main
        # only for cas_actions_cache():
        # with:
        #   cache-token: 'true'
      - run: Rscript -e 'targets::tar_make()'
        timeout-minutes: 300
        env:
          AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
      - run: Rscript -e 'tarchive::cas_push()' # fails if something could not be sent
        if: always()
        env:
          AWS_ACCESS_KEY_ID: ${{ secrets.AWS_ACCESS_KEY_ID }}
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
      - uses: noamross/r-cloud-pipelines/actions/targets-store/save@main
        if: always()
```

- For `cas_release()`, give both R steps `GITHUB_PAT: ${{ secrets.GITHUB_TOKEN }}`.
- **Whoever can open a pull request can read the caches of the base branch**[^12]. In a public repository that is everybody. It counts for the cache layer, and for `restore` and `save`, which keep all of `_targets/`. Do not use them there for confidential results.
- Pull requests from forks get no secrets: exclude them from the `cas_push()` step, or it fails.
- The restore and save steps keep all of `_targets/`: the metadata, the list of what still has to be sent, and the folder of `cas_local()`, so nothing is lost if an upload fails. That folder grows with every version. Give `cas_local()` a `max_size`. With several runners, put it outside `_targets/` (`tarchive-and-crew-gha.md`). To share the metadata with other computers, use one of the two ways above.

This workflow passes `actionlint` and was not run. tarchive's own tests ran the release and cache layers on GitHub.

## Without tarchive

One computer, several branches or worktrees:

``` r
tar_option_set(repository = tar_repository_cas_local("~/targets-cas"))
```

The rules above about input files, the rebuild and `TAR_ASK` count here too.

## Check that it works

In a second, empty checkout, with the same credentials and nothing in the local folder:

``` sh
Rscript -e 'targets::tar_outdated()' # character(0): nothing to build
```

With metadata in the bucket, run `targets::tar_meta_download()` first. Listing every target as outdated usually means that this computer cannot see the store: look for "Going on without" in the output.

## Traps

- **Scripts that read results outside a pipeline stop** with "Cannot ask for confirmation". Set `TAR_ASK=false` for them. This trusts whoever wrote the metadata: reading runs code from it.
- **Credentials that are there but do not work stop the pipeline**, as does a server that does not answer or a bucket that does not exist. To work without the remote layers, set `TARCHIVE_OFFLINE=true`.
- **`tar_outdated()` downloads nothing.** A second computer gets a result when something reads it. This also counts for files that targets write: `figures/map.png` appears after `tar_read()` of its target.

[^1]: Source: <https://developers.cloudflare.com/r2/api/s3/api/> (retrieved 2026-12-26; When using the S3 API, the region for an R2 bucket is auto. For compatibility with tools that do not allow you to specify a region, an empty value and us-east-1 will alias to the auto region.).

[^2]: Source: <https://www.tigrisdata.com/docs/sdks/s3/aws-cli/> (retrieved 2026-12-26; with the --endpoint-url flag set to https://t3.storage.dev).

[^3]: Source: <https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api> (retrieved 2026-12-26; The primary rate limit for unauthenticated requests is 60 requests per hour.).

[^4]: Source: <https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas> (retrieved 2026-12-25; Up to 1000 release assets may be associated with a single release.).

[^5]: Source: <https://docs.github.com/en/code-security/concepts/supply-chain-security/immutable-releases> (retrieved 2026-12-26; Immutable releases are releases where the assets and associated Git tag cannot be changed after publication.).

[^6]: Source: <https://code.claude.com/docs/en/cloud-environments#set-environment-variables> (retrieved 2026-12-25; Anyone who uses the environment can read the values.).

[^7]: Source: <https://code.claude.com/docs/en/cloud-environments#github-proxy> (retrieved 2026-12-26; An API request for another repository gets a 403 whose message starts with `GitHub access to` and contains `is not enabled for this session`.).

[^8]: Source: <https://code.claude.com/docs/en/cloud-environments#default-allowed-domains> (retrieved 2026-12-26; \*.r2.cloudflarestorage.com).

[^9]: Source: <https://docs.github.com/en/copilot/reference/copilot-allowlist-reference> (retrieved 2026-12-26; uploads.github.com/copilot/chat/attachments/).

[^10]: Source: <https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall> (retrieved 2026-12-26; The firewall always allows access to a number of hosts that Copilot uses to interact with GitHub.).

[^11]: Source: <https://code.claude.com/docs/en/cloud-environments#work-with-github-issues-and-pull-requests> (retrieved 2026-12-26; both variables read as the placeholder string `proxy-injected` in the commands Claude runs, and the proxy substitutes your real credentials on outbound GitHub requests).

[^12]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching> (retrieved 2026-12-26; Anyone who can open a pull request against your repository can read the contents of caches in the base branch.).
