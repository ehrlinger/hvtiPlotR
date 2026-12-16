# followup-panels.R
#
# A set of goodness-of-follow-up panels over one study window: one
# hv_followup() per death indicator and per non-fatal event, all sharing the
# origin, the study window and the close date. The dp-gfup template and the
# EDA-report template in hvtiRtemplates both draw through this, so a panel in
# the combined report is the same figure as the standalone job. The checks and
# the window used to live in the template, where a second template would have
# had to copy them.
#
# Design: hvtiRtemplates dev/specs/2026-09-25-eda-composite-design.md, section 4.
# ---------------------------------------------------------------------------

#' Prepare a set of goodness-of-follow-up panels
#'
#' Checks a set of death and event panels against the data, works out the
#' study window they share, and prepares one [hv_followup()] object per panel.
#' Call [plot.hv_followup_panels()] on the result for the figures.
#'
#' **The origin can be read from the data.** With `opdate_col` naming the
#' operation date, `origin_year` may be left `NULL`: each patient's date less
#' their `opyrs_col` lands on the origin the build counted from, and the year
#' of the median is used. Every patient's must land within a month of that
#' 1 January, the origin [hv_followup()] assumes, or it stops and says how many
#' do not: a cohort counted from two origins cannot be drawn on one. When
#' `origin_year` is given as well, it must agree with the year the data say,
#' or it stops: a wrong origin slides every point along the x-axis without any
#' other symptom. `meta$origin_source`
#' says which it was.
#'
#' **The study window starts on 1 January of `origin_year`**, because
#' [hv_followup()] draws its potential-follow-up diagonal from `origin_year`
#' whatever `study_start` is. It ends at the latest operation in the data.
#'
#' **The close date** is `close_date` when given. When `NULL` it is estimated
#' as the latest operation plus follow-up in the data, rounded up to a whole day so
#' it is never before any follow-up: the date follow-up is known to reach, which
#' is not necessarily the date it was closed. With echo input, the latest echo
#' (its patient's operation plus the echo interval) counts as follow-up too,
#' except an echo strictly after the patient's `echo_by` event.
#' `meta$close_source` says which, so a report can too.
#'
#' Every check runs before any panel is built. Every column named anywhere is
#' checked at once, and the error lists all that are missing. A panel name is
#' also its figure's name, so a name used twice, within `panels` or across
#' `panels` and `events`, is an error. The origin is checked for plausibility:
#' operation years outside 1900 to next year are the wrong-origin mistake,
#' which otherwise slides every point along the x-axis without any other
#' symptom, and stop.
#'
#' **Echoes after the event.** With `echo_by`, an echo strictly after the
#' patient's event is left out of the echo triangle and counts, the panels' echo
#' ticks and the estimated close date alike: one set of eligible echoes drives
#' all of them. It is counted in `meta$n_echo_after_event`.
#'
#' **Echoes after death.** An echo after the patient's death cannot be valid, so
#' it is kept, warned about once and counted in `meta$n_echo_after_death`, on
#' both echo routes, with or without `echo_by`. Without `echo_by`, a patient's
#' death time is that of the earliest panel whose `status` flags a death; with
#' it, the `death` and `death_time` of the `echo_by` entry.
#'
#' **An operation before the origin**, a negative `opyrs_col`, is drawn where
#' it falls, to the left of where the diagonal starts, with a warning, and
#' counted in `meta$n_opyrs_negative`. It usually means the build counted
#' `opyrs_col` from a later origin than `origin_year`, and a figure that shows
#' the affected patients makes that a problem a reader can see, where a refusal
#' would hide the figure and the patients with it. When **every** operation is
#' before the origin, the origin is wrong for the whole cohort and there is no
#' window to draw, so that stops.
#'
#' @param data Data frame; one row per patient.
#' @param opyrs_col Name of the years-since-origin interval to the operation.
#'   Default `"iv_opyrs"`.
#' @param origin_year The calendar year `opyrs_col` counts from, a whole
#'   number. `NULL`, the default, reads it from `opdate_col`.
#' @param panels Named list of death panels. Each entry is a list with
#'   `status`, the 1/0 death indicator, `time`, its follow-up in years, and
#'   optionally `title`.
#' @param events Named list of non-fatal event panels, possibly empty. Each
#'   entry is a list with `event` and `time`, the event's indicator and
#'   interval, `death` and `death_time`, the death it competes with, and
#'   optionally `label`. A flagged event counts only when it strictly precedes
#'   death. For competing non-fatal events in one panel, give `event`, `time`
#'   and `label` as vectors of the same length, one element per event: the
#'   earliest qualifying event sets the state, and a tie between two goes to
#'   the one listed first. Without `label`, a single event is labeled with the
#'   entry's name and competing events with their column names.
#' @param close_date `NULL` to estimate, or one date (a `Date` or a string
#'   `as.Date()` reads), on or after the last operation.
#' @param echo,echo_time_col,echo_opyrs_col The echo layer, passed to every
#'   panel's [hv_followup()]. Set `echo_time_col` alone for one echo per
#'   patient, read from `data`; add `echo`, a data frame with one row per echo,
#'   to draw every echo. See the echo-layer section of [hv_followup()].
#' @param opdate_col Name of the operation date column, a `Date` or a
#'   date-time. Optional when `origin_year` is given, where it checks it;
#'   required when `origin_year` is `NULL`, where it supplies it.
#' @param id_col Name of the patient identifier, the same column in `data` and
#'   in `echo`; it must hold one row per patient in `data`. Needed with `echo`
#'   for the echo follow-up: it matches each echo to its patient. With `echo`,
#'   the operation interval is read from `data` by `id_col` when `echo` does
#'   not carry it. Without `id_col`, `echo` draws its ticks as before and
#'   nothing else.
#' @param echo_by `NULL`, or the name of one `events` entry. Each patient's
#'   outcome under that entry (no event, the event's label, or death, by the
#'   entry's own rules) colors the echo figures, and an echo strictly after the
#'   patient's event is dropped: it measures the new valve. An echo on the
#'   event day is kept. `meta$n_echo_after_event` counts those dropped. With
#'   one echo per patient (no `echo`), only the last echo is known, so a patient
#'   whose last echo is after the event is left out of the echo table and
#'   figures entirely, though an earlier echo may have preceded the event, and
#'   `echo_count_col` still counts every echo, those after the event included.
#' @param echo_count_col For one echo per patient: the column of `data` holding
#'   each patient's echo count, for the echo count figure. Ignored, with a
#'   warning, when `echo` is given, because the count is derived. A non-missing
#'   value must be a finite, nonnegative whole number, or it stops.
#'
#' @return An object of class `c("hv_followup_panels", "hv_data")`:
#' \describe{
#'   \item{`$data`}{One row per panel, in order, death panels first:
#'     `panel`, `type` (`"followup"` or `"event"`), `title`, `n_drawn` and
#'     `n_excluded`.}
#'   \item{`$meta`}{Named list: `opyrs_col`, `origin_year`, `origin_source`, `study_start`,
#'     `study_end`, `first_operation`, `close_date`, `close_source`,
#'     `n_obs`, `n_opyrs_missing`, `n_opyrs_negative` and `n_potential_over` (patient-panels
#'     recording follow-up past the close date); only with the echo table,
#'     also `echo_by`, `n_echo_after_event`, `n_echo_after_death`,
#'     `n_echo_unmatched`, `n_echo_opyrs_missing` (echoes of patients with no
#'     `opyrs_col`) and `n_echo_negative`.}
#'   \item{`$tables`}{`panels`, a named list of [hv_followup()] objects;
#'     `potential`, one row per censored patient per panel and for echo (`panel`, `opyrs`,
#'     `recorded`, `potential`, `percent`): alive for a death panel, alive with no event for
#'     an event panel and, for echo, alive with no event under `echo_by` and alive without it.
#'     `percent` is `100 * recorded / potential`;
#'     patients with no potential follow-up (operated on or after the close date) are left out;
#'     `echo`, one row per patient with an echo (`id`, only with `id_col`; `opyrs`, `last_echo`,
#'     `n_echo`, `outcome`; a patient whose `echo_by` outcome is NA, because the event entry's columns
#'     are incomplete, stays with outcome NA); and `echo_points`, every echo kept (`opyrs`,
#'     `echo_time`, `outcome`). `echo` and `echo_points` are present only with
#'     the echo table, not with no echo input, or with `echo` and no `id_col`.}
#' }
#'
#' @seealso [plot.hv_followup_panels()], [hv_followup()]
#'
#' @examples
#' dta <- sample_goodness_followup_data()
#' fp <- hv_followup_panels(
#'   dta, origin_year = 1990,
#'   panels = list(all = list(status = "dead", time = "iv_dead", title = "All deaths")),
#'   events = list(ev = list(event = "ev_event", time = "iv_event", death = "deads",
#'                           death_time = "iv_dead", label = "Non-fatal event"))
#' )
#' fp
#' fp$meta$close_source
#'
#' # Competing events in one panel, and one echo per patient on every panel
#' dta$ev_stroke <- !dta$ev_event & seq_len(nrow(dta)) %% 4 == 0
#' dta$iv_echo <- dta$iv_dead * 0.6
#' fp2 <- hv_followup_panels(
#'   dta, origin_year = 1990, echo_time_col = "iv_echo",
#'   panels = list(all = list(status = "dead", time = "iv_dead")),
#'   events = list(nonfatal = list(event = c("ev_event", "ev_stroke"),
#'                                 time = c("iv_event", "iv_event"),
#'                                 death = "dead", death_time = "iv_dead",
#'                                 label = c("Reoperation", "Stroke")))
#' )
#' plot(fp2)$nonfatal
#' @export
hv_followup_panels <- function(data,
                               opyrs_col   = "iv_opyrs",
                               origin_year = NULL,
                               panels,
                               events      = list(),
                               close_date  = NULL,
                               echo        = NULL,
                               echo_time_col  = NULL,
                               echo_opyrs_col = NULL,
                               opdate_col     = NULL,
                               id_col         = NULL,
                               echo_by        = NULL,
                               echo_count_col = NULL) {
  .check_df(data)
  is_name <- function(x) is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)
  if (!is_name(opyrs_col)) stop("`opyrs_col` must name one column.", call. = FALSE)
  if (!is.null(origin_year) && (!is.numeric(origin_year) || length(origin_year) != 1L ||
                                   is.na(origin_year) || origin_year != round(origin_year))) {
    stop("`origin_year` must be NULL or one whole calendar year.", call. = FALSE)
  }
  if (!is.null(opdate_col) && !is_name(opdate_col)) stop("`opdate_col` must name one column.", call. = FALSE)
  if (is.null(origin_year) && is.null(opdate_col)) {
    stop("Give `origin_year`, or `opdate_col` to read it from the operation dates.", call. = FALSE)
  }
  if (!is.list(panels) || !length(panels) || is.null(names(panels)) || any(!nzchar(names(panels)))) {
    stop("`panels` must be a named list with at least one entry.", call. = FALSE)
  }
  if (!is.list(events) || (length(events) && (is.null(names(events)) || any(!nzchar(names(events)))))) {
    stop("`events` must be a named list, or list() for none.", call. = FALSE)
  }
  # Each name is also a figure's name, so a name used twice, within a list or
  # across both, would overwrite the first figure without a word.
  all_names <- c(names(panels), names(events))
  dup <- unique(all_names[duplicated(all_names)])
  if (length(dup)) {
    stop("`panels` and `events` names must be distinct across both lists: ",
         paste(dup, collapse = ", "), " is used twice.", call. = FALSE)
  }
  # An entry must be a list before its fields are read: `NULL[c("event", ...)]`
  # is NULL, and all() of nothing is TRUE, so a NULL entry would pass a field
  # check and fail later inside hv_followup().
  is_text <- function(x) is.null(x) || is_name(x)
  for (nm in names(panels)) {
    p <- panels[[nm]]
    if (!is.list(p) || !is_name(p$status) || !is_name(p$time)) {
      stop("`panels` entry `", nm, "` needs one `status` and one `time` column.", call. = FALSE)
    }
    if (!is_text(p$title)) stop("`panels` entry `", nm, "`: `title` must be one non-empty string.", call. = FALSE)
  }
  # A vector of names, each a non-empty string: one per competing event.
  is_names <- function(x) is.character(x) && length(x) >= 1L && !anyNA(x) && all(nzchar(x))
  for (nm in names(events)) {
    e <- events[[nm]]
    if (!is.list(e) || !is_names(e$event) || !is_names(e$time) || !is_name(e$death) ||
          !is_name(e$death_time)) {
      stop("`events` entry `", nm, "` needs one `event` and `time` column per competing event, ",
           "and one `death` and `death_time` column.", call. = FALSE)
    }
    if (length(e$time) != length(e$event) || (!is.null(e$label) && length(e$label) != length(e$event))) {
      stop("`events` entry `", nm, "`: `event`, `time` and `label` must be the same length, ",
           "one per competing event.", call. = FALSE)
    }
    # The labels sit between "No event" and "Death" in the state levels, so
    # they must not repeat either, or each other.
    if (!is.null(e$label) && (!is_names(e$label) || any(e$label %in% c("No event", "Death")))) {
      stop("`events` entry `", nm, "`: each `label` must be a non-empty string other than ",
           "\"No event\" and \"Death\".", call. = FALSE)
    }
    if (anyDuplicated(e$label)) {
      stop("`events` entry `", nm, "`: `label` values must be distinct.", call. = FALSE)
    }
  }

  has_echo <- !is.null(echo_time_col)
  long_echo <- has_echo && !is.null(echo)
  if (!is.null(id_col) && !is_name(id_col)) stop("`id_col` must name one column.", call. = FALSE)
  if (!is.null(echo_count_col) && !is_name(echo_count_col)) {
    stop("`echo_count_col` must name one column.", call. = FALSE)
  }
  if (!is.null(echo_by)) {
    if (!has_echo) {
      stop("`echo_by` needs echo input: set `echo_time_col`, and `echo` for one row per echo.", call. = FALSE)
    }
    if (!is_name(echo_by) || !echo_by %in% names(events)) {
      stop("`echo_by` must name one `events` entry: ", paste(names(events), collapse = ", "), ".", call. = FALSE)
    }
    if (long_echo && is.null(id_col)) {
      stop("`echo_by` with `echo` needs `id_col`, the patient identifier in both, to match each echo to its ",
           "patient's event.", call. = FALSE)
    }
  }
  if (long_echo && !is.null(echo_count_col)) {
    warning("`echo_count_col` is ignored with `echo`: the count is derived from the echoes.", call. = FALSE)
    echo_count_col <- NULL
  }
  echo_table_wanted <- has_echo && (!long_echo || !is.null(id_col))
  if (echo_table_wanted) {
    taken <- intersect(c(names(panels), names(events)), c("echo", "echo_count", "echo_count_by"))
    if (length(taken)) {
      stop(paste(taken, collapse = ", "), " is a name the echo figures use; rename the panel or event.", call. = FALSE)
    }
  }

  # Every column named anywhere, checked at once, so three misspellings are
  # reported in one error rather than three.
  status_cols <- unique(c(vapply(panels, `[[`, "", "status"),
                          unlist(lapply(events, `[`, c("event", "death")), use.names = FALSE)))
  time_cols <- unique(c(vapply(panels, `[[`, "", "time"),
                        unlist(lapply(events, `[`, c("time", "death_time")), use.names = FALSE)))
  echo_data_col <- if (has_echo && !long_echo) echo_time_col
  unknown <- setdiff(c(opyrs_col, opdate_col, id_col, echo_count_col, echo_data_col, status_cols, time_cols),
                     names(data))
  if (length(unknown)) {
    stop("Column(s) not in the data: ", paste(unknown, collapse = ", "), ".", call. = FALSE)
  }
  if (long_echo && !is.null(id_col) && !id_col %in% names(echo)) {
    stop("`id_col` (", id_col, ") is not a column of `echo`.", call. = FALSE)
  }
  # The per-patient echo interval is read from `data`, so it is an interval column too.
  not_numeric <- Filter(function(v) v %in% names(data) && !is.numeric(data[[v]]),
                        c(opyrs_col, time_cols, echo_data_col, echo_count_col))
  if (length(not_numeric)) {
    stop("Interval column(s) must be numeric years: ", paste(not_numeric, collapse = ", "), ".",
         call. = FALSE)
  }
  if (!is.null(echo_count_col)) {
    n <- data[[echo_count_col]]
    n <- n[!is.na(n)]
    if (any(!is.finite(n) | n < 0 | n != round(n))) {
      stop("`echo_count_col` (", echo_count_col, ") must hold finite, nonnegative whole numbers; ",
           "a count like 1.9 or -2 is not an echo count.", call. = FALSE)
    }
  }
  if (long_echo) {
    if (!echo_time_col %in% names(echo) || !is.numeric(echo[[echo_time_col]])) {
      stop("`echo_time_col` (", echo_time_col, ") must be a numeric column of `echo`.", call. = FALSE)
    }
    # One row per patient, or an echo's patient is ambiguous and match() quietly takes the first.
    if (echo_table_wanted && anyDuplicated(data[[id_col]][!is.na(data[[id_col]])])) {
      stop("`", id_col, "` must hold one row per patient in `data`: it has duplicated values, so an echo cannot ",
           "be matched to one patient.", call. = FALSE)
    }
    # The panels place each echo by the operation interval, which `echo` may not carry.
    eo <- if (is.null(echo_opyrs_col)) opyrs_col else echo_opyrs_col
    if (!is.null(echo_opyrs_col) && !echo_opyrs_col %in% names(echo)) {
      stop("`echo_opyrs_col` (", echo_opyrs_col, ") is not a column of `echo`.", call. = FALSE)
    }
    if (is.null(id_col) && !eo %in% names(echo)) {
      stop("`echo` has no operation interval column `", eo, "`: add it, or give `id_col` to read it from `data`.",
           call. = FALSE)
    }
  }
  not_binary <- Filter(function(v) {
    x <- data[[v]]
    (!is.numeric(x) && !is.logical(x)) || any(!is.na(x) & !x %in% c(0, 1))
  }, status_cols)
  if (length(not_binary)) {
    stop("Indicator column(s) must be 1/0 or logical: ", paste(not_binary, collapse = ", "), ".",
         call. = FALSE)
  }

  opyrs <- data[[opyrs_col]]
  if (all(is.na(opyrs))) stop("`", opyrs_col, "` is missing for every patient.", call. = FALSE)
  origin_source <- "set in origin_year"
  if (!is.null(opdate_col)) {
    derived <- .followup_origin_year(data[[opdate_col]], opyrs, opdate_col, opyrs_col)
    if (is.null(origin_year)) {
      origin_year <- derived
      origin_source <- paste0("read from `", opdate_col, "` less `", opyrs_col, "`")
    } else if (origin_year != derived) {
      stop("origin_year = ", origin_year, ", but `", opdate_col, "` less `", opyrs_col, "` puts the ",
           "origin in ", derived, ". Check `origin_year`, or leave it NULL to use ", derived, ".",
           call. = FALSE)
    } else {
      origin_source <- paste0("set in origin_year, agreeing with `", opdate_col, "`")
    }
  }
  # A plausible window, not a precise one: it catches the wrong-origin mistake,
  # which lands decades out. It is checked on the operation years themselves, so
  # an operation before the origin still has to fall after 1900.
  this_year <- as.integer(format(Sys.Date(), "%Y"))
  op_year <- origin_year + opyrs
  if (origin_year < 1900 || any(op_year < 1900 | op_year > this_year + 1, na.rm = TRUE)) {
    stop("Operations fall outside 1900 to ", this_year + 1, " (", floor(min(op_year, na.rm = TRUE)),
         " to ", floor(max(op_year, na.rm = TRUE)), "). Check `origin_year`.", call. = FALSE)
  }
  # An operation before the origin is drawn, not refused: the figure is how a
  # reader finds it. hvtiRtemplates#240 records the request, from the
  # 2026-10-05 walkthrough, where a build counting from the cohort's start year
  # blocked the follow-up figure for the whole study.
  n_negative <- sum(opyrs < 0, na.rm = TRUE)
  # Every operation before the origin is not a stray patient but an origin that
  # is wrong for the whole cohort, and it leaves no window: the last operation
  # would precede the window's start. Raised in review on #201.
  if (n_negative == sum(!is.na(opyrs))) {
    stop("Every operation is before origin_year = ", origin_year, " (", floor(min(op_year, na.rm = TRUE)),
         " to ", floor(max(op_year, na.rm = TRUE)), "). Check `origin_year`.", call. = FALSE)
  }
  if (n_negative) {
    warning(n_negative, " patient(s) have a negative `", opyrs_col, "`, an operation before ",
            "origin_year = ", origin_year, ". They are drawn where they fall, left of the diagonal; ",
            "check the origin the data build used.", call. = FALSE)
  }

  year_days <- 365.2425
  study_start <- as.Date(paste0(origin_year, "-01-01"))
  study_end <- study_start + round(max(opyrs, na.rm = TRUE) * year_days)
  # Under echo_by one eligible set of echoes drives the close estimate, the panel ticks and the echo
  # table: an echo strictly after the patient's event measures the new valve and is left out of all
  # three. The echo table still gets every echo and counts the ones it drops.
  outcome_by <- NULL
  echo_f <- echo
  data_f <- data
  echo_col_panels <- echo_time_col
  if (has_echo && !is.null(echo_by)) {
    e <- events[[echo_by]]
    label <- if (!is.null(e$label)) e$label else if (length(e$event) == 1L) echo_by else e$event
    outcome_by <- .followup_outcome(data, e, label)
    outcome_by$death_time <- ifelse(as.logical(data[[e$death]]), as.numeric(data[[e$death_time]]), NA_real_)
    if (long_echo) {
      m <- match(echo[[id_col]], data[[id_col]], incomparables = NA)
      after <- !is.na(echo[[echo_time_col]]) & !is.na(outcome_by$event_time[m]) &
        echo[[echo_time_col]] > outcome_by$event_time[m]
      echo_f <- echo[!is.na(m) & !is.na(data[[opyrs_col]][m]) & !after, , drop = FALSE]
    } else {
      after <- !is.na(data[[echo_time_col]]) & !is.na(outcome_by$event_time) &
        data[[echo_time_col]] > outcome_by$event_time
      # A separate column read only by the echo ticks: echo_time_col may also be a panel's time column,
      # which the panels must keep whole.
      echo_col_panels <- ".followup_echo_drawn"
      data_f[[echo_col_panels]] <- as.numeric(data[[echo_time_col]])
      data_f[[echo_col_panels]][after] <- NA_real_
    }
  }
  if (is.null(close_date)) {
    reach <- max(vapply(time_cols, function(v) max(opyrs + data[[v]], na.rm = TRUE), numeric(1L)))
    # Echoes extend the reach: an echo is follow-up too. Only those with a place on the x-axis count.
    if (has_echo) {
      echo_reach <- if (!long_echo) {
        opyrs + data_f[[echo_col_panels]]
      } else if (!is.null(id_col)) {
        # The table and potential place an echo by `data`'s interval, the panel ticks by `echo`'s own when
        # it carries one: the close date must not precede either.
        m <- match(echo_f[[id_col]], data[[id_col]], incomparables = NA)
        r <- data[[opyrs_col]][m] + echo_f[[echo_time_col]]
        if (eo %in% names(echo_f)) r <- c(r, echo_f[[eo]] + echo_f[[echo_time_col]])
        r
      } else {
        echo_f[[eo]] + echo_f[[echo_time_col]]
      }
      if (any(!is.na(echo_reach))) reach <- max(reach, echo_reach, na.rm = TRUE)
    }
    close <- max(study_end, study_start + ceiling(reach * year_days))
    close_source <- "estimated: the latest operation plus follow-up in the data"
  } else {
    close <- tryCatch(as.Date(close_date), error = function(e) as.Date(NA))
    if (length(close) != 1L || is.na(close)) {
      stop("`close_date` must be NULL or one date, as.Date(\"YYYY-MM-DD\").", call. = FALSE)
    }
    if (close < study_end) {
      stop("`close_date` (", close, ") is before the last operation (", study_end, ").", call. = FALSE)
    }
    close_source <- "set in close_date"
  }

  # An echo frame without the operation interval takes each patient's from `data`. Echoes that match
  # no patient, or a patient with no interval, have no place on the panels and are left out of them;
  # the echo table still sees every echo and is where they are counted.
  echo_panels <- echo_f
  if (long_echo && !is.null(id_col) && !eo %in% names(echo_f)) {
    m <- match(echo_f[[id_col]], data[[id_col]], incomparables = NA)
    echo_panels[[opyrs_col]] <- data[[opyrs_col]][m]
    echo_panels <- echo_panels[!is.na(echo_panels[[opyrs_col]]), , drop = FALSE]
  }

  common <- list(data = data_f, iv_opyrs_col = opyrs_col, origin_year = origin_year,
                 study_start = study_start, study_end = study_end,
                 close_date = close, tolower_names = FALSE,
                 echo = echo_panels, echo_time_col = echo_col_panels, echo_opyrs_col = echo_opyrs_col)
  built <- list()
  rows <- list()
  for (nm in names(panels)) {
    p <- panels[[nm]]
    gf <- do.call(hv_followup, c(common, list(death_col = p$status, death_time_col = p$time,
                                              death_levels = c("Alive", "Dead"))))
    built[[nm]] <- gf
    rows[[nm]] <- data.frame(panel = nm, type = "followup", title = if (is.null(p$title)) nm else p$title,
                             n_drawn = gf$meta$n_patients, n_excluded = gf$meta$n_excluded)
  }
  for (nm in names(events)) {
    e <- events[[nm]]
    label <- if (!is.null(e$label)) e$label else if (length(e$event) == 1L) nm else e$event
    gf <- do.call(hv_followup, c(common, list(death_col = e$death, death_time_col = e$death_time,
                                              event_cols = e$event, event_time_cols = e$time,
                                              event_levels = c("No event", label, "Death"))))
    built[[nm]] <- gf
    rows[[nm]] <- data.frame(panel = nm, type = "event", title = paste(label, collapse = ", "),
                             n_drawn = gf$meta$n_event_patients, n_excluded = gf$meta$n_event_excluded)
  }
  # The panels drew from an internal copy of the echo column; their meta names the caller's.
  if (!identical(echo_col_panels, echo_time_col)) {
    for (nm in names(built)) built[[nm]]$meta$echo_time_col <- echo_time_col
  }
  echo_out <- NULL
  if (echo_table_wanted) {
    # Without echo_by a patient's death time is the earliest panel that flags a death: panels are death panels.
    panel_death <- lapply(panels, function(p) {
      ifelse(as.logical(data[[p$status]]) %in% TRUE, as.numeric(data[[p$time]]), NA_real_)
    })
    outcome <- data.frame(outcome = rep("All", nrow(data)), event_time = NA_real_,
                          death_time = do.call(pmin, c(unname(panel_death), na.rm = TRUE)))
    if (!is.null(outcome_by)) outcome <- outcome_by
    echo_out <- .followup_echo_table(data, id_col, opyrs_col, echo, echo_time_col, echo_count_col, outcome)
    if (echo_out$n_unmatched + echo_out$n_opyrs_missing > 0L) {
      warning(echo_out$n_unmatched, " echo(es) match no patient in `data` and ", echo_out$n_opyrs_missing,
              " belong to patients with no `", opyrs_col, "`; they are left out of the echo table and echo figures ",
              "and counted in meta.",
              if (echo_out$n_unmatched > 0L) {
                " The id columns may differ in type or format (e.g. numeric vs character)."
              }, call. = FALSE)
    }
  }
  # Without echo_by, echo potential counts the living: no panel's status flags a death, and at least
  # one panel's status is known. A cause-specific panel alone would count other-cause deaths as alive.
  dead <- Reduce(`|`, lapply(panels, function(p) as.logical(data[[p$status]]) %in% TRUE))
  known <- Reduce(`|`, lapply(panels, function(p) !is.na(data[[p$status]])))
  echo_alive <- if (!is.null(echo_out)) (!dead & known)[echo_out$rows]
  potential <- .followup_potential(data, opyrs_col, study_start, close, panels, events, echo_out$table, echo_alive)
  if (potential$n_over > 0L) {
    warning(potential$n_over, " patient-panel(s) record follow-up past the close date (over 100% of potential); ",
            "they are drawn where they fall and counted in meta$n_potential_over.", call. = FALSE)
  }
  summary <- do.call(rbind, unname(rows))
  rownames(summary) <- NULL

  meta <- list(
      opyrs_col       = opyrs_col,
      origin_year     = origin_year,
      origin_source   = origin_source,
      study_start     = study_start,
      study_end       = study_end,
      first_operation = study_start + round(min(opyrs, na.rm = TRUE) * year_days),
      close_date      = close,
      close_source    = close_source,
      n_obs           = nrow(data),
      n_opyrs_missing = sum(is.na(opyrs)),
      n_opyrs_negative = n_negative,
      n_potential_over = potential$n_over
  )
  tables <- list(panels = built, potential = potential$table)
  if (!is.null(echo_out)) {
    meta <- c(meta, list(echo_by = echo_by, n_echo_after_event = echo_out$n_after_event,
                         n_echo_after_death = echo_out$n_after_death, n_echo_unmatched = echo_out$n_unmatched,
                         n_echo_opyrs_missing = echo_out$n_opyrs_missing,
                         n_echo_negative = echo_out$n_negative))
    tables <- c(tables, list(echo = echo_out$table, echo_points = echo_out$points))
  }
  new_hv_data(data = summary, meta = meta, tables = tables, subclass = "hv_followup_panels")
}


