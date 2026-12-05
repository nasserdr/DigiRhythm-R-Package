# Computing the DFC/HP and manipulating the functions returned objects

``` r

library(digiRhythm)
data <- digiRhythm::df691b_1
data <- resample_dgm(data, 15)
data <- remove_activity_outliers(data)
activity <- names(data)[3]
head(activity)
#> [1] "Steps"
```

## Degree of Functional Coupling (DFC) and Harmonic Power (HP)

The degree of functional coupling and the harmonic power could be
computed using the dfc function as shown below.

The DFC algorithm is a bit complicated. It’s, therefore, needed that we
clarify few points about some computing considerations and also about
the arguments of the function itself:

- The recommended sampling period is between 15 and 30 min.
- The DFC and HP are computed each X days. We call X the rolling window.
  For example, if the rolling window is 7 days, the first DFC/HP value
  is computed for the subset between day 1 and day 7, and the second
  DFC/HP value is computed for the subset between day 2 and day 8, and
  so on. If the data contains 8 days of data, then we will only have two
  DFC and HP values. The recommended rolling window is 7 days, however
  the user can choose a rolling window not less than two days and not
  more than the number of days in the dataset.
- The computation of DFC and HP is based on the power of the harmonics
  of 24 hours (24/1 is the first harmonic, 24/2 the second, 24/3 the
  third, and so on). The argument `harm_cutoff` sets how far the
  spectrum is used: the sums behind DFC and HP include the frequencies
  up to `harm_cutoff` cycles per day. By default the full spectrum is
  used, as in Scheibe et al. (1999) and Berger et al. (2003), up to the
  highest harmonic that the sampling allows. The shortest period that
  can be seen is twice the sampling period, so this limit is the 48th
  harmonic for 15-minute data (24 hours \* 60 min / 48 = 30 min), the
  24th for 30-minute data and the 12th for hourly data. Other studies
  stop earlier: 13 in Fuchs et al. (2022), 12 in Nasser et al. (2025).
  HP depends strongly on this choice, see the last section.
- A window with a missing sample is not computed by default: its DFC and
  HP are `NA`, and the columns `samples` and `coverage` of the result
  show how much data each window had. The arguments `min_coverage` and
  `allow_missing_days` relax this. Days are taken in the time zone of
  the data, and a day shortened or lengthened by a daylight saving
  change counts as complete.

The user does not need to worry about looping over days or extracting
the Lomb Scargle periodogram for every X (rolling window) days and then
compile the results to obtain the degree of functional coupling. This is
done in loop inside the dfc function. However, there is also a function
call lomb_scargle_periodogram where the user can investigate the
activity a little bit deeper. We preview the lomb_scargle_periodogram
function and its output, then we go to the dfc function.

``` r

df <- data[1:672, c("datetime", activity)]
my_lsp <- lomb_scargle_periodogram(df, alpha = 0.01, harm_cutoff = 12, plot = TRUE)
#> Warning: The `size` argument of `element_line()` is deprecated as of ggplot2 3.4.0.
#> ℹ Please use the `linewidth` argument instead.
#> ℹ The deprecated feature was likely used in the digiRhythm package.
#>   Please report the issue at
#>   <https://github.com/nasserdr/DigiRhythm-R-Package/issues>.
#> This warning is displayed once per session.
#> Call `lifecycle::last_lifecycle_warnings()` to see where this warning was
#> generated.
```

![](DFC_and_HP_and_changing_plots_files/figure-html/lsp-1.png)

In the above plot, we see plenty of information. First, we have the
whole periodogram for the dataframe df visualized. Second, we can
distinguish between harmonic and non harmonic frequencies. Harmonic
frequencies are plotted in blue, and the first 12 are tagged with the
time period they correspond to. For instance, we can check the power of
the 24h cycles, 12h cycles, 6h cycles and so on. Third, we have a dotted
horizontal line that makes it easy to visually check which frequencies
are considered to originated from noise rather than from a actual
signal. Frequency bars that make it above this line are considered to be
originated from a real activity. The probability of this event is
calculated using the method of Baluev (2008). The plot also shows, as
title, the activity time span used for the computation. The function
computes the periodogram of the data it is given, here the first 7 days.
The dfc function computes one periodogram for each rolling window; with
`plot_lsp = TRUE` it draws each of them.

Now, to the DFC. The below plot shows the DFC and HP in the same graph.
Both variables are ratios between 0 and 1.

