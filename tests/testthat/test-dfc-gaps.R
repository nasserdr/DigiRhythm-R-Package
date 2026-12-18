test_that("complete data give no warning", {
  expect_no_warning(
    dfc(make_signal(days = 10, amplitudes = c(0, 0)), "activity",
      plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE
    )
  )
})

test_that("complete windows report their samples and coverage", {
  res <- run_dfc(make_signal(days = 10))$data
  expect_equal(res$samples, rep(7 * 96, nrow(res)))
  expect_equal(res$coverage, rep(1, nrow(res)))
})

test_that("only windows that contain the missing day are left out", {
  data <- make_signal(days = 15)
  missing <- unique(day_of(data))[8]
  complete <- run_dfc(data)$data
  gap <- run_dfc(drop_days(data, 8))$data
  inside <- gap$from <= missing & gap$to >= missing
  expect_true(all(is.na(gap$dfc[inside])))
  expect_equal(gap[!inside, c("dfc", "hp")], complete[!inside, c("dfc", "hp")])
})

test_that("allow_missing_days computes windows with a missing day and warns", {
  data <- drop_days(make_signal(days = 15), 8)
  expect_warning(
    res <- dfc(data, "activity",
      plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE, allow_missing_days = TRUE
    ),
    "missing day"
  )
  expect_false(anyNA(res$data$hp))
})

test_that("an incomplete first day is dropped with a message", {
  data <- make_signal(days = 10)
  second_day <- unique(day_of(data))[2]
  data <- data[day_of(data) >= second_day | format(data$datetime, "%H") >= "14", ]
  expect_message(
    res <- dfc(data, "activity", plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE),
    "incomplete"
  )
  expect_equal(res$data$from[1], second_day)
})

test_that("windows with missing samples are left out unless min_coverage allows them", {
  set.seed(1)
  data <- make_signal(days = 10)
  data <- data[sort(sample(nrow(data), 0.7 * nrow(data))), ]
  expect_warning(
    res <- dfc(data, "activity", plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE),
    "coverage"
  )
  expect_true(all(is.na(res$data$dfc)))
  expect_false(anyNA(run_dfc(data, min_coverage = 0.5)$data$dfc))
})

test_that("days shortened or lengthened by a clock change are complete", {
  data <- make_signal(days = 10, start = "2024-03-27", tz = "Europe/Zurich")
  res <- run_dfc(data)$data
  expect_equal(res$coverage, rep(1, nrow(res)))
  expect_equal(res$samples[1], 7 * 96 - 4)
  expect_false(anyNA(res$dfc))

  data <- make_signal(days = 10, start = "2024-10-23", tz = "Europe/Zurich")
  res <- run_dfc(data)$data
  expect_equal(res$coverage, rep(1, nrow(res)))
  expect_equal(res$samples[1], 7 * 96 + 4)
})

test_that("a clock change at midnight does not leave windows out", {
  for (start in c("2024-09-04", "2024-04-03")) {
    res <- run_dfc(make_signal(days = 10, start = start, tz = "America/Santiago"))$data
    expect_equal(res$coverage, rep(1, nrow(res)))
    expect_false(anyNA(res$dfc))
  }
})

test_that("a day without activity values counts as a missing day", {
  data <- make_signal(days = 15)
  missing <- unique(day_of(data))[8]
  data$activity[day_of(data) == missing] <- NA
  res <- run_dfc(data)$data
  expect_equal(is.na(res$dfc), res$from <= missing & res$to >= missing)
  expect_equal(res$samples[is.na(res$dfc)], rep(6 * 96, sum(is.na(res$dfc))))
})

test_that("a sampling period that does not divide a day is accepted", {
  data <- make_signal(days = 7, sampling = 7)
  res <- run_dfc(data, sampling = 7)$data
  expect_equal(res$coverage, 1)
  expect_false(anyNA(res$dfc))
  expect_true(is.na(run_dfc(data[-700, ], sampling = 7)$data$dfc))
})

test_that("a first day without activity values is dropped with a message", {
  data <- make_signal(days = 10)
  data$activity[day_of(data) == min(day_of(data))] <- NA
  expect_message(
    res <- dfc(data, "activity", plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE),
    "incomplete"
  )
  expect_equal(res$data$from[1], unique(day_of(data))[2])
})

test_that("a window left with a single day is not computed", {
  data <- make_signal(days = 5)
  data$activity[day_of(data) == unique(day_of(data))[3]] <- NA
  res <- run_dfc(data, rolling_window = 2, allow_missing_days = TRUE)$data
  expect_equal(is.na(res$dfc), c(FALSE, TRUE, TRUE, FALSE))
})

test_that("a repeated timestamp does not stand in for a missing sample", {
  data <- make_signal(days = 7)
  data <- data[c(1:299, 301, 301:nrow(data)), ]
  res <- run_dfc(data)$data
  expect_equal(res$samples, 7 * 96 - 1)
  expect_true(is.na(res$dfc))
})
