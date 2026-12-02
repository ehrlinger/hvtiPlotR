# Prepare mirror-histogram data for plotting

Validates and assembles propensity-score distributions for a mirrored
histogram comparing two groups: the first of `group_levels` is drawn
above the axis and the second below it, with the matched (or weighted)
patients shaded over all patients. Returns an `hv_mirror_hist` object;
call
[`plot.hv_mirror_hist`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md)
on the result to obtain a bare `ggplot2` object.

## Usage

``` r
hv_mirror_hist(
  data,
  score_col = "prob_t",
  group_col = "tavr",
  match_col = "match",
  group_levels = c(0, 1),
  group_labels = c("SAVR", "TF-TAVR"),
  matched_value = 1,
  score_multiplier = HVTI_SCORE_DEFAULT_MULTIPLIER,
  binwidth = 5,
  weight_col = NULL
)
```

## Arguments

- data:

  A data frame with one row per patient.

- score_col:

  Name of the propensity-score column (0–1 scale before multiplier is
  applied). Default `"prob_t"`.

- group_col:

  Name of the binary group-indicator column. Required: the old default
  `"tavr"` names one study's exposure, and omitting it falls back to
  that value with a once-per-session deprecation warning until hvtiPlotR
  2.9.0.

- match_col:

  Name of the binary match-indicator column (1 = matched). Default
  `"match"`.

- group_levels:

  Length-2 vector of the two values in `group_col`. The first is drawn
  above the axis (positive `y` in `$data`, fill keys ending `_g0`), the
  second below it (negative `y`, keys ending `_g1`). Order it to put the
  arm you want on top first. Default `c(0, 1)`.

- group_labels:

  Length-2 character vector of display labels corresponding to
  `group_levels`. Required: the old default `c("SAVR", "TF-TAVR")` names
  one study's arms. Omitting it still falls back to that value with a
  once-per-session deprecation warning, and from hvtiPlotR 2.9.0 it is
  an error.

- matched_value:

  Value in `match_col` that flags a matched patient. Default `1`.

- score_multiplier:

  Scalar applied to `score_col` to convert to the 0–100 display scale.
  Default `100`.

- binwidth:

  Histogram bin width on the 0–100 scale. Default `5`.

- weight_col:

  Optional name of an IPTW weight column. When supplied, bar heights
  reflect weighted counts instead of raw counts.

## Value

An object of class `c("hv_mirror_hist", "hv_data")`; call
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) on the result
to render the figure (see
[`plot.hv_mirror_hist`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md)).
The list contains:

- `$data`:

  Tidy data frame of histogram bar coordinates for
  [`plot.hv_mirror_hist`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md).

- `$meta`:

  Named list: `score_col`, `group_col`, `match_col`, `group_labels`,
  `binwidth`, `lower`, `upper`, `y_breaks`, `fill_labels` (readable
  legend labels named by fill key, for `scale_fill_manual(labels = )`),
  `n_obs`, `n_dropped`.

- `$tables`:

  Named list with two elements:

  `diagnostics`

  :   A named list of diagnostic summaries. Always contains `n_input`,
      `n_analyzed`, `n_dropped_missing_or_other_group`,
      `group_counts_before` (table), `score_summary_before` (`by`
      object), and `smd_before` (numeric SMD). In binary-match mode,
      additionally contains `group_counts_matched`,
      `matched_rate_by_group`, `score_summary_matched`, and
      `smd_matched`. In weighted IPTW mode, additionally contains
      `effective_n_by_group` (Kish's effective sample size, \\(\sum w)^2
      / \sum w^2\\, per group), `sum_weights` (the plain weight total
      per group, which `effective_n_by_group` reported under the old
      name) and `smd_weighted`.

  `working`

  :   The per-patient data frame after score rescaling and complete-case
      filtering, used for custom downstream diagnostics.

## See also

Worked recipe with rendered output:
<https://ehrlinger.github.io/hvtiGraphics/histograms.html>.

[`plot.hv_mirror_hist`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md)
to render as a ggplot2 figure,
[`theme_hv_manuscript`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
for the publication theme,
[`sample_mirror_histogram_data`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_mirror_histogram_data.md)
for example data.

Other Propensity Score & Matching:
[`hv_rmst_contrast()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_contrast.md),
[`hv_rmst_curves()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_curves.md),
[`plot.hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md),
[`plot.hv_rmst_contrast()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_rmst_contrast.md),
[`plot.hv_rmst_curves()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_rmst_curves.md),
[`sample_covariate_balance_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_covariate_balance_data.md)

## Examples

``` r
dta <- sample_mirror_histogram_data(n = 500, separation = 1.5)

# 1. Build data object
mh <- hv_mirror_hist(dta, group_col = "tavr",
                     group_labels = c("SAVR", "TF-TAVR"))
mh                    # print diagnostics summary
#> <hv_mirror_hist>
#>   Groups      : SAVR (above axis) vs TF-TAVR (below axis)
#>   Score col   : prob_t
#>   Match col   : match
#>   N obs       : 1000  (dropped: 0)
#>   Bin width   : 5
#>   Y range     : [-63, 66]
#>   $tables     : diagnostics, working
mh$tables$diagnostics # full diagnostics list
#> $n_input
#> [1] 1000
#> 
#> $n_analyzed
#> [1] 1000
#> 
#> $n_dropped_missing_or_other_group
#> [1] 0
#> 
#> $group_counts_before
#> 
#>   0   1 
#> 500 500 
#> 
#> $score_summary_before
#> working$group: 0
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   2.313  19.614  31.260  34.205  47.144  90.167 
#> ------------------------------------------------------------ 
#> working$group: 1
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   6.775  51.385  67.926  64.596  81.283  98.587 
#> 
#> $smd_before
#> [1] 1.565275
#> 
#> $group_counts_matched
#> 
#>   0   1 
#> 230 230 
#> 
#> $matched_rate_by_group
#>    0    1 
#> 0.46 0.46 
#> 
#> $score_summary_matched
#> working$group[matched_idx]: 0
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   6.904  38.323  48.337  48.565  61.152  90.167 
#> ------------------------------------------------------------ 
#> working$group[matched_idx]: 1
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   6.775  38.321  48.425  48.872  61.136  89.236 
#> 
#> $smd_matched
#> [1] 0.01837958
#> 

# 2. Bare plot -- undecorated ggplot returned by plot.hv_mirror_hist
p <- plot(mh)

# 3. Decorate: axis labels and theme
p +
  ggplot2::labs(x = "Propensity Score (%)", y = "Count") +
  theme_hv_poster()


# The first of group_levels is drawn above the axis: reverse both
# vectors to put TF-TAVR on top
mh_rev <- hv_mirror_hist(dta, group_col = "tavr", group_levels = c(1, 0),
                         group_labels = c("TF-TAVR", "SAVR"))
plot(mh_rev)

```
