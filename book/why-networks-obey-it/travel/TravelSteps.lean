/-
Three things about travel: a stronger kernel gives a strictly shorter trip, the
number of gradient steps lies between two numbers made from the strengths, and
some move attains the bound on the change of slope.

The plain English of the proofs.

* **Strictly shorter.** With tight features of strength `strength` the travel is
  the error divided by `√strength` (`ExchangeRate.lean`). Two models with the
  same error and strengths `smaller < larger` therefore have travels in the
  other order, strictly, unless the error is zero.
* **The steps.** One step of gradient descent sends the error `r` to
  `r - rate * K r`. With `rate * ‖A‖² ≤ 1` that shrinks it at most by the
  factor `1 - rate * ‖A‖²` and at least by the factor `1 - rate * floor`, where
  `floor` is the smallest strength and `‖A‖²` the largest. So after `t` steps
  the error lies between the two powers times its start. Taking logarithms:
  `log (‖start error‖ / tolerance)` steps divided by `rate * floor` are enough,
  and fewer than it divided by `-log (1 - rate * ‖A‖²)` are not.
* **Some move attains the slope bound.** Move the weights along the difference
  of the two feature vectors. The inner product of the move with that difference
  is then the product of their lengths, which is the equality case of
  Cauchy-Schwarz. Along the derivative of the features the slope of the answer
  changes by exactly the length of the move times the length of the derivative.
-/
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.InnerProductSpace.Calculus
import «connection-to-similarity-and-counting».«same-kernel-early-access».EveryStep

namespace SquigglyLine

open ContinuousLinearMap

