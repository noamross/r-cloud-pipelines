---
name: r-cloud-agents
description: "Makes a repository with R code work in the cloud sessions of Claude Code (web, app, --cloud) and GitHub Copilot's coding agent, where R is missing and the hosts of R packages are blocked. Use when a user wants Claude or Copilot to run R, targets, tests or Quarto in the cloud; or when you are inside such a session and Rscript is not found, install.packages fails with 403, a proxy or certificate error, or api.r-hub.io or p3m.dev cannot be reached. Covers setup.sh, SessionStart hooks, copilot-setup-steps.yml, allowed hosts, conda-forge with pixi, renv and DESCRIPTION projects, checking the result, and choosing where to run. Keywords: Claude Code on the web, Copilot coding agent, cloud sandbox, SessionStart hook, network allowlist, firewall, rig, renv, pixi, R setup."
argument-hint: "[path to the repository] [goal]"
---

# R in the cloud sessions of Claude and Copilot

All of this was tried in imitations of the two clouds (their published limits and network rules), **not in real Claude or Copilot sessions**. Say so to the user.

## Environment

- **Local shell:** do all the steps.
- **claude.ai or no shell:** give the user the files and commands, and read what they paste.
- **Inside a cloud session without R:** you can write and commit files. You cannot change the allowed hosts, the environment's settings or the default branch. Find out which case you are in:
  - `command -v rig R Rscript pixi` and `curl -sI https://cdn.posit.co | head -1`.
  - Hosts reachable: `bash setup.sh` if the repository has one. Without `rproj.lock` it installs rig and then stops with `No rproj.lock found`; go on with step 1.
  - Hosts blocked: conda-forge works now (step 6). Tell the user which hosts to add and where (step 4), and that it applies to a new session.

## Find out first

- What is there: `rproj.lock`, `renv.lock`, `.Rprofile`, `DESCRIPTION` (with `Package:`?), Quarto files, `_targets.R`, `AGENTS.md`, `CLAUDE.md`, `.claude/settings.json`, `.github/hooks/`, `copilot-setup-steps.yml`, `.gitignore`.
- The command that shows the work is done: a script, `tar_make()`, tests.
- Then ask, in one batch: Claude, Copilot or both; may hosts be allowed; which command must work.

## Choose

| Repository | Set up with | Template |
|---|---|---|
| R package (`DESCRIPTION` with `Package:`) | its `DESCRIPTION`, no lock file | `templates/package` |
| `renv.lock` | `rig proj renv import` | `templates/pipeline` |
| scripts or a pipeline, with or without a plain `DESCRIPTION` | `rig proj init --scan` | `templates/pipeline` |
| API or Shiny app | as scripts | `templates/app` |
| hosts cannot be allowed | pixi and conda-forge (step 6) | `bench/install/pixi_template` |

How the tools differ: `references/setting-up-r.md`.

## Steps

### 1. The lock file

