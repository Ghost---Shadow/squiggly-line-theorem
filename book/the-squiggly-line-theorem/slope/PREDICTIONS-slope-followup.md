# Follow-up predictions for the page Slope

Written after the first run of `slope_sandwich.ipynb` and before the run of the section
described here. The verdicts of [`PREDICTIONS-slope.md`](PREDICTIONS-slope.md) stand.

**Why a second design.** In the first run the factors 1 to 32 gave slopes between 12 and 16,
and the decay family gave slopes between 13 and 16. So the families did not spread the slope,
which the measurement needs. H1 passed, but mostly through one model (factor 64). H2b and H3a
failed. The hypothesis about two labels also failed, because the network with limit 0 could
only output 0.

**Design.** The same network, data, training and measurements. Factors 16, 64, 128, 256, 512,
no decay, one seed.

**F0.** The design works: the largest slope is at least 8 times the smallest. If not, F1 and F2
say nothing.
**F1.** The fitted slope of `log(median move)` against `log(slope)` is in [−1.25, −0.75].
**F2.** The rank correlation of median nearest distance with slope is at most −0.8, the
steepest model's median nearest is at most half that of the flattest, and the median vertical
errors are within a factor of 1.5.
