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

drop_days <- function(data, days) {
  dates <- as.Date(data$datetime, tz = attr(data$datetime, "tzone"))
  data[!dates %in% unique(dates)[days], ]
}
