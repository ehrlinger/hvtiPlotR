#' Draw a plot's axes crossing at the origin
#'
#' @description Gives a figure the classic HVTI manuscript axes: an x and a y
#'   axis line that meet at (0, 0), with no padding beyond the limits, so the
#'   y axis starts exactly at 0 and the x axis exactly at 0. The parametric
#'   survival and hazard figures the SAS jobs draw look like this.
#'
#' @details Apply it last, after the theme. [theme_hv_manuscript()] blanks the
#'   axis lines, so a theme added afterwards would remove the ones this draws.
#'
#'   Each axis runs from 0 to the upper limit given, or, when that is `NULL`, to
#'   the largest value the plot's scale holds. A scale's own `limits` are read
#'   first, so `scale_x_continuous(limits = c(0, 5), breaks = 0:5)` keeps its
#'   upper limit; set the breaks on the scale as usual. The panel does not clip,
#'   so a point or error bar sitting on a limit is drawn whole. The limits are
#'   set through [ggplot2::coord_cartesian()], which replaces any coord the plot
#'   already has, a zoom or `coord_flip()` included.
#'
#'   The axes are linear: an axis whose scale is transformed, a log scale for
#'   instance, has no 0 to cross at, and is refused.
#'
#' @param plot A ggplot object with a single panel.
#' @param x_max,y_max Upper limit of the x and y axis, or `NULL` to take it from
#'   the plot's scale. Default `NULL`.
#'
#' @return The input `plot` with a [ggplot2::coord_cartesian()] and a
#'   [ggplot2::theme()] layer added.
#'
#' @seealso [plot.hv_hazard()], whose figures this finishes, and
#'   [theme_hv_manuscript()].
#'
#' @examples
#' dat <- sample_hazard_data(n = 500, time_max = 10)
#' p <- plot(hv_hazard(dat, lower_col = "surv_lower", upper_col = "surv_upper"),
#'           ci_geom = "line") +
#'   ggplot2::scale_x_continuous(breaks = 0:10) +
#'   ggplot2::labs(x = "Years", y = "Survival (%)") +
#'   theme_hv_manuscript()
#' hv_axes_origin(p, x_max = 10, y_max = 100)
#'
#' @importFrom ggplot2 ggplot_build coord_cartesian theme element_line
#' @export
hv_axes_origin <- function(plot, x_max = NULL, y_max = NULL) {
  if (!inherits(plot, "ggplot"))
    stop("`plot` must be a ggplot object.", call. = FALSE)
  for (arg in c("x_max", "y_max")) {
    v <- get(arg)
    if (!is.null(v) && !(is.numeric(v) && length(v) == 1L && is.finite(v) && v > 0))
      stop("`", arg, "` must be NULL or a single positive number.", call. = FALSE)
  }

  b <- ggplot2::ggplot_build(plot)
  if (length(b$layout$panel_params) > 1L)
    stop("hv_axes_origin() draws one pair of axes; this plot has several panels.", call. = FALSE)

  upper <- function(scale, given, axis) {
    if (!inherits(scale, "ScaleContinuous"))
      stop("The ", axis, " axis is discrete, so it has no 0 for the axes to cross at.", call. = FALSE)
    if (!identical(scale$get_transformation()$name, "identity"))
      stop("The ", axis, " axis is not linear, so it has no 0 for the axes to cross at.", call. = FALSE)
    if (!is.null(given)) return(given)
    hi <- max(scale$get_limits(), na.rm = TRUE)
    if (!is.finite(hi) || hi <= 0)
      stop("The ", axis, " axis holds no positive values; give `", axis, "_max`.", call. = FALSE)
    hi
  }
  x_hi <- upper(b$layout$panel_scales_x[[1L]], x_max, "x")
  y_hi <- upper(b$layout$panel_scales_y[[1L]], y_max, "y")

  plot +
    ggplot2::coord_cartesian(xlim = c(0, x_hi), ylim = c(0, y_hi), expand = FALSE, clip = "off") +
    ggplot2::theme(axis.line = ggplot2::element_line())
}
