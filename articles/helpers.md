# How to Compute RAM Metrics from Operating Logs

This guide shows how to turn an outage log into reliability,
availability, and maintainability (RAM) metrics: time-based reliability,
availability, MTTR, MTBF, and failure rate, for a whole fleet and for
each asset.

**You need:**

- ReliaLearnR installed, and the log and in-service data in R or in CSV
  files.
- An **outage log** with one row per outage: the asset, the type of
  outage (`failure` or `maintenance`), and its start and end times.
- The **in-service period** of each asset: when you started and stopped
  counting its time.

For what the metrics mean and when to use each, see the [RAM
chapter](https://paulgovan.github.io/ReliaLearnR/book/01-ram.html) of
the companion book.

``` r

library(ReliaLearnR)
#> 
#> Attaching package: 'ReliaLearnR'
#> The following object is masked from 'package:stats':
#> 
#>     rt
```

## 1. Read the outage log

Read the log with
[`read.csv()`](https://rdrr.io/r/utils/read.table.html). The example
below reads it from text so that it runs as is; for your own data, pass
the file name instead, as in `read.csv("outages.csv")`.

``` r

outages <- read.csv(text = "
asset,type,start,end
P-101,failure,2025-02-03 08:00,2025-02-04 14:00
P-101,maintenance,2025-06-10 07:00,2025-06-10 19:00
P-101,failure,2025-09-21 22:00,2025-09-23 10:00
P-102,maintenance,2025-03-15 07:00,2025-03-15 15:00
P-102,failure,2025-05-02 13:00,2025-05-03 01:00
P-102,failure,2025-08-11 06:00,2025-08-12 06:00
P-102,failure,2025-11-30 18:00,2025-12-01 12:00
P-103,maintenance,2025-04-22 07:00,2025-04-22 17:00
P-103,maintenance,2025-10-14 07:00,2025-10-14 17:00
P-104,failure,2025-10-05 09:00,2025-10-05 21:00
")
```

## 2. Compute each outage’s duration

Convert the times with
[`as.POSIXct()`](https://rdrr.io/r/base/as.POSIXlt.html) and take the
difference in hours. Parse the times in UTC, so that a daylight-saving
change does not add or remove an hour from an outage.

``` r

outages$start <- as.POSIXct(outages$start, tz = "UTC")
outages$end   <- as.POSIXct(outages$end,   tz = "UTC")
outages$hours <- as.numeric(difftime(outages$end, outages$start, units = "hours"))
outages[, c("asset", "type", "hours")]
#>    asset        type hours
#> 1  P-101     failure    30
#> 2  P-101 maintenance    12
#> 3  P-101     failure    36
#> 4  P-102 maintenance     8
#> 5  P-102     failure    12
#> 6  P-102     failure    24
#> 7  P-102     failure    18
#> 8  P-103 maintenance    10
#> 9  P-103 maintenance    10
#> 10 P-104     failure    12
```

Check that no duration is negative or missing before you go on: the
helper functions stop with an error if they are.

``` r

stopifnot(!anyNA(outages$hours), all(outages$hours >= 0))
```

## 3. Compute each asset’s in-service hours

List when each asset entered and left the period you are measuring.
Here, P-104 was installed on 1 July, so it has about half a year of
service.

``` r

service <- read.csv(text = "
asset,from,to
P-101,2025-01-01,2026-01-01
P-102,2025-01-01,2026-01-01
P-103,2025-01-01,2026-01-01
P-104,2025-07-01,2026-01-01
")
service$total_hours <- as.numeric(difftime(
  as.POSIXct(service$to, tz = "UTC"),
  as.POSIXct(service$from, tz = "UTC"),
  units = "hours"
))
service
#>   asset       from         to total_hours
#> 1 P-101 2025-01-01 2026-01-01        8760
#> 2 P-102 2025-01-01 2026-01-01        8760
#> 3 P-103 2025-01-01 2026-01-01        8760
#> 4 P-104 2025-07-01 2026-01-01        4416
```

## 4. Summarize the log by asset

Add up the failures, forced outage hours, and maintenance hours of each
asset. Building the table from `service$asset`, rather than from the
log, keeps assets that had no outages.

``` r

is_failure <- outages$type == "failure"
is_maint   <- outages$type == "maintenance"

sum_by_asset <- function(x) {
  totals <- tapply(x, factor(outages$asset, levels = service$asset), sum)
  as.numeric(ifelse(is.na(totals), 0, totals))
}

assets <- data.frame(
  asset         = service$asset,
  total_hours   = service$total_hours,
  failures      = sum_by_asset(is_failure),
  outage_hours  = sum_by_asset(outages$hours * is_failure),
  maint_hours   = sum_by_asset(outages$hours * is_maint)
)
assets$up_hours <- assets$total_hours - assets$outage_hours - assets$maint_hours
assets
#>   asset total_hours failures outage_hours maint_hours up_hours
#> 1 P-101        8760        2           66          12     8682
#> 2 P-102        8760        3           54           8     8698
#> 3 P-103        8760        0            0          20     8740
#> 4 P-104        4416        1           12           0     4404
```

`up_hours` is the time each asset was running. Use it, not the calendar
time, for MTBF and the failure rate.

## 5. Compute the fleet metrics

Pass whole columns to the helper functions. Each helper **adds up** its
vector inputs before dividing, so the result is one figure for the whole
fleet, weighted by each asset’s time.

``` r

fleet <- c(
  reliability  = rel(assets$outage_hours, assets$total_hours),
  availability = avail(assets$outage_hours + assets$maint_hours, assets$total_hours),
  MTTR_hours   = mean(outages$hours[is_failure]),
  MTBF_hours   = mtbf(assets$failures, assets$up_hours),
  failure_rate = fr(assets$failures, assets$up_hours)
)
noquote(sapply(fleet, format, digits = 4))
#>  reliability availability   MTTR_hours   MTBF_hours failure_rate 
#>       0.9957       0.9944           22         5087    0.0001966
```

The failure rate is in failures per running hour, the unit of
`up_hours`.

MTTR has no helper: it is the mean duration of the failure outages, from
[`mean()`](https://rdrr.io/r/base/mean.html).

To compare designs or suppliers, you may also want the inherent
availability, $`\text{MTBF} / (\text{MTBF} + \text{MTTR})`$. It counts
only failures and repairs, and leaves out planned maintenance:

``` r

fleet[["MTBF_hours"]] / (fleet[["MTBF_hours"]] + fleet[["MTTR_hours"]])
#> [1] 0.9956942
```

## 6. Compute the metrics for each asset

To get one figure per asset instead, call the helper once per row with
[`mapply()`](https://rdrr.io/r/base/mapply.html):

``` r

assets$reliability  <- mapply(rel, assets$outage_hours, assets$total_hours)
assets$availability <- mapply(avail, assets$outage_hours + assets$maint_hours,
                              assets$total_hours)
assets$MTBF_hours   <- suppressWarnings(mapply(mtbf, assets$failures, assets$up_hours))
assets[, c("asset", "failures", "reliability", "availability", "MTBF_hours")]
#>   asset failures reliability availability MTBF_hours
#> 1 P-101        2   0.9924658    0.9910959   4341.000
#> 2 P-102        3   0.9938356    0.9929224   2899.333
#> 3 P-103        0   1.0000000    0.9977169        Inf
#> 4 P-104        1   0.9972826    0.9972826   4404.000
```

P-103 had no failures, so
[`mtbf()`](https://paulgovan.github.io/ReliaLearnR/reference/mtbf.md)
warns and returns `Inf`. That is correct, but it is not an estimate:
with no failures, you know only that its MTBF is probably longer than
its `up_hours`. Report such assets separately, or use the fleet MTBF if
the assets are alike.

## 7. Optional: turn the failure rate into probabilities

If the failure rate is roughly constant, the exponential distribution
turns it into the probability that a pump runs a given time without
failing, and into its B10 life, the time by which 10% of pumps are
expected to have failed:

``` r

lambda <- fleet[["failure_rate"]]

exp(-lambda * 720)   # probability of running 720 hours (30 days) without failure
#> [1] 0.8680309
qexp(0.10, lambda)   # B10 life, in hours
#> [1] 536.0041
```

Check that assumption before you rely on these numbers: if failures
depend on age, fit a Weibull model to the times between failures
instead, as described in the [Life Data Analysis
chapter](https://paulgovan.github.io/ReliaLearnR/book/03-lda.html).

## Result

For this log, the fleet was in forced outage 0.43% of the time and
unavailable 0.56% of the time, failed on average every 5,087 running
hours, and took 22 hours to repair.

## See also

- Reference:
  [`rel()`](https://paulgovan.github.io/ReliaLearnR/reference/rel.html),
  [`avail()`](https://paulgovan.github.io/ReliaLearnR/reference/avail.html),
  [`mtbf()`](https://paulgovan.github.io/ReliaLearnR/reference/mtbf.html),
  [`mttf()`](https://paulgovan.github.io/ReliaLearnR/reference/mttf.html),
  [`fr()`](https://paulgovan.github.io/ReliaLearnR/reference/fr.html).
- To learn these calculations step by step, run the RAM tutorial with
  [`ram()`](https://paulgovan.github.io/ReliaLearnR/reference/ram.md).
- For the theory, see the [RAM
  chapter](https://paulgovan.github.io/ReliaLearnR/book/01-ram.html) of
  the companion book.
