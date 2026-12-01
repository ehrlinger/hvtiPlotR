# Test suite for kaplan-meier.R
#
library(testthat)

# ===========================================================================
# sample_survival_data
# ===========================================================================

test_that("sample_survival_data returns a data frame", {
  df <- sample_survival_data()
  expect_true(is.data.frame(df))
})

test_that("sample_survival_data has required columns (unstratified)", {
  df <- sample_survival_data()
  expect_true(all(c("iv_dead", "dead", "iv_opyrs", "age_at_op") %in% names(df)))
})

test_that("sample_survival_data returns n rows", {
  df <- sample_survival_data(n = 200)
  expect_equal(nrow(df), 200)
})

test_that("sample_survival_data iv_dead is non-negative", {
  df <- sample_survival_data(n = 300, seed = 1)
  expect_true(all(df$iv_dead >= 0))
})

test_that("sample_survival_data iv_dead does not exceed study_years", {
  df <- sample_survival_data(n = 300, study_years = 15, seed = 7)
  expect_true(all(df$iv_dead <= 15))
})

test_that("sample_survival_data dead is logical", {
  df <- sample_survival_data()
  expect_true(is.logical(df$dead))
})

test_that("sample_survival_data age_at_op is capped to [30, 90]", {
  df <- sample_survival_data(n = 1000, seed = 99)
  expect_true(all(df$age_at_op >= 30))
  expect_true(all(df$age_at_op <= 90))
})

test_that("sample_survival_data iv_opyrs falls in [1990, 1990+study_years]", {
  df <- sample_survival_data(n = 500, study_years = 20, seed = 5)
  expect_true(all(df$iv_opyrs >= 1990))
  expect_true(all(df$iv_opyrs <= 2010))
})

test_that("sample_survival_data is reproducible with the same seed", {
  df1 <- sample_survival_data(n = 100, seed = 42)
  df2 <- sample_survival_data(n = 100, seed = 42)
  expect_identical(df1, df2)
})

test_that("sample_survival_data differs with different seeds", {
  df1 <- sample_survival_data(n = 100, seed = 1)
  df2 <- sample_survival_data(n = 100, seed = 2)
  expect_false(identical(df1, df2))
})

test_that("sample_survival_data adds valve_type when strata_levels supplied", {
  df <- sample_survival_data(
    n = 200,
    strata_levels = c("Type A", "Type B"),
    seed = 42
  )
  expect_true("valve_type" %in% names(df))
  expect_true(all(df$valve_type %in% c("Type A", "Type B")))
})

test_that("sample_survival_data splits n approximately evenly across strata", {
  df <- sample_survival_data(
    n = 200,
    strata_levels = c("A", "B"),
    seed = 10
  )
  counts <- table(df$valve_type)
  expect_equal(sum(counts), 200)
  # Each group gets exactly n/2 when n is even
  expect_equal(as.integer(counts["A"]), 100)
  expect_equal(as.integer(counts["B"]), 100)
})

test_that("sample_survival_data no valve_type column when strata_levels is NULL", {
  df <- sample_survival_data(n = 50)
  expect_false("valve_type" %in% names(df))
})

test_that("sample_survival_data higher hazard_ratio increases event proportion", {
  df_low <- sample_survival_data(
    n = 2000, strata_levels = c("Low", "High"),
    hazard_ratios = c(1, 3), seed = 7
  )
  prop_low  <- mean(df_low$dead[df_low$valve_type == "Low"])
  prop_high <- mean(df_low$dead[df_low$valve_type == "High"])
  expect_gt(prop_high, prop_low)
})

test_that("hv_survival errors on non-finite or negative report_times", {
  dta <- sample_survival_data(n = 100, seed = 1)
  # Each of these previously produced a plausible-looking table row instead
  # of an error: NA and -3 report 100% survival, Inf reports the final
  # survival estimate at time Inf.
  expect_error(hv_survival(dta, report_times = c(1, NA)),
               "finite and non-negative")
  expect_error(hv_survival(dta, report_times = c(1, Inf)),
               "finite and non-negative")
  expect_error(hv_survival(dta, report_times = c(-3, 1)),
               "finite and non-negative")
  expect_error(hv_survival(dta, report_times = NaN),
               "finite and non-negative")
})

test_that("sample_survival_data errors on non-positive n", {
  expect_error(sample_survival_data(n = 0), "positive integer")
})

test_that("sample_survival_data errors on negative hazard_rate", {
  expect_error(sample_survival_data(hazard_rate = -0.1), "positive number")
})

test_that("sample_survival_data errors on zero hazard_rate", {
  expect_error(sample_survival_data(hazard_rate = 0), "positive number")
})

test_that("sample_survival_data errors on non-positive study_years", {
  expect_error(sample_survival_data(study_years = 0), "positive number")
})

