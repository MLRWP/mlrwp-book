# Rebuild the book chapters from the blog: convert each post, then apply the book's edits.
# Run from the book root with R_LIBS set:  Rscript tools/sync_chapters.R part=foundations_tools
# Parts: foundations_tools, foundations_methods, data, literature, research, neural_networks, practice, all
# Each edit must match exactly once, so the script stops if the blog text has changed.

source("tools/convert_post.R")

a = commandArgs(trailingOnly = TRUE)
a = setNames(sub(".*=", "", a), sub("=.*", "", a))
part = if ("part" %in% names(a)) a[["part"]] else "all"

# replace `old` with `new` in file f; `old` must occur exactly once
Swap = function(f, old, new) {
  x = paste(readLines(f), collapse = "\n")
  n = lengths(regmatches(x, gregexpr(old, x, fixed = TRUE)))
  if (n != 1) stop(sprintf("%s: expected 1 match, found %d for: %s", f, n, substr(old, 1, 80)))
  writeLines(sub(old, new, x, fixed = TRUE), f)
}

EditorNote = function(text) paste0("::: {.callout-note}\n## Editor's note\n\n", text, "\n:::\n")

# ---- Foundations: tools ----

FoundationsTools = function() {
  f = "Foundations/01_getting_started.qmd"
  ConvertPost("post/foundations/intro-to-foundations-blog", f, "sec-getting-started", title = "Getting started")
  # blog-only plans for the article series
  Swap(f, "\n\nWe also have a planned series of articles on getting started in Machine Learning which will be posted over the next few weeks. Topics will include getting started with R, data manipulation, graphing, and fitting various methods to claims reserving examples (following the steps outlined above). Note that initially our articles will mainly be in R, but we hope to extend content to including python examples in the future.\n\nSo check back regularly and search for the foundations tag or look at the list of posts to view our content.", "")
  # the 2025 Python post becomes a section
  py = ConvertPost("post/foundations/2025-02-python", f, "sec-python", write = FALSE)
  body = py$body
  body = body[!grepl("^Furthermore, our \\[online book\\]", body)]
  while (tail(body, 1) == "") body = head(body, -1)
  att = sprintf("*This section is taken from a [later article](%spost/foundations/2025-02-python/) written by %s and originally published on %s.*",
                blog_url, AuthorNames(py$yaml), LongDate(py$yaml$date))
  cat(c("", "## Python {#sec-python}", "", att, "", body), file = f, sep = "\n", append = TRUE)

  ConvertPost("post/foundations/intro-to-r", "Foundations/02_intro_to_r.qmd", "sec-intro-r")

  f = "Foundations/03_top_ten_r_packages.qmd"
  ConvertPost("post/foundations/topten-r-packages", f, "sec-topten-r-packages")
  x = readLines(f)
  # group headings become level 2; numbered package headings level 3 and unnumbered
  g = grepl("^#### ", x)
  x[g] = sub("^#### ", "## ", x[g])
  p = grepl("^## [0-9]+\\. ", x)
  x[p] = paste(sub("^## ", "### ", x[p]), "{.unnumbered}")
  writeLines(x, f)
  Swap(f, "*We will be revisiting some of the topics below in this blog at a more introductory level - for example the next couple of posts will discuss the tidyverse and data.table packages.*",
       "*The next two chapters discuss the tidyverse and data.table packages at a more introductory level.*")
  Swap(f, "\nA few months ago Zeming Yu", paste0("\n", EditorNote("This article was first written in 2019 and things have moved on significantly since then, so check for updates on new packages and approaches before diving into any of the applications below. For example, LightGBM is now on CRAN, so it can be installed with `install.packages(\"lightgbm\")`, and torch is available in R without needing a Python installation, so it is an alternative to keras. The code in this chapter was last run in 2026 with the package versions listed at the end."), "\nA few months ago Zeming Yu"))

  f = "Foundations/04_a_tidyverse.qmd"
  ConvertPost("post/foundations/tidyverse", f, "sec-tidyverse")
  Swap(f, "*This is the first of two articles that will discuss packages in R that are useful for data manipulation.* *The second article will discuss the data.table package.* *Our [previous post](03_top_ten_r_packages.qmd) also has some comments on the tidyverse.*",
       "*This is the first of two chapters that discuss packages in R that are useful for data manipulation.* *The [next chapter](04_b_datatable.qmd) discusses the data.table package.* *The [previous chapter](03_top_ten_r_packages.qmd) also has some comments on the tidyverse.*")
  Swap(f, "our blog [Introduction to R](02_intro_to_r.qmd), provides", "our chapter [Introduction to R](02_intro_to_r.qmd) provides")

  ConvertPost("post/foundations/datatable", "Foundations/04_b_datatable.qmd", "sec-datatable")
}

