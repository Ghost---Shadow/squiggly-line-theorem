/-
# How far the weights move

**Along the way, never farther than the travel.** Let the model be linear and let
a fit exist. Write the error in the weights as `weights - fit` and split it along
the eigenvectors of `predict† predict`. A step of gradient descent multiplies the
part along an eigenvector with eigenvalue `μ` by `1 - learning_rate × μ`, and
`μ` is at most `‖predict‖²`. With `learning_rate × ‖predict‖² ≤ 1` that factor
lies between zero and one, so after any number of steps the part moved is a share
between zero and one of the part to be moved. So the weights are never farther
from the start than the fit is. This holds for every fit, hence for the nearest
one, whose distance is the travel. No step need have arrived.

**One new input.** For one input with features `φ`, gradient descent moves the
weights along `φ` only. After `t` steps the move is
`(1 - (1 - learning_rate × |φ|²) ^ t) × (error / |φ|²) × φ`, and with
`0 < learning_rate × |φ|² < 2` it tends to `(error / |φ|²) × φ`.

Definitions: `TAKE_STEP_ON_ONE_INPUT`.
-/
import «connection-to-generalisation-and-robustness».«pruning-and-forgetting».Forgetting
import Mathlib.Analysis.InnerProductSpace.Spectrum

namespace SquigglyLine

namespace WeightMoves

open ContinuousLinearMap Filter
open scoped Topology

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [FiniteDimensional ℝ Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- **The directions of a linear model.** `Weights` has an orthonormal basis of
eigenvectors of `predict† predict`, with strengths between zero and
`‖predict‖²`. -/
theorem a_linear_model_has_orthonormal_directions_of_strength_at_most_its_squared_size
    (predict : Weights →L[ℝ] Outputs) :
    ∃ (direction : OrthonormalBasis (Fin (Module.finrank ℝ Weights)) ℝ Weights)
      (strength : Fin (Module.finrank ℝ Weights) → ℝ),
      ∀ i, (adjoint predict) (predict (direction i)) = strength i • direction i
        ∧ 0 ≤ strength i ∧ strength i ≤ ‖predict‖ ^ 2 := by
  let gram : Weights →ₗ[ℝ] Weights := ((adjoint predict).comp predict).toLinearMap
  have gram_is_symmetric : gram.IsSymmetric := by
    intro a b
    show inner ℝ ((adjoint predict) (predict a)) b
      = inner ℝ a ((adjoint predict) (predict b))
    rw [adjoint_inner_left, adjoint_inner_right]
  refine ⟨gram_is_symmetric.eigenvectorBasis rfl, gram_is_symmetric.eigenvalues rfl,
    fun i => ?_⟩
  set b := gram_is_symmetric.eigenvectorBasis rfl i with b_def
  set μ := gram_is_symmetric.eigenvalues rfl i with μ_def
  have eigen : (adjoint predict) (predict b) = μ • b :=
    gram_is_symmetric.apply_eigenvectorBasis rfl i
  have unit_length : ‖b‖ = 1 :=
    (gram_is_symmetric.eigenvectorBasis rfl).orthonormal.1 i
  have strength_is_squared_answer : μ = ‖predict b‖ ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, ← adjoint_inner_right, eigen,
      real_inner_smul_right, real_inner_self_eq_norm_sq, unit_length]
    ring
  refine ⟨eigen, strength_is_squared_answer ▸ sq_nonneg _, ?_⟩
  rw [strength_is_squared_answer]
  have bound := predict.le_opNorm b
  rw [unit_length, mul_one] at bound
  exact pow_le_pow_left₀ (norm_nonneg _) bound 2

/-- **Each direction runs on its own.** If an error in the weights obeys
`error' = error - learning_rate (predict† predict error + decay × error)`, its
part along an eigenvector of strength `μ` is multiplied by
`1 - learning_rate × (μ + decay)` at every step. -/
theorem the_part_of_the_error_along_a_direction_shrinks_by_its_own_factor
    (predict : Weights →L[ℝ] Outputs) (learning_rate decay μ : ℝ)
    {direction : Weights}
    (is_a_direction : (adjoint predict) (predict direction) = μ • direction)
    (error : ℕ → Weights)
    (each_step : ∀ t, error (t + 1)
      = error t - learning_rate
          • ((adjoint predict) (predict (error t)) + decay • error t))
    (t : ℕ) :
    inner ℝ direction (error t)
      = (1 - learning_rate * (μ + decay)) ^ t * inner ℝ direction (error 0) := by
  induction t with
  | zero => simp
  | succ t so_far =>
      have moved_across :
          inner ℝ direction ((adjoint predict) (predict (error t)))
            = μ * inner ℝ direction (error t) := by
        rw [adjoint_inner_right, ← adjoint_inner_left, is_a_direction,
          real_inner_smul_left]
      rw [each_step, inner_sub_right, real_inner_smul_right, inner_add_right,
        real_inner_smul_right, moved_across, so_far, pow_succ]
      ring

