# digiRhythm [![Spectrum of one week of activity, harmonics of 24 hours highlighted](reference/figures/readme-spectrum.png)](https://nasserdr.github.io/DigiRhythm-R-Package/)

[![CRAN
version](https://www.r-pkg.org/badges/version/digiRhythm)](https://cran.r-project.org/package=digiRhythm)
[![R-CMD-check](https://github.com/nasserdr/DigiRhythm-R-Package/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/nasserdr/DigiRhythm-R-Package/actions/workflows/R-CMD-check.yaml)
[![License:
GPL-3](https://img.shields.io/badge/license-GPL--3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Article](https://img.shields.io/badge/SoftwareX-10.1016%2Fj.softx.2025.102184-orange.svg)](https://doi.org/10.1016/j.softx.2025.102184)

digiRhythm is an R package developed at Agroscope. It analyzes and
visualizes the rhythmic behavior of animals from activity data. Its main
outputs are the **Degree of Functional Coupling** (DFC) and the
**Harmonic Part** (HP), two measures between 0 and 1 that say how much
of the activity is carried by the harmonics of 24 hours. It also
computes the diurnality index and draws actograms and average activity
plots.

## Where to go

|  |  |
|----|----|
| **Website** | <https://nasserdr.github.io/DigiRhythm-R-Package/> |
| **Function reference** | [All functions, with examples](https://nasserdr.github.io/DigiRhythm-R-Package/reference/index.html) |
| **Vignettes** | [Loading and preparing data](https://nasserdr.github.io/DigiRhythm-R-Package/articles/Loading_and_preprocessing_data_in_DigiRhythm.html), [DFC and HP](https://nasserdr.github.io/DigiRhythm-R-Package/articles/DFC_and_HP_and_changing_plots.html), [Actogram, average activity and diurnality](https://nasserdr.github.io/DigiRhythm-R-Package/articles/Actgram_diurnality_avg_activity.html), [Daily activity plots](https://nasserdr.github.io/DigiRhythm-R-Package/articles/Visualisation.html) |
| **Tutorial** | [“digiRhythm from the ground up” (PDF)](https://github.com/nasserdr/DigiRhythm-R-Package/blob/main/tutorial/digiRhythm_tutorial.pdf): periodograms, sampling, DFC, HP and the harmonic cutoff, with figures |
| **What changed** | [NEWS](https://nasserdr.github.io/DigiRhythm-R-Package/NEWS.md) |
| **Released version** | [CRAN](https://cran.r-project.org/package=digiRhythm) |
| **Article** | [Nasser, Cockburn and Schneider (2025), SoftwareX](https://doi.org/10.1016/j.softx.2025.102184) |

## Installation

The released version, from CRAN:

``` r

install.packages("digiRhythm")
```

The version of this repository:

``` r

# install.packages("remotes")
remotes::install_github("nasserdr/DigiRhythm-R-Package", dependencies = TRUE)
```

## A first example

``` r

library(digiRhythm)

data("df516b_2", package = "digiRhythm")

# DFC and HP on a rolling window of 7 days
res <- dfc(df516b_2, activity = "Motion.Index", harm_cutoff = 12,
           plot_dfc = FALSE, plot_hp = FALSE, plot_lsp = FALSE,
           verbose = FALSE)
head(res$data)   # one row per window: from, to, dfc, hp, samples, coverage, calculable
head(res$spec)   # the spectrum of each window

# Diurnality index
diurnality(df516b_2, "Motion.Index")
```

![DFC and HP of the example cow over the
recording](reference/figures/readme-dfc-hp.png)

The data must be “digiRhythm friendly”: a date-time column first, then
numeric activity columns.
[`is_dgm_friendly()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/is_dgm_friendly.md)
checks this, and
[`import_raw_activity_data()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/import_raw_activity_data.md)
builds such a table from a raw file.

## The idea in one figure

An activity pattern that repeats every day, whatever its shape, can be
rebuilt from the harmonics of 24 hours (24 h, 12 h, 8 h, …) and from
nothing else. digiRhythm computes the spectrum of the activity and
measures how much of it sits on those harmonics.

![A daily pattern with two activity bouts, rebuilt from 1, 3 and 8
harmonics of 24 hours](reference/figures/readme-harmonics.png)

## The harmonic cutoff

DFC and HP are computed from the Lomb-Scargle spectrum of each window.
The argument `harm_cutoff` sets how far that spectrum is used: the sums
include the frequencies up to `harm_cutoff` cycles per day, and the
harmonics of 24 hours up to that number count as harmonic.

- By default the full spectrum is used, as in Scheibe et al. (1999) and
  Berger et al. (2003): up to the highest harmonic that the sampling
  allows (48 for 15-minute data, 24 for 30-minute data, 12 for hourly
  data). A message states the cutoff that was used.
- Fuchs et al. (2022) used 13, and Nasser et al. (2025) used 12.

HP depends strongly on this choice, DFC much less. On the example data
`df516b_2` (7-day windows, 15-minute sampling):

| `harm_cutoff` | Mean DFC | Mean HP |
|---------------|----------|---------|
| default (48)  | 0.987    | 0.234   |
| 13            | 0.987    | 0.443   |
| 12            | 0.987    | 0.462   |

![Mean DFC and HP of the example cow for harmonic cutoffs from 2 to
48](reference/figures/readme-cutoff.png)

Why the two react so differently:

- **DFC = significant harmonic power / significant power.** Only
  frequencies that rise above the significance level enter this ratio,
  in the numerator or in the denominator. Raising the cutoff adds
  frequencies to the range, but a frequency changes DFC only if it is
  significant. In activity data the significant frequencies are few and
  slow: on these data, 6 of the 185 significant frequencies found over
  all windows lie above 12 cycles per day, and all six are harmonics
  (the 13th and 14th), so DFC is the same at 12, 13 and 48. Noise never
  enters DFC, because noise is not significant.
- **HP = significant harmonic power / all the power up to the cutoff.**
  The denominator counts every frequency, significant or not. Each
  frequency added by a higher cutoff brings its share of noise into the
  denominator, while the numerator stays as it is. With 15-minute data,
  three quarters of the frequencies of the full spectrum lie between 12
  and 48 cycles per day, so HP is roughly halved.

DFC is not immune: a significant rhythm above the cutoff is ignored, and
including it raises DFC if it is a harmonic and lowers it if it is not.

Compare HP values only between analyses that used the same cutoff.

## Missing data and clock changes

- A window with a missing sample is not computed by default: its DFC and
  HP are `NA`, and the columns `samples` and `coverage` show how much
  data it had. `min_coverage` and `allow_missing_days` relax this. A
  first or last day of the data that is incomplete is dropped before the
  windows are formed, with a message, so the remaining data must still
  cover the rolling window.
- Days are taken in the time zone of the data. A day shortened or
  lengthened by a daylight saving change counts as complete. Such a
  change is part of the data: the routine of the animals moves by one
  hour against the elapsed time. Work in UTC to avoid it.

## Version history

| Version | Date | Where | Main change |
|----|----|----|----|
| 3.0.0 | in preparation | this repository | Corrections of the window count, the harmonic cutoff, missing data, time zones, the diurnality index and the import, with a test suite. Several results change. |
| 2.5 | 19 Dec 2024 | this repository only, never on CRAN | Dates in [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md) handled with base R after an update of lubridate; correction in [`daily_average_activity()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/daily_average_activity.md). Each window held 6 days instead of 7, corrected in 3.0.0. |
| 2.4 | 19 Dec 2024 | CRAN, current release | Correction of a build problem on one of the CRAN check systems. |
| 2.3 | 7 Nov 2024 | CRAN | `sliding_DI()` renamed [`diurnality_customTimes()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/diurnality_customTimes.md). Correction in [`resample_dgm()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/resample_dgm.md). |
| 2.2 | 31 Jul 2024 | CRAN | [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md) passes the `sampling` argument to the periodogram. Warning for a harmonic cutoff above the limit of the sampling. New function [`highest_possible_harm_cutoff()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/highest_possible_harm_cutoff.md). |
| 2.1 | 25 Jul 2024 | CRAN | Correction in the periodogram plot, new look of the DFC and HP plot, shorter example for [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md), code restyled. |
| 2.0 | 17 Jul 2024 | CRAN | Rolling window of any length from 2 days, no longer fixed at 7. Returned values documented. This version introduced the window count and frequency range errors corrected in 3.0.0. |
| 1.2 | 5 Apr 2024 | CRAN | New function `sliding_DI()` for day and night times that differ from day to day. Correction in [`actogram()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/actogram.md). |
| 1.1 | 15 Nov 2022 | CRAN | Corrections in [`is_dgm_friendly()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/is_dgm_friendly.md), [`dgm_periodicity()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dgm_periodicity.md) and the diurnality plot. New look of all plots. Updates for a new version of R. |
| 1.0 | 12 Aug 2022 | CRAN | First release: import, checks, periodogram, DFC and HP, diurnality, actogram and activity plots. |

The dates are those of publication on CRAN, and for 2.5 the date of the
commit.
[NEWS.md](https://nasserdr.github.io/DigiRhythm-R-Package/NEWS.md) gives
the details of every version, and for 3.0.0 the size of each change.

## How to cite

If you use digiRhythm, please cite the article that describes it:

> Nasser, H.-R., Cockburn, M., & Schneider, M. (2025). DigiRhythm: An R
> package for evaluating circadian rhythmicity in animals using the
> degree of functional coupling. *SoftwareX*, 30, 102184.
> <https://doi.org/10.1016/j.softx.2025.102184>

## Contact

The library is still under development and we are working on adding more
functionalities to it. If you have any suggestions or you want to
contribute to the library, please feel free to contact us. Email:
<hassan-roland.nasser@agroscope.admin.ch> or <hassan.nasser@me.com>

## References

Scheibe, K.-M., Berger, A., Langbein, J., Streich, W. J., & Eichhorn, K.
(1999). Comparative analysis of ultradian and circadian behavioural
rhythms for diagnosis of biorhythmic state of animals. *Biological
Rhythm Research*, 30(2), 216-233.
<https://doi.org/10.1076/brhm.30.2.216.1420>

Berger, A., Scheibe, K.-M., Michaelis, S., & Streich, W. J. (2003).
Evaluation of living conditions of free-ranging animals by automated
chronobiological analysis of behavior. *Behavior Research Methods,
Instruments, & Computers*, 35(3), 458-466.

Fuchs, P., Adrion, F., Shafiullah, A. Z. M., Bruckmaier, R. M., &
Umstätter, C. (2022). Detecting ultra- and circadian activity rhythms of
dairy cows in automatic milking systems using the degree of functional
coupling: a pilot study. *Frontiers in Animal Science*, 3, 839906.

Nasser, H.-R., Cockburn, M., & Schneider, M. (2025). DigiRhythm: An R
package for evaluating circadian rhythmicity in animals using the degree
of functional coupling. *SoftwareX*, 30, 102184.
<https://doi.org/10.1016/j.softx.2025.102184>
