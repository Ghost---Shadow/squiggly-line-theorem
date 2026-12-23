/-
Robustness of a squeezed model: the smallest change of the input that changes
the answer is divided by the squeeze factor.

The theorem for any function (`Compression.lean`) says a squeezed model is
closer to every label. Closer in which direction? Sideways. The squeezed
model gives a wanted label at an input that is `squeeze_factor` times nearer.
Read from the side of someone who wants the answer to stay the same, that is
a loss: a change of the input that is `squeeze_factor` times smaller now
changes the answer to that label.

**Plain English of the proofs.**

*The smallest move, exactly.* The squeezed model gives the label at `other`
exactly when the model gives it at `squeeze_factor • other`. So the inputs
where the squeezed model gives the label are the inputs where the model gives
it, each divided by the factor. Dividing every point by the factor divides
every distance by the factor. So the smallest distance from `input` to such a
point is the smallest distance from `squeeze_factor • input` to a point where
the model gives the label, divided by the factor.

*Between two bounds.* A model with slope at most `slope_limit` changes its
output by at most `slope_limit` times the move, so a move that changes the
output by `gap` is at least `gap / slope_limit` long. A model that covers the
labels within `reach` gives the label somewhere within `reach`. For the
squeezed model the slope limit is multiplied by the factor and the reach is
divided by it (`squeezing_multiplies_the_slope_limit`,
`COVERS_WITHIN.squeezing_divides_the_reach`), so both bounds are divided by
the factor.

| Name                         | Meaning                                                  |
|------------------------------|----------------------------------------------------------|
| `GET_SMALLEST_MOVE_TO_LABEL` | the distance from an input to the nearest input where the model gives the label |

Theorems: `squeezing_divides_the_smallest_move_to_a_label_by_the_factor`,
`smallest_move_to_a_label_is_between_the_gap_over_the_slope_and_the_reach`,
`smallest_move_to_a_label_of_a_squeezed_model_is_between_two_bounds_divided_by_the_factor`,
`a_move_of_the_squeezed_reach_changes_the_answer_to_any_label_in_range`.
-/
import Mathlib.Analysis.Normed.Module.Ball.Pointwise
import «the-squiggly-line-theorem».«any-function».Compression

namespace SquigglyLine

open NNReal Pointwise

variable {Inputs : Type*} [SeminormedAddCommGroup Inputs] [NormedSpace ℝ Inputs]

/-- The distance from an input to the nearest input where the model gives the
label: the smallest change of the input that changes the answer to that label.
It is 0 when the model gives the label nowhere.
Python: `min(dist(input, other) for other in all_inputs if model(other) == label)`. -/
noncomputable def GET_SMALLEST_MOVE_TO_LABEL
    (model : Model Inputs)
    (input : Inputs)
    (label : ℝ) : ℝ :=
  let inputs_with_the_label := {other_input | model other_input = label}
  Metric.infDist input inputs_with_the_label

