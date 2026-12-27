# What does not fit on the pages of the website, at five widths of the window. Render the site first.
# From the root of the repository, needs Chrome and the package chromote, 40 s for all pages:
#   Rscript .agents/shared/scripts/site-layout.R                    all pages
#   Rscript .agents/shared/scripts/site-layout.R faster/index       only these
# "page scrolls", "sticks out": repair them (status 1). "word broken": look at it. Pictures and colours need eyes.
site <- normalizePath("site/_site", mustWork = TRUE)
pages <- commandArgs(trailingOnly = TRUE)
pages <- if (length(pages)) paste0(pages, ".html") else list.files(site, "[.]html$", recursive = TRUE)
moved <- vapply(file.path(site, pages), \(f) any(grepl("http-equiv=\"refresh\"", readLines(f, n = 40, warn = FALSE), fixed = TRUE)), NA)
pages <- pages[!moved & !startsWith(pages, "site_libs")]
js <- r"---(
(() => {
  const main = document.querySelector('main'), root = document.documentElement, out = [], broken = {};
  const edge = main.getBoundingClientRect().right - parseFloat(getComputedStyle(main).paddingRight);
  const heading = e => (e.closest('section')?.querySelector('h1,h2,h3,h4')?.textContent || document.title).trim();
  const boxed = e => { for (; e && e !== document.body; e = e.parentElement) if (getComputedStyle(e).overflowX !== 'visible') return true; };
  if (root.scrollWidth > root.clientWidth + 1) out.push(['page scrolls', root.scrollWidth - root.clientWidth + ' px']);
  for (const e of main.querySelectorAll('table, img, svg, pre, p, li')) {
    const over = Math.round(e.getBoundingClientRect().right - edge);
    if (over > 2 && !boxed(e)) out.push(['sticks out', `${over} px, ${e.tagName.toLowerCase()} under "${heading(e)}"`]);
  }
  const walker = document.createTreeWalker(main, NodeFilter.SHOW_TEXT);
  for (let n; (n = walker.nextNode());) {
    if (n.parentElement.closest('pre, code, script, .visually-hidden')) continue;
    for (const m of n.textContent.matchAll(/[A-Za-z]{3,}/g)) {
      const r = document.createRange(); r.setStart(n, m.index); r.setEnd(n, m.index + m[0].length);
      if (new Set([...r.getClientRects()].filter(q => q.width > 0).map(q => Math.round(q.top))).size > 1) (broken[heading(n.parentElement)] ||= []).push(m[0]);
    }
  }
  for (const [h, words] of Object.entries(broken)) out.push(['word broken', `${[...new Set(words)].join(', ')} under "${h}"`]);
  return JSON.stringify(out);
})()
)---"
b <- chromote::ChromoteSession$new()
found <- NULL
for (width in c(390, 768, 1024, 1280, 1512)) for (page in pages) {
  b$Emulation$setDeviceMetricsOverride(width = width, height = 900, deviceScaleFactor = 1, mobile = FALSE)
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", site, "/", page), wait_ = FALSE)
  b$wait_for(loaded)
  Sys.sleep(if (any(grepl("mermaid.min.js|datatables", readLines(file.path(site, page), warn = FALSE)))) 1.5 else 0.1)
  x <- jsonlite::fromJSON(b$Runtime$evaluate(js)$result$value)
  if (length(x)) found <- rbind(found, data.frame(what = x[, 1], page, width, where = x[, 2]))
}
invisible(b$close())
if (length(found)) {
  found <- aggregate(width ~ what + page + where, found, \(w) paste(sort(w), collapse = " "))
  cat(sprintf("%s: %s, %s, at %s\n", found$what, found$page, found$where, found$width), sep = "")
}
cat(length(pages), "pages at 5 widths,", NROW(found), "findings\n")
quit(status = as.integer(any(found$what != "word broken")))
