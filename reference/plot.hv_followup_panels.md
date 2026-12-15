# Plot an hv_followup_panels object

Draws one bare goodness-of-follow-up figure per panel, through
[`plot.hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_followup.md).
Colors, shapes, labels and themes are left to the caller, as everywhere
in this package; the state levels are `"Alive"` and `"Dead"` for a death
panel, and `"No event"`, the event's label (or labels, for competing
events) and `"Death"` for an event panel.

## Usage

``` r
# S3 method for class 'hv_followup_panels'
plot(x, alpha = 0.5, potential = FALSE, echo_count = NULL, ...)
```

## Arguments

- x:

  An `hv_followup_panels` object.

- alpha:

  Point transparency. Default `0.5`, which keeps a dense cohort readable
  as a distribution.

- potential:

  `TRUE` adds one percentage-of-potential-follow-up figure per panel,
  and one for echo, named `potential_<panel>` and `potential_echo`
  (alive with no event under `echo_by`, alive without it); y is shown
  from 0 to 100, or to the largest value when one is over 100, which is
  kept in the data. Default `FALSE`.

- echo_count:

  Whether to draw the echo count figure. `NULL` (default) draws it when
  a count exists; `TRUE` requires one and stops without it; `FALSE`
  skips it.

- ...:

  Passed to
  [`plot.hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_followup.md),
  for example `diagonal_color`. The echo figure's diagonal reads
  `diagonal_color`, `diagonal_linetype` and `diagonal_linewidth` too.

## Value

A named list of bare `ggplot` objects: one per panel, in the order of
`x$data`; then, with echo input, `echo`, `echo_count` and
`echo_count_by`; then, with `potential = TRUE`, `potential_<panel>` and
`potential_echo`. With `echo_by`, the echo triangle maps color to
`outcome`: `"No event"`, the event's label or labels, and `"Death"`. It
maps shape to `outcome` too when there are at most six outcomes, the
size of ggplot2's default shape palette, and color alone when there are
more.

## Details

The echo figures (`echo`, `echo_count`, `echo_count_by`) come only when
the echo table is built: not for a long `echo` without `id_col`.
`echo_count_by` needs `echo_by`. A panel with no censored patients with
potential follow-up gets no `potential_<panel>` figure.

## See also

[`hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup_panels.md),
[`plot.hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_followup.md)

## Examples

``` r
dta <- sample_goodness_followup_data()
fp <- hv_followup_panels(dta, origin_year = 1990,
                         panels = list(all = list(status = "dead", time = "iv_dead")))
plots <- plot(fp)
plots$all +
  ggplot2::scale_color_manual(values = c(Alive = "#377EB8", Dead = "#E41A1C")) +
  ggplot2::labs(x = "Year of operation", y = "Follow-up (years)")
```
