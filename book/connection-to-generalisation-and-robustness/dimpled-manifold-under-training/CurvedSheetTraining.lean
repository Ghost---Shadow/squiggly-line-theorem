/-
Training on a curved sheet: what carries over from the flat sheet, and what
does not.

`DimpleTraining.lean` proves the statements about training for a flat sheet. A
curved sheet is given here by `foot`, `height` and `place`, as there, but the
facts that tie them together are asked only for offsets smaller than `reach`,
and only over the one position in question. A circle and a sphere have them for
every offset below the radius (`a_sphere_is_a_curved_sheet`).

What carries over, and why.

* Weight decay. On the sheet the height is zero, so the loss does not contain
  the slope across and its derivative in that slope is zero. The training step
  is then the flat one, and the step off the sheet, `error / slope` long, grows
  by the inverse of the factor.
* Noise across the sheet. The inputs `place position ±noise` have the same foot
  and opposite heights, so the cross terms cancel as on a flat sheet.
* The worst step across the sheet. It is a step in the height alone, so it is
  the flat statement.
* Two layers. The weight that reads the height gets no gradient on the sheet,
  so the slope across is the outer weight times its value at the start.

What does not carry over: noise or a step that is not across the sheet. On a
sphere a tangent step leaves the sheet outwards on both sides, so noise along
the tangent does not average out, and the best slope across is not zero. A
step in any direction also moves the foot, so the flat formula for the worst
miss holds for a constant profile and fails for some other profiles.

Theorems:

* `on_a_curved_sheet_weight_decay_lengthens_the_step_off_the_sheet`
* `on_a_curved_sheet_noise_across_charges_the_slope_across_squared`
* `on_a_curved_sheet_the_worst_step_across_adds_the_slope_times_the_budget`
* `on_a_curved_sheet_the_slope_across_of_two_layers_follows_the_outer_weight`
* `on_a_sphere_noise_along_the_tangent_makes_zero_slope_across_not_the_best`
* `on_a_sphere_with_a_constant_profile_the_worst_step_in_any_direction_is_the_flat_one`
* `on_a_sphere_some_profile_makes_a_step_in_any_direction_worse_than_the_flat_formula`
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import «connection-to-generalisation-and-robustness».«dimpled-manifold-under-training».DimpleTraining

namespace SquigglyLine

namespace DimpleTraining

