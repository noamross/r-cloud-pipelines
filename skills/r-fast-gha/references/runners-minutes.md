# Runners and minutes

**When this matters.** A repository is private, so minutes cost money; jobs wait in a queue; or you choose `runs-on`.

## Which runner

| Job | `runs-on` |
|----|----|
| Most things | `ubuntu-latest` |
| Private repository, work that keeps processors busy | `ubuntu-24.04-arm`: cheaper per minute than x64, and four processes do nearly four times the work of one, on x64 two to three times. x64 and arm can differ in the last digits of results |
| A short, light job: a label, a message, a small script | `ubuntu-slim`: one processor, no Docker, ends after 15 minutes[^1] |
| The package must work there | `macos-latest`, `windows-latest`, on pull requests rather than on every push |

`ubuntu-slim` is the cheapest per minute, but the same work takes longer. Installing R and 146 packages there took 26 s, against 6.2 s on `ubuntu-latest`. Source: measurements `install/installs.csv`, GitHub Actions, 2026-12-25.

You cannot choose the processor model. The same label gets different ones.

## Processors and memory

| Runner | Processors | Memory, GB |
|:---|---:|---:|
| `ubuntu-latest`, `ubuntu-24.04-arm`, public repository | 4 | 16 |
| the same, private repository | 2 | 8 |
| `ubuntu-slim` | 1 | 5 |
| `macos-latest` | 3 | 7 |

GitHub's pages: public[^2], private[^3], macOS[^4]. `windows-latest` has the same sizes as `ubuntu-latest`.

A script that starts as many processes as the runner has processors must count them (`parallelly::availableCores()`), because private repositories get fewer. Set `OMP_NUM_THREADS=1` if you start several R processes.

## Price

- **Public repositories pay nothing** for standard runners[^5]. Larger runners are billed there too[^6].
- **Private repositories** have an included amount each month and then pay per minute. Each job is rounded up to a whole minute[^7].

| Runner             | USD per minute |
|:-------------------|:---------------|
| `ubuntu-slim`      | 0.002          |
| `ubuntu-24.04-arm` | 0.005          |
| `ubuntu-latest`    | 0.006          |
| `windows-latest`   | 0.010          |
| `macos-latest`     | 0.062          |

GitHub's prices[^8]. Included are 12 US dollars a month with the Free plan[^9], about 2,000 minutes of `ubuntu-latest`, and 18 with Pro and 18 with Team[^10].

What the same work costs in a private repository, **as an estimate**. Only public runners were measured. A private `ubuntu-latest` or `ubuntu-24.04-arm` has half the processors, so the table assumes half the speed:

| Runner             | USD per 10,000 tasks, private repository |
|:-------------------|:-----------------------------------------|
| `ubuntu-slim`      | 0.05 to 0.06                             |
| `ubuntu-24.04-arm` | 0.03 to 0.05                             |
| `ubuntu-latest`    | 0.05 to 0.09                             |

Model fits and matrix algebra, one R process per processor (two on `ubuntu-slim`), `OMP_NUM_THREADS=1`; the range is over runs that got different processor models. Source: measurements `runners/cpu.csv`, GitHub Actions, 2026-12-25.

To test the assumption, the public runners were also limited to two of their processors. They then did 1.01 to 1.04 times half the work on arm, and 0.99 to 1.68 times on `ubuntu-latest`. So the estimate holds for arm, and x64 can be cheaper than the table says, depending on the processor.

## Fewer billed minutes

In this order. None changes what is tested on the pull request that you merge.

1.  **Install faster** (`setting-up-r.md`). A job that takes seconds costs one minute.

2.  **Fewer jobs, not more.** 10 jobs of 20 seconds are billed 10 minutes; the same work in one job, 4 minutes or fewer, because R is set up once. Split only when a job would take much more than a minute and somebody waits for it.

3.  **Stop runs that a newer push replaced:**

    ``` yaml
    on:
      push:
        branches: ['**']
        paths-ignore: ['**.md']
    permissions:
      contents: read
    concurrency:
      group: ${{ github.workflow }}-${{ github.event_name }}-${{ github.ref }}
      cancel-in-progress: true
    jobs:
      test:
        runs-on: ubuntu-latest
        timeout-minutes: 15
        steps:
          - uses: actions/checkout@v6
          - uses: noamross/r-cloud-pipelines/actions/setup-r@main
          - run: Rscript -e 'testthat::test_local()'
    ```

    Do not cancel a run that keeps results or publishes something. Leave `paths-ignore` out if Markdown files are inputs of the job, and never put it on an event whose check is required: a skipped workflow stays pending, and the pull request cannot be merged[^11].