test_that("sample_survival_data errors when hazard_ratios length mismatches strata", {
  expect_error(
    sample_survival_data(
      n = 100,
      strata_levels = c("A", "B"),
      hazard_ratios = c(1, 1.5, 2)
    ),
    "same length"
  )
})

test_that("sample_survival_data accepts NULL hazard_ratios with strata_levels", {
  df <- sample_survival_data(
    n = 100,
    strata_levels = c("A", "B"),
    hazard_ratios = NULL,
    seed = 42
  )
  expect_true(is.data.frame(df))
  expect_true("valve_type" %in% names(df))
})

# ===========================================================================
# hv_survival — return structure (S3 object)
# ===========================================================================

test_that("hv_survival returns an hv_data object", {
  dta <- sample_survival_data(n = 100, seed = 1)
  km  <- hv_survival(dta)
  expect_s3_class(km, "hv_data")
})

test_that("hv_survival returns an hv_survival subclass", {
  dta <- sample_survival_data(n = 100, seed = 1)
  km  <- hv_survival(dta)
  expect_s3_class(km, "hv_survival")
})

test_that("hv_survival $data slot is a data frame", {
  dta <- sample_survival_data(n = 200, seed = 2)
  km  <- hv_survival(dta)
  expect_true(is.data.frame(km$data))
})

test_that("hv_survival $tables$risk is not NULL", {
  dta <- sample_survival_data(n = 200, seed = 2)
  km  <- hv_survival(dta)
  expect_false(is.null(km$tables$risk))
})

test_that("hv_survival $tables$report is not NULL", {
  dta <- sample_survival_data(n = 200, seed = 2)
  km  <- hv_survival(dta)
  expect_false(is.null(km$tables$report))
})

test_that("hv_survival counts subjects at risk at exact report times", {
  dta <- data.frame(
    follow_up = c(1, 2, 3, 4),
    event     = c(1, 0, 1, 0)
  )

  km <- hv_survival(
    dta,
    time_col = "follow_up",
    event_col = "event",
    report_times = c(1.5, 2, 2.5, 4)
  )

  expect_named(km$tables$risk, c("strata", "report_time", "n.risk"))
  expect_equal(km$tables$risk$strata, rep("All", 4))
  expect_equal(km$tables$risk$report_time, c(1.5, 2, 2.5, 4))
  expect_equal(km$tables$risk$n.risk, c(3, 3, 2, 1))
})

test_that("hv_survival preserves strata order in exact at-risk counts", {
  dta <- data.frame(
    follow_up = c(1, 2, 3, 4, 1.5, 2.5, 3.5, 4.5),
    event     = c(1, 0, 1, 0, 0, 1, 0, 1),
    treatment = factor(rep(c("A", "B"), each = 4), levels = c("B", "A"))
  )

  km <- hv_survival(
    dta,
    time_col = "follow_up",
    event_col = "event",
    group_col = "treatment",
    report_times = c(2, 2.5, 3)
  )

  expect_equal(km$tables$risk$strata, rep(c("B", "A"), each = 3))
  expect_equal(km$tables$risk$report_time, rep(c(2, 2.5, 3), 2))
  expect_equal(km$tables$risk$n.risk, c(3, 3, 2, 3, 2, 2))
})

# The failure mode that dominated the bug: with no survfit summary row after
# the last observation, every later report time inherited the final row
# forever. Here follow-up ends at 4 and year 6 is still asked for.
test_that("hv_survival reports no one at risk past the end of follow-up", {
  dta <- data.frame(
    follow_up = c(1, 2, 3, 4),
    event     = c(1, 0, 1, 0)
  )

  km <- hv_survival(
    dta,
    time_col  = "follow_up",
    event_col = "event",
    report_times = c(3, 4, 6)
  )

  # Year 6 is past the last follow-up: nobody is at risk, and the row is
  # still emitted so the table keeps one row per requested report time.
  expect_equal(km$tables$risk$report_time, c(3, 4, 6))
  expect_equal(km$tables$risk$n.risk, c(2, 1, 0))
})

# The same failure in the report table: the last estimate was carried past
# the end of follow-up, and n.risk was the count at the last event time
# rather than at the report time. Mirrors the risk-table test above.
test_that("hv_survival report table is NA past the end of follow-up", {
  dta <- data.frame(
    follow_up = c(1, 2, 3, 4),
    event     = c(1, 0, 1, 0)
  )

  km <- hv_survival(
    dta,
    time_col  = "follow_up",
    event_col = "event",
    report_times = c(2.5, 3, 4, 6)
  )
  rep_tbl <- km$tables$report

  expect_equal(rep_tbl$report_time, c(2.5, 3, 4, 6))
  # Year 6 is past the last observed time (4): no estimate exists there.
  expect_true(all(is.na(unlist(rep_tbl[4, c("surv", "lower", "upper")]))))
  expect_false(anyNA(rep_tbl$surv[1:3]))
  # n.risk agrees with the risk table at every report time, 2.5 included.
  expect_equal(rep_tbl$n.risk, km$tables$risk$n.risk)
  expect_equal(rep_tbl$n.risk, c(2, 2, 1, 0))
})

