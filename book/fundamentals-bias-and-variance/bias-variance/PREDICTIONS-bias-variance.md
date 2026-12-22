# Predictions for "Bias and variance, and what the dial is"

Written 22 Dec 2026, before any run of `bias_variance.ipynb`. Not edited after the first run.
"Standard error" means the standard error of the measured mean over the draws.

**Common set-up for checks 1 to 4, 6 and 7.** A linear model with 40 weights and 2 training
rows. The kernel has strengths 3 (signal) and 1 (noise) along two orthonormal directions that
are rotated away from the axes. The new input picks up 6 of the signal and 1 of the noise, so the
ideal answer is 2. A floor is put in by ridge regression (penalty = floor).

## Checks, one for each theorem

1. `expected_squared_error_splits_into_signal_and_noise`. Gaussian noise overlap, mean 0,
   spread 1, 20 000 draws, floors 0, 0.25, 0.5, 0.75, 1, 1.5, 2, 3, 6. **Pass:** at every floor the
   measured mean squared error is within 4 standard errors of `bias² + 1 / (1 + floor)²`.
   **Control:** noise of mean 0.5. The measured error at floor 1 is more than 10 standard errors
   from `bias² + mean square / (1 + floor)²`.
2. `bias_variance`. Skewed label noise (exponential minus 1), 400 000 fits at floor 1.
   **Pass:** the mean of `(error)²` is within 4 standard errors of `bias² + variance`, with the
   population variance. **Control:** the same noise without the minus 1 (mean 1). The gap to
   `bias² + mean square` is more than 10 standard errors.
3. `floor_shrinks_the_signal_term`. 200 random problems (strength 0.1 to 10, overlap -5 to 5,
   floor 0 to 10). **Pass:** noiseless ridge answer minus the true answer equals
   `-(true × floor / (strength + floor))` to 1e-9. **Control:** the signal split equally over two
   directions of strengths `s` and `4 s` while the formula uses `s`: median gap above 0.01.
4. `answer_of_split_fit_at_a_new_input`. 100 random problems, 40 weights, random start, fit by
   gradient descent. **Pass:** the new answer equals start answer + signal move + noise move to 1e-8,
   both for the bare features and with spare features of height `sqrt(floor)` added (strengths
   become strength + floor). **Control:** the noise direction turned 30 degrees towards the signal
   direction: median gap above 0.01.
5. `the_expected_squared_error_of_a_readout_weight_is_least_at_the_decay_noise_squared_over_target_squared`.
   One weight, 20 training rows, settings (strength, target, noise) = (3, 2, 1), (1, 2, 1),
   (10, 0.5, 1), (0.3, 1, 0.5); 400 decays on a log grid; 40 000 noise draws. **Pass:** in every
   setting the decay with the least measured error is within 10% of `noise² / target²`, and that least
   measured error is within 3% of `noise² target² / (target² strength + noise²)`. **Control:** setting
   (3, 2, 1) with noise of mean equal to its spread: the best decay is more than twice
   `noise² / target²`.
6. `raising_the_floor_raises_the_bias`. Noiseless fits, strengths 0.1, 1, 3, 10, 25 floors from 0 to
   6. **Pass:** the measured squared bias never falls. **Control:** strength 3 with floors -4 then -2
   (the hypothesis `0 ≤ lower_floor` broken): the squared bias falls.
7. `raising_the_floor_lowers_the_variance`. 20 000 noise draws, noise strengths 0, 0.1, 1, 10, 25
   floors from 0.01 to 6. **Pass:** the measured variance never rises. **Control:** noise strength 1
   with floors -2 then -0.5 (the hypothesis `0 < lower_floor` broken): the measured variance rises.

## Hypotheses, for claims with no theorem on this page

- **H1, the best floor when signal and noise lie in different directions.** For strengths 3 and 1
  the measured best floor (200 000 draws) is within 10% of the root of
  `a² λs μ (λe + μ)³ = v (λs + μ)³` (a = 2, v = 1; about 0.79) and more than 50% away from
  `noise² / target²` read as `v / (a² λs)` or `v / (a² λe)` — whichever of the two is nearer the
  root must still be more than 50% away. Also: in 200 random problems with unequal strengths, a
  floor above 0 always has less error than floor 0 (from the formulas, not measured).
- **H2, many directions.** With 10 directions and independent noise in each, the measured error at
  floors 0.1, 1, 3 is within 4 standard errors of `(sum of biases)² + sum of variances`.
  **Control:** `sum of squared biases + sum of variances` is more than 10 standard errors off.
- **H3, model size and the peak.** Random ReLU features, 30 training points, label noise 0.2,
  numbers of features 5, 10, 15, 20, 25, 30, 35, 45, 60, 100, 300, 1000; minimum-norm least squares;
  200 noise draws, 20 feature draws; variance averaged over test inputs, median over feature draws.
  (a) The variance is largest at 30 features. (b) At 300 features it is under a tenth of the peak.
  (c) The weakest strength of the features is smallest at 30. (d) The rank correlation between the
  variance and the mean squared travel of the noise part, over the sizes, is at least 0.8.
- **H4, "a long trip disturbs the function everywhere".** In the runs of H3 at 30 features, the
  noise moves the answer by more than the noise level 0.2 (root mean square over noise draws) on at
  least half of the test inputs; at 1000 features it does so on less than a fifth.
- **H5, stopping early as a floor.** Gradient descent from zero with rate `r`, stopped after `t`
  steps, on directions of strengths 0.01 to 1: the share of each direction that it fits differs
  from the share fitted by the floor `1 / (r t)` by at most 0.3, and somewhere by more than 0.05
  (so the two are close and not the same).
- **H6, a network that is not linear.** A tanh network with two hidden layers of 128, 30 training
  points, label noise 0.3, 64 noise draws, weight decay (penalty on the summed squared weights,
  added to the mean squared error) 0, 1e-5, 1e-4, 1e-3, 1e-2, 1e-1; one seed for the
  initial weights, shared by all draws; 6 000 Adam steps. Predicted: the squared bias does not fall
  and the variance does not rise from one decay to the next (a step counts against only if it is
  more than 10% the wrong way), and the error is least at a decay that is neither the first nor the
  last.
