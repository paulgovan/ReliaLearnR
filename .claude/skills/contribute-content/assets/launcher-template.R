#' Launch the <Topic> Tutorial
#'
#' Starts the interactive tutorial on <Topic> with
#' \code{learnr::run_tutorial()}.
#'
#' @details
#' \strong{Covers:} <the topics, in order>, all following <the scenario>.
#'
#' \strong{Assumes:} basic R and <the earlier tutorials or concepts it builds
#' on, e.g. \code{\link{ram}()}>.
#'
#' \strong{Length:} about 1-2 hours.
#'
#' The tutorial can also be opened in a browser without installing R:
#' \url{<shinyapps.io URL, supplied by the maintainer after deployment>}.
#'
#' @importFrom learnr run_tutorial
#' @export
#' @seealso The companion book chapter:
#'   \url{https://paulgovan.github.io/ReliaLearnR/book/NN-<id>.html}
#' @family tutorials
#' @return This function does not return a value.
#' @examples
#' if (interactive()) {
#'   <id>()
#' }
<id> <- function() {
  learnr::run_tutorial("<id>", package = "ReliaLearnR")
}
