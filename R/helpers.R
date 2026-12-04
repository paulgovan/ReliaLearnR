
# Internal validation helper used by all exported RAM functions.
.validate_inputs <- function(x, y, x_name = "first argument", y_name = "second argument") {
  if (anyNA(x) || anyNA(y)) stop("NA values not allowed in inputs")
  if (!is.numeric(x)) stop(paste0('"', x_name, '" must be numeric'))
  if (!is.numeric(y)) stop(paste0('"', y_name, '" must be numeric'))
  if (any(x < 0) || any(y < 0)) stop("inputs must be non-negative")
  if (length(x) == 0 || length(y) == 0) stop("inputs must not be empty vectors")
  if (length(x) > 1 && length(y) > 1 && length(x) != length(y))
    stop("inputs must have the same length or one must be a scalar")
}


#' Reliability from outage time
#'
#' Computes reliability as one minus the fraction of total time spent in forced
#' outage: \code{1 - sum(outageTime) / sum(totalTime)}, clamped to the range 0 to 1.
#'
#' @details
#' Vector inputs are summed before dividing, so the result is the reliability of
#' the combined period. Inputs must be non-negative and contain no \code{NA}
#' values, and vectors must have the same length unless one is a scalar. An error
#' is raised if \code{sum(totalTime)} is zero.
#'
#' @param outageTime Numeric scalar or numeric vector of forced outage times.
#' @param totalTime Numeric scalar or numeric vector of total times (same units as outageTime).
#' @return Numeric scalar between 0 and 1.
#' @family ram-helpers
#' @examples
#' rel(100, 1000)
#' rel(c(10,20), c(500, 600))
#' @export
rel <- function(outageTime, totalTime) {
  .validate_inputs(outageTime, totalTime, "outageTime", "totalTime")

  total <- sum(totalTime)
  if (total == 0) stop("sum(totalTime) is zero (cannot divide by zero)")

  r <- 1 - (sum(outageTime) / total)
  # clamp to [0,1] in case of rounding/overdrawn outages
  r <- max(0, min(1, r))
  return(r)
}


#' Availability from unavailable time
#'
#' Computes availability as one minus the fraction of total time the item was
#' unavailable: \code{1 - sum(unavailTime) / sum(totalTime)}, clamped to the range
#' 0 to 1. Unavailable time includes both forced outages and planned maintenance.
#'
#' @details
#' Vector inputs are summed before dividing, so the result is the availability of
#' the combined period. Inputs must be non-negative and contain no \code{NA}
#' values, and vectors must have the same length unless one is a scalar. An error
#' is raised if \code{sum(totalTime)} is zero.
#'
#' @param unavailTime Numeric scalar or numeric vector of unavailable times.
#' @param totalTime Numeric scalar or numeric vector of total times (same units as unavailTime).
#' @return Numeric scalar between 0 and 1.
#' @family ram-helpers
#' @examples
#' avail(100, 1000)
#' avail(c(5,10), c(500,600))
#' @export
avail <- function(unavailTime, totalTime) {
  .validate_inputs(unavailTime, totalTime, "unavailTime", "totalTime")

  total <- sum(totalTime)
  if (total == 0) stop("sum(totalTime) is zero (cannot divide by zero)")

  a <- 1 - (sum(unavailTime) / total)
  a <- max(0, min(1, a))
  return(a)
}

#' Mean time between failures (MTBF)
#'
#' Computes the mean time between failures of a repairable item as total
#' operating time divided by the number of failures:
#' \code{sum(totalTime) / sum(failures)}.
#'
#' @details
#' \code{\link{mttf}()} uses the same calculation. Use \code{mtbf()} for
#' repairable items, which are restored to service after each failure, and
#' \code{mttf()} for non-repairable items. Inputs must be non-negative and
#' contain no \code{NA} values, and vectors must have the same length unless one
#' is a scalar. An error is raised if \code{sum(totalTime)} is zero.
#'
#' @param failures Numeric scalar or numeric vector of failure counts (non-negative).
#' @param totalTime Numeric scalar or numeric vector of total operating times.
#' @return Numeric scalar: MTBF, in the units of \code{totalTime}. If there are
#'   no failures, returns \code{Inf} with a warning.
#' @family ram-helpers
#' @examples
#' mtbf(5, 1000)
#' mtbf(c(2,3), c(500,500))
#' @export
mtbf <- function(failures, totalTime) {
  .validate_inputs(failures, totalTime, "failures", "totalTime")

  total_failures <- sum(failures)
  total_time     <- sum(totalTime)

  if (total_time == 0) stop("sum(totalTime) is zero (cannot compute MTBF)")
  if (total_failures == 0L) {
    warning("zero failures observed; MTBF is infinite")
    return(Inf)
  }

  return(total_time / total_failures)
}


#' Mean time to failure (MTTF)
#'
#' Computes the mean time to failure of a non-repairable item as total
#' operating time divided by the number of failures:
#' \code{sum(totalTime) / sum(failures)}.
#'
#' @details
#' \code{\link{mtbf}()} uses the same calculation. Use \code{mttf()} for
#' non-repairable items, which are replaced rather than repaired, and
#' \code{mtbf()} for repairable items. Inputs must be non-negative and contain no
#' \code{NA} values, and vectors must have the same length unless one is a
#' scalar. An error is raised if \code{sum(totalTime)} is zero.
#'
#' @param failures Numeric scalar or numeric vector of failure counts (non-negative).
#' @param totalTime Numeric scalar or numeric vector of total operating times.
#' @return Numeric scalar: MTTF, in the units of \code{totalTime}. If there are
#'   no failures, returns \code{Inf} with a warning.
#' @family ram-helpers
#' @examples
#' mttf(5, 1000)
#' mttf(c(2,3), c(500,500))
#' @export
mttf <- function(failures, totalTime) {
  .validate_inputs(failures, totalTime, "failures", "totalTime")

  total_failures <- sum(failures)
  total_time     <- sum(totalTime)

  if (total_time == 0) stop("sum(totalTime) is zero (cannot compute MTTF)")
  if (total_failures == 0L) {
    warning("zero failures observed; MTTF is infinite")
    return(Inf)
  }
  return(total_time / total_failures)
}


#' Failure rate (lambda)
#'
#' Computes the failure rate as the number of failures per unit of operating
#' time: \code{sum(failures) / sum(totalTime)}.
#'
#' @details
#' Inputs must be non-negative and contain no \code{NA} values, and vectors must
#' have the same length unless one is a scalar. An error is raised if
#' \code{sum(totalTime)} is zero. Zero failures gives a rate of 0.
#'
#' @param failures Numeric scalar or numeric vector of failure counts (non-negative).
#' @param totalTime Numeric scalar or numeric vector of total operating times.
#' @return Numeric scalar: failures per unit of \code{totalTime}.
#' @family ram-helpers
#' @examples
#' fr(75, 5000)
#' fr(c(10,5), c(1000,2000))
#' @export
fr <- function(failures, totalTime) {
  .validate_inputs(failures, totalTime, "failures", "totalTime")

  total_failures <- sum(failures)
  total_time     <- sum(totalTime)

  if (total_time == 0) stop("sum(totalTime) is zero (cannot compute failure rate)")

  return(total_failures / total_time)
}
