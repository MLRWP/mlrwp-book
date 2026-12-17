# Machine Learning in Non-Life Reserving (MLRWP book)

A Quarto book that gathers posts from the Machine Learning in Reserving Working Party (MLRWP) blog into a sensible order, with light editing and short editorial overviews. Published with GitHub Pages from `docs/`.

The Project TVH `AGENTS.md` in `~/Documents` does not apply here (e.g. its `=` assignment rule). This repo follows the rules below.

# Source: the blog

- Local copy of the blog: `../mlr-blog` (repo `institute-and-faculty-of-actuaries/mlr-blog`). Read its `CLAUDE.md` and `CHANGELOG-rerender.md` before syncing.
- Take posts from the `smd-gru` branch for now, and switch to `main` once it is merged. `smd-gru` is `main` plus one commit that adds author links in the YAML, removes the "About the author(s)" sections and adds the draft GRU post. Read files with `git -C ../mlr-blog show smd-gru:<path>` or check the branch is checked out. Do not change the blog repo, except for a coordinated change to the links and data files listed under "Blog dependencies on the book", and then only when the user asks.
- Skip posts with `draft: true` (currently `post/research/20261221-gru`). Add them once they are published.
- The blog posts are the source of truth for text and code. They were re-run in Nov/Dec 2026 on R 4.5.3 with current packages, and the prose was updated to match the new results. Take the blog's current text and do not carry old book text forward. The only book-specific text is listed under "Book-specific edits" below.
- Record the blog commit each sync was taken from in `CHANGELOG.md` (see below).

# How the book is built

- Quarto book. Config is `_quarto.yaml` (not `.yml`). Chapters are listed under `book: chapters:` in reading order.
- Rendered output goes to `docs/` (GitHub Pages) and is committed.
- Environment matches the blog. There is no renv; remove `renv/` and the `source("renv/activate.R")` line.
  - R 4.5.3. Do not upgrade R.
  - The package library is `/Users/Grainne/Documents/research/mlrwp/r-packages`, shared with the blog. The local `.Rprofile` sets `.libPaths()` and the repos (CRAN first, `https://mlr-org.r-universe.dev` second, only for `mlr3extralearners`). Copy it from `../mlr-blog/.Rprofile`. Make `.Rprofile` git-ignored, as in the blog.
  - Before rendering: `export R_LIBS=/Users/Grainne/Documents/research/mlrwp/r-packages`, then `quarto render`.
  - Use `execute: freeze: auto` (replacing `freeze: true`) and commit `_freeze/`, so a page only re-runs when its source changes.
  - Python chunks in knitr chapters use `reticulate::py_require()` as in the blog.
  - `.ipynb` chapters are never executed; their stored outputs are used.
- `DESCRIPTION` lists the R packages used. Keep it in step with the chapters.
- The `.gitignore` is a whitelist: it ignores everything (`*`) and re-allows listed patterns. When you add a new file type or folder (`.ipynb`, `_freeze/`, new `Images/` folders, data files, `CHANGELOG.md`), add it to the whitelist and check with `git check-ignore -v <file>`. `Research/*.csv` were force-added.

# Structure and chapter map

Agreed outline (Dec 2026). Parts are listed in reading order. A part's folder need not match the part: existing files keep their paths even when they move to another part, because the blog and other sites link to book URLs (e.g. the NFU Mutual post links `Foundations/07_mlr3example.html`). New files get descriptive lower-case snake_case names without numbers. * = not yet in the book.

