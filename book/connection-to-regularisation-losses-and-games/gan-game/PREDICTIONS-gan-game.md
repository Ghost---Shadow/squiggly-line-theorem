# Predictions for `gan_game.ipynb`

Written before the first run. Not edited after it. One seed (0) everywhere. A failed check is
reported as failed.

`rate` is the learning rate. "Simultaneous" means both players read the old pair of numbers.

## Checks of theorems

**C1. `critic_loss_is_a_log_loss_with_a_soft_label`.** 200 random weight pairs in (0.1, 10) and
scores in (-8, 8). Relative gap between the critic loss and total weight times the log loss at the
real share: at most 1e-12. By construction (a rearrangement), so not evidence.
Control: the label taken as the made share instead. Must miss by more than 0.1 (median, relative).

**C2. `best_critic_predicts_the_real_share`.** 200 weight pairs. Minimise the critic loss over the
score with `scipy.optimize.minimize_scalar`. The prediction at the minimum is within 1e-6 of the
real share, and no score on a grid of 4001 points in [-10, 10] has a lower loss than the score
whose prediction is the share (tolerance 1e-12).
Control: the absolute-error critic loss `real x (1 - prediction) + made x prediction`. Its best
prediction must differ from the real share by more than 0.1 (median).

**C3. `best_critic_exists_where_both_are_present`.** 200 weight pairs. Gradient descent on the
score (rate 1 / total weight x 2, 3000 steps, from score 0) on the normalised loss ends within
1e-4 of the real share in prediction, with a finite score.
Control: made weight 0. The score after 3000 steps must still be rising (larger than the score at
300 steps by more than 1).

**C4. `critic_cannot_tell_when_the_maker_has_won`.** 100 equal weights, grid of scores in
[-10, 10]: no score has a loss below the loss at score 0 (tolerance 1e-12).
Control: made weight three times the real one. Some score must beat score 0 by more than 1e-2.

**C5. `no_score_is_best_where_made_data_is_absent`.** Real weight 1, made 0, scores from -30 to 30
in steps of 0.05: the loss falls at every step.
Control: made weight 0.01. The loss must rise at some step.

**C6. `one_game_step_moves_outward`.** 1000 random states and rates in (0, 1): squared distance
after one step over before equals `1 + rate^2`, relative gap at most 1e-12.
Control: alternating step. The median gap from `1 + rate^2` must exceed 1e-2.

**C7. `players_spiral_outward`.** From (1, 0), rates 0.05, 0.1, 0.3, 300 steps: relative gap from
`(1 + rate^2)^n` at most 1e-11.
Control: alternating steps. The squared distance after 300 steps must be below half of the
simultaneous one at every rate.

**C8. `every_game_step_moves_further_from_rest`.** 1000 random states off rest, rates in
(-1, 1) away from 0: every step raises the squared distance.
Control: rate 0. No step may raise it.

**C9. `critic_of_slope_one_reports_at_most_the_distance`.** 200 sets of 50 pairs of points in the
plane. A linear critic fitted by projected gradient ascent on the total gap, weights held at length
at most 1: the total gap is at most the total distance in every set.
Control: length at most 3. The gap must exceed the distance in at least 100 of the 200 sets.

**C10. `distance_field_slope_is_at_most_one`.** Line `y = sin(3 x)`, sampled at 200001 points on
[-4, 4]. 2000 pairs of points: change of the distance field at most the distance between the
points (tolerance 1e-9). Close to by construction (a minimum over a set), said so on the page.
The vertical residual `|y - sin(3 x)|` is reported beside it, as the control: it must break the
bound for at least one pair, with a ratio above 1.5.

## Hypotheses (claims the page argues or recollects)

**H1. The critic's slope grows where the data separates.** Linear critic `weight x + bias`, real
at +1, made at -1, gradient descent rate 0.1, 100000 steps. Threshold: the weight at step 100000 is
at least 1.8 times the weight at step 100, and it never falls. With overlap (a tenth of each
weight on the other side) the ratio is at most 1.05.

**H2. Extragradient (look ahead) spirals inward on x y.** Factor per step
`1 - rate^2 + rate^4` (relative gap at most 1e-12), and at rate 0.1 the squared distance after 300
steps is below 0.1 times the start.

**H3. Optimism (use `2 x new gradient - old gradient`) converges.** At rate 0.1, after 300 steps
the squared distance is below 0.2 times the start.

**H4. Alternating steps circle.** `x^2 + y^2 - rate x x x y` stays constant (relative change at most
1e-10 over 10000 steps, rates 0.05, 0.1, 0.3), and the squared distance neither falls below 0.5
nor exceeds 2 times its start.

**H5. Averaging helps only a bounded orbit.** At rate 0.1, average of 1000 iterates from (1, 0):
for alternating steps its length is below 0.05; for simultaneous steps it is above 1.

**H6. Two time scales alone do not stop the spiral.** Maker rate `m`, critic rate `c`,
simultaneous: squared-modulus of the step's eigenvalues is `1 + m x c` (gap at most 1e-12), for
critic/maker ratios 1, 10, 100. So the radius after 300 steps grows in all of them.

**H7. A penalty on the critic converges when it is stronger than the maker's rate.** Game
`x y - penalty y^2 / 2`, both rate 0.1: spiral radius^2 after 2000 steps is below 1e-3 of the start
for penalty 0.2, and above the start for penalty 0.05. With maker rate 0.02 and critic rate 0.1,
penalty 0.05 converges (below 1e-3 of the start after 5000 steps).
On a grid of 40 x 40 maker rates and penalties (critic rate 0.1) the sign of convergence, by the
largest eigenvalue modulus, agrees with `maker rate < penalty and critic rate x (2 penalty - maker
rate) < 4` at every point.

**H8. A slope limit alone bounds the orbit and does not settle it.** `y` clipped to [-1, 1],
simultaneous steps, rate 0.1, from (0.5, 0), 20000 steps: over the last 2000 steps the squared
distance stays between 0.25 and 4.

**H9. The same turning with the cross-entropy losses.** One made point at `maker`, real data at 0,
critic score `critic x input`, logistic losses, simultaneous steps, rate 0.1, from (0.01, 0): the
growth of the squared distance over 100 steps, per step, is `1 + rate^2 / 4` to within 5 per cent
of `rate^2 / 4`. With penalty 0.2 on the critic it falls below 1e-3 of the start in 4000 steps;
with penalty 0.01 it grows.
