# Claude cloud sessions

**When this matters.** The repository is used from claude.ai/code, the mobile or desktop app, `claude --cloud` or scheduled tasks, where R is not installed[^1]. All numbers and behaviour of this page that concern a session come from the published pages and from imitations. Nothing was tried in a real session.

## The machine

A new Ubuntu 24.04 x86-64 machine with a fresh clone, 4 CPUs, 16 GB of memory and 30 GB of disk[^2]. Traffic goes through a proxy. A program that brings its own list of certificates fails with `self signed certificate in certificate chain`; set `SSL_CERT_FILE` to `/etc/ssl/certs/ca-certificates.crt` for it, as others have done[^3]. rig's `setup.sh` leaves out rig's own certificates for this reason.

## Hosts

The default network level allows GitHub, conda-forge, PyPI, npm and Ubuntu's archives, but not the hosts of R and its packages[^4]. The user can change this. For an environment that an organization shares, only an Owner can.

1.  At claude.ai/code, open the environment selector under the message box[^5].
2.  Hover over the environment, select the settings icon, then **Network access**.
3.  Choose **Limited**, and keep **Allow package managers** checked.
4.  Under **Allowed domains**, add the hosts of step 4 in `SKILL.md`, one per line[^6].
5.  **Save changes**.

A running session follows the new setting within about a minute[^7]. Its hook has already failed, so run `bash setup.sh` there. In a session that uses a personal environment, you can also propose the change: the user gets a card and accepts it[^8].

## Where setup goes

|  | SessionStart hook (`.claude/settings.json`) | Setup script of the environment |
|----|----|----|
| Lives | in the repository | in Claude's settings |
| Runs | at every start and resume[^9] | when the cache is built |
| Use it for | the default: an install that takes seconds | several repositories in one session, project threads, installs that take minutes |

- A session with several repositories loads no hooks[^10]. A cloud thread of a project loads none either[^11]. Use the setup script there: Claude clones the repositories before it runs[^12]. Its line is `cd <repository> && bash setup.sh`. In which folder it starts was not tried.
- The setup script is cached if it takes about 5 minutes or less[^13]. If it exits non-zero, the session fails to start or starts without what it installs[^14]. Add `|| true` if a session without R is better than none.
- A hook is cancelled after 600 seconds unless its `timeout` says otherwise[^15].
- What a hook prints to standard output goes into Claude's context[^16]. `setup.sh` starts with `exec >&2` for this reason. Keep that line, and do not add `echo` above it.
- Hooks also run on your own computer. The template's command starts with `[ "$CLAUDE_CODE_REMOTE" != true ] ||`, which stops it there[^17].

## What survives

| What | Next session |
|----|----|
| Commits that were pushed | yes |
| Files that the setup script wrote, while its cache lives | yes. The cache is rebuilt after changes of the script or the hosts, and when it expires[^18], not after a change of `rproj.lock`. `rig run` then installs what is missing |
| Files of a session that only paused | yes, in the same session. A paused machine can be reclaimed[^19] |
| `_targets/`, other results, packages installed by hand, running processes | no |

Results of a pipeline therefore do not carry over. Keep them outside the machine: see the skill `targets-cloud-cas`.

## Commands, secrets, GitHub

- Claude waits 2 minutes for a command by default and can ask for up to 10 minutes[^20]. A long `tar_make()` runs in the background.
- `setup.sh` must not need a secret. Environment variables can be read by anyone who uses the environment[^21].
- The GitHub proxy refuses GraphQL[^22], and API requests and source archives for repositories that are not attached to the session[^23]. Tools that download a package from GitHub as an archive get a 403. rig uses git instead, which worked in the imitation.

## Without the hosts

conda-forge is on the default list. pixi installs R, the packages and Quarto from it (`setting-up-r.md`). An agent inside a session can set this up and use it at once.

## Measured in the imitation

| What | Time, from a bare machine |
|----|----|
| Template pipeline and report, R hosts allowed, rig | 11 s |
| The same, then developer tools and code checks | 25 s |
| Template pipeline and report, default rules, conda-forge | 11 s |

Source: measurements `environments/environments.csv`, GitHub Actions, 2027-01-01.

## Traps

| Symptom | Cause |
|----|----|
| `Failed to resolve R version: Cannot download JSON: error sending request for url (https://api.r-hub.io/...)` | the R hosts are not allowed |
| `Rscript: command not found` or `library()` does not find a package | R was not started with `rig run`; or renv's `.Rprofile` is active (step 1 in `SKILL.md`) |
| R is missing although `.claude/settings.json` has the hook | several repositories or a project thread; or the file is not on the branch of the session |

