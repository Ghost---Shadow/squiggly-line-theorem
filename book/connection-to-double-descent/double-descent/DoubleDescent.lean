/-
Double descent, as the travel peak.

Two inequalities connect the test-error peak of double descent to the
distance from the start to the nearest fit.

* A fit that is near the start is tame everywhere: there is a fit whose
  output on any feature vector differs from the output at the start by at
  most the size of that vector times the travel.
* If the kernel is at least `kernel_floor` in every direction, the travel is
  at most the size of the residual divided by `√kernel_floor`. The travel can
  be large only where the kernel has a weak direction, which is what happens
  when the model has barely enough parameters to fit.

That the test error does peak there is measured
(`book/connection-to-the-wind-tunnel/relu-tent-families/double_descent.ipynb`), not proved.

Definitions:

| Name                | Meaning                                              |
|---------------------|------------------------------------------------------|
| `GET_OUTPUT_CHANGE` | how far an output moved from its value at the start |
| `IS_STRETCHED_BY`   | the kernel stretches a vector by a given strength    |

Theorems:

* `output_moves_at_most_length_times_distance`: an output moves by at most
  the feature length times the distance moved.
* `fit_near_the_start_is_tame_everywhere`: a fit near the start is tame.
* `root_of_squared_size_over_strength_equals_size_over_root`: the square
  root step used by the two travel theorems.
* `floor_times_preimage_length_is_at_most_residual_length`: a strong kernel
  keeps the preimage short.
* `travel_is_at_most_residual_over_root_of_kernel_floor`: a strong kernel
  means a short travel.
* `kernel_is_symmetric`: the kernel is symmetric.
* `no_fit_along_a_direction_of_zero_strength`: strength zero, out of reach.
* `travel_along_a_direction_equals_residual_over_root_of_strength`: a
  positive strength, the exact price.
* `weaker_direction_needs_at_least_as_much_travel`: the weaker the
  direction, the further the fit.
* `one_training_point_has_tight_features`: one training point has tight
  features.
* `travel_for_one_point_equals_error_over_feature_length`: one training
  point, the travel is the error over the feature length.
-/
import «connection-to-the-wind-tunnel».«fourier-and-relu-bridge».Kernel

namespace SquigglyLine

open ContinuousLinearMap

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- How far the output on `features` has moved from its value at the start.
Python: `abs(features @ weights - features @ start_weights)`. -/
abbrev GET_OUTPUT_CHANGE
    (weights : Weights)
    (start_weights : Weights)
    (features : Weights) : ℝ :=
  |inner ℝ features weights - inner ℝ features start_weights|

/-- The kernel of `predict` stretches `vector` by `strength`: the vector is
one direction of the kernel, and `strength` is how much the kernel scales it.
Python: `np.allclose(K @ vector, strength * vector)`. -/
abbrev IS_STRETCHED_BY
    (predict : Weights →L[ℝ] Outputs)
    (strength : ℝ)
    (vector : Outputs) : Prop :=
  predict (adjoint predict vector) = strength • vector

omit [CompleteSpace Weights] in
/-- The output on a feature vector moves by at most its length times the
distance moved in parameter space. -/
theorem output_moves_at_most_length_times_distance
    (features : Weights)
    (weights : Weights)
    (start_weights : Weights) :
    let output_here    := inner ℝ features weights
    let output_start   := inner ℝ features start_weights
    let output_change  := |output_here - output_start|
    let distance_moved := ‖weights - start_weights‖
    output_change ≤ ‖features‖ * distance_moved := by
  unfold_named_pieces
  rw [← inner_sub_right]
  exact abs_real_inner_le_norm _ _

/-- **A fit near the start is tame everywhere.** There is a fit whose output on
every feature vector is within its length times the travel of the output at the
start. -/
theorem fit_near_the_start_is_tame_everywhere
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel := GET_TRAVEL linear_predict labels start_weights
    ∃ weights : Weights,
      let fits_the_data := predict weights = labels
      let output_change := GET_OUTPUT_CHANGE weights start_weights
      let allowed       := fun features : Weights => ‖features‖ * travel
      let is_tame       := ∀ features, output_change features ≤ allowed features
      fits_the_data ∧ is_tame := by
  unfold_named_pieces
  rw [travel_depends_on_the_kernel_only predict kernel_inverse
    kernel_inverse_works]
  set residual := GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
    start_weights with residual_def
  -- The fit is the start plus the move that cancels the residual.
  set move := adjoint predict (kernel_inverse residual) with move_def
  refine ⟨start_weights + move, ?_, fun features => ?_⟩
  · rw [map_add, move_def, kernel_inverse_works, residual_def]
    simp [GET_RESIDUAL]
  · have output_bound :=
      output_moves_at_most_length_times_distance features
        (start_weights + move) start_weights
    rwa [add_sub_cancel_left] at output_bound

