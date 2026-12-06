# How to Fit a Weibull Model to Failures and Suspensions from a CSV File

This guide shows how to fit a 2-parameter Weibull model to life data
stored in a CSV file, where some units failed and others were still
running or were removed without failing (suspensions), and how to use
the fit to answer questions about reliability.

**You need:**

- The WeibullR package, which is installed with ReliaLearnR.
- A CSV file with one row per unit: its operating time, and whether it
  failed or was suspended.
- Exact failure times. If you only know that a unit failed between two
  inspections, you have interval data, which needs a different fit.

For what the Weibull parameters mean and how to choose an estimation
method, see the [Life Data Analysis
chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
the companion book.

``` r

library(WeibullR)
```

## 1. Read the data

Read the file with
[`read.csv()`](https://rdrr.io/r/utils/read.table.html). The example
reads it from text so that it runs as is; for your own data, pass the
file name, as in `read.csv("pump-lives.csv")`.

``` r

lives <- read.csv(text = "
unit,hours,status
P-201,30,Failed
P-202,49,failed
P-203,82,Failed
P-204,90,Failed
P-205,96,Failed
P-206,100,Running
P-207,45,removed
P-208,10,Running
")
lives
#>    unit hours  status
#> 1 P-201    30  Failed
#> 2 P-202    49  failed
#> 3 P-203    82  Failed
#> 4 P-204    90  Failed
#> 5 P-205    96  Failed
#> 6 P-206   100 Running
#> 7 P-207    45 removed
#> 8 P-208    10 Running
```

Each row is one unit’s time **since it entered service**: to its
failure, or to when it was removed or the data was collected. Calendar
dates of failure are not life data: convert them to operating times
first.

## 2. Clean the status column

Status columns are often typed by hand. Make them lower case, remove
stray spaces, and map every value to either a failure or a suspension:

``` r

lives$status <- tolower(trimws(lives$status))
table(lives$status)
#> 
#>  failed removed running 
#>       5       1       2

lives$failed <- lives$status == "failed"
```

Here “running” and “removed” are both suspensions: the unit had not
failed when its time was recorded. Stop if the column holds a value you
did not expect, or if a time is missing, zero, or negative:

``` r

stopifnot(
  all(lives$status %in% c("failed", "running", "removed")),
  !anyNA(lives$hours),
  all(lives$hours > 0)
)
```

## 3. Split the times into failures and suspensions

``` r

failures    <- lives$hours[lives$failed]
suspensions <- lives$hours[!lives$failed]

c(failures = length(failures), suspensions = length(suspensions))
#>    failures suspensions 
#>           5           3
```

Keep every suspension. Dropping them makes the units look less reliable
than they are.

## 4. Fit the model

[`MLEw2p()`](https://rdrr.io/pkg/WeibullR/man/MLEw2p.html) fits a
2-parameter Weibull model by maximum likelihood, the usual choice for
small or censored samples. `bounds = TRUE` adds 90% confidence bounds,
and `show = TRUE` draws the probability plot:

``` r

fit <- MLEw2p(failures, suspensions, bounds = TRUE, show = TRUE)
```

![Weibull probability plot of five pump failures with the fitted line
and its confidence
bounds](weibull-suspensions_files/figure-html/unnamed-chunk-6-1.png)

Check that the points follow the line. Points that bend away from it
suggest that another distribution, or a 3-parameter Weibull, fits
better.

## 5. Read the parameters

The first element of the result holds the scale $`\eta`$, the shape
$`\beta`$, and the log-likelihood:

``` r

fit[[1]]
#>        Eta       Beta         LL 
#>  87.889827   3.016516 -25.131053

eta  <- fit[[1]][["Eta"]]
beta <- fit[[1]][["Beta"]]
```

For these pumps, $`\hat\beta \approx 3.0`$ (above 1, so the pumps are
wearing out) and $`\hat\eta \approx 88`$ hours (the time by which 63.2%
of pumps are expected to fail).

## 6. Answer reliability questions

Use the fitted parameters with the Weibull functions in base R:

``` r

t <- 50

# Probability that a pump survives to 50 hours
pweibull(t, shape = beta, scale = eta, lower.tail = FALSE)
#> [1] 0.8332598

# Time by which 10% of pumps are expected to fail (B10 life)
qweibull(0.10, shape = beta, scale = eta)
#> [1] 41.68197

# Probability that a pump that has run 50 hours survives another 20
pweibull(t + 20, beta, eta, lower.tail = FALSE) /
  pweibull(t, beta, eta, lower.tail = FALSE)
#> [1] 0.725487
```

The second element of the result, `fit[[2]]`, holds the confidence
bounds on the time to failure at a range of unreliabilities, including
B10 (`unrel` of 0.10). To choose the bound type and confidence level, or
to state a one-sided bound, see [How to Compute a B10 Life with
Confidence
Bounds](https://paulgovan.github.io/ReliaLearnR/articles/b10-bounds.md).

## Result

With 5 failures and 3 suspensions, the pumps have $`\hat\beta =`$ 3.02
and $`\hat\eta =`$ 87.9 hours. A pump survives 50 hours with probability
0.83, and 10% of pumps are expected to fail by 41.7 hours.

Five failures give only a rough estimate: the bounds on the plot are
wide. Estimates become dependable with about 10 to 15 failures.

## See also

- WeibullR’s help pages:
  [`?MLEw2p`](https://rdrr.io/pkg/WeibullR/man/MLEw2p.html), and
  [`?wblr`](https://rdrr.io/pkg/WeibullR/man/wblr.html) and
  [`?wblr.fit`](https://rdrr.io/pkg/WeibullR/man/wblr.fit.html) for more
  control over the fit and the plot.
- To learn life data analysis step by step, run the tutorial with
  [`ReliaLearnR::lda()`](https://paulgovan.github.io/ReliaLearnR/reference/lda.md).
- For the theory, including rank regression versus maximum likelihood,
  see the [Life Data Analysis
  chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
  the companion book.
