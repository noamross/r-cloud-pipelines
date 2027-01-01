# Keeping the results of a pipeline

**When this matters.** A {targets} pipeline runs on a machine that disappears, or results have to reach another computer or a reader.

## Choose

Take the first row that fits. The order goes by the work of setting up. It is a judgment; only the ways in GitHub Actions were measured.

| Case | Way | Needs tarchive |
|----|----|----|
| The pipeline builds again quickly enough | keep nothing | no |
| One move, or results with a paper, and the store is small enough to copy | copy the project with `_targets/` | no |
| It runs only in GitHub Actions, at least once a week, and the results are not confidential or the repository is private | `_targets/` in the Actions cache: `noamross/r-cloud-pipelines/actions/targets-store/restore@v0` before `tar_make()`, `.../save@v0` with `if: always()` after it | no |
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

## When the project changes

A pipeline of about 15 targets went through 14 runs, each on an empty machine. Each cell is the number of targets that the run built, and how many of its results differ from those of a clean build. "Needed" is what has to be built by somebody who remembers every result ever made / only the newest one of each target.

| What changed | Needed | Nothing kept | Fixed key | Key from hashes | Hashes and `restore-keys` | `targets-store` | Lock file in `name` | Bucket of targets | tarchive, metadata in cache | tarchive, metadata in git |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|:---|:---|
| 1\. First run | 15 / 15 | 15 | 15 | 15 | 15 | 15 | 15 | 15 | 15 | 15 |
| 2\. Same commit again | 0 / 0 | 15 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| 3\. Data file changed | 10 / 10 | 15 | 10 | 15 | 10 | 10 | 10 | 10 | 10 | 10 |
| 4\. Comment in a function | 0 / 0 | 15 | 10 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| 5\. Function changed | 7 / 7 | 15 | 10 | 15 | 7 | 7 | 7 | 7 | 7 | 7 |
| 6\. Target added | 1 / 1 | 16 | 11 | 16 | 1 | 1 | 1 | 1 | 1 | 1 |
| 7\. Target removed | 0 / 0 | 15 | 11 | 15 | 0 | 0 | 0 | 0 | 0 | 0 |
| 8\. Function changed back | 0 / 7 | 15 | 11 | 15 | 7 | 7 | 7 | 7 | 7 | 7 |
| 9\. A target fails | 4 / 4 | 13 | 9 | 13 | 4 | 4 | 4 | 4 | 4 | 4 |
| 10\. The repair | 2 / 2 | 15 | 11 | 15 | 6 | 2 | 2 | 2 | 2 | 2 |
| 11\. Own package and lock file changed | 4 / 4 | 15 | 11, 4 wrong | 15 | 0, 4 wrong | 0, 4 wrong | 15 | 0, 4 wrong | 0, 4 wrong | 0, 4 wrong |
| 12\. Pull request changes a function | 6 / 6 | 15 | 11, 4 wrong | 15 | 6, 4 wrong | 6, 4 wrong | 6 | 6, 4 wrong | 6, 4 wrong | 6, 4 wrong |
| 13\. Merged, default branch runs | 0 / 0 | 15 | 11, 4 wrong | 15 | 6, 4 wrong | 6, 4 wrong | 6 | 0, 4 wrong | 6, 4 wrong | 0, 4 wrong |
| 14\. Old commit of step 5 | 0 / 10 | 15 | 10 | 0 | 0 | 7 | 7 | 7 | 7 | 0 |

The cache of GitHub and the actions were imitated on one computer, with GitHub's rules for which entry a run gets[^9], which of several is the newest one[^10], when `actions/cache` saves[^11], and what other branches see[^12]. Source: measurements `stores/history.csv`, one computer, 2027-01-01. GitHub itself gave the same numbers: 44 jobs ran the first 11 steps for 4 of the ways. Source: measurements `stores/history_github.csv`, GitHub Actions, 2027-01-01.

A kept result can differ in its last digits from a new one: of the 6 kinds of processor in these jobs, 1 gave other last digits for one regression. Compare results with a tolerance (`all.equal()`).

Not imitated: the size limit, the removal of old entries, and compression, so the cache of GitHub holds less than the sizes below.

The ways: "Fixed key" is `actions/cache` with `key: targets`. "Key from hashes" has `key: targets-${{ hashFiles('**/*.R', 'data/**') }}`, and in the next column also `restore-keys: targets-`. It noticed the new version of the own package only because the code of that package lies in the same repository. A package from CRAN or GitHub is not in these files, and then this way keeps wrong results too. "Lock file in `name`" is `targets-store` with `name: targets-${{ hashFiles('rproj.lock') }}`. "Bucket of targets" is `repository = "aws"` and `repository_meta = "aws"`, here with the S3 server versitygw without versions. {tarchive} kept the results in one folder that stands for a bucket.

## Rules, the most important first

1.  **Start from the newest store and let {targets} decide what is out of date.** `targets-store` built as much as a folder that was never lost, up to the pull request.
2.  **Put neither code nor data into the cache key.** {targets} compares them itself, and more exactly: after a new comment it built 0 targets, the key from hashes 15.
3.  **Tell {targets} what it cannot see**: versions of packages, of R and of system libraries. Otherwise the ways that start from earlier results, {tarchive} too, gave 4 wrong results after the own package changed, and kept them in the runs that followed.

For a package of your own, whose functions the targets use:

