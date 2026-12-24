/-
Parameter distance is loss, at an exchange rate.

Say the features are tight with constant `squared_length` when
`predict (adjoint predict vector) = squared_length • vector`: seen from the
data side they are orthogonal, each with squared length `squared_length`. A
Fourier series with `m` terms on `n` well-spread points is nearly tight with
`squared_length = m + 1`.

Then the distance in parameter space from any start to the nearest fit is
exactly the size of the residual divided by `√squared_length`:

    travel = ‖residual‖ / √squared_length

So the loss and the parameter distance are one quantity in two units, and
adding parameters changes only the rate between them. With
`squared_length = 1`, which is `n` orthonormal features for `n` points, the
two are equal.

* `HAS_TIGHT_FEATURES`        the features are orthogonal on the data side,
                              each with squared length `squared_length`;
* `pulling_back_scales_the_squared_length`           the adjoint scales squared lengths by
                              `squared_length`;
* `outputs_change_at_most_root_of_squared_length_times_step`            a step changes the outputs by at most
                              `√squared_length` times its length;
* `travel_equals_residual_over_root_of_squared_length`                 the exchange rate: travel is the residual size
                              over `√squared_length`;
* `travel_equals_residual_for_orthonormal_features`   with `squared_length = 1` the two are equal.
-/
import Mathlib.Analysis.InnerProductSpace.Adjoint
import «connection-to-the-wind-tunnel».«wind-tunnel-and-polarizers».LinearModel

namespace SquigglyLine

open ContinuousLinearMap

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]
  {predict : Weights →L[ℝ] Outputs} {squared_length : ℝ}

/-- The features are orthogonal on the data side, each with squared length
`squared_length`. -/
def HAS_TIGHT_FEATURES
    (predict : Weights →L[ℝ] Outputs)
    (squared_length : ℝ) : Prop :=
  ∀ vector, predict (adjoint predict vector) = squared_length • vector

namespace HAS_TIGHT_FEATURES

/-- Pulling a vector back to weight space scales its squared length by
`squared_length`. -/
theorem pulling_back_scales_the_squared_length
    (features_are_tight : HAS_TIGHT_FEATURES predict squared_length)
    (vector : Outputs) :
    let pullback_size := ‖adjoint predict vector‖ ^ 2
    let scaled_size   := squared_length * ‖vector‖ ^ 2
    pullback_size = scaled_size := by
  unfold_named_pieces
  rw [← real_inner_self_eq_norm_sq, adjoint_inner_left,
    features_are_tight vector, real_inner_smul_right,
    real_inner_self_eq_norm_sq]

/-- A move of size `‖step‖` in parameter space changes the outputs by at most
`√squared_length ‖step‖`. -/
theorem outputs_change_at_most_root_of_squared_length_times_step
    (features_are_tight : HAS_TIGHT_FEATURES predict squared_length)
    (squared_length_pos : 0 < squared_length)
    (step : Weights) :
    let output_change := ‖predict step‖ ^ 2
    let step_bound    := squared_length * ‖step‖ ^ 2
    output_change ≤ step_bound := by
  unfold_named_pieces
  have output_le_pullback :
      ‖predict step‖ ^ 2 ≤ ‖adjoint predict (predict step)‖ * ‖step‖ := by
    rw [← real_inner_self_eq_norm_sq, ← adjoint_inner_left]
    exact real_inner_le_norm _ _
  have pullback_sq : ‖adjoint predict (predict step)‖ ^ 2
      = squared_length * ‖predict step‖ ^ 2 :=
    features_are_tight.pulling_back_scales_the_squared_length _
  rcases eq_or_lt_of_le (sq_nonneg ‖predict step‖) with zero | positive
  · rw [← zero]
    positivity
  · -- Square both sides of `output_le_pullback`, then cancel one factor.
    have squared_bound : ‖predict step‖ ^ 2 * ‖predict step‖ ^ 2
        ≤ ‖predict step‖ ^ 2 * (squared_length * ‖step‖ ^ 2) :=
      calc ‖predict step‖ ^ 2 * ‖predict step‖ ^ 2
          = (‖predict step‖ ^ 2) ^ 2 := (sq _).symm
        _ ≤ (‖adjoint predict (predict step)‖ * ‖step‖) ^ 2 :=
          pow_le_pow_left₀ (sq_nonneg _) output_le_pullback 2
        _ = ‖predict step‖ ^ 2 * (squared_length * ‖step‖ ^ 2) := by
          rw [mul_pow, pullback_sq]
          ring
    exact le_of_mul_le_mul_left squared_bound positive