variable [CompleteSpace Weights]

/-- **The weights are never farther from the start than any fit is**, after any
number of steps of gradient descent with
`learning_rate × ‖predict‖² ≤ 1`. -/
theorem gradient_descent_is_never_farther_from_the_start_than_any_fit_is
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (learning_rate : ℝ) (learning_rate_is_not_negative : 0 ≤ learning_rate)
    (step_is_small : learning_rate * ‖predict‖ ^ 2 ≤ 1)
    (start_weights fit : Weights) (it_fits : predict fit = labels)
    (step_count : ℕ) :
    let trained :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] start_weights
    ‖trained - start_weights‖ ≤ ‖fit - start_weights‖ := by
  unfold_named_pieces
  obtain ⟨direction, strength, directions⟩ :=
    a_linear_model_has_orthonormal_directions_of_strength_at_most_its_squared_size
      predict
  set run := fun t =>
    (TAKE_GRADIENT_STEP predict labels learning_rate)^[t] start_weights with run_def
  set error := fun t => run t - fit with error_def
  have each_step : ∀ t, error (t + 1)
      = error t - learning_rate
          • ((adjoint predict) (predict (error t)) + (0 : ℝ) • error t) := by
    intro t
    have next : run (t + 1) = TAKE_GRADIENT_STEP predict labels learning_rate (run t) := by
      simp only [run_def, Function.iterate_succ_apply']
    have residual : labels - predict (run t) = -predict (error t) := by
      simp only [error_def, map_sub, it_fits]; abel
    simp only [error_def] at residual ⊢
    rw [next, TAKE_GRADIENT_STEP, GET_RESIDUAL]
    show run t + learning_rate • (adjoint predict) (labels - predict (run t)) - fit = _
    rw [residual, map_neg, smul_neg, zero_smul, add_zero]
    abel
  have error_at_start : error 0 = start_weights - fit := rfl
  have part_by_part : ∀ i,
      inner ℝ (direction i) (run step_count - start_weights) ^ 2
        ≤ inner ℝ (direction i) (fit - start_weights) ^ 2 := by
    intro i
    obtain ⟨eigen, strength_nonneg, strength_le⟩ := directions i
    have shrunk := the_part_of_the_error_along_a_direction_shrinks_by_its_own_factor
      predict learning_rate 0 (strength i) eigen error each_step step_count
    rw [add_zero] at shrunk
    set factor := 1 - learning_rate * strength i with factor_def
    have factor_le : factor ≤ 1 := by
      have := mul_nonneg learning_rate_is_not_negative strength_nonneg
      linarith
    have factor_nonneg : 0 ≤ factor := by
      have := mul_le_mul_of_nonneg_left strength_le learning_rate_is_not_negative
      linarith
    have moved : run step_count - start_weights
        = error step_count - error 0 := by
      simp only [error_def]; abel
    have to_go : fit - start_weights = -error 0 := by
      rw [error_at_start]; abel
    have share_le : (1 - factor ^ step_count) ^ 2 ≤ 1 := by
      have low : 0 ≤ factor ^ step_count := pow_nonneg factor_nonneg _
      have high : factor ^ step_count ≤ 1 := pow_le_one₀ factor_nonneg factor_le
      nlinarith
    rw [moved, to_go, inner_sub_right, inner_neg_right, shrunk]
    have := mul_le_mul_of_nonneg_right share_le
      (sq_nonneg (inner ℝ (direction i) (error 0)))
    nlinarith
  have squared : ‖run step_count - start_weights‖ ^ 2 ≤ ‖fit - start_weights‖ ^ 2 := by
    rw [← direction.sum_sq_inner_right, ← direction.sum_sq_inner_right]
    exact Finset.sum_le_sum fun i _ => part_by_part i
  exact (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp squared

/-- **The weights never move farther than the travel when a fit exists.** -/
theorem gradient_descent_never_moves_farther_than_the_travel_when_a_fit_exists
    (predict : Weights →L[ℝ] Outputs) (labels : Outputs)
    (learning_rate : ℝ) (learning_rate_is_not_negative : 0 ≤ learning_rate)
    (step_is_small : learning_rate * ‖predict‖ ^ 2 ≤ 1)
    (start_weights : Weights) (a_fit_exists : ∃ fit, predict fit = labels)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let trained :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] start_weights
    let travel := GET_TRAVEL linear_predict labels start_weights
    ‖trained - start_weights‖ ≤ travel := by
  unfold_named_pieces
  refine le_csInf ?_ ?_
  · obtain ⟨fit, it_fits⟩ := a_fit_exists
    exact ⟨‖fit - start_weights‖, fit, it_fits, rfl⟩
  · rintro distance ⟨fit, it_fits, rfl⟩
    exact gradient_descent_is_never_farther_from_the_start_than_any_fit_is
      predict labels learning_rate learning_rate_is_not_negative step_is_small
      start_weights fit it_fits step_count

/-! ### One new input -/

omit [FiniteDimensional ℝ Weights] [CompleteSpace Weights] in
/-- One step of gradient descent on `(target - ⟨features, weights⟩)² / 2`.
Python: `weights + learning_rate * (target - features @ weights) * features`. -/
def TAKE_STEP_ON_ONE_INPUT (features : Weights) (target learning_rate : ℝ)
    (weights : Weights) : Weights :=
  weights + (learning_rate * (target - inner ℝ features weights)) • features

omit [FiniteDimensional ℝ Weights] [CompleteSpace Weights] in
/-- **Where `step_count` steps on one input leave the weights.** -/
theorem the_weights_after_steps_on_one_input_have_moved_along_its_features
    (features : Weights) (features_ne_zero : features ≠ 0)
    (target learning_rate : ℝ) (start_weights : Weights) (step_count : ℕ) :
    let error := target - inner ℝ features start_weights
    let squared_length := ‖features‖ ^ 2
    let share_moved := 1 - (1 - learning_rate * squared_length) ^ step_count
    (TAKE_STEP_ON_ONE_INPUT features target learning_rate)^[step_count] start_weights
      = start_weights + (share_moved * (error / squared_length)) • features := by
  unfold_named_pieces
  have length_ne : ‖features‖ ^ 2 ≠ 0 :=
    pow_ne_zero _ (norm_ne_zero_iff.mpr features_ne_zero)
  induction step_count with
  | zero => simp
  | succ t so_far =>
      rw [Function.iterate_succ_apply', so_far, TAKE_STEP_ON_ONE_INPUT, add_assoc,
        ← add_smul]
      congr 2
      rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, pow_succ]
      field_simp
      ring

