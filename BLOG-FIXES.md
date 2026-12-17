# Fixes for the blog at its next revision

Problems in the blog (`../mlr-blog`) found while building the book. None has been fixed on the blog yet: they are for the next revision of the blog, not for a book sync. Line numbers are for blog commit `405c31d` (`smd-gru`). When an item is fixed on the blog, delete it here, re-sync the affected chapter and, where the book worked round the problem, remove the work-round from `tools/sync_chapters.R`.

## Results

- **foundations/ml-journey: LASSO results change on every run.** `cv.glmnet()` (line 530) assigns cross-validation folds at random and no seed is set before it, so lambda, the LASSO forecasts, its future RMSE and its reserve ratio differ each time the post or the book chapter is rendered. (The LASSO post avoids this because its `set.seed(130)` before simulating the data also fixes the folds; the ML journey reads its data from `_sim_data.RDS` instead.) Fix: add `set.seed(...)` in the chunk immediately before the `cv.glmnet()` call. This changes the published LASSO numbers, so after re-rendering check the prose that describes them: line 991 ("the LASSO and decision tree being next on the future values", with XGBoost-500 best and the random forest worst), line 1092 (the LASSO and random forest under-predict reserves; "relatively low RMSE for the LASSO"). In the blog's current render the LASSO is second on future RMSE (3.38m, ahead of the decision tree's 3.55m); in the book's run it is third (3.76m). Then re-sync the book chapter so the two match.

## Broken links and images

- research/icnn-2024-01-explainer: the anchors `#Appendix` and `#inputparameters` do not exist. The headings' ids are `appendix` (ids are case-sensitive) and `glossary2` ("Glossary 2: Input parameters"). The book's sync script fixes both.
- research/icnn-2026-02-diagnostics-update links `SHAP1.png` and `SHAP2.png`; the files are `shap1.png` and `shap2.png`. research/icnn-2024-04-hyperparameters links `Learningrate_Loss.png`; the file is `LearningRate_Loss.png`. They display on the live blog only because the site was rendered on a case-insensitive file system; a render on Linux (or a GitHub Actions build) would break them. Rename the files or fix the links.
- foundations/python-glms (line 657) links the "updated annotated heat map" at `.../mlr-blog/post/f-05-glms/index_files/figure-html/unnamed-chunk-23-1.png`, an old path that returns 404. The figure is now `post/foundations/r-glms/index_files/figure-html/unnamed-chunk-26-1.png` (a relative link would survive future moves). The book points at the R GLM chapter's copy.
- foundations/scikitexample (line 67) links the data at `.../mlr-blog/csv/lasso_simdata3.csv`, which does not exist; the file is `documents/csv/lasso_simdata3.csv` (as line 275 has it). The book points at its own copy.
- research/giro-2021-diagnostics: `\url{https://actuariesinstitute.github.io/cookbook/docs/MLRWP_R_Lasso}` is LaTeX and does not display in HTML. Use `<https://...>`.

## Code warnings and tidying

- foundations/mlr3example (line 2006): the chunk sets `eval=FALSE` in its header and `#| eval: false` as well, so knitr warns "Duplicated chunk option(s) 'eval'". Keep one.
- research/icnn-2026-02-datastructures: `R GLM Development Suite_gmg.pptx` is an identical copy of `_CodeDataSplitsGraphs.ipynb` with the wrong name and extension. Delete it, or check whether a real slide deck was meant to be there.

## Typos

- practical-considerations/pc-considerations-p1: "expainability".

## Text about the book that goes stale when the book is published

The blog's pages describe the book as not yet including the deep-learning work ("will be added in due course", "we will be updating this later in the year", "more will be added soon"), and the NFU Mutual post refers to "Section 9 of the MLRWP Online Book". These become wrong once the December 2026 book is published. The full list, with lines, is in `CLAUDE.md` under "Blog dependencies on the book: Links from the blog to the book"; update them in the same revision, after the book is published.
