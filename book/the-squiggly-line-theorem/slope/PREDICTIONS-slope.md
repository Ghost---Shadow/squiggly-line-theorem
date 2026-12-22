# Predictions for the page Slope

Written before the first run of the new sections of `slope_sandwich.ipynb`. One seed
everywhere. This file is not edited after a run. A check that fails is reported as failed.
The older sections of the notebook (straight lines, 720 random sine trials, the three
"check yourself" answers) had already been run and passed; they are kept.

"nearest" is the nearest distance, "vertical" the vertical error, "limit" the slope limit.
A sampled nearest distance has a slack of `3e-4`.

## Checks of the theorems

**T1, left side** (`vertical_error_is_at_most_stretch_times_nearest_distance`).
On the 720 sine trials `vertical ≤ √(1 + limit²) × (nearest + 3e-4)` in every trial.
On straight lines of slope 0, 0.5, 1, 3, 10 the two sides are equal to `1e-9`.
Controls that must fail: (a) the same inequality with the limit set to 0 breaks in at least
50 of the 720 trials; (b) lines of slope 0.5, 1, 3, 10 with a claimed limit of half their
slope break it at every point; (c) a jump from 0 to 1 has no slope limit, and with a claimed
limit of 10 it breaks at some data point beside the jump.

**T2, right side** (`nearest_distance_is_at_most_vertical_distance`).
`nearest ≤ vertical + 3e-4` in every sine trial (the point straight above or below is not a
sample), and exactly (`1e-12`) for the jump, whose nearest distance is computed from the two
half lines. Control that must fail: the reversed claim `vertical ≤ nearest` breaks in at
least 50 of the sine trials.

**T3, squeezing** (`squeezing_divides_the_smallest_move_to_a_label_by_the_factor`).
A random sine model of 5 terms, factors 1, 2, 4, 8, 16, 32, 40 inputs, one label per input
that the model does take. The smallest move of the squeezed model at `input`, found on its
own grid, equals the smallest move of the model at `factor × input`, found on another grid,
divided by the factor: relative difference at most `1e-6`.
Control that must fail: with the model's move taken at `input` instead of
`factor × input`, the two differ by more than 10 per cent in at least half of the cases
with a factor of 2 or more.

**T4, the move between two bounds**
(`smallest_move_to_a_label_is_between_the_gap_over_the_slope_and_the_reach`).
`sin(frequency × input)`, frequencies 1 to 64 in doublings, labels in [−0.9, 0.9], 400 random
pairs each. Limit `frequency`, reach `π / frequency`. `gap / limit ≤ move ≤ reach` in every
case (`1e-9`). Controls that must fail: with half the limit the lower bound breaks in at
least 1 per cent of cases; with a quarter of the reach the upper bound breaks in at least
1 per cent.

**T5, two labels too far apart**
(`two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right`).
Label 0 at input 0 and label 1 at input 0.1. Networks with a guaranteed limit of
0, 1, 2, 4, 8, 16, 32 (weights divided by their largest singular value), trained to make the
larger of the two errors small. For every limit the larger vertical error is at least
`(1 − limit × 0.1) / 2 − 1e-6`, and it is above the tolerance 0.1 whenever
`limit × 0.1 + 0.2 < 1`. Hypothesis (not part of the theorem): training reaches the floor to
within 0.02. Control that must fail to show the effect: a network with no limit gets both
errors below 0.1.

## Hypotheses about small trained networks

Network: the input times a factor, one layer of 64 sines, two layers of 64 tanh, one output,
trained with AdamW on 16 points `sin(3 × input) + 0.3 × noise` on [−1, 1], on the graphics
card, one seed. Slope = the largest `|change of output / change of input|` on a fine grid on
[−2, 2] (a measurement of the limit, not a proved limit). Smallest move = the smallest change
of the input that changes the output by 0.2, median over 200 inputs in [−1, 1], looking at
most 1 to either side; an input with no such move counts as 1. Nearness: 400 probe points,
input and label uniform on [−1, 1]; medians of nearest and of vertical.

Factor family: factors 1, 2, 4, 8, 16, 32, 64, no decay.
Decay family: factor 16, weight decay 0, 0.01, 0.1, 1, 3.

**H1.** Factor family: the fitted slope of `log(median move)` against `log(slope)` is in
[−1.25, −0.75].
**H2.** Factor family: the median nearest distance of the steepest model is at most half
that of the flattest; its rank correlation with the slope is at most −0.8; the median
vertical errors of all seven models are within a factor of 1.5 of each other.
**H3.** Decay family: the fitted slope of `log(median move)` against `log(slope)` is in
[−1.25, −0.75], and the training error at the largest decay is above that at decay 0.
**H4.** Factor family: the steepest model has a larger test error (mean vertical distance to
`sin(3 × input)` on [−1, 1]) than the flattest.

Control for H1: multiply the output of the factor-4 model by 1, 2, 4, 8 and the amount 0.2 by
the same number. The slope is multiplied and the move is unchanged, so the fitted slope is 0,
outside the band. This is true by algebra; it shows that the band is not met by any family
whatever.
