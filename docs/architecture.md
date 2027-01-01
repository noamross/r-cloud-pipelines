# Architecture

Three kinds of measurement feed the skills and the website. Each has its own way from the machine to a table:

```
benchmarks.yml       -> artifacts -> branch bench-results -> site/, references/
bench-cloud.yml      -> logs -> bench/logs/save_runs.sh    -> bench/logs/raw/         -> bench/logs/collect.R           -> bench/<topic>/results/ -> site/, references/
bench-runners-*.yml,
bench-stores.yml     -> logs -> bench/logs/save_runs.sh -r -> bench/logs/raw/runners/ -> bench/runners/probe_results.R  -> bench/{runners,stores}/results/ -> site/, references/
```

## The skills

| Path | Made by | From |
|---|---|---|
| `skills/<name>/SKILL.md` | by hand, after `.agents/shared/context/writing-skills.md` | the pages, trials by fresh agents |
| `skills/<name>/references/<page>.md` | `Rscript references/render.R`: Quarto 2, then Pandoc, then a copy for each skill that the header of the page names | `references/<page>.qmd`; numbers through `references/_helpers.R` and `bench/cloud_data.R` from `bench/*/results/*.csv`, `bench/ci-results/`, `bench/logs/raw/runners/` (dates of runs) and `data/sources/`; environments from `check/environments.json`; tables by hand from `site/wasm/platforms.csv` and `site/reference/package_notes.csv`; files that readers copy from `templates/` and `bench/install/pixi_template/`. All of these start `test-skills.yml` |
| verdicts of `evals/run.R` (on the screen, not kept) | `claude plugin eval` in new sessions | `evals/prompts.csv`, a copy of `skills/` |

## Benchmarks of pipelines, and the skill targets-performance

| Path | Made by | From |
|---|---|---|
| `bench/<topic>/results/*.csv` | `bench/<topic>/*.R` via `bench/run_suite.R` or `run_capped.R` | synthetic data, package versions in rows |
| `bench/*/results/*_linux.csv` | `bench/docker/*.R`, `*.sh` via `bench/docker/run.sh`; `c5_mori_linux.csv` by `bench/targets_mech/c5_mori.R` with `C5_OUT` set | Linux container (`bench/docker/Dockerfile`) |
| `bench/docker/results/b7_duckdb_spill.csv` | transcribed by hand from the `bench/docker/b7_mem_duckdb.R` run log | Linux container, `--memory=2g` |
| `skills/targets-performance/references/<name>.md` | as above; `benchmarks.md` also with `bench/platform_results.R`; `benchmarks-full.md` holds every local row of the pipeline topics (`pipeline_files()` in `_helpers.R`), for searching | `bench/*/results/*.csv`, `data/sources/values_*.csv`, `facts_*.csv`, `skills/targets-performance/tested-versions.csv`, `format-throughput.csv`, `bench/ci-results/`, `site/benchmarks/files.csv` (which files compare platforms, not methods) |
| `data/sources/facts_*.csv`, `values_*.csv` | research agents; `facts_G.csv` holds the facts first cited by the site guides and the references of 2026-12-22; `values_case.csv` transcribed from unpublished case notes | web sources, local help pages, unpublished case notes |
| `skills/targets-performance/tested-versions.csv` | `bench/write_tested_versions.R` | installed bench library |
| `skills/targets-performance/format-throughput.csv` | `bench/storage/write_throughput.R` | `bench/storage/results/storage.csv` |
| all three generated outputs above | `bench/refresh_outputs.R` (one command) | as above |
| `bench/ci/run_log.csv`, `bench/ci/logs/*.log` (gitignored) | `bench/run_suite.R` | scripts listed in `bench/suite.csv` |
| `bench-results` branch: `runs/<date>-<HHMMSS>-<sha7>/<label>/`, `latest/<label>/` (replaced per topic directory, so it can mix runs when a shard failed before uploading), `latest/versions.csv`, `index.csv` | `.github/workflows/benchmarks.yml` (`store` job) | per-runner artifacts `bench-<label>-s<shard>` (merged per label; run logs concatenated; `session_info.txt`, `machine_profile.txt`, `versions.csv` kept from the last shard copied, where optional packages of other shards can be old copies from the cached library: their true versions are in the `packages` column of the results): `bench/*/results/`, `bench/ci/` (run log, `session_info.txt`, `machine_profile.txt`, `versions.csv`); `latest/versions.csv` from the `check-updates` job's `versions` artifact, stored only when a runner wrote a run log |
| NEWS report `news-since-<date>.md` (bench scratch dir, not in repo) | `bench/news_since.R` | `skills/targets-performance/tested-versions.csv`; r-source `doc/NEWS.Rd`, CRAN GitHub mirror `NEWS.md`, `gh release list` |
| `bench/known_faults.csv` | `bench/known_faults.R` | the packages in the library, or in the one that `lib=` names; the list of faults is in the script, the reasons in `docs/decisions.md` |
| `bench/ci-results/<label>/`, `bench/ci-results/flags.csv` | `bench/ci_results.R` | `bench-results` branch (`latest/`, previous run via `index.csv`) |
| `bench/blas/results/blas.csv`, `blas_diffs.csv` (`blas_<variant>.rds` gitignored) | `bench/blas/blas.R`, once per BLAS variant | R's linked BLAS |
| `gh-pages` branch, served by GitHub Pages; `site/_site/` here (ignored by git) | `site.yml`; here `Rscript site/render.R`, which reads the last fetched copy of the branch `bench-results` | see "The website" |
| optional packages in the benchmark library | `bench/install_extra.R` | `bench/extra_packages.csv` (written by hand; also read by `write_tested_versions.R out=` and `tests/test_run_suite.R`) |
| `bench/blind_test/results.csv` | by hand after each blind test | the agent's answer to `prompt.md`, scored against `problems.csv` |
| blind-test project (a temporary folder) | `bench/blind_test/make_project.R` | `bench/blind_test/project/`, synthetic data |

