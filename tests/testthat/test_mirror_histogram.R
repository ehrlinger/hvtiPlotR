# Test suite for mirror-histogram.R
#
library(testthat)

# Test sample data generation
test_that("sample_mirror_histogram_data generates correct structure", {
  df <- sample_mirror_histogram_data(50)
  expect_true(is.data.frame(df))
  expect_equal(nrow(df), 100)
  expect_true(all(c("prob_t", "tavr", "match") %in% names(df)))
  expect_true(is.numeric(df$prob_t))
  expect_true(is.numeric(df$tavr))
  expect_true(is.numeric(df$match))
})

test_that("sample_mirror_histogram_data validates positive n", {
  expect_error(sample_mirror_histogram_data(0), "positive integer")
})

# Test calc_smd function
test_that("calc_smd computes SMD correctly", {
  df <- sample_mirror_histogram_data(50)
  smd <- calc_smd(df$prob_t, df$tavr, c(0, 1))
  expect_true(is.numeric(smd))
  expect_false(is.na(smd))
})

# Test build_hist_counts function
test_that("build_hist_counts returns correct output", {
  x <- rnorm(100)
  breaks <- seq(-5, 5, by = 1)
  hist_df <- build_hist_counts(x, breaks)
  expect_true(is.data.frame(hist_df))
  expect_true(all(c("x", "count") %in% names(hist_df)))
})

# Test hv_mirror_hist constructor
test_that("hv_mirror_hist returns an hv_data object with expected $tables", {
  df <- sample_mirror_histogram_data(50)
  mh <- suppressMessages(hv_mirror_hist(
    data = df,
    score_col = "prob_t",
    group_col = "tavr",
    match_col = "match",
    group_levels = c(0, 1),
    group_labels = c("SAVR", "TF-TAVR"),
    matched_value = 1,
    score_multiplier = 100,
    binwidth = 5
  ))
  expect_s3_class(mh, "hv_data")
  expect_false(is.null(mh$tables$diagnostics))
  expect_false(is.null(mh$tables$working))
})

test_that("hv_mirror_hist errors when required columns are missing", {
  df <- sample_mirror_histogram_data(25)
  df$match <- NULL
  expect_error(
    hv_mirror_hist(data = df),
    "Missing required column"
  )
})

test_that("hv_mirror_hist errors when score_col is non-numeric", {
  df          <- sample_mirror_histogram_data(25)
  df$prob_t   <- as.character(df$prob_t)
  expect_error(
    hv_mirror_hist(data = df, score_col = "prob_t"),
    "must be numeric"
  )
})

test_that("hv_mirror_hist errors for non-positive binwidth", {
  df <- sample_mirror_histogram_data(25)
  expect_error(
    hv_mirror_hist(data = df, binwidth = 0),
    "binwidth"
  )
})

test_that("save_mirror_histogram_plot errors when output directory is missing", {
  df <- sample_mirror_histogram_data(40)
  mh <- suppressMessages(hv_mirror_hist(df))
  bad_dir  <- file.path(tempdir(), "nonexistent_dir")
  bad_file <- file.path(bad_dir, "mirror.pdf")
  expect_error(
    save_mirror_histogram_plot(plot(mh), output_file = bad_file,
                               width = 8, height = 6),
    "does not exist"
  )
})

test_that("plot(hv_mirror_hist) returns a bare ggplot", {
  df <- sample_mirror_histogram_data(40)
  mh <- suppressMessages(hv_mirror_hist(data = df))
  expect_s3_class(plot(mh), "ggplot")
})

# ---------------------------------------------------------------------------
# sample_mirror_histogram_data — add_weights
# ---------------------------------------------------------------------------

test_that("sample_mirror_histogram_data add_weights appends mt_wt", {
  df <- sample_mirror_histogram_data(50, add_weights = TRUE)
  expect_true("mt_wt" %in% names(df))
  expect_true(is.numeric(df$mt_wt))
  expect_true(all(df$mt_wt > 0))
})

