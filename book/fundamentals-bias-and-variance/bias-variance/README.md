# Bias and variance, and what the dial is

**Proofs:** [`BiasVariance.lean`](../../connection-to-double-descent/noise-on-double-descent/BiasVariance.lean), [`BenignOverfitting.lean`](BenignOverfitting.lean), [`TentClock.lean`](../../why-networks-obey-it/a-tent-stack-on-a-clock/TentClock.lean), [`ManyDirections.lean`](ManyDirections.lean).
**Experiments:** [`bias_variance.ipynb`](bias_variance.ipynb), with its [predictions, written before the run](PREDICTIONS-bias-variance.md).
**In the repository:** the longer chapter beside this page is [Bias and variance](../bias-and-variance/README.md).

> **Why it matters.** The trade-off between underfitting and overfitting is real, but the dial that
> moves it need not be the size of the model.
>
> **Where it fits.** The full page behind [Bias and variance](../bias-and-variance/README.md). [Weight
> decay and early
> stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md)
> looks at the dials people use.

> Regularise more and you underfit, less and you overfit. The expected
> squared error of a fit is its bias squared plus its variance. A floor
> added under every strength raises the first and lowers the second. So the
> trade-off is real, and its dial is the floor, not the size of the model. And with
> noise along a second direction, a small enough floor always beats none.

**How to read this page.** It is a short course in sixteen sections. Sections 1 to 3 give the
idea, an example you can do by hand, and what "a floor" means. Sections 4 to 11 are the
eight theorems: each in plain words, then in Lean, then the idea of the proof and a
measured graph. Sections 12 to 15 go past the theorems, with measurements and arguments.
Section 16 says what to do with it. Read a theorem's plain words first, and its Lean
statement only if you want the exact hypotheses.

**Prerequisites.** *Strength*, *travel* and *kernel* each have a picture in
[Preliminaries](../../front-and-back-matter/preliminaries/README.md). School algebra and
the idea of an average over random draws are enough. A **strength** is an eigenvalue of
the kernel: how much the features stretch one direction of the labels. Fitting with a
floor is **ridge regression**.

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured** (in the
notebook, with the number of draws and seeds), **argued**, **recollected** (from the
literature, not checked here) or **open**.

## 1. The idea

The oldest rule about model size is the bias and variance trade-off (**recollected**:
Geman, Bienenstock and Doursat 1992). A model that is too stiff misses the pattern: that
is **bias**. A model that is too loose follows the noise in its labels: that is
**variance**. The best model sits in between.

Double descent seemed to break this rule, because very loose models do well
(**recollected**: Belkin and others 2019 [@belkin2019reconciling]; Nakkiran and others 2019
[@nakkiran2020double]). The kernel picture keeps both. It shows what the trade-off turns
on, and it is not the size of the model.

## 2. An example you can do by hand

A signal lies along a direction of strength 3, and the new input picks up 6 of it. So the
right answer is `6 / 3 = 2`. Noise lies along a second direction of strength 1. The new
input picks up `+1` or `−1` of it, with equal chance.

With a floor, the fit divides each overlap by its strength plus the floor:

```
answer  =  6 / (3 + floor)  ±  1 / (1 + floor)
```

| floor | the two answers | bias | bias² + variance |
|---|---|---|---|
| 0 | 3 and 1 | 0 | 0 + 1 = 1 |
| 1 | 2 and 1 | −0.5 | 0.25 + 0.25 = 0.5 |
| 3 | 1.25 and 0.75 | −1 | 1 + 0.0625 = 1.0625 |

Check the middle row the long way. The errors are `2 − 2 = 0` and `1 − 2 = −1`. The mean
of their squares is 0.5, the same as bias² plus variance.

![Diagram, a schematic drawn by the notebook from the numbers of the example: three number lines for the floors 0, 1 and 3. The right answer is at 2. At floor 0 the two answers are 3 and 1, centred on 2. At floor 1 they are 2 and 1, centred on 1.5, so the bias is minus 0.5. At floor 3 they are 1.25 and 0.75, centred on 1. Each line shows bias squared plus variance: 1, 0.5 and 1.0625.](diagram-floor-moves-the-two-answers.png)

*A schematic of the table, not a measurement. Going down, the centre of the two answers
moves away from 2 (bias), and the two answers move together (variance).*

## 3. Where the floor comes from

A floor is a number added to every strength. Three things in training do it.

- **Weight decay.** The fit that weight decay rests at divides by the strength plus the
  decay (**proved**: `decay_step_rests_at_the_weight_decay_fit`, when the residual lies along one direction,
and `weight_decay_is_spare_parameters` for the answer at a new input).
- **Spare parameters.** Extra features of the same strength in every direction add that
  strength to each (**proved**: `strengths_add` and `benign_overfitting`).
- **Stopping early.** Close to a floor, and not the same. After `n` steps, gradient
  descent leaves at most the share of the error that the floor `1 / (n × rate)` leaves
  (**proved**: `early_stopping_leaves_at_most_what_weight_decay_leaves`, with
  `rate × strength` at most 1). **Measured**, on 50 strengths from 0.01 to 1 at rate 0.1,
  over 5 000 steps: the fitted shares differ by at most 0.214.

