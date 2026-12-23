/-
How far the step rules can move the weights: four statements for the page
"Rules for the step: Adam, clipping, low-rank training and rounding".

In plain English.

* **Adam with no memory ignores clipping.** Clipping multiplies the whole
  gradient by one positive number. An Adam step with no memory is the sign of
  each coordinate, and a positive factor does not change a sign. So clipping
  before such a step changes nothing.
* **Adam's travel.** Each coordinate of a memoryless Adam step is minus one,
  zero or one, so the step has length at most the square root of the number
  of weights. After `step_count` steps of size `learning_rate` the weights
  have moved at most `step_count * |learning_rate| * √weight_count`.
* **Clipped steps needed for a distance.** Clipped steps move at most
  `|learning_rate| * limit` each (`clipping_caps_the_travel`). Weights that
  have moved a distance `distance` therefore took at least
  `distance / (|learning_rate| * limit)` steps.
* **Every fit is at least the travel away.** The travel is the distance to
  the nearest fit, so any fit, and with it any fit inside a restricted family
  (a fixed rank, a subspace, a mask), is at least that far from the start.

Theorems:
* `adam_with_no_memory_ignores_clipping`
* `adam_step_is_at_most_one_in_size`
* `adam_travel_is_at_most_steps_times_rate_times_root_of_the_weight_count`
* `clipped_steps_needed_for_a_distance`
* `every_fit_is_at_least_the_travel_away`
-/
import Mathlib.Analysis.InnerProductSpace.PiL2
import «fundamentals-adam-adamw-and-clipping».«adam-and-clipping».StepRules

namespace SquigglyLine

section AdamAndClipping

variable {Coordinates : Type*} [Fintype Coordinates]

/-- **Adam with no memory ignores clipping.** Clipping the gradient to any
positive limit leaves every coordinate of the memoryless Adam step as it
was. -/
theorem adam_with_no_memory_ignores_clipping
    {limit : ℝ}
    (limit_pos : 0 < limit)
    (gradient : EuclideanSpace ℝ Coordinates)
    (coordinate : Coordinates) :
    let clipped_step := TAKE_ADAM_STEP ((CLIP limit gradient) coordinate)
    let step         := TAKE_ADAM_STEP (gradient coordinate)
    clipped_step = step := by
  intro clipped_step step
  show TAKE_ADAM_STEP ((CLIP limit gradient) coordinate)
    = TAKE_ADAM_STEP (gradient coordinate)
  rcases eq_or_ne gradient 0 with rfl | gradient_ne_zero
  · simp [CLIP]
  have length_pos : 0 < ‖gradient‖ := norm_pos_iff.mpr gradient_ne_zero
  -- Clipping multiplies by a positive number.
  have scale_pos : 0 < min 1 (limit / ‖gradient‖) :=
    lt_min one_pos (div_pos limit_pos length_pos)
  have clipped_coordinate :
      (CLIP limit gradient) coordinate
        = min 1 (limit / ‖gradient‖) * gradient coordinate := by
    simp [CLIP]
  rw [clipped_coordinate]
  exact adam_step_ignores_the_loss_scale scale_pos (gradient coordinate)

/-- One coordinate of a memoryless Adam step is at most one in size. -/
theorem adam_step_is_at_most_one_in_size
    (gradient : ℝ) :
    let step_size := |TAKE_ADAM_STEP gradient|
    step_size ≤ 1 := by
  intro step_size
  show |TAKE_ADAM_STEP gradient| ≤ 1
  rcases eq_or_ne gradient 0 with rfl | gradient_ne_zero
  · simp [TAKE_ADAM_STEP]
  · exact (adam_moves_every_coordinate_the_same_distance gradient_ne_zero).le

