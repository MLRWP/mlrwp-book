# Book changelog

## December 2026: sync with the blog

Chapters taken from the blog at commit `405c31d` (branch `smd-gru`; draft posts skipped). The blog's posts had been re-run in November and December 2026 on R 4.5.3 with current packages; see the blog's `CHANGELOG-rerender.md` for the changes to their text and results. All chapters are rebuilt by `tools/sync_chapters.R`, which also holds every book-specific edit listed below.

### Build

- renv removed (`renv/`, and `source("renv/activate.R")` in `.Rprofile`). The book uses the blog's package library, `/Users/Grainne/Documents/research/mlrwp/r-packages`, through a git-ignored `.Rprofile` copied from the blog.
- `freeze: true` replaced by `execute: freeze: auto`; `_freeze/` is committed.
- The `downloadthis` Quarto extension (used by the R GLM and mlr3 chapters) copied from the blog to `_extensions/`, with its style in `downloadthis.css`.
- `.gitignore` whitelist extended: `*.ipynb`, `tools/*.R`, `*/Images/**`, `_*.csv`, `_*.pdf`, `_*.zip`, `_freeze/**`, `_extensions/**`, `downloadthis.css`, `CLAUDE.md`, `CHANGELOG.md`, `*.bib`.
- `Foundations/_sim_data.RDS` (35 MB, read by the ML journey code) is fetched from the blog by the sync script and not committed. The post's download link points at the blog's copy.

### Structure

New parts: Foundations is split into tools and methods; Research is split into reserving on triangles and neural networks on individual claims; Practical considerations and Surveys are merged into ML in practice (part page still to be written).

Chapters added:

| Chapter | Blog post(s) |
|---|---|
| `Foundations/01_getting_started.qmd`, new section Python | foundations/2025-02-python |
| `Foundations/05_b_glms_python.qmd` (was commented out) | foundations/python-glms |
| `Foundations/scikit_example.qmd` | foundations/scikitexample |
| `Foundations/ml_journey.qmd` | foundations/ml-journey |
| `Data/splice.qmd`, new section SynthETIC | data/synthetic |
| `Research/giro-2021-questions.qmd`, new section Diagnostic appendices | research/giro-2021-diagnostics (was its own chapter) |
| `Research/model_error.qmd` | research/20240811-model-error |
| `Research/chainladder_to_individual_mdn.ipynb` (was a one-paragraph link) | research/chain_ladder_to_individual_mdn |
| `NeuralNetworks/nn_framework.qmd` (merged by hand) | research/icnn-2024-02-covering, research/icnn-2026-02-nnframework |
| `NeuralNetworks/nn_explainer.ipynb` | research/icnn-2024-01-explainer |
| `NeuralNetworks/nn_diagnostics.ipynb` | research/icnn-2026-02-diagnostics-update (the 2024 diagnostics post is left out) |
| `NeuralNetworks/nn_hyperparameters.ipynb` | research/icnn-2024-04-hyperparameters |
| `NeuralNetworks/nn_data_structures.ipynb` | research/icnn-2026-02-datastructures |
| `NeuralNetworks/nn_vs_gbm.qmd` | research/20261115-gbm-vs-nn |
| `Practical/nfu_mutual.qmd` | practical-considerations/20250525-nfumutual |

