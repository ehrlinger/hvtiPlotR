# Changelog

## hvtiPlotR 2.8.29

- [`hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup_panels.md)
  draws echo follow-up. `id_col` matches each echo to its patient, and
  the operation interval is read from `data` when the echo data do not
  carry it. `echo_by` names one `events` entry whose outcome colors the
  echo figures and drops echoes strictly after the patient’s event (one
  on the event day is kept), counted in `meta$n_echo_after_event`.
  `echo_count_col` gives the per-patient echo count when echoes come one
  per patient, and stops on a value that is not a finite, nonnegative
  whole number. Echoes that match no patient, or belong to a patient
  with no operation interval, are left out of the echo table and figures
  with one warning and counted in `meta`; duplicate patient ids in
  `data` stop with an error. An echo after the patient’s death is kept,
  warned about once and counted in `meta$n_echo_after_death`, with or
  without `echo_by`; without it a death is the earliest death panel that
  flags the patient. New tables `echo` and `echo_points` hold the
  per-patient last echo and count, and every echo kept.

- [`hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup_panels.md)
  returns `tables$potential`, each censored patient’s percentage of
  potential follow-up per panel (alive for a death panel, alive with no
  event for an event panel), with `meta$n_potential_over` counting
  values above 100 and a warning when there are any. For echo, the
  censored patients are those alive with no `echo_by` event, or alive
  without `echo_by`. The table and the count are present on every call,
  so an existing call whose `close_date` comes before its last follow-up
  now warns.

- [`plot.hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_followup_panels.md)
  adds the echo triangle (last echo against operation date), the
  echoes-per-patient figure (`echo_count`, and `echo_count_by` faceted
  by outcome under `echo_by`; the triangle maps shape to outcome only
  when there are at most six outcomes, color alone beyond that) and,
  with `potential = TRUE`, one percentage-of-potential figure per panel
  and for echo. The panel figures are unchanged and still come first, by
  panel name.

- The estimated close date, when `close_date` is not given, is now
  rounded up to a whole day rather than to the nearest, so no recorded
  follow-up falls after it, and with echo input it reaches the latest
  echo as well, so an echo cannot read over 100% of potential. With
  `echo_by`, an echo strictly after the patient’s event is left out of
  the panels’ ticks and of this estimate too, as it is of the echo
  table. It can be later than before.

## hvtiPlotR 2.8.28

- [`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md)
  leaves room right of the last column, so its node labels are no longer
  cut off at the panel edge (an “n = 114” label read “n = 11” with eight
  columns). It also drops the y axis: the vertical position is
  ggsankey’s stacking coordinate, which means nothing to a reader. The
  axis stays off when a complete theme such as
  [`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  is added afterwards.

- [`hv_ph_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ph_location.md)
  and the PNG path of
  [`hv_add_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_add_plot.md)
  open a graphics device of their own to measure or draw the plot. They
  now close only that device and make the caller’s device current again.
  Before, closing it left whichever device R chose next as current,
  which need not be the one the caller had.

- Release-gate fixes from a full CRAN Cookbook audit: the eight exported
  methods with an Rd page of their own and no examples
  ([`plot()`](https://rdrr.io/r/graphics/plot.default.html) for
  `hv_consort`, `hv_correlation_matrix`, `hv_hazard`, `hv_nnt` and
  `hv_survival_difference`;
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html),
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  and [`summary()`](https://rdrr.io/r/base/summary.html) for `hv_data`)
  now have examples; the commented-out code in the
  [`hv_ph_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ph_location.md)
  and
  [`hv_longitudinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_longitudinal.md)
  examples now runs;
  [`hv_legend_inside()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_legend_inside.md)’s
  example no longer guards ggplot2, which is imported; the introductory
  vignette puts back the ggplot2 theme it sets; and DESCRIPTION spells
  out HVTI (Heart, Vascular and Thoracic Institute), with a Title of 63
  characters.

- `Suggests` asks for hvtiRpropensity 0.2.3 or later, the first release
  with the `covariate_cols` argument the covariate-balance tests use;
  with an older install those tests skip.

