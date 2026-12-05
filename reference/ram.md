# Launch the RAM Analysis Tutorial

Starts the interactive tutorial on Reliability, Availability, and
Maintainability (RAM) with
[`learnr::run_tutorial()`](https://pkgs.rstudio.com/learnr/reference/run_tutorial.html).
This is the first tutorial in the series.

## Usage

``` r
ram()
```

## Value

This function does not return a value.

## Details

**Covers:** time-based reliability and availability, MTTR, MTTF, MTBF,
inherent availability, failure rate, probability of survival, \\B_n\\
life, the exponential and Weibull models, the bathtub curve, and series
and parallel system reliability.

**Assumes:** basic R. No prior reliability knowledge is needed.

**Length:** about 1-2 hours.

The tutorial can also be opened in a browser without installing R:
<https://paulgovan.shinyapps.io/RAMAnalysis/>.

## See also

The companion book chapter:
<https://paulgovan.github.io/ReliaLearnR/book/01-ram.html>

Other tutorials:
[`lda()`](https://paulgovan.github.io/ReliaLearnR/reference/lda.md),
[`rbd()`](https://paulgovan.github.io/ReliaLearnR/reference/rbd.md),
[`rs()`](https://paulgovan.github.io/ReliaLearnR/reference/rs.md),
[`rt()`](https://paulgovan.github.io/ReliaLearnR/reference/rt.md)

## Examples

``` r
if (interactive()) {
  ram()
}
```
