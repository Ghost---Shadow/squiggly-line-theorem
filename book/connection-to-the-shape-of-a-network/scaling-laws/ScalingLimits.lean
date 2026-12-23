/-
# Scaling laws: the cube only, random inputs, and the lower limit

`ScalingLaws.lean` proves the law for the data on a grid, with slope limits on
the whole space. This file adds three things.

## The argument, in plain English

1. **Slope limits on the cube only**
   (`a_model_that_fits_a_grid_with_slopes_on_the_cube_is_within_the_two_slopes_over_twice_the_grid_size`).
   The proof of the law only ever compares a point of the cube with a grid
   point, which is also in the cube. So the slope limits are needed only there.

2. **The lower limit**
   (`no_method_beats_the_slope_over_twice_the_grid_size_on_the_worst_target`).
   Cut every side of the cube into `grid_size` parts, with more small cubes
   than there are training inputs. The open balls of radius
   `1 / (2 × grid_size)` round the middles do not overlap, so one of them holds
   no training input. Put a cone of the given slope on that middle: it is zero
   at every training input and `slope / (2 × grid_size)` high at the middle.
   Its mirror image has the same labels. A method sees only the labels, so it
   answers the same for both, and it is off by at least the height of the cone
   on one of them. No method beats the power `1 / dimension` for the worst
   target.

3. **Random inputs**
   (`random_inputs_leave_a_point_far_from_all_of_them_with_share_at_most_cells_times_missing`).
   Draw `count` inputs independently and uniformly in the cube. A small cube of
   side `1 / grid_size` holds one draw with chance `1 / grid_size ^ dimension`,
   so it is missed by all of them with chance that of a miss, to the power
   `count`. There are `grid_size ^ dimension` small cubes, so the chance that
   any is empty is at most the number of cubes times that. When none is empty,
   every point of the cube is within `1 / grid_size` of a draw, and the model
   is within `(model slope + target slope) / grid_size` of the target.

The distance is the largest difference over the coordinates.
-/
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import «connection-to-the-shape-of-a-network».«scaling-laws».ScalingLaws

namespace SquigglyLine

open NNReal ENNReal MeasureTheory

/-! ## 1. Slope limits on the cube only -/

/-- The unit cube: every coordinate from 0 to 1. -/
noncomputable def UNIT_CUBE (dimension : ℕ) : Set (Fin dimension → ℝ) :=
  {point | ∀ coordinate, 0 ≤ point coordinate ∧ point coordinate ≤ 1}

/-- A grid point is in the unit cube. -/
theorem a_grid_point_is_in_the_unit_cube
    {dimension : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size)
    (indices : Fin dimension → Fin grid_size) :
    GET_GRID_POINT grid_size indices ∈ UNIT_CUBE dimension := by
  intro coordinate
  have size_pos : (0 : ℝ) < grid_size := by exact_mod_cast grid_size_pos
  have index_below : ((indices coordinate : ℕ) : ℝ) + 1 ≤ grid_size := by
    exact_mod_cast (indices coordinate).isLt
  unfold GET_GRID_POINT
  refine ⟨by positivity, ?_⟩
  rw [div_le_one (by positivity)]
  linarith

