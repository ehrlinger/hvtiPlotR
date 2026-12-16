# tests/testthat/test_followup_echo.R
#
# Tests for followup-echo.R and the echo follow-up added to
# hv_followup_panels(): outcome per patient, the echo table, the potential
# table and the figures. Design: hvtiRtemplates
# dev/specs/2026-12-15-dc-gfup-echo-followup-design.md.
library(testthat)
library(ggplot2)

# Five patients: no event; event at 2 then death at 5; death at 3 with an
# event flagged at 3 (a tie goes to death); death at 4 with an event at 4;
# a missing event time.
outcome_data <- data.frame(
  id = 1:5, iv_opyrs = c(1, 2, 3, 4, 5),
  dead = c(0, 1, 1, 1, 0), iv_dead = c(8, 5, 3, 4, 6),
  reop = c(0, 1, 1, 1, 1), iv_reop = c(8, 2, 3, 4, NA)
)
reop_entry <- list(event = "reop", time = "iv_reop", death = "dead", death_time = "iv_dead")

test_that("the outcome follows the event entry's rules", {
  out <- .followup_outcome(outcome_data, reop_entry, "Reoperation")
  expect_identical(out$outcome, c("No event", "Reoperation", "Death", "Death", NA))
  expect_identical(out$event_time, c(NA, 2, NA, NA, NA))
})

test_that("a tie between competing events goes to the first listed", {
  d <- data.frame(dead = 0, iv_dead = 9, a = 1, b = 1, t = 4)
  e <- list(event = c("b", "a"), time = c("t", "t"), death = "dead", death_time = "iv_dead")
  expect_identical(.followup_outcome(d, e, c("B", "A"))$outcome, "B")
})

# Long echoes for outcome_data: patient 2's event is at 2, so its echo at 3 is
# dropped and the one at 2 (the event day) kept; patient 3 died at 3 and has an
# echo at 3.5; patient 9 is not in the data.
echo_long <- data.frame(id = c(1, 1, 1, 2, 2, 3, 9), iv_echo = c(0.5, 1, 7, 2, 3, 3.5, 1))
oc <- function() {
  o <- hvtiPlotR:::.followup_outcome(outcome_data, reop_entry, "Reoperation")
  o$death_time <- ifelse(outcome_data$dead == 1, outcome_data$iv_dead, NA)
  o
}

test_that("echoes after the event are dropped and counted; the event day is kept", {
  et <- suppressWarnings(
    hvtiPlotR:::.followup_echo_table(outcome_data, "id", "iv_opyrs", echo_long, "iv_echo", NULL, oc())
  )
  expect_identical(et$n_after_event, 1L)
  expect_identical(et$table$id, c(1L, 2L, 3L))
  expect_identical(et$table$last_echo, c(7, 2, 3.5))
  expect_identical(et$table$n_echo, c(3L, 1L, 1L))
  expect_identical(et$table$outcome, c("No event", "Reoperation", "Death"))
  expect_identical(nrow(et$points), 5L)
})

test_that("an echo after death is kept, counted and warned; an unmatched echo is dropped and counted", {
  expect_warning(et <- hvtiPlotR:::.followup_echo_table(outcome_data, "id", "iv_opyrs", echo_long, "iv_echo",
                                                        NULL, oc()),
                 "1 echo\\(es\\) fall after the patient's death")
  expect_identical(et$n_after_death, 1L)
  expect_identical(et$n_unmatched, 1L)
})

test_that("a negative echo interval is drawn, warned and counted", {
  e <- data.frame(id = 1, iv_echo = -0.1)
  expect_warning(et <- hvtiPlotR:::.followup_echo_table(outcome_data, "id", "iv_opyrs", e, "iv_echo", NULL, NULL),
                 "negative")
  expect_identical(et$n_negative, 1L)
  expect_identical(et$table$outcome, "All")
})

test_that("the long and per-patient routes agree on the last echo and the count", {
  long <- data.frame(id = c(1, 1, 4), iv_echo = c(1, 6, 2))
  wide <- transform(outcome_data, last = c(6, NA, NA, 2, NA), n = c(2L, 0L, 0L, 1L, 0L))
  a <- hvtiPlotR:::.followup_echo_table(outcome_data, "id", "iv_opyrs", long, "iv_echo", NULL, NULL)$table
  b <- hvtiPlotR:::.followup_echo_table(wide, "id", "iv_opyrs", NULL, "last", "n", NULL)$table
  expect_identical(a$last_echo, b$last_echo)
  expect_identical(a$n_echo, b$n_echo)
})

test_that("the per-patient route with no echo and no count returns an empty table", {
  d <- transform(outcome_data, last = NA_real_)
  et <- hvtiPlotR:::.followup_echo_table(d, "id", "iv_opyrs", NULL, "last", NULL, NULL)
  expect_identical(nrow(et$table), 0L)
  expect_identical(names(et$table), c("id", "opyrs", "last_echo", "n_echo", "outcome"))
  expect_identical(et$n_negative, 0L)
})

