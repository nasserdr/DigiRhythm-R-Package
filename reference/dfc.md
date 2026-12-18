# Computes the Degree of Function coupling (DFC), Harmonic Part (HP) and Weekly Lomb-Scargle Spectrum (LSP Spec) for one variable in an activity dataset. The dataset should be digiRhythm friendly.

The computation of DFC/HP/LSP parameters is done using a rolling window.
If the rolling window is 7 days, first, we compute the parameters of
Days 1-7 then, of days 2-8 and so on). For each window of the 7 days,
the function will compute the LSP spectrum to determine the power of
each frequency. Using Baluev (2008), we will compute the significance of
the amplitude of each frequency component and determine whether it is
significant or not. Then, we will have all the significant frequencies,
whose amplitudes' summation will be denominated as SUMSIG. Among all the
available frequencies, some are harmonic (those that correspond to waves
of period 24h, 12h, 24h/3, 24h/4, ...). As a result, we will have
frequency components that are significant and harmonic, whose powers'
summation is called SSH (sum significant and harmonic). The summation of
all frequency components is called SUMALL. The three sums include the
frequencies up to harm_cutoff cycles per day. Therefore, DFC and HP are
computed as follows:

## Usage

``` r
dfc(
  data,
  activity,
  sampling = 15,
  alpha = 0.05,
  harm_cutoff = NULL,
  rolling_window = 7,
  plot_dfc = TRUE,
  plot_hp = TRUE,
  verbose = TRUE,
  plot_lsp = TRUE,
  min_coverage = 1,
  allow_missing_days = FALSE
)
```

## Arguments

- data:

  The activity data set.

- activity:

  The name of the activity.

- sampling:

  The sampling period of the data set in minutes. the Lomb Scargle
  Periodogram is computed.

- alpha:

  The significance level that should be used to determine the
  significant frequency component.

- harm_cutoff:

  The highest harmonic of 24 hours that is taken into account: the sums
  behind DFC and HP include the frequencies up to harm_cutoff cycles per
  day. Default is NULL: the full spectrum up to the limit of the
  sampling (harmonic 48 for 15 minutes), as in Scheibe et al. (1999) and
  Berger et al. (2003), with a message. Fuchs et al. (2022) used 13 and
  Nasser et al. (2025) used 12. HP depends strongly on this choice.

- rolling_window:

  The rolling window used to compute the LSP. Default is 7 days.

- plot_dfc:

  if TRUE, the DFC of all windows is plotted.

- plot_hp:

  if TRUE, the HP of all windows is plotted, in the same figure as the
  DFC when both are TRUE.

- verbose:

  if TRUE, print weekly progress.

- plot_lsp:

  if TRUE, the periodogram of each window is plotted, up to harm_cutoff.
  This does not depend on plot_dfc and plot_hp.

- min_coverage:

  The share of the expected samples that the days of a window must
  contain for the window to be computed. Default is 1: a window with any
  missing sample gets NA. The same threshold decides whether the first
  and the last day of the data are kept.

- allow_missing_days:

  if TRUE, a window that lacks a whole day is computed from its other
  days, with a warning. Default is FALSE: it gets NA.

## Value

A ggplot object with the curves chosen by `plot_dfc` and `plot_hp`, or
with both curves when both are FALSE and nothing is drawn. Its `data`
element is a data frame with one row per window and the columns `from`
and `to` (first and last day of the window), `dfc`, `hp`, `samples`
(number of samples in the window), `coverage` (samples divided by the
expected number) and `calculable` (FALSE when no frequency is
significant, in which case `dfc` is NA; NA for a window that was not
computed). A window with missing data has NA for `dfc` and `hp`, see
`min_coverage` and `allow_missing_days`. The element `spec` holds the
spectrum of each computed window, with the columns `fromtodate`,
`sample`, `freq` (cycles per day), `power` and `pvalue`. Days are taken
in the time zone of the data, and a day shortened or lengthened by a
clock change counts as complete.

## Details

DFC \<- SSH / SUMSIG HP \<- SSH / SUMALL

## References

Scheibe, K.-M., Berger, A., Langbein, J., Streich, W. J., & Eichhorn, K.
(1999). Comparative analysis of ultradian and circadian behavioural
rhythms for diagnosis of biorhythmic state of animals. Biological Rhythm
Research, 30(2), 216-233.

