# Regenerates the printable PDFs of the documentation from the Markdown files.
# Requires R (commonmark) and Node with Playwright + Chromium.
# Run from the repository root: Rscript docs/build-pdfs.R
docs <- c("installation-fr", "installation-en", "user-guide-fr", "user-guide-en")
css <- "
@page{size:A4;margin:18mm 16mm}
body{font-family:'Helvetica Neue',Arial,sans-serif;font-size:10.5pt;line-height:1.55;color:#1f2d3d}
h1{color:#00284b;font-size:21pt;margin:0 0 10pt}h2{color:#00284b;font-size:14.5pt;margin:20pt 0 6pt;border-bottom:1px solid #dce4ec;padding-bottom:3pt}
h3{color:#00284b;font-size:12pt;margin:14pt 0 4pt}
code{background:#eef3f8;padding:1px 4px;border-radius:3px;font-size:9.5pt}
pre{background:#f5f8fb;border:1px solid #dce4ec;border-radius:6px;padding:8pt 10pt;page-break-inside:avoid}pre code{background:none;padding:0}
table{border-collapse:collapse;width:100%;margin:6pt 0 12pt;font-size:9pt}th,td{border:1px solid #dce4ec;padding:4pt 6pt;vertical-align:top;text-align:left}th{background:#eef3f8}
tr{page-break-inside:avoid}blockquote{border-left:4px solid #00284b;margin:8pt 0;padding:4pt 12pt;background:#f5f8fb}a{color:#00284b}"
out <- tempfile("curver-docs-"); dir.create(out)
jobs <- character()
for (doc in docs) {
  md <- paste(readLines(file.path("docs", paste0(doc, ".md")), encoding = "UTF-8"), collapse = "\n")
  title <- sub("^# ", "", strsplit(md, "\n")[[1]][1])
  html <- paste0("<!doctype html><html><head><meta charset='utf-8'><title>", title, "</title><style>", css,
    "</style></head><body>", commonmark::markdown_html(md, extensions = TRUE), "</body></html>")
  file <- file.path(out, paste0(doc, ".html")); writeLines(html, file, useBytes = TRUE)
  jobs <- c(jobs, sprintf("['%s','%s']", file, normalizePath(file.path("docs", paste0(doc, ".pdf")), mustWork = FALSE)))
}
js <- file.path(out, "print.cjs")
writeLines(c("const {chromium}=require('playwright');",
  sprintf("const jobs=[%s];", paste(jobs, collapse = ",")),
  "(async()=>{const b=await chromium.launch({args:['--no-sandbox']});const p=await b.newPage();",
  "for(const [src,dst] of jobs){await p.goto('file://'+src);await p.pdf({path:dst,format:'A4',printBackground:true});console.log(dst);}",
  "await b.close();})().catch(e=>{console.error(e);process.exit(1)});"), js)
stopifnot(system2("node", js, env = paste0("NODE_PATH=", system("npm root -g", intern = TRUE))) == 0)
