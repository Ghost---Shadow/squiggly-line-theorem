# Weight decay and early stopping

**Proofs:** [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean), [`WhenToStop.lean`](WhenToStop.lean), [`BenignOverfitting.lean`](../../fundamentals-bias-and-variance/bias-variance/BenignOverfitting.lean).
**Experiments:** [`weight_decay_and_early_stopping.ipynb`](weight_decay_and_early_stopping.ipynb), with the predictions written before its new runs in [`PREDICTIONS-weight-decay.md`](PREDICTIONS-weight-decay.md); [`when_to_stop.ipynb`](when_to_stop.ipynb).
**In the repository:** the page [When to stop training](../when-to-stop/README.md) has the stopping rules in full.

> **Why it matters.** Three habits that fight overfitting turn out to act in the same way on a simple
> model, so choosing between them is less mysterious.
>
> **Where it fits.** A fundamental on the Learning side. [When to stop training: what can be said
> formally](../when-to-stop/README.md) takes up stopping by itself.

> Weight decay, early stopping and a bigger model all fight overfitting.
> In a model linear in its weights, each adds a floor to the strength of
> every pattern, so that weak patterns are left mostly alone. For weight
> decay this is an equality: the share `decay / (strength + decay)` of the
> error is left. For early stopping, with learning rate times strength at most one, it is an inequality: stopping after
> `t` steps leaves no more than weight decay `1 / (learning_rate × t)`
> leaves, and at most 1/2 less. For a bigger model it holds at new inputs,
> when the extra features are equally strong in every direction.
>
> All of that is **proved** in Lean, pattern by pattern (the bigger model for a signal pattern plus a noise pattern). None of it is proved for a neural
> network that trains all its layers. On one small tanh network the two
> habits, matched, gave test errors 1 percent apart at the step
> chosen on held-out data (**measured**, one seed).

**How to read this page.** Sections 1 to 3 give the idea, an example by hand
and what "floor" means. Sections 4 to 19 are one theorem each: plain words,
the Lean statement, why it is true and a measured picture. The first of them
rests on the most other theorems. Section 20 tries a real network. Section 21
says what to do. Read a theorem's plain words first and its Lean statement
only if you want the exact hypotheses.

**Prerequisites.** The chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [One factor, again and again](../../a-map/one-factor/README.md).
The words *residual*, *strength*, *pattern* and *kernel* also have pictures in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (from a notebook), **argued** (a reason in words),
**recollected** (from the literature, not checked here) or **open**.

## The main claim

> In a model linear in its weights, weight decay, early stopping and a bigger model each add a
> floor to the strength of every pattern, so that weak patterns are left mostly alone.

**The picture** is in [1. The idea](#1-the-idea), and **the Lean statement** is in [7. What weight decay leaves](#7-what-weight-decay-leaves).

![Share fitted against strength of each of 30 kernel directions, on a log axis: early stopping after 40 steps and weight decay at the matching penalty follow their formulas and rise from near 0 to near 1 around the decay, early stopping a little above weight decay, while no decay fits every direction fully](weak-directions.png)

In Lean, the part of the claim about weight decay:

```lean
theorem weight_decay_leaves_a_share_of_the_residual
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let ridge_residual :=
      GET_RESIDUAL linear_predict labels ridge_fit
    let start_residual :=
      GET_RESIDUAL linear_predict labels start_weights
    let share_left     :=
      decay_strength / (kernel_strength + decay_strength)  -- the penalty's part of the total pull
    let left_over      := share_left • start_residual
    ridge_residual = left_over := by
```

The pages after this one are details, and optional:

- [When to stop training: what can be said formally](../when-to-stop/README.md)

## 1. The idea

People who train models use three habits to keep them from fitting noise.
**Weight decay** pulls the weights back a little at every step. **Early
stopping** ends training before the loss reaches zero. **Spare parameters**
means using a model far bigger than the data needs. They look unlike each
other. That early stopping acts as a regulariser, much like weight decay, is
known ([@yao2007early], read in the paper). The weight-decay fit is what
statisticians call ridge regression ([@hoerl1970ridge], read in the paper).

The chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) gives the way to see why. A **pattern** is a direction of the
labels that the kernel only stretches; its **strength** `kernel_strength` is
the factor (the kernel eigenvalue). Along a pattern, training shrinks the
error by a fixed factor per step. Weight decay adds a penalty
`decay_strength` on how far the weights have moved from where they started.
Then the error along the pattern does not go to zero. It comes to rest.

> Weight decay leaves the share `decay_strength / (kernel_strength +
> decay_strength)` of the error. Early stopping after `step_count` steps
> leaves no more than the share weight decay leaves at
> `decay_strength = 1 / (learning_rate × step_count)`.

A pattern much stronger than the penalty is learned almost fully. A pattern
much weaker than it is hardly touched (**argued** from the formula: at
strength 20 times the decay the share left is 1/21, at a twentieth of it
20/21).

**Measured** on a model with 30 data points and 41 weights, each of the 30
directions of the kernel is one point. Early stopping and weight decay at the
matching penalty (decay 0.791) follow the two curves of their formulas. At a
strength equal to the decay, weight decay has fitted 0.5. Only 2 directions
are stronger than 20 times the decay, so the top of the curves rests on few
points.

![Share fitted against strength of each of 30 kernel directions, on a log axis: early stopping after 40 steps and weight decay at the matching penalty follow their formulas and rise from near 0 to near 1 around the decay, early stopping a little above weight decay, while no decay fits every direction fully](weak-directions.png)

## 2. An example you can do by hand

**Units.** The label, the model's answer and the error are heights on the
output axis, and the weight is a number of weight units. The feature is
output per weight unit, so the strength and `decay_strength` share a unit and
`learning_rate` has the inverse one: the products `learning_rate × strength`
and `learning_rate × decay_strength` have none. Shares have no unit, and
`step_count` is a count of steps.

One weight, one feature of size 2, so the kernel strength is `2 × 2 = 4`.
The label is 10 and the weight starts at 0. The error at the start is 10.

With `decay_strength = 1`, the fit moves the weight by
`adjoint × error / (strength + decay)`. The adjoint of the feature applied to
the error is `2 × 10 = 20`, so the weight moves by `20 / (4 + 1) = 4`. The
model now says `2 × 4 = 8`. The error left is 2. That is `1 / (4 + 1) = 0.2`
of 10, the share the formula gives.

Check that it is a resting point. The pull of the data is the feature times
the error left: `2 × 2 = 4`. The pull of the penalty is
`decay_strength × (weight − start) = 1 × 4 = 4`. They balance. With
`learning_rate = 0.1` one step of gradient descent with decay gives
`4 + 0.1 × 4 − 0.1 × 1 × 4 = 4`. The weight does not move.

Now stop early instead. Take `learning_rate = 0.1`, strength 5 and
`step_count = 10`, so the rate per step is `0.1 × 5 = 0.5`. After ten steps
the share left is `0.5 ^ 10`, about 0.001. The bound is
`1 / (1 + 10 × 0.5) = 1 / 6`, about 0.17, and that is exactly what weight
decay with `decay_strength = 1 / (0.1 × 10) = 1` leaves: `1 / (5 + 1) = 1 / 6`.