/-- **Squeezing divides the smallest move by the factor, exactly.** The
smallest change of the input that makes the squeezed model give a label is the
smallest change that makes the model give it at the stretched input, divided by
the squeeze factor. -/
theorem squeezing_divides_the_smallest_move_to_a_label_by_the_factor
    (model : Model Inputs)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor)
    (input : Inputs)
    (label : ℝ) :
    let squeezed_model  := COMPRESS squeeze_factor model
    let stretched_input := squeeze_factor • input        -- the input the model reads
    let move_after      := GET_SMALLEST_MOVE_TO_LABEL squeezed_model input label
    let move_before     :=
      GET_SMALLEST_MOVE_TO_LABEL model stretched_input label
    move_after = move_before / squeeze_factor := by
  unfold_named_pieces
  unfold GET_SMALLEST_MOVE_TO_LABEL
  -- The inputs where the squeezed model gives the label are the inputs where
  -- the model gives it, each divided by the factor.
  have squeezed_level_set :
      {other_input | COMPRESS squeeze_factor model other_input = label}
        = squeeze_factor⁻¹ • {other_input | model other_input = label} := by
    ext other_input
    rw [Set.mem_inv_smul_set_iff₀ squeeze_pos.ne']
    rfl
  -- The input is the stretched input, divided by the factor.
  have input_round_trip :
      input = squeeze_factor⁻¹ • (squeeze_factor • input) := by
    rw [smul_smul, inv_mul_cancel₀ squeeze_pos.ne', one_smul]
  show Metric.infDist input
      {other_input | COMPRESS squeeze_factor model other_input = label}
    = Metric.infDist (squeeze_factor • input)
        {other_input | model other_input = label} / squeeze_factor
  rw [squeezed_level_set]
  conv_lhs => rw [input_round_trip]
  rw [infDist_smul₀ (inv_ne_zero squeeze_pos.ne'),
    Real.norm_of_nonneg (inv_nonneg.mpr squeeze_pos.le), div_eq_inv_mul]

variable {model : Model Inputs} {reach : ℝ} {label_range : Set ℝ}  -- a model, its covering radius and the labels it covers

omit [NormedSpace ℝ Inputs] in
/-- **The smallest move is between two bounds.** For a model with slope at most
`slope_limit` that covers the labels within `reach`: the smallest change of the
input that changes the answer to a label in range is at least the change of the
output over the slope limit, and at most the reach. -/
theorem smallest_move_to_a_label_is_between_the_gap_over_the_slope_and_the_reach
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (model_covers : COVERS_WITHIN model reach label_range)
    (input : Inputs)
    {label : ℝ}
    (label_in_range : label ∈ label_range) :
    let smallest_move := GET_SMALLEST_MOVE_TO_LABEL model input label
    let output_gap    := |label - model input|            -- how far the answer has to change
    let lower_bound   := output_gap / slope_limit         -- a slope of at most slope_limit needs at least this run
    let upper_bound   := reach                            -- the label is somewhere within reach
    lower_bound ≤ smallest_move ∧ smallest_move ≤ upper_bound := by
  unfold_named_pieces
  unfold GET_SMALLEST_MOVE_TO_LABEL
  obtain ⟨hit, hit_is_near, hit_has_label⟩ :=
    model_covers input label label_in_range
  have level_set_is_not_empty :
      ({other_input | model other_input = label} : Set Inputs).Nonempty :=
    ⟨hit, hit_has_label⟩
  refine ⟨?_, ?_⟩
  · -- Every input with the label is at least the gap over the slope away.
    rw [Metric.le_infDist level_set_is_not_empty]
    intro other_input other_has_label
    have output_moves_at_most :
        |label - model input| ≤ slope_limit * dist input other_input := by
      have slope_bound := slope_is_bounded.dist_le_mul other_input input
      rw [Real.dist_eq, show model other_input = label from other_has_label,
        dist_comm other_input input] at slope_bound
      exact slope_bound
    rcases eq_or_lt_of_le (slope_limit.coe_nonneg) with slope_is_zero | slope_pos
    · rw [← slope_is_zero, div_zero]
      exact dist_nonneg
    · rw [div_le_iff₀' slope_pos]
      exact output_moves_at_most
  · exact (Metric.infDist_le_dist_of_mem hit_has_label).trans hit_is_near

omit [NormedSpace ℝ Inputs] in
/-- **The smallest move to a label that is attained.** If the model gives the
label somewhere, the smallest change of the input that reaches it is at least
the change of the output over the slope limit, and at most the distance to any
input that gives it. No covering is needed. -/
theorem the_smallest_move_to_an_attained_label_is_at_least_the_gap_over_the_slope
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (input : Inputs)
    {label : ℝ}
    {attaining_input : Inputs}
    (the_label_is_attained : model attaining_input = label) :
    let smallest_move := GET_SMALLEST_MOVE_TO_LABEL model input label
    let output_gap    := |label - model input|
    let lower_bound   := output_gap / slope_limit
    let upper_bound   := dist input attaining_input
    lower_bound ≤ smallest_move ∧ smallest_move ≤ upper_bound := by
  unfold_named_pieces
  unfold GET_SMALLEST_MOVE_TO_LABEL
  have level_set_is_not_empty :
      ({other_input | model other_input = label} : Set Inputs).Nonempty :=
    ⟨attaining_input, the_label_is_attained⟩
  refine ⟨?_, Metric.infDist_le_dist_of_mem the_label_is_attained⟩
  rw [Metric.le_infDist level_set_is_not_empty]
  intro other_input other_has_label
  have output_moves_at_most :
      |label - model input| ≤ slope_limit * dist input other_input := by
    have slope_bound := slope_is_bounded.dist_le_mul other_input input
    rw [Real.dist_eq, show model other_input = label from other_has_label,
      dist_comm other_input input] at slope_bound
    exact slope_bound
  rcases eq_or_lt_of_le (slope_limit.coe_nonneg) with slope_is_zero | slope_pos
  · rw [← slope_is_zero, div_zero]
    exact dist_nonneg
  · rw [div_le_iff₀' slope_pos]
    exact output_moves_at_most

/-- **For the squeezed model both bounds are divided by the factor.** The
smallest change of the input that changes the answer of the squeezed model to a
label in range is between the output gap over `squeeze_factor * slope_limit`
and `reach / squeeze_factor`. -/
theorem smallest_move_to_a_label_of_a_squeezed_model_is_between_two_bounds_divided_by_the_factor
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (model_covers : COVERS_WITHIN model reach label_range)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor)
    (input : Inputs)
    {label : ℝ}
    (label_in_range : label ∈ label_range) :
    let squeezed_model := COMPRESS squeeze_factor model
    let smallest_move  := GET_SMALLEST_MOVE_TO_LABEL squeezed_model input label
    let output_gap     := |label - squeezed_model input|
    let lower_bound    := output_gap / (squeeze_factor * slope_limit)  -- the slope limit, multiplied by the factor
    let upper_bound    := reach / squeeze_factor                       -- the reach, divided by the factor
    lower_bound ≤ smallest_move ∧ smallest_move ≤ upper_bound := by
  unfold_named_pieces
  -- The factor, as a number that is not negative.
  obtain ⟨squeeze, squeeze_is_the_factor⟩ :
      ∃ squeeze : ℝ≥0, (squeeze : ℝ) = squeeze_factor :=
    ⟨⟨squeeze_factor, squeeze_pos.le⟩, rfl⟩
  subst squeeze_is_the_factor
  have bounds :=
    smallest_move_to_a_label_is_between_the_gap_over_the_slope_and_the_reach
      (squeezing_multiplies_the_slope_limit slope_is_bounded squeeze)
      (model_covers.squeezing_divides_the_reach squeeze_pos)
      input label_in_range
  rw [← NNReal.coe_mul]
  exact bounds

/-- **A move of the squeezed reach changes the answer to any label in range.**
This is "closer", read as a statement about robustness: within
`reach / squeeze_factor` of every input the squeezed model gives every label of
the range. -/
theorem a_move_of_the_squeezed_reach_changes_the_answer_to_any_label_in_range
    (model_covers : COVERS_WITHIN model reach label_range)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor)
    (input : Inputs)
    {label : ℝ}
    (label_in_range : label ∈ label_range) :
    let squeezed_model := COMPRESS squeeze_factor model
    let tolerance      := reach / squeeze_factor
    ∃ other_input,
      dist input other_input ≤ tolerance ∧ squeezed_model other_input = label :=
  model_covers.squeezing_divides_the_reach squeeze_pos input label
    label_in_range

end SquigglyLine
