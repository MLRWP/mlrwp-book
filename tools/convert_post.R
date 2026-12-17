# Convert MLRWP blog posts (../mlr-blog) into book chapters.
# Source this file, then call ConvertPost() or ConvertNotebook(). See CLAUDE.md.
# The output still needs a manual pass: merged chapters, links to the book itself, data paths in code.

blog_dir = "../mlr-blog"
blog_branch = "smd-gru"
blog_url = "https://institute-and-faculty-of-actuaries.github.io/mlr-blog/"

# blog post -> book chapter file and anchor (anchor "" means the chapter itself)
chapter_map = data.table::fread(text = "
post,file,anchor
post/foundations/intro-to-foundations-blog,Foundations/01_getting_started.qmd,
post/foundations/2025-02-python,Foundations/01_getting_started.qmd,#sec-python
post/foundations/intro-to-r,Foundations/02_intro_to_r.qmd,
post/foundations/topten-r-packages,Foundations/03_top_ten_r_packages.qmd,
post/foundations/tidyverse,Foundations/04_a_tidyverse.qmd,
post/foundations/datatable,Foundations/04_b_datatable.qmd,
post/foundations/r-glms,Foundations/05_a_glms_r.qmd,
post/foundations/python-glms,Foundations/05_b_glms_python.qmd,
post/foundations/lasso,Foundations/06_lasso.qmd,
post/foundations/mlr3example,Foundations/07_mlr3example.qmd,
post/foundations/scikitexample,Foundations/scikit_example.qmd,
post/foundations/intro-glm-gam-xgboost,Foundations/08_intro_glm_gam_xgboost.qmd,
post/foundations/ml-journey,Foundations/ml_journey.qmd,
post/data/simulationmachine,Data/simulationmachine.qmd,
post/data/synthetic,Data/splice.qmd,#sec-synthetic
post/data/splice,Data/splice.qmd,
post/literature-review/intro,Literature/literature.qmd,
post/literature-review/baudry-part1,Literature/baudry.qmd,#sec-baudry-part1
post/literature-review/baudry-part2,Literature/baudry.qmd,#sec-baudry-part2
post/literature-review/baudry-part3,Literature/baudry.qmd,#sec-baudry-part3
post/literature-review/nn-cas2020,Literature/history_nn_papers.qmd,
post/literature-review/nn-al-mudafer,Literature/al_mudafer.qmd,
post/research/giro-2021-questions,Research/giro-2021-questions.qmd,
post/research/giro-2021-diagnostics,Research/giro-2021-questions.qmd,#sec-giro-2021-diagnostics
post/research/20240811-model-error,Research/model_error.qmd,
post/research/chain_ladder_to_individual_mdn,Research/chainladder_to_individual_mdn.ipynb,
post/research/icnn-2024-02-covering,NeuralNetworks/nn_framework.qmd,
post/research/icnn-2026-02-nnframework,NeuralNetworks/nn_framework.qmd,
post/research/icnn-2024-01-explainer,NeuralNetworks/nn_explainer.ipynb,
post/research/icnn-2024-03-diagnostics,NeuralNetworks/nn_diagnostics.ipynb,
post/research/icnn-2026-02-diagnostics-update,NeuralNetworks/nn_diagnostics.ipynb,
post/research/icnn-2024-04-hyperparameters,NeuralNetworks/nn_hyperparameters.ipynb,
post/research/icnn-2026-02-datastructures,NeuralNetworks/nn_data_structures.ipynb,
post/research/20261115-gbm-vs-nn,NeuralNetworks/nn_vs_gbm.qmd,
post/practical-considerations/pc-considerations-p1,Practical/time_resource.qmd,
post/practical-considerations/20250525-nfumutual,Practical/nfu_mutual.qmd,
post/survey/uk,Survey/surveys2020.qmd,
post/survey/canada,Survey/surveys2020.qmd,
post/survey/italy,Survey/surveyitaly.qmd,
")

BlogShow = function(path) {
  system2("git", c("-C", blog_dir, "show", shQuote(paste0(blog_branch, ":", path))), stdout = TRUE)
}

BlogCommit = function() {
  system2("git", c("-C", blog_dir, "rev-parse", "--short", blog_branch), stdout = TRUE)
}

# files bigger than this are linked on the blog rather than copied into the book
large_file = 5e6

BlogSize = function(path) {
  s = suppressWarnings(system2("git", c("-C", blog_dir, "cat-file", "-s", shQuote(paste0(blog_branch, ":", path))), stdout = TRUE, stderr = FALSE))
  if (length(s) == 0) 0 else as.numeric(s)
}

# the blog's real path for `path`, matching case-insensitively (posts sometimes get the case wrong)
BlogPath = function(path) {
  files = system2("git", c("-C", blog_dir, "ls-tree", "-r", "--name-only", blog_branch, shQuote(paste0(dirname(path), "/"))), stdout = TRUE)
  hit = files[tolower(files) == tolower(path)]
  if (length(hit) == 1) hit else path
}

# resolve a relative path against a directory, both relative to the blog root
ResolvePath = function(dir, target) {
  parts = c(strsplit(dir, "/")[[1]], strsplit(target, "/")[[1]])
  out = character(0)
  for (p in parts) {
    if (p == "" || p == ".") next
    if (p == "..") out = head(out, -1) else out = c(out, p)
  }
  paste(out, collapse = "/")
}

# relative path from the folder of book file `from` to book file `to`
RelativeTo = function(from, to) {
  a = strsplit(dirname(from), "/")[[1]]
  b = strsplit(to, "/")[[1]]
  if (identical(a, ".")) a = character(0)
  n = 0
  while (n < length(a) && n < length(b) - 1 && a[n + 1] == b[n + 1]) n = n + 1
  paste(c(rep("..", length(a) - n), b[(n + 1):length(b)]), collapse = "/")
}

# Rewrite one link target. Returns the new target and records files to copy in `env`.
RewriteTarget = function(target, post, out_file, env) {
  if (grepl("^(https?:|mailto:|#)", target)) {
    if (grepl("mlrwp\\.github\\.io/mlrwp-book", target)) env$flags = c(env$flags, paste("link to the book:", target))
    return(target)
  }
  anchor = ""
  if (grepl("#", target)) {
    anchor = sub("^[^#]*", "", target)
    target = sub("#.*$", "", target)
  }
  path = ResolvePath(post, utils::URLdecode(target))
  part_dir = dirname(out_file)
  slug = basename(post)
  # another post
  key = sub("/$", "", sub("/index\\.(qmd|html)$", "", path))
  hit = chapter_map[post == key]
  if (nrow(hit) == 1) {
    a = if (anchor != "") anchor else hit$anchor
    if (hit$file == out_file) return(if (a == "") "#" else a)
    return(paste0(RelativeTo(out_file, hit$file), a))
  }
  is_file = grepl("\\.[A-Za-z0-9]+$", path)
  # large files stay on the blog
  if (is_file && (startsWith(path, "post/") || startsWith(path, "documents/")) && BlogSize(path) > large_file) {
    env$flags = c(env$flags, paste("large file, linked on the blog:", path))
    return(paste0(blog_url, utils::URLencode(path), anchor))
  }
  # a file in this post's folder
  if (startsWith(path, paste0(post, "/")) && is_file) {
    file = basename(path)
    if (grepl("\\.(png|jpe?g|gif|svg)$", file, ignore.case = TRUE)) {
      dest = file.path(part_dir, "Images", slug, file)
      env$copies[[dest]] = path
      return(paste0(utils::URLencode(file.path("Images", slug, file)), anchor))
    }
    dest_name = if (startsWith(file, "_")) file else paste0("_", file)
    env$copies[[file.path(part_dir, dest_name)]] = path
    env$resources = unique(c(env$resources, dest_name))
    return(paste0(utils::URLencode(dest_name), anchor))
  }
  # a file in another post's folder, where that post is a chapter: copy it next to that chapter
  owner = chapter_map[post == sub("/[^/]+$", "", path)]
  if (nrow(owner) == 1 && is_file) {
    file = basename(path)
    dest_name = if (startsWith(file, "_")) file else paste0("_", file)
    dest = file.path(dirname(owner$file), dest_name)
    env$copies[[dest]] = path
    rel = RelativeTo(out_file, dest)
    env$resources = unique(c(env$resources, rel))
    return(paste0(utils::URLencode(rel), anchor))
  }
  # blog documents: copy pdf, csv and zip; link html notebooks on the blog
  if (startsWith(path, "documents/") && !grepl("\\.html$", path)) {
    dest_name = paste0("_", basename(path))
    env$copies[[file.path(part_dir, dest_name)]] = path
    env$resources = unique(c(env$resources, dest_name))
    return(paste0(utils::URLencode(dest_name), anchor))
  }
  # anything else stays on the blog
  if (startsWith(path, "post/")) env$flags = c(env$flags, paste("post not in the book, linked on the blog:", path))
  # source files are served as html on the blog: x/index.qmd -> x/, x.qmd -> x.html
  path = sub("(^|/)index\\.(qmd|ipynb)$", "\\1", path)
  path = sub("\\.(qmd|ipynb)$", ".html", path)
  paste0(blog_url, utils::URLencode(path), if (grepl("\\.[a-z]+$", path) || path == "" || grepl("/$", path)) "" else "/", anchor)
}

RewriteLinks = function(x, post, out_file, env) {
  # markdown link targets that contain spaces (no title): encode the spaces first
  pat0 = "\\]\\(([^)\"]* [^)\"]*\\.[A-Za-z0-9]+)\\)"
  m0 = gregexpr(pat0, x, perl = TRUE)
  regmatches(x, m0) = lapply(regmatches(x, m0), function(ms) gsub(" ", "%20", ms))
  # markdown links and images: ](target) or ](target "title") or ](target){attr}
  pat = "(\\]\\()([^) \"]+)"
  m = gregexpr(pat, x, perl = TRUE)
  regmatches(x, m) = lapply(regmatches(x, m), function(ms) {
    vapply(ms, function(s) {
      t = sub("^\\]\\(", "", s)
      paste0("](", RewriteTarget(t, post, out_file, env))
    }, "")
  })
  # html src= and href=
  pat2 = "((?:src|href)=\")([^\"]+)"
  m2 = gregexpr(pat2, x, perl = TRUE)
  regmatches(x, m2) = lapply(regmatches(x, m2), function(ms) {
    vapply(ms, function(s) {
      pre = sub("\"(.*)$", "\"", s)
      t = sub("^[^\"]*\"", "", s)
      paste0(pre, RewriteTarget(t, post, out_file, env))
    }, "")
  })
  # downloadthis shortcode: {{< downloadthis file ...>}} with the file in the post's folder
  pat3 = "(\\{\\{< downloadthis )([^ >]+)"
  m3 = gregexpr(pat3, x, perl = TRUE)
  regmatches(x, m3) = lapply(regmatches(x, m3), function(ms) {
    vapply(ms, function(s) {
      file = sub("^.*downloadthis ", "", s)
      dest_name = if (startsWith(file, "_")) file else paste0("_", file)
      env$copies[[file.path(dirname(out_file), dest_name)]] = paste0(post, "/", file)
      paste0("{{< downloadthis ", dest_name)
    }, "")
  })
  # code that reads the blog's documents folder: "../../../documents/csv/x.csv" -> "_x.csv"
  pat4 = "\"\\.\\./\\.\\./\\.\\./documents/[a-z]+/[^\"]+\""
  m4 = gregexpr(pat4, x, perl = TRUE)
  regmatches(x, m4) = lapply(regmatches(x, m4), function(ms) {
    vapply(ms, function(s) {
      path = ResolvePath(post, gsub("\"", "", s))
      dest_name = paste0("_", basename(path))
      env$copies[[file.path(dirname(out_file), dest_name)]] = path
      paste0("\"", dest_name, "\"")
    }, "")
  })
  x
}

# yaml resources are copied with a leading _ so Quarto does not render them
AddYamlResources = function(res, post, out_file, env) {
  for (r in res) {
    if (BlogSize(paste0(post, "/", r)) > large_file) {
      env$flags = c(env$flags, paste("large resource not copied:", r))
      next
    }
    dest_name = if (startsWith(r, "_")) r else paste0("_", r)
    env$copies[[file.path(dirname(out_file), dest_name)]] = paste0(post, "/", r)
    env$resources = unique(c(env$resources, dest_name))
  }
}

SplitYaml = function(lines) {
  d = which(lines == "---")
  list(yaml = yaml::yaml.load(paste(lines[(d[1] + 1):(d[2] - 1)], collapse = "\n")),
       body = lines[-(1:d[2])])
}

AuthorNames = function(y) {
  a = y$author
  n = vapply(a, function(z) if (is.list(z)) z$name else z, "")
  if (length(n) == 1) n else paste(paste(head(n, -1), collapse = ", "), "and", tail(n, 1))
}

LongDate = function(d) {
  d = as.Date(substr(as.character(d), 1, 10))
  paste(as.integer(format(d, "%d")), format(d, "%B %Y"))
}

Attribution = function(post, y) {
  sprintf("*This [article](%s%s/) was written by %s and originally published on %s.*",
          blog_url, post, AuthorNames(y), LongDate(y$date))
}

# drop the old commented-out renv chunk that every R post starts with
DropRenvChunk = function(body) {
  i = grep("^# renv::use", body)
  if (length(i) == 0) return(body)
  start = max(grep("^```\\{r", body[1:i]))
  end = i + min(grep("^```\\s*$", body[i:length(body)])) - 1
  body = body[-(start:end)]
  while (length(body) > 0 && body[1] == "") body = body[-1]
  body
}

# the chapter title is the only level-1 heading: demote all headings if the post uses level 1
ShiftHeadings = function(body) {
  fence = cumsum(grepl("^```", body)) %% 2 == 1
  h = !fence & grepl("^#+ ", body)
  if (any(h & grepl("^# ", body))) body[h] = paste0("#", body[h])
  body
}

CopyFiles = function(env) {
  for (dest in names(env$copies)) {
    dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
    src = BlogPath(env$copies[[dest]])
    if (src != env$copies[[dest]]) cat("  case differs on the blog:", env$copies[[dest]], "->", src, "\n")
    status = system2("git", c("-C", blog_dir, "show", shQuote(paste0(blog_branch, ":", src))), stdout = dest)
    if (!identical(status, 0L) || file.size(dest) == 0) stop("could not copy ", src)
  }
}

Report = function(out_file, env) {
  cat(out_file, "\n")
  if (length(env$copies)) cat("  copied:", paste(names(env$copies), collapse = "\n          "), "\n")
  if (length(env$flags)) cat("  check:", paste(unique(env$flags), collapse = "\n         "), "\n")
}

# Convert a .qmd post. Returns the converted body invisibly (heading and attribution included).
ConvertPost = function(post, out_file, sec_id, title = NULL, write = TRUE) {
  s = SplitYaml(BlogShow(paste0(post, "/index.qmd")))
  env = new.env()
  env$copies = list(); env$resources = character(0); env$flags = character(0)
  AddYamlResources(s$yaml$resources, post, out_file, env)
  body = DropRenvChunk(s$body)
  # the blog's listing image is not part of the text
  body = body[!grepl("^!\\[\\]\\((\\./)?featured\\.[a-z]+\\)\\s*$", body)]
  body = RewriteLinks(ShiftHeadings(body), post, out_file, env)
  if (is.null(title)) title = s$yaml$title
  head_lines = c(sprintf("# %s {#%s}", title, sec_id), "", Attribution(post, s$yaml), "")
  yaml_lines = if (length(env$resources)) c("---", "resources:", paste0("  - ", env$resources), "---", "") else character(0)
  out = c(yaml_lines, head_lines, body)
  if (write) {
    CopyFiles(env)
    writeLines(out, out_file)
    Report(out_file, env)
  }
  invisible(list(lines = out, env = env, yaml = s$yaml, body = body))
}

# Convert an index.ipynb post. Markdown cells get links rewritten; outputs are kept.
ConvertNotebook = function(post, out_file, sec_id, title = NULL) {
  txt = paste(BlogShow(paste0(post, "/index.ipynb")), collapse = "\n")
  nb = jsonlite::fromJSON(txt, simplifyVector = FALSE)
  env = new.env()
  env$copies = list(); env$resources = character(0); env$flags = character(0)
  y = NULL
  for (i in seq_along(nb$cells)) {
    cell = nb$cells[[i]]
    src = unlist(cell$source)
    if (i == 1 && cell$cell_type == "raw") {
      y = SplitYaml(strsplit(paste(src, collapse = ""), "\n")[[1]])$yaml
      next
    }
    # prose is in markdown cells, and in raw cells with no format (Quarto passes those through as markdown)
    if (!(cell$cell_type %in% c("markdown", "raw")) || length(src) == 0) next
    # source lines keep their trailing newlines
    nb$cells[[i]]$source = as.list(RewriteLinks(src, post, out_file, env))
  }
  AddYamlResources(y$resources, post, out_file, env)
  # demote headings if the notebook uses level 1, as ShiftHeadings does for .qmd posts
  md = which(vapply(nb$cells, function(z) z$cell_type %in% c("markdown", "raw"), TRUE))
  if (nb$cells[[1]]$cell_type == "raw") md = setdiff(md, 1)
  Heads = function(src) { fence = cumsum(grepl("^```", src)) %% 2 == 1; !fence & grepl("^#+ ", src) }
  if (any(vapply(md, function(i) { s = unlist(nb$cells[[i]]$source); any(Heads(s) & grepl("^# ", s)) }, TRUE))) {
    for (i in md) {
      s = unlist(nb$cells[[i]]$source)
      if (length(s) == 0) next
      h = Heads(s)
      s[h] = paste0("#", s[h])
      nb$cells[[i]]$source = as.list(s)
    }
  }
  if (is.null(title)) title = y$title
  raw = if (length(env$resources)) paste0(c("---\n", "resources:\n", paste0("  - ", env$resources, "\n"), "---"), collapse = "") else NULL
  head_md = paste0(sprintf("# %s {#%s}\n\n", title, sec_id), Attribution(post, y))
  new_cells = list()
  if (!is.null(raw)) new_cells = list(list(cell_type = "raw", metadata = structure(list(), names = character(0)), source = list(raw)))
  new_cells = c(new_cells, list(list(cell_type = "markdown", metadata = structure(list(), names = character(0)), source = list(head_md))))
  first = if (nb$cells[[1]]$cell_type == "raw") 2 else 1
  nb$cells = c(new_cells, nb$cells[first:length(nb$cells)])
  CopyFiles(env)
  writeLines(jsonlite::toJSON(nb, auto_unbox = TRUE, pretty = 1, null = "null", digits = NA), out_file, useBytes = TRUE)
  Report(out_file, env)
  invisible(list(nb = nb, env = env, yaml = y))
}
