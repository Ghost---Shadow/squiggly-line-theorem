/-
The dimpled manifold: what training does to the slope across the sheet, and
curved sheets.

`Dimple.lean` (in the folder `the-dimpled-manifold`) says that the loss on real
data cannot see the slope across the sheet, and that the nearest adversarial
input is the error over that slope away. It left three questions open: what
training does to the slope, why the slope ends up large, and whether the sheet
has to be flat. This file answers the first and the third and says what the
second depends on.

The plain English of the proofs.

Training.

* On real data the output does not depend on the slope across the sheet, so
  the slope of the loss in it is zero
  (`the_slope_of_the_loss_in_the_dimple_slope_is_zero_on_real_data`): a
  function that does not change has slope zero.
* So gradient descent on real data leaves the slope across the sheet where it
  started (`gradient_descent_on_real_data_leaves_the_dimple_slope_where_it_started`),
  and with weight decay each step multiplies it by
  `1 − learning_rate × decay`
  (`weight_decay_shrinks_the_dimple_slope_by_a_fixed_factor_each_step`): the
  step is the weight minus the learning rate times the decay times the weight,
  and nothing else. The adversarial step, the error over the slope, grows by
  the inverse factor
  (`weight_decay_lengthens_the_adversarial_step_by_the_inverse_factor`).
* Noise off the sheet charges the slope. With the input moved off the sheet by
  `+noise` and by `−noise`, the average squared loss is the squared miss plus
  `slope² × noise²`
  (`noise_off_the_manifold_charges_the_dimple_slope_squared`): the cross terms
  cancel. So with such noise the best slope across the sheet is zero
  (`with_noise_off_the_manifold_the_best_dimple_slope_is_zero`).
* The worst step off the sheet within a budget makes the miss
  `|miss| + |slope| × budget`
  (`the_worst_step_off_the_manifold_adds_the_slope_times_the_budget`): the
  triangle inequality, and the step that points the way the miss already
  points reaches it. Training against that step charges the slope too.

Two layers. The output is `outer × (inner_along × position + inner_across × height)`.

* Its slope across the sheet is `outer × inner_across`
  (`the_dimple_slope_of_two_layers_is_the_outer_weight_times_the_inner_weight_across`).
* On real data the slope of the loss in `inner_across` is zero
  (`the_slope_of_the_loss_in_the_inner_weight_across_is_zero_on_real_data`), so
  that weight stays at its start. The outer weight is trained by the real
  data. So the slope across the sheet changes by the factor by which the outer
  weight changes
  (`the_dimple_slope_of_two_layers_grows_with_the_outer_weight`): it starts at
  whatever the random start gave it, and it grows when the outer weight grows.

Curved sheets. A sheet is described by three maps: `foot` sends an input to
the point of the sheet under it, `height` says how far off the sheet it is,
and `place position height` is the input at that height over that point. They
fit together: the foot of a placed input is the position, its height is the
height, and moving along `place` by a height moves the input by that distance.
The model is `profile (foot input) + slope × height input`.

* On the sheet the loss does not see the slope
  (`on_a_curved_sheet_the_loss_does_not_see_the_slope_across`).
* Any label is one step off the sheet, of length the error over the slope
  (`on_a_curved_sheet_any_label_is_one_step_off_the_sheet`).
* A sphere is such a sheet, with the step along the radius
  (`a_sphere_is_a_curved_sheet`): scaling a point of the sphere by
  `1 + height / radius` moves it by `|height|`, changes its length by
  `height`, and scaling back gives the point again.

Definitions: `TAKE_STEP_ON_THE_DIMPLE_SLOPE`, `GET_TWO_LAYER_DIMPLED_OUTPUT`,
`EVALUATE_MODEL_ON_A_CURVED_SHEET`.
-/
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Normed.Module.Basic
import Mathlib.Tactic
import «connection-to-generalisation-and-robustness».«the-dimpled-manifold».Dimple

namespace SquigglyLine

namespace DimpleTraining

/-! ### Training the slope across the sheet -/

