# Computes the Lomb Scargle Periodogram and returns the information needed for computing the DFC and HP. A plot visualizing the Harmonic Frequencies presence in the spectrum is possible. The function is inspired from the Lomb library in a great part, with modifications to fit the requirements of harmonic powers and computation of the DFC. This function is inspired by the lsp function from the lomb package and adapted to add different colors for harmonic and non harmonic frequencies in the signal. For more information about lomb::lsp, please refer to: https://cran.r-project.org/web/packages/lomb/

Computes the Lomb Scargle Periodogram and returns the information needed
for computing the DFC and HP. A plot visualizing the Harmonic
Frequencies presence in the spectrum is possible. The function is
inspired from the Lomb library in a great part, with modifications to
fit the requirements of harmonic powers and computation of the DFC. This
function is inspired by the lsp function from the lomb package and
adapted to add different colors for harmonic and non harmonic
frequencies in the signal. For more information about lomb::lsp, please
refer to: https://cran.r-project.org/web/packages/lomb/

## Usage

``` r
lomb_scargle_periodogram(
  data,
  alpha = 0.05,
  harm_cutoff = NULL,
  sampling = 15,
  plot = TRUE,
  extra_info_plot = TRUE
)
```

## Arguments

- data:

  a digiRhythm friendly dataframe of only two columns

- alpha:

  the statistical significance for the false alarm

