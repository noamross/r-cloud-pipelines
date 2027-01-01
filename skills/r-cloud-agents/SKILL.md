---
name: r-cloud-agents
description: "Makes a repository with R code work in the cloud sessions of Claude Code (web, app, --cloud) and GitHub Copilot's coding agent, where R is missing and the hosts of R packages are blocked. Use when a user wants Claude or Copilot to run R, targets, tests or Quarto in the cloud; or when you are inside such a session and Rscript is not found, install.packages fails with 403, a proxy or certificate error, or api.r-hub.io or p3m.dev cannot be reached. Covers setup.sh, SessionStart hooks, copilot-setup-steps.yml, allowed hosts, conda-forge with pixi, renv and DESCRIPTION projects, checking the result, and choosing where to run. Keywords: Claude Code on the web, Copilot coding agent, Copilot cloud agent, cloud sandbox, SessionStart hook, network allowlist, firewall, rig, renv, pixi, R setup."
argument-hint: "[path to the repository] [goal]"
---

# R in the cloud sessions of Claude and Copilot

All of this was tried in imitations of the two clouds (their published limits and network rules), **not in real Claude or Copilot sessions**. Say so to the user.

## Environment

- **Local shell:** do all the steps.
- **claude.ai or no shell:** give the user the files and commands, and read what they paste.
- **Inside a cloud session without R:** you can write and commit files. You cannot allow hosts or change the default branch by yourself. Find out which case you are in:
  - `command -v rig R Rscript pixi`, and `curl -s -o /dev/null -w '%{http_code}\n' https://api.r-hub.io/rversions/resolve/release`: `200` means that the R hosts are allowed.
  - Hosts reachable: `bash setup.sh` if the repository has one. Without `rproj.lock` it installs rig and then stops with `No rproj.lock found`; go on with step 1.
  - Hosts blocked: tell the user which hosts to add and where (step 4). In Claude the running session can use them after about a minute: then run `bash setup.sh`. Copilot needs a new session. If they cannot be allowed, conda-forge works now (step 6).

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