/-- **The law for the data with slope limits on the cube only.** The model and
the target need their slope limits only on the unit cube. -/
theorem a_model_that_fits_a_grid_with_slopes_on_the_cube_is_within_the_two_slopes_over_twice_the_grid_size
    {dimension : ℕ}
    (grid_size : ℕ)
    (grid_size_pos : 0 < grid_size)
    {model target : (Fin dimension → ℝ) → ℝ}
    {model_slope target_slope : ℝ≥0}
    (model_is_no_steeper_on_the_cube : LipschitzOnWith model_slope model (UNIT_CUBE dimension))
    (target_is_no_steeper_on_the_cube : LipschitzOnWith target_slope target (UNIT_CUBE dimension))
    (the_model_fits_the_grid :
      ∀ indices : Fin dimension → Fin grid_size,
        model (GET_GRID_POINT grid_size indices) = target (GET_GRID_POINT grid_size indices))
    (new_input : Fin dimension → ℝ)
    (new_input_is_in_the_cube : new_input ∈ UNIT_CUBE dimension) :
    |model new_input - target new_input|
      ≤ (model_slope + target_slope) / (2 * grid_size) := by
  obtain ⟨indices, the_grid_point_is_near⟩ :=
    every_point_of_the_unit_cube_is_within_half_a_step_of_a_grid_point
      grid_size grid_size_pos new_input new_input_is_in_the_cube
  have grid_point_in_cube := a_grid_point_is_in_the_unit_cube grid_size grid_size_pos indices
  have model_moves := model_is_no_steeper_on_the_cube.dist_le_mul
    new_input new_input_is_in_the_cube _ grid_point_in_cube
  have target_moves := target_is_no_steeper_on_the_cube.dist_le_mul
    new_input new_input_is_in_the_cube _ grid_point_in_cube
  rw [Real.dist_eq] at model_moves target_moves
  rw [the_model_fits_the_grid indices] at model_moves
  have model_bounds := abs_le.mp model_moves
  have target_bounds := abs_le.mp target_moves
  have near := mul_le_mul_of_nonneg_left the_grid_point_is_near
    (add_nonneg model_slope.coe_nonneg target_slope.coe_nonneg)
  have split :
      ((model_slope : ℝ) + target_slope) / (2 * grid_size)
        = ((model_slope : ℝ) + target_slope) * (1 / (2 * grid_size)) := by ring
  rw [split, abs_le]
  constructor <;> nlinarith [model_bounds.1, model_bounds.2, target_bounds.1, target_bounds.2]

/-! ## 2. The lower limit -/

/-- Two different grid points are at least one step apart. -/
theorem two_different_grid_points_are_at_least_one_step_apart
    {dimension : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size)
    {indices other_indices : Fin dimension → Fin grid_size}
    (they_differ : indices ≠ other_indices) :
    1 / (grid_size : ℝ)
      ≤ dist (GET_GRID_POINT grid_size indices) (GET_GRID_POINT grid_size other_indices) := by
  have size_pos : (0 : ℝ) < grid_size := by exact_mod_cast grid_size_pos
  obtain ⟨coordinate, differ_here⟩ := Function.ne_iff.mp they_differ
  refine le_trans ?_ (dist_le_pi_dist _ _ coordinate)
  have indices_one_apart :
      (1 : ℝ) ≤ |((indices coordinate : ℕ) : ℝ) - ((other_indices coordinate : ℕ) : ℝ)| := by
    have values_differ : ((indices coordinate : ℕ) : ℤ) - (other_indices coordinate : ℕ) ≠ 0 := by
      intro same
      exact differ_here (Fin.ext (by omega))
    have := Int.one_le_abs values_differ
    exact_mod_cast this
  have gap :
      GET_GRID_POINT grid_size indices coordinate
          - GET_GRID_POINT grid_size other_indices coordinate
        = (((indices coordinate : ℕ) : ℝ) - ((other_indices coordinate : ℕ) : ℝ)) / grid_size := by
    unfold GET_GRID_POINT
    field_simp
    ring
  rw [Real.dist_eq, gap, abs_div, abs_of_pos size_pos]
  exact div_le_div_of_nonneg_right indices_one_apart size_pos.le