# ---- Foundations: methods ----

FoundationsMethods = function() {
  ConvertPost("post/foundations/r-glms", "Foundations/05_a_glms_r.qmd", "sec-glms-r", title = "Reserving with GLMs in R")
  ConvertPost("post/foundations/python-glms", "Foundations/05_b_glms_python.qmd", "sec-glms-python")
  # the blog links an old blog path that no longer exists; point at the same figure in the R GLM chapter
  Swap("Foundations/05_b_glms_python.qmd",
       "](https://institute-and-faculty-of-actuaries.github.io/mlr-blog/post/f-05-glms/index_files/figure-html/unnamed-chunk-23-1.png)",
       "](05_a_glms_r_files/figure-html/unnamed-chunk-26-1.png)")
  ConvertPost("post/foundations/lasso", "Foundations/06_lasso.qmd", "sec-lasso")

  f = "Foundations/07_mlr3example.qmd"
  ConvertPost("post/foundations/mlr3example", f, "sec-mlr3example")
  Swap(f, "\n## Introduction\n", paste0("\n", EditorNote("This chapter was re-run in 2026 with current versions of R and its packages. The **mlr3** code was updated for changes in that package, and the XGBoost results changed with version 3 of **xgboost**: when the article was first written, the previously tuned XGBoost model came close to the LASSO, but it no longer does. The text has been updated to match the new results, and the Commentary section discusses the change."), "\n## Introduction\n"))

  ConvertPost("post/foundations/scikitexample", "Foundations/scikit_example.qmd", "sec-scikit-example")
  # broken blog path; the chapter already has the file
  Swap("Foundations/scikit_example.qmd",
       "available [here](https://institute-and-faculty-of-actuaries.github.io/mlr-blog/csv/lasso_simdata3.csv)",
       "available [here](_lasso_simdata3.csv)")
  ConvertPost("post/foundations/intro-glm-gam-xgboost", "Foundations/08_intro_glm_gam_xgboost.qmd", "sec-intro-glm-gam-xgboost")

  f = "Foundations/ml_journey.qmd"
  ConvertPost("post/foundations/ml-journey", f, "sec-ml-journey")
  # the chapter's code reads this 35 MB file; it is fetched from the blog, not committed
  env = new.env(); env$copies = list("Foundations/_sim_data.RDS" = "post/foundations/ml-journey/_sim_data.RDS")
  CopyFiles(env)
  Swap(f, "in an easy-to-follow format in a [living book](https://mlrwp.github.io/mlrwp-book/) published by the working party as well as in the",
       "in an easy-to-follow format in this book as well as in the")
  Swap(f, "\n-   [MLRWP book - combines many of our blog posts, more will be added soon](https://mlrwp.github.io/mlrwp-book/)", "")
}

# ---- Data ----

