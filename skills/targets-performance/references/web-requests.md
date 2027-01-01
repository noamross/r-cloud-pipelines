# Web requests: many requests, large files, changing data, failures

**When this matters.** Targets call an API many times, download files, or must notice that data on a server changed. The time is spent waiting, so one process can wait for many answers; more workers are not needed. Keep raw answers as targets and parse them later, so that a change of the parsing fetches nothing. Large parquet files and duckdb: `remote-data.md`.

## Choose

| Case | Use | In {targets} |
|----|----|----|
| many small requests | `httr2::req_perform_parallel()` (`get_all()` below) | one target, or a few branches with a group of requests each |
| a few large files | `fetch_files()` below: `curl::multi_download()` | `format = "file"` |
| an API with a limit | `get_all()` with `per_second`; a loop is enough below about one request per answer time | one-worker controller for that host (`parallelism.md`) |
| data that change slowly | `tarchetypes::tar_download()`; without ETag or Last-Modified `tar_age()` | the download is a target of its own |
| data that change all the time | `tar_cue(mode = "always")` with `httr2::req_cache()` | parsing is the next target: it reruns only for new data |
| a server that often fails | `get_all()`; never `req_retry()` alone with `req_perform_parallel()` | `error = "null"` on branches[^1] |

## Many small requests

**The allowed rate sets the time.** If a service allows fewer requests per second than a loop sends (1 divided by the seconds per answer), a loop of `req_perform()` with `req_throttle()` is as fast, and parallel requests gain nothing. Most public services have such a limit. Here each answer took 100 ms and a loop sent 9 per second: `get_all()` with its default of 10 per second took 19 s, the loop without a limit 22 s, and 10 at once without a limit 2.2 s.

| way | seconds | memory of all processes | requests open at once |
|:---|:---|:---|---:|
| `jsonlite::fromJSON(url) in a loop` | 21 s | 75 MB | 1 |
| `httr2::req_perform() in a loop` | 22 s | 74 MB | 1 |
| `httr2::req_perform_parallel(), 10 at once (default)` | 2.2 s | 74 MB | 11 |
| `httr2::req_perform_parallel(max_active = 50)` | 696 ms | 76 MB | 51 |
| `get_all() of the page, 10 requests per second` | 19 s | 79 MB | 10 |
| `curl::multi_download()` | 4.0 s | 81 MB | 6 |
| `download.file(method = "libcurl") with all addresses` | 3.8 s | 77 MB | 6 |
| `4 mirai workers, 1 request at a time in each` | 5.6 s | 479 MB | 4 |
| `4 mirai workers, 10 at once in each` | 719 ms | 410 MB | 44 |