test_that("hv_survival report table ends each stratum at its own follow-up", {
  dta <- data.frame(
    follow_up = c(1, 2, 3, 4, 1, 2, 5, 6),
    event     = c(1, 0, 1, 0, 0, 1, 0, 1),
    grp       = rep(c("A", "B"), each = 4)
  )
  km <- hv_survival(dta, time_col = "follow_up", event_col = "event",
                    group_col = "grp", report_times = c(3, 5))
  rep_tbl <- km$tables$report
  a5 <- rep_tbl[rep_tbl$strata == "A" & rep_tbl$report_time == 5, ]
  b5 <- rep_tbl[rep_tbl$strata == "B" & rep_tbl$report_time == 5, ]
  expect_true(is.na(a5$surv))
  expect_false(is.na(b5$surv))
  expect_equal(rep_tbl$n.risk, km$tables$risk$n.risk)
})

test_that("plot(hv_survival) returns a ggplot", {
  dta <- sample_survival_data(n = 100, seed = 1)
  km  <- hv_survival(dta)
  expect_s3_class(plot(km), "ggplot")
})

test_that("plot(km, type='cumhaz') returns a ggplot", {
  dta <- sample_survival_data(n = 200, seed = 2)
  km  <- hv_survival(dta)
  expect_s3_class(plot(km, type = "cumhaz"), "ggplot")
})

test_that("plot(km, type='hazard') returns a ggplot", {
  dta <- sample_survival_data(n = 200, seed = 2)
  km  <- hv_survival(dta)
  expect_s3_class(plot(km, type = "hazard"), "ggplot")
})

test_that("plot(km, type='loglog') returns a ggplot", {
  dta <- sample_survival_data(n = 200, seed = 2)
  km  <- hv_survival(dta)
  expect_s3_class(plot(km, type = "loglog"), "ggplot")
})

test_that("plot(km, type='life') returns a ggplot", {
  dta <- sample_survival_data(n = 200, seed = 2)
  km  <- hv_survival(dta)
  expect_s3_class(plot(km, type = "life"), "ggplot")
})

test_that("km$data contains SAS-derived columns", {
  km <- hv_survival(sample_survival_data(n = 200, seed = 5))
  extra_cols <- c("hazard", "density", "mid_time", "life",
                  "proplife", "log_cumhaz", "log_time")
  expect_true(all(extra_cols %in% names(km$data)))
})

test_that("km$data life is non-decreasing within strata", {
  km        <- hv_survival(sample_survival_data(n = 300, seed = 6))
  life_vals <- km$data$life[!is.na(km$data$life)]
  expect_true(all(diff(life_vals) >= -1e-9))
})

test_that("km$data life is the exact area under the step curve", {
  # Censorings at 3, 4 and 7 fall between the events at 2, 5 and 9, which is
  # where the SAS %kaplan formula and the exact area part company.
  dta <- data.frame(iv_dead = c(2, 3, 4, 5, 7, 9, 10),
                    dead    = c(1, 0, 0, 1, 0, 1, 0))
  km  <- hv_survival(dta)
  s1 <- 6 / 7
  s2 <- s1 * 3 / 4
  s3 <- s2 / 2
  expected <- c(2, 2 + s1, 2 + 2 * s1, 2 + 3 * s1, 2 + 3 * s1 + 2 * s2,
                2 + 3 * s1 + 4 * s2, 2 + 3 * s1 + 4 * s2 + s3)
  got <- km$data[km$data$time > 0, ]
  expect_equal(got$life, expected, tolerance = 1e-12)
  expect_equal(got$proplife, expected / got$time, tolerance = 1e-12)
  t0 <- km$data[km$data$time == 0, ]
  expect_identical(t0$life, 0)
  expect_true(is.na(t0$proplife))
})

test_that("plot(km, type = 'life') joins rows with lines, exact between them", {
  dta <- data.frame(iv_dead = c(2, 3, 4, 5, 7, 9, 10),
                    dead    = c(1, 0, 0, 1, 0, 1, 0))
  p   <- plot(hv_survival(dta), type = "life")
  expect_s3_class(p$layers[[1]]$geom, "GeomLine")
  # The integral is linear between rows: at t = 2.5 it is 2 + 0.5 * 6/7.
  ld <- ggplot2::layer_data(p, 1L)
  expect_equal(stats::approx(ld$x, ld$y, xout = 2.5)$y, 2 + 0.5 * 6 / 7,
               tolerance = 1e-12)
  expect_equal(ld$y[ld$x == 0], 0)
})

