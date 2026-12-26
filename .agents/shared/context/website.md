# The website (`site/`)

Checked at commit 6ad80fe, 2026-12-26. Read it before you change a page.

People read the website; agents read the skills. A page here shows what was measured, how large the differences are and why the advice follows from them. A page in `references/` tells an agent what to do. The advice of the two must agree, and code to copy must be the same: show the file from `templates/`, `actions/` or `check/` (`show_file()`), or the same short block.

## Which page says what

Each fact has one page. All others link to it. The sections are in `site/_quarto.yml`, and `llms.txt` takes its headings from there.

| Page | It answers |
|---|---|
| `index` | What do you want to do? The main results in one sentence each, how far to trust them, the skills, packages, actions and templates |
| `faster/index` | Which guides there are, where the choice of method matters most, how to read the measurements |
| `faster/*` | One question each, for R code and pipelines on any machine |
| `results/index` | Which way of keeping results fits which case: cache, artifact, branch, release, object storage, targets' own storage. Times, limits, prices |
| `results/stores` | Stores in layers with tarchive: how they work, uploads and pipeline time, releases, publishing, upkeep |
| `github/index` | How to get R and packages onto a runner in seconds: the step to copy, what the tools took |
| `github/install` | The evidence for it: tools, package sources, cache or image or installation, when to prebuild |
| `github/runners` | Which runner: processors, sizes, prices, limits, and how to use fewer minutes |
| `github/packages` | How to check an R package |
| `pipelines/index` | A pipeline on one runner that builds only what changed: workflow, store, schedules, what a second run costs |
| `pipelines/several` | When more runners pay, how crew.gha starts them, speed, cost, what a pipeline has to change, what happens when a runner is lost |
| `pipelines/tunnels` | How runners reach each other, which tunnel, what an address gives away |
| `agents/index` | R in the cloud sessions of Claude and Copilot: hosts, hooks, what lasts, what to tell the agent |
| `containers/index` | Images and jobs: when to build one, how large, Cloud Run, Lambda, Cloudflare |
| `containers/apps` | APIs and Shiny apps: sizes, start, workers |
| `wasm/index` | R in Node, Deno, Bun and edge workers |
| `reference/setup` | Every file of the template, and how to add it to a repository |
| `reference/choose` | From a job to a place to run it. Short, with links |
| `reference/environments` | Limits, network rules and measured times of each environment |
| `reference/capabilities`, `reference/packages` | What was tried and with which result |
| `reference/failures` | Symptom, cause, what to do. Quiet failures first. The tables are those of `references/known-failures.qmd`, which the skills ship: change them there |
| `methods` | How everything was measured, what was imitated, terms, versions, what was not tested |
| `benchmarks/*` | All results of the pipeline benchmarks, by topic, and whether the last run worked |

## Writing a page

- The header has a `title` and a `description` of at most 160 characters: what the reader learns, not what the page is. The description becomes the page's line in `llms.txt`.
- Begin with the answer: what to do, and the number that shows why. Then what to copy, then the evidence, then exceptions.
- Every number comes from the data by inline R. Every chart and table has a caption that says what was measured, where and when. Every percentage says of what. A claim from the web links to its page.
- A sentence that compares ("faster", "enough") is computed, or a `stopifnot()` in the first chunk holds it.
- Say how many runs a number comes from where one run could mislead. Say what was only imitated or not tried.
- Plain, short sentences. No history of the text, the project or the measurements, no announcements of what follows.
- One table instead of three paragraphs, but no table for two facts. A table that is too wide scrolls in its own box, so put the columns that matter first. Write "not collected" instead of leaving a cell empty.
- No em dashes. Headings in sentence case, and say what is found, if possible.

## Helpers

`source("../_site.R")` for measurements of cloud machines, runners and stores (it loads `bench/cloud_data.R`: read its head for the tables and functions); `source("../_benchmarks.R")` or `source("../_guide.R")` for the pipeline benchmarks. Both kinds use the same names for different things. A page that needs both (`index`, `methods`) loads the second one apart: `bench <- new.env(); sys.source("_benchmarks.R", bench)`, then `bench$labels`.

| Function | What |
|---|---|
| `value(data, "column", <conditions>)` | exactly one value, or it stops |
| `seconds()`, `megabytes()`, `percent()`, `between()` | formats |
| `measured(data, "file.csv")`, `run_source()` | the source line of a caption, with the dates |
| `published("key")`, `cited("text", "key")` | a value or a claim from `data/sources/`, linked to its page |
| `num("key")` | the number of a published value, to compute with |
| `limit_of("key1|key2")` | one or two published values for a cell of a table, "4, up to 8" |
| `task_cost` | what a task costs on each kind of runner, from runs limited to two processors |
| `table_md(data, caption, align)` | a table with a caption |
| `show_file(path, language, lines)` | a file of this repository as a code block |
| `versus()`, `grid_of()`, `winner()`, `source_note()`, `cite()`, `md_table()` | the same for `faster/`, see `_guide.R` |

## Quarto 2

`Rscript site/render.R [page]` renders with `q2 --strict`. It must end without an error or a warning.

- Links between pages begin at the root of the site: `[Runners](/github/runners.qmd#prices)`.
- Write `\{targets\}`, `\$5` and `\*`, and escape brackets that are not links.
- No inline R inside a code span or a link target: `` `r code(x)` `` and `` `r cited("text", "key")` `` write the whole thing.
- A code span and inline R, or two pieces of inline R, need a character between them.
- A figure from R stands in `::: {#fig-name}`, with its caption as the last paragraph and `fig-alt` in the chunk.
- Terms with definitions: `::: {.definition-list}` around a list, see `methods.qmd`.
- An empty line after each table. The caption of a table that R writes has to come from R as well (`table_md(caption =)`, `md_table(caption =)`): a line `: caption` in the text below it stops the page.
- Text from data goes through `verbatim()`; quotation marks in names of code through `straight()`.
- A page that moves gets `aliases: [/old/address.html]`.
- A page with an HTML widget (`DT::datatable()`) names its files in the header: `resources: ["<page>_files/**"]`. Without it q2 2.0.55 copies them only if they were there before the render, so on GitHub never.

## Done when

1. `Rscript site/render.R` and `Rscript site/check_links.R` end without an error, and `cd bench && Rscript tests/run_all.R 'site|guides|cloud_data'` passes. A new page is in the sidebar.
2. `Rscript .agents/shared/scripts/site-layout.R [page]` finds nothing that scrolls the page or sticks out, and you have looked at pictures of the page, wide and narrow: tables, charts, code.
3. No other page says the same thing.
4. Skills that give the same advice still agree (`grep` in `references/`).