- harm_cutoff:

  The highest harmonic of 24 hours that is taken into account: the plot
  and `lsp_data` stop at this frequency. Set a lower cutoff for a
  narrower plot; in
  [`dfc()`](https://nasserdr.github.io/DigiRhythm-R-Package/reference/dfc.md)
  this also changes HP. Default is NULL: the full spectrum up to the
  limit of the sampling (harmonic 48 for 15 minutes), as in Scheibe et
  al. (1999) and Berger et al. (2003), with a message. Fuchs et
  al. (2022) used 13 and Nasser et al. (2025) used 12. HP depends
  strongly on this choice.

- sampling:

  the sampling period in minutes. default = 15 min.

- plot:

  if TRUE, the LSP will be plotted. The significant frequencies are
  labelled with their period.

- extra_info_plot:

  if True, extra information will be shown on the plot

## Value

A list with three elements. `lsp_data` is a data frame with one row per
frequency and the columns `power`, `frequency_hz`, `p_values` (Baluev,
2008), `period_seconds`, `period_hours` and `status_harmonic`
("Harmonic" or "Non-Harmonic"). `sig.level.power` is the power above
which a frequency is significant. `alpha` is the significance level that
was used.

## Examples

``` r
data("df516b_2", package = "digiRhythm")
data <- df516b_2[1:672, c(1, 2)]
lomb_scargle_periodogram(data, harm_cutoff = 12)

#> $lsp_data
#>           power frequency_hz     p_values period_seconds period_hours
#> 1  1.949604e-02 1.655903e-06 7.068806e-01     603900.000   167.750000
#> 2  5.867062e-02 3.311807e-06 2.591466e-06     301950.000    83.875000
#> 3  1.973907e-02 4.967710e-06 6.791156e-01     201300.000    55.916667
#> 4  2.643462e-03 6.623613e-06 1.000000e+00     150975.000    41.937500
#> 5  4.694062e-03 8.279516e-06 1.000000e+00     120780.000    33.550000
#> 6  1.148568e-02 9.935420e-06 9.999994e-01     100650.000    27.958333
#> 7  1.258023e-02 1.157407e-05 9.999668e-01      86400.000    24.000000
#> 8  6.126222e-04 1.324723e-05 1.000000e+00      75487.500    20.968750
#> 9  2.035594e-03 1.490313e-05 1.000000e+00      67100.000    18.638889
#> 10 5.230466e-03 1.655903e-05 1.000000e+00      60390.000    16.775000
#> 11 6.113084e-04 1.821494e-05 1.000000e+00      54900.000    15.250000
#> 12 8.421227e-03 1.987084e-05 1.000000e+00      50325.000    13.979167
#> 13 3.442062e-03 2.152674e-05 1.000000e+00      46453.846    12.903846
#> 14 5.382327e-02 2.314815e-05 1.379963e-05      43200.000    12.000000
#> 15 8.881764e-03 2.483855e-05 1.000000e+00      40260.000    11.183333
#> 16 4.843841e-03 2.649445e-05 1.000000e+00      37743.750    10.484375
#> 17 2.435933e-03 2.815036e-05 1.000000e+00      35523.529     9.867647
#> 18 6.068530e-03 2.980626e-05 1.000000e+00      33550.000     9.319444
#> 19 1.672649e-03 3.146216e-05 1.000000e+00      31784.211     8.828947
#> 20 7.197512e-03 3.311807e-05 1.000000e+00      30195.000     8.387500
#> 21 1.410451e-03 3.472222e-05 1.000000e+00      28800.000     8.000000
#> 22 2.973277e-03 3.642987e-05 1.000000e+00      27450.000     7.625000
#> 23 5.458820e-03 3.808578e-05 1.000000e+00      26256.522     7.293478
#> 24 6.158217e-03 3.974168e-05 1.000000e+00      25162.500     6.989583
#> 25 2.063599e-03 4.139758e-05 1.000000e+00      24156.000     6.710000
#> 26 7.828867e-04 4.305349e-05 1.000000e+00      23226.923     6.451923
#> 27 1.163452e-06 4.470939e-05 9.999996e-01      22366.667     6.212963
#> 28 1.782713e-02 4.629630e-05 8.739420e-01      21600.000     6.000000
#> 29 1.055054e-02 4.802120e-05 1.000000e+00      20824.138     5.784483
#> 30 7.273437e-05 4.967710e-05 1.000000e+00      20130.000     5.591667
#> 31 9.962368e-03 5.133300e-05 1.000000e+00      19480.645     5.411290
#> 32 9.236350e-04 5.298891e-05 1.000000e+00      18871.875     5.242188
#> 33 4.417761e-03 5.464481e-05 1.000000e+00      18300.000     5.083333
#> 34 7.859687e-03 5.630071e-05 1.000000e+00      17761.765     4.933824
#> 35 1.244740e-02 5.787037e-05 9.999781e-01      17280.000     4.800000
#> 36 1.181394e-02 5.961252e-05 9.999976e-01      16775.000     4.659722
#> 37 5.667615e-04 6.126842e-05 1.000000e+00      16321.622     4.533784
#> 38 1.404229e-03 6.292433e-05 1.000000e+00      15892.105     4.414474
#> 39 3.903677e-04 6.458023e-05 1.000000e+00      15484.615     4.301282
#> 40 1.103718e-03 6.623613e-05 1.000000e+00      15097.500     4.193750
#> 41 4.484802e-03 6.789204e-05 1.000000e+00      14729.268     4.091463
#> 42 7.176985e-03 6.944444e-05 1.000000e+00      14400.000     4.000000
#> 43 1.853020e-02 7.120384e-05 8.102921e-01      14044.186     3.901163
#> 44 4.339633e-03 7.285974e-05 1.000000e+00      13725.000     3.812500
#> 45 1.746910e-03 7.451565e-05 1.000000e+00      13420.000     3.727778
#> 46 1.635956e-03 7.617155e-05 1.000000e+00      13128.261     3.646739
#> 47 1.109905e-03 7.782745e-05 1.000000e+00      12848.936     3.569149
#> 48 1.258555e-02 7.948336e-05 9.999663e-01      12581.250     3.494792
#> 49 1.317377e-02 8.101852e-05 9.998220e-01      12342.857     3.428571
#> 50 2.023602e-02 8.279516e-05 6.215116e-01      12078.000     3.355000
#> 51 1.309287e-03 8.445107e-05 1.000000e+00      11841.176     3.289216
#> 52 3.969348e-03 8.610697e-05 1.000000e+00      11613.462     3.225962
#> 53 5.158148e-04 8.776287e-05 1.000000e+00      11394.340     3.165094
#> 54 5.375897e-04 8.941878e-05 1.000000e+00      11183.333     3.106481
#> 55 2.400911e-03 9.107468e-05 1.000000e+00      10980.000     3.050000
#> 56 1.808465e-03 9.259259e-05 1.000000e+00      10800.000     3.000000
#> 57 3.929123e-03 9.438649e-05 1.000000e+00      10594.737     2.942982
#> 58 2.523570e-03 9.604239e-05 1.000000e+00      10412.069     2.892241
#> 59 6.223259e-04 9.769829e-05 1.000000e+00      10235.593     2.843220
#> 60 1.269064e-03 9.935420e-05 1.000000e+00      10065.000     2.795833
#> 61 6.218151e-05 1.010101e-04 1.000000e+00       9900.000     2.750000
#> 62 4.774723e-03 1.026660e-04 1.000000e+00       9740.323     2.705645
#> 63 2.571283e-03 1.041667e-04 1.000000e+00       9600.000     2.666667
#> 64 6.272397e-03 1.059778e-04 1.000000e+00       9435.938     2.621094
#> 65 6.151044e-04 1.076337e-04 1.000000e+00       9290.769     2.580769
#> 66 2.899548e-03 1.092896e-04 1.000000e+00       9150.000     2.541667
#> 67 9.207277e-04 1.109455e-04 1.000000e+00       9013.433     2.503731
#> 68 9.422005e-04 1.126014e-04 1.000000e+00       8880.882     2.466912
#> 69 2.470929e-03 1.142573e-04 1.000000e+00       8752.174     2.431159
#> 70 8.588091e-03 1.157407e-04 1.000000e+00       8640.000     2.400000
#> 71 4.470596e-03 1.175691e-04 1.000000e+00       8505.634     2.362676
#> 72 3.166020e-03 1.192250e-04 1.000000e+00       8387.500     2.329861
#> 73 1.377204e-03 1.208809e-04 1.000000e+00       8272.603     2.297945
#> 74 2.729068e-03 1.225368e-04 1.000000e+00       8160.811     2.266892
#> 75 5.950592e-04 1.241927e-04 1.000000e+00       8052.000     2.236667
#> 76 4.861498e-03 1.258487e-04 1.000000e+00       7946.053     2.207237
#> 77 2.181169e-02 1.273148e-04 4.452353e-01       7854.545     2.181818
#> 78 1.778337e-02 1.291605e-04 8.774803e-01       7742.308     2.150641
#> 79 1.120184e-02 1.308164e-04 9.999998e-01       7644.304     2.123418
#> 80 3.669454e-03 1.324723e-04 1.000000e+00       7548.750     2.096875
#> 81 7.633960e-03 1.341282e-04 1.000000e+00       7455.556     2.070988
#> 82 3.171876e-03 1.357841e-04 1.000000e+00       7364.634     2.045732
#> 83 4.720471e-04 1.374400e-04 1.000000e+00       7275.904     2.021084
#> 84 5.527715e-04 1.388889e-04 1.000000e+00       7200.000     2.000000
#>    status_harmonic
#> 1     Non-Harmonic
#> 2     Non-Harmonic
#> 3     Non-Harmonic
#> 4     Non-Harmonic
#> 5     Non-Harmonic
#> 6     Non-Harmonic
#> 7         Harmonic
#> 8     Non-Harmonic
#> 9     Non-Harmonic
#> 10    Non-Harmonic
#> 11    Non-Harmonic
#> 12    Non-Harmonic
#> 13    Non-Harmonic
#> 14        Harmonic
#> 15    Non-Harmonic
#> 16    Non-Harmonic
#> 17    Non-Harmonic
#> 18    Non-Harmonic
#> 19    Non-Harmonic
#> 20    Non-Harmonic
#> 21        Harmonic
#> 22    Non-Harmonic
#> 23    Non-Harmonic
#> 24    Non-Harmonic
#> 25    Non-Harmonic
#> 26    Non-Harmonic
#> 27    Non-Harmonic
#> 28        Harmonic
#> 29    Non-Harmonic
#> 30    Non-Harmonic
#> 31    Non-Harmonic
#> 32    Non-Harmonic
#> 33    Non-Harmonic
#> 34    Non-Harmonic
#> 35        Harmonic
#> 36    Non-Harmonic
#> 37    Non-Harmonic
#> 38    Non-Harmonic
#> 39    Non-Harmonic
#> 40    Non-Harmonic
#> 41    Non-Harmonic
#> 42        Harmonic
#> 43    Non-Harmonic
#> 44    Non-Harmonic
#> 45    Non-Harmonic
#> 46    Non-Harmonic
#> 47    Non-Harmonic
#> 48    Non-Harmonic
#> 49        Harmonic
#> 50    Non-Harmonic
#> 51    Non-Harmonic
#> 52    Non-Harmonic
#> 53    Non-Harmonic
#> 54    Non-Harmonic
#> 55    Non-Harmonic
#> 56        Harmonic
#> 57    Non-Harmonic
#> 58    Non-Harmonic
#> 59    Non-Harmonic
#> 60    Non-Harmonic
#> 61    Non-Harmonic
#> 62    Non-Harmonic
#> 63        Harmonic
#> 64    Non-Harmonic
#> 65    Non-Harmonic
#> 66    Non-Harmonic
#> 67    Non-Harmonic
#> 68    Non-Harmonic
#> 69    Non-Harmonic
#> 70        Harmonic
#> 71    Non-Harmonic
#> 72    Non-Harmonic
#> 73    Non-Harmonic
#> 74    Non-Harmonic
#> 75    Non-Harmonic
#> 76    Non-Harmonic
#> 77        Harmonic
#> 78    Non-Harmonic
#> 79    Non-Harmonic
#> 80    Non-Harmonic
#> 81    Non-Harmonic
#> 82    Non-Harmonic
#> 83    Non-Harmonic
#> 84        Harmonic
#> 
#> $sig.level.power
#> [1] 0.02936709
#> 
#> $alpha
#> [1] 0.05
#> 
```