/-- **On a curved sheet weight decay lengthens the step off the sheet.** The
loss on the sheet has slope zero in the slope across, so `step_count` steps of
gradient descent with weight decay multiply that slope by
`(1 − learning_rate × decay) ^ step_count`, and the input that gets the label
is farther from the sheet by the inverse of that factor. -/
theorem on_a_curved_sheet_weight_decay_lengthens_the_step_off_the_sheet
    {Input Position : Type*} [PseudoMetricSpace Input]
    (loss_fn : RealFunction)
    (profile : Position → ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    {reach : ℝ}
    (reach_pos : 0 < reach)
    (position : Position)
    (foot_of_a_placed_input : ∀ offset, |offset| < reach → foot (place position offset) = position)
    (height_of_a_placed_input : ∀ offset, |offset| < reach → height (place position offset) = offset)
    (a_step_is_as_long_as_its_height :
      ∀ offset, |offset| < reach → dist (place position offset) (place position 0) = |offset|)
    (label : ℝ)
    (learning_rate decay start : ℝ)
    (step_count : ℕ) :
    let trained := (TAKE_STEP_ON_THE_DIMPLE_SLOPE learning_rate decay 0)^[step_count] start
    let share_left := (1 - learning_rate * decay) ^ step_count
    let error := label - profile position
    let loss_on_the_sheet := fun slope =>
      loss_fn (label - EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
        (place position 0))
    (∀ slope, HasDerivAt loss_on_the_sheet 0 slope)
      ∧ trained = share_left * start
      ∧ (trained ≠ 0 → |error / trained| < reach → |error / start| < reach →
          EVALUATE_MODEL_ON_A_CURVED_SHEET profile trained foot height
              (place position (error / trained)) = label
            ∧ dist (place position (error / trained)) (place position 0)
                = dist (place position (error / start)) (place position 0) / |share_left|) := by
  unfold_named_pieces
  have zero_is_within_reach : |(0 : ℝ)| < reach := by simpa using reach_pos
  have trained_is_the_share :=
    weight_decay_shrinks_the_dimple_slope_by_a_fixed_factor_each_step
      learning_rate decay start step_count
  simp only at trained_is_the_share
  refine ⟨fun slope => ?_, trained_is_the_share, ?_⟩
  · have loss_is_the_same_at_every_slope :
        (fun dimple_slope : ℝ =>
          loss_fn (label - EVALUATE_MODEL_ON_A_CURVED_SHEET profile dimple_slope foot height
            (place position 0)))
          = fun _ => loss_fn (label - profile position) := by
      funext dimple_slope
      simp [EVALUATE_MODEL_ON_A_CURVED_SHEET, foot_of_a_placed_input 0 zero_is_within_reach,
        height_of_a_placed_input 0 zero_is_within_reach]
    rw [loss_is_the_same_at_every_slope]
    exact hasDerivAt_const _ _
  · intro trained_ne_zero step_after_within step_before_within
    constructor
    · unfold EVALUATE_MODEL_ON_A_CURVED_SHEET
      rw [foot_of_a_placed_input _ step_after_within,
        height_of_a_placed_input _ step_after_within, mul_div_cancel₀ _ trained_ne_zero]
      ring
    · rw [a_step_is_as_long_as_its_height _ step_after_within,
        a_step_is_as_long_as_its_height _ step_before_within, trained_is_the_share,
        mul_comm, ← div_div, abs_div]

/-- **On a curved sheet noise across charges the slope across squared.** Move a
real input off the sheet by `noise` and by `−noise`. The average of the two
squared losses is the squared miss on the sheet plus `slope² × noise²`. -/
theorem on_a_curved_sheet_noise_across_charges_the_slope_across_squared
    {Input Position : Type*}
    (profile : Position → ℝ)
    (slope : ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    {reach : ℝ}
    (position : Position)
    (foot_of_a_placed_input : ∀ offset, |offset| < reach → foot (place position offset) = position)
    (height_of_a_placed_input : ∀ offset, |offset| < reach → height (place position offset) = offset)
    (label : ℝ)
    {noise : ℝ}
    (noise_is_within_reach : |noise| < reach) :
    let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
    let average_loss :=
      ((label - model (place position noise)) ^ 2
        + (label - model (place position (-noise))) ^ 2) / 2
    let miss_on_the_sheet := label - profile position
    average_loss = miss_on_the_sheet ^ 2 + slope ^ 2 * noise ^ 2 := by
  unfold_named_pieces
  have other_side_is_within_reach : |-noise| < reach := by rwa [abs_neg]
  unfold EVALUATE_MODEL_ON_A_CURVED_SHEET
  rw [foot_of_a_placed_input _ noise_is_within_reach,
    height_of_a_placed_input _ noise_is_within_reach,
    foot_of_a_placed_input _ other_side_is_within_reach,
    height_of_a_placed_input _ other_side_is_within_reach]
  ring

/-- **On a curved sheet the worst step across adds the slope times the
budget.** For every step across the sheet of height at most `budget`, the miss
is at most `|miss| + |slope| × budget`, and one such step reaches it. -/
theorem on_a_curved_sheet_the_worst_step_across_adds_the_slope_times_the_budget
    {Input Position : Type*}
    (profile : Position → ℝ)
    (slope : ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    {reach : ℝ}
    (position : Position)
    (foot_of_a_placed_input : ∀ offset, |offset| < reach → foot (place position offset) = position)
    (height_of_a_placed_input : ∀ offset, |offset| < reach → height (place position offset) = offset)
    (label : ℝ)
    {budget : ℝ}
    (budget_nonneg : 0 ≤ budget)
    (budget_is_within_reach : budget < reach) :
    let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
    let worst_miss := |label - profile position| + |slope| * budget
    (∀ offset, |offset| ≤ budget → |label - model (place position offset)| ≤ worst_miss)
      ∧ ∃ offset, |offset| ≤ budget
          ∧ |label - model (place position offset)| = worst_miss := by
  unfold_named_pieces
  have miss_of_a_placed_input : ∀ offset, |offset| ≤ budget →
      label - EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height (place position offset)
        = (label - profile position) - slope * offset := by
    intro offset within_budget
    have within_reach := lt_of_le_of_lt within_budget budget_is_within_reach
    unfold EVALUATE_MODEL_ON_A_CURVED_SHEET
    rw [foot_of_a_placed_input _ within_reach, height_of_a_placed_input _ within_reach]
    ring
  have flat := the_worst_step_off_the_manifold_adds_the_slope_times_the_budget
    (label - profile position) slope budget_nonneg
  simp only at flat
  obtain ⟨at_most, offset, within_budget, reached⟩ := flat
  refine ⟨fun other within => ?_, offset, within_budget, ?_⟩
  · rw [miss_of_a_placed_input _ within]
    exact at_most other within
  · rw [miss_of_a_placed_input _ within_budget]
    exact reached

/-- A model with two layers on a curved sheet: a unit that reads features of the
foot and the height through a weight across, and an outer weight.

PyTorch: `outer * (features(foot(input)) + inner_across * height(input))` -/
def GET_TWO_LAYER_CURVED_OUTPUT
    {Input Position : Type*}
    (outer : ℝ)
    (features : Position → ℝ)
    (inner_across : ℝ)
    (foot : Input → Position)
    (height : Input → ℝ) : Input → ℝ :=
  fun input => outer * (features (foot input) + inner_across * height input)

/-- **On a curved sheet the slope across of two layers follows the outer
weight.** The loss on the sheet has slope zero in the inner weight across, so
that weight does not train, and the output off the sheet is the output on it
plus `outer × inner_across × offset`. -/
theorem on_a_curved_sheet_the_slope_across_of_two_layers_follows_the_outer_weight
    {Input Position : Type*}
    (loss_fn : RealFunction)
    (features : Position → ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    {reach : ℝ}
    (reach_pos : 0 < reach)
    (position : Position)
    (foot_of_a_placed_input : ∀ offset, |offset| < reach → foot (place position offset) = position)
    (height_of_a_placed_input : ∀ offset, |offset| < reach → height (place position offset) = offset)
    (label : ℝ)
    (outer inner_across : ℝ)
    {offset : ℝ}
    (offset_is_within_reach : |offset| < reach) :
    let output := fun weight_across =>
      GET_TWO_LAYER_CURVED_OUTPUT outer features weight_across foot height
    let loss_on_the_sheet := fun weight_across =>
      loss_fn (label - output weight_across (place position 0))
    let slope_across := outer * inner_across
    HasDerivAt loss_on_the_sheet 0 inner_across
      ∧ output inner_across (place position offset)
          = output inner_across (place position 0) + slope_across * offset := by
  unfold_named_pieces
  have zero_is_within_reach : |(0 : ℝ)| < reach := by simpa using reach_pos
  constructor
  · have loss_is_the_same_at_every_weight :
        (fun weight_across : ℝ =>
          loss_fn (label - GET_TWO_LAYER_CURVED_OUTPUT outer features weight_across foot height
            (place position 0)))
          = fun _ => loss_fn (label - outer * features position) := by
      funext weight_across
      simp [GET_TWO_LAYER_CURVED_OUTPUT, foot_of_a_placed_input 0 zero_is_within_reach,
        height_of_a_placed_input 0 zero_is_within_reach]
    rw [loss_is_the_same_at_every_weight]
    exact hasDerivAt_const _ _
  · unfold GET_TWO_LAYER_CURVED_OUTPUT
    beta_reduce
    rw [foot_of_a_placed_input _ offset_is_within_reach,
      height_of_a_placed_input _ offset_is_within_reach,
      foot_of_a_placed_input _ zero_is_within_reach,
      height_of_a_placed_input _ zero_is_within_reach]
    ring

section Sphere

variable {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]

/-- A step along the tangent leaves the sphere: its length from the centre is
`√(radius² + ‖step‖²)`. -/
theorem a_tangent_step_from_a_sphere_ends_at_the_hypotenuse
    {radius : ℝ}
    {point step : Space}
    (point_is_on_the_sphere : ‖point‖ = radius)
    (step_is_tangent : inner ℝ point step = (0 : ℝ)) :
    ‖point + step‖ = √(radius ^ 2 + ‖step‖ ^ 2) := by
  have squares_add : ‖point + step‖ ^ 2 = radius ^ 2 + ‖step‖ ^ 2 := by
    rw [norm_add_sq_real, step_is_tangent, point_is_on_the_sphere]
    ring
  rw [← squares_add, Real.sqrt_sq (norm_nonneg _)]

/-- **On a sphere, noise along the tangent makes zero the wrong slope
across.** Move a point of the sphere by `step` and by `−step` along the
tangent. Both inputs are outside the sphere, at the same height. For a model
that is `value + slope × height` with `value` different from the label, the
average loss is zero at the slope `miss / height`, so it is lower there than at
slope zero. -/
theorem on_a_sphere_noise_along_the_tangent_makes_zero_slope_across_not_the_best
    {radius : ℝ}
    (radius_pos : 0 < radius)
    {point step : Space}
    (point_is_on_the_sphere : ‖point‖ = radius)
    (step_is_tangent : inner ℝ point step = (0 : ℝ))
    (step_ne_zero : step ≠ 0)
    (value label : ℝ)
    (there_is_a_miss : label ≠ value) :
    let height := fun input : Space => ‖input‖ - radius
    let average_loss := fun slope : ℝ =>
      ((label - (value + slope * height (point + step))) ^ 2
        + (label - (value + slope * height (point - step))) ^ 2) / 2
    let rise := √(radius ^ 2 + ‖step‖ ^ 2) - radius
    let best_slope := (label - value) / rise
    0 < rise ∧ average_loss best_slope = 0 ∧ 0 < average_loss 0 := by
  unfold_named_pieces
  have one_side := a_tangent_step_from_a_sphere_ends_at_the_hypotenuse
    point_is_on_the_sphere step_is_tangent
  have other_side : ‖point - step‖ = √(radius ^ 2 + ‖step‖ ^ 2) := by
    have tangent_back : inner ℝ point (-step) = (0 : ℝ) := by
      rw [inner_neg_right, step_is_tangent, neg_zero]
    have := a_tangent_step_from_a_sphere_ends_at_the_hypotenuse
      point_is_on_the_sphere tangent_back
    rwa [norm_neg, ← sub_eq_add_neg] at this
  have rise_pos : 0 < √(radius ^ 2 + ‖step‖ ^ 2) - radius := by
    have step_has_length : 0 < ‖step‖ := norm_pos_iff.mpr step_ne_zero
    have : radius < √(radius ^ 2 + ‖step‖ ^ 2) := by
      rw [Real.lt_sqrt radius_pos.le]
      have := pow_pos step_has_length 2
      linarith
    linarith
  refine ⟨rise_pos, ?_, ?_⟩
  · beta_reduce
    rw [one_side, other_side, div_mul_cancel₀ _ rise_pos.ne']
    ring
  · have miss_ne_zero : label - value ≠ 0 := sub_ne_zero.mpr there_is_a_miss
    have := pow_two_pos_of_ne_zero miss_ne_zero
    simp only [zero_mul, add_zero]
    linarith

/-- **With a constant profile the worst step in any direction is the flat
one.** The height of a point of the sphere moved by `step` changes by at most
the length of the step, and a step along the radius reaches that. -/
theorem on_a_sphere_with_a_constant_profile_the_worst_step_in_any_direction_is_the_flat_one
    {radius : ℝ}
    (radius_pos : 0 < radius)
    {point : Space}
    (point_is_on_the_sphere : ‖point‖ = radius)
    (slope miss : ℝ)
    {budget : ℝ}
    (budget_nonneg : 0 ≤ budget)
    (budget_is_at_most_radius : budget ≤ radius) :
    let height := fun input : Space => ‖input‖ - radius
    let miss_after := fun step : Space => |miss - slope * height (point + step)|
    let worst_miss := |miss| + |slope| * budget
    (∀ step, ‖step‖ ≤ budget → miss_after step ≤ worst_miss)
      ∧ ∃ step, ‖step‖ ≤ budget ∧ miss_after step = worst_miss := by
  unfold_named_pieces
  constructor
  · intro step step_within_budget
    have height_moves_little : |‖point + step‖ - radius| ≤ budget := by
      have := abs_norm_sub_norm_le (point + step) point
      rw [add_sub_cancel_left, point_is_on_the_sphere] at this
      exact this.trans step_within_budget
    calc |miss - slope * (‖point + step‖ - radius)|
        ≤ |miss| + |slope * (‖point + step‖ - radius)| := abs_sub _ _
      _ = |miss| + |slope| * |‖point + step‖ - radius| := by rw [abs_mul]
      _ ≤ |miss| + |slope| * budget := by
          have := mul_le_mul_of_nonneg_left height_moves_little (abs_nonneg slope)
          linarith
  · -- The flat statement picks the offset; take that step along the radius.
    have flat := the_worst_step_off_the_manifold_adds_the_slope_times_the_budget
      miss slope budget_nonneg
    simp only at flat
    obtain ⟨-, offset, within_budget, reached⟩ := flat
    refine ⟨(offset / radius) • point, ?_, ?_⟩
    · rw [norm_smul, point_is_on_the_sphere, Real.norm_eq_abs, abs_div,
        abs_of_pos radius_pos, div_mul_cancel₀ _ radius_pos.ne']
      exact within_budget
    · have scale_nonneg : 0 ≤ 1 + offset / radius := by
        have : -1 ≤ offset / radius := by
          rw [le_div_iff₀ radius_pos]
          have := (abs_le.mp within_budget).1
          linarith
        linarith
      have new_length : ‖point + (offset / radius) • point‖ = radius + offset := by
        have : point + (offset / radius) • point = (1 + offset / radius) • point := by
          rw [add_smul, one_smul]
        rw [this, norm_smul, Real.norm_eq_abs, abs_of_nonneg scale_nonneg,
          point_is_on_the_sphere]
        field_simp
      beta_reduce
      rw [new_length, add_sub_cancel_left]
      exact reached

/-- **Some profile makes a step in any direction worse than the flat formula.**
For any tangent step there is a profile on the sphere, zero at the point, with
which the miss after the step is larger than `|miss| + |slope| × ‖step‖`: the
step also moves the foot. -/
theorem on_a_sphere_some_profile_makes_a_step_in_any_direction_worse_than_the_flat_formula
    {radius : ℝ}
    (radius_pos : 0 < radius)
    {point step : Space}
    (point_is_on_the_sphere : ‖point‖ = radius)
    (step_is_tangent : inner ℝ point step = (0 : ℝ))
    (step_ne_zero : step ≠ 0)
    (slope miss : ℝ) :
    ∃ profile : Space → ℝ,
      let foot := fun input : Space => (radius / ‖input‖) • input
      let height := fun input : Space => ‖input‖ - radius
      let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
      let flat_worst_miss := |miss| + |slope| * ‖step‖
      profile point = 0 ∧ flat_worst_miss < |miss - model (point + step)| := by
  have step_has_length : 0 < ‖step‖ := norm_pos_iff.mpr step_ne_zero
  have end_length := a_tangent_step_from_a_sphere_ends_at_the_hypotenuse
    point_is_on_the_sphere step_is_tangent
  have end_length_pos : 0 < ‖point + step‖ := by
    rw [end_length]
    have := pow_pos step_has_length 2
    have := pow_pos radius_pos 2
    positivity
  -- How far along the step the new foot lies.
  set shift := radius / ‖point + step‖ * ‖step‖ ^ 2 with shift_def
  have shift_pos : 0 < shift :=
    mul_pos (div_pos radius_pos end_length_pos) (pow_pos step_has_length 2)
  set jump := 2 * |miss| + 2 * (|slope| * ‖step‖) + 1 with jump_def
  refine ⟨fun position => -(jump / shift) * inner ℝ step position, ?_⟩
  unfold_named_pieces
  refine ⟨?_, ?_⟩
  · beta_reduce
    rw [real_inner_comm, step_is_tangent, mul_zero]
  · have foot_shift :
        inner ℝ step ((radius / ‖point + step‖) • (point + step)) = shift := by
      rw [real_inner_smul_right, inner_add_right, real_inner_comm point step, step_is_tangent,
        zero_add, real_inner_self_eq_norm_sq]
    have profile_at_the_new_foot :
        -(jump / shift) * shift = -jump := by
      field_simp
    have height_is_small : |‖point + step‖ - radius| ≤ ‖step‖ := by
      have := abs_norm_sub_norm_le (point + step) point
      rwa [add_sub_cancel_left, point_is_on_the_sphere] at this
    have charge_is_small :
        slope * (‖point + step‖ - radius) ≤ |slope| * ‖step‖ := by
      calc slope * (‖point + step‖ - radius)
          ≤ |slope * (‖point + step‖ - radius)| := le_abs_self _
        _ = |slope| * |‖point + step‖ - radius| := abs_mul _ _
        _ ≤ |slope| * ‖step‖ :=
            mul_le_mul_of_nonneg_left height_is_small (abs_nonneg slope)
    unfold EVALUATE_MODEL_ON_A_CURVED_SHEET
    beta_reduce
    rw [foot_shift, profile_at_the_new_foot]
    refine lt_of_lt_of_le ?_ (le_abs_self _)
    have := neg_abs_le miss
    simp only [jump_def]
    linarith

end Sphere

end DimpleTraining

end SquigglyLine