test_that("km$data life at the last time equals survival's restricted mean", {
  dta <- sample_survival_data(n = 300, seed = 11)
  dta$grp <- rep(c("A", "B"), length.out = nrow(dta))
  km  <- hv_survival(dta, group_col = "grp")
  fit <- survival::survfit(survival::Surv(iv_dead, dead) ~ grp, data = dta)
  for (g in c("A", "B")) {
    sub  <- km$data[km$data$strata == g, ]
    tmax <- max(sub$time)
    sfit <- fit[paste0("grp=", g)]
    rmst <- summary(sfit, rmean = tmax)$table[["rmean"]]
    expect_equal(sub$life[sub$time == tmax], rmst, tolerance = 1e-10)
  }
})

test_that("km$data hazard is positive at event times", {
  km       <- hv_survival(sample_survival_data(n = 300, seed = 7))
  haz_vals <- km$data$hazard[!is.na(km$data$hazard)]
  expect_true(all(haz_vals >= 0))
})

test_that("km$data has expected columns", {
  km <- hv_survival(sample_survival_data(n = 200, seed = 3))
  expected_cols <- c("time", "surv", "lower", "upper",
                     "n.risk", "n.event", "n.censor", "cumhaz", "strata",
                     "hazard", "density", "mid_time", "life",
                     "proplife", "log_cumhaz", "log_time")
  expect_true(all(expected_cols %in% names(km$data)))
})

test_that("km$data starts at time 0", {
  km <- hv_survival(sample_survival_data(n = 200, seed = 4))
  expect_true(0 %in% km$data$time)
})

test_that("km$data surv at time 0 is 1", {
  km <- hv_survival(sample_survival_data(n = 200, seed = 4))
  expect_equal(km$data$surv[km$data$time == 0][1], 1)
})

test_that("km$tables$report has correct columns", {
  km <- hv_survival(sample_survival_data(n = 200, seed = 5))
  expected_cols <- c("strata", "report_time", "surv", "lower", "upper",
                     "n.risk", "n.event")
  expect_true(all(expected_cols %in% names(km$tables$report)))
})

test_that("km$tables$report rows == length(report_times) for single stratum", {
  dta          <- sample_survival_data(n = 200, seed = 5)
  report_times <- c(1, 5, 10, 20)
  km           <- hv_survival(dta, report_times = report_times)
  expect_equal(nrow(km$tables$report), length(report_times))
})

test_that("km$tables$report rows == length(report_times) * n_strata", {
  dta <- sample_survival_data(
    n = 300,
    strata_levels = c("A", "B"),
    seed = 6
  )
  report_times <- c(1, 5, 10)
  km <- hv_survival(dta, group_col = "valve_type",
                      report_times = report_times)
  expect_equal(nrow(km$tables$report), length(report_times) * 2L)
})

test_that("km$tables$risk has correct columns", {
  km <- hv_survival(sample_survival_data(n = 200, seed = 7))
  expect_true(all(c("strata", "report_time", "n.risk") %in%
                    names(km$tables$risk)))
})

test_that("km$tables$risk rows == length(report_times) for single stratum", {
  dta          <- sample_survival_data(n = 200, seed = 8)
  report_times <- c(1, 5, 10)
  km           <- hv_survival(dta, report_times = report_times)
  expect_equal(nrow(km$tables$risk), length(report_times))
})

# ===========================================================================
# hv_survival — strata
# ===========================================================================

test_that("hv_survival stratified mode has correct strata in km$data", {
  dta <- sample_survival_data(
    n = 300,
    strata_levels = c("Type A", "Type B"),
    seed = 9
  )
  km           <- hv_survival(dta, group_col = "valve_type")
  strata_found <- unique(km$data$strata)
  expect_true(all(c("Type A", "Type B") %in% strata_found))
})

test_that("hv_survival unstratified mode has strata == 'All'", {
  km <- hv_survival(sample_survival_data(n = 200, seed = 10))
  expect_true(all(km$data$strata == "All"))
})

test_that("hv_survival stratified km$tables$risk has rows == report_times * n_strata", {
  dta <- sample_survival_data(
    n = 300,
    strata_levels = c("A", "B", "C"),
    seed = 11
  )
  report_times <- c(5, 10, 15, 20)
  km <- hv_survival(dta, group_col = "valve_type",
                      report_times = report_times)
  expect_equal(nrow(km$tables$risk), length(report_times) * 3L)
})

# ===========================================================================
# plot.hv_survival — confidence interval
# ===========================================================================

test_that("plot(km, conf_int=FALSE) still returns ggplot", {
  km <- hv_survival(sample_survival_data(n = 200, seed = 12))
  expect_s3_class(plot(km, conf_int = FALSE), "ggplot")
})

test_that("plot(km, conf_int=TRUE) has more layers than conf_int=FALSE", {
  km    <- hv_survival(sample_survival_data(n = 200, seed = 13))
  p_on  <- plot(km, conf_int = TRUE)
  p_off <- plot(km, conf_int = FALSE)
  expect_gt(length(p_on$layers), length(p_off$layers))
})

