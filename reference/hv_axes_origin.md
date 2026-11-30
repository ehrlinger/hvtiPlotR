# Draw a plot's axes crossing at the origin

Gives a figure the classic HVTI manuscript axes: an x and a y axis line
that meet at (0, 0), with no padding beyond the limits, so the y axis
starts exactly at 0 and the x axis exactly at 0. The parametric survival
and hazard figures the SAS jobs draw look like this.

## Usage

``` r
hv_axes_origin(plot, x_max = NULL, y_max = NULL)
```

## Arguments

- plot:

  A ggplot object with a single panel.

- x_max, y_max:

  Upper limit of the x and y axis, or `NULL` to take it from the plot's
  scale. Default `NULL`.

## Value

The input `plot` with a
[`ggplot2::coord_cartesian()`](https://ggplot2.tidyverse.org/reference/coord_cartesian.html)
and a
[`ggplot2::theme()`](https://ggplot2.tidyverse.org/reference/theme.html)
layer added.

## Details

Apply it last, after the theme.
[`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
blanks the axis lines, so a theme added afterwards would remove the ones
this draws.

Each axis runs from 0 to the upper limit given, or, when that is `NULL`,
to the largest value the plot's scale holds. A scale's own `limits` are
read first, so `scale_x_continuous(limits = c(0, 5), breaks = 0:5)`
keeps its upper limit; set the breaks on the scale as usual. The panel
does not clip, so a point or error bar sitting on a limit is drawn
whole. The limits are set through
[`ggplot2::coord_cartesian()`](https://ggplot2.tidyverse.org/reference/coord_cartesian.html),
which replaces any coord the plot already has, a zoom or
[`coord_flip()`](https://ggplot2.tidyverse.org/reference/coord_flip.html)
included.

The axes are linear: an axis whose scale is transformed, a log scale for
instance, has no 0 to cross at, and is refused.

## See also

[`plot.hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_hazard.md),
whose figures this finishes, and
[`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).

## Examples

``` r
dat <- sample_hazard_data(n = 500, time_max = 10)
p <- plot(hv_hazard(dat, lower_col = "surv_lower", upper_col = "surv_upper"),
          ci_geom = "line") +
  ggplot2::scale_x_continuous(breaks = 0:10) +
  ggplot2::labs(x = "Years", y = "Survival (%)") +
  theme_hv_manuscript()
hv_axes_origin(p, x_max = 10, y_max = 100)

```
