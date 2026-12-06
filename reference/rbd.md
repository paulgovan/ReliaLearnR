# Launch the Reliability Block Diagram Tutorial

Starts the interactive tutorial on Reliability Block Diagrams and system
reliability with
[`learnr::run_tutorial()`](https://pkgs.rstudio.com/learnr/reference/run_tutorial.html).

## Usage

``` r
rbd()
```

## Value

This function does not return a value.

## Details

**Covers:** series, parallel, mixed, and k-out-of-n systems, system
MTTF, common cause failure, an introduction to fault tree analysis, and
a case study that combines them, all following a factory's cooling-water
system.

**Assumes:** basic R and the component reliability concepts from
[`ram()`](https://paulgovan.github.io/ReliaLearnR/reference/ram.md).

**Length:** about 1-2 hours.

The tutorial can also be opened in a browser without installing R:
<https://govan.shinyapps.io/ReliabilityBlocks/>.

## See also

The companion book chapter:
<https://paulgovan.github.io/ReliaLearnR/book/02-rbd.html>

Other tutorials:
[`lda()`](https://paulgovan.github.io/ReliaLearnR/reference/lda.md),
[`ram()`](https://paulgovan.github.io/ReliaLearnR/reference/ram.md),
[`rs()`](https://paulgovan.github.io/ReliaLearnR/reference/rs.md),
[`rt()`](https://paulgovan.github.io/ReliaLearnR/reference/rt.md)

## Examples

``` r
if (interactive()) {
  rbd()
}
```
