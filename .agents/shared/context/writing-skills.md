# Writing a skill here

Checked at commit bb1ce69, 2026-12-26.

The reader of a skill is an agent that works for somebody else, in a repository you do not know. It is able, but it has never seen this project. Write what it would not know or would get wrong: which of several ways was measured to be best, the names of our actions, templates and packages, limits with their source, traps that we met and how they look. Leave out what every agent knows, such as what a workflow is.

## Skills and their borders

| Skill | Is for | Is not for | Its own pages |
|---|---|---|---|
| `targets-performance` | a pipeline that is slow, on any machine | | 16 pages, unchanged |
| `targets-cloud-cas` | results of a pipeline outside one computer: between machines that disappear, between colleagues, with a paper | starting the machine | setting up each store; upkeep (uploads, limits, clean-up, metadata in git); publishing |
| `r-fast-gha` | R and packages on GitHub's runners in seconds, choice of runner, minutes, package checks | keeping results of pipelines | runners and minutes; package checks |
| `r-targets-gha` | a pipeline in GitHub Actions: one runner that keeps its results, several runners, time limits | other stores than the cache | one runner; several runners |
| `r-cloud-agents` | a repository that works in the cloud sessions of Claude and Copilot | workflows without an agent | Claude; Copilot; trying it out |
| `r-containers` | a pipeline, a script, an API or a Shiny app on Cloud Run, Lambda or Cloudflare Containers | keeping results: one line, then `targets-cloud-cas` | images; apps; jobs |
| `r-webr` | an R function as WebAssembly in Node, Deno, Bun or an edge worker | servers, reports, parallel work | Node and Deno; edge workers |

The names in the last column are topics. Two to four pages are enough. Page names are unique in `references/`.

**Shared pages.** Each has one owner, and the others name it and rely on this list:

| Page | Says | Owner | Also in |
|---|---|---|---|
| `setting-up-r` | how R and packages get onto an empty Linux, macOS or Windows machine: rig with `rproj.lock`, `renv.lock` or `DESCRIPTION`, `actions/setup-r`, the template's `setup.sh`, conda-forge where hosts are blocked, install or prebuild, which source has binaries | `r-fast-gha` | `r-targets-gha`, `r-cloud-agents`, `r-containers` |
| `choosing-where-to-run` | which platform fits which job, with limits of time, memory, disk, size and network, and prices | `r-cloud-agents` | `r-fast-gha`, `r-containers`, `r-webr` |
| `known-failures` | error text or symptom, cause, repair, by platform | `r-containers` | `r-fast-gha`, `r-cloud-agents`, `r-webr` |
| `packages-by-platform` | which packages work where, natively, from conda-forge and in webR, what to use instead, how to find out for another one | `r-webr` | `r-fast-gha`, `r-cloud-agents`, `r-containers` |
| `keeping-results` | the ways to keep results between runs, what each costs, which one for which case | `targets-cloud-cas` | `r-targets-gha`, `targets-performance` |
| `tarchive-and-crew-gha` | what our two packages do, the least code for each, both together, what is not tested | `r-targets-gha` | `targets-cloud-cas`, `targets-performance` |

Say each thing on one page and name that page elsewhere. A skill may be installed alone: it names other skills ("if the skill `r-containers` is installed, ..."), but never needs them.

## SKILL.md

```markdown
---
name: <folder>
description: "<What it does.> Use when <the situations and symptoms, in the words of a user>. <What else it covers.> Keywords: <a, b, c>."
argument-hint: "[path to the repository] [goal]"
---

## Environment
What works with a shell, what in claude.ai or without one (give the user files and commands, interpret what they paste).

## Find out first
What to look for in the repository, and only then the questions for the user, in one batch.

## Choose
Situation, what to set up, page. The simplest way that is enough comes first.

## Steps
Numbered. Each ends with how to see that it worked.

## When something goes wrong
Symptom as it appears (error text), cause, page.

## Guardrails
What needs the user's yes: pushing, starting workflows, anything that costs money, secrets, deleting. What not to claim.

## Other skills
One line each: when to go there.

## Subagents
| Step | Tier | Effort |

## Keeping this skill current
Edit it in its source repository, <https://github.com/noamross/r-cloud-pipelines>. What to check when versions change.
```

