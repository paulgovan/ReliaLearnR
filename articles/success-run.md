# How to Plan a Zero-Failure (Success-Run) Test

This guide shows how to work out how many units to test, or for how
long, to demonstrate a reliability target at a chosen confidence level,
and what you can claim once the test is done. It covers pass/fail items,
such as a relief valve that must open on demand, and items whose life is
measured in time.

**You need:**

- Base R. Step 5 also uses the ReliaGrowR package, which is installed
  with ReliaLearnR.
- A reliability target, such as 95%, and a confidence level, such as
  90%.
- For time-based items, a mission time and an assumption about how the
  failure rate changes with age.

For how demonstration tests fit into a test program, see the
[demonstration tests
section](https://paulgovan.github.io/ReliaLearnR/book/04-rt.html#sec-rt-demonstration)
of the Reliability Growth chapter in the companion book.

## 1. Size a zero-failure test for a pass/fail item

A relief valve either opens on demand or it does not. To demonstrate
that it opens with reliability at least $`R`$, test $`n`$ valves. If
none fail, the target is demonstrated with confidence $`C`$ when

``` math
R^n \le 1 - C \quad\Longrightarrow\quad n = \frac{\ln(1 - C)}{\ln R},
```

rounded up. That is, a population with reliability exactly $`R`$ would
pass the test with probability no more than $`1 - C`$.

``` r

success_run_n <- function(R, C) ceiling(log(1 - C) / log(R))

n <- success_run_n(R = 0.95, C = 0.90)
n
#> [1] 45
```

To demonstrate 95% reliability with 90% confidence, 45 valves must each
open on demand, with no failures.

Check it with the binomial distribution: a population with reliability
0.95 passes the test with probability

``` r

dbinom(0, size = n, prob = 1 - 0.95)   # P(0 failures in n trials)
#> [1] 0.09944026
```

which is just below 1 - 0.90 = 0.10, as required.

The sample size grows quickly with the target:

``` r

targets <- c(0.90, 0.95, 0.99)
confs   <- c(0.80, 0.90, 0.95)
sizes <- outer(targets, confs, success_run_n)
dimnames(sizes) <- list(R = targets, C = confs)
sizes
#>       C
#> R      0.8 0.9 0.95
#>   0.9   16  22   29
#>   0.95  32  45   59
#>   0.99 161 230  299
```

## 2. Allow some failures

A zero-failure test is the smallest test, but a single failure fails it.
If you allow up to $`f`$ failures, you need more units, and the test
passes if no more than $`f`$ of them fail. Find the smallest $`n`$ for
which a population at the target reliability would show $`f`$ or fewer
failures with probability no more than $`1 - C`$:

``` r

binomial_n <- function(R, C, f = 0) {
  n <- f + 1
  while (pbinom(f, n, 1 - R) > 1 - C) n <- n + 1
  n
}

sapply(c(f0 = 0, f1 = 1, f2 = 2), binomial_n, R = 0.95, C = 0.90)
#>  f0  f1  f2 
#>  45  77 105
```

Allowing one failure raises the test from 45 to 77 valves. In exchange,
a good design is less likely to fail the test by bad luck: a population
with a true reliability of 0.98 fails each plan with probability

``` r

c(f0 = 1 - pbinom(0, binomial_n(0.95, 0.90, 0), 1 - 0.98),
  f1 = 1 - pbinom(1, binomial_n(0.95, 0.90, 1), 1 - 0.98))
#>        f0        f1 
#> 0.5971221 0.4572719
```

Even so, a design that is truly 98% reliable fails either plan about
half the time. A demonstration test passes reliably only when the design
is comfortably better than its target, so plan the test with that margin
in mind.

Choose the plan before testing, and do not change it after a failure:
continuing a zero-failure test past its first failure and re-calculating
does not demonstrate the target.

## 3. State what a test demonstrated

After the test, the lower confidence bound on the reliability is the
exact (Clopper-Pearson) bound from
[`binom.test()`](https://rdrr.io/r/stats/binom.test.html). For the
zero-failure test of step 1:

``` r

binom.test(x = n, n = n, alternative = "greater", conf.level = 0.90)$conf.int[1]
#> [1] 0.9501185
```

With zero failures this simplifies to $`(1 - C)^{1/n}`$:

``` r

(1 - 0.90)^(1 / n)
#> [1] 0.9501185
```

If a test had 2 failures in 60 trials:

``` r

binom.test(x = 58, n = 60, alternative = "greater", conf.level = 0.90)$conf.int[1]
#> [1] 0.913722
```

## 4. Size a test for a constant failure rate

For items with a constant failure rate, what matters is the **total**
test time across all units. With no failures, an MTBF of at least
$`\theta`$ is demonstrated with confidence $`C`$ after

``` math
T_{\text{total}} = -\theta \ln(1 - C)
```

unit-hours. To demonstrate an MTBF of 4,000 hours with 90% confidence:

``` r

theta <- 4000
T_total <- -theta * log(1 - 0.90)
T_total
#> [1] 9210.34
```

That is about 9,210 unit-hours with no failures: for example, 10 units
for 921 hours each. This is the zero-failure bound in [How to Fit an
Exponential Model and Put Confidence Bounds on the
MTBF](https://paulgovan.github.io/ReliaLearnR/articles/exponential-mtbf.md),
solved for the test time.

## 5. Size a test when the failure rate changes with age

If life follows a Weibull distribution with a known shape $`\beta`$,
$`n`$ units must each run without failure for

``` math
T = t_m \left( \frac{\ln(1 - C)}{n \ln R} \right)^{1/\beta},
```

where $`R`$ is the target reliability at the mission time $`t_m`$.
ReliaGrowR’s
[`rdt()`](https://paulgovan.github.io/ReliaGrowR/reference/rdt.html)
computes it. To demonstrate 90% reliability at 1,000 hours with 80%
confidence on 10 controllers with $`\beta = 2`$:

``` r

library(ReliaGrowR)

plan <- rdt(target = 0.90, mission_time = 1000, conf_level = 0.80,
            beta = 2, n = 10)
plan$Required_Test_Time
#> [1] 1235.942

1000 * (log(1 - 0.80) / (10 * log(0.90)))^(1 / 2)   # same, from the formula
#> [1] 1235.942
```

With $`\beta = 1`$ the formula reduces to step 4. With $`\beta > 1`$,
testing longer than the mission time is very effective, because each
extra hour carries more risk; with $`\beta < 1`$ it is less effective.
The result depends strongly on $`\beta`$, so take it from earlier tests
or field data on similar items.

[`rdt()`](https://paulgovan.github.io/ReliaGrowR/reference/rdt.html)
also accepts allowed failures, `f`. For $`f > 0`$ it uses the chi-square
(Poisson) form, $`n (T/t_m)^\beta = \chi^2_{C,\,2f+2} / (-2 \ln R)`$,
which is an approximation to the binomial method of step 2. Compare them
for one allowed failure:

``` r

rdt(target = 0.90, mission_time = 1000, conf_level = 0.80,
    beta = 2, n = 10, f = 1)$Required_Test_Time
#> [1] 1685.813

# Binomial: the time at which P(1 or fewer failures in 10) falls to 1 - C
uniroot(function(T) pbinom(1, 10, 1 - 0.90^((T / 1000)^2)) - (1 - 0.80),
        c(1000, 10000))$root
#> [1] 1732.006
```

The two differ by a few percent. Use the binomial result if you want the
exact plan for a fixed number of units tested without replacement.

## 6. Check the assumptions

- **Representative units.** Test units must come from the production
  process and be tested under the conditions of use. A test demonstrates
  reliability only under the conditions tested.
- **Independent trials.** For pass/fail items, each trial must be a
  fresh demand: testing the same valve 45 times is not 45 independent
  trials if wear or a shared defect could affect them all.
- **A known shape.** For time-based tests, the result is only as good as
  the assumed $`\beta`$. If $`\beta`$ is uncertain, size the test with
  the least favorable plausible value, which is the smallest $`\beta`$
  when testing beyond the mission time.

## Result

To demonstrate that a relief valve opens on demand with 95% reliability
at 90% confidence, test 45 valves with no failures, or 77 valves
allowing one failure. To demonstrate an MTBF of 4,000 hours at 90%
confidence, run about 9,210 unit-hours without failure. To demonstrate
90% reliability at 1,000 hours at 80% confidence on 10 units with
$`\beta = 2`$, run each unit for about 1,236 hours without failure.

## See also

- [How to Fit an Exponential Model and Put Confidence Bounds on the
  MTBF](https://paulgovan.github.io/ReliaLearnR/articles/exponential-mtbf.md),
  to analyze the results of a time-based test.
- ReliaGrowR’s help page:
  [`?rdt`](https://paulgovan.github.io/ReliaGrowR/reference/rdt.html).
- To learn about growth and demonstration testing step by step, run the
  tutorial with
  [`ReliaLearnR::rt()`](https://paulgovan.github.io/ReliaLearnR/reference/rt.md).
- For the theory, see the [Reliability Growth
  chapter](https://paulgovan.github.io/ReliaLearnR/book/04-rt.html) of
  the companion book.