variable {Weights OtherWeights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup OtherWeights] [InnerProductSpace ℝ OtherWeights]
  [CompleteSpace OtherWeights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- **With tight features, a stronger kernel gives a strictly shorter trip.**
Two models with the same error at the start and tight features of strengths
`strength < larger_strength`. -/
theorem with_tight_features_a_stronger_kernel_gives_a_strictly_shorter_trip
    {predict : Weights →L[ℝ] Outputs}
    {larger_predict : OtherWeights →L[ℝ] Outputs}
    {strength larger_strength : ℝ}
    (strength_pos : 0 < strength)
    (the_kernel_grows : strength < larger_strength)
    (features_are_tight : HAS_TIGHT_FEATURES predict strength)
    (larger_features_are_tight : HAS_TIGHT_FEATURES larger_predict larger_strength)
    (labels : Outputs)
    {weights : Weights}
    {larger_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (larger_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            larger_weights)
    (there_is_an_error :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights ≠ 0) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let larger_linear_predict : LinearPredictor OtherWeights Outputs :=
      larger_predict
    GET_TRAVEL larger_linear_predict labels larger_weights
      < GET_TRAVEL linear_predict labels weights := by
  intro linear_predict larger_linear_predict
  have larger_pos : 0 < larger_strength := strength_pos.trans the_kernel_grows
  have small_travel :=
    features_are_tight.travel_equals_residual_over_root_of_squared_length
      strength_pos labels weights
  have large_travel :=
    larger_features_are_tight.travel_equals_residual_over_root_of_squared_length
      larger_pos labels larger_weights
  change GET_TRAVEL linear_predict labels weights = _ at small_travel
  change GET_TRAVEL larger_linear_predict labels larger_weights = _ at large_travel
  rw [small_travel, large_travel, ← same_start_residual]
  exact div_lt_div_of_pos_left (norm_pos_iff.mpr there_is_an_error)
    (Real.sqrt_pos.mpr strength_pos)
    (Real.sqrt_lt_sqrt strength_pos.le the_kernel_grows)

/-- **The error after any number of steps lies between two powers.** With
`rate * ‖predict‖² ≤ 1` and a floor `floor` of the kernel. -/
theorem the_error_after_any_number_of_steps_lies_between_two_powers
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    {floor learning_rate : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (at_most_half_the_edge : learning_rate * ‖predict‖ ^ 2 ≤ 1)
    (floor_is_under_the_edge : learning_rate * floor ≤ 1)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ ‖adjoint predict vector‖ ^ 2)
    (weights : Weights)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let start_error := GET_RESIDUAL linear_predict labels weights
    let error := GET_RESIDUAL linear_predict labels
      ((TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights)
    (1 - learning_rate * ‖predict‖ ^ 2) ^ step_count * ‖start_error‖ ≤ ‖error‖
      ∧ ‖error‖ ≤ (1 - learning_rate * floor) ^ step_count * ‖start_error‖ := by
  intro linear_predict start_error error
  have kernel_is_short : ∀ vector : Outputs,
      ‖predict (adjoint predict vector)‖ ≤ ‖predict‖ ^ 2 * ‖vector‖ := by
    intro vector
    have pulled := (adjoint predict).le_opNorm vector
    rw [LinearIsometryEquiv.norm_map] at pulled
    calc ‖predict (adjoint predict vector)‖
        ≤ ‖predict‖ * ‖adjoint predict vector‖ := predict.le_opNorm _
      _ ≤ ‖predict‖ * (‖predict‖ * ‖vector‖) :=
          mul_le_mul_of_nonneg_left pulled (norm_nonneg _)
      _ = ‖predict‖ ^ 2 * ‖vector‖ := by ring
  have one_step_up : ∀ vector : Outputs,
      (1 - learning_rate * ‖predict‖ ^ 2) * ‖vector‖
        ≤ ‖vector - learning_rate • predict (adjoint predict vector)‖ := by
    intro vector
    have triangle := norm_sub_norm_le vector
      (learning_rate • predict (adjoint predict vector))
    rw [norm_smul, Real.norm_of_nonneg learning_rate_nonneg] at triangle
    have := mul_le_mul_of_nonneg_left (kernel_is_short vector) learning_rate_nonneg
    nlinarith
  have lower_factor_nonneg : 0 ≤ 1 - learning_rate * ‖predict‖ ^ 2 := by linarith
  have upper_factor_nonneg : 0 ≤ 1 - learning_rate * floor := by linarith
  simp only [start_error, error, linear_predict]
  induction step_count with
  | zero => simp
  | succ previous earlier =>
    rw [Function.iterate_succ_apply']
    have one_step := gradient_step_changes_residual_by_the_kernel predict labels
      learning_rate ((TAKE_GRADIENT_STEP predict labels learning_rate)^[previous] weights)
    simp only at one_step
    rw [one_step, pow_succ' (1 - learning_rate * ‖predict‖ ^ 2),
      pow_succ' (1 - learning_rate * floor), mul_assoc, mul_assoc]
    constructor
    · exact (mul_le_mul_of_nonneg_left earlier.1 lower_factor_nonneg).trans
        (one_step_up _)
    · exact (at_most_half_the_edge_a_step_shrinks_the_error_by_the_rate_times_the_floor
        predict learning_rate_nonneg at_most_half_the_edge kernel_above_floor _).trans
        (mul_le_mul_of_nonneg_left earlier.2 upper_factor_nonneg)

/-- **The number of steps to a tolerance is bounded on both sides.** Enough:
`log (start / tolerance) ≤ steps * rate * floor`. Needed: if the error is
within the tolerance after `steps` steps then
`log (start / tolerance) ≤ steps * (-log (1 - rate * ‖predict‖²))`. -/
theorem the_number_of_steps_to_a_tolerance_is_bounded_above_and_below_by_the_strengths
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    {floor learning_rate tolerance : ℝ}
    (learning_rate_nonneg : 0 ≤ learning_rate)
    (below_half_the_edge : learning_rate * ‖predict‖ ^ 2 < 1)
    (floor_is_under_the_edge : learning_rate * floor ≤ 1)
    (kernel_above_floor : ∀ vector,
      floor * ‖vector‖ ^ 2 ≤ ‖adjoint predict vector‖ ^ 2)
    (tolerance_pos : 0 < tolerance)
    (weights : Weights)
    (there_is_an_error :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights ≠ 0)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let start_error := GET_RESIDUAL linear_predict labels weights
    let error := GET_RESIDUAL linear_predict labels
      ((TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights)
    let needed := Real.log (‖start_error‖ / tolerance)
    (needed ≤ step_count * (learning_rate * floor) → ‖error‖ ≤ tolerance)
      ∧ (‖error‖ ≤ tolerance →
          needed ≤ step_count * -Real.log (1 - learning_rate * ‖predict‖ ^ 2)) := by
  intro linear_predict start_error error needed
  have between := the_error_after_any_number_of_steps_lies_between_two_powers
    predict labels learning_rate_nonneg below_half_the_edge.le floor_is_under_the_edge
    kernel_above_floor weights step_count
  change (1 - learning_rate * ‖predict‖ ^ 2) ^ step_count * ‖start_error‖ ≤ ‖error‖
    ∧ ‖error‖ ≤ (1 - learning_rate * floor) ^ step_count * ‖start_error‖ at between
  have start_pos : 0 < ‖start_error‖ := norm_pos_iff.mpr there_is_an_error
  have lower_factor_pos : 0 < 1 - learning_rate * ‖predict‖ ^ 2 := by linarith
  constructor
  · intro enough_steps
    have upper_factor_nonneg : 0 ≤ 1 - learning_rate * floor := by linarith
    have under_the_exponential :
        1 - learning_rate * floor ≤ Real.exp (-(learning_rate * floor)) := by
      linarith [Real.add_one_le_exp (-(learning_rate * floor))]
    have power_bound :
        (1 - learning_rate * floor) ^ step_count
          ≤ Real.exp (-(step_count * (learning_rate * floor))) := by
      refine (pow_le_pow_left₀ upper_factor_nonneg under_the_exponential _).trans_eq ?_
      rw [← Real.exp_nat_mul, mul_neg]
    have the_exponential_is_small :
        Real.exp (-(step_count * (learning_rate * floor)))
          ≤ tolerance / ‖start_error‖ := by
      rw [← Real.exp_log (div_pos tolerance_pos start_pos), Real.exp_le_exp,
        Real.log_div tolerance_pos.ne' start_pos.ne']
      simp only [needed] at enough_steps
      rw [Real.log_div start_pos.ne' tolerance_pos.ne'] at enough_steps
      linarith
    calc ‖error‖ ≤ (1 - learning_rate * floor) ^ step_count * ‖start_error‖ := between.2
      _ ≤ tolerance / ‖start_error‖ * ‖start_error‖ :=
          mul_le_mul_of_nonneg_right (power_bound.trans the_exponential_is_small)
            start_pos.le
      _ = tolerance := div_mul_cancel₀ _ start_pos.ne'
  · intro reached
    have power_pos : 0 < (1 - learning_rate * ‖predict‖ ^ 2) ^ step_count :=
      pow_pos lower_factor_pos _
    have logs := Real.log_le_log (mul_pos power_pos start_pos)
      (between.1.trans reached)
    rw [Real.log_mul power_pos.ne' start_pos.ne', Real.log_pow] at logs
    simp only [needed]
    rw [Real.log_div start_pos.ne' tolerance_pos.ne']
    linarith

/-- **Some move attains the slope bound.** For any two inputs whose features
differ and any length of travel, some weights that far from the start change the
difference of the two answers by exactly the travel times the distance between
the two feature vectors. -/
theorem some_move_changes_the_answer_difference_by_the_travel_times_the_feature_gap
    {Inputs FeatureSpace : Type*}
    [NormedAddCommGroup FeatureSpace] [InnerProductSpace ℝ FeatureSpace]
    (features : Inputs → FeatureSpace)
    (start_weights : FeatureSpace)
    (input other_input : Inputs)
    (the_features_differ : features input ≠ features other_input)
    {travel : ℝ}
    (travel_nonneg : 0 ≤ travel) :
    let get_answer := fun (weights : FeatureSpace) (an_input : Inputs) =>
      inner ℝ weights (features an_input)
    let feature_gap := features input - features other_input
    let end_weights := start_weights + (travel / ‖feature_gap‖) • feature_gap
    let change_after := get_answer end_weights input - get_answer end_weights other_input
    let change_before :=
      get_answer start_weights input - get_answer start_weights other_input
    ‖end_weights - start_weights‖ = travel
      ∧ change_after - change_before = travel * ‖feature_gap‖ := by
  intro get_answer feature_gap end_weights change_after change_before
  have gap_pos : 0 < ‖feature_gap‖ := norm_pos_iff.mpr (sub_ne_zero.mpr the_features_differ)
  constructor
  · simp only [end_weights, add_sub_cancel_left]
    rw [norm_smul, Real.norm_of_nonneg (div_nonneg travel_nonneg gap_pos.le),
      div_mul_cancel₀ _ gap_pos.ne']
  · have the_difference :
        change_after - change_before
          = inner ℝ (end_weights - start_weights) feature_gap := by
      simp only [change_after, change_before, get_answer, feature_gap, inner_sub_left,
        inner_sub_right]
      ring
    rw [the_difference]
    simp only [end_weights, add_sub_cancel_left]
    rw [real_inner_smul_left, real_inner_self_eq_norm_sq]
    field_simp

/-- **Along the derivative of the features the slope changes by the travel times
the slope of the features.** One input number. -/
theorem some_move_changes_the_slope_by_the_travel_times_the_slope_of_the_features
    {FeatureSpace : Type*}
    [NormedAddCommGroup FeatureSpace] [InnerProductSpace ℝ FeatureSpace]
    (features : ℝ → FeatureSpace)
    (start_weights : FeatureSpace)
    {input : ℝ}
    {feature_derivative : FeatureSpace}
    (the_features_have_a_derivative : HasDerivAt features feature_derivative input)
    (the_derivative_is_not_zero : feature_derivative ≠ 0)
    {travel : ℝ}
    (travel_nonneg : 0 ≤ travel) :
    let end_weights :=
      start_weights + (travel / ‖feature_derivative‖) • feature_derivative
    let change := fun an_input =>
      inner ℝ end_weights (features an_input)
        - inner ℝ start_weights (features an_input)
    ‖end_weights - start_weights‖ = travel
      ∧ HasDerivAt change (travel * ‖feature_derivative‖) input := by
  intro end_weights change
  have length_pos : 0 < ‖feature_derivative‖ := norm_pos_iff.mpr the_derivative_is_not_zero
  have the_move :
      end_weights - start_weights
        = (travel / ‖feature_derivative‖) • feature_derivative := by
    simp only [end_weights, add_sub_cancel_left]
  constructor
  · rw [the_move, norm_smul, Real.norm_of_nonneg (div_nonneg travel_nonneg length_pos.le),
      div_mul_cancel₀ _ length_pos.ne']
  · have change_is : change = fun an_input =>
        inner ℝ (end_weights - start_weights) (features an_input) := by
      funext an_input
      simp only [change, inner_sub_left]
    rw [change_is]
    have derivative :=
      (hasDerivAt_const input (end_weights - start_weights)).inner ℝ
        the_features_have_a_derivative
    refine derivative.congr_deriv ?_
    rw [inner_zero_left, add_zero, the_move, real_inner_smul_left,
      real_inner_self_eq_norm_sq]
    field_simp

end SquigglyLine
