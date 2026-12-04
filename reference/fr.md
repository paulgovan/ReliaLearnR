# Failure rate (lambda)

Computes the failure rate as the number of failures per unit of
operating time: `sum(failures) / sum(totalTime)`.

## Usage

``` r
fr(failures, totalTime)
```

## Arguments

- failures:

  Numeric scalar or numeric vector of failure counts (non-negative).

- totalTime:

  Numeric scalar or numeric vector of total operating times.

## Value

Numeric scalar: failures per unit of `totalTime`.

## Details

Inputs must be non-negative and contain no `NA` values, and vectors must
have the same length unless one is a scalar. An error is raised if
`sum(totalTime)` is zero. Zero failures gives a rate of 0.

## See also

Other ram-helpers:
[`avail()`](https://paulgovan.github.io/ReliaLearnR/reference/avail.md),
[`mtbf()`](https://paulgovan.github.io/ReliaLearnR/reference/mtbf.md),
[`mttf()`](https://paulgovan.github.io/ReliaLearnR/reference/mttf.md),
[`rel()`](https://paulgovan.github.io/ReliaLearnR/reference/rel.md)

## Examples

``` r
fr(75, 5000)
#> [1] 0.015
fr(c(10,5), c(1000,2000))
#> [1] 0.005
```
