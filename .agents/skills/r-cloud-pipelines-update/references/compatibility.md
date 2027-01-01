# Compatibility: what works where, and what has to be patched

Read this for step 5 of the skill. It answers four questions for every environment (runners, sessions of Claude and Copilot, containers, Alpine, conda-forge, WebAssembly):

1. Does the template still run there?
2. Which features and packages work there?
3. For each failure: what is the cause, and which repair makes it work?
4. Is each repair that we recommend or ship still needed, and does it still work?

## Start with the report

```sh
cd bench && Rscript compat_report.R      # ref=<commit>  compares the packages with that commit; pins=FALSE  works offline
```

It reads the committed results, writes nothing, and prints:

| Section | What to do |
|---|---|
| Measured on; environments without a result | Choose the groups to run (next section) |
| Fail now | The current state. Some of these are known limits (a machine that is too small, blocked hosts): `site/reference/environments.qmd` names the reasons |
| Changed since the run before | "fails": find the repair. "passes": is the repair still needed? Some tests fail only in some runs, so repeat before you believe a change |
| Failures, or packages, without a row; failures with two rows | Find the cause. The website does not render before each failed probe has exactly one row in `failures.csv`, and each package with a problem a row in `package_notes.csv` |
| Rows for probes or packages that work now | See "When a repair is no longer needed" |
| Repairs whose own probe fails | The advice is wrong now. Find another repair first, then correct every page that gives it |
| Repairs that no probe tries | Give those a probe that a small test can check (below). Advice such as "use a container" needs none |
| Tools with another newest release | Read the release notes for the failures that we list, then see "Raise a version" |

## Are the imitations still right?

A pass in an imitation says nothing if the platform has changed its rules. Before you run `check` or `capabilities`:

- Compare `check/domains-claude.txt` and `check/domains-copilot.txt` with the pages named in their first lines, and change the date there.
- Compare the limits in `check/environments.json` (processors, memory, disk, `/tmp`, time for the setup) with the platforms' pages. Their numbers with addresses are in `data/sources/values_cloud.csv`, `values_r-containers.csv` and `values_r-cloud-agents.csv`.
- After a change to `check/`, run `bash check/test.sh`.