test_that("sample_mirror_histogram_data add_weights FALSE omits mt_wt", {
  df <- sample_mirror_histogram_data(50, add_weights = FALSE)
  expect_false("mt_wt" %in% names(df))
})

test_that("sample_mirror_histogram_data errors on non-flag add_weights", {
  expect_error(sample_mirror_histogram_data(10, add_weights = "yes"))
})

# ---------------------------------------------------------------------------
# build_weighted_hist_counts
# ---------------------------------------------------------------------------

test_that("build_weighted_hist_counts returns correct structure", {
  breaks <- seq(0, 100, 10)
  result <- build_weighted_hist_counts(c(15, 25, 55), c(2, 3, 1), breaks)
  expect_true(is.data.frame(result))
  expect_true(all(c("x", "count") %in% names(result)))
  expect_equal(nrow(result), length(breaks) - 1)
})

test_that("build_weighted_hist_counts sums weights per bin correctly", {
  # Both observations fall in [10, 20)
  breaks <- seq(0, 100, 10)
  result <- build_weighted_hist_counts(c(11, 15), c(4, 6), breaks)
  bin_idx <- which(result$x == 15)   # midpoint of [10, 20)
  expect_equal(result$count[bin_idx], 10)
})

test_that("build_weighted_hist_counts produces zero for empty bins", {
  breaks <- seq(0, 100, 10)
  result <- build_weighted_hist_counts(c(5), c(3), breaks)
  expect_equal(result$count[nrow(result)], 0)
})

# ---------------------------------------------------------------------------
# calc_weighted_smd
# ---------------------------------------------------------------------------

test_that("calc_weighted_smd returns a numeric scalar", {
  set.seed(1)
  score  <- c(rnorm(50, 0.3), rnorm(50, 0.6))
  group  <- c(rep(0, 50), rep(1, 50))
  weights <- rep(1, 100)
  result <- calc_weighted_smd(score, weights, group, c(0, 1))
  expect_true(is.numeric(result))
  expect_length(result, 1)
  expect_false(is.na(result))
})

test_that("calc_weighted_smd with equal distributions is near zero", {
  set.seed(42)
  x <- rnorm(200, mean = 0.5)
  result <- calc_weighted_smd(x, rep(1, 200), c(rep(0, 100), rep(1, 100)),
                              c(0, 1))
  expect_true(abs(result) < 0.5)
})

test_that("calc_weighted_smd returns NA when a group has zero weight", {
  score   <- c(0.2, 0.3, 0.7, 0.8)
  weights <- c(0,   0,   1,   1)
  group   <- c(0,   0,   1,   1)
  result  <- calc_weighted_smd(score, weights, group, c(0, 1))
  expect_true(is.na(result))
})

# ---------------------------------------------------------------------------
# validate — weighted mode
# ---------------------------------------------------------------------------

test_that("validate errors when weight_col is absent from data", {
  df <- sample_mirror_histogram_data(25)
  expect_error(
    validate_mirror_histogram_input(df, "prob_t", "tavr", "match",
                                    c(0, 1), c("A", "B"), 5,
                                    weight_col = "mt_wt"),
    "Missing required column"
  )
})

test_that("validate errors when weight_col is non-numeric", {
  df <- sample_mirror_histogram_data(25, add_weights = TRUE)
  df$mt_wt <- as.character(df$mt_wt)
  expect_error(
    validate_mirror_histogram_input(df, "prob_t", "tavr", "match",
                                    c(0, 1), c("A", "B"), 5,
                                    weight_col = "mt_wt"),
    "numeric"
  )
})

test_that("validate errors when weight_col contains negative values", {
  df <- sample_mirror_histogram_data(25, add_weights = TRUE)
  df$mt_wt[1] <- -1
  expect_error(
    validate_mirror_histogram_input(df, "prob_t", "tavr", "match",
                                    c(0, 1), c("A", "B"), 5,
                                    weight_col = "mt_wt"),
    "non-negative"
  )
})