![The share of a direction that is fitted against its strength, after 30, 100 and 1000 steps of gradient descent (solid) and with the floor one over rate times steps (dashed). The solid lines lie above the dashed lines and have the same shape.](stopping-is-nearly-a-floor.png)

*Hypothesis H5, held: the largest difference of shares is 0.214, between the predicted
0.05 and 0.3. Stopping fits more than its floor does, never less.*

*Takeaway: weight decay and spare features are a floor; early stopping with small steps is nearly one.*

## 4. Theorem 1: the error splits into a signal part and a noise part

**In plain words.** A signal lies along one direction and noise of mean zero along another.
With a floor, the expected squared error at a new input is exactly the squared bias of the
signal plus the variance that the noise brings.

```lean
theorem expected_squared_error_splits_into_signal_and_noise
    {noise_overlap : NoiseTerm Outcomes}
    (noise_overlap_has_mean : Integrable noise_overlap noise_distribution)
    (noise_overlap_sq_has_mean :
      Integrable (fun outcome => noise_overlap outcome ^ 2)
        noise_distribution)
    (noise_overlap_mean_zero :
      ∫ outcome, noise_overlap outcome ∂noise_distribution = 0)
    (signal_overlap : ℝ)
    {signal_strength : ℝ}
    {noise_strength : ℝ}
    {floor : ℝ}
    (signal_strength_ne_zero : signal_strength ≠ 0)
    (raised_strength_ne_zero : signal_strength + floor ≠ 0) :
    let true_answer        := signal_overlap / signal_strength
    let fitted_signal_term :=
      signal_overlap / (signal_strength + floor)
    let mean_squared_error :=
      ∫ outcome,
        (fitted_signal_term
          + noise_overlap outcome / (noise_strength + floor)       -- the noise, divided by its raised strength
          - true_answer) ^ 2 ∂noise_distribution
    let bias_size          :=
      true_answer * GET_BIAS_FACTOR signal_strength floor          -- from `floor_shrinks_the_signal_term`; the sign goes when squared
    let noise_mean_square  :=
      ∫ outcome, noise_overlap outcome ^ 2 ∂noise_distribution
    let variance           :=
      noise_mean_square / (noise_strength + floor) ^ 2             -- dividing a number by `c` divides its mean square by `c ^ 2`
    mean_squared_error = bias_size ^ 2 + variance := by
```

*Read aloud:* the average squared error is the bias squared plus the mean square of the
noise overlap divided by the raised noise strength squared. `∫ ... ∂noise_distribution`
is the average over the draws of the noise. `GET_BIAS_FACTOR signal_strength floor` is
`floor / (signal_strength + floor)`.

**Why it is true.** The error is a fixed number, the bias (Theorem 3), plus the noise
divided by its raised strength. Theorem 2 says the two squares add. Dividing a random
number by a fixed one divides its mean square by the square of the fixed one.

![Two panels of expected squared error against the floor. Left, noise of mean zero: the measured points lie on the line bias squared plus noise mean square over one plus floor squared, a U shape with its bottom near 0.8. Right, the control with noise of mean 0.5: the measured points fall below the line, by 0.25 at floor 1.](error-is-bias-squared-plus-variance.png)

*What was measured. The example of section 2 with Gaussian noise, ridge fits with 40
weights, 20 000 draws. The error is 0.996 at floor 0, 0.484 at 0.75, 0.498 at 1 and 1.797
at 6. Every floor is within 0.52 standard errors of the formula (the floors share their
draws). The control, noise of mean 0.5, gives 0.311 at floor 1 against 0.562, 82 standard
errors apart, as it should.*

*Takeaway: for noise of mean zero, error = bias² + variance, with nothing left over.*

## 5. Theorem 2: they add, because the cross term averages away

**In plain words.** If the noisy part is zero on average, the average square of
`bias + noise` is `bias²` plus the average square of the noise.

```lean
theorem bias_variance
    {noise_part : NoiseTerm Outcomes}
    (noise_part_has_mean : Integrable noise_part noise_distribution)  -- `Integrable`: its average exists
    (noise_part_sq_has_mean :
      Integrable (fun outcome => noise_part outcome ^ 2)
        noise_distribution)
    (noise_part_mean_zero :
      ∫ outcome, noise_part outcome ∂noise_distribution = 0)       -- `∫ ... ∂`: the average over the draws of the noise
    (bias : ℝ) :
    let mean_squared_error :=
      ∫ outcome, (bias + noise_part outcome) ^ 2 ∂noise_distribution
    let variance           :=
      ∫ outcome, noise_part outcome ^ 2 ∂noise_distribution        -- the mean is zero, so the mean square is the variance
    mean_squared_error = bias ^ 2 + variance := by                 -- the cross term `2 * bias * noise_part` averages to zero
```

*Read aloud:* mean squared error is bias squared plus variance. The noise need not be
Gaussian or symmetric. Its average must be zero.

**Why it is true.** Multiply out the square: `bias² + 2 × bias × noise + noise²`. Average
the three terms one at a time. The middle one is a constant times the average noise, which
is zero.

![The running average of two times bias times noise part against the number of noise draws, on a log axis. For noise of mean zero the line settles on zero; for the control with noise of mean one it settles on minus 0.5.](cross-term-averages-away.png)