4.  **macOS and Windows only for pull requests that are ready** (`package-checks.md`).

5.  **Always set `timeout-minutes`.** Without it a hanging job runs for 6 hours[^12].

6.  **Keep less.** Artifacts and caches have their own included amounts[^13]; set `retention-days` on uploads.

## Limits

- Jobs at once, for the whole account: 20 on Free, 40 on Pro, 60 on Team[^14]; of these 5 on macOS[^15]. All repositories share them, so a large matrix delays everything else. `strategy: max-parallel:` limits one matrix.
- A job ends after 6 hours, on `ubuntu-slim` after 15 minutes.

## Schedules

``` yaml
on:
  schedule:
    - cron: '17 5 * * 1' # Mondays, 05:17 UTC
  workflow_dispatch:
permissions:
  contents: read
jobs:
  weekly:
    runs-on: ubuntu-slim
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@v6
      - uses: noamross/r-cloud-pipelines/actions/setup-r@main
      - run: Rscript weekly.R
```

- Schedules run only from the default branch[^16]: on another branch nothing happens, without any message.
- They can start late[^17]; avoid the full hour. The shortest interval is 5 minutes.
- In a public repository they are switched off after 60 days without activity[^18].

[^1]: Source: <https://docs.github.com/en/actions/reference/runners/github-hosted-runners#usage-limits> (retrieved 2026-12-25; The job timeout for single-CPU runners is 15 minutes.).

[^2]: Source: <https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories> (retrieved 2026-12-25; Linux 4 16 GB 14 GB x64 ubuntu-latest).

[^3]: Source: <https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for--private-repositories> (retrieved 2026-12-25; Linux 2 8 GB 14 GB x64 ubuntu-latest).

[^4]: Source: <https://docs.github.com/en/actions/reference/runners/github-hosted-runners> (retrieved 2026-12-26; macOS \| 3 (M1) \| 7 GB \| 14 GB \| arm64 \| macos-latest).

[^5]: Source: <https://docs.github.com/en/billing/concepts/product-billing/github-actions> (retrieved 2026-12-25; Standard GitHub-hosted runners in public repositories.).

[^6]: Source: <https://docs.github.com/en/billing/reference/actions-runner-pricing#points-to-note-about-rates-for-runners> (retrieved 2026-12-25; Larger runners are not free for public repositories.).

[^7]: Source: <https://docs.github.com/en/billing/reference/actions-runner-pricing> (retrieved 2026-12-25; GitHub rounds the minutes and partial minutes each job uses up to the nearest whole minute.).

[^8]: Source: <https://docs.github.com/en/billing/reference/actions-runner-pricing> (retrieved 2026-12-26; Windows 2-core (x64) \| actions_windows \| \$0.010).

[^9]: Source: <https://docs.github.com/en/billing/concepts/product-billing/github-actions#included-compute-usage-and-storage> (retrieved 2026-12-25; GitHub Free 500 MB \$12 USD 10 GB).

[^10]: Source: <https://docs.github.com/en/billing/concepts/product-billing/github-actions#included-compute-usage-and-storage> (retrieved 2026-12-25; GitHub Team 2 GB \$18 USD 10 GB 75 GB).

[^11]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax#onpushpull_requestpull_request_targetpathspaths-ignore> (retrieved 2026-12-26; If a workflow is skipped due to path filtering, branch filtering, or a commit message, then checks associated with that workflow will remain in a "Pending" state. A pull request that requires those checks to be successful will be blocked from merging.).

[^12]: Source: <https://docs.github.com/en/actions/reference/limits#existing-system-limits> (retrieved 2026-12-25; Each job in a workflow can run for up to 6 hours of execution time.).

[^13]: Source: <https://docs.github.com/en/billing/concepts/product-billing/github-actions#included-compute-usage-and-storage> (retrieved 2026-12-25; GitHub Free 500 MB \$12 USD 10 GB).

[^14]: Source: <https://docs.github.com/en/actions/reference/limits#job-concurrency-limits-for-github-hosted-runners> (retrieved 2026-12-25; Standard GitHub-hosted runner Free 20 5 Not applicable).

[^15]: Source: <https://docs.github.com/en/actions/reference/limits> (retrieved 2026-12-26; Standard GitHub-hosted runner \| Free \| 20 \| 5 \| Not applicable).

[^16]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule> (retrieved 2026-12-26; Scheduled workflows will only run on the default branch.).

[^17]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows> (retrieved 2026-12-26; The `schedule` event can be delayed during periods of high loads of GitHub Actions workflow runs.).

[^18]: Source: <https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows> (retrieved 2026-12-26; In a public repository, scheduled workflows are automatically disabled when no repository activity has occurred in 60 days.).
