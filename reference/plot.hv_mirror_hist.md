# Plot an hv_mirror_hist object

Builds a bare mirrored-histogram `ggplot2` object from an
[`hv_mirror_hist`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
data object. Bars for the first of `group_levels` appear above the
x-axis; bars for the second appear below. Every patient is drawn as a
white, outlined bar, and the matched (or weighted) patients are filled
over it in their arm's color, so the figure reads as matched against
unmatched. Compose with `+` to add axis labels and
[`theme_hv_manuscript`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).

## Usage

``` r
# S3 method for class 'hv_mirror_hist'
plot(x, alpha = 0.8, split_tall = FALSE, split_mult = 1.5, ...)
```

## Arguments

- x:

  An `hv_mirror_hist` object from
  [`hv_mirror_hist`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md).

- alpha:

  Bar transparency in \\\[0,1\]\\. Default `0.8`.

- split_tall:

  Logical. Split "all patients" bars too tall for an axis sized to the
  matched bars and the smaller arm. Default `FALSE`.

- split_mult:

  Number greater than 1: the axis cap as a multiple of the tallest
  matched bar or tallest bar of the smaller arm. Used only when
  `split_tall = TRUE`. Default `1.5`.

- ...:

  Ignored; present for S3 consistency.

## Value

A bare [`ggplot`](https://ggplot2.tidyverse.org/reference/ggplot.html)
object with the default fill scale; compose with `+` to replace it or
add axis limits, labels, and
[`theme_hv_manuscript`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).
With `split_tall = TRUE` it carries two extra layers after the bars: the
white gaps (`geom_rect`) and the count labels (`geom_label`).

## Details

The default fills take the arm colors from
[`hv_group_palette`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_group_palette.md):
red for the arm above the axis and blue for the arm below, in both the
binary-match and the weighted mode. The "all patients" bars are white in
both arms. The fill keys are `before_g0`, `matched_g0` (or
`weighted_g0`) for the arm above the axis and `before_g1`, `matched_g1`
(or `weighted_g1`) for the arm below. In the weighted mode a filled bar
is a sum of weights, which can be taller than the white head count of
its bin and then covers it.

The fill legend reads `"<group>, all"` and `"<group>, matched"` (or
`", weighted"`) from `group_labels`.
[`theme_hv_manuscript`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
hides it, so say in the caption what the white and the filled bars are.
A
[`scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
you add replaces the default scale, and ggplot2 says so in a message;
pass `labels = x$meta$fill_labels` to keep the readable labels.

When one arm piles into a single bin (say 648 of 685 patients at a score
of 95 to 100\\ arm and the matched bars cannot be read.
`split_tall = TRUE` sizes the y-axis to the tallest bar of the matched
(or weighted) layers or of the arm whose tallest bar is smaller, times
`split_mult`. Any taller "all patients" bar is clipped at the panel
edge, cut by a white gap, and labeled with its full count on a white
label. The limits are set with
[`coord_cartesian`](https://ggplot2.tidyverse.org/reference/coord_cartesian.html),
which clips a bar instead of dropping it, so do not add
[`ylim()`](https://ggplot2.tidyverse.org/reference/lims.html) or scale
limits on top; a `scale_y_continuous(labels = abs)` without limits is
safe.

## See also

[`hv_mirror_hist`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
to build the data object,
[`theme_hv_manuscript`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
for the publication theme,
[`sample_mirror_histogram_data`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_mirror_histogram_data.md)
for example data.

Other Propensity Score & Matching:
[`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md),
[`hv_rmst_contrast()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_contrast.md),
[`hv_rmst_curves()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_curves.md),
[`plot.hv_rmst_contrast()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_rmst_contrast.md),
[`plot.hv_rmst_curves()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_rmst_curves.md),
[`sample_covariate_balance_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_covariate_balance_data.md)

## Examples

``` r
dta <- sample_mirror_histogram_data(n = 500)
mh  <- hv_mirror_hist(dta, group_col = "tavr",
                     group_labels = c("SAVR", "TF-TAVR"))

plot(mh) +
  ggplot2::labs(x = "Propensity Score (%)", y = "Count") +
  theme_hv_poster()


# One tall bar: most treated patients pile into the top bin.
dta_tall <- dta
top <- dta_tall$tavr == 1 & dta_tall$match == 0
dta_tall$prob_t[top] <- 0.98
mh_tall <- hv_mirror_hist(dta_tall, group_col = "tavr",
                     group_labels = c("SAVR", "TF-TAVR"))
plot(mh_tall, split_tall = TRUE) +
  ggplot2::labs(x = "Propensity Score (%)", y = "Count") +
  theme_hv_poster()

```
