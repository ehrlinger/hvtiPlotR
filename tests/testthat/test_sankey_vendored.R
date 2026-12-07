# The Sankey layers vendored from ggsankey (R/sankey-vendored.R) must build
# the same layer data ggsankey itself did. fixtures/sankey-reference.rds holds
# ggsankey's output at commit b675d0d, written by data-raw/sankey_reference.R.

built_sankey_layers <- function(flow_fill) {
  dta <- sample_cluster_sankey_data(n = 60, seed = 3)
  sk  <- hv_sankey(dta, cluster_cols = paste0("C", 2:5))
  b   <- ggplot2::ggplot_build(plot(sk, flow_fill = flow_fill))
  # layers: 1 dashed guides, 2 flows, 3 nodes, 4 labels
  lapply(b$data[2:4], function(d) {
    d <- as.data.frame(d)
    d[vapply(d, is.atomic, logical(1L))]
  })
}

for (ff in c("source", "destination")) {
  test_that(paste0("vendored Sankey layers match ggsankey, flow_fill = ", ff), {
    ref <- readRDS(test_path("fixtures", "sankey-reference.rds"))[[ff]]
    got <- built_sankey_layers(ff)
    expect_length(got, length(ref))
    for (i in seq_along(ref)) {
      expect_setequal(names(got[[i]]), names(ref[[i]]))
      expect_equal(got[[i]][names(ref[[i]])], ref[[i]], ignore_attr = TRUE)
    }
  })
}

test_that(".sankey_prepare_params routes flow., node. and bare parameters", {
  p <- .sankey_prepare_params(alpha = 0.4, flow.color = "red",
                              node.color = "black")
  expect_identical(p[[1]], list(alpha = 0.4, color = "red"))
  expect_identical(p[[2]], list(alpha = 0.4, color = "black"))
  empty <- .sankey_prepare_params()
  expect_length(empty[[1]], 0L)
  expect_length(empty[[2]], 0L)
})

test_that("Sankey stats lay out each facet panel on its own", {
  dta <- sample_cluster_sankey_data(n = 60, seed = 3)
  sk  <- hv_sankey(dta, cluster_cols = paste0("C", 2:4))
  p   <- plot(sk)
  # split patients, not rows, so every patient's path stays in one panel;
  # the long data repeats the patients in order once per column
  patient <- (seq_len(nrow(p$data)) - 1L) %% nrow(dta)
  p$data$half <- ifelse(patient %% 2L == 0L, "a", "b")
  b <- ggplot2::ggplot_build(p + ggplot2::facet_wrap(~half))
  nodes <- b$data[[3]]
  expect_setequal(as.character(unique(nodes$PANEL)), c("1", "2"))
  expect_true(all(nodes$freq > 0))
  # each panel's nodes are stacked about zero on their own
  for (pp in split(nodes, nodes$PANEL)) {
    by_x <- split(pp, pp$x)
    for (col in by_x)
      expect_equal(max(col$ymax) + min(col$ymin), 0, tolerance = 1e-8)
  }
})
