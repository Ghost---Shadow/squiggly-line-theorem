# Predictions for the page Travel

Written before the new run of `travel.ipynb`. This file is not edited after the run.

**What was already seen.** The earlier version of the notebook had been run. It measured a sweep
with a new random start at every size: travel 1 290, 86, 1.54, 0.70, 0.27 at 21 to 513 weights,
steps 245 000 000 down to 4, and draws at 129 weights up to 34 times the exchange rate. The
predictions about the nested model, the cause of the 34 times, and the exponents were not measured.

**Setting.** 20 points, inputs uniform in `[0, 2 pi]`, labels standard normal. Features: the
constant, then `sqrt(2) sin(k x)` and `sqrt(2) cos(k x)`. Every row of the feature matrix then has
squared length exactly `num_weights`. Loss is `0.5 * mean(residual ** 2)`.

## One check for every theorem the page states

**T1 `residual_along_the_path_is_a_share_of_the_start`.** Random 20 by 25 problem, 31 fractions
of the path. Largest entry of `residual - (1 - fraction) * residual_at_start` below `1e-9`.
Control: a point off the path has a gap above `1e-3`.

**T2 `budget_of_travel_buys_its_share_of_the_loss`.** On nested Fourier models of several sizes,
for 11 budgets between 0 and the travel: the point on the path has moved the budget (within
`1e-9` relative) and the size of its residual is `(1 - budget / travel)` times the start (within
`1e-8` relative). Control: the same budget spent in a random direction misses that size by more
than 1% of the start residual at the budget equal to the travel.

**T3 `more_weights_never_move_the_fit_away`.** Nested models, new weights at zero: no trial (800
Gaussian, and 40 seeds of the nested Fourier sizes) has a larger travel after adding weights
(tolerance `1e-9` relative). Controls, both must fail: fresh models of the bigger size travel
further than the small one in at least one trial; nested models whose new weights start at random
non-zero values travel further in at least one trial.

**T4 `travel_equals_residual_over_root_of_squared_length`.** The hand example gives 0.5 and 0.1;
three random tight examples match within `1e-10`. Control: loose features miss by more than 5%.

**T5 `pruning_moves_the_fit_farther`** (tight old features, tight new ones). For added strength
from 0.25 to 64 times the old one, `travel_whole / travel_old` equals `sqrt(c / (c + d))` within
`1e-9`. Control: added features that are not tight miss that ratio by more than 1% in at least
one case.

**T6 `travel_is_at_most_residual_over_root_of_kernel_floor`.** In 200 draws at 129 weights the
travel is at most `residual_size / sqrt(smallest eigenvalue of matrix @ matrix.T)` (tolerance
`1e-6` relative). Control: `residual_size / sqrt(num_weights)` used as an upper bound is broken
by at least one draw.

## Hypotheses (things the page argues or recollects)

**H1. The loss at the start is level.** In the sweep with a new start at every size, the median
of 40 seeds is between 0.8 and 1.2 at every size. In the nested model it is identical by
construction; that is not counted as evidence.

**H2. Travel falls like one over the root of the size.** In the nested model, the slope of
log median travel against log size over 129 to 1025 weights is between -0.6 and -0.45.

**H3. Steps grow as the square of the travel.** The reason argued: when one weak direction
dominates, travel is about `1 / strength^0.5` and the steps about `1 / strength`.
(a) Across the sizes of the nested model whose median steps are at least 30, the slope of log
median steps against log median travel is between 1.7 and 2.3.
(b) Across 200 draws at 21 weights, and again at 25, the slope of log steps against log travel is
between 1.6 and 2.4.
No exponent is predicted for sizes whose median steps are a handful: the count is an integer near 1.

**H4. Why the exchange rate fails at 129 weights: two inputs too close together.** Waves up to
frequency 64 cannot tell apart inputs closer than about `2 pi / 129`; the two rows of the matrix
are then nearly equal and the kernel has one weak direction. Over 200 draws, with
`ratio = travel / (residual_size / sqrt(num_weights))`:
(a) the rank correlation of `ratio` with the smallest circular gap between inputs is at most -0.6;
(b) at least 90% of the draws with `ratio > 2` have a smallest gap below `2 pi / 129`;
(c) on inputs from an even grid jittered by at most 10% of its spacing, the largest `ratio` in
200 draws is below 1.3. Control: with uniform random inputs the largest is above 2.