Real sessions and accounts need a person ([issue 16](https://github.com/noamross/r-cloud-pipelines/issues/16)). Never write that something works on Claude, Copilot, Lambda, Cloud Run, Cloudflare or Supabase when only the imitation passed.

## Run what is out of date

A group is out of date when a tool, image, template or rule that it tests has changed since its date in the report, or when the user wants current results. Without a change, conda-forge, rpkgs.com, webR's repository and moving image tags (`debian:trixie-slim`, `alpine:3`) still change by themselves.

| Group of `bench-cloud.yml` | Tests | Results in `bench/` | Run it after a change to |
|---|---|---|---|
| `check` | the template and one script in all environments of `check/environments.json`; the developer tools and pixi in some | `environments/results/environments.csv` | `check/`, `templates/pipeline/`, limits or allowlists of a platform, rig, pixi, webR |
| `capabilities` | every probe in `environments/smoke/capabilities.R` | `environments/results/capabilities.csv` | the probes, rig, pixi, webR, limits or allowlists |
| `matrix` | examples of the packages in `install/sets/matrix.txt`, in each way to install them. `-f environments=webr` runs one way | `packages/results/packages.csv`, `compiled.csv` | R, webR, a base image, `install/sets/matrix` |
| `workflows` | one whole pipeline with crew, DuckDB and four reports | `environments/results/workflows.csv` | targets, crew, Quarto |
| `containers`, `prebuilt` | public images: does R install and load the packages, and how long does it take | `install/results/`, `containers/results/pulls.csv` | an image, rig |
| `cloudflare`, `cloudflare-container` | apps in containers of each size, a Worker, `wrangler dev` | `containers/results/`, `wasm/results/workers.csv`, `worker_loader.csv` | `check/wasm/package.json`, wrangler, plumber, shiny |
| `edge` | package sets in Node, Deno, Bun, Supabase and Lambda | `wasm/results/js_runtimes.csv` | webR, a runtime |
| `alpine`, `freebsd` | everything compiled on Alpine; R on FreeBSD | logs; `environments/results/freebsd.csv` | only when somebody asks about them. The probes of `alpine` need a row in `columns` of `site/reference/capabilities.qmd`, or the page stops |

`bare`, `r-lib-actions` and `cache` measure only time. Run them for the pages about installing.

Start one group at a time, because together they reach the account's limit of jobs. Ask the user which groups to run, unless `AGENTS.md` has a standing approval and the user asked for the whole refresh. GitHub tests the commit that you pushed, so commit and push the branch first.

```sh
gh workflow run bench-cloud.yml --ref <branch> -f group=capabilities
gh run list --workflow bench-cloud.yml --limit 3      # shows the run id
gh run watch <run id> --compact --exit-status
bash bench/logs/save_runs.sh <run id> && Rscript bench/logs/collect.R
# only for matrix, after the lines above. <dir> is a scratch folder outside the repository:
gh run download <run id> -p 'runs-*' -D <dir>/<run id> && Rscript bench/packages/collect.R <dir>
cd bench && Rscript compat_report.R
```

- `packages.csv` holds only the newest run. Run the report before you commit it, or name the commit before with `ref=`.
- A job that ends early leaves no line, and then the older result counts as the newest. Compare the dates in the report with the run.
- Look at the seconds too, not only at what passes. If they jump in all environments of one kind, first ask whether the same thing was timed: since the template has a `Dockerfile`, `setup_s` of the container platforms is the time of `docker build`.
- After a change to `check/`, a new failure may be the imitation that became stricter, and an old pass may have been wrong. {mori} and {mizu} passed on Lambda as long as its imitation had shared memory. Look for the rule in the platform's own pages, and record it in `data/sources/`.
- `check/check.sh` on this computer copies the last commit. Files that are not committed are not tested.

## Find out what has to be patched

For each new failure:

1. **Is it the environment?** Read `detail` in `capabilities.csv`, `error` in `packages.csv`, or the log. If it also fails with way `github`, it is the package or the test. Repeat it once: a download, a random example or memory that is just enough fails only sometimes. "Stopped after 180 s" is the time limit of the probes, which a slow runner can reach.
2. **Repeat it alone,** in the same kind of machine:

   ```sh
   # A slim container (Lambda: lambda. Claude: claude-r. Copilot: copilot-r). Installs all packages of the probes first
   bash check/check.sh cloudflare-standard-2 . "bash bench/environments/smoke/setup.sh" \
     "bench/install/sets/full/.rvenv/bin/Rscript bench/environments/smoke/capabilities.R openxlsx2 openxlsx2_zip"
   # webR in Node
   (cd check/wasm && npm ci) && node bench/environments/smoke/webr.mjs terra_raster
   ```

   conda-forge: `bash bench/install/pixi_full/setup.sh` as the setup, with the run command of `capabilities-pixi` in `bench-cloud.yml`. Alpine: the `Dockerfile` in `references/packages-by-platform.qmd`. The results of an Apple computer are for arm64.
3. **Look for the smallest repair,** in this order: an option or environment variable; a package or system library to add; another version; another package; another platform. Search the package's NEWS and issues before you invent one.
4. **Show that it is the repair.** The same machine and versions fail without it and pass with it. Then try a larger or more awkward input: `terra::writeRaster()` returned in webR for a tiny raster and hung for a larger one.
5. **Give it a probe of its own** beside the one that fails, as `openxlsx2_zip` is beside `openxlsx2`: add it to `capabilities.R` now. Together with its first results add it to `site/reference/probes.csv`, and its name to the column `fix_probe` of `failures.csv`; earlier, the page or `test_compat.R` stops. If it needs a package that the probes do not have yet, add that to `bench/install/sets/full/` and `bench/install/pixi_full/` with their lock files.
6. **Write it down** where people and agents look:

| What failed | Where |
|---|---|
| A probe | `site/reference/failures.csv`: probe, source and label (patterns), why, fix, `fix_probe` |
| A package with rig, in a slim image or from conda-forge | `site/reference/package_notes.csv` |
| A package on Alpine or in webR | the section about it in `references/packages-by-platform.qmd` |
| Anything with an error text, or a silent failure | `references/known-failures.qmd`: the text as it appears, cause, repair, and in "Seen" whether the machine was real or imitated |
| A fault in somebody else's package | "Bugs in other packages" in `docs/decisions.md`. Reporting it needs the user's yes |
| No repair found | the same places, with "unknown", and a row in the open questions |

If a template or an action could apply the repair by itself, propose that to the user: then nobody has to know about it.

## Repairs in what we ship

Try each of these without the repair when the tool in the last column has a new release. If it works without, take the repair out.

| Where | Repair | Tool |
|---|---|---|
| `templates/pipeline/setup.sh`, `actions/setup-r/setup.sh` | unpack only `bin/rig`, because the certificates in the archive hide those of a proxy | rig |
| `actions/setup-r/setup.sh` | R-devel gets its binaries from R-universe; renv's `.Rprofile` is switched off | Posit Package Manager, renv |
| `actions/check-package/check.sh` | the program `test` stands in for qpdf and Ghostscript where they are missing | R, GitHub's images |
| `bench/install/pixi_template/setup.sh` | `SSL_CERT_FILE`; a second try of `pixi install` | pixi |
| `templates/app/Dockerfile` | `LANG`, `R_USER_CACHE_DIR`, tini as the first process | the base image, bslib |
| `check/environments.json`, commands of `webr-node` and `webr-deno` | V8's flags that save memory | webR, Node, Deno |
| `bench/packages/alpine.sh`, `rpkgs.R` | `libintl` loaded first; the header that names the version of R; the index of Alpine 3.23 for 3.22 | rpkgs.com, Alpine |

Also read "Bugs in other packages" in `docs/decisions.md`: has a release repaired one of them?

## When a repair is no longer needed

1. One pass is not enough. Find the reason in the release notes, or see it pass in two runs.
2. Users get the versions that we pin. The repair stays until the pinned version has the correction.
3. Then take out, in one change: the row in `failures.csv` or `package_notes.csv`, the row in `known-failures.qmd`, the sentence on other pages (`git grep` for the option or function), and the code in "Repairs in what we ship". For code in templates and actions, propose it to the user first.
4. If people with older versions still need it, keep the row in `known-failures.qmd` and name the version that corrects it.

## Raise a version

Ask first. `git grep -nF '<old version>'` finds every place. The report sees only versions written in an address, not those in variables (`actions/setup-r/setup.sh`, `bench/install/docs_tools.sh`, `bench/install/recipes/rig.sh`). New checksums come from the release page. Then run `actionlint`, `test-actions.yml`, and the groups from the table above.

- **R:** also `r-versions` and the lock file in each `bench/install/sets/*/` and in `templates/`, image tags, and `contrib/4.6` and `r_minor` in `bench/install/`.
- **webR:** `check/wasm/` and `templates/webr-function/` have a `package.json` and a lock file each, and copies of the same scripts.

## Finish

Steps 6 and 9 of the skill render the pages and record the pass. For compatibility also:

- Read the diffs of `packages-by-platform`, `choosing-where-to-run`, `container-images` and `known-failures`. If the best choice for a platform has changed, propose the new advice to the user.
- If several packages came or went, refresh the shares of packages with a binary: `bash bench/install/fetch_indexes.sh <dir>`, then `Rscript bench/install/coverage.R <dir>` and `Rscript bench/install/coverage_rpkgs.R`.

## Add an environment

| For | Change |
|---|---|
| the template and the script | an entry in `check/environments.json`; for a new platform also `imitated` in `bench/cloud_data.R` |
| the developer tools, pixi, the probes | its name in the jobs `check-dev`, `check-pixi`, `capabilities` of `bench-cloud.yml`; for the probes also the table `columns` in `site/reference/capabilities.qmd` |
| the packages | a step and the name in the job `matrix-run`; `ways` in `site/reference/packages.qmd` and `references/packages-by-platform.qmd`; `places` in `bench/compat_report.R` if notes in `package_notes.csv` are about it |
