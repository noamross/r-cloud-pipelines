# Uploads, status and clean-up

**When this matters.** A store of {tarchive} is set up, and results have to arrive, stay and not pile up.

## When results are sent

| `upload =` | Sent | For |
|----|----|----|
| `"after"` (default) | at the end of `tar_make()`, also if a target failed | most projects |
| `"background"` | by a second process while the pipeline works, the rest at the end | long runs, large results |
| `"now"` | inside each target, which waits for it | workers on other computers; spot instances and other machines that can stop at any time |
| `"manual"` | by `cas_push()` | slow or metered connections |

All but `"now"` need `cas_local()` as the first layer, where results wait. Without it `"now"` is the default.

Set `upload = "now"` when {crew} workers run on other computers: they read each other's results. They need the same credentials as the pipeline.

## An upload that fails does not fail the run

`tar_make()` ends without an error when the upload at its end fails. It prints what is left and keeps it on a list in the store. In CI and before you share metadata, run:

``` sh
Rscript -e 'tarchive::cas_push()' # stops with an error if something could not be sent
```

In GitHub Actions, make it a step with `if: always()`. The list lives in `_targets/`: on a machine that disappears, send before it does. A rebuild is the only other repair.

``` r
tarchive::cas_status()          # per layer: results named, stored there, waiting
tarchive::cas_push(all = TRUE)  # sends what a layer lacks and this computer has, for example after a deletion
```

`cas_status()` counts what is in the local layer of this computer. A second computer has a lower number there until it reads results, which is not a fault. A target that failed with `error = "null"` has no result and does not count (before tarchive 0.0.0.9001 it did).

## Then the metadata

1.  `tar_make()`
2.  `cas_push()`
3.  Commit and push `_targets/meta/meta` (with the user's yes).

In the other order, others get metadata that names results which are nowhere yet, and build them again. `tar_read()` stops with `The result ... is not available`.

## Several machines

- Results never collide: the name of a file is the hash of its content.
- The metadata is one file. Let one place write the shared version, for example CI, and let others pull it. A machine that runs the pipeline changes its own copy.
- After a merge with `merge=union`, {targets} checks each target again.

## Limits and clean-up

A CAS store only grows: each new version of a result is one more file. Deleting needs the user's yes.

``` r
folder <- tarchive::cas_local("~/targets-cas")
print(tarchive::cas_purge(folder)) # a dry run: lists what no target of this store uses
# tarchive::cas_purge(folder, dry_run = FALSE) # deletes it
# tarchive::cas_purge(folder, keep = c("_targets", "../other/_targets"), dry_run = FALSE)
```

- `keep =` names the stores whose results stay. By default only the current one: **in a shared folder or bucket, a purge deletes what other branches and projects use**, and they build it again.
- **Get the newest metadata first, and purge after a run without errors.** A purge follows the metadata on this computer. With `error = "null"`, the last good result of a failed target is no longer named there and goes too. Going back to an earlier commit builds again what was purged.
- Limits delete by themselves at the end of each run that built something: `cas_local(max_size = 20e9)`, `cas_s3(..., max_days = 90)`, `cas_release(..., max_n = 900)`. They know only the running pipeline, so set them generously in a shared place. What this pipeline uses or still has to send stays.
- Do not purge while a pipeline runs.
- S3 can delete old files itself by a lifecycle rule of the bucket[^1], also files that are in use, and metadata kept in the bucket: they are built again.
- GitHub deletes cache entries unused for 7 days[^2]; `cas_purge()` does not delete there.
- `targets::tar_repository_cas_local_gc()`, for the folder of {targets} itself, looks at one checkout only and deletes the rest without a dry run.

## Limits of the Actions cache

200 new entries per minute and repository[^3]. More of them wait, so the first run of a pipeline with thousands of targets is slow. Keep small targets in the folder (`repository = "local"`) and send only large ones, or use a bucket.

## Traps

- **`upload = "after"` and a machine that is stopped** (time limit, spot instance): nothing was sent. Use `"now"`.
- **A time limit on the whole job** also kills the steps after `tar_make()`. Limit the pipeline step, so that there is time to send and save.
- **A missing secret** leaves the layer out, and the run still succeeds. `cas_push()` fails then.

[^1]: Source: <https://docs.aws.amazon.com/AmazonS3/latest/userguide/object-lifecycle-mgmt.html> (retrieved 2026-12-26; Amazon S3 deletes expired objects on your behalf.).

[^2]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits> (retrieved 2026-12-25; remove any cache entries that have not been accessed in over 7 days).

[^3]: Source: <https://docs.github.com/en/actions/reference/limits#existing-system-limits> (retrieved 2026-12-25; Uploads per minute 200 per minute).
