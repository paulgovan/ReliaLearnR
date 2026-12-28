# Writing a book chapter

The companion book is a Quarto book project in `book/`. It renders to HTML, PDF and EPUB. The PDF is a print edition, so content has to work without interactivity or color. `book/02-rbd.qmd` and `book/03-lda.qmd` are good models to read before you start.

## Contents

1. Structure of a chapter
2. Try It and Review callouts
3. Cross-references, citations and index terms
4. Figures
5. Adding a new chapter to the book
6. Rendering and checking

## 1. Structure of a chapter

Start a new chapter from `assets/chapter-template.qmd`. Name the file `NN-<id>.qmd`, where `NN` is its position in the book and `<id>` matches the tutorial's id.

- **Chapter heading:** `# Title {#sec-<id>}`.
- **`## Introduction`:**
  - what the method is, with the main term in bold and marked for the index;
  - why an engineer would use it;
  - one sentence naming the scenario the examples follow ("the same scenario as the interactive tutorial");
  - an *Interactive Tutorial* callout.
- **Content sections:** `## Section Title {#sec-<id>-<slug>}`. Give every level-2 section an id, because the index and other chapters link to it. Use `###` for subsections; the book numbers only down to level 2.
- **Worked examples** with visible R code: state the question, run the code, then say in the scenario what the output means. Use `set.seed()` before any simulation.
- **`## Summary`:** **Key takeaways:** followed by one bullet per main idea, with the key formulas and cross-references to related chapters.

The chapter explains, while the tutorial drills. Spend the words on *why* a method works, *when* to use it, and *what assumptions* it makes, and on how to tell when those assumptions fail. Keep derivations short. The book is introductory, so for an advanced extension, name the method and cite a specialist text instead of teaching it.

The opening of every chapter that has a tutorial looks like this:

```markdown
::: {.callout-note}
## Interactive Tutorial

To work through these calculations step by step with instant feedback, run `ReliaLearnR::<id>()` in R, or open the [<Title> tutorial](<shinyapps URL>) in a browser.
:::
```

## 2. Try It and Review callouts

Print readers can't run the tutorials, so chapters 1–6 keep practice exercises in callouts. Keep them in step with the matching tutorial exercises.

**Try It** (`callout-note`): a short problem in the scenario. The code chunk sets up the data and leaves the calls commented out; the solution sits in a collapsed `<details>` block:

````markdown
::: {.callout-note}
## Try It

Pump P-102 has been in service for 3 years (1095 days). It was in forced outage for 6 days. Compute its time-based reliability.

You can also try this interactively in the *Availability* topic of the `ram()` tutorial.

```{r}
total_days  <- 3 * 365
outage_days <- 6
# rel(outageTime = outage_days, totalTime = total_days)
```

<details><summary>Solution</summary>
```{r}
rel(outageTime = outage_days, totalTime = total_days)
```

Time-based reliability is about 0.995.
</details>
:::
````

**Review** (`callout-tip`): a conceptual question with the answer in a collapsed block. **Every level-2 section ends with one**, including any section you add to an existing chapter. A Try It doesn't replace it, because the two do different jobs: a Try It practices the calculation, and a Review checks that the reader understood the idea.

```markdown
::: {.callout-tip}
## Review

Why is availability never higher than time-based reliability?

<details><summary>Answer</summary>
Availability also counts planned maintenance as time the item can't be used, so ...
</details>
:::
```

The topic named in a Try It ("the *Availability* topic of the `ram()` tutorial") must be an actual `##` heading in that tutorial.

## 3. Cross-references, citations and index terms

- **Cross-references:** `@sec-lda`, `@sec-rbd-koon`. Use them instead of "see above" or "in Chapter 3", so they stay correct when chapters move.
- **Citations:** add the entry to `book/references.bib` and cite it as `[@Key]`, or `@Key` in running text.
- **Index terms:** mark a term where it is defined or discussed, not every time it appears:

  ```markdown
  **[Weibull distribution]{.idx}**                          # indexed under its own text
  [MLE]{.idx key="parameter estimation!MLE"}                # filed as a subentry
  [`predict_rga()`]{.idx}                                    # shown in code font
  ```

  Don't put index marks inside headings, because LaTeX's `\index{}` breaks there. Before choosing a key, look at `book/subject-index.qmd` so the term files next to its relatives (for example `censoring!interval`). The index page is regenerated from these marks by `scripts/build-index.R` on every render. Commit the updated `book/subject-index.qmd`, and never edit it by hand.