``` r
# _targets.R
tar_option_set(packages = "mypackage", imports = "mypackage")
```

Then call its functions without `mypackage::`. {targets} does not see a call with `::`. It does not see a change of an S3 method or of compiled code either: the targets keep their old results, without a message. If the package has these, take the next way.

For all packages, put the hash of the lock file into `name`, the same in both steps. The file has to be in the repository: `rproj.lock`, or `renv.lock`. If there is no such file, the hash is empty and nothing is noticed.

``` yaml
      - uses: noamross/r-cloud-pipelines/actions/targets-store/restore@v0
        with:
          name: targets-${{ hashFiles('rproj.lock') }} # also in save
```

Every change of the lock file then builds everything (15 targets here), also if no result depends on the package that changed. Take it if a full run is cheap enough or the lock file changes seldom. A change of a system library or of the image is not in the lock file: add a word of your own to `name` and change it then.

**`actions/cache` as one step goes wrong in two ways.** As two steps it does the same as `targets-store`: `actions/cache/restore`, then `actions/cache/save` with `if: always()`, the key `targets-${{ github.run_id }}-${{ github.run_attempt }}`, and `restore-keys: targets-`.

- **A fixed key** is saved once, because an entry cannot be replaced[^13]. Every later run starts from the first results and builds more and more: 11 targets at the repair, against 2.
- **A key from file hashes** without `restore-keys` starts from nothing after every change. With `restore-keys` it saves nothing when the run failed, so the repair built 6 targets instead of 2. It gave wrong results like the others when the package changed.

**Old commits, merges and shared places:**

- **{tarchive} alone saves no builds.** {targets} decides by the metadata. With the metadata in the cache it built the same as `targets-store`. With the metadata committed to git, the run after the merge and the run at the old commit built nothing. That holds for a commit that contains its metadata: the run of the pull request pushed it to the branch, and the tag was set on the commit with the metadata. At the commit of the code before it, the run builds again what had changed.
- **The old commit**: `targets-store` built 7 targets where 10 were needed. The others were the results that step 11 had left wrong. They come from the old version of the package, which the old commit uses, so they were right again by chance.
- **A key from hashes** found the entry of the old commit again. GitHub deletes it after 7 days without use[^14].
- **One bucket for all branches**: the pull request wrote the metadata of the default branch, which then built nothing after the merge. Had it not been merged, the default branch would have started from the results of the pull request. Give branches a prefix of their own.
- **Size**: after the last run the cache held 38 MB with `targets-store`, one entry per save, and the folder of {tarchive} 7 MB, each result once. `tar_prune()` made the kept `_targets/` folder smaller, from 3.8 to 1.8 MB.

## Cost of a bucket

| Service | USD per GB and month | Data out |
|:---|:---|:---|
| Cloudflare R2 | 0.015[^15], new subscriptions from 2027: 0.0185[^16] | free[^17] |
| Tigris | 0.02[^18] | free[^19] |

Amazon S3 charges 0.09 USD per GB that leaves AWS[^20] (region us-east-1, after the free allowance), which includes downloads to GitHub's runners and to laptops. GitHub release files, public in a public repository, have no limit on total size or traffic[^21].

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

[^9]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#cache-key-matching> (retrieved 2027-01-01; If there is no hit, it searches for prefix-matches for key, and if there is still no hit, it searches for restore-keys and the version. If there are still no hits in the current branch, the cache action retries the same steps on the default branch.).

[^10]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#cache-key-matching> (retrieved 2027-01-01; If there are multiple partial matches for a restore key, the action returns the most recently created cache.).

[^11]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching> (retrieved 2027-01-01; On a cache miss, the action automatically creates a new cache if the job completes successfully.).

[^12]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching> (retrieved 2026-12-25; Workflow runs can restore caches created in either the current branch or the default branch).

[^13]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching> (retrieved 2026-12-25; You cannot change the contents of an existing cache.).

[^14]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits> (retrieved 2026-12-25; remove any cache entries that have not been accessed in over 7 days).

[^15]: Source: <https://developers.cloudflare.com/r2/pricing/> (retrieved 2026-12-25; R2 Standard storage pricing is changing from \$0.015 / GB-month to \$0.0185 / GB-month).

[^16]: Source: <https://developers.cloudflare.com/r2/pricing/> (retrieved 2026-12-25; R2 Standard storage pricing is changing from \$0.015 / GB-month to \$0.0185 / GB-month).

[^17]: Source: <https://developers.cloudflare.com/r2/pricing/> (retrieved 2026-12-25; There are no charges for egress for any storage class.).

[^18]: Source: <https://www.tigrisdata.com/pricing/> (retrieved 2026-12-25; Data Storage \| \$0.02/GB/month).

[^19]: Source: <https://www.tigrisdata.com/pricing/> (retrieved 2026-12-25; S3-compatible object storage. Zero egress fees.).

[^20]: Source: <https://b0.p.awsstatic.com/pricing/2.0/meteredUnitMaps/datatransfer/USD/current/datatransfer.json> (retrieved 2026-12-25; "price":"0.0900000000","RegionlessRateCode":"UA6GLOusl27m66H5hOCnt45AXGlmJkj7i1nLGDFFz_s").

[^21]: Source: <https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas> (retrieved 2026-12-25; There is no limit on the total size of a release, nor bandwidth usage.).
