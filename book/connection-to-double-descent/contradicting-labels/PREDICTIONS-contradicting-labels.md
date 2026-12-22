# Predictions for the notebook of "Paradoxical data"

Date: 22 Dec 2026. Written before any experiment was run. Copied word for word from the manager's brief;
not edited afterwards.

Paradoxical data: the same input `x` with two different labels `y` and `y'`.

## Section 1. Squared loss: the model goes to the mean and the loss stops at the spread

Model A (linear in its weights): the waves `1, cos πx, sin πx, cos 2πx, …` on `[-1, 1]`, 9 features, fitted by
`torch.linalg.pinv`. Model B: a ReLU network, 2 hidden layers of 64 units, trained by full-batch gradient descent
(or Adam, say which) on the squared loss, summed over the points.

Data: 12 inputs spread over `[-1, 1]`, labels `sin(3x)`. Then add one more point: a copy of one input (say the
one nearest 0.3) with its label moved up by `Δ = 1`.

- **P1** (checks `loss_equals_the_spread_exactly_when_the_model_gives_the_mean_label` and
  `loss_on_repeated_inputs_is_the_loss_against_the_mean_labels_plus_the_spread`): for model A and for 200 random
  weight vectors, the loss minus the loss against the mean labels equals the spread `Δ²/2 = 0.5` to `1e-9`.
  For model B after training (it has room to fit the 12 mean labels), the output at the doubled input is within
  0.01 of the mean label and the summed loss is within 0.001 of 0.5.
- **P2** (checks `at_the_mean_label_the_gradients_of_the_samples_cancel_and_do_not_vanish`): at the end of
  training model B, the gradient of the summed loss by the weights has a norm below 1% of the norm of the
  gradient of either of the two contradicting samples alone; those two gradients are opposite (cosine below
  −0.99) and of equal norm (within 2%).
- **P5** (a hypothesis): train model B with stochastic gradient descent, batch size 1, constant learning rate,
  from the trained weights, for 4000 steps, at two learning rates, one half of the other. The standard deviation
  over the last 2000 steps of the output at the doubled input is above zero at both, and its ratio (small rate
  over large rate) is between 0.35 and 0.75. At a clean input far from the doubled one the standard deviation is
  less than a third of that at the doubled input.

## Section 2. Cross-entropy: the probability goes to the share, and the weights stop growing

A logistic model on one input feature plus a bias is enough; also the ReLU network of section 1 with one logit.

- **P3** (checks `cross_entropy_of_contradicting_labels_is_least_at_the_share_of_each_label` and
  `one_yes_and_one_no_cost_at_least_two_log_two`): at one input with 3 labels yes and 1 label no, on a grid of
  999 probabilities the cross-entropy is least at 0.75 (nearest grid point); with 1 yes and 1 no the least value
  is `2 log 2 = 1.3863` to four places.
- **P6** (a hypothesis; the clean half is recollected from Soudry et al. 2018 and not proved in the book): train
  the network on two data sets by full-batch gradient descent for 20 000 steps. Clean: 12 inputs, label yes
  where `sin(3x) > 0`. Paradox: the same, and one input doubled with the opposite label. On the clean set the
  largest absolute logit over the training inputs is larger at step 20 000 than at step 2 000 by at least 20%.
  On the paradox set the logit at the doubled input stays within 0.05 of 0 from step 2 000 on, and the loss
  stays above `2 log 2`.

## Section 3. The two copies moved apart

Two labels that differ by `Δ = 1` at inputs a gap `g` apart, `g` in `1, 0.3, 0.1, 0.03, 0.01, 0.003, 0.001`,
centred at 0.3, inside the 12 clean points of section 1 (drop the clean point nearest 0.3 so that nothing else
is closer than the gap).

- **P4** (checks `fitting_both_labels_needs_a_slope_of_their_difference_over_the_gap` and, with the feature
  map, `fitting_two_labels_needs_travel_of_their_difference_over_the_feature_distance`, which the manager is
  adding: for a model `weights · features(x)`, fitting both labels needs
  `‖weights‖ ≥ |y − y'| / ‖features(x) − features(x')‖`): model A with 33 features (more features than points,
  smallest-weights fit) fits every label; at every gap its largest slope on a fine grid is at least `Δ/g` and
  its weight norm is at least `Δ / ‖features(x) − features(x')‖`.
- **P7** (a hypothesis): the weight norm of that fit grows as the gap shrinks, by a factor between 5 and 20 for
  each tenfold shrink of the gap, between `g = 0.1` and `g = 0.001`.
- **P8** (a hypothesis; checks the floor
  `two_labels_a_gap_apart_cost_at_least_half_the_square_of_what_the_slope_cannot_cover` from the other side):
  train model B with weight decay `1e-3` at each gap (same steps for every gap, say how many). Measure its
  largest slope `L` on a fine grid between the two inputs, and the summed squared residual at the two points.
  The residual is at least `max(0, Δ − L g)² / 2` at every gap (this half is the theorem and must hold), and
  for `g ≤ 0.01` the two outputs are within 0.1 of each other, that is, the network gives up and answers near
  the mean.