Source: benchmark results `web/many.csv`, `web/at_once.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms); `web/memory.csv` (Linux aarch64, 4 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). Memory is the proportional set size.

In a pipeline, one target with 50 at once took 1.4 s, 20 branches of 10 requests on 4 crew workers 4.1 s, and one branch per request 9.1 s, with 242 MB, 904 MB and 932 MB of memory. Each target costs time of its own[^2] (`branching.md`).

``` r
# Answers as text, in the order of `urls`: NA for 404 or 410; an error for a failure that lasts
get_all <- function(urls, max_active = 10, per_second = 10, tries = 3) {
  reqs <- lapply(urls, function(u) {
    req <- httr2::req_throttle(httr2::request(u), capacity = per_second, fill_time_s = 1)
    httr2::req_retry(req, max_tries = 1, is_transient = function(resp) FALSE)  # else a lasting 503 or 429 never ends
  })
  out <- vector("list", length(urls)); todo <- seq_along(urls); gone <- integer()
  for (round in seq_len(tries)) {
    out[todo] <- httr2::req_perform_parallel(reqs[todo], on_error = "continue", max_active = max_active, progress = FALSE)
    todo <- todo[!vapply(out[todo], inherits, TRUE, "httr2_response")]; status <- vapply(out[todo], function(e) if (is.null(e$resp)) 0L else httr2::resp_status(e$resp), 0L)
    gone <- c(gone, todo[status %in% c(404, 410)]); asked <- unlist(lapply(out[todo], function(e) if (!is.null(e$resp)) httr2::resp_retry_after(e$resp)))
    refused <- status >= 400 & status < 500 & !status %in% c(404, 408, 410, 429)  # asking again does not help
    todo <- todo[!status %in% c(404, 410)]
    if (!length(todo) || any(refused) || round == tries) break
    Sys.sleep(max(round, asked, na.rm = TRUE)) }
  if (length(todo)) stop(length(todo), " of ", length(urls), " requests failed, for example ", urls[todo[1]], ": ", conditionMessage(out[[todo[1]]]))
  if (length(gone)) warning("nothing at ", length(gone), " of ", length(urls), " addresses, for example ", urls[gone[1]])
  out[gone] <- NA_character_
  vapply(out, function(r) if (inherits(r, "httr2_response")) httr2::resp_body_string(r) else r, "")
}
```

``` r
list(
  tar_target(urls, sprintf("https://example.org/item/%d", 1:200)), tar_target(group, split(urls, ceiling(seq_along(urls) / 50)), iteration = "list"),
  tar_target(answers, get_all(unlist(group)), pattern = map(group)),
  tar_target(found, answers[!is.na(answers)])  # NA: nothing at the address
)
```

**Limits.** httr2 1.3.0 counts time in whole seconds: write `req_throttle(capacity = per_second, fill_time_s = 1)`. With one token each 0.1 seconds, which means 10 requests per second, `req_perform_parallel()` sent 1 and a loop 5 per second (`web/rate.csv`). Within one second the server can see up to twice `per_second`, so give half of a strict limit. Apply `utils::URLencode()` to addresses with spaces or letters such as é. An HTML error page with status 200 passes as an answer: check it where you parse it. **Failures:** 404 and 410 give `NA` with one warning. Other 4xx (not 408, 429) stop at once. 5xx, 429 and broken connections are sent again, then are an error, so that {targets} asks again in the next run. That run repeats every request of the branch: keep groups small. httr2 says not to use `req_perform_parallel()` without `req_throttle()` in front[^3]. Examples: GitHub allows at most 100 requests at once[^4] and advises one at a time[^5]; NCBI E-utilities 3 per second without a key[^6]; Wikimedia asks for at most 3 at once[^7]. The limit is per process: with several workers, divide it or use one worker for the host.

## Large files

The server sent each answer at 2.5 MB per second.

| way | seconds |
|:---|:---|
| `download.file(), one after the other` | 13 s |
| `download.file(method = "libcurl") with all addresses` | 4.4 s |
| `curl::multi_download()` | 4.3 s |
| `curl::multi_download(multiplex = FALSE)` | 2.2 s |
| `httr2::req_perform_parallel(paths = )` | 4.3 s |
| `httr2::req_perform_parallel(paths = ) with req_options(pipewait = 0)` | 2.2 s |
| `6 mirai workers, download.file() in each` | 2.3 s |

Source: benchmark results `web/large.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

The test server speaks HTTP/1.1. There libcurl let the first download of a call finish before it started the others. `multiplex = FALSE` (curl) or `req_options(pipewait = 0)` (httr2) start all at once. This was plain HTTP: with HTTPS the protocol is known only after the connection, so the gain may be absent. Not tested. curl opens at most 6 connections to a host[^8].

**Half files.** The connection broke at 60% of a 20 MB file. "Sent" is what the server sent until the file was complete, with the same call made twice.

| way | server states the length: told by | MB left at the path | MB sent | server states no length: told by |
|:---|:---|---:|---:|:---|
| `download.file()` | error | 12 | 32 | nothing |
| `download.file(method = "libcurl") with all addresses` | only in the value | 12 | 32 | nothing |
| `curl::curl_download()` | error | 0 | 32 | nothing |
| `curl::multi_download()` | only in the value | 12 | 32 | nothing |
| `curl::multi_download(resume = TRUE)` | only in the value | 12 | 20 | nothing |
| `httr2::req_perform(path = )` | error | 12 | 32 | nothing |
| `httr2::req_perform_parallel(paths = )` | error | 12 | 32 | nothing |
| `httr2::req_perform_parallel(paths = , on_error = "continue")` | only in the value | 12 | 32 | nothing |
| `download.file() in a mirai worker` | only in the value | 12 | 32 | nothing |

