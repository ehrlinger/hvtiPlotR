# tests/testthat/test_followup_panels.R
#
# Tests for followup-panels.R: hv_followup_panels(), print.hv_followup_panels(),
# plot.hv_followup_panels().
#
library(testthat)
library(ggplot2)

dta <- sample_goodness_followup_data(n = 150, seed = 7)
all_deaths <- list(all = list(status = "dead", time = "iv_dead", title = "All deaths"))
ev <- list(ev = list(event = "ev_event", time = "iv_event", death = "deads",
                     death_time = "iv_dead", label = "Non-fatal event"))

test_that("one hv_followup per panel, death panels first, with counts", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev)
  expect_s3_class(fp, c("hv_followup_panels", "hv_data"))
  expect_identical(fp$data$panel, c("all", "ev"))
  expect_identical(fp$data$type, c("followup", "event"))
  expect_identical(fp$data$title, c("All deaths", "Non-fatal event"))
  expect_s3_class(fp$tables$panels$all, "hv_followup")
  expect_identical(fp$data$n_drawn[1], fp$tables$panels$all$meta$n_patients)
  expect_identical(fp$data$n_drawn[2], fp$tables$panels$ev$meta$n_event_patients)
})

test_that("the window starts on 1 January of the origin and ends at the last operation", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths)
  expect_identical(fp$meta$study_start, as.Date("1990-01-01"))
  expect_identical(fp$meta$study_end, as.Date("1990-01-01") + round(max(dta$iv_opyrs) * 365.2425))
  expect_identical(fp$tables$panels$all$meta$study_start, fp$meta$study_start)
})

test_that("a NULL close date is estimated and says so; a given one is used", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths)
  reach <- max(dta$iv_opyrs + dta$iv_dead, na.rm = TRUE)
  expect_identical(fp$meta$close_date, max(fp$meta$study_end, as.Date("1990-01-01") + ceiling(reach * 365.2425)))
  expect_match(fp$meta$close_source, "estimated")
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, close_date = "2023-01-01")
  expect_identical(fp$meta$close_date, as.Date("2023-01-01"))
  expect_match(fp$meta$close_source, "set in close_date")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, close_date = "2000-01-01"),
               "before the last operation")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, close_date = "not a date"),
               "one date")
})

test_that("every missing column is named in one error", {
  bad <- list(all = list(status = "nope1", time = "nope2"))
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = bad),
               "not in the data: nope1, nope2")
})

test_that("a name used twice across panels and events is an error", {
  twice <- list(all = ev$ev)
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = twice),
               "all is used twice")
})

test_that("the wrong-origin mistake stops rather than sliding the axis", {
  expect_error(hv_followup_panels(dta, origin_year = 85, panels = all_deaths), "Check `origin_year`")
  expect_error(hv_followup_panels(dta, origin_year = 2020, panels = all_deaths), "Check `origin_year`")
  # An origin that puts operations before 1900 is still the wrong-origin mistake.
  expect_error(hv_followup_panels(transform(dta, iv_opyrs = iv_opyrs - 95), origin_year = 1990,
                                  panels = all_deaths), "Check `origin_year`")
  expect_error(hv_followup_panels(dta, origin_year = 1990.5, panels = all_deaths), "whole calendar year")
})

test_that("an operation before the origin is drawn, counted and warned about", {
  neg <- transform(dta, iv_opyrs = iv_opyrs - 1)
  n_neg <- sum(neg$iv_opyrs < 0)
  expect_gt(n_neg, 0L)
  expect_warning(fp <- hv_followup_panels(neg, origin_year = 1990, panels = all_deaths),
                 paste(n_neg, "patient\\(s\\) have a negative `iv_opyrs`"))
  expect_identical(fp$meta$n_opyrs_negative, n_neg)
  expect_lt(fp$meta$first_operation, fp$meta$study_start)
  # The patients are in the figure's data, before the origin, not dropped.
  expect_identical(fp$data$n_drawn, nrow(neg))
  built <- ggplot2::ggplot_build(plot(fp)$all)
  xs <- unlist(lapply(built$data, `[[`, "x"))
  expect_true(any(xs < 1990))
  # Every operation before the origin is a wrong origin, and stops clearly
  # rather than inside hv_followup() on an inverted window.
  expect_error(hv_followup_panels(transform(dta, iv_opyrs = -iv_opyrs - 0.1), origin_year = 1990,
                                  panels = all_deaths), "Every operation is before origin_year = 1990")
  # Data without one counts zero, silently.
  expect_no_warning(fp0 <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths))
  expect_identical(fp0$meta$n_opyrs_negative, 0L)
})

