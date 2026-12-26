# Results with a paper or a release

**When this matters.** Readers or reviewers should get the results without running the slow steps.

## An archive of code and store

This works without any service being there later, and needs no account to read. **The archive holds the result of every target, also of those that only read raw data.** Ask the user which data may be published, and leave a target out if its result may not.

1.  `tar_make()`, then check that nothing is outdated (`tar_outdated()` is empty).
2.  Make the list of files: what git tracks, the metadata and the current results. It fetches results that are only in another layer, so it works on any computer that can read the store.

``` r
layers <- list(tarchive::cas_local(), tarchive::cas_s3("my-bucket", prefix = "my-project")) # as in _targets.R
meta <- targets::tar_meta(targets_only = TRUE)
now <- targets::tar_manifest(fields = "name")$name
now <- c(now, unlist(meta$children[meta$name %in% now])) # the branches; no targets that were removed
meta <- meta[meta$name %in% now & meta$type != "pattern", ]
keys <- unique(meta$data[startsWith(meta$repository, "repository_cas")]) # empty without CAS
if (length(keys)) stopifnot("some results are in no layer" = tarchive::cas_exists(keys, layers))
for (key in keys[!file.exists(file.path("_targets/cas", keys))]) {
  copy <- tempfile()
  tarchive::cas_download(key, copy, layers) # keeps a copy in _targets/cas
  unlink(copy)
}
files <- c(system("git -c core.quotepath=off ls-files", intern = TRUE), "_targets/meta/meta",
  file.path("_targets/cas", keys), file.path("_targets/objects", meta$name))
writeLines(unique(files[file.exists(files)]), "../results-files.txt")
```

3.  Read `../results-files.txt` with the user. Add input files that git ignores, if they may be shared. Look for data with restrictions and credentials. The metadata also holds error messages, warnings and paths. Then pack:

``` sh
tar czf ../results.tar.gz -T ../results-files.txt
```

4.  Test it as a reader: unpack into an empty folder, run `tar_outdated()` there without credentials, read one result.

Do not pack the whole folder instead: files that git ignores can hold secrets, and `_targets/cas` holds all earlier results, also of data that was removed since.

Readers need the same packages, and for a CAS also {tarchive} from GitHub: ship the lock file. If there is none, add the output of `sessionInfo()`. They read with:

``` sh
TAR_ASK=false Rscript -e 'print(targets::tar_read(model))'
```

`TAR_ASK=false` is needed for CAS only. Tell readers that reading runs code from the archive's metadata. Files that targets write and git ignores, such as figures, are in the archive as results only, and appear when their target is read.

**Put the main results beside the archive as plain files too**, for example the model with `saveRDS()` and tables as CSV. They can be read without {targets}, {tarchive} or the project, also in ten years.

## A DOI

Zenodo registers a DOI for each record you publish[^1]: upload the archive as a file, up to 50 GB and 100 files per record[^2]. **Files of a published record can be changed for 30 days, later only in justified cases**[^3].

Its GitHub connection archives the repository at each release[^4], but only the source code, not the files attached to the release[^5]. The store is not in git, so it is not in that archive: upload it yourself.

A file of a GitHub release is the simpler place without a DOI: under 2 GiB each[^6]. Creating a release or a record sends data to others: ask first.

## Readers who take results one by one

With `cas_release("owner/name")` in the definition, whoever has the code, the metadata and access to the repository gets results as they are read. For a public repository that is everybody, for every target, from the first upload on.

- The layer has to be in the definition **before** the results are built. Adding it later rebuilds everything once. With `cue = tar_cue(repository = FALSE)` nothing is rebuilt, but then the results that exist do not get into the new layer.
- Run `cas_push()`, then `cas_status()`: every result must be in the release. Then commit the metadata and tag the commit.
- The release has to stay. Do not purge it, and put no limits on it after publication.
- A token-less reader has 60 API requests per hour[^7].
- Reading without a token is not tested against GitHub.

A bucket is no way to publish with `cas_s3()`: it sends signed requests only, and leaves the layer out for a reader without credentials.

## Traps

- **Input files are not in any CAS store** (`repository = "local"`). Put them in the archive, or name where they come from.
- **A definition with `cas_local("~/targets-cas")`** points outside the project. An archive then has metadata and no results that a reader could use. Publish from a definition with `cas_local()`; the change rebuilds everything once.

[^1]: Source: <https://help.zenodo.org/docs/deposit/about-records/> (retrieved 2026-12-26; Zenodo will automatically register a Digital Object Identifier (DOI) for a record once you publish it.).

[^2]: Source: <https://help.zenodo.org/docs/deposit/manage-files/> (retrieved 2026-12-26; You can upload up to a 100 files and a total volume of 50GB (50,000,000,000 bytes).).

[^3]: Source: <https://help.zenodo.org/docs/deposit/manage-files/> (retrieved 2026-12-26; For records outside of the 30 days time period, we only allow modification in duly justified cases).

[^4]: Source: <https://docs.github.com/en/repositories/archiving-a-github-repository/referencing-and-citing-content> (retrieved 2026-12-26; Zenodo archives your repository and issues a new DOI each time you create a new GitHub release.).

[^5]: Source: <https://github.com/zenodo/zenodo/issues/1235> (retrieved 2026-12-26; Since the zipball of the source code is already downloaded, it might be also worth looking at downloading and including the assets).

[^6]: Source: <https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas> (retrieved 2026-12-25; Each file included in a release must be under 2 GiB.).

[^7]: Source: <https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api> (retrieved 2026-12-26; The primary rate limit for unauthenticated requests is 60 requests per hour.).
