# How to Fit an Exponential Model and Put Confidence Bounds on the MTBF

This guide shows how to fit an exponential (constant failure rate) model
to life data, check that a constant failure rate is a reasonable
assumption, and put confidence bounds on the MTBF, so that you can
answer questions like “is our MTBF at least 4,000 hours, with 90%
confidence?”

**You need:**

- The WeibullR package, which is installed with ReliaLearnR, for the
  check in step 2. The rest uses base R.
- Either each unit’s operating time and whether it failed, or just the
  total operating time and the number of failures.
- To know how the observation ended: at a fixed time (time-terminated),
  or at a fixed number of failures (failure-terminated). Field data is
  almost always time-terminated.

For what a constant failure rate means and when it applies, see the
[probability of survival
section](https://paulgovan.github.io/ReliaLearnR/book/01-ram.html#sec-ram-probability)
of the RAM chapter in the companion book.

``` r

library(WeibullR)
```

## 1. Total the operating time and count the failures

Fourteen control boards have been in service. Seven failed; the others
are still running or were removed without failing:

``` r

failures    <- c(410, 1150, 1980, 2630, 3720, 4890, 6240)
suspensions <- c(1500, 2900, 5000, 7000, 7000, 7000, 7000)

T_total <- sum(failures, suspensions)   # total operating hours
r       <- length(failures)             # number of failures

c(T_total = T_total, r = r)
#> T_total       r 
#>   58420       7
```

Include the hours of the boards that did not fail. Leaving them out
makes the MTBF look shorter than it is.

If you only have fleet totals, for example 12 failures in 48,000
operating hours, set `T_total` and `r` directly and skip step 2: you
need individual times to check the model. To compute fleet totals from
an outage log, see [How to Compute RAM Metrics from Operating
Logs](https://paulgovan.github.io/ReliaLearnR/articles/helpers.md).

## 2. Check that a constant failure rate fits

The exponential model is a Weibull model with its shape fixed at
$`\beta = 1`$. Fit a Weibull model, then test whether freeing $`\beta`$
improves the fit by more than chance would:

``` r

wb <- MLEw2p(failures, suspensions)
wb
#>         Eta        Beta          LL 
#> 7735.029061    1.181984  -70.088620

lambda_hat <- r / T_total
ll_exp <- r * log(lambda_hat) - lambda_hat * T_total   # exponential log-likelihood

lr <- 2 * (wb[["LL"]] - ll_exp)
p_value <- pchisq(lr, df = 1, lower.tail = FALSE)
c(beta = unname(wb[["Beta"]]), LR = lr, p_value = p_value)
#>      beta        LR   p_value 
#> 1.1819837 0.2358078 0.6272505
```

This is a likelihood ratio test. A small p-value, say below 0.10, means
the data show a failure rate that rises ($`\hat\beta > 1`$) or falls
($`\hat\beta < 1`$) with age, and the exponential model does not apply:
use the Weibull fit, as in [How to Fit a Weibull Model to Failures and
Suspensions](https://paulgovan.github.io/ReliaLearnR/articles/weibull-suspensions.md).
Here $`\hat\beta \approx`$ 1.18 and the p-value is 0.63, so the data are
consistent with a constant failure rate.

A large p-value does not prove that the rate is constant. With few
failures, the test cannot tell a moderate wear-out from random failures,
so also ask whether the failure mechanism is plausibly random, as it is
for many electronic parts.

## 3. Fit the exponential model

The maximum likelihood estimates are

``` math
\hat\lambda = \frac{r}{T} \qquad \widehat{\text{MTBF}} = \frac{T}{r}.
```

``` r

mtbf_hat <- T_total / r
c(lambda = lambda_hat, MTBF = mtbf_hat)
#>       lambda         MTBF 
#> 1.198220e-04 8.345714e+03
```

To draw the fit on a probability plot, use WeibullR’s Weibayes fit with
$`\beta`$ fixed at 1. Its $`\eta`$ is the MTBF:

``` r

obj_wb  <- wblr.fit(wblr(failures, suspensions, col = "blue"), method.fit = "mle")
obj_exp <- wblr.fit(wblr(failures, suspensions, col = "red"),
                    method.fit = "weibayes", weibayes.beta = 1)
obj_exp$fit[[1]]$eta
#> [1] 8345.714

plot.wblr(list(obj_wb, obj_exp), main = "Weibull and Exponential Fits")
```

![Weibull probability plot of seven control board failures, with the
Weibull fit and the exponential fit (shape fixed at 1) as two straight
lines that cross near 5,000
hours](exponential-mtbf_files/figure-html/unnamed-chunk-5-1.png)

## 4. Put confidence bounds on the MTBF

When the observation ends at the $`r`$th failure, $`2T/\text{MTBF}`$
follows a chi-square distribution with $`2r`$ degrees of freedom, so the
bounds come from [`qchisq()`](https://rdrr.io/r/stats/Chisquare.html).
When it ends at a fixed time, the lower bound uses $`2r + 2`$ degrees of
freedom, to allow for the failure that might have come next:

| Observation ended | Lower bound | Upper bound |
|----|----|----|
| At a fixed time (time-terminated) | $`2T / \chi^2_{1-\alpha/2,\,2r+2}`$ | $`2T / \chi^2_{\alpha/2,\,2r}`$ |
| At the $`r`$th failure (failure-terminated) | $`2T / \chi^2_{1-\alpha/2,\,2r}`$ | $`2T / \chi^2_{\alpha/2,\,2r}`$ |

For a two-sided 90% interval, $`\alpha = 0.10`$:

``` r

mtbf_bounds <- function(T_total, r, conf = 0.90, type = c("time", "failure")) {
  type  <- match.arg(type)
  alpha <- 1 - conf
  df_lower <- if (type == "time") 2 * r + 2 else 2 * r
  c(lower = 2 * T_total / qchisq(1 - alpha / 2, df_lower),
    upper = if (r > 0) 2 * T_total / qchisq(alpha / 2, 2 * r) else Inf)
}

ci <- mtbf_bounds(T_total, r, conf = 0.90, type = "time")
ci
#>     lower     upper 
#>  4443.223 17782.157
```

Check the time-terminated interval against base R’s exact Poisson test,
which bounds the failure rate:

``` r

1 / rev(poisson.test(r, T_total, conf.level = 0.90)$conf.int)
#> [1]  4443.223 17782.157
```

The interval is wide, from about 4,443 to 17,782 hours, because 7
failures carry little information. Its width shrinks roughly as
$`1/\sqrt{r}`$.

## 5. State a one-sided lower bound

A requirement is usually one-sided: “the MTBF is *at least* 4,000
hours”. A one-sided 95% lower bound is the lower end of the two-sided
90% interval, or directly:

``` r

conf <- 0.95
mtbf_lower <- 2 * T_total / qchisq(conf, 2 * r + 2)   # time-terminated
mtbf_lower
#> [1] 4443.223

mtbf_lower >= 4000
#> [1] TRUE
```

So, with 95% confidence, the boards’ MTBF is at least 4,443 hours, and
the 4,000-hour requirement is met.

If **no failures** have occurred, there is no point estimate, but there
is still a lower bound. With $`r = 0`$ it simplifies to
$`T / (-\ln(1 - C))`$:

``` r

2 * 20000 / qchisq(0.90, 2)    # 20,000 hours, no failures, 90% confidence
#> [1] 8685.89
20000 / -log(1 - 0.90)
#> [1] 8685.89
```

To plan how long such a test must run, see [How to Plan a Zero-Failure
(Success-Run)
Test](https://paulgovan.github.io/ReliaLearnR/articles/success-run.md).

## 6. Turn the MTBF bound into a reliability bound

Under the exponential model, $`R(t) = e^{-t/\text{MTBF}}`$, so a lower
bound on the MTBF gives a lower bound on the reliability over a mission:

``` r

mission <- 500   # hours
c(estimate    = exp(-mission / mtbf_hat),
  lower_95pct = exp(-mission / mtbf_lower))
#>    estimate lower_95pct 
#>   0.9418484   0.8935697
```

## Result

Fourteen control boards with 7 failures in 58,420 operating hours have
an estimated MTBF of 8,346 hours. A Weibull fit gives $`\hat\beta =`$
1.18, not significantly different from 1, so the exponential model is
reasonable. The two-sided 90% interval on the MTBF is 4,443 to 17,782
hours, and the one-sided 95% lower bound is 4,443 hours. A board
survives a 500-hour mission with probability at least 0.894, with 95%
confidence.

## See also

- [How to Compute RAM Metrics from Operating
  Logs](https://paulgovan.github.io/ReliaLearnR/articles/helpers.md), to
  get the total operating time and failure count from an outage log.
- [How to Plan a Zero-Failure (Success-Run)
  Test](https://paulgovan.github.io/ReliaLearnR/articles/success-run.md),
  to plan a test that demonstrates an MTBF or a reliability.
- [How to Fit a Weibull Model to Failures and
  Suspensions](https://paulgovan.github.io/ReliaLearnR/articles/weibull-suspensions.md),
  for when the failure rate is not constant.
- For the theory, see the [RAM
  chapter](https://paulgovan.github.io/ReliaLearnR/book/01-ram.html) and
  the [Life Data Analysis
  chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
  the companion book.