test_that("panel and event entries and column types are validated", {
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = list()), "at least one")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = list(all = list(status = "dead"))),
               "needs one `status` and one `time`")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths,
                                  events = list(ev = list(event = "ev_event"))), "needs one `event`")
  expect_error(hv_followup_panels(transform(dta, dead = as.integer(dead) * 2L), origin_year = 1990,
                                  panels = all_deaths), "1/0 or logical: dead")
  expect_error(hv_followup_panels(transform(dta, iv_dead = as.character(iv_dead)), origin_year = 1990,
                                  panels = all_deaths), "numeric years: iv_dead")
})

test_that("plot returns one named, bare ggplot per panel, each with data", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = ev)
  plots <- plot(fp)
  expect_named(plots, c("all", "ev"))
  for (p in plots) expect_plot_has_data(p)
  built <- ggplot2::ggplot_build(plots$all)
  point_layer <- which(vapply(plots$all$layers, function(l) inherits(l$geom, "GeomPoint"), logical(1)))
  expect_true(all(built$data[[point_layer[1]]]$alpha == 0.5))
  expect_setequal(levels(plots$ev$data$state), c("No event", "Non-fatal event", "Death"))
  expect_error(plot(fp, alpha = 2))
})

test_that("print summarizes the window and the close date", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths)
  expect_output(print(fp), "Close date  : .*estimated")
})

test_that("a NULL or non-list entry is refused before any panel is built", {
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = list(ev = NULL)),
               "needs one `event`")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = list(all = "dead")),
               "needs one `status` and one `time`")
})

test_that("an event label must be one string, distinct from the other two states", {
  for (bad in list("Death", "No event", "", NA_character_, c("a", "b"), 1)) {
    e <- list(ev = modifyList(ev$ev, list(label = bad)))
    expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths, events = e), "`label`",
                 info = deparse(bad))
  }
  expect_error(hv_followup_panels(dta, origin_year = 1990,
                                  panels = list(all = list(status = "dead", time = "iv_dead", title = c("a", "b")))),
               "`title`")
})

test_that("an events entry with vector event/time/label draws competing events", {
  d <- dta
  d$ev_event2 <- !d$ev_event & d$iv_event > 2
  d$iv_event2 <- d$iv_event
  two <- list(both = list(event = c("ev_event", "ev_event2"), time = c("iv_event", "iv_event2"),
                          death = "deads", death_time = "iv_dead", label = c("Reop", "Stroke")))
  fp <- hv_followup_panels(d, origin_year = 1990, panels = all_deaths, events = two)
  ed <- fp$tables$panels$both$tables$event_data
  expect_identical(levels(ed$state), c("No event", "Reop", "Stroke", "Death"))
  expect_identical(fp$data$title[2], "Reop, Stroke")
  expect_plot_has_data(plot(fp)$both)
})

test_that("competing events entries are validated", {
  bad <- function(...) {
    base <- list(event = c("ev_event", "ev_event"), time = c("iv_event", "iv_event"),
                 death = "deads", death_time = "iv_dead", label = c("A", "B"))
    list(x = utils::modifyList(base, list(...)))
  }
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths,
                                  events = bad(time = "iv_event")), "same length")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths,
                                  events = bad(label = "A")), "same length")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths,
                                  events = bad(label = c("A", "A"))), "distinct")
  expect_error(hv_followup_panels(dta, origin_year = 1990, panels = all_deaths,
                                  events = bad(label = c("A", "Death"))), "No event")
})

test_that("echo reaches every panel, from a patient column or an echo frame", {
  d <- dta
  d$iv_echo <- d$iv_dead / 2
  fp <- hv_followup_panels(d, origin_year = 1990, panels = all_deaths, events = ev,
                           echo_time_col = "iv_echo")
  for (p in plot(fp)[fp$data$panel]) expect_identical(layer_row_counts(p)[[length(p$layers)]], nrow(d))
  echo <- data.frame(iv_opyrs = d$iv_opyrs[1:5], iv_echo = 1)
  fp <- hv_followup_panels(d, origin_year = 1990, panels = all_deaths, events = ev,
                           echo = echo, echo_time_col = "iv_echo")
  expect_identical(fp$tables$panels$ev$meta$n_echo, 5L)
  expect_error(hv_followup_panels(d, origin_year = 1990, panels = all_deaths, echo_time_col = "nope"),
               "nope")
})