- `bench/tests/test_skills.R` checks the header (at most 1024 characters of description, "Use when", "Keywords: ... ."), the first and last section, Guardrails and Subagents, at most 250 lines, and that every page is named and exists. Sections that do not fit the topic may be left out or renamed, others added.
- The description decides whether the skill is loaded. Name the machines and the symptoms, not only the technique. Test prompts are in `evals/prompts.csv`: the skills that must load, those that must not, and for questions that touch two topics also patterns that the answer has to match. Such a question says what the repository holds, because the sessions see an empty folder.
- No measured numbers in SKILL.md. They are in the pages, where they are computed.
- Link only inside the folder of the skill. Everything else gets a full URL.
- Templates are copied from GitHub, hidden files included. This works on Linux, macOS and Windows:

  ```sh
  mkdir -p new-project && curl -fsSL https://codeload.github.com/noamross/r-cloud-pipelines/tar.gz/main | tar xz -C new-project --strip-components=3 r-cloud-pipelines-main/templates/pipeline
  ```

  In a repository with files of its own, copy into an empty folder first and bring the files over one by one.
- Actions are used as `noamross/r-cloud-pipelines/actions/<name>@v1`. The tag moves to each release that breaks nothing. What is new on `main` is not there yet, so a page must not describe it before the release.

## Pages in `references/`

`references/<page>.qmd` is the source, in Markdown for Quarto 2 with a little R. Its header names the skills that ship it. Never edit the `.md` copies.

```markdown
---
skills: [r-fast-gha, r-containers]
---

# Title

**When this matters.** One or two sentences.

## ...

## Traps
```

`Rscript references/render.R <page>` renders it and copies it into the skills; without a name, all pages. `Rscript references/render.R check` says whether copies are out of date.

- One topic, at most about 200 lines. First when it matters, then the recommendation, then the evidence, then traps.
- **No number is typed.** Measured ones come from `bench/<topic>/results/*.csv`: start with `source("_helpers.R")` and, for cloud machines, `source("../bench/cloud_data.R")`, which lists its tables and functions at its top and attaches dplyr, purrr, readr, stringr and tidyr. The pages of `site/` already compute most numbers about cloud machines: take over their code, so that both say the same. Published ones: `` `r val("key")` `` with the footnote `` `r fn("key")` ``. Claims: `` `r ffn("key")` ``. Under each table with measurements stands a source line, `src_line()` or `measured()`.
- **Every claim has a source**, is measured here, or is marked as not tested. A new source needs a row in `data/sources/facts_<skill>.csv` (`key,claim,source_url,retrieved,quote_or_location`) or `values_<skill>.csv` (`key,value,unit,source_url,retrieved,quote_or_location,notes`), after you have opened the page. The quotation is verbatim. Keys are unique over all files.
- A sentence that compares ("faster", "about equal") has a `stopifnot()` in the first chunk or a computed value in it.
- What only the packages say about themselves (`tarchive`, `crew.gha`) is taken from their help pages and `docs/`, in the folders beside this repository, and tried.

Quarto 2 stops at these: `{targets}` in text (write `\{targets\}`), a code span directly before or after inline R (put a word between), inline R inside a code span (`` `r code("...")` ``), text directly below a table without an empty line (it becomes a row, without an error). Quoted or generated text goes through `verbatim()`.

**Code that a reader copies is tried.** `bench/tests/test_<skill>.R` takes the blocks out of the pages with `block()` from `bench/tests/_blocks.R` and runs them on small data, in less than 30 seconds. Workflows go through `actionlint`. What cannot run on this computer (an account, a runner) is tried in another way or marked as not tested.

## Style

- Short, plain sentences for readers whose first language may not be English. No idioms, no praise, no words such as "seamless" or "robust". No em dashes; straight quotes.
- One name for one thing: runner (GitHub's machine), session (of an agent), result (of a target), store (where results are kept), layer (of a tarchive store), setup.
- Commands are complete, one active command per block, alternatives as comments.
- Say what to do, then why in half a sentence. Tables for choices, prose for reasons.
- Never name the maintainer's other projects, people or addresses.

## Done when

1. `Rscript references/render.R check`, `cd bench && Rscript tests/run_all.R 'skill|<skill>|references'` and `claude plugin validate .` pass.
2. Every code block was run or is marked as not tested, and you can say how.
3. A fresh agent that sees only the folder of the skill solves a typical task with it.
4. The test prompts in `evals/prompts.csv` load it, and the prompts of its neighbours do not.