Not for packages. Needs [rig](https://github.com/r-lib/rig#installation), and the R hosts. One of:

```sh
rig proj renv import     # there is an renv.lock: same versions
# rig proj init --scan   # no renv.lock: lists the packages that the code uses
```

In `rproj.toml`, add this line to `[tool.rig]`, which is the last table; write the table if it is missing. It adds arm64 Linux and Intel Macs to the lock file.

```toml
platforms = ["x86_64-unknown-linux-gnu", "aarch64-unknown-linux-gnu", "aarch64-apple-darwin", "x86_64-apple-darwin", "x86_64-w64-mingw32"]
```

```sh
rig proj lock
```

Check: `rproj.lock` exists and `rproj.toml` names every package the code needs. Do not use `rig proj import` for a `DESCRIPTION` that is not a package: it either stops at `Missing Package field` or keeps `rproj.lock` out of git.

**If `.Rprofile` sources `renv/activate.R`, change that line.** Otherwise renv hides rig's library and `library()` finds nothing. To keep renv on the user's computer:

```r
if (!dir.exists(".rvenv") && !dir.exists(".pixi")) source("renv/activate.R")
```

### 2. The files

From the root of the repository. It works inside a session too, and leaves existing files alone. For a package or an app, change `pipeline` to `package` or `app`.

```sh
base=https://raw.githubusercontent.com/noamross/r-cloud-pipelines/main/templates/pipeline
for f in setup.sh .claude/settings.json .github/hooks/setup.json .github/workflows/copilot-setup-steps.yml; do
  if [ -e "$f" ]; then echo "$f exists: compare it with $base/$f"
  else mkdir -p "$(dirname "$f")" && curl -fsSL "$base/$f" -o "$f"; fi
done
```

- An existing `.claude/settings.json`: add the `SessionStart` entry to its `hooks`. An existing setup workflow: add `- run: bash setup.sh` after checkout.
- Only for Claude or only for Copilot: copy only its files.
- Keep the conditions in the hooks: they stop the hooks on the user's own computer. Keep `exec >&2` in `setup.sh`: what a hook prints to stdout goes into the session's context.
- `setup.sh` must run without secrets. It installs Quarto too; delete those lines if there are no Quarto files.

### 3. AGENTS.md

Add only what an agent cannot see in the files. If `CLAUDE.md` exists, it needs the line `@AGENTS.md`.

```markdown
## R
- `rig run analysis.R` builds the results. It writes `output/`.
- If `rig` is missing, run `bash setup.sh` first.
- Run R as `rig run`, not `Rscript`, so that it uses this project's packages.
- Add a package with `rig proj add <package>`, never `install.packages()`. Commit `rproj.toml` and `rproj.lock`.
```

In a package: `rig run -e 'devtools::test()'`, and new packages go into `DESCRIPTION`, then `bash setup.sh`.

### 4. Tell the user what only they can do

1. Allow `p3m.dev`, `cdn.posit.co`, `api.r-hub.io`, `rspm-sync.rstudio.com`, and to add packages `ppm.r-pkg.org`, `ppm-bioc.r-pkg.org`.
   - Claude: claude.ai/code, environment selector under the message box, the environment's settings icon, Network access, Limited, Allowed domains; keep Allow package managers checked.
   - Copilot: repository Settings, Copilot, Internet access, custom allowlist.
2. Merge the files into the default branch: Copilot reads its setup steps only there.
3. Start a new session.

Details: `references/claude-sessions.md`, `references/copilot-sessions.md`.

### 5. Commit and check

```sh
git check-ignore -v .Renviron .rvenvlib/rvenv setup.sh rproj.lock .claude/settings.json
```

It must print nothing. GitHub's standard `.gitignore` for R lists `.Renviron`, which rig needs: remove that line. Commit `.Renviron` and `.rvenvlib/` with the rest, when the user agrees. Then check the last commit, with Docker or with the workflow of `references/trying-environments.md`:

```sh
mkdir -p /tmp/rcheck && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C /tmp/rcheck --strip-components=1 r-cloud-pipelines-main/check
bash /tmp/rcheck/check/check.sh claude-r . "bash setup.sh" "rig run analysis.R"
bash /tmp/rcheck/check/check.sh copilot-r . "bash setup.sh" "rig run analysis.R"
```

Both print `"status":"pass"`.

### 6. Without allowing hosts

conda-forge is allowed by default. Instead of steps 1 and 2: take the files of step 2, but `setup.sh` from here, and write `pixi.toml`.

```sh
curl -fsSL https://raw.githubusercontent.com/noamross/r-cloud-pipelines/main/bench/install/pixi_template/setup.sh -o setup.sh
```

```toml
[workspace]
name = "analysis"
channels = ["conda-forge"]
platforms = ["linux-64", "osx-arm64"]

[dependencies]
r-base = "4.6.*"
r-dplyr = "*"
r-nanoparquet = "*"

[tasks]
make = "Rscript analysis.R"
```

A CRAN package `name` is `r-name` in lower case. Lock it: `bash setup.sh || true` installs pixi and stops for lack of a lock file, then `pixi lock`. Add `.pixi/` to `.gitignore`, commit `pixi.toml` and `pixi.lock`, write `pixi run make` in `AGENTS.md`, and check with `claude` and `copilot-cloud` and the command `pixi run make`. Some packages are not on conda-forge: `references/packages-by-platform.md`. To test on an arm64 computer, add `linux-aarch64` to `platforms`; targets cannot be locked there.

## When something goes wrong

| Symptom | Cause | Page |
|---|---|---|
| `Cannot download JSON: error sending request for url (https://api.r-hub.io/...)` | R hosts not allowed | `references/claude-sessions.md` |
| `No rproj.lock found` | not committed, or ignored | step 1 |
| `there is no package called` although setup passed; `Bootstrapping renv` | renv's `.Rprofile` | step 1 |
| `self signed certificate in certificate chain` | a program ignores the system's certificates | `references/claude-sessions.md` |
| R missing in a Copilot session | setup steps not on the default branch, or a sandbox | `references/copilot-sessions.md` |
| other errors | | `references/known-failures.md` |

## Guardrails

- Ask before committing, pushing, merging, starting a workflow, or changing `renv.lock` or `.Rprofile`.
- Never put a secret into a setup script, a hook or `.Renviron`.
- Do not ask for full network access when a list of hosts is enough.
- Do not claim that it works in a real session: only the user's first session shows that. Ask them to run the command there and paste the output.

## Other skills

- `targets-cloud-cas`: results of a pipeline do not survive a session; keep them outside.
- `r-fast-gha`, `r-targets-gha`: workflows without an agent.
- `r-containers`, `r-webr`: apps, jobs and edge workers. Which platform fits: `references/choosing-where-to-run.md`.

## Subagents

| Step | Tier | Effort |
|---|---|---|
| Find what the repository has | small, fast model | low |
| Lock file, copy files, AGENTS.md | current model | default |
| Run the check and report its JSON lines | small, fast model | low |

## Keeping this skill current

Edit it in its source repository, <https://github.com/noamross/r-cloud-pipelines>. The clouds change often: compare the hosts, limits and settings paths with the pages that `data/sources/` names, update `check/domains-*.txt`, and rerun `bench/tests/test_r-cloud-agents.R`.