Not for packages. Needs [rig](https://github.com/r-lib/rig#installation) and the R hosts. One of:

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

Check: `rproj.lock` exists and `rproj.toml` names every package the code needs. After an import it names all packages of `renv.lock`, also those that only others need, and the lock file keeps their versions. Packages that `rig proj lock` prints as `source` are compiled in every new session. This happens with old versions from an `renv.lock`: propose newer ones to the user. Do not use `rig proj import` for a `DESCRIPTION` that is not a package: it either stops at `Missing Package field` or keeps `rproj.lock` out of git.

**If `.Rprofile` sources `renv/activate.R`, change that line.** Otherwise renv hides rig's library and `library()` finds nothing. An environment variable in `setup.sh` is not enough, because it ends with the script. This keeps renv for people who use it on their computers:

```r
if (!dir.exists(".rvenv") && !dir.exists(".pixi")) source("renv/activate.R")
```

Tell these people:

- `rig run` and `rig proj sync` make the folder `.rvenv/`, and renv is off while it exists. Delete the folder to go back.
- Without that folder, R warns at startup that `rvenv` was not found. It does no harm.
- `renv::activate()` and `renv::upgrade()` write the old line again. Remove it.
- The two lock files must not drift apart. After a change of `renv.lock`, run `rig proj renv import --dependencies`. After `rig proj add`, run `rig proj renv export`: it writes a shorter `renv.lock` with CRAN as its only repository, which `renv::restore()` accepts. Commit both.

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
- The workflow of `templates/pipeline` calls `bash setup.sh dev`, which adds devtools, testthat and lintr. Drop `dev` if the agent only runs the code.
- On macOS and Windows `setup.sh` points people to the README. Say there: install rig (and Quarto), then the command of step 3.

### 3. AGENTS.md

Add only what an agent cannot see in the files. Claude reads it through `CLAUDE.md`: that file needs the line `@AGENTS.md`; create it if there is none.

```markdown
## R
- `rig run analysis.R` builds the results. It writes `output/`.
- If `rig` is missing, run `bash setup.sh` first.
- Run R as `rig run`, not `Rscript`, so that it uses this project's packages.
- Add a package with `rig proj add <package>`, never `install.packages()`. Commit `rproj.toml` and `rproj.lock`.
```

- **Quarto files:** write `QUARTO_R="$PWD/.rvenv/bin/Rscript" quarto render paper.qmd`. Plain `quarto render` stops with `Unable to locate an installed version of R`. From an R script, `quarto::quarto_render()` and `tar_quarto()` find it.
- **Several steps:** join them with `&&`, or give a script a name in `rproj.toml`, as the template does (`[[bin]]`, `name = "make"`, `path = "make.R"`), and write `rig run make`.
- **Packages:** `rig run -e 'devtools::test()'`. New packages go into `DESCRIPTION`, then `bash setup.sh`.

### 4. Tell the user what only they can do

1. Allow these hosts, those that the code gets data from, and those that reports load scripts from (tables of tinytable and modelsummary: `cdn.jsdelivr.net`). The first four are enough to install from a lock file. The last two are for adding or locking packages, for `setup.sh dev`, and always for `templates/package`.

   ```text
   p3m.dev
   cdn.posit.co
   api.r-hub.io
   rspm-sync.rstudio.com
   ppm.r-pkg.org
   ppm-bioc.r-pkg.org
   ```

   - Claude: claude.ai/code, environment selector under the message box, the environment's settings icon, Network access, Limited, Allowed domains; keep Allow package managers checked.
   - Copilot: repository Settings, Copilot, Internet access, section "Copilot in the cloud", Custom allowlist.
2. Claude, for a faster start: in the same settings, open **Setup script** and enter `cd <repository> && bash setup.sh dev || true` (without `dev` for `templates/package`). R and the packages are then on the disk of new sessions. Keep the hook: it fills the project library.
3. Merge the files into the default branch: Copilot reads its setup steps only there.
4. Start a new session. A running Claude session also works: run `bash setup.sh` in it.

Details: `references/claude-sessions.md`, `references/copilot-sessions.md`.

### 5. Commit and check

```sh
git check-ignore .Renviron .rvenvlib/rvenv setup.sh rproj.lock .claude/settings.json
```

It must print nothing. GitHub's standard `.gitignore` for R lists `.Renviron`, which rig needs in git. **Before you remove that line, look whether `.Renviron` has lines outside the `rig rvenv` markers.** They may be keys: ask the user to move them to `~/.Renviron`, or to `.Renviron.rig`, which git ignores and R reads only after `rig proj sync`. Do not print them. Then commit `.Renviron` and `.rvenvlib/` with the rest, when the user agrees. Then check the last commit, with Docker or with the workflow of `references/trying-environments.md`:

```sh
mkdir -p /tmp/rcheck && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C /tmp/rcheck --strip-components=1 r-cloud-pipelines-main/check
bash /tmp/rcheck/check/check.sh claude-r . "bash setup.sh" "rig run analysis.R"
bash /tmp/rcheck/check/check.sh copilot-r . "bash setup.sh" "rig run analysis.R"
```

Both print `"status":"pass"`. Read `denied` as well: it lists the hosts that were refused, also when the run passed, for example those of scripts that a report could not embed.

### 6. Without allowing hosts

conda-forge is allowed by default. Instead of steps 1 and 2: take the files of step 2, but `setup.sh` from here:

```sh
curl -fsSL https://raw.githubusercontent.com/noamross/r-cloud-pipelines/main/bench/install/pixi_template/setup.sh -o setup.sh
```

1. Write `pixi.toml` after the example in `references/setting-up-r.md`: your packages, and under `[tasks]` the command that shows the work is done, here called `make`. A CRAN package `name` is `r-name` in lower case. Some are not on conda-forge: `references/packages-by-platform.md`.
2. Install pixi. In a Linux session: `bash setup.sh`, which then stops because there is no lock file, and `export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt`, because pixi does not know the proxy's certificate. On the user's computer: [pixi's own instructions](https://pixi.sh), not `setup.sh`, which downloads a Linux program.
3. `pixi lock`. Add `.pixi/` to `.gitignore`, commit `pixi.toml` and `pixi.lock`, and write `pixi run make` in `AGENTS.md`.
4. Check as in step 5, with the environments `claude` and `copilot-cloud` and the command `pixi run make`. On an arm64 computer this needs `linux-aarch64` in `platforms`; targets cannot be locked there, so use the workflow instead.

## When something goes wrong

| Symptom | Cause | Page |
|---|---|---|
| `Cannot download JSON: error sending request for url (https://api.r-hub.io/...)` | R hosts not allowed | `references/claude-sessions.md` |
| `No rproj.lock found` | not committed, or ignored | step 1 |
| `there is no package called` although setup passed; `Bootstrapping renv` | renv's `.Rprofile` | step 1 |
| `self signed certificate in certificate chain` | a program ignores the system's certificates | `references/claude-sessions.md` |
| R missing in a Copilot session | setup steps not on the default branch, or a sandbox | `references/copilot-sessions.md` |
| `Failed to spawn 'Rscript'`, `Unable to locate an installed version of R` | Quarto does not know rig's R | step 3 |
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
