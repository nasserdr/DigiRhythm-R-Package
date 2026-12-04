constant_data <- function(days = 6) {
  data <- make_signal(days = days)
  data$activity <- 10
  data
}

by_hour <- function(active) {
  data <- constant_data()
  hour <- as.numeric(format(data$datetime, "%H"))
  data$activity <- ifelse(active(hour), 10, 0)
  data
}

test_that("activity only during the day gives 1", {
  res <- quiet_plot(diurnality(by_hour(function(h) h >= 7 & h < 16), "activity"))$data
  expect_equal(res$diurnality, rep(1, nrow(res)))
})

test_that("activity only at night gives -1", {
  res <- quiet_plot(diurnality(by_hour(function(h) h >= 19 | h < 4), "activity"))$data
  expect_equal(res$diurnality, rep(-1, nrow(res)))
})

test_that("constant activity gives 0 on every day", {
  skip_known_issue("diurnality")
  res <- quiet_plot(diurnality(constant_data(), "activity"))$data
  expect_equal(res$diurnality, rep(0, nrow(res)))
})

test_that("minutes in the day and night times are used", {
  skip_known_issue("diurnality")
  res <- quiet_plot(diurnality(constant_data(), "activity",
    night_time = c("18:30:00", "05:30:00")
  ))$data
  expect_equal(res$diurnality, rep(0, nrow(res)))
})

test_that("a day that ends after the night starts is an error", {
  expect_error(
    quiet_plot(diurnality(constant_data(), "activity", day_time = c("06:00:00", "19:00:00"))),
    "night_time"
  )
})

test_that("custom times give one value per day with a following night", {
  res <- quiet_plot(diurnality_customTimes(df516b_2, "Motion.Index", timedata))$data
  expect_equal(nrow(res), length(unique(day_of(df516b_2))) - 1)
  expect_true(all(abs(res$diurnality) <= 1))
})

test_that("custom times work when a day is missing", {
  skip_known_issue("diurnality")
  data <- drop_days(df516b_2, 10)
  expect_no_error(quiet_plot(diurnality_customTimes(data, "Motion.Index", timedata)))
})