- The Sankey layers
  [`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md)
  draws are now part of hvtiPlotR, adapted from David Sjoberg’s
  ‘ggsankey’ (MIT license; credited in `Authors@R` and
  `inst/COPYRIGHTS`). ‘ggsankey’ is not on CRAN, and as a hard
  dependency it failed `R CMD check --as-cran`‘s incoming-feasibility
  check; it is no longer a dependency, and a fresh install still draws
  Sankeys with nothing more to install. A test compares the built layers
  with ’ggsankey’‘s own output, for both `flow_fill` settings. ’dplyr’,
  which ‘ggsankey’ used and an install already pulled in, joins
  `Imports`.

- `Remotes` names only ‘hvtiRpropensity’ now, the one other package not
  on CRAN (in `Suggests`), so
  `remotes::install_github(dependencies = TRUE)` and pak still install
  it. `Additional_repositories: https://ehrlinger.r-universe.dev` points
  [`install.packages()`](https://rdrr.io/r/utils/install.packages.html)
  and `R CMD check` at it too.

## hvtiPlotR 2.8.27

- The vignette’s author link pointed at a retired Lerner staff page that
  now redirects to a 404; it points at the author’s ORCID record
  instead.

- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)’s
  examples run only the first deck under `R CMD check`; the six that
  follow are in `\donttest{}`, which
  [`example()`](https://rdrr.io/r/utils/example.html) still runs. All
  seven came close to the check’s 5-second limit for an example.

- [`plot.hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md)
  draws every patient as a white, outlined bar and fills the matched (or
  weighted) patients in their arm’s color from
  [`hv_group_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_group_palette.md),
  red above the axis and blue below, so a mirror histogram reads as
  matched against unmatched. It drew ggplot2’s default hue palette,
  which colored the unmatched patients salmon and green and made them
  look like two more groups. The weighted IPTW mode takes the same
  fills. A
  [`scale_fill_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
  added to the plot still replaces them; the global
  `ggplot2.discrete.fill` option no longer does.

- [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)’s
  help page had the sides reversed. The first of `group_levels` is drawn
  above the axis and the second below, as the code always drew it; the
  help page said “control first, treated second” with the treated bars
  above. The help page, the
  [`print()`](https://rdrr.io/r/base/print.html) method (which labeled
  the first group “control”) and a new test now agree with the drawing,
  so no existing figure moves.

- [`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md)
  takes `flow_fill`. The default, `"source"`, colors each ribbon by the
  cluster it leaves, as before. `"destination"` colors it by the cluster
  it enters, so a ribbon from F at K = 6 that arrives at A at K = 7
  reads as A rather than as F. Node boxes and labels keep their own
  colors either way.

## hvtiPlotR 2.8.26

- [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)
  takes `weights_col`, for a weighted
  (e.g. inverse-probability-of-treatment) Kaplan-Meier curve fitted with
  `survfit(..., weights = , robust = TRUE)`. Rows with a missing weight
  are excluded and counted like any other incomplete row. Zero-weight
  rows are left out of the weighted cohort (curve, at-risk table and
  `n_obs`) and counted in `$meta$n_zero_weight`, and a fit or stratum
  with no positive weight is an error. The at-risk table stays an
  unweighted head count, while `$data` reports weighted `n.risk` and
  `n.event`. Unweighted fits are unchanged. The `survival` floor rises
  to 3.1-12, the release that made `survfit()`’s `robust` option
  consistent
  ([\#272](https://github.com/ehrlinger/hvtiPlotR/issues/272)).

## hvtiPlotR 2.8.25

- [`plot.hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_hazard.md)
  gains `ci_geom`. `"line"` draws the confidence limits as dashed lines,
  as the SAS manuscript figures do; the default `"ribbon"` is unchanged.
- [`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md)
  gains `bars`, a table of error bars drawn at chosen times only, the
  “locate the confidence bands” times of the SAS figures. It reads the
  empirical column names, and draws under either `emp_geom`, steps
  included.
- New
  [`hv_axes_origin()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_axes_origin.md)
  finishes a figure with axes that cross at (0, 0): no padding past the
  limits, axis lines drawn over
  [`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  which blanks them, and no clipping at the panel edge.

## hvtiPlotR 2.8.24

- [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md):
  `km$data$life`, and the `plot(km, type = "life")` curve drawn from it,
  is now the exact area under the Kaplan-Meier step curve, the
  restricted mean survival time, matching
  [`hvtiRpropensity::ps_rmst()`](https://ehrlinger.github.io/hvtiRpropensity/reference/ps_rmst.html)
  and `summary.survfit()`’s `rmean`. It used the SAS `%kaplan` formula
  `Δt·(3·S(t) − S(t_prev))/2`, and applied it on censored rows as well
  as event rows, so it matched neither SAS nor the exact area. `life`
  and `proplife` are now larger than before wherever an event has
  occurred. `life` is `0` at time zero rather than `NA`, and the
  `"life"` plot is drawn as a line rather than steps, since the integral
  is piecewise linear
  ([\#258](https://github.com/ehrlinger/hvtiPlotR/issues/258)).

## hvtiPlotR 2.8.23

- [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)’s
  `$tables$report` no longer carries the last estimate past the end of
  follow-up. A report time beyond a stratum’s last observed time now
  gives `NA` for `surv`, `lower`, `upper` and `n.event`, and `n.risk` is
  taken from `$tables$risk`, so the two tables agree at every report
  time. Before, `n.risk` was the count at the last event at or before
  the report time, one or more too high.

- [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)’s
  `life` and `proplife` keep the SAS `%kaplan` formula
  `Δt(3S − S_prev)/2` for SAS parity, and the documentation now says
  what it is. It was described as a trapezoid; it is not. It falls short
  of the exact step-function area `Δt·S_prev` by `1.5·Δt·(S_prev − S)`
  at each event, so it understates the restricted mean survival time.
  [`hvtiRpropensity::ps_rmst()`](https://ehrlinger.github.io/hvtiRpropensity/reference/ps_rmst.html)
  computes the exact RMST. Flagged for a later look in
  [\#258](https://github.com/ehrlinger/hvtiPlotR/issues/258).

- [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)’s
  documentation now says that `cumhaz` is the Nelson-Aalen estimate
  under either `method`, not `-log S(t)`, and that `log_cumhaz` is built
  on it. The `"nelson-aalen"` method’s “log” interval is on the survival
  scale, a plain Wald interval on `H(t)`.

- [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)’s
  `effective_n_by_group` is now Kish’s effective sample size,
  `(Σw)²/Σw²`, the one meaning effective N has across the hvtiR family.
  It was the plain weight total, which moves to a new `sum_weights`
  element.

- [`hv_correlation_matrix()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_correlation_matrix.md)
  defaults to `method = "spearman"`, matching
  `hvtiRtables::hv_correlation_table()` and the SAS exemplar. Pass
  `method = "pearson"` for the old coefficient.

- [`hv_consort_exclude()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_consort_exclude.md)
  no longer passes through a patient whose value for an exclusion
  criterion is missing. When no rule matches outright, the patient is
  excluded as `"Criterion missing: <reason>"` for the first rule it
  could not be checked against, a separate line in the diagram’s side
  box and a new `n_missing` column in
  [`hv_consort_summary()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_consort_summary.md),
  and a count in the tracker’s print.

- [`hv_consort_start()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_consort_start.md)
  refuses a `patient_id` column with a repeated or missing value. The
  error gives the column and a count, never the identifiers themselves.

- Study-specific defaults are deprecated, and from 2.9.0 each argument
  is required.
  [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)’s
  `origin_year`, `study_start`, `study_end` and `close_date`, and
  [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)’s
  `group_col` (`"tavr"`) and `group_labels` (`"SAVR"`, `"TF-TAVR"`),
  still fall back to the old values for now, with a warning once per
  session.

- [`make_footnote()`](https://ehrlinger.github.io/hvtiPlotR/reference/make_footnote.md)
  and
  [`makeFootnote()`](https://ehrlinger.github.io/hvtiPlotR/reference/make_footnote.md)
  lose the [`getwd()`](https://rdrr.io/r/base/getwd.html) default for
  the footnote text, which stamped a filesystem path on the figure.
  Omitting the text now draws only the prefix and timestamp, with a
  once-per-session warning, and from 2.9.0 it is an error.

- Supplying only one of `lower_col` and `upper_col` (or `emp_lower_col`
  and `emp_upper_col`) is now an error in
  [`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md),
  [`hv_survival_difference()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival_difference.md),
  [`hv_nnt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nnt.md),
  [`hv_nonparametric()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nonparametric.md),
  [`hazard_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hazard_plot.md),
  [`survival_difference_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/survival_difference_plot.md)
  and
  [`nnt_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/nnt_plot.md).
  The band used to vanish without a word.

- [`save_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_manuscript.md)’s
  `draft_file` keeps the deliverable’s `scale` and `bg`. A draft in the
  file’s own format takes `device` and every `...` argument; a draft in
  another format takes the device-independent ones.

- [`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md),
  [`hv_rmst_contrast()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_contrast.md)
  and
  [`hv_rmst_curves()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_curves.md)
  no longer swallow arguments they do not use: a misspelled argument is
  now R’s “unused argument” error.

- `hv_panel_box(mode)` is deprecated. It never had an effect, and it is
  removed in 2.9.0.

- [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)’s
  dropped-rows message names
  [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md),
  not the old `mirror_histogram`.

- The deprecated theme aliases name the release that removes them,
  2.9.0.
  [`hazard_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hazard_plot.md),
  [`survival_difference_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/survival_difference_plot.md)
  and
  [`nnt_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/nnt_plot.md)
  say they are superseded, not deprecated, with no removal scheduled.

- The new deprecation warnings and the theme aliases’ warnings carry the
  class `hvtiPlotR_deprecated`, so a caller can catch or muffle them
  precisely.

- Argument names follow the hvtiR API rubric. Every old name keeps
  working, with a warning once per session (class
  `hvtiPlotR_deprecated`), until 2.9.0. Passing both the old and the new
  name is an error.

  - Every argument that names a column ends in `_col`. In
    [`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md),
    `time`, `status` and `group` become `time_col`, `event_col` and
    `group_col`. In
    [`hv_rmst_contrast()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_contrast.md),
    `estimator`, `diff`, `lo` and `hi` become `estimator_col`,
    `diff_col`, `lo_col` and `hi_col`. In
    [`hv_rmst_curves()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_curves.md),
    `facet`, `arm`, `time` and `surv` become `facet_col`, `arm_col`,
    `time_col` and `surv_col`.
  - The data frame comes first, as `data`. That replaces `curve_data` in
    [`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md),
    [`hazard_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hazard_plot.md),
    [`hv_nonparametric()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nonparametric.md)
    and
    [`hv_ordinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ordinal.md);
    `diff_data` in
    [`hv_survival_difference()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival_difference.md)
    and
    [`survival_difference_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/survival_difference_plot.md);
    `nnt_data` in
    [`hv_nnt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nnt.md)
    and
    [`nnt_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/nnt_plot.md);
    `curves` in
    [`hv_rmst_curves()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_curves.md);
    and `x` in
    [`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md).
  - Every argument that takes one or more columns ends in `_cols`.
    `vars` becomes `var_cols` in
    [`hv_correlation_matrix()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_correlation_matrix.md),
    [`hv_eda_pages()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda_pages.md)
    and
    [`eda_select_vars()`](https://ehrlinger.github.io/hvtiPlotR/reference/eda_select_vars.md);
    `axes` becomes `axis_cols` in
    [`hv_alluvial()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_alluvial.md);
    `sets` in
    [`hv_venn()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_venn.md)
    and `intersect` in
    [`hv_upset()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_upset.md)
    become `set_cols`; and `event_col`, `event_time_col` become
    `event_cols`, `event_time_cols` in
    [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md).
  - [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)’s
    `powerpoint` becomes `file`.
  - `line_width` becomes `linewidth`, ggplot2’s name, in
    [`hazard_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hazard_plot.md),
    [`survival_difference_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/survival_difference_plot.md),
    [`nnt_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/nnt_plot.md)
    and the [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
    methods for `hv_hazard`, `hv_survival_difference`, `hv_nnt`,
    `hv_nonparametric`, `hv_ordinal` and `hv_spaghetti`.
  - [`hv_consort_start()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_consort_start.md)
    takes the ID column as a string, `patient_id_col`. An unquoted name,
    named `patient_id` or passed by position, still works.
  - [`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md)’s
    deprecated `alpha` now warns once per session, like the others,
    instead of printing a message that quiet mode would hide.

- [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
  puts each time column before its status column, as
  `survival::Surv(time, event)` does: `death_time_col, death_col`, then
  `event_time_col, event_col`. Every argument after `iv_opyrs_col` must
  therefore be passed by name; a value given by position that would bind
  there, in a fully positional call or a mixed one, is an error (class
  `hvtiPlotR_positional_reorder`) rather than a silent swap. A status
  column must be logical, 0/1, or text or a factor that
  [`as.logical()`](https://rdrr.io/r/base/logical.html) reads.

- Informational messages go through the family quiet mode:
  `options(hvti.quiet = TRUE)` silences them. Warnings and errors are
  unaffected.

- Errors a caller may want to catch carry `hvtiPlotR_<condition>`
  classes: `hvtiPlotR_missing_column`, `hvtiPlotR_missing_package`,
  `hvtiPlotR_role_palette_capacity` and
  `hvtiPlotR_group_palette_capacity`. The palette errors keep their old
  classes, `hv_role_palette_capacity` and `hv_group_palette_capacity`,
  until 2.9.0.

- [`provenance_footnote()`](https://ehrlinger.github.io/hvtiPlotR/reference/provenance_footnote.md)
  gains `record`, which reads the hvtiR seven-field provenance record.
  The record supplies the commit (its `sha`), the producing package’s
  version and the time; it adds the seed when the seed is not `NA`, and
  prints `"commit unknown"` or `"time unknown"` when the `sha` or `time`
  is `NA`. Its errors name the function and carry class
  `hvtiPlotR_invalid_provenance`.

- Messages and errors touched here name their function, as `fn():`.

- Hover labels on a categorical EDA panel no longer fail when the x
  variable has missing values. Every category’s bar in the missing bin
  shared one group, so its tooltip was dropped and the plot stopped with
  “object ‘tooltip’ not found”. Each bar in that bin now keeps its own
  tooltip.

- Documentation uses the renamed arguments throughout. The
  [`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md)
  and
  [`hazard_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hazard_plot.md)
  column arguments refer to `data`, not `curve_data`;
  [`hv_eda_pages()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda_pages.md)
  describes `var_cols`; the vignettes name `axis_cols`, `var_cols`,
  `event_cols`, `event_time_cols` and
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)’s
  `file`; and the
  [`hv_fit_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_fit_location.md)
  example no longer passes
  [`hv_panel_box()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_panel_box.md)
  its deprecated `mode`.

- The SAS migration guide’s alluvial example names its `axis_cols`, and
  its UpSet example no longer passes
  [`sample_upset_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_upset_data.md)
  an argument it does not have, so both run as written.

- The
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  argument table in the decorators vignette adds `panel_box`, `fit` and
  `align`, the default panel-anchored placement, and notes that `width`,
  `height`, `left` and `top` place the plot only when
  `panel_box = NULL`. The README and that vignette list
  [`theme_hv_ppt_slate()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  among the themes.

- The `sample_*()` generators that draw random data take `seed = NULL`
  to draw from the session’s random-number stream without setting a
  seed. The default, `42`, still gives the same data on every call and
  leaves the caller’s stream as it was. Before, `seed = NULL` warned and
  could not opt out.

- [`sample_hazard_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_data.md),
  [`sample_nnt_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nnt_data.md),
  [`sample_survival_difference_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_survival_difference_data.md),
  [`sample_nonparametric_curve_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_curve_data.md)
  and
  [`sample_nonparametric_ordinal_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_ordinal_data.md)
  compute their curves analytically, and their documentation now says
  `seed` has no effect on them. Before, it called `seed` a random seed,
  implying different seeds give different curves.

- Examples that run in a few seconds are no longer wrapped in
  `\donttest{}`, so `R CMD check` runs them every time.

- The maintainer is declared as copyright holder (`cph`) in `Authors@R`.

- The installed vignettes draw their figures as SVG through ‘svglite’, a
  new Suggests, so the package tarball drops from 9.6 MB to 4.3 MB,
  under the 5 MB the CRAN Cookbook asks for, and the figures stay sharp
  at any zoom. The pkgdown site keeps its retina PNGs, as does a build
  without ‘svglite’.

- [`hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup_panels.md)
  can read the origin year from the data. Name the operation date in the
  new `opdate_col` and leave `origin_year` `NULL`: each patient’s date
  less their `opyrs_col` lands on the origin the build counted from.
  Given both, a disagreement stops, since a wrong origin slides every
  point along the x-axis and shows no other symptom; this is the “first
  operation in 1992” report on a 2014 to 2026 cohort.
  `meta$origin_source` says which it was.

## hvtiPlotR 2.8.22

- `ggiraph` moves from Suggests to Imports, so installing hvtiPlotR
  installs it. Without it, EDA pages drawn with `interactive = NULL`,
  the default, fell back to static bars with no hover labels and said
  nothing, and studies were installing it by hand to get them.

- The
  [`hv_girafe()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_girafe.md)
  example no longer guards on ggiraph being installed, since ggiraph is
  now an import and the example runs wherever the package does.

- `gdtools` moves from Suggests to Imports.
  [`hv_girafe()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_girafe.md)
  calls it directly, and `ggiraph` already required it, so this installs
  nothing new.

## hvtiPlotR 2.8.21

- [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
  prints its message only when it drops rows, rather than on every call.
  The counts stay in `$tables$diagnostics`.

- `scales` moves from Suggests to Imports. It is already a hard
  dependency of `ggplot2`, so this installs nothing new, and examples
  and vignettes can use it directly.

- [`save_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_manuscript.md)
  gains `footnote`, which prints a figure’s provenance in a strip
  reserved below the plot, in `file` and `draft_file` alike, PDF, PNG
  and TIFF. The plot keeps its `width` x `height`; the file is taller by
  the strip, and the saved dimensions come back in the `"dims"`
  attribute of the returned path (`"draft_dims"` for the draft). The
  note is measured with each output device’s own metrics, set at 8 pt
  and shrunk to fit one line down to a 6 pt floor; past the floor it
  wraps, between fields first, so a field that fits a line, the commit
  ID among them, is never broken, and then inside a field too wide for a
  line at `/`, `.` and spaces. It is never clipped. The height is
  rounded up to a whole pixel or point, so `"dims"` reports the height
  written. A patchwork keeps every panel. `footnote = NULL`, the
  default, writes exactly what it wrote before (hvtiR figure-provenance
  design, section 3 and R4).

- New
  [`provenance_footnote()`](https://ehrlinger.github.io/hvtiPlotR/reference/provenance_footnote.md)
  builds the note’s fields from the parts it is given, the render commit
  first and printed as given, never shortened, so a verified unique
  abbreviation or an `"uncommitted"` marker survives whole:
  `<commit> · <job path> · R x.y.z · hvtiPlotR a.b.c · hvtiRtemplates d.e.f · YYYY-MM-DD HH:MM`.
  hvtiPlotR knows nothing of git or studies and takes no new dependency.

- `save_manuscript(footnote =)` reports the width written as well as the
  height, including from a raster device passed as a function, such as
  `device = ragg::agg_png`, and keeps the note 6 to 8 pt under ragg’s
  `scaling`, which clipped it. The strip takes a patchwork’s
  `plot_annotation(theme =)` background.

- [`provenance_footnote()`](https://ehrlinger.github.io/hvtiPlotR/reference/provenance_footnote.md)
  rejects a blank `job` or `commit`, and an `NA` version name.

- [`make_footnote()`](https://ehrlinger.github.io/hvtiPlotR/reference/make_footnote.md)
  no longer says to omit provenance from publication figures: a saved
  figure, publication included, takes it from
  `save_manuscript(footnote =)`.

## hvtiPlotR 2.8.20

- New `hv_group_palette(levels)`: the house colors for the groups
  compared in an outcome figure, named by group. One group is black; two
  to five take Paul Tol’s vibrant palette led by red `#CC3311` and blue
  `#0077BB`, then teal, magenta and cyan; six or seven switch to the
  muted overflow; more is an error of class `hv_group_palette_capacity`.
  Red and blue now mean the event and censored only in figures that draw
  those roles
  ([`hv_role_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_role_palette.md));
  in an outcome curve they are the two groups that stay most distinct
  for a colorblind reader.

## hvtiPlotR 2.8.19

- [`plot.hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_survival.md)
  gains `curve = c("step", "line")`. `"line"` joins the events with
  straight lines, as the SAS `%kaplan` figures do, on the `"survival"`,
  `"cumhaz"` and `"loglog"` plots: it draws time zero, each event and
  each stratum’s last row, and skips the censored rows between, so a
  censoring time puts no corner in the line. The CI ribbon follows the
  same rows. The default, `"step"`, draws exactly as before.

- [`plot.hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md)
  gains `split_tall` (default `FALSE`) and `split_mult` (default 1.5).
  When one arm piles into a single bin, say 648 of 685 patients at a
  score of 95 to 100%, that bar flattens the figure and the small arm
  and the matched bars cannot be read. With `split_tall = TRUE` the
  y-axis is sized to `split_mult` times the tallest matched (or
  weighted) bar or tallest bar of the smaller arm. Any taller “all
  patients” bar is cut by a white gap, set above the tallest matched
  bar, and labeled with its full count. The limits are set in
  [`coord_cartesian()`](https://ggplot2.tidyverse.org/reference/coord_cartesian.html),
  which clips the bar; the scale limits used otherwise would drop it.

- The mirrored histogram’s fill legend reads “SAVR, all”, “SAVR,
  matched” (or “weighted”), and so on, from `group_labels`, in place of
  the internal keys `before_g0`, `matched_g1`.
  [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
  stores the labels in `meta$fill_labels` for a
  `scale_fill_manual(labels = )` that replaces the default fill scale.

## hvtiPlotR 2.8.18

- The role colors are now Paul Tol’s vibrant red `#CC3311` for an event
  and blue `#0077BB` for censored, replacing Okabe-Ito vermilion
  `#D55E00` and blue `#0072B2`. Readers asked for a red that reads as
  red. Beside the rotation’s bluish green the colorblind margin narrows
  a little (smallest CIELAB distance 47 deuteranopic and 34 protanopic,
  against 53 and 37), and stays well clear of the red-green pairs that
  fail. When a role is present the rotation still drops its own blue and
  vermilion, so no other level is mistaken for the event or for
  censored.
  [`hv_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_palette.md)
  and
  [`hv_ppt_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ppt_palette.md)
  are unchanged.

## hvtiPlotR 2.8.17

- [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
  draws competing non-fatal events in one event panel. `event_col` and
  `event_time_col` take vectors, one element per event, and
  `event_levels` takes one label per event between “No event” and
  “Death”. The earliest event that strictly precedes death sets the
  state. A tie between two non-fatal events goes to the one listed
  first, and a tie with death still goes to death. A single event draws
  exactly as before.
- [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
  gains an echo layer, a gray tick at each echo’s interval along the
  patient’s follow-up, on both panels. `echo_time_col` alone reads one
  echo per patient from `data`. A missing value there means no echo, not
  an incomplete record, and is counted in `meta$n_no_echo` without a
  warning. `echo`, a data frame with one row per echo, draws every echo
  instead, and incomplete rows are excluded with a warning.
  [`plot.hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_followup.md)
  gains `echo`, `echo_shape`, `echo_size` and `echo_color`.
- [`hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup_panels.md)
  passes both through: an `events` entry accepts vector `event`, `time`
  and `label`, and `echo`, `echo_time_col` and `echo_opyrs_col` reach
  every panel.

## hvtiPlotR 2.8.16

- [`hv_fit_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_fit_location.md),
  [`hv_add_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_add_plot.md),
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  and
  [`hv_ph_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ph_location.md)
  now measure the plot on the device
  [`rvg::dml()`](https://davidgohel.github.io/rvg/reference/dml.html)
  draws the slide with, so the panel lands on `panel_box` whatever the
  axis labels say. They measured on `pdf(NULL)`, whose PostScript font
  database has no “Arial”, the PPT themes’ font: the substitute metrics
  put the panel’s left edge up to half an inch off the box on Linux (by
  an amount that changed with the y labels) and about 0.2 in off on
  macOS, while the right edge stayed put. The measurement now uses the
  same fonts as the slide, so the fit-to-slide text scaling also sees
  the true label sizes.
- [`hv_panel_box()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_panel_box.md)
  is 4.11 in high, down from 4.15 in, in both the wide (16:9) and the
  provisional standard (4:3) windows; width, left and top are unchanged.
  Measured in real Arial Bold, the PPT themes’ 32 pt x-axis text and 40
  pt x-axis title need 1.48 in below the panel, not the 1.43 in the 4.15
  in window was sized from, so at 4.15 in every default PPT slide would
  have stepped down to 30 pt. Pass
  `panel_box = list(width = 9.98, height = 4.15, left = 2.9, top = 1.85)`
  to rebuild a deck at the 2.8.14 geometry.

## hvtiPlotR 2.8.15

- [`hv_fit_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_fit_location.md),
  [`hv_add_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_add_plot.md)
  and
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  gain `align = c("panel", "fill")`. The default, `"panel"`, is
  unchanged: every panel lands on `panel_box`. `"fill"` keeps the
  panel’s height and top but sets its left edge and width from the
  chrome measured around it, so the whole figure spans the slide,
  centered, with `margin` (default 0.45 in) clear on each side. Plots
  with short y labels (Sankeys, maps) no longer leave the 2.9 in
  reserved for long labels empty on the left. The fitted result and the
  `"hv_fit"` attribute now carry the `panel_box` used. The placement is
  repeated until the margins hold, since a title wider than the plot
  overhangs by an amount that changes with the panel width, and text too
  wide for the margins steps down like any other overflow.

## hvtiPlotR 2.8.14

- [`hv_panel_box()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_panel_box.md)
  returns a larger standard window,
  `list(width = 9.98, height = 4.15, left = 2.9, top = 1.85)`, up from
  8.79 by 3.9 in at 2.67 in left, 1.6 in top. The window now depends on
  the slide format, the slide’s aspect ratio, and not on the color
  template: the dark, light and slate templates share it. A new `format`
  argument picks `"wide"` (16:9, 13.333 by 7.5 in, the default and every
  bundled template) or `"standard"` (4:3, 10 by 7.5 in); `mode` is still
  accepted and has no effect.
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  and
  [`hv_add_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_add_plot.md)
  read the format from the template’s slide size and stop on any other
  size unless `panel_box` is given. In the wide window the 2.9 in on the
  left leaves room for long y labels, the 0.45 in above the panel holds
  facet strips and plot titles below the slide title, which ends at 1.33
  in, and the 1.5 in below (1.45 in inside the slide edge) holds the PPT
  themes’ 32 pt x-axis text and 40 pt x-axis title with its margin,
  about 1.43 in, so those themes fit at full size.
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  therefore places every figure larger. Pass
  `panel_box = list(width = 8.79, height = 3.9, left = 2.67, top = 1.6)`
  to rebuild an old deck at its old geometry.

- The standard (4:3) window,
  `list(width = 7.25, height = 4.15, left = 2.3, top = 1.85)`, is
  provisional: it follows the wide window’s rules, with 2.3 in on the
  left and 0.45 in on the right, but has not yet been checked on a real
  4:3 deck.

- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  now fits each plot to the slide. The panel stays on `panel_box`; when
  the axis text, axis titles, facet strips or plot title around it would
  leave the slide or cross the slide title, the plot’s text is reduced,
  2 pt at a time at the PPT themes’ 32 pt base size, down to 12 pt. Text
  margins set in absolute units shrink in step with the text, so a
  reduced slide also gets back the room the margins took above and below
  the panel; a plot with both facets and a plot title then fits. A
  message names each reduction, and a warning replaces the old “plot
  chrome does not fit” warning only when 12 pt text still does not fit.
  `fit = FALSE` keeps the plot’s own sizes.

- New
  [`hv_fit_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_fit_location.md)
  returns the fitted plot, its
  [`officer::ph_location()`](https://davidgohel.github.io/officer/reference/ph_location.html)
  placement, the text scale used and whether the figure fits. The figure
  it checks includes the actual extent of title, subtitle and caption
  text placed by its `hjust`, so a title wider than the slide fails the
  check even when its cell fits. That includes the titles of plots
  inside a nested patchwork, and a
  [`plot_annotation()`](https://patchwork.data-imaginist.com/reference/plot_annotation.html)
  title, subtitle or caption with no theme of its own shrinks with the
  rest of the text: patchwork draws it with the global theme.

- [`hv_ph_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ph_location.md),
  and so
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md),
  now measures a patchwork whole, through
  [`patchwork::patchworkGrob()`](https://patchwork.data-imaginist.com/reference/patchworkGrob.html).
  [`ggplotGrob()`](https://ggplot2.tidyverse.org/reference/ggplotGrob.html)
  of a patchwork built only its last plot, so the other plots’ axis
  labels and the
  [`plot_annotation()`](https://patchwork.data-imaginist.com/reference/plot_annotation.html)
  title, subtitle and caption were left out of the placement. The panel
  rectangle now holds the union of every plot’s panels.

- New
  [`hv_add_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_add_plot.md)
  places one plot on the current slide of an `officer` deck, fitted
  around `panel_box`, as an editable vector. When the vector insert
  fails, as a dense point cloud can make libxml2 do, it places a
  transparent PNG rendered at exactly the fitted size at the same
  location, so the panel still lands on `panel_box`. The returned deck
  carries the scale, fit and PNG use in its `"hv_fit"` attribute.

## hvtiPlotR 2.8.13

- Pages from
  [`plot.hv_eda_pages()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda_pages.md)
  no longer crowd their panels’ y axes. On a percent or count page the
  panels in a row share one y axis, drawn on the leftmost panel, with
  one “Proportion” or “Count” title for the page. Requires patchwork
  1.3.1, the first release that works with ggplot2 4.0; the old floor of
  1.1.0 could not combine pages with a theme through `&`.

- A continuous panel from
  [`plot.hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda.md)
  no longer repeats its label as the y-axis title. The label stays as
  the panel title, and the axis takes a short form of it: the label’s
  trailing parenthesised units, `min` from
  `"Interval:Total Myocardial Ischemia (min)"`, or else the column name.
  On a page of small panels the rotated label ran past its panel into
  the next.

- [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  and
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  now size facet titles (`strip.text`) at `base_size * 0.75`, 24 pt at
  the default 32, up from `base_size / 2` (16 pt), which read as too
  small on slides. Chain `+ theme(strip.text = element_text(size = 16))`
  for the old size.

- [`hv_panel_box()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_panel_box.md)
  now returns the same rectangle for the dark and light templates,
  `list(width = 8.79, height = 3.9, left = 2.67, top = 1.6)`, so
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  places dark-template figures 0.31 in lower and 0.52 in shorter than
  before. Both templates share one title placeholder (to 1.33 in), and
  the old dark rectangle started at 1.29 in, inside it: the larger facet
  titles touched the slide title. Pass
  `panel_box = list(width = 8.79, height = 4.422, left = 2.67, top = 1.29)`
  to rebuild an old dark deck at its old geometry.

- [`theme_hv_ppt_slate()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  now draws geoms that have no color of their own in black on its white
  panel. It inherited the dark theme’s white ink, so under ggplot2 4.0
  an uncolored
  [`geom_line()`](https://ggplot2.tidyverse.org/reference/geom_path.html),
  [`geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html)
  or
  [`geom_hline()`](https://ggplot2.tidyverse.org/reference/geom_abline.html)
  drew white on white and vanished. Text outside the panel stays white.
  Decks that worked around this with
  `+ theme(geom = element_geom(ink = "black", paper = "white"))` keep
  working.

## hvtiPlotR 2.8.12

- The bundled dark and light templates now share one set of layout
  names: Title Slide, Section Header, Title and Content, Two Content,
  Title Only and Blank. In the light template “Custom Layout” is now
  “Title Only”, “1_Custom Layout” is “Section Header” and “1_Title
  Slide” is “Title Slide” (its picture-only “Title Slide” is now “Title
  Slide Background”); in the dark template “1_Title Only” is “Section
  Header”.
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  still accepts the old names, with a one-time message. Calls to
  [`officer::add_slide()`](https://davidgohel.github.io/officer/reference/add_slide.html)
  with an old name must change to the new name.
- New
  [`hv_ppt_layout()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ppt_layout.md)
  returns the layout name for a slide role (`"figure"`, `"section"`,
  `"title"`, `"content"`, `"two"`, `"blank"`).
- New slate template, `hv_ppt_template_slate.pptx`: a solid `#384D60`
  background with centered white Arial titles, on the dark template’s
  layouts and plotting window. New
  [`theme_hv_ppt_slate()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  pairs with it: the dark theme’s white bold axes on the slate, with a
  white plotting panel for light-palette data colors and dark gray
  inward ticks. `hv_panel_box("slate")` and template detection in
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  cover it.
- The three templates are generated by `data-raw/build_ppt_templates.R`
  from source copies in `data-raw/templates/`; refresh the dark master
  there and rerun the script.

## hvtiPlotR 2.8.11

- The README’s Installation section now leads with `hvtiR::install()`,
  which installs the whole HVTI R family in one call, and then gives
  `pak::pak("ehrlinger/hvtiPlotR")` for this package alone.

- [`sample_goodness_followup_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_goodness_followup_data.md)
  now simulates loss to follow-up (`loss_rate`, default `0.03` per
  year), so the goodness-of-follow-up plot it feeds looks like real
  data: lost patients are censored before `close_date` and fall below
  the diagonal. Until now every survivor sat exactly on the diagonal,
  the pattern of follow-up computed to the close date rather than to
  last contact. `loss_rate = 0` gives the old complete follow-up. The
  same seed now returns different `iv_dead`, `dead`, `iv_event`,
  `ev_event` and `deads` values.

- The goodness-of-follow-up passages in the vignettes no longer describe
  points above the diagonal as passive surveillance. `close_date` is the
  date the dataset was frozen, so follow-up past it is a data error, and
  they now say so.

- The theme help page
  ([`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  and its siblings),
  [`hv_consort_summary()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_consort_summary.md)
  and
  [`is_hv_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/is_hv_data.md)
  have help-page examples, and a
  [`hazard_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hazard_plot.md)
  example comment no longer calls a `\donttest{}` block “dontrun”.

- [`plot.hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda.md)
  and
  [`plot.hv_eda_pages()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda_pages.md)
  gain `interactive`, which gives the bars of a percent or count panel
  hover labels: each bar’s tooltip names its category, its `x` bin, and
  its count and percent of the bin. The default, `NULL`, turns them on
  in knitr HTML output when ggiraph is installed. Printed or saved, a
  plot is the same as before. The new
  [`hv_girafe()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_girafe.md)
  renders a plot or page as an HTML widget without embedding font files,
  which kept an 8-panel page at 0.4 MB rather than 8.6 MB. ggiraph and
  gdtools join Suggests.

- [`save_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_manuscript.md)
  writes TIFF as well as PNG, and TIFF is the default. A new `format`
  argument, `"tiff"` (default) or `"png"`, supplies the extension for a
  `file` or `draft_file` given without one, unless you pass a `device`,
  in which case `file` is used as given. A TIFF is written by
  [`ragg::agg_tiff()`](https://ragg.r-lib.org/reference/agg_tiff.html),
  through ggplot2, with LZW compression at `dpi`, the same pixel
  geometry as the PNG, so a 6 x 4 in figure at 300 dpi is 1800 x 1200
  pixels and tens of kilobytes rather than the several megabytes of the
  uncompressed TIFF
  [`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html)
  writes. An extension you write always wins, so a `.png` meant for an
  HTML report stays a PNG; browsers do not display TIFF. `ragg` is now
  imported.

- [`?save_ppt`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  now documents the `panel_box` default the code uses,
  `list(width = 8.79, height = 4.422, left = 2.67, top = 1.29)`; it gave
  other values before
  ([\#229](https://github.com/ehrlinger/hvtiPlotR/issues/229)).

- `ragg` is floored at 1.2.1. Earlier versions crash R when writing a
  TIFF with a transparent background, which
  [`save_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_manuscript.md)
  now writes by default for an extension-less path.

- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  uses a shorter, lower panel rectangle with the bundled light template
  (`hv_panel_box("light")`: 8.79 x 3.9 in at left 2.67, top 1.6), so
  facet strips clear its taller title placeholder and the axis titles
  stay above the bottom edge. The dark template keeps 8.79 x 4.422 at
  1.29. New exported
  [`hv_panel_box()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_panel_box.md)
  returns either rectangle; pass `panel_box = hv_panel_box("light")` for
  a copy of the light template kept elsewhere
  ([\#229](https://github.com/ehrlinger/hvtiPlotR/issues/229)).

- `ragg` is now imported explicitly (`agg_tiff`):
  [`ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html)
  writes
  [`save_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_manuscript.md)’s
  TIFF and PNG through ragg only when it is installed, so the package
  declares and imports it. Clears R CMD check’s “Namespace in Imports
  field not imported from: ‘ragg’” NOTE.

## hvtiPlotR 2.8.10

- The SAS examples in `inst/plot.example.sas` and the introductory
  vignette use `/studies/<study>` in place of the production study they
  were taken from.

- [`hv_balance()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_balance.md)
  now takes a
  [`cobalt::bal.tab()`](https://ngreifer.github.io/cobalt/reference/bal.tab.html)
  result (built with `binary = "std"` and `continuous = "std"`), a
  multi-category `bal.tab` (one facet row per pairwise comparison), an
  hvtiRpropensity `ps_match()` or `ps_weight()` object, or a list of any
  one of those, one per imputation, averaged: SMD and KS take the
  arithmetic mean, the variance ratio the geometric mean. It multiplies
  SMDs by 100 itself. When a `bal.tab` was built with `un = FALSE`
  (cobalt’s default with weights), only the adjusted group is drawn and
  a message says to re-run with `un = TRUE`. A `bal.tab` holding several
  weight sets stops with a message to build one per weight set, and a
  named `group_labels` vector is accepted
  ([\#219](https://github.com/ehrlinger/hvtiPlotR/issues/219)).

- `hv_balance(stats = c("smd", "variance_ratio", "ks"))` draws
  variance-ratio and KS panels beside the SMD panel, so distributional
  imbalance that exact mean balance hides is visible. Data frames select
  panels with `stat_col` and facet by comparison with `pair_col`
  ([\#219](https://github.com/ehrlinger/hvtiPlotR/issues/219)).

- New
  [`hv_balance_height()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_balance_height.md)
  suggests a figure height for the number of covariate rows;
  [`hv_balance()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_balance.md)
  stores it in `$meta$suggested_height`
  ([\#219](https://github.com/ehrlinger/hvtiPlotR/issues/219)).

## hvtiPlotR 2.8.9

- [`hv_panel_size()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_panel_size.md)
  and
  [`hv_ggsave_dims()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ggsave_dims.md)
  no longer leave a graphics device open.
  [`ggplotGrob()`](https://ggplot2.tidyverse.org/reference/ggplotGrob.html)
  opens R’s default device when none is open, and both called it before
  opening their own null device, so each call outside a plotting session
  left a `pdf` device behind; with a device already open, it stays the
  current one.

## hvtiPlotR 2.8.8

- [`hv_panel_size()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_panel_size.md)’s
  page is 6.5 inches wide by default, a journal’s text width, and a
  panel may shrink to 1.6 inches: on a 6 inch page at 12 pt, three facet
  columns came out about 1.66 inches each and were refused. Three
  columns now fit; four still do not. A single panel is still 6 by 4
  inches.

## hvtiPlotR 2.8.7

- New
  [`hv_panel_size()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_panel_size.md)
  chooses figure dimensions from a plot’s facet layout. A single panel
  gets the CORR standard 6 by 4 inch figure; a faceted plot gets 3 by 2
  inch panels plus the axes, strips, titles and legend around them,
  measured by
  [`hv_ggsave_dims()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ggsave_dims.md).
  Panels shrink together, keeping their 3:2 shape, to fit a 6 by 9 inch
  page, and below 1.75 inches wide the function stops and points to
  [`ggforce::facet_wrap_paginate()`](https://ggforce.data-imaginist.com/reference/facet_wrap_paginate.html).
  Gutters and interior strips between panels are taken out of the room
  first, a paginated facet is sized by the page it draws, and omitted
  limits are 6 by 9 inches in any `units`.

- [`hv_panel_size()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_panel_size.md)
  refuses a patchwork. Its panels sit in nested tables, so it was sized
  as a single 6 by 4 panel without a word; it now stops and says to size
  it by hand or draw the panels as facets.

## hvtiPlotR 2.8.6

- Articles on the pkgdown site put the table of contents on the left and
  use the full width of the window, through `pkgdown/extra.css`. The
  installed vignettes are unchanged: the Quarto vignette engine renders
  them in its own minimal format, which has no sidebar layout.

- Now requires R 4.4.0 or newer, up from 4.1.0, to match the rest of the
  HVTI family. `hvtiR::install()` installs the members together, and
  several already required 4.4.0, so on an older R the install failed
  whatever this package declared.

- [`hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup_panels.md)
  draws an operation before `origin_year`, a negative `iv_opyrs`, where
  it falls instead of refusing the whole figure. It warns with the count
  and records it as `meta$n_opyrs_negative`, so a report can show it.
  The patients appear left of where the diagonal starts, which is how a
  reader finds a build that counted operation years from a later origin.
  Operation years before 1900 or after next year still stop, as the
  wrong-origin mistake. Asked for in the 2026-10-05 template
  walkthrough, where one such build blocked a study’s follow-up figure.

- The `sample_*()` data generators no longer reset your random number
  stream. Each one seeded the global generator with
  [`set.seed()`](https://rdrr.io/r/base/Random.html) and left it there,
  so a script that called
  [`set.seed()`](https://rdrr.io/r/base/Random.html) once at the top
  lost that seed at its first `sample_*()` call, and every draw after it
  came from the generator’s seed instead. They now seed through
  [`withr::local_seed()`](https://withr.r-lib.org/reference/with_seed.html),
  which puts your stream back on return. Their output for a given `seed`
  is unchanged. `withr` joins `Imports`; `ggplot2` already depends on
  it.

- A test of
  [`plot.hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda.md)’s
  fill order uses `"RdBu"` in place of `"RdYlGn"`, so no file in the
  package names the red-green palette as an example any longer.

- `DESCRIPTION` now declares the Quarto command line tool in
  `SystemRequirements`. The vignettes have always needed it to build;
  the field makes that visible to installers and to `R CMD check`.

## hvtiPlotR 2.8.5

- New
  [`hv_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_palette.md)
  returns the house palette for categorical groups, the six Okabe-Ito
  colors of `hv_ppt_palette("light")` under a name that does not tie a
  manuscript figure to slides:
  `scale_color_manual(values = hv_palette())`.
- [`hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_sankey.md)
  colors nodes with Paul Tol’s muted palette by default, nine
  colorblind-safe colors, in place of ColorBrewer `"Set1"`, whose red
  against green fails for readers with deuteranopia. The nine are
  ordered so that nodes up to three places apart stay distinct under
  color-vision deficiency. Every default Sankey changes color. A
  `node_colors` vector that names only some nodes now recolors those and
  leaves the rest at their default; before, every node it did not name
  fell to gray. Name every node to replace the palette outright, as
  before.
- Examples and vignettes follow the house color rule of the hvtiGraphics
  recipes book: categorical groups take
  [`hv_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_palette.md)
  through `scale_*_manual()`, ordered and diverging scales take `"RdBu"`
  (reversed, so the mildest level is blue), and nothing teaches
  `"Set1"`, `"Set2"`, `"Dark2"` or `"RdYlGn"` any longer.

## hvtiPlotR 2.8.4

- “Decorating and Saving Plots” links its slide-design section to the
  published [slide design
  chapter](https://ehrlinger.github.io/hvtiGraphics/slide_design.html)
  of the hvtiGraphics recipes book, in place of the book’s home page.
  The section gains four figure-level points from the house slide
  guidance: say which color is which group before any result; set labels
  inside the figure at the 32 pt house floor, with `size = 32 / .pt` for
  [`annotate()`](https://ggplot2.tidyverse.org/reference/annotate.html)
  and
  [`geom_text()`](https://ggplot2.tidyverse.org/reference/geom_text.html);
  keep the panel fixed across a build-up through
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)’s
  `panel_box` as well as the axes; and order a pie’s slices the way you
  will discuss them.

## hvtiPlotR 2.8.3

- The fifth color of `hv_ppt_palette("light")` is now `#9D952B`, a dark
  yellow, in place of Okabe-Ito orange `#E69F00`. The orange reached
  only 2.3:1 on a white slide background, under the 3:1 that WCAG 2.2
  success criterion 1.4.11 asks of a graphical object needed to read a
  chart. The new color is Okabe-Ito yellow darkened at the same hue to
  3.1:1 on white, the house light template;
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  leaves its panel transparent, so the slide background is what the
  series sit on. Orange darkened to 3:1 was the closer match, but under
  simulated deuteranopia it sits too near vermilion `#D55E00`, and the
  dark yellow keeps them apart. A figure with five or more series on a
  light slide draws its fifth series in the new color.
  [`hv_role_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_role_palette.md),
  [`scale_color_hv()`](https://ehrlinger.github.io/hvtiPlotR/reference/scale_fill_hv.md)
  and
  [`scale_fill_hv()`](https://ehrlinger.github.io/hvtiPlotR/reference/scale_fill_hv.md)
  take their rotation from the light series, so the new color reaches
  them too: as the fifth level, or the third besides an event or
  censored level. The dark ordering is unchanged: every color already
  clears 3:1 on the black panel of
  [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).
  Tests now check both orderings against the floor.
- “Decorating and Saving Plots” gains a section on designing the slide
  around the figure: an assertion headline, series labeled on the plot,
  one series highlighted, fixed axes across a build-up, and the contrast
  floor. It points to the recipes book for the house slide-design
  guidance.

## hvtiPlotR 2.8.2

- [`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md)
  given subject-level data leaves out rows whose `status` is missing,
  with the package’s usual warning, when `status` is named. Those rows
  were counted at risk, although
  [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)
  leaves them out of the fit, so a table under the curve could overstate
  the cohort the curve describes. A test now checks that an
  [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)
  object and the data it was built from give the same counts. `status`
  was documented as unused; without it, nothing changes.
- The bundled-template test audits each `.pptx` by following
  relationships from the package root, and now also audits a deck
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  writes. It counted any part named by any `.rels` file as used, so two
  leftover parts pointing at each other, or a `.rels` whose part was
  gone, would have passed
  ([\#191](https://github.com/ehrlinger/hvtiPlotR/issues/191)).

## hvtiPlotR 2.8.1

- [`hv_eda_pages()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda_pages.md)
  leaves out `ccfid`, `MRN` and `eMRN` (ignoring case) under
  `vars = NULL`, and no longer guesses at other identifier names,
  matching hvtiRtemplates’ data contract. The 2.8.0 rule matched `mrn`
  anywhere, so an mRNA variable such as `bnp_mrna` was silently left
  out; `PatientID`, `studyid`, `mrn_num` and the other names it guessed
  at are now drawn. Name a column in `vars` to draw it, or leave it out
  of the data. [`print()`](https://rdrr.io/r/base/print.html) now lists
  the columns it left out as identifiers
  ([\#172](https://github.com/ehrlinger/hvtiPlotR/issues/172)).
- A test now checks that
  [`scale_color_hv()`](https://ehrlinger.github.io/hvtiPlotR/reference/scale_fill_hv.md)
  stays exported, not only that it is the same function as
  [`scale_color_hv()`](https://ehrlinger.github.io/hvtiPlotR/reference/scale_fill_hv.md).
  Code written before 2.8.0 calls it by the British name
  ([\#176](https://github.com/ehrlinger/hvtiPlotR/issues/176)).
- [`plot.hv_spaghetti()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_spaghetti.md)
  no longer warns “Ignoring empty aesthetic: `color`” on ggplot2 4.0.0
  when `color_col` is set. It passed
  [`geom_line()`](https://ggplot2.tidyverse.org/reference/geom_path.html)
  a `NULL` color beside the mapped one; it now passes a fixed color only
  when no column is mapped
  ([\#177](https://github.com/ehrlinger/hvtiPlotR/issues/177)).
- [`plot()`](https://rdrr.io/r/graphics/plot.default.html) of an
  `hv_spaghetti` or `hv_sankey`, and
  [`print()`](https://rdrr.io/r/base/print.html) of an `hv_spaghetti`,
  stop when `meta$color_col` and `meta$color_col` (or `meta$node_colors`
  and `meta$node_colors`) hold different values. Both sit in `meta`
  since 2.8.0, and the methods read the US one, so editing only the
  British element was silently ignored. Edit both, or rebuild the object
  ([\#175](https://github.com/ehrlinger/hvtiPlotR/issues/175)).
- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  names `options(hvtiPlotR.ppt_template)` in its error when that option,
  not a `template` argument, points at a missing file. A path set in
  `.Rprofile` appears nowhere in the call, so the old message gave no
  pointer to it
  ([\#174](https://github.com/ehrlinger/hvtiPlotR/issues/174)).
- The bundled templates, `hv_ppt_template.pptx` and
  `hv_ppt_template_light.pptx`, no longer carry the speaker-notes pages
  of the example slides removed in 2.8.0.
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  copied them into every deck, each still linked to a slide that no
  longer existed. Their document properties no longer count 15 and 8
  slides or list the old slide titles
  ([\#173](https://github.com/ehrlinger/hvtiPlotR/issues/173)).
- The bundled dark template, `hv_ppt_template.pptx`, no longer carries
  four images, two embedded objects and three `[trash]` files that
  nothing in it used.
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  copied them into every deck, and the `[trash]` files had no content
  type, which the PowerPoint file format requires. The template shrinks
  from 105 KB to 36 KB
  ([\#188](https://github.com/ehrlinger/hvtiPlotR/issues/188)).
- Deleting either spelling of a meta element from an `hv_spaghetti` or
  `hv_sankey`, as in `sp$meta$color_col <- NULL`, now removes it: the
  plot is drawn with no color column, or with ggplot2’s default fills in
  place of the node palette. The methods kept drawing the value of the
  spelling left behind. Objects built before 2.8.1 cannot tell a deleted
  element from one never written, so they keep that fallback; rebuild
  the object to edit it this way
  ([\#187](https://github.com/ehrlinger/hvtiPlotR/issues/187)).

## hvtiPlotR 2.8.0

- hvtiPlotR now needs ggplot2 4.0.0 or later. The four themes pass
  `ink`, `paper`, `accent` and `header_family` to
  [`theme_gray()`](https://ggplot2.tidyverse.org/reference/ggtheme.html),
  and ggplot2 added all four arguments in 4.0.0. `DESCRIPTION`
  previously allowed 3.5.0, where every theme failed with an “unused
  argument” error.

- Five arguments take a US spelling beside the British one: `color_col`
  in
  [`hv_spaghetti()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_spaghetti.md),
  `line_color` in
  [`plot.hv_spaghetti()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_spaghetti.md),
  `node_colors` in
  [`hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_sankey.md),
  `colors` in
  [`hv_ppt_series()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ppt_series.md)
  and `color` in
  [`make_footnote()`](https://ehrlinger.github.io/hvtiPlotR/reference/make_footnote.md).
  The US name is the documented one; `color_col`, `line_color`,
  `node_colors`, `colors` and `color` keep working as aliases, and
  giving both spellings two different values is an error. Every existing
  positional call binds as before, since the new names come last (or
  after `...`). An abbreviated name that now matches both spellings is
  an error, so `make_footnote(col = )`, `hv_spaghetti(col = )` and
  `hv_sankey(node_col = )` must spell the argument out. `meta` carries
  `color_col` and `node_colors` beside the British elements, which keep
  the same value.

- [`scale_color_hv()`](https://ehrlinger.github.io/hvtiPlotR/reference/scale_fill_hv.md)
  is now the primary name of the role-color scale added in 2.7.18, and
  [`scale_color_hv()`](https://ehrlinger.github.io/hvtiPlotR/reference/scale_fill_hv.md)
  stays as an alias of it, the way ggplot2 pairs `scale_color_*()` and
  `scale_color_*()`. Existing calls keep working.

- Documentation, messages and comments now use US spelling (“color”,
  “gray”, “analyzed”). Exported argument names are unchanged. Output
  changes where it carried a British word:
  [`print()`](https://rdrr.io/r/base/print.html) of an `hv_survival` or
  `hv_followup` reads “analyzed”, of an `hv_spaghetti` “Color col”, and
  the missing-values warning “analyzing”. Gray defaults such as
  `"grey80"` are now spelled `"gray80"`, which R draws identically.
  `tools/check-us-spelling.sh` holds the line in CI.

- [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  and
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  now fall back from Arial to Helvetica when a plot is printed with no
  graphics device open and the default device is
  [`pdf()`](https://rdrr.io/r/grDevices/pdf.html) or
  [`postscript()`](https://rdrr.io/r/grDevices/postscript.html), as
  under `Rscript` and `R CMD check`. The check trusted Arial whenever no
  device was open, then [`print()`](https://rdrr.io/r/base/print.html)
  opened [`pdf()`](https://rdrr.io/r/grDevices/pdf.html), which stopped
  with “invalid font type”. This broke the
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  example on the server.

- [`hv_eda_pages()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda_pages.md)
  leaves out patient identifiers when `vars = NULL`. A column named
  `ccfid`, `patid`, `patientid`, `studyid`, `subjectid`, `recordid` or
  `caseid` (each also with `_`, `num` or `no`), or any name holding
  `mrn` (`mrn_num`, `pt_mrn`), was drawn like a study variable: a
  numeric one as a scatter of row numbers, a text one as bars with one
  level per patient. `meta$ignored` lists what was left out, and naming
  a column in `vars` still draws it. A bare trailing `id` is not taken,
  so `carotid` and `steroid` stay. The stems match the hvtiRtemplates
  EDA identifier rule.

### `save_ppt()` no longer depends on the study folder

`template` now defaults to the template shipped in `inst/extdata`
(`hv_ppt_template.pptx`) instead of the study-relative
`"../graphs/RD.pptx"`. That path pointed at each study’s copy of the
legacy `tp.RD-R-ppt-template.pptx`, which went out of date the day it
was copied, and a call without `template` failed wherever the copy was
missing. The legacy 4:3 slide (10 in wide) also could not hold the
default `panel_box`, which ends at 11.46 in; the bundled 16:9 template
fits it and is updated with the package.

The master template is the blue deck in the Analysis Team SharePoint
library (`Templates/sl.template_hvti_blue.current.pptx`). The bundled
`hv_ppt_template.pptx` is refreshed from it, example slides removed,
which adds its `Title and Table` and `Title and Chart` layouts. To use
the master directly, set
`options(hvtiPlotR.ppt_template = "<synced path>")`, for example in
`.Rprofile`; an explicit `template` argument still wins, and without the
option the bundled copy is used.

A light-room template, `hv_ppt_template_light.pptx`, is now bundled
beside it for use with
[`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).
Unlike the existing `Yahoo slide template LIGHT ROOM.pptx`, it carries
no example slides, so they do not lead every deck it produces.

**Breaking:** `powerpoint` has no default. It was
`"../graphs/pptExample.pptx"`, which wrote into whatever `graphs/` sat
beside the working directory. Name the output file in every call.

## hvtiPlotR 2.7.18

### New: `hv_role_palette()`, `scale_fill_hv()` and `scale_color_hv()`

The house color rule for EDA and follow-up figures, as an opt-in scale.
An event is vermillion `#D55E00`, censored is blue `#0072B2`, missing is
light gray `#CCCCCC`, and every other level takes a colorblind-safe
color in order: the light series of
[`hv_ppt_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ppt_palette.md)
(Okabe-Ito without yellow and sky blue), then Paul Tol’s muted palette
without its sand and cyan. Every color but the missing gray clears 2:1
against white. When a panel carries the event or censored level, blue
and vermillion leave the rotation so nothing else is mistaken for them.

The scales color each panel from its own levels, so one
`page & scale_fill_hv(event = "Dead")` suits a page where only some
panels carry the event. A real `NA` takes the missing gray (`na.value`).
A panel with more levels than the colorblind-safe palettes hold is drawn
in ggplot2’s default hue with a warning;
[`hv_role_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_role_palette.md)
called directly stops instead. Design:
`dev/specs/2026-09-27-hv-palette-design.md`.

### Vignettes: installed tarball halved, 17.1 MB to 8.9 MB

The installed vignettes embed every figure as a PNG, and
`plot-functions` alone was 15.7 MB of the 17.1 MB tarball. Figures now
render at 1x instead of retina 2 when the vignettes are built for the
package, which quarters their pixels. The pkgdown site sets `IN_PKGDOWN`
and keeps retina 2. Nothing is removed; figures look slightly softer on
a high-density screen when read through
[`vignette()`](https://rdrr.io/r/utils/vignette.html).

### Vignettes: unused bibliography removed

`vignettes/hviPlotR.bib` is gone. No vignette declared it as a
bibliography or cited any of its seven entries, and seven of its URLs
had moved or died, which
[`urlchecker::url_check()`](https://urlchecker.r-lib.org/reference/url_check.html)
reported at every release gate since at least 2.7.15. It now reports
none.

## hvtiPlotR 2.7.17

### New: a set of goodness-of-follow-up panels

[`hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup_panels.md)
prepares one
[`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
per death indicator and per non-fatal event over one shared study
window: the window starts on 1 January of `origin_year`, where
[`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
draws its diagonal, and ends at the last operation. The close date is
given, or estimated from the data, and `meta$close_source` says which.
Every check runs first: every missing column named in one error, a panel
name used twice, indicators that are not 1/0, and an origin that puts
operations before it or outside 1900 to next year.
[`plot.hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_followup_panels.md)
returns one bare ggplot per panel, points at alpha 0.5. The checks and
the window move here from the `dp-gfup` template in hvtiRtemplates,
whose EDA report draws the same panels through this.

### Stacked `plot.hv_eda()` bars: the legend matches the stack again ([\#155](https://github.com/ehrlinger/hvtiPlotR/issues/155))

Since 2.7.15 a stacked categorical
[`plot.hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda.md)
reversed its fill levels and stacked with `reverse = TRUE`, to draw
missing values on top. The bars landed where they had before, but the
legend read upside down against them, and any positional fill scale
([`scale_fill_brewer()`](https://ggplot2.tidyverse.org/reference/scale_brewer.html),
an unnamed `scale_fill_manual(values = )`) mapped onto the reversed
levels. An ordinal severity palette such as `RdYlGn` with
`direction = -1` drew NYHA class IV green and class I red, with no error
or warning.

The fill levels now keep their natural order (sorted, with a binary
column’s `"0"` before `"1"`), and missing values go on top through the
`group` aesthetic instead, so the legend and the stack read top-down in
the same order and a positional palette maps level 1 to its first color,
as in 2.7.13. The segments themselves draw where they did in 2.7.15 and
2.7.16. The one exception is the `NA` key: ggplot2 always lists it last
in the legend, while the missing segment stacks on top. Callers who
reordered a palette to suit 2.7.15’s reversed levels will see those
colors swap back.

### Documentation

[`hv_eda_pages()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda_pages.md)
now has a worked example in the “Plot Functions” vignette, “Several
variables to a page”, and a row in its constructor table. The SAS
migration guide gains an “EDA postage stamps” section and lookup rows
mapping `tp.dp.EDA_barplots_scatterplots.R` and its varnames variant to
it, and their single-panel `Function_DataPlotting()` to
[`hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda.md),
which the guide had never mapped. Both were required by CONTRIBUTING.md
when the function was added in 2.7.16.

## hvtiPlotR 2.7.16

### New: paginated EDA sections

[`hv_eda_pages()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda_pages.md)
prepares one section of an EDA report: the continuous variables, or the
categorical variables as percentages or as counts, one
[`hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda.md)
panel each.
[`plot.hv_eda_pages()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda_pages.md)
lays them out as patchwork pages of `ncol` by `nrow` panels and returns
the list, each page naming its variables in `attr(page, "variables")`
for a caption. The percent and count sections share one binning of the x
column, whole years when it is fractional, so their bars line up.
Continuous points default to alpha 0.5. `vars = NULL` takes every
column, and a list with missing names reports all of them in one error.
Pagination moves here from the `dp-postage` template in hvtiRtemplates,
whose EDA report and postage-stamp jobs both draw through it.

[`plot.hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda.md)
gains an `alpha` argument for its points. The default stays 0.4, so
existing figures do not change.

### `hv_atrisk_compose()` no longer clips multi-strata tables

The composed table kept the curve’s x-range by adding
`coord_cartesian(expand = FALSE)`, which also removed the y padding, so
with two or more strata the first and last rows sat on the panel edge
and printed half cut off. Only the x sides now skip padding.
Single-stratum tables were unaffected.

### New: RMST contrast and curve plots

[`hv_rmst_contrast()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_contrast.md)
and
[`plot.hv_rmst_contrast()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_rmst_contrast.md)
draw restricted mean survival time differences as a dot-and-whisker
plot, one row per estimator in the order supplied (factor levels
respected), with a reference line at zero.
[`hv_rmst_curves()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_rmst_curves.md)
and
[`plot.hv_rmst_curves()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_rmst_curves.md)
draw weighted Kaplan-Meier step curves, one facet per estimator and
color by arm. With `tau` the area under each curve up to `tau` is shaded
and a `tau` line is drawn; with `estimates` each facet is annotated with
its RMST difference and interval.

Both read the `tables` of
[`hvtiRpropensity::ps_rmst()`](https://ehrlinger.github.io/hvtiRpropensity/reference/ps_rmst.html),
as plain data frames or as the `ps_rmst` object itself, and add no
dependency on that package.

### Regression test for at-risk counts past the end of follow-up

A test now covers the failure mode behind the at-risk fix in 2.7.13: a
report time after the last observation must show nobody at risk, not
repeat the final count. It was written with that fix but did not reach
`main`.

## hvtiPlotR 2.7.15

### Documentation pass across vignettes, reference pages and README

Prose is tightened throughout, and stale references are corrected:
`plot-decorators` no longer documents a `style` argument no theme has,
and names `panel_box` rather than `panel_left`/`panel_top`; the
`hvtiPlotR` vignette’s quick reference points to
[`hv_nonparametric()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nonparametric.md),
its section and figure references resolve, and the template map lists
the R templates behind
[`hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda.md)
and
[`hv_alluvial()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_alluvial.md).
The contributing guide’s Track A now teaches the `hv_<concept>()`
constructor and `plot.hv_<concept>()` method pair, with tests that prove
the plot carries data. The `parametric` and `nonparametric` dataset
pages now describe `init` as the event-free state, not re-operation, and
match the columns actually shipped. `DESCRIPTION` has a title-case
`Title` and a `Description` that starts with a capital letter.

### Updates to `eda_classify_var()`, `hv_eda()`, and `plot.hv_eda()`

[`eda_classify_var()`](https://ehrlinger.github.io/hvtiPlotR/reference/eda_classify_var.md)
takes a `type_overrides` argument to set a variable’s class by hand
(`"Cont"`, `"Cat_Num"` or `"Cat_Char"`), and a `unique_bound` argument:
a numeric column with any value above it is classified `"Cont"` whatever
its number of distinct values.
[`hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda.md)
passes both through and keeps `NA` values so the plot can show them.

[`plot.hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda.md)
gains `loess_cutoff`, which skips the smooth when the y-variable has
fewer distinct values than the cutoff, and `group_bars`, which draws
grouped bars instead of stacked ones. Missing values in stacked bar
plots are handled better.

## hvtiPlotR 2.7.14

### New `hv_correlation_matrix()`: the scatter-plot matrix of `proc corr plots=matrix`

Lower-triangle scatter panels over any set of numeric variables,
pairwise deletion per panel, and the coefficient matrix in
`$tables$coefficients`.
[`sample_correlation_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_correlation_data.md)
is its companion. It is the plot half of the `dc-tables` job in the
hvtiR job catalog; the coefficient table with Fisher intervals is
`hvtiRtables::hv_correlation_table()`.

### `ggsankey` installs with `hvtiPlotR`

`ggsankey` moves from `Suggests` to `Imports`. The exported
[`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md)
method requires it at runtime, so installers now resolve
`davidsjoberg/ggsankey` through the existing `Remotes` entry instead of
leaving a newly installed `hvtiPlotR` unable to draw Sankey plots.

## hvtiPlotR 2.7.13

### Numbers at risk are counted at the report time, not carried forward to it

`hv_survival()$tables$risk` overstated `n.risk` at any report time that
fell between two observed event or censoring times. Released in 2.7.12
and earlier; the risk row under a Kaplan-Meier figure was too large
whenever nobody happened to be observed at exactly the reported year.

[`km_risk_table()`](https://ehrlinger.github.io/hvtiPlotR/reference/km_risk_table.md)
walked the `survfit()` summary and, for each report time, took the last
row at or before it. That row’s `n.risk` is the count just before *that*
row’s time, not before the report time, so everyone who left the risk
set in the interval between was still being counted. The gap grows with
the follow-up gaps: on a cohort where the nearest observation before
year 10 is year 8, the year-10 row reported the year-8 number.

Past the end of follow-up it did not degrade, it froze. With no summary
row after the last observation, every later report time inherited the
final row for ever. On a 300-subject cohort censored administratively at
year 20, the default `report_times` asked for year 25 and the table
answered 57 at risk; the correct answer is none. Between-time drift was
an off-by-one or two per row, but this was the whole tail of the table.

It now counts the analyzed subjects whose observed follow-up is at least
the report time, delegating to the same `.atrisk_table()` helper that
[`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md)
draws from. The table and the panel beneath the curve can no longer
disagree, and the count is taken over the analyzed cohort – the one
`meta$n_obs` reports, after incomplete rows are excluded – rather than
over survfit’s rows.

**Numbers change; shape does not.** `$tables$risk` keeps its `strata`,
`report_time`, `n.risk` columns, its stratum order and its row order, so
nothing downstream needs to move. Figures carrying an at-risk row will
show smaller, correct numbers at some report times.

Regression tests cover the between-observation case, the exact-boundary
case and stratum ordering, stratified and not.

## hvtiPlotR 2.7.12

### `groups` multipliers are validated across the sample generators

Follow-up to 2.7.11, which validated `groups` in the newly added
[`sample_hazard_cohort()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_cohort.md)
but left its siblings alone. They had the same gap.

A `groups` multiplier that is negative, zero, `NA` or `Inf` did not stop
any of these generators. It produced a full-looking data frame carrying
`NA`/`NaN` estimates, or – for a zero multiplier – a silently
meaningless arm in which nobody ever has an event. Measured before the
fix:

| generator | `c(A = 1, B = -0.5)` | `c(A = 1, B = 0)` | `c(A = 1, B = NA)` |
|----|----|----|----|
| [`sample_hazard_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_data.md) | NaN rows | infinite scale, no events | NA rows |
| [`sample_hazard_empirical()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_empirical.md) | NA rows | infinite scale, no events | obscure survfit error |
| [`sample_survival_difference_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_survival_difference_data.md) | NaN rows | infinite scale, no events | NA rows |
| [`sample_nnt_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nnt_data.md) | NaN rows | NA rows | NA rows |
| [`sample_nonparametric_curve_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_curve_data.md) | NaN rows (via [`log()`](https://rdrr.io/r/base/Log.html)) | `-Inf` (via [`log()`](https://rdrr.io/r/base/Log.html)) | NA rows |
| [`sample_nonparametric_curve_points()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_curve_points.md) | negative half-life, no NA | NA rows | NA rows |

None of that is obviously wrong on inspection; it renders as a plausible
figure. All six now error instead, via the shared validator introduced
in 2.7.11.
[`sample_survival_difference_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_survival_difference_data.md)
and
[`sample_nnt_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nnt_data.md)
inherit the check by delegating to
[`sample_hazard_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_data.md),
and a test pins that delegation.

[`sample_nonparametric_curve_points()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_curve_points.md)
scales its two half-lives by the multiplier, so a negative one yields a
negative half-life and a full data frame with no `NA` in it at all – the
quietest case of the set. It documents the `groups` contract via
`@inheritParams`, so leaving it unvalidated would have had its man page
promise a guarantee the function did not keep.

The validator is renamed `.check_group_multipliers()` (from
`.check_hazard_groups()`) because
[`sample_nonparametric_curve_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_curve_data.md)
passes its multiplier through [`log()`](https://rdrr.io/r/base/Log.html)
rather than dividing a Weibull scale – the contract generalises, the
name should too. Internal; no exported name changes.

**Behavior change.** Calls that previously returned NA-laden data now
error. No test, example or vignette in the package passed such a value,
so nothing here changed, but downstream code relying on the old silent
behavior will now see an error – which is the intent.

`@param groups` on all six now states the contract: names present,
non-empty and distinct; multipliers finite and greater than zero.

## hvtiPlotR 2.7.11

### `sample_hazard_cohort()`: at-risk tables under hazard figures

New export.
[`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md)
counts subjects still under observation, so it cannot work from
[`sample_hazard_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_data.md)
or
[`sample_nnt_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nnt_data.md)
— both are prediction grids with no subjects in them. That left
[`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md)
and
[`hv_nnt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nnt.md)
figures with no honest way to carry a numbers-at-risk table, and the
tempting fix — simulating a fresh cohort at figure-assembly time —
produces counts that did not come from the same draw as the curve above
them. Nothing in the rendered output distinguishes the two.

[`sample_hazard_empirical()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_empirical.md)
was already drawing exactly the right cohort and discarding it one line
after fitting its Kaplan-Meier overlay to it.
[`sample_hazard_cohort()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_cohort.md)
returns that cohort: subject-level `time` and `status` (plus `group`
when `groups` is supplied), from the same seeded draw. Refitting KM to
it reproduces
[`sample_hazard_empirical()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_empirical.md)’s
estimates exactly, and a test asserts that invariant so the two cannot
drift apart.

``` r

arms <- c("No Takedown" = 1.0, "Takedown" = 0.65)
coh  <- sample_hazard_cohort(n = 400, time_max = 10, groups = arms)
haz  <- hv_hazard(sample_hazard_data(n = 400, time_max = 10, groups = arms),
                  group_col = "group")
hv_atrisk_compose(
  plot(haz),
  hv_atrisk(coh, time = "time", status = "status", group = "group",
            report_times = c(0, 2, 4, 6, 8, 10))
)
```

Note that
[`sample_hazard_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_data.md)
is an *analytic* Weibull curve at the same parameters, not a fit to this
cohort. The two share a generative model, not an estimation step, so
such a figure should not be captioned as a model fitted to these
subjects.

No behavior changes. `.hp_km_binned()` was refactored onto the shared
`.hp_draw_cohort()` helper with the random-number draw order preserved,
so
[`sample_hazard_empirical()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_hazard_empirical.md)
output is byte-identical and no snapshots move.

## hvtiPlotR 2.7.10

### Test helper: reference lines must draw something

Fixes [\#114](https://github.com/ehrlinger/hvtiPlotR/issues/114). Test
infrastructure only; no exported function changes.

`expect_plot_has_data()` exempted `GeomHline`, `GeomVline`, `GeomAbline`
and `GeomBlank` from its row check by geom class alone. That is right
for a literal `geom_hline(yintercept = 0)`, whose single row says
nothing about the plotted data, but
[`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md)
maps its dashed vlines to the data with `aes(xintercept = ...)`, so that
layer could silently collapse to zero rows and still pass.

- Reference-line geoms are now exempt from `min_rows` but must carry at
  least one row. A decoration that drew nothing is a defect whichever
  way the geom was given its intercept.
- `GeomBlank` is exempt outright and is now named separately, since
  drawing nothing is what it is for.
- Note that the mapping cannot be used to tell the two forms apart:
  ggplot2 builds `geom_hline(yintercept = 0)` as
  `aes(yintercept = yintercept)` over a one-row frame, so both forms
  carry a mapping.
- New `test_plot_data_helper.R` pins all three cases — a mapped
  reference line that drew nothing, a literal one that drew its single
  row, and an empty
  [`geom_blank()`](https://ggplot2.tidyverse.org/reference/geom_blank.html)
  — and
  [`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md)
  now has a data-carrying assertion. Suite at 1684 passing tests.

## hvtiPlotR 2.7.9

### Lint debt

Work on [\#89](https://github.com/ehrlinger/hvtiPlotR/issues/89).
Nothing here changes what any function does; the suite is unchanged at
1629 passing tests.

- Whitespace, commas, semicolons, braces and one over-long `@importFrom`
  line brought into line with `.lintr`. The two multi-line anonymous
  functions in
  [`hv_upset()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_upset.md)
  and
  [`hv_venn()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_venn.md)
  are now written as a single-line predicate passed to
  [`vapply()`](https://rdrr.io/r/base/lapply.html), which reads better
  than the braces lintr wanted.
- [`plot.hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_eda.md)
  no longer assigns `y_col_name`, which nothing read. The y label comes
  from `meta$y_label`.
- Tests that build a plot inside a helper function now use the `.data`
  pronoun in
  [`aes()`](https://ggplot2.tidyverse.org/reference/aes.html), so the
  linter can see the column references.
- Two false positives are marked with `# nolint` and a note saying why:
  [`hv_consort_start()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_consort_start.md)
  takes a bare column name by design, and the survival times in
  `.hp_km_binned()` are read inside a formula, which
  [`codetools::checkUsage()`](https://rdrr.io/pkg/codetools/man/checkUsage.html)
  does not walk.
- The naming lints are cleared and **the lint workflow now gates**:
  `LINTR_ERROR_ON_LINT` is `true`, so
  [`lintr::lint_package()`](https://lintr.r-lib.org/reference/lint.html)
  must return zero before a push. `.lintr` states its three deviations
  from lintr’s defaults and the reason for each: line length 120,
  `object_length` 35 because six exported `sample_*` generators are
  longer than 30 and renaming an export is a breaking change, and
  `SNAKE_CASE` accepted alongside `snake_case` for the score-scale
  constants.
- The design-matrix locals in
  [`sample_covariate_balance_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_covariate_balance_data.md)
  are now `x_mat` / `x_mc` / `x_mt`, and one vignette variable is
  `ccf_ppt_plot`.
  [`makeFootnote()`](https://ehrlinger.github.io/hvtiPlotR/reference/make_footnote.md)
  and its `footnoteText` argument keep their camelCase, being the public
  API of the release before the rename.

## hvtiPlotR 2.7.8

### Behavior change

- [`theme_hv_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  now sets `legend.position = "none"`, matching
  [`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  and
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).
  It previously inherited
  [`theme_grey()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)’s
  `"right"`, which made it the one theme in the family that drew a key.
  House style names a series by annotation on every output target, so
  the poster theme was the outlier, not the rule, and the docs had been
  describing four themes as though they all behaved this way. **A poster
  figure that relied on the automatic legend will now render without
  one**; pass `legend.position = "right"` through `...`, or chain
  `+ theme(legend.position = "right")`, to restore it.

- A test now asserts the property across the theme family as a set
  rather than one theme at a time, discovering the exported
  `theme_hv_*()` functions rather than listing them. A hard-coded list
  reads as a set-wide contract while only checking the themes that
  existed when it was written, which is the gap that let the poster
  theme drift; a fifth theme is now covered without anyone remembering
  to add it.

### Documentation

- Corrected two overstatements introduced in 2.7.7, both of the same
  shape: a claim that held for most cases stated as though it held for
  all.

- [`hv_ppt_series()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ppt_series.md)
  and `vignettes/plot-decorators.qmd` said every `theme_hv_*()` sets
  `legend.position = "none"`. Three do:
  [`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  and
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).
  [`theme_hv_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  never set it and inherited ggplot2’s `"right"`. The docs were
  corrected first to describe that, and the theme has since been changed
  to match the other three (see **Behavior change** above), which makes
  the original “every `theme_hv_*()`” wording true rather than merely
  accurate about an inconsistency.

- [`hv_ppt_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ppt_palette.md)
  said the reordering puts the strongest contrast first. That is true of
  the first entry in the dark ordering only. Measured against each
  ordering’s own background, neither ordering is monotonic in contrast
  ratio, and black is deliberately **last** in the light ordering while
  carrying the highest ratio of any color here (21:1 on white). The
  `@details` now say what the ordering actually guarantees, which is
  that each ordering leads with its highest-contrast hue, and give the
  real reason black is last: house style draws annotation in the theme’s
  ink, so a black series would be confusable with the label naming it.

## hvtiPlotR 2.7.7

### New features

- [`hv_ppt_series()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ppt_series.md)
  bundles a PowerPoint theme with matching color and shape scales into
  one object you add to every plot in a deck, so the per-slide finishing
  step is defined once instead of copied per figure. A
  [`theme()`](https://ggplot2.tidyverse.org/reference/theme.html) cannot
  do this on its own: it governs the non-data ink and nothing that draws
  from the data, so no theme element sets a series color, and passing a
  layer to a `theme_hv_*()` call errors rather than styling anything,
  since that `...` is forwarded straight to
  [`theme()`](https://ggplot2.tidyverse.org/reference/theme.html).
  Colors and shapes belong to the scales. The return value is a plain
  list, and ggplot2’s `+` unrolls it, so it composes exactly like a
  theme. Color and shape both map the grouping column, since a projector
  flattens color differences that read cleanly on a monitor. The
  house-style `legend.position = "none"` is left alone; pass
  `legend.position` through `...` when a draft wants a key.

- [`hv_ppt_palette()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ppt_palette.md)
  returns those colors as a character vector, so a figure that needs
  them outside the decorator reaches for the one definition instead of
  pasted hex codes. Six Okabe-Ito colorblind-safe hues, reordered per
  background: high-luminance first on a dark slide, darker first on a
  light one. Annotation is not one of these uses; a label takes the
  theme’s ink to match the axis, white on a slide and black in a
  manuscript.

### Bug fixes

- The Arial fallback in
  [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  /
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  now covers text geoms as well as theme elements. ggplot2 4.0 resolves
  a text geom’s `family` through the theme’s `geom` element, which
  [`theme_grey()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)
  seeds from `base_family` alongside `text`, so patching `text` alone
  left
  [`geom_text()`](https://ggplot2.tidyverse.org/reference/geom_text.html)
  and `annotate("text", ...)` still asking the device for Arial. On
  [`postscript()`](https://rdrr.io/r/grDevices/postscript.html) /
  [`pdf()`](https://rdrr.io/r/grDevices/pdf.html) that is fatal
  (“invalid font type”), not merely a substituted glyph, so a PPT-themed
  plot carrying an annotation could not be drawn on those devices at
  all. House style names series by annotation rather than by a legend,
  which makes this the common case; no existing example or test drew a
  text geom on a PPT theme, which is why it went unseen.

## hvtiPlotR 2.7.6

### Bug fixes

- [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)
  and
  [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
  no longer report a cohort size that differs from the one actually
  analyzed. Both silently dropped incomplete rows – `survfit()` omits
  them, and
  [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
  filtered with
  [`complete.cases()`](https://rdrr.io/r/stats/complete.cases.html) –
  while `$meta` and [`print()`](https://rdrr.io/r/base/print.html) kept
  reporting `nrow(data)`. A 20-row input with two missing follow-up
  times fitted 18 patients but reported 20. Both now exclude incomplete
  rows explicitly, warn once naming the columns responsible, and report
  `n_obs` / `n_patients` as the analyzed cohort alongside `n_input` and
  `n_excluded`. [`print()`](https://rdrr.io/r/base/print.html) shows the
  split whenever anything was excluded. The event panel requires more
  columns than the death panel, so the two can hold different cohorts;
  each is filtered and warned about separately, and the event panel’s
  counts are reported as `n_event_patients` / `n_event_excluded`.

- The
  [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
  event panel no longer misclassifies death-before-event as a non-fatal
  event. The state was taken from the event flag alone, and
  `gf_build_event_frame()` never received the death time, so it
  structurally could not order the two: a patient dying at year 1 with
  an event recorded at year 2 was labeled “Non-fatal event”,
  contradicting the documented “death before non-fatal event” state. The
  event time is now compared against `death_time_col`, and a flagged
  event only counts as non-fatal when it strictly precedes death. Ties
  go to death.

- The missing-data contract is now package-wide, in two deliberately
  different shapes. **Analysis** constructors
  ([`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md),
  [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md))
  *exclude* incomplete rows, because the fit they wrap already has —
  reporting a cohort the fit never saw is simply wrong. **Plot**
  constructors
  ([`hv_trends()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_trends.md),
  [`hv_spaghetti()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_spaghetti.md),
  [`hv_stacked()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_stacked.md),
  [`hv_balance()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_balance.md),
  [`hv_longitudinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_longitudinal.md))
  *account* for them instead: they warn once, record `n_missing` in
  `$meta`, and [`print()`](https://rdrr.io/r/base/print.html) shows the
  count — but they do not filter. Pre-filtering there would also swallow
  ggplot2’s own “Removed n rows” warning, which legitimately fires for
  values outside a zoomed scale range and not only for missing ones.
  [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
  already reported `n_dropped` and keeps its existing diagnostics table.

- Grouping and label columns are treated as a third case: they must be
  complete, and a missing value there is now an error. Such a value does
  not drop the row — it silently merges it into an `"NA"` group that
  reads as a real series in the legend, or, for
  [`hv_spaghetti()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_spaghetti.md)’s
  `id_col`, fuses unrelated subjects into a single trajectory. Affects
  `group_col` in
  [`hv_trends()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_trends.md)/[`hv_stacked()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_stacked.md),
  `id_col` and `color_col` in
  [`hv_spaghetti()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_spaghetti.md),
  and `variable_col`/`group_col` in
  [`hv_balance()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_balance.md);
  [`hv_longitudinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_longitudinal.md)
  already behaved this way.

- [`hv_longitudinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_longitudinal.md)
  now rejects negative and non-finite counts, which previously rendered
  as downward bars without warning, and rejects missing time or series
  labels, which collapsed into an `NA` category that read as a real
  group on the axis and in the legend.

- [`hv_trends()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_trends.md)
  no longer loses non-numeric time points. Summary positions came from
  `as.numeric(names(tapply(...)))`, so factor labels and dates became
  `NA` and their summary points vanished from the plot. The original x
  type is now preserved through aggregation.

- [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)
  and
  [`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md)
  now reject `report_times` containing `NA`, `NaN`, `Inf`, or negative
  values. Previously these were accepted and survived into the risk and
  report tables as plausible-looking rows rather than failing: `NA` and
  a negative time each reported 100% survival, and `Inf` reported the
  final survival estimate at time `Inf`. The failure was silent, so the
  table was misleading rather than obviously wrong. Both functions now
  share a `.check_report_times()` validator. The check applies on every
  entry point, including
  [`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md)
  called with an `hv_data` object or a precomputed risk table – those
  route through `.select_report_times()`, where bad values were
  previously dropped with an “ignored” warning instead of erroring.
  `report_times = NULL` still means “every time already in the table”.

- [`hv_upset()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_upset.md)
  and
  [`hv_venn()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_venn.md)
  now reject duplicated entries in `intersect` and `sets`. A repeated
  name mangled the column to `A.1`, producing two contradictory “A only”
  regions and a nonsense “A & A” self-intersection.

### Documentation

- The SAS migration guide had four factual errors beyond the follow-up
  section, all now corrected against the functions they describe: the
  UpSet section still named `ComplexUpset` as the backend (it has been
  `ggupset` since 2.2.0); the alluvial section credited an internal
  `to_lodes_form()` reshape that
  [`hv_alluvial()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_alluvial.md)
  does not perform; the covariate-balance section described the wide SAS
  export as “one column per time-point” when the columns are comparisons
  (`Before match` / `After match`); and the longitudinal section claimed
  [`hv_longitudinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_longitudinal.md)
  accepts a patient-level frame when it takes pre-aggregated counts. The
  survival section also conflated five plot types with four SAS output
  flags, and now names which is which.

### Packaging

- `.Rbuildignore` now excludes `vignettes/.quarto/`, rendered vignette
  `.html`, and the `.superpowers/` tool-state directory. These added 230
  paths to the source tarball and triggered an `R CMD check` warning
  about rendered artifacts in `vignettes/`.

- `.Rbuildignore` also excludes `.lintr`. It is a development-time lint
  configuration, not part of the installed package, and shipping it drew
  an `R CMD check` NOTE about hidden files. It stays tracked in git.

- The `Authors@R` email now matches the `Maintainer` field
  (`john.ehrlinger@gmail.com`). The two had disagreed, which
  `R CMD check` reports as a DESCRIPTION meta-information NOTE.

- Three `\donttest` examples wrote PDFs into the working directory
  (`survival.pdf`, `trends.pdf`, `fig.pdf`). `--as-cran` executes those
  blocks, so the files landed in the check directory and were reported
  as non-standard. They now write to
  [`tempdir()`](https://rdrr.io/r/base/tempfile.html), which is what
  CRAN policy requires of examples regardless of the NOTE.

## hvtiPlotR 2.7.5

### Bug fixes

- [`plot.hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_followup.md)
  no longer draws a vertical stem below each patient’s point. The stem
  was a carryover from the legacy `tp.dp.gfup.R` SAS template; at
  realistic cohort sizes it smears the point cloud and, because it
  shares the `color` aesthetic with the points, it also struck a line
  through every glyph in the legend key.
  [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
  now defaults `segment_drop = 0` and the segment layer is omitted
  entirely when the drop is zero, so both the panel and the legend show
  bare shapes. Pass `segment_drop = 0.2` to restore the previous
  appearance.

## hvtiPlotR 2.7.4

### Bug fixes

- [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  /
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  no longer error on a graphics device that can’t resolve the default
  `base_family = "Arial"`
  (e.g. [`postscript()`](https://rdrr.io/r/grDevices/postscript.html)/[`pdf()`](https://rdrr.io/r/grDevices/pdf.html)
  on Linux, which is what `R CMD check --run-donttest` renders examples
  with). The active device is checked at draw time – immediately before
  [`print()`](https://rdrr.io/r/base/print.html)/`grid.draw()` hand off
  to ggplot2 – and falls back to `"Helvetica"` (metrically compatible)
  only when Arial genuinely can’t be resolved there, with a one-time
  session message explaining why. Devices that resolve system fonts
  directly (quartz, cairo, RStudio’s graphics device) are unaffected and
  continue to render real Arial. No global font registry is modified.

### Documentation

- Documentation now follows the composed house style. The package-level
  documentation moved from `R/help.R` to `R/hvtiPlotR-package.R`, and
  the stale root `writing-voice.md` was replaced by the generated
  `.claude/house-style.md`. No user-facing behavior changed.

## hvtiPlotR 2.7.3

### New features

- [`save_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_manuscript.md)
  gains `draft_file`/`draft_dpi` arguments: write an additional raster
  (typically PNG) copy alongside the primary publisher file in one call.
  Use this to keep a small, portable draft figure for dragging into a
  Word manuscript while `file` stays the publisher deliverable (vector
  PDF/EPS, or raster TIFF) actually submitted to the journal.

## hvtiPlotR 2.7.2

### New features

- [`hv_legend_inside()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_legend_inside.md)
  gains a `prefer` argument: name a corner
  (`"topright"`/`"topleft"`/`"bottomright"`/`"bottomleft"`) and the
  legend goes there when that corner is clear, even if another corner is
  emptier. When the preferred corner is occupied it falls back to the
  emptiest-corner logic, so the occlusion guard is never given up.

## hvtiPlotR 2.7.1

### New features

- [`hv_legend_inside()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_legend_inside.md):
  place a plot’s legend in the emptiest panel corner automatically,
  falling back to an outside position when no corner is clear
  (e.g. dense multi-curve panels). Coordinates come from the coord’s own
  transform, so
  [`coord_flip()`](https://ggplot2.tidyverse.org/reference/coord_flip.html)
  is handled correctly. Apply it after the house theme. See the
  recipes-book legends chapter.

### Dependencies

- Minimum `ggplot2` raised to `>= 3.5.0` (the version that introduced
  the inside-legend API
  [`hv_legend_inside()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_legend_inside.md)
  uses: `legend.position = "inside"` with `legend.position.inside` /
  `legend.justification.inside`).

## hvtiPlotR 2.7.0

### New features

- [`save_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_manuscript.md):
  save a ggplot at the house manuscript figure size (6 x 4 inches) in
  one call — the manuscript counterpart of
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md).
  Pair it with
  [`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  for the 12 pt typography; like
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md),
  it fixes the output geometry, not the theme. Pass
  `device = grDevices::cairo_pdf` to embed fonts in a PDF where cairo is
  available.

### Documentation

- Cross-reference the companion **HVTI ggplot graphics recipes** book
  (<https://ehrlinger.github.io/hvtiGraphics/>) from the package help
  page, the `DESCRIPTION` `URL` field, the README, and the pkgdown
  navbar.

## hvtiPlotR 2.6.1

### Bug fixes

- [`theme_hv_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md):
  the `paper` argument now controls the figure background
  (`plot.background` fill). It was hard-coded to `"transparent"`, so
  passing `paper` had no effect. The PPT themes still default to
  transparent (the slide background shows through);
  [`theme_hv_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  now honors its `"white"` default.

### Documentation

- [`plot.hv_alluvial()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_alluvial.md):
  clarify that `show_yaxis = FALSE` is a
  [`theme()`](https://ggplot2.tidyverse.org/reference/theme.html) layer,
  so a complete theme added afterward
  (e.g. [`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md))
  re-asserts the axis it styles.
- [`plot.hv_venn()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_venn.md):
  note the diagram is coordinate-free — do not add an axis-bearing house
  theme, which pastes spurious axes onto it. Example updated.

## hvtiPlotR 2.6.0

### New features

- [`hv_venn()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_venn.md)
  draws a 2-3 set Venn diagram of overlapping set memberships — the
  small-set-count companion to
  [`hv_upset()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_upset.md),
  reading the same logical / 0-1 set-membership columns. It returns an
  object carrying a `$tables$regions` count table (one row per Venn
  region), and [`plot()`](https://rdrr.io/r/graphics/plot.default.html)
  renders a bare ggplot via ggvenn that you finish with `+ theme_hv_*`.
  For more than three sets, use
  [`hv_upset()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_upset.md).

**Dependency:** `ggvenn` added to `Imports`.

## hvtiPlotR 2.5.0

### New features

- [`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md)
  renders a numbers-at-risk table as a bare ggplot panel. It takes a
  survival-family object that carries `$tables$risk` (e.g.
  [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)),
  a precomputed `strata`/`time`/`n` table, or a subject-level data frame
  plus `time`/`status`/`group` column names (the path for the curve-data
  constructors `hv_nonparametric`, `hv_ordinal`, `hv_hazard`, which
  carry no risk table). Missing `report_times` are derived from the
  observed time range.
- [`hv_atrisk_compose()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk_compose.md)
  stacks a survival curve over an
  [`hv_atrisk()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_atrisk.md)
  panel, aligning the table’s x-range to the curve’s and composing them
  with patchwork. Decorate both panels with patchwork’s `&`.

## hvtiPlotR 2.4.0

### New features

- [`hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_sankey.md):
  with `node_levels = NULL` (default), the node order is now derived
  from the data instead of the first column’s factor levels. It spans
  every label in any `cluster_cols` column and seats each child next to
  its parent (the coarser-K cluster holding most of its members), so
  flows stay uncrossed and the spurious gray `NA` boxes are gone. An
  explicit `node_levels` is still used as given but must cover every
  observed label.
- [`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md):
  `alpha` is split into `flow_alpha` (default `0.5`) for the flows and
  column guides and `label_alpha` (default `0.3`) for the label fill,
  matching the publication look. `alpha` is deprecated; if given, it
  sets both and emits a message.
- [`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md):
  new `group_labels`, a named vector mapping a `cluster_cols` value to a
  milestone label (e.g. `c(C7 = "5 groups")`). That column’s x-axis tick
  reads `"<col>\n<label>"`; unlisted columns stay bare.
- [`plot.hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_sankey.md):
  default `node_colors` map labels to Set1 in node order, recycling with
  a warning when labels outnumber colors.
- [`plot.hv_alluvial()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_alluvial.md):
  new `show_yaxis` (default `TRUE`). Set `FALSE` to blank the y-axis
  title, text, ticks, and line for a clean patient-flow look; the
  geometry is untouched and you can still add your own
  [`theme()`](https://ggplot2.tidyverse.org/reference/theme.html) after.

## hvtiPlotR 2.3.4

### Bug fixes

- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md):
  corrected `panel_box` defaults to
  `list(width = 8.79, height = 4.422, left = 2.67, top = 1.29)`.

## hvtiPlotR 2.3.3

### Bug fixes

- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md):
  the white box behind plots is gone again. The earlier fix only cleared
  the officer placeholder’s fill;
  [`rvg::dml()`](https://davidgohel.github.io/rvg/reference/dml.html)
  still defaults to `bg = "white"`, so the DrawingML graphic painted its
  own opaque white canvas rectangle behind the (transparent) plot. Both
  `dml()` calls (plots and consort diagrams) now pass
  `bg = "transparent"`, so the slide-template background shows through
  cleanly on dark/blue decks.
- [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  and
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  now default to `base_family = "Arial"`, `base_size = 32`, with **Arial
  32 Bold** axis tick labels and **Arial 40 Bold** axis titles —
  matching the canonical CORR deck (driveline-infections, slide 6). Axis
  titles scale at `base_size * 1.25`. (Slide-title fonts are controlled
  by the PowerPoint template, not the theme.) Override at the call site
  as usual, e.g. `theme_hv_ppt_dark(base_size = 28)`.

### Changes

- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  now defaults `panel_box` to the standard CORR fixed-panel rectangle
  `list(width = 8.88, height = 4.51, left = 2.58, top = 1.63)`, so every
  deck anchors the plot panel at the same slide coordinates by default
  (AATS-style placement). Pass `panel_box = NULL` to restore the legacy
  fixed-`width`/`height`/`left`/`top` placement. Because the default now
  routes plots through
  [`hv_ph_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ph_location.md),
  save_ppt suppresses the benign “font family ‘Arial’ not found in
  PostScript font database” warning from the grob-measurement device
  (the slide graphic still embeds Arial via systemfonts).

### Documentation

- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  examples now show the recommended preview-light / save-dark workflow
  (build with
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  for the IDE viewer, swap to
  [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  before saving) and add a no-y-axis-label slide (`labs(y = NULL)`).
- Dropped the `family = "mono"` snippet from the theme docs and switched
  the executed Kaplan–Meier examples off the Arial PPT themes (to
  [`theme_hv_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)),
  so `R CMD check` examples stay warning-free on hosts without Arial
  installed (a cause of the failing CI run).
- Declared `xml2` in `Suggests` (used by the save_ppt white-box test),
  fixing the “unstated dependencies in ‘tests’” check WARNING.
- Added a small (~16 KB) dark-background test template at
  `inst/extdata/hv_ppt_template.pptx`, derived from the canonical CORR
  deck (master, layouts, and theme only — content slides, notes,
  comments, media, and document metadata stripped). Reach it with
  `system.file("extdata", "hv_ppt_template.pptx", package = "hvtiPlotR")`
  to try
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  against an authentic dark slide master.

## hvtiPlotR 2.3.2

### Documentation ([\#70](https://github.com/ehrlinger/hvtiPlotR/issues/70))

- Vignette clarity pass: added structural grounding to all five
  vignettes — two to four sentences before every code chunk on what the
  recipe does, when to reach for it, and (for bare/raw plots) what to
  look for. Applied the `memory/vignette-clarity-pass.md` workflow
  developed for TemporalHazard 1.0.3.
- Corrected four factual claims surfaced by review: the dashed-threshold
  recommendation in the SAS migration guide
  ([`geom_hline()`](https://ggplot2.tidyverse.org/reference/geom_abline.html),
  not `annotate("hline")`); the
  [`theme_hv_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  font claim (the theme does not enforce a sans-serif face); the
  `theme(legend.position = "none")` layout-space claim (no space is
  reserved); and the
  [`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  “no title” claim (the theme does not blank `plot.title`).

## hvtiPlotR 2.3.1

### Documentation ([\#69](https://github.com/ehrlinger/hvtiPlotR/issues/69))

- Package-wide voice rewrite of every prose surface — README, vignettes,
  NEWS, slide deck, roxygen, DESCRIPTION `Title:` — against the
  `writing-voice.md` spec. Prose only; no API or behavioral change.
- Fixed stale `hv_theme()` string-key references (`"dark_ppt"`, `"ppt"`,
  `"light_ppt"`, `"manuscript"`, `"poster"`) in the main tutorial and
  SAS-migration vignettes. That dispatcher was removed in 2.1.0; the
  vignettes now name the actual `theme_hv_*()` functions.
- Fixed missing “to” in the main tutorial’s introduction (“is simplify”
  → “is to simplify”).
- README now lists all five vignettes (`sas-migration-guide` was
  missing) and the “Migrating from plot.sas” section points at the
  dedicated migration vignette.
- Synced a copy of `writing-voice.md` into the repo root for future
  documentation work.

## hvtiPlotR 2.3.0

### CONSORT patient flow tracking and diagram ([\#67](https://github.com/ehrlinger/hvtiPlotR/issues/67))

Two-class API for CONSORT flow diagrams built from patient-level data.

**Tracker lifecycle:**

- `hv_consort_start(data, patient_id, label, pass_col)` — initializes a
  tracker with one row per patient; all patients begin as screened.
- `hv_consort_exclude(tracker, label, col, ..., excl_label, pass_col)` —
  adds an exclusion stage via formula rules
  (`condition ~ "Reason string"`). First-matching formula wins; gating
  on the prior stage is automatic.
- `hv_consort_summary(tracker)` — returns a data frame with N included
  and N excluded per stage; suitable for methods-section tables.
- `hv_consort_patients(tracker, stage, reason)` — returns patient IDs at
  any stage, or the subset excluded for a specific reason.

**Diagram:**

- `hv_consort(tracker, side_box, cex, width, height)` — auto-derives
  `orders` and `side_box` from tracker metadata and calls
  [`consort::consort_plot()`](https://adayim.github.io/consort/reference/consort_plot.html).
  `side_box = "all"` (default) includes every exclusion column; pass a
  character vector to select specific columns.
- `plot.hv_consort(x)` — renders the diagram via the `consort` plot
  method.
- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  now accepts `hv_consort` objects, producing an editable DrawingML
  vector object in the output `.pptx`.

**Sample data:**

- `sample_consort_data(n, seed)` — reproducible three-stage cardiac
  surgery tracker for demos and testing.

**Dependency:** `consort (>= 0.2.0)` added to `Imports`.

### Documentation

- New worked **CONSORT Patient Flow Diagram** section in the *Plot
  Functions* vignette, covering the tracker workflow, the rendered
  diagram, the audit helpers, and
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  export ([\#68](https://github.com/ehrlinger/hvtiPlotR/issues/68)).
- New “What’s New in v2.x” slide deck shipped as Quarto source at
  `inst/slides/hvtiPlotR-whats-new.qmd` — an onboarding overview of the
  v2.x API redesign, theme rename, and PowerPoint export, with a README
  “Slides” section pointing to it
  ([\#67](https://github.com/ehrlinger/hvtiPlotR/issues/67)).

## hvtiPlotR 2.2.0

### New S3 methods for `hv_data` objects ([\#64](https://github.com/ehrlinger/hvtiPlotR/issues/64))

Three standard-R S3 verbs are now implemented for every `hv_data`
subclass:

- **[`summary()`](https://rdrr.io/r/base/summary.html)** — prints the
  standard one-screen header, then walks the object’s `$tables` slot and
  prints each named auxiliary table with a header. Callers get risk
  tables, report tables, and diagnostics without reaching for `$tables`
  directly. Subclasses can override with a curated layout.
- **[`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)**
  — re-exports ggplot2’s
  [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html)
  generic and dispatches to the registered `plot.<subclass>()` method.
  Callers who prefer the ggplot2-ecosystem verb (`broom`, `ggfortify`,
  and `ggsurvfit` all use it) can write `autoplot(km)` in place of
  `plot(km)`. Extra args forward to the subclass
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html).
- **[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)** —
  returns the `$data` slot via standard
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)
  coercion instead of the `$data` accessor.

No breaking changes.

### UpSet plot backend swap ([\#62](https://github.com/ehrlinger/hvtiPlotR/issues/62))

[`plot.hv_upset()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_upset.md)
is now backed by [`ggupset`](https://cran.r-project.org/package=ggupset)
rather than `ComplexUpset`. The intersection-size bar chart is a
standard ggplot; themes apply via `+`, and
[`ggplot2::ggplot_build()`](https://ggplot2.tidyverse.org/reference/ggplot_build.html)
works on the output. When `set_size = TRUE` (the default) a manual
set-size sidebar is composed via `patchwork`.

**Breaking changes:**

- The `base_annotations` parameter has been removed. To recolor the
  intersection bars by an external grouping variable, pass
  `fill_col = "<column>"` to
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html); for a single
  fixed color pass `bar_fill = "<color>"`.
- The `min_size` parameter has been replaced by `n_intersections` (top-N
  by frequency or degree — see `sort_by`). ComplexUpset’s size-threshold
  semantics are not preserved.
- `encode_sets` and `sort_intersections` parameters have been removed
  (the new equivalents are `sort_by` and `set_size_sort`).
- Themes now apply via `+`, not `&`. `&` still works on the patchwork
  composite when `set_size = TRUE`.

**Other changes:**

- The `ComplexUpset` Import has been dropped; `ggupset (>= 0.4.0)` is
  added in its place. `patchwork` has been promoted from Suggests to
  Imports.
- [`hv_upset()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_upset.md)
  adds a `.Procedures` list-column to its stored `$data` for
  `scale_x_upset()` to consume.
- The four `upset_*` vignette chunks no longer carry a Windows skip
  gate; ggupset renders cleanly on every CI runner.
- `tests/testthat/test_example_plot_data.R` and
  `tests/testthat/test_plot_integration.R` drop their
  `tryCatch / skip_if_theme_incompatibility` wrappers — the upset output
  now passes `expect_plot_has_data()` like every other plot.

## hvtiPlotR 2.1.0

### Theme API redesign

- The four theme functions are now named
  [`theme_hv_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_hv_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_hv_ppt_dark()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  and
  [`theme_hv_ppt_light()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  matching ggplot2’s
  [`theme_bw()`](https://ggplot2.tidyverse.org/reference/ggtheme.html) /
  [`theme_grey()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)
  naming.

- Each theme follows the
  [`theme_bw()`](https://ggplot2.tidyverse.org/reference/ggtheme.html)
  contract: pass `base_size` / `base_family` to control typography, then
  forward any extra named theme element through `...` to override.
  Examples:

  ``` r

  theme_hv_manuscript(legend.position = "right")
  theme_hv_ppt_dark(axis.text.y = element_text(family = "mono"))
  ```

- The `hv_theme()` dispatcher has been **removed**. Call the named theme
  function directly.

- The `bold = TRUE`, `mono_y = TRUE`, and `title_size` kwargs on the PPT
  themes have been **removed**. Express the equivalent overrides through
  `...` (e.g. `axis.text = element_text(face = "bold")` or
  `axis.text.y = element_text(family = "mono")`).

- The previous names
  ([`hv_theme_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`hv_theme_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`hv_theme_dark_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`hv_theme_light_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`hv_theme_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_man()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_dark_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`theme_light_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md))
  remain as **deprecated aliases** that emit a one-shot deprecation
  warning and forward to the new theme function. Plan to remove in
  v3.0.0.

### Tests

- Added `tests/testthat/helper-plot-data.R` and
  `tests/testthat/test_example_plot_data.R`. Every `@examples` and
  vignette plot path is exercised through
  [`ggplot2::ggplot_build()`](https://ggplot2.tidyverse.org/reference/ggplot_build.html),
  asserting that non-decorator layers carry observation rows, expected
  geoms appear, and grouped/stratified plots preserve their groups.
  Catches the “plot rendered but contains no data” defect without a
  graphics device.

## hvtiPlotR 2.0.1

### Bug fixes

- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md):
  the
  [`officer::ph_location()`](https://davidgohel.github.io/officer/reference/ph_location.html)
  call that places each plot on its slide now uses `bg = "transparent"`
  so the placeholder rectangle’s fill no longer shows up as an opaque
  white box behind the plot on dark PowerPoint templates. Previously,
  officer’s default ph_location shape had a white fill; against a
  blue-gradient slide template that appeared as a visible white
  rectangle larger than the ggplot panel. The ggplot itself is
  unchanged; only the containing shape’s fill is now transparent so the
  slide template background shows through any area outside the panel.
- [`hv_theme_light_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md):
  panel background is now `fill = "transparent"` (was `"white"`). Saving
  a `light_ppt`-themed plot into a dark PowerPoint template previously
  showed as an opaque white rectangle inside the panel; with a
  transparent fill the slide template shows through. Add
  `+ theme(panel.background = element_rect(fill = "white"))` if you
  specifically need an opaque white panel.

### Documentation

- Package-level help topic
  ([`?hvtiPlotR`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-package.md))
  rewritten to cover the v2.0.0 feature set: two-step workflow with
  runnable example, fixed-panel geometry subsection
  ([`hv_ggsave_dims()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ggsave_dims.md)/[`hv_ph_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ph_location.md)/`save_ppt(panel_box=)`),
  legacy single-call API, `hv_data` class introspection, scope and
  versioning, vignette index.
- README “Utilities” table now lists
  [`hv_ggsave_dims()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ggsave_dims.md)
  and
  [`hv_ph_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ph_location.md),
  and documents `save_ppt(panel_box=)`.
- [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  example rewritten to show the recommended `hv_theme("light_ppt")`
  preview workflow saving into a dark PPT template with
  `panel_box = list(width = 8.88, height = 4.51, left = 2.58, top = 1.29)`
  and a
  `scale_x_continuous(breaks = seq(0, 400, 100), expand = c(0, 0))`
  decorator.
- `hvtiPlotR.qmd` color-guidance section updated to reflect that
  ColorBrewer palettes are accessed via ggplot2’s built-in
  [`scale_color_brewer()`](https://ggplot2.tidyverse.org/reference/scale_brewer.html)
  rather than a direct `RColorBrewer` dependency.

## hvtiPlotR 2.0.0

First stable release of the `hv_*` API. This consolidates the
`2.0.0.9001`–`2.0.0.9013` dev cycle into a tagged release that internal
users can anchor against for bug reports and reproducibility. Subsequent
releases will advance the semantic version (`2.0.1`, `2.1.0`, `3.0.0`)
directly; no `.9xxx` pre-release suffixes.

### New features — fixed-panel geometry

The dominant theme of this release is making the **panel content area**
(the rectangular data region, excluding axes/titles/legend/margins)
directly addressable, so figures stay visually aligned across output
devices and across slides in a deck even when axis-label widths differ.

- `hv_ggsave_dims(plot, width, height, units = "in")`: compute
  [`ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html)
  `width`/`height` that preserve a fixed panel content area regardless
  of surrounding chrome. Returns a named list shaped to splat into
  [`ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html) via
  `do.call(ggsave, c(list(filename = ..., plot = p), dims))`. Units are
  length-only (`"in"`, `"cm"`, `"mm"`) since the sizing device is PDF.
- `hv_ph_location(plot, panel_width, panel_height, panel_left, panel_top, units = "in")`:
  compute
  [`officer::ph_location()`](https://davidgohel.github.io/officer/reference/ph_location.html)
  `width`/`height`/`left`/`top` values that anchor a ggplot’s panel to a
  fixed rectangle on a slide, regardless of axis-label width. Measures
  asymmetric chrome (left/right/top/bottom of the panel) via
  [`ggplotGrob()`](https://ggplot2.tidyverse.org/reference/ggplotGrob.html)
  and returns per-plot placement so the panel lands at the same slide
  coordinates on every slide. Warns if plot chrome extends past the left
  or top slide edge.
- `save_ppt(..., panel_box = list(width, height, left, top))`: new
  optional argument. When supplied, per-slide placement is computed via
  [`hv_ph_location()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ph_location.md)
  so every slide anchors the panel at the given rectangle; on dark PPT
  themes where the panel fill is visible, the panel no longer shifts
  between slides. When `panel_box = NULL` (default), the fixed
  `width`/`height`/`left`/`top` arguments are used (legacy behavior).

### New features — PPT theme polish

- `hv_theme_dark_ppt(bold = TRUE)` and
  `hv_theme_light_ppt(bold = TRUE)`: apply `face = "bold"` to axis text
  and axis titles.

### Behavior changes — PPT themes

- [`hv_theme_dark_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
  and
  [`hv_theme_light_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md):
  - Legend is now hidden by default (`legend.position = "none"`).
    PowerPoint figures are typically annotated directly on the panel;
    override with `+ theme(legend.position = "right")` when needed.
  - Axis ticks now face **inside** the panel
    (`axis.ticks.length = -half_line/2 pt`) for the AATS-style inset
    look.
  - Axis-text and axis-title margins are now scaled from `base_size` via
    ggplot2’s `half_line = base_size / 2` convention, so spacing stays
    proportional when `base_size` changes. Previous unscaled defaults
    produced cramped labels at `base_size = 32`.
  - [`hv_theme_light_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md)
    gains explicit `axis.text`, `axis.line`, `panel.background` (fill
    `"white"`, color `"black"`, linewidth 1), and `axis.ticks` elements
    so the light theme structurally mirrors the dark theme’s
    explicit-chrome approach (just with inverted colors).

### Build / infrastructure

- `.Rbuildignore` is now tracked in git (previously `.gitignored`).
  Three latent regex bugs fixed: anchored `.gitignore` pattern, stripped
  inline `# ...` comments from five patterns (which had silently never
  matched), and fixed `^vignettes/*_files$` → `^vignettes/.*_files$` so
  `_files/` output dirs actually get excluded from the build.
- `vignettes/_quarto.yml` now tracked with `embed-resources: false` at
  the project level, making the small-HTML / separate `_files/`
  rendering behavior explicit and preventing accidental repo bloat.

### Dependency trim (from the merged `trends_plots` branch)

- Dropped `RColorBrewer` (inline Set1 hex in `cluster_sankey_plot()` and
  vignettes) and `gridExtra` (`marrangeGrob()` →
  [`patchwork::wrap_plots()`](https://patchwork.data-imaginist.com/reference/wrap_plots.html)
  in the EDA multi-panel PDF pattern) from Suggests.
- Dropped `assertthat` from Imports
  ([`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  now uses base [`stop()`](https://rdrr.io/r/base/stop.html) with
  `call. = FALSE`).
- `vignettes/hvtiPlotR.qmd` now documents
  [`haven::read_xpt()`](https://haven.tidyverse.org/reference/read_xpt.html)
  (and
  [`haven::read_sas()`](https://haven.tidyverse.org/reference/read_sas.html))
  for importing SAS data, with a CSV-fallback path for users without SAS
  access.

## hvtiPlotR 2.0.0.9010

### Bug fixes

- `plot-functions.qmd`: UpSet plot chunks (`upset_data`, `upset_basic`,
  `upset_fill`, `upset_era`) now skip on Windows
  (`eval: !expr .Platform$OS.type != "windows"`). ComplexUpset’s
  patchwork rendering crashes the Rscript subprocess on the Windows CI
  runner (os error 232 / “pipe being closed”), so the examples are shown
  only on macOS and Linux where they render reliably.

## hvtiPlotR 2.0.0.9009

### Documentation

- `plot-functions.qmd`: updated both mirror-histogram decorated examples
  to follow standard ggplot2 mirror-plot conventions:
  - Added `scale_y_continuous(labels = abs)` so the y-axis displays
    absolute counts on both halves of the panel.
  - Replaced hard-coded y-coordinates in
    [`annotate()`](https://ggplot2.tidyverse.org/reference/annotate.html)
    calls with `y = Inf`/`y = -Inf` plus `vjust`, anchoring each group
    label near the top/bottom panel edge regardless of dataset size.
  - Replaced hard-coded label strings (`"SAVR"`, `"TF-TAVR"`, etc.) with
    `mh$meta$group_labels[1]` / `[2]`, so the annotations track the
    labels supplied to the constructor.

## hvtiPlotR 2.0.0.9008

### Documentation

- Vignettes: all `hv_theme("manuscript")` calls inside R code blocks
  replaced with `hv_theme("poster")` to demonstrate non-default theme
  options. Prose references (e.g. migration guide comparison table) are
  preserved unchanged. Theme-specific sections in `plot-decorators.qmd`
  (`## Manuscript`, `## Manuscript PDF`) continue to demonstrate
  `hv_theme("manuscript")`.
- `plot-functions.qmd`: added explicit **Bare plot** subsections to the
  six sections that previously chained directly from build to decoration
  — mirror-histogram (binary-match and IPTW), trends (cases/year),
  spaghetti, nonparametric temporal curve, nonparametric ordinal curve,
  and longitudinal participation counts. Each section now follows the
  three-step pattern:
  1.  build with `hv_*()`, (2) render bare ggplot with `p <- plot(obj)`,
  2.  decorate with `scale_*()` + `hv_theme("poster")`.
- `plot-functions.qmd`: UpSet section split into `## Bare plot` (showing
  `plot(hu)`) and `## Applying a theme` (showing
  `plot(hu) & hv_theme("poster")`), with an explanatory note that the
  patchwork `&` operator is required.

## hvtiPlotR 2.0.0.9007

### Breaking changes

- All exported functions, S3 methods, and class names have been renamed
  from the `hvti_` prefix to the shorter `hv_` prefix. No
  backward-compatible aliases are provided. Update all call sites:
  - `hvti_survival()` →
    [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md)
  - `hvti_trends()` →
    [`hv_trends()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_trends.md)
  - `hvti_mirror_hist()` →
    [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
  - `hvti_spaghetti()` →
    [`hv_spaghetti()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_spaghetti.md)
  - `hvti_balance()` →
    [`hv_balance()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_balance.md)
  - `hvti_alluvial()` →
    [`hv_alluvial()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_alluvial.md)
  - `hvti_sankey()` →
    [`hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_sankey.md)
  - `hvti_nonparametric()` →
    [`hv_nonparametric()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nonparametric.md)
  - `hvti_ordinal()` →
    [`hv_ordinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ordinal.md)
  - `hvti_followup()` →
    [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
  - `hvti_longitudinal()` →
    [`hv_longitudinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_longitudinal.md)
  - `hvti_stacked()` →
    [`hv_stacked()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_stacked.md)
  - `hvti_eda()` →
    [`hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda.md)
  - `hvti_hazard()` →
    [`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md)
  - `hvti_nnt()` →
    [`hv_nnt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nnt.md)
  - `hvti_upset()` →
    [`hv_upset()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_upset.md)
  - `hvti_theme()` → `hv_theme()`
  - `hvti_survival_difference()` →
    [`hv_survival_difference()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival_difference.md)
  - `is_hvti_data()` →
    [`is_hv_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/is_hv_data.md)
  - Class strings `"hvti_*"` → `"hv_*"` (affects
    [`inherits()`](https://rdrr.io/r/base/class.html) checks)
  - The package name (`hvtiPlotR`) is unchanged.

## hvtiPlotR 2.0.0.9006

### Documentation

- [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
  `$tables$diagnostics`: corrected return documentation from “a data
  frame of matched/unmatched counts per group” to accurately describe
  the actual type — a named list of diagnostic summaries whose contents
  vary by mode (binary-match vs weighted IPTW). All keys are now
  enumerated in the `@return` block.
- `$meta` keys in
  [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
  return docs updated to include all keys actually stored (`score_col`,
  `group_col`, `match_col` were missing).
- Added `@family Propensity Score & Matching` to
  [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
  and
  [`plot.hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md),
  creating automatic bi-directional “See also” cross-links consistent
  with all other `hv_*` constructor/plot pairs.
- [`plot.hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md)
  `@return` now describes composability with `+` (scales, limits,
  labels, `hv_theme`), matching the pattern used in all other updated
  plot methods.
- [`plot.hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_mirror_hist.md)
  `@seealso` expanded with descriptive text for each linked function,
  matching the richer pattern used elsewhere.

## hvtiPlotR 2.0.0.9005

### Tests

- Added `test_trends_plot.R` (37 tests): `$meta` slot keys and values,
  `$tables$summary` structure and row counts, factor level order
  preservation, `print.hv_trends` output and invisible return, and full
  parameter coverage for `plot.hv_trends` (`se`, `span`, `point_size`,
  `point_shape`, `alpha`, `smoother`, grouped vs ungrouped mapping,
  composability with `hv_theme`).
- Added `test_spaghetti_plot.R` (25 tests): `$meta` slot keys and
  values, `id_col`/`y_col` absent error cases, `print.hv_spaghetti`
  output with and without `color_col` branch and invisible return, and
  full parameter coverage for `plot.hv_spaghetti` (`add_smooth`,
  `smooth_se`, `line_color`, `line_width`, `alpha` boundaries,
  `y_labels` error cases, `smooth_method`, grouped vs ungrouped mapping,
  composability with `hv_theme`).
- Added `test_hv_data.R` (27 tests):
  [`new_hv_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/new_hv_data.md)
  structure contract, input validation errors,
  [`is_hv_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/is_hv_data.md)
  TRUE/FALSE for all relevant types, `print.hv_data` base-class output
  and invisible return, subclass dispatch (verifying
  `print.hv_spaghetti` overrides `print.hv_data`), and `plot.hv_data`
  fallback error with subclass name in message.

## hvtiPlotR 2.0.0.9004

### Breaking changes

- `hv_mirror()` renamed to
  [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
  for naming consistency with the underlying plot type. The old name is
  registered as an `@aliases` entry so `?hv_mirror` still resolves to
  the correct help page.

### New features

- [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md)
  is now searchable via `?mirror_histogram`, `?hv_mirror`,
  `??propensity`, `??IPTW`, and `??matching` through `@aliases` and
  `@concept` tags in its documentation.

### Documentation

- All `hv_*` constructors and `plot.hv_*` methods now carry `@family`
  tags; the help system and pkgdown reference both show bi-directional
  “See also” links between each constructor and its plot method.
- `@return` on every constructor now explicitly says “call
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) to render”
  and links to the corresponding `plot.hv_*` method.
- `@seealso` entries across all constructors and plot methods now
  include descriptive text explaining the role of each linked function.
- `@examples` in all main plot methods include a `\dontrun{}` block
  demonstrating `ggplot2::theme_set(hv_theme_manuscript())` for applying
  the publication theme globally,
  [`scale_color_brewer()`](https://ggplot2.tidyverse.org/reference/scale_brewer.html)
  /
  [`scale_fill_brewer()`](https://ggplot2.tidyverse.org/reference/scale_brewer.html)
  for multi-group color palettes, and a pointer to
  [`vignette("plot-decorators", package = "hvtiPlotR")`](https://ehrlinger.github.io/hvtiPlotR/articles/plot-decorators.md).

## hvtiPlotR 2.0.0.9001

## hvtiPlotR 2.0.0

### Breaking changes — new S3 constructor API

All plot functions have been replaced by a two-step S3 workflow:

``` r
# Step 1: construct & validate
obj <- hv_*(data, ...)          # returns c("hv_<concept>", "hv_data")

# Step 2: render
plot(obj, ...) +                  # bare ggplot — no scales, labels, or theme
  scale_color_manual(...) +
  labs(...) +
  hv_theme("manuscript")
```

The old single-call functions (`mirror_histogram()`, `survival_curve()`,
etc.) are **removed**. This is a clean break; no deprecated wrappers.

#### Constructor → old function mapping

| New constructor | Removed function(s) |
|----|----|
| [`hv_mirror_hist()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_mirror_hist.md) | `mirror_histogram()` |
| [`hv_balance()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_balance.md) | `covariate_balance()` |
| [`hv_stacked()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_stacked.md) | `stacked_histogram()` |
| [`hv_survival()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival.md) | `survival_curve()` |
| [`hv_nonparametric()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nonparametric.md) | `nonparametric_curve_plot()` |
| [`hv_ordinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_ordinal.md) | `nonparametric_ordinal_plot()` |
| [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md) | `goodness_followup()` + `goodness_event_plot()` |
| [`hv_trends()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_trends.md) | `trends_plot()` |
| [`hv_spaghetti()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_spaghetti.md) | `spaghetti_plot()` |
| [`hv_longitudinal()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_longitudinal.md) | `longitudinal_counts_plot()` + `longitudinal_counts_table()` |
| [`hv_alluvial()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_alluvial.md) | `alluvial_plot()` |
| [`hv_sankey()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_sankey.md) | `cluster_sankey_plot()` |
| [`hv_eda()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_eda.md) | `eda_plot()` |
| [`hv_upset()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_upset.md) | `upset_plot()` |

[`hv_hazard()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_hazard.md)
\|
[`hazard_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hazard_plot.md)
\|  
[`hv_survival_difference()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_survival_difference.md)
\|
[`survival_difference_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/survival_difference_plot.md)
\|  
[`hv_nnt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_nnt.md)
\|
[`nnt_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/nnt_plot.md)
\|

The legacy hazard helpers
([`hazard_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/hazard_plot.md),
[`survival_difference_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/survival_difference_plot.md),
[`nnt_plot()`](https://ehrlinger.github.io/hvtiPlotR/reference/nnt_plot.md))
remain exported but are marked **Superseded** — use the S3 constructors
above instead.

#### Multi-type constructors

Two constructors replace *pairs* of old functions via a `type =`
argument on [`plot()`](https://rdrr.io/r/graphics/plot.default.html):

- `hv_longitudinal` — `plot(x, type = "plot")` (bar chart, was
  `longitudinal_counts_plot()`) or `plot(x, type = "table")` (text
  panel, was `longitudinal_counts_table()`).
- `hv_followup` — `plot(x, type = "followup")` (death panel, was
  `goodness_followup()`) or `plot(x, type = "event")` (non-fatal event
  panel, was `goodness_event_plot()`).

### New base class

- Added `hv_data` S3 base class (`R/hvti-data.R`). Every `hv_*`
  constructor returns `list(data=, meta=, tables=)` with class
  `c("hv_<concept>", "hv_data")`.
- [`new_hv_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/new_hv_data.md)
  — internal constructor; validates `data` (data.frame), `meta` (named
  list), `tables` (list), `subclass` (character).
- [`print.hv_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/print.hv_data.md)
  — fallback print method; shows class, dimensions, and slot names.
- [`plot.hv_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_data.md)
  — fallback plot method; stops with a helpful message if no concrete
  `plot.hv_*()` is registered.
- [`is_hv_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/is_hv_data.md)
  — exported predicate.

### Documentation

- Rewrote `help.R` package-level documentation to describe the new
  two-step constructor +
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) workflow and
  list all `hv_*()` constructors.
- Updated `_pkgdown.yml` reference index: grouped by constructor family,
  with `plot.*` and `print.*` S3 methods explicitly listed.
- Updated all vignettes (`plot-functions.qmd`,
  `sas-migration-guide.qmd`, `plot-decorators.qmd`) to use the new API
  throughout.
- Updated `sas-migration-guide.qmd` key-concepts section and template
  reference table.
- Fixed all stale `@seealso` cross-references and orphaned old-API
  docblocks in every migrated R source file.

### Tests

- Added `tests/testthat/test_hazard_plot.R` — full validation suite for
  `sample_hazard_data`, `sample_hazard_empirical`, `sample_life_table`,
  `hv_hazard`, `hv_survival_difference`, and `hv_nnt` (column checks, CI
  bounds, layer structure, multi-group, non-default column names, input
  validation, print output, empirical/reference validation).
- Added `tests/testthat/test_nonparametric_plots.R` — full suite for
  `sample_nonparametric_curve_data`,
  `sample_nonparametric_curve_points`, `nonparametric_curve_plot`,
  `sample_nonparametric_ordinal_data`,
  `sample_nonparametric_ordinal_points`, and
  `nonparametric_ordinal_plot`. Includes probability-sum-to-1 invariant
  test for ordinal grades.
- Added `tests/testthat/test_survival_derived.R` — full suite for
  `sample_survival_difference_data`, `sample_nnt_data`, and legacy
  `survival_difference_plot` / `nnt_plot`. Covers NA-NNT at t≈0 edge
  case and cross-function time-grid consistency.
- Added `tests/testthat/test_cluster_sankey.R` — full suite for
  `sample_cluster_sankey_data` and `cluster_sankey_plot`. Validates the
  hierarchical merge tree (C9=A → C2=A) and that each Ck has exactly k
  levels.
- Added `tests/testthat/test_pipeline.R` — end-to-end pipeline tests
  covering `survival_curve → hv_theme → save_ppt`, multi-slide list
  pipelines, built-in dataset usability, `eda_classify_var` edge cases
  (logical vector, all-NA, length-1), and composed multi-layer plots.
- Added snapshot test to `test_kaplan_meier.R` for `survival_curve`
  `report_table` at fixed seed; added all-censored and
  single-observation edge-case tests.
- Added snapshot test to `test_mirror_histogram.R` for diagnostics at
  fixed seed.
- Added `slide_titles` length-mismatch test to `test_save_ppt.R`.
- Added `make_footnote` prefix-parameter tests to `test_footnote.R`.

### Documentation

- Fixed
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  argument names throughout all vignettes: `plot =` → `object =`,
  `filename =` → `powerpoint =`. Also added correct `template =` and
  `slide_titles =` arguments where missing.
- Fixed critical roxygen bug in
  [`sample_mirror_histogram_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_mirror_histogram_data.md):
  doc block used `##'` (silently ignored by roxygen2) instead of `#'`,
  so the function had no generated `.Rd` file. Converted all `##'` →
  `#'`, modernised `\code{}` → backtick syntax, and added `@examples`.
- Added `@examples` to all five theme functions: `hv_theme()`,
  [`hv_theme_manuscript()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`hv_theme_dark_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  [`hv_theme_light_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md),
  and
  [`hv_theme_poster()`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-themes.md).
- Expanded thin (2-line) `@examples` blocks for four sample-data
  helpers:
  [`sample_life_table()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_life_table.md),
  [`sample_nonparametric_curve_points()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_curve_points.md),
  [`sample_nonparametric_ordinal_points()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_ordinal_points.md),
  and
  [`sample_longitudinal_counts_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_longitudinal_counts_data.md).
- Fixed `km$survival_plot` and `km$risk_table` accessor patterns in
  `vignettes/plot-decorators.qmd`: `survival_curve()` returns a ggplot
  with *attributes*, not a named list. Replaced with `km` (the returned
  object IS the survival plot) and `attr(km, "risk_table")`.
- Fixed patchwork operator-precedence bug in
  `vignettes/plot-decorators.qmd`: `p_ms | p_km_ms + plot_layout(...)` →
  `(p_ms | p_km_ms) + plot_layout(...)`.
- Added `patchwork` to `Suggests` in `DESCRIPTION` (required by
  `vignettes/plot-decorators.qmd`).
- Rewrote package-level help page (`help.R` /
  [`?hvtiPlotR`](https://ehrlinger.github.io/hvtiPlotR/reference/hvtiPlotR-package.md))
  to document all 57 exported functions, organized by category.
- Expanded “Saving figures” section in
  `vignettes/sas-migration-guide.qmd` with correct
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)
  single- and multi-slide examples.
- Added `ggplot2::geom_line(..., linewidth = 1.5)` (replacing deprecated
  `size =`) and updated `remotes::install_github()` (replacing
  [`devtools::install_github()`](https://devtools.r-lib.org/reference/install-deprecated.html))
  in `vignettes/hvtiPlotR.qmd`.

### Input validation improvements

- **`upset_plot()`** — added binary-column type check. ComplexUpset
  silently produces broken plots when `intersect` columns contain
  non-binary values; the function now errors with a clear message
  listing the offending columns before handing off to ComplexUpset.
- **[`sample_stacked_histogram_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_stacked_histogram_data.md)**
  — added `start_year` validation (previously `n_years` and
  `n_categories` were checked but `start_year` was not; a non-integer or
  non-finite value produced silently nonsensical output).
- **`trends_plot()`** — moved `match.arg(summary_fn)` to after the
  data-frame and column checks, so users see a clear `data` / column
  error rather than an opaque `'arg' should be one of...` message when
  both `data` and `summary_fn` are wrong.
- **`validators.R`** — added two scalar-parameter helpers:
  `.check_scalar_positive()` (finite, positive) and
  `.check_scalar_nonneg()` (finite, non-negative).
  `cb_validate_params()` in `covariate-balance.R` now delegates all four
  parameter checks to these helpers, eliminating 28 lines of bespoke
  validation code.

### Architecture

- **`.NP_SIM` constant list** (`nonparametric-curve-plot.R`) — lifted
  the seven simulation tuning constants (`eta_intercept`, `logit_shift`,
  `cont_baseline`, `cont_scale`, `cont_sigma`, `eff_frac_prob`,
  `eff_frac_cont`) from local variables in
  [`sample_nonparametric_curve_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_curve_data.md)
  and from hard-coded defaults in `.np_sample_bins()` into a single
  file-level private list. Both functions now reference `.NP_SIM$*` —
  change once, updates all simulation paths.

### Bug fixes / API consistency

- **Standardized `alpha` range to `[0, 1]`** across all plot functions.
  Previously `survival_curve()`, `covariate_balance()`,
  `mirror_histogram()`, `spaghetti_plot()`, and
  `goodness_followup_death_plot()` / `goodness_followup_event_plot()`
  used `(0, 1]` (rejecting `alpha = 0`), while `alluvial_plot()` used
  `[0, 1]`. All functions now accept `[0, 1]` — `alpha = 0` (fully
  transparent) is a valid ggplot2 value and should not be an error.
- **Added `.check_alpha()` shared validator** in `R/validators.R`.
  Enforces `alpha ∈ [0, 1]` with `call. = FALSE` and is called from
  every plot function that accepts an `alpha` argument.
- **`call. = FALSE` sweep** — every
  [`stop()`](https://rdrr.io/r/base/stop.html) call in the package now
  includes `call. = FALSE` so error messages never expose internal
  function names to callers.
- **Expanded shared validators** (`R/validators.R`) to 11 files (up from
  3). All of `alluvial-plot.R`, `covariate-balance.R`, `eda-plots.R`,
  `goodness-followup.R`, `hazard-plot.R`, `kaplan-meier.R`,
  `longitudinal-counts-plot.R`, `mirror-histogram.R`,
  `nonparametric-curve-plot.R`, `nonparametric-ordinal-plot.R`,
  `spaghetti-plot.R`, `stacked-histogram.R`, `trends-plot.R`, and
  `upset-plot.R` now delegate `data.frame`, column-presence,
  numeric-column, and alpha checks to `.check_df()`, `.check_cols()`,
  `.check_col()`, `.check_numeric_col()`, and `.check_alpha()`. Error
  messages use consistent wording across all entry points.

### Code quality

- Named all simulation tuning constants in
  [`sample_nonparametric_curve_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_curve_data.md)
  and the internal helper `.np_sample_bins()`: `eta_intercept`,
  `logit_shift`, `cont_baseline`, `cont_scale`, `cont_sigma`,
  `eff_frac_prob`, `eff_frac_cont`. Magic numbers replaced throughout
  the single-curve, multi-group, and binned-data-summary code paths.
- Named all simulation tuning constants in
  [`sample_nonparametric_ordinal_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_ordinal_data.md)
  and
  [`sample_nonparametric_ordinal_points()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_nonparametric_ordinal_points.md):
  `a_first`, `a_step`, `eta_intercept`. Every occurrence of `-0.2`,
  `0.5`, and `1.2` replaced by the named constant.
- Extended edge-case test coverage:
  - `test_kaplan_meier.R`: added five `survival_curve` error tests for
    non-numeric `time_col`, invalid `event_col` values (character
    instead of 0/1/logical), and `alpha` at 0, \> 1, and \< 0.
  - `test_hazard_plot.R`: added graceful-handling test for an empty data
    frame (correct columns, zero rows) — confirms ggplot renders without
    error.
  - `test_mirror_histogram.R`: added error test for non-numeric
    `score_col`.

## hvtiPlotR 2.0.0.9000

- Added `eda_plot()` — exploratory barplot/scatterplot for a single
  variable. Auto-detects variable type (`"Cont"`, `"Cat_Num"`,
  `"Cat_Char"`) and dispatches to scatter + LOESS + rug (continuous) or
  stacked/filled bar (categorical). `NA` values are shown as an explicit
  `"(Missing)"` fill level. Returns a bare ggplot object for composition
  with `scale_fill_*`, `scale_color_*`,
  [`labs()`](https://ggplot2.tidyverse.org/reference/labs.html),
  [`annotate()`](https://ggplot2.tidyverse.org/reference/annotate.html),
  and \[hv_theme()\]. Ports `Function_DataPlotting()` from
  `tp.dp.EDA_barplots_scatterplots.R`.
- Added
  [`eda_classify_var()`](https://ehrlinger.github.io/hvtiPlotR/reference/eda_classify_var.md)
  — replicates the `UniqueLimit` type-detection logic from
  `Barplot_Scatterplot_Function.R`: classifies a vector as `"Cont"`,
  `"Cat_Num"`, or `"Cat_Char"`.
- Added
  [`eda_select_vars()`](https://ehrlinger.github.io/hvtiPlotR/reference/eda_select_vars.md)
  — subsets and reorders a data frame by a character vector or
  space-separated string of column names. Replaces `Order_Variables()`
  and the `Mod_Data <- dta[, Order_Var]` pattern from
  `tp.dp.EDA_barplots_scatterplots_varnames.R`.
- Added
  [`sample_eda_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_eda_data.md)
  — mixed-type cardiac-surgery registry simulation (binary, ordinal,
  character-categorical, and continuous variables) for demonstrating
  `eda_plot()` and
  [`eda_select_vars()`](https://ehrlinger.github.io/hvtiPlotR/reference/eda_select_vars.md).
- Reorganized `inst/`: moved `par_cst.xpt` and `npar_cst.xpt` to
  `inst/extdata/` (standard R package location for bundled data files);
  removed unreferenced presentation and test artifacts (`*.pptx`,
  `*.pdf`, `*.sas` scratch files).
- Extended `nonparametric_curve_plot()` examples: added dual-Y-axis
  example (Example 10, `\dontrun`) using
  `scale_y_continuous(sec.axis = ...)`; noted `cll_p95`/`clu_p95` column
  availability for 95 % CI (Example 2) and per-group shape mapping via
  [`scale_shape_manual()`](https://ggplot2.tidyverse.org/reference/scale_manual.html)
  (Example 4).
- Extended `nonparametric_ordinal_plot()` examples: added pre-operative
  severity comparison example grouping combined Mild/Moderate/Severe
  cohorts through `nonparametric_curve_plot()`.
- Split vignette into three: `hvtiPlotR.qmd` (SAS migration guide),
  `plot-functions.qmd` (per-function reference with worked examples),
  `plot-decorators.qmd` (composition grammar: `scale_*`,
  [`labs()`](https://ggplot2.tidyverse.org/reference/labs.html), themes,
  and saving to manuscript PDF, poster PDF, and editable PowerPoint via
  [`save_ppt()`](https://ehrlinger.github.io/hvtiPlotR/reference/save_ppt.md)).

## hvtiPlotR 1.1.0

- Added `survival_curve()` — Kaplan-Meier and Nelson-Aalen survival
  analysis returning five plot types (survival, cumulative hazard,
  hazard, log-log, life/RMST) plus risk and report tables. Ports the SAS
  `%kaplan` and `%nelsont` macros from `tp.ac.dead.sas`.
- Added
  [`sample_survival_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_survival_data.md)
  — realistic exponential survival simulation with administrative
  censoring and optional treatment strata.
- Added `goodness_followup()` — goodness-of-follow-up scatter plot
  showing actual vs. potential follow-up per operation year, with
  optional non-fatal event panel.
- Added
  [`sample_goodness_followup_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_goodness_followup_data.md)
  — simulates an operative cohort with operation dates, follow-up times,
  competing events, and death.
- Added `covariate_balance()` — standardized mean difference dot-plot
  for propensity-score matching or weighting diagnostics.
- Added
  [`sample_covariate_balance_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_covariate_balance_data.md)
  — patient-level logistic simulation with greedy 1:1 caliper matching;
  SMDs computed before and after matching.
- Added `stacked_histogram()` and
  [`sample_stacked_histogram_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_stacked_histogram_data.md)
  — stacked or filled histogram of a numeric variable by group.
- Improved `mirror_histogram()` sample data
  ([`sample_mirror_histogram_data()`](https://ehrlinger.github.io/hvtiPlotR/reference/sample_mirror_histogram_data.md))
  to use a realistic logistic propensity-score model with greedy 1:1
  caliper matching and optional ATE IPTW weights; extreme-PS patients
  naturally go unmatched.
- Added `hv_plot()` dispatcher supporting `"mirror_histogram"`,
  `"stacked_histogram"`, and `"covariate_balance"` plot types.
- Added `hv_theme()` dispatcher for `"manuscript"`, `"ppt"`,
  `"dark_ppt"`, and `"poster"` themes.
- Enabled roxygen Markdown (`Roxygen: list(markdown = TRUE)`) so
  `**bold**`, backtick code spans, and `[pkg::fn()]` cross-references
  render correctly in Rd help pages.
- Added `survival` to package `Imports`.
- Updated package-level documentation (`help.R`) to reflect all current
  exported functions and sample-data generators.

## hvtiPlotR 0.2.2

- Fixed deprecated ggplot2 syntax (`size` -\> `linewidth` in
  `element_line` and `element_rect`).
- Removed empty `save.hvtiplotr` function.
- Fixed `theme_dark_ppt` to pass all parameters to `theme_grey`.
- Updated documentation for data objects.
- Updated README to reference `officer` package instead of deprecated
  `ReporteRs`.

## hvtiPlotR 0.2.0

- Initial CRAN submission.
