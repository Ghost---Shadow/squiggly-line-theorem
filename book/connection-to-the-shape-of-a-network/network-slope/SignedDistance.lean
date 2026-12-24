/-
Signed distance functions.

A signed distance function stores a shape as a field: at every point of
space, the distance to the nearest point of the shape, with a sign for the
side. The nearest-point distance of the theorem is this field, for the line,
read at the data points.

| Name                  | Meaning                                           |
|-----------------------|---------------------------------------------------|
| `GET_DISTANCE_FIELD`  | the distance from a point of space to the line    |
| `GET_SIGNED_DISTANCE` | the same for a data point, with a sign for a side |

Theorems:

* `nearest_distance_equals_distance_field_at_the_data` : the theorem's distance is the field.
* `distance_field_slope_is_at_most_one` : the field never changes faster than one,
  however steep the line is.
* `graph_is_where_the_label_equals_the_output`,
  `graph_of_a_continuous_function_is_closed` : the line is a closed set;
* `distance_field_is_zero_exactly_on_the_line` : it is zero exactly on the line.
* `nearest_distance_is_zero_for_a_data_point_on_the_line` : a data point on the
  line has nearest distance zero.
* `step_shorter_than_the_field_cannot_reach_the_line` : a step shorter than the field's value cannot
  reach the line. This is what sphere tracing relies on.
* `safe_step_from_the_height_alone` : the height above the line,
  divided by `√(1 + slope_limit²)`, is a safe step too.
* `tube_is_where_the_field_is_less_than_radius` : the tube of radius `radius` round
  the line is where the field is below `radius`.
* `signed_distance_has_the_size_of_nearest_distance` : the signed distance has the size of the field.
* `height_overstates_the_distance`, `height_overstates_by_at_most_the_stretch` : the
  slope sandwich, as a statement about how far the height above the line is
  from a true signed distance.
-/
import «the-squiggly-line-theorem».slope.Sandwich

namespace SquigglyLine

open NNReal

variable {Inputs : Type*} [SeminormedAddCommGroup Inputs]
  {model : Model Inputs}

/-! ### The distance field of the line -/

/-- The distance field of the line: at each point of space, the distance to
the nearest point of the line.
Python: `min(dist(ambient_point, point) for point in GET_GRAPH(model))`. -/
noncomputable def GET_DISTANCE_FIELD
    (model : Model Inputs)
    (ambient_point : Ambient Inputs) : ℝ :=
  Metric.infDist ambient_point (GET_GRAPH model)

/-- **The theorem's distance is the field, read at the data.** -/
theorem nearest_distance_equals_distance_field_at_the_data
    (model : Model Inputs)
    (data_point : DataPoint Inputs) :
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let field_value      :=
      GET_DISTANCE_FIELD model (EMBED_DATA_POINT data_point)
    nearest_distance = field_value :=
  rfl

/-- The field is never negative: a distance is not. -/
theorem distance_field_is_at_least_zero
    (model : Model Inputs)
    (ambient_point : Ambient Inputs) :
    let field_value := GET_DISTANCE_FIELD model ambient_point
    0 ≤ field_value := by
  unfold_named_pieces
  exact Metric.infDist_nonneg

omit [SeminormedAddCommGroup Inputs] in
/-- The line is never empty: it has a point above or below any point of
space. -/
theorem line_is_never_empty
    (model : Model Inputs)
    (ambient_point : Ambient Inputs) :
    let line := GET_GRAPH model
    line.Nonempty := by
  unfold_named_pieces
  exact ⟨_, footpoint_is_on_the_line model (WithLp.ofLp ambient_point)⟩

/-- **The field is never steep.** It changes by at most the distance moved,
however squiggly the line is. -/
theorem distance_field_slope_is_at_most_one
    (model : Model Inputs) :
    let field := GET_DISTANCE_FIELD model
    LipschitzWith 1 field := by  -- one unit of field per unit moved
  unfold_named_pieces
  exact Metric.lipschitz_infDist_pt (GET_GRAPH model)

/-- Moving from one point of space to another changes the field by at most
the distance between them. -/
theorem distance_field_changes_at_most_by_the_distance_moved
    (model : Model Inputs)
    (ambient_point : Ambient Inputs)
    (other_point : Ambient Inputs) :
    let field_value       := GET_DISTANCE_FIELD model ambient_point
    let other_field_value := GET_DISTANCE_FIELD model other_point
    let change_in_field   := |field_value - other_field_value|
    let distance_moved    := dist ambient_point other_point
    change_in_field ≤ distance_moved := by
  unfold_named_pieces
  simpa [Real.dist_eq] using
    (distance_field_slope_is_at_most_one model :
      LipschitzWith 1 (GET_DISTANCE_FIELD model)).dist_le_mul
      ambient_point other_point