# ===========================================================================
# plot.hv_survival: step or line curve
# ===========================================================================

curve_geoms <- function(p) vapply(p$layers, function(l) class(l$geom)[[1]], "")

test_that("plot(km) draws steps by default, as before the curve argument", {
  km <- hv_survival(sample_survival_data(n = 200, seed = 14))
  for (type in c("survival", "cumhaz", "loglog")) {
    geoms <- curve_geoms(plot(km, type = type))
    expect_true("GeomStep" %in% geoms, info = type)
    expect_false("GeomLine" %in% geoms, info = type)
  }
})

test_that("curve = 'line' joins the events alone, from time zero to the end of follow-up", {
  # Events at 1, 2.5 and 4; censored at 2, 3 and 5. Survival is flat from 4 to 5.
  dta <- data.frame(iv_dead = c(1, 2, 2.5, 3, 4, 5), dead = c(1, 0, 1, 0, 1, 0))
  km  <- hv_survival(dta)
  p   <- plot(km, curve = "line")
  geoms <- curve_geoms(p)
  expect_true("GeomLine" %in% geoms)
  expect_false("GeomStep" %in% geoms)
  b <- ggplot2::ggplot_build(p)$data
  line <- b[[which(geoms == "GeomLine")]]
  expect_equal(line$x, c(0, 1, 2.5, 4, 5))
  expect_equal(line$y, 100 * km$data$surv[match(c(0, 1, 2.5, 4, 5), km$data$time)])
  # The band spans the same rows as the line.
  expect_equal(b[[which(geoms == "GeomRibbon")]]$x, line$x)
  # The cumulative hazard and log-log views draw lines through the same events.
  expect_equal(ggplot2::ggplot_build(plot(km, type = "cumhaz", curve = "line"))$data[[1]]$x, c(0, 1, 2.5, 4, 5))
  expect_equal(ggplot2::ggplot_build(plot(km, type = "loglog", curve = "line"))$data[[1]]$x,
               log(c(1, 2.5, 4, 5)))
})

test_that("curve = 'line' keeps each stratum's own end, and a stratum with no event stays flat", {
  dta <- data.frame(iv_dead = c(1, 2, 3, 1.5, 2.5, 6),
                    dead    = c(1, 0, 0, 0,   0,   0),
                    grp     = rep(c("a", "b"), each = 3))
  km <- hv_survival(dta, group_col = "grp")
  b  <- ggplot2::ggplot_build(plot(km, curve = "line", conf_int = FALSE))
  line <- b$data[[which(curve_geoms(b$plot) == "GeomLine")]]
  by_group <- split(line, line$group)
  expect_equal(by_group[[1]]$x, c(0, 1, 3))
  expect_equal(by_group[[2]]$x, c(0, 6))
  expect_equal(unique(by_group[[2]]$y), 100)
})

test_that("curve = 'line' keeps an event at time zero, under either estimator", {
  dta <- data.frame(iv_dead = c(0, 1, 2, 3), dead = c(1, 1, 0, 1))
  for (method in c("kaplan-meier", "nelson-aalen")) {
    km <- hv_survival(dta, method = method)
    b  <- ggplot2::ggplot_build(plot(km, curve = "line", conf_int = FALSE))
    line <- b$data[[which(curve_geoms(b$plot) == "GeomLine")]]
    events <- km$data[km$data$n.event > 0, ]
    expect_equal(line$x, c(0, 0, 1, 3), info = method)
    expect_equal(line$y[-1], 100 * events$surv, info = method)
  }
})

test_that("curve = 'line' draws a log-log line when the only event is at time zero", {
  # log(0) is undefined, so thinning before dropping those rows left one point.
  km <- hv_survival(data.frame(iv_dead = c(0, 1, 2, 3), dead = c(1, 0, 0, 0)))
  line <- ggplot2::ggplot_build(plot(km, type = "loglog", curve = "line"))$data[[1]]
  expect_equal(line$x, log(c(1, 3)))
  expect_equal(unique(line$y), unique(km$data$log_cumhaz[km$data$time > 0]))
})

test_that("curve is matched, and an unknown curve is an error", {
  km <- hv_survival(sample_survival_data(n = 100, seed = 15))
  expect_true("GeomLine" %in% curve_geoms(plot(km, curve = "li")))
  expect_error(plot(km, curve = "smooth"), "should be one of")
  # Types without a step curve ignore it.
  expect_s3_class(plot(km, type = "hazard", curve = "line"), "ggplot")
  expect_s3_class(plot(km, type = "life", curve = "line"), "ggplot")
})

# ===========================================================================
# hv_survival — custom report_times
# ===========================================================================

test_that("hv_survival respects custom report_times", {
  dta          <- sample_survival_data(n = 200, seed = 14)
  report_times <- c(2, 7, 12)
  km           <- hv_survival(dta, report_times = report_times)
  expect_equal(sort(unique(km$tables$report$report_time)),
               sort(report_times))
})