DataPart = function() {
  ConvertPost("post/data/simulationmachine", "Data/simulationmachine.qmd", "sec-simulationmachine", title = "simulationmachine engine for simulating data")

  # SynthETIC and SPLICE merged into one chapter
  f = "Data/splice.qmd"
  syn = ConvertPost("post/data/synthetic", f, "sec-synthetic", write = FALSE)
  spl = ConvertPost("post/data/splice", f, "sec-splice", write = FALSE)
  att = sprintf("*This chapter combines two articles: [SynthETIC](%spost/data/synthetic/), written by %s and originally published on %s, and [SPLICE](%spost/data/splice/), written by %s and originally published on %s.*",
                blog_url, AuthorNames(syn$yaml), LongDate(syn$yaml$date), blog_url, AuthorNames(spl$yaml), LongDate(spl$yaml$date))
  writeLines(c("# SynthETIC and SPLICE {#sec-splice}", "", att, "", "## SynthETIC {#sec-synthetic}", "", syn$body, "", "## SPLICE", "", spl$body), f)
  Swap(f, "*The first article, which describes the simulationmachine package can be found [here.](simulationmachine.qmd)*",
       "*The [previous chapter](simulationmachine.qmd) describes the simulationmachine package.*")
  Swap(f, "\n\nOur previous article introducing SynthETIC can be found [here](#sec-synthetic).", "")
  # the thesis is kept once, with the Literature chapter that reviews it
  Swap(f, "[Al-Mudafer thesis](_Al-Mudafer_Honours-thesis.pdf)", "[Al-Mudafer thesis](../Literature/_Al-Mudafer_Honours-thesis.pdf)")
  cat(f, "\n")
}

# ---- Literature review ----

LiteraturePart = function() {
  # Baudry parts 1-3 merged. The posts repeat the same Introduction, Suggested pre-reading and Video
  # sections word for word; only "R Code Notebook" differs. Keep one copy of the shared sections and a
  # section per notebook.
  f = "Literature/baudry.qmd"
  p = lapply(1:3, function(i) ConvertPost(sprintf("post/literature-review/baudry-part%d", i), f, sprintf("sec-baudry-part%d", i), write = FALSE))
  Section = function(body, heading) {
    s = which(body == paste("##", heading)); stopifnot(length(s) == 1)
    e = c(which(startsWith(body, "## ") & seq_along(body) > s), length(body) + 1)[1]
    body[(s + 1):(e - 1)]
  }
  shared = c("Introduction", "Suggested pre-reading", "Video")
  Text = function(i, h) {
    x = Section(p[[i]]$body, h)
    x = sub("Details of suggested pre-reading and a link to the [a-z]+ notebook is given below.", "", x)
    x[!grepl("^You should also read \\[Part 1\\]", x) & x != ""]  # part 3 points to parts 1 and 2, which are in this chapter
  }
  for (h in shared) for (i in 2:3) if (!identical(Text(i, h), Text(1, h))) stop("Baudry part ", i, ": section '", h, "' differs from part 1; merge it by hand")
  att = sprintf("*This chapter combines three articles by %s: [Part 1](%spost/literature-review/baudry-part1/), [Part 2](%spost/literature-review/baudry-part2/) and [Part 3](%spost/literature-review/baudry-part3/), originally published on %s, %s and %s.*",
                AuthorNames(p[[1]]$yaml), blog_url, blog_url, blog_url, LongDate(p[[1]]$yaml$date), LongDate(p[[2]]$yaml$date), LongDate(p[[3]]$yaml$date))
  notebook = c("Notebook 1: simulating the data", "Notebook 2: creating the reserving database", "Notebook 3: applying machine learning reserving")
  res = unique(unlist(lapply(p, function(x) x$env$resources)))
  out = c("---", "resources:", paste0("  - ", res), "---", "",
          "# Reserving using machine learning: an advanced example in R {#sec-baudry}", "", att, "",
          "*The notebooks provide R code to replicate the central scenario in the paper of Maximilien Baudry \"NON-PARAMETRIC INDIVIDUAL CLAIM RESERVING IN INSURANCE\".*", "",
          "## Introduction", Section(p[[1]]$body, "Introduction"),
          "## Suggested pre-reading", Section(p[[1]]$body, "Suggested pre-reading"))
  for (i in 1:3) out = c(out, sprintf("## %s {#sec-baudry-part%d}", notebook[i], i), Section(p[[i]]$body, "R Code Notebook"))
  out = c(out, "## Video", Section(p[[1]]$body, "Video"))
  writeLines(out, f)
  env = new.env(); env$copies = do.call(c, lapply(p, function(x) x$env$copies))
  CopyFiles(env)
  Swap(f, "Details of suggested pre-reading and a link to the first notebook is given below.",
       "Details of suggested pre-reading and links to the three notebooks are given below.")
  Report(f, env)

  ConvertPost("post/literature-review/nn-cas2020", "Literature/history_nn_papers.qmd", "sec-history-nn-reserving")
  ConvertPost("post/literature-review/nn-al-mudafer", "Literature/al_mudafer.qmd", "sec-al-mudafer", title = "Probabilistic Forecasting with Neural Networks Applied to Loss Reserving")
}

