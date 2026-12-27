# Check a package

**Call one reusable workflow.** A push that changes more than Markdown files is checked on Linux. A pull request that is ready for review gets five checks: Linux, macOS, Windows, R-devel and the previous R. A public repository [pays nothing](https://docs.github.com/en/billing/concepts/product-billing/github-actions) for this.

## Copy this workflow

Put it in `.github/workflows/check.yml`:

```{.yaml .code-overflow-wrap}
name: Check
on:
  push:
    branches: ['**']
    paths-ignore: ['**.md']
  pull_request:
    types: [opened, synchronize, reopened, ready_for_review]

permissions:
  contents: read

concurrency: # a new push stops the checks of the one before
  group: ${{ github.workflow }}-${{ github.event_name }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  check:
    uses: noamross/r-cloud-pipelines/.github/workflows/r-check.yml@main
```

| Event                                      | What is checked                            |
| ------------------------------------------ | ------------------------------------------ |
| Push to any branch                         | Linux, current R                           |
| Pull request that is ready for review      | Linux, macOS, Windows, R-devel, previous R |
| Draft from a branch of the same repository | nothing more: the push checks Linux        |
| Draft from a fork                          | Linux                                      |

: When each check runs {.caption-top .table}

Keep both triggers and the type `ready_for_review`. Without it, marking a draft as ready runs nothing.

## What a check does

* It runs `R CMD build` and `R CMD check --as-cran --no-manual`, without CRAN's incoming checks. It is not all that CRAN does.
* **Warnings fail the check, notes do not.**
* `skip_on_cran()` does not skip.
* The packages come from `DESCRIPTION`. Lock files are ignored.
* A suggested package that cannot be installed is skipped, so tests that need one must use `skip_if_not_installed()`.
* Pandoc is added for `.Rmd` vignettes, Quarto for `.qmd`.
* When a check fails, the folder `*.Rcheck` is uploaded as an artifact.
* R-devel takes binaries from R-universe, which builds them for [one release of Ubuntu](https://cran.r-universe.dev/api/sysdeps). If the runner has another, packages are compiled.
* On Windows, a package with a `src/` folder gets Rtools, which takes time.
* Runners have no `qpdf`, so the size of PDF files in `inst/doc` is not checked. To check it on the Linux runners, add `before: if [ "$RUNNER_OS" = Linux ]; then sudo apt-get install -y qpdf; fi`.

| Input               | Default   | Meaning                                                                          |
| ------------------- | --------- | -------------------------------------------------------------------------------- |
| `extent`            | `auto`    | `quick` (Linux only), `full` (all five), `auto` (the table above)                |
| `working-directory` | `.`       | folder of the package                                                            |
| `packages`          | none      | more packages, separated by spaces                                               |
| `before`            | none      | bash commands before the check, for example to install a program that tests need |
| `error-on`          | `warning` | `note`, `warning` or `error`                                                     |

: The inputs of `r-check.yml` {.caption-top .table}

The checks are called `check / Linux, current R (release)`, `check / macOS`, `check / Windows`, `check / Linux, R-devel` and `check / Linux, previous R`, where `check` is the name of your job. If branch protection requires another name, change it in the settings.

## Minutes in a private repository

Each job is [rounded up to a whole minute](https://docs.github.com/en/billing/reference/actions-runner-pricing). So a full check of five jobs costs at least \$0.090, an estimate from GitHub's prices, of which macOS is \$0.062. A push to a draft costs at least \$0.006. Longer checks cost more; this site has not timed them. A push to the branch of a ready pull request starts both events, so Linux runs twice.

To spend less, check Linux once for each push to a draft, all five when it is ready, and all five when you ask, for example before a release to CRAN. Branches without a pull request are then not checked.

```{.yaml .code-overflow-wrap}
on:
  push:
    branches: [main]
  pull_request:
    types: [opened, synchronize, reopened, ready_for_review]
  workflow_dispatch: # all five

permissions:
  contents: read

concurrency:
  group: ${{ github.workflow }}-${{ github.event_name }}-${{ github.ref }}
  cancel-in-progress: true

jobs:
  check:
    uses: noamross/r-cloud-pipelines/.github/workflows/r-check.yml@main
    with:
      extent: ${{ github.event_name == 'workflow_dispatch' && 'full' || github.event.pull_request.draft && 'quick' || 'auto' }}
```

## Other systems: a workflow of your own

For arm, other versions of R, private packages or more steps, use the two actions that the reusable workflow is made of.

```{.yaml .code-overflow-wrap}
on: [pull_request]
permissions:
  contents: read
jobs:
  check:
    strategy:
      fail-fast: false
      matrix:
        include:
          - {os: ubuntu-24.04-arm, r: release}
          - {os: windows-latest, r: '4.4'}
    runs-on: ${{ matrix.os }}
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v6
      - uses: noamross/r-cloud-pipelines/actions/setup-r@main
        with:
          r-version: ${{ matrix.r }}
      - uses: r-lib/actions/setup-pandoc@v2
      - uses: noamross/r-cloud-pipelines/actions/check-package@main
        with:
          error-on: note
```

* Give `r-version`, even `release`, if the package folder has a lock file. Otherwise the check runs with the locked packages, and dependencies of the package may be missing.
* `check-package` uploads nothing. Add `actions/upload-artifact` with `if: failure()` and the path `${{ runner.temp }}/r-check/*.Rcheck`.
* For private dependencies, add a step before `setup-r` that gives git and R the credentials from a secret. Pull requests from forks do not get secrets. Not tested.

## Coming from r-lib/actions

| Before                                                                                                                                                                                                               | After                                                                                  |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| `setup-r` and `setup-r-dependencies`                                                                                                                                                                                 | `setup-r` of this project, with `r-version: release`                                   |
| `r-version: oldrel-1`                                                                                                                                                                                                | `r-version: oldrel`                                                                    |
| `extra-packages: any::covr, local::.`                                                                                                                                                                                | `packages: covr`; if a later step needs your package installed, `run: R CMD INSTALL .` |
| `extra-packages: any::rcmdcheck`, `needs: check`                                                                                                                                                                     | remove                                                                                 |
| Pandoc and Quarto, which `setup-r-dependencies` [adds](https://github.com/r-lib/actions/blob/v2/setup-r-dependencies/README.md) [by itself](https://github.com/r-lib/actions/blob/v2/setup-r-dependencies/README.md) | steps of their own                                                                     |
| `check-r-package` with `error-on: '"note"'`                                                                                                                                                                          | `check-package` with `error-on: note`                                                  |

: What changes {.caption-top .table}

Keep `r-lib/actions` if packages have to compile and [need system libraries](https://github.com/r-lib/actions/blob/v2/setup-r-dependencies/README.md), or if you use inputs of `check-r-package` such as `args` and `build_args`. If the default branch requires checks by name, update the list, or pull requests wait for the old names.

## Before you push

You can also develop a package in Claude's or Copilot's cloud machine. The template's [`setup.sh`](https://github.com/noamross/r-cloud-pipelines/blob/main/templates/package/setup.sh) installs rig, R, what `DESCRIPTION` lists, devtools, lintr, air and jarl. [R in the cloud sessions of Claude and Copilot](../agents/index.md) says how to start it. To check on Linux before a push, run `R CMD build` and `R CMD check --as-cran` in a container with `LANG=C.UTF-8`. Without a UTF-8 locale the check warns.
