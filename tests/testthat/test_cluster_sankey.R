# tests/testthat/test_cluster_sankey.R
#
# Test suite for cluster-sankey-plot.R:
#   sample_cluster_sankey_data, cluster_sankey_plot
#
library(testthat)
library(ggplot2)

# ============================================================================
# sample_cluster_sankey_data
# ============================================================================

test_that("sample_cluster_sankey_data returns a data frame", {
  df <- sample_cluster_sankey_data(n = 100, seed = 1)
  expect_true(is.data.frame(df))
})

test_that("sample_cluster_sankey_data returns n rows", {
  df <- sample_cluster_sankey_data(n = 150, seed = 1)
  expect_equal(nrow(df), 150L)
})

test_that("sample_cluster_sankey_data has columns C2 through C9", {
  df <- sample_cluster_sankey_data(n = 100, seed = 1)
  expected_cols <- paste0("C", 2:9)
  expect_true(all(expected_cols %in% names(df)))
})

test_that("sample_cluster_sankey_data all columns are factors", {
  df <- sample_cluster_sankey_data(n = 100, seed = 1)
  are_factors <- sapply(df, is.factor)
  expect_true(all(are_factors))
})

test_that("sample_cluster_sankey_data C2 has exactly 2 levels", {
  df <- sample_cluster_sankey_data(n = 200, seed = 1)
  expect_equal(nlevels(df$C2), 2L)
})

test_that("sample_cluster_sankey_data C9 has exactly 9 levels", {
  df <- sample_cluster_sankey_data(n = 200, seed = 1)
  expect_equal(nlevels(df$C9), 9L)
})

test_that("sample_cluster_sankey_data each Ck has exactly k levels", {
  df <- sample_cluster_sankey_data(n = 300, seed = 42)
  for (k in 2:9) {
    col <- paste0("C", k)
    expect_equal(nlevels(df[[col]]), k,
                 label = sprintf("nlevels(C%d) == %d", k, k))
  }
})

test_that("sample_cluster_sankey_data C2 assignment is consistent with C9 merge tree", {
  df <- sample_cluster_sankey_data(n = 500, seed = 42)
  # All patients assigned C9 cluster A should have C2 = A
  a_rows <- df[df$C9 == "A", ]
  expect_true(all(as.character(a_rows$C2) == "A"))
  # All patients assigned C9 cluster B should have C2 = B
  b_rows <- df[df$C9 == "B", ]
  expect_true(all(as.character(b_rows$C2) == "B"))
})

test_that("sample_cluster_sankey_data no missing values", {
  df    <- sample_cluster_sankey_data(n = 200, seed = 1)
  has_na <- any(sapply(df, anyNA))
  expect_false(has_na)
})

test_that("sample_cluster_sankey_data is reproducible with same seed", {
  df1 <- sample_cluster_sankey_data(n = 100, seed = 7)
  df2 <- sample_cluster_sankey_data(n = 100, seed = 7)
  expect_identical(df1, df2)
})

test_that("sample_cluster_sankey_data differs across seeds", {
  df1 <- sample_cluster_sankey_data(n = 200, seed = 1)
  df2 <- sample_cluster_sankey_data(n = 200, seed = 2)
  expect_false(identical(df1, df2))
})

test_that("sample_cluster_sankey_data custom probs shifts cluster distribution", {
  # Give all weight to cluster A: expect almost all C2 rows to be "A"
  probs_a <- c(B = 0, F = 0, H = 0, D = 0, I = 0, C = 0, E = 0, G = 0, A = 1)
  df <- sample_cluster_sankey_data(n = 200, probs = probs_a, seed = 1)
  expect_true(all(as.character(df$C2) == "A"))
})

# ============================================================================
# hv_sankey + plot.hv_sankey
# ============================================================================

test_that("hv_sankey returns an hv_data object", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  expect_s3_class(hv_sankey(dta), "hv_data")
})

test_that("plot(hv_sankey) returns a ggplot (all K = 2:9)", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  expect_s3_class(plot(hv_sankey(dta)), "ggplot")
})

test_that("plot(hv_sankey) layers carry data, including the reference lines", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  # The dashed vlines are mapped to the data here, not to a literal xintercept,
  # so they are held to the same standard as the flows they mark.
  expect_plot_has_data(plot(hv_sankey(dta)),
                       geoms = c("GeomVline", "GeomPolygon", "GeomRect"))
})

