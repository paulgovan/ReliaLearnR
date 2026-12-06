# How to Analyze Interval (Inspection) Data

This guide shows how to fit a Weibull model when failures are found only
at inspections, so that you know each failure happened between two
inspections but not exactly when.

**You need:**

- The WeibullR package, which is installed with ReliaLearnR.
- An inspection log with one row per unit: the time of its **last
  passed** inspection, and the time of the inspection that **found it
  failed**, left blank if it has not failed yet.
- Times measured from when each unit entered service. The inspections do
  not have to follow the same schedule for every unit.

If you know the exact failure times, use [How to Fit a Weibull Model to
Failures and Suspensions from a CSV
File](https://paulgovan.github.io/ReliaLearnR/articles/weibull-suspensions.md)
instead. For the theory of censored data, see the [Life Data Analysis
chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
the companion book.

``` r

library(WeibullR)
```

## 1. Read the inspection log

In this example, 16 pumps are inspected for impeller cracks roughly
every 1,000 operating hours. Read the log with
[`read.csv()`](https://rdrr.io/r/utils/read.table.html); for your own
data, pass the file name, as in `read.csv("inspections.csv")`. Blank
cells become `NA`.

``` r

inspections <- read.csv(text = "
unit,last_pass,first_fail
P-301,3770,4650
P-302,5470,
P-303,2810,3740
P-304,5660,
P-305,5930,
P-306,1060,1870
P-307,4730,5860
P-308,3860,4730
P-309,1100,1970
P-310,5070,
P-311,4500,5500
P-312,3020,3990
P-313,1130,2020
P-314,1120,2020
P-315,2180,3140
P-316,2180,3210
")
```

A unit found cracked at its first inspection has a `last_pass` of 0.

## 2. Split the log into intervals and suspensions

A unit with a `first_fail` time failed somewhere in the interval from
`last_pass` to `first_fail`. A unit without one is a suspension: all you
know is that it had not failed at its last inspection.

``` r

failed <- !is.na(inspections$first_fail)

intervals   <- data.frame(left  = inspections$last_pass[failed],
                          right = inspections$first_fail[failed])
suspensions <- data.frame(time  = inspections$last_pass[!failed],
                          event = 0)

c(failures = nrow(intervals), suspensions = nrow(suspensions))
#>    failures suspensions 
#>          12           4
```

Check that every interval runs forward in time before you fit:

``` r

stopifnot(all(intervals$left >= 0), all(intervals$left < intervals$right))
```

If many units share the same inspection schedule, you can record each
distinct interval once, with a `qty` column giving the number of units,
in both data frames. WeibullR treats each row as `qty` units.

## 3. Fit the model

Pass the suspensions as the data and the intervals with the `interval`
argument, then fit by maximum likelihood. Rank regression is not
available for interval data:
[`wblr.fit()`](https://rdrr.io/pkg/WeibullR/man/wblr.fit.html) stops
with an error if you ask for it.

``` r

obj <- wblr(suspensions, interval = intervals)
obj <- wblr.fit(obj, method.fit = "mle")
obj <- wblr.conf(obj, method.conf = "lrb")
plot(obj, main = "Impeller Cracks Found at Inspection")
```

![Weibull probability plot with each inspection interval drawn as a
horizontal line, the fitted line, and its confidence
bounds](interval-data_files/figure-html/unnamed-chunk-5-1.png)

Each inspection interval is drawn as a dashed horizontal line, from the
last passed inspection to the one that found the crack. The fitted line
should pass through or near most of them.

## 4. Read the parameters

``` r

beta <- unname(obj$fit[[1]]$beta)
eta  <- unname(obj$fit[[1]]$eta)
c(beta = beta, eta = eta)
#>        beta         eta 
#>    1.976968 4648.276942
```

## 5. Answer reliability questions

``` r

# Probability that a pump runs 2,000 hours without an impeller crack
pweibull(2000, shape = beta, scale = eta, lower.tail = FALSE)
#> [1] 0.8279846

# Time by which 10% of pumps are expected to have a crack (B10 life)
qweibull(0.10, shape = beta, scale = eta)
#> [1] 1489.149
```

The confidence bounds that
[`wblr.conf()`](https://rdrr.io/pkg/WeibullR/man/wblr.conf.html) added
are stored in `obj$fit[[1]]$conf[[1]]$bounds`, one row per
unreliability.

## 6. Do not use the inspection time as the failure time

A common shortcut is to treat each crack as if it happened at the
inspection that found it. That ignores the time the crack went
undetected, so every life is too long:

``` r

shortcut <- MLEw2p(intervals$right, suspensions$time)
rbind(interval_fit = c(beta = beta, eta = eta),
      shortcut     = unname(shortcut[c("Beta", "Eta")]))
#>                  beta      eta
#> interval_fit 1.976968 4648.277
#> shortcut     2.460725 4952.874
```

Here the shortcut overstates $`\eta`$ by about 7% and makes the failures
look more tightly grouped (a larger $`\beta`$) than the data show.

## Result

With 12 cracks found at inspection and 4 pumps uncracked, the pumps have
$`\hat\beta =`$ 1.98 and $`\hat\eta =`$ 4,648 hours. A pump runs 2,000
hours without a crack with probability 0.83, and 10% of pumps are
expected to have a crack by 1,489 hours.

The longer the inspection interval compared with the lives, the less the
data can say: shorter or better-timed inspections narrow the bounds.

## See also

- WeibullR’s help pages:
  [`?wblr`](https://rdrr.io/pkg/WeibullR/man/wblr.html) (the `interval`
  argument),
  [`?wblr.fit`](https://rdrr.io/pkg/WeibullR/man/wblr.fit.html), and
  [`?wblr.conf`](https://rdrr.io/pkg/WeibullR/man/wblr.conf.html).
- To learn life data analysis step by step, including interval data, run
  the tutorial with
  [`ReliaLearnR::lda()`](https://paulgovan.github.io/ReliaLearnR/reference/lda.md).
- For the theory, see the [Life Data Analysis
  chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
  the companion book.