test_that("validate skips match_col check when weight_col is provided", {
  df <- sample_mirror_histogram_data(25, add_weights = TRUE)
  df$match <- NULL   # remove match column
  expect_no_error(
    validate_mirror_histogram_input(df, "prob_t", "tavr", "match",
                                    c(0, 1), c("A", "B"), 5,
                                    weight_col = "mt_wt")
  )
})

# ---------------------------------------------------------------------------
# mirror_histogram — weighted mode integration
# ---------------------------------------------------------------------------

test_that("hv_mirror_hist weighted mode returns an hv_data object with $tables", {
  df <- sample_mirror_histogram_data(100, add_weights = TRUE)
  mh <- hv_mirror_hist(df, weight_col = "mt_wt")
  expect_s3_class(mh, "hv_data")
  expect_false(is.null(mh$tables$diagnostics))
  expect_false(is.null(mh$tables$working))
})

test_that("plot(hv_mirror_hist, weighted) returns a ggplot", {
  df <- sample_mirror_histogram_data(100, add_weights = TRUE)
  mh <- hv_mirror_hist(df, weight_col = "mt_wt")
  expect_s3_class(plot(mh), "ggplot")
})

test_that("hv_mirror_hist weighted diagnostics has weighted fields", {
  df   <- sample_mirror_histogram_data(100, add_weights = TRUE)
  diag <- hv_mirror_hist(df, weight_col = "mt_wt")$tables$diagnostics
  expect_true("effective_n_by_group" %in% names(diag))
  expect_true("smd_weighted" %in% names(diag))
})

test_that("hv_mirror_hist weighted diagnostics omits binary-match fields", {
  df   <- sample_mirror_histogram_data(100, add_weights = TRUE)
  diag <- hv_mirror_hist(df, weight_col = "mt_wt")$tables$diagnostics
  expect_false("smd_matched" %in% names(diag))
  expect_false("group_counts_matched" %in% names(diag))
})

test_that("hv_mirror_hist weighted effective_n_by_group is Kish's", {
  df   <- sample_mirror_histogram_data(50, add_weights = TRUE)
  mh   <- hv_mirror_hist(df, weight_col = "mt_wt")
  diag <- mh$tables$diagnostics
  w    <- mh$tables$working$weight
  g    <- mh$tables$working$group
  kish <- tapply(w, g, function(x) sum(x)^2 / sum(x^2))
  expect_equal(as.numeric(diag$effective_n_by_group), as.numeric(kish),
               tolerance = 1e-9)
  # Kish never exceeds the count of observations in the group.
  expect_true(all(diag$effective_n_by_group <= table(g) + 1e-9))
  # The old meaning, the weight total, lives on as sum_weights.
  expect_equal(sum(diag$sum_weights), sum(df$mt_wt), tolerance = 1e-6)
})

test_that("effective_n_by_group equals n under equal weights", {
  df       <- sample_mirror_histogram_data(40, add_weights = TRUE)
  df$mt_wt <- 2.5
  diag     <- hv_mirror_hist(df, weight_col = "mt_wt")$tables$diagnostics
  expect_equal(as.numeric(diag$effective_n_by_group),
               as.numeric(diag$group_counts_before))
  expect_equal(as.numeric(diag$sum_weights),
               2.5 * as.numeric(diag$group_counts_before))
})

test_that("hv_mirror_hist weighted mode does not require match_col", {
  df       <- sample_mirror_histogram_data(50, add_weights = TRUE)
  df$match <- NULL
  expect_no_error(hv_mirror_hist(df, weight_col = "mt_wt"))
})

test_that("plot(hv_mirror_hist, weighted) fill_keys contain weighted layers", {
  df     <- sample_mirror_histogram_data(100, add_weights = TRUE)
  result <- plot(hv_mirror_hist(df, weight_col = "mt_wt"))
  # layers: [[1]] geom_hline, [[2]] Before geom_col, [[3]] overlay geom_col
  keys <- unique(result$layers[[3]]$data$fill_key)
  expect_true(any(grepl("weighted", keys)))
})

