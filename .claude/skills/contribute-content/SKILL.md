---
name: contribute-content
description: How to add or change learning content in ReliaLearnR, meaning the interactive learnr tutorials in inst/tutorials/ and the chapters of the companion Quarto book in book/, so that it follows the project's conventions and stays in sync. Use this skill whenever someone wants to write a new tutorial or book chapter, add a section, exercise, quiz, figure or worked example to an existing one, port material between a tutorial and its chapter, or asks how to contribute content to ReliaLearnR, even if they don't say "tutorial" or "chapter" (for example "add a section on the lognormal distribution", "teach Markov models in the package", "write exercises for fault trees").
---

# Contributing tutorials and book chapters to ReliaLearnR

ReliaLearnR teaches reliability engineering with R. Its learning content comes in three kinds, following the Diátaxis framework. Each kind has a different job, so decide first which kind the new material is:

| Kind | Where it lives | Its job | Example |
|---|---|---|---|
| **Tutorial** | `inst/tutorials/<id>/<id>.Rmd`, launched by `<id>()` | Learning by doing: one running scenario, short steps, instant feedback through quizzes and exercises | `rbd()`: the reliability engineer for a factory's cooling-water system |
| **Book chapter** | `book/NN-<id>.qmd` | Explanation: why the methods work, when to use them, what their assumptions are, with worked examples and practice for print readers | Chapter 2, *Reliability Block Diagrams* |
| **How-to guide** | `vignettes/articles/<slug>.Rmd` | Steps for one specific task, with no theory | *Compute k-out-of-n system reliability* |

Topics 1–6 come in pairs: each tutorial has a matching book chapter that follows the **same scenario** (ram ↔ ch. 1, rbd ↔ ch. 2, lda ↔ ch. 3, rt ↔ ch. 4 and 5, rs ↔ ch. 6). A new topic normally needs both, and a change to one usually needs the matching change in the other. Chapters 7–10 are how-to guides for the wider package ecosystem and have no tutorial.

This skill covers tutorials and chapters. For a how-to guide, copy the structure of an existing one in `vignettes/articles/` (the goal as the title, a "You need" list, numbered steps, the result, and links), then add it to both the `navbar` How-to menu and the `articles:` index in `_pkgdown.yml`.

## Before you write

1. **Check the scope.** The book is deliberately introductory and quantitative (see the *Scope of This Book* section in `book/index.qmd`). Qualitative methods such as FMEA, risk matrices, RCM and HAZOP are out of scope. Advanced methods get a pointer to a specialist reference rather than a full treatment.
2. **Find the home.** Read the existing tutorial and chapter for the topic first. New material usually belongs as a section in an existing pair rather than as a new tutorial.
3. **Reuse the scenario.** The examples follow a small cast of equipment: a factory's pump fleet (RAM, life data), its cooling-water system (RBD), a new pump controller (growth testing, ALT), and fleets of pumps and compressors (repairable systems). Extending a scenario the reader already knows is better than inventing a new one.
4. **Open an issue for a new tutorial or chapter.** `.github/CONTRIBUTING.md` asks contributors to agree bigger changes with the maintainer first.

## Rules for all content

These rules exist because earlier reviews found mistakes that readers would have trusted.

- **Compute every number you print.** Every value in prose, a quiz answer, a solution comment or a table must come from running the code, not from memory or a textbook. Then check the rendered output against the text. Reviews of this project have repeatedly found quiz answers and claims that the installed packages didn't support.
- **Check claims against the installed packages.** Package behavior changes between versions. Before saying that a function supports a model or returns something, run it. For example, WeibullR has no `dist = "exponential"` (use Weibayes with `weibayes.beta = 1`), and ReliaGrowR's plot methods take `legend_pos`.
- **Write for engineers who are new to the topic.** Use plain words and short sentences. Define every term the first time you use it, and give the reason behind each step. Explain what a result means in the scenario, not just what the number is.
- **Give the reader practice.** Every new level-2 section of a book chapter ends with a **Review** callout (a conceptual question). A **Try It** (a hands-on problem) is extra, not a replacement. Every new tutorial topic has a quiz, an exercise, or both.
- **Keep tutorial and chapter in sync.** If you change an example, a value or a formula in one, change the other. The chapter's Try It exercises point to the matching tutorial topic by name, so keep the topic names aligned.
- **Make figures print in black and white.** The PDF book may have **no more than 50 color figures** in total (about 39 of 62 as of December 2026, and chapter 7's interactive plots don't count because they don't appear in print). Draw single-series plots in black, with gray for reference lines. When a plot has several series, tell them apart with line type (`lty`) and point shape (`pch`) as well as color. Diagram shapes should carry meaning on their own: for example, the fault tree's gates are a triangle and a house, not two diamonds. Before adding a color figure, count the book's existing ones (see `references/book-chapter.md`).
- **Cite sources.** Add each reference to `book/references.bib` and cite it as `[@key]` in the book. A tutorial lists its sources in a References section at the end.

## Workflows

- **New or changed tutorial:** read `references/tutorial.md`. Start a new tutorial from `assets/tutorial-template.Rmd`, and its launcher from `assets/launcher-template.R`.
- **New or changed book chapter:** read `references/book-chapter.md`. Start a new chapter from `assets/chapter-template.qmd`.
- **Both:** write the tutorial first, since it pins down the scenario and the numbers, then the chapter.

## Before opening a pull request

Run these from the repository root:

```r
devtools::document()   # only if you added or changed a launcher's roxygen
devtools::test()
devtools::check()      # for a new tutorial or launcher
```

Also do the following:
- Render each tutorial you changed, and every book chapter you changed (see the reference files for how), and read the output.
- Add a bullet to `NEWS.md` for anything user-facing. If the top section is a version that's already released (check `git tag`), start a new `# ReliaLearnR (development version)` section above it.
- `man/` and `NAMESPACE` are generated by roxygen **and committed**: regenerate them with `devtools::document()` and commit the result, but never edit them by hand.
- Don't commit render output. Tutorial `.html` and `_files/` are ignored by git. `book/_book/` is built and published by the `book` workflow, so if a local render changes tracked files there, revert them.
- Say in the pull request that the tutorial needs redeploying, if you changed one. The maintainer deploys tutorials to shinyapps.io by hand, so the live version changes only after that.