[^1]: Source: <https://code.claude.com/docs/en/cloud-environments> (retrieved 2026-12-25; Toolchains outside this list, such as the .NET SDK, aren't pre-installed).

[^2]: Source: <https://code.claude.com/docs/en/cloud-environments#resource-limits> (retrieved 2026-12-25; 4 vCPUs).

[^3]: Source: <https://github.com/cderv/raukr-2026-quarto/blob/0577d029a4bc64cb2b66a0268104d1d02d8f9241/.claude/references/sandbox-setup.md> (retrieved 2026-12-25; SSL: self signed certificate in certificate chain).

[^4]: Source: <https://code.claude.com/docs/en/cloud-environments#access-levels> (retrieved 2026-12-25; A new environment starts at \*\*Limited\*\* with \*\*Allow package managers\*\* checked).

[^5]: Source: <https://code.claude.com/docs/en/cloud-environments#configure-your-environment> (retrieved 2026-12-26; Add, edit, and archive environments from the environment selector under the message box).

[^6]: Source: <https://code.claude.com/docs/en/cloud-environments#allow-specific-domains> (retrieved 2026-12-25; select \*\*Limited\*\* in the environment's \*\*Network access\*\* selector, then list one domain per line in the \*\*Allowed domains\*\* field).

[^7]: Source: <https://code.claude.com/docs/en/cloud-environments#network-access> (retrieved 2026-12-26; existing sessions follow the new setting within about a minute).

[^8]: Source: <https://code.claude.com/docs/en/cloud-environments#set-up-an-environment-with-claude> (retrieved 2026-12-26; To change a personal environment, ask Claude in a cloud session that uses the environment.).

[^9]: Source: <https://code.claude.com/docs/en/cloud-environments#limitations-in-cloud-sessions> (retrieved 2026-12-25; Keep install scripts fast by skipping work that's already done).

[^10]: Source: <https://code.claude.com/docs/en/cloud-environments#limitations-in-cloud-sessions> (retrieved 2026-12-25; a session with several repositories doesn't load hooks from any repository's `.claude/settings.json`).

[^11]: Source: <https://code.claude.com/docs/en/cloud-environments#limitations-in-cloud-sessions> (retrieved 2026-12-26; a cloud thread in a \[project\](https://code.claude.com/docs/en/claude-projects.md#what-threads-pick-up-from-your-repositories) doesn't run hooks from a repository's `.claude/settings.json`).

[^12]: Source: <https://code.claude.com/docs/en/web-quickstart> (retrieved 2026-12-26; Claude clones the repositories, runs your setup script if configured, and starts working.).

[^13]: Source: <https://code.claude.com/docs/en/cloud-environments#script-requirements> (retrieved 2026-12-25; keep the script's total runtime under roughly five minutes so the environment cache can build).

[^14]: Source: <https://code.claude.com/docs/en/cloud-environments#script-requirements> (retrieved 2026-12-26; if the script exits non-zero, the session).

[^15]: Source: <https://code.claude.com/docs/en/cloud-environments#time-limits> (retrieved 2026-12-26; Claude Code cancels a `command` hook after 600 seconds unless you set).

[^16]: Source: <https://code.claude.com/docs/en/hooks> (retrieved 2026-12-25; Claude Code adds plain-text stdout as context that Claude can see and act on).

[^17]: Source: <https://code.claude.com/docs/en/cloud-environments#limitations-in-cloud-sessions> (retrieved 2026-12-25; To skip local execution, exit early unless the `CLAUDE_CODE_REMOTE` environment variable is `true`).

[^18]: Source: <https://code.claude.com/docs/en/cloud-environments#environment-caching> (retrieved 2026-12-26; The cache expires, after roughly two days).

[^19]: Source: <https://code.claude.com/docs/en/cloud-environments#time-limits> (retrieved 2026-12-26; after a few minutes without activity, a session's VM pauses with its files saved, and a paused VM can later be reclaimed).

[^20]: Source: <https://code.claude.com/docs/en/cloud-environments#time-limits> (retrieved 2026-12-26; Claude waits 2 minutes for a foreground command by default and can ask for up to 10 minutes).

[^21]: Source: <https://code.claude.com/docs/en/cloud-environments#set-environment-variables> (retrieved 2026-12-25; Anyone who uses the environment can read the values.).

[^22]: Source: <https://code.claude.com/docs/en/cloud-environments#github-proxy> (retrieved 2026-12-25; the proxy rejects requests to GitHub's GraphQL endpoint with a 403).

[^23]: Source: <https://code.claude.com/docs/en/cloud-environments#github-proxy> (retrieved 2026-12-26; An API request for another repository gets a 403 whose message starts with `GitHub access to` and contains `is not enabled for this session`.).
