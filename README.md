# r-cloud-pipelines

R [{targets}](https://docs.ropensci.org/targets/) pipelines that run fast, on your own computer and on machines that start empty and disappear after minutes: GitHub runners, the cloud machines of Claude and Copilot, containers, and JavaScript runtimes.

**[The website](https://noamross.github.io/r-cloud-pipelines/) shows what was measured and what follows from it.** This repository holds the tools:

| You want to | Use |
|---|---|
| speed up a slow pipeline | the agent skill [`targets-performance`](#the-skills), or the [guides](https://noamross.github.io/r-cloud-pipelines/faster/index.html), which need no agent |
| run a pipeline, an app or an R function on GitHub, in an agent's cloud session, in a container or as WebAssembly | the [agent skill](#the-skills) for that place, or a [template](#templates) to copy |
| set up R on GitHub's runners, check a package, or keep a pipeline's results between runs | the [actions and workflows](#in-github-actions) |
| see whether your repository works in those places | the reusable workflow [`r-env-check.yml`](#try-a-repository-in-other-environments) |
| share the results of a pipeline between computers, colleagues and automatic runs | the R package [tarchive](https://github.com/noamross/tarchive) |
| spread one pipeline over several GitHub runners | the R package [crew.gha](https://github.com/noamross/crew.gha). First read [when that pays](https://noamross.github.io/r-cloud-pipelines/pipelines/several.html) |

## Install

```sh
claude plugin install r-cloud-pipelines --marketplace noamross/r-cloud-pipelines
# other agents: copy or symlink the folders in skills/ that you want into the agent's skills directory
```

## The skills

Describe the task to the agent, or call a skill by its name.

| Skill | What for |
|---|---|
| `targets-performance` | a pipeline that is slow, needs too much memory or builds too much again |
| `targets-cloud-cas` | results that other computers, colleagues, automatic runs or readers of a paper can take over instead of building them |
| `r-fast-gha` | R and packages on GitHub's runners in seconds, package checks on several systems, fewer billed minutes |
| `r-targets-gha` | a pipeline in GitHub Actions that builds only what changed, on one runner or on several |
| `r-cloud-agents` | a repository with R code that works in the cloud sessions of Claude and Copilot |
| `r-containers` | a script, pipeline, API or Shiny app on Cloud Run, Lambda or Cloudflare Containers |
| `r-webr` | an R function as WebAssembly in Node, Deno, Bun or an edge worker |

Each has a `SKILL.md` with the method and pages in `references/` that are loaded when needed. The numbers in the pages are computed from the measurements in this repository or come from a cited source, and what was only tried in an imitation or not at all says so.

### targets-performance

It profiles a pipeline's store, build graph and machine with shipped read-only scripts, predicts what each change will buy, and proposes strategies ranked by gain, exactness and risk: fast replacement functions, vectorization and string tricks, model fitting, operation order, storage formats, one big table that many targets read, memory settings, branching and batching, crew parallelism without thread oversubscription, quicker rebuilds after small edits, stores shared by several versions of the code, remote parquet with duckdb, downloads, BLAS and worker start-up. Every recommendation carries a measured speedup and its output-identity risk, and the user picks what to implement.

`scripts/` has `check_versions.R`, `machine_profile.R`, `tar_profile.R`, `tar_dag.R`, `tar_partial.R` (what each reader of a big target uses), `tar_blast.R` (what an edit reruns), `startup_cost.R`, `tar_snapshot.R`, `formats.R`, and `profile_pipeline.R` + `profile_summary.R`. Only `profile_pipeline.R` runs the commands of targets, and only after `run=TRUE`; those that need the graph evaluate `_targets.R`, as every `tar_*()` function does.

The scripts also run by hand from the root of a project:

```sh
Rscript path/to/skills/targets-performance/scripts/tar_profile.R   # store and script come from the project's settings
```

## Templates

| Folder | What |
|---|---|
| [`templates/pipeline/`](templates/pipeline/) | a {targets} pipeline with a Quarto report |
| [`templates/package/`](templates/package/) | an R package with tests and checks |
| [`templates/app/`](templates/app/) | a plumber API or a Shiny app in a container, for Cloud Run or Cloudflare |
| [`templates/webr-function/`](templates/webr-function/) | one R function as WebAssembly, in Node, Deno or a Cloudflare Worker |

Copy a folder with its hidden files. In the first three, `setup.sh` installs R and the packages on a machine without them. Claude and Copilot run it by themselves in the cloud.

## In GitHub Actions

The actions and workflows are still beta. The tag `v0` moves to each new release, and a release may change something that you use. The notes of the release then say so. To stay with one release, name it in full, for example `@v0.9.0`.

```yaml
# R, and the packages from rproj.lock, renv.lock or DESCRIPTION. Linux, macOS and Windows.
- uses: noamross/r-cloud-pipelines/actions/setup-r@v0
  with:
    packages: covr      # more packages, if you need them
    # r-version: devel  # or release, oldrel, 4.5. Takes the packages from DESCRIPTION, not a lock file
```

```yaml
# Keep the results of a targets pipeline, so that the next run builds only what changed
concurrency: # in the workflow or the job: two runs at once would lose the results of one
  group: targets-${{ github.ref }}

# and in the steps of the job
- uses: noamross/r-cloud-pipelines/actions/targets-store/restore@v0
  # with:
  #   path: analysis/_targets  # needed if the pipeline is in a subfolder
  #   also: analysis/output    # files written outside the store, one per line
  # Give save the same path and also.
- run: Rscript -e 'targets::tar_make()'
  timeout-minutes: 300 # less than the job has, so that there is time to save
- uses: noamross/r-cloud-pipelines/actions/targets-store/save@v0
  if: always()
```

Set `path` if the pipeline is in a subfolder. It is relative to the root of the repository. The page of the run then says how many targets were built, which ones failed and which took longest.

```yaml
# .github/workflows/check.yml: check an R package. A push is checked on Linux. A pull request that is
# ready for review runs Linux, macOS, Windows, R-devel and the previous R.
on:
  push:
    branches: ['**']
  pull_request:
    types: [opened, synchronize, reopened, ready_for_review]
jobs:
  check:
    uses: noamross/r-cloud-pipelines/.github/workflows/r-check.yml@v0
```

`actions/check-package` is the check alone, for workflows of your own. The comments at the top of each file describe all settings.

## Try a repository in other environments

This workflow runs your setup and your pipeline in the environments that you name. GitHub's runners are real, the others are imitated with their published limits and network rules.

```yaml
# .github/workflows/environments.yml
on: workflow_dispatch
jobs:
  environments:
    uses: noamross/r-cloud-pipelines/.github/workflows/r-env-check.yml@v0
    with:
      environments: github claude-r copilot-r lambda   # all names: check/environments.json
      required: github claude-r                        # the workflow fails if one of these does
      setup: bash setup.sh
      run: rig run make
```

## In this repository

| Path | What |
|---|---|
| `skills/`, `references/` | the skills, and the Quarto sources of their reference pages |
| `templates/`, `actions/`, `check/` | setups to copy, actions, and the imitated environments |
| `bench/` | all benchmarks and measurements, by topic, with their results |
| `site/` | the sources of the website |
| `data/sources/` | facts and published values, with URL, date and quotation |
| `docs/` | decisions, architecture, plan, status |

`AGENTS.md` says how to run things.

## License

[MIT](LICENSE).
