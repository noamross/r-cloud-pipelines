# How it was measured

There are three kinds of measurements. They differ in how often they were repeated, so trust the first kind most.

|          | Benchmarks of functions, formats and settings             | R on machines that start empty                                                                 | Pipelines on several runners, and their results     |
| -------- | --------------------------------------------------------- | ---------------------------------------------------------------------------------------------- | --------------------------------------------------- |
| Pages    | Faster pipelines, Benchmarks                              | R on GitHub Actions, Other machines, Reference                                                 | Pipelines on GitHub Actions, Keep and share results |
| Machines | 9 platforms on GitHub's runners: Linux, macOS and Windows | GitHub's runners, and [imitations](#real-and-imitated) of other machines on them               | GitHub's runners                                    |
| Repeated | once a month, if R or a package has a new version         | by hand                                                                                        | by hand                                             |
| Measured | 2026-12-28                                                | 2026-12-25 to 2026-12-29                                                                       | 2026-12-25                                          |
| Shown    | times relative to the fastest method                      | seconds: medians of several runs for installations and app starts, the newest run for the rest | seconds of single runs                              |

: The measurements on this site {.caption-top .table}

Runners are shared machines, and GitHub decides which processor you get. The slowest run of an installation took up to 2.1 times as long as the fastest of the same kind. Take smaller differences than that as a hint only.

## Real and imitated

Only GitHub's runners were used as they are. The rest ran in containers on a GitHub runner, with the platform's documented limits. No account at Claude, Copilot, Cloudflare, AWS, Google or Supabase was used.

| Environment             | In these tests                                                                                                                                                                                                                                                                                                                                                             |
| ----------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| GitHub Actions          | Real runners                                                                                                                                                                                                                                                                                                                                                               |
| Claude in the cloud     | Ubuntu 24.04 with 4 CPUs and 16 GiB of memory, and those of the documented tools that matter to R: compilers, git, Node and Python, but not Java, Rust, Docker or `gh`. A proxy lets through only the hosts on Claude's published default list and signs traffic with its own certificate. The repository's SessionStart hook runs as in a session. No Claude was involved |
| Copilot                 | The same tools with 2 CPUs and 8 GiB of memory and Copilot's published list. On GitHub Actions, the setup steps run before the network is restricted                                                                                                                                                                                                                       |
| Cloudflare Containers   | Containers with the CPU and memory of each instance size, and `wrangler dev` for the Worker in front, the container and R2                                                                                                                                                                                                                                                 |
| Cloudflare Workers      | `wrangler dev`, which runs Cloudflare's own runtime but does not enforce its memory limit. The tests measure memory and compare it with the limit                                                                                                                                                                                                                          |
| Supabase Edge Functions | Supabase's open-source runtime with its default limits                                                                                                                                                                                                                                                                                                                     |
| AWS Lambda              | A container with 2 GB of memory, a read-only disk and an ordinary user. For Node, AWS's own image                                                                                                                                                                                                                                                                          |
| Google Cloud Run        | A container with 1 CPU and 512 MiB of memory. Files went to its disk; on Cloud Run they use the memory                                                                                                                                                                                                                                                                     |
| NearlyFreeSpeech.NET    | A FreeBSD virtual machine and an ordinary user                                                                                                                                                                                                                                                                                                                             |

: What each environment was {.caption-top .table}

## The benchmarks: tasks, methods and charts {#benchmarks}

* **A task** is one job on one shape of data, such as a grouped mean over a million rows. **A method** is one way to do it.
* **Most methods ran three times or more,** and the median counts. Slow ones ran once, and so did most whole pipelines.
* **Times are ratios.** Each is divided by the time of the fastest method for the same task on the same platform. 1x is the fastest; 10x took ten times as long.
* **In the charts, each dot is one platform,** and the black bar is the median over the platforms. A row of dots close together means that the result holds everywhere. The axis is logarithmic. Where the platforms themselves are compared, as for [linear algebra](benchmarks/blas.md), charts show seconds.
* **† marks a method whose result was not identical** to that of the reference method on at least one platform. Check what differs before you use it. Model fits count as identical if they agree within the tolerance given with each benchmark.
* **Every script had a memory limit,** 1 to 7 GB or 60% of the machine's memory, whichever is less. A method that went over it was stopped, and the pages say so. A machine with too few processors or too little memory skipped the script.

## The machines that start empty: what the seconds mean

* **Installation times** start before the first download and end when the tool returns. Each job ran on a new machine without a cache. Then R loaded the packages and used the main ones: a tool counts only if that worked. (One of the checks downloads a file; a failed download alone was not held against the tool.) The test also checks that the caches were empty, and times how long the machine takes to write everything to its disk. The first of all runs is left out, because the way of installing changed after it.
* **Setup and run times** of an environment come from such new machines too. In a real session of Claude or Copilot the network may be slower or faster than GitHub's.
* **Start times of apps** run from `docker run` to the first correct answer. The platform's own time to find a machine and copy the image comes on top.
* **Slow requests** are four at once that each take one second, handed to mirai workers that have loaded their packages. Quick requests are measured meanwhile.
* **Package tests** run up to eight examples of a package from its help pages, chosen evenly over the alphabet, each limited to 20 seconds, or 60 in webR. Examples that failed everywhere do not count, and neither do those that lacked only a suggested package.

## Terms {#terms}

::: {.definition-list}

* Runner
  - A virtual machine that GitHub starts for one job and then deletes.
* Target, store
  - In the package \{targets\}, a target is one step of a pipeline together with its saved result. The store is the folder with these results, `_targets/`.
* Lock file
  - A file with the exact version of every package, and often of R, so that another machine installs the same.
* Portable binary
  - A compiled package that brings the libraries it needs, so that it runs on most Linux systems without installing any.
* Image, container
  - An image is a packed file system with everything a program needs. A container is a running copy of it. A registry stores images, and a machine pulls them from there.
* glibc, musl
  - The basic C library of a Linux system. Compiled packages work only with the one they were built for. Ubuntu and Debian have glibc, Alpine has musl.
* Hook
  - A command that an agent's machine runs by itself, for example when a session starts.
* Edge worker
  - A function that a platform runs in many places close to its visitors, inside a JavaScript runtime and without a machine of its own.
* webR
  - R compiled to WebAssembly, a format that browsers and JavaScript runtimes can run.
* BLAS
  - The library with which R multiplies matrices and solves equations. R can use a faster one than its own.
* rig, pixi, renv, rv, pak
  - Tools that install R packages. rig and pixi install R too.
* mirai, crew, mori, mizu
  - Packages for parallel work: mirai runs code in other R processes, crew lets targets use such workers, mori shares objects between them without copies, and mizu passes tasks and data through shared memory.
* air, jarl, panache
  - Command-line programs that format R code, check R code, and format Quarto documents.

:::

## Versions

These are for the machines that start empty. For the benchmarks, see [their own list](benchmarks/index.md#package-versions-tested).

::: {layout-align="left"}

::: {.cell-output-display}

| Software            | Version                      |
| ------------------- | ---------------------------- |
| R, with rig         | 4.6.2                        |
| R, from conda-forge | 4.5.3 (4.6 for the template) |
| Packages from CRAN  | as of 2026-12-24             |
| rig                 | 0.12.1                       |
| Quarto              | 1.11.10                      |
| air, jarl           | 0.13.0, 0.7.1                |
| webR                | 0.6.1 (R 4.6.0)              |
| wrangler            | 4.177.0                      |

: Main versions in the tests. {.caption-top .table}

:::

:::

## Not tested

* **Real sessions and accounts:** Claude, Copilot, Cloudflare, AWS, Google, Supabase and NearlyFreeSpeech.NET.
* **Runners of private repositories,** which have half the processors, and GitHub's larger runners. Prices per task are estimates.
* **The comparison of install tools on macOS and Windows.** `setup-r` itself is tested there.
* **Large data on machines that start empty.** The jobs were small, so the time to get R dominates.
* **Packages from GitHub, Bioconductor or R-universe** in the package tests, apart from polars.
* [Several runners](pipelines/several.md#not-tested), [tunnels](pipelines/tunnels.md#not-tested) and [stores](results/stores.md#what-is-not-tested) have lists of their own.

## Run it again

```{.bash .code-overflow-wrap}
# functions, formats and settings, on your own computer: one topic, or one script
cd bench && Rscript run_suite.R topics=fastfns
# the same on all platforms, for hours, in a copy of the repository on GitHub
gh workflow run benchmarks.yml -f force=true

# machines that start empty: one group of tests, then its log becomes tables in bench/<topic>/results/
gh workflow run bench-cloud.yml -f group=bare # or check, capabilities, matrix, edge, ...
bash bench/logs/save_runs.sh <run id> && Rscript bench/logs/collect.R

# this site, from the results in the repository and on its branch bench-results
git fetch origin && Rscript site/render.R
```

`bench-runners-*.yml` and `bench-stores.yml` have the tests with several runners and with stores. [`docs/architecture.md`](https://github.com/noamross/r-cloud-pipelines/blob/main/docs/architecture.md) says for each table which script made it, and from what.

## Sources

523 limits, prices and other values and 817 claims were read from web pages, mostly those of the platforms, tools and packages themselves, 2026-11-02 to 2026-12-29. Each has its page, a quotation or the place on the page, and the date in [`data/sources/`](https://github.com/noamross/r-cloud-pipelines/tree/main/data/sources). Links in the text go to those pages. The numbers on this site are computed from the files when it is built.
