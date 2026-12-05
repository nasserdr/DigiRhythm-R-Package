#' Computes the Degree of Function coupling (DFC), Harmonic Part (HP) and Weekly
#' Lomb-Scargle Spectrum (LSP Spec) for one variable in an activity dataset.
#' The dataset should be digiRhythm friendly.
#'
#' The computation of DFC/HP/LSP parameters is done using a rolling window. If
#' the rolling window is 7 days, first, we compute the parameters of Days 1-7
#' then, of days 2-8 and so on). For each window of the 7 days, the function
#' will compute the LSP spectrum to determine the power of each frequency. Using
#' Baluev (2008), we will compute the significance of the amplitude of each
#' frequency component and determine whether it is significant or not. Then, we
#' will have all the significant frequencies, whose amplitudes' summation will
#' be denominated as SUMSIG. Among all the available frequencies, some are
#' harmonic (those that correspond to waves of period 24h, 12h, 24h/3, 24h/4,
#' ...). As a result, we will have frequency components that are significant and
#' harmonic, whose powers' summation is called SSH (sum significant and
#' harmonic). The summation of all frequency components is called SUMALL. The
#' three sums include the frequencies up to harm_cutoff cycles per day.
#' Therefore, DFC and HP are computed as follows:
#'
#' DFC <- SSH / SUMSIG
#' HP <- SSH / SUMALL
#'
#'
#' @param data The activity data set.
#' @param activity The name of the activity.
#' @param sampling The sampling period of the data set in minutes.
#' the Lomb Scargle Periodogram is computed.
#' @param alpha The significance level that should be used to determine the
#' significant frequency component.
#' @param harm_cutoff The highest harmonic of 24 hours that is taken into
#' account: the sums behind DFC and HP include the frequencies up to
#' harm_cutoff cycles per day. Default is NULL: the full spectrum up to the
#' limit of the sampling (harmonic 48 for 15 minutes), as in Scheibe et al.
#' (1999) and Berger et al. (2003), with a message. Fuchs et al. (2022) used
#' 13 and Nasser et al. (2025) used 12. HP depends strongly on this choice.
#' @param rolling_window The rolling window used to compute the LSP. Default is
#' 7 days.
#' @param plot if TRUE, the DFC/HP plot will be shown.
#' @param verbose if TRUE, print weekly progress.
#' @param plot_harmonic_part if TRUE, it shows the harmonic part in the DFC plot
#' @param plot_lsp if TRUE, the LSP of each sliding week will be plotted
#' @param min_coverage The share of the expected samples that the days of a
#' window must contain for the window to be computed. Default is 1: a window
#' with any missing sample gets NA. The same threshold decides whether the
#' first and the last day of the data are kept.
#' @param allow_missing_days if TRUE, a window that lacks a whole day is
#' computed from its other days, with a warning. Default is FALSE: it gets NA.
#'
#' @return A ggplot object that shows the DFC and HP of each window. Its `data` element
#' is a data frame with one row per window and the columns `from` and `to`
#' (first and last day of the window), `dfc`, `hp`, `samples` (number of
#' samples in the window), `coverage` (samples divided by the expected number)
#' and `calculable` (FALSE when no frequency is significant, in which case
#' `dfc` is NA; NA for a window that was not computed). A window with missing
#' data has NA for `dfc` and `hp`, see `min_coverage` and `allow_missing_days`.
#' The element `spec` holds the spectrum of each computed window, with the
#' columns `fromtodate`, `sample`, `freq` (cycles per day), `power` and
#' `pvalue`. Days are taken in the time zone of the data, and a day shortened
#' or lengthened by a clock change counts as complete.
#'
#' @references
#' Scheibe, K.-M., Berger, A., Langbein, J., Streich, W. J., & Eichhorn, K.
#' (1999). Comparative analysis of ultradian and circadian behavioural rhythms
#' for diagnosis of biorhythmic state of animals. Biological Rhythm Research,
#' 30(2), 216-233.
#'
#' Berger, A., Scheibe, K.-M., Michaelis, S., & Streich, W. J. (2003).
#' Evaluation of living conditions of free-ranging animals by automated
#' chronobiological analysis of behavior. Behavior Research Methods,
#' Instruments, & Computers, 35(3), 458-466.
#'
#' Fuchs, P., Adrion, F., Shafiullah, A. Z. M., Bruckmaier, R. M., &
#' Umstätter, C. (2022). Detecting ultra- and circadian activity rhythms of
#' dairy cows in automatic milking systems using the degree of functional
#' coupling: a pilot study. Frontiers in Animal Science, 3, 839906.
#'
#' Nasser, H.-R., Cockburn, M., & Schneider, M. (2025). DigiRhythm: An R
#' package for evaluating circadian rhythmicity in animals using the degree of
#' functional coupling. SoftwareX, 30, 102184.
#'
#' @import ggplot2
#' @importFrom lubridate date
#'
#' @export
#' @examples
#' sampling_period <- 15 * 60 # seconds
#' two_weeks <- 2 * 7 * 24 * 60 * 60 # seconds
#' amplitude_24h <- 5
#' amplitude_12h <- 3
#' noise_sd <- 2
#' time_seq <- seq(0, two_weeks, by = sampling_period)
#' time_posix <- as.POSIXct(time_seq, origin = "1970-01-01")
#' sine_24h <- amplitude_24h * sin(2 * pi * time_seq / (24 * 60 * 60))
#' sine_12h <- amplitude_12h * sin(2 * pi * time_seq / (12 * 60 * 60))
#' noise <- rnorm(length(time_seq), mean = 0, sd = noise_sd)
#' data <- sine_24h + sine_12h + noise
#' df <- data.frame(time = time_posix, value = data)
#' names(df) <- c("datetime", "activity")
#' print(str(df))
#' my_lsp <- dfc(df, "activity", alpha = 0.05, harm_cutoff = 12, plot = TRUE)
#######################################################
dfc <- function(
    data,
    activity,
    sampling = 15, # in minutes
    alpha = 0.05,
    harm_cutoff = NULL,
    rolling_window = 7,
    plot = TRUE,
    plot_harmonic_part = TRUE,
    verbose = TRUE,
    plot_lsp = TRUE,
    min_coverage = 1,
    allow_missing_days = FALSE) {

  if (is.null(harm_cutoff)) {
    harm_cutoff <- highest_possible_harm_cutoff(sampling)
    full_spectrum_message(harm_cutoff, sampling)
  }

  data <- as.data.frame(data, row.names = NULL)

  if (verbose) print(utils::head(data))
  if (!is_dgm_friendly(data)) {
    stop("The data is not digiRhythm friendly. type ?is_dgm_friendly in your
         console for more information")
  }

  data <- data[order(data[, 1], na.last = NA), ]
  index_col_date <- length(data) + 1
  data[, index_col_date] <- lubridate::date(data[,1])

  days <- seq(from = data[1,index_col_date],
              to = data[nrow(data), index_col_date],
              by = 1)

  step <- sampling * 60
  grid <- seq(data[1, 1] - ceiling(172800 / step) * step,
              data[nrow(data), 1] + 172800, by = step)
  day_expected <- as.numeric(table(factor(format(lubridate::date(grid)),
                                          levels = format(days))))
  data <- data[!is.na(data[, activity]), ]
  day_samples <- as.numeric(table(factor(
    format(data[!duplicated(data[, 1]), index_col_date]),
    levels = format(days)
  )))
  edge <- unique(c(1, length(days)))
  incomplete <- edge[day_samples[edge] / day_expected[edge] < min_coverage]
  if (length(incomplete) > 0) {
    message("Dropped incomplete day: ",
            paste(format(days[incomplete]), collapse = ", "))
    data <- data[!data[, index_col_date] %in% days[incomplete], ]
    days <- days[-incomplete]
    day_expected <- day_expected[-incomplete]
    day_samples <- day_samples[-incomplete]
  }

  if (length(days) < 2) {
    stop("You need at least 2 days of data to run the Degree of Functional
         Coupling algorithm")
  }


  if (length(days) < rolling_window) {
    stop("The number of rolling widown should be bigger than the number of
         days in the dataset.")
  }

  dfc <- NULL
  spec <- NULL
  from <- NULL

  dfc <- data.frame(
    from = character(),
    to = character(),
    dfc = numeric(),
    hp = numeric(),
    samples = numeric(),
    coverage = numeric(),
    calculable = logical()
  ) # The data frame for DFC

  spec <- data.frame(
    fromtodate = character(),
    sample = numeric(),
    freq = numeric(),
    power = numeric(),
    pvalue = numeric()
  ) # The data frame for SPEC

  used_missing <- days[0]
  skipped <- 0
  n_days_scanned <- length(days) - rolling_window + 1
  if (verbose) print(n_days_scanned)
  for (i in 1:n_days_scanned) {
    index_start_day <- i
    index_end_day <- i + rolling_window - 1

    if (verbose) {
      cat(
        "Processing dates ", format(days[index_start_day]), " until ",
        format(days[index_end_day]), "\n"
      )
    }

    w <- index_start_day:index_end_day
    samples <- sum(day_samples[w])
    coverage <- samples / sum(day_expected[w])
    missing <- days[w][day_samples[w] == 0]
    if (sum(day_samples[w] > 0) < 2 ||
      samples / sum(day_expected[w][day_samples[w] > 0]) < min_coverage ||
      (length(missing) > 0 && !allow_missing_days)) {
      dfc[i, ] <- c(
        format(days[index_start_day]), format(days[index_end_day]),
        NA, NA, samples, coverage, NA
      )
      skipped <- skipped + 1
      next
    }
    used_missing <- c(used_missing, missing)

    # Filtering the next seven days by date (not by index - in case of missing
    # data, filtering by index would make errors)


    data_week <- data[data[, index_col_date] >= days[index_start_day] & data[, index_col_date] <= days[index_end_day], ]

    # Selecting the first column (datetime) and the activity column
    df_var <- data_week %>% select(1, `activity`)
    lsp <- lomb_scargle_periodogram(
      data = df_var,
      alpha = alpha,
      harm_cutoff = harm_cutoff,
      sampling = sampling,
      plot = plot_lsp
    )

    # Computing the p-values for each frequency
    # From timbre: seems they did not take the case where p>0.01 into account
    # p = [1.0 - pow(1.0 - math.exp(-x), 2.0 * nout / ofac) for x in py]


    len <- sum(lsp$lsp_data$frequency_hz * 86400 <= harm_cutoff + 1e-8)

    lsp_data <- lsp$lsp_data[1:len, ]
    harm_power <- lsp_data$power[
      lsp_data$status_harmonic == "Harmonic"
    ] # The harmonic powers

    sumall <- sum(lsp_data$power) # sum of all powers
    ssh <- sum(lsp_data$power[lsp_data$power >= lsp$sig.level.power &
      lsp_data$status_harmonic == "Harmonic"])
    sumsig <- sum(lsp_data$power[which(
      lsp_data$power >= lsp$sig.level.power
    )]) # sum of all significant

    HP <- ssh / sumall
    DFC <- if (sumsig > 0) ssh / sumsig else NA

    spec <- rbind(spec, data.frame(
      fromtodate = rep(paste0(
        format(days[index_start_day]), "_to_",
        format(days[index_end_day])
      ), len),
      sample = 1:len,
      freq = lsp_data$frequency_hz * 86400,
      power = lsp_data$power,
      pvalue = lsp_data$p_values
    ))
    dfc[i, ] <- c(
      format(days[index_start_day]), format(days[index_end_day]),
      DFC, HP, samples, coverage, sumsig > 0
    )
    if (verbose) {
      print(dfc[i, ])
    }
  }
  dfc$from <- as.Date(dfc$from, format("%Y-%m-%d"))
  dfc$to <- as.Date(dfc$to, format("%Y-%m-%d"))
  dfc$dfc <- as.numeric(dfc$dfc)
  dfc$hp <- as.numeric(dfc$hp)
  dfc$samples <- as.numeric(dfc$samples)
  dfc$coverage <- as.numeric(dfc$coverage)
  dfc$calculable <- as.logical(dfc$calculable)

  if (skipped > 0) {
    warning(
      skipped, " of ", nrow(dfc), " windows not computed: a day ",
      "is missing or the coverage is under min_coverage (lowest coverage ",
      round(min(dfc$coverage), 3), "). See min_coverage and allow_missing_days."
    )
  }
  if (length(used_missing) > 0) {
    warning(
      "Windows computed with a missing day: ",
      paste(format(unique(used_missing)), collapse = ", ")
    )
  }

  if (plot_harmonic_part) {
    dfc_plot <- ggplot(dfc, aes(x = from)) +
      geom_line(aes(y = dfc, linetype = "Degree of functional coupling")) +
      geom_line(aes(y = hp, linetype = "Harmonic part")) +
      ylab("Ratio") +
      xlab("Date") +
      theme(
        axis.text.x = element_text(size = rel(1), color = "black"),
        axis.text.y = element_text(size = rel(1), color = "black"),
        panel.background = element_rect(fill = "white"),
        axis.line = element_line(size = 0.5),
        legend.key = element_rect(fill = "white"),
        legend.key.width = unit(0.5, "cm"),
        legend.justification = "left",
        legend.key.size = unit(10, "pt"),
        legend.title = element_blank(),
        legend.position = c(0.7, 0.75),
        plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm")
      )
  } else {
    dfc_plot <- ggplot(dfc, aes(x = from)) +
      geom_line(aes(y = dfc, linetype = "Degree of functional coupling")) +
      ylab("Ratio") +
      xlab("Date") +
      theme(
        axis.text.x = element_text(size = rel(1), color = "black"),
        axis.text.y = element_text(size = rel(1), color = "black"),
        panel.background = element_rect(fill = "white"),
        axis.line = element_line(size = 0.5),
        legend.key = element_rect(fill = "white"),
        legend.key.width = unit(0.5, "cm"),
        legend.justification = "left",
        legend.key.size = unit(10, "pt"),
        legend.title = element_blank(),
        legend.position = c(0.7, 0.75),
        plot.margin = margin(0.5, 0.5, 0.5, 0.5, "cm")
      )
  }
  if (plot) {
    print(dfc_plot)
  }

  dfc_plot$spec <- spec
  return(dfc_plot)
}