# ---- Research: reserving on triangles ----

ResearchPart = function() {
  # GIRO 2021 Q&A and diagnostics merged into one chapter
  f = "Research/giro-2021-questions.qmd"
  qa = ConvertPost("post/research/giro-2021-questions", f, "sec-giro-2021", write = FALSE)
  dg = ConvertPost("post/research/giro-2021-diagnostics", f, "sec-giro-2021-diagnostics", write = FALSE)
  qa_body = qa$body[!grepl("^!\\[\\]\\(Images/giro-2021-questions/giro2021\\.jpg\\)", qa$body)]
  dg_body = dg$body
  h = grepl("^#+ ", dg_body)
  dg_body[h] = paste0("#", dg_body[h])
  att = sprintf("*This chapter combines two articles: the [Q&A](%spost/research/giro-2021-questions/), written by %s and originally published on %s, and the [diagnostic appendices](%spost/research/giro-2021-diagnostics/), written by %s and originally published on %s.*",
                blog_url, AuthorNames(qa$yaml), LongDate(qa$yaml$date), blog_url, AuthorNames(dg$yaml), LongDate(dg$yaml$date))
  writeLines(c("# Reserving on triangles: questions and diagnostics from GIRO 2021 {#sec-giro-2021}", "", att, "",
               qa_body, "", "## Diagnostic appendices {#sec-giro-2021-diagnostics}", "", dg_body), f)
  env = new.env(); env$copies = c(qa$env$copies, dg$env$copies)
  env$copies = env$copies[!grepl("giro2021\\.jpg$", names(env$copies))]
  CopyFiles(env)
  Swap(f, "In this post we cover the Q&A session", "In this chapter we cover the Q&A session")
  # LaTeX in markdown does not show in HTML
  Swap(f, "\\url{https://actuariesinstitute.github.io/cookbook/docs/MLRWP_R_Lasso}", "<https://actuariesinstitute.github.io/cookbook/docs/MLRWP_R_Lasso>")
  Report(f, env)

  ConvertPost("post/research/20240811-model-error", "Research/model_error.qmd", "sec-model-error")
}

# ---- Research: neural networks on individual claims ----

NeuralNetworksPart = function() {
  ConvertNotebook("post/research/chain_ladder_to_individual_mdn", "Research/chainladder_to_individual_mdn.ipynb", "sec-mdn")
  # NeuralNetworks/nn_framework.qmd merges icnn-2024-02-covering and icnn-2026-02-nnframework by hand.
  # Re-sync: compare both posts with the chapter and carry changes across manually.
  cat("NeuralNetworks/nn_framework.qmd is merged by hand: check it against the two posts\n")
  f = "NeuralNetworks/nn_explainer.ipynb"
  ConvertNotebook("post/research/icnn-2024-01-explainer", f, "sec-nn-explainer")
  # anchors that do not exist (also broken on the blog): ids are case-sensitive, and the glossary id is glossary2
  Swap(f, "](#Appendix)", "](#appendix)")
  Swap(f, "](#inputparameters)", "](#glossary2)")
  ConvertNotebook("post/research/icnn-2026-02-diagnostics-update", "NeuralNetworks/nn_diagnostics.ipynb", "sec-nn-diagnostics")
  ConvertNotebook("post/research/icnn-2024-04-hyperparameters", "NeuralNetworks/nn_hyperparameters.ipynb", "sec-nn-hyperparameters")
  ConvertNotebook("post/research/icnn-2026-02-datastructures", "NeuralNetworks/nn_data_structures.ipynb", "sec-nn-data-structures")
  ConvertPost("post/research/20261115-gbm-vs-nn", "NeuralNetworks/nn_vs_gbm.qmd", "sec-nn-vs-gbm")
}