omit [FiniteDimensional ℝ Weights] [CompleteSpace Weights] in
/-- **One new input moves the weights by `(error / |features|²) × features`**,
in the limit of gradient descent on it, for
`0 < learning_rate × |features|² < 2`. -/
theorem training_on_one_new_input_moves_the_weights_by_error_over_squared_length_times_features
    (features : Weights) (features_ne_zero : features ≠ 0)
    (target learning_rate : ℝ) (start_weights : Weights)
    (step_is_positive : 0 < learning_rate * ‖features‖ ^ 2)
    (step_is_under_the_edge : learning_rate * ‖features‖ ^ 2 < 2) :
    let error := target - inner ℝ features start_weights
    let move := (error / ‖features‖ ^ 2) • features
    Tendsto (fun step_count =>
        (TAKE_STEP_ON_ONE_INPUT features target learning_rate)^[step_count]
          start_weights)
      atTop (𝓝 (start_weights + move)) := by
  unfold_named_pieces
  simp_rw [the_weights_after_steps_on_one_input_have_moved_along_its_features
    features features_ne_zero]
  have factor_small : |1 - learning_rate * ‖features‖ ^ 2| < 1 := by
    rw [abs_lt]; constructor <;> linarith
  have share : Tendsto (fun t : ℕ => 1 - (1 - learning_rate * ‖features‖ ^ 2) ^ t)
      atTop (𝓝 1) := by
    simpa using (tendsto_const_nhds (x := (1 : ℝ))).sub
      (tendsto_pow_atTop_nhds_zero_of_abs_lt_one factor_small)
  have whole := (share.mul_const
    ((target - inner ℝ features start_weights) / ‖features‖ ^ 2)).smul_const features
  rw [one_mul] at whole
  exact whole.const_add start_weights

end WeightMoves

end SquigglyLine