Berger, A., Scheibe, K.-M., Michaelis, S., & Streich, W. J. (2003).
Evaluation of living conditions of free-ranging animals by automated
chronobiological analysis of behavior. Behavior Research Methods,
Instruments, & Computers, 35(3), 458-466.

Fuchs, P., Adrion, F., Shafiullah, A. Z. M., Bruckmaier, R. M., &
Umstätter, C. (2022). Detecting ultra- and circadian activity rhythms of
dairy cows in automatic milking systems using the degree of functional
coupling: a pilot study. Frontiers in Animal Science, 3, 839906.

Nasser, H.-R., Cockburn, M., & Schneider, M. (2025). DigiRhythm: An R
package for evaluating circadian rhythmicity in animals using the degree
of functional coupling. SoftwareX, 30, 102184.

## Examples

``` r
sampling_period <- 15 * 60 # seconds
two_weeks <- 2 * 7 * 24 * 60 * 60 # seconds
amplitude_24h <- 5
amplitude_12h <- 3
noise_sd <- 2
time_seq <- seq(0, two_weeks, by = sampling_period)
time_posix <- as.POSIXct(time_seq, origin = "1970-01-01")
sine_24h <- amplitude_24h * sin(2 * pi * time_seq / (24 * 60 * 60))
sine_12h <- amplitude_12h * sin(2 * pi * time_seq / (12 * 60 * 60))
noise <- rnorm(length(time_seq), mean = 0, sd = noise_sd)
data <- sine_24h + sine_12h + noise
df <- data.frame(time = time_posix, value = data)
names(df) <- c("datetime", "activity")
print(str(df))
#> 'data.frame':    1345 obs. of  2 variables:
#>  $ datetime: POSIXct, format: "1970-01-01 00:00:00" "1970-01-01 00:15:00" ...
#>  $ activity: num  -2.8 1.23 -3.45 2.11 4.04 ...
#> NULL
my_lsp <- dfc(df, "activity", alpha = 0.05, harm_cutoff = 12)
#>              datetime  activity
#> 1 1970-01-01 00:00:00 -2.800087
#> 2 1970-01-01 00:15:00  1.229228
#> 3 1970-01-01 00:30:00 -3.445439
#> 4 1970-01-01 00:45:00  2.112359
#> 5 1970-01-01 01:00:00  4.037201
#> 6 1970-01-01 01:15:00  5.730305
#> Dropped incomplete day: 1970-01-15
#> [1] 8
#> Processing dates  1970-01-01  until  1970-01-07 

#>         from         to dfc                hp samples coverage calculable
#> 1 1970-01-01 1970-01-07   1 0.944261825417272     672        1       TRUE
#> Processing dates  1970-01-02  until  1970-01-08 

#>         from         to dfc                hp samples coverage calculable
#> 2 1970-01-02 1970-01-08   1 0.942250897058104     672        1       TRUE
#> Processing dates  1970-01-03  until  1970-01-09 

#>         from         to dfc                hp samples coverage calculable
#> 3 1970-01-03 1970-01-09   1 0.944089461914963     672        1       TRUE
#> Processing dates  1970-01-04  until  1970-01-10 

#>         from         to dfc                hp samples coverage calculable
#> 4 1970-01-04 1970-01-10   1 0.941865986055787     672        1       TRUE
#> Processing dates  1970-01-05  until  1970-01-11 

#>         from         to dfc                hp samples coverage calculable
#> 5 1970-01-05 1970-01-11   1 0.941424020972571     672        1       TRUE
#> Processing dates  1970-01-06  until  1970-01-12 

#>         from         to dfc                hp samples coverage calculable
#> 6 1970-01-06 1970-01-12   1 0.937323658082885     672        1       TRUE
#> Processing dates  1970-01-07  until  1970-01-13 

#>         from         to dfc                hp samples coverage calculable
#> 7 1970-01-07 1970-01-13   1 0.939480251268458     672        1       TRUE
#> Processing dates  1970-01-08  until  1970-01-14 

#>         from         to dfc                hp samples coverage calculable
#> 8 1970-01-08 1970-01-14   1 0.934515566395567     672        1       TRUE
```
