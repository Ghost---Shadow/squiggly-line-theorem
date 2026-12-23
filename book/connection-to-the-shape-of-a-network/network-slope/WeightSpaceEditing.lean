/-
Editing a network in weight space: what changes in the function when a weight, a
row or a direction is moved.

In plain English. The last layer of a network is linear in its weights: the output
at an input is the inner product of the weights with the features of that input.

* Moving the weights by `edit` moves the output at an input by `⟪edit, features⟫`,
  so by at most the length of the edit times the length of the features.
* An edit at right angles to the features of every training input changes no
  training output.
* The smallest edit that sets one output to a chosen target is a multiple of the
  features of that input. It moves every other output by the miss times the
  overlap of the two feature vectors, divided by the squared length of the
  features edited: an edit spreads by the kernel.
* One row of a matrix moves one coordinate of its output and no other.
* A layer in front of a network with a slope limit passes on a change of at most
  that limit times the size of the edit times the size of its input.
* An edit can raise the slope limit, by at most its length times the slope limit of
  the features.

These are elementary facts of linear algebra. The smallest edit is the rank one
update of model editing.
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.Normed.Operator.Basic
import Mathlib.LinearAlgebra.Matrix.RowCol
import Mathlib.Topology.MetricSpace.Lipschitz

namespace SquigglyLine.WeightSpaceEditing

open scoped RealInnerProductSpace NNReal

variable {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]

/-- Moving the weights moves the output by at most the length of the move times
the length of the features. -/
theorem moving_the_weights_moves_the_output_by_at_most_the_move_times_the_features
    (weights edit features : Weights) :
    let change := ⟪weights + edit, features⟫ - ⟪weights, features⟫
    |change| ≤ ‖edit‖ * ‖features‖ := by
  intro change
  have only_the_edit : change = ⟪edit, features⟫ := by
    simp only [change, inner_add_left, add_sub_cancel_left]
  rw [only_the_edit]
  exact abs_real_inner_le_norm edit features

/-- A move at right angles to the features of every training input changes no
training output. -/
theorem a_move_at_right_angles_to_the_data_features_changes_no_output_on_the_data
    {Data : Type*}
    (weights edit : Weights)
    (features : Data → Weights)
    (at_right_angles : ∀ point, ⟪edit, features point⟫ = 0) :
    ∀ point, ⟪weights + edit, features point⟫ = ⟪weights, features point⟫ := by
  intro point
  rw [inner_add_left, at_right_angles point, add_zero]

/-- **The smallest edit that sets one output.** It is the miss over the squared
length of the features, times the features. No other edit that reaches the target
is shorter. -/
theorem the_smallest_edit_that_sets_one_output_is_a_multiple_of_its_features
    (weights features : Weights)
    (features_not_zero : features ≠ 0)
    (target : ℝ) :
    let miss := target - ⟪weights, features⟫
    let edit := (miss / ‖features‖ ^ 2) • features
    ⟪weights + edit, features⟫ = target
      ∧ ‖edit‖ = |miss| / ‖features‖
      ∧ ∀ other_edit : Weights, ⟪weights + other_edit, features⟫ = target →
          ‖edit‖ ≤ ‖other_edit‖ := by
  intro miss edit
  have length_pos : 0 < ‖features‖ := norm_pos_iff.mpr features_not_zero
  have length_of_the_edit : ‖edit‖ = |miss| / ‖features‖ := by
    simp only [edit, norm_smul, Real.norm_eq_abs, abs_div, abs_pow, abs_norm]
    field_simp
  refine ⟨?_, length_of_the_edit, ?_⟩
  · simp only [edit, inner_add_left, real_inner_smul_left, real_inner_self_eq_norm_sq]
    have undone : miss / ‖features‖ ^ 2 * ‖features‖ ^ 2 = miss :=
      div_mul_cancel₀ _ (by positivity)
    rw [undone]
    simp only [miss]
    ring
  · intro other_edit reaches
    have carries_the_miss : ⟪other_edit, features⟫ = miss := by
      rw [inner_add_left] at reaches
      simp only [miss]
      linarith
    rw [length_of_the_edit, div_le_iff₀ length_pos, ← carries_the_miss]
    exact abs_real_inner_le_norm other_edit features

