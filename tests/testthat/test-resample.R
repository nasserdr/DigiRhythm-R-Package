test_that("resampling sums the activity into wider bins", {
  data <- make_signal(days = 2)
  for (sampling in c(30, 60)) {
    res <- resample_dgm(data, sampling)
    expect_equal(nrow(res), nrow(data) * 15 / sampling)
    expect_equal(sum(res$activity), sum(data$activity))
  }
})

test_that("invalid samplings are rejected", {
  data <- make_signal(days = 2)
  expect_error(resample_dgm(data, 20), "multiple")
  expect_error(resample_dgm(data, 5))
  expect_error(resample_dgm(data, 30 - 1e-9), "whole number")
  seconds <- data.frame(
    datetime = seq(as.POSIXct("2024-01-01", tz = "UTC"), by = 1, length.out = 600),
    activity = 1
  )
  expect_error(resample_dgm(seconds, 1.5), "whole number")
})

test_that("a NULL sampling gives a clear error", {
  expect_error(resample_dgm(make_signal(days = 2), NULL), "NULL")
})

test_that("hourly data can be resampled", {
  hourly <- resample_dgm(make_signal(days = 2), 60)
  expect_equal(nrow(resample_dgm(hourly, 120)), nrow(hourly) / 2)
})

test_that("data sampled in seconds can be resampled", {
  for (seconds in c(1, 2, 5, 10)) {
    data <- data.frame(
      datetime = seq(as.POSIXct("2024-01-01", tz = "UTC"),
        by = seconds, length.out = 7200 / seconds
      ),
      activity = 1
    )
    res <- resample_dgm(data, 15)
    expect_equal(res$activity, rep(900 / seconds, 8))
  }
})