/-- **The slope of the loss in the dimple slope is zero on real data.** -/
theorem the_slope_of_the_loss_in_the_dimple_slope_is_zero_on_real_data
    {Position : Type*}
    (loss_fn : RealFunction)
    (profile : Model Position)
    (position : Position)
    (label : ℝ)
    (slope : ℝ) :
    HasDerivAt
      (fun dimple_slope =>
        loss_fn (label
          - EVALUATE_DIMPLED_MODEL profile dimple_slope (PLACE_ON_MANIFOLD position)))
      0 slope := by
  have loss_is_the_same_at_every_slope :
      (fun dimple_slope : ℝ =>
        loss_fn (label
          - EVALUATE_DIMPLED_MODEL profile dimple_slope (PLACE_ON_MANIFOLD position)))
        = fun _ => loss_fn (label - profile position) := by
    funext dimple_slope
    simp [EVALUATE_DIMPLED_MODEL, PLACE_ON_MANIFOLD]
  rw [loss_is_the_same_at_every_slope]
  exact hasDerivAt_const _ _

/-- One step of gradient descent with weight decay on the slope across the
sheet. `slope_of_the_loss` is the slope of the loss in it, which is zero on
real data.

PyTorch: `dimple_slope - learning_rate * (slope_of_the_loss + decay * dimple_slope)` -/
def TAKE_STEP_ON_THE_DIMPLE_SLOPE
    (learning_rate : ℝ)
    (decay : ℝ)
    (slope_of_the_loss : ℝ)
    (dimple_slope : ℝ) : ℝ :=
  dimple_slope - learning_rate * (slope_of_the_loss + decay * dimple_slope)

