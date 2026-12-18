# Check links in the rendered book (docs/).
# 1. Every local href/src resolves to a file in docs/, and anchors on .html targets exist.
# 2. Every link to the blog resolves in the blog's local render (../mlr-blog/docs/), anchors included.
# Usage: Rscript tools/check_links.R   (from the book's root, after quarto render)

blog_url = "https://institute-and-faculty-of-actuaries.github.io/mlr-blog/"
blog_docs = "../mlr-blog/docs"

ids = new.env()
Ids = function(p) {
  if (is.null(ids[[p]])) {
    x = paste(readLines(p, warn = FALSE), collapse = "\n")
    ids[[p]] = unique(regmatches(x, gregexpr("(?<=id=\")[^\"]+", x, perl = TRUE))[[1]])
  }
  ids[[p]]
}
Unescape = function(x) gsub("&amp;", "&", x, fixed = TRUE)

pages = list.files("docs", "\\.html$", recursive = TRUE, full.names = TRUE)
pages = pages[!grepl("site_libs", pages)]
bad = character(0)
for (p in pages) {
  x = paste(readLines(p, warn = FALSE), collapse = "\n")
  links = regmatches(x, gregexpr("(?:href|src)=\"[^\"]+\"", x, perl = TRUE))[[1]]
  links = unique(Unescape(sub("\"$", "", sub("^(href|src)=\"", "", links))))
  local = links[!grepl("^(https?:|mailto:|data:|javascript:|#$)", links)]
  blog = links[startsWith(links, blog_url)]
  for (l in local) {
    target = sub("[?#].*$", "", l); a = if (grepl("#", l)) sub("^[^#]*#", "", l) else ""
    tf = if (target == "") p else file.path(dirname(p), utils::URLdecode(target))
    if (!file.exists(tf)) { bad = c(bad, paste("NO FILE  ", p, "->", l)); next }
    if (a != "" && grepl("\\.html$", tf) && !(utils::URLdecode(a) %in% Ids(tf))) bad = c(bad, paste("NO ANCHOR", p, "->", l))
  }
  for (l in blog) {
    path = utils::URLdecode(sub("[?#].*$", "", substring(l, nchar(blog_url) + 1)))
    a = if (grepl("#", l)) sub("^[^#]*#", "", l) else ""
    cand = file.path(blog_docs, c(path, paste0(path, ".html"), file.path(path, "index.html")))
    cand = cand[file.exists(cand) & !dir.exists(cand)]
    if (!length(cand)) { bad = c(bad, paste("BLOG MISSING", p, "->", l)); next }
    if (a != "" && grepl("\\.html$", cand[1]) && !(utils::URLdecode(a) %in% Ids(cand[1]))) bad = c(bad, paste("BLOG ANCHOR ", p, "->", l))
  }
}
writeLines(if (length(bad)) bad else "all local and blog links resolve")
