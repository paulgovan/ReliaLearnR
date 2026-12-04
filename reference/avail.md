# Availability from unavailable time

Computes availability as one minus the fraction of total time the item
was unavailable: `1 - sum(unavailTime) / sum(totalTime)`, clamped to the
range 0 to 1. Unavailable time includes both forced outages and planned
maintenance.

## Usage

``` r
avail(unavailTime, totalTime)
```

## Arguments

- unavailTime:

  Numeric scalar or numeric vector of unavailable times.

- totalTime:

  Numeric scalar or numeric vector of total times (same units as
  unavailTime).

## Value

Numeric scalar between 0 and 1.

## Details

Vector inputs are summed before dividing, so the result is the
availability of the combined period. Inputs must be non-negative and
contain no `NA` values, and vectors must have the same length unless one
is a scalar. An error is raised if `sum(totalTime)` is zero.

## See also

Other ram-helpers:
[`fr()`](https://paulgovan.github.io/ReliaLearnR/reference/fr.md),
[`mtbf()`](https://paulgovan.github.io/ReliaLearnR/reference/mtbf.md),
[`mttf()`](https://paulgovan.github.io/ReliaLearnR/reference/mttf.md),
[`rel()`](https://paulgovan.github.io/ReliaLearnR/reference/rel.md)

## Examples

``` r
avail(100, 1000)
#> [1] 0.9
avail(c(5,10), c(500,600))
#> [1] 0.9863636
```
