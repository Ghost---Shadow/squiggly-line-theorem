/-
When does the sharpness climb before it meets the edge?

`ProductModel.lean` proves that for two weights in a row the strength (the
sharpness at a fit) grows while the output is short of the label. This file
asks what that rests on.

* For any smooth model with one output, moving the weights along gradient flow,
  the strength changes at the rate `2 × miss × ⟨gradient, H gradient⟩`, where
  `H` is the derivative of the gradient
  (`along_gradient_flow_the_strength_changes_by_twice_the_miss_times_the_curvature_along_the_gradient`).
  So the strength rises exactly when the output curves upward along its own
  gradient, on the side of the label.
* A linear network with one hidden layer of any width has that property: a step
  changes the strength by two terms that are both not negative while the output
  is short of the label
  (`the_strength_of_a_two_layer_linear_network_grows_while_short_of_the_label`).
* A saturating unit does not have it: for the output `arctan weight` the
  strength falls on every step while the output is short of the label
  (`a_saturating_unit_loses_strength_while_short_of_the_label`). So no theorem
  says that the sharpness of every network climbs.
-/
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace Climb

open scoped RealInnerProductSpace

section Flow

variable {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]

/-- **Along gradient flow the strength changes by twice the miss times the
curvature of the output along its own gradient.** -/
theorem along_gradient_flow_the_strength_changes_by_twice_the_miss_times_the_curvature_along_the_gradient
    (gradient : Weights → Weights)
    (gradient_slope : Weights →L[ℝ] Weights)
    (path : ℝ → Weights)
    (miss : ℝ → ℝ)
    (time : ℝ)
    (path_follows_the_flow :
      HasDerivAt path (miss time • gradient (path time)) time)
    (gradient_has_that_slope : HasFDerivAt gradient gradient_slope (path time)) :
    let get_strength := fun a_time => ‖gradient (path a_time)‖ ^ 2
    let gradient_here := gradient (path time)
    let curvature := ⟪gradient_here, gradient_slope gradient_here⟫
    HasDerivAt get_strength (2 * miss time * curvature) time := by
  unfold_named_pieces
  have gradient_moves :
      HasDerivAt (fun a_time => gradient (path a_time))
        (gradient_slope (miss time • gradient (path time))) time :=
    gradient_has_that_slope.comp_hasDerivAt time path_follows_the_flow
  have squared := gradient_moves.norm_sq
  rw [map_smul, inner_smul_right] at squared
  rw [mul_assoc]
  exact squared

end Flow

section TwoLayers

variable {Units : Type*} [NormedAddCommGroup Units] [InnerProductSpace ℝ Units]

/-- **The strength of a linear network with one hidden layer grows while the
output is short of the label.** `hidden` is the inner weights applied to the
input, `outer` the outer weights, `input_size` the squared length of the input.
A step of gradient descent moves `outer` by `rate × miss × hidden` and `hidden`
by `rate × miss × input_size × outer`. -/
theorem the_strength_of_a_two_layer_linear_network_grows_while_short_of_the_label
    {rate input_size label : ℝ}
    (rate_pos : 0 < rate)
    (input_size_pos : 0 < input_size)
    (outer hidden : Units)
    (output_is_short_of_the_label :
      0 < (label - ⟪outer, hidden⟫) * ⟪outer, hidden⟫) :
    let miss := label - ⟪outer, hidden⟫
    let new_outer := outer + (rate * miss) • hidden
    let new_hidden := hidden + (rate * miss * input_size) • outer
    let strength := ‖hidden‖ ^ 2 + input_size * ‖outer‖ ^ 2
    let new_strength := ‖new_hidden‖ ^ 2 + input_size * ‖new_outer‖ ^ 2
    new_strength
        = strength * (1 + rate ^ 2 * miss ^ 2 * input_size)
          + 4 * rate * miss * input_size * ⟪outer, hidden⟫
      ∧ strength < new_strength := by
  unfold_named_pieces
  have after_a_step :
      ‖hidden + (rate * (label - ⟪outer, hidden⟫) * input_size) • outer‖ ^ 2
          + input_size * ‖outer + (rate * (label - ⟪outer, hidden⟫)) • hidden‖ ^ 2
        = (‖hidden‖ ^ 2 + input_size * ‖outer‖ ^ 2)
              * (1 + rate ^ 2 * (label - ⟪outer, hidden⟫) ^ 2 * input_size)
            + 4 * rate * (label - ⟪outer, hidden⟫) * input_size * ⟪outer, hidden⟫ := by
    rw [norm_add_sq_real, norm_add_sq_real, norm_smul, norm_smul, mul_pow, mul_pow,
      Real.norm_eq_abs, Real.norm_eq_abs, sq_abs, sq_abs, inner_smul_right,
      inner_smul_right, real_inner_comm hidden outer]
    ring
  refine ⟨after_a_step, ?_⟩
  rw [after_a_step]
  have first_order_pos :
      0 < 4 * rate * (label - ⟪outer, hidden⟫) * input_size * ⟪outer, hidden⟫ := by
    have positive := mul_pos (mul_pos (mul_pos (by norm_num : (0 : ℝ) < 4) rate_pos)
      input_size_pos) output_is_short_of_the_label
    nlinarith [positive]
  have second_order_nonneg :
      0 ≤ (‖hidden‖ ^ 2 + input_size * ‖outer‖ ^ 2)
          * (rate ^ 2 * (label - ⟪outer, hidden⟫) ^ 2 * input_size) := by
    have := input_size_pos.le
    positivity
  nlinarith [first_order_pos, second_order_nonneg]

end TwoLayers

/-- The strength of the one-weight model with the output `arctan weight`: the
squared slope of the output in the weight. -/
noncomputable def GET_SATURATING_STRENGTH (weight : ℝ) : ℝ :=
  (1 / (1 + weight ^ 2)) ^ 2

/-- **A saturating unit loses strength while its output is short of the
label.** The model is `arctan weight`, whose slope is `1 / (1 + weight²)`. -/
theorem a_saturating_unit_loses_strength_while_short_of_the_label
    {rate label weight : ℝ}
    (rate_pos : 0 < rate)
    (weight_pos : 0 < weight)
    (output_is_short_of_the_label : Real.arctan weight < label) :
    let miss := label - Real.arctan weight
    let slope := 1 / (1 + weight ^ 2)
    let new_weight := weight + rate * miss * slope
    let output_has_that_slope := HasDerivAt Real.arctan slope weight
    let strength_falls :=
      GET_SATURATING_STRENGTH new_weight < GET_SATURATING_STRENGTH weight
    output_has_that_slope ∧ strength_falls := by
  unfold_named_pieces
  refine ⟨Real.hasDerivAt_arctan weight, ?_⟩
  have step_is_forward :
      weight < weight + rate * (label - Real.arctan weight) * (1 / (1 + weight ^ 2)) := by
    have miss_pos : 0 < label - Real.arctan weight := by linarith
    have slope_pos : 0 < 1 / (1 + weight ^ 2) := by positivity
    have := mul_pos (mul_pos rate_pos miss_pos) slope_pos
    linarith
  have square_grows :
      weight ^ 2
        < (weight + rate * (label - Real.arctan weight) * (1 / (1 + weight ^ 2))) ^ 2 :=
    pow_lt_pow_left₀ step_is_forward weight_pos.le two_ne_zero
  unfold GET_SATURATING_STRENGTH
  apply pow_lt_pow_left₀ _ (by positivity) two_ne_zero
  exact one_div_lt_one_div_of_lt (by positivity) (by linarith)

end Climb

end SquigglyLine
