# Plot an hv_longitudinal object

Draws either a grouped bar chart of counts by time point
(`type = "plot"`) or a numeric text-table panel suitable for composing
below the bar chart via patchwork (`type = "table"`).

## Usage

``` r
# S3 method for class 'hv_longitudinal'
plot(
  x,
  type = c("plot", "table"),
  position = "dodge",
  label_format = NULL,
  ...
)
```

## Arguments

- x:

  An `hv_longitudinal` object.

- type:

  Which panel to produce: `"plot"` (default) or `"table"`.

- position:

  Bar position for `type = "plot"`: `"dodge"` (default) or `"stack"`.

- label_format:

  Formatting function applied to count values for `type = "table"`.
  `NULL` (default) auto-selects
  [`scales::comma`](https://scales.r-lib.org/reference/comma.html) when
  the scales package is installed, otherwise falls back to
  [`base::as.character`](https://rdrr.io/r/base/character.html). Pass
  `identity` to display counts without formatting.

- ...:

  Ignored; present for S3 consistency.

## Value

A bare [`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)
object.

## See also

[`hv_longitudinal`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_longitudinal.md)

## Examples

``` r
library(ggplot2)
dta <- sample_longitudinal_counts_data(n_patients = 300, seed = 42L)
lc  <- hv_longitudinal(dta)

# Bar chart
plot(lc, type = "plot") +
  scale_fill_manual(
    values = c(Patients = "steelblue", Measurements = "firebrick"),
    name   = NULL
  ) +
  labs(x = "Follow-up Window", y = "Count (n)") +
  theme_hv_poster()


# Text table panel
plot(lc, type = "table") +
  scale_color_manual(
    values = c(Patients = "steelblue", Measurements = "firebrick"),
    guide  = "none"
  ) +
  theme_hv_poster()


# Compose with patchwork: the bar chart over its count table
p_bar   <- plot(lc, type = "plot") + theme_hv_poster()
p_table <- plot(lc, type = "table") + theme_hv_poster()
patchwork::wrap_plots(p_bar, p_table, ncol = 1, heights = c(3, 1))

```