/-- **With more small cubes than training inputs, one middle is far from all
of them.** -/
theorem with_more_grid_points_than_inputs_one_grid_point_is_half_a_step_from_every_input
    {dimension count : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size)
    (fewer_inputs_than_cells : count < grid_size ^ dimension)
    (inputs : Fin count → Fin dimension → ℝ) :
    ∃ indices : Fin dimension → Fin grid_size,
      ∀ sample, 1 / (2 * grid_size) ≤ dist (GET_GRID_POINT grid_size indices) (inputs sample) := by
  by_contra none_is_far
  push Not at none_is_far
  choose nearby is_near using none_is_far
  have no_sharing : Function.Injective nearby := by
    intro indices other_indices same_input
    by_contra differ
    have apart := two_different_grid_points_are_at_least_one_step_apart
      grid_size grid_size_pos differ
    have first := is_near indices
    have second := is_near other_indices
    rw [← same_input] at second
    have through := dist_triangle_right (GET_GRID_POINT grid_size indices)
      (GET_GRID_POINT grid_size other_indices) (inputs (nearby indices))
    have halves : 1 / (2 * (grid_size : ℝ)) + 1 / (2 * grid_size) = 1 / grid_size := by ring
    linarith
  have at_most := Fintype.card_le_of_injective nearby no_sharing
  rw [the_grid_has_grid_size_to_the_dimension_points, Fintype.card_fin] at at_most
  omega

/-- A cone of height `slope × radius` on `peak`, flat zero further than
`radius` away. -/
noncomputable def CONE {dimension : ℕ} (slope : ℝ≥0) (radius : ℝ)
    (peak point : Fin dimension → ℝ) : ℝ :=
  slope * max (radius - dist point peak) 0

/-- The cone is at most `slope` steep. -/
theorem a_cone_is_no_steeper_than_its_slope
    {dimension : ℕ} (slope : ℝ≥0) (radius : ℝ) (peak : Fin dimension → ℝ) :
    LipschitzWith slope (CONE slope radius peak) := by
  refine LipschitzWith.of_dist_le_mul fun point other_point => ?_
  have height_moves :
      |max (radius - dist point peak) 0 - max (radius - dist other_point peak) 0|
        ≤ dist point other_point := by
    refine (abs_max_sub_max_le_abs _ _ _).trans ?_
    have gap : radius - dist point peak - (radius - dist other_point peak)
        = dist other_point peak - dist point peak := by ring
    rw [gap, abs_sub_comm]
    exact abs_dist_sub_le _ _ _
  rw [Real.dist_eq, CONE, CONE, ← mul_sub, abs_mul, abs_of_nonneg slope.coe_nonneg]
  exact mul_le_mul_of_nonneg_left height_moves slope.coe_nonneg

