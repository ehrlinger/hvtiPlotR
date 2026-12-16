# Prepare a set of goodness-of-follow-up panels

Checks a set of death and event panels against the data, works out the
study window they share, and prepares one
[`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
object per panel. Call
[`plot.hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_followup_panels.md)
on the result for the figures.

## Usage

``` r
hv_followup_panels(
  data,
  opyrs_col = "iv_opyrs",
  origin_year = NULL,
  panels,
  events = list(),
  close_date = NULL,
  echo = NULL,
  echo_time_col = NULL,
  echo_opyrs_col = NULL,
  opdate_col = NULL,
  id_col = NULL,
  echo_by = NULL,
  echo_count_col = NULL
)
```

## Arguments

- data:

  Data frame; one row per patient.

- opyrs_col:

  Name of the years-since-origin interval to the operation. Default
  `"iv_opyrs"`.

- origin_year:

  The calendar year `opyrs_col` counts from, a whole number. `NULL`, the
  default, reads it from `opdate_col`.

- panels:

  Named list of death panels. Each entry is a list with `status`, the
  1/0 death indicator, `time`, its follow-up in years, and optionally
  `title`.

- events:

  Named list of non-fatal event panels, possibly empty. Each entry is a
  list with `event` and `time`, the event's indicator and interval,
  `death` and `death_time`, the death it competes with, and optionally
  `label`. A flagged event counts only when it strictly precedes death.
  For competing non-fatal events in one panel, give `event`, `time` and
  `label` as vectors of the same length, one element per event: the
  earliest qualifying event sets the state, and a tie between two goes
  to the one listed first. Without `label`, a single event is labeled
  with the entry's name and competing events with their column names.