# The origin year the build counted `opyrs` from: each patient's operation
# date less their interval, in years. The median picks the year, and then
# EVERY patient's origin must sit within a month of its 1 January, the origin
# hv_followup() draws from. Checking the median alone passed a cohort built
# from two extracts, two patients counted from 1990 and one from 2000: the
# third was drawn ten years out with no warning (review of #265). A patient
# outside the month is an origin no single origin_year describes, so it stops
# and says how many and which origins, rather than drawing them shifted.
.followup_origin_year <- function(dates, opyrs, opdate_col, opyrs_col) {
  if (!inherits(dates, c("Date", "POSIXt"))) {
    stop("`", opdate_col, "` must be a Date or date-time column.", call. = FALSE)
  }
  ok <- !is.na(dates) & !is.na(opyrs)
  if (!any(ok)) {
    stop("No patient has both `", opdate_col, "` and `", opyrs_col, "`.", call. = FALSE)
  }
  origin <- as.Date(dates[ok]) - opyrs[ok] * 365.2425
  mid <- stats::median(as.numeric(origin))
  at <- as.Date(mid, origin = "1970-01-01")
  year <- as.integer(format(at, "%Y"))
  jan1 <- as.numeric(as.Date(paste0(c(year, year + 1L), "-01-01")))
  off <- mid - jan1
  if (abs(off[2]) < abs(off[1])) year <- year + 1L
  if (min(abs(off)) > 31) {
    stop("`", opdate_col, "` less `", opyrs_col, "` puts the origin at ", format(at),
         ", not a 1 January. Give `origin_year`, and check the origin the data build used.",
         call. = FALSE)
  }
  stray <- abs(as.numeric(origin - as.Date(paste0(year, "-01-01")))) > 31
  if (any(stray)) {
    stop(sum(stray), " of ", length(origin), " patient(s) have `", opdate_col, "` less `", opyrs_col,
         "` away from ", year, "-01-01, at ", paste(sort(unique(format(origin[stray], "%Y-%m"))), collapse = ", "),
         ". One origin_year cannot draw them all; check the origin the data build used for `", opyrs_col, "`.",
         call. = FALSE)
  }
  year
}


