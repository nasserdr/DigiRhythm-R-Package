test_that("dfc returns a plot that carries the results", {
  res <- run_dfc(make_signal(days = 10))
  expect_s3_class(res, "ggplot")
  expect_true(all(c("from", "to", "dfc", "hp") %in% names(res$data)))
})

test_that("nothing is drawn when both plots are off", {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  grDevices::dev.control(displaylist = "enable")
  run_dfc(make_signal(days = 10))
  expect_length(grDevices::recordPlot()[[1]], 0)
})

test_that("nothing is printed when verbose is off", {
  expect_output(
    suppressWarnings(dfc(make_signal(days = 10), "activity",
      plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE
    )),
    NA
  )
})

test_that("the y axis is not labelled as a percentage", {
  expect_false(identical(run_dfc(make_signal(days = 10))$labels$y, "Percentage"))
})

test_that("the spectrum has named columns with frequencies in cycles per day", {
  window <- 3
  spec <- run_dfc(make_signal(days = 10), rolling_window = window)$spec
  expect_true(all(c("freq", "power", "pvalue") %in% names(spec)))
  expect_equal(spec$freq[window], 1)
})

curves <- function(...) {
  res <- quiet_plot(suppressMessages(
    dfc(make_signal(days = 10), "activity", verbose = FALSE, plot_lsp = FALSE, ...)
  ))
  unname(sapply(res$layers, function(l) rlang::as_label(l$mapping$y)))
}

test_that("each curve has its own argument", {
  expect_equal(curves(), c("dfc", "hp"))
  expect_equal(curves(plot_hp = FALSE), "dfc")
  expect_equal(curves(plot_dfc = FALSE), "hp")
  expect_equal(curves(plot_dfc = FALSE, plot_hp = FALSE), c("dfc", "hp"))
})

test_that("the y axis runs from 0 to 1", {
  res <- run_dfc(make_signal(days = 10))
  expect_equal(ggplot2::ggplot_build(res)$layout$panel_scales_y[[1]]$limits, c(0, 1))
})

test_that("a cutoff above the sampling limit gives one warning that names the cutoff used", {
  warnings <- testthat::capture_warnings(
    res <- dfc(make_signal(days = 10), "activity", harm_cutoff = 60,
      plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE
    )
  )
  expect_length(grep("using 48", warnings), 1)
  expect_equal(max(res$spec$freq), 48)
})