test_that("the per-patient route with no id_col returns a table without id", {
  d <- transform(outcome_data, last = c(6, NA, NA, 2, NA))
  et <- hvtiPlotR:::.followup_echo_table(d, NULL, "iv_opyrs", NULL, "last", NULL, NULL)
  expect_identical(names(et$table), c("opyrs", "last_echo", "n_echo", "outcome"))
})

test_that("a long echo for a patient with a missing operation interval is dropped", {
  d <- outcome_data
  d$iv_opyrs[1] <- NA
  e <- data.frame(id = c(1, 4), iv_echo = c(1, 2))
  et <- hvtiPlotR:::.followup_echo_table(d, "id", "iv_opyrs", e, "iv_echo", NULL, NULL)
  expect_identical(et$table$id, 4L)
  expect_identical(nrow(et$points), 1L)
})

test_that("a patient whose every echo follows the event is absent and counted", {
  e <- data.frame(id = c(2, 2), iv_echo = c(3, 4))
  et <- hvtiPlotR:::.followup_echo_table(outcome_data, "id", "iv_opyrs", e, "iv_echo", NULL, oc())
  expect_identical(nrow(et$table), 0L)
  expect_identical(et$n_after_event, 2L)
})

dta <- sample_goodness_followup_data(n = 150, seed = 7)
dta$id <- seq_len(nrow(dta))
all_deaths <- list(all = list(status = "dead", time = "iv_dead"))
ev <- list(ev = list(event = "ev_event", time = "iv_event", death = "deads", death_time = "iv_dead",
                     label = "Reoperation"))
long_echo <- data.frame(id = rep(dta$id[1:60], each = 3), iv_opyrs = rep(dta$iv_opyrs[1:60], each = 3),
                        iv_echo = rep(pmax(dta$iv_dead[1:60], 0.1), each = 3) * c(0.1, 0.5, 0.95))

test_that("echo_by sets each patient's outcome and counts the echoes dropped", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev,
                           echo = long_echo, echo_time_col = "iv_echo", id_col = "id", echo_by = "ev")
  expect_identical(fp$meta$echo_by, "ev")
  expect_true(all(fp$tables$echo$outcome %in% c("No event", "Reoperation", "Death")))
  # A patient whose event precedes all three echoes loses every one, so 60 is the most.
  expect_lte(nrow(fp$tables$echo), 60L)
  expect_gt(nrow(fp$tables$echo), 0L)
  expect_identical(sum(fp$tables$echo$n_echo) + fp$meta$n_echo_after_event, 180L)
})

test_that("a long echo without id_col keeps today's ticks and builds no echo table", {
  e <- data.frame(iv_opyrs = dta$iv_opyrs[1:5], iv_echo = 1)
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, echo = e, echo_time_col = "iv_echo")
  expect_null(fp$tables$echo)
  expect_identical(fp$tables$panels$all$meta$n_echo, 5L)
})

test_that("echo_by must name an events entry, needs echo input, and needs id_col with echo", {
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev,
                                  echo = long_echo, echo_time_col = "iv_echo", id_col = "id", echo_by = "nope"),
               "`echo_by` must name one `events` entry: ev")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev, echo_by = "ev"),
               "`echo_by` needs echo input")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev,
                                  echo = long_echo, echo_time_col = "iv_echo", echo_by = "ev"),
               "needs `id_col`")
})

test_that("echo_count_col is ignored with a warning on the long route", {
  dta$n <- 1L
  expect_warning(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, echo = long_echo,
                                    echo_time_col = "iv_echo", id_col = "id", echo_count_col = "n"),
                 "`echo_count_col` is ignored")
})

test_that("a panel may not take a name the echo figures use", {
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = list(echo = all_deaths$all),
                                  echo = long_echo, echo_time_col = "iv_echo", id_col = "id"),
               "echo is a name the echo figures use")
})

test_that("without echo follow-up, meta and tables gain only the potential names", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths)
  expect_identical(names(fp$meta), c("opyrs_col", "origin_year", "origin_source", "study_start", "study_end",
                                     "first_operation", "close_date", "close_source", "n_obs",
                                     "n_opyrs_missing", "n_opyrs_negative", "n_potential_over"))
  expect_identical(names(fp$tables), c("panels", "potential"))
})

test_that("a non-numeric echo_count_col or per-patient echo interval stops before any panel is built", {
  d <- dta
  d$cnt <- "a"
  d$iv_echo <- d$iv_dead * 0.5
  expect_error(hv_followup_panels(d, origin_year = 1990, panels = all_deaths, echo_time_col = "iv_echo",
                                  echo_count_col = "cnt"),
               "Interval column\\(s\\) must be numeric years: cnt")
  d$iv_echo <- "x"
  expect_error(hv_followup_panels(d, origin_year = 1990, panels = all_deaths, echo_time_col = "iv_echo"),
               "Interval column\\(s\\) must be numeric years: iv_echo")
})