## The website

| Pages | Made from |
|---|---|
| `site/benchmarks/` | branch `bench-results`, through `site/_benchmarks.R` and `bench/platform_results.R`; one page per topic, all from `_topic.qmd`; descriptions of topics and results files in `topics.csv` and `files.csv`; changes since the run before from `flags.csv` of `bench/ci_results.R` (`CI_FLAGS`) |
| `site/faster/` | the same, through `site/_guide.R`; where the branch has no rows, the committed `bench/<topic>/results/*.csv`, labelled as one machine; order and descriptions in `guides.csv`, replacements in `swaps.csv` |
| all other pages | `site/_site.R` and `bench/cloud_data.R`: `bench/<topic>/results/` of cloud machines, runners and stores, `data/sources/`, `bench/suite.csv`, `bench/packages/packages.csv`, `skills/r-containers/references/known-failures.md`. Code to copy is shown from `templates/`, `bench/install/pixi_template/` and `bench/install/script_example/`; hosts, limits and versions come from `check/environments.json` and `check/wasm/package.json` |
| `*.csv` in `site/reference/`, `site/wasm/` | by hand: judgment and explanations that the pages show beside the numbers. `fix_probe` in `failures.csv` names the probe that tries the repair; only `bench/compat_report.R` reads it |

## Cloud machines

