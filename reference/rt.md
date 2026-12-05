# Launch the Reliability Testing Tutorial

Starts the interactive tutorial on Reliability Testing with
[`learnr::run_tutorial()`](https://pkgs.rstudio.com/learnr/reference/run_tutorial.html).

## Usage

``` r
rt()
```

## Value

This function does not return a value.

## Details

**Covers:** reliability growth analysis with ReliaGrowR (the Duane and
Crow-AMSAA models, piecewise NHPP and change point detection,
forecasting, and demonstration test planning) and accelerated life
testing with WeibullR.ALT (acceleration factors, the Arrhenius and Power
Law models, estimating the activation energy, and relationship plots).

**Assumes:** basic R and Weibull fitting from
[`lda()`](https://paulgovan.github.io/ReliaLearnR/reference/lda.md).

**Length:** about 1-2 hours.

The tutorial can also be opened in a browser without installing R:
<https://paulgovan.shinyapps.io/ReliabilityTesting/>.

## See also

The companion book chapters on reliability growth and accelerated life
testing: <https://paulgovan.github.io/ReliaLearnR/book/04-rt.html> and
<https://paulgovan.github.io/ReliaLearnR/book/05-alt.html>

Other tutorials:
[`lda()`](https://paulgovan.github.io/ReliaLearnR/reference/lda.md),
[`ram()`](https://paulgovan.github.io/ReliaLearnR/reference/ram.md),
[`rbd()`](https://paulgovan.github.io/ReliaLearnR/reference/rbd.md),
[`rs()`](https://paulgovan.github.io/ReliaLearnR/reference/rs.md)

## Examples

``` r
if (interactive()) {
  rt()
}
```
