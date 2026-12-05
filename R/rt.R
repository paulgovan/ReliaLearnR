
#' Launch the Reliability Testing Tutorial
#'
#' Starts the interactive tutorial on Reliability Testing with
#' \code{learnr::run_tutorial()}.
#'
#' @details
#' \strong{Covers:} reliability growth analysis with ReliaGrowR (the Duane and
#' Crow-AMSAA models, piecewise NHPP and change point detection, forecasting,
#' and demonstration test planning) and accelerated life testing with
#' WeibullR.ALT (acceleration factors, the Arrhenius and Power Law models,
#' estimating the activation energy, and relationship plots).
#'
#' \strong{Assumes:} basic R and Weibull fitting from \code{\link{lda}()}.
#'
#' \strong{Length:} about 1-2 hours.
#'
#' The tutorial can also be opened in a browser without installing R:
#' \url{https://paulgovan.shinyapps.io/ReliabilityTesting/}.
#'
#' @importFrom learnr run_tutorial
#' @import WeibullR WeibullR.ALT ReliaGrowR
#' @export
#' @seealso The companion book chapters on reliability growth and accelerated
#'   life testing:
#'   \url{https://paulgovan.github.io/ReliaLearnR/book/04-rt.html} and
#'   \url{https://paulgovan.github.io/ReliaLearnR/book/05-alt.html}
#' @family tutorials
#' @return This function does not return a value.
#' @examples
#' if (interactive()) {
#'   rt()
#' }
rt <- function() {
  learnr::run_tutorial("rt", package = "ReliaLearnR")
}
