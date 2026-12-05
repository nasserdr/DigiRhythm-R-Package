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
  expect_gt(nrow(res), 0)
  expect_equal(res$diurnality, rep(1, nrow(res)))
})

test_that("activity only at night gives -1", {
  res <- quiet_plot(diurnality(by_hour(function(h) h >= 19 | h < 4), "activity"))$data
  expect_gt(nrow(res), 0)
  expect_equal(res$diurnality, rep(-1, nrow(res)))
})

test_that("constant activity gives 0 on every day", {
  res <- quiet_plot(diurnality(constant_data(), "activity"))$data
  expect_equal(res$diurnality, rep(0, nrow(res)))
})

test_that("the last half hour of the night counts as night", {
  data <- by_hour(function(h) h >= 7 & h < 16)
  data$activity[format(data$datetime, "%H:%M") %in% c("05:15", "05:30")] <- 10
  res <- quiet_plot(diurnality(data, "activity", night_time = c("18:30:00", "05:30:00")))$data
  expect_gt(nrow(res), 0)
  expect_true(all(res$diurnality < 1))
})

test_that("a day that ends after the night starts is an error", {
  expect_error(
    quiet_plot(diurnality(constant_data(), "activity", day_time = c("06:00:00", "19:00:00"))),
    "night_time"
  )
})

test_that("custom times give one value per day with a following night", {
  res <- quiet_plot(diurnality_customTimes(df516b_2, "Motion.Index", timedata))$data
  expect_equal(nrow(res), nrow(df516b_2) / 96 - 1)
  expect_true(all(abs(res$diurnality) <= 1))
})

test_that("custom times work when a day is missing", {
  data <- drop_days(df516b_2, 10)
  expect_no_error(quiet_plot(diurnality_customTimes(data, "Motion.Index", timedata)))
})

test_that("the night of a clock change keeps its first hour", {
  data <- make_signal(days = 10, start = "2024-03-27", tz = "Europe/Zurich")
  data$activity <- ifelse(format(data$datetime, "%H") == "18", 10, 0)
  res <- quiet_plot(diurnality(data, "activity"))$data
  expect_equal(res$diurnality, rep(-1, 10))
})
