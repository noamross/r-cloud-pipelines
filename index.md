# Fast R pipelines, on your computer and in the cloud

This site shows how to make R code faster, and how to run it on machines that start empty and disappear after minutes: GitHub's runners, the cloud sessions of Claude and Copilot, containers and WebAssembly. Most pages open with what to do and have code to copy. The advice rests on our own measurements.

## What do you want to do?

| You want to                                            | In short                                                                                                                                                                      | Read                                                                              |
| ------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| make slow R code or a slow pipeline faster             | The choice of function often decides. In 97 of 229 tasks that we timed, the slowest way took at least ten times as long as the fastest                                        | [Faster pipelines](faster/index.md)                                               |
| set up R on GitHub Actions                             | One step does it. rig, which it uses, installed R and 146 packages in 6.2 s without a cache. The usual actions took 102 s with theirs                                         | [Set up R in seconds](github/index.md)                                            |
| check a package on Linux, macOS and Windows            | Call one workflow, with few billed minutes while you work on a draft                                                                                                          | [Check a package](github/packages.md)                                             |
| run a pipeline on GitHub, every night for example      | Keep its results in the cache. A run with nothing to update took 3.9 to 5.7 s, setup of R not included                                                                        | [One runner that keeps its results](pipelines/index.md)                           |
| spread a long pipeline over several runners            | 48 tasks of 20 s took 242 s on one runner and 94 s with three more. It saves time, not billed minutes                                                                         | [Several runners](pipelines/several.md)                                           |
| share results between computers, colleagues and GitHub | Try the simple ways first. For more there is our package tarchive                                                                                                             | [Which way for which case](results/index.md)                                      |
| let Claude or Copilot run your code in the cloud       | R is missing there, and the hosts of its packages are blocked. With a setup script and four more hosts allowed, a pipeline with a report was done after 15 s, in an imitation | [Claude and Copilot](agents/index.md)                                             |
| run a job, an API or a Shiny app in a container        | Give it 1 GiB of memory or more. With 512 MiB, a small pipeline finished in 2 of 7 runs                                                                                       | [Images and jobs](containers/index.md), [APIs and Shiny apps](containers/apps.md) |
| call an R function from JavaScript                     | R runs as WebAssembly in Node, Deno, Bun and edge workers. It started in 0.5 to 0.8 s in the first three                                                                      | [WebAssembly](wasm/index.md)                                                      |
| have one setup for all of these                        | One lock file and one script serve your computer, GitHub, agents and containers                                                                                               | [Set up a repository](reference/setup.md)                                         |
| find out where a job should run                        | A table by kind of job, from a single script to a Shiny app                                                                                                                   | [Choose where to run](reference/choose.md)                                        |

: Where to start {.caption-top .table}

If something fails, search [What goes wrong](reference/failures.md) for the error text. For a package or a feature, look at [Packages](reference/packages.md) and [What works where](reference/capabilities.md).

## How far to trust this

* **Only GitHub's runners are real machines of the platform.** Those of Claude, Copilot, Cloudflare, AWS and Google were imitated on them, with the limits and network rules that the platforms publish. Nothing ran on an account there.
* **Small differences mean little.** Runners are shared machines. The slowest run of an installation took up to 2.1 times as long as the fastest of the same kind. Many other times come from a single run, and the pages say so.
* **Comparisons of functions are firmer.** They ran on 9 platforms with Linux, macOS and Windows, and are repeated once a month if R or a package has a new version.
* **Some tools are young.** The projects and lock files of rig are [new since September 2026](https://github.com/r-lib/rig/releases/tag/v0.10.0). tarchive, crew.gha and the actions of this project are new as well, and may change.

[How it was measured](methods.md) has the details, and what was not tested.

## Let an agent do the work {#let-an-agent-do-the-work}

The same knowledge is packed into seven skills, which are instructions that a coding agent loads when a task needs them. For Claude Code:

```{.bash .code-overflow-wrap}
claude plugin install r-cloud-pipelines --marketplace noamross/r-cloud-pipelines
```

For another agent, copy the folders in [`skills/`](https://github.com/noamross/r-cloud-pipelines/tree/main/skills) to where it looks for skills. Then ask in your own words:

| Skill                 | Ask, for example                                                           |
| --------------------- | -------------------------------------------------------------------------- |
| `targets-performance` | "Why is this pipeline slow? Make it faster."                               |
| `targets-cloud-cas`   | "Two colleagues should reuse the results of this pipeline."                |
| `r-fast-gha`          | "Our checks take 15 minutes. Make them faster, with fewer billed minutes." |
| `r-targets-gha`       | "Run this pipeline on GitHub every night, and build only what changed."    |
| `r-cloud-agents`      | "Make this repository work in Claude's cloud."                             |
| `r-containers`        | "Put this Shiny app on Cloud Run."                                         |
| `r-webr`              | "Our Node server has to call this R function."                             |

: The skills {.caption-top .table}

## Take only the parts that you need

* **[Templates](https://github.com/noamross/r-cloud-pipelines/tree/main/templates)** to copy: a pipeline with a report, a package, an API or Shiny app in a container, a function as WebAssembly.
* **[Actions and workflows](https://github.com/noamross/r-cloud-pipelines#in-github-actions)** for GitHub: set up R, keep the results of a pipeline, check a package, try a repository in other environments.
* **R packages:** [tarchive](results/stores.md) stores results in several places at once, and [crew.gha](pipelines/several.md) adds GitHub runners to a pipeline.

Each page also exists as Markdown, for agents: write `.md` in place of `.html` in its address. [`llms.txt`](https://noamross.github.io/r-cloud-pipelines/llms.txt) lists them all.
