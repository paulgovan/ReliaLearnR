# Writing a learnr tutorial

Each tutorial is a single R Markdown file, `inst/tutorials/<id>/<id>.Rmd`, rendered with `runtime: shiny_prerendered`. `<id>` is a short lowercase acronym (ram, rbd, lda, rt, rs), and it is also the launcher's name. `inst/tutorials/rbd/rbd.Rmd` is a good model to read before you start.

## Contents

1. Structure of a tutorial
2. Quizzes
3. Exercises
4. Interactive widgets
5. Adding a new tutorial to the package
6. Checking your work
7. Deployment

## 1. Structure of a tutorial

Start a new tutorial from `assets/tutorial-template.Rmd`. Every tutorial has the same outline:

- **YAML header:** `learnr::tutorial` with `progressive: true` and `allow_skip: true`, and `runtime: shiny_prerendered`.
- **`setup` chunk** (`include=FALSE`): `library(learnr)`, plus every package the tutorial uses. Each package must be listed in `DESCRIPTION`: under Imports if the tutorial can't run without it (as with WeibullR, WeibullR.ALT and ReliaGrowR), or under Suggests if it's optional. Ask the maintainer before adding a new dependency.
- **`## Introduction`:**
  - the scenario, in the second person ("you are the reliability engineer for…");
  - a bullet list of what the learner will do, one bullet per topic;
  - the time it takes and what it assumes the learner knows;
  - a link to the matching book chapter for the theory.
- **One `##` section per topic.** These headings become the learnr topic list, and book chapters refer to them by name ("the *Forecast Failures* topic of the `rt()` tutorial"), so keep them short and stable. A typical topic has:
  - a short explanation and the key formula;
  - `### Example: …`, a worked example in the scenario, with visible code;
  - a sentence after the output saying what the result means;
  - a quiz, an exercise, or both.
- **`## Summary`:**
  - "Congratulations on completing the … tutorial! You have:" followed by one bullet per topic;
  - a **Key formulas** list;
  - a link to the book chapter;
  - a pointer to the next tutorial in the recommended order (ram → rbd → lda → rt → rs).
- **`### References`:** every source cited, including the R packages used.

Keep it to about 1–2 hours of work. Use one scenario throughout, so each topic builds on numbers the learner has already met.

## 2. Quizzes

Put a topic's questions in a `quiz()` chunk named `quiz-<topic>` with `echo=FALSE`, after the material it tests. A subsection that teaches something new can have its own quiz chunk:

```r
quiz(caption = "Quiz: Series Systems",
  question("Four parts in series have reliabilities 0.99, 0.97, 0.95 and 0.93. What is the system reliability?",
    answer("0.848", correct = TRUE,
           message = "Correct! 0.99 × 0.97 × 0.95 × 0.93 = 0.848."),
    answer("0.960", message = "That is the average, not the product."),
    answer("0.93",  message = "A series system is less reliable than its weakest part, not equal to it."),
    random_answer_order = TRUE,
    allow_retry = TRUE
  )
)
```

- Give **every** answer a `message`. For wrong answers, name the likely mistake ("That is the average, not the product."). The correct answer's message starts with "Correct!" and shows the calculation.
- Make wrong answers the results of real mistakes, such as a forgotten step, the wrong formula or confusing two quantities, not random numbers.
- Compute every numeric answer in R before you write it down.
- Always set `random_answer_order = TRUE` and `allow_retry = TRUE`.

## 3. Exercises

An exercise is three chunks with matching labels:

````
```{r ex-series, exercise=TRUE}
R_line <- c(0.98, 0.96, 0.99, 0.94, 0.97)

```

```{r ex-series-hint}
# Multiply the reliabilities together:
# prod(R_line)
```

```{r ex-series-solution}
R_line <- c(0.98, 0.96, 0.99, 0.94, 0.97)
prod(R_line)  # 0.849
```
````

- Labels are `ex-<topic>`, `ex-<topic>-hint` and `ex-<topic>-solution`. Every label in the file must be unique.
- **An exercise chunk can't see objects from earlier chunks** (only those created in the `setup` chunk), so define the data it needs inside the exercise chunk, and again in the solution.
- The hint names the function and shows its use as a comment, without giving the whole answer.
- The solution ends with the expected value as a comment. Write the same value in the text after the exercise ("When you are done, you should see about…"), so learners can check their work.
- Put the exercise under a `### Exercise: …` heading, with one paragraph saying what to compute, in the scenario.

## 4. Interactive widgets

Sliders and plots that respond to them use a UI chunk plus a `context="server"` chunk:

````
```{r echo=FALSE}
sliderInput("n_comp", "Number of parallel parts:", min = 1, max = 8, value = 2, step = 1)
plotOutput("parallelPlot")
```

```{r context="server"}
output$parallelPlot <- renderPlot({
  # draw using input$n_comp
})
```
````

Input and output IDs must be unique across the whole tutorial. Follow each widget with a sentence saying what the learner should notice.

## 5. Adding a new tutorial to the package

A new tutorial touches all of these files. Leaving one out is the usual reason a tutorial doesn't appear on the website or fails `R CMD check`.

| File | Change |
|---|---|
| `inst/tutorials/<id>/<id>.Rmd` | The tutorial |
| `R/<id>.R` | The launcher, from `assets/launcher-template.R`. Then run `devtools::document()` and commit the regenerated `man/` files and `NAMESPACE` |
| `tests/testthat/test-launchers.R` | An interactive-only test, following the existing ones |
| `_pkgdown.yml` | Add `<id>` to the "Tutorial launchers" `contents` in the recommended order. Don't add the `tutorials:` entry yet: pkgdown fails on an entry without a `url`, and the URL exists only after the maintainer deploys. Mention in the pull request that it's still to add |
| `README.Rmd` | A row in the tutorials table, and update the tutorial count in the text. Rebuild `README.md` with `devtools::build_readme()` |
| `.Rbuildignore` | `^inst/tutorials/<id>/rsconnect$`, so deploy records stay out of the package |
| `DESCRIPTION` | Any new package the tutorial needs |
| `NEWS.md` | A bullet describing the tutorial, under a `# ReliaLearnR (development version)` section if the top version is already released |
| The matching book chapter | An *Interactive Tutorial* callout pointing to `ReliaLearnR::<id>()` (see `book-chapter.md`) |

## 6. Checking your work

Render the tutorial and read every section:

```r
rmarkdown::render("inst/tutorials/<id>/<id>.Rmd")   # or: learnr::run_tutorial("<id>", package = "ReliaLearnR") after devtools::load_all()
```

- Check that the render gives no errors or warnings.
- Run each exercise's solution and compare its output with the value in the text.
- Answer each quiz question both ways: the right answer should say "Correct!", and each wrong answer's message should make sense for that mistake.
- Make plots readable at the tutorial's wide, short plot size: legends shouldn't cover data. Tutorials appear only on screen, so they can use color freely, but if a plot also appears in the book, use the same black-and-white-friendly version in both.
- The rendered `.html` and `_files/` are ignored by git. Don't force-add them.

## 7. Deployment

The maintainer deploys tutorials to shinyapps.io by hand (they are split across two accounts), so a change reaches the live tutorial only after a redeploy. Say in the pull request which tutorials need redeploying. The `rsconnect/` folder in each tutorial directory holds deployment records: leave it alone unless the maintainer asks.
