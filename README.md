
<!-- README.md is generated from README.Rmd. Please edit that file -->

# ReliaLearnR <a href="https://paulgovan.github.io/ReliaLearnR/"><img src="man/figures/logo.png" align="right" height="136" alt="ReliaLearnR website" /></a>

<!-- badges: start -->

[![Project Status: Active – The project has reached a stable, usable
state and is being actively
developed.](https://www.repostatus.org/badges/latest/active.svg)](https://www.repostatus.org/#active)
[![CRAN
status](https://www.r-pkg.org/badges/version/ReliaLearnR)](https://CRAN.R-project.org/package=ReliaLearnR)
[![R-CMD-check](https://github.com/paulgovan/ReliaLearnR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/paulgovan/ReliaLearnR/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/paulgovan/ReliaLearnR/graph/badge.svg)](https://app.codecov.io/gh/paulgovan/ReliaLearnR)
[![](http://cranlogs.r-pkg.org/badges/last-month/ReliaLearnR)](https://cran.r-project.org/package=ReliaLearnR)
[![](http://cranlogs.r-pkg.org/badges/grand-total/ReliaLearnR)](https://cran.r-project.org/package=ReliaLearnR)
[![DOI](https://jose.theoj.org/papers/10.21105/jose.00302/status.svg)](https://doi.org/10.21105/jose.00302)
<!-- badges: end -->

Welcome to **ReliaLearnR!** This package provides interactive learning
modules on fundamental concepts in reliability analysis. The modules are
built using the `learnr` package and cover topics such as life data
analysis, reliability testing, repairable systems analysis, reliability
block diagrams, and reliability, availability, and maintainability (RAM)
concepts. The package also includes helper functions for common RAM
calculations.

## Installation

To install ReliaLearnR in R:

``` r
install.packages('ReliaLearnR')
```

To install the development version:

``` r
# install.packages("pak")
pak::pak("paulgovan/ReliaLearnR")
```

Note: You may be prompted to update dependent packages before
installing. To do so, type 1 (All) when prompted.

## Recommended Background

ReliaLearnR is designed for students and professionals who are
interested in learning the fundamentals of reliability analysis. No
prior experience is required, but a basic understanding of R and
statistics is helpful. For a complete beginners’ guide to R, check out
the resources at <https://education.rstudio.com/learn/beginner/>.

## Where to Start

The documentation is organized by what you want to do. Each kind has its
own menu on the [website](https://paulgovan.github.io/ReliaLearnR/):

| If you want to… | Go to |
|----|----|
| **Learn** reliability analysis step by step | **Tutorials**: the [interactive tutorials](#tutorials) below |
| **Do** a specific task with your own data, such as computing availability or fitting a Weibull model | **How-to guides**: [step-by-step guides](https://paulgovan.github.io/ReliaLearnR/articles/) for common tasks |
| **Look up** a function and its arguments | **Reference**: the [function reference](https://paulgovan.github.io/ReliaLearnR/reference/) |
| **Understand** the theory behind the methods | **Explanation**: the [companion book](https://paulgovan.github.io/ReliaLearnR/book/) |

## Tutorials

The package includes five interactive tutorials. Each one was originally
taught as a 1–2 hour workshop and can be worked through at your own
pace. They are listed in the recommended order. Launch one from R, or
open it in a browser without installing anything:

| Tutorial | Launch in R | Open in a browser |
|----|----|----|
| Reliability, Availability, and Maintainability (RAM) | `ram()` | [RAMAnalysis](https://paulgovan.shinyapps.io/RAMAnalysis/) |
| Reliability Block Diagrams | `rbd()` | [ReliabilityBlocks](https://govan.shinyapps.io/ReliabilityBlocks/) |
| Life Data Analysis | `lda()` | [LifeDataAnalysis](https://paulgovan.shinyapps.io/LifeDataAnalysis/) |
| Reliability Testing | `rt()` | [ReliabilityTesting](https://paulgovan.shinyapps.io/ReliabilityTesting/) |
| Repairable Systems Analysis | `rs()` | [RepairableSystems](https://govan.shinyapps.io/RepairableSystems/) |

``` r
library(ReliaLearnR)
ram()
```

![Screenshot of the Life Data Analysis tutorial showing its topic list
and learning
objectives](https://github.com/paulgovan/ReliaLearnR/blob/master/inst/paper/ReliaLearnR.png?raw=true)<!-- -->

## Helper Functions

The package also exports five functions for common RAM calculations,
which can be used independently of the tutorials:

| Function  | Computes                                          |
|-----------|---------------------------------------------------|
| `rel()`   | Reliability: 1 − outage time / total time         |
| `avail()` | Availability: 1 − unavailable time / total time   |
| `mttf()`  | Mean time to failure: total time / failures       |
| `mtbf()`  | Mean time between failures: total time / failures |
| `fr()`    | Failure rate: failures / total time               |

See the [function
reference](https://paulgovan.github.io/ReliaLearnR/reference/) for
arguments and return values, and [How to compute RAM metrics from
operating
logs](https://paulgovan.github.io/ReliaLearnR/articles/helpers.html) for
a worked example on a fleet’s outage log.

## Companion Book

*[Reliability Analysis with R: A Companion
Guide](https://paulgovan.github.io/ReliaLearnR/book/)* explains the
concepts behind each tutorial in a readable, searchable, and printable
format. It also has chapters on interactive plots with
[ReliaPlotR](https://CRAN.R-project.org/package=ReliaPlotR),
point-and-click analysis with
[ReliaShiny](https://CRAN.R-project.org/package=ReliaShiny),
reproducible reports with Quarto, and AI-assisted analysis with MCP.

The book source lives in the `book/` directory of this repository and is
rendered automatically on every push to `master`.

## About

To learn how the tutorials are designed, how to use them in a classroom,
and why the project was started, see [About
ReliaLearnR](https://paulgovan.github.io/ReliaLearnR/articles/about.html).

## Code of Conduct

Please note that the ReliaLearnR project is released with a [Contributor
Code of
Conduct](https://contributor-covenant.org/version/2/1/CODE_OF_CONDUCT.html).
By contributing to this project, you agree to abide by its terms.