# ===========================================================================
# hv_survival — input validation
# ===========================================================================

test_that("hv_survival errors when data is not a data frame", {
  expect_error(
    hv_survival(list(iv_dead = 1:10, dead = rep(TRUE, 10))),
    "data.frame"
  )
})

test_that("hv_survival errors when time_col is missing from data", {
  dta         <- sample_survival_data(n = 50, seed = 1)
  dta$iv_dead <- NULL
  expect_error(hv_survival(dta), "column")
})

test_that("hv_survival errors when event_col is missing from data", {
  dta      <- sample_survival_data(n = 50, seed = 1)
  dta$dead <- NULL
  expect_error(hv_survival(dta), "column")
})

test_that("hv_survival errors when group_col is missing from data", {
  dta <- sample_survival_data(n = 50, seed = 1)
  expect_error(
    hv_survival(dta, group_col = "nonexistent_col"),
    "column"
  )
})

test_that("hv_survival errors when conf_level is out of (0,1)", {
  dta <- sample_survival_data(n = 50, seed = 1)
  expect_error(hv_survival(dta, conf_level = 0),    "conf_level")
  expect_error(hv_survival(dta, conf_level = 1),    "conf_level")
  expect_error(hv_survival(dta, conf_level = -0.5), "conf_level")
  expect_error(hv_survival(dta, conf_level = 1.1),  "conf_level")
})

test_that("hv_survival errors when report_times is empty", {
  dta <- sample_survival_data(n = 50, seed = 1)
  expect_error(hv_survival(dta, report_times = numeric(0)),
               "report_times")
})

test_that("hv_survival errors when report_times is non-numeric", {
  dta <- sample_survival_data(n = 50, seed = 1)
  expect_error(hv_survival(dta, report_times = c("1", "5")),
               "report_times")
})

test_that("hv_survival errors on invalid method", {
  dta <- sample_survival_data(n = 50, seed = 1)
  expect_error(hv_survival(dta, method = "breslow"),
               "kaplan-meier|nelson-aalen")
})

test_that("hv_survival errors when time_col is non-numeric", {
  dta           <- sample_survival_data(n = 50, seed = 1)
  dta$iv_dead   <- as.character(dta$iv_dead)
  expect_error(hv_survival(dta), "must be numeric")
})

test_that("hv_survival errors when event_col has invalid values", {
  dta       <- sample_survival_data(n = 50, seed = 1)
  dta$dead  <- sample(c("yes", "no"), 50, replace = TRUE)
  expect_error(hv_survival(dta), "0/1 or logical")
})

test_that("plot.hv_survival errors when alpha exceeds 1", {
  km <- hv_survival(sample_survival_data(n = 50, seed = 1))
  expect_error(plot(km, alpha = 1.5), "alpha")
})

test_that("plot.hv_survival errors when alpha is negative", {
  km <- hv_survival(sample_survival_data(n = 50, seed = 1))
  expect_error(plot(km, alpha = -0.1), "alpha")
})

# ===========================================================================
# hv_survival — method = "nelson-aalen"
# ===========================================================================

test_that("nelson-aalen method returns an hv_data object", {
  dta <- sample_survival_data(n = 200, seed = 10)
  km  <- hv_survival(dta, method = "nelson-aalen")
  expect_s3_class(km, "hv_data")
})

test_that("plot(km) with nelson-aalen returns a ggplot", {
  dta <- sample_survival_data(n = 200, seed = 10)
  km  <- hv_survival(dta, method = "nelson-aalen")
  expect_s3_class(plot(km), "ggplot")
})

test_that("nelson-aalen $data and $tables slots are present", {
  dta <- sample_survival_data(n = 200, seed = 11)
  km  <- hv_survival(dta, method = "nelson-aalen")
  expect_false(is.null(km$data))
  expect_false(is.null(km$tables$risk))
  expect_false(is.null(km$tables$report))
})

test_that("nelson-aalen surv differs from kaplan-meier", {
  dta   <- sample_survival_data(n = 500, seed = 12)
  km_km <- hv_survival(dta, method = "kaplan-meier")
  km_na <- hv_survival(dta, method = "nelson-aalen")
  expect_true(all(km_na$data$surv >= 0 & km_na$data$surv <= 1))
  expect_false(identical(km_km$data$surv, km_na$data$surv))
})

test_that("nelson-aalen cumhaz is non-decreasing", {
  km <- hv_survival(sample_survival_data(n = 300, seed = 13),
                      method = "nelson-aalen")
  ch <- km$data$cumhaz
  expect_true(all(diff(ch) >= -1e-9))
})

test_that("nelson-aalen works with stratification", {
  dta <- sample_survival_data(
    n = 200, strata_levels = c("A", "B"),
    hazard_ratios = c(1, 1.5), seed = 14
  )
  km <- hv_survival(dta, group_col = "valve_type",
                      method = "nelson-aalen")
  expect_s3_class(plot(km), "ggplot")
  expect_true(all(c("A", "B") %in% km$data$strata))
})

