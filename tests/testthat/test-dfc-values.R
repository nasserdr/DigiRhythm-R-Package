test_that("a purely daily signal is fully coupled", {
  res <- run_dfc(make_signal(days = 10), harm_cutoff = 12)$data
  expect_true(all(res$dfc == 1))
  expect_true(all(res$hp > 0.95))
})

test_that("an equally strong non-harmonic rhythm halves the coupling", {
  data <- add_rhythm(make_signal(days = 10, amplitudes = c(5, 0)), period_hours = 16.8)
  expect_true(all(abs(run_dfc(data)$data$dfc - 0.5) < 0.1))
})

test_that("hp never exceeds dfc and both stay between 0 and 1", {
  res <- run_dfc(setNames(df516b_2[, 1:2], c("datetime", "activity")))$data
  ok <- !is.na(res$dfc)
  expect_true(all(res$hp[ok] <= res$dfc[ok]))
  expect_true(all(res$dfc[ok] >= 0 & res$dfc[ok] <= 1))
  expect_true(all(res$hp >= 0))
})

test_that("noise is flagged as not calculable", {
  res <- run_dfc(make_signal(days = 10, amplitudes = c(0, 0)))$data
  expect_true(all(is.na(res$dfc)))
  expect_identical(res$calculable, rep(FALSE, nrow(res)))
})

test_that("a rhythm above the harmonic cutoff is ignored", {
  data <- add_rhythm(make_signal(days = 10), period_hours = 24 / 13)
  expect_true(all(run_dfc(data, harm_cutoff = 12)$data$dfc == 1))
})

test_that("the spectrum stops at the cutoff whatever the window length", {
  for (window in c(3, 7, 10)) {
    spec <- run_dfc(make_signal(days = 12), rolling_window = window, harm_cutoff = 12)$spec
    expect_equal(max(spec$freq), 12)
  }
})

test_that("the same data in local time and in UTC give the same result", {
  expect_equal(
    run_dfc(make_signal(days = 10, tz = "Europe/Zurich"))$data,
    run_dfc(make_signal(days = 10))$data
  )
})

test_that("the full spectrum is used by default, with a message", {
  data <- make_signal(days = 8)
  expect_message(
    res <- dfc(data, "activity", plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE),
    "harmonic 48.*Scheibe"
  )
  expect_equal(max(res$spec$freq), 48)
  expect_no_message(
    dfc(data, "activity", harm_cutoff = 12, plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE)
  )
})

test_that("hp falls when the cutoff rises and dfc stays", {
  data <- make_signal(days = 8)
  low <- run_dfc(data, harm_cutoff = 12)$data
  full <- run_dfc(data)$data
  expect_true(all(full$hp < low$hp))
  expect_equal(full$dfc, low$dfc)
})
