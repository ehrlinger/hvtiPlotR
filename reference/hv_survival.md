# Prepare survival data for plotting

Fits a Kaplan-Meier (product-limit) or Nelson-Aalen (Fleming-Harrington)
survival model to patient-level data and returns an `hv_survival` object
containing the tidy model output and accessory tables. No plot is built
at this stage; call
[`plot.hv_survival`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_survival.md)
on the result to obtain a bare `ggplot2` object that you can decorate
with scales, labels, and
[`theme_hv_manuscript`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).

## Usage

``` r
hv_survival(
  data,
  time_col = "iv_dead",
  event_col = "dead",
  group_col = NULL,
  method = c("kaplan-meier", "nelson-aalen"),
  conf_level = 0.95,
  report_times = c(1, 5, 10, 15, 20, 25),
  weights_col = NULL
)
```

## Arguments

- data:

  A data frame with one row per patient.

- time_col:

  Name of the numeric column holding follow-up time (in years). Default
  `"iv_dead"`.

- event_col:

  Name of the 0/1 or logical event-indicator column. Default `"dead"`.

- group_col:

  Optional name of a character or factor column used to stratify the
  analysis. `NULL` (default) produces an unstratified estimate labeled
  `"All"`.

- method:

  Estimator: `"kaplan-meier"` (default, logit CI; mirrors SAS `%kaplan`)
  or `"nelson-aalen"` (Fleming-Harrington cumulative hazard with a CI on
  the log-survival scale, which is a plain Wald interval on \\H(t)\\;
  mirrors SAS `%nelsont`, preferred when \\S(t)\\ approaches zero).

- conf_level:

  Confidence level for the CI band. Default `0.95`.

- report_times:

  Numeric vector of time points at which survival estimates and
  numbers-at-risk are tabulated. Default `c(1, 5, 10, 15, 20, 25)`.

- weights_col:

  Optional name of a numeric column of non-negative case weights, such
  as inverse-probability-of-treatment weights. `NULL` (default) fits the
  unweighted estimate. When set, the curve is
  `survival::survfit(..., weights = , robust = TRUE)`: robust standard
  errors, because weighted counts are not counts. See the **Weights**
  section for what the tables show.

## Value

An object of class `c("hv_survival", "hv_data")` (a list); call
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) on the result
to render the figure; see
[`plot.hv_survival`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_survival.md).
The list has three elements:

