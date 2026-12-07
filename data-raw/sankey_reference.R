# Reference output for the Sankey code vendored from ggsankey
# (R/sankey-vendored.R). Run once, from the package root, with
# davidsjoberg/ggsankey at b675d0d5144b1b5758d3b2b41e86ceee66a1e071
# installed and hvtiPlotR at a commit that still calls ggsankey (8ca2c318).
# It records the built layer data of plot.hv_sankey(), source and
# destination fill, which test_sankey_vendored.R compares the vendored
# stats against.
stopifnot(packageDescription("ggsankey")$GithubSHA1 ==
            "b675d0d5144b1b5758d3b2b41e86ceee66a1e071")
pkgload::load_all(quiet = TRUE)
dta <- sample_cluster_sankey_data(n = 60, seed = 3)
sk  <- hv_sankey(dta, cluster_cols = paste0("C", 2:5))
ref <- lapply(c(source = "source", destination = "destination"), function(ff) {
  b <- ggplot2::ggplot_build(plot(sk, flow_fill = ff))
  # layers: 1 dashed guides, 2 flows, 3 nodes, 4 labels
  lapply(b$data[2:4], function(d) {
    d <- as.data.frame(d)
    d[vapply(d, function(col) is.atomic(col), logical(1L))]
  })
})
saveRDS(ref, "tests/testthat/fixtures/sankey-reference.rds",
        compress = "xz", version = 3)