*What was measured. Skewed label noise (exponential minus 1), one ridge fit for each of
400 000 draws at floor 1. The measured error is 0.4995 and bias² plus variance is 0.5,
0.57 standard errors apart. The control keeps the mean of 1: 0.250 measured against 0.750,
446 standard errors apart, as it should.*

*Takeaway: the condition that matters is that the noise averages to zero.*

## 6. Theorem 3: a floor shrinks the signal by a fixed share

**In plain words.** With a floor, the signal term comes out too small. It loses the share
`floor / (strength + floor)` of the right value.

```lean
theorem floor_shrinks_the_signal_term
    (signal_overlap : ℝ)
    {signal_strength : ℝ}
    {floor : ℝ}
    (signal_strength_ne_zero : signal_strength ≠ 0)                -- so that the divisions below make sense
    (raised_strength_ne_zero : signal_strength + floor ≠ 0) :
    let true_signal_term   := signal_overlap / signal_strength     -- the right answer: the overlap over the strength
    let fitted_signal_term :=
      signal_overlap / (signal_strength + floor)                   -- the fit divides by the strength with the floor added
    let bias_factor        := GET_BIAS_FACTOR signal_strength floor
    fitted_signal_term - true_signal_term
      = -(true_signal_term * bias_factor) := by                    -- minus: the floor pulls the answer towards zero
```

*Read aloud:* fitted minus true is minus the true term times the bias factor.

**Why it is true.** Subtract the two fractions over a common denominator. This is the bias,
and it is there with no noise at all.

![Two panels. Left: the measured fitted term minus true term against minus the true term times floor over strength plus floor, for random problems; every point is on the line of equality. Right: the control, with the signal split over two strengths; the points lie on a flatter curve.](floor-takes-a-fixed-share.png)

*What was measured. 200 random problems with one direction, noiseless ridge fits: the
largest gap is `1.4e-14`. The control splits the signal over strengths `s` and `4 × s` and
keeps the formula for `s`: the median gap is 0.081, as it should. One seed.*

*Takeaway: a floor is a tax on the signal, largest on weak directions.*

## 7. Theorem 4: at a new input the two moves add

**In plain words.** Fit a signal and a noise, each along a direction with its own strength.
At a new input the answer moves from its start by the signal's overlap over the signal
strength, plus the noise's overlap over the noise strength.

```lean
theorem answer_of_split_fit_at_a_new_input
    (whole_predict : Weights →L[ℝ] Outputs)
    (start_weights : Weights)
    (query_features : Weights)
    (signal : Outputs)
    (noise : Outputs)
    (signal_strength : ℝ)
    (noise_strength : ℝ) :
    let fit :=
      GET_SPLIT_FIT whole_predict start_weights signal noise signal_strength
        noise_strength
    let new_answer   := inner ℝ query_features fit
    let start_answer := inner ℝ query_features start_weights
    let signal_move  :=
      inner ℝ (whole_predict query_features) signal / signal_strength
    let noise_move   :=
      inner ℝ (whole_predict query_features) noise / noise_strength
    new_answer = start_answer + signal_move + noise_move := by
```

*Read aloud:* new answer = start answer + signal move + noise move. `inner ℝ` is the dot
product, and `GET_SPLIT_FIT` is the weight vector
`start + Aᵀ (signal / signal strength + noise / noise strength)`.

**Why it is true.** The dot product with `Aᵀ` of a vector is the dot product of `A` times
the input with that vector. The two terms then separate. This theorem has no hypotheses: it
is about that weight vector. That the vector fits the labels needs `signal` and `noise` to be eigenvectors of the kernel with those strengths, neither
zero, and the starting error to be signal plus noise (**proved**:
`split_fit_fits_signal_and_noise`), and no other fit is nearer to the start (**proved**:
`split_fit_is_the_nearest_fit`). Add spare features and both strengths rise by their
strength: that is the floor of Theorem 1 (**proved**: `benign_overfitting`).

![Three panels of the answer gradient descent reaches against start answer plus the two moves. Bare features and features with spare ones added: every point on the line of equality. Control, with the noise direction turned by 30 degrees: points scattered off the line.](two-moves-add-at-a-new-input.png)

*What was measured. 100 random problems, 40 weights, random starts, fitted by gradient
descent. The largest gap is `2.2e-15` for the bare features and `1.8e-15` with spare
features of height `√floor`, where both strengths are raised by the floor. The control turns
the noise 30 degrees off its eigendirection: median gap 0.037, as it should. One seed.*

*Takeaway: signal and noise travel separately, each at the price of its own strength.*

## 8. Theorem 5: the best floor is noise² / target²

**In plain words.** Take one weight with a target, and labels with noise. The squared bias
grows with the decay and the variance shrinks. Their sum is least at the decay
`noise² / target²`. The strength of the direction does not move that point.

```lean
theorem the_expected_squared_error_of_a_readout_weight_is_least_at_the_decay_noise_squared_over_target_squared
    (strength target noise decay : ℝ)
    (the_strength_is_positive : 0 < strength)
    (the_target_is_not_zero : target ≠ 0)
    (the_decay_is_not_negative : 0 ≤ decay) :
    let squared_bias := (target * decay / (strength + decay)) ^ 2
    let variance := noise ^ 2 * strength / (strength + decay) ^ 2
    let best_decay := noise ^ 2 / target ^ 2
    let least_error := noise ^ 2 * target ^ 2 / (target ^ 2 * strength + noise ^ 2)
    least_error ≤ squared_bias + variance
      ∧ (target * best_decay / (strength + best_decay)) ^ 2
          + noise ^ 2 * strength / (strength + best_decay) ^ 2 = least_error := by
```

