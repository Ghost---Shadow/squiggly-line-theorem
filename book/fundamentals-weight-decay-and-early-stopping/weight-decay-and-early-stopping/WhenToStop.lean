/-
When to stop training.

Along one pattern of the kernel, a model trained from zero has learned a share
of the label: the signal and the noise alike. The expected error is the signal
not yet learned plus the noise already learned. The first falls and the second
rises, so each pattern has a best place to stop. Three rules for choosing the
step are stated with what each guarantees.

The plain English of every proof here is in
`book/fundamentals-weight-decay-and-early-stopping/when-to-stop/README.md`.

Theorems:

* `expected_error_along_a_pattern_is_unlearned_signal_plus_learned_noise`: the
  two parts.
* `best_share_to_learn_is_signal_over_signal_plus_noise`,
  `error_along_a_pattern_falls_until_the_best_share_and_rises_after`,
  `best_error_is_between_half_and_all_of_the_smaller_of_signal_and_noise`: the
  best stop for one pattern.
* `residual_at_the_noise_level_is_half_way_to_the_best_stop`,
  `stopping_when_the_residual_reaches_the_noise_level_costs_at_most_twice_the_best`:
  the discrepancy principle, pattern by pattern.
* `signal_pattern_error_is_at_most_slowest_shrink_squared_signal_plus_noise`,
  `noise_pattern_error_is_at_most_step_count_times_rate_squared_noise`,
  `one_step_count_for_all_patterns_costs_at_most_unlearned_signal_plus_noise_let_in`:
  one step count for every pattern, when the strong patterns carry the signal.
* `step_chosen_on_held_out_data_is_within_twice_the_estimate_error_of_the_best_step`:
  stopping on held-out data.
* `small_gradient_means_close_to_the_fully_trained_weights`: the other
  question, whether training has finished.
-/
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import «connection-to-double-descent».«noise-on-double-descent».BiasVariance

namespace SquigglyLine

open MeasureTheory ContinuousLinearMap

/-! ### One pattern: the signal not yet learned and the noise already learned -/

/-- The expected squared error along one pattern when a share `learned_share`
of the label has been learned.
Python: `(1 - f) ** 2 * a ** 2 + f ** 2 * sigma2`. -/
def GET_PATTERN_ERROR (signal noise_variance learned_share : ℝ) : ℝ :=
  (1 - learned_share) ^ 2 * signal ^ 2 + learned_share ^ 2 * noise_variance

section Expectation

variable {Outcomes : Type*} [MeasurableSpace Outcomes]
  (noise_distribution : Measure Outcomes)
  [IsProbabilityMeasure noise_distribution]

/-- **The error along a pattern is unlearned signal plus learned noise.** The
label along the pattern is `signal + noise`, and the fit has learned the share
`learned_share` of it. Averaged over the noise, the squared distance from the
fit to the signal is `(1 - share)² × signal²` plus `share² × noise variance`. -/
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
  unfold_named_pieces
  have error_is_missing_signal_plus_learned_noise :
      (fun outcome => (learned_share * (signal + noise outcome) - signal) ^ 2)
        = fun outcome =>
            ((learned_share - 1) * signal + learned_share * noise outcome) ^ 2 := by
    funext outcome
    ring
  have learned_noise_sq_has_mean :
      Integrable (fun outcome => (learned_share * noise outcome) ^ 2) noise_distribution := by
    simpa [mul_pow] using noise_sq_has_mean.const_mul (learned_share ^ 2)
  have learned_noise_mean_zero :
      ∫ outcome, learned_share * noise outcome ∂noise_distribution = 0 := by
    rw [integral_const_mul, noise_mean_zero, mul_zero]
  have learned_noise_mean_square :
      ∫ outcome, (learned_share * noise outcome) ^ 2 ∂noise_distribution
        = learned_share ^ 2 * noise_variance := by
    simp_rw [mul_pow]
    rw [integral_const_mul, noise_mean_square]
  rw [error_is_missing_signal_plus_learned_noise,
    bias_variance noise_distribution (noise_has_mean.const_mul learned_share)
      learned_noise_sq_has_mean learned_noise_mean_zero,
    learned_noise_mean_square]
  unfold GET_PATTERN_ERROR
  ring