test_that("plot(hv_mirror_hist, weighted) bars reflect weight sums not counts", {
  df <- data.frame(
    prob_t = c(rep(0.05, 20), rep(0.95, 20)),
    tavr   = c(rep(0, 20),    rep(1, 20)),
    match  = rep(1, 40),
    mt_wt  = c(rep(10, 20),   rep(1, 20))
  )
  result   <- plot(hv_mirror_hist(df, weight_col = "mt_wt", binwidth = 5))
  wt_layer <- result$layers[[3]]$data
  g0_bar   <- wt_layer[wt_layer$fill_key == "weighted_g0", ]
  expect_true(any(g0_bar$y > 20))
})

test_that("hv_mirror_hist binary mode unchanged when weight_col is NULL", {
  df   <- sample_mirror_histogram_data(50)
  mh   <- suppressMessages(hv_mirror_hist(df, weight_col = NULL))
  diag <- mh$tables$diagnostics
  expect_true("smd_matched" %in% names(diag))
  expect_true("group_counts_matched" %in% names(diag))
  expect_false("smd_weighted" %in% names(diag))
})

test_that("hv_mirror_hist errors when weight_col column is absent", {
  df <- sample_mirror_histogram_data(25)
  expect_error(
    hv_mirror_hist(df, weight_col = "nonexistent"),
    "Missing required column"
  )
})

# ============================================================================
# Snapshot — diagnostics list (fixed seed)
# ============================================================================

test_that("hv_mirror_hist diagnostics match snapshot (fixed seed)", {
  df <- sample_mirror_histogram_data(200, seed = 42)
  mh <- suppressMessages(hv_mirror_hist(df))
  expect_snapshot(mh$tables$diagnostics)
})

# ============================================================================
# print.hv_mirror_hist
# ============================================================================

test_that("print.hv_mirror_hist produces <hv_mirror_hist> header", {
  mh <- suppressMessages(hv_mirror_hist(sample_mirror_histogram_data(50)))
  expect_output(print(mh), "<hv_mirror_hist>")
})

test_that("print.hv_mirror_hist shows group labels", {
  mh <- suppressMessages(hv_mirror_hist(sample_mirror_histogram_data(50)))
  expect_output(print(mh), "SAVR")
  expect_output(print(mh), "TF-TAVR")
})

test_that("print.hv_mirror_hist shows score_col and match_col", {
  mh <- suppressMessages(hv_mirror_hist(sample_mirror_histogram_data(50)))
  expect_output(print(mh), "prob_t")
  expect_output(print(mh), "match")
})

test_that("print.hv_mirror_hist shows n_obs", {
  df <- sample_mirror_histogram_data(60)
  mh <- suppressMessages(hv_mirror_hist(df))
  expect_output(print(mh), "120")   # 60 per group
})

test_that("print.hv_mirror_hist returns x invisibly", {
  mh  <- suppressMessages(hv_mirror_hist(sample_mirror_histogram_data(40)))
  ret <- withVisible(print(mh))
  expect_false(ret$visible)
  expect_identical(ret$value, mh)
})

# ---- split_tall ----------------------------------------------------------

tall_mirror <- function() {
  dta <- sample_mirror_histogram_data(n = 500)
  top <- dta$tavr == 1 & dta$match == 0
  dta$prob_t[top] <- 0.98
  suppressMessages(hv_mirror_hist(dta))
}

test_that("plot legend shows readable labels, not fill keys", {
  mh <- suppressMessages(hv_mirror_hist(sample_mirror_histogram_data(n = 200)))
  sc <- ggplot2::ggplot_build(plot(mh))$plot$scales$get_scales("fill")
  labs <- sc$get_labels(c("before_g0", "matched_g1"))
  expect_equal(labs, c("SAVR, all", "TF-TAVR, matched"))
  expect_equal(mh$meta$fill_labels[["weighted_g1"]], "TF-TAVR, weighted")
})