*Read aloud:* no choice of decay gives an error under `noise² × target² / (target² × strength + noise²)`,
and the decay `noise² / target²` gives exactly that. A "readout weight" is a weight of the
last, linear layer. The theorem is algebra on the two expressions; that they are the bias
and variance of a ridge fit is what the measurement below checks. This is the classical
best ridge parameter (**recollected**: Hoerl and Kennard 1970 [@hoerl1970ridge]).

**Why it is true.** Put the sum over one denominator. After cross-multiplying, what is left
over is `strength × (target² × decay − noise²)²`, a square, so it is never negative. It is
zero exactly at the best decay.

**By hand.** Strength 3, target 2, noise 1. The best decay is `1 / 4`. The squared bias
there is `(2 × 0.25 / 3.25)² = 0.0237` and the variance `3 / 3.25² = 0.2840`. The sum is
`0.3077 = 4 / 13`. With no decay it is `1 / 3`.

![Two panels of squared weight error against the decay on a log axis, for strengths 3 and 1, target 2, noise 1. The measured error follows bias squared plus variance, and both panels have their lowest point on the vertical line at noise squared over target squared, 0.25. The control, noise with a mean, has its lowest point near 1.](best-floor-is-noise-over-target.png)

*What was measured. Ridge fits of one weight on 20 rows, 40 000 draws. The settings are
(strength, target, noise). The measured best decays are 0.250, 0.250, 3.99 and 0.250 for
(3, 2, 1), (1, 2, 1), (10, 0.5, 1) and (0.3, 1, 0.5), against 0.25, 0.25, 4 and 0.25. The
least measured errors are 0.306, 0.799, 0.071 and 0.457 against 0.308, 0.800, 0.071 and
0.455. In the control the noise has a mean, and the best decay moves to 1.07, as it should.*

**The same as a statement about a fit.** One weight, rows of features, labels
`target × feature + noise` with noises of mean zero and variance `noise²`, uncorrelated between
rows. The strength is the sum of the squared features. Then the decay `noise² / target²` gives
the least expected squared error of the fitted weight (**proved**):

```lean
theorem the_expected_squared_error_of_a_ridge_fit_of_one_weight_is_least_at_noise_over_target_squared
    [IsProbabilityMeasure noise_distribution]
    (feature : Directions → ℝ)
    (label_noise : Directions → NoiseTerm Outcomes)
    (target noise decay : ℝ)
    (the_target_is_not_zero : target ≠ 0)
    (some_feature_is_not_zero : ∃ row, feature row ≠ 0)
    (the_decay_is_not_negative : 0 ≤ decay)
    (noises_have_means : ∀ row, Integrable (label_noise row) noise_distribution)
    (products_have_means : ∀ first second, Integrable
      (fun outcome => label_noise first outcome * label_noise second outcome) noise_distribution)
    (noises_have_mean_zero : ∀ row, ∫ outcome, label_noise row outcome ∂noise_distribution = 0)
    (noises_have_the_variance : ∀ row,
      ∫ outcome, label_noise row outcome ^ 2 ∂noise_distribution = noise ^ 2)
    (noises_are_uncorrelated : ∀ first second, first ≠ second →
      ∫ outcome, label_noise first outcome * label_noise second outcome
        ∂noise_distribution = 0) :
    let strength := ∑ row, feature row ^ 2
    let fitted_weight := fun (a_decay : ℝ) (outcome : Outcomes) =>
      (∑ row, feature row * (target * feature row + label_noise row outcome))
        / (strength + a_decay)
    let expected_error := fun (a_decay : ℝ) =>
      ∫ outcome, (fitted_weight a_decay outcome - target) ^ 2 ∂noise_distribution
    let best_decay := noise ^ 2 / target ^ 2
    let least_error := noise ^ 2 * target ^ 2 / (target ^ 2 * strength + noise ^ 2)
    let no_decay_does_better := least_error ≤ expected_error decay
    let the_best_decay_reaches_it := expected_error best_decay = least_error
    no_decay_does_better ∧ the_best_decay_reaches_it := by
```

The fitted weight is the target, less the share the decay takes, plus the noises weighted by the
features over the raised strength. The mean square of that weighted sum is
`noise² × strength / (strength + decay)²`, so the two expressions of the theorem above are the
bias and variance of this fit, not only algebra.

This is the case where signal and noise lie along the **same** direction. On the page's
two directions the best floor is another number. A best floor satisfies
`target² × signal strength × floor × (noise strength + floor)³ = noise² × (signal strength + floor)³`,
with `target` the true signal term and `noise²` the mean square of the noise overlap
(set the derivative to zero). When the noise strength is under four times the signal strength,
that equation has one root among floors of 0 or more, and it is the best floor (**proved**):