/-- The square root of a size squared over a strength is the size over the
root of the strength. Both travel theorems below end with this step. -/
theorem root_of_squared_size_over_strength_equals_size_over_root
    (size : ℝ)
    (strength : ℝ)
    (size_nonneg : 0 ≤ size) :
    let root_of_ratio  := √(size ^ 2 / strength)
    let size_over_root := size / √strength
    root_of_ratio = size_over_root := by
  unfold_named_pieces
  rw [Real.sqrt_div (sq_nonneg _), Real.sqrt_sq size_nonneg]

/-- **A strong kernel keeps the preimage short.** If the kernel is at least
`kernel_floor` in every direction and sends `preimage` to `residual`, then
`kernel_floor` times the length of `preimage` is at most the length of
`residual`. -/
theorem floor_times_preimage_length_is_at_most_residual_length
    (predict : Weights →L[ℝ] Outputs)
    {kernel_floor : ℝ}
    (kernel_above_floor : ∀ vector,
      kernel_floor * ‖vector‖ ^ 2
        ≤ inner ℝ (predict (adjoint predict vector)) vector)
    {preimage : Outputs}
    {residual : Outputs}
    (kernel_sends_preimage_to_residual :
      predict (adjoint predict preimage) = residual) :
    let preimage_length := ‖preimage‖
    let residual_length := ‖residual‖
    kernel_floor * preimage_length ≤ residual_length := by
  unfold_named_pieces
  have floor_bound : kernel_floor * ‖preimage‖ ^ 2
      ≤ ‖residual‖ * ‖preimage‖ :=
    calc kernel_floor * ‖preimage‖ ^ 2
        ≤ inner ℝ (predict (adjoint predict preimage)) preimage :=
          kernel_above_floor preimage
      _ = inner ℝ residual preimage := by
          rw [kernel_sends_preimage_to_residual]
      _ ≤ ‖residual‖ * ‖preimage‖ := real_inner_le_norm _ _
  -- Divide both sides by the length of `preimage`, unless it is zero.
  rcases eq_or_lt_of_le (norm_nonneg preimage) with zero | positive
  · rw [← zero, mul_zero]
    exact norm_nonneg _
  · have times_preimage : ‖preimage‖ * (kernel_floor * ‖preimage‖)
        ≤ ‖preimage‖ * ‖residual‖ := by nlinarith [floor_bound]
    exact le_of_mul_le_mul_left times_preimage positive

/-- **The travel is large only where the kernel is weak.** If the kernel is at
least `kernel_floor` in every direction, the travel is at most the size of the
residual divided by `√kernel_floor`. -/
theorem travel_is_at_most_residual_over_root_of_kernel_floor
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {kernel_floor : ℝ}
    (kernel_floor_pos : 0 < kernel_floor)
    (kernel_above_floor : ∀ vector,
      kernel_floor * ‖vector‖ ^ 2
        ≤ inner ℝ (predict (adjoint predict vector)) vector)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    let floor_root    := √kernel_floor  -- the exchange rate of the weakest direction
    travel ≤ residual_size / floor_root := by
  unfold_named_pieces
  rw [travel_depends_on_the_kernel_only predict kernel_inverse
    kernel_inverse_works]
  set residual := GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
    start_weights with residual_def
  set preimage := kernel_inverse residual with preimage_def
  have squared_eq : ‖adjoint predict preimage‖ ^ 2
      = inner ℝ preimage residual :=
    length_of_pulled_back_solution_depends_on_kernel_only predict
      kernel_inverse kernel_inverse_works residual
  have linear_bound : kernel_floor * ‖preimage‖ ≤ ‖residual‖ :=
    floor_times_preimage_length_is_at_most_residual_length predict
      kernel_above_floor (kernel_inverse_works residual)
  -- The squared travel is `⟨preimage, residual⟩`, at most
  -- `‖preimage‖ * ‖residual‖`, at most `‖residual‖ ^ 2 / kernel_floor`.
  have pullback_sq_bound :
      ‖adjoint predict preimage‖ ^ 2 ≤ ‖residual‖ ^ 2 / kernel_floor := by
    rw [squared_eq, le_div_iff₀ kernel_floor_pos]
    nlinarith [mul_le_mul_of_nonneg_right (real_inner_le_norm preimage residual)
        kernel_floor_pos.le,
      mul_le_mul_of_nonneg_right linear_bound (norm_nonneg residual)]
  -- Take square roots on both sides.
  calc ‖adjoint predict preimage‖
      = √(‖adjoint predict preimage‖ ^ 2) :=
        (Real.sqrt_sq (norm_nonneg _)).symm
    _ ≤ √(‖residual‖ ^ 2 / kernel_floor) :=
        Real.sqrt_le_sqrt pullback_sq_bound
    _ = ‖residual‖ / √kernel_floor :=
        root_of_squared_size_over_strength_equals_size_over_root _ _
          (norm_nonneg _)