- **Links to how-to guides** use full URLs: `https://paulgovan.github.io/ReliaLearnR/articles/<slug>.html`.

## 4. Figures

The PDF edition is printed, possibly in black and white, and has a budget of **at most 50 color figures** in total.

- **Single-series plots** go in black: `col = "black"`, or `col = "black"` on the `wblr()` object for WeibullR plots. Use gray (`"gray50"`) with `lty = 2` for reference lines.
- **Multi-series plots** must stay readable in gray: give each series its own `lty` and/or `pch` as well as its color, and include a legend. When color is the only cue (for example, plots that draw one curve per stress level), the plot needs color, so it counts toward the budget.
- **Default package plots:** ReliaGrowR plots and plain `wblr` plots are already black and gray. `MLEw2p(..., show = TRUE)` draws in green, and WeibullR.ALT draws one color per stress level. Check this in the output instead of assuming it.
- **Diagrams** (`DiagrammeR`/Graphviz) should carry meaning through shapes, not only fills.
- **htmlwidgets** (DiagrammeR, plotly, ReliaPlotR) don't render in PDF or EPUB. Either give them a static PNG for those formats, as chapter 2 does with `show_rbd()`, or take a screenshot of them during the render, as chapter 7 does with `static_plotly()`. Chapter 7 needs the `webshot2` package and Chrome (or `quarto install chrome-headless-shell`). Its plots print in gray unless the chunk sets `#| print_color: true`. Chapter 2 creates its PNGs in `book/images/` only when they're missing, so after changing a diagram, delete its PNG, render, and commit the new image.
- Keep legends off the data, at both the HTML and the PDF figure size.

**Counting color figures.** Before adding a color figure, check the current total. One quick way:
1. Use `knitr::purl()` to extract each chapter's R code.
2. Run it with a `png()` device so every figure is saved as a file.
3. Count the images in which more than a trace of pixels have `max(R,G,B) − min(R,G,B) > 0.15`.

Remember that chapter 7's plots count only if their chunk sets `print_color: true` (six do), and that WeibullR.ALT's `alt.make()` and `alt.parallel()` each draw a figure unless their `view_*` argument is `FALSE`.

## 5. Adding a new chapter to the book

| File | Change |
|---|---|
| `book/NN-<id>.qmd` | The chapter |
| `book/_quarto.yml` | Add it to `chapters:` under the right `part:` ("Understanding Reliability Analysis" for methods, "How-To Guides" for ecosystem guides) |
| `book/index.qmd` | Add it to **Chapter Overview**. If it needs a new package, add that package to **Installation** too |
| `book/abstracts.md` | A `## Chapter N: Title` section with a standalone abstract (see below) |
| `book/references.bib` | New references |
| `book/99-glossary.qmd` | New symbols or formulas, linked with `@sec-<id>` |
| `book/98-appendix.qmd` | New R functions, in the table for their package, with the chapter number |
| `book/subject-index.qmd` | Regenerated automatically; commit it |
| The matching tutorial | Its Introduction and Summary link to the chapter: `https://paulgovan.github.io/ReliaLearnR/book/NN-<id>.html` |

**Abstracts.** `book/abstracts.md` is not part of the rendered book. It holds one self-contained abstract per chapter, for use wherever a chapter is listed. Write each as one paragraph covering what the chapter covers, the methods, the scenario and the packages used. Leave out cross-references, citations and index marks, because the abstract must make sense on its own. When you change what a chapter covers, update its abstract in the same pull request.

## 6. Rendering and checking

Quarto comes with RStudio, or can be installed from quarto.org. From the repository root:

```bash
quarto render book/03-lda.qmd --to html    # one chapter, fast
quarto render book/                        # the whole book, all formats (the PDF needs TinyTeX)
```

- Open the rendered chapter from `book/_book/` and read it through.
- Check that every number in the text matches the output.
- Check that every `@sec-` reference resolved: an unresolved one shows as `?@sec-...`.
- Check that the render gave no warnings.
- `book/_book/` is built and published by the `book` workflow on GitHub, and some files in it are tracked in git. After a local render, revert anything it changed there (`git checkout -- book/_book`) and delete new untracked files, so the pull request contains only your source changes and the regenerated `subject-index.qmd`.
