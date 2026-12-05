# digiRhythm

digiRhythm is an R package developed at Agroscope. It provides tools to
analyze and visualize the rhythmic behavior of animals from activity data.
Its main output is the Degree of Functional Coupling (DFC, between 0 and 1)
and the Harmonic Part (HP), two measures used to assess how well the activity
of an animal follows the 24-hour day. The package also computes the diurnality
index and draws actograms and average activity plots.

This repository holds the most recent version. The released version and its
vignettes are on [CRAN](https://cran.r-project.org/package=digiRhythm).

The library is still under development and we are working on adding more functionalities to it. If you have any suggestions or you want to contribute to the library, please feel free to contact us.
Email: hassan-roland.nasser@agroscope.admin.ch or hassan.nasser@me.com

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
           plot = FALSE, verbose = FALSE, plot_lsp = FALSE)
head(res$data)   # one row per window: from, to, dfc, hp, samples, coverage, calculable
head(res$spec)   # the spectrum of each window

# Diurnality index
diurnality(df516b_2, "Motion.Index")
```

The data must be "digiRhythm friendly": a date-time column first, then numeric
activity columns. `is_dgm_friendly()` checks this, and
`import_raw_activity_data()` builds such a table from a raw file.

## The harmonic cutoff

DFC and HP are computed from the Lomb-Scargle spectrum of each window. The
argument `harm_cutoff` sets how far that spectrum is used: the sums include the
frequencies up to `harm_cutoff` cycles per day, and the harmonics of 24 hours up
to that number count as harmonic.

- By default the full spectrum is used, as in Scheibe et al. (1999) and Berger
  et al. (2003): up to the highest harmonic that the sampling allows (48 for
  15-minute data, 24 for 30-minute data, 12 for hourly data). A message states
  the cutoff that was used.
- Fuchs et al. (2022) used 13, and Nasser et al. (2025) used 12.

HP depends strongly on this choice, DFC much less. On the example data
`df516b_2` (7-day windows, 15-minute sampling):

| `harm_cutoff` | Mean DFC | Mean HP |
|---|---|---|
| default (48) | 0.987 | 0.234 |
| 13 | 0.987 | 0.443 |
| 12 | 0.987 | 0.462 |

Compare HP values only between analyses that used the same cutoff.

## Missing data and clock changes

- A window with a missing sample is not computed by default: its DFC and HP are
  `NA`, and the columns `samples` and `coverage` show how much data it had.
  `min_coverage` and `allow_missing_days` relax this. A first or last day of
  the data that is incomplete is dropped before the windows are formed, with a
  message, so the remaining data must still cover the rolling window.
- Days are taken in the time zone of the data. A day shortened or lengthened by
  a daylight saving change counts as complete. Such a change is part of the
  data: the routine of the animals moves by one hour against the elapsed time.
  Work in UTC to avoid it.

## Version history

- **3.0.0** (in preparation in this repository; the version number in
  `DESCRIPTION` is set at the release): corrections of the window count, the harmonic
  cutoff, missing data, time zones, the diurnality index and the import, with a
  test suite. Several results change. See [NEWS.md](NEWS.md) for every change
  and its size.
- **2.5** (GitHub only).
- **2.4** (CRAN).

## Documentation

The vignettes cover loading and preparing data, the DFC and HP, the actogram,
the average activity, the diurnality index and the daily activity plots. They
are available on [CRAN](https://cran.r-project.org/package=digiRhythm) for the
released version. `browseVignettes("digiRhythm")` lists them for a copy installed
from CRAN; an installation from this repository does not build them unless
`build_vignettes = TRUE` is passed to `remotes::install_github()`.

## References

Scheibe, K.-M., Berger, A., Langbein, J., Streich, W. J., & Eichhorn, K. (1999).
Comparative analysis of ultradian and circadian behavioural rhythms for
diagnosis of biorhythmic state of animals. *Biological Rhythm Research*, 30(2),
216-233.

Berger, A., Scheibe, K.-M., Michaelis, S., & Streich, W. J. (2003). Evaluation
of living conditions of free-ranging animals by automated chronobiological
analysis of behavior. *Behavior Research Methods, Instruments, & Computers*,
35(3), 458-466.

Fuchs, P., Adrion, F., Shafiullah, A. Z. M., Bruckmaier, R. M., & Umstätter, C.
(2022). Detecting ultra- and circadian activity rhythms of dairy cows in
automatic milking systems using the degree of functional coupling: a pilot
study. *Frontiers in Animal Science*, 3, 839906.

Nasser, H.-R., Cockburn, M., & Schneider, M. (2025). DigiRhythm: An R package
for evaluating circadian rhythmicity in animals using the degree of functional
coupling. *SoftwareX*, 30, 102184.
