
#' Launch the Repairable Systems Analysis Tutorial
#'
#' Starts the interactive tutorial on Repairable Systems Analysis with
#' \code{learnr::run_tutorial()}.
#'
#' @details
#' \strong{Covers:} repairable and non-repairable systems, the HPP and NHPP
#' failure processes, the Power Law Process, NHPP and piecewise NHPP fitting,
#' exposure analysis, the Mean Cumulative Function, interpreting the shape
#' parameter, and predicting future failures, all with ReliaGrowR.
#'
#' \strong{Assumes:} basic R, the MTBF and failure rate concepts from
#' \code{\link{ram}()}, and the Crow-AMSAA model from \code{\link{rt}()}.
#'
#' \strong{Length:} about 1-2 hours.
#'
#' The tutorial can also be opened in a browser without installing R:
#' \url{https://govan.shinyapps.io/RepairableSystems/}.
#'
#' @importFrom learnr run_tutorial
#' @import ReliaGrowR
#' @export
#' @seealso The companion book chapter:
#'   \url{https://paulgovan.github.io/ReliaLearnR/book/06-rs.html}
#' @family tutorials
#' @return This function does not return a value.
#' @examples
#' if (interactive()) {
#'   rs()
#' }
rs <- function() {
  learnr::run_tutorial("rs", package = "ReliaLearnR")
}