```lean
theorem the_best_floor_with_two_directions_is_the_only_root_and_the_minimum
    {signal_strength noise_strength noise_variance target : ℝ}
    (the_signal_strength_is_positive : 0 < signal_strength)
    (the_noise_strength_is_positive : 0 < noise_strength)
    (the_noise_is_not_far_stronger : noise_strength < 4 * signal_strength)
    (the_noise_variance_is_positive : 0 < noise_variance)
    (the_target_is_not_zero : target ≠ 0) :
    let get_error := fun floor : ℝ =>
      (target * floor / (signal_strength + floor)) ^ 2
        + noise_variance / (noise_strength + floor) ^ 2
    let is_a_root := fun floor : ℝ =>
      target ^ 2 * signal_strength * floor * (noise_strength + floor) ^ 3
        = noise_variance * (signal_strength + floor) ^ 3
    ∃ best_floor, 0 < best_floor ∧ is_a_root best_floor
      ∧ (∀ floor, 0 ≤ floor → is_a_root floor → floor = best_floor)
      ∧ (∀ floor, 0 ≤ floor → floor ≠ best_floor → get_error best_floor < get_error floor) := by
```

Divided by `(signal strength + floor)³`, the left side of the equation rises with the floor when
the noise strength is under four times the signal strength, so it meets the noise variance once,
and the derivative of the error changes sign there from minus to plus.

**Without that condition the root need not be the only one** (**proved**):

```lean
theorem the_best_floor_equation_can_have_three_roots :
    let gap := fun floor : ℝ =>
      1 ^ 2 * 1 * floor * (100 + floor) ^ 3 - 10000 * (1 + floor) ^ 3
    ∃ first second third : ℝ, 0 < first ∧ first < second ∧ second < third
      ∧ gap first = 0 ∧ gap second = 0 ∧ gap third = 0 := by
```

With signal strength 1, noise strength 100, target 1 and noise variance 10 000 the signs of the
two sides change three times. So with a noise direction much stronger than the signal direction
the error can have two dips, and solving the equation once is not enough: compare the roots.

**Measured** (H1, held): for the example the root is 0.791 and the least measured error is at
0.794 (200 000 draws), with error 0.485 against 0.664 at the floor 0.25. That some floor above 0
beats floor 0 is a theorem with no such condition: the next section.

![Expected squared error against the floor with the signal along strength 3 and the noise along strength 1. The measured curve is lowest at 0.791, the root of the equation, and not at 0.25.](best-floor-with-two-directions.png)

*What was measured: hypothesis H1. The grey line is what the one-direction formula would
give if the two set-ups were confused.*

*Takeaway: noisier labels want more decay, larger expected weights want less.*

## 9. Theorem 6: a small enough floor beats no floor

**In plain words.** Put the signal and the noise along two directions. Then some floor
always beats none, and the theorem says which floors above 0 are small enough: at most the noise
strength, with `2 × target² × noise strength³ × floor` under
`noise variance × signal strength²`. Here `target` is the true signal term and the noise
variance is the mean square of the noise overlap.

```lean
theorem a_small_enough_floor_beats_no_floor
    {signal_strength noise_strength noise_variance floor : ℝ}
    (the_signal_strength_is_positive : 0 < signal_strength)
    (the_noise_strength_is_positive : 0 < noise_strength)
    (the_noise_variance_is_positive : 0 < noise_variance)
    (the_floor_is_positive : 0 < floor)
    (the_floor_is_at_most_the_noise_strength : floor ≤ noise_strength)
    (target : ℝ)
    (the_floor_is_small :
      2 * target ^ 2 * noise_strength ^ 3 * floor
        < noise_variance * signal_strength ^ 2) :
    let get_error := fun (a_floor : ℝ) =>
      (target * a_floor / (signal_strength + a_floor)) ^ 2
        + noise_variance / (noise_strength + a_floor) ^ 2
    get_error floor < get_error 0 := by
```

*Read aloud:* bias squared plus variance at that floor is smaller than at floor zero.
`get_error` is the sum of Theorem 1, written as a function of the floor.

**Why it is true.** Near zero, the squared bias grows like the floor **squared**. The
variance falls in proportion to the floor itself. A small number squared is much smaller
than the number, so for a small floor the gain beats the cost. The range comes from two
rough bounds: the squared bias is at most `target² × floor² / signal strength²`, and the
variance falls by at least `noise variance × floor / (2 × noise strength³)`.

**By hand.** Signal strength 3, noise strength 1, target 2, noise variance 1. The
condition is `8 × floor < 9`, and `floor ≤ 1`. So every floor up to 1 beats none.

![Four panels of expected squared error against the floor, each with the range of the theorem shaded. In every panel the measured curve is below the error at floor zero everywhere in the shaded range, and stays below it some way past the range. The control with no noise starts at zero and only rises.](a-small-floor-beats-no-floor.png)

*What was measured (check 8, predicted in the
[follow-up file](PREDICTIONS-bias-variance-followup.md)). Ridge fits, 200 000 noise draws
taken in pairs. In four problems, and in 300 random ones, every one of 50 floors in the
range had less error than floor 0. The control has no noise: no floor beat floor 0. The
range is safe, not sharp. It ends at 1, 0.016 and 0.44 in three problems, and the measured
curve stays better than floor 0 up to 2.77, 0.067 and 0.90. In the fourth it ends at 2, and
a floor of 1000 still beat none.*

*Takeaway: with noise along a direction of positive strength, a little weight decay always
helps in this model.*

## 10. Theorem 7: raising the floor raises the bias

**In plain words.** For a direction of positive strength and a floor of 0 or more, a higher
floor never takes away a smaller share of the signal.

