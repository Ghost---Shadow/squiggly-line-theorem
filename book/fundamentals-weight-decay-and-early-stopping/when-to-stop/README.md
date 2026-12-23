# When to stop training: what can be said formally

**Proofs:** [`WhenToStop.lean`](../weight-decay-and-early-stopping/WhenToStop.lean), with [`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean) and [`WeightDecay.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/WeightDecay.lean).
**Experiments:** [`when_to_stop.ipynb`](../weight-decay-and-early-stopping/when_to_stop.ipynb).

> Along each pattern, training removes the signal that is still missing and lets in the
> noise, both at the pattern's own speed. The first falls and the second rises, so each
> pattern has a best place to stop: when the share learned is signal over signal plus
> noise. There are formal rules for choosing one step for all patterns, and each comes with
> what it needs and what it guarantees.

**How to read this page.** Section 1 separates two questions and lists the rules. Section 2
is one pattern, with an example by hand. Sections 3 to 5 are the rules: the discrepancy
principle, one step count for all patterns, held-out data. Section 6 is the other question,
whether training has finished. Section 7 has the measured numbers.

**Prerequisites.** *Pattern* and *strength* from the
[preliminaries](../../front-and-back-matter/preliminaries/README.md), and one fact from
[Spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md): a gradient step multiplies the error along a pattern of
strength `s` by `1 − (learning rate) × s` (**proved**, `one_step_shrinks_one_direction`).

**Markers.** Each claim is marked **proved** (in Lean), **measured** (in the
notebook), **recollected** (from the literature, not checked here), **argued** (a reason in
words) or **open**.

## 1. Two questions, and the rules

"When to stop" is two different questions.

- **Has training finished?** That is: would more steps change the model? This is about the
  optimiser, and the size of the gradient answers it (Section 6).
- **Should training stop before it finishes?** That is: is the model at this step better on
  new data than the fully trained one? This is about noise, and it is the subject of
  Sections 2 to 5.

| Rule | What it needs | What it guarantees |
|---|---|---|
| Stop each pattern at its best share | The signal and the noise along every pattern. Not available: it is the ideal the others are measured against. | The smallest possible error, pattern by pattern (**proved**, Theorem 2). |
| Discrepancy principle: stop when the training residual falls to the noise level | The noise level. | Pattern by pattern: it stops after half the best number of steps, and the error is at most twice the best (**proved**, Theorems 5 and 6). |
| One step count, chosen in a window | That the strong patterns carry the signal. | Error at most the unlearned signal, plus the noise of the strong patterns, plus a small leak from the weak ones (**proved**, Theorem 9). |
| Held-out data: stop at the step with the smallest held-out error | Data set aside. | A true error within twice the estimate's error of the best step (**proved**, Theorem 10). |
| Stop when the gradient is small | A floor on the kernel. | The weights are close to the fully trained ones (**proved**, Theorem 11). It answers the first question only. |

All of it is for a model that is linear in its weights, trained by gradient descent on the
squared error from zero weights.

## 2. One pattern

Fix one eigen-pattern of the kernel, with strength `s`. Along it the label is
`a + ε`: a **signal** `a` (the true curve along the pattern) plus **noise** `ε` of average
zero and variance `σ²`. Starting from zero, after `t` steps the fit along the pattern is a
share `f` of the label:

`f = 1 − ρᵗ`, with `ρ = 1 − (learning rate) × s`

(from `one_step_shrinks_one_direction`). The fit does not know signal from noise. It learns
the same share of both.

### Theorem 1 (unlearned signal plus learned noise)

> Averaged over the noise, the squared distance from the fit to the signal is
> `(1 − f)² a² + f² σ²` (**proved**).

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

**Idea of the proof.** The fit minus the signal is `−(1 − f) a + f ε`: a fixed miss plus
noise of average zero. The cross term averages to zero (`bias_variance`).

![For one pattern whose squared signal is four times the noise variance, against the share of the label learned: the unlearned signal falling from 0.16 to zero, the learned noise rising from zero to 0.04, and their sum, lowest at a share of 0.8. Marked: the best share 0.8; the share 0.55 at which the residual equals the noise level; and the share 1, never stopping, where the error is the whole noise.](../weight-decay-and-early-stopping/stop-one-pattern-diagram.png)

