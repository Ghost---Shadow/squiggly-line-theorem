# Predictions for `weight_decay.ipynb`, written before any of its runs

Written 22 Dec 2026. Not edited after the first run. A failed check is reported as failed.
"Share" means the share of the start error that is left, unless it says "learned".
The older notebooks (`weight_decay_and_early_stopping.ipynb`, `when_to_stop.ipynb`) have been
run before and their numbers are known; the checks below are new runs in new settings, except
where a check says it repeats an old one.

Linear models are NumPy, float64, seeded. "SE" is the standard error of a mean over noise draws.

## Theorem checks (each with a control that must fail)

- **C1 `benign_overfitting`.** 20 points, 8 real features, 200 junk features with
  `J J^T = strength × I` exactly, 9 junk strengths from 0.01 to 100. Nearest fit of the whole model
  by least squares. Pass: training residual below 1e-9; answer at a new input (junk part zero)
  within 1e-9 of the theorem's formula and of the ridge fit on the real features with
  `decay = junk strength`; noise term within its cap. Control: 25 random junk columns (not
  tight): the answer differs from the ridge answer by more than 0.05 at some strength.
- **C2 `decay_step_rests_at_the_weight_decay_fit`.** Residual along one kernel direction. One decay
  step from the formula fit moves less than 1e-12; gradient descent with decay from the start ends
  within 1e-9 of it. Control: residual mixed from two directions: the step moves more than 1e-3.
- **C3 `weight_decay_fit_is_a_resting_point`.** `‖data pull − penalty pull‖` along the line from the
  start to twice the fit is below 1e-12 at the fit. Control (mixed residual): its smallest value on
  the line is above 1e-2.
- **C4 `weight_decay_leaves_a_share_of_the_residual`.** Gradient descent with decay run to rest, 25
  decay values from 0.01 to 100 times the strength: share within 1e-9 of `decay/(strength+decay)`.
  Control (mixed residual): distance from the formula, over the start error, above 0.05 somewhere.
- **C5 `weight_decay_is_spare_parameters`.** Shift of the answer at a new input, from the same runs,
  within 1e-9 of `overlap/(strength+decay)`. Control (mixed residual, ridge fit solved directly):
  differs from the formula by more than 0.01 somewhere.
- **C6 `early_stopping_leaves_at_most_what_weight_decay_leaves`.** 201 rates in [0, 1], steps 0 to
  1000, gradient descent run: share never above `1/(1+steps×rate)` (slack 1e-12). Control rate 1.9:
  the absolute share is above the bound by more than 0.1 at step 3.
- **C7 `early_stopping_and_its_matching_weight_decay_differ_by_at_most_a_half`.** 1001 rates in
  [0, 1], steps 1 to 2000, gradient descent run. Gap = matched share minus stopped share is at least
  −1e-12 and at most 0.5 + 1e-12. Predicted places of the largest gap: over all rates and steps, 0.5
  at rate 1 and 1 step; for 2 steps, between 0.33 and 0.36; for every step count from 50 to 2000,
  the largest over rates is between 0.200 and 0.215; over rates at most 0.1, between 0.21 and 0.22
  (the sibling page's 0.214). Control rate 1.9, 1 step: gap above 0.5.
- **C8 `matching_penalty_gives_the_same_share`.** (Repeats an old check.) Ridge fit solved on 8
  points, 12 weights, 5 learning rates, step counts up to 5000: share within 1e-9 of
  `1/(1+steps×rate×strength)`. Control: decay for twice the steps differs by more than 0.05.
- **C9 `expected_error_along_a_pattern_is_unlearned_signal_plus_learned_noise`.** Gradient descent
  on 20000 noise draws (signal 0.4, noise sd 0.2): mean squared error at 9 step counts within 4 SE
  of the formula. Control: noise with mean 0.3: more than 10 SE off at some step count.
- **C10 `best_share_to_learn_is_signal_over_signal_plus_noise`.** Smallest measured mean error over
  steps 0 to 400 is within 4 SE of the formula's best error, and the share there is within 0.03 of
  0.8. Control (noise mean 0.3): the share there differs from 0.8 by more than 0.15.
- **C11 `error_along_a_pattern_falls_until_the_best_share_and_rises_after`.** Step to step, the
  measured mean error falls while the share is below 0.75 and rises while it is above 0.85.
  Control (noise mean 0.3): at least one step breaks this.
- **C12 `residual_at_the_noise_level_is_half_way_to_the_best_stop`.** Rate chosen so the expected
  squared residual equals the noise variance at step 20 exactly. Measured mean squared residual at
  step 20 within 4 SE of 0.04; measured error smallest at step 40, give or take 2. Control (noise
  mean 0.3): the best step is more than 5 steps from 40.
- **C13 `stopping_when_the_residual_reaches_the_noise_level_costs_at_most_twice_the_best`.** 41
  signal-to-noise ratios from 0.1 to 10, sampled noise: measured error at the noise-level share over
  measured smallest error is at most 2.05. Control: stopping at a residual of a quarter of the noise
  variance gives a ratio above 2 somewhere.
- **C14 `one_step_count_for_all_patterns_costs_at_most_unlearned_signal_plus_noise_let_in`.** 5
  strong patterns (rates 0.2 to 1) with signal, 30 weak (rates up to 0.001) without, 2000 draws,
  steps 1 to 3000: measured total error at most the bound plus 4 SE. Control: the weak patterns
  carry signal too: the bound is exceeded at some step.
- **C15 `step_chosen_on_held_out_data_is_within_twice_the_estimate_error_of_the_best_step`.** 300
  data sets; `eps` = largest distance between held-out estimate and true error over the steps:
  chosen true error at most best + 2 eps in every data set. Control: claim `eps/10` instead: at
  least one data set breaks it.
- **C16 `small_gradient_means_close_to_the_fully_trained_weights`.** 20 points, 5 weights, every
  step of 2000: distance to the trained weights at most gradient length over the floor. Control: a
  floor claimed ten times too large is broken at some step.

## Repeated from the old notebook (kept, verdicts expected as before)

Noisy labels: test error at the validation-chosen step at least 20 percent below step 3000; without
noise the test error keeps falling.

## A small real network (claims the page only argues)

Network: tanh, 1 → 64 → 64 → 1, 40 training points of `sin(3x)` on [−1, 1] with noise sd 0.3, sum
of squares loss times one half, full-batch gradient descent, one seed. Early stopping at `t` steps
against training to rest with weight decay `1/(learning rate × t)` pulling towards the start weights,
for 12 step counts spread on a log scale. Errors on 2000 test points against the noise-free curve.

- **H1.** At the step chosen on a validation set, the two test errors differ by less than 20 percent
  of the early-stopping one.
- **H2.** At that step, the root mean square difference of the two fitted functions on the test
  inputs is below 0.1 (the curve has amplitude 1).
- **H3.** For at least 9 of the 12 step counts the matched decay gives a function closer to the
  stopped one than both decay ×10 and decay ÷10 (the control).
- **H4.** For at least 10 of the 12 step counts early stopping has a training error no larger than
  weight decay (the network analogue of the proved inequality; no theorem covers it).
- **H5 (control with a theorem).** The same comparison for a model linear in its weights (the same
  network with only the last layer trained, started at zero): the training-output difference is at
  most half the length of the labels at every step count, and early stopping's training error is no
  larger for all 12.
