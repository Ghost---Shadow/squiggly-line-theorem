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
        Metric.infDist_le_dist_of_mem
          (footpoint_is_on_the_line model data_point)
    _ = GET_VERTICAL_ERROR model data_point := by
        simp [footpoint, distance_between_data_points_is_by_pythagoras,
          GET_RESIDUAL_LOSS, Real.dist_eq, Real.sqrt_sq_eq_abs]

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

/-- The foot of the perpendicular: one point of a straight line is as close as
the vertical error over `√(1 + slope²)`. -/
private theorem a_straight_line_is_within_the_vertical_error_over_the_stretch
    (slope intercept : ℝ)
    (data_point : DataPoint ℝ) :
    let line : Model ℝ   := fun input => slope * input + intercept
    let vertical_error   := GET_VERTICAL_ERROR line data_point
    let nearest_distance := GET_NEAREST_DISTANCE line data_point
    let stretch          := √(1 + slope ^ 2)  -- Pythagoras: 1 across, slope up
    nearest_distance ≤ vertical_error / stretch := by
  intro line vertical_error nearest_distance stretch
  -- `error` is the label minus the model's output at the data point's input.
  let error := data_point.2 - (slope * data_point.1 + intercept)
  let foot_input : ℝ := data_point.1 + slope * error / (1 + slope ^ 2)
  have the_foot_is_on_the_line :
      EMBED_DATA_POINT (foot_input, line foot_input) ∈ GET_GRAPH line :=
    ⟨foot_input, rfl⟩
  refine (Metric.infDist_le_dist_of_mem the_foot_is_on_the_line).trans ?_
  have pythagoras :=
    distance_between_data_points_is_by_pythagoras (Inputs := ℝ)
      data_point (foot_input, line foot_input)
  simp only [GET_INPUT, GET_LABEL] at pythagoras
  rw [pythagoras, Real.dist_eq, Real.dist_eq, sq_abs, sq_abs]
  have squared_distance_to_the_foot :
      (data_point.1 - foot_input) ^ 2 + (data_point.2 - line foot_input) ^ 2
        = error ^ 2 / (1 + slope ^ 2) := by
    simp only [foot_input, line, error]
    field_simp
    ring
  rw [squared_distance_to_the_foot, Real.sqrt_div' _ (by positivity),
    Real.sqrt_sq_eq_abs]
  exact le_refl _