- close_date:

  `NULL` to estimate, or one date (a `Date` or a string
  [`as.Date()`](https://rdrr.io/r/base/as.Date.html) reads), on or after
  the last operation.

- echo, echo_time_col, echo_opyrs_col:

  The echo layer, passed to every panel's
  [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md).
  Set `echo_time_col` alone for one echo per patient, read from `data`;
  add `echo`, a data frame with one row per echo, to draw every echo.
  See the echo-layer section of
  [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md).

- opdate_col:

  Name of the operation date column, a `Date` or a date-time. Optional
  when `origin_year` is given, where it checks it; required when
  `origin_year` is `NULL`, where it supplies it.

- id_col:

  Name of the patient identifier, the same column in `data` and in
  `echo`; it must hold one row per patient in `data`. Needed with `echo`
  for the echo follow-up: it matches each echo to its patient. With
  `echo`, the operation interval is read from `data` by `id_col` when
  `echo` does not carry it. Without `id_col`, `echo` draws its ticks as
  before and nothing else.

- echo_by:

  `NULL`, or the name of one `events` entry. Each patient's outcome
  under that entry (no event, the event's label, or death, by the
  entry's own rules) colors the echo figures, and an echo strictly after
  the patient's event is dropped: it measures the new valve. An echo on
  the event day is kept. `meta$n_echo_after_event` counts those dropped.
  With one echo per patient (no `echo`), only the last echo is known, so
  a patient whose last echo is after the event is left out of the echo
  table and figures entirely, though an earlier echo may have preceded
  the event, and `echo_count_col` still counts every echo, those after
  the event included.

- echo_count_col:

  For one echo per patient: the column of `data` holding each patient's
  echo count, for the echo count figure. Ignored, with a warning, when
  `echo` is given, because the count is derived. A non-missing value
  must be a finite, nonnegative whole number, or it stops.

## Value

An object of class `c("hv_followup_panels", "hv_data")`:

- `$data`:

  One row per panel, in order, death panels first: `panel`, `type`
  (`"followup"` or `"event"`), `title`, `n_drawn` and `n_excluded`.

- `$meta`:

  Named list: `opyrs_col`, `origin_year`, `origin_source`,
  `study_start`, `study_end`, `first_operation`, `close_date`,
  `close_source`, `n_obs`, `n_opyrs_missing`, `n_opyrs_negative` and
  `n_potential_over` (patient-panels recording follow-up past the close
  date); only with the echo table, also `echo_by`, `n_echo_after_event`,
  `n_echo_after_death`, `n_echo_unmatched`, `n_echo_opyrs_missing`
  (echoes of patients with no `opyrs_col`) and `n_echo_negative`.

- `$tables`:

  `panels`, a named list of
  [`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
  objects; `potential`, one row per censored patient per panel and for
  echo (`panel`, `opyrs`, `recorded`, `potential`, `percent`): alive for
  a death panel, alive with no event for an event panel and, for echo,
  alive with no event under `echo_by` and alive without it. `percent` is
  `100 * recorded / potential`; patients with no potential follow-up
  (operated on or after the close date) are left out; `echo`, one row
  per patient with an echo (`id`, only with `id_col`; `opyrs`,
  `last_echo`, `n_echo`, `outcome`; a patient whose `echo_by` outcome is
  NA, because the event entry's columns are incomplete, stays with
  outcome NA); and `echo_points`, every echo kept (`opyrs`, `echo_time`,
  `outcome`). `echo` and `echo_points` are present only with the echo
  table, not with no echo input, or with `echo` and no `id_col`.

## Details

**The origin can be read from the data.** With `opdate_col` naming the
operation date, `origin_year` may be left `NULL`: each patient's date
less their `opyrs_col` lands on the origin the build counted from, and
the year of the median is used. Every patient's must land within a month
of that 1 January, the origin
[`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
assumes, or it stops and says how many do not: a cohort counted from two
origins cannot be drawn on one. When `origin_year` is given as well, it
must agree with the year the data say, or it stops: a wrong origin
slides every point along the x-axis without any other symptom.
`meta$origin_source` says which it was.

**The study window starts on 1 January of `origin_year`**, because
[`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)
draws its potential-follow-up diagonal from `origin_year` whatever
`study_start` is. It ends at the latest operation in the data.

**The close date** is `close_date` when given. When `NULL` it is
estimated as the latest operation plus follow-up in the data, rounded up
to a whole day so it is never before any follow-up: the date follow-up
is known to reach, which is not necessarily the date it was closed. With
echo input, the latest echo (its patient's operation plus the echo
interval) counts as follow-up too, except an echo strictly after the
patient's `echo_by` event. `meta$close_source` says which, so a report
can too.

Every check runs before any panel is built. Every column named anywhere
is checked at once, and the error lists all that are missing. A panel
name is also its figure's name, so a name used twice, within `panels` or
across `panels` and `events`, is an error. The origin is checked for
plausibility: operation years outside 1900 to next year are the
wrong-origin mistake, which otherwise slides every point along the
x-axis without any other symptom, and stop.

**Echoes after the event.** With `echo_by`, an echo strictly after the
patient's event is left out of the echo triangle and counts, the panels'
echo ticks and the estimated close date alike: one set of eligible
echoes drives all of them. It is counted in `meta$n_echo_after_event`.

**Echoes after death.** An echo after the patient's death cannot be
valid, so it is kept, warned about once and counted in
`meta$n_echo_after_death`, on both echo routes, with or without
`echo_by`. Without `echo_by`, a patient's death time is that of the
earliest panel whose `status` flags a death; with it, the `death` and
`death_time` of the `echo_by` entry.

**An operation before the origin**, a negative `opyrs_col`, is drawn
where it falls, to the left of where the diagonal starts, with a
warning, and counted in `meta$n_opyrs_negative`. It usually means the
build counted `opyrs_col` from a later origin than `origin_year`, and a
figure that shows the affected patients makes that a problem a reader
can see, where a refusal would hide the figure and the patients with it.
When **every** operation is before the origin, the origin is wrong for
the whole cohort and there is no window to draw, so that stops.

## See also

[`plot.hv_followup_panels()`](https://ehrlinger.github.io/hvtiPlotR/reference/plot.hv_followup_panels.md),
[`hv_followup()`](https://ehrlinger.github.io/hvtiPlotR/reference/hv_followup.md)

## Examples

``` r
dta <- sample_goodness_followup_data()
fp <- hv_followup_panels(
  dta, origin_year = 1990,
  panels = list(all = list(status = "dead", time = "iv_dead", title = "All deaths")),
  events = list(ev = list(event = "ev_event", time = "iv_event", death = "deads",
                          death_time = "iv_dead", label = "Non-fatal event"))
)
fp
#> <hv_followup_panels>
#>   Panels      : all, ev
#>   Operations  : 1990-01-02 to 2019-10-02 (origin 1990)
#>   Close date  : 2021-08-07 (estimated: the latest operation plus follow-up in the data)
#>   N obs       : 300
fp$meta$close_source
#> [1] "estimated: the latest operation plus follow-up in the data"

# Competing events in one panel, and one echo per patient on every panel
dta$ev_stroke <- !dta$ev_event & seq_len(nrow(dta)) %% 4 == 0
dta$iv_echo <- dta$iv_dead * 0.6
fp2 <- hv_followup_panels(
  dta, origin_year = 1990, echo_time_col = "iv_echo",
  panels = list(all = list(status = "dead", time = "iv_dead")),
  events = list(nonfatal = list(event = c("ev_event", "ev_stroke"),
                                time = c("iv_event", "iv_event"),
                                death = "dead", death_time = "iv_dead",
                                label = c("Reoperation", "Stroke")))
)
plot(fp2)$nonfatal
```