/-- **No method beats the slope over twice the grid size on the worst target.**
Take any `count` training inputs and any way of turning their labels into a
model. If `count` is less than `grid_size ^ dimension`, there is a target of
slope at most `slope` and a point of the cube where the model is off by at
least `slope / (2 × grid_size)`. -/
theorem no_method_beats_the_slope_over_twice_the_grid_size_on_the_worst_target
    {dimension count : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size)
    (fewer_inputs_than_cells : count < grid_size ^ dimension)
    (inputs : Fin count → Fin dimension → ℝ)
    (slope : ℝ≥0)
    (method : (Fin count → ℝ) → (Fin dimension → ℝ) → ℝ) :
    ∃ target : (Fin dimension → ℝ) → ℝ, LipschitzWith slope target ∧
      ∃ new_input ∈ UNIT_CUBE dimension,
        (slope : ℝ) / (2 * grid_size)
          ≤ |method (fun sample => target (inputs sample)) new_input - target new_input| := by
  obtain ⟨indices, far_from_every_input⟩ :=
    with_more_grid_points_than_inputs_one_grid_point_is_half_a_step_from_every_input
      grid_size grid_size_pos fewer_inputs_than_cells inputs
  set peak := GET_GRID_POINT grid_size indices with peak_def
  set up := CONE slope (1 / (2 * grid_size)) peak with up_def
  have up_is_steep : LipschitzWith slope up := a_cone_is_no_steeper_than_its_slope _ _ _
  have down_is_steep : LipschitzWith slope (-up) := up_is_steep.neg
  have up_labels : (fun sample => up (inputs sample)) = fun _ => 0 := by
    funext sample
    have far := far_from_every_input sample
    rw [dist_comm] at far
    show (slope : ℝ) * max (1 / (2 * grid_size) - dist (inputs sample) peak) 0 = 0
    rw [max_eq_right (sub_nonpos.mpr far), mul_zero]
  have down_labels : (fun sample => (-up) (inputs sample)) = fun _ => 0 := by
    funext sample
    have := congrFun up_labels sample
    simp only [Pi.neg_apply]
    rw [this, neg_zero]
  have height : up peak = (slope : ℝ) / (2 * grid_size) := by
    have nonneg : (0 : ℝ) ≤ 1 / (2 * grid_size) := by positivity
    simp only [up_def, CONE, dist_self, sub_zero, max_eq_left nonneg]
    ring
  have peak_in_cube : peak ∈ UNIT_CUBE dimension :=
    a_grid_point_is_in_the_unit_cube grid_size grid_size_pos indices
  have height_nonneg : (0 : ℝ) ≤ (slope : ℝ) / (2 * grid_size) := by positivity
  by_cases below : method (fun _ => 0) peak ≤ 0
  · refine ⟨up, up_is_steep, peak, peak_in_cube, ?_⟩
    rw [up_labels, height, abs_sub_comm]
    exact le_trans (by linarith) (le_abs_self _)
  · refine ⟨-up, down_is_steep, peak, peak_in_cube, ?_⟩
    rw [down_labels, Pi.neg_apply, height, sub_neg_eq_add]
    exact le_trans (by linarith [not_le.mp below]) (le_abs_self _)

/-! ## 3. Random inputs -/

/-- The uniform distribution on the unit cube. -/
noncomputable def UNIFORM_ON_CUBE (dimension : ℕ) : Measure (Fin dimension → ℝ) :=
  Measure.pi fun _ => volume.restrict (Set.Icc (0 : ℝ) 1)

instance (dimension : ℕ) : IsProbabilityMeasure (UNIFORM_ON_CUBE dimension) := by
  have : IsProbabilityMeasure (volume.restrict (Set.Icc (0 : ℝ) 1)) :=
    ⟨by simp⟩
  unfold UNIFORM_ON_CUBE
  infer_instance

/-- The small cube with the given index in every coordinate. -/
noncomputable def GRID_CELL {dimension : ℕ} (grid_size : ℕ)
    (indices : Fin dimension → Fin grid_size) : Set (Fin dimension → ℝ) :=
  Set.univ.pi fun coordinate =>
    Set.Icc (((indices coordinate : ℕ) : ℝ) / grid_size)
      ((((indices coordinate : ℕ) : ℝ) + 1) / grid_size)

/-- A draw lands in a given small cube with chance `(1 / grid_size) ^ dimension`. -/
theorem a_uniform_draw_lands_in_a_cell_with_chance_one_over_the_number_of_cells
    {dimension : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size)
    (indices : Fin dimension → Fin grid_size) :
    UNIFORM_ON_CUBE dimension (GRID_CELL grid_size indices)
      = ENNReal.ofReal (1 / grid_size) ^ dimension := by
  have size_pos : (0 : ℝ) < grid_size := by exact_mod_cast grid_size_pos
  have each_side : ∀ coordinate,
      volume.restrict (Set.Icc (0 : ℝ) 1)
          (Set.Icc (((indices coordinate : ℕ) : ℝ) / grid_size)
            ((((indices coordinate : ℕ) : ℝ) + 1) / grid_size))
        = ENNReal.ofReal (1 / grid_size) := by
    intro coordinate
    have index_below : ((indices coordinate : ℕ) : ℝ) + 1 ≤ grid_size := by
      exact_mod_cast (indices coordinate).isLt
    have inside :
        Set.Icc (((indices coordinate : ℕ) : ℝ) / grid_size)
            ((((indices coordinate : ℕ) : ℝ) + 1) / grid_size) ⊆ Set.Icc (0 : ℝ) 1 := by
      refine Set.Icc_subset_Icc (by positivity) ?_
      rw [div_le_one size_pos]
      exact index_below
    rw [Measure.restrict_apply measurableSet_Icc, Set.inter_eq_left.mpr inside,
      Real.volume_Icc]
    congr 1
    ring
  unfold UNIFORM_ON_CUBE GRID_CELL
  rw [Measure.pi_pi]
  simp only [each_side, Finset.prod_const, Finset.card_univ, Fintype.card_fin]