ten_years <- as.numeric(as.Date("2010-01-01") - as.Date("2000-01-01")) / 365.2425

test_that("potential follow-up is recorded over possible, for censored patients only", {
  d <- data.frame(iv_opyrs = c(0, 0, 0), dead = c(0, 0, 1), iv_dead = c(5, 10, 2))
  pt <- hvtiPlotR:::.followup_potential(d, "iv_opyrs", as.Date("2000-01-01"), as.Date("2010-01-01"),
                                        panels = list(all = list(status = "dead", time = "iv_dead")),
                                        events = list(), echo_table = NULL)
  expect_identical(nrow(pt$table), 2L)
  expect_equal(pt$table$percent, 100 * c(5, 10) / ten_years)
  expect_identical(pt$n_over, 0L)
})

test_that("a value over 100 is kept and counted", {
  d <- data.frame(iv_opyrs = 0, dead = 0, iv_dead = 12)
  pt <- hvtiPlotR:::.followup_potential(d, "iv_opyrs", as.Date("2000-01-01"), as.Date("2010-01-01"),
                                        panels = list(all = list(status = "dead", time = "iv_dead")),
                                        events = list(), echo_table = NULL)
  expect_gt(pt$table$percent, 100)
  expect_identical(pt$n_over, 1L)
})

test_that("the echo panel uses the last echo of patients with no event", {
  et <- data.frame(opyrs = c(0, 0), last_echo = c(5, 1), outcome = c("No event", "Reoperation"))
  d <- data.frame(iv_opyrs = 0, dead = 0, iv_dead = 10)
  pt <- hvtiPlotR:::.followup_potential(d, "iv_opyrs", as.Date("2000-01-01"), as.Date("2010-01-01"),
                                        panels = list(), events = list(), echo_table = et)
  expect_identical(pt$table$panel, "echo")
  expect_identical(pt$table$recorded, 5)
})

test_that("hv_followup_panels() carries the potential table", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev,
                           echo = long_echo, echo_time_col = "iv_echo", id_col = "id", echo_by = "ev")
  expect_identical(unique(fp$tables$potential$panel), c("all", "ev", "echo"))
  expect_true(all(fp$tables$potential$percent >= 0))
  expect_identical(fp$meta$n_potential_over, 0L)
})

test_that("follow-up to the estimated close is not read as over 100 by day rounding", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths)
  expect_identical(fp$meta$n_potential_over, 0L)
  expect_lte(max(fp$tables$potential$percent), 100)
})

test_that("a patient operated on the close date has no potential and is left out", {
  # 3653 days is 2000-01-01 to 2010-01-01: the second patient is operated on the close date, deliberately.
  d <- data.frame(iv_opyrs = c(0, 3653 / 365.2425), dead = c(0, 0), iv_dead = c(5, 0))
  pt <- hvtiPlotR:::.followup_potential(d, "iv_opyrs", as.Date("2000-01-01"), as.Date("2010-01-01"),
                                        panels = list(all = list(status = "dead", time = "iv_dead")),
                                        events = list(), echo_table = NULL)
  expect_identical(nrow(pt$table), 1L)
  expect_identical(pt$n_over, 0L)
})

test_that("a set close date is honest: 2 days over and 0.4 day over are both kept and counted", {
  one_row <- function(extra_days) {
    d <- data.frame(iv_opyrs = 0, dead = 0, iv_dead = ten_years + extra_days / 365.2425)
    hvtiPlotR:::.followup_potential(d, "iv_opyrs", as.Date("2000-01-01"), as.Date("2010-01-01"),
                                    panels = list(all = list(status = "dead", time = "iv_dead")),
                                    events = list(), echo_table = NULL)
  }
  over <- one_row(2)
  expect_gt(over$table$percent, 100)
  expect_identical(over$n_over, 1L)
  slight <- one_row(0.4)
  expect_gt(slight$table$percent, 100)
  expect_identical(slight$n_over, 1L)
})

test_that("the echo figures carry data and are named after the panels", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev,
                           echo = long_echo, echo_time_col = "iv_echo", id_col = "id", echo_by = "ev")
  p <- plot(fp, potential = TRUE)
  expect_identical(names(p), c("all", "ev", "echo", "echo_count", "echo_count_by",
                               "potential_all", "potential_ev", "potential_echo"))
  for (nm in names(p)) expect_plot_has_data(p[[nm]])
  built <- ggplot2::ggplot_build(p$echo)
  expect_identical(nrow(built$data[[1]]), nrow(fp$tables$echo))
  expect_s3_class(p$echo_count_by$facet, "FacetWrap")
})

