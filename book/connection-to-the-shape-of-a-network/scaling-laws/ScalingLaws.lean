/-
# Scaling laws: how the error must fall with the data

A scaling law says how the error of a model falls as the data, the model or
the training grows: `error ≈ constant × size ^ (-exponent)`. This file proves
the law for the data, for any model with a slope limit, and gives its
exponent: one over the dimension of the inputs.

The standard names: a neural scaling law, the rate of nearest-neighbour
(nonparametric) regression for a Lipschitz target, the curse of
dimensionality, a covering number.

## The argument, in plain English

1. **A new input is no worse than its nearest fitted example allows**
   (`error_on_a_new_input_is_at_most_the_two_slopes_times_the_distance_to_a_fitted_example`).
   The model fits a training input exactly. Walk from it to the new input.
   The model changes by at most its slope times the distance, and so does the
   target. So their difference at the new input is at most the two slopes
   added, times the distance. This is the picture of the book: the vertical
   error is at most a slope times a horizontal distance.

2. **A grid leaves no point further than half a step**
   (`every_point_of_the_unit_interval_is_within_half_a_step_of_a_grid_point`,
   `every_point_of_the_unit_cube_is_within_half_a_step_of_a_grid_point`). Cut
   each side of the cube into `grid_size` equal parts and put a training
   input at the middle of each small cube. Every point lies in one small
   cube, within `1 / (2 × grid_size)` of its middle in every coordinate.

3. **The count** (`the_grid_has_grid_size_to_the_dimension_points`). That
   grid has `grid_size ^ dimension` points.

4. **The law**
   (`a_model_that_fits_a_grid_is_within_the_two_slopes_over_twice_the_grid_size`).
   Put 1 and 2 together: with `count = grid_size ^ dimension` training
   inputs the error is at most `(model slope + target slope) / (2 ×
   grid_size)`, which is `(model slope + target slope) / (2 × count ^ (1 /
   dimension))`. The exponent of the data is one over the dimension.

5. **What a halving costs**
   (`halving_the_error_limit_needs_two_to_the_dimension_times_the_data`). To
   halve that limit the grid size doubles, and the count is multiplied by
   `2 ^ dimension`.

For a network with a slope budget the model slope is known before training
(`readout slope × e ^ budget`, in `SlopeBudget.lean`), and the target slope
is read from the data (`fitting_two_examples_needs_a_slope_of_their_rise_over_their_distance`).
So the law gives a number before any run.

The distance here is the largest difference over the coordinates (the
supremum distance), and the slopes are measured in it.

Where the other scaling laws of the book are: the split of a budget between
the model and the data is in `ComputeBudget.lean`
(`with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers`);
what depth buys is in `TentCloser.lean`
(`tent_layers_cover_within_one_over_two_to_the_layers`); what one more block
of training buys is in `StagewiseTraining.lean`
(`a_stage_takes_shrinkage_times_two_minus_shrinkage_of_its_size_off_the_squared_error`).
-/
import Mathlib.Algebra.Order.Floor.Semiring
import Mathlib.Topology.MetricSpace.Pseudo.Pi
import Mathlib.Topology.MetricSpace.Lipschitz
import Mathlib.Data.Fintype.BigOperators
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open NNReal

/-! ## 1. A new input and its nearest fitted example -/

/-- **A new input is no worse than its nearest fitted example allows.** If
the model and the target are each at most so steep, and the model fits the
target at a training input, their difference at any new input is at most the
two slopes added, times the distance to that training input. -/
theorem error_on_a_new_input_is_at_most_the_two_slopes_times_the_distance_to_a_fitted_example
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {model target : Inputs → ℝ}
    {model_slope target_slope : ℝ≥0}
    (model_is_no_steeper : LipschitzWith model_slope model)
    (target_is_no_steeper : LipschitzWith target_slope target)
    (new_input training_input : Inputs)
    (the_model_fits_the_training_input : model training_input = target training_input) :
    |model new_input - target new_input|
      ≤ (model_slope + target_slope) * dist new_input training_input := by
  have model_moves := model_is_no_steeper.dist_le_mul new_input training_input
  have target_moves := target_is_no_steeper.dist_le_mul new_input training_input
  rw [Real.dist_eq] at model_moves target_moves
  have model_bounds := abs_le.mp model_moves
  have target_bounds := abs_le.mp target_moves
  have expanded :
      ((model_slope : ℝ) + target_slope) * dist new_input training_input
        = model_slope * dist new_input training_input
          + target_slope * dist new_input training_input := by ring
  rw [expanded, abs_le]
  constructor <;> linarith [model_bounds.1, model_bounds.2, target_bounds.1, target_bounds.2]

