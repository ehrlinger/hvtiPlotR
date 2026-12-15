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