/-- **An edit spreads by the kernel.** The smallest edit that sets the output at
one input moves the output at another by the miss times the overlap of the two
feature vectors, over the squared length of the first. -/
theorem the_smallest_edit_moves_another_output_by_the_miss_times_the_overlap
    (weights features other_features : Weights)
    (target : ℝ) :
    let miss := target - ⟪weights, features⟫
    let edit := (miss / ‖features‖ ^ 2) • features
    ⟪weights + edit, other_features⟫ - ⟪weights, other_features⟫
      = miss * ⟪features, other_features⟫ / ‖features‖ ^ 2 := by
  intro miss edit
  simp only [edit, inner_add_left, real_inner_smul_left, add_sub_cancel_left]
  ring

/-- An edit raises the slope limit of the model by at most its length times the
slope limit of the features. -/
theorem an_edit_raises_the_slope_limit_by_at_most_its_length_times_that_of_the_features
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {features : Inputs → Weights}
    {feature_limit : ℝ≥0}
    (features_are_bounded : LipschitzWith feature_limit features)
    (weights edit : Weights) :
    let edited_model := fun input => ⟪weights + edit, features input⟫
    LipschitzWith ((‖weights‖₊ + ‖edit‖₊) * feature_limit) edited_model := by
  intro edited_model
  refine LipschitzWith.of_dist_le_mul fun first second => ?_
  have only_the_features : edited_model first - edited_model second
      = ⟪weights + edit, features first - features second⟫ := by
    simp only [edited_model, inner_sub_right]
  have features_move := features_are_bounded.dist_le_mul first second
  rw [dist_eq_norm] at features_move
  rw [Real.dist_eq, only_the_features]
  calc |⟪weights + edit, features first - features second⟫|
      ≤ ‖weights + edit‖ * ‖features first - features second‖ := abs_real_inner_le_norm _ _
    _ ≤ (‖weights‖ + ‖edit‖) * (feature_limit * dist first second) := by
        gcongr
        exact norm_add_le _ _
    _ = ((‖weights‖₊ + ‖edit‖₊) * feature_limit : ℝ≥0) * dist first second := by
        push_cast
        ring

/-- A layer edited in front of a network with a slope limit changes the output by
at most that limit times the size of the edit times the size of the layer's
input. -/
theorem editing_an_earlier_layer_changes_the_output_by_at_most_slope_times_edit_times_input
    {Hidden Next Outputs : Type*}
    [NormedAddCommGroup Hidden] [NormedSpace ℝ Hidden]
    [NormedAddCommGroup Next] [NormedSpace ℝ Next]
    [PseudoMetricSpace Outputs]
    {later_layers : Next → Outputs}
    {slope_limit : ℝ≥0}
    (later_layers_are_bounded : LipschitzWith slope_limit later_layers)
    (layer edit : Hidden →L[ℝ] Next)
    (hidden : Hidden) :
    dist (later_layers ((layer + edit) hidden)) (later_layers (layer hidden))
      ≤ slope_limit * (‖edit‖ * ‖hidden‖) := by
  have only_the_edit : dist ((layer + edit) hidden) (layer hidden) = ‖edit hidden‖ := by
    rw [dist_eq_norm, add_apply, add_sub_cancel_left]
  calc dist (later_layers ((layer + edit) hidden)) (later_layers (layer hidden))
      ≤ slope_limit * dist ((layer + edit) hidden) (layer hidden) :=
        later_layers_are_bounded.dist_le_mul _ _
    _ ≤ slope_limit * (‖edit‖ * ‖hidden‖) := by
        rw [only_the_edit]
        gcongr
        exact edit.le_opNorm hidden

/-- Replacing one row of a matrix moves one coordinate of the layer's output and
no other. -/
theorem replacing_one_row_moves_one_coordinate_and_no_other
    {Rows Columns : Type*} [Fintype Columns] [DecidableEq Rows]
    (matrix : Matrix Rows Columns ℝ)
    (edited_row : Rows)
    (new_row input : Columns → ℝ) :
    let output := matrix.mulVec input
    let edited_output := (matrix.updateRow edited_row new_row).mulVec input
    edited_output edited_row = dotProduct new_row input
      ∧ ∀ row, row ≠ edited_row → edited_output row = output row := by
  intro output edited_output
  constructor
  · simp only [edited_output, Matrix.mulVec, Matrix.updateRow_self]
  · intro row is_another
    simp only [edited_output, output, Matrix.mulVec, Matrix.updateRow_ne is_another]

end SquigglyLine.WeightSpaceEditing