Source: benchmark results `web/broken.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

- **A server that states no length (no `Content-Length`): every way left the half file and reported success.** Compare the size or a checksum with what the provider publishes.
- `curl::multi_download()` never raises an error[^9], and `success` is `TRUE` for a 404 or 503[^10]: the error page is then in the file.
- A half file stays at the path. A later step that only asks `file.exists()` takes it for the whole file.
- `download.file()` with several addresses returns the codes per file in `attr(, "retvals")` of the result[^11]. Its timeout is 60 seconds for the whole download[^12]: raise `options(timeout =)`.

``` r
# Downloads to temporary names, renames whole files, goes on after a break
fetch_files <- function(urls, paths, sizes = rep(NA, length(urls))) {
  if (!length(urls)) return(character())
  part <- paste0(paths, ".part"); before <- file.size(part)
  # no compression: the place to go on from counts the bytes that the server sends
  res <- curl::multi_download(urls, part, resume = TRUE, multiplex = FALSE, accept_encoding = "identity", progress = FALSE)
  ok <- res$success %in% TRUE & res$status_code %in% c(200, 206) & (is.na(sizes) | file.size(part) %in% sizes)
  # an error page, a wrong size, or no byte more than before: start from the beginning next time
  unlink(part[!ok & (res$status_code >= 400 | res$success %in% TRUE | file.size(part) %in% before)])
  file.rename(part[ok], paths[ok])
  why <- ifelse(is.na(res$error), paste("status", res$status_code), res$error)
  if (!all(ok)) stop(sum(!ok), " of ", length(urls), " downloads failed, for example ", urls[!ok][1], ": ", why[!ok][1])
  paths
}
```

In the pipeline: `tar_target(files, fetch_files(urls, paths), format = "file")`. Resume joins old and new bytes. If the file on the server can change under the same address, check a checksum.

## Data that change

A 2 MB file on the server; `rows` is a target that depends on the download.

| way | first run | unchanged | changed | changed, no ETag | server down |
|:---|:---|:---|:---|:---|:---|
| `plain target` | 1 request, 2.1 MB | 0 requests, no download | **not noticed** | **not noticed** | goes on with old data |
| `tar_cue(mode = "always"), full download` | 1 request, 2.1 MB | 1 request, 2.1 MB | 1 request, 2.1 MB | 1 request, 2.1 MB | stops |
| `format = "url" and a target that downloads` | 2 requests, 2.1 MB | 1 request, no download | 3 requests, 2.1 MB | stops | stops |
| `tarchetypes::tar_download()` | 2 requests, 2.1 MB | 1 request, no download | 3 requests, 2.1 MB | stops | stops |
| `tar_cue(mode = "always") with httr2::req_cache()` | 1 request, 2.1 MB | 1 request, no download | 1 request, 2.1 MB | 1 request, 2.1 MB | stops |
| `the same, req_cache(use_on_error = TRUE)` | 1 request, 2.1 MB | 1 request, no download | 1 request, 2.1 MB | 1 request, 2.1 MB | goes on with old data |
| `tarchetypes::tar_age()` | 1 request, 2.1 MB | 0 requests, no download | **not noticed** | **not noticed** | stops |

Source: benchmark results `web/changes.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms). `tar_age()` noticed the change after its age had passed. In every case where the download ran and brought the same data, `rows` did not run again.

- `format = "url"` and `tar_download()` send a short request first and download only for a new ETag or date[^13]. Without ETag and Last-Modified they stop with an error[^14].
- `req_cache()` asks the server each time and gets a short "not changed" answer[^15]. It needs a server that sends such headers[^16]. With `use_on_error = TRUE` a server that is down goes unnoticed.

``` r
# the server states ETag or Last-Modified
list(tarchetypes::tar_download(raw, urls = "https://example.org/data.csv", paths = "data.csv"), tar_target(rows, read.csv(raw[1])))
```

``` r
# changes all the time; the folder http-cache stays on this computer
get_cached <- function(url) httr2::resp_body_string(httr2::req_perform(httr2::req_cache(httr2::request(url), "http-cache")))
list(tar_target(raw, get_cached("https://example.org/data.csv"), cue = tar_cue(mode = "always")), tar_target(rows, read.csv(text = raw)))
```

``` r
# no ETag or Last-Modified: fetch at most once a day
list(tarchetypes::tar_age(raw, get_all("https://example.org/data.csv"), age = as.difftime(1, units = "days")), tar_target(rows, { stopifnot(!is.na(raw)); read.csv(text = raw) }))
```

## Failures

100 requests; 5 get 503 with `Retry-After: 1`, once or every time. A run that had not ended after 15 seconds was stopped.

| way | fail once: answers kept | fail always: answers kept |
|:---|:---|:---|
| `a loop of req_perform()` | 9 then error | 9 then error |
| `a loop with req_retry(max_tries = 3)` | 100 | 9 then error |
| `req_perform_parallel(), defaults` | 100 | **does not end** |
| `req_perform_parallel(on_error = "continue")` | 100 | **does not end** |
| `req_perform_parallel() with req_retry(max_tries = 3)` | 100 | **does not end** |
| `req_perform_parallel() with req_retry(max_seconds = 5)` | 100 | **does not end** |
| `req_perform_parallel() with req_retry(max_tries = 3, failure_threshold = 3)` | 100 | **does not end** |
| `get_all() of the page, 100 requests per second` | 100 | 0 then error |
| `curl::multi_download()` | 95 | 95 |
| `download.file(method = "libcurl") with all addresses` | 95 | 95 |

