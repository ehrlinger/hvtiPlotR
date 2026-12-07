library(testthat)

test_that("ggsankey is vendored, not a dependency or a remote", {
  path <- system.file("DESCRIPTION", package = "hvtiPlotR")
  description <- read.dcf(path)
  fields <- intersect(c("Depends", "Imports", "Suggests", "LinkingTo"),
                      colnames(description))
  deps <- unlist(strsplit(description[1L, fields], ","))
  deps <- sub("[ (].*$", "", trimws(deps))

  expect_false("ggsankey" %in% deps)
  # hvtiRpropensity (Suggests) is not on CRAN: Remotes is what remotes and
  # pak read for install_github(dependencies = TRUE), and
  # Additional_repositories is what install.packages() and R CMD check read
  remotes <- trimws(strsplit(description[1L, "Remotes"], ",")[[1L]])
  expect_identical(remotes, "ehrlinger/hvtiRpropensity")
  expect_match(description[1L, "Additional_repositories"],
               "https://ehrlinger.r-universe.dev", fixed = TRUE)
})

test_that("the vendored Sankey code's MIT notice ships with the package", {
  path <- system.file("COPYRIGHTS", package = "hvtiPlotR")
  expect_true(nzchar(path))
  txt <- readLines(path)
  expect_true(any(grepl("Copyright (c) 2021 David Sjoberg", txt, fixed = TRUE)))
})