test_that("without echo_by the echo figures are one color and there is no by-outcome count", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths,
                           echo = long_echo, echo_time_col = "iv_echo", id_col = "id")
  p <- plot(fp)
  expect_false("echo_count_by" %in% names(p))
  expect_null(p$echo$layers[[1]]$mapping$colour)
})

test_that("the count figure needs a count, and says how to give one", {
  dta$last <- ifelse(dta$id <= 40, pmin(1, dta$iv_dead), NA)
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, echo_time_col = "last", id_col = "id")
  expect_false("echo_count" %in% names(plot(fp)))
  expect_error(plot(fp, echo_count = TRUE), "needs `echo` with one row per echo, or `echo_count_col`")
})

test_that("potential = TRUE refuses a panel name that would collide", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = list(potential_x = all_deaths$all))
  expect_error(plot(fp, potential = TRUE), "potential_x")
})

# ---- final-review fixes ---------------------------------------------------

test_that("event_time with competing events is the time of the event that won", {
  d <- data.frame(dead = 0, iv_dead = 9, a = c(1, 1, 0, 0), b = c(0, 1, 1, 0),
                  ta = c(5, 5, 5, 5), tb = c(3, 2, 7, 3))
  e <- list(event = c("a", "b"), time = c("ta", "tb"), death = "dead", death_time = "iv_dead")
  out <- hvtiPlotR:::.followup_outcome(d, e, c("A", "B"))
  expect_identical(out$outcome, c("A", "B", "B", "No event"))
  expect_identical(out$event_time, c(5, 2, 7, NA))
})

test_that("duplicate patient ids stop before any panel is built; NA ids do not count as duplicates", {
  d <- dta
  d$id[2] <- d$id[1]
  expect_error(hv_followup_panels(d, origin_year = 1990, panels = all_deaths, echo = long_echo,
                                  echo_time_col = "iv_echo", id_col = "id"),
               "`id`.*one row per patient")
  d <- dta
  d$id[1:2] <- NA
  expect_no_error(suppressWarnings(
    hv_followup_panels(d, origin_year = 1990, panels = all_deaths, echo = long_echo,
                       echo_time_col = "iv_echo", id_col = "id")
  ))
})

test_that("an echo with an NA id is unmatched, even when a patient's id is NA", {
  d <- outcome_data
  d$id[5] <- NA
  e <- data.frame(id = c(NA, 1), iv_echo = c(1, 1))
  et <- hvtiPlotR:::.followup_echo_table(d, "id", "iv_opyrs", e, "iv_echo", NULL, NULL)
  expect_identical(et$n_unmatched, 1L)
  expect_identical(et$table$id, 1L)
})

test_that("unmatched echoes warn once, with the count and a hint about id types", {
  e <- rbind(long_echo[1:30, ], transform(long_echo[rep(1, 3), ], id = 9999))
  w <- testthat::capture_warnings(
    fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, echo = e,
                             echo_time_col = "iv_echo", id_col = "id")
  )
  expect_length(w, 1L)
  expect_match(w, "^3 echo\\(es\\) match no patient in `data`")
  expect_match(w, "type or format")
  expect_identical(fp$meta$n_echo_unmatched, 3L)
})

test_that("an echo with a non-numeric interval stops before any panel is built", {
  e <- long_echo
  e$iv_echo <- as.character(e$iv_echo)
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, echo = e,
                                  echo_time_col = "iv_echo", id_col = "id"),
               "`echo_time_col` \\(iv_echo\\) must be a numeric column of `echo`")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, echo = e,
                                  echo_time_col = "nope", id_col = "id"),
               "`echo_time_col` \\(nope\\) must be a numeric column of `echo`")
})

test_that("a missing echo interval is not counted as negative", {
  e <- data.frame(id = c(1, 1), iv_echo = c(NA, 1))
  et <- hvtiPlotR:::.followup_echo_table(outcome_data, "id", "iv_opyrs", e, "iv_echo", NULL, NULL)
  expect_identical(et$n_negative, 0L)
})

test_that("per-patient echo_by drops a last echo strictly after the event and counts it; the event day is kept", {
  wide <- transform(outcome_data, last = c(1, 3, NA, NA, NA))
  et <- hvtiPlotR:::.followup_echo_table(wide, "id", "iv_opyrs", NULL, "last", NULL, oc())
  expect_identical(et$n_after_event, 1L)
  expect_identical(et$table$id, 1L)
  expect_identical(nrow(et$points), 1L)
  wide <- transform(outcome_data, last = c(1, 2, NA, NA, NA))
  et <- hvtiPlotR:::.followup_echo_table(wide, "id", "iv_opyrs", NULL, "last", NULL, oc())
  expect_identical(et$n_after_event, 0L)
  expect_identical(et$table$id, 1:2)
})

