
#' Launch the Reliability Block Diagram Tutorial
#'
#' Starts the interactive tutorial on Reliability Block Diagrams and system
#' reliability with \code{learnr::run_tutorial()}.
#'
#' @details
#' \strong{Covers:} series, parallel, mixed, and k-out-of-n systems, system
#' MTTF, common cause failure, an introduction to fault tree analysis, and a
#' case study that combines them, all following a factory's cooling-water
#' system.
#'
#' \strong{Assumes:} basic R and the component reliability concepts from
#' \code{\link{ram}()}.
#'
#' \strong{Length:} about 1-2 hours.
#'
#' The tutorial can also be opened in a browser without installing R:
#' \url{https://govan.shinyapps.io/ReliabilityBlocks/}.
#'
#' @importFrom learnr run_tutorial
#' @export
#' @seealso The companion book chapter:
#'   \url{https://paulgovan.github.io/ReliaLearnR/book/02-rbd.html}
#' @family tutorials
#' @return This function does not return a value.
#' @examples
#' if (interactive()) {
#'   rbd()
#' }
rbd <- function() {
  learnr::run_tutorial("rbd", package = "ReliaLearnR")
}
