# Try a repository in the imitated environments

**When this matters.** Before saying that a repository works in Claude's or Copilot's cloud. The check copies the last commit into a container with the platform's CPU, memory and disk, lets through only the hosts that the platform allows, and runs the repository's hooks. It is an imitation: no Claude, no Copilot and no real session takes part.

## On GitHub

Add this as `.github/workflows/environments.yml`, with the user's yes. It starts only by hand.

``` yaml
name: Environments
on: workflow_dispatch
permissions:
  contents: read
jobs:
  environments:
    uses: noamross/r-cloud-pipelines/.github/workflows/r-env-check.yml@v0
    with:
      environments: github claude claude-r copilot-actions copilot-r
      required: github claude-r copilot-actions copilot-r
      setup: bash setup.sh
      run: rig run analysis.R
```

`run` is the command that must succeed. With pixi: `run: pixi run make`, and require `claude` and `copilot-cloud`. It can be started by hand only when it is on the default branch. The result is a table on the page of the run.

## On your computer

With Docker, `jq` and `perl`. Commit first: only committed files are copied.

``` bash
mkdir -p /tmp/rcheck && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C /tmp/rcheck --strip-components=1 r-cloud-pipelines-main/check
bash /tmp/rcheck/check/check.sh claude-r . "bash setup.sh" "rig run analysis.R"
# also: copilot-r, copilot-actions, claude (default rules), copilot-cloud
```

It prints one line of JSON:

| Field | Says |
|----|----|
| `status`, `note` | `pass`, or `fail` and why |
| `setup_s`, `run_s` | seconds. Where the repository has a `Dockerfile` for a container platform, `setup_s` is the time of `docker build` |
| `denied` | hosts that were refused. `r-lib.github.io` is refused when rig looks for pak, and the installation goes on |

The log of the two commands goes to standard error.

## Which to run

| Name              | Is                                     |
|-------------------|----------------------------------------|
| `claude`          | Claude cloud, default network          |
| `claude-r`        | Claude cloud, R hosts allowed          |
| `copilot-actions` | Copilot agent on Actions               |
| `copilot-cloud`   | Copilot cloud sandbox, small           |
| `copilot-r`       | Copilot cloud sandbox, R hosts allowed |

## What it does not show

- The real image: it has fewer tools than the real machines, and an arm64 computer tests arm64, while both clouds are x86-64.
- Hooks run for `claude`, `claude-r`, `copilot-cloud` and `copilot-r`, in place of the `setup` command. For `copilot-actions` only the setup command runs, with an open network. To see what the hook would do there, make it part of the run command: `"bash setup.sh && rig run analysis.R"`.
- Whether Claude or Copilot reads and follows `AGENTS.md`.
