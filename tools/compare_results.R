# Compare each chapter's computed output with its blog post's stored output.
# Printed output is compared block by block (ignoring chunk numbers, timestamps, htmlwidget ids and
# session information); figures byte for byte, paired in chunk order.
# Usage: Rscript tools/compare_results.R   (from the book's root, after quarto render)
# Only chapters with live code have a _freeze/ entry, and each of those comes from a single post.

blog_dir = "../mlr-blog"
chapter_map = data.table::fread(text = paste(grep("^post/", readLines("tools/convert_post.R"), value = TRUE), collapse = "\n"),
                                header = FALSE, col.names = c("post", "file", "anchor"), fill = TRUE)

Blocks = function(f) {
  m = jsonlite::fromJSON(f)$result$markdown
  x = strsplit(m, "\n")[[1]]
  st = grep("^::: \\{\\.cell-output", x)
  out = character(0)
  for (s in st) {
    e = s + which(x[(s + 1):length(x)] == ":::")[1]
    b = paste(x[(s + 1):(e - 1)], collapse = "\n")
    b = gsub("[A-Za-z0-9_.-]+_files/figure-html/", "FIG/", b)
    b = gsub("htmlwidget-[0-9a-f]+", "htmlwidget-ID", b)
    b = gsub("unnamed-chunk-[0-9]+", "chunk", b)
    b = gsub("\n(Date|Time):[^\n]*", "", b)
    b = gsub("Time difference of [0-9.]+ [a-z]+", "Time difference", b)
    if (grepl("R version|sessionInfo|Running under", b)) next
    out = c(out, b)
  }
  out
}
# pair figures in chunk order, since a removed chunk shifts the numbers
Figs = function(d) { f = list.files(d); n = as.numeric(sub("^.*chunk-([0-9]+)-([0-9]+)\\..*$", "\\1.\\2", f)); file.path(d, f[order(n)]) }

for (i in seq_len(nrow(chapter_map))) {
  book = sub("\\.qmd$", "", chapter_map$file[i]); post = chapter_map$post[i]
  bf = file.path("_freeze", book, "execute-results/html.json")
  gf = file.path(blog_dir, "_freeze", post, "index/execute-results/html.json")
  if (!file.exists(bf)) next
  if (!file.exists(gf)) { cat(book, ": no blog output to compare with\n"); next }
  b = Blocks(bf); g = Blocks(gf)
  cat(book, ": output blocks book", length(b), "blog", length(g), "identical:", identical(b, g), "\n")
  if (!identical(b, g)) {
    n = min(length(b), length(g)); d = which(b[seq_len(n)] != g[seq_len(n)])
    for (j in head(d, 3)) cat("  --- block", j, "\n  BOOK:", substr(b[j], 1, 300), "\n  BLOG:", substr(g[j], 1, 300), "\n")
  }
  fb = Figs(file.path("docs", paste0(book, "_files/figure-html")))
  fg = Figs(file.path(blog_dir, "docs", post, "index_files/figure-html"))
  if (length(fb) + length(fg) == 0) next
  same = vapply(seq_along(fb), function(j) j <= length(fg) && unname(tools::md5sum(fb[j]) == tools::md5sum(fg[j])), TRUE)
  cat("  figures: book", length(fb), "blog", length(fg), "byte-identical", sum(same),
      if (any(!same)) paste("differ:", paste(basename(fb[!same]), collapse = " ")), "\n")
}