```lean
theorem raising_the_floor_raises_the_bias
    {signal_strength : ℝ}
    {lower_floor : ℝ}
    {higher_floor : ℝ}
    (signal_strength_pos : 0 < signal_strength)
    (lower_floor_nonneg : 0 ≤ lower_floor)
    (floor_is_raised : lower_floor ≤ higher_floor) :
    let bias_factor_before := GET_BIAS_FACTOR signal_strength lower_floor
    let bias_factor_after  := GET_BIAS_FACTOR signal_strength higher_floor
    bias_factor_before ≤ bias_factor_after := by
```

*Read aloud:* the bias factor goes up, or stays, when the floor goes up.

**Why it is true.** `floor / (strength + floor)` is `1 − strength / (strength + floor)`.
A larger floor makes the subtracted part smaller.

![Squared bias against the floor, from 0 to 6, for strengths 0.1, 1, 3 and 10. All four curves only rise. The weakest direction rises fastest.](bias-rises-with-the-floor.png)

*What was measured. Noiseless fits, 25 floors, ideal answer 2. The squared bias never
falls (smallest step `+0.0024`). The control breaks `0 ≤ lower_floor`: from floor −4 to −2
the squared bias falls from 64 to 16, as it should.*

*Takeaway: regularise more and you underfit, weak patterns first.*

## 11. Theorem 8: raising the floor lowers the variance

**In plain words.** The noise is divided by its strength plus the floor. A higher floor
divides it by more.

```lean
theorem raising_the_floor_lowers_the_variance
    {noise_strength : ℝ}
    {lower_floor : ℝ}
    {higher_floor : ℝ}
    (noise_strength_nonneg : 0 ≤ noise_strength)
    (lower_floor_pos : 0 < lower_floor)
    (floor_is_raised : lower_floor ≤ higher_floor) :
    let variance_factor_before := 1 / (noise_strength + lower_floor)  -- the noise is divided by its raised strength
    let variance_factor_after  := 1 / (noise_strength + higher_floor)
    variance_factor_after ≤ variance_factor_before := by
```

*Read aloud:* the factor on the noise goes down, or stays, when the floor goes up. The
variance has this factor squared (Theorem 1).

**Why it is true.** One over a larger positive number is smaller.

![Variance against the floor on a log axis, for noise strengths 0, 0.1, 1 and 10. All four curves only fall. The weakest direction falls fastest, from 10000 at floor 0.01.](variance-falls-with-the-floor.png)

*What was measured. Kernel ridge fits, 25 floors, 20 000 draws shared by all floors. The
variance never rises. The control breaks `0 < lower_floor`: from floor −2 to −0.5 it rises
from 0.99 to 3.95, as it should.*

*Takeaway: regularise less and you overfit, weak patterns first.*

## 12. Many directions

**In plain words.** With many directions each has its own bias and its own variance. At a new input the answer
is one number, so **the biases add before they are squared**, and the variances add if the
noise in different directions is independent:

```
expected squared error  =  (sum of biases)²  +  sum of variances
```

For noises that are uncorrelated in pairs, which independent noises of mean zero are, this is
**proved**:

```lean
theorem expected_squared_error_splits_over_many_directions_with_uncorrelated_noise
    [IsProbabilityMeasure noise_distribution]
    (signal_overlap : Directions → ℝ)
    (strength : Directions → ℝ)
    (floor : ℝ)
    (noise_overlap : Directions → NoiseTerm Outcomes)
    (noises_have_means : ∀ direction, Integrable (noise_overlap direction) noise_distribution)
    (products_have_means : ∀ first second, Integrable
      (fun outcome => noise_overlap first outcome * noise_overlap second outcome)
      noise_distribution)
    (noises_have_mean_zero : ∀ direction,
      ∫ outcome, noise_overlap direction outcome ∂noise_distribution = 0)
    (noises_are_uncorrelated : ∀ first second, first ≠ second →
      ∫ outcome, noise_overlap first outcome * noise_overlap second outcome
        ∂noise_distribution = 0)
    (strengths_are_not_zero : ∀ direction, strength direction ≠ 0)
    (raised_strengths_are_not_zero : ∀ direction, strength direction + floor ≠ 0) :
    let true_answer := ∑ direction, signal_overlap direction / strength direction
    let fitted_answer := fun outcome => ∑ direction,
      (signal_overlap direction + noise_overlap direction outcome) / (strength direction + floor)
    let mean_squared_error :=
      ∫ outcome, (fitted_answer outcome - true_answer) ^ 2 ∂noise_distribution
    let summed_bias := ∑ direction,
      signal_overlap direction / strength direction * GET_BIAS_FACTOR (strength direction) floor
    let summed_variance := ∑ direction,
      (∫ outcome, noise_overlap direction outcome ^ 2 ∂noise_distribution)
        / (strength direction + floor) ^ 2
    mean_squared_error = summed_bias ^ 2 + summed_variance := by
```

**Why it is true.** The errors add to one number that is a fixed bias plus a weighted sum of the noises, so
Theorem 2 applies, and in the square of the weighted sum every product of two different noises
averages to zero.

![Bars of expected squared error for ten directions at floors 0.1, 1 and 3. The measured bar matches the square of the summed biases plus the variances. The control, the sum of squared biases plus the variances, is too high.](ten-directions.png)

