/-
# Training without guesswork: one closed-form solve per block

The file `SlopeBudget.lean` fixes a way of building a network such that a
list of promises holds for every setting of its weights. This file fixes a
way of *training* it in which nothing is tuned: no learning rate, no
schedule, no warm-up, no number of epochs, no choice of optimiser.

The standard names: stagewise additive modelling, gradient boosting with
shrinkage, ridge regression, random features, a residual network trained
block by block.

## The recipe

The stream holds two parts: the input, which no block changes, and a running
prediction, which starts at zero.

    prediction = 0
    for each block:
        features   = (first @ [input, prediction] + bias).abs()   # `first` is fixed, not trained
        residual   = target - prediction                           # what is still wrong
        solved     = ridge_regression(features, residual, decay)   # one linear solve
        second     = solved / max(1, largest singular value of solved)
        prediction = prediction + scale * second @ features

Every block is a block of `SlopeBudget.lean` (`first` and `second` do not
stretch, the scale is `budget / layer_count`), so every promise of that file
holds for the trained network.

## What is proved, in plain English

1. **The solve is the best choice**
   (`weights_that_solve_the_normal_equations_are_the_best_weights`). The
   squared error plus the decay is a bowl in the weights. At the solved
   weights the slope of the bowl is zero in every direction (the normal
   equations). Moving away by `move` adds `‖features(move)‖² + decay ×
   ‖move‖²`, which is never negative. So no iteration is needed and there is
   no learning rate.

2. **What the solve fitted lies inside the residual**
   (`what_ridge_regression_fits_lies_inside_the_residual`). The overlap of
   the residual with the fitted part is the squared size of the fitted part
   plus `decay × ‖weights‖²`.

3. **A block lowers the error for any shrinkage between zero and two**
   (`a_stage_takes_shrinkage_times_two_minus_shrinkage_of_its_size_off_the_squared_error`,
   `a_block_fitted_by_ridge_regression_never_raises_the_squared_error`).
   Subtract `shrinkage` times the fitted part from the residual. The squared
   error falls by at least `shrinkage × (2 - shrinkage)` times the squared
   size of the fitted part. Any shrinkage between zero and two lowers it. So
   the scale of a block is not a learning rate to tune: every scale the slope
   budget allows is safe.

4. **Dividing by the norm keeps the promise and the direction**
   (`a_matrix_divided_by_its_norm_when_above_one_does_not_stretch`,
   `the_shrinkage_of_a_capped_block_is_between_zero_and_its_scale`). The
   solved matrix divided by `max(1, its norm)` has a norm of at most one, and
   the block then adds `scale / max(1, norm)` of the fitted part, a
   shrinkage between zero and the scale.

5. **One run gives every depth**
   (`the_first_layers_of_a_stack_do_not_depend_on_the_later_ones`, in
   `SlopeBudget.lean`). A block is fitted after the blocks below it and
   never changes them. The training error after each block is known, it
   never rises (3), and stopping early gives the smaller model exactly.

6. **The budget is read from the data**
   (`a_stack_with_a_slope_budget_fits_two_examples_only_if_e_to_the_budget_covers_their_rise_over_their_distance`).
   A stack with a slope budget and a readout of slope `readout_slope` fits
   two examples only if `readout_slope × e ^ budget × input distance` is at
   least the distance of their labels. The largest `label distance / input
   distance` over pairs of examples is computed in one pass before training.
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import «reading-the-proofs».«reading-a-proof».Style
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».SlopeBudget

namespace SquigglyLine

open NNReal

/-! ## 1. The solve -/

