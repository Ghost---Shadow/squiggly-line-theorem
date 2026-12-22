/-
The slope sandwich.

For a model whose slope is never more than `slope_limit`, the two distances
control each other:

    vertical_error / √(1 + slope_limit²)  ≤  nearest_distance  ≤  vertical_error

So a line can be much nearer to the data than its vertical error only if it
is steep. Squiggliness buys nearness with slope and with nothing else.

Theorems:

* `nearest_distance_is_at_most_vertical_distance`   the line is never further than straight up
                                  or down;
* `vertical_error_is_at_most_stretch_times_nearest_distance`  the vertical error is at most
                                  `√(1 + slope_limit²)` times the distance.
-/
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Topology.MetricSpace.Lipschitz
import «the-squiggly-line-theorem».«two-distances».Defs

namespace SquigglyLine

open NNReal

/-- The steepest a model is allowed to be: a number that is not negative. -/
abbrev SlopeLimit := ℝ≥0

variable {Inputs : Type*} [SeminormedAddCommGroup Inputs] {model : Model Inputs}

/-- The line is never further away than the vertical error. -/
theorem nearest_distance_is_at_most_vertical_distance
    (model : Model Inputs)
    (data_point : DataPoint Inputs) :
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let vertical_error   := GET_VERTICAL_ERROR model data_point  -- straight up or down is one way to reach the line
    nearest_distance ≤ vertical_error := by
  unfold_named_pieces
  -- The point of the line directly above or below the data point.
  let footpoint :=
    EMBED_DATA_POINT (GET_INPUT data_point, model (GET_INPUT data_point))
  calc GET_NEAREST_DISTANCE model data_point
      ≤ dist (EMBED_DATA_POINT data_point) footpoint :=
        Metric.infDist_le_dist_of_mem (footpoint_is_on_the_line model data_point)
    _ = GET_VERTICAL_ERROR model data_point := by
        simp [footpoint, distance_between_data_points_is_by_pythagoras, GET_RESIDUAL_LOSS, Real.dist_eq,
          Real.sqrt_sq_eq_abs]

/-- Cauchy–Schwarz in the plane, in the form that the lower bound needs. -/
private theorem cauchy_schwarz_in_the_plane
    (across up slope : ℝ) :
    let climb_plus_drop := up + slope * across
    let steepness       := √(1 + slope ^ 2)       -- length of the step (1, slope)
    let step_length     := √(across ^ 2 + up ^ 2)  -- length of the step (across, up)
    climb_plus_drop ≤ steepness * step_length := by
  unfold_named_pieces
  rw [← Real.sqrt_mul (by positivity)]
  exact Real.le_sqrt_of_sq_le (by nlinarith [sq_nonneg (slope * up - across)])

/-- The vertical error is at most `√(1 + slope_limit²)` times the distance to
the line. -/
theorem vertical_error_is_at_most_stretch_times_nearest_distance
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (data_point : DataPoint Inputs) :
    let vertical_error   := GET_VERTICAL_ERROR model data_point
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let stretch          := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * nearest_distance := by
  unfold_named_pieces
  have stretch_pos : 0 < √(1 + (slope_limit : ℝ) ^ 2) := by positivity
  rw [← div_le_iff₀' stretch_pos]
  -- It is enough to compare with every point of the line, one at a time.
  refine (Metric.le_infDist ⟨_, footpoint_is_on_the_line model data_point⟩).2 ?_
  rintro _ ⟨input, rfl⟩
  rw [div_le_iff₀' stretch_pos, distance_between_data_points_is_by_pythagoras]
  -- Go straight to the line at `input`, then follow the line back. The line
  -- climbs at most `slope_limit` per unit, so the detour is bounded.
  calc GET_VERTICAL_ERROR model data_point
      = dist data_point.2 (model data_point.1) := (Real.dist_eq _ _).symm
    _ ≤ dist data_point.2 (model input)
          + dist (model input) (model data_point.1) := dist_triangle _ _ _
    _ ≤ dist data_point.2 (model input)
          + slope_limit * dist data_point.1 input := by
        gcongr
        exact dist_comm input data_point.1 ▸
          slope_is_bounded.dist_le_mul input data_point.1
    _ ≤ √(1 + (slope_limit : ℝ) ^ 2)
          * √(dist data_point.1 input ^ 2
              + dist data_point.2 (model input) ^ 2) :=
        cauchy_schwarz_in_the_plane _ _ _

/-! ### A straight line reaches the right side of the sandwich

In plain English. For the model `slope * input + intercept` the nearest
distance is exactly the vertical error divided by `√(1 + slope²)`. The right
side of the sandwich says it is at least that, because a straight line has the
slope limit `|slope|`. It is at most that because one point of the line is that
close: the foot of the perpendicular, at the input
`input + slope * error / (1 + slope²)`, where `error` is the label minus the
model's output. So the constant `√(1 + slope_limit²)` of the sandwich cannot be
made smaller. -/

/-- **For a straight line the nearest distance is the vertical error over
`√(1 + slope²)`.** -/
theorem for_a_straight_line_the_nearest_distance_is_the_vertical_error_over_the_stretch
    (slope intercept : ℝ)
    (data_point : DataPoint ℝ) :
    let line : Model ℝ   := fun input => slope * input + intercept
    let vertical_error   := GET_VERTICAL_ERROR line data_point
    let nearest_distance := GET_NEAREST_DISTANCE line data_point
    let stretch          := √(1 + slope ^ 2)  -- Pythagoras: 1 across, slope up
    nearest_distance = vertical_error / stretch := by
  intro line vertical_error nearest_distance stretch
  have stretch_pos : 0 < √(1 + slope ^ 2) := by positivity
  apply le_antisymm
  · -- One point of the line is that close: the foot of the perpendicular.
    let foot_input : ℝ :=
      data_point.1 + slope * (data_point.2 - (slope * data_point.1 + intercept)) / (1 + slope ^ 2)
    have the_foot_is_on_the_line :
        EMBED_DATA_POINT (foot_input, line foot_input) ∈ GET_GRAPH line := ⟨foot_input, rfl⟩
    refine (Metric.infDist_le_dist_of_mem the_foot_is_on_the_line).trans ?_
    have pythagoras := distance_between_data_points_is_by_pythagoras (Inputs := ℝ)
      data_point (foot_input, line foot_input)
    simp only [GET_INPUT, GET_LABEL] at pythagoras
    rw [pythagoras, Real.dist_eq, Real.dist_eq, sq_abs, sq_abs]
    have squared_distance_to_the_foot :
        (data_point.1 - foot_input) ^ 2 + (data_point.2 - line foot_input) ^ 2
          = (data_point.2 - (slope * data_point.1 + intercept)) ^ 2 / (1 + slope ^ 2) := by
      simp only [foot_input, line]
      field_simp
      ring
    rw [squared_distance_to_the_foot, Real.sqrt_div' _ (by positivity), Real.sqrt_sq_eq_abs]
    exact le_refl _
  · -- The right side of the sandwich, for the slope limit `|slope|`.
    have the_line_has_a_slope_limit : LipschitzWith (Real.nnabs slope) line := by
      refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
      simp only [line, Real.dist_eq, Real.coe_nnabs]
      rw [show slope * input + intercept - (slope * other_input + intercept)
          = slope * (input - other_input) by ring, abs_mul]
    have right_side :=
      vertical_error_is_at_most_stretch_times_nearest_distance the_line_has_a_slope_limit
        data_point
    simp only [Real.coe_nnabs, sq_abs] at right_side
    rw [div_le_iff₀' stretch_pos]
    exact right_side

end SquigglyLine
