# hv_axes_origin(): the axes cross at (0, 0), with no padding past the limits.

.origin_plot <- function() {
  dat <- sample_hazard_data(n = 50, seed = 1, time_max = 8)
  plot(hv_hazard(dat, lower_col = "surv_lower", upper_col = "surv_upper"), ci_geom = "line") +
    theme_hv_manuscript()
}

test_that("hv_axes_origin() starts both axes at exactly 0, unpadded", {
  p <- hv_axes_origin(.origin_plot(), x_max = 8, y_max = 100)
  expect_plot_has_data(p)
  pp <- ggplot2::ggplot_build(p)$layout$panel_params[[1]]
  expect_equal(pp$x.range, c(0, 8))
  expect_equal(pp$y.range, c(0, 100))
  expect_false(p$coordinates$expand)
  expect_identical(p$coordinates$clip, "off")
})

test_that("hv_axes_origin() draws the axis lines theme_hv_manuscript() blanks", {
  expect_s3_class(theme_hv_manuscript()$axis.line, "ggplot2::element_blank")
  p <- hv_axes_origin(.origin_plot(), y_max = 100)
  expect_s3_class(ggplot2::calc_element("axis.line.x.bottom", ggplot2::theme_get() + p$theme),
                  "ggplot2::element_line")
})

test_that("hv_axes_origin() takes the upper limit from the scale when none is given", {
  p <- .origin_plot() + ggplot2::scale_x_continuous(limits = c(0, 5), breaks = 0:5)
  pp <- ggplot2::ggplot_build(suppressWarnings(hv_axes_origin(p, y_max = 100)))$layout$panel_params[[1]]
  expect_equal(pp$x.range, c(0, 5))
  # With no scale limits, the largest value the data reach.
  dat <- sample_hazard_data(n = 50, seed = 1, time_max = 8)
  pp <- ggplot2::ggplot_build(hv_axes_origin(.origin_plot()))$layout$panel_params[[1]]
  expect_equal(pp$x.range, c(0, max(dat$time)))
  expect_equal(pp$y.range, c(0, max(dat$surv_upper)))
})

test_that("hv_axes_origin() refuses what has no origin to cross at", {
  expect_error(hv_axes_origin("not a plot"), "ggplot")
  expect_error(hv_axes_origin(.origin_plot(), x_max = -1), "x_max")
  expect_error(hv_axes_origin(.origin_plot(), y_max = c(1, 2)), "y_max")
  expect_error(hv_axes_origin(.origin_plot() + ggplot2::scale_y_log10()), "not linear")
  faceted <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point() + ggplot2::facet_wrap(~cyl)
  expect_error(hv_axes_origin(faceted), "several panels")
  bars <- ggplot2::ggplot(mtcars, ggplot2::aes(factor(cyl), mpg)) + ggplot2::geom_point()
  expect_error(hv_axes_origin(bars), "x axis is discrete")
})