test_that("per-patient echo_by: each panel's meta names the caller's echo column, not the internal one", {
  wide <- transform(outcome_data, last = c(1, 3, NA, NA, NA))
  fp <- suppressWarnings(hv_followup_panels(wide, origin_year = 1990,
                                            panels = list(all = list(status = "dead", time = "iv_dead")),
                                            events = list(reop = reop_entry), echo_time_col = "last",
                                            id_col = "id", echo_by = "reop"))
  for (nm in names(fp$tables$panels)) expect_identical(fp$tables$panels[[nm]]$meta$echo_time_col, "last", info = nm)
  # the ticks still read the filtered copy: patient 2's echo at 3 is after its event at 2
  expect_identical(fp$tables$panels$all$meta$n_echo, 1L)
})

test_that("per-patient echo_by counts a last echo after death, and hv_followup_panels warns", {
  wide <- transform(outcome_data, last = c(NA, NA, 3.5, NA, NA))
  expect_warning(et <- hvtiPlotR:::.followup_echo_table(wide, "id", "iv_opyrs", NULL, "last", NULL, oc()),
                 "fall after the patient's death")
  expect_identical(et$n_after_death, 1L)
  d <- dta
  d$last <- ifelse(d$id <= 30, d$iv_dead + 1, NA)
  d$last[d$deads == 0] <- NA
  expect_warning(
    fp <- hv_followup_panels(d, origin_year = 1990, panels = all_deaths, events = ev, echo_time_col = "last",
                             id_col = "id", echo_by = "ev"),
    "fall after the patient's death"
  )
  expect_gt(fp$meta$n_echo_after_death, 0L)
})

test_that("an echo frame with only an id and an interval builds every panel; ticks equal the matched echoes", {
  e <- data.frame(id = dta$id[1:20], iv_echo = pmax(dta$iv_dead[1:20], 0.1) * 0.5)
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev, echo = e,
                           echo_time_col = "iv_echo", id_col = "id")
  expect_identical(fp$tables$panels$all$meta$n_echo, 20L)
  expect_identical(fp$tables$panels$ev$meta$n_echo, 20L)
  expect_identical(sum(fp$tables$echo$n_echo), 20L)
  expect_identical(fp$meta$n_echo_unmatched, 0L)
  expect_identical(fp$meta$n_echo_opyrs_missing, 0L)
})

test_that("unmatched and no-opyrs echoes leave the panels, are counted, and warn once", {
  d <- dta
  d$iv_opyrs[3] <- NA
  e <- data.frame(id = c(1:10, 9999, 9999), iv_echo = 0.5)
  w <- testthat::capture_warnings(
    fp <- hv_followup_panels(d, origin_year = 1990, panels = all_deaths, echo = e,
                             echo_time_col = "iv_echo", id_col = "id")
  )
  expect_length(grep("match no patient", w), 1L)
  expect_match(w[grep("match no patient", w)], "^2 echo\\(es\\) match no patient in `data` and 1 belong to patients")
  expect_identical(fp$meta$n_echo_unmatched, 2L)
  expect_identical(fp$meta$n_echo_opyrs_missing, 1L)
  expect_identical(fp$tables$panels$all$meta$n_echo, 9L)
})

test_that("an explicit echo_opyrs_col that echo lacks stops; so does no id_col with no interval column", {
  e <- data.frame(id = dta$id[1:5], iv_echo = 1)
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, echo = e,
                                  echo_time_col = "iv_echo", id_col = "id", echo_opyrs_col = "nope"),
               "`echo_opyrs_col` \\(nope\\) is not a column of `echo`")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, echo = e["iv_echo"],
                                  echo_time_col = "iv_echo"),
               "`echo` has no operation interval column `iv_opyrs`: add it, or give `id_col`")
})

test_that("the estimated close date is rounded up, so a follow-up just past a whole day is not over 100", {
  d <- data.frame(iv_opyrs = 0, dead = 0, iv_dead = 3653.3 / 365.2425)
  fp <- hv_followup_panels(d, origin_year = 1990, panels = all_deaths)
  expect_identical(fp$meta$close_date, as.Date("1990-01-01") + 3654)
  expect_lte(fp$tables$potential$percent, 100)
  expect_identical(fp$meta$n_potential_over, 0L)
})

test_that("the echo triangle's diagonal takes the diagonal_* arguments, with hv_followup's defaults", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths,
                           echo = long_echo, echo_time_col = "iv_echo", id_col = "id")
  line <- plot(fp)$echo$layers[[2]]$aes_params
  expect_identical(line$colour, "orange")
  expect_identical(line$linetype, "dashed")
  expect_identical(line$linewidth, 0.6)
  line <- plot(fp, diagonal_color = "blue", diagonal_linetype = "solid",
               diagonal_linewidth = 1)$echo$layers[[2]]$aes_params
  expect_identical(line$colour, "blue")
  expect_identical(line$linetype, "solid")
  expect_identical(line$linewidth, 1)
})

