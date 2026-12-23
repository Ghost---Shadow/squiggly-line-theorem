import Mathlib

/-!
# How large a learning rate one recurrent weight allows

Page: `book/connection-to-transformers/a-state-instead-of-a-context/README.md`.

A state is multiplied by one weight at every step: `state ← weight × state + input`. Give it the
input 1 at the start and nothing after. After `step_count` more steps the state is
`weight ^ step_count`. Train the weight by gradient descent on half the squared error to the
target `target_weight ^ step_count`.

**Plain English.** One step of training sends the weight to
`weight - rate × step_count × weight ^ (step_count - 1) × (weight ^ step_count - target)`.
At the target weight the error is zero, so the step leaves it where it is. Differentiate the step
there: the term with the error drops out and the slope of the step is
`1 - rate × (step_count × target_weight ^ (step_count - 1)) ^ 2`. Call the square the curvature.
If `rate × curvature` is above 2 that slope is below -1, so a weight near the target lands
further from it. If it is between 0 and 2 the slope is inside `(-1, 1)` and the weight lands
nearer. So the largest rate is `2 / curvature`: for a target weight above 1 it falls
geometrically in the number of steps.

**A forget gate.** Write the weight as `gate = 1 / (1 + exp (-bias))`, as an LSTM does, and train
the bias. The chain rule multiplies the slope of the output by `gate × (1 - gate)`, so the
curvature at the target is `(step_count × gate ^ step_count × (1 - gate)) ^ 2`. Now
`step_count × gate ^ step_count` is at most the sum `1 + gate + ... + gate ^ (step_count - 1)`,
and `(1 - gate)` times that sum is `1 - gate ^ step_count`, at most 1. So the curvature is at
most 1 at every number of steps, and every rate between 0 and 2 is stable.

This is about one weight, one input and one target. It is not a theorem about a trained LSTM.
-/

namespace RecurrentRate

open Filter Topology

/-- A step of gradient descent whose slope at the target is larger than 1 in size pushes every
weight near the target further away. -/
theorem a_step_with_slope_above_one_in_size_moves_nearby_weights_away
    {step : ℝ → ℝ} {target slope : ℝ}
    (step_keeps_the_target : step target = target)
    (step_has_slope : HasDerivAt step slope target)
    (slope_is_large : 1 < |slope|) :
    ∀ᶠ weight in 𝓝[≠] target, |weight - target| < |step weight - target| := by
  have quotient_tends := (hasDerivAt_iff_tendsto_slope.mp step_has_slope).abs
  have quotient_is_large := quotient_tends.eventually (eventually_gt_nhds slope_is_large)
  filter_upwards [quotient_is_large, self_mem_nhdsWithin] with weight large differs
  have gap_is_positive : 0 < |weight - target| := abs_pos.mpr (sub_ne_zero.mpr differs)
  rw [slope_def_field, step_keeps_the_target, abs_div, one_lt_div gap_is_positive] at large
  exact large

/-- A step of gradient descent whose slope at the target is smaller than 1 in size brings every
weight near the target closer. -/
theorem a_step_with_slope_below_one_in_size_moves_nearby_weights_closer
    {step : ℝ → ℝ} {target slope : ℝ}
    (step_keeps_the_target : step target = target)
    (step_has_slope : HasDerivAt step slope target)
    (slope_is_small : |slope| < 1) :
    ∀ᶠ weight in 𝓝[≠] target, |step weight - target| < |weight - target| := by
  have quotient_tends := (hasDerivAt_iff_tendsto_slope.mp step_has_slope).abs
  have quotient_is_small := quotient_tends.eventually (eventually_lt_nhds slope_is_small)
  filter_upwards [quotient_is_small, self_mem_nhdsWithin] with weight small differs
  have gap_is_positive : 0 < |weight - target| := abs_pos.mpr (sub_ne_zero.mpr differs)
  rw [slope_def_field, step_keeps_the_target, abs_div, div_lt_one gap_is_positive] at small
  exact small

