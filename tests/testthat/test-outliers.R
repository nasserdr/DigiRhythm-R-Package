outlier_data <- function(activity) {
  data.frame(datetime = make_signal(days = 1)$datetime[seq_along(activity)], activity = activity)
}

test_that("data without outliers are unchanged", {
  data <- outlier_data(1:10)
  expect_equal(remove_activity_outliers(data), data)
})

test_that("an outlier is replaced by the mean of the other values", {
  skip_known_issue("outliers")
  cleaned <- remove_activity_outliers(outlier_data(c(1:10, 1000)))
  expect_equal(cleaned$activity, c(1:10, 5.5))
})

test_that("missing values are kept and do not stop the cleaning", {
  skip_known_issue("outliers")
  cleaned <- remove_activity_outliers(outlier_data(c(1, 2, NA, 4:10, 1000)))
  expect_true(is.na(cleaned$activity[3]))
  expect_equal(cleaned$activity[11], mean(c(1, 2, 4:10)))
})