/-- **Weight decay shrinks the dimple slope by a fixed factor each step.** On
real data, where the slope of the loss is zero, `step_count` steps multiply
the slope across the sheet by `(1 − learning_rate × decay) ^ step_count`. -/
theorem weight_decay_shrinks_the_dimple_slope_by_a_fixed_factor_each_step
    (learning_rate : ℝ)
    (decay : ℝ)
    (start : ℝ)
    (step_count : ℕ) :
    let trained := (TAKE_STEP_ON_THE_DIMPLE_SLOPE learning_rate decay 0)^[step_count] start
    let share_left := (1 - learning_rate * decay) ^ step_count
    trained = share_left * start := by
  unfold_named_pieces
  induction step_count with
  | zero => simp
  | succ step_count so_far =>
    rw [Function.iterate_succ_apply', so_far, pow_succ]
    unfold TAKE_STEP_ON_THE_DIMPLE_SLOPE
    ring

/-- **Gradient descent on real data leaves the dimple slope where it
started.** Without weight decay no step moves it. -/
theorem gradient_descent_on_real_data_leaves_the_dimple_slope_where_it_started
    (learning_rate : ℝ)
    (start : ℝ)
    (step_count : ℕ) :
    let trained := (TAKE_STEP_ON_THE_DIMPLE_SLOPE learning_rate 0 0)^[step_count] start
    trained = start := by
  unfold_named_pieces
  have with_no_decay :=
    weight_decay_shrinks_the_dimple_slope_by_a_fixed_factor_each_step
      learning_rate 0 start step_count
  simp only at with_no_decay
  rw [with_no_decay]
  simp

/-- **Weight decay lengthens the adversarial step by the inverse factor.** The
adversarial step is the error over the slope across the sheet. After
`step_count` steps with weight decay it is the step at the start over
`(1 − learning_rate × decay) ^ step_count`. -/
theorem weight_decay_lengthens_the_adversarial_step_by_the_inverse_factor
    (learning_rate : ℝ)
    (decay : ℝ)
    (start : ℝ)
    (error : ℝ)
    (step_count : ℕ) :
    let trained := (TAKE_STEP_ON_THE_DIMPLE_SLOPE learning_rate decay 0)^[step_count] start
    let share_left := (1 - learning_rate * decay) ^ step_count
    let step_after := error / trained
    let step_before := error / start
    step_after = step_before / share_left := by
  unfold_named_pieces
  have slope_after :=
    weight_decay_shrinks_the_dimple_slope_by_a_fixed_factor_each_step
      learning_rate decay start step_count
  simp only at slope_after
  rw [slope_after, div_div, mul_comm]

/-- **Noise off the manifold charges the dimple slope squared.** Move a real
input off the sheet by `noise` and by `−noise`. The average of the two squared
losses is the squared miss on the sheet plus `slope² × noise²`. -/
theorem noise_off_the_manifold_charges_the_dimple_slope_squared
    {Position : Type*}
    (profile : Model Position)
    (slope : ℝ)
    (position : Position)
    (label : ℝ)
    (noise : ℝ) :
    let dimpled_model := EVALUATE_DIMPLED_MODEL profile slope
    let input_above : DimpledInput Position := (position, noise)
    let input_below : DimpledInput Position := (position, -noise)
    let average_loss :=
      ((label - dimpled_model input_above) ^ 2 + (label - dimpled_model input_below) ^ 2) / 2
    let miss_on_the_sheet := label - profile position
    average_loss = miss_on_the_sheet ^ 2 + slope ^ 2 * noise ^ 2 := by
  unfold_named_pieces
  unfold EVALUATE_DIMPLED_MODEL
  ring

/-- **With noise off the manifold the best dimple slope is zero.** The loss
with noise is at least the loss at slope zero, and it is equal only at slope
zero. -/
theorem with_noise_off_the_manifold_the_best_dimple_slope_is_zero
    (miss : ℝ)
    (slope : ℝ)
    {noise : ℝ}
    (noise_ne_zero : noise ≠ 0) :
    let loss_with_noise := miss ^ 2 + slope ^ 2 * noise ^ 2
    let loss_at_slope_zero := miss ^ 2
    loss_at_slope_zero ≤ loss_with_noise
      ∧ (loss_with_noise = loss_at_slope_zero ↔ slope = 0) := by
  unfold_named_pieces
  have charge_nonneg : 0 ≤ slope ^ 2 * noise ^ 2 := by positivity
  refine ⟨by linarith, ?_⟩
  constructor
  · intro losses_are_equal
    have charge_is_zero : slope ^ 2 * noise ^ 2 = 0 := by linarith
    rcases mul_eq_zero.mp charge_is_zero with slope_squared_is_zero
        | noise_squared_is_zero
    · exact pow_eq_zero_iff two_ne_zero |>.mp slope_squared_is_zero
    · exact absurd (pow_eq_zero_iff two_ne_zero
          |>.mp noise_squared_is_zero) noise_ne_zero
  · intro slope_is_zero
    rw [slope_is_zero]
    ring

/-- **The worst step off the manifold adds the slope times the budget.** For
every step off the sheet of height at most `budget`, the miss is at most
`|miss| + |slope| × budget`, and one such step reaches it. -/
theorem the_worst_step_off_the_manifold_adds_the_slope_times_the_budget
    (miss : ℝ)
    (slope : ℝ)
    {budget : ℝ}
    (budget_nonneg : 0 ≤ budget) :
    let worst_miss := |miss| + |slope| * budget
    (∀ height, |height| ≤ budget → |miss - slope * height| ≤ worst_miss)
      ∧ ∃ height, |height| ≤ budget ∧ |miss - slope * height| = worst_miss := by
  unfold_named_pieces
  constructor
  · intro height height_within_budget
    calc |miss - slope * height|
        ≤ |miss| + |slope * height| := abs_sub _ _
      _ = |miss| + |slope| * |height| := by rw [abs_mul]
      _ ≤ |miss| + |slope| * budget := by
          have step_is_bounded :=
            mul_le_mul_of_nonneg_left height_within_budget (abs_nonneg slope)
          linarith
  · rcases le_total 0 miss with miss_nonneg | miss_nonpos <;>
      rcases le_total 0 slope with slope_nonneg | slope_nonpos
    · refine ⟨-budget, by rw [abs_neg, abs_of_nonneg budget_nonneg], ?_⟩
      rw [abs_of_nonneg miss_nonneg, abs_of_nonneg slope_nonneg,
        abs_of_nonneg (by nlinarith [mul_nonneg slope_nonneg budget_nonneg])]
      ring
    · refine ⟨budget, by rw [abs_of_nonneg budget_nonneg], ?_⟩
      rw [abs_of_nonneg miss_nonneg, abs_of_nonpos slope_nonpos,
        abs_of_nonneg (by
          nlinarith [mul_nonneg (neg_nonneg.mpr slope_nonpos) budget_nonneg])]
      ring
    · refine ⟨budget, by rw [abs_of_nonneg budget_nonneg], ?_⟩
      rw [abs_of_nonpos miss_nonpos, abs_of_nonneg slope_nonneg,
        abs_of_nonpos (by nlinarith [mul_nonneg slope_nonneg budget_nonneg])]
      ring
    · refine ⟨-budget, by rw [abs_neg, abs_of_nonneg budget_nonneg], ?_⟩
      rw [abs_of_nonpos miss_nonpos, abs_of_nonpos slope_nonpos,
        abs_of_nonpos (by
          nlinarith [mul_nonneg (neg_nonneg.mpr slope_nonpos) budget_nonneg])]
      ring

/-! ### Two layers -/

/-- A model with two layers on a flat sheet: one unit with a weight along the
sheet and a weight across it, and an outer weight.

PyTorch: `outer * (inner_along * position + inner_across * height)` -/
def GET_TWO_LAYER_DIMPLED_OUTPUT
    (outer inner_along inner_across : ℝ)
    (position height : ℝ) : ℝ :=
  outer * (inner_along * position + inner_across * height)

/-- **The dimple slope of two layers is the outer weight times the inner
weight across.** The output is the output on the sheet plus
`outer × inner_across × height`. -/
theorem the_dimple_slope_of_two_layers_is_the_outer_weight_times_the_inner_weight_across
    (outer inner_along inner_across : ℝ)
    (position height : ℝ) :
    let output := GET_TWO_LAYER_DIMPLED_OUTPUT outer inner_along inner_across position height
    let output_on_the_sheet :=
      GET_TWO_LAYER_DIMPLED_OUTPUT outer inner_along inner_across position 0
    let dimple_slope := outer * inner_across
    output = output_on_the_sheet + dimple_slope * height := by
  unfold_named_pieces
  unfold GET_TWO_LAYER_DIMPLED_OUTPUT
  ring

/-- **The slope of the loss in the inner weight across is zero on real data.**
So gradient descent on real data leaves that weight at its start. -/
theorem the_slope_of_the_loss_in_the_inner_weight_across_is_zero_on_real_data
    (loss_fn : RealFunction)
    (outer inner_along : ℝ)
    (position : ℝ)
    (label : ℝ)
    (inner_across : ℝ) :
    HasDerivAt
      (fun weight_across =>
        loss_fn (label
          - GET_TWO_LAYER_DIMPLED_OUTPUT outer inner_along weight_across position 0))
      0 inner_across := by
  have loss_is_the_same_at_every_weight :
      (fun weight_across : ℝ =>
        loss_fn (label
          - GET_TWO_LAYER_DIMPLED_OUTPUT outer inner_along weight_across position 0))
        = fun _ => loss_fn (label - outer * (inner_along * position)) := by
    funext weight_across
    simp [GET_TWO_LAYER_DIMPLED_OUTPUT]
  rw [loss_is_the_same_at_every_weight]
  exact hasDerivAt_const _ _

/-- **The dimple slope of two layers grows with the outer weight.** The inner
weight across the sheet does not train. So when training takes the outer
weight from `outer_before` to `outer_after`, the slope across the sheet is
multiplied by `outer_after / outer_before`. -/
theorem the_dimple_slope_of_two_layers_grows_with_the_outer_weight
    {outer_before : ℝ}
    (outer_after : ℝ)
    (inner_across : ℝ)
    (outer_before_ne_zero : outer_before ≠ 0) :
    let dimple_slope_before := outer_before * inner_across
    let dimple_slope_after := outer_after * inner_across
    let growth_of_the_outer_weight := outer_after / outer_before
    dimple_slope_after = growth_of_the_outer_weight * dimple_slope_before := by
  unfold_named_pieces
  field_simp

/-! ### Curved sheets -/

/-- A model on a curved sheet. `foot` sends an input to the point of the sheet
under it and `height` says how far off the sheet the input is. The model is
`profile` at the foot plus `slope` times the height.

PyTorch: `profile(foot(input)) + slope * height(input)` -/
def EVALUATE_MODEL_ON_A_CURVED_SHEET
    {Input Position : Type*}
    (profile : Position → ℝ)
    (slope : ℝ)
    (foot : Input → Position)
    (height : Input → ℝ) : Input → ℝ :=
  fun input => profile (foot input) + slope * height input

/-- **On a curved sheet the loss does not see the slope across.** At an input
on the sheet, every loss of the model is the loss of `profile`. -/
theorem on_a_curved_sheet_the_loss_does_not_see_the_slope_across
    {Input Position : Type*}
    (loss_fn : RealFunction)
    (profile : Position → ℝ)
    (slope : ℝ)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    (foot_of_a_placed_input : ∀ position offset, foot (place position offset) = position)
    (height_of_a_placed_input : ∀ position offset, height (place position offset) = offset)
    (position : Position)
    (label : ℝ) :
    let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
    let input_on_the_sheet := place position 0
    loss_fn (label - model input_on_the_sheet) = loss_fn (label - profile position) := by
  unfold_named_pieces
  unfold EVALUATE_MODEL_ON_A_CURVED_SHEET
  rw [foot_of_a_placed_input, height_of_a_placed_input]
  simp

/-- **On a curved sheet any label is one step off the sheet.** The input at
the height `(label − profile position) / slope` over a point of the sheet gets
the label, and it is `|label − profile position| / |slope|` away from that
point. -/
theorem on_a_curved_sheet_any_label_is_one_step_off_the_sheet
    {Input Position : Type*} [PseudoMetricSpace Input]
    (profile : Position → ℝ)
    {slope : ℝ}
    (slope_ne_zero : slope ≠ 0)
    (foot : Input → Position)
    (height : Input → ℝ)
    (place : Position → ℝ → Input)
    (foot_of_a_placed_input : ∀ position offset, foot (place position offset) = position)
    (height_of_a_placed_input : ∀ position offset, height (place position offset) = offset)
    (a_step_is_as_long_as_its_height :
      ∀ position offset, dist (place position offset) (place position 0) = |offset|)
    (position : Position)
    (label : ℝ) :
    let model := EVALUATE_MODEL_ON_A_CURVED_SHEET profile slope foot height
    let adversarial_input := place position ((label - profile position) / slope)
    let input_on_the_sheet := place position 0
    model adversarial_input = label
      ∧ dist adversarial_input input_on_the_sheet = |label - profile position| / |slope| := by
  unfold_named_pieces
  constructor
  · unfold EVALUATE_MODEL_ON_A_CURVED_SHEET
    rw [foot_of_a_placed_input, height_of_a_placed_input]
    field_simp
    ring
  · rw [a_step_is_as_long_as_its_height, abs_div]

/-- **A sphere is a curved sheet.** Take a point of the sphere of radius
`radius` and scale it by `1 + offset / radius`, for an offset above `−radius`.
The scaled point is `|offset|` away from the point, its length is
`radius + offset`, and scaling it back to the sphere gives the point again. So
the three maps of a curved sheet exist for a sphere: the foot is the point of
the sphere on the same ray, the height is the length minus the radius, and the
step off the sheet is along the radius. -/
theorem a_sphere_is_a_curved_sheet
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    {radius : ℝ}
    (radius_pos : 0 < radius)
    {point : Space}
    (point_is_on_the_sphere : ‖point‖ = radius)
    {offset : ℝ}
    (offset_is_above_minus_radius : -radius < offset) :
    let placed := (1 + offset / radius) • point
    let foot_of_placed := (radius / ‖placed‖) • placed
    dist placed point = |offset|
      ∧ ‖placed‖ - radius = offset
      ∧ foot_of_placed = point := by
  unfold_named_pieces
  have scale_pos : 0 < 1 + offset / radius := by
    have ratio_is_above_minus_one : -1 < offset / radius := by
      rw [lt_div_iff₀ radius_pos]
      linarith
    linarith
  have length_of_placed : ‖(1 + offset / radius) • point‖ =
      radius + offset := by
    rw [norm_smul, point_is_on_the_sphere, Real.norm_eq_abs,
        abs_of_pos scale_pos]
    field_simp
  refine ⟨?_, ?_, ?_⟩
  · have difference_is_a_scaled_point :
        (1 + offset / radius) • point - point = (offset / radius) • point := by
      rw [add_smul, one_smul, add_sub_cancel_left]
    rw [dist_eq_norm, difference_is_a_scaled_point, norm_smul,
        point_is_on_the_sphere,
      Real.norm_eq_abs, abs_div, abs_of_pos radius_pos]
    field_simp
  · rw [length_of_placed]
    ring
  · rw [length_of_placed, smul_smul]
    have scales_cancel : radius / (radius + offset) *
        (1 + offset / radius) = 1 := by
      have sum_pos : 0 < radius + offset := by linarith
      field_simp
    rw [scales_cancel, one_smul]

end DimpleTraining

end SquigglyLine
