test_that("complete windows report their samples and coverage", {
  skip_known_issue("gaps")
  res <- run_dfc(make_signal(days = 10))$data
  expect_equal(res$samples, rep(7 * 96, nrow(res)))
  expect_equal(res$coverage, rep(1, nrow(res)))
})

test_that("only windows that contain the missing day are left out", {
  skip_known_issue("gaps")
  data <- make_signal(days = 15)
  missing <- unique(day_of(data))[8]
  complete <- run_dfc(data)$data
  gap <- run_dfc(drop_days(data, 8))$data
  inside <- gap$from <= missing & gap$to >= missing
  expect_true(all(is.na(gap$dfc[inside])))
  expect_equal(gap[!inside, c("dfc", "hp")], complete[!inside, c("dfc", "hp")])
})

test_that("allow_missing_days computes windows with a missing day and warns", {
  skip_known_issue("gaps")
  data <- drop_days(make_signal(days = 15), 8)
  expect_warning(
    res <- dfc(data, "activity",
      plot = FALSE, verbose = FALSE, plot_lsp = FALSE, allow_missing_days = TRUE
    ),
    "missing day"
  )
  expect_false(anyNA(res$data$hp))
})

test_that("an incomplete first day is dropped with a message", {
  skip_known_issue("gaps")
  data <- make_signal(days = 10)
  second_day <- unique(day_of(data))[2]
  data <- data[day_of(data) >= second_day | format(data$datetime, "%H") >= "14", ]
  expect_message(
    res <- dfc(data, "activity", plot = FALSE, verbose = FALSE, plot_lsp = FALSE),
    "incomplete"
  )
  expect_equal(res$data$from[1], second_day)
})

test_that("low coverage gives a warning", {
  skip_known_issue("gaps")
  data <- make_signal(days = 10)
  data <- data[sort(sample(nrow(data), 0.7 * nrow(data))), ]
  expect_warning(
    dfc(data, "activity", plot = FALSE, verbose = FALSE, plot_lsp = FALSE),
    "coverage"
  )
})
