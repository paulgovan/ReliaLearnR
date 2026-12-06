# How to Compute a B10 Life with Confidence Bounds

This guide shows how to compute a B10 life (the time by which 10% of
units are expected to fail) from a Weibull fit, together with confidence
bounds, and how to state a one-sided lower bound such as “with 95%
confidence, the B10 life is at least …”. The same steps work for any
other B-life, such as B1 or B5.

**You need:**

- The WeibullR package, which is installed with ReliaLearnR.
- Failure and suspension times. To get them from a CSV file, follow
  steps 1 to 3 of [How to Fit a Weibull Model to Failures and
  Suspensions from a CSV
  File](https://paulgovan.github.io/ReliaLearnR/articles/weibull-suspensions.md).

For what confidence bounds mean and why they widen with fewer failures,
see the [Life Data Analysis
chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
the companion book.

``` r

library(WeibullR)
```

## 1. Fit the Weibull model

Five pumps failed and three were suspended. Fit a 2-parameter Weibull
model by maximum likelihood:

``` r

failures    <- c(30, 49, 82, 90, 96)
suspensions <- c(100, 45, 10)

obj <- wblr(failures, suspensions)
obj <- wblr.fit(obj, method.fit = "mle")
```

## 2. Add confidence bounds

[`wblr.conf()`](https://rdrr.io/pkg/WeibullR/man/wblr.conf.html)
computes bounds on the time to failure. Set three things explicitly:

- `method.conf`: the type of bound. For a maximum likelihood fit, use
  likelihood ratio bounds, `"lrb"`. For a rank regression fit
  (`method.fit = "rr"`), use `"pivotal-rr"`.
- `ci`: the **two-sided** confidence level, here 90%.
- `blife.pts`: the unreliabilities at which you want B-lives, here 1%,
  5%, and 10%.

``` r

obj <- wblr.conf(obj, method.conf = "lrb", ci = 0.90,
                 blife.pts = c(0.01, 0.05, 0.10))
```

Always set `method.conf`. Its default, `"pivotal-rr"`, is meant for rank
regression fits.

## 3. Read the B-lives and their bounds

The bounds are stored as a table with one row per unreliability. Pick
out the rows you asked for:

``` r

bounds <- obj$fit[[1]]$conf[[1]]$bounds
blives <- bounds[bounds$unrel %in% c(0.01, 0.05, 0.10), ]
blives
#>    unrel     Lower    Datum    Upper
#> 6   0.01  3.997035 19.12692 38.56134
#> 11  0.05 11.649217 32.83319 53.07978
#> 14  0.10 18.514832 41.68197 61.54192
```

`Datum` is the point estimate, and `Lower` and `Upper` are the 90%
two-sided bounds. The B10 row matches the point estimate from the fitted
parameters:

``` r

qweibull(0.10, shape = obj$fit[[1]]$beta, scale = obj$fit[[1]]$eta)
#> [1] 41.68197
```

## 4. State a one-sided lower bound

A requirement or warranty usually needs only a lower bound: “the B10
life is at least …”. The lower limit of a two-sided 90% interval is a
**one-sided 95%** lower bound, because each tail holds 5%:

``` r

b10 <- blives[blives$unrel == 0.10, ]
b10$Lower
#> [1] 18.51483
```

So, with 95% confidence, the B10 life of these pumps is at least 18.5
hours. For a one-sided 90% bound, use `ci = 0.80` instead.

## 5. Check the bounds on the plot

The probability plot shows the bounds as curves either side of the
fitted line, and lists the B-lives in the legend as lower bound,
estimate, and upper bound. The legend’s “ssCL” is the single-sided
confidence level:

``` r

plot(obj, main = "Pump Lives with 90% Likelihood Ratio Bounds")
```

![Weibull probability plot with 90% likelihood ratio bounds and the B1,
B5 and B10 lives listed in the
legend](b10-bounds_files/figure-html/unnamed-chunk-7-1.png)

## 6. Optional: compare bound types

Different bound types give different intervals, most of all for small
samples. Fisher matrix bounds (`"fm"`) are quicker to compute but assume
the estimates are normally distributed, which is poor with few failures:

``` r

fm <- wblr.conf(obj, method.conf = "fm", ci = 0.90, blife.pts = 0.10)
fm_bounds <- fm$fit[[1]]$conf[[2]]$bounds
rbind(lrb = unlist(b10[, c("Lower", "Datum", "Upper")]),
      fm  = unlist(fm_bounds[fm_bounds$unrel == 0.10, c("Lower", "Datum", "Upper")]))
#>        Lower    Datum    Upper
#> lrb 18.51483 41.68197 61.54192
#> fm  24.48971 41.68197 70.94354
```

Report the bound type with the result, since the reader cannot otherwise
reproduce it.

## Result

From 5 failures and 3 suspensions, the pumps’ B10 life is 41.7 hours,
with a 90% likelihood ratio interval from 18.5 to 61.5 hours. With 95%
confidence, it is at least 18.5 hours.

The interval is wide because there are only 5 failures. More failures,
or a longer test that turns suspensions into failures, narrow it.

## See also

- WeibullR’s help pages:
  [`?wblr.conf`](https://rdrr.io/pkg/WeibullR/man/wblr.conf.html) and
  [`?wblr.fit`](https://rdrr.io/pkg/WeibullR/man/wblr.fit.html).
- [How to Fit a Weibull Model to Failures and Suspensions from a CSV
  File](https://paulgovan.github.io/ReliaLearnR/articles/weibull-suspensions.md)
  and [How to Analyze Interval (Inspection)
  Data](https://paulgovan.github.io/ReliaLearnR/articles/interval-data.md):
  [`wblr.conf()`](https://rdrr.io/pkg/WeibullR/man/wblr.conf.html) works
  the same way on those fits.
- For the theory, see the [Life Data Analysis
  chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
  the companion book.