**Example (by hand).** Signal `a = 0.4`, noise variance `σ² = 0.04`, so `a² = 0.16`.

| share learned `f` | unlearned signal `(1 − f)² a²` | learned noise `f² σ²` | error |
|---|---|---|---|
| 0 | 0.160 | 0 | 0.160 |
| 0.5 | 0.040 | 0.010 | 0.050 |
| 0.8 | 0.0064 | 0.0256 | **0.032** |
| 1 (never stop) | 0 | 0.040 | 0.040 |

### Theorem 2 (the best share)

> The error is smallest when the share learned is `a² / (a² + σ²)`, signal over signal plus
> noise, and there it is `a² σ² / (a² + σ²)` (**proved**).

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

**Idea of the proof.** The error is a parabola in `f`:
`(a² + σ²) (f − best)² + a² σ² / (a² + σ²)`.

In the example: `0.16 / 0.20 = 0.8`, and `0.16 × 0.04 / 0.20 = 0.032`. (**Recollected:** this
share is the Wiener filter of signal processing.)

### Theorem 3 (falls, then rises)

> Learning more of a pattern lowers the error while the share is below the best share, and
> raises it after (**proved**).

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

### Theorem 4 (how much the best stop is worth)

> The best error is between half and all of the smaller of `a²` and `σ²` (**proved**).

```lean
theorem best_error_is_between_half_and_all_of_the_smaller_of_signal_and_noise
    {signal noise_variance : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (something_to_fit : 0 < signal ^ 2 + noise_variance) :
    let best_error := signal ^ 2 * noise_variance / (signal ^ 2 + noise_variance)
    let smaller    := min (signal ^ 2) noise_variance
    smaller / 2 ≤ best_error ∧ best_error ≤ smaller := by
```

So the best stop is at most a factor two better than a plain keep-or-drop rule: learn a
pattern fully if its signal is above the noise (cost `σ²`), not at all otherwise (cost
`a²`).

**In steps** (**argued** from Theorem 2). The best share is reached when `ρᵗ = σ² / (a² +
σ²)`, that is after `t = ln(1 + a²/σ²) / ln(1/ρ)` steps. A strong pattern has a small `ρ`
and gets there quickly. A weak pattern needs many steps. In the example with `ρ = 0.9`:
`ln 5 / ln(1/0.9) = 15.3` steps.

> **Key takeaway.** Every pattern has its own best step, set by its signal-to-noise ratio
> and its strength. One step count for the whole model is a compromise between them.

## 3. The discrepancy principle

The rule (**recollected**: Morozov 1966; it is the standard stopping rule for the Landweber
iteration, which is gradient descent on the squared error): **stop at the first step where
the training residual is no larger than the noise.** The reason in words: the true curve
itself misses the noisy labels by the noise level, so a fit that is closer to the labels
than that is fitting noise.

Along one pattern the residual is the share of the label not yet learned, `ρᵗ (a + ε)`, with
expected square `ρ²ᵗ (a² + σ²)`.

### Theorem 5 (it stops half way to the best step)

> If after `t` steps the expected squared residual along a pattern equals the noise
> variance, then after `2t` steps the share learned is the best share (**proved**).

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

**Idea of the proof.** The rule stops when `ρ²ᵗ = σ² / (a² + σ²)`. The best stop is when
`ρᵗ = σ² / (a² + σ²)`. The first is the square root of the second.

### Theorem 6 (and costs at most twice the best)

> The error at that step is at most twice the best error for the pattern (**proved**).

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

**Example (by hand), continued.** The rule stops when `ρ²ᵗ × 0.20 = 0.04`, so `ρᵗ = 0.447`
and the share learned is 0.553. The error there is `0.447² × 0.16 + 0.553² × 0.04 = 0.032 +
0.012 = 0.044`, against the best 0.032 and the bound 0.064. With `ρ = 0.9` that is 7.6
steps, half of 15.3.

So the discrepancy principle is cautious: it stops early, and it pays at most a factor of
two for it, pattern by pattern. **The rule as it is used has one threshold for the whole
residual, not one per pattern.** What that does is measured in Section 7.