*What was measured (H2, held). 10 directions, 100 000 draws: 91.6, 238.1 and 246.5 against
91.3, 238.0 and 246.5 from the formula, all within 1.5 standard errors. The control, adding
the squared biases one by one, is 24 to 1469 standard errors off.*

*Takeaway: biases of different directions can cancel or pile up; variances only pile up.*

## 13. Why double descent does not break it

The classical U-shaped curve is what you see when model size acts only as the floor
(**argued**). But size also changes the strengths. With about as many features as training
points, the weakest direction is very weak, and noise along it is divided by almost
nothing. That is the peak. With more features the weakest strength rises again and the
variance comes down (**argued** from the formulas above and
[the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md);
that a sweep of model size moves the strengths this way is **measured**, not proved).

![Four panels against the number of random ReLU features, with 30 training points. Test squared error, variance and squared travel of the noise part all peak at 30 features, and the weakest strength dips there, by three orders of magnitude.](variance-peaks-where-the-weakest-strength-dips.png)

*What was measured (H3, held). Random ReLU features of 10 inputs, 30 training points,
label noise 0.2, nearest fit; medians of 20 feature draws, 200 noise draws each. The
variance is 0.010 at 5 features, 9.95 at 30, 0.041 at 300 and 0.038 at 1000. The weakest
strength is smallest at 30, `8.2e-06`. The rank correlation of variance and squared travel
over the twelve sizes is 0.96. The test squared error, vertical error against the target, is
21.6 at 30 and 0.048 at 1000.*

So there is one trade-off and two ways of moving along it (**argued**). The old rule moves
the floor. Double descent also moves the strengths.

*Takeaway: the peak is variance along a direction whose strength has almost vanished.*

## 14. Variance and travel

Variance is paid for in travel (**argued**). Fitting noise along a weak direction means
moving far in weight space. A far move *can* disturb the function widely. The theorem
points one way only: when the kernel has an inverse, some fit changes the answer at every input
by at most the length of the feature vector times the travel (**proved**: `fit_near_the_start_is_tame_everywhere`). Nothing says that a long trip must disturb the function everywhere. One narrow
feature of tiny height needs a huge weight to fit one noisy label, and it changes the
function only near that point (**argued**).

**Measured** in the runs of section 13 (H4, **failed**). At 30 features the noise moves the
answer by more than the noise level on all test inputs (100%). At 1000 features it was
predicted to do so on less than a fifth, and it does on 36%. The travel is far shorter
there, and the noise still reaches a third of the inputs that much.

Bias is the cost of refusing the trip. The floor sets how long a trip the model will take.

## 15. A network trained in every layer

Every theorem above is for a model that is linear in its trained weights. For a network
trained in every layer the question is **open**. One measurement, on a tanh network with
two hidden layers of 128 units, 30 training points and label noise 0.3 (64 noise draws for
each weight decay, one seed for the initial weights):

| weight decay | 0 | 1e-5 | 1e-4 | 1e-3 | 1e-2 | 1e-1 |
|---|---|---|---|---|---|---|
| bias² | 0.0054 | 0.0023 | 0.0011 | 0.0011 | 0.0145 | 0.322 |
| variance | 0.325 | 0.259 | 0.118 | 0.027 | 0.012 | 0.016 |
| error | 0.331 | 0.261 | 0.119 | 0.028 | 0.026 | 0.337 |

![Squared bias, variance and error of a small network against weight decay, on log axes. The error falls and then rises. The variance falls up to decay 0.01 and rises a little at 0.1. The squared bias falls at first, then rises steeply.](network-under-weight-decay.png)

*What was measured (H6, **failed**). The error is U-shaped with its bottom inside the
range, as predicted. The two one-way predictions did not hold. The squared bias **fell**
from no decay to decay 1e-4, so a little decay lowered bias and variance together. The
variance **rose** from 0.012 to 0.016 at the largest decay.*

The broad shape of the trade-off appeared here. The clean rule "more decay, more bias, less
variance" did not.

## 16. What to do with it

- **Choose the floor, not the size.** A model can be large if its floor is right.
  (**argued** from Theorems 1, 7 and 8; section 13 **measured** that the peak is at the
  threshold for one family of features.)
- **Noisier labels, more weight decay.** For one linear readout weight the best decay is
  the noise variance over the squared target weight. (**proved**: Theorem 5, for that
  model.)
- **Do not train with no decay at all on noisy labels.** (**proved**: Theorem 6, for the
  two-direction model; **measured** on one small network; **argued** beyond them.)
- **Read a failed fit both ways.** Too high a floor loses weak patterns. Too low a floor
  lets noise in along weak directions. (**proved**: Theorems 7 and 8.)
- **In a deep network, sweep the decay.** Do not assume that less decay means less bias.
  (**measured**, one network, one seed.)

## How this meets the squiggly line

It uses the [kernel](../../why-networks-obey-it/the-kernel/README.md) and the
[travel](../../why-networks-obey-it/travel/README.md). Variance is the cost of a long trip,
bias the cost of refusing it, and the floor sets how long a trip the model takes.