For a weak pattern, strength 0.05, the rate is 0.005. After ten steps the
share left is `0.995 ^ 10`, about 0.951. The bound is `1 / 1.05`, about 0.952.
Both habits leave almost all of it.

![A schematic in two panels drawn by the notebook from the numbers of the example. Left: the pull of the data, 2 times (10 minus 2 w), falling, and the pull of the penalty, w, rising, crossing at weight 4 where both are 4. Right: bars of the share of the error left. For strength 5, stopping after 10 steps leaves 0.001 and weight decay 1 leaves 0.167. For strength 0.05 they leave 0.951 and 0.952.](weight-decay-tug.png)

*A diagram of the example, not a measurement. On the left the weight stops
where the two lines cross. On the right both habits leave a weak pattern
almost untouched.*

**Measured** (gradient descent, not the formula): with `decay_strength = 1`
the weight rests at 4, the error share is 0.2 and each step halves the
distance to the rest. Without decay the weight goes to 5.

## 3. What "all three add a floor" means

A **floor** is a number added to every strength, so that no pattern counts as
weaker than it. It is proved for models that are linear in their weights,
with squared error. It means a different thing for each habit.

| Habit | What is added to the strength | What exactly is proved |
|---|---|---|
| Weight decay `decay_strength` | `decay_strength` | An equality, for a residual along one pattern (Section 7). |
| Stopping after `step_count` steps | about `1 / (learning_rate × step_count)` | An inequality and a gap: the share left is at most the floor's share, and at most 1/2 below it; the share learned is at most twice the floor's (Sections 9 and 10). |
| Spare features of strength `junk_strength` in every direction | `junk_strength` | The answer at a new input divides by `strength + junk_strength`. The training labels are still fitted exactly (Section 4). |

So "a bigger model is weight decay" is about **new inputs** only. On the
training points the bigger model leaves no error at all, while weight decay
does.

A pattern weaker than the floor is mostly not learned. One stronger is
learned almost as before. The other regularisers, in the same terms (lasso,
noise on the input, adversarial training, mixup, distillation), are in the
chapter [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md).

## 4. A bigger model adds a floor

**In plain words.** Give a model extra "junk" features, equally strong in
every direction of the outputs. If the error at the start is a signal pattern plus a noise pattern, the model fits the labels exactly, and at a new
input it answers as if every strength had been raised by the junk strength.
The noise can move the answer by at most a cap that shrinks as the junk grows.

```lean
theorem benign_overfitting
    (kernel_is_sum : IS_KERNEL_SUM whole_predict real_predict junk_predict)
    {junk_strength : ℝ}
    (junk_strength_pos : 0 < junk_strength)
    (junk_is_tight : HAS_TIGHT_FEATURES junk_predict junk_strength)
    {signal noise : Outputs}
    {signal_strength noise_strength : ℝ}
    (signal_strength_pos : 0 < signal_strength)
    (noise_strength_nonneg : 0 ≤ noise_strength)
    (signal_is_eigen :
      real_predict (adjoint real_predict signal) = signal_strength • signal)
    (noise_is_eigen :
      real_predict (adjoint real_predict noise) = noise_strength • noise)
    (labels : Outputs)
    (start_weights : Weights)
    (residual_splits :
      GET_RESIDUAL (whole_predict : Weights →ₗ[ℝ] Outputs) labels
        start_weights = signal + noise)
    (query_features : Weights) :
    let signal_total := signal_strength + junk_strength  -- real and junk strengths add (IS_KERNEL_SUM)
    let noise_total  := noise_strength + junk_strength
    let fit :=
      GET_SPLIT_FIT whole_predict start_weights signal noise signal_total
        noise_total
    let fits_exactly := whole_predict fit = labels
    let answer_moves :=
      inner ℝ query_features fit
        = inner ℝ query_features start_weights
          + inner ℝ (whole_predict query_features) signal / signal_total
          + inner ℝ (whole_predict query_features) noise / noise_total
    let noise_term_is_capped :=
      |inner ℝ (whole_predict query_features) noise / noise_total|
        ≤ ‖whole_predict query_features‖ * ‖noise‖ / junk_strength
    fits_exactly ∧ answer_moves ∧ noise_term_is_capped := by
```

*Read aloud:* with tight junk features the fit is exact, the answer at a new
input divides signal and noise by their strength plus the junk strength, and
the noise part is capped by the junk strength alone.

**Why it is true.** Strengths of features set side by side add
(`strengths_add`). So each pattern of the real features has strength
`strength + junk_strength` in the whole model. The split fit divides each pattern
by its total and fits the labels (`split_fit_fits_signal_and_noise`), and its answer at a new input
is read off (`answer_of_split_fit_at_a_new_input`). The cap is Cauchy-Schwarz
(`noise_damage_at_a_new_input_is_at_most_its_cap`). This is benign
overfitting [@bartlett2020benign] in a clean case.

![Answer at a new input against the junk strength on a log axis. The dots of a model with 200 tight junk features lie on the line of weight decay on the 8 real features with decay equal to the junk strength. The crosses of a control with 25 loose junk columns lie off the line.](bigger-model-adds-a-floor.png)

**Measured** (20 points, 8 real features, 200 junk features, one draw): the
training residual was at most 2.7e-15, and the new answer matched the
formula to 2.5e-15 and weight decay on the real features to 1.3e-15.
The control, 25 random junk columns that are not tight, differed from weight
decay by up to 0.271.

> **Key takeaway.** Extra features that are equally strong everywhere act,
> at new inputs, like weight decay of the same size.

## 5. Gradient descent with decay rests at the fit

**In plain words.** At the weight-decay fit, one more step of gradient
descent with decay moves nothing.

```lean
theorem decay_step_rests_at_the_weight_decay_fit
    (learning_rate : ℝ)
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let stepped_fit :=
      TAKE_DECAY_STEP predict labels learning_rate decay_strength
        start_weights ridge_fit
    stepped_fit = ridge_fit := by
```

*Read aloud:* a decay step taken from the weight-decay fit returns the same
weights.

`GET_RIDGE_FIT` is the start weights plus the adjoint of the error divided by
`kernel_strength + decay_strength`. `residual_is_stretched` says the kernel
applied to the error at the start is `kernel_strength` times that error.

