# How to Fit a Lognormal Model and Read Its Parameters

This guide shows how to fit a lognormal model to life data with failures
and suspensions, decide whether it describes the data better than a
Weibull model, and use it to answer questions about reliability.

**You need:**

- The WeibullR package, which is installed with ReliaLearnR.
- Each unit’s operating time, and whether it failed or was suspended.
- Exact failure times.

For what the lognormal parameters mean and how its failure rate behaves,
see the [lognormal distribution
section](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html#sec-lda-lognormal)
of the Life Data Analysis chapter in the companion book.

``` r

library(WeibullR)
```

## 1. Gather the failures and suspensions

Fourteen heat exchangers were observed for 6,000 operating hours. Ten
developed a tube leak from corrosion; four were still leak-free when the
observation ended:

``` r

failures    <- c(1020, 1250, 1280, 1610, 2070, 2700, 3440, 4020, 4140, 5880)
suspensions <- c(6000, 6000, 6000, 6000)
```

Corrosion that speeds up as it deepens is a mechanism that often gives
lognormal lives, so it is worth trying a lognormal model alongside the
Weibull.

## 2. Fit both models and compare them

[`MLEln2p()`](https://rdrr.io/pkg/WeibullR/man/MLEln2p.html) fits a
2-parameter lognormal model by maximum likelihood, and
[`MLEw2p()`](https://rdrr.io/pkg/WeibullR/man/MLEw2p.html) a 2-parameter
Weibull model:

``` r

ln <- MLEln2p(failures, suspensions)
wb <- MLEw2p(failures, suspensions)
ln
#>      Mulog   Sigmalog         LL 
#>   8.174399   0.845412 -93.847686
wb
#>         Eta        Beta          LL 
#> 4929.339207    1.439966  -94.668430
```

Both models have two parameters and were fitted to the same data by the
same method, so their log-likelihoods (`LL`) can be compared directly:
the higher one fits better. Here the lognormal has `LL` = -93.85 against
-94.67 for the Weibull.

The difference is small. A difference in log-likelihood of less than
about 1 is weak evidence, so let the failure mechanism and the plots
help decide. Plot each fit on its own probability paper, where a good
fit is a straight line through the points. WeibullR draws on Weibull
paper unless you set `canvas = "lognormal"`:

``` r

obj_ln <- wblr.fit(wblr(failures, suspensions, col = "red", canvas = "lognormal"),
                   dist = "lognormal", method.fit = "mle")
plot(obj_ln, main = "Lognormal Fit to Tube Leaks")
```

![Lognormal probability plot of ten heat exchanger tube leaks with the
fitted lognormal
line](lognormal_files/figure-html/unnamed-chunk-4-1.png)

``` r

obj_wb <- wblr.fit(wblr(failures, suspensions, col = "blue"),
                   method.fit = "mle")
plot(obj_wb, main = "Weibull Fit to Tube Leaks")
```

![Weibull probability plot of the same ten tube leaks with the fitted
Weibull line](lognormal_files/figure-html/unnamed-chunk-5-1.png)

Compare the models on the risks you care about, too. If both give
similar answers over the period you need, the choice does not matter
much; if they differ, the choice matters and deserves more data:

``` r

mu    <- ln[["Mulog"]]
sigma <- ln[["Sigmalog"]]
eta   <- wb[["Eta"]]
beta  <- wb[["Beta"]]

t <- c(1000, 3000, 10000)
cbind(hours     = t,
      lognormal = plnorm(t, mu, sigma, lower.tail = FALSE),
      weibull   = pweibull(t, beta, eta, lower.tail = FALSE))
#>      hours lognormal    weibull
#> [1,]  1000 0.9329667 0.90433450
#> [2,]  3000 0.5787736 0.61314448
#> [3,] 10000 0.1102182 0.06270436
```

The two agree within the observed 6,000 hours but diverge beyond it: the
lognormal predicts more survivors at 10,000 hours. Extrapolating far
beyond the data depends on the choice of model.

## 3. Read the parameters

`Mulog` and `Sigmalog` are the mean and standard deviation of the
**logarithm** of the life:

``` r

c(mu = unname(mu), sigma = unname(sigma), median_life = exp(unname(mu)))
#>          mu       sigma median_life 
#>    8.174399    0.845412 3548.922224
```

The legend of the lognormal plot shows the same values in another form:
`mean(log)` is $`e^\mu`$ with $`\mu`$ in parentheses, and `sd(log)` is
$`e^\sigma`$ with $`\sigma`$ in parentheses.

The median life $`e^\mu`$ is the time by which half of the units are
expected to fail: about 3,550 hours. Do not read $`\mu`$ itself as a
time. A $`\sigma`$ of 0.85 is a wide spread: the middle 80% of lives run
from about 1,200 to 10,490 hours.

## 4. Answer reliability questions

Use the parameters with the lognormal functions in base R, passing
$`\mu`$ as `meanlog` and $`\sigma`$ as `sdlog`:

``` r

# Probability that a heat exchanger runs 2,000 hours without a leak
plnorm(2000, meanlog = mu, sdlog = sigma, lower.tail = FALSE)
#> [1] 0.7512294

# Time by which 10% are expected to leak (B10 life)
qlnorm(0.10, meanlog = mu, sdlog = sigma)
#> [1] 1201.06

# Probability that one leak-free at 6,000 hours lasts another 2,000
plnorm(8000, mu, sigma, lower.tail = FALSE) /
  plnorm(6000, mu, sigma, lower.tail = FALSE)
#> [1] 0.6292489
```

For confidence bounds on the B-lives, use
[`wblr.conf()`](https://rdrr.io/pkg/WeibullR/man/wblr.conf.html) with
the lognormal fit, as in [How to Compute a B10 Life with Confidence
Bounds](https://paulgovan.github.io/ReliaLearnR/articles/b10-bounds.md):

``` r

obj_ln <- wblr.conf(obj_ln, method.conf = "lrb", ci = 0.90,
                    blife.pts = c(0.01, 0.05, 0.10))
bounds <- obj_ln$fit[[1]]$conf[[1]]$bounds
bounds[bounds$unrel %in% c(0.01, 0.05, 0.10), ]
#>    unrel    Lower     Datum     Upper
#> 6   0.01 165.0004  496.5463  917.5059
#> 11  0.05 382.6460  883.4372 1431.2891
#> 14  0.10 599.1614 1201.0604 1842.9558
```

## 5. Find when the failure rate peaks

A lognormal failure rate rises to a peak and then falls. Compute it from
the density and the reliability, and find the peak:

``` r

hazard <- function(t) dlnorm(t, mu, sigma) / plnorm(t, mu, sigma, lower.tail = FALSE)

peak <- optimize(hazard, c(1, 50000), maximum = TRUE)$maximum
c(peak_hours = peak, fraction_failed = plnorm(peak, mu, sigma))
#>      peak_hours fraction_failed 
#>    3190.5100955       0.4498935
```

``` r

curve(hazard(x), from = 1, to = 20000, n = 400, lwd = 2,
      xlab = "Operating hours", ylab = "Failure rate (per hour)",
      main = "Fitted Lognormal Failure Rate")
abline(v = peak, lty = 3, col = "red")
```

![Failure rate of the fitted lognormal model against operating hours,
rising to a peak near 3,200 hours and then slowly
falling](lognormal_files/figure-html/unnamed-chunk-11-1.png)

The failure rate rises until about 3,190 hours, when about 45% of the
heat exchangers are expected to have leaked, and falls slowly after
that. Replacing tube bundles at a fixed age pays off only while the rate
is rising; beyond the peak, an old heat exchanger’s failure rate is
falling, so the case for replacing it by age weakens. To find a
replacement age, see [How to Find the Optimal Preventive Replacement
Interval](https://paulgovan.github.io/ReliaLearnR/articles/age-replacement.md),
replacing the Weibull reliability function with
`plnorm(..., lower.tail = FALSE)`.

## Result

For 14 heat exchangers with 10 tube leaks, a lognormal model fits
slightly better than a Weibull model (log-likelihood -93.85 against
-94.67), with $`\hat\mu =`$ 8.17 and $`\hat\sigma =`$ 0.85. The median
life is about 3,550 hours and the B10 life about 1,200 hours. A heat
exchanger runs 2,000 hours without a leak with probability 0.75. The
failure rate peaks at about 3,190 hours.

## See also

- WeibullR’s help pages:
  [`?MLEln2p`](https://rdrr.io/pkg/WeibullR/man/MLEln2p.html),
  [`?wblr.fit`](https://rdrr.io/pkg/WeibullR/man/wblr.fit.html) (with
  `dist = "lognormal"`), and
  [`?wblr.conf`](https://rdrr.io/pkg/WeibullR/man/wblr.conf.html).
- [How to Fit a Weibull Model to Failures and
  Suspensions](https://paulgovan.github.io/ReliaLearnR/articles/weibull-suspensions.md),
  the same task with a Weibull model.
- To compare distributions step by step, run the tutorial with
  [`ReliaLearnR::lda()`](https://paulgovan.github.io/ReliaLearnR/reference/lda.md).
- For the theory, see the [Life Data Analysis
  chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
  the companion book.
