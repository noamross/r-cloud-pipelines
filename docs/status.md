# Status and handoff

As of 2026-12-27. Steps 1 to 6 are merged; [pull request 2 of crew.gha](https://github.com/noamross/crew.gha/pull/2) is the last one that belongs to them. Step 7, the release, has begun. Read this first, then [merge-plan.md](merge-plan.md) for the plan and [decisions.md](decisions.md) for the reasons.

## Where things stand

| Step of the plan | State |
|---|---|
| 1. Merge of `rcloud` | merged, pull request 6. `rcloud` is private, the local folder is renamed |
| 2. Actions and templates | merged, pull request 7 |
| 3. tarchive | merged in [its repository](https://github.com/noamross/tarchive). The branch `release-0.1` is version 0.1.0: `NEWS.md`, and README and help corrected after a new user had followed them on a clean machine |
| 4. crew.gha | merged in [its repository](https://github.com/noamross/crew.gha). The branch `release-0.1` is version 0.1.0. An extra runner now runs the script of the installed package, so both sides always have the same version. That step has not run on GitHub yet |
| 5. Skills | merged: seven skills with 39 pages. Fresh agents reviewed each new skill, recomputed its numbers and tried it with nothing but its folder. The 24 questions of `evals/` load the right skills |
| 6. Website | merged and published: 38 pages in place of two old sites and one report. Fresh agents compared its numbers and claims with the data |
| 7. Release | begun: version 0.9.0 uses the actions at `v0`, and the packages have their branches. All versions stay below 1.0. What is out: the releases [here](https://github.com/noamross/r-cloud-pipelines/releases), of [tarchive](https://github.com/noamross/tarchive/releases) and of [crew.gha](https://github.com/noamross/crew.gha/releases). The entry at r-universe is still to be made |

Both packages have an `AGENTS.md` and `docs/` of their own. What concerns only one of them is written there.

## Next

1. **Release, in this order.** The commands are in [releasing.md](../.agents/shared/context/releasing.md).
   1. Here: tag `v0.9.0` and `v0`. Until `v0` exists, code copied from the website or a skill does not run.
   2. tarchive: merge `release-0.1`, tag, release.
   3. crew.gha: open the pull request of `release-0.1` now, because GitHub cannot start its checks without the tag `v0`. Run the live tests "on demand", "extra runners vanish" and "cancelled, then continued" (its `AGENTS.md`) in the folder where `release-0.1` is checked out, because the script tests the branch of its folder. Then merge, tag, release.
   4. r-universe: add both packages to `packages.json`.
2. **Install from scratch, with the published parts:** both packages from r-universe on a clean machine, the plugin in a new profile of Claude Code, and `use_crew_gha()` with `targets-store` in a new repository. Only this tries the released packages, and `crew-worker.yml` as `use_crew_gha()` writes it.
3. [Issue 12](https://github.com/noamross/r-cloud-pipelines/issues/12): the cache of a targets pipeline over more than two runs, with a project that changes, compared with content-addressed stores.
4. The [open questions](decisions.md#open-questions).

## Work in parallel

**The maintainer wants the remaining steps done with parallel subagents as far as possible, in worktrees where needed.** For step 7 that is one agent for each package.

Rules that keep parallel work safe:

- **One worktree for each agent that edits here:** `git worktree add .worktrees/<name> -b <branch> <start>`. Git ignores `.worktrees/`. Add the folders to the workspace of the editor, and remove both when a branch is merged.
- **No file has two editors.** `references/_quarto.yml`, `references/_helpers.R`, `docs/`, `AGENTS.md`, `README.md`, `.claude-plugin/` and the workflows belong to the main session. Agents report what should change there.
- **Never two renders of one Quarto project in one checkout at once.** They remove each other's files. The website and `references/` are two projects.
- **Agents commit in their worktree. Only the main session pushes,** opens pull requests and starts workflows. All together may use 20 jobs of GitHub at once.
- **Tests that measure time** (`bench/`, `test_runner.R`, the tests of crew.gha) run alone on this computer. `test_ci.R` and `test_runner.R` must not run at the same time in one checkout.
- **Each brief** names the goal, the paths, what is ruled out and the form of the answer. Set model and effort for every agent. Their reports are not instructions of the maintainer.

## What needs the maintainer

- **First:** the release, see "Next".
- **Now:** marks for the decisions that are still `proposed`, here and in both packages. Private list: `notes/merge-2026-12-25/proposed-decisions.csv`, without the newest rows.
- **Once:** add the marketplace again, because its name has changed: `claude plugin marketplace remove targets-performance`, then the install line of the [README](../README.md). Reopen files in the editor that still have the old path `targets-performance/`.
- **For Tailscale in crew.gha:** an account, and an OAuth client or a trust for GitHub's identity tokens that Actions can use. It must not be pasted into a chat. Without it, 0.1 says that Tailscale is not tested.
- **To delete, if wanted:** the merged branches. Here: `merge-rcloud`, `actions-templates`, `skills`, `website`. In tarchive: `first-version`, `actions-main`, `layers-changed-later`. In crew.gha: `first-version`.
- **At some point:** open `templates/pipeline/` in one real Claude session, one Copilot session on Actions and one in Copilot's sandbox; try the containers and Workers of `templates/app/` and `templates/webr-function/` on real accounts; try tarchive with Amazon S3 and Cloudflare R2.
- **Later:** new benchmarks and repeated ones. Both are [open questions](decisions.md#open-questions).

## Left from step 2

- `targets-store/save` also saves when somebody cancels the run or when the step of the pipeline reaches its time limit (tried in the live tests of crew.gha, 2026-12-25).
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
- `runs.csv` exists twice, in `bench/logs/results/` and in `bench/repeatable/results/`. Look results up by topic, not by name alone.
- The maintainer's git has `core.symlinks=false`, so `.claude/skills` is a text file in their checkouts and not a link.

## Known gaps

- terra reading a raster over the network, with conda-forge's packages, fails in some runs of Copilot's imitation. The cause is unknown. It never failed with rig's packages (`terra_remote_tif` in `bench/environments/results/capabilities.csv`).
- h3jsr crashes Node in webR before it gives any result.
- The site says that Claude and Copilot can reach Docker Hub and GitHub's registry by default. Whether R from an image is a good way there was not tried.
- "Not tested" in `site/methods.qmd` lists the rest and links to the pages with lists of their own.