test_that("with echo_by the triangle maps color and shape to outcome", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev,
                           echo = long_echo, echo_time_col = "iv_echo", id_col = "id", echo_by = "ev")
  m <- plot(fp)$echo$layers[[1]]$mapping
  expect_identical(rlang::as_label(m$colour), "outcome")
  expect_identical(rlang::as_label(m$shape), "outcome")
})

test_that("without echo_by, the echo potential counts living patients only", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths,
                           echo = long_echo, echo_time_col = "iv_echo", id_col = "id")
  et <- fp$tables$echo
  expect_true(any(dta$dead[match(et$id, dta$id)] == 1))
  alive <- et$id[dta$dead[match(et$id, dta$id)] == 0]
  n_echo_rows <- sum(fp$tables$potential$panel == "echo")
  expect_lte(n_echo_rows, length(alive))
  expect_gt(n_echo_rows, 0L)
  # per-patient route too
  d <- dta
  d$last <- ifelse(d$id <= 40, 0.5, NA)
  fp2 <- hv_followup_panels(d, origin_year = 1990, panels = all_deaths, echo_time_col = "last", id_col = "id")
  expect_identical(sum(fp2$tables$potential$panel == "echo"), sum(d$id <= 40 & d$dead == 0))
})

test_that("echo potential counts a patient alive only when no panel flags a death", {
  d <- dta
  d$cs_dead <- 0L
  panels <- list(cs = list(status = "cs_dead", time = "iv_dead"), all = all_deaths$all)
  fp <- hv_followup_panels(d, origin_year = 1990, panels = panels,
                           echo = long_echo, echo_time_col = "iv_echo", id_col = "id")
  other_cause <- d$id[d$dead == 1 & d$id %in% fp$tables$echo$id]
  expect_gt(length(other_cause), 0L)
  alive_ids <- fp$tables$echo$id[d$dead[match(fp$tables$echo$id, d$id)] == 0]
  expect_lte(sum(fp$tables$potential$panel == "echo"), length(alive_ids))
  expect_gt(sum(fp$tables$potential$panel == "echo"), 0L)
})

test_that("a potential figure's y range reaches a value over 100", {
  close <- as.Date("1990-01-01") + round(max(dta$iv_opyrs) * 365.2425)
  expect_warning(fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, close_date = close),
                 "past the close date")
  top <- max(fp$tables$potential$percent)
  expect_gt(top, 100)
  b <- ggplot2::ggplot_build(plot(fp, potential = TRUE)$potential_all)
  expect_gte(b$layout$panel_params[[1]]$y.range[2], top)
})

test_that("the per-patient route counts a last echo whose patient has no operation interval", {
  d <- dta
  d$last <- ifelse(d$id <= 40, 0.5, NA)
  d$iv_opyrs[1:2] <- NA
  et <- hvtiPlotR:::.followup_echo_table(d, "id", "iv_opyrs", NULL, "last", NULL, NULL)
  expect_identical(et$n_opyrs_missing, 2L)
  w <- testthat::capture_warnings(
    fp <- hv_followup_panels(d, origin_year = 1990, panels = all_deaths, echo_time_col = "last", id_col = "id")
  )
  expect_length(grep("belong to patients with no `iv_opyrs`", w), 1L)
  expect_length(grep("excluded from the death panel", w), 1L)
  expect_identical(fp$meta$n_echo_opyrs_missing, 2L)
})

# Review of #285, finding 1: the estimated close date counts echoes.
reach_data <- data.frame(id = 1:2, iv_opyrs = c(0, 1), dead = 0, iv_dead = c(5, 4))
reach_panel <- list(all = list(status = "dead", time = "iv_dead"))
reach_echo <- data.frame(id = 1:2, iv_echo = c(7, 4))

test_that("the estimated close date reaches the echoes, long route with id_col", {
  fp <- hv_followup_panels(reach_data, origin_year = 2000, panels = reach_panel,
                           echo = reach_echo, echo_time_col = "iv_echo", id_col = "id")
  expect_gte(fp$meta$close_date, as.Date("2007-01-01"))
  expect_identical(fp$meta$n_potential_over, 0L)
  expect_lte(max(fp$tables$potential$percent), 100)
})

test_that("the estimated close date reaches the echoes, per-patient route and no id_col", {
  d <- transform(reach_data, last = c(7, 4))
  fp <- hv_followup_panels(d, origin_year = 2000, panels = reach_panel, echo_time_col = "last")
  expect_gte(fp$meta$close_date, as.Date("2007-01-01"))
  e <- data.frame(iv_opyrs = c(0, 1), iv_echo = c(7, 4))
  fp <- hv_followup_panels(reach_data, origin_year = 2000, panels = reach_panel,
                           echo = e, echo_time_col = "iv_echo")
  expect_gte(fp$meta$close_date, as.Date("2007-01-01"))
})

