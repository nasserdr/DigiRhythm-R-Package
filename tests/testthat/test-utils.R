test_that("the highest harmonic follows the sampling period", {
  expect_equal(highest_possible_harm_cutoff(15), 48)
  expect_equal(highest_possible_harm_cutoff(30), 24)
  expect_equal(highest_possible_harm_cutoff(60), 12)
  expect_equal(highest_possible_harm_cutoff(0.5), 1440)
})

test_that("the sampling period is detected", {
  expect_equal(dgm_periodicity(make_signal(days = 2))$frequency, 15)
})

test_that("the summary counts days in the time zone of the data", {
  data <- make_signal(days = 2, tz = "Europe/Zurich")
  out <- capture.output(df_act_info(data))
  expect_match(out, "contains 2 Days", all = FALSE)
  expect_match(out, paste("Starting date is:", min(day_of(data))), all = FALSE)
})
