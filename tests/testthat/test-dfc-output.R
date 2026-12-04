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
  skip_known_issue("output")
  expect_output(
    suppressWarnings(dfc(make_signal(days = 10), "activity",
      plot = FALSE, verbose = FALSE, plot_lsp = FALSE
    )),
    NA
  )
})

test_that("the y axis is not labelled as a percentage", {
  skip_known_issue("output")
  expect_false(identical(run_dfc(make_signal(days = 10))$labels$y, "Percentage"))
})

test_that("the spectrum has named columns with frequencies in cycles per day", {
  skip_known_issue("output")
  window <- 3
  spec <- run_dfc(make_signal(days = 10), rolling_window = window)$spec
  expect_true(all(c("freq", "power", "pvalue") %in% names(spec)))
  expect_equal(spec$freq[window], 1)
})
