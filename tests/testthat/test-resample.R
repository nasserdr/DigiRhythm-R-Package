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
})

test_that("a NULL sampling gives a clear error", {
  skip_known_issue("resample")
  expect_error(resample_dgm(make_signal(days = 2), NULL), "NULL")
})

test_that("hourly data can be resampled", {
  skip_known_issue("resample")
  hourly <- resample_dgm(make_signal(days = 2), 60)
  expect_equal(nrow(resample_dgm(hourly, 120)), nrow(hourly) / 2)
})
