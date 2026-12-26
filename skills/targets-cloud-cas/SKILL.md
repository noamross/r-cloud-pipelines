---
name: targets-cloud-cas
description: "Keep, share or publish results of R {targets} pipelines outside one computer: content-addressed storage (CAS) and the tarchive package. Use when targets runs on an ephemeral machine (container, Docker, Cloud Run, Lambda, Cloudflare, GitHub Actions runner, Claude or Copilot cloud session, dev container, spot instance) and rebuilds everything each time or loses _targets; when laptops, colleagues and CI should reuse each other's results; when results go with a paper or release. Chooses and sets up a store: S3 or compatible (AWS, R2, Tigris), GitHub release files, Actions cache, a folder, or layers of them. Covers credentials, uploads, metadata in git, clean-up. Keywords: targets, tar_make, _targets, tar_repository_cas, tar_meta, repository, stateless, persist, restore, remote cache, shared cache, bucket, object storage, S3, R2, artifacts, reproducibility."
argument-hint: "[path to targets project] [goal, e.g. 'share with two colleagues']"
---

## Environment

- **With a shell and R**: everything below. Buckets, releases and runners still need the user's accounts and credentials.
- **claude.ai or no R**: give the user the files and commands, and interpret what they paste (`tar_outdated()`, `tarchive::cas_status()`, the run's log). Do not invent outputs.

**The machine has a skill of its own. Load it too, before you answer,** if it is installed: `r-containers` for Cloud Run, Lambda, Cloudflare or another container, `r-cloud-agents` for cloud sessions of Claude or Copilot, `r-targets-gha` for GitHub Actions. This skill covers only the results.

## Find out first

In the repository: `_targets.R` (`repository =`, `format = "file"`, `tar_option_set`, controller), `.gitignore` (is `_targets/` ignored?), whether `_targets/meta/meta` is committed, workflows and Dockerfiles, the lock file, and the size of `_targets/objects`. Do not run the pipeline to find out.

Then ask in one batch what is still open:
- Where does it run, and which of these machines keep their disk?
- Who needs the results: the next run, colleagues, CI, readers of a paper?
- Which storage does the user have or want to pay for? Is the repository public? Is the data allowed to leave?
- How long do slow or paid steps take? They decide how much a rebuild costs.

## Choose

The simplest way that is enough comes first.

| Situation | Set up | Page |
|---|---|---|
| Unsure, or one machine to another once | compare the ways and their costs | `references/keeping-results.md` |
| Only GitHub Actions, at least once a week | `_targets/` in the Actions cache, no new package | `references/keeping-results.md` |
| One bucket, one pipeline at a time | the cloud storage of \{targets\} | `references/keeping-results.md` |
| Several people or machines; release files; large targets in the Actions cache | a store of \{tarchive\} | `references/cas-stores.md` |
| Jobs that cannot commit to git, such as a container on Cloud Run | the metadata in the bucket too: `repository_meta`, and `tar_meta_download()` before `tar_make()` | `references/cas-stores.md` |
| Cloud sessions of Claude or Copilot start without results | a store whose host the session may reach, with credentials and metadata | `references/cas-stores.md` |
| Uploads, spot instances, workers, clean-up | | `references/cas-upkeep.md` |
| A paper, a release, a DOI | archive of code and store | `references/cas-publishing.md` |

What \{tarchive\} and `crew.gha` do together: `references/tarchive-and-crew-gha.md`.

## Steps

1. **Say what will rebuild.** A first store rebuilds every target once: results that are already in `_targets/objects` are not taken over. So does a change of its layers, unless `cue = tar_cue(repository = FALSE)` is set (`cas-stores.md`). One computer builds, the others wait. Get the user's yes if that is slow or costs money. Works: the user has agreed.
2. **Set `repository = "local"` on every `format = "file"` target of an input file**, before the first build with CAS. Works: `grep -n 'format = "file"\|tar_file' _targets.R` shows each one handled.
3. **Define the store with all its layers** (`cas-stores.md`), no secrets in the text. For runs of hours add `upload = "background"` (`cas-upkeep.md`). Works: `tar_manifest()` reads the script.
4. **The user sets the credentials** where each machine reads them. Do not ask to see them.
5. **Build**, with approval. Then `tarchive::cas_push()`. Works: no error, and `cas_status()` shows as many `stored` in the remote layer as `results`.
6. **Let the metadata travel**: commit `_targets/meta/meta` after the upload, or keep it in the bucket. Works: `git status` shows the file, or the next machine downloads it.
7. **Add the last step to CI**: `cas_push()` with `if: always()`, because an upload that fails at the end does not make `tar_make()` fail.
8. **Prove it in a second, empty checkout** with its own empty local folder: `targets::tar_outdated()` must be `character(0)`. This is the only check that shows that a new machine will not build again.

## When something goes wrong

| Symptom | Cause | Page |
|---|---|---|
| Everything is outdated on the new machine | metadata missing; results not sent; no credentials ("Going on without ..."); definition of `repository` changed | `cas-stores.md` |
| `The result ... is not available` | metadata arrived, the result did not: `cas_push()` where it was built | `cas-upkeep.md` |
| `Cannot ask for confirmation in a non-interactive R session` | `TAR_ASK` is not set; reading runs code from the metadata | `cas-stores.md` |
| `Could not find out which results are in ...` | server, bucket name or credentials; `TARCHIVE_OFFLINE=true` goes on without | `cas-stores.md` |
| `tarchive stores single files, and ... is a folder` | a target returns a folder | `cas-stores.md` |
| `'what' must be a function or character string` | `tar_cue(repository = FALSE)` after a change of layers, with tarchive before 0.0.0.9001 | `cas-stores.md` |
| Nothing is outdated, but a file that a target writes is not there | it comes when the target is read: `tar_read(<target>)` | `cas-stores.md` |
| `git pull` stops: "local changes ... would be overwritten", `_targets/meta/meta` | a run that built nothing changed the file: `git restore` it | `cas-stores.md` |
| An edit of an input file does nothing, or is undone | the input file is in the CAS | `cas-stores.md` |
| `_targets/meta/meta` does not show in git | `_targets/` is ignored as a folder | `cas-stores.md` |

## Guardrails

- Ask before: pushing (also the metadata), starting workflows, creating buckets or releases, anything that costs money, setting secrets, publishing data, and every deletion (`cas_purge(dry_run = FALSE)`, limits, `tar_destroy()`, lifecycle rules).
- **Results are data.** Every target is stored, also one that only reads raw data. Release files and the Actions cache of a public repository can be read by everybody, and committed metadata holds error messages and paths. Ask what may leave before the first upload.
- Never run `tar_make()` without approval in a pipeline that deploys, uploads or writes outside the store.
- Never read or print credentials, `.Renviron` or `.env` files. No secret goes into the definition of a store.
- `TAR_ASK=false` and foreign metadata run foreign code. Use only stores the user trusts.
- \{tarchive\} is young (version 0.0.0.9001). Its S3 layer is tested with a test server, **not with Amazon S3 or Cloudflare R2**. Do not claim otherwise, and do not call a store working before step 8.

## Other skills

- `r-targets-gha`: running the pipeline in GitHub Actions, several runners, time limits.
- `r-containers`: images and jobs on Cloud Run, Lambda or Cloudflare.
- `r-cloud-agents`: cloud sessions of Claude and Copilot, their network rules and setup.
- `r-fast-gha`: R and packages on a runner.
- `targets-performance`: a pipeline that is slow.

## Subagents

| Step | Tier | Effort |
|---|---|---|
| Find targets, input files, workflows, store size | small, fast model | low |
| Edit `_targets.R`, `.gitignore`, workflow as agreed | mid model | low |
| Choose the store; explain costs and trust | current model | default |

## Keeping this skill current

Edit it in its source repository, <https://github.com/noamross/r-cloud-pipelines>. When \{targets\} or \{tarchive\} change: run `bench/tests/test_targets-cloud-cas.R`, and check again the text of `?tar_cas_layered`, what `cue = tar_cue(repository = FALSE)` does, and whether Amazon S3 and R2 are tested by now. Check prices and limits at their sources.