test_that("split_tall is off by default and keeps the scale limits", {
  p <- plot(tall_mirror())
  expect_length(p$layers, 3L)
  expect_false(is.null(p$scales$get_scales("y")$limits))
})

test_that("split_tall splits bars above the cap and labels their counts", {
  mh <- tall_mirror()
  p  <- plot(mh, split_tall = TRUE)
  expect_length(p$layers, 5L)
  d      <- mh$data
  before <- d$layer == "Before"
  ref    <- max(abs(d$y[!before]),
                min(max(d$y[before & d$y > 0]), max(-d$y[before & d$y < 0])))
  cap    <- 1.5 * ref
  tall   <- d[before & abs(d$y) > cap, ]
  expect_gt(nrow(tall), 0L)
  gap <- p$layers[[4]]$data
  lab <- p$layers[[5]]$data
  expect_equal(nrow(gap), nrow(tall))
  expect_equal(lab$label, format(abs(tall$y), trim = TRUE))
  expect_true(all(sign(lab$y) == sign(tall$y)))
  expect_true(all(abs(gap$ymin) < cap & abs(gap$ymax) < cap))
})

test_that("split_tall leaves matched bars untouched and below the cap", {
  mh <- tall_mirror()
  p  <- plot(mh, split_tall = TRUE)
  expect_equal(p$layers[[3]]$data, mh$data[mh$data$layer != "Before", ])
  ylim <- p$coordinates$limits$y
  m    <- mh$data$y[mh$data$layer != "Before"]
  expect_true(all(m >= ylim[1] & m <= ylim[2]))
})

test_that("split_tall drops no bar: limits live in the coord, not the scale", {
  mh <- tall_mirror()
  p  <- plot(mh, split_tall = TRUE)
  expect_null(p$scales$get_scales("y")$limits)
  b  <- ggplot2::ggplot_build(p)
  expect_equal(nrow(b$data[[2]]), sum(mh$data$layer == "Before"))
  expect_false(anyNA(b$data[[2]]$ymin))
  expect_false(anyNA(b$data[[2]]$ymax))
})

test_that("split_tall with no tall bar adds empty split layers", {
  mh <- suppressMessages(hv_mirror_hist(sample_mirror_histogram_data(n = 200)))
  p  <- plot(mh, split_tall = TRUE, split_mult = 100)
  expect_equal(nrow(p$layers[[4]]$data), 0L)
  expect_s3_class(ggplot2::ggplot_build(p), "ggplot_built")
})

test_that("plot.hv_mirror_hist validates split arguments", {
  mh <- suppressMessages(hv_mirror_hist(sample_mirror_histogram_data(n = 100)))
  expect_error(plot(mh, split_tall = NA), "split_tall")
  expect_error(plot(mh, split_tall = TRUE, split_mult = 1), "split_mult")
  expect_error(plot(mh, split_mult = "a"), "split_mult")
})

test_that("split_tall gap never covers a matched bar, even with split_mult near 1", {
  near_one <- function(big, small) {
    d <- data.frame(
      prob_t = c(rep(0.975, 100), seq(0.025, 0.925, length.out = 10)),
      tavr   = c(rep(big, 100), rep(small, 10)),
      match  = c(rep(1L, 10), rep(0L, 90), rep(1L, 10))
    )
    suppressMessages(hv_mirror_hist(d))
  }
  for (mh in list(near_one(0L, 1L), near_one(1L, 0L))) {
    p   <- plot(mh, split_tall = TRUE, split_mult = 1.05)
    gap <- p$layers[[4]]$data
    adj <- mh$data[mh$data$layer != "Before", ]
    expect_equal(nrow(gap), 1L)
    in_bin <- adj[abs(adj$x - (gap$xmin + gap$xmax) / 2) < 1e-8, ]
    gap_low <- pmin(abs(gap$ymin), abs(gap$ymax))
    expect_true(all(abs(in_bin$y) < gap_low))
    expect_true(all(abs(adj$y) < gap_low))
  }
})

