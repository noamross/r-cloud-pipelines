# The server of the web benchmarks: a webfakes app in a process of its own, on this computer.
# Source from bench/ after _common.R: source("web/_web.R")
Sys.setenv(no_proxy = "127.0.0.1,localhost") # a proxy cannot reach this computer

web_app <- function() {
  app <- webfakes::new_app()
  s <- app$locals
  s$requests <- 0; s$bytes <- 0; s$now <- 0; s$most <- 0; s$seen <- new.env()
  s$version <- 1; s$validators <- TRUE; s$files <- new.env()

  # Control: these requests are not counted
  app$get("/stats", function(req, res) res$send_json(list(requests = s$requests, bytes = s$bytes, most = s$most, version = s$version), auto_unbox = TRUE))
  app$get("/reset", function(req, res) { s$requests <- 0; s$bytes <- 0; s$most <- 0; s$seen <- new.env(); res$send("ok") })
  app$get("/set", function(req, res) {
    if (!is.null(req$query$version)) s$version <- as.numeric(req$query$version)
    if (!is.null(req$query$validators)) s$validators <- req$query$validators == "1"
    res$send("ok")
  })

  # A small answer after `wait` seconds. Every 20th item from number 10 fails: once, or always.
  app$get("/item/:i", function(req, res) {
    i <- as.integer(req$params$i)
    if (is.null(res$locals$waited)) {
      s$requests <- s$requests + 1; s$now <- s$now + 1; s$most <- max(s$most, s$now)
      res$locals$waited <- TRUE
      wait <- as.numeric(if (is.null(req$query$wait)) 0 else req$query$wait)
      if (wait > 0) return(res$delay(wait))
    }
    s$now <- s$now - 1
    fail <- if (is.null(req$query$fail)) "no" else req$query$fail
    if (fail != "no" && i %% 20 == 10) {
      key <- paste0("item", i)
      if (fail == "always" || is.null(s$seen[[key]])) {
        s$seen[[key]] <- TRUE
        return(res$set_status(503)$set_header("Retry-After", "1")$send("busy"))
      }
    }
    res$send_json(list(id = i, value = 2 * i), auto_unbox = TRUE)
  })

  # `mb` megabytes of fixed bytes, with "Range". With cut=0.6 the first request for a `key` states the full length,
  # sends 60% and closes the connection (the server must run without keep-alive).
  # With `rate` the answer comes in ten pieces at `rate` MB per second, chunked, as if each connection had that speed.
  # (The throttle of webfakes holds up all connections together.)
  app$get("/file/:key", function(req, res) {
    mb <- as.numeric(req$query$mb); id <- paste0("f", mb)
    if (is.null(s$files[[id]])) { set.seed(mb); s$files[[id]] <- as.raw(sample(0:255, mb * 1e6, replace = TRUE)) }
    if (!is.null(req$query$rate)) {
      k <- if (is.null(res$locals$k)) { s$requests <- s$requests + 1; 0 } else res$locals$k
      if (k == 10) return(invisible()) # ends the chunked answer
      size <- length(s$files[[id]]) / 10
      res$send_chunk(s$files[[id]][(k * size + 1):((k + 1) * size)])
      res$locals$k <- k + 1
      return(res$delay(size / 1e6 / as.numeric(req$query$rate)))
    }
    body <- s$files[[id]]; size <- length(body); from <- 0
    s$requests <- s$requests + 1
    range <- req$get_header("Range")
    if (!is.null(range)) {
      from <- as.numeric(sub("bytes=([0-9]+)-.*", "\\1", range))
      if (from >= size) return(res$set_status(416)$set_header("Content-Range", paste0("bytes */", size))$send("range not satisfiable"))
      res$set_status(206)$set_header("Content-Range", sprintf("bytes %.0f-%.0f/%.0f", from, size - 1, size))
      body <- body[(from + 1):size]
    }
    res$set_header("Content-Type", "application/octet-stream")
    if (!is.null(req$query$cut) && is.null(s$seen[[req$params$key]])) {
      s$seen[[req$params$key]] <- TRUE
      res$set_header("Content-Length", format(length(body), scientific = FALSE))
      body <- body[seq_len(as.numeric(req$query$cut) * length(body))]
    }
    s$bytes <- s$bytes + length(body)
    res$send(body)
  })

  # A CSV file of about 2 MB that has a version. With validators it states ETag and Last-Modified and answers 304.
  app$all("/data.csv", function(req, res) {
    s$requests <- s$requests + 1
    res$set_header("Content-Type", "text/csv")
    if (s$validators) {
      etag <- sprintf("\"v%d\"", s$version)
      res$set_header("ETag", etag)$set_header("Last-Modified", format(as.POSIXct("2000-01-01", tz = "UTC") + 86400 * s$version, "%a, %d %b %Y %H:%M:%S GMT"))
      if (identical(req$get_header("If-None-Match"), etag)) return(res$set_status(304)$send(""))
    }
    body <- paste0("version,row\n", paste0(s$version, ",", seq_len(250000), collapse = "\n"), "\n")
    if (req$method != "head") s$bytes <- s$bytes + nchar(body)
    res$send(body)
  })
  app
}

# Starts the app. Enough threads that the server is not the limit.
web_server <- function(keep_alive = TRUE) {
  p <- webfakes::new_app_process(web_app(), process_timeout = 30000,
    opts = webfakes::server_opts(remote = TRUE, num_threads = 200, enable_keep_alive = keep_alive, access_log_file = FALSE))
  url <- sub("/$", "", p$url("/"))
  ask <- function(path) rawToChar(curl::curl_fetch_memory(paste0(url, path))$content)
  list(url = url, stats = \() jsonlite::fromJSON(ask("/stats")), reset = \() invisible(ask("/reset")),
    set = \(query) invisible(ask(paste0("/set?", query))), stop = \() p$stop())
}

# Web benchmarks need these; a script stops with a message without them.
web_needs <- function(pkgs) {
  missing <- pkgs[!vapply(pkgs, requireNamespace, NA, quietly = TRUE)]
  if (length(missing)) { message("skipping: not installed: ", toString(missing)); quit(save = "no", status = 0) }
}

# A server that states no length: it sends the first `share` of `mb` megabytes and closes the connection, as when a
# connection breaks behind a server that streams. Each request gets the same answer. Returns the port and the process.
no_length_server <- function(mb, share = 0.6) {
  port <- 0
  for (try in sample(20000:40000, 20)) {
    s <- tryCatch(serverSocket(try), error = \(e) NULL, warning = \(w) NULL)
    if (!is.null(s)) { close(s); port <- try; break }
  }
  p <- callr::r_bg(function(port, n) {
    server <- serverSocket(port)
    body <- as.raw(rep_len(1:255, n))
    repeat {
      con <- socketAccept(server, blocking = TRUE, open = "a+b", timeout = 600)
      try({
        while (length(line <- readLines(con, 1)) && nzchar(line)) NULL
        writeBin(charToRaw("HTTP/1.1 200 OK\r\nContent-Type: application/octet-stream\r\nConnection: close\r\n\r\n"), con)
        writeBin(body, con)
      })
      close(con)
    }
  }, list(port, share * mb * 1e6))
  Sys.sleep(1)
  stopifnot(p$is_alive())
  list(url = sprintf("http://127.0.0.1:%d/file", port), stop = \() p$kill())
}

# A function of the page for agents, as readers copy it
page_function <- function(name) {
  b <- new.env(); sys.source("tests/_blocks.R", b)
  e <- new.env(parent = globalenv()); eval(parse(text = b$block("web-requests", paste(name, "<- function"))), e)
  e[[name]]
}