test_that("plot(hv_sankey) works with a subset of cluster columns", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  expect_s3_class(
    plot(hv_sankey(dta, cluster_cols = c("C2", "C3", "C4"))),
    "ggplot"
  )
})

test_that("plot(hv_sankey) is composable with + operator", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  p   <- plot(hv_sankey(dta)) + ggplot2::labs(x = "Number of clusters (K)")
  expect_s3_class(p, "ggplot")
  expect_equal(p$labels$x, "Number of clusters (K)")
})

test_that("plot(hv_sankey) is composable with theme_hv_manuscript()", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  p   <- plot(hv_sankey(dta)) + theme_hv_manuscript()
  expect_s3_class(p, "ggplot")
})

test_that("hv_sankey errors when data is not a data frame", {
  skip_if_not_installed("ggsankey")
  expect_error(
    hv_sankey(list(C2 = "A", C3 = "A")),
    "data.frame|data frame"
  )
})

test_that("hv_sankey errors when cluster_cols has fewer than 2 elements", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 50, seed = 1)
  expect_error(
    hv_sankey(dta, cluster_cols = "C2"),
    "at least 2|at least two|fewer than"
  )
})

test_that("hv_sankey errors when a cluster column is absent from data", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 50, seed = 1)
  expect_error(
    hv_sankey(dta, cluster_cols = c("C2", "nonexistent")),
    "not found|not a column|not in"
  )
})

# ============================================================================
# Lineage-preserving node order (.derive_node_order) and defaults
# ============================================================================

test_that("hv_sankey long data has no NA nodes and covers all 9 labels", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 300, seed = 42)
  sn  <- hv_sankey(dta)
  expect_false(anyNA(sn$data$node))
  # next_node is NA only on the final column (no successor); earlier cols clean
  non_terminal <- sn$data[!is.na(sn$data$next_x), ]
  expect_false(anyNA(non_terminal$next_node))
  expect_setequal(sn$meta$node_levels, LETTERS[1:9])
})

test_that(".derive_node_order reproduces the canonical AVSD lineage order", {
  dta <- sample_cluster_sankey_data(n = 2000, seed = 42)
  expect_identical(
    .derive_node_order(dta, paste0("C", 2:9)),
    c("B", "F", "H", "D", "I", "C", "E", "G", "A")
  )
})

test_that("explicit node_levels missing an observed label errors", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 200, seed = 1)
  expect_error(
    hv_sankey(dta, node_levels = LETTERS[1:8]),   # drops "I"
    "cover all observed|missing"
  )
})

test_that("complete explicit node_levels is used verbatim", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 200, seed = 1)
  lev <- c("A", "B", "C", "D", "E", "F", "G", "H", "I")
  sn  <- hv_sankey(dta, node_levels = lev)
  expect_identical(sn$meta$node_levels, lev)
})

test_that("default node_colours map Tol muted in node_levels order", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 200, seed = 1)
  sn  <- hv_sankey(dta)
  expect_identical(names(sn$meta$node_colours), sn$meta$node_levels)
  expect_equal(unname(sn$meta$node_colours[1]), "#AA4499")  # Tol muted purple
})

test_that("a partial named node_colors overrides only the labels it names", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 200, seed = 1)
  base <- hv_sankey(dta)$meta$node_colors
  sn   <- hv_sankey(dta, node_colors = c(G = "#CC79A7", F = "#E69F00"))
  cols <- sn$meta$node_colors
  expect_identical(names(cols), sn$meta$node_levels)
  expect_equal(unname(cols[c("G", "F")]), c("#CC79A7", "#E69F00"))
  keep <- setdiff(names(cols), c("G", "F"))
  expect_identical(cols[keep], base[keep])
  fills <- unlist(lapply(ggplot2::ggplot_build(plot(sn))$data, function(l) l$fill))
  expect_true(all(stats::na.omit(fills) %in% cols))  # no unmapped (NA-fill) nodes
})

test_that("a full named node_colors past nine labels does not warn", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 200, seed = 1)
  dta$C9    <- as.character(dta$C9)
  dta$C9[1] <- "J"  # a tenth label, one past the default palette
  lev  <- sort(unique(unlist(lapply(dta[paste0("C", 2:9)], as.character))))
  expect_length(lev, 10L)
  full <- stats::setNames(rep("#999999", length(lev)), lev)
  expect_no_warning(hv_sankey(dta, node_colors = full))
})

# ============================================================================
# plot.hv_sankey styling arguments
# ============================================================================

