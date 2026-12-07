# Plot an hv_hazard object

Renders a bare
[`ggplot2::ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html)
from an
[`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md)
object. Compose with `scale_color_*`,
[`scale_y_continuous()`](https://ggplot2.tidyverse.org/reference/scale_continuous.html),
[`labs()`](https://ggplot2.tidyverse.org/reference/labs.html), and
[`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
to complete the figure.

## Usage

``` r
# S3 method for class 'hv_hazard'
plot(
  x,
  ci_alpha = 0.2,
  linewidth = 1,
  point_size = 2,
  point_shape = 1L,
  errorbar_width = 0.25,
  ...,
  line_width,
  ci_geom = c("ribbon", "line")
)
```

## Arguments

- x:

  An `hv_hazard` object from
  [`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md).

- ci_alpha:

  Transparency of the CI ribbon. Default `0.20`.

- linewidth:

  Width of the parametric curve line. Default `1.0`.

- point_size:

  Size of empirical overlay points (used when `emp_geom = "point"` was
  set in
  [`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md)).
  Default `2.0`.

- point_shape:

  Shape code for empirical points (`1` = open circle, `0` = open
  square). Default `1`.

- errorbar_width:

  Width of error bars on empirical points, or on the `bars` given to
  [`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md).
  Default `0.25`.

- ...:

  Ignored; present for S3 consistency.

- line_width:

  Deprecated name of `linewidth`; works with a once-per-session warning
  until hvtiPlotR 2.9.0.

- ci_geom:

  How the confidence limits are drawn: `"ribbon"` (default, a shaded
  band) or `"line"`, the lower and upper limits as dashed lines, as the
  SAS manuscript figures draw them. `ci_alpha` applies to the ribbon
  only.

## Value

A
[`ggplot2::ggplot()`](https://ggplot2.tidyverse.org/reference/ggplot.html)
object; compose with `+` to add scales, axis limits, labels, and
[`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).

## See also

[`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md)
to build the data object,
[`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
for the publication theme.

Other Hazard plot:
[`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md)

## Examples

``` r
hp <- hv_hazard(sample_hazard_data(n = 200, time_max = 10),
                lower_col = "surv_lower", upper_col = "surv_upper")
plot(hp) + theme_hv_manuscript()

```