omit [SeminormedAddCommGroup Inputs] in
/-- The line is the set of points of space whose label equals the model's
output. -/
theorem graph_is_where_the_label_equals_the_output
    (model : Model Inputs) :
    let line := GET_GRAPH model
    let points_with_label_equal_to_output :=
      {ambient_point : Ambient Inputs |
        (WithLp.ofLp ambient_point).2
          = model (WithLp.ofLp ambient_point).1}
    line = points_with_label_equal_to_output := by
  unfold_named_pieces
  ext ambient_point
  exact data_point_is_on_the_line_exactly_when_label_is_output model
    (WithLp.ofLp ambient_point)

/-- The graph of a continuous function is closed. -/
theorem graph_of_a_continuous_function_is_closed
    (model_is_continuous : Continuous model) :
    let line := GET_GRAPH model
    IsClosed line := by
  unfold_named_pieces
  -- The graph is the set of points whose label equals the model's output.
  have graph_is_equalizer :
      GET_GRAPH model
        = {ambient_point : Ambient Inputs |
            (WithLp.ofLp ambient_point).2
              = model (WithLp.ofLp ambient_point).1} :=
    graph_is_where_the_label_equals_the_output model
  rw [graph_is_equalizer]
  exact isClosed_eq
    (continuous_snd.comp (WithLp.prod_continuous_ofLp 2 Inputs ℝ))
    (model_is_continuous.comp
      (continuous_fst.comp (WithLp.prod_continuous_ofLp 2 Inputs ℝ)))

/-- **The field is zero exactly on the line.** -/
theorem distance_field_is_zero_exactly_on_the_line
    (model_is_continuous : Continuous model)
    (ambient_point : Ambient Inputs) :
    let field_value     := GET_DISTANCE_FIELD model ambient_point
    let line            := GET_GRAPH model
    let field_is_zero   := field_value = 0
    let is_on_the_line  := ambient_point ∈ line
    field_is_zero ↔ is_on_the_line := by
  unfold_named_pieces
  exact
    ((graph_of_a_continuous_function_is_closed model_is_continuous : IsClosed (GET_GRAPH model)
      ).mem_iff_infDist_zero
      (line_is_never_empty model ambient_point)).symm

/-- **A step shorter than the field cannot reach the line.** From
`ambient_point`, every point nearer than the field's value there is off the
line. -/
theorem step_shorter_than_the_field_cannot_reach_the_line
    {ambient_point : Ambient Inputs}
    {other_point : Ambient Inputs}
    (step_is_short :
      dist ambient_point other_point
        < GET_DISTANCE_FIELD model ambient_point) :
    let line := GET_GRAPH model
    other_point ∉ line := by
  unfold_named_pieces
  exact fun other_point_on_line =>
    absurd step_is_short
      (not_lt.mpr (Metric.infDist_le_dist_of_mem other_point_on_line))

