# Package checks

**When this matters.** An R package needs `R CMD check` on several systems.

## The reusable workflow

Put this in `.github/workflows/check.yml`:

``` yaml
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

| Event | Runs |
|----|----|
| Push to any branch | Linux, current R |
| Pull request that is ready for review | five checks: Linux, macOS, Windows, R-devel, previous R |
| Draft from a branch of the same repository | nothing (the push checks Linux) |
| Draft from a fork | Linux |

- Keep both triggers and the type `ready_for_review`. Without it, marking a draft as ready runs nothing.
- A push to the branch of a ready pull request starts both events, so Linux runs twice. In a private repository that is one more billed job for each push; the workflow below avoids it.
- **Warnings fail the check, notes do not.**
- The packages come from `DESCRIPTION`. Lock files are ignored.
- When a check fails, the folder `*.Rcheck` is uploaded as an artifact.
- The five systems are fixed. For others write a workflow of your own.
- The checks are called `check / Linux, current R (release)`, `check / macOS`, `check / Windows`, `check / Linux, R-devel` and `check / Linux, previous R`, where `check` is the name of your job. Branch protection that requires another name needs a change in the settings, or a workflow of your own with that name.
- Vignettes: Pandoc is added for `.Rmd`, Quarto for `.qmd`.

| Input | Default | Meaning |
|----|----|----|
| `extent` | `auto` | `quick` (Linux only), `full` (all five), `auto` (the table above) |
| `working-directory` | `.` | folder of the package |
| `packages` | none | more packages, separated by spaces |
| `before` | none | bash commands before the check, for example to install a program that tests need |
| `error-on` | `warning` | `note`, `warning` or `error` |

**Fewer minutes, and all five on demand** (for example before a release to CRAN): Linux once for each push to a draft, all five when it is ready. Branches without a pull request are not checked.

``` yaml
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

`R CMD check` runs with `--as-cran --no-manual`, `NOT_CRAN=true` (so `skip_on_cran()` does not skip) and without CRAN's incoming checks. It is not the whole of what CRAN does.

## A workflow of your own

Needed for other systems (arm, other R versions), for packages from private repositories, or for more steps. `actions/check-package` is the check alone.

``` yaml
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

- Give `r-version` even for the current R (`release`) if the package folder has a lock file. Otherwise the check runs with the locked packages and the package's own dependencies may be missing.
- `check-package` leaves its results in `$RUNNER_TEMP/r-check`, its status in the output `status` and in the summary of the run. `R CMD check` output is in the log. It uploads nothing: add `actions/upload-artifact` with `if: failure()` and the path `${{ runner.temp }}/r-check/*.Rcheck`.
- Private dependencies: add a step before `setup-r` that gives git and R the credentials, from a secret. Secrets are not given to pull requests from forks. Not tested.

## Traps

- `error-on` takes a plain word here (`note`). `r-lib/actions/check-r-package` takes a quoted R string (`'"note"'`).
- A package with C or C++ code is compiled on every system. On Windows the action adds Rtools, which takes time.
- `Suggests` that cannot be installed are skipped, and `_R_CHECK_FORCE_SUGGESTS_` is false. Tests that need one must use `skip_if_not_installed()`.
- A test that needs a program (a database, Java, Quarto) needs it in `before`, or its own step.
- Runners have no `qpdf`, so the size of PDF files in `inst/doc` is not checked. For vignettes in PDF add `before: if [ "$RUNNER_OS" = Linux ]; then sudo apt-get install -y qpdf; fi`.
- To check on Linux before you push, run the same `R CMD build` and `R CMD check --as-cran` in a container, with `LANG=C.UTF-8`; without a UTF-8 locale the check warns.