| Path | Made by | From |
|---|---|---|
| `bench/logs/raw/<run>.txt` | `bench/logs/save_runs.sh <run>` | logs of `bench-cloud.yml`; the runs up to 2026-12-25 are from `noamross/rcloud` |
| `bench/packages/results/packages.csv`, `examples.csv.gz` | `bench/packages/collect.R <folder>` | artifacts `runs-*` of the group `matrix`, in one folder per run. Environments that no run covers keep the rows of `examples.csv.gz`. Alpine: `alpine.sh` and `rpkgs.R` |
| `bench/install/results/coverage.csv`, `availability.csv` | `bench/install/coverage.R <folder>`, then `coverage_rpkgs.R` | package indexes, downloaded by `bench/install/fetch_indexes.sh`; indexes of rpkgs.com |
| `bench/containers/results/image_sizes.csv` | `bench/containers/image_sizes.sh` | image registries |
| `bench/environments/results/hosts.csv` | `bench/environments/hosts.sh` | the template, and the template with tarchive, in the imitated machines of Claude and Copilot, on one computer, with four hosts allowed |
| `bench/install/results/on_the_fly.csv` | `bench/install/on_the_fly.sh` | first runs in local containers; the website does not use them |
| `bench/wasm/results/speed/`: tables like those of the topics, `runs.csv`, `skipped.csv`, `packages.csv` | `node bench/wasm/speed/run.mjs`, here or as the group `webr-speed` of `bench-cloud.yml`, whose artifact is unpacked there | the scripts of `bench/` in `bench/wasm/speed/scripts.csv`, in webR on Node. `compare.R` beside it compares them with the other platforms for the pages |
| all other tables in the results of `install`, `environments`, `packages`, `containers`, `wasm` and `logs` | `bench/logs/collect.R` | `bench/logs/raw/`, `bench/install/sets/` |
| report on the screen, not kept | `bench/compat_report.R` | the results of `environments` and `packages`, `site/reference/failures.csv`, `package_notes.csv`, `check/environments.json`; newest releases from GitHub |
| `bench/packages/packages.csv`, `bench/install/sets/matrix.txt` | `bench/packages/select.R` | CRAN downloads, and the topics listed in the script |
| `rproj.lock` in `bench/install/sets/*/`, `site/`, `templates/pipeline/` | `rig proj lock` | `rproj.toml` beside it |
| `bench/install/sets/*/renv.lock` | renv, once, for the comparison of tools | the package list `bench/install/sets/<set>.txt` |
| `bench/install/script_example/answer.R.lock` | `rig proj lock --script answer.R` | the header of `answer.R` |
| `check/wasm/package-lock.json` | `npm install` in `check/wasm` | `package.json` beside it |
| `bench/install/pixi_*/pixi.lock` | `pixi lock` | `pixi.toml` beside it |
| `check/domains-*.txt` | by hand | the agents' published allowlists |

## Several runners, and keeping results

| Path | Made by | From |
|---|---|---|
| `bench/logs/raw/runners/<run>.txt` | `bench/logs/save_runs.sh -r <run>` | logs of `bench-runners-*.yml` and `bench-stores.yml`; the runs up to 2026-12-25 are from `noamross/rcloud` |
| `pipeline_runs.csv`, `pipeline_jobs.csv`, `pipeline_tasks.csv` in `bench/runners/results/` | `bench/runners/summarise_run.sh <run>...` | logs and job times, read from GitHub, of runs of `bench-runners-pipeline.yml` and the worker runs that they started |
| `cpu.csv`, `network.csv`, `silence.csv`, `launch.csv` in `bench/runners/results/`; `store.csv`, `keep.csv` in `bench/stores/results/` | `bench/runners/probe_results.R` | `bench/logs/raw/runners/`; the run ids are in the script |
| `history.csv`, `history_need.csv`, `history_prune.csv` in `bench/stores/results/` | `bench/stores/history/replay.R` on one computer, with an imitation of GitHub's cache (`cache.R`); `history_github.csv`: `bench-stores.yml` with `what=history`, then `save_runs.sh -r` and `probe_results.R` | `bench/stores/history/project.R`: a small project in 14 steps |
| `bench/runners/results/runner_placement.csv` | `bench/runners/placement.sh` | the head of every job log of a repository |
| `bench/runners/results/local_checks.csv`, `bench/stores/results/store_checks.csv` | `local_checks.R`, `store_checks.R` beside them | checks on one computer |
| `bench/runners/results/idle_model.csv` | `bench/runners/idle_model.R` | a model, with start-up times from `pipeline_*.csv` |
| `bench/runners/findings.md` | by hand | only links to the website. The report that was there: commit a4d9ae0 |

Known gaps in these data:

