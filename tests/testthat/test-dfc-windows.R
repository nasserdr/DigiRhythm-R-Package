test_that("there is one window per possible start day", {
  expect_equal(nrow(run_dfc(make_signal(days = 15))$data), 15 - 7 + 1)
  expect_equal(nrow(run_dfc(make_signal(days = 10), rolling_window = 3)$data), 10 - 3 + 1)
})

test_that("windows run from the first day to the last day", {
  data <- make_signal(days = 15)
  res <- run_dfc(data)$data
  expect_equal(res$from[1], min(day_of(data)))
  expect_equal(res$to[nrow(res)], max(day_of(data)))
  expect_true(all(res$to - res$from == 7 - 1))
})

test_that("the last day of a window is part of it", {
  data <- make_signal(days = 9)
  day7 <- day_of(data) == unique(day_of(data))[7]
  data$activity[day7] <- data$activity[day7] + rnorm(sum(day7), sd = 30)
  expect_lt(run_dfc(data)$data$hp[1], 0.5)
})

test_that("fewer days than the rolling window is an error", {
  expect_error(run_dfc(make_signal(days = 5)), "rolling")
})

test_that("row order of the input does not matter", {
  data <- make_signal(days = 10)
  expect_equal(run_dfc(data[nrow(data):1, ])$data, run_dfc(data)$data)
})

test_that("a row without a timestamp is ignored", {
  data <- make_signal(days = 10)
  broken <- data
  broken$datetime[500] <- NA
  expect_equal(run_dfc(broken)$data, run_dfc(data[-500, ])$data)
})
