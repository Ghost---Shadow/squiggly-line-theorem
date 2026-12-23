# Predictions for the Fourier lift notebook

Written before the first run of `fourier_lift.ipynb`. Not edited after it. A check that fails
is reported as failed.

Models. "Series lift": the features `a_k cos(k x)`, `a_k sin(k x)` for `k = 1 .. K`, as
`LIFT_BY_FOURIER_SERIES` in Lean. All linear checks are on models linear in their weights.
One seed (0) everywhere unless a line says otherwise.

## Checks of theorems (number, tolerance, control that must fail)

1. `fourier_spectral_bias`. 64 evenly spaced inputs, K = 15, `a_k = 1/k`, learning rate
   0.9 over the largest strength, 500 steps of gradient descent from zero. The error left
   along the sampled cosine and sine of every `k`, as a share of its start, equals
   `(1 - rate × 32 a_k²)^step`. Largest gap at most `1e-10`.
   Control: the same inputs each moved by up to 0.3 of the spacing. Largest gap above 0.05.
2. `fourier_series_direction_is_stretched`. Same inputs, K = 15. The kernel applied to each
   sampled wave equals `32 a_k²` times the wave, relative gap at most `1e-12`.
   Control: K = 40, above half of 64 (hypothesis broken). Largest relative gap above 0.1.
3. `fourier_series_kernel_sees_only_the_gap`. 1000 random pairs, K = 15: kernel equals
   `sum a_k² cos(k gap)`, gap at most `1e-12`. Control: the sine features removed. Largest
   gap above 0.1.
4. `fourier_kernel_is_cosine_of_the_gap`. 1000 random (frequency, x, y): gap at most
   `1e-12`. Control: the lift `(cos wx, sin 2wx)`. Largest gap above 0.1.
5. `fourier_kernel_does_not_change_under_a_shift`. 1000 random shifts: change at most
   `1e-12`. Control: the lift `(cos wx, 0)`. Largest change above 0.1.
6. `flat_plane_over_the_circle_is_a_wave`. A wave of frequency 3 with amplitude 2 and phase
   1.1 is fitted by the two weights (least squares, 200 points): largest vertical error at
   most `1e-12`. Control: a wave of frequency 3.3 cannot be: largest vertical error above 0.1.
7. `squared_distance_of_fourier_lifts_is_a_chord`. 1000 random (w, x, y): squared distance
   equals `2 - 2 cos(w gap)` to `1e-12`. Control: the squared arc `(w gap)²` differs by more
   than 0.1 somewhere.
8. `fourier_lift_stretches_at_most_by_its_frequency`. 100,000 random pairs: largest
   distance upstairs over `|w| × gap` at most `1 + 1e-9`. Control: the same lift on a circle
   of radius 2 gives a ratio above 1.9.
9. `wave_slope_is_at_most_size_times_frequency`. 1000 random weight pairs, frequency 3:
   largest slope of the wave on a fine grid over `size × 3` at most `1 + 1e-9`. Control: the
   bound `max(|cosine weight|, |sine weight|) × 3` is broken (ratio above 1.2) somewhere.
10. `shifting_data_and_question_changes_no_answer`. Series lift, 20 training inputs, random
    coefficients, 200 random shifts: change of answer at most `1e-10`. Control: cosine
    features only. Largest change above 0.1.
11. `average_cosine_under_a_bell_curve_is_a_bump`. Variance 16, gaps 0 to 2, by
    Gauss-Hermite quadrature with 200 nodes: gap to `exp(-16 gap²/2)` at most `1e-10`.
    Control: frequencies uniform with the same variance. Largest gap above 0.05.
12. `random_fourier_kernel_is_the_bump_kernel`. Mean of the lift kernel over 100,000 drawn
    frequencies, variance 16, gaps 0 to 2: gap to the bump at most 0.012.
    Control: frequencies drawn with variance 64. Largest gap above 0.2.

## Hypotheses (argued or recollected on the page, no theorem)

- **H1, the stretch with many frequencies.** Series lift, `a_k = 1`, K = 1 to 16. The
  largest distance upstairs over the gap is at most `sqrt(sum (a_k k)²)` (within `1e-9`),
  and at least 0.999 of it for pairs `1e-4` apart.
- **H2, the one-frequency bound is reached by near inputs.** For `|w| × gap = 0.1` the ratio
  to `|w| × gap` is at least 0.999.
- **H3, a plain network learns the low frequency first.** A ReLU network (two hidden layers
  of 128, Adam, learning rate 0.001, 2000 steps) on 256 evenly spaced inputs of [0, 1],
  target `sin(2π x) + sin(2π 12 x)`. After 500 steps the share of the frequency-1 wave still
  missing is under 0.2 and the share of the frequency-12 wave still missing is over 0.5.
- **H4, Fourier features remove that.** The same network fed 64 random frequencies (bell
  curve, standard deviation `2π × 8`) as cosines and sines: held-out mean squared error at
  2000 steps at most a tenth of the raw network's.
- **H5, the bell-curve width has a best value and both extremes are bad.** Ridge regression
  (penalty `1e-6`) on 256 random frequencies, 64 random training inputs of [0, 1], target
  `sin(2π x) + 0.5 sin(2π 6 x)` (top angular frequency `F = 12π`), no noise, held-out error
  on 1000 even points, median over 5 seeds of the draw. Widths `F × 2^j`, `j = -5 .. 5`.
  The best width lies in `[F/4, F]`; width `F/16` and width `16F` each have at least 10
  times the best error.
- **H6, too high a top frequency hides between the training points.** 16 evenly spaced
  inputs, target `cos(3x)`, series lift with `a_k = 1`, the nearest fit from zero. With
  K = 7 (below half of 16) the held-out mean squared error is at most `1e-20`; with K = 15
  it is between 0.2 and 0.3 while the training error stays at most `1e-20`.
