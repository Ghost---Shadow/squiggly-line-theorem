# Predictions for `perceptron.ipynb`

Written before the first run. This file is not edited after it. A failed check is reported as
failed. All runs are on the CPU with fixed seeds.

## Checks of the theorems

| # | theorem | what is computed | tolerance | control that must fail |
|---|---|---|---|---|
| C1 | `perceptron_mistake_bound` (and the two facts it rests on) | 300 separable sets, dimensions 2, 5, 20: mistakes against `(radius / margin)²`; after every mistake the progress and the squared size | none above the bound; 1e-9 on the two facts | 15 per cent of the labels flipped (100 sets in dimension 2): at least half pass the clean bound |
| C2 | `margin_is_a_distance_to_the_boundary` | 200 points, each against 2000 points of the boundary, unit direction | no distance below `abs(score) - 1e-12` | direction of length 2: some distance is below `abs(score)` |
| C3 | `flipping_a_classifier_needs_a_move_of_score_over_slope` | the fold score (slope limit `sqrt 2`) and 20 random ReLU nets (slope limit: product of spectral norms), 100 000 random pairs each | `score <= slope_limit × distance + 1e-9` | the fold score with a claimed slope limit of 1: some pair breaks it |
| C4 | `no_flat_boundary_splits_xor` | 200 000 random flat scores on the four corners | none gets 4 of 4 | the same search with the fold as a feature: at least one gets 4 |
| C5 | `two_flat_scores_do_not_split_xor` | 200 000 random pairs of flat scores | none gets 4 of 4 | pairs with the product as a third feature: at least one gets 4 |
| C6 | `one_lifted_feature_splits_xor`, `one_fold_splits_xor` | the perceptron on lifted and on folded corners, 1000 passes at most | reaches a clean pass, mistakes at most the bound | the raw corners: no clean pass in 1000 passes |
| C7 | `table_lookup_fits_anything` | least squares with one feature per input, 16 inputs, random labels, 100 draws | largest error below 1e-10 | with one feature per input for only 15 of the 16, the largest error is above 0.01 in the median |
| C8 | `flat_layer_names_the_nearest_anchor`, `anchor_scores_highest_at_itself` | 10 000 inputs, 10 anchors, dimensions 2, 5, 20 | the highest score is the nearest anchor every time | score without the `- norm(anchor)²` term: agreement below 100 per cent |
| C9 | `cross_entropy_of_a_sure_label_is_greater_than_zero` | gradient descent on a 4 class sure label, 100 000 steps | loss above 0 and falling at every recorded step | one class only: the loss is exactly 0 |
| C10 | `no_free_lunch` | all 256 labellings of 8 inputs, every input, both guesses | exactly 128 agree | only the labellings a flat boundary can make: some guess agrees with more than half |
| C11 | `flat_is_best_on_an_unseen_label` | mean squared error over 200 000 labels `+1` or `-1` with equal chance, 61 predictions | within 0.02 of `prediction² + 1`; smallest at `abs(prediction) <= 0.1` | chance 0.8 of `+1`: the smallest is not near 0 |

## Hypotheses (no theorem covers them)

| # | claim | prediction and threshold |
|---|---|---|
| H1 | a smaller margin costs more mistakes (the theorem gives only a ceiling) | dimension 5, 200 points, 30 draws each: median mistakes at margin 0.02 is at least 3 times that at margin 0.5 |
| H2 | the number of weights does not set the number of mistakes | margin 0.1, radius at most 1, 200 points, 30 draws: median mistakes in dimension 1000 is within a factor 3 of dimension 10 |
| H3 | features far from the origin make the perceptron slow | 2 features plus a constant 1, both features shifted by 10, 30 draws: median mistakes at least 5 times the unshifted. Control: multiplying every input, the constant too, by 100 leaves every mistake count the same |
| H4 | the smallest hidden layer often fails to train on XOR | ReLU net, one hidden layer, full batch gradient descent, squared error, 500 starts: width 2 solves fewer than 90 per cent, width 8 at least 95 per cent. Width 1 solves none (argued: the output is monotone in one linear form) |
| H5 | a learner helps on new inputs when nearby inputs have nearby labels | 1-nearest neighbour, 200 training points in the unit square, 2000 test points, 20 draws: accuracy at least 0.85 for a smooth labelling, between 0.45 and 0.55 for labels drawn by coin |
| H6 | no free lunch also holds for a learner that looks at the other labels (argued, not the Lean statement) | 8 inputs, train on 7, three learners (nearest neighbour, majority vote, perceptron), all 256 labellings: mean accuracy on the unseen input is exactly 0.5 |