# The origin read from the operation dates ---------------------------------
dated <- dta
dated$dt_surg <- as.Date("1990-01-01") + round(dated$iv_opyrs * 365.2425)

test_that("origin_year is read from opdate_col when NULL", {
  fp <- hv_followup_panels(dated, opdate_col = "dt_surg", panels = all_deaths)
  expect_identical(fp$meta$origin_year, 1990L)
  expect_identical(fp$meta$study_start, as.Date("1990-01-01"))
  expect_match(fp$meta$origin_source, "read from `dt_surg`")
})

test_that("a date-time operation column reads the same origin", {
  dated$dt_time <- as.POSIXct(dated$dt_surg) + 3600
  fp <- hv_followup_panels(dated, opdate_col = "dt_time", panels = all_deaths)
  expect_identical(fp$meta$origin_year, 1990L)
})

test_that("a supplied origin_year that agrees with the dates is kept", {
  fp <- hv_followup_panels(dated, origin_year = 1990, opdate_col = "dt_surg", panels = all_deaths)
  expect_identical(fp$meta$origin_year, 1990)
  expect_match(fp$meta$origin_source, "agreeing")
})

test_that("a supplied origin_year that disagrees with the dates stops", {
  expect_error(
    hv_followup_panels(dated, origin_year = 1991, opdate_col = "dt_surg", panels = all_deaths),
    "puts the origin in 1990"
  )
})

test_that("an origin a few days either side of 1 January rounds to the nearer year", {
  late <- dated
  late$dt_surg <- late$dt_surg - 5
  expect_identical(hv_followup_panels(late, opdate_col = "dt_surg", panels = all_deaths)$meta$origin_year,
                   1990L)
})

test_that("an origin that is not near 1 January stops", {
  mid <- dated
  mid$dt_surg <- mid$dt_surg + 180
  expect_error(hv_followup_panels(mid, opdate_col = "dt_surg", panels = all_deaths), "not a 1 January")
})

test_that("neither origin_year nor opdate_col stops", {
  expect_error(hv_followup_panels(dta, panels = all_deaths), "Give `origin_year`, or `opdate_col`")
})

test_that("opdate_col must be a date column in the data", {
  expect_error(hv_followup_panels(dated, opdate_col = "nope", panels = all_deaths), "not in the data: nope")
  dated$num <- 1
  expect_error(hv_followup_panels(dated, opdate_col = "num", panels = all_deaths), "Date or date-time")
})

test_that("without opdate_col the origin source says it was supplied", {
  fp <- hv_followup_panels(dta, origin_year = 1990, panels = all_deaths)
  expect_identical(fp$meta$origin_source, "set in origin_year")
})

test_that("a minority counted from another origin stops, though the median is on 1 January", {
  # John's reproduction on #265: two intervals from 1990, one from 2000.
  mixed <- data.frame(dt_surg = as.Date(rep("2015-06-01", 3)), dead = 0, iv_dead = 1)
  mixed$iv_opyrs <- as.numeric(mixed$dt_surg - as.Date(c("1990-01-01", "1990-01-01", "2000-01-01"))) / 365.2425
  expect_error(hv_followup_panels(mixed, opdate_col = "dt_surg", panels = all_deaths),
               "1 of 3 patient\\(s\\).*away from 1990-01-01, at 2000-01")
  expect_error(hv_followup_panels(mixed, origin_year = 1990, opdate_col = "dt_surg", panels = all_deaths),
               "1 of 3 patient\\(s\\)")
})

test_that("a uniformly later origin is read, not mixed", {
  later <- dated
  later$iv_opyrs <- as.numeric(later$dt_surg - as.Date("2000-01-01")) / 365.2425
  later <- later[later$iv_opyrs >= 0, ]
  expect_identical(hv_followup_panels(later, opdate_col = "dt_surg", panels = all_deaths)$meta$origin_year, 2000L)
})