**Tools only.** The Lean statements of this page are about the other idea in a simplified
model, and none of them has a slope limit, a nearest distance, a squeeze or the travel in
it. The page shares methods with the book and is not evidence for the squiggly line
conjecture. See [the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## What is not shown

- **Correlated noise over many directions.** Section 12 needs noises that are uncorrelated in
  pairs. With correlation the cross terms stay, and the sum of the variances is no longer the
  variance; no theorem here handles the covariance matrix.
- **The best floor when the noise direction is strong.** With a noise strength above four times the
signal strength, the equation can have three roots, and which dip is lower depends on
  the numbers: no closed form is known to this page. The range of floors of Theorem 6 is not the
  whole set of floors that beat none; in the way: the two rough bounds in its proof.
- **Many weights of a real fit.** The statement about a real fit is for one weight. For several,
  the eigendirections of the data would be needed (the spectral theorem and a change of basis
  for the noise), which is not written.
- **Bias from the wrong model.** Bias here comes only from the floor. A model that cannot
  express the pattern at all has a further bias that this account leaves out.
- **Model size.** That a sweep of size moves the strengths and the floor as section 13 says
  is **measured**, for one family of features, and not proved.
- **"A long trip disturbs the function everywhere"** is not a theorem. Only the upper bound
  is proved, and the hypothesis about it failed in part (section 14).
- **The history** (Geman and others 1992, double descent) is **recollected**.
- **Deep networks.** The kernel is fixed in every theorem. **open**

## Run it yourself

[`bias_variance.ipynb`](bias_variance.ipynb) holds every check above, with its prediction
and its control (check 8 has its own
[follow-up predictions](PREDICTIONS-bias-variance-followup.md)). All eight checks passed and all their controls failed as they should. Of
the six hypotheses, H1, H2, H3 and H5 held; H4 and H6 failed. The numbers are saved in
[`bias_variance_results.json`](bias_variance_results.json). H6 uses a graphics card if
there is one.

```
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base book/fundamentals-bias-and-variance/bias-variance/bias_variance.ipynb
```

## Check yourself

1. The bias is 2 and the noise part is `+1` or `−1` with equal chance. What is the expected
   squared error?
2. A signal has strength 3. The floor goes from 1 to 2. What happens to the bias factor?
3. A weight has strength 5, target 3 and noise 1.5. What decay is best?
4. The noise part is always `+1` and the bias is 1. Does `bias² + variance` give the mean
   squared error?

**Answers.** (1) The outcomes are `(2 + 1)² = 9` and `(2 − 1)² = 1`, so 5, and
`2² + 1 = 5` (Theorem 2). (2) It goes from `1 / 4` to `2 / 5`, so it rises (Theorem 7).
(3) `1.5² / 3² = 0.25`. The strength 5 does not matter (Theorem 5). (4) No. The error is
`(1 + 1)² = 4` and the sum is `1 + 1 = 2`. Theorem 2 needs a noise part of mean zero.

## Key takeaways

**The big picture.** A floor under every strength trades one error for another. It takes a
share of the signal (bias) and divides the noise (variance). The two add, with nothing left
over, when the noise has mean zero. Model size matters through what it does to the strengths and the
floor.

- **Theorem 1.** Signal and noise along two directions: error = bias² + variance.
- **Theorem 2.** The squares add because the cross term averages to zero.
- **Theorem 3.** A floor takes the share `floor / (strength + floor)` of the signal.
- **Theorem 4.** At a new input the signal's move and the noise's move add.
- **Theorem 5.** For one weight the best decay is `noise² / target²`, also for a real fit with
  uncorrelated label noise.
- **Two directions.** The best floor is the one root of its equation when the noise strength is
  under four times the signal strength; past that there can be three roots.
- **Many directions.** Summed biases squared plus summed variances, for uncorrelated noise.
- **Theorem 6.** With noise on a second direction, a small enough floor beats none.
- **Theorem 7.** More floor, more bias.
- **Theorem 8.** More floor, less variance.

## Our contributions

No new results: the theorems are textbook ridge regression, and the page adds two failed
predictions and Lean proofs.

- **Negative result.** With 1 000 random features the label noise was predicted to move the
  answer by more than the noise level on less than a fifth of test inputs. It did so on 36%.
  **failed**.
- **Negative result.** In a tanh network the squared bias was predicted not to fall, and the
  variance not to rise, as weight decay grew. The squared bias fell from no decay to decay
  1e-4, and the variance rose from 0.012 to 0.016 at the largest decay (one seed for the
  initial weights, 64 noise draws). **failed**.
- **New proof in Lean.** The best ridge penalty for one weight, and the fact that a small
  enough penalty beats none; the proofs checked by Lean
  (`the_expected_squared_error_of_a_readout_weight_is_least_at_the_decay_noise_squared_over_target_squared`,
  `a_small_enough_floor_beats_no_floor`) were written for this book. **proved**.
- **Known.** The split over uncorrelated noise directions and the ridge fit of one weight with
  random noise (textbook ridge regression). **proved**.
- **Known.** The bias and variance decomposition (Geman, Bienenstock and Doursat 1992) and the
  best ridge parameter and its advantage over least squares (Hoerl and Kennard 1970).
- **Known.** The variance peak where the number of features is near the number of training
  points, which is double descent (Belkin and others 2019; Nakkiran and others 2019).

## Bibliography

- [@belkin2019reconciling]
- [@nakkiran2020double]
- [@hoerl1970ridge]
