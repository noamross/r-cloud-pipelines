# Results with a paper or a release

**When this matters.** Readers or reviewers should get the results without running the slow steps.

## An archive of code and store

This works without any service being there later, and needs no account to read. On the computer that has all results:

1.  `tar_make()`, then check that nothing is outdated (`tar_outdated()` is empty).
2.  With CAS, the results have to be inside the project: `cas_local()` without a path keeps them in `_targets/cas`. `cas_status()` must show as many `stored` as `results` for that folder. A layer in another folder or a bucket is not in the archive.
3.  Pack the code, the metadata, the store and the input files that you may share:

``` sh
tar czf ../results.tar.gz --exclude=.git --exclude=.Renviron --exclude='.env*' --exclude=.rvenv --exclude=renv/library --exclude=_targets/user .
```

4.  Test it as a reader: unpack into an empty folder, run `tar_outdated()` there, read one result.

Look through the list of files (`tar tzf`) before anything leaves the computer: data with restrictions, credentials, paths and names in the metadata.

Readers need the same packages: ship the lock file. They read with:

``` sh
TAR_ASK=false Rscript -e 'print(targets::tar_read(model))'
```

`TAR_ASK=false` is needed for CAS only. Tell readers that reading runs code from the archive's metadata.

## A DOI

Zenodo registers a DOI for each record you publish[^1]: upload the archive as a file, up to 50 GB and 100 files per record[^2]. Its GitHub connection archives the repository at each release[^3]; do not expect the store to be in that archive.

A file of a GitHub release is the simpler place without a DOI: under 2 GiB each[^4]. Creating a release or a record sends data to others: ask first.

## Readers who take results one by one

With `cas_release("owner/name")` in the definition, whoever has the code, the metadata and access to the repository gets results as they are read. For a public repository no account is needed.

- The layer has to be in the definition **before** the results are built. Adding it later rebuilds everything once.
- Run `cas_push()`, then `cas_status()`: every result must be in the release. Then commit the metadata and tag the commit.
- The release has to stay. Do not purge it, and put no limits on it after publication.
- A token-less reader has 60 API requests per hour[^5].
- Reading without a token is not tested against GitHub.

A bucket is no way to publish with `cas_s3()`: it sends signed requests only, and leaves the layer out for a reader without credentials.

## Traps

- **Input files are not in any CAS store** (`repository = "local"`). Put them in the archive, or name where they come from.
- **A definition with `cas_local("~/targets-cas")`** points outside the project. The archive then has metadata and no results.
- **A second computer has only the results that it has read.** Archive on the computer that built, or read every target first.

[^1]: Source: <https://help.zenodo.org/docs/deposit/about-records/> (retrieved 2026-12-26; Zenodo will automatically register a Digital Object Identifier (DOI) for a record once you publish it.).

[^2]: Source: <https://help.zenodo.org/docs/deposit/manage-files/> (retrieved 2026-12-26; You can upload up to a 100 files and a total volume of 50GB (50,000,000,000 bytes).).

[^3]: Source: <https://docs.github.com/en/repositories/archiving-a-github-repository/referencing-and-citing-content> (retrieved 2026-12-26; Zenodo archives your repository and issues a new DOI each time you create a new GitHub release.).

[^4]: Source: <https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases#storage-and-bandwidth-quotas> (retrieved 2026-12-25; Each file included in a release must be under 2 GiB.).

[^5]: Source: <https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api> (retrieved 2026-12-26; The primary rate limit for unauthenticated requests is 60 requests per hour.).