``` r

my_dfc <- dfc(data, # The dataset
  activity = activity, # the name of the activity column
  sampling = 15, # the sampling frequency of my dataset is 15
  alpha = 0.05, # significance level
  harm_cutoff = 12, # up till the harmonic 24/12 which is two hours
  plot = FALSE, verbose = FALSE
)
#> Dropped incomplete day: 2020-08-24, 2020-10-11
```

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-1.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-2.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-3.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-4.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-5.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-6.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-7.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-8.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-9.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-10.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-11.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-12.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-13.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-14.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-15.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-16.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-17.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-18.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-19.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-20.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-21.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-22.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-23.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-24.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-25.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-26.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-27.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-28.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-29.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-30.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-31.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-32.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-33.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-34.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-35.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-36.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-37.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-38.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-39.png)

    #> Warning: Removed 1 row containing missing values or values outside the scale range
    #> (`geom_hline()`).

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-40.png)![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-41.png)

``` r

# Setting plot to TRUE will visualize all the LSP plots (like the one above)
# during each sliding window. Rather used for deeper investigation and
# debugging.
print(my_dfc)
```

![](DFC_and_HP_and_changing_plots_files/figure-html/dfc_hp-42.png) \#
Accessing output data and changing the plots using DigiRhythm

The DFC function returns a object of type ggplot:

``` r

class(my_dfc)
#> [1] "ggplot2::ggplot" "ggplot"          "ggplot2::gg"     "S7_object"      
#> [5] "gg"
```

As shown, the class is gg or ggplot. This allows the user to: - Access
the data of DFC or HP directly from the returned object. - Add
aesthetics layer to the plot as needed.

To access the data, user has to use the *data* component of the DFC
object. We illustrate this in the below code:

``` r

head(my_dfc$data)
#>         from         to dfc        hp samples coverage calculable
#> 1 2020-08-25 2020-08-31   1 0.2252476     672        1       TRUE
#> 2 2020-08-26 2020-09-01   1 0.1268803     672        1       TRUE
#> 3 2020-08-27 2020-09-02   1 0.1392143     672        1       TRUE
#> 4 2020-08-28 2020-09-03   1 0.1700741     672        1       TRUE
#> 5 2020-08-29 2020-09-04   1 0.1938875     672        1       TRUE
#> 6 2020-08-30 2020-09-05   1 0.2032531     672        1       TRUE
```

As shown, we can access a dataframe with one row per window: the first
and the last day of the window, the DFC and the HP, the number of
samples and the coverage of the window, and `calculable`, which is FALSE
when no frequency is significant. The spectrum of each window is in
`my_dfc$spec`, with the frequency in cycles per day. This will allow the
users to be able to use the returned data in further studies such as
modelling.

Users can also change the aesthetics of the plot directly if they wish.
This is possible by adding a ggplot layer to the returned DFC object.
For instance, this is the original plot returned by the DFC:

``` r

print(my_dfc)
```

![](DFC_and_HP_and_changing_plots_files/figure-html/og_plot-1.png) As an
illustrative example, in the below code we add a new aesthetic layer to
the ggplot object. This layer does nothing but increasing the width of
the x-axis. Users can add any other aesthetic layer as they wish; the
immagination is the only limit.

``` r

library(ggplot2)
new_plot <- my_dfc +
  theme(
    text = element_text(family = "Times", size = 14),
    axis.text.y = element_text(size = 15, colour = "black")
  )
print(new_plot)
```

![](DFC_and_HP_and_changing_plots_files/figure-html/change_aes-1.png)

## The harmonic cutoff and HP

The harmonic cutoff changes HP much more than DFC. Every frequency added
to the sums adds its power to the denominator of HP, while harmonics
above the significance line are rare beyond the first ones. The code
below computes the same data with the full spectrum, which is the
default, and with a cutoff of 12.

``` r

full <- dfc(data, activity = activity, plot = FALSE, verbose = FALSE, plot_lsp = FALSE)
#> harm_cutoff not set: using the full spectrum up to harmonic 48, the limit for a sampling of 15 minutes, as in Scheibe et al. (1999) and Berger et al. (2003). Other studies stop earlier: harm_cutoff = 13 in Fuchs et al. (2022) and harm_cutoff = 12 in Nasser et al. (2025). HP depends strongly on this choice. Set harm_cutoff to compare with them.
#> Dropped incomplete day: 2020-08-24, 2020-10-11
c(
  dfc_full = mean(full$data$dfc, na.rm = TRUE),
  dfc_12 = mean(my_dfc$data$dfc, na.rm = TRUE),
  hp_full = mean(full$data$hp, na.rm = TRUE),
  hp_12 = mean(my_dfc$data$hp, na.rm = TRUE)
)
#>   dfc_full     dfc_12    hp_full      hp_12 
#> 0.87985996 0.87985996 0.04498821 0.09260689
```

HP values are comparable only between analyses that used the same
cutoff, and the full spectrum itself depends on the sampling period.
State the cutoff with every result.

## References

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

Scheibe, K.-M., Berger, A., Langbein, J., Streich, W. J., & Eichhorn, K.
(1999). Comparative analysis of ultradian and circadian behavioural
rhythms for diagnosis of biorhythmic state of animals. Biological Rhythm
Research, 30(2), 216-233.
