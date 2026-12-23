# Predictions for "Cross-entropy: classification in the same picture"

Written before any run, on 23 Dec 2026. This file is not edited after the first run.
Everything is in float64, one seed (`numpy.random.default_rng(0)`, a new stream per
section), on the CPU. "Gap" means the largest absolute difference over all draws unless
it says otherwise. A finite difference is a central one with step 1e-6.

## Checks of the theorems the page states

| # | Theorem | Number to compute | Holds if | Control that must fail |
|---|---|---|---|---|
| 1 | `policy_gradient` | 300 draws, 2 to 6 actions: finite-difference rate of the expected reward against share times reward times push | gap ≤ 1e-6 | without the share weight the median gap is > 0.1 |
| 2 | `log_of_policy_share_is_minus_cross_entropy` | 300 draws: log of the computed share against minus the cross-entropy (close to an identity) | gap ≤ 1e-12 | with another action marked, median gap > 0.1 |
| 3 | `push_on_scores_is_action_minus_prediction` | 300 draws: finite-difference rate of the log share | gap ≤ 1e-6 | "share minus action" (sign turned) median gap > 0.1 |
| 4 | `cross_entropy_slope_is_prediction_minus_label`, `cross_entropy_equals_minus_weighted_log_of_shares` | 300 draws, 2 to 6 classes, soft labels: finite-difference rate against (share − label)·direction; the two forms of the loss | gaps ≤ 1e-6 and ≤ 1e-12 | "score minus label" and "share" alone both have gap > 0.1 |
| 5 | `log_loss_slope_is_prediction_minus_label` | 401 scores in [−10, 10], labels 0, 0.3, 1 | gap ≤ 1e-6 | the slope of squared error on the sigmoid differs by > 0.1 somewhere |
| 6 | `softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one` | 10 000 draws, 2 to 10 classes, scores in [−30, 30] | smallest share > 0; sum − 1 within 1e-12 | score divided by the sum of scores gives a negative share in some draw |
| 7 | `softmax_ignores_a_constant_added_to_every_score` | 10 000 draws, shift in [−100, 100] | gap ≤ 1e-12 | multiplying every score by 2 changes a share by > 0.1 |
| 8 | `temperature_never_changes_the_ranking`, `larger_score_has_larger_share` | 10 000 draws, temperature in [0.1, 10]: does the order of the shares change | 0 changes | a different temperature per class changes the top class in > 5% of draws |
| 9 | `softmax_share_is_less_than_one`, `cross_entropy_of_a_sure_label_is_greater_than_zero` | 10 000 draws, scores in [−15, 15] | largest share < 1; smallest loss > 0 | with one class the share is exactly 1 (the theorem needs two) |
| 10 | `log_loss_of_label_yes_is_greater_than_zero`, `no_finite_score_is_best_for_label_yes` | loss for "yes" on 6001 scores in [−30, 30] | all > 0; every step down | loss for the label 0.9 rises somewhere |
| 11 | `score_whose_prediction_equals_the_label_is_best`, `soft_label_has_a_finite_best_score` | 200 labels in [0.02, 0.98], minimise over the score | distance to ln(y/(1−y)) ≤ 1e-5 | for the label 1 the lowest grid point is at the edge of the grid, for grids to 10 and to 20 |
| 12 | `error_step_moves_outputs_through_the_kernel`, `squared_error_step_is_an_error_step` | 300 random linear models: outputs after one step against the kernel formula | gap ≤ 1e-10 | with the identity in place of the kernel, median gap > 0.1 |
| 13 | `total_log_loss_slope_is_error_times_features`, `overlap_with_pulled_back_vector_is_a_sum` | 300 random models: finite difference of the total loss against (prediction − label)·change of score, and the two inner products | gaps ≤ 1e-6 and ≤ 1e-10 | "score minus label" median gap > 0.1 |
| 14 | `same_kernel_gives_same_outputs_for_any_loss` | rotated weight space, 500 steps, cross-entropy and one other error rule (the cube of output − label) | output gap ≤ 1e-8 | a model with another kernel differs by > 0.1 |
| 15 | `training_takes_least_travel_for_any_loss`, `training_stays_in_the_directions_of_the_features` | 30 features of 12 examples, 500 steps: distance travelled against the least distance to weights with the same outputs | excess ≤ 1e-8 | steps scaled per coordinate (factors 0.1 to 10) travel at least 5% further than needed |
| 16 | `total_log_loss_on_a_line_is_at_most_the_blend`, `no_hill_between_two_settings`, `budget_of_movement_buys_its_share_of_log_loss` | 1000 pairs of weights, 101 fractions | loss − blend ≤ 1e-9; share of gap − loss removed ≤ 1e-9 | squared error on the sigmoid of the same linear model breaks the blend in some pair by > 1e-3 |

## Hypotheses: claims the page argues or recollects

The toy for H1 and H2: 50 inputs, 100 training examples, 5000 held-out examples to fit a
temperature, 20 000 test examples. Labels are drawn from the sigmoid of a true linear
score of standard deviation 3. The model is linear in its weights (with a bias), trained
by full-batch gradient descent on the mean cross-entropy from zero, rate 0.5.

| # | Claim | Holds if |
|---|---|---|
| H1 | Training longer makes the model more confident, right or wrong | mean confidence on the wrong test answers is higher at 100 000 steps than at 100 steps, and at 100 000 steps mean confidence exceeds accuracy by ≥ 0.05 |
| H2 | A temperature fitted on held-out data repairs much of it | at 100 000 steps the fitted temperature lowers test log loss by ≥ 10%, and test accuracy is unchanged (exactly) |
| H3 | Label smoothing or weight decay stop the weights growing; hard labels do not | separable 2D data (40 points): norm at 100 000 over norm at 10 000 steps is ≤ 1.01 with labels 0.9/0.1 and with weight decay 0.01, and ≥ 1.1 with hard labels |
| H4 | The direction tends to the widest-margin one (Soudry et al.) | same data: cosine with the widest-margin direction (bias counted as a feature) is larger at 100 000 steps than at 100, and ≥ 0.99 at 100 000 |
| H5 | Growth without limit, slowly | same data, hard labels, 1 000 000 steps: the gain in norm over each of the last three factors of 10 (1e3→1e4→1e5→1e6) is within 25% of their mean |
| H6 | Under cross-entropy the rate of a kernel direction changes during training | a random linear model (12 examples, 30 features): the share of the step's error along the top eigenvector removed by one step, `1 − |e(t+1)|/|e(t)|`, differs between step 0 and step 2000 by a factor of ≥ 2; under squared error by a factor within 1e-6 of 1 (over steps where the error is above 1e-8) |
| H7 | Squared error on the sigmoid stalls when confidently wrong; cross-entropy does not | one score, label 1, start −6, rate 1: cross-entropy passes prediction 0.5 within 20 steps, squared error needs ≥ 10 times as many |
| H8 | With K classes and smoothing e, the best top score leads the others by ln((1−e+e/K)/(e/K)) | K = 3, 10, 100 and e = 0.1: gradient descent on the scores reaches the gap within 1e-3 |
| H9 | Softmax computed by the textbook formula overflows; subtracting the largest score does not | at scores (1000, 0, 0) the textbook formula gives a non-finite value and the shifted one gives (1, 0, 0); in float32 the textbook formula fails at 100 |
