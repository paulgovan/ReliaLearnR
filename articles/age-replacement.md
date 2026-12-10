# How to Find the Optimal Preventive Replacement Interval

This guide shows how to find the age at which to replace a part before
it fails so that the long-run cost per operating hour is as low as
possible, and how to tell whether preventive replacement pays off at
all.

**You need:**

- Base R only.
- A Weibull model of the part’s life: its shape $`\beta`$ and scale
  $`\eta`$. To fit one, see [How to Fit a Weibull Model to Failures and
  Suspensions](https://paulgovan.github.io/ReliaLearnR/articles/weibull-suspensions.md).
- The cost of a planned replacement, and the cost of a replacement after
  a failure. The failure cost must include everything a failure adds:
  downtime, lost production, emergency labor, and damage to other parts.

For why preventive replacement helps only parts that wear out, see the
[bathtub curve
section](https://paulgovan.github.io/ReliaLearnR/book/01-ram.html#sec-ram-bathtub)
of the RAM chapter in the companion book.

## 1. Set the inputs

A pump’s seals follow a Weibull distribution with $`\beta = 2.2`$ and
$`\eta = 5{,}266`$ operating hours. A planned seal change costs \$2,000.
A seal that fails in service costs \$15,000, mostly in lost production:

``` r

beta <- 2.2
eta  <- 5266
Cp   <- 2000     # cost of a planned replacement
Cf   <- 15000    # cost of a replacement after a failure
```

## 2. Write the cost per operating hour

Under an **age replacement** policy, each part is replaced when it fails
or when it reaches age $`T`$, whichever comes first. Each replacement
starts a new cycle. A cycle ends in a planned replacement with
probability $`R(T)`$ and in a failure with probability $`1 - R(T)`$, and
its expected length is the area under the reliability curve up to $`T`$.
The long-run cost per operating hour is the expected cost of a cycle
divided by its expected length:

``` math
C(T) = \frac{C_p\,R(T) + C_f\,\bigl(1 - R(T)\bigr)}{\int_0^T R(t)\,dt}
```

``` r

R <- function(t, beta, eta) pweibull(t, beta, eta, lower.tail = FALSE)

cost_rate <- function(T, beta, eta, Cp, Cf) {
  cycle_cost   <- Cp * R(T, beta, eta) + Cf * (1 - R(T, beta, eta))
  cycle_length <- integrate(R, 0, T, beta = beta, eta = eta)$value
  cycle_cost / cycle_length
}
cost_rate <- Vectorize(cost_rate, "T")
```

## 3. Plot the curve and find the minimum

Plot the cost rate first. Its minimum can be shallow, and a plot shows
where to look:

``` r

T_grid <- seq(200, 3 * eta, length.out = 300)
cr     <- cost_rate(T_grid, beta, eta, Cp, Cf)
T_grid[which.min(cr)]
#> [1] 2078.02
```

Then refine the minimum with
[`optimize()`](https://rdrr.io/r/stats/optimize.html), searching near
the best grid point:

``` r

T_best <- T_grid[which.min(cr)]
opt <- optimize(cost_rate, interval = c(T_best / 2, T_best * 2),
                beta = beta, eta = eta, Cp = Cp, Cf = Cf)
T_opt    <- opt$minimum
cost_opt <- opt$objective
c(T_opt = T_opt, cost_per_hour = cost_opt)
#>         T_opt cost_per_hour 
#>   2089.084358      1.790834
```

Searching a wide interval directly can stop at a false minimum where the
curve is nearly flat, which is why the grid comes first.

## 4. Compare with running to failure

If parts are never replaced early, every cycle ends in a failure and
lasts one MTTF on average, so the cost rate is $`C_f / \text{MTTF}`$.
This is the limit of $`C(T)`$ as $`T`$ grows:

``` r

mttf     <- eta * gamma(1 + 1 / beta)
cost_rtf <- Cf / mttf
c(run_to_failure = cost_rtf, optimal = cost_opt,
  saving = 1 - cost_opt / cost_rtf)
#> run_to_failure        optimal         saving 
#>      3.2163304      1.7908340      0.4432058
```

``` r

plot(T_grid, cr, type = "l", lwd = 2,
     xlab = "Replacement age T (operating hours)", ylab = "Cost per operating hour",
     main = "Age Replacement Cost Rate")
abline(h = cost_rtf, lty = 2)
abline(v = T_opt, col = "red", lty = 3)
legend("topright", c("Age replacement", "Run to failure", "Optimum"),
       lty = c(1, 2, 3), col = c("black", "black", "red"), lwd = c(2, 1, 1))
```

![Cost per operating hour against replacement age; the curve falls to a
minimum near 2,100 hours and then rises slowly toward the run-to-failure
cost](age-replacement_files/figure-html/unnamed-chunk-7-1.png)

Replacing seals at about 2,090 hours cuts the cost per operating hour by
about 44% compared with running them to failure. At that age, 88% of
seals reach the replacement age and are changed as planned; the other
12% fail first.

## 5. Choose a practical interval

The bottom of the curve is flat, so an interval that fits the
maintenance schedule costs little more than the exact optimum. Find the
range of ages within 5% of the minimum cost:

``` r

within <- function(T) cost_rate(T, beta, eta, Cp, Cf) - 1.05 * cost_opt
range_5pct <- c(lower = uniroot(within, c(T_grid[1], T_opt))$root,
                upper = uniroot(within, c(T_opt, max(T_grid)))$root)
range_5pct
#>    lower    upper 
#> 1547.666 2831.160
```

Any replacement age from about 1,550 to 2,830 hours is within 5% of the
best cost, so align the seal change with an existing outage in that
window.

## 6. Check whether preventive replacement pays off

Preventive replacement helps only when the failure rate rises with age
**and** a failure costs clearly more than a planned replacement. Check
both:

**The shape.** With $`\beta = 1`$ the failure rate is constant, so a new
seal is no better than an old one. The cost rate then falls steadily
toward the run-to-failure cost and never has a minimum, so you should
not replace early:

``` r

cost_rate(c(1000, 5000, 20000, 100000), beta = 1, eta = eta, Cp, Cf)
#> [1] 4.664571 3.088173 2.857171 2.848462
Cf / eta   # run-to-failure cost with beta = 1
#> [1] 2.848462
```

**The cost ratio.** The smaller $`C_f / C_p`$, the smaller the saving
and the later the optimum:

``` r

ratio_table <- t(sapply(c(2, 3, 7.5, 15), function(k) {
  cr_k  <- cost_rate(T_grid, beta, eta, Cp, k * Cp)
  T_k   <- T_grid[which.min(cr_k)]
  opt_k <- optimize(cost_rate, c(T_k / 2, T_k * 2),
                    beta = beta, eta = eta, Cp = Cp, Cf = k * Cp)
  c(cost_ratio = k, T_opt = opt_k$minimum,
    saving = 1 - opt_k$objective / (k * Cp / mttf))
}))
round(ratio_table, 3)
#>      cost_ratio    T_opt saving
#> [1,]        2.0 5150.294  0.051
#> [2,]        3.0 3644.934  0.165
#> [3,]        7.5 2089.084  0.443
#> [4,]       15.0 1466.770  0.608
```

When a failure costs only twice as much as a planned change, the best
policy saves only a few percent, and the uncertainty in $`\beta`$ and
the costs can easily outweigh that.

**The uncertainty in $`\beta`$.** $`\beta`$ is estimated from data, so
repeat the calculation at the ends of its confidence interval. If the
optimum moves a lot, or the saving disappears at the low end, collect
more failure data before committing to a schedule.

## 7. Check the assumptions

- **Replacement makes the part as good as new**, and so does replacement
  after a failure.
- **Each part’s own age is tracked.** If all parts are changed together
  on a calendar schedule regardless of age (block replacement), the cost
  formula is different.
- **Failures are found at once.** For hidden failures, such as a standby
  pump that fails while idle, the right tool is an inspection interval,
  not a replacement age.
- **The costs are complete.** Underestimating the cost of a failure is
  the most common reason preventive replacement is undervalued.

## Result

For seals with $`\beta = 2.2`$ and $`\eta = 5{,}266`$ hours, a \$2,000
planned change and a \$15,000 failure, the optimal replacement age is
about 2,090 operating hours, at \$1.79 per operating hour against \$3.22
for running to failure, a saving of about 44%. Any age from about 1,550
to 2,830 hours is within 5% of the best cost. With $`\beta \le 1`$, or a
failure cost close to the planned cost, preventive replacement does not
pay.

## See also

- [How to Fit a Weibull Model to Failures and
  Suspensions](https://paulgovan.github.io/ReliaLearnR/articles/weibull-suspensions.md),
  to estimate $`\beta`$ and $`\eta`$.
- [How to Compute a B10 Life with Confidence
  Bounds](https://paulgovan.github.io/ReliaLearnR/articles/b10-bounds.md),
  for the bounds to use in the sensitivity check.
- For the theory, see the [RAM
  chapter](https://paulgovan.github.io/ReliaLearnR/book/01-ram.html) and
  the [Life Data Analysis
  chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html) of
  the companion book.