For every nearest (Euclidean) distance you report, report the vertical residual next to it. Size any sample grid
for the steepest slope (`Δ/g` at the smallest gap is 1000: a grid of 200 000 points on `[-1, 1]`, or a local
grid between the two inputs).

## Section 4. Double descent with contradicting data

Model A with `p` features, `p` from 2 to 60, fitted by `pinv`. Clean test set: 400 inputs on `[-1, 1]` with
labels `sin(3x)`. 200 draws of the label noise per setting; report medians (and say so).

- Data set S (single): 20 inputs, labels `sin(3x)` plus noise of standard deviation 0.3.
- Data set D (doubled): 10 inputs, each twice, so 20 points; labels `sin(3x)` plus independent noise 0.3.
- Data set N (nearly doubled): as D but the second copy of each input is moved by a gap `g` in
  `0.03, 0.003, 0.0003`.

- **P9** (a hypothesis): on D the median test error peaks at `p = 10`, the number of distinct inputs, and not at
  `p = 20`. The fit on D equals the fit on the 10 mean labels (largest difference of the weights below `1e-8`
  at every `p`; this half follows from the theorem `models_are_ordered_by_their_loss_against_the_mean_labels`
  and is an `assert`). The training loss on D at `p ≥ 10` equals the spread inside the inputs (to `1e-8`), and
  is not zero.
- **P10** (a hypothesis): on N, for every gap, the peak is at `p = 20`, and its height grows as the gap shrinks
  (larger at 0.003 than at 0.03, larger at 0.0003 than at 0.003). On N there is no second peak at `p = 10`
  higher than twice the error at `p = 8`.
- Also measure, with no prediction: the test error of D against test labels that carry the same noise (0.3),
  next to the clean test error; the difference should be read off, not assumed.

## Addendum, written after the first run (22 Dec 2026), because P9 held by a thin margin on one draw of inputs

P11 (a hypothesis): over 30 draws of the 10 inputs of data set D (seeds 0 to 29, 200 draws of the label noise each), among p from 5 to 60 the largest median clean test error of D is at p = 10 in at least 24 of the 30 draws.

## Addendum 2, written after sections 1 to 4 were run (22 Dec 2026), before section 5 was run

- **P12 (merge, drop or keep).** Data: 10 random inputs on [-1, 1], each with a second copy a gap away, gap in 0 (exact copies), 0.003 and 0.0003; labels sin(3x) plus independent noise 0.3; clean test set as in section 4; 30 input draws. Treatments: keep (fit the 20 points as they are); merge (each pair replaced by one point at the mean input with the mean label, 10 points); drop (keep the first of each pair, 10 points); ridge (keep the 20 points, weights = Fᵀ (F Fᵀ + 0.001 I)⁻¹ y). Model A at p = 5 and p = 60. Predictions: (a) at p = 60 and gaps 0.003 and 0.0003, merge has a median clean test error less than half that of keep; (b) merge has a lower median test error than drop at both p and all three gaps; (c) at p = 60 and gaps 0.003 and 0.0003, ridge is within a factor 2 of merge (either way).
- **P13 (finding them).** Data: 40 random inputs on [-1, 1], labels sin(3x) plus noise 0.05; then 5 of them get a near-copy 0.002 away whose label is the clean value plus noise plus a shift of +1 or -1 (the wrong label). Rule (the theorem `two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right`): flag a pair of points when |y − y'| > slope_limit × |x − x'| + 2 × tolerance, with slope_limit = 3 (the largest slope of sin(3x)) and tolerance = 0.15 (three times the noise). Check all pairs. Prediction: in at least 190 of 200 draws (inputs and noise both redrawn), exactly the 5 planted pairs are flagged and no other pair.
- **P14 (which of the two is wrong).** Same data as P13. For each planted pair, fit model A with p = 5 on all 45 points and call wrong the label of the pair that is farther from the fit. Prediction: over 200 draws, the wrong label is named in at least 90% of the 1000 planted pairs. Also report, with no prediction: the same at p = 9 and p = 60, and the share of pairs where the two misses differ by less than 0.01 (a tie).
- **P15 (a loss the minority cannot pull).** Section 1's data, but the doubled input now has three points: two with the clean label and one with the label moved up by 1. Train model B (same network, 20 000 Adam steps, same schedule) once with the summed squared loss and once with the summed absolute loss. Prediction: with the squared loss the output there is within 0.01 of the clean label plus 1/3; with the absolute loss it is within 0.05 of the clean label. (The manager is adding the theorem: with the absolute loss, the label with more copies is a best answer.)
