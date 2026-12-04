in_tempdir <- function(expr) {
  dir <- tempfile()
  dir.create(dir)
  old <- setwd(dir)
  on.exit(setwd(old))
  quiet_plot(expr)
}

plot_args <- list(make_signal(days = 3), "activity", "Activity", "2024-03-04", "2024-03-06")

test_that("the plot functions return a ggplot", {
  expect_s3_class(in_tempdir(do.call(actogram, c(plot_args, list(save = NULL)))), "ggplot")
  expect_s3_class(in_tempdir(do.call(daily_average_activity, c(plot_args, list(save = NULL)))), "ggplot")
  expect_s3_class(in_tempdir(do.call(daily_activity_wrap_plot, c(plot_args, 15, 2))), "ggplot")
})

test_that("the daily average has one value per time of day", {
  res <- in_tempdir(do.call(daily_average_activity, c(plot_args, list(save = NULL))))
  expect_equal(nrow(res$data), 96)
})

test_that("no file is written unless save is given", {
  files <- in_tempdir({
    do.call(actogram, plot_args)
    do.call(daily_average_activity, plot_args)
    do.call(daily_activity_wrap_plot, c(plot_args, 15, 2))
    list.files()
  })
  expect_length(files, 0)
})

test_that("times are shown in the time zone of the data", {
  res <- in_tempdir(do.call(actogram, c(plot_args, list(save = NULL))))
  expect_equal(res$data$time[1], "00:00")
})

test_that("the wrap plot is saved when save is given", {
  skip_if_not(capabilities("tiff") || requireNamespace("ragg", quietly = TRUE))
  files <- in_tempdir({
    do.call(daily_activity_wrap_plot, c(plot_args, 15, 2, save = "wrap"))
    list.files()
  })
  expect_equal(files, "wrap.tiff")
})

test_that("the wrap plot keeps the time of day after a clock change", {
  data <- make_signal(days = 8, start = "2024-03-28", tz = "Europe/Zurich")
  res <- in_tempdir(
    daily_activity_wrap_plot(data, "activity", "Activity", "2024-03-28", "2024-04-03", 15, 2)
  )$data
  expect_equal(res$time2[res$time == "00:00"], rep(1, 7))
})
