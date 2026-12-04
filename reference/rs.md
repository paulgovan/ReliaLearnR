# Launch the Repairable Systems Analysis Tutorial

Starts the interactive tutorial on Repairable Systems Analysis with
[`learnr::run_tutorial()`](https://pkgs.rstudio.com/learnr/reference/run_tutorial.html).

## Usage

``` r
rs()
```

## Value

This function does not return a value.

## Details

**Covers:** repairable and non-repairable systems, the HPP and NHPP
failure processes, the Power Law Process, NHPP and piecewise NHPP
fitting, exposure analysis, the Mean Cumulative Function, interpreting
the shape parameter, and predicting future failures, all with
ReliaGrowR.

**Assumes:** basic R, the MTBF and failure rate concepts from
[`ram()`](https://paulgovan.github.io/ReliaLearnR/reference/ram.md), and
the Crow-AMSAA model from
[`rt()`](https://paulgovan.github.io/ReliaLearnR/reference/rt.md).

**Length:** about 1-2 hours.

The tutorial can also be opened in a browser without installing R:
<https://govan.shinyapps.io/RepairableSystems/>.

## See also

The companion book chapter:
<https://paulgovan.github.io/ReliaLearnR/book/06-rs.html>

Other tutorials:
[`lda()`](https://paulgovan.github.io/ReliaLearnR/reference/lda.md),
[`ram()`](https://paulgovan.github.io/ReliaLearnR/reference/ram.md),
[`rbd()`](https://paulgovan.github.io/ReliaLearnR/reference/rbd.md),
[`rt()`](https://paulgovan.github.io/ReliaLearnR/reference/rt.md)

## Examples

``` r
if (interactive()) {
  rs()
}
```
