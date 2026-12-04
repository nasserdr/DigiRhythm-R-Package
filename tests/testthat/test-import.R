write_raw <- function(start, minutes, tz = "CET") {
  time <- seq(as.POSIXct(start, tz = tz), by = 60, length.out = minutes)
  file <- tempfile(fileext = ".csv")
  write.csv(
    data.frame(
      Date = format(time, "%d.%m.%Y"), Time = format(time, "%H:%M:%S"),
      `Motion Index` = 1, Steps = 2, check.names = FALSE
    ),
    file,
    row.names = FALSE
  )
  file
}

test_that("raw data are summed to the requested sampling", {
  data <- import_raw_activity_data(write_raw("2024-03-04 00:00:00", 3 * 1440),
    trim_first_day = FALSE, trim_last_day = FALSE, trim_middle_days = FALSE
  )
  expect_true(is_dgm_friendly(data))
  expect_equal(dgm_periodicity(data)$frequency, 15)
  expect_equal(sum(data$Motion.Index), 3 * 1440)
  expect_equal(sum(data$Steps), 2 * 3 * 1440)
})

test_that("incomplete first and last days are removed by default", {
  data <- import_raw_activity_data(write_raw("2024-03-04 14:00:00", 3 * 1440))
  expect_equal(unique(day_of(data)), as.Date(c("2024-03-05", "2024-03-06")))
})

test_that("an incomplete first day is kept when trimming is off", {
  data <- import_raw_activity_data(write_raw("2024-03-04 14:00:00", 3 * 1440),
    trim_first_day = FALSE
  )
  expect_equal(day_of(data)[1], as.Date("2024-03-04"))
})

test_that("times are converted to the target time zone", {
  data <- import_raw_activity_data(write_raw("2024-03-04 00:00:00", 3 * 1440, tz = "UTC"),
    original_tz = "UTC", target_tz = "Europe/Zurich", trim_first_day = FALSE, trim_last_day = FALSE,
    trim_middle_days = FALSE
  )
  expect_equal(attr(data$datetime, "tzone"), "Europe/Zurich")
  expect_equal(format(data$datetime[1], "%H"), "01")
})

test_that("complete days are imported with all their samples from midnight", {
  data <- import_raw_activity_data(write_raw("2024-03-04 00:00:00", 3 * 1440))
  expect_equal(as.numeric(table(day_of(data))), rep(96, 3))
  expect_equal(format(data$datetime[1], "%H:%M"), "00:00")
})
