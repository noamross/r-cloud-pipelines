# Copilot in the cloud

**When this matters.** A task goes to Copilot on GitHub or from `copilot --cloud`. Nothing on this page was tried in a real session: it comes from GitHub's pages and from imitations.

## Two places

|  | GitHub Actions | Cloud sandbox |
|----|----|----|
| Chosen | when the session starts | the default where both are offered[^1] |
| `copilot-setup-steps.yml` | runs, before the firewall | does not apply[^2] |
| `.github/hooks/*.json` | runs, behind the firewall[^3] | behind the firewall |
| R hosts on the allowlist | only for what a session installs | needed |

So set up both, and allow the hosts.

## The setup steps

- The file must be on the default branch[^4]. A pull request that adds it changes nothing until it is merged.
- The job must be named `copilot-setup-steps`. Its `timeout-minutes` can be at most 59, and only a few job settings are honoured.
- If a step fails, the rest is skipped and Copilot starts anyway[^5]. So a broken setup looks like missing R in the session, not like an error. Start the workflow by hand from the Actions tab after the merge and read its log.
- It runs outside the firewall[^6], so it can download from anywhere.

## The hook

``` json
{"version": 1, "hooks": {"sessionStart": [{"type": "command",
  "bash": "[ -z \"${COPILOT_AGENT_PROMPT:-}\" ] || bash setup.sh", "cwd": ".", "timeoutSec": 600}]}}
```

- The default timeout is 30 seconds[^7], too short for an installation. Keep `timeoutSec`.
- The condition keeps the hook from running in Copilot CLI on your computer. GitHub documents `COPILOT_AGENT_PROMPT` for jobs of Copilot in the cloud, where it holds the prompt[^8]. A sandbox that you open with `copilot --cloud` starts without a prompt, so the hook may do nothing there (not tried). So keep the line "If `rig` is missing, run `bash setup.sh` first" in `AGENTS.md`.
- **Package template:** its `setup.sh` asks `api.r-hub.io` on every run, also when R is installed. Without the R hosts, the hook of a session on Actions ends with `Failed to resolve R version`, although R from the setup steps works (tried in a container without a network, 2026-12-26). Copilot logs the failure and goes on[^9]. The pipeline template does not have this problem.

## Allow the hosts

Repository **Settings**, then **Copilot**, then **Internet access**[^10]. In the section "Copilot in the cloud", not "Copilot code review", open **Custom allowlist**, add the hosts of step 4 in `SKILL.md`, and select **Save changes**.

- An organization can forbid rules of repositories[^11]. Then ask its owner.
- A running sandbox keeps the old list[^12]. Start a new session.
- Without these hosts, use conda-forge (step 6 in `SKILL.md`): it is on Copilot's recommended list, which is on by default.

## Limits, secrets, what survives

- A session on Actions ends after 59 minutes[^13], and changes only the repository of the task[^14].
- A sandbox has 2 vCPUs and 8 GB by default, up to 8 and 32, billed by use[^15]. A stopped sandbox session keeps a snapshot and resumes[^16]. A job on Actions keeps nothing.
- Results of a pipeline do not carry over to a new session: see the skill `targets-cloud-cas`.
- Agent secrets are environment variables of the session[^17]. `setup.sh` must not need one.

## Measured in the imitation

| What | Time, from a bare machine |
|----|----|
| Template pipeline and report on Actions | 15 s |
| The same from conda-forge in a small sandbox, default rules | 13 s |

Source: measurements `environments/environments.csv`, GitHub Actions, 2026-12-25.

## Traps

| Symptom | Cause |
|----|----|
| R is missing in a session, though the workflow exists | not on the default branch; a step failed; or the session runs in a sandbox |
| `Cannot download JSON: error sending request for url (https://api.r-hub.io/...)` | hosts not allowed |
| The hook is stopped part way | `timeoutSec` is missing |

[^1]: Source: <https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes> (retrieved 2026-12-26; Where you can choose between \*\*Cloud\*\* and \*\*Actions\*\*, \*\*Cloud\*\* is the default.).

[^2]: Source: <https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes> (retrieved 2026-12-26; Other customizations use GitHub Actions, so they apply only to sessions that run on \*\*Actions\*\*).

[^3]: Source: <https://docs.github.com/en/copilot/reference/hooks-reference> (retrieved 2026-12-26; Hook configuration is loaded from `.github/hooks/*.json` files in the cloned repository.).

[^4]: Source: <https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/customize-the-agent-environment> (retrieved 2026-12-25; workflow won't trigger unless it's present on your default branch).

[^5]: Source: <https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/customize-the-agent-environment#customizing-copilots-development-environment-with-copilot-setup-steps> (retrieved 2026-12-25; Copilot will skip the remaining setup steps and begin working with the current state of its development environment.).

[^6]: Source: <https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall#limitations> (retrieved 2026-12-25; or to processes started in configured Copilot setup steps).

[^7]: Source: <https://docs.github.com/en/copilot/reference/hooks-reference> (retrieved 2026-12-26; Timeout in seconds. Default: `30`.).

[^8]: Source: <https://docs.github.com/en/copilot/reference/hooks-reference#cloud-agent-execution-environment> (retrieved 2026-12-25; `COPILOT_AGENT_PROMPT` holds the prompt the job was invoked with).

[^9]: Source: <https://docs.github.com/en/copilot/reference/hooks-reference> (retrieved 2026-12-26; For most events, non-zero exits and timeouts are logged and skipped).

[^10]: Source: <https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall> (retrieved 2026-12-26; In the sidebar, under "Code, planning, and automation", click \*\*Copilot\*\* then \*\*Internet access\*\*.).

[^11]: Source: <https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall> (retrieved 2026-12-26; set the \*\*Allow repository custom rules\*\* setting to \*\*Enabled\*\* (default) or \*\*Disabled\*\*).

[^12]: Source: <https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes> (retrieved 2026-12-26; Allowlist changes don't apply to sessions that are already running.).

[^13]: Source: <https://docs.github.com/en/copilot/concepts/agents/cloud-agent/about-cloud-agent> (retrieved 2026-12-26; Each Copilot session that runs on GitHub Actions has a maximum execution time of 59 minutes.).

[^14]: Source: <https://docs.github.com/en/copilot/concepts/agents/cloud-agent/about-cloud-agent> (retrieved 2026-12-26; Copilot can only make changes in the repository specified when you start a task).

[^15]: Source: <https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes> (retrieved 2026-12-26; Small (default) \| 2 \| 8 GB).

[^16]: Source: <https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes> (retrieved 2026-12-26; While a session is stopped, the cloud sandbox keeps a snapshot of its state so you can pick up where you left off.).

[^17]: Source: <https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/configure-secrets-and-variables> (retrieved 2026-12-25; Variables and secrets that you configure are exposed to Copilot as environment variables).
