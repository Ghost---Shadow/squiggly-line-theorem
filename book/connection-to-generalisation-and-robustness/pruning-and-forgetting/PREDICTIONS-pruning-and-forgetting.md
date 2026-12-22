# Predictions for the added sections of `pruning_and_forgetting.ipynb`

Written on 22 Dec 2026, before the added sections were written or run. This file is not edited after the run. What
came out is on the page [Pruning and forgetting](README.md) and in `pruning_and_forgetting_results.json`. The earlier
claims 0 to 5 of the notebook were run before this file and are not predictions of it. The checks of
[`PREDICTIONS-forgetting-remedies.md`](PREDICTIONS-forgetting-remedies.md) stand as they are.

One seed everywhere unless a line says otherwise. "Draws" are random inputs to a formula, not training seeds. The linear
checks use float64.

## One check for each theorem

Each check has a control that must fail. A check passes only if the measured gap is inside its tolerance. A control
"fails as it should" only if it breaks by the stated amount.

| no. | theorem | number computed | tolerance | control that must fail |
|---|---|---|---|---|
| T1 | `strengths_add` | 200 draws: kept and dropped matrices that share a direction of the labels; `whole @ whole.T @ direction` against `(kept_strength + dropped_strength) × direction` | relative gap under 1e-9 | a direction that the dropped kernel does not only stretch: gap over 1e-3 in at least 99% of draws |
| T2 | `pruning_slows_a_direction_down` | 1 000 draws of strengths and rate with `rate × whole ≤ 1`, 1 to 50 steps, run by gradient descent: share of whole ≤ share of pruned | no violation above 1e-12 | `rate × whole` in (2, 3): at least one violation above 1e-3 |
| T3 | `winning_ticket` | pruned and whole errors along a direction the dropped weights do not have, 200 draws, 0 to 30 steps | gap under 1e-9 | dropped weights with strength 1 along it: gap over 1e-3 in at least 99% of draws |
| T4 | `HAS_TIGHT_FEATURES.whole_model_has_tight_features` | all eigenvalues of the whole kernel of two tight blocks against the sum of the two strengths, 200 draws | relative gap under 1e-9 | dropped block with rows of unequal length: largest minus smallest eigenvalue over 1% of the sum in every draw |
| T5 | `pruning_moves_the_fit_farther` | travel by gradient descent, pruned against whole, for dropped strengths 0 to 8: ratio against `√((kept + dropped)/kept)` | relative gap under 1e-9 | kept rows of unequal length: relative gap over 1e-2 for every positive dropped strength |
| T6 | `forgetting_goes_through_the_cross_kernel` | 1 000 draws: old errors after one step against `error − rate × cross kernel @ new error` | relative gap under 1e-9 | the old kernel in place of the cross kernel: gap over 1e-3 in at least 99% of draws |
| T7 | `forgetting_along_one_direction` | the same along a random direction of the old labels, 1 000 draws | gap under 1e-9 | the view of another direction: gap over 1e-6 in at least 99% of draws |
| T8 | `separate_features_forget_nothing` | 1 000 steps on a new task at right angles: change of the old errors | under 1e-9 of their size | overlapping new task: change over 1e-2 |
| T9 | `forgetting_is_at_most_predict_size_times_distance` | 2 000 random moves and the worst direction: change over `largest singular value × distance` | never above 1 + 1e-9, and the worst direction within 1e-9 of 1 | the mean singular value in place of the largest: broken in at least one case |
| T10 | `forgetting_is_at_most_predict_size_times_travel` | 500 starts, gradient descent to a fit: change over `size × travel` | never above 1 + 1e-8 | a fit that is not the nearest (3 travels away in a direction the new task cannot see): above 1 in at least one case |
| T11 | `output_moves_at_most_length_times_distance` | 2 000 draws: change of one output over `length of features × distance` | never above 1 + 1e-9 | the mean length of features in place of this input's: broken in at least one case |
| T12 | `a_replay_step_pulls_the_old_errors_back` | measured already (C2) | as C2 | as C2 |
| T13 | `the_old_loss_is_its_lowest_value_plus_a_penalty_on_the_move` | measured already (C3) | as C3 | as C3 |
| T14 | `the_slope_of_the_penalty_is_the_slope_of_the_old_loss` | 100 draws: `F.T F (w − best)` against the slope of `0.5‖labels − F w‖²` taken by central differences | relative gap under 1e-6 | `best` moved by 0.1: gap over 1e-4 in every draw |
| T15 | `a_move_the_old_features_cannot_see_forgets_nothing` | 1 000 projected moves: change of the old outputs | under 1e-9 | unprojected moves: over 1e-3 in at least 99% |
| T16 | `fitting_one_new_input_changes_an_old_output_by_the_similarity_ratio` | 10 000 random pairs: change of the old output over the correction against the ratio | relative gap under 1e-9 | ratio with the old input's squared length below: off by over 1e-3 in at least 90% |
| T17 | `no_move_that_fits_the_new_input_is_shorter` | length of another fitting move over the nearest | never below 1 − 1e-12 | 0.9 times the nearest move is shorter and misses the new output |
| T18 | `inputs_at_right_angles_forget_nothing` | change of the old output for right-angled pairs | under 1e-9 (scaled) | before the right angle is made: over 1e-6 in at least 99% |

