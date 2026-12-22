# Follow-up predictions for `linear_denoiser.ipynb`: the flat start, the warp, a sample and a stack

Written on 22 Dec 2026, after [`PREDICTIONS-linear-denoiser.md`](PREDICTIONS-linear-denoiser.md) and before the
four sections below were written or run. This file is not edited after the run. Four theorems were proved after
the first predictions file was written, so their checks get a file of their own:
`before_training_the_loss_is_the_same_at_every_noise_level_and_after_it_rises_with_the_noise` in
[`LinearDenoiser.lean`](LinearDenoiser.lean), and
`a_shift_of_the_input_in_proportion_to_the_noise_squared_fits_any_target_between_two_examples` in
[`HeatBackwards.lean`](HeatBackwards.lean), and
`a_gain_fitted_on_a_sample_costs_at_most_the_squared_error_of_its_spread_over_the_curvature` and
`a_stack_of_linear_layers_is_one_gain` in `LinearDenoiser.lean`. float64, seed 0. No hypotheses here, only checks of
proved formulas.

**C11. Flat before training, not after.** 1 000 draws: 200 clean points (standard normal times a random scale in
`[0.2, 3]`), and for each of two noises in `[0.1, 3]` that differ by at least 0.05, 200 kicks with their part along
the clean points removed (as in C1). (a) The mean squared error of the gain 0 is the sample spread at both noises
(relative gap under 1e-12). (b) The lowest mean squared error over the gain, found numerically
(`scipy.optimize.minimize_scalar`), is `spread × noise² / (spread + noise²)` with the sample values (relative gap
under 1e-6), and it is larger at the larger noise in every draw. Control: at the gain 1 (the start of a model with a
skip) the two mean squared errors differ by more than 1e-6 (relative) in at least 95% of the draws.

**C12. A shift in proportion to the noise squared fits any target between two examples.** 1 000 draws: a half gap in
`[0.5, 3]`, a noise in `[0.2, 2]`, a target uniform in `(−0.95, 0.95)` times the half gap, a factor in `[1.5, 4]`.
The ideal denoiser is computed as the weighted mean of the two examples `−half_gap` and `half_gap` (weights from
`exp(−(x − a)² / (2 noise²))`, with the log-sum-exp trick). (a) At the input
`noise² / half_gap × artanh(target / half_gap)` it returns the target (gap under 1e-9 times the half gap). (b) At the
noise divided by the factor, it returns the target at that input divided by the factor squared (same tolerance).
(c) A root finder (`scipy.optimize.brentq` on `denoiser(x) − target`, on an interval that brackets the root) returns
the same input (gap under 1e-6 times `1 + |input|`). Control: for the target `1.05 × half_gap`, outside the examples,
`denoiser(x) − target` is negative at every one of 2 001 inputs evenly spaced in `[−1000, 1000]`, in every draw.

**C13. A gain fitted on a sample.** 1 000 draws: a true spread in `[0.01, 10]` (evenly in the logarithm), a noise in
`[0.1, 3]`, a sample size from 2 to 50, and that many clean points from a bell with the true spread. The sample
spread is the mean square of the sample. The gain `sample_spread / (sample_spread + noise²)` is used on 200 000 new
noisy points (new clean points from the same bell, new kicks). (a) By the formulas: the loss at the fitted gain
minus the loss at the best gain, both from `loss(gain)` with the true spread, equals
`noise⁴ × (sample_spread − spread)² / ((sample_spread + noise²)² × (spread + noise²))` (relative gap under 1e-9) and
is at most `(sample_spread − spread)² / (spread + noise²)`, in every draw. (b) By measurement: the mean squared error
of the fitted gain on the 200 000 new points, minus that of the best gain on the same points, is within
`0.02 × (spread + noise²)` of the formula in at least 95% of the draws. Control: a gain fitted with the noise left
out, `sample_spread / sample_spread = 1`, has an extra loss above the bound `(sample_spread − spread)² / (spread +
noise²)` in at least 50% of the draws.

**C14. A stack of linear layers is one gain.** 1 000 draws: a depth from 1 to 8, that many gains in `[−2, 2]`, and
100 inputs. Passing the inputs through the layers one after another gives the product of the gains times the input
(gap under 1e-9 times `1 + |output|`). Control: the sum of the gains times the input is off by more than 1e-6 in at
least 95% of the draws with a depth of 2 or more.

Figure: `sample-spread-and-floor.png`. The extra loss of the fitted gain against the true spread on log axes, for
the 1 000 draws of C13 (markers) with the bound, and beside it the same for the control gain of 1.

Figure: `flatter-and-farther.png` (the checks C9 of the first file, no new prediction). Left: the sharpness against
the noise for the spreads 0.25, 1 and 4. Middle: the best gain against the noise for the same spreads. Right: the
gain against the step for the scales 0.5, 1 and 3 with the learning rate divided by the scale squared (they
coincide: markers) and not divided (they differ: dashed).

Figure: `warp-and-flat-start.png`. Left: the input that fits against the target, for the half gap 1 and the noises
0.25, 0.5 and 1, from the root finder (markers) on the formula (line). Right: the loss at the start (gain 0) and at
the fit against the noise for the spreads 0.25, 1 and 4, measured on samples (markers) on the formulas (lines).
