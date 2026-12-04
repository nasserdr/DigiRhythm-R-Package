test_that("a datetime column with numeric activity is accepted", {
  expect_true(is_dgm_friendly(make_signal(days = 3)))
})

test_that("invalid structures are rejected", {
  expect_false(is_dgm_friendly(NULL))
  expect_false(is_dgm_friendly(make_signal(days = 3)[, 1, drop = FALSE]))
})

test_that("a first column that is not a datetime is rejected", {
  skip_known_issue("is_dgm_friendly")
  expect_false(is_dgm_friendly(data.frame(a = 1:3, b = 1:3)))
  expect_false(is_dgm_friendly(data.frame(a = c("x", "y", "z"), b = 1:3)))
})

test_that("a non-numeric activity column is rejected", {
  skip_known_issue("is_dgm_friendly")
  data <- make_signal(days = 3)
  data$activity <- as.character(data$activity)
  expect_false(is_dgm_friendly(data))
})

test_that("less than 2 days is accepted with a warning", {
  skip_known_issue("is_dgm_friendly")
  expect_warning(ok <- is_dgm_friendly(make_signal(days = 1)), "2 days")
  expect_true(ok)
})

test_that("days are counted in the time zone of the data", {
  skip_known_issue("is_dgm_friendly")
  expect_warning(is_dgm_friendly(make_signal(days = 1, tz = "Europe/Zurich")), "2 days")
})

test_that("nothing is printed by default", {
  expect_output(is_dgm_friendly(make_signal(days = 3)), NA)
})