**Why it is true.** The two pulls balance there (Section 6), so the step is
zero. The theorem does not say that descent gets there from the start; that is
**proved** [below](#also-proved-where-descent-with-decay-goes-spare-features-and-the-kept-share).

![Distance of the weights from the formula fit against steps of gradient descent with decay, on log axes. For a residual along one direction the distance falls to about 1e-15. For a mixed residual, the control, it levels off well above zero.](decay-steps-come-to-rest.png)

**Measured:** from the formula fit one step moved 9.7e-17, and descent
from the start ended 4.2e-16 away. With the residual mixed from two
directions (control) one step moved 0.469 and descent ended
0.957 away. The formula is not the fit then.

> **Key takeaway.** For one pattern, a training step with
> weight decay does not move the formula fit.

## 6. The resting point

**In plain words.** At the weight-decay fit, the pull of the data equals the
pull of the penalty.

```lean
theorem weight_decay_fit_is_a_resting_point
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let data_pull    :=
      adjoint predict (GET_RESIDUAL linear_predict labels ridge_fit)
    let penalty_pull := decay_strength • (ridge_fit - start_weights)
    data_pull = penalty_pull := by
```

*Read aloud:* the gradient of the data and the gradient of the penalty cancel.

**Why it is true.** By Section 7 the error at the fit is
`decay / (strength + decay)` times the start error. The adjoint of that is
`decay` times the move of the weights.

![Length of the data pull minus the penalty pull along the line from the start through the formula fit to twice the fit. For one direction it falls to zero exactly at the fit. For the mixed control it never reaches zero.](pulls-balance-only-at-the-fit.png)

**Measured:** the difference of the pulls at the fit was 2.6e-15. For the
mixed residual (control) the smallest difference on the line was 1.30.

> **Key takeaway.** A resting point is where the data and the penalty pull
> equally hard.

## 7. What weight decay leaves

**In plain words.** Along a pattern of strength `kernel_strength`, weight
decay leaves the share `decay_strength / (kernel_strength + decay_strength)`
of the error.

```lean
theorem weight_decay_leaves_a_share_of_the_residual
    (strengths_sum_ne_zero : kernel_strength + decay_strength ≠ 0)
    (residual_is_stretched :
      predict (adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
          start_weights))
        = kernel_strength
          • GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
              start_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let ridge_residual :=
      GET_RESIDUAL linear_predict labels ridge_fit
    let start_residual :=
      GET_RESIDUAL linear_predict labels start_weights
    let share_left     :=
      decay_strength / (kernel_strength + decay_strength)  -- the penalty's part of the total pull
    let left_over      := share_left • start_residual
    ridge_residual = left_over := by
```

*Read aloud:* if the error at the start is a pattern the kernel stretches by
`kernel_strength`, then the error at the weight-decay fit is the start error
times `decay_strength / (kernel_strength + decay_strength)`.

**Why it is true.** The fit moves the weights by the adjoint of the error,
divided by the total. The model's answer then moves by the kernel applied to
the error, divided by the total, which is `kernel_strength / total` of the
error. What is left is the rest.

![Share of the start error left against decay over strength on a log axis: measured dots for one direction lie on the curve decay over strength plus decay, from 0.01 to 0.99. The crosses of the two-direction control lie off it.](decay-leaves-its-share.png)

**Measured** (descent run to rest, 25 decays): the share was off the formula
by at most 3.3e-16. With a mixed residual (control) the error left was
off the formula by up to 0.455 of the start error.

> **Key takeaway.** Decay sets how much of each pattern is left: half of it
> where strength equals decay.

## 8. The move at a new input

**In plain words.** The answer at a new input moves by its overlap with the
start error, divided by `kernel_strength + decay_strength`.

```lean
theorem weight_decay_is_spare_parameters
    (features : Weights)
    (kernel_strength : ℝ)
    (decay_strength : ℝ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let ridge_fit :=
      GET_RIDGE_FIT predict labels start_weights kernel_strength
        decay_strength
    let answer_at_fit   := inner ℝ features ridge_fit
    let answer_at_start := inner ℝ features start_weights
    let overlap         := inner ℝ (predict features)
      (GET_RESIDUAL linear_predict labels start_weights)
    let shift           := overlap / (kernel_strength + decay_strength)
    answer_at_fit = answer_at_start + shift := by
```

*Read aloud:* at the fit, the answer is the start answer plus the overlap
over the total strength.

**Why it is true.** The fit is the start plus the adjoint of the error over
the total. Take the inner product with the new input's features and move the
adjoint across.

**Read the hypotheses.** The theorem has none, and it names no spare
parameters. It is a statement about the formula `GET_RIDGE_FIT`, which is the
weight-decay fit only when the error is along one pattern (Section 6). The
link to spare parameters is that the same division appears in Section 4.

![The move of the answer at a new input against decay over strength: measured dots for one direction lie on overlap over strength plus decay; the crosses of the two-direction control, solved directly, lie off it.](new-input-shift.png)

**Measured:** the move was within 1.3e-15 of the formula. With a mixed
residual (control) the true weight-decay fit differed by up to 4.01.

> **Key takeaway.** Weight decay and equally strong spare features put the
> same number under the division.

## 9. Early stopping cuts at least as hard

**In plain words.** After `step_count` steps at a rate `rate` per step between 0 and 1, the
share of the error left is at most `1 / (1 + step_count × rate)`.

```lean
theorem early_stopping_leaves_at_most_what_weight_decay_leaves
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let stopped_share := (1 - rate) ^ step_count
    let ridge_share   := 1 / (1 + step_count * rate)
    stopped_share ≤ ridge_share := by
```

*Read aloud:* stopping leaves at most one over one plus steps times rate.

Here `rate` is `learning_rate × kernel_strength`, and `ridge_share` is what
weight decay leaves once it is matched to the stopping time (Section 11). That
descent multiplies each pattern's error by `1 − rate` is
`one_step_shrinks_one_direction`.

**Why it is true.** `1 − rate` is at most `exp(−rate)`, so `step_count` steps
leave at most `exp(−step_count × rate)`. And `exp(x)` is at least `1 + x`.

![Share of the error left against steps on log axes for rates 0.5, 0.1 and 0.01: solid lines, stopping, stay below the dashed lines of the matched weight decay. A grey control at rate 1.9 rises far above.](stopping-stays-under-the-matched-share.png)

**Measured** (201 rates in [0, 1], up to 1000 steps): the smallest value of
matched share minus stopped share was 0. At rate 1.9, which breaks
`rate ≤ 1` (control), the share at step 3 was 0.729 against a bound of 0.149.

> **Key takeaway.** At the matched setting, stopping fits at least as much as
> weight decay, in every pattern.

## 10. The two differ by at most a half

**In plain words.** The share the matched weight decay leaves is above the
share early stopping leaves by at most 1/2. With Section 9: `0 ≤ gap ≤ 1/2`, for a rate per step between 0 and 1.

```lean
theorem early_stopping_and_its_matching_weight_decay_differ_by_at_most_a_half
    {rate : ℝ}
    (rate_nonneg : 0 ≤ rate)
    (rate_le_one : rate ≤ 1)
    (step_count : ℕ) :
    let stopped_share := (1 - rate) ^ step_count
    let ridge_share   := 1 / (1 + step_count * rate)
    ridge_share - stopped_share ≤ 1 / 2 := by
```

*Read aloud:* weight decay leaves more of the error than stopping, but never
more by over a half.

**Why it is true.** If `step_count × rate` is at least one, the first share is
itself at most a half. If it is under one, the second share is at least
`1 − step_count × rate` (`learning_cannot_be_hurried`), and the gap is at
most `(step_count × rate)² / (1 + step_count × rate)`, under a half.

![Left: a heat map of the gap over steps from 1 to 2000 and rates from 0.001 to 1, with the largest value 0.5 at one step and rate 1, and a band of about 0.2 along rate times steps about 2.5. Right: the largest gap over all rates against the number of steps, falling from 0.5 towards 0.204; over rates at most 0.1 it peaks at 0.214; a grey control at rate 1.9 goes above 0.5.](gap-between-stopping-and-decay.png)

**Where the gap is largest** (measured by running the descent, 2000 step
counts, 4000 rates spaced on a log scale). The first run used rates 0.001
apart and predicted 0.200 to 0.215 for 50 to 2000 steps. It found 0.191 to
0.209 and that check **failed**: the grid missed the peak at large step
counts. The finer grid was predicted before its run, in
[`PREDICTIONS-weight-decay-followup.md`](PREDICTIONS-weight-decay-followup.md).

| case | largest gap |
|---|---|
| one step at rate 1 (stopping leaves nothing, decay a half) | 0.5 |
| two steps, over all rates | 0.348 |
| 50 to 2000 steps, over all rates | 0.204 to 0.209 |
| rates at most 0.1, over all step counts | 0.214 (at 23 steps) |

The half is reached only by one full step. With small steps the gap sits near
`rate × steps = 2.5`, and it tends to 0.204, the largest value of
`1/(1+x) − exp(−x)` (**argued**: a limit of the two formulas, not in Lean).
The 0.214 measured on the page [Bias and variance](../../fundamentals-bias-and-variance/bias-variance/README.md) is the rate-0.1 row. The
control at rate 1.9 had a gap of 1.24.

> **Key takeaway.** The matched pair never disagree by more than half of the
> error, and by about a fifth at most when steps are small.

### And stopping learns at most twice as much

**In plain words.** Count the share **learned**, not the share left. With
`r` the learning rate times the strength, between 0 and 1, and `t` steps,
stopping learns at most twice what the matched weight decay learns. Section 9
says it learns no less. So the share stopping has learned lies between the
decay's share and twice it.

```lean
theorem early_stopping_learns_at_most_twice_what_its_matching_weight_decay_learns
    {rate_times_strength : ℝ}
    (rate_times_strength_nonneg : 0 ≤ rate_times_strength)
    (rate_times_strength_le_one : rate_times_strength ≤ 1)
    (step_count : ℕ) :
    let learned_by_stopping := 1 - (1 - rate_times_strength) ^ step_count
    let learned_by_decay    :=
      step_count * rate_times_strength / (1 + step_count * rate_times_strength)
    learned_by_stopping ≤ 2 * learned_by_decay := by
```

*Read aloud:* one minus `(1 − r)` to the power `t` is at most twice
`t r / (1 + t r)`.

**Why it is true.** By Bernoulli's inequality `(1 − r)^t` is at least
`1 − t r`, so stopping learns at most `t r`. It also learns at most 1. So it
learns at most the smaller of `x = t r` and 1, and `min(1, x) ≤ 2x / (1 + x)`.

**Rests on no other theorem of the repository**, only on Mathlib.

![Two panels against steps times rate on a log axis. Left: the learned share of stopping for rates 1, 0.5 and 0.01 lies between the matched weight decay's curve and the dashed curve of twice it; a grey control at rate 1.9 leaves that band. Right: the ratio of the two learned shares lies between 1 and 2, touching 2 at one step at rate 1; the control goes to 2.9.](stopping-learns-at-most-twice.png)

**Measured** (gradient descent run, 4000 rates from 1e-4 to 1, 1 to 2000
steps): the ratio lay between 1.0001 and 2.0000. It reached 2 only at one
step at rate 1. For rates at most 0.1 it was at most 1.32. At rate 1.9
(control) it was 2.9. This check was added later
([`PREDICTIONS-weight-decay-followup-2.md`](PREDICTIONS-weight-decay-followup-2.md))
and its notebook section was run on its own, on the CPU.

> **Key takeaway.** Stopping never learns more than twice what its matched
> weight decay learns.

## 11. The matching penalty

**In plain words.** Weight decay with
`decay_strength = 1 / (learning_rate × step_count)` leaves exactly the bound
of Section 9.

```lean
theorem matching_penalty_gives_the_same_share
    {learning_rate : ℝ}
    {kernel_strength : ℝ}
    {step_count : ℕ}
    (learning_rate_pos : 0 < learning_rate)
    (step_count_pos : 0 < step_count)
    (kernel_strength_nonneg : 0 ≤ kernel_strength) :
    let decay_strength := 1 / (learning_rate * step_count)  -- the penalty that matches `step_count` steps of early stopping
    let ridge_share    := decay_strength / (kernel_strength + decay_strength)
    let stopped_share  :=
      1 / (1 + step_count * (learning_rate * kernel_strength))
    ridge_share = stopped_share := by
```

*Read aloud:* the share weight decay leaves, at the penalty one over learning
rate times steps, is the same number as the bound on early stopping.

Note that `stopped_share` in this statement is the **bound** on stopping, not
the share stopping really leaves.

**Why it is true.** Put the penalty into `decay / (strength + decay)` and clear
the fractions.

![Share left by the solved ridge fit against 1 over 1 plus steps times rate times strength: the matched decay lies on the diagonal, and the control with decay for twice the steps lies below it.](matched-penalty-same-share.png)

**Measured** (ridge fit solved on 8 points and 12 weights, 2080
comparisons): the largest difference was 2.1e-15. With the decay for twice
the steps (control) it was 0.172.

> **Key takeaway.** "Decay = 1 / (learning rate × steps)" is the exchange rate
> between the two habits.

## 12. Unlearned signal plus learned noise

Sections 4 to 11 say what the habits do. They do not say **when to stop**, or
how big a decay to use. The next eight theorems are about stopping. The page
[When to stop training](../when-to-stop/README.md) has them in more detail.

**In plain words.** Along one pattern the label is a signal `a` plus noise of mean
zero and variance `σ²`. A fit that has learned a share `f` of the label, signal and
noise alike, has expected squared error `(1 − f)² a² + f² σ²`.

```lean
theorem expected_error_along_a_pattern_is_unlearned_signal_plus_learned_noise
    {noise : Outcomes → ℝ}
    {noise_variance : ℝ}
    (noise_has_mean : Integrable noise noise_distribution)
    (noise_sq_has_mean : Integrable (fun outcome => noise outcome ^ 2) noise_distribution)
    (noise_mean_zero : ∫ outcome, noise outcome ∂noise_distribution = 0)
    (noise_mean_square : ∫ outcome, noise outcome ^ 2 ∂noise_distribution = noise_variance)
    (signal learned_share : ℝ) :
    let expected_error :=
      ∫ outcome, (learned_share * (signal + noise outcome) - signal) ^ 2 ∂noise_distribution
    expected_error = GET_PATTERN_ERROR signal noise_variance learned_share := by
```

*Read aloud:* the error is the signal still missing plus the noise let in.

**Why it is true.** The fit minus the signal is `(f − 1) a + f × noise`: a fixed
miss plus noise of mean zero. The cross term averages out (`bias_variance`).

![For signal 0.4 and noise standard deviation 0.2, against the share learned: the signal still missing falls, the noise let in rises, their sum is a bowl, and measured errors from gradient descent lie on the sum. The control with noise of mean 0.3 lies above it.](error-splits-along-a-pattern.png)

**Measured** (20 000 noise draws of one pattern, gradient descent run): within
0.71 standard errors of the formula at 9 step counts. With noise of mean
0.3 (control) it was 263 standard errors off.

> **Key takeaway.** Training longer lowers one part of the error and raises
> the other.

## 13. The best share to learn

**In plain words.** The error is smallest when the learned share is
`signal² / (signal² + noise_variance)`.

```lean
theorem best_share_to_learn_is_signal_over_signal_plus_noise
    {signal noise_variance : ℝ}
    (something_to_fit : 0 < signal ^ 2 + noise_variance) :
    let best_share := signal ^ 2 / (signal ^ 2 + noise_variance)
    let best_error := signal ^ 2 * noise_variance / (signal ^ 2 + noise_variance)
    GET_PATTERN_ERROR signal noise_variance best_share = best_error
      ∧ ∀ learned_share,
          best_error ≤ GET_PATTERN_ERROR signal noise_variance learned_share := by
```

*Read aloud:* learn the share squared signal over squared signal plus noise variance.

By hand, with `a = 0.4` and `σ² = 0.04`:

| share learned | signal still missing | noise let in | error |
|---|---|---|---|
| 0 | 0.160 | 0 | 0.160 |
| 0.5 | 0.040 | 0.010 | 0.050 |
| 0.8 | 0.0064 | 0.0256 | **0.032** |
| 1 (never stop) | 0 | 0.040 | 0.040 |

**Why it is true.** The error is a parabola in the share, with its lowest point
at that share (`pattern_error_is_a_parabola_around_the_best_share`).

![Measured error against the share learned, with the proved best share 0.80 and best error 0.032 marked; the measured minimum sits on them. The control with noise of mean 0.3 has its minimum near a share of 0.53.](best-share-to-learn.png)

**Measured:** the smallest measured error was 0.0322 (formula 0.032), at
share 0.800 (formula 0.8). Control, noise of mean 0.3: best share
0.534.

> **Key takeaway.** The noisier a pattern, the less of it you should learn.

## 14. The error falls, then rises

**In plain words.** Learning more of a pattern helps while the learned share is
below the best share, and hurts once it is above.

```lean
theorem error_along_a_pattern_falls_until_the_best_share_and_rises_after
    {signal noise_variance : ℝ}
    (something_to_fit : 0 < signal ^ 2 + noise_variance)
    {earlier_share later_share : ℝ}
    (later_is_later : earlier_share ≤ later_share) :
    let best_share := signal ^ 2 / (signal ^ 2 + noise_variance)
    (later_share ≤ best_share →
        GET_PATTERN_ERROR signal noise_variance later_share
          ≤ GET_PATTERN_ERROR signal noise_variance earlier_share)
      ∧ (best_share ≤ earlier_share →
        GET_PATTERN_ERROR signal noise_variance earlier_share
          ≤ GET_PATTERN_ERROR signal noise_variance later_share) := by
```

*Read aloud:* below the best share more training lowers the error; above it,
more training raises it.

**Why it is true.** The same parabola: moving towards its lowest point lowers
it.

![Change of error per unit of share against the share learned: negative below 0.8, crossing zero there, positive above. The control crosses zero near 0.53.](error-falls-then-rises.png)

**Measured:** no step of the run went against the predicted direction (below a
share of 0.75 or above 0.85). The control did so at 15 steps.

> **Key takeaway.** For one pattern there is one place to stop, with no second
> dip.

## 15. The noise level marks half the steps

**In plain words.** Suppose after `step_count` steps the expected squared
residual along a pattern equals the noise variance. Then after twice as many
steps the learned share is the best share.

```lean
theorem residual_at_the_noise_level_is_half_way_to_the_best_stop
    {signal noise_variance shrink : ℝ}
    (something_to_fit : 0 < signal ^ 2 + noise_variance)
    (step_count : ℕ)
    (residual_is_at_the_noise_level :
      (shrink ^ step_count) ^ 2 * (signal ^ 2 + noise_variance) = noise_variance) :
    let learned_share_at_twice_the_steps := 1 - shrink ^ (2 * step_count)
    let best_share := signal ^ 2 / (signal ^ 2 + noise_variance)
    learned_share_at_twice_the_steps = best_share := by
```

*Read aloud:* when the residual reaches the noise, the best stop is twice as
far.

**Why it is true.** The residual is `shrink^t` times the label, so its expected
square is `shrink^(2t) × (a² + σ²)`. Setting that to `σ²` gives
`shrink^(2t) = σ² / (a² + σ²)`, the share the best stop leaves.

![Mean squared residual and mean squared error against steps on log axes: the residual reaches the noise variance at step 20 and the error is smallest at step 40. The control with noise of mean 0.3 has its smallest error elsewhere.](residual-noise-level-half-way.png)

**Measured** (rate set so that the equality holds at step 20): the mean squared
residual at step 20 was 0.0399 (noise variance 0.04) and the error was
smallest at step 40. Control: step 19.

> **Key takeaway.** Per pattern, the noise level is a clock reading: stop at
> twice it.

## 16. Stopping at the noise level costs at most twice

**In plain words.** Stop a pattern when its expected squared residual equals
the noise variance. The error there is at most twice the best.

```lean
theorem stopping_when_the_residual_reaches_the_noise_level_costs_at_most_twice_the_best
    {signal noise_variance left_to_learn : ℝ}
    (something_to_fit : 0 < signal ^ 2 + noise_variance)
    (left_to_learn_is_not_negative : 0 ≤ left_to_learn)
    (left_to_learn_is_at_most_one : left_to_learn ≤ 1)
    (residual_is_at_the_noise_level :
      left_to_learn ^ 2 * (signal ^ 2 + noise_variance) = noise_variance) :
    let best_error := signal ^ 2 * noise_variance / (signal ^ 2 + noise_variance)
    GET_PATTERN_ERROR signal noise_variance (1 - left_to_learn) ≤ 2 * best_error := by
```

*Read aloud:* the noise-level rule is never worse than twice the best stop.

This is Morozov's discrepancy principle, pattern by pattern (**recollected**).

**Why it is true.** The best error equals the squared signal times the
square of the share left at the noise-level stop. The noise let in adds at most that much again.

![Error over best error against signal divided by noise, for the noise-level rule it stays below 2; the control that stops at a quarter of the noise variance goes far above 2 for small signals.](stopping-at-noise-level-at-most-twice.png)

**Measured** (41 ratios from 0.1 to 10, 20 000 draws): the ratio was at most
1.837. Stopping at a quarter of the noise variance (control) gave up to
25.5.

> **Key takeaway.** Knowing the noise level is enough to be within a factor of
> two, per pattern.

## 17. One step count for every pattern

Each pattern reaches its best share at its own step count, because each runs on
its own clock (the chapter [Strong directions first](../../fundamentals-strong-directions-first/strong-directions-first/README.md)). One step count for the whole model is a
compromise.

**In plain words.** Let the strong patterns carry the signal and the weak ones
only noise. Then one step count costs at most the signal not yet learned, plus
the noise of the strong patterns, plus a small leak from the weak ones.

```lean
theorem one_step_count_for_all_patterns_costs_at_most_unlearned_signal_plus_noise_let_in
    {Strong Weak : Type*} [Fintype Strong] [Fintype Weak]
    (signal : Strong → ℝ)
    (strong_rate : Strong → ℝ)
    (weak_rate : Weak → ℝ)
    {noise_variance slowest_strong_rate fastest_weak_rate : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (slowest_strong_rate_is_not_negative : 0 ≤ slowest_strong_rate)
    (strong_patterns_are_fast : ∀ pattern, slowest_strong_rate ≤ strong_rate pattern)
    (strong_rates_are_at_most_one : ∀ pattern, strong_rate pattern ≤ 1)
    (weak_rates_are_not_negative : ∀ pattern, 0 ≤ weak_rate pattern)
    (weak_patterns_are_slow : ∀ pattern, weak_rate pattern ≤ fastest_weak_rate)
    (fastest_weak_rate_is_at_most_one : fastest_weak_rate ≤ 1)
    (step_count : ℕ) :
    let total_error :=
      (∑ pattern, GET_PATTERN_ERROR (signal pattern) noise_variance
          (1 - (1 - strong_rate pattern) ^ step_count))
        + ∑ pattern, GET_PATTERN_ERROR 0 noise_variance
          (1 - (1 - weak_rate pattern) ^ step_count)
    let unlearned_signal :=
      ((1 - slowest_strong_rate) ^ step_count) ^ 2 * ∑ pattern, signal pattern ^ 2
    let noise_of_the_strong_patterns := Fintype.card Strong * noise_variance
    let noise_let_in_by_the_weak_patterns :=
      Fintype.card Weak * ((step_count * fastest_weak_rate) ^ 2 * noise_variance)
    total_error
      ≤ unlearned_signal + noise_of_the_strong_patterns + noise_let_in_by_the_weak_patterns := by
```

*Read aloud:* at any step count the total error is at most the
unlearned signal plus the noise let in by strong and weak patterns.

**Why it is true.** Bound each strong pattern by the slowest strong one
(`signal_pattern_error_is_at_most_slowest_shrink_squared_signal_plus_noise`)
and each weak one by the fastest weak one
(`noise_pattern_error_is_at_most_step_count_times_rate_squared_noise`); add.

![Total error against steps on log axes: the measured curve for 5 strong and 30 weak patterns stays below the dashed proved bound. The control, with signal also in the weak patterns, goes above it.](one-step-count-bound.png)

**Measured** (5 strong patterns with rates 0.2 to 1, 30 weak with rates up to
0.001, 2000 draws, 3000 steps): the measured total never exceeded the bound by
more than 4 standard errors. With signal in the weak patterns too (control) it
exceeded the bound by up to 2.66.

> **Key takeaway.** The bound is small when the strong patterns are
> learned before the weak ones let in much noise.

## 18. Held-out data

**In plain words.** If the held-out estimate is within `estimate_error` of the
truth at every candidate step, the step with the smallest estimate is within
twice that of the best step.

```lean
theorem step_chosen_on_held_out_data_is_within_twice_the_estimate_error_of_the_best_step
    (true_error held_out_estimate : ℕ → ℝ)
    (candidate_steps : Set ℕ)
    (estimate_error : ℝ)
    (estimates_are_close :
      ∀ step ∈ candidate_steps, |held_out_estimate step - true_error step| ≤ estimate_error)
    (chosen_step : ℕ)
    (chosen_is_a_candidate : chosen_step ∈ candidate_steps)
    (chosen_has_the_smallest_estimate :
      ∀ step ∈ candidate_steps, held_out_estimate chosen_step ≤ held_out_estimate step) :
    ∀ step ∈ candidate_steps,
      true_error chosen_step ≤ true_error step + 2 * estimate_error := by
```

*Read aloud:* a good estimate picks a step almost as good as the best.

**Why it is true.** The chosen step's truth is at most its estimate plus the
error; that estimate is at most the best step's estimate; that is at most the
best truth plus the error.

![For 300 data sets, how far the chosen step's true error is above the best, against the largest error of the held-out estimate: every dot lies under the line twice eps; some lie above the control line at a fifth of eps.](held-out-within-twice.png)

**Measured** (300 data sets, 30 points to fit and 10 held out): no data set
broke the bound. The bound is loose: the median estimate error was 0.120
against a median best error of 0.0115. Claiming a tenth of the estimate
error (control) was broken by 27 data sets.

> **Key takeaway.** An accurate held-out estimate is safe, and in this run did much better than its
> guarantee.

## 19. A small gradient

**In plain words.** If `A.T @ A`, which acts on changes of the weights, keeps at least `floor` of every
length, the weights are within `gradient length / floor` of any weights where the gradient is zero.

```lean
theorem small_gradient_means_close_to_the_fully_trained_weights
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (weights trained_weights : Weights)
    {floor : ℝ}
    (floor_is_positive : 0 < floor)
    (kernel_keeps_a_floor : ∀ change, floor * ‖change‖ ≤ ‖adjoint predict (predict change)‖)
    (trained_weights_are_at_rest :
      adjoint predict (predict trained_weights - labels) = 0) :
    let gradient := adjoint predict (predict weights - labels)
    ‖weights - trained_weights‖ ≤ ‖gradient‖ / floor := by
```

*Read aloud:* a small gradient means training has nearly finished.

**Why it is true.** The gradient is `A.T @ A` applied to the difference from the
trained weights, and `A.T @ A` keeps at least `floor` of it.

![Distance to the trained weights against steps on log axes, below the dashed line of gradient length over floor; the control line with a ten times larger floor is crossed.](small-gradient-near-trained.png)

**Measured** (20 points, 5 weights, 2000 steps): the distance never exceeded the
ceiling. With a floor claimed ten times too large (control) it did.

> **Key takeaway.** This says training has finished. It does not say the
> finished model is the one to want.

### The stopping rules compared

| Rule | What it needs | What it guarantees |
|---|---|---|
| Stop when the training residual falls to the noise level (discrepancy principle) | the noise level | pattern by pattern: half the best number of steps, at most twice the best error (**proved**, Sections 15 and 16) |
| Stop at the step with the smallest error on held-out data | data set aside | within twice the estimate's error of the best step (**proved**, Section 18) |
| One step count in a window | that the strong patterns carry the signal | Section 17's bound (**proved**) |
| Stop when the gradient is small | a floor on `A.T @ A` in weight space | near the fully trained weights (**proved**, Section 19) |

**Measured** ([`when_to_stop.ipynb`](when_to_stop.ipynb): 40 points, 200 wave
features, noise 0.2, 300 data sets, one run, predictions written first). The
best step in hindsight was step 88 (median). The discrepancy principle stopped
at step 30, with 1.33 times the best error. The held-out rule, with 10 of the
40 points set aside, was within 1.10 of the best step of its own run. Never
stopping cost 2.44 times the best. Twelve of thirteen checks held; one
threshold failed by a point (79% against 80%).

## 20. A small real network

Nothing above covers a network that trains all its layers. So we measured one:
tanh, 1 → 64 → 64 → 1, 40 noisy points of `sin(3x)` (noise 0.3), full-batch
gradient descent, **one seed**. The loss is half the sum of squared
errors and the learning rate is 0.002. Early stopping after `t` steps was compared
with training to rest under weight decay `1 / (learning rate × t)`, pulling
towards the start weights, for 12 step counts from 10 to 20 000.

The first run left 9 of the 36 weight-decay runs not at rest (largest
gradient left 6.5), so those were trained again at a quarter of the learning
rate for four times as long (predicted first, in the follow-up file). The
numbers below are from after that. The largest gradient left in a matched-decay
run was 8.0e-05. Six of the nine were controls, as predicted. One control
run still had a gradient of 0.038.

![Four panels for the small network. Test error against t for early stopping and matched decay. The distance between the two functions, matched decay against the controls of ten times and a tenth of the decay. Training error of both. The two fitted functions at the validation step over the data and the curve.](network-stop-against-decay.png)

| at the step chosen on held-out data (t = 10022) | early stopping | matched weight decay |
|---|---|---|
| test error (against the curve) | 0.0225 | 0.0226 |
| training error (vertical, mean squared) | 0.0873 | 0.0871 |

- **H1** (test errors within 20 percent): **held**. They differed by 1 percent.
- **H2** (root mean square difference of the functions below 0.1): **held**. It was 0.016.
- **H3** (matched decay closest among ×1, ×10, ÷10, at 9 of 12 step counts or more): **held**. It was closest at 10 of 12.
- **H4** (early stopping's training error no larger, at 10 of 12 or more): **held**. It was no larger at 10 of 12.
- **H5** (control with a theorem, only the last layer trained): **held**. The outputs differed by at most 0.174 of the length of the labels, and stopping had the smaller training error every time.

Over all 12 step counts the two functions differed by 0.010 to 0.062 (root mean square). The test errors differed most at t = 159: 0.0279 stopped against 0.0362 with decay (30 percent). So on this network the match is a good first guess for the function and the best test error, not an identity (**measured**, one seed).

## 21. What to do with it

- To move between the two habits, start from `decay = 1 / (learning rate × steps)`
  (**proved** as an inequality per pattern for linear models; **measured** on one
  small network, where it is only a starting point). The rule has the same form
  with a summed loss and with a mean loss, as long as the penalty is added to
  that same loss (**argued**: one line of algebra).
- At the match, stopping already fits at least as much as the decay does in every
  pattern (**proved**, linear). So adding that decay on top of stopping is not
  needed to hold the fit back (**argued**).
- Stop on held-out data when you can spare some: it was within 1.10 of the best
  step in the median (**measured**).
- If you know the noise level, stop when the training error reaches it, and
  expect to stop early rather than late (**measured**: step 30 against 88).
- A small gradient tells you training has finished, not that you should have
  finished (**proved**).

## Also proved: where descent with decay goes, spare features, and the kept share

In [`DecayAndSpare.lean`](DecayAndSpare.lean) (**proved**).

**Descent with decay tends to the ridge fit**, from any start, along every direction, including those of strength zero, for `learning_rate × (|predict|² + decay) < 2`. The ridge fit is the point where the two pulls balance.

```lean
theorem descent_with_decay_tends_to_the_ridge_fit_along_every_direction
    [FiniteDimensional ℝ Weights]
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (learning_rate decay : ℝ) (learning_rate_is_positive : 0 < learning_rate)
    (decay_is_positive : 0 < decay)
    (step_is_under_the_edge : learning_rate * (‖predict‖ ^ 2 + decay) < 2)
    (start_weights ridge_fit any_weights : Weights)
    (pulls_balance : (adjoint predict) (labels - predict ridge_fit)
      = decay • (ridge_fit - start_weights)) :
    Tendsto (fun step_count =>
        (TAKE_DECAY_STEP predict labels learning_rate decay start_weights)^[step_count]
          any_weights)
      atTop (𝓝 ridge_fit) := by
```

It is true because along each eigenvector of the model the distance to the fit is multiplied by `1 − learning_rate × (strength + decay)`, of size under one.

**Tight spare features of strength `decay` answer as ridge does, for any labels.** Section 4 asks for one pattern; this does not. The last line says that any other fit is longer by the squared length of its difference, so this fit is the one shortest fit.

```lean
theorem tight_spare_features_of_strength_decay_answer_as_ridge_does_for_any_labels
    (predict : Weights →L[ℝ] Outputs) (spare : SpareWeights →L[ℝ] Outputs)
    (decay : ℝ) (decay_is_positive : 0 < decay)
    (spare_is_tight : ∀ pattern, spare ((adjoint spare) pattern) = decay • pattern)
    (labels : Outputs) (ridge_weights : Weights)
    (pulls_balance : (adjoint predict) (labels - predict ridge_weights)
      = decay • ridge_weights) :
    let alpha := decay⁻¹ • (labels - predict ridge_weights)
    let spare_weights := (adjoint spare) alpha
    predict ridge_weights + spare spare_weights = labels
      ∧ ∀ (weights : Weights) (other_spare : SpareWeights),
          predict weights + spare other_spare = labels →
            ‖weights‖ ^ 2 + ‖other_spare‖ ^ 2
              = ‖ridge_weights‖ ^ 2 + ‖spare_weights‖ ^ 2
                + (‖weights - ridge_weights‖ ^ 2
                  + ‖other_spare - spare_weights‖ ^ 2) := by
```

It is true because the ridge weights and the spare weights are both made from one vector of errors, so any move that changes no answer is at right angles to them.

**The kept share is `ratio / (1 + ratio)`**, with `ratio = strength / decay`, and it lies between half of and all of `min(ratio, 1)`.

```lean
theorem the_kept_share_is_between_half_of_and_all_of_the_smaller_of_ratio_and_one
    (strength decay : ℝ) (strength_is_not_negative : 0 ≤ strength)
    (decay_is_positive : 0 < decay) :
    let ratio := strength / decay
    let kept := GET_KEPT_SHARE strength decay
    kept = ratio / (1 + ratio)
      ∧ min ratio 1 / 2 ≤ kept
      ∧ kept ≤ min ratio 1 := by
```

![Left: the distance to the ridge fit against steps for 20 problems with more weights than equations, falling to 1e-10. Right: the kept share against strength over decay, between min of ratio and 1 and half of it.](decay-tends-to-ridge.png)

**Measured** ([`decay_and_spare.ipynb`](decay_and_spare.ipynb), one seed, [prediction](PREDICTIONS-decay-tends-to-ridge.md) held): all 20 runs came within 1e-10 of their starting distance. The right panel is true by construction: it plots `ratio / (1 + ratio)` against its own bounds, so it is a picture and not a check.

## How this meets the squiggly line

This uses the kernel and the one factor per step of the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [One factor, again and again](../../a-map/one-factor/README.md).
It also uses travel (the chapter [Travel](../../why-networks-obey-it/travel/README.md)). A weak pattern is a long trip in weight space.
A short trip can only change the function a little: some weights that fit the labels change
the answer at any input by at most the length of its features times the travel (**proved**,
`fit_near_the_start_is_tame_everywhere`, when the kernel reaches every
pattern). A long trip is allowed to change it much (**argued**; that is an
upper bound, not a law). Each habit refuses the long trips and takes the short
ones.

## What is not shown

- The penalty pulls the weights towards where they started. With a start at
  zero that is ordinary weight decay. Otherwise the two differ.
- The statements follow one pattern of the labels. The patterns add because the
  model is linear, but the sum is not written out for weight decay (**open** in
  Lean).
- The factor of two is for one pattern at a time. Nothing is proved about
  monotonicity in the steps, so the statement that training longer acts like
  turning the penalty down is **argued**.
- That a pattern much stronger than the floor is learned almost fully is read
  off the formulas, not stated as a theorem.
- The junk features of Section 4 are tight: equally strong in every direction.
  Real extra features are not (the control of Section 4).
- "About `1 / (learning_rate × step_count)`" is proved as two-sided bounds (the
  half-gap and the factor of two of Section 10), not as an equality.
- Weight decay inside Adam behaves differently (**proved** for Adam with no
  memory, under AdamW in the chapter [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md); [@loshchilov2019decoupled]).
- Deep networks are **open**. Section 20 is one small network and one seed.

## Run it yourself

[`weight_decay_and_early_stopping.ipynb`](weight_decay_and_early_stopping.ipynb)
checks every theorem of this page. The new checks and their controls, written
first in [`PREDICTIONS-weight-decay.md`](PREDICTIONS-weight-decay.md), are C1 to
C16 and H1 to H5, with the follow-ups C7b and H1b to H4b: 42 of 43 held; failed: C7 places.
A later check C17 and its control, for the factor of two, were run on their own
on the CPU, and both held.

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/weight_decay_and_early_stopping.ipynb
```

The numbers are saved in `weight_decay_results.json`. The notebook also keeps
its earlier checks. In them, on noisy labels (noise 0.5) the stopping step 21,
chosen on a validation set, had test error 0.278, against 0.487 after 3000
steps, 43 percent lower, while the train error fell at every step from 0.732 to
0.0098. Weight decay at the penalty matched to step 21 reached 0.290. With
noise-free labels the test error fell to the end, so there was nothing to stop
for. In the 26 of 30 directions of the first figure where the two habits
differ by more than `1e-6`, early stopping fitted more, by at least `3.55e-6`.

![Train error and test error against gradient descent steps on noisy labels, with the stopping step 21 marked, beside the same run on noise-free labels where the test error keeps falling](stop-on-noise.png)

## Check yourself

1. The decay is 3 and a pattern has strength 1. What share of the error is left?
2. `learning_rate = 0.05`, strength 10, stopped after 20 steps. Give the bound on
   the share left, and the matching decay.
3. The overlap with a new input is 6 and the strength is 2. How far does the
   answer move with decay 1? With decay 4?
4. `a = 0.3`, `σ = 0.3`. What share should be learned, and what is the error
   there?

**Answers.** (1) `3 / (1 + 3) = 0.75`, by
`weight_decay_leaves_a_share_of_the_residual`. (2) The rate is `0.05 × 10 = 0.5`,
so by `early_stopping_leaves_at_most_what_weight_decay_leaves` the share is at
most `1 / (1 + 20 × 0.5) = 1 / 11`. The matching decay is `1 / (0.05 × 20) = 1`,
and `1 / (10 + 1) = 1 / 11` agrees, as `matching_penalty_gives_the_same_share`
says. (3) By `weight_decay_is_spare_parameters`, `6 / (2 + 1) = 2` and
`6 / (2 + 4) = 1`. (4) `0.09 / 0.18 = 0.5`, and the error is
`0.09 × 0.09 / 0.18 = 0.045`. Here the shares have no unit, the move in (3) is
a height on the output axis, and in (4) `a` is a height on the output axis, `σ`
is the spread of the noise on the same axis and the error is a squared height.

## Key takeaways

- Weight decay leaves `decay / (strength + decay)` of a pattern's error
  (**proved**).
- With learning rate times strength at most one, stopping after `t` steps leaves at most what decay `1 / (learning rate × t)`
  leaves, and at most 1/2 less (**proved**). For small steps the gap is about a
  fifth at most (**measured**).
- Counted as the share learned, stopping learns between one and two times what
  that decay learns (**proved**).
- Equally strong spare features are a floor at new inputs (**proved**); the
  training labels are still fitted.
- One pattern has one best share, `a² / (a² + σ²)` (**proved**).
- Stopping at the noise level is within twice the best, per pattern
  (**proved**).
- For networks all of this is **open**; one small network is measured in
  Section 20.

## Our contributions

No new results: the link between early stopping, ridge regression and spare features is known,
and the page adds Lean proofs and one small measurement.

- **New measurement.** On a small tanh network, early stopping and the matched weight decay, at
  the step chosen on held-out data, had test errors 1% apart (0.0225 against 0.0226, one seed).
  **measured**.
- **New proof in Lean.** Early stopping against ridge regression, direction by direction:
  stopping leaves no more error than the matched penalty, and at most a half less; the proofs
  checked by Lean (`early_stopping_leaves_at_most_what_weight_decay_leaves`,
  `early_stopping_and_its_matching_weight_decay_differ_by_at_most_a_half`) were written for
  this book. **proved**.
- **New proof in Lean.** Descent with decay tends to the ridge fit, tight spare features answer as
  ridge for any labels, and the kept share is within a factor of two of `min(strength / decay, 1)`.
  All are textbook facts. **proved**.
- **Known.** Early stopping acts like ridge regression with penalty 1 / (learning rate × steps)
  (Yao and others 2007; Hoerl and Kennard 1970).
- **Known.** Spare features that act as a ridge penalty, as in benign overfitting (Bartlett and
  others 2020 [@bartlett2020benign]), and the discrepancy principle (Morozov).

## Bibliography

- [@bartlett2020benign]
- [@hoerl1970ridge]
- [@loshchilov2019decoupled]
- [@yao2007early]

Previous: [Bias and variance](../../fundamentals-bias-and-variance/bias-and-variance/README.md) · Next: [Dropout, noise and other regularisers](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/README.md)
