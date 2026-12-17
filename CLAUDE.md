# Machine Learning in Non-Life Reserving (MLRWP book)

A Quarto book that gathers posts from the Machine Learning in Reserving Working Party (MLRWP) blog into a sensible order, with light editing and short editorial overviews. Published with GitHub Pages from `docs/`.

The Project TVH `AGENTS.md` in `~/Documents` does not apply here (e.g. its `=` assignment rule). This repo follows the rules below.

# Source: the blog

- Local copy of the blog: `../mlr-blog` (repo `institute-and-faculty-of-actuaries/mlr-blog`). Read its `CLAUDE.md` and `CHANGELOG-rerender.md` before syncing.
- Take posts from the `smd-gru` branch for now, and switch to `main` once it is merged. `smd-gru` is `main` plus one commit that adds author links in the YAML, removes the "About the author(s)" sections and adds the draft GRU post. Read files with `git -C ../mlr-blog show smd-gru:<path>` or check the branch is checked out. Do not change the blog repo.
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
- Do not move, rename or delete `Research/datwTestTrainSplit.csv` or `Research/data_origframework_nofills_nosttl.csv`. The blog's NN notebooks (`_SampleNN.ipynb`, `_CodeDataStructures.ipynb`, `_DiagnosticCode_SHAP.ipynb`, `_CodeGRU.ipynb` and others) download them from `https://raw.githubusercontent.com/MLRWP/mlrwp-book/main/Research/`. They stay in `Research/` even though the NN chapters live in `NeuralNetworks/`. Any new data file the blog needs goes there too.
- The blog links to the book at `https://mlrwp.github.io/mlrwp-book/` (home page, foundations workstream, ml-journey, NFU Mutual, nnframework, 2025 Python post). Keep that URL and `Foundations/07_mlr3example.html` working.

# Bibliography

- `references.bib` in the root, `bibliography: references.bib` in `_quarto.yaml`, and `references.qmd` (with `::: {#refs}`) as the last chapter. Whitelist `*.bib` in `.gitignore`.
- Cite: papers, theses, books, working-party and conference papers, and articles in professional journals (e.g. The Actuary, Actuaries Digital, ASTIN Bulletin, Variance). Also R and Python packages that have a methods paper (e.g. SynthETIC, SPLICE): cite the paper. Do not cite blog posts, web pages, videos, talks or software without a paper.
- In chapters, keep the author's existing link and add the citation after it (e.g. `[Avanzi et al, 2020.](https://arxiv.org/abs/2008.05693) [@avanzi2021synthetic]`). This is the one edit to author text that is allowed everywhere. In `.ipynb` chapters, add citations in the markdown cells.
- Keys: first author's surname in lower case + year + first significant title word, e.g. `taylor2019lasso`.
- Check every entry against a primary source: DOI, publisher page, arXiv, SSRN or the PDF. Never write an entry from memory. Prefer the published version over the preprint, and give the DOI when there is one. If an entry can't be checked, leave it out of the `.bib`, list it in `CHANGELOG.md` and ask the user.
- Start with `Literature/history_nn_papers` (many papers), Baudry, Al-Mudafer, LASSO, model error, Data and the NN series.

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
