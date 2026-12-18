# Changelog

## digiRhythm 3.0.0

Version 3.0.0 corrects the computation of DFC and HP and several other
functions, after an audit of
[`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
by Abu Zar Shafiullah (Thünen Institute, 11 November 2026). Several
results change: each entry gives the size of the change where it was
measured. The package now has a test suite and requires R 4.2.0 or
later.

### The harmonic cutoff in `dfc()`

- `harm_cutoff` is now the frequency ceiling of the sums behind DFC and
  HP: they include the frequencies up to `harm_cutoff` cycles per day.
  Before, the first 96 bins were summed whatever the cutoff, so the
  range depended on the window and the sampling: up to 13.7 cycles per
  day for a 7-day window, 9.6 for 10 days and 32 for 3 days. With the
  default of 12, the 13th harmonic was inside the sums and counted as
  non-harmonic (reported by Abu Zar Shafiullah).
- The default is the full spectrum, as in Scheibe et al. (1999) and
  Berger et al. (2003): `harm_cutoff = NULL` uses the highest harmonic
  that the sampling allows (48 for 15 minutes, 24 for 30 minutes, 12 for
  60 minutes). A message states the cutoff used. Set `harm_cutoff = 12`
  for the definition of Nasser et al. (2025), or 13 for Fuchs et
  al. (2022).
- HP depends strongly on the cutoff. On the example data `df516b_2`,
  mean HP is 0.234 with the full spectrum, 0.443 with a cutoff of 13 and
  0.462 with 12. With the first 96 bins and 12 harmonics, as before this
  change, it was 0.427. Mean DFC is 0.987 at every cutoff, against 0.973
  before.
- The table returned by
  [`lomb_scargle_periodogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/lomb_scargle_periodogram.md)
  stops at `harm_cutoff`, like its plot. Before, it went up to the limit
  of the sampling, with the harmonics above the cutoff marked
  “Non-Harmonic”.
