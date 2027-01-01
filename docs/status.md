# Status and handoff

As of 2027-01-01. Everything in the plan is merged and released. Only its last test is left: [issue 15](https://github.com/noamross/r-cloud-pipelines/issues/15), the installation from scratch. Part of what was done since the release waits in nine pull requests, see [next](#next). In work: a skill for fitting models, with its plan in `docs/model-fitting-plan.md` on branch `topic-model-fitting`. Read this first, then [merge-plan.md](merge-plan.md) for the plan and [decisions.md](decisions.md) for the reasons.

## Where things stand

| Step of the plan | State |
|---|---|
| 1. Merge of `rcloud` | merged, pull request 6. `rcloud` is private, the local folder is renamed |
| 2. Actions and templates | merged, pull request 7 |
| 3. tarchive | released as 0.1.0 on 2026-12-27, in [its repository](https://github.com/noamross/tarchive) |
| 4. crew.gha | released as 0.1.0 on 2026-12-27, in [its repository](https://github.com/noamross/crew.gha). An extra runner runs the script of the installed package, so both sides always have the same version |
| 5. Skills | merged: seven skills, with 39 pages at the release. Fresh agents reviewed each new skill, recomputed its numbers and tried it with nothing but its folder. The 24 questions of `evals/` load the right skills |
| 6. Website | merged and published: 38 pages in place of two old sites and one report. Fresh agents compared its numbers and claims with the data |
| 7. Release | released on 2026-12-27: this repository as 0.9.0 with the tag `v0`, and both packages, which are also registered at r-universe. All versions stay below 1.0. Left: [issue 15](https://github.com/noamross/r-cloud-pipelines/issues/15) |

Since the release:

- **Alpine** (2026-12-29): four environments with binaries from rpkgs.com are in the matrix of 480 packages (`bench/packages/alpine.sh`). A run of the group `matrix` in `bench-cloud.yml` includes them, unless its input `environments` names others.
- **Compatibility** (2027-01-01): step 5 of the update skill was used for the first time. `check`, `capabilities` and `containers` are current, and all required environments pass, `copilot-r` for the first time. The groups `matrix`, `workflows`, `cloudflare` and `edge` did not run again; `Rscript compat_report.R` in `bench/` says how old each is.
- **Four new topics** of the skill `targets-performance` (2027-01-01): compiled code ([issue 4](https://github.com/noamross/r-cloud-pipelines/issues/4)), optimizers ([issue 3](https://github.com/noamross/r-cloud-pipelines/issues/3)), web requests ([issue 5](https://github.com/noamross/r-cloud-pipelines/issues/5)) and MCMC ([issue 2](https://github.com/noamross/r-cloud-pipelines/issues/2)). Their tables show one Mac, and for memory a Linux container. Runs [53168836820](https://github.com/noamross/r-cloud-pipelines/actions/runs/53168836820), [53181748387](https://github.com/noamross/r-cloud-pipelines/actions/runs/53181748387) and [53194377858](https://github.com/noamross/r-cloud-pipelines/actions/runs/53194377858) of `benchmarks.yml` ran their scripts on GitHub's eight platforms (three of the MCMC scripts on six, because the macOS runners with arm64 have three processors). All pages hold with these results. They are in `runs/` of the branch `bench-results`. The next full run, monthly or by hand, brings them to `latest/` and from there onto the pages.
- **webR** (2027-01-01): which of the recommended functions are fast there too ([issue 17](https://github.com/noamross/r-cloud-pipelines/issues/17)), in `bench/wasm/speed/`. The four new topics are not part of it.
- **Many runs of a project that changes** (2027-01-01, [issue 12](https://github.com/noamross/r-cloud-pipelines/issues/12)): replayed on one computer with an imitation of GitHub's cache (`bench/stores/history/`). On GitHub itself, `bench-stores.yml` with `what=history` runs the first 11 steps for four of the ways. Run 53166187248 gave the same numbers as the imitation in all jobs.
- **Storage** (2027-01-01, [issue 28](https://github.com/noamross/r-cloud-pipelines/issues/28)): the scripts count garbage collections in another way. What looked like a slower qs2 in December was garbage collection. The next monthly run will report changed storage times that come from this.

Both packages have an `AGENTS.md` and `docs/` of their own. What concerns only one of them is written there.

## Next

1. **Merge the pull requests in this order:** 27, 29, 30, 31, 32, 33, 34, 35, 41. Each builds on the one before. A merge publishes the website.
2. **Release 0.9.10 and move `v0`.** Pages and skills describe two things that `v0` does not have before: the input `cache` of `actions/setup-r`, and `targets-store/save` stopping a pipeline that outlives its step. Notes are in `notes/v0.9.10.md`.
3. **A full run of the benchmarks**, by hand or the one of 28 January. It now has a fifth group for the new topics. If a sentence on a page no longer holds afterwards, `site.yml` fails and the website stays as it was.
4. [Issue 15](https://github.com/noamross/r-cloud-pipelines/issues/15): install everything from scratch, with the published parts. That ends step 7. The plugin is done. The package crew.gha needs a new public repository for it.
5. Issues [16](https://github.com/noamross/r-cloud-pipelines/issues/16) (real sessions and accounts, also for the shared memory of [issue 25](https://github.com/noamross/r-cloud-pipelines/issues/25)) and [5 of tarchive](https://github.com/noamross/tarchive/issues/5) (take over old stores, its pull request 7).
6. The [open questions](decisions.md#open-questions), and the ideas in issues [37](https://github.com/noamross/r-cloud-pipelines/issues/37) to [40](https://github.com/noamross/r-cloud-pipelines/issues/40).

## Work in parallel

**The maintainer wants the remaining steps done with parallel subagents as far as possible, in worktrees where needed.**

Rules that keep parallel work safe:

- **One worktree for each agent that edits here:** `git worktree add .worktrees/<name> -b <branch> <start>`. Git ignores `.worktrees/`. Add the folders to the workspace of the editor, and remove both when a branch is merged.
- **No file has two editors.** `references/_quarto.yml`, `references/_helpers.R`, `docs/`, `AGENTS.md`, `README.md`, `.claude-plugin/` and the workflows belong to the main session. Agents report what should change there.
- **Never two renders of one Quarto project in one checkout at once.** They remove each other's files. The website and `references/` are two projects.
- **Agents commit in their worktree. Only the main session pushes,** opens pull requests and starts workflows. All together may use 20 jobs of GitHub at once.
- **Tests that measure time** (`bench/`, `test_runner.R`, the tests of crew.gha) run alone on this computer. `test_ci.R` and `test_runner.R` must not run at the same time in one checkout.
- **Each brief** names the goal, the paths, what is ruled out and the form of the answer. Set model and effort for every agent. Their reports are not instructions of the maintainer.

## What needs the maintainer

- **Answers:** [issue 36](https://github.com/noamross/r-cloud-pipelines/issues/36) has the merges, approvals and questions that came up on 2027-01-01.
- **Now:** marks for the decisions that are still `proposed`, here and in both packages. Private list: `notes/merge-2026-12-25/proposed-decisions.csv`, without the newest rows.
- **Once:** add the marketplace again, because its name has changed: `claude plugin marketplace remove targets-performance`, then the install line of the [README](../README.md). Reopen files in the editor that still have the old path `targets-performance/`.
- **Accounts:** [issue 16](https://github.com/noamross/r-cloud-pipelines/issues/16). Keys and OAuth clients must not be pasted into a chat.
- **To delete, if wanted:** the merged branches. Here: `merge-rcloud`, `actions-templates`, `skills`, `website`, `check-without-qpdf`, `release-0.9`, `review-0.9`, `after-release`, `rig-cache`, `alpine-packages`, `update-skill-compat`, `update-skill-name`, `butcher`, `public-resource`, and those of the pull requests above after their merge. In tarchive: `first-version`, `actions-main`, `layers-changed-later`, `release-0.1`, `open-questions`. In crew.gha: `first-version`, `same-group`, `release-0.1`.

## Left from step 2

- `targets-store/save` also saves when somebody cancels the run or when the step of the pipeline reaches its time limit (tried in the live tests of crew.gha, 2026-12-25). Since 2027-01-01 it first stops the pipeline, which can outlive its step; tried on macOS and Linux and with `act`.
- `rig proj sync` also tries to install pak from `r-lib.github.io`. The networks of agents block that host, which does no harm. On open networks it costs about a second. rig has no setting to leave it out.
- Composite actions, which bundle steps, cannot contain GitHub's background steps. Scripts must do that part.
- Other repositories get the actions as an archive of the whole repository, and GitHub stops at a link in it that leads nowhere. The tests here use the actions by their path and did not notice. `test-actions.yml` now looks for such links; the live tests of tarchive and crew.gha use the actions from outside.

## Left from step 3, tarchive

- The code of `bench/stores/tar_repository_actions_cache.R` and its imitation of GitHub's service went into the package. The files here stay, because the measurements used them.
- **Keep the text of the store functions stable.** targets saves it, and any change makes all targets out of date. The functions therefore only call the package.
- Amazon S3 and Cloudflare R2 themselves are not tested, only versitygw.
- `services.yml` of tarchive leaves the pre-release `store-test` behind. The one of 2026-12-25 is deleted. After the next run, ask before deleting it again.

## Left from step 4, crew.gha

- The [cases](https://github.com/noamross/crew.gha/blob/main/docs/architecture.md#live-tests) that had to pass before the first release have passed on GitHub: one runner, on demand, nothing to update, extra runners cancelled, whole run cancelled and continued, time limit and continued, 10 MB per result, and two more. Those that the review touched were repeated with the new scripts.
- Not tried: runs for pull requests, macOS and Windows as extra runners, private repositories, Tailscale, a queue at GitHub's limit of jobs (only imitated).

## Left from step 5, the skills

- Nothing was tried in a real cloud session of Claude or Copilot, on an account of Google, Amazon or Cloudflare, or with Amazon S3 and R2 themselves. The pages say so.
- What a session needs to start with finished results is on the page `cas-stores`: Claude's published list of hosts has S3, R2 and Google's storage, but not `uploads.github.com`; Copilot's has no storage service.
- The code of `r-webr` runs in the tests only after `npm ci` in `templates/webr-function/`, the block about terra only with `WEBR_TERRA=1`.

## Left from step 6, the website

- Quotations from other websites were compared with `data/sources/`, not with the live pages.
- `.agents/shared/scripts/site-layout.R` finds nothing too wide at five widths. Pictures of all pages were taken at 1280 and 390 pixels, but of the long pages only parts were looked at. All of this in Chrome on one computer.
- `bench/runners/findings.md` stays as a short pointer, because the README and the decisions of crew.gha link to it.

## Traps

**Testing**

- The sessions of `evals/run.R` see an empty folder. A question has to say what is in the repository, or the session loads one skill, looks for files and stops with questions. One run is not enough to judge a question: some fail once in four.
- A test that passes may still test nothing. The reviewer of crew.gha made three things worse on purpose, and no test noticed. `.agents/shared/scripts/package-break.sh` breaks a copy of a package in one place and says which tests see it. Use it for every rule that matters.
- An imitation that is kinder than the real service hides faults. Ours had a shared disk, no queue, no time for the setup, and runners that ended at once.
- Tests must wait for what they need, not assume that a second is enough. GitHub's runners are slower than this computer.
- Files that `writeLines()` makes are larger on Windows.
- In bash, a function sees the `local` variables of its caller. A second variable `pause` in `helper.sh` would have hidden the first.

**GitHub**

- A workflow can be started by hand only if its file is on `main`. `--ref <branch>` then runs the branch's version.
- `parallel:` steps add to `PATH` in the order in which they finish. The tunnel programs therefore have a folder of their own, away from rig's R.
- The worker workflow needs `actions: read` and `GH_TOKEN`, or workers of a finished run go on trying to connect.
- A step that hits its time limit still lets later `if: always()` steps save the store.
- GitHub deletes artifacts after 90 days, logs too. `bench/packages/collect.R` reads artifacts: get them with `gh run download`.
- While `rcloud` was private, its runners had two processors, not four. `bench/logs/collect.R` marks those runs, and the comparison of tools leaves them out.

**Tunnels, crew and mirai**

- A new `trycloudflare.com` name that is looked up too early counts as missing for a minute. `host.sh` waits for it, and opens another tunnel if it never works.
- crew makes its certificate when the pipeline starts. Workers that start earlier cannot know it, so the fixed pool, still an option of `bench-runners-pipeline.yml`, runs only with `CREW_TLS=none`.
- crew gives up workers after `seconds_launch` and asks for others, but the first ones may still come. Whoever starts machines for crew has to ask first what has become of them, and has to allow for machines that are just ending.
- A timeout in mirai is an integer with a class. Test it with `is_error_value()`, not `is.integer()`.
- A pipeline run gets a label of its own (`-f label=`), because `pipeline("label")` in `bench/cloud_data.R` finds it by that.
- Two programs that write into the same log file leave null bytes in it when the second one starts it anew. GNU `grep` then finds "binary file matches" and prints nothing. That is why the second tunnel of crew.gha did not work at first.
- `R CMD check` hides `Rscript` on Linux, and with `--as-cran` it allows two processors. Tests that start processes have to undo both.

**The check, rig and the website**

- `check/check.sh` copies the last commit of a repository. To test a change, commit it first, or copy the files to a folder outside git.
- `rig proj lock` in `bench/install/sets/*` also writes `.Renviron`, `.gitignore` and `.rvenvlib/`. Delete them there. The template needs them.
- rig's R for x86-64 crashes on an Apple computer under Rosetta. Test x86-64 on GitHub.
- The pages in `site/reference/` stop with an error if a failed probe has no row in `failures.csv`, or a package that fails has none in `package_notes.csv`. That is on purpose: write down the reason. The other lists by hand (`site/faster/*.csv`, `site/benchmarks/*.csv`, `site/wasm/platforms.csv`) are checked in the same way or by `bench/tests/test_site.R`.
- `site/wasm/index.qmd` compares two runs by their numbers, to show what V8's flags save.
- Measurements that change can stop a page, because its sentences hold only for the old ones (`stopifnot()` in its first chunk). The monthly run of `benchmarks.yml` then fails in `site.yml`, and the website stays as it was. Read the new numbers and correct the sentence.
- A new page is written with the numbers of one computer, and some of its sentences do not hold on others. Before the merge, run its scripts with `scripts=` and try the pages with `try-run.sh`. On 2027-01-01 this found wrong sentences on two pages, and scripts that stopped on Linux and Windows.
- `runs.csv` exists twice, in `bench/logs/results/` and in `bench/repeatable/results/`. Look results up by topic, not by name alone.
- The maintainer's git has `core.symlinks=false`, so `.claude/skills` is a text file in their checkouts and not a link.

## Known gaps

- terra reading a raster over the network, with conda-forge's packages, fails in some runs of Copilot's imitation. The cause is unknown. It never failed with rig's packages (`terra_remote_tif` in `bench/environments/results/capabilities.csv`).
- h3jsr crashes Node in webR before it gives any result.
- The site says that Claude and Copilot can reach Docker Hub and GitHub's registry by default. Whether R from an image is a good way there was not tried.
- "Not tested" in `site/methods.qmd` lists the rest and links to the pages with lists of their own.