/-- The slope, at the target, of one gradient step on half the squared error of any output with a
derivative is one minus the rate times the square of that derivative. -/
theorem the_slope_of_a_gradient_step_at_an_exact_fit_is_one_minus_rate_times_curvature
    {output output_slope : ℝ → ℝ} {target rate second : ℝ}
    (output_has_slope : ∀ weight, HasDerivAt output (output_slope weight) weight)
    (slope_has_slope : HasDerivAt output_slope second target) :
    let step := fun weight => weight - rate * (output_slope weight * (output weight - output target))
    HasDerivAt step (1 - rate * output_slope target ^ 2) target := by
  intro step
  have product := slope_has_slope.mul ((output_has_slope target).sub_const (output target))
  have whole := (hasDerivAt_id target).sub (product.const_mul rate)
  refine whole.congr_deriv ?_
  simp only [sub_self, mul_zero, zero_add]
  ring

/-- The largest learning rate of one recurrent weight is two over the square of the number of steps
times the target weight to the power one less: above it gradient descent leaves the target, below
it gradient descent closes in. -/
theorem a_recurrent_weight_is_stable_below_two_over_the_squared_slope_of_its_power_and_unstable_above
    (step_count : ℕ) (target_weight rate : ℝ)
    (rate_is_positive : 0 < rate)
    (slope_of_the_power_is_not_zero : (step_count : ℝ) * target_weight ^ (step_count - 1) ≠ 0) :
    let curvature := ((step_count : ℝ) * target_weight ^ (step_count - 1)) ^ 2
    let step := fun weight : ℝ =>
      weight - rate * (((step_count : ℝ) * weight ^ (step_count - 1))
        * (weight ^ step_count - target_weight ^ step_count))
    (2 < rate * curvature →
      ∀ᶠ weight in 𝓝[≠] target_weight, |weight - target_weight| < |step weight - target_weight|) ∧
    (rate * curvature < 2 →
      ∀ᶠ weight in 𝓝[≠] target_weight, |step weight - target_weight| < |weight - target_weight|) := by
  intro curvature step
  have step_keeps_the_target : step target_weight = target_weight := by
    simp [step]
  have slope_has_slope : DifferentiableAt ℝ
      (fun weight : ℝ => (step_count : ℝ) * weight ^ (step_count - 1)) target_weight := by
    fun_prop
  have step_has_slope : HasDerivAt step (1 - rate * curvature) target_weight :=
    the_slope_of_a_gradient_step_at_an_exact_fit_is_one_minus_rate_times_curvature
      (output := fun weight => weight ^ step_count)
      (fun weight => hasDerivAt_pow step_count weight) slope_has_slope.hasDerivAt
  have curvature_is_positive : 0 < curvature := by
    have := slope_of_the_power_is_not_zero
    positivity
  constructor
  · intro rate_is_large
    refine a_step_with_slope_above_one_in_size_moves_nearby_weights_away
      step_keeps_the_target step_has_slope ?_
    rw [lt_abs]
    right
    linarith
  · intro rate_is_small
    refine a_step_with_slope_below_one_in_size_moves_nearby_weights_closer
      step_keeps_the_target step_has_slope ?_
    have product_is_positive := mul_pos rate_is_positive curvature_is_positive
    rw [abs_lt]
    constructor <;> linarith

/-- The number of steps times a gate to that power times one minus the gate is at most one. -/
theorem step_count_times_gate_power_times_one_minus_gate_is_at_most_one
    (step_count : ℕ) (gate : ℝ) (gate_is_not_negative : 0 ≤ gate) (gate_is_at_most_one : gate ≤ 1) :
    (step_count : ℝ) * gate ^ step_count * (1 - gate) ≤ 1 := by
  have each_power_is_larger : (step_count : ℝ) * gate ^ step_count
      ≤ ∑ index ∈ Finset.range step_count, gate ^ index := by
    have := Finset.sum_le_sum (s := Finset.range step_count)
      (f := fun _ => gate ^ step_count) (g := fun index => gate ^ index)
      (fun index inside => pow_le_pow_of_le_one gate_is_not_negative gate_is_at_most_one
        (Finset.mem_range.mp inside).le)
    simpa using this
  have telescoped := geom_sum_mul_neg gate step_count
  have power_is_not_negative := pow_nonneg gate_is_not_negative step_count
  have scaled := mul_le_mul_of_nonneg_right each_power_is_larger (sub_nonneg.mpr gate_is_at_most_one)
  rw [telescoped] at scaled
  linarith

