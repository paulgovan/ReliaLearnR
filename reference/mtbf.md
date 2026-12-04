# Mean time between failures (MTBF)

Computes the mean time between failures of a repairable item as total
operating time divided by the number of failures:
`sum(totalTime) / sum(failures)`.

## Usage

``` r
mtbf(failures, totalTime)
```

## Arguments

- failures:

  Numeric scalar or numeric vector of failure counts (non-negative).

- totalTime:

  Numeric scalar or numeric vector of total operating times.

## Value

Numeric scalar: MTBF, in the units of `totalTime`. If there are no
failures, returns `Inf` with a warning.

## Details

[`mttf()`](https://paulgovan.github.io/ReliaLearnR/reference/mttf.md)
uses the same calculation. Use `mtbf()` for repairable items, which are
restored to service after each failure, and
[`mttf()`](https://paulgovan.github.io/ReliaLearnR/reference/mttf.md)
for non-repairable items. Inputs must be non-negative and contain no
`NA` values, and vectors must have the same length unless one is a
scalar. An error is raised if `sum(totalTime)` is zero.

## See also

Other ram-helpers:
[`avail()`](https://paulgovan.github.io/ReliaLearnR/reference/avail.md),
[`fr()`](https://paulgovan.github.io/ReliaLearnR/reference/fr.md),
[`mttf()`](https://paulgovan.github.io/ReliaLearnR/reference/mttf.md),
[`rel()`](https://paulgovan.github.io/ReliaLearnR/reference/rel.md)

## Examples

``` r
mtbf(5, 1000)
#> [1] 200
mtbf(c(2,3), c(500,500))
#> [1] 200
```
