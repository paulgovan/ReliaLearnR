# Mean time to failure (MTTF)

Computes the mean time to failure of a non-repairable item as total
operating time divided by the number of failures:
`sum(totalTime) / sum(failures)`.

## Usage

``` r
mttf(failures, totalTime)
```

## Arguments

- failures:

  Numeric scalar or numeric vector of failure counts (non-negative).

- totalTime:

  Numeric scalar or numeric vector of total operating times.

## Value

Numeric scalar: MTTF, in the units of `totalTime`. If there are no
failures, returns `Inf` with a warning.

## Details

[`mtbf()`](https://paulgovan.github.io/ReliaLearnR/reference/mtbf.md)
uses the same calculation. Use `mttf()` for non-repairable items, which
are replaced rather than repaired, and
[`mtbf()`](https://paulgovan.github.io/ReliaLearnR/reference/mtbf.md)
for repairable items. Inputs must be non-negative and contain no `NA`
values, and vectors must have the same length unless one is a scalar. An
error is raised if `sum(totalTime)` is zero.

## See also

Other ram-helpers:
[`avail()`](https://paulgovan.github.io/ReliaLearnR/reference/avail.md),
[`fr()`](https://paulgovan.github.io/ReliaLearnR/reference/fr.md),
[`mtbf()`](https://paulgovan.github.io/ReliaLearnR/reference/mtbf.md),
[`rel()`](https://paulgovan.github.io/ReliaLearnR/reference/rel.md)

## Examples

``` r
mttf(5, 1000)
#> [1] 200
mttf(c(2,3), c(500,500))
#> [1] 200
```