/-- The bias of a forget gate can be trained at any learning rate below two, whatever the number of
steps and whatever the gate to be learned. -/
theorem the_bias_of_a_forget_gate_is_stable_at_every_rate_below_two_whatever_the_number_of_steps
    (step_count : ℕ) (step_count_is_positive : 0 < step_count)
    (target_bias rate : ℝ) (rate_is_positive : 0 < rate) (rate_is_below_two : rate < 2) :
    let gate := fun bias : ℝ => Real.sigmoid bias
    let output := fun bias : ℝ => gate bias ^ step_count
    let output_slope := fun bias : ℝ =>
      (step_count : ℝ) * gate bias ^ (step_count - 1) * (gate bias * (1 - gate bias))
    let step := fun bias : ℝ => bias - rate * (output_slope bias * (output bias - output target_bias))
    ∀ᶠ bias in 𝓝[≠] target_bias, |step bias - target_bias| < |bias - target_bias| := by
  intro gate output output_slope step
  have gate_has_slope : ∀ bias, HasDerivAt gate (gate bias * (1 - gate bias)) bias :=
    fun bias => Real.hasDerivAt_sigmoid bias
  have output_has_slope : ∀ bias, HasDerivAt output (output_slope bias) bias :=
    fun bias => (gate_has_slope bias).pow step_count
  have gate_is_differentiable : DifferentiableAt ℝ gate target_bias :=
    (gate_has_slope target_bias).differentiableAt
  have slope_is_differentiable : DifferentiableAt ℝ output_slope target_bias := by
    simp only [output_slope]
    fun_prop
  have step_has_slope : HasDerivAt step (1 - rate * output_slope target_bias ^ 2) target_bias :=
    the_slope_of_a_gradient_step_at_an_exact_fit_is_one_minus_rate_times_curvature
      output_has_slope slope_is_differentiable.hasDerivAt
  have gate_is_positive : 0 < gate target_bias := Real.sigmoid_pos target_bias
  have gate_is_below_one : gate target_bias < 1 := Real.sigmoid_lt_one target_bias
  have one_minus_is_positive : 0 < 1 - gate target_bias := sub_pos.mpr gate_is_below_one
  have count_is_positive : (0 : ℝ) < step_count := by exact_mod_cast step_count_is_positive
  have slope_is_positive : 0 < output_slope target_bias := by
    simp only [output_slope]
    positivity
  have slope_as_the_bounded_product : output_slope target_bias
      = (step_count : ℝ) * gate target_bias ^ step_count * (1 - gate target_bias) := by
    have one_power_more : gate target_bias ^ (step_count - 1) * gate target_bias
        = gate target_bias ^ step_count := pow_sub_one_mul step_count_is_positive.ne' _
    simp only [output_slope]
    rw [← one_power_more]
    ring
  have slope_is_at_most_one : output_slope target_bias ≤ 1 := by
    rw [slope_as_the_bounded_product]
    exact step_count_times_gate_power_times_one_minus_gate_is_at_most_one step_count
      (gate target_bias) gate_is_positive.le gate_is_below_one.le
  refine a_step_with_slope_below_one_in_size_moves_nearby_weights_closer
    (by simp [step]) step_has_slope ?_
  have square_is_at_most_one : output_slope target_bias ^ 2 ≤ 1 :=
    pow_le_one₀ slope_is_positive.le slope_is_at_most_one
  have square_is_positive : 0 < output_slope target_bias ^ 2 := pow_pos slope_is_positive 2
  have product_is_positive := mul_pos rate_is_positive square_is_positive
  have product_is_below_two : rate * output_slope target_bias ^ 2 < 2 :=
    lt_of_le_of_lt (mul_le_of_le_one_right rate_is_positive.le square_is_at_most_one) rate_is_below_two
  rw [abs_lt]
  constructor <;> linarith

end RecurrentRate