## 4. One step count for all patterns

### Theorem 7 and Theorem 8 (a strong pattern with signal, a weak pattern without)

> A pattern learned at rate at least `r_slow` has, after `t` steps, an error of at most
> `(1 − r_slow)²ᵗ a² + σ²`. A pattern with no signal, learned at rate `r`, has let in at
> most `(t r)² σ²` (**proved**; the *rate* is the learning rate times the strength).

```lean
theorem signal_pattern_error_is_at_most_slowest_shrink_squared_signal_plus_noise
    {signal noise_variance rate slowest_rate : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (slowest_rate_is_not_negative : 0 ≤ slowest_rate)
    (rate_is_at_least_the_slowest : slowest_rate ≤ rate)
    (rate_is_at_most_one : rate ≤ 1)
    (step_count : ℕ) :
    let learned_share := 1 - (1 - rate) ^ step_count
    GET_PATTERN_ERROR signal noise_variance learned_share
      ≤ ((1 - slowest_rate) ^ step_count) ^ 2 * signal ^ 2 + noise_variance := by
```

```lean
theorem noise_pattern_error_is_at_most_step_count_times_rate_squared_noise
    {noise_variance rate : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (rate_is_not_negative : 0 ≤ rate)
    (rate_is_at_most_one : rate ≤ 1)
    (step_count : ℕ) :
    let learned_share := 1 - (1 - rate) ^ step_count
    GET_PATTERN_ERROR 0 noise_variance learned_share
      ≤ (step_count * rate) ^ 2 * noise_variance := by
```

### Theorem 9 (the window)

> Suppose the strong patterns carry all the signal and are learned at rate at least
> `r_slow`, and the weak patterns carry none and are learned at rate at most `r_fast`. Then
> after `t` steps the total error is at most
>
> `(1 − r_slow)²ᵗ × (all the signal) + (number of strong patterns) × σ² + (number of weak patterns) × (t r_fast)² σ²`
>
> (**proved**).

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

*In words:* there is a window of step counts, late enough that the strong patterns are
learned (`(1 − r_slow)ᵗ` is small) and early enough that the weak ones have hardly moved
(`t r_fast` is small). Inside it the error is about `σ²` per strong pattern, which by
Theorem 4 is within a factor two of the best possible when each strong pattern's signal is
above the noise. The window exists when the strong rates are much larger than the weak
ones.

**Without the hypothesis there is no such bound** (**argued**, an example). Put the signal
on one weak pattern, and add `k` strong patterns that carry only noise. A step count large
enough to learn the signal has long since learned all the noise of the strong patterns
(cost `k σ²`); a small one misses the signal (cost `a²`). Stopping each pattern on its own
would cost about `σ²`. So one step count can be worse than the per-pattern best by a factor
as large as the smaller of `k` and `a²/σ²`. Early stopping works because, for smooth
targets, the strong patterns are the ones that carry the signal
([Spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md)).

**The link to weight decay** (**proved** in the chapter [Weight decay and early stopping](../weight-decay-and-early-stopping/README.md)'s file,
`early_stopping_leaves_at_most_what_weight_decay_leaves`): stopping after `t` steps leaves
at most the share of the error that a weight decay of matching size leaves. So a rule for
the step count is also a rule for the weight decay.

## 5. Held-out data

Set some data aside, and at each candidate step measure the error on it. Stop at the step
where that measurement is smallest.

### Theorem 10 (within twice the estimate's error)

> If the held-out estimate is within `ε` of the true error at every candidate step, the
> chosen step has a true error within `2ε` of the best candidate step (**proved**).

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

**Idea of the proof.** The chosen step looks no worse than the best step on held-out data,
and each of the two looks can be wrong by `ε`.

How large `ε` is: with `m` held-out points and `T` candidate steps, and losses that are
bounded, it is of the order of `√(log T / m)` (**recollected**: Hoeffding's inequality and a
union bound; not in Lean). This is the one rule in the table that needs nothing to be
known about the noise or the patterns, and the only one that carries over unchanged to a
network whose features move.

## 6. Has training finished?

### Theorem 11 (a small gradient means the weights are nearly final)

