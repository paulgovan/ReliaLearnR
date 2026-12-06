# How to Compute k-out-of-n System Reliability

This guide shows how to compute the reliability of a k-out-of-n system:
one that works as long as at least k of its n parts work. Examples are a
cooling tower that needs 2 of its 3 fans, or a safety system that trips
on 2 out of 3 sensor votes. The steps cover identical parts, parts with
different reliabilities, reliability over time, and the mean time to
failure.

**You need:**

- Base R only. No extra packages are needed.
- The reliability of each part over the period you care about, or its
  failure rate.
- Parts that fail independently of each other, and no repair during the
  period. The last section says what to do if that is not true.

For what k-out-of-n redundancy is and where it is used, see the
[k-out-of-n
section](https://paulgovan.github.io/ReliaLearnR/book/02-rbd.html#sec-rbd-koon)
of the Reliability Block Diagrams chapter in the companion book.

## 1. Identical parts

When all n parts have the same reliability p, the number of working
parts follows a binomial distribution. The system works if at least k
parts work:

``` r

koon_identical <- function(k, n, p) 1 - pbinom(k - 1, n, p)
```

A cooling tower has 3 fans, each 99% reliable over a year, and needs 2
of them to keep the water cool:

``` r

koon_identical(k = 2, n = 3, p = 0.99)
#> [1] 0.999702
```

Check the function against the two cases you already know. With k = n,
every part must work, which is a series system. With k = 1, any one part
is enough, which is a parallel system:

``` r

c(series   = koon_identical(3, 3, 0.99), check = 0.99^3)
#>   series    check 
#> 0.970299 0.970299
c(parallel = koon_identical(1, 3, 0.99), check = 1 - 0.01^3)
#> parallel    check 
#> 0.999999 0.999999
```

## 2. Parts with different reliabilities

If the parts differ, for example a new fan and two older ones, the
binomial formula no longer applies. Build up the distribution of the
number of working parts one part at a time instead:

``` r

koon_rel <- function(k, p) {
  stopifnot(k >= 1, k <= length(p), all(p >= 0 & p <= 1))
  dist <- 1                     # P(0 working) before adding any part
  for (pi in p) {
    dist <- c(dist * (1 - pi), 0) + c(0, dist * pi)
  }
  sum(dist[(k + 1):(length(p) + 1)])   # P(at least k working)
}
```

After the loop, `dist[j + 1]` is the probability that exactly j parts
work. The function works for any n and any mix of reliabilities.

``` r

fans <- c(0.99, 0.98, 0.95)
koon_rel(2, fans)
#> [1] 0.99832
```

Check it two ways: with identical parts it must match step 1, and for
small n you can list every combination of working and failed parts:

``` r

koon_rel(2, rep(0.99, 3)) - koon_identical(2, 3, 0.99)
#> [1] 0

states <- expand.grid(rep(list(0:1), length(fans)))
probs  <- apply(states, 1, function(s) prod(ifelse(s == 1, fans, 1 - fans)))
sum(probs[rowSums(states) >= 2])
#> [1] 0.99832
```

## 3. Reliability over time

If each part has a constant failure rate $`\lambda`$, its reliability at
time t is $`p(t) = e^{-\lambda t}`$. Put that into the function to get
the system’s reliability curve. Here each fan has $`\lambda = 10^{-4}`$
failures per hour:

``` r

lambda <- 1e-4
R_sys  <- function(t) koon_identical(2, 3, exp(-lambda * t))
R_fan  <- function(t) exp(-lambda * t)

R_sys(c(100, 1000, 5000))
#> [1] 0.9997050 0.9745558 0.6573780
```

``` r

curve(R_sys(x), from = 0, to = 20000, n = 400, lwd = 2,
      xlab = "Operating hours", ylab = "Reliability",
      main = "2-out-of-3 Fans against a Single Fan")
curve(R_fan(x), add = TRUE, lty = 2, lwd = 2)
legend("topright", c("2-out-of-3", "Single fan"), lty = 1:2, lwd = 2)
```

![Reliability against operating hours for a 2-out-of-3 fan system and a
single fan; the 2-out-of-3 curve starts higher but crosses below the
single fan at about 6,900
hours](koon_files/figure-html/unnamed-chunk-9-1.png)

To find how long the system stays above a target, solve for the time
with [`uniroot()`](https://rdrr.io/r/stats/uniroot.html):

``` r

t_target <- uniroot(function(t) R_sys(t) - 0.99, c(1, 1e5))$root
t_target
#> [1] 607.0921
```

The 2-out-of-3 system stays above 99% reliability for about 607 hours,
against about 101 hours for a single fan. But the curves cross: after
about 6,931 hours, when each fan’s reliability has dropped to 0.5, the
2-out-of-3 system is *less* reliable than one fan. Redundancy without
repair helps most early in life.

## 4. Mean time to failure

For n identical parts with constant failure rate $`\lambda`$ and no
repair, the mean time to failure of a k-out-of-n system is

``` math
\text{MTTF} = \frac{1}{\lambda} \sum_{i=k}^{n} \frac{1}{i}.
```

``` r

mttf_koon <- function(k, n, lambda) sum(1 / (k:n)) / lambda
mttf_koon(2, 3, lambda)
#> [1] 8333.333
```

Check it by integrating the reliability curve, since the MTTF is the
area under it:

``` r

integrate(R_sys, 0, Inf)$value
#> [1] 8333.333
```

The 2-out-of-3 system’s MTTF, 8,333 hours, is *shorter* than a single
fan’s 10,000 hours, even though it is far more reliable early on. Quote
reliability over the mission time, not MTTF alone, when you compare
redundant designs.

## 5. Combine it with the rest of the system

A k-out-of-n group is one block in a larger reliability block diagram.
Multiply its reliability by the blocks in series with it. If the fans
are in series with a pair of parallel pumps that is about 0.974 reliable
over the same period:

``` r

pumps <- 0.974
koon_identical(2, 3, 0.99) * pumps
#> [1] 0.9737097
```

## 6. Check the assumptions

The formulas above assume:

- **Independent failures.** A shared cause, such as a common power
  supply or the same maintenance error on every fan, makes the parts
  fail together and the real reliability lower. Model it with a common
  cause factor, as in the [common cause failure
  section](https://paulgovan.github.io/ReliaLearnR/book/02-rbd.html#sec-rbd-ccf)
  of the book.
- **No load sharing.** If the surviving fans work harder and fail faster
  after one fails, the failure rate is not constant and these results
  are optimistic.
- **No repair.** If failed parts are repaired while the others run, the
  system is much more reliable over time, and you need a Markov model
  instead.
- **Active redundancy.** All parts run at once. For standby parts that
  start only when needed, the formulas differ.

## Result

A cooling tower that needs 2 of its 3 fans, each 99% reliable over a
year, is 0.999702 reliable over that year. With fans of 99%, 98% and 95%
reliability, it is 0.99832. With a fan failure rate of $`10^{-4}`$ per
hour, the system stays above 99% reliability for about 607 hours, and
its MTTF is 8,333 hours.

## See also

- To learn reliability block diagrams step by step, including k-out-of-n
  systems and common cause failures, run the tutorial with
  [`ReliaLearnR::rbd()`](https://paulgovan.github.io/ReliaLearnR/reference/rbd.md).
- [How to Compute RAM Metrics from Operating
  Logs](https://paulgovan.github.io/ReliaLearnR/articles/helpers.md), to
  estimate each part’s failure rate from field data.
- For the theory, see the [Reliability Block Diagrams
  chapter](https://paulgovan.github.io/ReliaLearnR/book/02-rbd.html) of
  the companion book.
