run_lsp <- function(data, ...) {
  out <- NULL
  utils::capture.output(out <- lomb_scargle_periodogram(data, plot = FALSE, ...))
  out
}

significant_periods <- function(lsp) {
  lsp$lsp_data$period_hours[lsp$lsp_data$power >= lsp$sig.level.power]
}

test_that("the periodogram returns the spectrum and the significance level", {
  lsp <- run_lsp(make_signal(days = 7))
  expect_named(lsp, c("lsp_data", "sig.level.power", "alpha"))
  expect_true(all(c("power", "frequency_hz", "p_values", "period_hours", "status_harmonic") %in%
    names(lsp$lsp_data)))
})

test_that("the strongest period of a daily signal is 24 hours", {
  lsp <- run_lsp(make_signal(days = 7, amplitudes = c(5, 0)))$lsp_data
  expect_equal(lsp$period_hours[which.max(lsp$power)], 24)
})

test_that("harmonics are labelled up to the cutoff", {
  for (cutoff in c(6, 12)) {
    lsp <- run_lsp(make_signal(days = 7), harm_cutoff = cutoff)$lsp_data
    harmonic <- lsp$period_hours[lsp$status_harmonic == "Harmonic"]
    expect_equal(harmonic, 24 / seq_len(cutoff))
  }
})

test_that("the periods of the signal are significant", {
  expect_true(all(c(24, 12) %in% significant_periods(run_lsp(make_signal(days = 7)))))
})

test_that("noise has no significant period", {
  noise <- make_signal(days = 7, amplitudes = c(0, 0))
  expect_length(significant_periods(run_lsp(noise)), 0)
})

test_that("a cutoff above the sampling limit gives a warning", {
  expect_warning(run_lsp(make_signal(days = 7), harm_cutoff = 60), "using 48")
})

test_that("data that are not digiRhythm friendly are rejected", {
  expect_error(run_lsp(make_signal(days = 7)[, 1, drop = FALSE]), "not digiRhythm friendly")
})

test_that("power does not depend on the calendar date", {
  early <- make_signal(days = 7, start = "2000-01-03")
  late <- make_signal(days = 7, start = "2024-03-04")
  expect_equal(run_lsp(early)$lsp_data$power, run_lsp(late)$lsp_data$power)
  expect_equal(
    run_lsp(early, harm_cutoff = 48)$lsp_data$power,
    run_lsp(late, harm_cutoff = 48)$lsp_data$power
  )
})

test_that("a small sine component at the Nyquist frequency is kept", {
  data <- make_signal(days = 7)
  data$activity <- 0
  data$activity[300] <- 1
  data$datetime[300] <- data$datetime[300] + 0.01
  power <- run_lsp(data, harm_cutoff = 48)$lsp_data
  expect_gt(power$power[which.min(abs(power$period_hours - 0.5))], 0.99)
})

test_that("the periodogram prints nothing", {
  expect_output(lomb_scargle_periodogram(make_signal(days = 7), plot = FALSE), NA)
})

test_that("harmonics beyond the grid of gappy data are not labelled", {
  set.seed(1)
  data <- make_signal(days = 3)
  data <- data[c(1, sort(sample(2:(nrow(data) - 1), 194)), nrow(data)), ]
  res <- suppressMessages(run_lsp(data))$lsp_data
  cpd <- res$frequency_hz[res$status_harmonic == "Harmonic"] * 86400
  expect_equal(cpd, seq_along(cpd))
  expect_lt(max(cpd), 48)
})

test_that("a spectrum too short for any harmonic has no harmonic bin", {
  data <- make_signal(days = 7)
  data <- data[round(seq(1, nrow(data), length.out = 8)), ]
  res <- suppressMessages(run_lsp(data))$lsp_data
  expect_true(all(res$status_harmonic == "Non-Harmonic"))
})

test_that("the plot keeps the whole spectrum when no harmonic is in range", {
  data <- make_signal(days = 7)
  data <- data[round(seq(1, nrow(data), length.out = 8)), ]
  res <- quiet_plot(suppressMessages(lomb_scargle_periodogram(data, plot = TRUE)))
  expect_equal(nrow(ggplot2::last_plot()$data), nrow(res$lsp_data))
})

test_that("the table stops at the cutoff", {
  lsp <- run_lsp(make_signal(days = 7), harm_cutoff = 12)$lsp_data
  expect_equal(max(lsp$frequency_hz) * 86400, 12)
})

test_that("the significant frequencies are labelled", {
  data <- add_rhythm(make_signal(days = 7), 24 / 20.3)
  res <- quiet_plot(suppressMessages(lomb_scargle_periodogram(data)))
  labelled <- ggplot2::last_plot()$layers[[3]]$data
  expect_equal(labelled$period_hours, significant_periods(res))
  expect_true(any(labelled$period_hours < 2))
})

test_that("a periodogram without significant frequency can be drawn", {
  noise <- make_signal(days = 7, amplitudes = c(0, 0))
  expect_no_error(quiet_plot(suppressMessages(lomb_scargle_periodogram(noise))))
})

test_that("both functions use the same significance level by default", {
  expect_equal(formals(lomb_scargle_periodogram)$alpha, formals(dfc)$alpha)
})

test_that("the spectrum is kept when the sampling reaches no harmonic", {
  res <- quiet_plot(suppressMessages(
    lomb_scargle_periodogram(make_signal(days = 7, sampling = 1440), sampling = 1440)
  ))$lsp_data
  expect_equal(nrow(res), 3)
  expect_true(all(res$status_harmonic == "Non-Harmonic"))
})