test_that("flow_alpha and label_alpha reach the corresponding layers", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  p   <- plot(hv_sankey(dta), flow_alpha = 0.4, label_alpha = 0.2)
  alphas <- vapply(p$layers, function(l) {
    a <- l$aes_params$alpha
    if (is.null(a)) NA_real_ else a
  }, numeric(1L))
  expect_true(0.4 %in% alphas)   # geom_vline + geom_sankey
  expect_true(0.2 %in% alphas)   # geom_sankey_label
})

test_that("deprecated alpha sets both alphas and warns", {
  skip_if_not_installed("ggsankey")
  local_fresh_deprecations()
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  expect_warning(p <- plot(hv_sankey(dta), alpha = 0.7), "deprecated",
                 class = "hvtiPlotR_deprecated")
  alphas <- vapply(p$layers, function(l) {
    a <- l$aes_params$alpha
    if (is.null(a)) NA_real_ else a
  }, numeric(1L))
  expect_true(all(c(0.7) %in% alphas))
  expect_false(any(c(0.5, 0.3) %in% alphas))
})

test_that("group_labels produce milestone x-axis labels for listed columns", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  p   <- plot(
    hv_sankey(dta),
    group_labels = c(C2 = "2 groups", C7 = "5 groups")
  )
  x_scale <- p$scales$get_scales("x")
  expect_true("C2\n2 groups" %in% x_scale$labels)
  expect_true("C7\n5 groups" %in% x_scale$labels)
  expect_true("C3" %in% x_scale$labels)  # unlisted column stays bare
})

test_that("x scale leaves room right of the last column, growing with columns", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  right_add <- function(p) {
    e <- p$scales$get_scales("x")$expand
    c(left = e[2], right = e[4])
  }
  e8 <- right_add(plot(hv_sankey(dta)))
  e2 <- right_add(plot(hv_sankey(dta, cluster_cols = c("C2", "C3"))))
  expect_equal(unname(e8["left"]), 0.3)
  expect_equal(unname(e8["right"]), 0.12 * (8 - 0.7))
  expect_equal(unname(e2["right"]), 0.3)  # floor for few columns
  # a larger label needs more room
  e8_big <- right_add(plot(hv_sankey(dta), label_size = 12))
  expect_gt(e8_big[["right"]], e8[["right"]])
})

test_that("y axis is dropped and stays dropped under a complete theme", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  p   <- plot(hv_sankey(dta))
  expect_null(p$labels$y)
  for (pp in list(p, p + theme_hv_manuscript(), p + theme_hv_poster())) {
    g <- ggplot2::ggplotGrob(pp)
    y_grobs <- g$grobs[g$layout$name %in% c("axis-l", "ylab-l")]
    expect_length(y_grobs, 2L)
    for (yg in y_grobs) expect_s3_class(yg, "zeroGrob")
  }
  # the x axis is still drawn
  gx <- ggplot2::ggplotGrob(p + theme_hv_manuscript())
  expect_false(inherits(gx$grobs[[which(gx$layout$name == "axis-b")]],
                        "zeroGrob"))
})

test_that(".derive_node_order drops NA and covers all observed labels", {
  dta <- data.frame(
    C2 = c("A", "B", "A", NA),
    C3 = c("A", "B", "C", "B"),
    stringsAsFactors = FALSE
  )
  ord <- .derive_node_order(dta, c("C2", "C3"))
  expect_false(anyNA(ord))
  expect_setequal(ord, c("A", "B", "C"))  # every non-NA label covered
})

test_that("plot.hv_sankey errors on unnamed group_labels", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  expect_error(
    plot(hv_sankey(dta), group_labels = c("2 groups", "5 groups")),
    "named"
  )
})

test_that("plot.hv_sankey warns on group_labels names matching no column", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  expect_warning(
    plot(hv_sankey(dta), group_labels = c(C2 = "2 groups", CX = "nope")),
    "match no cluster"
  )
})

# ============================================================================
# plot.hv_sankey flow_fill
# ============================================================================

# Built flow and node layers, found by geom rather than by position.
sankey_built_layers <- function(p) {
  b     <- ggplot2::ggplot_build(p)
  geoms <- vapply(p$layers, function(l) class(l$geom)[1L], character(1L))
  list(flow = b$data[[which(geoms == "GeomPolygon")]],
       node = b$data[[which(geoms == "GeomRect")]])
}