# ---- ML in practice ----

PracticePart = function() {
  # UK and Canada 2020 surveys merged into one chapter
  f = "Survey/surveys2020.qmd"
  uk = ConvertPost("post/survey/uk", f, "sec-surveys-2020", write = FALSE)
  ca = ConvertPost("post/survey/canada", f, "sec-surveys-2020", write = FALSE)
  att = sprintf("*This chapter combines two articles: the [UK survey](%spost/survey/uk/), written by %s and originally published on %s, and the [Canadian survey](%spost/survey/canada/), written by %s and originally published on %s.*",
                blog_url, AuthorNames(uk$yaml), LongDate(uk$yaml$date), blog_url, AuthorNames(ca$yaml), LongDate(ca$yaml$date))
  res = unique(c(uk$env$resources, ca$env$resources))
  writeLines(c("---", "resources:", paste0("  - ", res), "---", "",
               "# 2020 surveys of the use of ML in reserving {#sec-surveys-2020}", "", att, "",
               "## UK", "", uk$body, "", "## Canada", "", ca$body), f)
  env = new.env(); env$copies = c(uk$env$copies, ca$env$copies)
  CopyFiles(env)
  Swap(f, "*This is the first in a series of two posts detailing the results of a survey into machine learning use in reserving in the UK and Canada.* *This post covers the UK, the second post will discuss Canada.*\n\n", "")
  Swap(f, "*To wrap up the 2020 year, this post brings you the second of a series of two posts detailing the results of a survey into machine learning use in reserving in the UK and Canada. This post covers Canada. The first post, which details our findings from the UK, may be found [here](#).*\n\n", "")
  Report(f, env)

  ConvertPost("post/survey/italy", "Survey/surveyitaly.qmd", "sec-survey-italy")

  f = "Practical/time_resource.qmd"
  ConvertPost("post/practical-considerations/pc-considerations-p1", f, "sec-pc-time-resource")
  # the survey report is kept once, with the survey chapter
  Swap(f, "---\nresources:\n  - _MLR_UKSurveyIFoA.pdf\n---\n\n", "")
  Swap(f, "[MLR Working Party UK Survey](_MLR_UKSurveyIFoA.pdf)", "[MLR Working Party UK Survey](../Survey/_MLR_UKSurveyIFoA.pdf)")
  unlink("Practical/_MLR_UKSurveyIFoA.pdf")
  Swap(f, "The first of these is discussed in this blog post. We discuss expainability", "The first of these is discussed in this chapter. We discuss explainability")

  f = "Practical/nfu_mutual.qmd"
  ConvertPost("post/practical-considerations/20250525-nfumutual", f, "sec-nfu-mutual")
  Swap(f, "Section 9 of the MLRWP Online Book: [ML Modelling on Triangles - A Worked Example](https://mlrwp.github.io/mlrwp-book/Foundations/07_mlr3example.html)",
       "The [ML Modelling on Triangles - A Worked Example](../Foundations/07_mlr3example.qmd) chapter of this book")
}

if (part %in% c("foundations_tools", "all")) FoundationsTools()
if (part %in% c("foundations_methods", "all")) FoundationsMethods()
if (part %in% c("data", "all")) DataPart()
if (part %in% c("literature", "all")) LiteraturePart()
if (part %in% c("research", "all")) ResearchPart()
if (part %in% c("neural_networks", "all")) NeuralNetworksPart()
if (part %in% c("practice", "all")) PracticePart()
cat("Synced from blog commit", BlogCommit(), "\n")