# ===========================================================================
# hv_survival — non-default column names
# ===========================================================================

test_that("hv_survival works with non-default column names", {
  dta <- sample_survival_data(n = 100, seed = 20)
  names(dta)[names(dta) == "iv_dead"] <- "follow_up"
  names(dta)[names(dta) == "dead"]    <- "event"
  km <- hv_survival(dta, time_col = "follow_up", event_col = "event")
  expect_s3_class(plot(km), "ggplot")
})

# ===========================================================================
# km$data internals
# ===========================================================================

test_that("km$data cumhaz is non-decreasing over time (single stratum)", {
  km        <- hv_survival(sample_survival_data(n = 300, seed = 21))
  km_sorted <- km$data[order(km$data$time), ]
  diffs     <- diff(km_sorted$cumhaz)
  expect_true(all(diffs >= -1e-10))
})

test_that("km$data surv is between 0 and 1", {
  km <- hv_survival(sample_survival_data(n = 300, seed = 22))
  expect_true(all(km$data$surv >= 0 & km$data$surv <= 1))
})

test_that("km$data lower <= surv and upper >= surv", {
  km <- hv_survival(sample_survival_data(n = 300, seed = 23))
  expect_true(all(km$data$lower <= km$data$surv + 1e-10, na.rm = TRUE))
  expect_true(all(km$data$upper >= km$data$surv - 1e-10, na.rm = TRUE))
})

# ===========================================================================
# hv_survival — edge cases
# ===========================================================================

test_that("hv_survival handles all-censored data (no events)", {
  dta      <- sample_survival_data(n = 100, seed = 1)
  dta$dead <- FALSE
  expect_s3_class(plot(hv_survival(dta)), "ggplot")
})

test_that("hv_survival handles single-observation data frame", {
  dta <- sample_survival_data(n = 1, seed = 1)
  expect_error(hv_survival(dta), NA)
})

# ===========================================================================
# hv_survival — snapshot (km$tables$report values at fixed seed)
# ===========================================================================

test_that("km$tables$report matches snapshot (fixed seed)", {
  km <- hv_survival(
    sample_survival_data(n = 500, seed = 42),
    report_times = c(1, 5, 10, 15, 20)
  )
  expect_snapshot(km$tables$report)
})

# ---------------------------------------------------------------------------
# print.hv_survival coverage
# ---------------------------------------------------------------------------

test_that("print.hv_survival produces <hv_survival> header", {
  km <- hv_survival(
    sample_survival_data(n = 200, seed = 1),
    report_times = c(1, 5, 10)
  )
  expect_output(print(km), "<hv_survival>")
})

test_that("print.hv_survival returns x invisibly", {
  km  <- hv_survival(
    sample_survival_data(n = 200, seed = 1),
    report_times = c(1, 5, 10)
  )
  ret <- withVisible(print(km))
  expect_false(ret$visible)
  expect_identical(ret$value, km)
})

# ===========================================================================
# Missing-data contract — the analyzed cohort must be what gets reported
# ===========================================================================

test_that("hv_survival warns and reports analyzed vs input counts", {
  dta <- sample_survival_data(n = 20, seed = 3)
  dta$iv_dead[1:2] <- NA

  expect_warning(km <- hv_survival(dta), "2 of 20 row\\(s\\) excluded")

  # The reported N must describe the estimates: previously meta said 20 while
  # the fit saw 18, so the printed cohort did not match the curve.
  expect_equal(km$meta$n_obs, 18L)
  expect_equal(km$meta$n_input, 20L)
  expect_equal(km$meta$n_excluded, 2L)
  expect_equal(km$data$n.risk[1], km$meta$n_obs)
})

test_that("hv_survival print shows the exclusion when rows are dropped", {
  dta <- sample_survival_data(n = 20, seed = 3)
  dta$iv_dead[1:2] <- NA
  km <- suppressWarnings(hv_survival(dta))
  expect_output(print(km), "18 analyzed of 20 input")
})

test_that("hv_survival is silent and reports input count when data is complete", {
  dta <- sample_survival_data(n = 30, seed = 4)
  expect_no_warning(km <- hv_survival(dta))
  expect_equal(km$meta$n_obs, 30L)
  expect_equal(km$meta$n_excluded, 0L)
  expect_silent(invisible(capture.output(print(km))))
})

test_that("hv_survival errors when no complete rows remain", {
  dta <- sample_survival_data(n = 10, seed = 5)
  dta$iv_dead <- NA_real_
  expect_error(suppressWarnings(hv_survival(dta)), "No complete rows")
})

# ===========================================================================
# hv_survival -- weights_col (weighted Kaplan-Meier, #272)
# ===========================================================================