Files removed: `Foundations/copy_03_top_ten_r_packages.qmd` (stray copy), `Research/giro-2021-diagnostics.qmd` (merged), `Research/chainladder_to_individual_mdn.qmd` (replaced by the notebook), `Survey/survey.qmd` (part merged), `Survey/_Survey_ML_Italy_2023_2024.pdf` (now `_Survey ML Italy 2023 2024.pdf`, the blog's name), and old flat images replaced by identical copies under `Images/<post>/` (`Foundations/Images/CRAN Landing.jpg`, `Literature/Images/Picture1-9.png`, `Literature/Images/nn_diagram.png`, `Practical/Images/tr_Picture1-9.png`) or unused (`Data/Images/simulationmachine.jpg`).

URLs that no longer exist: `Research/giro-2021-diagnostics.html`, `Survey/survey.html`. Nothing on the blog links to them. Existing chapter file names are unchanged, so `Foundations/07_mlr3example.html` (linked from the blog) still works.

**Not yet decided: `Literature/baudry.qmd`.** The blog's three Baudry posts are short: each introduces one of the R notebooks and links to it as HTML (`documents/html/`) and as a zip (`documents/zip/Baudry_1-3.zip`). The book chapter instead holds the notebooks' full code (62 live R chunks), which was never re-run on the blog. It uses data.table, DT, ggplot2, lubridate, patchwork, xgboost, tidymodels (`recipe()`) and SHAPforxgboost; tidymodels and SHAPforxgboost are not in the shared library, and the xgboost code was written for xgboost 1.x (e.g. `watchlist =` in `xgb.train()`), where the library has 3.2.1.1. The chapter is out of the chapter list until this is decided, so `Literature/baudry.html` is not in the rendered book.

### Book-specific text changes

Chapters otherwise carry the blog's current text. Old text from the previous edition of the book was not carried forward, except where noted.

Throughout: the attribution line under each chapter title now uses the blog's publication date (several old chapters had the wrong date, e.g. the LASSO chapter said 26 April 2021; the blog says 17 May 2021) and links within the book go to chapters rather than the blog.

**Getting started.** Removed (blog-only plans for the article series):
> We also have a planned series of articles on getting started in Machine Learning which will be posted over the next few weeks. Topics will include getting started with R, data manipulation, graphing, and fitting various methods to claims reserving examples (following the steps outlined above). Note that initially our articles will mainly be in R, but we hope to extend content to including python examples in the future.
>
> So check back regularly and search for the foundations tag or look at the list of posts to view our content.

Added: section "Python", the 2025 post, with its own attribution line, without its final sentence:
> Furthermore, our [online book](https://mlrwp.github.io/mlrwp-book/) which collects our blog posts may also be of interest. We will be updating this later in the year to include our recent series of blogs on using deep learning for reserving, but in the meantime check out [this post](../../research/icnn-2024-02-covering/) for an overview.

**My Top 10 R Packages.** Headings: groups (General, Data, Modelling, Visualisation and Presentation) are level 2; the numbered packages are level 3 and unnumbered, so the book does not print "3.1 1. Tidyverse".

Old:
> *We will be revisiting some of the topics below in this blog at a more introductory level - for example the next couple of posts will discuss the tidyverse and data.table packages.*

New:
> *The next two chapters discuss the tidyverse and data.table packages at a more introductory level.*

Added Editor's note (replaces three notes in the old book: "It's now 2023 ...", the LightGBM installation note and the torch note):
> This article was first written in 2019 and things have moved on significantly since then, so check for updates on new packages and approaches before diving into any of the applications below. For example, LightGBM is now on CRAN, so it can be installed with `install.packages("lightgbm")`, and torch is available in R without needing a Python installation, so it is an alternative to keras. The code in this chapter was last run in 2026 with the package versions listed at the end.

**The tidyverse for actuaries.**

Old:
> *This is the first of two articles that will discuss packages in R that are useful for data manipulation.* *The second article will discuss the data.table package.* *Our [previous post](...) also has some comments on the tidyverse.*

New:
> *This is the first of two chapters that discuss packages in R that are useful for data manipulation.* *The [next chapter](...) discusses the data.table package.* *The [previous chapter](...) also has some comments on the tidyverse.*

Old: "our blog [Introduction to R](...), provides" New: "our chapter [Introduction to R](...) provides"

**ML modelling on triangles - a worked example.** Added Editor's note before the Introduction:
> This chapter was re-run in 2026 with current versions of R and its packages. The **mlr3** code was updated for changes in that package, and the XGBoost results changed with version 3 of **xgboost**: when the article was first written, the previously tuned XGBoost model came close to the LASSO, but it no longer does. The text has been updated to match the new results, and the Commentary section discusses the change.

**My Machine Learning in Reserving Journey.**

Old: "in an easy-to-follow format in a [living book](https://mlrwp.github.io/mlrwp-book/) published by the working party as well as in the"
New: "in an easy-to-follow format in this book as well as in the"

Removed from the Appendix links: "[MLRWP book - combines many of our blog posts, more will be added soon](https://mlrwp.github.io/mlrwp-book/)"

**simulationmachine.** Title kept from the old book ("simulationmachine engine for simulating data"); the blog's is "Data Maker".

**SynthETIC and SPLICE** (merged).

Old: "*The first article, which describes the simulationmachine package can be found [here.](...)*"
New: "*The [previous chapter](...) describes the simulationmachine package.*"

Removed (the section is directly above): "Our previous article introducing SynthETIC can be found [here](...)."

The Al-Mudafer thesis link points at the copy kept with the Literature chapter.

**GIRO 2021** (merged; new title "Reserving on triangles: questions and diagnostics from GIRO 2021"). The Q&A post's header image (`giro2021.jpg`) is dropped, as in the old book. The diagnostics post's headings are one level down, under "Diagnostic appendices".

Old: "In this post we cover the Q&A session" New: "In this chapter we cover the Q&A session"

Old: `\url{https://actuariesinstitute.github.io/cookbook/docs/MLRWP_R_Lasso}` (LaTeX, does not show in HTML) New: `<https://actuariesinstitute.github.io/cookbook/docs/MLRWP_R_Lasso>`

**How to run a basic neural network in Python: code explainer.** Anchors fixed (both broken on the blog): `#Appendix` -> `#appendix` (ids are case-sensitive), `#inputparameters` -> `#glossary2` (link text "init"; the target heading is "Glossary 2: Input parameters").

**Neural networks on individual claims: introduction and framework** (merged by hand from the 2024 introduction and the 2026 framework post). Kept one copy of each point. Dropped: the 2026 post's list of its own headings; the 2024 post's paragraph on "living documents"; the 2024 post's list of the blogs (the framework post's sections cover the same three); "Other resources" (the Spring Conference talk and The Actuary article are linked in the framework sections); "Comparision of a NN to the Chain Ladder - coming soon" and "An investigation into time series NNs - coming soon!"; links to the book. "Get in touch" combines the 2024 contact list with the 2026 "Can you help?" text. Typo fixed: "we are we are focussing" -> "we are focussing"; a stray closing quotation mark after the NN vs GBM description removed.

**2020 surveys** (merged). Removed the series sentences at the top of each post:
> *This is the first in a series of two posts detailing the results of a survey into machine learning use in reserving in the UK and Canada.* *This post covers the UK, the second post will discuss Canada.*

> *To wrap up the 2020 year, this post brings you the second of a series of two posts detailing the results of a survey into machine learning use in reserving in the UK and Canada. This post covers Canada. The first post, which details our findings from the UK, may be found [here](../uk/).*

**Practical Considerations: Time & Resource Limitations.** The UK survey link points at the copy kept with the survey chapter.

Old: "The first of these is discussed in this blog post. We discuss expainability"
New: "The first of these is discussed in this chapter. We discuss explainability"

**How One Company is Empowering its Reserving Actuaries to Learn Machine Learning.**

Old: "Section 9 of the MLRWP Online Book: [ML Modelling on Triangles - A Worked Example](https://mlrwp.github.io/mlrwp-book/Foundations/07_mlr3example.html)"
New: "The [ML Modelling on Triangles - A Worked Example](...) chapter of this book"

### Results checks

Each chapter with live code was compared with the blog's stored output (`../mlr-blog/_freeze/`): printed output block by block, ignoring timestamps and chunk numbers, and figures byte for byte.

- Identical: datatable, R GLMs, Python GLMs, LASSO, mlr3 worked example.
- My Top 10 R Packages: printed output identical; the DALEX partial dependence plot differs slightly (it samples at random, as noted in the blog's changelog); same shape.
- ML journey: `cv.glmnet` picks its folds at random with no seed set, so the LASSO differs on every run; all other models are identical to the blog. LASSO results now stored in `_freeze/`, with the blog's in brackets: lambda.min 623.3 (506.1); lambda.1se 2678.3 (1765.9); future RMSE 3.76m (3.38m); reserve ratio to actual 0.852 (0.889). On future RMSE the LASSO is now third, behind the decision tree (3.55m), where on the blog it is second. The author's text does not rank the two ("the LASSO and decision tree being next on the future values"), so it still holds, as do the other conclusions: XGBoost with 500 iterations is best on future RMSE (2.87m) and the random forest worst (6.01m), and the LASSO and random forest under-predict reserves.
- Notebook chapters are not executed: their stored outputs are the blog's.

Checks are scripted: `tools/compare_results.R` compares each chapter's output with the blog's, and `tools/check_links.R` checks every local link and image in `docs/` and every link to the blog against the blog's local render, anchors included. All resolve except the old Practical part page's link to `/project/practical_considerations/` (the part page is still to be rewritten).

### Found while converting: worth fixing on the blog

- research/giro-2021-diagnostics: `\url{...}` in markdown does not display.
- research/icnn-2024-01-explainer: anchors `#Appendix` and `#inputparameters` do not exist (see above).
- research/icnn-2026-02-diagnostics-update links `SHAP1.png` and `SHAP2.png`, but the files are `shap1.png` and `shap2.png`; research/icnn-2024-04-hyperparameters links `Learningrate_Loss.png` for `LearningRate_Loss.png`. They display on the live blog only because the site was rendered on a case-insensitive file system.
- research/icnn-2026-02-datastructures: `R GLM Development Suite_gmg.pptx` is an identical copy of `_CodeDataSplitsGraphs.ipynb`.
- foundations/ml-journey: no seed before `cv.glmnet`, so the LASSO results change on every run.
- foundations/mlr3example: the chunk at line 2006 sets `eval=FALSE` in its header and `#| eval: false` (knitr warns).
- practical-considerations/pc-considerations-p1: "expainability".
- foundations/python-glms links the annotated heat map at an old blog path (`post/f-05-glms/...unnamed-chunk-23-1.png`) that no longer exists. In the book it points at the figure in the R GLM chapter (chunk 26).
- foundations/scikitexample links the data at `mlr-blog/csv/lasso_simdata3.csv`, which does not exist (the file is under `documents/csv/`). In the book it points at the chapter's own copy.
