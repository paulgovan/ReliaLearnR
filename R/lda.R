
#' Launch the Life Data Analysis Tutorial
#'
#' Starts the interactive tutorial on Life Data Analysis (Weibull analysis)
#' with \code{learnr::run_tutorial()}.
#'
#' @details
#' \strong{Covers:} the Weibull distribution and its parameters, fitting with
#' WeibullR, right-censored, interval-censored, and grouped data, MRR and MLE
#' estimation, goodness of fit, the Weibayes and 3-parameter Weibull models,
#' multi-plots, competing failure modes, and contour plots.
#'
#' \strong{Assumes:} basic R and the reliability and failure rate concepts from
#' \code{\link{ram}()}.
#'
#' \strong{Length:} about 1-2 hours.
#'
#' The tutorial can also be opened in a browser without installing R:
#' \url{https://paulgovan.shinyapps.io/LifeDataAnalysis/}.
#'
#' @importFrom learnr run_tutorial
#' @import WeibullR
#' @export
#' @seealso The companion book chapter:
#'   \url{https://paulgovan.github.io/ReliaLearnR/book/03-lda.html}
#' @family tutorials
#' @return This function does not return a value.
#' @examples
#' if (interactive()) {
#'   lda()
#' }
lda <- function() {
  learnr::run_tutorial("lda", package = "ReliaLearnR")
}
