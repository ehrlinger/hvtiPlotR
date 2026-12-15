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
  expect_identical(fp$meta$n_potential_over, sum(fp$tables$potential$percent > 100))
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
  dta$last <- ifelse(dta$id <= 40, 1, NA)
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, echo_time_col = "last", id_col = "id")
  expect_false("echo_count" %in% names(plot(fp)))
  expect_error(plot(fp, echo_count = TRUE), "needs `echo` with one row per echo, or `echo_count_col`")
})

test_that("potential = TRUE refuses a panel name that would collide", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = list(potential_x = all_deaths$all))
  expect_error(plot(fp, potential = TRUE), "potential_x")
})