end Expectation

/-! ### The best place to stop, for one pattern -/

section BestStop

/-- The error along a pattern is a parabola in the learned share, with its
lowest point at `signal² / (signal² + noise_variance)`. -/
theorem pattern_error_is_a_parabola_around_the_best_share
    {signal noise_variance : ℝ}
    (something_to_fit : 0 < signal ^ 2 + noise_variance)
    (learned_share : ℝ) :
    let best_share := signal ^ 2 / (signal ^ 2 + noise_variance)
    let best_error := signal ^ 2 * noise_variance / (signal ^ 2 + noise_variance)
    GET_PATTERN_ERROR signal noise_variance learned_share
      = (signal ^ 2 + noise_variance) * (learned_share - best_share) ^ 2 + best_error := by
  unfold_named_pieces
  unfold GET_PATTERN_ERROR
  field_simp
  ring

/-- **The best share to learn is signal over signal plus noise.** The error
along a pattern is smallest when the learned share is
`signal² / (signal² + noise_variance)`, and there it is
`signal² × noise_variance / (signal² + noise_variance)`. (This share is the
Wiener filter.) -/
theorem best_share_to_learn_is_signal_over_signal_plus_noise
    {signal noise_variance : ℝ}
    (something_to_fit : 0 < signal ^ 2 + noise_variance) :
    let best_share := signal ^ 2 / (signal ^ 2 + noise_variance)
    let best_error := signal ^ 2 * noise_variance / (signal ^ 2 + noise_variance)
    GET_PATTERN_ERROR signal noise_variance best_share = best_error
      ∧ ∀ learned_share,
          best_error ≤ GET_PATTERN_ERROR signal noise_variance learned_share := by
  unfold_named_pieces
  constructor
  · rw [pattern_error_is_a_parabola_around_the_best_share something_to_fit]
    simp
  · intro learned_share
    rw [pattern_error_is_a_parabola_around_the_best_share something_to_fit learned_share]
    nlinarith [mul_nonneg something_to_fit.le
      (sq_nonneg (learned_share - signal ^ 2 / (signal ^ 2 + noise_variance)))]

/-- **The error falls until the best share and rises after.** Learning more of
a pattern helps while the learned share is below the best share, and hurts
once it is above. -/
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
  unfold_named_pieces
  rw [pattern_error_is_a_parabola_around_the_best_share something_to_fit earlier_share,
    pattern_error_is_a_parabola_around_the_best_share something_to_fit later_share]
  set best_share := signal ^ 2 / (signal ^ 2 + noise_variance)
  constructor
  · intro still_before_the_best
    have squares_are_ordered :
        (later_share - best_share) ^ 2 ≤ (earlier_share - best_share) ^ 2 := by
      nlinarith
    nlinarith [mul_le_mul_of_nonneg_left squares_are_ordered something_to_fit.le]
  · intro already_past_the_best
    have squares_are_ordered :
        (earlier_share - best_share) ^ 2 ≤ (later_share - best_share) ^ 2 := by
      nlinarith
    nlinarith [mul_le_mul_of_nonneg_left squares_are_ordered something_to_fit.le]

