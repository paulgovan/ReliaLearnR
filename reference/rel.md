# Reliability from outage time

Computes reliability as one minus the fraction of total time spent in
forced outage: `1 - sum(outageTime) / sum(totalTime)`, clamped to the
range 0 to 1.

## Usage

``` r
rel(outageTime, totalTime)
```

## Arguments

- outageTime:

  Numeric scalar or numeric vector of forced outage times.

- totalTime:

  Numeric scalar or numeric vector of total times (same units as
  outageTime).

## Value

Numeric scalar between 0 and 1.

## Details

Vector inputs are summed before dividing, so the result is the
reliability of the combined period. Inputs must be non-negative and
contain no `NA` values, and vectors must have the same length unless one
is a scalar. An error is raised if `sum(totalTime)` is zero.

## See also

Other ram-helpers:
[`avail()`](https://paulgovan.github.io/ReliaLearnR/reference/avail.md),
[`fr()`](https://paulgovan.github.io/ReliaLearnR/reference/fr.md),
[`mtbf()`](https://paulgovan.github.io/ReliaLearnR/reference/mtbf.md),
[`mttf()`](https://paulgovan.github.io/ReliaLearnR/reference/mttf.md)

## Examples

``` r
rel(100, 1000)
#> [1] 0.9
rel(c(10,20), c(500, 600))
#> [1] 0.9727273
```
