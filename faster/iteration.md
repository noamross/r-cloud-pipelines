# Changing code without rebuilding everything

This page is for pipelines built with [\{targets\}](https://books.ropensci.org/targets/). A pipeline is rebuilt in full now and then, but edited many times a day. These settings and layouts make the small rebuilds quick and keep results that are still valid.

## Start-up time of a small rebuild

One quick step is out of date, and about 940 are not. What `tar_make()` costs before and after the real work:

::: {}

::: {.cell-output-display}

| Function                                             | Time   | Compared with tar\_make() with a crew controller | Range over platforms (times faster) |
| :--------------------------------------------------- | :----- | :----------------------------------------------- | :---------------------------------- |
| tar\_make() with a crew controller                   | 3.0 s  |                                                  |                                     |
| tar\_make(use\_crew = FALSE)                         | 1.7 s  | 1.8x faster                                      | 1.2x to 2.0x                        |
| tar\_make(last, use\_crew = FALSE, shortcut = TRUE)  | 1.5 s  | 2.0x faster                                      | 1.3x to 2.2x                        |
| tar\_make(use\_crew = FALSE, callr\_function = NULL) | 568 ms | 4.9x faster                                      | 1.5x to 7.3x                        |

:::

:::

Source: [`targets_mech/results/c13_edit_loop.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/targets_mech/results/c13_edit_loop.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

* Starting parallel workers for one small step costs more than the step. While you edit, turn them off and name the target you are working on: `tar_make(my_plot, use_crew = FALSE)`.
* `shortcut = TRUE` does not look at the targets before the one you name. It takes for granted that they are up to date^1^, so an edit further up goes unnoticed.
* `callr_function = NULL` also skips the fresh R session. Objects in your session can then leak into the result, and the \{targets\} documentation advises against it for final results^2^. Use it for a quick look, in a session you have just restarted.

## Keep an edit from spreading

\{targets\} compares the value of a step, not only its code. If a step runs again and returns the same value, the steps after it are skipped:

::: {}

::: {.cell-output-display}

| Setup                             | Steps that ran | Time  |
| :-------------------------------- | :------------- | :---- |
| 4 steps in a row, edit the second | 1 of 4         | 1.3 s |

:::

:::

You can use this. When a table changes often in columns that most steps do not need, put a small step in between that picks the columns they do need:

```{.r .code-overflow-wrap}
list(
  tar_target(big, make_table()),
  tar_target(big_x, big["x"]),        # reruns, but its value is usually the same
  tar_target(model, fit_model(big_x)) # so this one is skipped
)
```

::: {}

::: {.cell-output-display}

| Setup                               | Steps that ran | Time   |
| :---------------------------------- | :------------- | :----- |
| 3 steps take the whole table        | 4 of 4         | 703 ms |
| a small step picks the column first | 2 of 5         | 701 ms |

:::

:::

Source: [`targets_mech/results/c14_versions.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/targets_mech/results/c14_versions.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

Values that change on every run, such as a time stamp inside the returned object, defeat this. Results that change by themselves have [a page of their own](repeatable.md).

Comments and layout in a function do not count as an edit. There is an exception. If a list or an R6 class holds the function, every edit of its file counts, also of a comment. For three steps that use the function:

::: {}

::: {.cell-output-display}

| Setup                    | Steps that ran | Time   |
| :----------------------- | :------------- | :----- |
| each function on its own | 0 of 3         | 678 ms |
| functions in a list      | 3 of 3         | 724 ms |
| functions in an R6 class | 3 of 3         | 746 ms |

:::

:::

Source: [`targets_mech/results/c14_versions.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/targets_mech/results/c14_versions.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

## Going back to an earlier version

The default store keeps one version of each result. When you undo a change or switch to another git branch, the steps that differ run again, although you computed the same results before. A store that names files by their content (content-addressed storage, CAS) keeps all versions. The one of \{targets\} is enough for branches and worktrees on one computer:

```{.r .code-overflow-wrap}
# _targets.R
tar_option_set(repository = tar_repository_cas_local("cas"))

# in the list of targets: raw input files stay outside
tar_target(raw_csv, "data/raw.csv", format = "file", repository = "local")
```

Commit `_targets/meta/meta` to git with the code. This file says which stored version belongs to which target, so each git branch then finds its own results^3^. Both parts are needed. For four steps in a row, after switching to a version that changed the second one, and back:

::: {}

::: {.cell-output-display}

| Setup                           | Steps that ran | Time   |
| :------------------------------ | :------------- | :----- |
| default store                   | 3 of 4         | 2.3 s  |
| default store + metadata in git | 3 of 4         | 2.3 s  |
| CAS                             | 3 of 4         | 2.3 s  |
| CAS + metadata in git           | 0 of 4         | 693 ms |

:::

:::

A second checkout of the project, for example a git worktree, can share the results in the same way if both use the same absolute path for the CAS folder:

::: {}

::: {.cell-output-display}

| Setup                        | Steps that ran | Time   |
| :--------------------------- | :------------- | :----- |
| empty store                  | 4 of 4         | 2.8 s  |
| copied store                 | 0 of 4         | 686 ms |
| shared CAS + metadata in git | 0 of 4         | 701 ms |

:::

:::

Source: [`targets_mech/results/c14_versions.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/targets_mech/results/c14_versions.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

Before you switch a project to CAS:

* \{targets\} still calls this feature experimental^4^.
* **Do not put raw input files in it.** Give every `format = "file"` target that points to a raw file `repository = "local"`, as above, before the first build with CAS. Otherwise \{targets\} keeps its own copy and no longer looks at your file. If you edit the file, nothing reruns, and the next step that reads it puts the old version back over your edit. If you later remove the target from the pipeline and from the metadata (`tar_prune()`), `tar_repository_cas_local_gc()` deletes the only copy, because it deletes every file that the current metadata does not name^5^.
* **The switch reruns the whole pipeline once**, slow downloads included, also those that you protected as described [below](#downloads-that-run-only-when-you-ask). To keep a download, give its target `repository = "local"` before you change the option.
* The folder grows with every version. `tar_repository_cas_local_gc()` keeps only what the current checkout uses. Other branches and checkouts that share the folder then rebuild what they had there.
* Add the CAS folder to `.gitignore`. Of the store, only the metadata file belongs in git, with [these lines](../results/stores.md#metadata).
* Merging two branches gives a conflict in `_targets/meta/meta`. Either version is safe to keep: \{targets\} checks each step again and reruns those that do not match.

When results have to leave this computer, for a colleague, a runner or a paper, see [which way of keeping results fits](../results/index.md).

### With one big parquet file

If the pipeline shares [one big parquet file](shared-data.md) between steps, the name of the file matters. With a fixed name, each version overwrites the other:

::: {}

::: {.cell-output-display}

| Setup                                | Steps that ran | Time   |
| :----------------------------------- | :------------- | :----- |
| file target in the CAS               | 0 of 13        | 797 ms |
| local file, one fixed name           | 1 of 13        | 1.9 s  |
| local file, content hash in its name | 0 of 13        | 763 ms |

:::

:::

Source: [`targets_mech/results/c14_versions.csv`](https://github.com/noamross/r-cloud-pipelines/blob/bench-results/latest/linux-x64/targets_mech/results/c14_versions.csv): 9 platforms, run 2026-12-23, 2026-12-28; seconds are from linux-x64.

A name that contains a hash of the content keeps both versions, and the readers open the file in place instead of each fetching a copy from the CAS folder:

```{.r .code-overflow-wrap}
write_big <- function(d, dir = "data") {
  dir.create(dir, showWarnings = FALSE)
  tmp <- tempfile(tmpdir = dir, fileext = ".parquet")
  nanoparquet::write_parquet(d, tmp)
  path <- file.path(dir, sprintf("big-%s.parquet", substr(tools::md5sum(tmp), 1, 12)))
  file.rename(tmp, path)
  path
}

tar_target(big_file, write_big(make_table()), format = "file", repository = "local")
```

## Downloads that run only when you ask

A step that downloads data should not run again because you renamed a variable in its function. This target ignores changes in its code and inputs and runs again only when the environment variable `UPDATE` is set:

```{.r .code-overflow-wrap}
tar_target(raw, download_data(as_of),
  cue = tarchetypes::tar_cue_force(Sys.getenv("UPDATE") == "1", command = FALSE, depend = FALSE))
```

To refresh it, run `Sys.setenv(UPDATE = "1")` before `tar_make()` and `Sys.unsetenv("UPDATE")` after. A new `as_of` date does not trigger a download either, so set `UPDATE` when you change the date.

## Footnotes

1.  [https://docs.ropensci.org/targets/reference/tar\_make.html](https://docs.ropensci.org/targets/reference/tar_make.html){.uri}, retrieved 2026-12-22: "it assumes all the dependencies are up to date, so please use with caution"

2.  [https://docs.ropensci.org/targets/reference/tar\_make.html](https://docs.ropensci.org/targets/reference/tar_make.html){.uri}, retrieved 2026-12-22: "However, callr\_function should not be NULL for serious reproducible work."

3.  [https://docs.ropensci.org/targets/reference/tar\_repository\_cas\_local.html](https://docs.ropensci.org/targets/reference/tar_repository_cas_local.html){.uri}, retrieved 2026-12-22: "If you commit the \_targets/meta/meta file to version control alongside the source code, then you can revert to a previous state of your pipeline with all your targets up to date"

4.  [https://docs.ropensci.org/targets/reference/tar\_repository\_cas\_local.html](https://docs.ropensci.org/targets/reference/tar_repository_cas_local.html){.uri}, retrieved 2026-12-22: "Local content-addressable storage (CAS) repository (an experimental feature)"

5.  [https://docs.ropensci.org/targets/reference/tar\_repository\_cas\_local\_gc.html](https://docs.ropensci.org/targets/reference/tar_repository_cas_local_gc.html){.uri}, retrieved 2026-12-22: "Deletes all the files in the local CAS which are not in tar\_meta(targets\_only = TRUE)\$data, including all locally saved historical data of the pipeline."