/-! ## 2. A grid of training inputs -/

/-- **Every point of the unit interval is within half a step of a grid
point.** Cut the interval into `grid_size` equal parts and take the middle of
each: the points `(2 × index + 1) / (2 × grid_size)`. -/
theorem every_point_of_the_unit_interval_is_within_half_a_step_of_a_grid_point
    (grid_size : ℕ)
    (grid_size_pos : 0 < grid_size)
    (point : ℝ)
    (point_nonneg : 0 ≤ point)
    (point_le_one : point ≤ 1) :
    ∃ index : Fin grid_size,
      |point - (2 * (index : ℝ) + 1) / (2 * grid_size)| ≤ 1 / (2 * grid_size) := by
  have size_pos : (0 : ℝ) < grid_size := by exact_mod_cast grid_size_pos
  have twice_size_pos : (0 : ℝ) < 2 * grid_size := by positivity
  by_cases the_part_exists : ⌊(grid_size : ℝ) * point⌋₊ < grid_size
  · refine ⟨⟨⌊(grid_size : ℝ) * point⌋₊, the_part_exists⟩, ?_⟩
    have part_starts_below := Nat.floor_le (mul_nonneg size_pos.le point_nonneg)
    have part_ends_above := Nat.lt_floor_add_one ((grid_size : ℝ) * point)
    show |point - (2 * ((⌊(grid_size : ℝ) * point⌋₊ : ℕ) : ℝ) + 1) / (2 * grid_size)|
      ≤ 1 / (2 * grid_size)
    rw [abs_sub_le_iff]
    constructor
    · rw [sub_le_iff_le_add, ← add_div, le_div_iff₀ twice_size_pos]
      linarith
    · rw [sub_le_iff_le_add', div_le_iff₀ twice_size_pos, add_mul, one_div,
        inv_mul_cancel₀ twice_size_pos.ne']
      linarith
  · have the_floor_is_large : (grid_size : ℝ) ≤ ⌊(grid_size : ℝ) * point⌋₊ := by
      exact_mod_cast not_lt.mp the_part_exists
    have point_ge_one : 1 ≤ point := by
      have := the_floor_is_large.trans (Nat.floor_le (mul_nonneg size_pos.le point_nonneg))
      exact le_of_mul_le_mul_left (by linarith) size_pos
    have point_is_one : point = 1 := le_antisymm point_le_one point_ge_one
    refine ⟨⟨grid_size - 1, Nat.sub_lt grid_size_pos one_pos⟩, ?_⟩
    show |point - (2 * ((grid_size - 1 : ℕ) : ℝ) + 1) / (2 * grid_size)|
      ≤ 1 / (2 * grid_size)
    rw [point_is_one, Nat.cast_sub grid_size_pos, Nat.cast_one]
    have last_part :
        1 - (2 * ((grid_size : ℝ) - 1) + 1) / (2 * grid_size) = 1 / (2 * grid_size) := by
      field_simp
      ring
    rw [last_part, abs_of_pos (by positivity)]

/-- The grid point with the given index in every coordinate: the middle of a
small cube. Python: `(2 * indices + 1) / (2 * grid_size)`. -/
noncomputable def GET_GRID_POINT {dimension : ℕ} (grid_size : ℕ)
    (indices : Fin dimension → Fin grid_size) : Fin dimension → ℝ :=
  fun coordinate => (2 * ((indices coordinate : ℕ) : ℝ) + 1) / (2 * grid_size)

/-- **Every point of the unit cube is within half a step of a grid point**, in
every coordinate at once (the supremum distance). -/
theorem every_point_of_the_unit_cube_is_within_half_a_step_of_a_grid_point
    {dimension : ℕ}
    (grid_size : ℕ)
    (grid_size_pos : 0 < grid_size)
    (point : Fin dimension → ℝ)
    (point_is_in_the_cube : ∀ coordinate, 0 ≤ point coordinate ∧ point coordinate ≤ 1) :
    ∃ indices : Fin dimension → Fin grid_size,
      dist point (GET_GRID_POINT grid_size indices) ≤ 1 / (2 * grid_size) := by
  have in_each_coordinate := fun coordinate =>
    every_point_of_the_unit_interval_is_within_half_a_step_of_a_grid_point
      grid_size grid_size_pos (point coordinate)
      (point_is_in_the_cube coordinate).1 (point_is_in_the_cube coordinate).2
  choose indices each_is_near using in_each_coordinate
  refine ⟨indices, ?_⟩
  rw [dist_pi_le_iff (by positivity)]
  intro coordinate
  rw [Real.dist_eq]
  exact each_is_near coordinate

/-- **The grid has `grid_size ^ dimension` points.** -/
theorem the_grid_has_grid_size_to_the_dimension_points
    (dimension grid_size : ℕ) :
    Fintype.card (Fin dimension → Fin grid_size) = grid_size ^ dimension := by
  simp

/-! ## 3. The law -/

/-- **The scaling law for the data.** A model that is at most `model_slope`
steep and fits a target of slope at most `target_slope` on the grid of
`grid_size ^ dimension` points is within
`(model_slope + target_slope) / (2 × grid_size)` of the target everywhere on
the unit cube. With `count = grid_size ^ dimension` that is the two slopes
over `2 × count ^ (1 / dimension)`: the exponent of the data is one over the
dimension. -/
theorem a_model_that_fits_a_grid_is_within_the_two_slopes_over_twice_the_grid_size
    {dimension : ℕ}
    (grid_size : ℕ)
    (grid_size_pos : 0 < grid_size)
    {model target : (Fin dimension → ℝ) → ℝ}
    {model_slope target_slope : ℝ≥0}
    (model_is_no_steeper : LipschitzWith model_slope model)
    (target_is_no_steeper : LipschitzWith target_slope target)
    (the_model_fits_the_grid :
      ∀ indices : Fin dimension → Fin grid_size,
        model (GET_GRID_POINT grid_size indices) = target (GET_GRID_POINT grid_size indices))
    (new_input : Fin dimension → ℝ)
    (new_input_is_in_the_cube :
      ∀ coordinate, 0 ≤ new_input coordinate ∧ new_input coordinate ≤ 1) :
    |model new_input - target new_input|
      ≤ (model_slope + target_slope) / (2 * grid_size) := by
  obtain ⟨indices, the_grid_point_is_near⟩ :=
    every_point_of_the_unit_cube_is_within_half_a_step_of_a_grid_point
      grid_size grid_size_pos new_input new_input_is_in_the_cube
  have from_the_grid_point :=
    error_on_a_new_input_is_at_most_the_two_slopes_times_the_distance_to_a_fitted_example
      model_is_no_steeper target_is_no_steeper new_input (GET_GRID_POINT grid_size indices)
      (the_model_fits_the_grid indices)
  have slopes_nonneg : 0 ≤ (model_slope : ℝ) + target_slope :=
    add_nonneg model_slope.coe_nonneg target_slope.coe_nonneg
  calc |model new_input - target new_input|
      ≤ (model_slope + target_slope) * dist new_input (GET_GRID_POINT grid_size indices) :=
        from_the_grid_point
    _ ≤ (model_slope + target_slope) * (1 / (2 * grid_size)) :=
        mul_le_mul_of_nonneg_left the_grid_point_is_near slopes_nonneg
    _ = (model_slope + target_slope) / (2 * grid_size) := by ring

/-- **Halving the error limit needs `2 ^ dimension` times the data.** A grid
twice as fine has `2 ^ dimension` times as many points. -/
theorem halving_the_error_limit_needs_two_to_the_dimension_times_the_data
    (dimension grid_size : ℕ) :
    (2 * grid_size) ^ dimension = 2 ^ dimension * grid_size ^ dimension :=
  mul_pow 2 grid_size dimension

end SquigglyLine