Source: benchmark results `web/errors.csv` (Darwin arm64, 12 cores, R 4.6.2; run 2027-01-01; not run on the CI platforms).

- **httr2 1.3.0: `req_perform_parallel()` sends a request that gets 503 again and again, without end.** It did so without `req_retry()`, with the default `on_error = "stop"`, and with `max_tries`, `max_seconds` or `failure_threshold`. Status 429 is handled as 503[^17] (429 itself not tested). The help page says that `max_tries` is ignored[^18]. `req_retry(is_transient = function(resp) FALSE)` stops it.
- `get_all()` keeps nothing when a request fails to the end: the error is the sign for the next run.
- A `curl::multi_download()` or `download.file()` call with several addresses retries nothing. Check the status of each file.
- `req_perform_parallel()` opened 11 requests at once with its default `max_active = 10` for the limit[^19]. Where a limit is strict, set one less.
- Not tested: HTTPS and HTTP/2, real networks, proxies, authentication, status 429, requests that time out, resume after the file on the server changed, `req_perform_iterative()` for pages of results.

[^1]: Source: <https://docs.ropensci.org/targets/reference/tar_target.html> (retrieved 2027-01-01; The errored target continues and returns NULL).

[^2]: Source: <https://books.ropensci.org/targets/performance.html> (retrieved 2027-01-01; Each target incurs overhead).

[^3]: Source: <https://httr2.r-lib.org/reference/req_perform_parallel.html> (retrieved 2027-01-01; Never use it without req_throttle()).

[^4]: Source: <https://docs.github.com/en/rest/using-the-rest-api/rate-limits-for-the-rest-api> (retrieved 2027-01-01; No more than 100 concurrent requests are allowed.).

[^5]: Source: <https://docs.github.com/en/rest/using-the-rest-api/best-practices-for-using-the-rest-api> (retrieved 2027-01-01; you should make requests serially instead of concurrently).

[^6]: Source: <https://ncbiinsights.ncbi.nlm.nih.gov/2017/11/02/new-api-keys-for-the-e-utilities/> (retrieved 2027-01-01; more than three E-utility requests per second).

[^7]: Source: <https://www.mediawiki.org/wiki/Wikimedia_APIs/Rate_limits> (retrieved 2027-01-01; limit the number of concurrent requests to 3 or fewer).

[^8]: Source: <https://github.com/jeroen/curl/blob/master/R/multi.R#L175> (retrieved 2027-01-01; new_pool \<- function(total_con = 100, host_con = 6, max_streams = 10, multiplex = TRUE)).

[^9]: Source: <https://search.r-project.org/CRAN/refmans/curl/html/multi_download.html> (retrieved 2027-01-01; does not error in case any of the individual requests fail).

[^10]: Source: <https://search.r-project.org/CRAN/refmans/curl/html/multi_download.html> (retrieved 2027-01-01; regardless of the HTTP status code).

[^11]: Source: <https://stat.ethz.ch/R-manual/R-devel/library/utils/html/download.file.html> (retrieved 2027-01-01; 0 is returned with attribute).

[^12]: Source: <https://stat.ethz.ch/R-manual/R-devel/library/utils/html/download.file.html> (retrieved 2027-01-01; insufficient for downloads of large files (50MB or more)).

[^13]: Source: <https://docs.ropensci.org/tarchetypes/reference/tar_download.html> (retrieved 2027-01-01; automatically reruns when the remote data changes).

[^14]: Source: <https://docs.ropensci.org/targets/reference/tar_target.html> (retrieved 2027-01-01; needs to have an ETag or a Last-Modified time stamp).

[^15]: Source: <https://httr2.r-lib.org/reference/req_cache.html> (retrieved 2027-01-01; a request will still be sent to the server to check that the cached value is still up-to-date).

[^16]: Source: <https://httr2.r-lib.org/reference/req_cache.html> (retrieved 2027-01-01; caches responses to GET requests that have status code 200).

[^17]: Source: <https://httr2.r-lib.org/reference/req_retry.html> (retrieved 2027-01-01; will retry if the response is a 429).

[^18]: Source: <https://httr2.r-lib.org/reference/req_perform_parallel.html> (retrieved 2027-01-01; it does not respect the max_tries argument to req_retry()).

[^19]: Source: <https://httr2.r-lib.org/reference/req_perform_parallel.html> (retrieved 2027-01-01; max_active = 10).
