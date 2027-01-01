# The rules of the cache of GitHub Actions, as functions on a folder. Sources: data/sources/facts_cloud.csv,
# gha_cache_*. A branch is any ref: a branch, the merge ref of a pull request, a tag.
#
# Not imitated: the size limit, eviction, compression, and the "version" of an entry (paths and compression).

cache_entries <- function(cache) {
  index <- file.path(cache, "index.rds")
  if (file.exists(index)) readRDS(index) else data.frame(id = integer(), branch = character(), key = character())
}

# Saves the folder `path` under `key`. An entry cannot be replaced: then nothing is saved, and it returns FALSE.
cache_save <- function(cache, branch, key, path) {
  entries <- cache_entries(cache)
  if (any(entries$branch == branch & entries$key == key)) return(FALSE)
  id <- nrow(entries) + 1L # grows with the time of creation
  dir.create(file.path(cache, id), recursive = TRUE)
  file.copy(list.files(path, full.names = TRUE, all.files = TRUE, no.. = TRUE), file.path(cache, id), recursive = TRUE)
  saveRDS(rbind(entries, data.frame(id = id, branch = branch, key = key)), file.path(cache, "index.rds"))
  TRUE
}

# The entry that a run finds. `branches`: its own branch first, then the base branch and the default branch.
# In each branch: the exact key, then the newest entry that begins with the key, then the same for each of the
# restore keys. Returns the row, or NULL.
cache_find <- function(cache, branches, key, restore_keys = character()) {
  entries <- cache_entries(cache)
  for (branch in branches) {
    seen <- entries[entries$branch == branch, ]
    exact <- seen[seen$key == key, ]
    if (nrow(exact)) return(exact)
    for (start in c(key, restore_keys)) {
      found <- seen[startsWith(seen$key, start), ]
      if (nrow(found)) return(found[which.max(found$id), ])
    }
  }
  NULL
}

cache_restore <- function(cache, entry, path) {
  dir.create(path, recursive = TRUE, showWarnings = FALSE)
  invisible(file.copy(list.files(file.path(cache, entry$id), full.names = TRUE, all.files = TRUE, no.. = TRUE), path, recursive = TRUE))
}