/-- **Weights that solve the normal equations are the best weights.** The
features send weights to predictions on the data and are linear in the
weights. If the residual left by `solved` overlaps with the prediction of
every direction by exactly `decay` times the overlap of `solved` with that
direction, no other weights give a smaller squared error plus decay.
Python: `torch.linalg.solve(features.T @ features + decay * eye, features.T @ residual)`. -/
theorem weights_that_solve_the_normal_equations_are_the_best_weights
    {Weights Data : Type*}
    [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    [NormedAddCommGroup Data] [InnerProductSpace ℝ Data]
    (features : Weights →ₗ[ℝ] Data)
    (residual : Data)
    {decay : ℝ}
    (decay_nonneg : 0 ≤ decay)
    (solved : Weights)
    (normal_equations :
      ∀ direction,
        inner ℝ (residual - features solved) (features direction)
          = decay * inner ℝ solved direction)
    (other : Weights) :
    ‖residual - features solved‖ ^ 2 + decay * ‖solved‖ ^ 2
      ≤ ‖residual - features other‖ ^ 2 + decay * ‖other‖ ^ 2 := by
  have other_error :
      ‖residual - features other‖ ^ 2
        = ‖residual - features solved‖ ^ 2
          - 2 * (decay * inner ℝ solved (other - solved))
          + ‖features (other - solved)‖ ^ 2 := by
    have moved :
        residual - features other
          = (residual - features solved) - features (other - solved) := by
      rw [map_sub]
      abel
    rw [moved, norm_sub_sq_real, normal_equations (other - solved)]
  have other_size :
      ‖other‖ ^ 2
        = ‖solved‖ ^ 2 + 2 * inner ℝ solved (other - solved) + ‖other - solved‖ ^ 2 := by
    have moved : other = solved + (other - solved) := by abel
    conv_lhs => rw [moved]
    exact norm_add_sq_real _ _
  have the_move_costs_decay := mul_nonneg decay_nonneg (sq_nonneg ‖other - solved‖)
  have the_move_costs_error := sq_nonneg ‖features (other - solved)‖
  rw [other_error, other_size]
  nlinarith

/-- **What ridge regression fits lies inside the residual.** At the solved
weights the overlap of the residual with the fitted part is at least the
squared size of the fitted part. -/
theorem what_ridge_regression_fits_lies_inside_the_residual
    {Weights Data : Type*}
    [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    [NormedAddCommGroup Data] [InnerProductSpace ℝ Data]
    (features : Weights →ₗ[ℝ] Data)
    (residual : Data)
    {decay : ℝ}
    (decay_nonneg : 0 ≤ decay)
    (solved : Weights)
    (normal_equations :
      ∀ direction,
        inner ℝ (residual - features solved) (features direction)
          = decay * inner ℝ solved direction) :
    ‖features solved‖ ^ 2 ≤ inner ℝ residual (features solved) := by
  have at_the_solved_weights := normal_equations solved
  rw [inner_sub_left, real_inner_self_eq_norm_sq, real_inner_self_eq_norm_sq]
    at at_the_solved_weights
  have := mul_nonneg decay_nonneg (sq_nonneg ‖solved‖)
  linarith

/-! ## 2. Adding a block -/

/-- **What a stage takes off the squared error.** If the fitted part lies
inside the residual, subtracting `shrinkage` times it leaves a squared error
that is smaller by at least `shrinkage × (2 - shrinkage) × ‖fitted‖²`. That
amount is positive for a shrinkage between zero and two, and largest at one;
above two the limit says nothing, and the error can rise.
Standard name: shrinkage in gradient boosting. -/
theorem a_stage_takes_shrinkage_times_two_minus_shrinkage_of_its_size_off_the_squared_error
    {Data : Type*} [NormedAddCommGroup Data] [InnerProductSpace ℝ Data]
    (residual fitted : Data)
    (fitted_lies_inside_the_residual : ‖fitted‖ ^ 2 ≤ inner ℝ residual fitted)
    {shrinkage : ℝ}
    (shrinkage_nonneg : 0 ≤ shrinkage) :
    ‖residual - shrinkage • fitted‖ ^ 2
      ≤ ‖residual‖ ^ 2 - shrinkage * (2 - shrinkage) * ‖fitted‖ ^ 2 := by
  rw [norm_sub_sq_real, real_inner_smul_right, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs]
  have overlap := mul_le_mul_of_nonneg_left fitted_lies_inside_the_residual shrinkage_nonneg
  nlinarith

/-- **A block fitted by ridge regression never raises the squared error.**
Solve the normal equations for the residual, and add the fitted part with a
shrinkage between zero and two. The squared error does not rise, whatever
the data, the features and the decay are. -/
theorem a_block_fitted_by_ridge_regression_never_raises_the_squared_error
    {Weights Data : Type*}
    [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    [NormedAddCommGroup Data] [InnerProductSpace ℝ Data]
    (features : Weights →ₗ[ℝ] Data)
    (residual : Data)
    {decay : ℝ}
    (decay_nonneg : 0 ≤ decay)
    (solved : Weights)
    (normal_equations :
      ∀ direction,
        inner ℝ (residual - features solved) (features direction)
          = decay * inner ℝ solved direction)
    {shrinkage : ℝ}
    (shrinkage_nonneg : 0 ≤ shrinkage)
    (shrinkage_le_two : shrinkage ≤ 2) :
    ‖residual - shrinkage • features solved‖ ^ 2 ≤ ‖residual‖ ^ 2 := by
  have lowered :=
    a_stage_takes_shrinkage_times_two_minus_shrinkage_of_its_size_off_the_squared_error residual (features solved)
      (what_ridge_regression_fits_lies_inside_the_residual features residual decay_nonneg
        solved normal_equations)
      shrinkage_nonneg
  have the_drop_is_not_negative :
      0 ≤ shrinkage * (2 - shrinkage) * ‖features solved‖ ^ 2 :=
    mul_nonneg (mul_nonneg shrinkage_nonneg (by linarith)) (sq_nonneg _)
  linarith

/-! ## 3. Keeping the slope promise -/

/-- **A matrix divided by its norm when above one does not stretch.** -/
theorem a_matrix_divided_by_its_norm_when_above_one_does_not_stretch
    {Matrices : Type*} [NormedAddCommGroup Matrices] [NormedSpace ℝ Matrices]
    (solved : Matrices) :
    ‖(1 / max 1 ‖solved‖) • solved‖ ≤ 1 := by
  have cap_pos : 0 < max 1 ‖solved‖ := lt_of_lt_of_le one_pos (le_max_left _ _)
  rw [norm_smul, Real.norm_of_nonneg (by positivity), one_div, inv_mul_le_iff₀ cap_pos,
    mul_one]
  exact le_max_right _ _

/-- **The shrinkage of a capped block is between zero and its scale.** A
block adds `scale` times the capped matrix, which is `scale / max(1, norm)`
times the solved one. That shrinkage is at most the scale, so with a scale of
at most two the block cannot raise the error. -/
theorem the_shrinkage_of_a_capped_block_is_between_zero_and_its_scale
    (scale solved_norm : ℝ)
    (scale_nonneg : 0 ≤ scale) :
    let shrinkage := scale / max 1 solved_norm
    0 ≤ shrinkage ∧ shrinkage ≤ scale := by
  intro shrinkage
  have cap_pos : 0 < max 1 solved_norm := lt_of_lt_of_le one_pos (le_max_left _ _)
  refine ⟨div_nonneg scale_nonneg cap_pos.le, ?_⟩
  show scale / max 1 solved_norm ≤ scale
  rw [div_le_iff₀ cap_pos]
  have := mul_le_mul_of_nonneg_left (le_max_left 1 solved_norm) scale_nonneg
  linarith

/-! ## 4. The budget, read from the data -/

/-- **The budget the data needs.** A stack with a slope budget, under a
readout that is at most `readout_slope` steep, gives two inputs their two
labels only if `readout_slope × e ^ budget × input distance` is at least the
distance of the labels. So the least budget that can fit a training set is
read from the set before training: the logarithm of the largest
`label distance / (readout_slope × input distance)` over its pairs. -/
theorem a_stack_with_a_slope_budget_fits_two_examples_only_if_e_to_the_budget_covers_their_rise_over_their_distance
    {Space Label : Type*} [NormedAddCommGroup Space] [PseudoMetricSpace Label]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    {readout : Space → Label}
    {readout_slope : ℝ≥0}
    (readout_is_no_steeper : LipschitzWith readout_slope readout)
    {input other_input : Space} {label other_label : Label}
    (the_model_fits_the_first :
      readout (RUN_RESIDUAL_LAYERS branches layer_count input) = label)
    (the_model_fits_the_second :
      readout (RUN_RESIDUAL_LAYERS branches layer_count other_input) = other_label) :
    dist label other_label
      ≤ readout_slope * Real.exp budget * dist input other_input := by
  have stack_is_no_steeper :=
    a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget
      layer_count layer_count_pos each_branch_has_its_share
  have model_is_no_steeper :
      LipschitzWith (readout_slope * Real.toNNReal (Real.exp budget))
        (readout ∘ RUN_RESIDUAL_LAYERS branches layer_count) :=
    readout_is_no_steeper.comp stack_is_no_steeper
  have needed :=
    fitting_two_examples_needs_a_slope_of_their_rise_over_their_distance
      model_is_no_steeper the_model_fits_the_first the_model_fits_the_second
  rwa [NNReal.coe_mul, Real.coe_toNNReal _ (Real.exp_pos _).le] at needed

end SquigglyLine
