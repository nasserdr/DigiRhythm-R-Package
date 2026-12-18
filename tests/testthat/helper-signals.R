make_signal <- function(days = 14, sampling = 15, amplitudes = c(5, 3),
                        noise_sd = 1, start = "2024-03-04", tz = "UTC",
                        seed = 1) {
  set.seed(seed)
  datetime <- seq(as.POSIXct(start, tz = tz), by = sampling * 60,
                  length.out = days * 24 * 60 / sampling)
  hours <- as.numeric(difftime(datetime, datetime[1], units = "hours"))
  activity <- 10 + amplitudes[1] * sin(2 * pi * hours / 24) +
    amplitudes[2] * sin(2 * pi * hours / 12) +
    rnorm(length(hours), sd = noise_sd)
  data.frame(datetime = datetime, activity = activity)
}

add_rhythm <- function(data, period_hours, amplitude = 5) {
  hours <- as.numeric(difftime(data$datetime, data$datetime[1], units = "hours"))
  data$activity <- data$activity + amplitude * sin(2 * pi * hours / period_hours)
  data
}

day_of <- function(data) {
  as.Date(data$datetime, tz = attr(data$datetime, "tzone"))
}

drop_days <- function(data, days) {
  data[!day_of(data) %in% unique(day_of(data))[days], ]
}

quiet <- function(expr) {
  out <- NULL
  utils::capture.output(out <- suppressWarnings(expr))
  out
}

run_dfc <- function(data, ...) {
  quiet(dfc(data, "activity", plot_dfc = FALSE, plot_hp = FALSE, verbose = FALSE, plot_lsp = FALSE, ...))
}

quiet_plot <- function(expr) {
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  quiet(expr)
}