| Part (part page) | Chapter file | Blog post(s) |
|---|---|---|
| Preface, Introduction | `index.qmd`, `intro.qmd` | general/intro-to-blog (quote); add a "How to read this book" section with two routes: new to ML (Foundations, Data) and straight to the neural networks part |
| Foundations: tools (`Foundations/foundations.qmd`) | `Foundations/01_getting_started` | foundations/intro-to-foundations-blog, plus foundations/2025-02-python as a short `## Python` section (drop its "we will be updating the book later in the year" sentence) |
| | `Foundations/02_intro_to_r` | foundations/intro-to-r |
| | `Foundations/03_top_ten_r_packages` | foundations/topten-r-packages (Editor's note: written 2019, packages have moved on) |
| | `Foundations/04_a_tidyverse` | foundations/tidyverse |
| | `Foundations/04_b_datatable` | foundations/datatable |
| Foundations: methods (* `Foundations/foundations_methods.qmd`) | `Foundations/05_a_glms_r` | foundations/r-glms |
| | `Foundations/05_b_glms_python` (now commented out) | foundations/python-glms |
| | `Foundations/06_lasso` | foundations/lasso |
| | `Foundations/07_mlr3example` | foundations/mlr3example (Editor's note: XGBoost results changed with xgboost 3.x) |
| | * `Foundations/scikit_example.ipynb` or `.qmd` | foundations/scikitexample |
| | `Foundations/08_intro_glm_gam_xgboost` | foundations/intro-glm-gam-xgboost |
| | * `Foundations/ml_journey` | foundations/ml-journey (last: it walks through the posts above) |
| Data (`Data/data.qmd`) | `Data/simulationmachine` | data/simulationmachine |
| | `Data/splice` | data/synthetic and data/splice merged: `# SynthETIC and SPLICE {#sec-splice}` with `## SynthETIC {#sec-synthetic}` and `## SPLICE` |
| Literature review (`Literature/literature.qmd`, which absorbs literature-review/intro) | `Literature/baudry` | literature-review/baudry-part1, -part2, -part3 (merged) |
| | `Literature/history_nn_papers` | literature-review/nn-cas2020 |
| | `Literature/al_mudafer` | literature-review/nn-al-mudafer |
| Research: reserving on triangles (`Research/research.qmd`) | `Research/giro-2021-questions` | research/giro-2021-questions and research/giro-2021-diagnostics merged: Q&A first, then the diagnostics as `## Diagnostic appendices`. Delete `Research/giro-2021-diagnostics.qmd`. |
| | * `Research/model_error` | research/20240811-model-error (builds on the LASSO chapter) |
| Research: neural networks on individual claims (* `NeuralNetworks/neural_networks.qmd`) | `Research/chainladder_to_individual_mdn.ipynb` (replaces the link-stub `.qmd`; same folder and name so the URL holds) | research/chain_ladder_to_individual_mdn (the original model the series builds on) |
| | * `NeuralNetworks/nn_framework` | research/icnn-2024-02-covering and research/icnn-2026-02-nnframework merged into one "Introduction and framework" chapter; they overlap heavily, so keep one copy of each point |
| | * `NeuralNetworks/nn_explainer.ipynb` | research/icnn-2024-01-explainer |
| | * `NeuralNetworks/nn_diagnostics.ipynb` | research/icnn-2026-02-diagnostics-update |
| | * `NeuralNetworks/nn_hyperparameters.ipynb` | research/icnn-2024-04-hyperparameters |
| | * `NeuralNetworks/nn_data_structures.ipynb` | research/icnn-2026-02-datastructures |
| | * `NeuralNetworks/nn_vs_gbm` | research/20261115-gbm-vs-nn |
| ML in practice (`Practical/practical.qmd`, rewritten; delete `Survey/survey.qmd`) | `Survey/surveys2020` | survey/uk, survey/canada (merged) |
| | `Survey/surveyitaly` | survey/italy |
| | `Practical/time_resource` | practical-considerations/pc-considerations-p1 |
| | * `Practical/nfu_mutual` | practical-considerations/20250525-nfumutual |
| Summary | `summary.qmd` | general/20251110-mlrwp-update and general/2020conferences as source: where we are, what's next, build environment |
| References | `references.qmd` | bibliography, see below |

- research/icnn-2024-03-diagnostics is left out because the 2026 diagnostics update replaces it. Links to it point to the diagnostics chapter.
- The "ML in practice" part tells one story: the surveys find time and resources are the main barrier, the time and resource chapter discusses it, and the NFU Mutual case study shows one company addressing it. The part page should say so.
- Links in posts that point at the book itself (`mlrwp.github.io/mlrwp-book/...`, e.g. in ml-journey and NFU Mutual) become `@sec-` cross-references. Text such as "Section 9 of the online book" becomes "@sec-mlr3example".
- `Research/giro-2021-diagnostics.html` and `Survey/survey.html` disappear. The blog's source does not link to them (checked Dec 2026).
- The blog depends on this repo's data files and URLs. Read "Blog dependencies on the book" before moving, renaming or deleting any file.

# Blog dependencies on the book

The blog uses the book in two ways: its notebooks download data files from this repo, and its pages link to the published book. Changing any of the paths below breaks the blog unless the blog is fixed at the same time. List checked against blog commit `405c31d` (`smd-gru`). Line numbers are for that commit.

The fixed points:
- The GitHub repo `MLRWP/mlrwp-book`, branch `main`, folder `Research/`, for the data files.
- The GitHub Pages site `https://mlrwp.github.io/mlrwp-book/`, served from `docs/` on `main`, for the links.

## Data files the blog downloads

Each notebook sets `dirname` or `dirname_in` to `https://raw.githubusercontent.com/MLRWP/mlrwp-book/main/Research/` and reads the file named in `filename` or `filename_in`.

| Book file | Blog file (line) |
|---|---|
| `Research/datwTestTrainSplit.csv` | `post/research/icnn-2024-01-explainer/_SampleNN.ipynb` (167) |
| | `post/research/icnn-2024-03-diagnostics/_DiagnosticCode.ipynb` (183) (this post is not in the book but is still on the blog) |
| | `post/research/icnn-2026-02-datastructures/_CodeDataStructures.ipynb` (277) |
| | `post/research/icnn-2026-02-datastructures/_CodeDataSplitsGraphs.ipynb` (1117) |
| | `post/research/icnn-2026-02-datastructures/R GLM Development Suite_gmg.pptx` (1117) (despite the name, an identical copy of `_CodeDataSplitsGraphs.ipynb`) |
| | `post/research/icnn-2026-02-diagnostics-update/_DiagnosticCode_SHAP.ipynb` (1273) |
| `Research/data_origframework_nofills_nosttl.csv` | `post/research/20261221-gru/_CodeGRU.ipynb` (135-138) (draft post) |

- Never move, rename or delete these files in isolation. They stay in `Research/` even though the NN chapters live in `NeuralNetworks/`. Any new data file the blog needs goes in `Research/` too.
- These files are tracked only because they were force-added: the `.gitignore` ignores them. Check with `git ls-files Research/` after any `.gitignore` change.

## Links from the blog to the book

| Blog file (line) | Target | Text that goes stale |
|---|---|---|
| `index.qmd` (60) | book home | "collects most of our blog posts from the last four years" |
| `index.qmd` (19) | no link | "an online book" |
| `workstreams/foundations/index.qmd` (50) | book home | "Currently this does not include our recent work on deep learning ... will be added in due course" |
| `post/foundations/2025-02-python/index.qmd` (18) | book home | "We will be updating this later in the year to include our recent series of blogs on using deep learning" |
| `post/foundations/ml-journey/index.qmd` (36) | book home | "living book" |
| `post/foundations/ml-journey/index.qmd` (1109) | book home | "combines many of our blog posts, more will be added soon" |
| `post/practical-considerations/20250525-nfumutual/index.qmd` (26) | `Foundations/07_mlr3example.html` | "Section 9 of the MLRWP Online Book" (the section number changes with the new structure) |
| `post/practical-considerations/20250525-nfumutual/index.qmd` (24) | no link | "online book" |
| `post/research/icnn-2026-02-nnframework/index.qmd` (42) | book home | "which has collated mo[st of our posts]" |
| `_blog_training/draft1.qmd` (98, 108) | book home | internal training notes, not published; update only if convenient |

The text about deep learning is out of date as soon as the NN part is published. Update it in the same piece of work.

## The reverse direction

The book's chapters link to blog pages by absolute URL (`https://institute-and-faculty-of-actuaries.github.io/mlr-blog/...`). A blog change that moves or renames a post breaks those links too.

## Changing both together

1. Re-run the search to refresh the lists above (the line numbers drift):
   `git -C ../mlr-blog grep -n -i -E 'mlrwp-book|mlrwp\.github\.io|online book|living book' <branch> -- . ':(exclude)docs/**' ':(exclude)_freeze/**'`
2. Make the book change on a book branch and the matching blog fixes on a blog branch. Use the same branch name in both repos.
3. Data files: add the file at its new path first and keep the old one. Once the blog is published reading the new path, remove the old file in a later change.
4. Links: for a page that moves, update the blog link in the same change. A blog post that will keep pointing at an old book URL needs that file kept, or a redirect page left at the old path.
5. Publish the book first, then the blog, so the blog never points at something that doesn't exist yet. For the blog, follow its `CLAUDE.md`: changing a post's source re-runs its code under `freeze: auto`, so render it and check its results.
6. Log the change in both repos: `CHANGELOG.md` here and `CHANGELOG-rerender.md` in the blog. Update the tables above.

# Converting a blog post to a chapter

1. Drop the blog YAML front matter (title, date, author, categories, image, description). Keep `resources:` if the chapter needs it.
2. First line: `# <Title> {#sec-<slug>}`. Every chapter gets a `sec-` id. Fix the existing ones that don't follow this (`#f-python`, `#f-intro_glm_gam_xgboost`, and chapters with no id).
3. Then the italic attribution line, as in the existing chapters:
   `*This [article](<blog URL>) was written by <authors> and originally published on <d Month yyyy>.*`
   The blog base URL is `https://institute-and-faculty-of-actuaries.github.io/mlr-blog/`. Take dates from the blog YAML (some existing chapters have the wrong date, e.g. lasso).
4. Links:
   - To another post that is a book chapter: `@sec-<id>` (or `[Chapter -@sec-<id>]` mid-sentence).
   - Anything else on the blog (other posts, author pages, workstream, FAQ, talks): absolute blog URL.
   - `../../../documents/pdf|csv|zip/...`: copy the file into the part folder with a `_` prefix, list it under `resources:` and link to it locally. Files with a `_` prefix are not rendered.
5. Data read by code: copy it into the part folder as `_<name>` and change the read path (e.g. `fread("_lasso_simdata3.csv")`). Blog sources: `../mlr-blog/documents/csv/` and files next to the post (e.g. `ml-journey/_sim_data.RDS`).
6. Images: copy them to `<Part>/Images/<post-slug>/` and fix the paths. Use a folder per post because file names clash between posts (e.g. `Picture1.png` is in nn-cas2020 and pc-considerations-p1). Leave existing flat `Images/` files where they are. Drop blog-only `featured.*` images unless the text uses them.
7. `.ipynb` chapters: edit the JSON with a script (R `jsonlite` or `python3 -I`), not by hand. Cut the YAML raw cell down to `resources:` only, and add the heading and attribution as the first markdown cell after it. Keep the stored outputs. Copy the helper notebooks (`_*.ipynb`) listed under `resources:`, because the chapter text links to them and `_` files only reach `docs/` through `resources:`.
   - Remove `embed-resources: true`, `engine: knitr`, `jupyter:`, `format:` and `crossref: prp-prefix` from the chapter YAML in both `.ipynb` and `.qmd` chapters. The `prp` prefixes are never referenced, and a book has a single crossref config.
8. Merged chapters (Baudry, 2020 surveys, GIRO 2021, SynthETIC and SPLICE, NN framework): one heading and attribution covering all source posts, with `##` sections per post.
9. Keep the blog's "Session information" sections so a re-sync stays mechanical.

# Editing rules

- Keep each author's text and code style (e.g. `<-` vs `=`). Only make edits needed for a book: headings, links, cross-references, "this post" -> "this chapter" where it reads oddly, typos.
- Do not change results or the prose that describes them. If a re-render changes results, raise it with the user rather than editing the author's conclusions.
- Book-specific additions inside a chapter go in a callout so they are distinguishable from the author's text:
  `::: {.callout-note}` with `## Editor's note`.
- Tags and terminology: be consistent with the blog (e.g. GLM, LASSO, XGBoost, SPLICE, SynthETIC).
- British spelling.

# Editorial overview

The editorial voice is the working party ("we"), plain and brief. Existing examples: `index.qmd` (preface), `intro.qmd` (introduction), the part pages, `summary.qmd`.

- Part pages: 1-3 short paragraphs. Say what the workstream does, link to its blog workstream page (`.../mlr-blog/workstreams/<name>/`), then give a short reading guide: what each chapter covers and how they connect (e.g. GLM -> LASSO -> mlr3 example; the NN part goes from the original MDN model to the framework, explainer, diagnostics, hyperparameters and results).
- `intro.qmd` uses a `callout-note` with a quote from the opening blog post. Keep that device.
- New overview text should say what has changed since the posts were first written where it matters to a reader (e.g. package changes in the mlr3 and xgboost results). Take this from `../mlr-blog/CHANGELOG-rerender.md`.
- Do not invent facts, dates, numbers or claims. Every statement must come from the posts, the blog's About and workstream pages, or the user.
- Draft overview text and show it to the user before finalising it.

# Book-specific edits to make during the 2026 update (delete this section, and the `*` markers above, once done)

- `_quarto.yaml`: update `date`; replace `freeze: true` with `execute: freeze: auto`; set the chapter list to the outline above; add `bibliography:`.
- `intro.qmd`: "Over the last four years" is out of date; fix typos ("reservint", "Ceratinly").
- Part pages: fix typos ("evaluaiton" in Data, "reerving" in Literature). Fix the Practical part link, which points at the old `/project/practical_considerations/`; it should be `/workstreams/practical-considerations/` (and also link `/workstreams/survey/`). Write the new part pages (Foundations: methods, Neural networks, ML in practice) and rewrite Research for the triangle work only.
- `summary.qmd`: currently says Windows 10 / R 4.3.1 and dumps `installed.packages()`. Replace it with a short summary and a description of the build environment.
- Delete the stray `Foundations/copy_03_top_ten_r_packages.qmd`.
- `Literature/al_mudafer.qmd` refers to `@sec-synthetic`. The merged SynthETIC and SPLICE chapter provides it.
- Missing files that the chapters need: `_glms_meyershi.csv`, `_lasso_simdata1-4.csv`, `_Al-Mudafer_Honours-thesis.pdf`, `Survey/Images/italy_flag.jpg`.

# Workflow

1. Sync: refresh the existing chapters from the blog, then add the new ones. Work part by part and render after each part.
2. Render: `export R_LIBS=...; quarto render`. Check that it has no errors, no unresolved `@sec-` references and no broken local links. Compare the rendered results with the blog's for chapters with live code.
3. Editorial: draft the part intros, introduction and summary for the user to review.
4. Log in `CHANGELOG.md`: the blog commit synced from, chapters added or removed, and book-specific text changes (old/new), in the style of the blog's `CHANGELOG-rerender.md`.
5. Work on a branch; commit only when asked. Minimal README, no emojis.
