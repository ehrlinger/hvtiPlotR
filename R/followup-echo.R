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
    fr <- gf_build_event_frame(data[ok, , drop = FALSE], iv_col = entry$time[1L], follow_cols = entry$time,
                               event_cols = entry$event, death_col = entry$death,
                               death_time_col = entry$death_time, levels = c("No event", label, "Death"),
                               origin_year = 0, segment_drop = 0)
    state <- as.character(fr$state)
    outcome[ok] <- state
    event_time[ok] <- ifelse(state %in% label, fr$follow_up, NA_real_)
  }
  data.frame(outcome = outcome, event_time = event_time)
}
