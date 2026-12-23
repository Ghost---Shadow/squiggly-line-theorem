# Predictions for the page on mixing (written 23 Dec 2026, before any run)

Notebook: `mixing_graphs_diffusion.ipynb`. All runs are numpy on the CPU, one seed (7). This file is not
edited after the first run.

## Checks of the theorems

Each check has a tolerance and a control that must fail. A control "fails as it should" when the
conclusion of the theorem is broken by the stated margin once a hypothesis is dropped.

| id | theorem | number computed and pass rule | control that must fail |
|---|---|---|---|
| C1 | `depth_blurs_the_nodes` | 500 random weight tables, 5 nodes, floor 0.1, values in [0, 10], 1 to 8 layers: spread / (0.5^L * 10) never above 1 + 1e-9 | two groups that do not listen to each other: spread after 8 layers above the bound by at least 9 |
| C2 | `message_passing_layer_shrinks_the_spread` | 3 nodes, floor 0.2: a worst-case table reaches gap / bound = 1 within 1e-9; 2,000 random tables never above 1 + 1e-9 | a table with zero entries, floor 0.2 claimed: gap above 4 by at least 1 |
| C3 | `noising_step_keeps_total_variance_at_one` | 1,000 random rates and splits that sum to 1: total within 1e-12 of 1 | a split summing to 0.5: total differs from 1 by at least 0.1 |
| C4 | `signal_share_after_many_noising_steps` | iterated share equals (1-rate)^n within 1e-12; share measured on 1,000,000 noised Gaussian numbers within 0.005 | rates alternating 0.02 and 0.18: differs from 0.9^10 by at least 0.01 |
| C5 | `averaged_model_ignores_the_moves` | 8 cyclic shifts, random network: spread of the averaged model over shifts below 1e-12 | average over shifts 0, 1, 2 only (not a group): spread above 1e-3 |
| C6 | `averaged_model_is_no_steeper` | model sin(3 x0), slope limit 3: steepest measured ratio of the averaged model never above 3 (1 + 1e-9) | a move that does not keep distances, g = [[1,3],[0,-1]], model x1 (limit 1): averaged slope above 1.5 |
| C7 | `baseline_pushes_nothing_on_average` | 1,000 random policies of 6 actions: average push below 1e-12 | numbers summing to 0.9: average push above 0.005 somewhere |
| C8 | `subtracting_a_baseline_keeps_the_average_push` | same policies: change of average push below 1e-12 | a baseline that depends on the action: change above 0.01 |
| C9 | `guidance_moves_along_the_prompt_direction` | 10,000 random pairs: largest difference below 1e-12 | factor w instead of 1+w: difference above 0.1 |
| C10 | `guided_step_is_longer_by_one_plus_strength` | w from -1 to 10: lengths agree within 1e-12 relative | w = -3 (hypothesis 0 <= 1+w broken): the two sides differ by at least 1 step length |
| C11 | `guidance_is_not_an_average` | 10,000 cases, w in [0.1, 10]: distance to the stretch never below 1e-6 | w in [-1, 0]: distance below 1e-12 |
| C12 | `mixup_asks_for_the_least_slope` | a curved model that fits every blend of one pair: the identity holds within 1e-12 on 1,000 pairs of shares | a model that fits only the two ends: identity broken by at least 0.1 |
| C13 | `absolute_error_is_least_at_a_median` | labels with wild values: no centre on a fine grid has smaller summed absolute error | the mean as centre: summed absolute error larger than at the median by at least 1 |
| C14 | `weighted_mean_is_the_best_single_guess` | 1,000 random targets: none has smaller weighted squared spread than the mean | shares summing to 2: some target beats the "mean" |
| C15 | `random_directions_are_nearly_at_right_angles` | all 1,024 sign vectors of length one in 10 dimensions: mean square overlap equals (1/10) * squared length within 1e-12 | two coordinates made equal: differs by at least 0.05 |

## Hypotheses: claims no theorem covers

- **H1, sparse graph.** Ring of 20 nodes, each gives 1/3 to itself and each neighbour; values are 10 on
  one half and 0 on the other. Prediction: the spread is still 10 (within 1e-9) after 4 layers. At 30
  layers the bound obtained from the composed 10-layer table (three blocks of 10) is above 9.9 while the
  measured spread is below 6.
- **H2, links.** Same ring. Plain layers: spread below 1% of the start at 200 layers. A link to the
  previous layer (0.9 table + 0.1 identity): still below 1% at 400 layers. A link to the input
  (0.9 table applied to the current values + 0.1 the input values): above 10% at 200 layers.
- **H3, what a readout can still use.** Two communities of 100 nodes (link chance 0.1 inside, 0.02
  across), 8 noisy features (class means plus and minus 0.25 per coordinate, noise 1), features smoothed
  L times, logistic regression trained for 500 steps (rate 0.5, penalty 0.001) on 40 nodes, 20 random
  graphs, median test accuracy. Prediction: on the features as they are, accuracy above 0.85 at 2 layers
  and below 0.65 at 64 layers; with each feature column rescaled to mean 0 and spread 1 after smoothing,
  accuracy above 0.8 at 64 layers.
- **H4, the last step of a schedule.** Linear noise rates from 0.0001 to 0.02. With 1,000 steps the
  signal's share at the end is below 1e-4; with 100 steps and the same end rates it is above 0.3.
- **H5, guidance over a whole sampling run.** Two classes of 30 points in the plane, centres (-1, 0) and
  (1, 0), spread 0.5. Ideal denoiser of the class and of all points, 200 noise levels from 5 to 0.01,
  500 starts. Fraction of end points further than 0.05 outside the convex hull of the class's examples:
  at most 1% at w = 0, at least 10% at w = 3. The mean distance to the other class's centre rises from
  w = 0 to w = 1 to w = 3.
- **H6, augmentation.** Inputs of length 8, a target that does not change under cyclic shifts, 40 training
  inputs, 1,000 random ReLU features, ridge 0.001 (times 8 for the augmented set). Median over 20 draws.
  The output's spread over shifts with augmentation is below 0.3 of that without. The augmented model is
  closer to the shift-averaged plain model than the plain model is.
- **H7, mixup.** 10 inputs in 5 dimensions with labels -1 or 1, 500 random tanh features, nearest fit.
  With 500 blends added, the mean gap between the model at a new blend and the straight line between the
  two labels is below 0.5 of the gap without, and the largest gradient length on the segments is smaller.
  Median over 20 draws.
- **H8, baseline and noise.** 5 actions, rewards 11 to 15, uniform policy. Total variance of the one-sample
  push with baseline 0 is above 10 times that with the mean reward as baseline. A baseline of minus the
  mean reward gives more than twice the variance of baseline 0.
- **H9, wild labels.** 100 labels from a standard Gaussian, 10 replaced by 100. The mean moves more than 5
  times as far as the median. Median over 200 draws.
- **H10, overlap with high chance.** 100,000 random unit vectors in 100 dimensions against one fixed unit
  vector: the share with overlap above 0.3 in size is below 1%.