> If `Aᵀ A` keeps at least `m` of every length, the distance from the current weights to
> the fully trained weights is at most the length of the gradient divided by `m`
> (**proved**).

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

This is the usual "stop when the gradient is below a tolerance" rule with its guarantee. It
says how far the optimiser still has to go. It says nothing about whether the fully
trained model is the one to want. The same kind of bound for a model run in a loop is
`last_step_bounds_the_distance_to_the_answer`
([Looped transformers](../../connection-to-transformers/looped-transformers/README.md), Section 5).

## 7. Measured

All numbers are from [`when_to_stop.ipynb`](../weight-decay-and-early-stopping/when_to_stop.ipynb):
40 training inputs, 200 wave features scaled by `1/k`, the target `0.8 sin(1.5πx)`, noise of
standard deviation 0.2, gradient descent from zero computed in closed form, **300 data sets**
(inputs and noise redrawn; one run of the notebook). The predictions were written before the
run. *In-sample* error is the error at the 40 training inputs against the clean targets, the
one the theorems are about. *Test* error is at 400 new inputs.

**The rules on one data set.**

![For the first data set, against the number of gradient descent steps on a logarithmic axis: the in-sample clean error and the test error. Both fall until about 37 steps and rise after; at never stopping the in-sample error is 0.025 and the test error 0.10. Vertical lines: the discrepancy step at 11, the held-out step at 30, the best in-sample step in hindsight at 37. A horizontal line at 0.0084 is the per-pattern best on average over the noise; this one draw dips below it.](../weight-decay-and-early-stopping/stop-rules-on-one-run.png)

**The rules over 300 data sets.**

