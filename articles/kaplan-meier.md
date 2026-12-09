# How to Estimate Reliability Without Assuming a Distribution

This guide shows how to estimate a reliability curve directly from life
data with the Kaplan–Meier estimator, without assuming a Weibull or any
other distribution, and how to use it to check a fitted model and to
compare two groups of units.

**You need:**

- The survival package. It is a recommended package that comes with
  every standard installation of R.
- One row per unit: its operating time, and whether it failed or was
  suspended (still running, or removed without failing).
- Exact failure times. Units must be followed from the time they entered
  service.

For failures, suspensions, and why suspensions must be kept, see the
[data censoring
section](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html#sec-lda-censoring)
of the Life Data Analysis chapter in the companion book.

``` r

library(survival)
```

## 1. Read the data

Twenty pumps at two sites have been in service for up to 6,000 hours.
For your own data, pass the file name to
[`read.csv()`](https://rdrr.io/r/utils/read.table.html):

``` r

pumps <- read.csv(text = "
unit,site,hours,status
A-01,North,1210,failed
A-02,North,1890,failed
A-03,North,2340,failed
A-04,North,2600,running
A-05,North,2950,failed
A-06,North,3400,failed
A-07,North,3800,running
A-08,North,4100,failed
A-09,North,4500,running
A-10,North,4500,running
B-01,South,1650,failed
B-02,South,2200,removed
B-03,South,3100,failed
B-04,South,3900,failed
B-05,South,4400,running
B-06,South,4800,failed
B-07,South,5300,running
B-08,South,5600,failed
B-09,South,6000,running
B-10,South,6000,running
")

pumps$failed <- pumps$status == "failed"
table(pumps$site, pumps$failed)
#>        
#>         FALSE TRUE
#>   North     4    6
#>   South     5    5
```

## 2. Estimate the reliability curve

[`Surv()`](https://rdrr.io/pkg/survival/man/Surv.html) pairs each time
with its status, and
[`survfit()`](https://rdrr.io/pkg/survival/man/survfit.html) with `~ 1`
computes the Kaplan–Meier estimate for the whole fleet:

``` r

km <- survfit(Surv(hours, failed) ~ 1, data = pumps)
summary(km)
#> Call: survfit(formula = Surv(hours, failed) ~ 1, data = pumps)
#> 
#>  time n.risk n.event survival std.err lower 95% CI upper 95% CI
#>  1210     20       1    0.950  0.0487       0.8591        1.000
#>  1650     19       1    0.900  0.0671       0.7777        1.000
#>  1890     18       1    0.850  0.0798       0.7071        1.000
#>  2340     16       1    0.797  0.0908       0.6373        0.996
#>  2950     14       1    0.740  0.1006       0.5669        0.966
#>  3100     13       1    0.683  0.1078       0.5013        0.931
#>  3400     12       1    0.626  0.1128       0.4398        0.891
#>  3900     10       1    0.564  0.1176       0.3743        0.848
#>  4100      9       1    0.501  0.1201       0.3131        0.801
#>  4800      5       1    0.401  0.1314       0.2108        0.762
#>  5600      3       1    0.267  0.1399       0.0957        0.745
```

At each failure time, the estimate drops by the fraction of the units
still running (`n.risk`) that failed then. A suspended unit counts as
running up to its suspension time and then leaves the count, so it
contributes what is known about it and nothing more. The `survival`
column is the estimated reliability, with 95% confidence bounds.

## 3. Read reliability at chosen times and B-lives

Ask for the reliability at specific times with the `times` argument:

``` r

summary(km, times = c(2000, 3000, 4000))
#> Call: survfit(formula = Surv(hours, failed) ~ 1, data = pumps)
#> 
#>  time n.risk n.event survival std.err lower 95% CI upper 95% CI
#>  2000     17       3    0.850  0.0798        0.707        1.000
#>  3000     13       2    0.740  0.1006        0.567        0.966
#>  4000      9       3    0.564  0.1176        0.374        0.848
```

Use [`quantile()`](https://rdrr.io/r/stats/quantile.html) for B-lives:
the time by which a given fraction of the units have failed. The B10
life is the 0.10 quantile, and the median life is the 0.50 quantile:

``` r

quantile(km, probs = c(0.10, 0.50))
#> $quantile
#>   10   50 
#> 1770 4800 
#> 
#> $lower
#>   10   50 
#> 1210 3400 
#> 
#> $upper
#>   10   50 
#> 3400   NA
```

The estimate is a step function, so a B-life is one of the failure
times. When the curve sits exactly at the requested level, as it does at
0.90 between 1,650 and 1,890 hours,
[`quantile()`](https://rdrr.io/r/stats/quantile.html) reports the
midpoint. An upper bound of `NA` means the data do not reach far enough
to set one.

The estimate stops at the last observed time. Kaplan–Meier cannot say
anything about reliability beyond the data; that needs a fitted
distribution.

## 4. Check a fitted Weibull model

Plot the Kaplan–Meier curve and draw a Weibull fit on top. If the fitted
curve stays within the confidence band, the data do not contradict the
model:

``` r

library(WeibullR)

wb   <- MLEw2p(pumps$hours[pumps$failed], pumps$hours[!pumps$failed])
beta <- wb[["Beta"]]
eta  <- wb[["Eta"]]
wb
#>         Eta        Beta          LL 
#> 5266.458845    2.204973 -104.531697
```

``` r

plot(km, conf.int = TRUE, mark.time = TRUE, lwd = 2,
     xlab = "Operating hours", ylab = "Reliability",
     main = "Kaplan-Meier Estimate and Weibull Fit")
curve(pweibull(x, beta, eta, lower.tail = FALSE),
      add = TRUE, col = "red", lwd = 2)
legend("bottomleft", c("Kaplan-Meier", "95% bounds", "Weibull fit"),
       col = c("black", "black", "red"), lty = c(1, 2, 1), lwd = 2)
```

![Kaplan-Meier reliability step curve for 20 pumps with its 95%
confidence band, and a smooth Weibull reliability curve that stays
inside the band](kaplan-meier_files/figure-html/unnamed-chunk-7-1.png)

The tick marks are the suspensions. Compare the two estimates at the
same times:

``` r

t <- c(2000, 3000, 4000)
cbind(hours       = t,
      kaplan_meier = summary(km, times = t)$surv,
      weibull      = pweibull(t, beta, eta, lower.tail = FALSE))
#>      hours kaplan_meier   weibull
#> [1,]  2000    0.8500000 0.8884660
#> [2,]  3000    0.7399554 0.7489063
#> [3,]  4000    0.5635045 0.5796960
```

Use the Weibull fit to extrapolate and to compute smooth B-lives; use
the Kaplan–Meier curve to check that the fit is honest about the data
you have.

## 5. Compare two groups

Put a grouping column on the right-hand side of the formula to estimate
one curve per group:

``` r

km_site <- survfit(Surv(hours, failed) ~ site, data = pumps)
km_site
#> Call: survfit(formula = Surv(hours, failed) ~ site, data = pumps)
#> 
#>             n events median 0.95LCL 0.95UCL
#> site=North 10      6   3400    2340      NA
#> site=South 10      5   5600    3900      NA
```

``` r

plot(km_site, col = c("blue", "darkgreen"), lwd = 2, mark.time = TRUE,
     xlab = "Operating hours", ylab = "Reliability",
     main = "Pump Reliability by Site")
legend("bottomleft", c("North", "South"), col = c("blue", "darkgreen"), lwd = 2)
```

![Kaplan-Meier reliability curves for the North and South sites; the
North curve drops
faster](kaplan-meier_files/figure-html/unnamed-chunk-10-1.png)

The North pumps seem to fail sooner. The log-rank test asks whether the
difference is larger than chance would produce:

``` r

lr <- survdiff(Surv(hours, failed) ~ site, data = pumps)
lr
#> Call:
#> survdiff(formula = Surv(hours, failed) ~ site, data = pumps)
#> 
#>             N Observed Expected (O-E)^2/E (O-E)^2/V
#> site=North 10        6     3.84     1.220      2.17
#> site=South 10        5     7.16     0.653      2.17
#> 
#>  Chisq= 2.2  on 1 degrees of freedom, p= 0.1
p_value <- pchisq(lr$chisq, df = 1, lower.tail = FALSE)
```

Here the p-value is 0.14: with 11 failures, the difference between the
sites is not statistically clear. Collect more data before acting on it,
or look for a physical cause, such as different duty or water quality,
that would explain it.

## Result

The 20 pumps have an estimated reliability of 0.74 at 3,000 hours (95%
bounds 0.57 to 0.97) and a median life of 4,800 hours, estimated without
assuming a distribution. A Weibull fit ($`\hat\beta =`$ 2.2,
$`\hat\eta =`$ 5,266 hours) stays within the Kaplan–Meier confidence
band. The North site’s pumps appear less reliable than the South site’s,
but the log-rank test (p = 0.14) cannot confirm the difference.

## See also

- The survival package’s help pages:
  [`?survfit`](https://rdrr.io/pkg/survival/man/survfit.html),
  [`?summary.survfit`](https://rdrr.io/pkg/survival/man/summary.survfit.html),
  [`?quantile.survfit`](https://rdrr.io/pkg/survival/man/quantile.survfit.html),
  and [`?survdiff`](https://rdrr.io/pkg/survival/man/survdiff.html).
- [How to Fit a Weibull Model to Failures and
  Suspensions](https://paulgovan.github.io/ReliaLearnR/articles/weibull-suspensions.md),
  for a parametric model that can extrapolate.
- [How to Analyze Interval (Inspection)
  Data](https://paulgovan.github.io/ReliaLearnR/articles/interval-data.md),
  for failures known only to lie between two inspections.
- For the theory of censoring and distribution fitting, see the [Life
  Data Analysis
  chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
  the companion book.