# For each flow ribbon, the fill of the node box at its start or end.
sankey_end_node_fill <- function(flow, node, end = c("start", "end")) {
  end <- match.arg(end)
  vapply(split(flow, flow$group), function(g) {
    if (end == "end") {
      xe <- g$xmin_end[1L]
      ye <- (g$flow_end_ymax[1L] + g$flow_end_ymin[1L]) / 2
      box <- node[abs(node$xmin - xe) < 1e-8 & node$ymin <= ye & node$ymax >= ye, ]
    } else {
      xe <- g$xmax[1L]
      ye <- (g$flow_start_ymax[1L] + g$flow_start_ymin[1L]) / 2
      box <- node[abs(node$xmax - xe) < 1e-8 & node$ymin <= ye & node$ymax >= ye, ]
    }
    if (nrow(box) != 1L) NA_character_ else box$fill
  }, character(1L))
}

sankey_flow_fill <- function(flow) {
  vapply(split(flow$fill, flow$group), `[`, character(1L), 1L)
}

test_that("default flow_fill colors each ribbon by the node it leaves", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 300, seed = 42)
  ly  <- sankey_built_layers(plot(hv_sankey(dta)))
  expect_identical(sankey_flow_fill(ly$flow),
                   sankey_end_node_fill(ly$flow, ly$node, "start"))
})

test_that("flow_fill = 'source' is the default and leaves the plot unchanged", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 300, seed = 42)
  sn  <- hv_sankey(dta)
  a   <- sankey_built_layers(plot(sn))
  b   <- sankey_built_layers(plot(sn, flow_fill = "source"))
  expect_identical(a, b)
})

test_that("flow_fill = 'destination' colors each ribbon by the node it enters", {
  skip_if_not_installed("ggsankey")
  dta  <- sample_cluster_sankey_data(n = 300, seed = 42)
  sn   <- hv_sankey(dta)
  src  <- sankey_built_layers(plot(sn))
  dst  <- sankey_built_layers(plot(sn, flow_fill = "destination"))
  fill <- sankey_flow_fill(dst$flow)
  expect_false(anyNA(fill))
  expect_identical(fill, sankey_end_node_fill(dst$flow, dst$node, "end"))
  # A ribbon that changes cluster now takes a different color than before
  expect_false(identical(fill, sankey_flow_fill(src$flow)))
  # Ribbon geometry and node boxes are untouched; only the flow fill moves
  expect_identical(dst$node, src$node)
  expect_identical(dst$flow[setdiff(names(dst$flow), "fill")],
                   src$flow[setdiff(names(src$flow), "fill")])
})

test_that("flow_fill = 'destination' plot carries data in every layer", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  expect_plot_has_data(plot(hv_sankey(dta), flow_fill = "destination"),
                       geoms = c("GeomVline", "GeomPolygon", "GeomRect"))
})

test_that("flow_fill = 'destination' works on a column subset with a custom palette", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 200, seed = 1)
  sn  <- hv_sankey(dta, cluster_cols = c("C3", "C4", "C5"),
                   node_colors = c(A = "#000000", B = "#FFFFFF"))
  ly  <- sankey_built_layers(plot(sn, flow_fill = "destination"))
  expect_identical(sankey_flow_fill(ly$flow),
                   sankey_end_node_fill(ly$flow, ly$node, "end"))
})

test_that("an unknown flow_fill is an error", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  expect_error(plot(hv_sankey(dta), flow_fill = "target"), "should be one of")
})

test_that("destination stat fails loudly when ggsankey's flow count does not match", {
  # A stand-in parent that drops every flow, as an incompatible ggsankey might
  base <- ggplot2::ggproto("StatNoFlows", ggplot2::Stat,
                           setup_data = function(data, params) data[0L, , drop = FALSE])
  st   <- hvtiPlotR:::.sankey_dest_flow_stat(base)
  dat  <- data.frame(PANEL = factor(1), x = 1, next_x = 2, node = "A", next_node = "B")
  expect_error(st$setup_data(dat, list()), "not supported")
})

# ---------------------------------------------------------------------------
# print.hv_sankey coverage
# ---------------------------------------------------------------------------

test_that("print.hv_sankey produces <hv_sankey> header", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  obj <- hv_sankey(dta)
  expect_output(print(obj), "<hv_sankey>")
})

test_that("print.hv_sankey returns x invisibly", {
  skip_if_not_installed("ggsankey")
  dta <- sample_cluster_sankey_data(n = 100, seed = 1)
  obj <- hv_sankey(dta)
  ret <- withVisible(print(obj))
  expect_false(ret$visible)
  expect_identical(ret$value, obj)
})