/-- **A safe step from the height alone.** For a line of slope at most
`slope_limit`, a step shorter than the height above the line divided by
`√(1 + slope_limit²)` cannot reach the line. -/
theorem safe_step_from_the_height_alone
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    {data_point : DataPoint Inputs}
    {other_point : Ambient Inputs}
    (step_is_short :
      dist (EMBED_DATA_POINT data_point) other_point
        < GET_VERTICAL_ERROR model data_point
          / √(1 + (slope_limit : ℝ) ^ 2)) :  -- the sandwich's lower bound
    let line := GET_GRAPH model
    other_point ∉ line := by
  unfold_named_pieces
  refine step_shorter_than_the_field_cannot_reach_the_line (step_is_short.trans_le ?_)
  rw [div_le_iff₀' (by positivity)]
  exact vertical_error_is_at_most_stretch_times_nearest_distance slope_is_bounded data_point

/-- The tube of radius `radius` round the line is where the field is below
`radius`. -/
theorem tube_is_where_the_field_is_less_than_radius
    (model : Model Inputs)
    (ambient_point : Ambient Inputs)
    (radius : ℝ) :
    let field_value      := GET_DISTANCE_FIELD model ambient_point
    let tube             := Metric.thickening radius (GET_GRAPH model)
    let field_is_below   := field_value < radius
    let is_in_the_tube   := ambient_point ∈ tube
    field_is_below ↔ is_in_the_tube := by
  unfold_named_pieces
  exact
    (Metric.mem_thickening_iff_infDist_lt
      (line_is_never_empty model ambient_point)).symm

/-! ### With a sign -/

/-- The signed distance from a data point to the line: positive above it,
negative below.
Python: `sign(label - model(input)) * GET_NEAREST_DISTANCE(model, data_point)`.
-/
noncomputable def GET_SIGNED_DISTANCE
    (model : Model Inputs)
    (data_point : DataPoint Inputs) : ℝ :=
  (SignType.sign (data_point.2 - model data_point.1) : ℝ)
    * GET_NEAREST_DISTANCE model data_point

/-- A data point whose label equals the model's output is on the line, so its
nearest distance is zero. -/
theorem nearest_distance_is_zero_for_a_data_point_on_the_line
    (model : Model Inputs)
    (data_point : DataPoint Inputs)
    (label_is_output : data_point.2 - model data_point.1 = 0) :
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    nearest_distance = 0 := by
  unfold_named_pieces
  have vertical_is_zero : GET_VERTICAL_ERROR model data_point = 0 := by
    simp [GET_RESIDUAL_LOSS, label_is_output]
  have nearest_le_vertical :
      GET_NEAREST_DISTANCE model data_point
        ≤ GET_VERTICAL_ERROR model data_point :=
    nearest_distance_is_at_most_vertical_distance model data_point
  have distance_nonneg : 0 ≤ GET_NEAREST_DISTANCE model data_point :=
    Metric.infDist_nonneg
  exact le_antisymm (vertical_is_zero ▸ nearest_le_vertical) distance_nonneg

/-- The signed distance has the size of the nearest-point distance. -/
theorem signed_distance_has_the_size_of_nearest_distance
    (model : Model Inputs)
    (data_point : DataPoint Inputs) :
    let signed_distance  := GET_SIGNED_DISTANCE model data_point
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    |signed_distance| = nearest_distance := by
  unfold_named_pieces
  have distance_nonneg : 0 ≤ GET_NEAREST_DISTANCE model data_point :=
    Metric.infDist_nonneg
  -- Three cases: below the line, on it, above it.
  rcases lt_trichotomy (data_point.2 - model data_point.1) 0 with
    below_line | on_line | above_line
  · simp [GET_SIGNED_DISTANCE, sign_neg below_line,
      abs_of_nonneg distance_nonneg]
  · have distance_is_zero : GET_NEAREST_DISTANCE model data_point = 0 :=
      nearest_distance_is_zero_for_a_data_point_on_the_line model data_point
        on_line
    simp [GET_SIGNED_DISTANCE, distance_is_zero]
  · simp [GET_SIGNED_DISTANCE, sign_pos above_line,
      abs_of_nonneg distance_nonneg]

/-- **The height above the line overstates the distance.** -/
theorem height_overstates_the_distance
    (model : Model Inputs)
    (data_point : DataPoint Inputs) :
    let signed_distance := GET_SIGNED_DISTANCE model data_point
    let vertical_error  := GET_VERTICAL_ERROR model data_point
    |signed_distance| ≤ vertical_error := by
  unfold_named_pieces
  have abs_is_nearest :
      |GET_SIGNED_DISTANCE model data_point|
        = GET_NEAREST_DISTANCE model data_point :=
    signed_distance_has_the_size_of_nearest_distance model data_point
  have nearest_le_vertical :
      GET_NEAREST_DISTANCE model data_point
        ≤ GET_VERTICAL_ERROR model data_point :=
    nearest_distance_is_at_most_vertical_distance model data_point
  rw [abs_is_nearest]
  exact nearest_le_vertical

/-- **And by no more than the slope allows.** For a line of slope at most
`slope_limit`, the height is at most `√(1 + slope_limit²)` times the signed
distance. -/
theorem height_overstates_by_at_most_the_stretch
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (data_point : DataPoint Inputs) :
    let vertical_error  := GET_VERTICAL_ERROR model data_point
    let signed_distance := GET_SIGNED_DISTANCE model data_point
    let stretch         := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * |signed_distance| := by
  unfold_named_pieces
  have abs_is_nearest :
      |GET_SIGNED_DISTANCE model data_point|
        = GET_NEAREST_DISTANCE model data_point :=
    signed_distance_has_the_size_of_nearest_distance model data_point
  have vertical_le_stretched :
      GET_VERTICAL_ERROR model data_point
        ≤ √(1 + (slope_limit : ℝ) ^ 2)
          * GET_NEAREST_DISTANCE model data_point :=
    vertical_error_is_at_most_stretch_times_nearest_distance slope_is_bounded data_point
  rw [abs_is_nearest]
  exact vertical_le_stretched

end SquigglyLine