- A cutoff above the limit of the sampling gives one warning that names
  the cutoff used. Before, the warning was repeated for each window, and
  [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
  could add one frequency above the limit to the sums: on `df516b_2`
  with a cutoff of 60, mean HP was 0.2338 instead of 0.2343.
- With missing samples the spectrum ends below the limit of the
  sampling. Only the harmonics that the spectrum reaches are labelled as
  harmonic.
- [`highest_possible_harm_cutoff()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/highest_possible_harm_cutoff.md)
  is no longer capped at harmonic 1000, which was too low for samplings
  under one minute.

### Arguments and plots of `dfc()` and `lomb_scargle_periodogram()`

- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md):
  the arguments `plot` and `plot_harmonic_part` are replaced by
  `plot_dfc` and `plot_hp`, so HP can be drawn alone. Scripts that use
  the old names stop with an error. Replace `plot = FALSE` by
  `plot_dfc = FALSE, plot_hp = FALSE`, and `plot_harmonic_part = FALSE`
  by `plot_hp = FALSE`.
- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md):
  the y axis of the plot always runs from 0 to 1.
- [`lomb_scargle_periodogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/lomb_scargle_periodogram.md):
  the plot labels the period of every significant frequency, harmonic or
  not, instead of every harmonic.
- [`lomb_scargle_periodogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/lomb_scargle_periodogram.md):
  the default of `alpha` is 0.05 instead of 0.01, as in
  [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md).

### Missing data in `dfc()`

- The result has two new columns, `samples` and `coverage`: the number
  of samples of each window and its share of the expected number. The
  expected number follows the clock, so a day shortened or lengthened by
  a clock change counts as complete.
- New argument `min_coverage`, default 1. A window with any missing
  sample gets `NA` for DFC and HP, with one warning that gives the
  number of windows left out and the lowest coverage. Lower
  `min_coverage` to compute windows with scattered missing samples.
- A window that lacks a whole day gets `NA`. In earlier versions it was
  computed without notice, which lowered HP. With the new argument
  `allow_missing_days = TRUE` it is computed from its other days, with a
  warning that names the missing days.
- A first or last day of the data whose coverage is under `min_coverage`
  is dropped before the windows are formed, with a message. With the
  default, that is any first or last day with a missing sample.

### Output of `dfc()`

- The spectrum returned in `$spec` has named columns: `fromtodate`,
  `sample`, `freq`, `power`, `pvalue`. `freq` is the frequency in cycles
  per day. Before, the columns had no names and the frequency was the
  bin number divided by 7 whatever the window length (reported by Abu
  Zar Shafiullah).
- New column `calculable`. When no frequency is significant, DFC is `NA`
  and `calculable` is `FALSE` (reported by Abu Zar Shafiullah).
- The y axis of the plot is labelled “Ratio” instead of “Percentage”:
  DFC and HP run from 0 to 1 (reported by Abu Zar Shafiullah).
- With `verbose = FALSE` the data preview and the progress of the
  windows are no longer printed.
- `plot_lsp = FALSE` suppresses the periodogram plots. From version 1.1
  to 2.4 they were drawn whatever the argument (reported by Abu Zar
  Shafiullah).

### Changes in `import_raw_activity_data()`

- Each bin is stamped with its start instead of its end: the minutes
  00:00 to 00:14 are the sample 00:00, no longer 00:15. A complete day
  now has all its samples, from 00:00 to 23:45. Before, the first day of
  every import lacked one sample. Timestamps of imported data are
  therefore 15 minutes earlier than before (for the default sampling).
- The default of `original_tz` and `target_tz` is “Europe/Zurich”
  instead of “CET”. Both follow the same clock, but “CET” is not known
  on every system.
- `trim_first_day = FALSE` and `trim_last_day = FALSE` are respected:
  `trim_middle_days` no longer removes the first and the last day.

### Changes in the plot functions

- `save = NULL` is the default in
  [`actogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/actogram.md),
  [`daily_average_activity()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_average_activity.md),
  [`daily_activity_wrap_plot()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_activity_wrap_plot.md),
  [`diurnality()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality.md)
  and
  [`diurnality_customTimes()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality_customTimes.md):
  no file is written unless a name is given. Before,
  [`actogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/actogram.md)
  wrote “actogram.tiff” on every call and
  [`daily_average_activity()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_average_activity.md)
  had no default.
- [`daily_activity_wrap_plot()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_activity_wrap_plot.md)
  saves the plot when `save` is given. Before, the argument was ignored.
- [`actogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/actogram.md)
  and
  [`daily_activity_wrap_plot()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_activity_wrap_plot.md)
  show the times in the time zone of the data instead of CET.
- [`daily_activity_wrap_plot()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_activity_wrap_plot.md)
  places each sample by its time of day. Before, it assumed 96 samples
  in every day, so the days after a clock change or a gap were drawn
  shifted.
- [`daily_average_activity()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_average_activity.md)
  selects the days in the time zone of the data instead of UTC.

### Corrections

- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md):
  a rolling window now contains all its days. In version 2.5 on GitHub
  the last day of each window contributed only its first sample, so DFC
  and HP were computed on 6 days. Values computed with 2.5 change.
- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md):
  one window per possible start day. The last two windows were missing:
  15 days with a 7-day window gave 7 windows instead of 9 (reported by
  Abu Zar Shafiullah).
- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md):
  the rows of the input are sorted by time first. Data in reverse order
  stopped with an error (reported by Abu Zar Shafiullah). Rows without a
  timestamp are dropped.
- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
  and
  [`df_act_info()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/df_act_info.md):
  days are counted in the time zone of the data instead of UTC. Data in
  local time no longer start one day early.
- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md):
  the expected number of samples per day is counted on the sampling
  grid, which does not depend on how the system converts a local
  midnight that a clock change removes.
- [`lomb_scargle_periodogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/lomb_scargle_periodogram.md):
  the time offset of the periodogram used the frequency where the
  Lomb-Scargle formula uses twice the frequency, so the power depended
  on the starting date and time of the data. The same line is in `lsp()`
  of the lomb package (2.5.0), from which the function was adapted.
  Powers change slightly, and HP with them.
- [`lomb_scargle_periodogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/lomb_scargle_periodogram.md):
  at the Nyquist frequency (`harm_cutoff = 48` with 15-minute data) the
  sine term is left out when its denominator is no larger than the
  rounding error.