- `network.csv`, run 51853605838: the worker of pair d started after the main job had stopped waiting, so nothing connected there. In pairs a and g, tailcat's worker had reached the probe's own time limit when its turn came, because iroh had stalled before it. These say nothing about the tunnels.
- `pipeline_*.csv`: runs whose tunnel never opened (51854191834) or whose store upload failed (51851331480) are left out.

## Sources from the web

`data/sources/facts_*.csv` hold claims, `values_*.csv` numbers, each with its page, a quotation and the date. `A` to `G`, `case`, `compiled`, `mcmc`, `optimizers` and `web` belong to the benchmarks of pipelines, `cloud` to cloud machines, `runners` to several runners and stores (checked with `bench/runners/check_sources.R`). A key that a page uses occurs only once in the files that the page reads; it stops otherwise.

## Workflows

Only `site.yml` starts on a push, to `main`. It and the three tests start on pull requests that change what they read or test.

| Workflow | Starts | What |
|---|---|---|
| `benchmarks.yml` | monthly, or by hand | benchmarks of pipelines if versions changed, then `site.yml` |
| `site.yml` | pull requests and pushes to `main` that change what the pages read; called by `benchmarks.yml` | renders the website; on `main` it publishes it |
| `bench-cloud.yml` | by hand | measurements of cloud machines, by group |
| `bench-runners-pipeline.yml` | by hand | one pipeline on several runners; starts `bench-runners-worker.yml` for each extra runner |
| `bench-runners-probe.yml` | by hand | processors, tunnels, start-up |
| `bench-stores.yml` | by hand | ways to keep results between runs |
| `r-env-check.yml` | called by other repositories | tries a repository in the environments of `check/environments.json` |
| `r-check.yml` | called by other repositories | checks an R package: Linux on a push, five systems on a pull request that is ready |
| `test-actions.yml` | pull requests, or by hand | the actions, `r-check.yml` and the templates on Linux, macOS and Windows |
| `test-check.yml` | pull requests, or by hand | `check/test.sh` on x86-64 |
| `test-skills.yml` | pull requests, or by hand | are all pages up to date, do the skills keep the rules, and does the code in the pages run, without the parts that need tarchive or crew.gha |

## The actions

| Action | How it works |
|---|---|
| `actions/setup-r` | [rig](https://github.com/r-lib/rig) installs R and the packages, from the first of `rproj.lock`, `renv.lock` and `DESCRIPTION` that exists, or from `DESCRIPTION` if `r-version` is set. `rig.sh` installs rig and names the cache of compiled packages, `setup.sh` does the rest. Later steps find `Rscript` on the `PATH` and the packages through `R_LIBS_USER`. R-devel on Linux gets binaries from `cran.r-universe.dev`, and the system libraries that these miss from Ubuntu |
| `actions/targets-store` | `restore` takes the newest entry of the Actions cache whose name begins like the store's, and fails if there is one that it cannot download. The input `also` names files outside the store that are kept with it. `save` first stops a pipeline of this folder that still runs (`save/stop.sh`), then looks in `meta/progress` whether the pipeline did anything, stores the folder under a new name, and looks whether it arrived. `save/summary.sh` writes what was built, what failed and what took longest to the page of the run |
| `actions/check-package` | `R CMD build` and `R CMD check`. `check.sh` reads the result and decides, `test.sh` tests that in eight ways with five variants of `templates/package` |

## The environment check

`check/check.sh <environment> <repo> <setup> <run>` prints one JSON line. An environment is one of three kinds:

- **This runner:** GitHub's own machines.
- **A container** with the platform's CPU, memory and disk. For agents, its only way out is a proxy (`check/allow.py`) that refuses hosts outside their allowlist. The repository's session hooks replace the setup command. Platforms that run images build the repository's `Dockerfile`, if it has one.
- **WebAssembly:** `check/wasm/run.sh` runs one R script in Node, Deno, a Cloudflare Worker or Supabase's runtime, without a shell.

`check/test.sh` tests the check itself: it must fail when something in a repository fails, and only then.