/-! ### The peak, exactly: one direction of the labels

Follow one direction `residual` of the labels that the kernel stretches by
`strength`. `strength = 0`: out of reach. `strength` small: reachable at a
huge price. `strength` large: cheap. -/

/-- The kernel is symmetric. -/
theorem kernel_is_symmetric
    (predict : Weights →L[ℝ] Outputs)
    (vector : Outputs)
    (other_vector : Outputs) :
    let left_form  := inner ℝ (predict (adjoint predict vector)) other_vector
    let right_form := inner ℝ vector (predict (adjoint predict other_vector))
    left_form = right_form := by
  unfold_named_pieces
  exact (adjoint_inner_right predict (adjoint predict vector)
    other_vector).symm.trans
    (adjoint_inner_left predict (adjoint predict other_vector) vector)

/-- **Strength zero: out of reach.** If the kernel sends a direction to zero,
no change of the parameters produces it. The model cannot fit that part of the
labels. -/
theorem no_fit_along_a_direction_of_zero_strength
    (predict : Weights →L[ℝ] Outputs)
    {residual : Outputs}
    (residual_ne_zero : residual ≠ 0)
    (kernel_kills_residual : predict (adjoint predict residual) = 0) :
    let can_be_produced := ∃ step : Weights, predict step = residual
    ¬ can_be_produced := by
  unfold_named_pieces
  rintro ⟨step, step_gives_residual⟩
  -- The pullback of the residual has length zero, so the residual is
  -- orthogonal to everything the model can produce, itself included.
  have pullback_sq_zero : ‖adjoint predict residual‖ ^ 2 = 0 := by
    rw [← real_inner_self_eq_norm_sq, adjoint_inner_left,
      kernel_kills_residual, inner_zero_right]
  have pullback_zero : adjoint predict residual = 0 := by
    simpa using pullback_sq_zero
  have residual_sq_zero : ‖residual‖ ^ 2 = 0 := by
    rw [← real_inner_self_eq_norm_sq]
    nth_rewrite 2 [← step_gives_residual]
    rw [← adjoint_inner_left, pullback_zero, inner_zero_left]
  exact residual_ne_zero (by simpa using residual_sq_zero)