/-- **The exchange rate.** With tight features, the distance in parameter
space from the start to the nearest fit is the size of the residual divided by
`√squared_length`. -/
theorem travel_equals_residual_over_root_of_squared_length
    (features_are_tight : HAS_TIGHT_FEATURES predict squared_length)
    (squared_length_pos : 0 < squared_length)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    let exchange_rate := √squared_length  -- parameter distance per unit of residual, inverted
    travel = residual_size / exchange_rate := by
  unfold_named_pieces
  set residual := GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
    start_weights with residual_def
  have root_pos : 0 < √squared_length := Real.sqrt_pos.mpr squared_length_pos
  rw [GET_TRAVEL]
  refine IsLeast.csInf_eq ⟨?_, ?_⟩
  · -- Move from the start along the features by the amount that cancels the
    -- residual. This reaches a fit.
    refine ⟨start_weights + squared_length⁻¹ • adjoint predict residual,
      ?_, ?_⟩
    · simp only [ContinuousLinearMap.coe_coe, map_add, map_smul,
        features_are_tight residual, smul_smul,
        inv_mul_cancel₀ squared_length_pos.ne', one_smul]
      simp [residual_def, GET_RESIDUAL]
    · have pullback_size :
          ‖adjoint predict residual‖ = √squared_length * ‖residual‖ := by
        rw [← Real.sqrt_sq (norm_nonneg (adjoint predict residual)),
          features_are_tight.pulling_back_scales_the_squared_length residual,
          Real.sqrt_mul squared_length_pos.le,
          Real.sqrt_sq (norm_nonneg residual)]
      rw [add_sub_cancel_left, norm_smul,
        Real.norm_of_nonneg (inv_nonneg.mpr squared_length_pos.le),
        pullback_size, eq_div_iff root_pos.ne',
        show squared_length⁻¹ * (√squared_length * ‖residual‖)
            * √squared_length
          = squared_length⁻¹ * (√squared_length * √squared_length)
            * ‖residual‖ by ring,
        Real.mul_self_sqrt squared_length_pos.le,
        inv_mul_cancel₀ squared_length_pos.ne', one_mul]
  · -- Every fit is at least this far: it must cancel the same residual.
    rintro distance ⟨weights, weights_fit, rfl⟩
    have step_gives_residual :
        predict (weights - start_weights) = residual := by
      have predict_weights : predict weights = labels := weights_fit
      simp [residual_def, GET_RESIDUAL, map_sub, predict_weights]
    have step_bound : ‖predict (weights - start_weights)‖ ^ 2
        ≤ squared_length * ‖weights - start_weights‖ ^ 2 :=
      features_are_tight.outputs_change_at_most_root_of_squared_length_times_step squared_length_pos
        (weights - start_weights)
    rw [step_gives_residual] at step_bound
    rw [div_le_iff₀ root_pos]
    calc ‖residual‖
        = √(‖residual‖ ^ 2) := (Real.sqrt_sq (norm_nonneg residual)).symm
      _ ≤ √(squared_length * ‖weights - start_weights‖ ^ 2) :=
        Real.sqrt_le_sqrt step_bound
      _ = ‖weights - start_weights‖ * √squared_length := by
          rw [Real.sqrt_mul squared_length_pos.le,
            Real.sqrt_sq (norm_nonneg _), mul_comm]

/-- **Parameter space is data space.** With orthonormal features, the distance
to the nearest fit is exactly the size of the residual. -/
theorem travel_equals_residual_for_orthonormal_features
    (features_are_orthonormal : HAS_TIGHT_FEATURES predict 1)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    travel = residual_size := by
  unfold_named_pieces
  simpa using
      features_are_orthonormal.travel_equals_residual_over_root_of_squared_length one_pos labels start_weights

end HAS_TIGHT_FEATURES

/-! ### Travel and the slope of the model

In plain English. A model that is linear in its weights answers
`inner weights (features input)`. Training moves the weights by the travel. The
answer at one input minus the answer at another changes by
`inner (weights moved) (features of one - features of the other)`, which is at
most the travel times the distance between the two feature vectors
(Cauchy-Schwarz). If the features change by at most `feature_slope` times the
distance between inputs, training changes the slope of the model by at most
`travel * feature_slope`. A model that starts at zero has a slope of at most
that after training. -/

/-- **Training changes the slope of a model by at most the travel times the
slope of its features.** -/
theorem training_changes_the_slope_by_at_most_the_travel_times_the_slope_of_the_features
    {Inputs FeatureSpace : Type*} [PseudoMetricSpace Inputs]
    [NormedAddCommGroup FeatureSpace] [InnerProductSpace ℝ FeatureSpace]
    {features : Inputs → FeatureSpace} {feature_slope : NNReal}
    (the_features_have_bounded_slope : LipschitzWith feature_slope features)
    (start_weights end_weights : FeatureSpace)
    (input other_input : Inputs) :
    let get_answer := fun (weights : FeatureSpace) (an_input : Inputs) =>
      inner ℝ weights (features an_input)
    let travel := ‖end_weights - start_weights‖
    let change_after := get_answer end_weights input - get_answer end_weights other_input
    let change_before :=
      get_answer start_weights input - get_answer start_weights other_input
    |change_after - change_before|
      ≤ travel * (feature_slope * dist input other_input) := by
  intro get_answer travel change_after change_before
  have the_difference :
      change_after - change_before
        = inner ℝ (end_weights - start_weights) (features input -
            features other_input) := by
    simp only [change_after, change_before, get_answer, inner_sub_left,
        inner_sub_right]
    ring
  rw [the_difference]
  calc |inner ℝ (end_weights - start_weights) (features input -
      features other_input)|
      ≤ ‖end_weights - start_weights‖ *
          ‖features input - features other_input‖ :=
        abs_real_inner_le_norm _ _
    _ ≤ travel * (feature_slope * dist input other_input) := by
        refine mul_le_mul_of_nonneg_left ?_ (norm_nonneg _)
        rw [← dist_eq_norm]
        exact the_features_have_bounded_slope.dist_le_mul input other_input

end SquigglyLine