/-- **Two points of one small cube are within its side of each other.** -/
theorem two_points_of_a_cell_are_within_one_step
    {dimension : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size)
    (indices : Fin dimension → Fin grid_size)
    {point other_point : Fin dimension → ℝ}
    (point_in : point ∈ GRID_CELL grid_size indices)
    (other_in : other_point ∈ GRID_CELL grid_size indices) :
    dist point other_point ≤ 1 / grid_size := by
  rw [dist_pi_le_iff (by positivity)]
  intro coordinate
  have first := point_in coordinate (Set.mem_univ _)
  have second := other_in coordinate (Set.mem_univ _)
  have side :
      (((indices coordinate : ℕ) : ℝ) + 1) / grid_size
        - ((indices coordinate : ℕ) : ℝ) / grid_size = 1 / grid_size := by ring
  rw [Real.dist_eq, abs_le]
  constructor <;> linarith [first.1, first.2, second.1, second.2]

/-- Every point of the cube is in some small cube. -/
theorem every_point_of_the_unit_cube_is_in_a_cell
    {dimension : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size)
    (point : Fin dimension → ℝ) (point_in : point ∈ UNIT_CUBE dimension) :
    ∃ indices : Fin dimension → Fin grid_size, point ∈ GRID_CELL grid_size indices := by
  have size_pos : (0 : ℝ) < grid_size := by exact_mod_cast grid_size_pos
  obtain ⟨indices, near⟩ :=
    every_point_of_the_unit_cube_is_within_half_a_step_of_a_grid_point
      grid_size grid_size_pos point point_in
  refine ⟨indices, fun coordinate _ => ?_⟩
  have here := (dist_le_pi_dist point (GET_GRID_POINT grid_size indices) coordinate).trans near
  rw [Real.dist_eq, abs_le] at here
  unfold GET_GRID_POINT at here
  have low :
      (2 * ((indices coordinate : ℕ) : ℝ) + 1) / (2 * grid_size) - 1 / (2 * grid_size)
        = ((indices coordinate : ℕ) : ℝ) / grid_size := by field_simp; ring
  have high :
      (2 * ((indices coordinate : ℕ) : ℝ) + 1) / (2 * grid_size) + 1 / (2 * grid_size)
        = (((indices coordinate : ℕ) : ℝ) + 1) / grid_size := by field_simp; ring
  constructor <;> linarith [here.1, here.2]