/-- **Strength `strength`: the exact price.** If the residual lies along a
direction that the kernel stretches by `strength > 0`, the travel is exactly
the size of the residual divided by `√strength`. -/
theorem travel_along_a_direction_equals_residual_over_root_of_strength
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {strength : ℝ}
    (strength_pos : 0 < strength)
    (labels : Outputs)
    (start_weights : Weights)
    (residual_is_stretched : IS_STRETCHED_BY predict strength
      (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights)) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    let price         := √strength  -- travel is residual over `√strength`
    travel = residual_size / price := by
  unfold_named_pieces
  rw [travel_depends_on_the_kernel_only predict kernel_inverse
    kernel_inverse_works]
  set residual := GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
    start_weights with residual_def
  have stretched : predict (adjoint predict residual) = strength • residual :=
    residual_is_stretched
  -- Along a stretched direction the kernel form is the squared length over
  -- the strength.
  have kernel_form_eq :
      inner ℝ (predict (adjoint predict (kernel_inverse residual))) residual
        = inner ℝ (kernel_inverse residual)
            (predict (adjoint predict residual)) :=
    kernel_is_symmetric predict (kernel_inverse residual) residual
  have stretched_form : strength * inner ℝ (kernel_inverse residual) residual
      = ‖residual‖ ^ 2 := by
    rw [← real_inner_smul_right, ← stretched, ← kernel_form_eq,
      kernel_inverse_works residual, real_inner_self_eq_norm_sq]
  have squared_eq : ‖adjoint predict (kernel_inverse residual)‖ ^ 2
      = inner ℝ (kernel_inverse residual) residual :=
    length_of_pulled_back_solution_depends_on_kernel_only predict
      kernel_inverse kernel_inverse_works residual
  have pullback_sq : ‖adjoint predict (kernel_inverse residual)‖ ^ 2
      = ‖residual‖ ^ 2 / strength := by
    rw [squared_eq, eq_div_iff strength_pos.ne', mul_comm]
    exact stretched_form
  calc ‖adjoint predict (kernel_inverse residual)‖
      = √(‖adjoint predict (kernel_inverse residual)‖ ^ 2) :=
        (Real.sqrt_sq (norm_nonneg _)).symm
    _ = √(‖residual‖ ^ 2 / strength) := by rw [pullback_sq]
    _ = ‖residual‖ / √strength :=
        root_of_squared_size_over_strength_equals_size_over_root _ _
          (norm_nonneg _)

/-- **The peak.** The weaker the direction, the further the fit: if the kernel
stretches the residual's direction by at most `tolerance ^ 2`, the travel is at
least the size of the residual divided by `tolerance`. As `tolerance` goes to
zero this grows without bound. -/
theorem weaker_direction_needs_at_least_as_much_travel
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    {strength : ℝ}
    {tolerance : ℝ}
    (strength_pos : 0 < strength)
    (tolerance_pos : 0 < tolerance)
    (strength_le_square : strength ≤ tolerance ^ 2)
    (labels : Outputs)
    (start_weights : Weights)
    (residual_is_stretched : IS_STRETCHED_BY predict strength
      (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights)) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel        := GET_TRAVEL linear_predict labels start_weights
    let residual_size :=
      ‖GET_RESIDUAL linear_predict labels start_weights‖
    residual_size / tolerance ≤ travel := by
  unfold_named_pieces
  -- The travel is exactly the residual over `√strength`, and
  -- `√strength ≤ tolerance`.
  rw [travel_along_a_direction_equals_residual_over_root_of_strength predict
    kernel_inverse kernel_inverse_works strength_pos labels start_weights
    residual_is_stretched]
  refine div_le_div_of_nonneg_left (norm_nonneg _)
    (Real.sqrt_pos.mpr strength_pos) ?_
  calc √strength ≤ √(tolerance ^ 2) := Real.sqrt_le_sqrt strength_le_square
    _ = tolerance := Real.sqrt_sq tolerance_pos.le

/-! ### The smallest example: one training point -/

/-- With one training point and feature vector `feature_vector`, the kernel is
the squared length of `feature_vector`. Adding features can only make it
larger. -/
theorem one_training_point_has_tight_features
    (feature_vector : Weights) :
    let one_point_predict := innerSL ℝ feature_vector
    let squared_length    := ‖feature_vector‖ ^ 2  -- the kernel of one point is a 1 × 1 matrix
    HAS_TIGHT_FEATURES one_point_predict squared_length := by
  unfold_named_pieces
  intro scalar
  rw [adjoint_innerSL_apply]
  simp [mul_comm]

/-- **One training point.** The distance to the nearest fit is the error
divided by the length of the feature vector. A short feature vector means a
distant fit. -/
theorem travel_for_one_point_equals_error_over_feature_length
    {feature_vector : Weights}
    (feature_vector_ne_zero : feature_vector ≠ 0)
    (label : ℝ)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights ℝ := innerSL ℝ feature_vector
    let travel         := GET_TRAVEL linear_predict label start_weights
    let error          := |label - inner ℝ feature_vector start_weights|
    let feature_length := ‖feature_vector‖
    travel = error / feature_length := by
  unfold_named_pieces
  have tight_features : HAS_TIGHT_FEATURES (innerSL ℝ feature_vector)
      (‖feature_vector‖ ^ 2) :=
    one_training_point_has_tight_features feature_vector
  have feature_length_sq_pos : 0 < ‖feature_vector‖ ^ 2 :=
    pow_pos (norm_pos_iff.mpr feature_vector_ne_zero) 2
  rw [tight_features.travel_equals_residual_over_root_of_squared_length
      feature_length_sq_pos label start_weights,
    Real.sqrt_sq (norm_nonneg feature_vector)]
  simp [GET_RESIDUAL, Real.norm_eq_abs]

end SquigglyLine