#' Print an hv_followup_panels object
#'
#' @param x   An `hv_followup_panels` object from [hv_followup_panels()].
#' @param ... Ignored.
#' @return `x`, invisibly.
#' @export
print.hv_followup_panels <- function(x, ...) {
  m <- x$meta
  cat("<hv_followup_panels>\n")
  cat(sprintf("  Panels      : %s\n", paste(x$data$panel, collapse = ", ")))
  cat(sprintf("  Operations  : %s to %s (origin %d)\n", format(m$first_operation), format(m$study_end),
              as.integer(m$origin_year)))
  cat(sprintf("  Close date  : %s (%s)\n", format(m$close_date), m$close_source))
  cat(sprintf("  N obs       : %d\n", m$n_obs))
  invisible(x)
}


#' Plot an hv_followup_panels object
#'
#' Draws one bare goodness-of-follow-up figure per panel, through
#' [plot.hv_followup()]. Colors, shapes, labels and themes are left to the
#' caller, as everywhere in this package; the state levels are `"Alive"` and
#' `"Dead"` for a death panel, and `"No event"`, the event's label (or labels,
#' for competing events) and `"Death"` for an event panel.
#'
#' @param x An `hv_followup_panels` object.
#' @param alpha Point transparency. Default `0.5`, which keeps a dense cohort
#'   readable as a distribution.
#' @param potential `TRUE` adds one percentage-of-potential-follow-up figure
#'   per panel, and one for echo, named `potential_<panel>` and
#'   `potential_echo` (alive with no event under `echo_by`, alive without it); y is shown from 0 to
#'   100, or to the largest value when one is over 100, which is kept
#'   in the data. Default `FALSE`.
#' @param echo_count Whether to draw the echo count figure. `NULL` (default)
#'   draws it when a count exists; `TRUE` requires one and stops without it;
#'   `FALSE` skips it.
#' @param ... Passed to [plot.hv_followup()], for example `diagonal_color`. The echo
#'   figure's diagonal reads `diagonal_color`, `diagonal_linetype` and
#'   `diagonal_linewidth` too.
#'
#' @details The echo figures (`echo`, `echo_count`, `echo_count_by`) come only when the
#' echo table is built: not for a long `echo` without `id_col`. `echo_count_by`
#' needs `echo_by`. A panel with no censored patients with potential
#' follow-up gets no `potential_<panel>` figure.
#'
#' @return A named list of bare `ggplot` objects: one per panel, in the order
#'   of `x$data`; then, with echo input, `echo`, `echo_count` and
#'   `echo_count_by`; then, with `potential = TRUE`, `potential_<panel>` and
#'   `potential_echo`. With `echo_by`, the echo triangle maps color to
#'   `outcome`: `"No event"`, the event's label or labels, and `"Death"`. It
#'   maps shape to `outcome` too when there are at most six outcomes, the
#'   size of ggplot2's default shape palette, and color alone when there are more.
#'
#' @seealso [hv_followup_panels()], [plot.hv_followup()]
#'
#' @examples
#' dta <- sample_goodness_followup_data()
#' fp <- hv_followup_panels(dta, origin_year = 1990,
#'                          panels = list(all = list(status = "dead", time = "iv_dead")))
#' plots <- plot(fp)
#' plots$all +
#'   ggplot2::scale_color_manual(values = c(Alive = "#377EB8", Dead = "#E41A1C")) +
#'   ggplot2::labs(x = "Year of operation", y = "Follow-up (years)")
#' @export
plot.hv_followup_panels <- function(x, alpha = 0.5, potential = FALSE, echo_count = NULL, ...) {
  .check_alpha(alpha)
  types <- stats::setNames(x$data$type, x$data$panel)
  out <- lapply(stats::setNames(names(types), names(types)), function(nm) {
    plot(x$tables$panels[[nm]], type = types[[nm]], alpha = alpha, ...)
  })
  no_count <- paste0("The echo count figure needs `echo` with one row per echo, or `echo_count_col` naming ",
                     "each patient's count.")
  et <- x$tables$echo
  by <- !is.null(x$meta$echo_by)
  if (!is.null(et)) {
    et$operation_year <- x$meta$origin_year + et$opyrs
    diag <- x$tables$panels[[1L]]$tables$diagonal
    dots <- list(...)
    dg <- function(arg, default) if (is.null(dots[[arg]])) default else dots[[arg]]
    # ggplot2's default shape palette has six shapes: past that a point would have none, and ggsave drops it.
    n_levels <- length(unique(et$outcome[!is.na(et$outcome)]))
    pt_aes <- if (!by) {
      ggplot2::aes()
    } else if (n_levels <= 6L) {
      ggplot2::aes(color = .data[["outcome"]], shape = .data[["outcome"]])
    } else {
      ggplot2::aes(color = .data[["outcome"]])
    }
    out$echo <- ggplot2::ggplot(et, ggplot2::aes(.data[["operation_year"]], .data[["last_echo"]])) +
      ggplot2::geom_point(pt_aes, alpha = alpha) +
      ggplot2::geom_line(data = diag, ggplot2::aes(.data[["operation_year"]], .data[["follow_up"]]),
                         inherit.aes = FALSE, linetype = dg("diagonal_linetype", "dashed"),
                         color = dg("diagonal_color", "orange"), linewidth = dg("diagonal_linewidth", 0.6))
    has_count <- any(!is.na(et$n_echo))
    if (isTRUE(echo_count) && !has_count) stop(no_count, call. = FALSE)
    if (!isFALSE(echo_count) && has_count) {
      cnt <- et[!is.na(et$n_echo), , drop = FALSE]
      out$echo_count <- ggplot2::ggplot(cnt, ggplot2::aes(.data[["operation_year"]], .data[["n_echo"]])) +
        ggplot2::geom_point(alpha = alpha)
      if (by) {
        out$echo_count_by <- ggplot2::ggplot(cnt, ggplot2::aes(.data[["operation_year"]], .data[["n_echo"]])) +
          ggplot2::geom_point(ggplot2::aes(color = .data[["outcome"]]), alpha = alpha) +
          ggplot2::facet_wrap(~outcome)
      }
    }
  } else if (isTRUE(echo_count)) {
    stop(no_count, call. = FALSE)
  }
  if (isTRUE(potential)) {
    clash <- grep("^potential_", names(types), value = TRUE)
    if (length(clash)) {
      stop("Panel name(s) ", paste(clash, collapse = ", "), " collide with the potential figures' names; ",
           "rename the panel.", call. = FALSE)
    }
    pt <- x$tables$potential
    pt$operation_year <- x$meta$origin_year + pt$opyrs
    for (nm in unique(pt$panel)) {
      one <- pt[pt$panel == nm, , drop = FALSE]
      out[[paste0("potential_", nm)]] <-
        ggplot2::ggplot(one,
                        ggplot2::aes(.data[["operation_year"]], .data[["percent"]])) +
        ggplot2::geom_point(alpha = alpha) +
        ggplot2::coord_cartesian(ylim = c(0, max(100, one$percent, na.rm = TRUE)))
    }
  }
  out
}