- `$data`:

  Tidy data frame with one row per (time, strata) pair. Columns: `time`,
  `surv`, `lower`, `upper`, `n.risk`, `n.event`, `n.censor`, `cumhaz`,
  `strata`, `hazard`, `density`, `mid_time`, `life`, `proplife`,
  `log_cumhaz`, `log_time`. `cumhaz` is the Nelson-Aalen estimate under
  either `method`, not \\-\log S(t)\\, and `log_cumhaz` is built on it.
  `life` is the exact area under the step curve, \\\sum \Delta t \\
  S(t\_{prev})\\, which is the restricted mean survival time and matches
  [`hvtiRpropensity::ps_rmst()`](https://ehrlinger.github.io/hvtiRpropensity/reference/ps_rmst.html).
  It does not reproduce the SAS `%kaplan` `LIFE` column, whose formula
  \\\Delta t (3 S(t) - S(t\_{prev})) / 2\\ understates it.

- `$meta`:

  Named list: `time_col`, `event_col`, `group_col`, `weights_col`,
  `method`, `conf_level`, `report_times`, `n_obs` (the *analyzed*
  cohort), `n_input`, `n_excluded`, `n_zero_weight` (rows left out for a
  zero weight; always 0 when unweighted), `n_events`.

- `$tables`:

  Named list with two data frames: `risk` (`strata`, `report_time`,
  `n.risk`), where `n.risk` counts analyzed subjects with follow-up
  greater than or equal to the exact report time, and `report`
  (`strata`, `report_time`, `surv`, `lower`, `upper`, `n.risk`,
  `n.event`).

## Missing data

Rows with a missing time, event, or grouping value are excluded before
fitting, with a warning naming the columns responsible. `$meta$n_obs`
and [`print()`](https://rdrr.io/r/base/print.html) report the *analyzed*
cohort, alongside `n_input` and `n_excluded`, so the reported N always
matches the cohort the estimates describe. With `weights_col` set, a row
with a missing weight is excluded and counted the same way.

## Weights

A row with a weight of zero is outside the weighted cohort, so it is
left out before fitting and counted in `$meta$n_zero_weight`; it is not
in the curve, the at-risk table or `$meta$n_obs`. This is what keeps the
curve from running past the last positively weighted observation. A fit,
or a stratum of `group_col`, with no positive weight at all is an error,
since there is no weighted estimate to draw.

A weighted fit changes the estimate, not the head count. `surv`, `lower`
and `upper` are the weighted estimate and its robust interval, and
`n.risk`, `n.event` and `n.censor` in `$data` are *weighted* sums, so
they need not be whole numbers. `n.event` in `$tables$report` is
weighted for the same reason. The numbers at risk in `$tables$risk`, and
so the `n.risk` column of `$tables$report` and the table
[`hv_atrisk`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md)
draws, stay *unweighted*: the patients still under observation, which is
what a reader of an at-risk table expects. `$meta$n_obs` and
`$meta$n_events` are unweighted counts too.

## References

SAS templates: `tp.ac.dead.sas` (`%kaplan`, `%nelsont`).

## See also

Worked recipe with rendered output:
<https://ehrlinger.github.io/hvtiGraphics/survival.html>.

[`plot.hv_survival`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_survival.md)
to render as a ggplot2 figure,
[`theme_hv_manuscript`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
for the publication theme,
[`sample_survival_data`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_survival_data.md)
for example data.

Other Kaplan-Meier survival:
[`plot.hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_survival.md),
[`sample_survival_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_survival_data.md)

## Examples

``` r
dta <- sample_survival_data(n = 500, seed = 42)

# 1. Build data object
km <- hv_survival(dta)
km               # print method shows key metadata
#> <hv_survival>
#>   Method      : kaplan-meier
#>   Time col    : iv_dead
#>   Event col   : dead
#>   N obs       : 500  (events: 293, 58.6%)
#>   Conf level  : 95%
#>   Report times: 1, 5, 10, 15, 20, 25
#>   $data       : 295 rows × 16 cols
#>   $tables     : risk, report
km$tables$report # survival estimates at report_times
#>   strata report_time  surv     lower     upper n.risk n.event
#> 1    All           1 0.954 0.9317320 0.9692443    477       1
#> 2    All           5 0.822 0.7859710 0.8530976    411       1
#> 3    All          10 0.642 0.5989814 0.6828473    321       1
#> 4    All          15 0.518 0.4741762 0.5615486    259       1
#> 5    All          20 0.414 0.3715880 0.4577269    207       0
#> 6    All          25    NA        NA        NA      0      NA
km$tables$risk   # numbers at risk
#>   strata report_time n.risk
#> 1    All           1    477
#> 2    All           5    411
#> 3    All          10    321
#> 4    All          15    259
#> 5    All          20    207
#> 6    All          25      0

# 2. Bare plot -- undecorated ggplot returned by plot.hv_survival
p <- plot(km)

# 3. Decorate: axis scales, labels, theme
p +
  ggplot2::scale_y_continuous(breaks = seq(0, 100, 20),
                              labels = function(x) paste0(x, "%")) +
  ggplot2::scale_x_continuous(breaks = seq(0, 20, 5)) +
  ggplot2::coord_cartesian(xlim = c(0, 20), ylim = c(0, 100)) +
  ggplot2::labs(x = "Years after Operation", y = "Survival (%)",
                title = "Freedom from Death") +
  theme_hv_poster()
#> Scale for y is already present.
#> Adding another scale for y, which will replace the existing scale.


# Stratified: color scale adds clinical meaning
dta_s <- sample_survival_data(
  n = 500, strata_levels = c("Type A", "Type B"),
  hazard_ratios = c(1, 1.4), seed = 42
)
km_s <- hv_survival(dta_s, group_col = "valve_type")
plot(km_s) +
  ggplot2::scale_color_manual(
    values = c("Type A" = "steelblue", "Type B" = "firebrick"),
    name   = "Valve Type"
  ) +
  ggplot2::labs(x = "Years after Operation", y = "Survival (%)") +
  theme_hv_poster()


# Weighted (e.g. IPTW) Kaplan-Meier with robust standard errors
dta_s$wt <- stats::runif(nrow(dta_s), 0.5, 2)
km_w <- hv_survival(dta_s, group_col = "valve_type", weights_col = "wt")
km_w
#> <hv_survival>
#>   Method      : kaplan-meier
#>   Time col    : iv_dead
#>   Event col   : dead
#>   Group col   : valve_type
#>   Weights col : wt (robust SE)
#>   N obs       : 500  (events: 341, 68.2%)
#>   Conf level  : 95%
#>   Report times: 1, 5, 10, 15, 20, 25
#>   $data       : 345 rows × 16 cols
#>   $tables     : risk, report

# Other plot types
plot(km, type = "cumhaz") +
  ggplot2::labs(x = "Years", y = "Cumulative Hazard") +
  theme_hv_poster()


plot(km, type = "loglog") +
  ggplot2::labs(x = "log(Years)", y = "log(-log S(t))",
                title = "PH Assumption Check") +
  theme_hv_poster()


# --- Global theme + RColorBrewer (set once per session) ------------------
old <- ggplot2::theme_set(theme_hv_manuscript())
plot(km_s) +
  ggplot2::scale_color_manual(values = hv_palette(), name = "Valve Type") +
  ggplot2::labs(x = "Years after Operation", y = "Survival (%)")

ggplot2::theme_set(old)

# See vignette("plot-decorators", package = "hvtiPlotR") for theming,
# color scales, annotation labels, and saving plots.
```