test_that("an echo of a patient with no operation interval does not move the estimated close", {
  d <- reach_data
  d$iv_opyrs[2] <- NA
  e <- data.frame(id = 2, iv_echo = 50)
  fp <- suppressWarnings(hv_followup_panels(d, origin_year = 2000, panels = reach_panel,
                                            echo = e, echo_time_col = "iv_echo", id_col = "id"))
  expect_lt(fp$meta$close_date, as.Date("2010-01-01"))
})

test_that("the estimated close date does not precede a tick drawn from the echo's own interval", {
  e <- data.frame(id = 1:2, iv_opyrs = c(0, 3), iv_echo = c(3, 4))
  fp <- suppressWarnings(hv_followup_panels(reach_data, origin_year = 2000, panels = reach_panel,
                                            echo = e, echo_time_col = "iv_echo", id_col = "id"))
  # patient 2's tick sits at 3 + 4 = 7 years, where data's interval alone would say 1 + 4 = 5
  expect_gte(fp$meta$close_date, as.Date("2000-01-01") + ceiling(7 * 365.2425))
})

# Review of #285, finding 2: after-death echoes are counted without echo_by.
death_data <- data.frame(id = 1:2, iv_opyrs = c(0, 1), dead = c(0, 1), iv_dead = c(5, 4))

test_that("without echo_by an echo after the patient's death is counted and warned once, long route", {
  e <- data.frame(id = c(1, 2, 2), iv_echo = c(2, 3, 5))
  w <- testthat::capture_warnings(
    fp <- hv_followup_panels(death_data, origin_year = 2000, panels = reach_panel,
                             echo = e, echo_time_col = "iv_echo", id_col = "id")
  )
  expect_length(grep("fall after the patient's death", w), 1L)
  expect_identical(fp$meta$n_echo_after_death, 1L)
})

test_that("without echo_by an echo after the patient's death is counted and warned once, per-patient route", {
  d <- transform(death_data, last = c(2, 5))
  w <- testthat::capture_warnings(
    fp <- hv_followup_panels(d, origin_year = 2000, panels = reach_panel, echo_time_col = "last", id_col = "id")
  )
  expect_length(grep("fall after the patient's death", w), 1L)
  expect_identical(fp$meta$n_echo_after_death, 1L)
})

test_that("the death time is the earliest panel that flags the death", {
  d <- transform(death_data, cs_dead = c(0, 1), iv_cs = c(9, 3))
  panels <- c(reach_panel, list(cs = list(status = "cs_dead", time = "iv_cs")))
  e <- data.frame(id = 2, iv_echo = 3.5)
  fp <- suppressWarnings(hv_followup_panels(d, origin_year = 2000, panels = panels,
                                            echo = e, echo_time_col = "iv_echo", id_col = "id"))
  expect_identical(fp$meta$n_echo_after_death, 1L)
})

# Review of #285, finding 3: ggplot2's default shape palette has six shapes.
shape_data <- function(n_events) {
  n <- n_events + 2L
  d <- data.frame(id = seq_len(n), iv_opyrs = 0, dead = c(rep(0, n - 1L), 1), iv_dead = c(rep(9, n - 1L), 2))
  for (i in seq_len(n_events)) d[[paste0("e", i)]] <- as.integer(seq_len(n) == i)
  d$iv_e <- 1
  list(data = d, echo = data.frame(id = d$id, iv_echo = 0.5),
       ev = list(ev = list(event = paste0("e", seq_len(n_events)), time = rep("iv_e", n_events),
                           death = "dead", death_time = "iv_dead", label = paste0("Event ", seq_len(n_events)))))
}

test_that("seven outcome levels map color only, so no point has an NA shape and building does not warn", {
  s <- shape_data(5L)
  fp <- hv_followup_panels(s$data, origin_year = 2000, panels = reach_panel, events = s$ev,
                           echo = s$echo, echo_time_col = "iv_echo", id_col = "id", echo_by = "ev")
  expect_identical(length(unique(fp$tables$echo$outcome)), 7L)
  p <- plot(fp)$echo
  expect_null(p$layers[[1]]$mapping$shape)
  expect_identical(rlang::as_label(p$layers[[1]]$mapping$colour), "outcome")
  expect_no_warning(b <- ggplot2::ggplot_build(p))
  expect_false("shape" %in% names(b$data[[1]]) && anyNA(b$data[[1]]$shape))
  expect_plot_has_data(p)
})

test_that("six or fewer outcome levels still map shape", {
  s <- shape_data(4L)
  fp <- hv_followup_panels(s$data, origin_year = 2000, panels = reach_panel, events = s$ev,
                           echo = s$echo, echo_time_col = "iv_echo", id_col = "id", echo_by = "ev")
  expect_identical(length(unique(fp$tables$echo$outcome)), 6L)
  p <- plot(fp)$echo
  expect_identical(rlang::as_label(p$layers[[1]]$mapping$shape), "outcome")
  expect_no_warning(b <- ggplot2::ggplot_build(p))
  expect_false(anyNA(b$data[[1]]$shape))
})

