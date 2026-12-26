# Changing a workflow from r-lib/actions

**When this matters.** A repository already uses `r-lib/actions`, and its jobs spend their time on setup.

## What it gains

| Tool                              | R and packages | Runs |
|:----------------------------------|:---------------|-----:|
| rig                               | 6.2 s          |    3 |
| r-lib/actions, later runs (cache) | 102 s          |    2 |
| r-lib/actions, first run          | 3 min          |    2 |

146 packages on `ubuntu-latest`, medians; "rig" is what `actions/setup-r` runs. Source: measurements `install/installs.csv`, GitHub Actions, 2026-12-25. A small package gains less. Time the old workflow first.

## When to keep r-lib/actions

- It works, and setup is a small part of the job.
- Packages compile and need system libraries: `setup-r-dependencies` installs them on some Linux distributions[^1]. `actions/setup-r` does not (portable binaries need none).
- You rely on `Config/Needs` fields[^2], or on inputs of `check-r-package` such as `args` and `build_args`.
- The organization allows only actions that many use. `actions/setup-r` is new and used as `@main` until a tag `v1` exists. To pin it, put a commit SHA in place of `main`.

## What stays the same

Triggers, `runs-on`, the matrix, `actions/checkout`, your own steps, `setup-pandoc`, `setup-tinytex` and `quarto-actions/setup`.

## What changes

| Before | After |
|----|----|
| `r-lib/actions/setup-r` and `setup-r-dependencies` | one step, `noamross/r-cloud-pipelines/actions/setup-r@main` |
| `r-lib/actions/setup-renv` | the same step |
| `r-version: oldrel-1` | `r-version: oldrel` |
| `extra-packages: any::covr, local::.` | `packages: covr`; if a later step needs your package installed, `run: R CMD INSTALL .` |
| `needs: website` | list the packages in `packages` |
| `use-public-rspm`, `http-user-agent`, `cache-version` | remove |
| `check-r-package` with `error-on: '"note"'` | `actions/check-package` with `error-on: note` |

``` yaml
on: [pull_request]
jobs:
  check:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v6
      - uses: r-lib/actions/setup-pandoc@v2
      - uses: noamross/r-cloud-pipelines/actions/setup-r@main
        with:
          r-version: release
          packages: covr
      - uses: noamross/r-cloud-pipelines/actions/check-package@main
```

## Steps

1.  Work on a branch, and keep a link to a run of the old workflow.
2.  Decide what gives the packages. **`setup-r-dependencies` reads `DESCRIPTION`; `actions/setup-r` without `r-version` reads a lock file first.** For a package, set `r-version` (`release`). For a project with `renv.lock` or `rproj.lock`, leave it out.
3.  Replace the setup steps, then the check step, as in the table. A plain package check can use the whole reusable workflow instead (`package-checks.md`).
4.  If the workflow sets `GITHUB_PAT` for packages from GitHub, leave it (not tested).
5.  Push the branch and open a pull request. Compare the check status and the versions in the log with the old run.
6.  A package that fails to load or to compile: see `setting-up-r.md` for system libraries, or go back for that job. The two ways can be used side by side.

[^1]: Source: <https://github.com/r-lib/actions/blob/v2/setup-r-dependencies/README.md> (retrieved 2026-12-26; pak automatically install the system dependencies of all installed R packages on the following Linux Distributions:).

[^2]: Source: <https://github.com/r-lib/actions/blob/v2/setup-r-dependencies/README.md> (retrieved 2026-12-26; `Config/Needs` fields to install from the DESCRIPTION, the `Config/Needs/` prefix will be automatically included.).