.weighted_fixture <- function() {
  set.seed(272)
  d <- sample_survival_data(
    n = 300, strata_levels = c("Type A", "Type B"),
    hazard_ratios = c(1, 1.4), seed = 272
  )
  d$weight <- stats::runif(nrow(d), 0.2, 3)
  d
}

test_that("weighted hv_survival matches survfit(weights, robust = TRUE)", {
  d  <- .weighted_fixture()
  km <- hv_survival(d, group_col = "valve_type", weights_col = "weight")

  ref <- survival::survfit(
    survival::Surv(iv_dead, dead) ~ valve_type, data = d,
    weights = weight, robust = TRUE, conf.type = "logit"
  )
  s  <- summary(ref, censored = TRUE)
  st <- sub("^[^=]+=", "", as.character(s$strata))

  got <- km$data[km$data$time > 0, ]
  got <- got[order(got$strata, got$time), ]
  o   <- order(st, s$time)
  expect_equal(got$time,  s$time[o])
  expect_equal(got$surv,  s$surv[o])
  expect_equal(got$lower, s$lower[o])
  expect_equal(got$upper, s$upper[o])
})

test_that("weighted hv_survival differs from the unweighted curve", {
  d   <- .weighted_fixture()
  kmw <- hv_survival(d, group_col = "valve_type", weights_col = "weight")
  kmu <- hv_survival(d, group_col = "valve_type")
  expect_false(isTRUE(all.equal(kmw$data$surv, kmu$data$surv)))
  expect_equal(kmw$meta$weights_col, "weight")
  expect_null(kmu$meta$weights_col)
})

test_that("weighted hv_survival keeps the risk table unweighted", {
  d   <- .weighted_fixture()
  kmw <- hv_survival(d, group_col = "valve_type", weights_col = "weight")
  kmu <- hv_survival(d, group_col = "valve_type")
  expect_identical(kmw$tables$risk, kmu$tables$risk)
  expect_identical(kmw$tables$report$n.risk, kmu$tables$report$n.risk)
})

test_that("weighted hv_survival drops rows with a missing weight and says so", {
  d <- .weighted_fixture()
  d$weight[1:7] <- NA
  expect_warning(
    km <- hv_survival(d, weights_col = "weight"),
    "7 of 300 row\\(s\\) excluded.*`weight`"
  )
  expect_equal(km$meta$n_obs, 293L)
  expect_equal(km$meta$n_excluded, 7L)
})

test_that("weights_col is validated", {
  d <- .weighted_fixture()
  expect_error(hv_survival(d, weights_col = "nope"), "nope")
  d$wchr <- as.character(d$weight)
  expect_error(hv_survival(d, weights_col = "wchr"), "numeric")
  d$wneg <- d$weight
  d$wneg[3] <- -1
  expect_error(hv_survival(d, weights_col = "wneg"), "non-negative")
  d$winf <- d$weight
  d$winf[3] <- Inf
  expect_error(hv_survival(d, weights_col = "winf"), "finite")
})

test_that("weighted hv_survival plots with data and prints its weights", {
  d  <- .weighted_fixture()
  km <- hv_survival(d, group_col = "valve_type", weights_col = "weight")
  expect_plot_has_data(plot(km))
  expect_output(print(km), "Weights col : weight")
})

test_that("weighted hv_survival errors on a stratum with no positive weight", {
  d <- data.frame(t = 1:8, e = c(1, 0, 1, 1, 1, 0, 1, 1),
                  g = rep(c("A", "B"), each = 4),
                  w = c(1, 2, 1, 1, 0, 0, 0, 0))
  expect_error(hv_survival(d, "t", "e", "g", weights_col = "w"),
               "no positive weight.*B")
  d$w <- 0
  expect_error(hv_survival(d, "t", "e", weights_col = "w"),
               "no positive weight")
})

test_that("weighted hv_survival leaves zero-weight rows out of curve and counts", {
  d <- data.frame(t = c(1, 2, 3, 4, 5, 6), e = c(1, 0, 1, 1, 0, 1),
                  w = c(1, 2, 1, 0, 0, 0))
  km <- hv_survival(d, "t", "e", weights_col = "w", report_times = c(2, 4, 6))
  # The curve ends at the last positively weighted observation.
  expect_equal(max(km$data$time), 3)
  expect_true(all(is.na(km$tables$report$surv[km$tables$report$report_time > 3])))
  # The at-risk head count is of the weighted cohort only.
  expect_equal(km$tables$risk$n.risk[km$tables$risk$report_time == 2], 2L)
  expect_equal(km$meta$n_obs, 3L)
  expect_equal(km$meta$n_zero_weight, 3L)
  expect_output(print(km), "3 zero-weight row")
})

test_that("unweighted hv_survival reports no zero-weight rows", {
  km <- hv_survival(sample_survival_data(n = 50, seed = 1))
  expect_equal(km$meta$n_zero_weight, 0L)
})
