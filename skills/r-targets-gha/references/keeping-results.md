# Keeping the results of a pipeline

**When this matters.** A {targets} pipeline runs on a machine that disappears, or results have to reach another computer or a reader.

## Choose

Take the first row that fits. The order goes by the work of setting up. It is a judgment; only the ways in GitHub Actions were measured.

| Case | Way | Needs tarchive |
|----|----|----|
| The pipeline builds again quickly enough | keep nothing | no |
| One move, or results with a paper, and the store is small enough to copy | copy the project with `_targets/` | no |
| It runs only in GitHub Actions, at least once a week, and the results are not confidential or the repository is private | `_targets/` in the Actions cache: `noamross/r-cloud-pipelines/actions/targets-store/restore@main` before `tar_make()`, `.../save@main` with `if: always()` after it | no |
| Branches and worktrees on one computer | `tar_repository_cas_local()` of {targets} | no |
| One pipeline at a time, one version of each result, an S3 or Google bucket | the cloud storage of {targets} | no |
| Laptops, colleagues and CI reuse each other's results; several places; GitHub release files; a few large targets in the Actions cache | {tarchive} | yes |

{tarchive} is a young package from GitHub (`noamross/tarchive`, not on CRAN). Say so before you add it.

## What has to travel

A store without CAS (content-addressed storage, files named by their hash) is one folder, `_targets/`. Copy it whole, with the code and the input files, and nothing is built again (tried on one computer).

With CAS, the results are in the store and the metadata file `_targets/meta/meta` says which result belongs to which target. Both have to arrive. The metadata travels in git, in a bucket or with the machine's disk. Send the results first, then the metadata. The skill `targets-cloud-cas` sets this up.

## The cloud storage of targets

{targets} can use a bucket without another package[^1]:

``` r
# _targets.R
tar_option_set(
  repository = "aws",
  repository_meta = "aws", # the metadata goes to the bucket too
  resources = tar_resources(aws = tar_resources_aws(bucket = "my-bucket", prefix = "my-project"))
)
```

On an empty machine, run `targets::tar_meta_download()` before `targets::tar_make()`. Without it everything looks outdated (tried with the S3 server versitygw).

One name holds one result. To get an earlier one back, the bucket has to keep versions[^2], and with other services than AWS that may not work[^3]. Two runs at once write over each other's metadata, and a committed `_targets/meta/meta` can replace the one in the bucket: use one of the two.

## In GitHub Actions

| Results | Kept as | First run | Nothing changed | Last step changed | First step changed |
|:---|:---|:---|:---|:---|:---|
| 20 of 25 MB | `_targets/` as one cache entry | 8.1 s | 5.7 s | 7.8 s | 8.5 s |
| 20 of 25 MB | `_targets/` as an artifact | 8.4 s | 11 s | 22 s | 14 s |
| 20 of 25 MB | one cache entry per target | 71 to 85 s | 3.0 to 3.5 s | 3.6 to 4.8 s | 12 to 38 s |
| 300 of 10 kB and 10 of 25 MB | `_targets/` as one cache entry | 5.7 s | 4.5 s | 8.5 s | 7.7 s |
| 300 of 10 kB and 10 of 25 MB | large targets one per entry, the rest in the folder | 14 to 50 s | 4.0 to 4.2 s | 2.7 to 6.7 s | 9.3 to 24 s |
| 500 of 10 kB and 1 of 25 MB | `_targets/` as one cache entry | 4.3 s | 3.9 s | 3.6 s | 7.6 s |
| 500 of 10 kB and 1 of 25 MB | `_targets/` as an artifact | 5.1 s | 5.0 s | 6.1 s | 6.5 s |
| 500 of 10 kB and 1 of 25 MB | one cache entry per target | 3 min | 5.3 s | 4.8 s | 3 min |

Time to restore the store, run a pipeline whose targets take almost no time, and save. One or two runs of each. The entries per target were made with test functions, not with {tarchive}. Source: measurements `stores/keep.csv`, GitHub Actions, 2026-12-25.

