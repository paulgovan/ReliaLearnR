# Launch the Life Data Analysis Tutorial

Starts the interactive tutorial on Life Data Analysis (Weibull analysis)
with
[`learnr::run_tutorial()`](https://pkgs.rstudio.com/learnr/reference/run_tutorial.html).

## Usage

``` r
lda()
```

## Value

This function does not return a value.

## Details

**Covers:** the Weibull distribution and its parameters, fitting with
WeibullR, right-censored, interval-censored, and grouped data, MRR and
MLE estimation, goodness of fit, the Weibayes and 3-parameter Weibull
models, multi-plots, competing failure modes, and contour plots.

**Assumes:** basic R and the reliability and failure rate concepts from
[`ram()`](https://paulgovan.github.io/ReliaLearnR/reference/ram.md).

**Length:** about 1-2 hours.

The tutorial can also be opened in a browser without installing R:
<https://paulgovan.shinyapps.io/LifeDataAnalysis/>.

## See also

The companion book chapter:
<https://paulgovan.github.io/ReliaLearnR/book/03-lda.html>

Other tutorials:
[`ram()`](https://paulgovan.github.io/ReliaLearnR/reference/ram.md),
[`rbd()`](https://paulgovan.github.io/ReliaLearnR/reference/rbd.md),
[`rs()`](https://paulgovan.github.io/ReliaLearnR/reference/rs.md),
[`rt()`](https://paulgovan.github.io/ReliaLearnR/reference/rt.md)

## Examples

``` r
if (interactive()) {
  lda()
}
```