![Box plots on a logarithmic axis of each rule's error divided by the best error in hindsight, over 300 data sets. Discrepancy principle, in-sample: median 1.33. Never stopping, in-sample: median 2.44. Held-out data, test error against the best step of its own run: median 1.10, with a few data sets far above. Lines at ratio 1 and ratio 2.](../weight-decay-and-early-stopping/stop-rules-ratios.png)

| Rule | Median step | Median error / best in hindsight | Median test error |
|---|---|---|---|
| Best step in hindsight (not a rule) | 88 | 1 | 0.034 |
| Discrepancy principle (needs the noise level) | 30 | 1.33 (in-sample) | 0.043 |
| Held-out data (10 of the 40 points set aside) | 67 | 1.10 (test, against the best step of its own 30-point run) | 0.049 |
| Never stop | – | 2.44 (in-sample) | 0.144 |

The held-out rule's test error is higher than the discrepancy principle's although its
ratio is lower. It trains on 30 points, not 40: the best step of a 30-point run has a
median test error of 0.042 against 0.034 for 40 points. That is what setting data aside
costs here.

**The predictions.**

| | Prediction (written before the run) | Measured | Verdict |
|---|---|---|---|
| T1a | check of Theorem 1: the error averaged over 2,000 noise draws matches the formula | largest gap 2.4 standard errors, at 13 step counts | held |
| T1b, T1c | checks of Theorems 2 and 6, for each of the 40 patterns | no pattern below the best error; none above twice the best | held |
| T2 | never stopping costs more than twice the best step (median) | 2.44 | held |
| T3a | the discrepancy step is no later than the best step in at least 70% of data sets | 96% | held |
| T3b | discrepancy step / best step between 0.2 and 1 (median) | 0.36 | held |
| T3c | discrepancy error / best error between 1 and 2.5 (median) | 1.33 | held |
| T4a | held-out rule: test error / best test error of its own run below 1.6 (median) | 1.10 | held |
| T4b | check of Theorem 10 | 0 of 300 data sets above the bound | held |
| T5a | check: one step count is never below the per-pattern best (by the formula) | smallest gap 0.001 | held |
| T5b | the best single step count / the per-pattern best below 3 (median) | 1.44 | held |
| T5c | in at least 80% of data sets, the 10 strongest patterns hold 90% of the signal | 79% | **failed** |

**What the numbers say.**

- **The discrepancy principle stops early, as Theorem 5 says.** Its median step is 0.36 of
  the best, where the theorem's per-pattern figure is one half. One threshold for all
  patterns makes it stop a little earlier still: the weak patterns' noise stays in the
  residual. It pays a median of 1.33 for it, inside the factor two of Theorem 6.
- **One step count is a mild compromise here.** The best single step count is a median of
  1.44 times the per-pattern best. This target is smooth, so its signal sits in the strong
  patterns: a median of 95% of it in the 10 strongest of 40. (My threshold for T5c, 90% of
  the signal in at least 80% of the data sets, was set one point too high: 79%.)
- **Theorem 10's guarantee is true and loose.** The held-out estimate from 10 points is
  within a median of 0.125 of the truth, so the theorem promises the best error plus 0.25.
  The chosen step was in fact a median of 0.004 above the best. Ten held-out points are few,
  and the rule did much better than its bound. In a few data sets it did far worse than the
  median (the largest ratio is 57).
- **Never stopping is the worst of the four** on both errors. On test error its median is
  four times the best.

**Each pattern's own clock.**

![For the first data set, the expected error along each of the six strongest patterns against the number of steps, on logarithmic axes, each with a dot at its lowest point. Five patterns with a signal well above the noise fall to the noise level, 0.04, at their own step counts between 1 and 51, and stay there. One pattern with almost no signal starts near 0.002 and only rises to 0.04. A vertical line at 37 is the best step for all 40 patterns together.](../weight-decay-and-early-stopping/stop-pattern-clocks.png)

The strong patterns in this graph have signals far above the noise, so their best share is
close to 1 and their curves flatten instead of turning up. The rise in the whole model's
error comes from patterns like the fifth: almost no signal, so every step it learns is
noise.

## Key takeaways

- **Two questions.** "Has training finished" is answered by the gradient. "Should it stop
  early" is about noise.
- **Per pattern:** error = unlearned signal + learned noise. The best share to learn is
  signal over signal plus noise.
- **The discrepancy principle** stops when the residual reaches the noise level. Pattern by
  pattern that is half the best number of steps and at most twice the best error.
- **One step count works when the strong patterns carry the signal,** and can be far from
  the best when they do not.
- **Held-out data** needs no knowledge of the noise, and is within twice its own estimate
  error of the best step.

## What is not shown

- Everything is for a model linear in its weights, trained from zero by plain gradient
  descent on the squared error. For a deep network the patterns move during training.
- The error is measured at the training inputs against the clean targets, where it splits
  along the patterns exactly. The error at new inputs does not split that way; the notebook
  measures it.
- Theorems 5 and 6 are about the expected residual along one pattern. The rule in use has
  one threshold for the whole residual.
- The size of the held-out estimate's error is **recollected**, not proved here.
- Curves that dip twice as training goes on (**recollected**: epoch-wise double descent,
  Nakkiran and others 2019) [@nakkiran2019deep] are not covered. A sum of patterns that each fall and rise at
  their own time need not have one dip (**argued**).
- The noise level, which the discrepancy principle needs, has to come from somewhere. One
  way is the height of the double descent peak
  ([Noise on the double descent curve](../../connection-to-double-descent/noise-on-double-descent/README.md)), which
  that page finds rough from one data set.

## Run it yourself

```bash
cd book && lake build «fundamentals-weight-decay-and-early-stopping».«weight-decay-and-early-stopping».WhenToStop
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/when_to_stop.ipynb
```

## Our contributions

No new results: the stopping rules are classical, and the page adds Lean proofs and one set of
measurements.

- **New measurement.** On a wave-feature model, the discrepancy principle stopped at a median
  of 0.36 of the best step and paid 1.33 times the best in-sample error; never stopping paid
  2.44 times (300 data sets, one run). **measured**.
- **New proof in Lean.** The bound for one step count over many patterns, and the guarantee for
  choosing the step on held-out data; the proofs checked by Lean
  (`one_step_count_for_all_patterns_costs_at_most_unlearned_signal_plus_noise_let_in`,
  `step_chosen_on_held_out_data_is_within_twice_the_estimate_error_of_the_best_step`) were
  written for this book. **proved**.
- **Known.** Morozov's discrepancy principle (1966) for Landweber iteration, and model
  selection on held-out data.
- **Known.** The split of each eigen-direction's error into unlearned signal and fitted noise,
  the standard analysis of spectral filtering.

## Bibliography

- [@nakkiran2019deep]