/-- **The best error is between half and all of the smaller of signal and
noise.** So the best stop for a pattern is at most a factor two better than the
plain rule "learn the pattern fully if its signal is above the noise, and not
at all otherwise". -/
theorem best_error_is_between_half_and_all_of_the_smaller_of_signal_and_noise
    {signal noise_variance : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (something_to_fit : 0 < signal ^ 2 + noise_variance) :
    let best_error := signal ^ 2 * noise_variance / (signal ^ 2 + noise_variance)
    let smaller    := min (signal ^ 2) noise_variance
    smaller / 2 ≤ best_error ∧ best_error ≤ smaller := by
  unfold_named_pieces
  have signal_sq_is_not_negative : 0 ≤ signal ^ 2 := sq_nonneg signal
  rcases le_total (signal ^ 2) noise_variance with signal_is_smaller | noise_is_smaller
  · rw [min_eq_left signal_is_smaller]
    constructor
    · rw [le_div_iff₀ something_to_fit]
      nlinarith [mul_nonneg signal_sq_is_not_negative
        (sub_nonneg.mpr signal_is_smaller)]
    · rw [div_le_iff₀ something_to_fit]
      nlinarith [mul_nonneg signal_sq_is_not_negative signal_sq_is_not_negative]
  · rw [min_eq_right noise_is_smaller]
    constructor
    · rw [le_div_iff₀ something_to_fit]
      nlinarith [mul_nonneg noise_variance_is_not_negative
        (sub_nonneg.mpr noise_is_smaller)]
    · rw [div_le_iff₀ something_to_fit]
      nlinarith [mul_nonneg noise_variance_is_not_negative noise_variance_is_not_negative]

end BestStop

/-! ### The discrepancy principle, pattern by pattern

After `step_count` steps from zero, the share of a pattern still to learn is
`shrink ^ step_count`, with `shrink = 1 - learning_rate * strength`
(`one_step_shrinks_one_direction`). The residual along the pattern is that
share of the label, so its expected square is
`(shrink ^ step_count)² × (signal² + noise_variance)`. -/

section Discrepancy

/-- **When the residual reaches the noise level, the best stop is twice as far.**
If after `step_count` steps the expected squared residual along a pattern
equals the noise variance, then after `2 * step_count` steps the learned share
is the best share. -/
theorem residual_at_the_noise_level_is_half_way_to_the_best_stop
    {signal noise_variance shrink : ℝ}
    (something_to_fit : 0 < signal ^ 2 + noise_variance)
    (step_count : ℕ)
    (residual_is_at_the_noise_level :
      (shrink ^ step_count) ^ 2 * (signal ^ 2 + noise_variance) = noise_variance) :
    let learned_share_at_twice_the_steps := 1 - shrink ^ (2 * step_count)
    let best_share := signal ^ 2 / (signal ^ 2 + noise_variance)
    learned_share_at_twice_the_steps = best_share := by
  unfold_named_pieces
  rw [pow_mul', eq_div_iff something_to_fit.ne']
  linarith

/-- **Stopping when the residual reaches the noise level costs at most twice
the best.** `left_to_learn` is the share of the pattern not yet learned when
the expected squared residual equals the noise variance. The error there is at
most twice the best error for that pattern. -/
theorem stopping_when_the_residual_reaches_the_noise_level_costs_at_most_twice_the_best
    {signal noise_variance left_to_learn : ℝ}
    (something_to_fit : 0 < signal ^ 2 + noise_variance)
    (left_to_learn_is_not_negative : 0 ≤ left_to_learn)
    (left_to_learn_is_at_most_one : left_to_learn ≤ 1)
    (residual_is_at_the_noise_level :
      left_to_learn ^ 2 * (signal ^ 2 + noise_variance) = noise_variance) :
    let best_error := signal ^ 2 * noise_variance / (signal ^ 2 + noise_variance)
    GET_PATTERN_ERROR signal noise_variance (1 - left_to_learn) ≤ 2 * best_error := by
  unfold_named_pieces
  have noise_variance_is_not_negative : 0 ≤ noise_variance := by
    have product_is_not_negative := mul_nonneg (sq_nonneg left_to_learn) something_to_fit.le
    linarith
  have best_error_is_the_unlearned_signal :
      signal ^ 2 * noise_variance / (signal ^ 2 + noise_variance)
        = signal ^ 2 * left_to_learn ^ 2 := by
    rw [div_eq_iff something_to_fit.ne', mul_assoc, residual_is_at_the_noise_level]
  rw [best_error_is_the_unlearned_signal]
  unfold GET_PATTERN_ERROR
  nlinarith [mul_nonneg (mul_nonneg noise_variance_is_not_negative
      left_to_learn_is_not_negative) (sub_nonneg.mpr left_to_learn_is_at_most_one)]

end Discrepancy

/-! ### One step count for every pattern -/

section ManyPatterns

/-- A pattern that carries signal and is learned at least as fast as
`slowest_rate`: after `step_count` steps its error is at most the slowest
shrink squared times its signal, plus the whole noise. -/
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
  unfold_named_pieces
  unfold GET_PATTERN_ERROR
  have left_is_not_negative : 0 ≤ (1 - rate) ^ step_count :=
    pow_nonneg (by linarith) step_count
  have left_is_at_most_one : (1 - rate) ^ step_count ≤ 1 :=
    pow_le_one₀ (by linarith) (by linarith)
  have left_is_at_most_the_slowest :
      (1 - rate) ^ step_count ≤ (1 - slowest_rate) ^ step_count :=
    pow_le_pow_left₀ (by linarith) (by linarith) step_count
  have unlearned_signal :
      (1 - (1 - (1 - rate) ^ step_count)) ^ 2 * signal ^ 2
        ≤ ((1 - slowest_rate) ^ step_count) ^ 2 * signal ^ 2 := by
    apply mul_le_mul_of_nonneg_right _ (sq_nonneg signal)
    nlinarith
  have learned_noise :
      (1 - (1 - rate) ^ step_count) ^ 2 * noise_variance ≤ noise_variance := by
    have share_sq_is_at_most_one : (1 - (1 - rate) ^ step_count) ^ 2 ≤ 1 := by nlinarith
    nlinarith
  linarith

/-- A pattern with no signal that is learned slowly: after `step_count` steps
it has let in at most `(step_count × rate)²` of the noise. -/
theorem noise_pattern_error_is_at_most_step_count_times_rate_squared_noise
    {noise_variance rate : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (rate_is_not_negative : 0 ≤ rate)
    (rate_is_at_most_one : rate ≤ 1)
    (step_count : ℕ) :
    let learned_share := 1 - (1 - rate) ^ step_count
    GET_PATTERN_ERROR 0 noise_variance learned_share
      ≤ (step_count * rate) ^ 2 * noise_variance := by
  unfold_named_pieces
  unfold GET_PATTERN_ERROR
  have left_is_at_most_one : (1 - rate) ^ step_count ≤ 1 :=
    pow_le_one₀ (by linarith) (by linarith)
  have slow_start : 1 + (step_count : ℝ) * (-rate) ≤ (1 + -rate) ^ step_count :=
    one_add_mul_le_pow (by linarith) step_count
  have learned_share_is_small : 1 - (1 - rate) ^ step_count ≤ step_count * rate := by
    have same_power : (1 + -rate) ^ step_count = (1 - rate) ^ step_count := by ring
    linarith
  have learned_share_sq_is_small :
      (1 - (1 - rate) ^ step_count) ^ 2 ≤ (step_count * rate) ^ 2 :=
    pow_le_pow_left₀ (by linarith) learned_share_is_small 2
  nlinarith [mul_le_mul_of_nonneg_right learned_share_sq_is_small
    noise_variance_is_not_negative]

/-- **One step count for every pattern.** The strong patterns carry the signal
and are learned at rate at least `slowest_strong_rate`. The weak patterns carry
none and are learned at rate at most `fastest_weak_rate`. After `step_count`
steps the total error is at most the signal not yet learned, plus the noise of
the strong patterns, plus the little noise the weak patterns have let in. -/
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
  unfold_named_pieces
  have strong_part :
      (∑ pattern, GET_PATTERN_ERROR (signal pattern) noise_variance
          (1 - (1 - strong_rate pattern) ^ step_count))
        ≤ ((1 - slowest_strong_rate) ^ step_count) ^ 2 * ∑ pattern, signal pattern ^ 2
          + Fintype.card Strong * noise_variance := by
    calc (∑ pattern, GET_PATTERN_ERROR (signal pattern) noise_variance
            (1 - (1 - strong_rate pattern) ^ step_count))
        ≤ ∑ pattern : Strong,
            (((1 - slowest_strong_rate) ^ step_count) ^ 2 * signal pattern ^ 2
              + noise_variance) :=
          Finset.sum_le_sum (fun pattern _ =>
            signal_pattern_error_is_at_most_slowest_shrink_squared_signal_plus_noise
              noise_variance_is_not_negative slowest_strong_rate_is_not_negative
              (strong_patterns_are_fast pattern) (strong_rates_are_at_most_one pattern)
              step_count)
      _ = ((1 - slowest_strong_rate) ^ step_count) ^ 2 * ∑ pattern, signal pattern ^ 2
            + Fintype.card Strong * noise_variance := by
          rw [Finset.sum_add_distrib, ← Finset.mul_sum, Finset.sum_const, Finset.card_univ,
            nsmul_eq_mul]
  have weak_part :
      (∑ pattern, GET_PATTERN_ERROR 0 noise_variance
          (1 - (1 - weak_rate pattern) ^ step_count))
        ≤ Fintype.card Weak * ((step_count * fastest_weak_rate) ^ 2 * noise_variance) := by
    calc (∑ pattern, GET_PATTERN_ERROR 0 noise_variance
            (1 - (1 - weak_rate pattern) ^ step_count))
        ≤ ∑ _pattern : Weak, (step_count * fastest_weak_rate) ^ 2 * noise_variance := by
          apply Finset.sum_le_sum
          intro pattern _
          have slow_pattern :=
            noise_pattern_error_is_at_most_step_count_times_rate_squared_noise
              noise_variance_is_not_negative (weak_rates_are_not_negative pattern)
              ((weak_patterns_are_slow pattern).trans fastest_weak_rate_is_at_most_one)
              step_count
          have rate_sq_is_at_most_the_fastest :
              ((step_count : ℝ) * weak_rate pattern) ^ 2
                ≤ ((step_count : ℝ) * fastest_weak_rate) ^ 2 :=
            pow_le_pow_left₀
              (mul_nonneg (Nat.cast_nonneg _) (weak_rates_are_not_negative pattern))
              (mul_le_mul_of_nonneg_left (weak_patterns_are_slow pattern)
                (Nat.cast_nonneg _)) 2
          exact slow_pattern.trans
            (mul_le_mul_of_nonneg_right rate_sq_is_at_most_the_fastest
              noise_variance_is_not_negative)
      _ = Fintype.card Weak * ((step_count * fastest_weak_rate) ^ 2 * noise_variance) := by
          rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  linarith

end ManyPatterns

/-! ### Two more rules: held-out data, and the size of the gradient -/

section Rules

/-- **Stopping on held-out data.** If the held-out estimate of the test error
is within `estimate_error` of the truth at every candidate step, then the step
with the smallest estimate has a true error within twice `estimate_error` of
the best candidate step. -/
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
  intro step step_is_a_candidate
  have chosen_is_close := abs_le.mp (estimates_are_close chosen_step chosen_is_a_candidate)
  have other_is_close := abs_le.mp (estimates_are_close step step_is_a_candidate)
  have chosen_is_smallest := chosen_has_the_smallest_estimate step step_is_a_candidate
  linarith [chosen_is_close.1, other_is_close.2]

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights] [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs] [CompleteSpace Outputs]

/-- **A small gradient means training has nearly finished.** For least squares
the gradient at `weights` is `A.T @ (A @ weights - labels)`. If the fully
trained weights have gradient zero, and `A.T @ A` keeps at least `floor` of
every length, then the distance to the fully trained weights is at most the
length of the gradient over `floor`. This answers "has training finished?",
not "should it stop early?". -/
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
  unfold_named_pieces
  have gradient_sees_only_the_distance :
      adjoint predict (predict weights - labels)
        = adjoint predict (predict (weights - trained_weights)) := by
    have difference :
        adjoint predict (predict weights - labels)
            - adjoint predict (predict trained_weights - labels)
          = adjoint predict (predict (weights - trained_weights)) := by
      rw [← map_sub, map_sub predict]
      congr 1
      abel
    rw [← difference, trained_weights_are_at_rest, sub_zero]
  rw [le_div_iff₀ floor_is_positive, gradient_sees_only_the_distance, mul_comm]
  exact kernel_keeps_a_floor _

end Rules

end SquigglyLine