- [`lomb_scargle_periodogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/lomb_scargle_periodogram.md)
  no longer prints the data check on every call.
- [`is_dgm_friendly()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/is_dgm_friendly.md):
  returns `FALSE` instead of stopping with an error when the first
  column is not a datetime, and returns `FALSE` when a column after the
  first is not numeric. Data with less than 2 days are accepted with a
  warning, so the functions other than
  [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
  work on them. Data without any day are rejected. Days are counted in
  the time zone of the data.
- [`remove_activity_outliers()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/remove_activity_outliers.md):
  an outlier is replaced by the mean of the values that are not
  outliers. Before, the mean included the outliers themselves. Missing
  values no longer stop the function and are kept.
- [`diurnality()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality.md)
  and
  [`diurnality_customTimes()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality_customTimes.md):
  day and night activity are the mean of the samples of each period.
  Before, the sum was divided by a theoretical number of samples that
  did not match the samples selected, so constant activity gave 0.0011
  instead of 0. On the example data the values change by up to 0.0011
  for
  [`diurnality()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality.md)
  and up to 0.015 for
  [`diurnality_customTimes()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality_customTimes.md).
- [`diurnality()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality.md):
  the last day of the data is no longer reported, because its night
  lacks the following morning. On the example data that value was 0.446,
  against 0.11 the day before. Minutes in `night_time` are taken into
  account.
- [`diurnality()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality.md):
  each night sample is assigned to its night by the clock. Before, the
  timestamps were moved back by a fixed duration, so on the day of the
  spring clock change the first hour of the night fell on the previous
  date and was lost.
- [`diurnality_customTimes()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality_customTimes.md)
  no longer stops when a day is missing in the data.
- [`resample_dgm()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/resample_dgm.md):
  a `NULL` sampling gives a clear error, and data sampled in hours can
  be resampled. The current sampling was read as 1 minute for hourly
  data. Data sampled in seconds can be resampled too.

## digiRhythm 2.5

Never released on CRAN. Changes of 19 December 2024, in this repository
only.

- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md):
  the dates are handled with base R functions, after an update of
  lubridate changed their behaviour.
- [`daily_average_activity()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_average_activity.md):
  less dependence on lubridate, and a correction in the naming of a
  column.
- Known error of this version, corrected in 3.0.0: each window of
  [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
  held 6 days and the first sample of the seventh, and the days were
  counted in UTC.

## digiRhythm 2.4

CRAN release: 2024-12-19

Published on CRAN on 19 December 2024.

- [`daily_average_activity()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_average_activity.md):
  change required by the checks of one of the CRAN build systems (Debian
  with gcc).

## digiRhythm 2.3

CRAN release: 2024-11-07

Published on CRAN on 7 November 2024.

- `sliding_DI()` is renamed
  [`diurnality_customTimes()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality_customTimes.md).
- [`resample_dgm()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/resample_dgm.md):
  correction of the problem reported in issue 2 of the repository.
- Web links written in the form required by CRAN.

## digiRhythm 2.2

CRAN release: 2024-07-31

Published on CRAN on 31 July 2024.

- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md):
  the `sampling` argument is passed to the periodogram. Before, the
  periodogram always ran with the default of 15 minutes.
- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md):
  a harmonic cutoff above the limit of the sampling gives a warning, as
  it already did in
  [`lomb_scargle_periodogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/lomb_scargle_periodogram.md).
- New exported function
  [`highest_possible_harm_cutoff()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/highest_possible_harm_cutoff.md).
- Vignettes and README updated.

## digiRhythm 2.1

CRAN release: 2024-07-25

Published on CRAN on 25 July 2024.

- Correction in the periodogram plot drawn for each window of
  [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md).
- New look of the DFC and HP plot. Its y axis is labelled “Percentage”
  from this version on, corrected in 3.0.0.
- The example of
  [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
  uses a short synthetic signal, because the example on real data took
  too long for the CRAN checks.
- Code restyled with the styler package.

## digiRhythm 2.0

CRAN release: 2024-07-16

Published on CRAN on 17 July 2024.

- [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
  and
  [`lomb_scargle_periodogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/lomb_scargle_periodogram.md):
  the rolling window can have any length from 2 days. Before, it was
  fixed at 7 days.
- The returned value is documented for every function.
- [`actogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/actogram.md):
  new display of the dates on the y axis.
- Known errors of this version, corrected in 3.0.0: the last two windows
  of
  [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
  were missing, and the sums behind DFC and HP used the first 96
  frequencies whatever the harmonic cutoff and the length of the window.

## digiRhythm 1.2

CRAN release: 2024-04-04

Published on CRAN on 5 April 2024.

- New function `sliding_DI()`: the diurnality index with day and night
  times that differ from day to day.
- Correction in
  [`actogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/actogram.md).
- Correction in the vignettes. Maintainer details updated.

## digiRhythm 1.1

CRAN release: 2022-11-15

Published on CRAN on 15 November 2022.

- [`is_dgm_friendly()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/is_dgm_friendly.md):
  correction of the number of days when the data have a gap.
- [`dgm_periodicity()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dgm_periodicity.md):
  correction for data that cross a daylight saving change.
- [`lomb_scargle_periodogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/lomb_scargle_periodogram.md):
  new argument `extra_info_plot`.
- [`diurnality()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality.md):
  correction of the plot.
- All plots: text in black, size 15.
- [`levopt()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/levopt.md),
  [`pbaluev()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/pbaluev.md)
  and
  [`print_v()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/print_v.md)
  are no longer exported.
- Updates for a new version of R.
- Known error from this version on, corrected in 3.0.0:
  `plot_lsp = FALSE` in
  [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
  did not suppress the periodogram plots.

## digiRhythm 1.0

CRAN release: 2022-08-12

First release, published on CRAN on 12 August 2022: import of raw
activity data, check and resampling of the data, removal of outliers,
Lomb-Scargle periodogram, DFC and HP, diurnality index, actogram, daily
average activity and daily activity plots.
