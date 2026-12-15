# followup-echo.R
#
# Echo follow-up for hv_followup_panels(): each patient's outcome under one
# `events` entry, the per-patient echo table, and the percentage of potential
# follow-up. Internal; hv_followup_panels() checks its arguments before any of
# these run.
#
# Design: hvtiRtemplates dev/specs/2026-12-15-dc-gfup-echo-followup-design.md.
# ---------------------------------------------------------------------------

# Each patient's state under one `events` entry, by the panels' own rules:
# gf_build_event_frame() is what draws the event panel, so the echo figures
# and that panel cannot disagree about who had the event. A patient missing
# any column the entry names has no outcome (NA), as they have no point on the
# event panel.
.followup_outcome <- function(data, entry, label) {
  cols <- unique(c(entry$event, entry$time, entry$death, entry$death_time))
  ok <- stats::complete.cases(data[, cols, drop = FALSE])
  outcome <- rep(NA_character_, nrow(data))
  event_time <- rep(NA_real_, nrow(data))
  if (any(ok)) {
    # iv_col is a placeholder: only `state` and `follow_up` are read from the frame.
    fr <- gf_build_event_frame(data[ok, , drop = FALSE], iv_col = entry$time[1L],
                               follow_cols = entry$time,
                               event_cols = entry$event, death_col = entry$death,
                               death_time_col = entry$death_time, levels = c("No event", label, "Death"),
                               origin_year = 0, segment_drop = 0)
    state <- as.character(fr$state)
    outcome[ok] <- state
    event_time[ok] <- ifelse(state %in% label, fr$follow_up, NA_real_)
  }
  data.frame(outcome = outcome, event_time = event_time)
}

# One row per patient with an echo, and every echo kept. The long route
# (`echo` a data frame) matches echoes to patients by `id_col`, drops an echo
# strictly after the patient's `echo_by` event (it measures the new valve; an
# echo on the event day is the last look at the old one), and derives the last
# echo and the count. The per-patient route reads both from `data`. An echo
# after death cannot exist in valid data, so it is kept and warned about rather
# than hidden; a negative interval is drawn where it falls, as an operation
# before the origin is.
.followup_echo_table <- function(data, id_col, opyrs_col, echo, echo_time_col, echo_count_col, outcome) {
  if (is.null(outcome)) {
    outcome <- data.frame(outcome = rep("All", nrow(data)), event_time = NA_real_, death_time = NA_real_)
  }
  n_after_event <- n_after_death <- n_unmatched <- n_opyrs_missing <- 0L
  rows <- integer()
  if (is.null(echo)) {
    has <- !is.na(data[[echo_time_col]]) & !is.na(data[[opyrs_col]])
    last <- as.numeric(data[[echo_time_col]])
    n_all <- if (is.null(echo_count_col)) rep(NA_integer_, nrow(data)) else as.integer(data[[echo_count_col]])
    # As on the long route, a last echo strictly after the event is dropped and counted.
    n_opyrs_missing <- sum(!is.na(data[[echo_time_col]]) & is.na(data[[opyrs_col]]))
    after <- has & !is.na(outcome$event_time) & last > outcome$event_time
    n_after_event <- sum(after)
    has <- has & !after
    if (!is.null(outcome$death_time)) {
      n_after_death <- sum(has & !is.na(outcome$death_time) & last > outcome$death_time)
    }
    table <- data.frame(opyrs = data[[opyrs_col]][has], last_echo = last[has],
                        n_echo = n_all[has], outcome = outcome$outcome[has])
    rows <- which(has)
    if (!is.null(id_col)) table <- cbind(id = data[[id_col]][has], table)
    points <- data.frame(opyrs = table$opyrs, echo_time = table$last_echo, outcome = table$outcome)
  } else {
    echo <- echo[!is.na(echo[[echo_time_col]]), , drop = FALSE]
    row <- match(echo[[id_col]], data[[id_col]], incomparables = NA)
    n_unmatched <- sum(is.na(row))
    t <- as.numeric(echo[[echo_time_col]])[!is.na(row)]
    row <- row[!is.na(row)]
    # A patient with no operation interval has no place on the x-axis, as on the panels.
    keep <- !is.na(data[[opyrs_col]][row])
    n_opyrs_missing <- sum(!keep)
    t <- t[keep]
    row <- row[keep]
    after <- !is.na(outcome$event_time[row]) & t > outcome$event_time[row]
    n_after_event <- sum(after)
    t <- t[!after]
    row <- row[!after]
    n_after_death <- sum(!is.na(outcome$death_time[row]) & t > outcome$death_time[row])
    points <- data.frame(opyrs = data[[opyrs_col]][row], echo_time = t, outcome = outcome$outcome[row])
    ids <- sort(unique(row))
    rows <- ids
    table <- data.frame(id = data[[id_col]][ids], opyrs = data[[opyrs_col]][ids],
                        last_echo = vapply(ids, function(r) max(t[row == r]), numeric(1L)),
                        n_echo = vapply(ids, function(r) sum(row == r), integer(1L)),
                        outcome = outcome$outcome[ids])
  }
  n_negative <- sum(points$echo_time < 0, na.rm = TRUE)
  if (n_after_death > 0L) {
    warning(n_after_death, " echo(es) fall after the patient's death; they are drawn, and counted in ",
            "meta$n_echo_after_death. Check the echo and death intervals.", call. = FALSE)
  }
  if (n_negative > 0L) {
    warning(n_negative, " echo(es) have a negative interval, before the operation; they are drawn where they fall ",
            "and counted in meta$n_echo_negative.", call. = FALSE)
  }
  list(table = table, rows = rows, points = points, n_after_event = as.integer(n_after_event),
       n_after_death = as.integer(n_after_death), n_unmatched = as.integer(n_unmatched),
       n_opyrs_missing = as.integer(n_opyrs_missing),
       n_negative = as.integer(n_negative))
}

