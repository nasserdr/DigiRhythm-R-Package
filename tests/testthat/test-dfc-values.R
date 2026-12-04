test_that("a purely daily signal is fully coupled", {
  res <- run_dfc(make_signal(days = 10))$data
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
  skip_known_issue("output")
  res <- run_dfc(make_signal(days = 10, amplitudes = c(0, 0)))$data
  expect_true(all(is.na(res$dfc)))
  expect_identical(res$calculable, rep(FALSE, nrow(res)))
})

test_that("a rhythm above the harmonic cutoff is ignored", {
  skip_known_issue("harmonic cutoff")
  data <- add_rhythm(make_signal(days = 10), period_hours = 24 / 13)
  expect_true(all(run_dfc(data, harm_cutoff = 12)$data$dfc == 1))
})

test_that("the spectrum stops at the cutoff whatever the window length", {
  skip_known_issue("harmonic cutoff")
  for (window in c(3, 7, 10)) {
    spec <- run_dfc(make_signal(days = 12), rolling_window = window)$spec
    expect_equal(max(spec$freq), 12)
  }
})

test_that("the same data in local time and in UTC give the same result", {
  skip_known_issue("local dates")
  expect_equal(
    run_dfc(make_signal(days = 10, tz = "Europe/Zurich"))$data,
    run_dfc(make_signal(days = 10))$data
  )
})