## The network

MNIST from the copy in the repository (`polarizers/data`, no download). ReLU network 784-128-128-10, squared loss
`mean over images of 0.5 × ‖one-hot label − outputs‖²`, plain gradient descent, seed 0. **Task A**: 5 000 training
images of the digits 0 to 4, 20 passes with batches of 128 at rate 0.1. **Task B**: 5 000 training images of the digits
5 to 9 with the same 10 outputs, full-batch steps. The **probe** is 500 test images of the digits 0 to 4. `change` is
the length of the difference of the probe's outputs between the weights after A and the weights now. `distance` is the
length of the move of all the weights from the weights after A. `size` is the largest singular value of the Jacobian of
the probe's outputs at the weights after A (power iteration), the network's stand-in for the size of the old features.

**H1. The linear ceiling is respected.** Rates 0.01, 0.03, 0.1 and 0.3, read at 1, 3, 10, 30, 100, 300 and 1 000
steps (a run that becomes non-finite is reported and dropped). Prediction: `change ≤ size × distance` in every reading.
This is a theorem only for a model linear in its weights, so it can fail. Control: with the stretch of one random
direction in place of `size`, the ceiling is broken in every reading.

**H2. The ceiling is loose.** Prediction: the largest `change / (size × distance)` over all readings is under 0.5.

**H3. Forgetting goes with distance.** Prediction: the Spearman rank correlation of `change` with `distance` over all
readings is at least 0.9. Control: with the step counts in place of the distance, the correlation is lower.

**H4. A smaller rate is not gentler at the same new-task loss.** For rates 0.01, 0.03 and 0.1, run until the loss on
task B first falls to 0.1 (at most 4 000 steps). Prediction: the largest of the three `change` values is at most 1.15
times the smallest. Testable only if all three reach 0.1.

**H5. One new input: the change of an old output follows the similarity ratio.** 300 pairs of an old test image and a
new image of task B (half the old images are the nearest in pixel cosine among 2 000, half random). Take the output of
the new image's digit, gradient `g`. The ratio is `(g_old · g_new) / ‖g_new‖²` at the weights after A. Correct the new
output by 0.1 by gradient steps on the new image alone, and measure the change of the old image's same output over 0.1.
Prediction: the Pearson correlation of measured change with the ratio is at least 0.95 and the median absolute gap is at
most 0.05. Control: with the ratios shuffled among pairs the correlation is under 0.3. Reported with no prediction: the
same with a correction of 1.

**H6. The cross kernel says which new task forgets.** New tasks: task B's digits with a fraction `p` of the pixels
permuted by one fixed permutation, `p` in 0, 0.25, 0.5, 0.75, 1. The **push** is `‖J_probe J_new.T new_error‖ /
new image count` at the weights after A. (a) After one step of rate 0.001 the change is within 5% of `rate × push` for
every `p`. Control: the push of another `p` (the one furthest in value) misses by over 5%. (b) After 100 steps at rate
0.03 the order of the five changes matches the order of the five pushes at the start (Spearman at least 0.9).

## What is printed

For each check: the measured gap, pass or fail, and whether its control failed as it should. For each hypothesis: its
numbers and `held`, `failed` or `not testable`.