# Recorded follow-up over the interval from the operation to the close date,
# times 100, per censored patient. A death or an event ends follow-up
# legitimately, so those patients are left out: counting them would score a
# death at year 2 of a possible 15 as 13% follow-up. The operation date is
# study_start plus opyrs years of 365.2425 days, the arithmetic hv_followup()
# draws its diagonal with. A value over 100 is follow-up recorded past the
# close date; it is kept and counted. For echo, `echo_alive` says which echo-table rows are alive. An
# estimated close date is rounded up (hv_followup_panels()), so it is never before any follow-up.
.followup_potential <- function(data, opyrs_col, study_start, close, panels, events, echo_table, echo_alive = NULL) {
  year_days <- 365.2425
  one <- function(panel, opyrs, recorded) {
    keep <- !is.na(opyrs) & !is.na(recorded)
    pot <- as.numeric(close - (study_start + opyrs * year_days)) / year_days
    # A patient operated on the close date, or half a day past a rounded
    # study_end, has no potential follow-up to measure: the ratio is NaN or Inf.
    keep <- keep & !is.na(pot) & pot > 0
    if (!any(keep)) return(NULL)
    pot <- pot[keep]
    rec <- recorded[keep]
    pct <- 100 * rec / pot
    data.frame(panel = panel, opyrs = opyrs[keep], recorded = rec, potential = pot, percent = pct)
  }
  opyrs <- data[[opyrs_col]]
  rows <- list()
  for (nm in names(panels)) {
    p <- panels[[nm]]
    alive <- !is.na(data[[p$status]]) & !as.logical(data[[p$status]])
    rows <- c(rows, list(one(nm, opyrs[alive], as.numeric(data[[p$time]])[alive])))
  }
  for (nm in names(events)) {
    e <- events[[nm]]
    label <- if (!is.null(e$label)) e$label else if (length(e$event) == 1L) nm else e$event
    o <- .followup_outcome(data, e, label)
    free <- !is.na(o$outcome) & o$outcome == "No event"
    rows <- c(rows, list(one(nm, opyrs[free], as.numeric(data[[e$time[1L]]])[free])))
  }
  if (!is.null(echo_table)) {
    # Without echo_by the outcome is "All": the censored set is then the patients alive, as on a death
    # panel, not everyone with an echo (a death ends follow-up legitimately).
    alive <- if (is.null(echo_alive)) rep(TRUE, nrow(echo_table)) else echo_alive %in% TRUE
    free <- echo_table$outcome == "No event" | (echo_table$outcome == "All" & alive)
    rows <- c(rows, list(one("echo", echo_table$opyrs[free], echo_table$last_echo[free])))
  }
  rows <- rows[!vapply(rows, is.null, logical(1L))]
  table <- if (length(rows)) {
    do.call(rbind, rows)
  } else {
    data.frame(panel = character(), opyrs = numeric(), recorded = numeric(), potential = numeric(),
               percent = numeric())
  }
  # The 1e-9 tolerance is for floating point only: a patient at exactly the reach can land a hair over 100.
  list(table = table, n_over = as.integer(sum(table$percent > 100 * (1 + 1e-9))))
}
