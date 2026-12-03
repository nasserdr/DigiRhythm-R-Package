test_that("make_signal returns complete days at the requested sampling", {
  data <- make_signal(days = 3)
  expect_equal(nrow(data), 3 * 96)
  expect_true(is_dgm_friendly(data))
})

test_that("drop_days removes whole days", {
  data <- drop_days(make_signal(days = 3), 2)
  expect_equal(nrow(data), 2 * 96)
  expect_equal(length(unique(as.Date(data$datetime))), 2)
})
