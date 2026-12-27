# Which way of keeping results fits which case

In GitHub Actions, keep the whole `_targets/` folder of a [\{targets\}](https://books.ropensci.org/targets/) pipeline as one entry of the Actions cache: with up to 501 MB of results, restoring and saving it around a run took at most 8.5 s in all. On one computer, the store of \{targets\} itself is enough. When laptops, colleagues and CI should reuse each other's results, use the R package [tarchive](stores.md).

## What others can read

In a public repository, results kept on GitHub are not private:

* Anyone can download the files of a release.
* Whoever can open a pull request can [read the Actions caches](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching) of the base branch.
* Everybody with a GitHub account can [download the artifacts](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/download-workflow-artifacts).

Keep confidential results in a private repository or in a bucket of your own.

## Choose

Take the first row that fits. The order goes by the work of setting up.

| Your case                                                                                                                                     | Keep the results in                                                                                   | Needs tarchive |
| --------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- | -------------- |
| The pipeline builds again quickly enough                                                                                                      | nothing                                                                                               | no             |
| You move to another computer once, and the store is small enough to copy                                                                      | a copy of the project with `_targets/`, the code and the input files                                  | no             |
| It runs only in GitHub Actions, at least once a week, and others may read the results, or the repository is private                           | `_targets/` in the Actions cache, [as below](#copy-the-two-steps)                                     | no             |
| Branches and worktrees on one computer                                                                                                        | [the content-addressed store of \{targets\}](../faster/iteration.md#going-back-to-an-earlier-version) | no             |
| One pipeline at a time, one version of each result, an Amazon or Google bucket                                                                | the [cloud storage of \{targets\}](https://books.ropensci.org/targets/cloud-storage.html)             | no             |
| Results with a paper or a release                                                                                                             | [an archive of code and store](stores.md#results-with-a-paper)                                        | no             |
| Laptops, colleagues and CI reuse each other's results; several places at once; GitHub release files; a few large results in the Actions cache | [layers of stores](stores.md)                                                                         | yes            |

: Which way fits. Only the ways in GitHub Actions were timed {.caption-top .table}

tarchive is a young package of ours, on GitHub and not on CRAN. The store of \{targets\} on a bucket keeps earlier results [only if the bucket keeps versions](https://books.ropensci.org/targets/cloud-storage.html).

## Copy the two steps

In a workflow, put these around the step that runs the pipeline. [A pipeline on one runner](../pipelines/index.md) shows the whole workflow.

```{.yaml .code-overflow-wrap}
concurrency: # two runs at once would lose the results of one
  group: targets-${{ github.ref }}
```

```{.yaml .code-overflow-wrap}
      - uses: noamross/r-cloud-pipelines/actions/targets-store/restore@main
      - run: Rscript -e 'targets::tar_make()'
        timeout-minutes: 300 # less than the job has, so that there is time to save
      - uses: noamross/r-cloud-pipelines/actions/targets-store/save@main
        if: always()
```

R and the packages need no cache of their own: [they are ready in seconds](../github/index.md).

## What each way costs in seconds

::: {#fig-keep}

::: {layout-align="left"}

::: {.cell-output-display}

![](index_files/figure-html/fig-keep-1.svg){fig-alt="Dot chart of seconds to restore, run and save a store. The folder in the cache and the folder as an artifact stay within seconds. One cache entry per target takes minutes for 500 small results, and for large results it is slower than the folder on the first run and faster when only the last step changed."}

:::

:::

Figure 1: Time to restore the store, run a pipeline whose targets take almost no time, and save the store, on `ubuntu-latest`. Small: 500 results of 10 kB and one of 25 MB. Large: 20 results of 25 MB. Each dot is one run. The entries per target were made with test functions, before tarchive existed. Source: measurements `stores/keep.csv`, GitHub Actions, 2026-12-25.

:::

[All sets of results and all four cases](stores.md#when-one-entry-per-target-pays) are in one table.

* **Keep the folder as one entry.** It needs no package and no token.
* **One entry per target pays only for large results of which few change**: 3.6 to 4.8 s against 7.8 s when the last step changed, but 71 to 85 s against 8.1 s on the first run.
* **With many small results it is slow**: 3 min, against at most 8.5 s for the folder.
* **It is slower far from GitHub's storage.** Each result is read by itself. One of 20 MB came down in 0.2 s in the region us-east-1 and in 1.1 s in westus3 (medians). Source: measurements `stores/store.csv`, GitHub Actions, 2026-12-25.

## Large data during a run

[On several runners](../pipelines/several.md), results have to reach the next target. For large data:

* **Input files that all workers read:** save them once as a cache entry or artifact and restore them on each runner.
* **Tables:** keep them as Parquet and let DuckDB read [only the parts it needs](https://duckdb.org/docs/2.0/core_extensions/httpfs/https) over HTTP.
* **Large results that change rarely:** one cache entry per result. An entry of 200 MB took 2.5 to 29 s to upload and 1.6 to 6.7 s to download, over 3 regions. Source: measurements `stores/store.csv`, GitHub Actions, 2026-12-25.
* **A bucket** (Amazon S3, Cloudflare R2 and the like) adds results that stay, more space and access from a laptop, [through tarchive](stores.md) or the cloud storage of \{targets\}. No bucket was timed.
* **The main runner's disk as a network disk:** not tested, and not advised. Every file operation would wait for the tunnel, and all workers would depend on it.

## Limits and prices

| Place                | Size and number                                                                                                                                                                                                                                                                | How long                                                                                                                                 | Price                                                                                                                                                                                                                                                                             |
| -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Actions cache        | [10 GB per repository](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits) by default; [200 new entries per minute](https://docs.github.com/en/actions/reference/limits#existing-system-limits)                              | removed after [7 days](https://docs.github.com/en/actions/reference/workflows-and-actions/dependency-caching#default-limits) without use | [10 GB per repository included](https://docs.github.com/en/billing/concepts/product-billing/github-actions#how-storage-billing-works)                                                                                                                                             |
| Actions artifacts    | [500 artifacts per job](https://raw.githubusercontent.com/actions/upload-artifact/main/README.md)                                                                                                                                                                              | [90 days](https://raw.githubusercontent.com/actions/upload-artifact/main/README.md) by default                                           | private repositories on the Free plan: [500 MB included](https://docs.github.com/en/billing/concepts/product-billing/github-actions#included-compute-usage-and-storage)                                                                                                           |
| GitHub release files | [2 GiB per file](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas), [1000 files per release](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas) | until you delete them                                                                                                                    | [no limit on total size or traffic](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas)                                                                                                                             |
| Cloudflare R2        | first [10 GB per month](https://developers.cloudflare.com/r2/pricing/) free                                                                                                                                                                                                    | until you delete them                                                                                                                    | [0.015 USD per GB-month](https://developers.cloudflare.com/r2/pricing/), for new subscriptions from 2027 [0.0185 USD per GB-month](https://developers.cloudflare.com/r2/pricing/); [data out free](https://developers.cloudflare.com/r2/pricing/)                                 |
| Tigris               | first [5 GB](https://www.tigrisdata.com/pricing/) free                                                                                                                                                                                                                         | until you delete them                                                                                                                    | [0.02 USD per GB-month](https://www.tigrisdata.com/pricing/); [data out free](https://www.tigrisdata.com/pricing/)                                                                                                                                                                |
| Amazon S3            | not collected                                                                                                                                                                                                                                                                  | until you delete them                                                                                                                    | storage not collected; data out [0.09 USD per GB](https://b0.p.awsstatic.com/pricing/2.0/meteredUnitMaps/datatransfer/USD/current/datatransfer.json) (us-east-1) after [100 GB per month](https://aws.amazon.com/ec2/pricing/on-demand/), also to GitHub's runners and to laptops |

: As the services published it, retrieved 2026-12-25 to 2026-12-26. Each entry links to its page {.caption-top .table}
