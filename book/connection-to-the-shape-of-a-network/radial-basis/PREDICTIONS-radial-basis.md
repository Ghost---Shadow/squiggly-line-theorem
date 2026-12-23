# Predictions: radial basis functions

Written on 23 Dec 2026, before any run of `radial_basis.ipynb`. Not edited after the first run.
All runs are numpy/scipy on the CPU, seeded. "Test error" is the mean squared error against the
clean target on inputs not used for fitting (lower is better).

## One check for every theorem the page states

| Check | Theorem (Lean name) | What is computed | Passes if | Control that must fail |
|---|---|---|---|---|
| C1 | `vertical_error_of_bump_network_is_at_most_stretch_times_nearest_distance` | 300 random networks and data points: vertical error / (stretch x nearest distance found on a fine grid) | largest ratio <= 1.001 | the same without the stretch (vertical <= nearest) is broken by more than 10% in at least one case |
| C2 | `bump_network_slope_is_at_most_heights_over_width` (with `bump_slope_is_at_most_one_over_width`, `unit_bump_slope_is_at_most_one`, `bump_is_the_unit_bump_squeezed`) | steepest derivative of 500 random networks / (sum of heights over width) | largest ratio <= 1 + 1e-9 | half the bound is broken in at least one network |
| C3 | `bumps_fit_when_narrower_than_the_gap`, `narrow_bumps_fit_anything` | 5, 20 and 80 inputs a gap apart, width 0.999 of the largest the condition allows, random labels, solve for heights | largest miss at a data point <= 1e-10 | two equal inputs with different labels (gap 0): the best heights still miss by >= 0.4 |
| C4 | `bump_away_from_its_centre_is_small` | size of a fitted network at queries a distance D from every centre, against sum of heights x exp(-(D/width)^2/2) | ratio <= 1 + 1e-12 | the bound with twice the exponent is broken |
| C5 | `bump_does_not_change_under_a_shift` | shift inputs and centres by up to 1000 | outputs change by <= 1e-9 | shifting the inputs only changes outputs by >= 0.1 |
| C6 | `bump_network_is_a_lifted_model` (with `kernel_trick`) | gradient descent on the heights from zero, against starting output plus kernel with the data | largest gap <= 1e-8 | from a random start, the same formula without the starting output misses by >= 0.1 |
| C7 | `random_fourier_kernel_is_the_bump_kernel`, `average_cosine_under_a_bell_curve_is_a_bump` | mean of cos(w x gap), w from a bell curve of variance v, against exp(-v gap^2/2) | largest gap <= 0.02 at 100,000 frequencies and error slope against the count -0.5 +- 0.1 | uniform w of the same variance misses by >= 0.05 |
| C8 | `bump_is_greater_than_zero`, `bump_is_at_most_one`, `bump_at_its_centre_equals_one`, `bump_is_the_same_on_both_sides` | a grid of offsets and widths | all hold | a bump shifted off its centre is not the same on both sides |

## Hypotheses for claims that are only argued or recollected

Setting A (H1 to H5): 30 inputs, one in each thirtieth of [0, 1], target sin(2 pi x), noise 0.2 on the
labels unless said, one bump on each input, widths from 0.1 to 3 spacings (spacing = 1/30), 100 data sets,
medians.

- **H1 (the width trades fit against smoothness).** With noisy labels and an exact fit, the median test
  error against width has an inner minimum, and both ends are at least 2 times that minimum.
- **H2 (width near the spacing).** With noisy labels, the best width of the exact fit is between 0.5 and 2
  spacings.
- **H3 (a ridge penalty helps).** Choosing width and ridge together gives a median test error at most
  0.8 times that of the best exact fit.
- **H4 (leave-one-out picks well).** For each data set, width and ridge chosen by the leave-one-out error
  give a test error at most 1.5 times the best on the grid (median of the ratios over data sets).
- **H5 (clean labels want wider bumps).** With no noise, the best width of the exact fit is above 1 spacing.

Setting B (H6, H7): 500 inputs uniform in [0, 1]^d, target sin(2 pi x1), d = 1, 2, 5, 10, 20, width and
ridge chosen on 500 held-out inputs, 5 data sets. "Relative error" is test error over the variance of
the target.

- **H6 (high dimension).** (a) the median distance from a new input to its nearest centre, over the median
  distance between inputs, is below 0.05 at d = 1 and above 0.5 at d = 20; (b) relative error <= 0.01 at
  d = 1 and 2 and >= 0.3 at d = 20; (c) inputs on a curve (one dimension) placed in 20 coordinates give
  relative error <= 0.01.
- **H7 (the median distance rule).** Width set to the median distance between inputs (ridge still chosen on
  held-out inputs) gives a test error at most 1.5 times that of the best width, at every d.

Setting C (H8): 400 inputs in five tight clusters in the unit square, target sin(3 pi x1) cos(2 pi x2),
noise 0.1, 40 centres, ridge 1e-6, width chosen on held-out inputs for each way of placing centres,
30 data sets.

- **H8 (put the centres where the data is).** k-means centres give a median test error at most 0.8 times
  that of 40 random data points as centres, and 40 centres spread uniformly over the square give at least
  2 times the k-means error.