- **Keep the folder as one entry.** It took at most 8.5 s with up to 501 MB of results.
- **One entry per target pays for large results of which few change**: 3.6 to 4.8 s against 7.8 s when the last step changed, but 71 to 85 s against 8.1 s on the first run. With many small results it is slow: 3 min.
- GitHub takes 200 new cache entries per minute and repository[^4], shared with every other job that saves a cache.
- It deletes entries unused for 7 days[^5], keeps 10 GB per repository by default[^6], and a run sees only the entries of its own branch and of the default branch[^7]. A pipeline that runs seldom loses its store: add a bucket or a release.
- Whoever can open a pull request can read the caches of the base branch[^8], in a public repository everybody. Keep confidential results elsewhere.

## Cost of a bucket

| Service | USD per GB and month | Data out |
|:---|:---|:---|
| Cloudflare R2 | 0.015[^9], new subscriptions from 2027: 0.0185[^10] | free[^11] |
| Tigris | 0.02[^12] | free[^13] |

Amazon S3 charges 0.09 USD per GB that leaves AWS[^14] (region us-east-1, after the free allowance), which includes downloads to GitHub's runners and to laptops. GitHub release files, public in a public repository, have no limit on total size or traffic[^15].

## Traps

- **A store is not a backup of the inputs.** Raw files stay outside CAS, with `repository = "local"`, and need their own way to the other machine.
- **Changing where results are kept rebuilds everything once**, slow and paid steps included. Decide before the long run. Only a layer of {tarchive} can be added later without that.
- **Reading a result can run code.** Use only stores and metadata of people you trust.

[^1]: Source: <https://books.ropensci.org/targets/cloud-storage.html> (retrieved 2026-12-26; targets can store data and metadata on the cloud, either with Amazon Web Service (AWS) Simple Storage Service (S3) or Google Cloud Platform (GCP) Google Cloud Storage (GCS).).

[^2]: Source: <https://books.ropensci.org/targets/cloud-storage.html> (retrieved 2026-12-26; Turn on versioning in your bucket.).

[^3]: Source: <https://docs.ropensci.org/targets/reference/tar_option_set.html> (retrieved 2026-12-26; versioning capabilities may be lost in doing so).

[^4]: Source: <https://docs.github.com/en/actions/reference/limits#existing-system-limits> (retrieved 2026-12-25; Uploads per minute 200 per minute).

[^5]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits> (retrieved 2026-12-25; remove any cache entries that have not been accessed in over 7 days).

[^6]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits> (retrieved 2026-12-25; By default, the limit is 10 GB per repository).

[^7]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching> (retrieved 2026-12-25; Workflow runs can restore caches created in either the current branch or the default branch).

[^8]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching> (retrieved 2026-12-26; Anyone who can open a pull request against your repository can read the contents of caches in the base branch.).

[^9]: Source: <https://developers.cloudflare.com/r2/pricing/> (retrieved 2026-12-25; R2 Standard storage pricing is changing from \$0.015 / GB-month to \$0.0185 / GB-month).

[^10]: Source: <https://developers.cloudflare.com/r2/pricing/> (retrieved 2026-12-25; R2 Standard storage pricing is changing from \$0.015 / GB-month to \$0.0185 / GB-month).

[^11]: Source: <https://developers.cloudflare.com/r2/pricing/> (retrieved 2026-12-25; There are no charges for egress for any storage class.).

[^12]: Source: <https://www.tigrisdata.com/pricing/> (retrieved 2026-12-25; Data Storage \| \$0.02/GB/month).

[^13]: Source: <https://www.tigrisdata.com/pricing/> (retrieved 2026-12-25; S3-compatible object storage. Zero egress fees.).

[^14]: Source: <https://b0.p.awsstatic.com/pricing/2.0/meteredUnitMaps/datatransfer/USD/current/datatransfer.json> (retrieved 2026-12-25; "price":"0.0900000000","RegionlessRateCode":"UA6GLOusl27m66H5hOCnt45AXGlmJkj7i1nLGDFFz_s").

[^15]: Source: <https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas> (retrieved 2026-12-25; There is no limit on the total size of a release, nor bandwidth usage.).