/-- A straight line never climbs faster than the size of its slope. -/
private theorem a_straight_line_has_the_size_of_its_slope_as_a_slope_limit
    (slope intercept : ℝ) :
    let line : Model ℝ := fun input => slope * input + intercept
    LipschitzWith (Real.nnabs slope) line := by
  intro line
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  simp only [line, Real.dist_eq, Real.coe_nnabs]
  rw [show slope * input + intercept - (slope * other_input + intercept)
      = slope * (input - other_input) by ring, abs_mul]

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
    exact a_straight_line_is_within_the_vertical_error_over_the_stretch
      slope intercept data_point
  · -- The right side of the sandwich, for the slope limit `|slope|`.
    have right_side :=
      vertical_error_is_at_most_stretch_times_nearest_distance
        (a_straight_line_has_the_size_of_its_slope_as_a_slope_limit
          slope intercept)
        data_point
    simp only [Real.coe_nnabs, sq_abs] at right_side
    rw [div_le_iff₀' stretch_pos]
    exact right_side

/-! ### Two labels, on any metric space

In plain English. A model with slope limit `slope_limit` changes by at most
`slope_limit * distance` between two inputs. If the labels differ by more, the
rest has to be shared between the two errors, so the larger error is at least
half of it. A model that reaches that floor moves each end half of the rest
towards the other. Between the two ends it rises with the distance from the
first input and then stays level, which keeps the slope limit on the whole
space. -/

section TwoLabels

variable {Points : Type*} [PseudoMetricSpace Points]

/-- **The larger of the two errors is at least half of what the slope limit
cannot span.** -/
theorem the_larger_error_on_two_labels_is_at_least_half_of_what_the_slope_cannot_span
    {model : Points → ℝ}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (input other_input : Points)
    (label other_label : ℝ) :
    let span := slope_limit * dist input other_input
    let floor := (|label - other_label| - span) / 2
    floor ≤ max |label - model input| |other_label - model other_input| := by
  intro span floor
  have change := slope_is_bounded.dist_le_mul input other_input
  rw [Real.dist_eq] at change
  have three_hops : |label - other_label|
      ≤ |label - model input| + |model input - model other_input|
        + |other_label - model other_input| := by
    have first := abs_sub_le label (model input) other_label
    have second := abs_sub_le (model input) (model other_input) other_label
    rw [abs_sub_comm (model other_input) other_label] at second
    linarith
  have first_is_under :=
    le_max_left |label - model input| |other_label - model other_input|
  have second_is_under :=
    le_max_right |label - model input| |other_label - model other_input|
  simp only [floor, span]
  linarith

/-- For two labels in increasing order: move each towards the other by the
floor, and the two values are no further apart than the span. -/
private theorem ordered_labels_have_values_within_the_floor_and_the_span
    {label other_label floor span : ℝ}
    (labels_are_ordered : label ≤ other_label)
    (floor_nonneg : 0 ≤ floor)
    (span_nonneg : 0 ≤ span)
    (floor_is_enough : (other_label - label - span) / 2 ≤ floor) :
    ∃ start_value end_value : ℝ,
      let start_is_near    := |label - start_value| ≤ floor
      let end_is_near      := |other_label - end_value| ≤ floor
      let values_are_close := |end_value - start_value| ≤ span
      start_is_near ∧ end_is_near ∧ values_are_close := by
  unfold_named_pieces
  have gap_nonneg : 0 ≤ other_label - label :=
    sub_nonneg.mpr labels_are_ordered
  -- The first value goes up by the floor, but never past the other label.
  set start_value := label + min floor (other_label - label)
  set end_value := max start_value (other_label - floor)
  have step_is_under_floor := min_le_left floor (other_label - label)
  have step_is_under_gap := min_le_right floor (other_label - label)
  have step_nonneg := le_min floor_nonneg gap_nonneg
  have end_is_under : end_value ≤ other_label + floor :=
    max_le (by linarith) (by linarith)
  have end_is_over : other_label - floor ≤ end_value := le_max_right _ _
  refine ⟨start_value, end_value, ?_, ?_, ?_⟩
  · rw [abs_le]
    constructor <;> linarith
  · rw [abs_le]
    constructor <;> linarith
  · rw [abs_of_nonneg (sub_nonneg.mpr (le_max_left _ _)), sub_le_iff_le_add']
    refine max_le (by linarith) ?_
    rcases le_total floor (other_label - label) with small | large
    · simp only [start_value, min_eq_left small]; linarith
    · simp only [start_value, min_eq_right large]; linarith

/-- Any two labels have two values, each within the floor of its label and no
further apart than the span. -/
private theorem two_labels_have_values_within_the_floor_and_the_span
    {label other_label floor span : ℝ}
    (floor_nonneg : 0 ≤ floor)
    (span_nonneg : 0 ≤ span)
    (floor_is_enough : (|label - other_label| - span) / 2 ≤ floor) :
    ∃ start_value end_value : ℝ,
      let start_is_near    := |label - start_value| ≤ floor
      let end_is_near      := |other_label - end_value| ≤ floor
      let values_are_close := |end_value - start_value| ≤ span
      start_is_near ∧ end_is_near ∧ values_are_close := by
  unfold_named_pieces
  rcases le_total label other_label with up | down
  · rw [abs_sub_comm, abs_of_nonneg (sub_nonneg.mpr up)] at floor_is_enough
    exact ordered_labels_have_values_within_the_floor_and_the_span up
      floor_nonneg span_nonneg floor_is_enough
  · -- The other order is the same case with the two labels swapped.
    rw [abs_of_nonneg (sub_nonneg.mpr down)] at floor_is_enough
    obtain ⟨end_value, start_value, end_is_near, start_is_near, are_close⟩ :=
      ordered_labels_have_values_within_the_floor_and_the_span down
        floor_nonneg span_nonneg floor_is_enough
    rw [abs_sub_comm] at are_close
    exact ⟨start_value, end_value, start_is_near, end_is_near, are_close⟩

/-- Rising from a start value with the distance from one input, and then
staying level, keeps the slope limit on the whole space. -/
private theorem rising_with_the_distance_and_levelling_off_keeps_the_slope_limit
    (slope_limit : SlopeLimit)
    (input : Points)
    (start_value rise : ℝ)
    {direction : ℝ}
    (direction_is_a_sign : |direction| = 1) :
    let model : Points → ℝ := fun point =>
      start_value + direction * min (slope_limit * dist input point) rise
    LipschitzWith slope_limit model := by
  intro model
  refine LipschitzWith.of_dist_le_mul fun first second => ?_
  have the_cut_distance :
      |min (slope_limit * dist input first) rise
          - min (slope_limit * dist input second) rise|
        ≤ slope_limit * dist first second := by
    refine (abs_min_sub_min_le_max _ _ _ _).trans (max_le ?_ ?_)
    · rw [← mul_sub, abs_mul, abs_of_nonneg slope_limit.coe_nonneg,
        dist_comm input first, dist_comm input second]
      exact mul_le_mul_of_nonneg_left (abs_dist_sub_le _ _ _)
        slope_limit.coe_nonneg
    · rw [sub_self, abs_zero]
      exact mul_nonneg slope_limit.coe_nonneg dist_nonneg
  rw [Real.dist_eq]
  simp only [model]
  rw [add_sub_add_left_eq_sub, ← mul_sub, abs_mul, direction_is_a_sign,
    one_mul]
  exact the_cut_distance

/-- **Some model reaches the floor.** For any two inputs of a metric space, any
two labels and any slope limit there is a model with that limit whose two errors
are both at most the floor, or zero when the labels are within reach. -/
theorem some_model_with_the_slope_limit_reaches_the_floor_on_two_labels
    (slope_limit : SlopeLimit)
    (input other_input : Points)
    (label other_label : ℝ) :
    let span := slope_limit * dist input other_input
    let floor := max ((|label - other_label| - span) / 2) 0
    ∃ model : Points → ℝ, LipschitzWith slope_limit model
      ∧ |label - model input| ≤ floor ∧ |other_label - model other_input| ≤ floor := by
  intro span floor
  -- The two values: each label moved towards the other by the floor.
  have span_nonneg : 0 ≤ span := mul_nonneg slope_limit.coe_nonneg dist_nonneg
  obtain ⟨start_value, end_value, start_is_near, end_is_near,
      values_are_close⟩ :=
    two_labels_have_values_within_the_floor_and_the_span
      (le_max_right _ _ : 0 ≤ floor) span_nonneg
      (le_max_left _ _ : (|label - other_label| - span) / 2 ≤ floor)
  -- The model: rise from the first value with the distance, then stay level.
  set rise := |end_value - start_value| with rise_def
  set direction : ℝ := if start_value ≤ end_value then 1 else -1
    with direction_def
  set model : Points → ℝ := fun point =>
    start_value + direction * min (slope_limit * dist input point) rise
    with model_def
  have direction_is_a_sign : |direction| = 1 := by
    rw [direction_def]
    split <;> simp
  refine ⟨model, ?_, ?_, ?_⟩
  · exact rising_with_the_distance_and_levelling_off_keeps_the_slope_limit
      slope_limit input start_value rise direction_is_a_sign
  · have at_start : model input = start_value := by
      simp only [model, dist_self, mul_zero]
      rw [min_eq_left (abs_nonneg _ : 0 ≤ rise), mul_zero, add_zero]
    rw [at_start]
    exact start_is_near
  · have at_end : model other_input = end_value := by
      simp only [model]
      rw [min_eq_right
          (values_are_close : rise ≤ slope_limit * dist input other_input),
        rise_def, direction_def]
      split
      · next up => rw [abs_of_nonneg (sub_nonneg.mpr up)]; ring
      · next down =>
          rw [abs_of_nonpos (by linarith [not_le.mp down])]; ring
    rw [at_end]
    exact end_is_near

end TwoLabels

end SquigglyLine