test_that("split_tall count label sits beyond the gap and grows outward", {
  mh  <- tall_mirror()
  p   <- plot(mh, split_tall = TRUE)
  gap <- p$layers[[4]]$data
  lab <- p$layers[[5]]$data
  expect_true(all(abs(lab$y) > pmax(abs(gap$ymin), abs(gap$ymax))))
  expect_equal(lab$vjust, ifelse(lab$y > 0, 0, 1))
})

test_that("effective_n_by_group is 0, not NaN, for an all-zero-weight group", {
  df <- sample_mirror_histogram_data(40, add_weights = TRUE)
  df$mt_wt[df$tavr == 0] <- 0
  diag <- hv_mirror_hist(df, group_col = "tavr", group_labels = c("A", "B"),
                         weight_col = "mt_wt")$tables$diagnostics
  expect_equal(as.numeric(diag$effective_n_by_group[["0"]]), 0)
  expect_false(any(is.nan(diag$effective_n_by_group)))
})

# ---- which side, and default fills ---------------------------------------

side_data <- function() {
  data.frame(g = rep(c("A", "B"), c(300, 30)),
             p = c(seq(0.5, 1, length.out = 300), seq(0, 0.6, length.out = 30)),
             m = rep(c(1L, 0L), c(20, 310)))
}

test_that("the first of group_levels is drawn above the axis, the second below", {
  mh <- hv_mirror_hist(side_data(), "p", "g", "m",
                       group_levels = c("B", "A"), group_labels = c("B", "A"))
  d <- mh$data
  expect_true(all(d$y[d$group == "B"] >= 0))
  expect_true(all(d$y[d$group == "A"] <= 0))
  expect_equal(sum(d$y[d$group == "B" & d$layer == "Before"]), 30)
  expect_equal(sum(d$y[d$group == "A" & d$layer == "Before"]), -300)
  expect_setequal(unique(d$fill_key[d$group == "B"]), c("before_g0", "matched_g0"))
})

test_that("default fills: everyone white, matched in the arm's group color", {
  mh  <- suppressMessages(hv_mirror_hist(sample_mirror_histogram_data(n = 200)))
  sc  <- ggplot2::ggplot_build(plot(mh))$plot$scales$get_scales("fill")
  pal <- unname(hv_group_palette(c("first", "second")))
  keys <- c("before_g0", "before_g1", "matched_g0", "matched_g1")
  expect_equal(unname(sc$map(keys)), c("white", "white", pal))
})

test_that("default fills in weighted mode: everyone white, weighted in arm color", {
  dta <- sample_mirror_histogram_data(n = 200, add_weights = TRUE)
  mh  <- suppressMessages(hv_mirror_hist(dta, weight_col = "mt_wt"))
  sc  <- ggplot2::ggplot_build(plot(mh))$plot$scales$get_scales("fill")
  pal <- unname(hv_group_palette(c("first", "second")))
  keys <- c("before_g0", "before_g1", "weighted_g0", "weighted_g1")
  expect_equal(unname(sc$map(keys)), c("white", "white", pal))
})

test_that("default fills do not need distinct group labels", {
  mh <- hv_mirror_hist(side_data(), "p", "g", "m",
                       group_levels = c("A", "B"), group_labels = c("Arm", "Arm"))
  expect_s3_class(plot(mh), "ggplot")
})

test_that("a caller's scale_fill_manual replaces the default fills", {
  mh <- suppressMessages(hv_mirror_hist(sample_mirror_histogram_data(n = 200)))
  p  <- suppressMessages(plot(mh) + ggplot2::scale_fill_manual(
    values = c(before_g0 = "gray", before_g1 = "gray",
               matched_g0 = "black", matched_g1 = "black")))
  sc <- ggplot2::ggplot_build(p)$plot$scales$get_scales("fill")
  expect_equal(unname(sc$map(c("before_g0", "matched_g1"))), c("gray", "black"))
})