# Review of #285, finding 4: a per-patient echo count must be a whole number.
test_that("a per-patient echo count that is not a finite, nonnegative whole number stops before any panel", {
  d <- data.frame(id = 1:3, iv_opyrs = 0, dead = 0, iv_dead = 5, last = 1, cnt = c(1.9, -2, 0))
  expect_error(hv_followup_panels(d, origin_year = 2000, panels = reach_panel, echo_time_col = "last",
                                  id_col = "id", echo_count_col = "cnt"),
               "`echo_count_col` \\(cnt\\) must hold finite, nonnegative whole numbers")
  for (bad in list(-2, 1.9, Inf)) {
    d$cnt <- c(1, bad, NA)
    expect_error(hv_followup_panels(d, origin_year = 2000, panels = reach_panel, echo_time_col = "last",
                                    id_col = "id", echo_count_col = "cnt"), "whole numbers")
  }
  d$cnt <- c(1, 0, NA)
  fp <- hv_followup_panels(d, origin_year = 2000, panels = reach_panel, echo_time_col = "last",
                           id_col = "id", echo_count_col = "cnt")
  expect_identical(fp$tables$echo$n_echo, c(1L, 0L, NA))
})

# Re-review P2: under echo_by one eligible set of echoes drives the close estimate, the ticks and the table.
reach_data <- data.frame(id = 1:2, iv_opyrs = c(0, 1), dead = c(0, 0), iv_dead = c(2, 5),
                         reop = c(1, 0), iv_reop = c(2, 5))
reach_ev <- list(ev = list(event = "reop", time = "iv_reop", death = "dead", death_time = "iv_dead",
                           label = "Reoperation"))
reach_echo <- data.frame(id = c(1, 2), iv_echo = c(20, 4))
reach_fp <- function(by) {
  hv_followup_panels(reach_data, origin_year = 1990, panels = list(all = list(status = "dead", time = "iv_dead")),
                     events = reach_ev, echo = reach_echo, echo_time_col = "iv_echo", id_col = "id",
                     echo_by = by)
}

test_that("an echo after the echo_by event does not move the estimated close date", {
  fp <- reach_fp("ev")
  # Latest eligible follow-up is patient 2's: operation 1 plus 5 years, not patient 1's 0 plus 20.
  expect_lt(as.numeric(fp$meta$close_date - as.Date("1990-01-01")) / 365.2425, 7)
  pct <- fp$tables$potential
  # Patient 2: 5 recorded years of 5 possible, and a last echo at year 4 of 5.
  expect_equal(pct$percent[pct$panel == "all" & pct$opyrs == 1], 100, tolerance = 0.01)
  expect_equal(pct$percent[pct$panel == "echo"], 80, tolerance = 0.01)
  expect_identical(fp$meta$n_echo_after_event, 1L)
})

test_that("an echo after the echo_by event is absent from the panel ticks", {
  fp <- reach_fp("ev")
  expect_identical(fp$tables$panels$all$meta$n_echo, 1L)
})

test_that("without echo_by, the late echo still reaches the close date and the ticks", {
  fp <- reach_fp(NULL)
  expect_gt(as.numeric(fp$meta$close_date - as.Date("1990-01-01")) / 365.2425, 19.9)
  expect_identical(fp$tables$panels$all$meta$n_echo, 2L)
})

# Re-review P2b: echo_time_col may also be a panel's time column; filtering echoes must not touch it.
test_that("a per-patient echo column shared with a panel keeps the panel whole under echo_by", {
  d <- data.frame(iv_opyrs = c(0, 0, 0), fu = c(5, 5, 5), dead = c(0, 0, 0),
                  reop = c(1, 0, 0), iv_reop = c(2, 5, 5))
  ev1 <- list(ev = list(event = "reop", time = "iv_reop", death = "dead", death_time = "fu", label = "Reoperation"))
  pn <- list(all = list(status = "dead", time = "fu"))
  fp <- hv_followup_panels(d, origin_year = 1990, panels = pn, events = ev1, echo_time_col = "fu",
                           echo_by = "ev")
  expect_identical(fp$tables$panels$all$meta$n_patients, 3L)
  expect_identical(fp$tables$panels$ev$meta$n_event_patients, 3L)
  expect_identical(fp$tables$panels$all$meta$n_echo, 2L)
  expect_equal(as.numeric(fp$meta$close_date - as.Date("1990-01-01")) / 365.2425, 5, tolerance = 0.001)
  pot <- fp$tables$potential
  expect_identical(nrow(pot[pot$panel == "all", ]), 3L)
  expect_identical(nrow(pot[pot$panel == "echo", ]), 2L)
})