/-- **The law for random inputs.** Draw `count` inputs independently and
uniformly in the cube. The chance that some point of the cube is farther than
`1 / grid_size` from all of them is at most
`cells × (1 - 1 / cells) ^ count`, with `cells = grid_size ^ dimension`. -/
theorem random_inputs_leave_a_point_far_from_all_of_them_with_share_at_most_cells_times_missing
    {dimension count : ℕ} (grid_size : ℕ) (grid_size_pos : 0 < grid_size) :
    let draws := Measure.pi fun _ : Fin count => UNIFORM_ON_CUBE dimension
    let cells := grid_size ^ dimension
    let miss  := 1 - ENNReal.ofReal (1 / grid_size) ^ dimension
    draws {inputs | ∃ point ∈ UNIT_CUBE dimension,
        ∀ sample, 1 / (grid_size : ℝ) < dist point (inputs sample)}
      ≤ cells * miss ^ count := by
  intro draws cells miss
  have bad_is_inside_an_empty_cell :
      {inputs : Fin count → Fin dimension → ℝ | ∃ point ∈ UNIT_CUBE dimension,
          ∀ sample, 1 / (grid_size : ℝ) < dist point (inputs sample)}
        ⊆ ⋃ indices : Fin dimension → Fin grid_size,
            Set.univ.pi fun _ : Fin count => (GRID_CELL grid_size indices)ᶜ := by
    rintro inputs ⟨point, point_in, far⟩
    obtain ⟨indices, in_cell⟩ :=
      every_point_of_the_unit_cube_is_in_a_cell grid_size grid_size_pos point point_in
    refine Set.mem_iUnion.mpr ⟨indices, fun sample _ sample_in => ?_⟩
    exact absurd (two_points_of_a_cell_are_within_one_step grid_size grid_size_pos
      indices in_cell sample_in) (not_le.mpr (far sample))
  have one_cell_empty : ∀ indices : Fin dimension → Fin grid_size,
      draws (Set.univ.pi fun _ : Fin count => (GRID_CELL grid_size indices)ᶜ) = miss ^ count := by
    intro indices
    have cell_measurable : MeasurableSet (GRID_CELL grid_size indices) :=
      MeasurableSet.univ_pi fun _ => measurableSet_Icc
    simp only [draws, Measure.pi_pi, Finset.prod_const, Finset.card_univ, Fintype.card_fin]
    rw [prob_compl_eq_one_sub cell_measurable,
      a_uniform_draw_lands_in_a_cell_with_chance_one_over_the_number_of_cells
        grid_size grid_size_pos indices]
  calc draws {inputs | ∃ point ∈ UNIT_CUBE dimension,
          ∀ sample, 1 / (grid_size : ℝ) < dist point (inputs sample)}
      ≤ draws (⋃ indices : Fin dimension → Fin grid_size,
          Set.univ.pi fun _ : Fin count => (GRID_CELL grid_size indices)ᶜ) :=
        measure_mono bad_is_inside_an_empty_cell
    _ ≤ ∑ indices : Fin dimension → Fin grid_size,
          draws (Set.univ.pi fun _ : Fin count => (GRID_CELL grid_size indices)ᶜ) :=
        measure_iUnion_fintype_le _ _
    _ = cells * miss ^ count := by
        simp [one_cell_empty, cells]

/-- **When every point has a draw within a step, the model is within the two
slopes over the grid size.** The second half of the law for random inputs. -/
theorem a_model_that_fits_inputs_within_a_step_of_every_point_is_within_the_two_slopes_over_the_grid_size
    {dimension count : ℕ} (grid_size : ℕ)
    {model target : (Fin dimension → ℝ) → ℝ}
    {model_slope target_slope : ℝ≥0}
    (model_is_no_steeper : LipschitzWith model_slope model)
    (target_is_no_steeper : LipschitzWith target_slope target)
    (inputs : Fin count → Fin dimension → ℝ)
    (the_model_fits : ∀ sample, model (inputs sample) = target (inputs sample))
    (new_input : Fin dimension → ℝ)
    (some_input_is_near : ∃ sample, dist new_input (inputs sample) ≤ 1 / (grid_size : ℝ)) :
    |model new_input - target new_input| ≤ (model_slope + target_slope) / grid_size := by
  obtain ⟨sample, near⟩ := some_input_is_near
  refine (error_on_a_new_input_is_at_most_the_two_slopes_times_the_distance_to_a_fitted_example
    model_is_no_steeper target_is_no_steeper new_input (inputs sample)
    (the_model_fits sample)).trans ?_
  have := mul_le_mul_of_nonneg_left near
    (add_nonneg model_slope.coe_nonneg target_slope.coe_nonneg)
  rwa [mul_one_div] at this

end SquigglyLine