/-- **Adam's travel.** After `step_count` memoryless Adam steps of size
`learning_rate`, the weights have moved at most
`step_count * |learning_rate| * √weight_count`, whatever the gradients
were. -/
theorem adam_travel_is_at_most_steps_times_rate_times_root_of_the_weight_count
    (gradients : GradientPerStep (EuclideanSpace ℝ Coordinates))
    (adam_steps : GradientPerStep (EuclideanSpace ℝ Coordinates))
    (steps_are_adam_steps : ∀ step coordinate,
      adam_steps step coordinate = TAKE_ADAM_STEP (gradients step coordinate))
    (learning_rate : ℝ)
    (step_count : ℕ) :
    let total_move : EuclideanSpace ℝ Coordinates :=
      ∑ k ∈ Finset.range step_count, learning_rate • adam_steps k
    let travel       := ‖total_move‖
    let weight_count : ℝ := Fintype.card Coordinates
    let travel_cap : ℝ := step_count * (|learning_rate| * √weight_count)  -- each step is at most `√weight_count` long
    travel ≤ travel_cap := by
  intro total_move travel weight_count travel_cap
  have one_step_length : ∀ k, ‖adam_steps k‖ ≤ √weight_count := by
    intro k
    rw [EuclideanSpace.norm_eq]
    apply Real.sqrt_le_sqrt
    calc ∑ coordinate, ‖adam_steps k coordinate‖ ^ 2
        ≤ ∑ _coordinate : Coordinates, (1 : ℝ) :=
          Finset.sum_le_sum fun coordinate _ => by
            rw [steps_are_adam_steps, Real.norm_eq_abs]
            have step_size := adam_step_is_at_most_one_in_size (gradients k coordinate)
            simp only at step_size
            nlinarith [abs_nonneg (TAKE_ADAM_STEP (gradients k coordinate))]
      _ = weight_count := by simp [weight_count]
  show ‖∑ k ∈ Finset.range step_count, learning_rate • adam_steps k‖
    ≤ step_count * (|learning_rate| * √weight_count)
  calc ‖∑ k ∈ Finset.range step_count, learning_rate • adam_steps k‖
      ≤ ∑ k ∈ Finset.range step_count, ‖learning_rate • adam_steps k‖ :=
        norm_sum_le _ _
    _ ≤ ∑ _k ∈ Finset.range step_count, |learning_rate| * √weight_count :=
        Finset.sum_le_sum fun k _ => by
          rw [norm_smul, Real.norm_eq_abs]
          exact mul_le_mul_of_nonneg_left (one_step_length k) (abs_nonneg _)
    _ = step_count * (|learning_rate| * √weight_count) := by simp

end AdamAndClipping

section ClippedSteps

variable {Weights : Type*}
  [NormedAddCommGroup Weights] [NormedSpace ℝ Weights]

/-- **Clipped steps needed for a distance.** If `step_count` steps of size
`learning_rate`, with gradients clipped to `limit`, have moved the weights by
at least `distance`, then `step_count` is at least
`distance / (|learning_rate| * limit)`. -/
theorem clipped_steps_needed_for_a_distance
    {limit learning_rate distance : ℝ}
    (limit_pos : 0 < limit)
    (learning_rate_ne_zero : learning_rate ≠ 0)
    (gradients : GradientPerStep Weights)
    (step_count : ℕ)
    (moved_at_least_distance :
      distance ≤ ‖∑ k ∈ Finset.range step_count,
        learning_rate • CLIP limit (gradients k)‖) :
    let longest_step := |learning_rate| * limit
    let steps_needed := distance / longest_step
    steps_needed ≤ step_count := by
  intro longest_step steps_needed
  have longest_step_pos : 0 < |learning_rate| * limit :=
    mul_pos (abs_pos.mpr learning_rate_ne_zero) limit_pos
  have travel_cap :=
    clipping_caps_the_travel limit_pos.le gradients learning_rate step_count
  simp only at travel_cap
  show distance / (|learning_rate| * limit) ≤ step_count
  rw [div_le_iff₀ longest_step_pos]
  linarith

end ClippedSteps

section RestrictedFits

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [NormedSpace ℝ Weights]
  [NormedAddCommGroup Outputs] [NormedSpace ℝ Outputs]

/-- **Every fit is at least the travel away.** Any weights that fit the data,
for example the best fit of a fixed rank or the fit inside any other
restricted family, are at least as far from the start as the nearest fit. -/
theorem every_fit_is_at_least_the_travel_away
    (predict : LinearPredictor Weights Outputs)
    (labels : Outputs)
    (start_weights : Weights)
    {weights : Weights}
    (weights_fit : predict weights = labels) :
    let travel           := GET_TRAVEL predict labels start_weights
    let distance_to_fit  := ‖weights - start_weights‖
    travel ≤ distance_to_fit := by
  intro travel distance_to_fit
  show GET_TRAVEL predict labels start_weights ≤ ‖weights - start_weights‖
  refine csInf_le ⟨0, ?_⟩ ⟨weights, weights_fit, rfl⟩
  rintro distance ⟨other_weights, -, rfl⟩
  exact norm_nonneg _

end RestrictedFits

end SquigglyLine
