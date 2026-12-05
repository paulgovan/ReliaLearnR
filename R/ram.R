
#' Launch the RAM Analysis Tutorial
#'
#' Starts the interactive tutorial on Reliability, Availability, and
#' Maintainability (RAM) with \code{learnr::run_tutorial()}. This is the first
#' tutorial in the series.
#'
#' @details
#' \strong{Covers:} time-based reliability and availability, MTTR, MTTF,
#' MTBF, inherent availability, failure rate, probability of survival,
#' \eqn{B_n} life, the exponential and Weibull models, the bathtub curve, and
#' series and parallel system reliability.
#'
#' \strong{Assumes:} basic R. No prior reliability knowledge is needed.
#'
#' \strong{Length:} about 1-2 hours.
#'
#' The tutorial can also be opened in a browser without installing R:
#' \url{https://paulgovan.shinyapps.io/RAMAnalysis/}.
#'
#' @importFrom learnr run_tutorial
#' @export
#' @seealso The companion book chapter:
#'   \url{https://paulgovan.github.io/ReliaLearnR/book/01-ram.html}
#' @family tutorials
#' @return This function does not return a value.
#' @examples
#' if (interactive()) {
#'   ram()
#' }
ram <- function() {
  learnr::run_tutorial("ram", package = "ReliaLearnR")
}
