/-
# Adam with memory, decay inside and outside, and rounding a deep stack

`AdamW.lean` treats Adam with no memory. This file treats Adam as it is used,
with its two running averages, and `eps = 0`.

## The argument, in plain English

1. **Scaling the loss changes nothing**
   (`adam_with_memory_and_no_eps_does_not_see_a_rescaling_of_the_loss`).
   Multiply the loss by `scale > 0`. Every gradient is multiplied by `scale`,
   so the average of the gradients is multiplied by `scale` and the average of
   their squares by `scale ^ 2`. The step divides the first by the square root
   of the second, so `scale` cancels. By induction the weights are the same at
   every step.

2. **Decay inside the gradient is scaled by Adam**
   (`with_the_decay_inside_the_gradient_scaling_the_loss_is_dividing_the_decay`).
   `scale × gradient + decay × weight` is
   `scale × (gradient + (decay / scale) × weight)`, so by 1 the run is the run
   with the decay divided by `scale`.

3. **Decoupled decay is not**
   (`decoupled_decay_with_memory_does_not_see_a_rescaling_of_the_loss`). The
   decay is subtracted after the division, so the same `decay` acts whatever
   the scale of the loss. With the decay inside, two scales can send the first
   step in opposite directions
   (`with_the_decay_inside_two_loss_scales_can_step_in_opposite_directions`).

4. **Rounding through a deep stack**
   (`rounding_every_layer_of_a_deep_stack_moves_the_output_by_at_most_each_error_times_the_later_slopes`).
   Run the true layers and the rounded layers from the same input. After one
   more layer the distance is at most the slope of the rounded layer times the
   distance so far, plus what rounding that layer changes at the true stream.
   Unrolling gives each layer's error times the slopes of all later layers.
-/
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Analysis.Normed.Operator.Basic
import Mathlib.Topology.MetricSpace.Lipschitz
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open NNReal

section Memory

variable {Coordinates : Type*}

/-- What Adam carries from step to step: the weights, the running average of
the gradients and the running average of their squares. -/
structure ADAM_STATE (Coordinates : Type*) where
  weight : Coordinates → ℝ
  first_average : Coordinates → ℝ
  second_average : Coordinates → ℝ

/-- The state after `step_count` steps of Adam with `eps = 0`, with the decay
`inside_decay` added to the gradient and `outside_decay` applied to the
weight alone. Python:
```
m = beta1 * m + (1 - beta1) * g
v = beta2 * v + (1 - beta2) * g ** 2
w = w - rate * (m / (1 - beta1 ** t)) / sqrt(v / (1 - beta2 ** t)) - rate * outside_decay * w
```
with `g = gradient(t, w) + inside_decay * w`. -/
noncomputable def RUN_ADAM
    (first_memory second_memory rate inside_decay outside_decay : ℝ)
    (gradient : ℕ → (Coordinates → ℝ) → (Coordinates → ℝ))
    (start : Coordinates → ℝ) : ℕ → ADAM_STATE Coordinates
  | 0 => ⟨start, 0, 0⟩
  | step_count + 1 =>
    let state := RUN_ADAM first_memory second_memory rate inside_decay outside_decay
      gradient start step_count
    let pull := fun i => gradient step_count state.weight i + inside_decay * state.weight i
    let first := fun i => first_memory * state.first_average i + (1 - first_memory) * pull i
    let second := fun i =>
      second_memory * state.second_average i + (1 - second_memory) * pull i ^ 2
    ⟨fun i => state.weight i
        - rate * ((first i / (1 - first_memory ^ (step_count + 1)))
          / √(second i / (1 - second_memory ^ (step_count + 1))))
        - rate * outside_decay * state.weight i,
      first, second⟩

/-- **Two runs whose pulls differ by one positive factor have the same
weights.** The first average is larger by the factor and the second by its
square. -/
theorem two_adam_runs_whose_pulls_differ_by_a_positive_factor_have_the_same_weights
    (first_memory second_memory rate : ℝ)
    (inside_decay other_inside_decay outside_decay : ℝ)
    (gradient other_gradient : ℕ → (Coordinates → ℝ) → (Coordinates → ℝ))
    (start : Coordinates → ℝ)
    {scale : ℝ} (scale_pos : 0 < scale)
    (the_pulls_differ_by_the_factor : ∀ step_count weight i,
      other_gradient step_count weight i + other_inside_decay * weight i
        = scale * (gradient step_count weight i + inside_decay * weight i))
    (step_count : ℕ) :
    let run := RUN_ADAM first_memory second_memory rate inside_decay outside_decay
      gradient start step_count
    let other_run := RUN_ADAM first_memory second_memory rate other_inside_decay outside_decay
      other_gradient start step_count
    other_run.weight = run.weight
      ∧ other_run.first_average = (fun i => scale * run.first_average i)
      ∧ other_run.second_average = (fun i => scale ^ 2 * run.second_average i) := by
  intro run other_run
  simp only [run, other_run]
  clear run other_run
  induction step_count with
  | zero =>
    refine ⟨rfl, ?_, ?_⟩ <;> funext i <;> simp [RUN_ADAM]
  | succ step_count same =>
    obtain ⟨same_weight, scaled_first, scaled_second⟩ := same
    have new_first : ∀ i,
        (RUN_ADAM first_memory second_memory rate other_inside_decay outside_decay
            other_gradient start (step_count + 1)).first_average i
          = scale * (RUN_ADAM first_memory second_memory rate inside_decay outside_decay
              gradient start (step_count + 1)).first_average i := by
      intro i
      simp only [RUN_ADAM]
      rw [same_weight, scaled_first, the_pulls_differ_by_the_factor]
      ring
    have new_second : ∀ i,
        (RUN_ADAM first_memory second_memory rate other_inside_decay outside_decay
            other_gradient start (step_count + 1)).second_average i
          = scale ^ 2 * (RUN_ADAM first_memory second_memory rate inside_decay outside_decay
              gradient start (step_count + 1)).second_average i := by
      intro i
      simp only [RUN_ADAM]
      rw [same_weight, scaled_second, the_pulls_differ_by_the_factor]
      ring
    refine ⟨?_, funext new_first, funext new_second⟩
    funext i
    have first_i := new_first i
    have second_i := new_second i
    simp only [RUN_ADAM] at first_i second_i ⊢
    rw [first_i, second_i, same_weight, mul_div_assoc scale, mul_div_assoc (scale ^ 2),
      Real.sqrt_mul (sq_nonneg scale), Real.sqrt_sq scale_pos.le,
      mul_div_mul_left _ _ scale_pos.ne']

/-- **Adam with memory and `eps = 0` does not see a rescaling of the loss.**
With no decay inside the gradient, multiplying the loss, and so every
gradient, by a positive number leaves the weights the same at every step. -/
theorem adam_with_memory_and_no_eps_does_not_see_a_rescaling_of_the_loss
    (first_memory second_memory rate : ℝ)
    (gradient : ℕ → (Coordinates → ℝ) → (Coordinates → ℝ))
    (start : Coordinates → ℝ)
    {scale : ℝ} (scale_pos : 0 < scale)
    (step_count : ℕ) :
    let scaled_gradient := fun step weight i => scale * gradient step weight i
    (RUN_ADAM first_memory second_memory rate 0 0 scaled_gradient start step_count).weight
      = (RUN_ADAM first_memory second_memory rate 0 0 gradient start step_count).weight := by
  intro scaled_gradient
  exact (two_adam_runs_whose_pulls_differ_by_a_positive_factor_have_the_same_weights
    first_memory second_memory rate 0 0 0 gradient scaled_gradient start scale_pos
    (fun _ _ _ => by simp [scaled_gradient]) step_count).1

/-- **With the decay inside the gradient, scaling the loss is dividing the
decay.** Adam's division rescales the decay together with the gradient. -/
theorem with_the_decay_inside_the_gradient_scaling_the_loss_is_dividing_the_decay
    (first_memory second_memory rate decay : ℝ)
    (gradient : ℕ → (Coordinates → ℝ) → (Coordinates → ℝ))
    (start : Coordinates → ℝ)
    {scale : ℝ} (scale_pos : 0 < scale)
    (step_count : ℕ) :
    let scaled_gradient := fun step weight i => scale * gradient step weight i
    (RUN_ADAM first_memory second_memory rate decay 0 scaled_gradient start step_count).weight
      = (RUN_ADAM first_memory second_memory rate (decay / scale) 0 gradient start
          step_count).weight := by
  intro scaled_gradient
  refine (two_adam_runs_whose_pulls_differ_by_a_positive_factor_have_the_same_weights
    first_memory second_memory rate (decay / scale) decay 0 gradient scaled_gradient start
    scale_pos (fun _ _ _ => ?_) step_count).1
  simp only [scaled_gradient]
  field_simp

/-- **Decoupled decay is not rescaled.** With the decay outside, the run with
the loss multiplied by a positive number, and the same decay, has the same
weights. -/
theorem decoupled_decay_with_memory_does_not_see_a_rescaling_of_the_loss
    (first_memory second_memory rate decay : ℝ)
    (gradient : ℕ → (Coordinates → ℝ) → (Coordinates → ℝ))
    (start : Coordinates → ℝ)
    {scale : ℝ} (scale_pos : 0 < scale)
    (step_count : ℕ) :
    let scaled_gradient := fun step weight i => scale * gradient step weight i
    (RUN_ADAM first_memory second_memory rate 0 decay scaled_gradient start step_count).weight
      = (RUN_ADAM first_memory second_memory rate 0 decay gradient start step_count).weight := by
  intro scaled_gradient
  exact (two_adam_runs_whose_pulls_differ_by_a_positive_factor_have_the_same_weights
    first_memory second_memory rate 0 0 decay gradient scaled_gradient start scale_pos
    (fun _ _ _ => by simp [scaled_gradient]) step_count).1

end Memory

/-- **With the decay inside, two loss scales can step in opposite
directions.** One weight at 1, gradient -1, decay 2, any memories below one.
At loss scale 1 the first step goes down and at loss scale 4 it goes up. -/
theorem with_the_decay_inside_two_loss_scales_can_step_in_opposite_directions
    {first_memory second_memory : ℝ}
    (first_nonneg : 0 ≤ first_memory) (first_lt_one : first_memory < 1)
    (second_nonneg : 0 ≤ second_memory) (second_lt_one : second_memory < 1) :
    let weight_after := fun scale : ℝ =>
      (RUN_ADAM (Coordinates := Unit) first_memory second_memory 1 2 0
        (fun _ _ _ => scale * (-1)) (fun _ => 1) 1).weight ()
    weight_after 1 = 0 ∧ weight_after 4 = 2 := by
  intro weight_after
  have first_pos : (0 : ℝ) < 1 - first_memory := by linarith
  have second_pos : (0 : ℝ) < 1 - second_memory := by linarith
  have one_step : ∀ scale : ℝ, weight_after scale = 1 - (-scale + 2) / √((-scale + 2) ^ 2) := by
    intro scale
    simp only [weight_after, RUN_ADAM, Pi.zero_apply, mul_zero, zero_add, pow_one, mul_one,
      mul_neg_one, zero_mul, sub_zero, one_mul]
    rw [mul_div_cancel_left₀ _ first_pos.ne', mul_div_cancel_left₀ _ second_pos.ne']
  constructor
  · rw [one_step, Real.sqrt_sq_eq_abs]
    norm_num
  · rw [one_step, Real.sqrt_sq_eq_abs]
    norm_num

/-! ## Rounding through a deep stack -/

section Deep

variable {Stream : ℕ → Type*} [∀ layer, PseudoMetricSpace (Stream layer)]

/-- The stream after `depth` layers. Layers may change the width. -/
def RUN_DEEP (layers : ∀ layer, Stream layer → Stream (layer + 1))
    (input : Stream 0) : ∀ depth, Stream depth
  | 0 => input
  | depth + 1 => layers depth (RUN_DEEP layers input depth)

/-- **Rounding every layer of a deep stack moves the output by at most each
error times the later slopes.** `error layer` is what rounding that layer
changes at the true stream, and `slope layer` is the slope of the rounded
layer. -/
theorem rounding_every_layer_of_a_deep_stack_moves_the_output_by_at_most_each_error_times_the_later_slopes
    (layers rounded_layers : ∀ layer, Stream layer → Stream (layer + 1))
    (slope : ℕ → ℝ≥0)
    (error : ℕ → ℝ)
    (each_rounded_layer_is_no_steeper :
      ∀ layer, LipschitzWith (slope layer) (rounded_layers layer))
    (input : Stream 0)
    (rounding_changes_each_layer_by_at_most :
      ∀ layer, dist (layers layer (RUN_DEEP layers input layer))
        (rounded_layers layer (RUN_DEEP layers input layer)) ≤ error layer)
    (depth : ℕ) :
    dist (RUN_DEEP layers input depth) (RUN_DEEP rounded_layers input depth)
      ≤ ∑ layer ∈ Finset.range depth,
          error layer * ∏ later ∈ Finset.Ico (layer + 1) depth, (slope later : ℝ) := by
  induction depth with
  | zero => simp [RUN_DEEP]
  | succ depth so_far =>
    have one_more :
        dist (RUN_DEEP layers input (depth + 1)) (RUN_DEEP rounded_layers input (depth + 1))
          ≤ error depth + slope depth
              * dist (RUN_DEEP layers input depth) (RUN_DEEP rounded_layers input depth) := by
      refine (dist_triangle _ (rounded_layers depth (RUN_DEEP layers input depth)) _).trans ?_
      exact add_le_add (rounding_changes_each_layer_by_at_most depth)
        ((each_rounded_layer_is_no_steeper depth).dist_le_mul _ _)
    refine one_more.trans ?_
    have unrolled :
        ∑ layer ∈ Finset.range (depth + 1),
            error layer * ∏ later ∈ Finset.Ico (layer + 1) (depth + 1), (slope later : ℝ)
          = error depth + slope depth
              * ∑ layer ∈ Finset.range depth,
                  error layer * ∏ later ∈ Finset.Ico (layer + 1) depth, (slope later : ℝ) := by
      rw [Finset.sum_range_succ, Finset.Ico_self, Finset.prod_empty, mul_one, add_comm,
        Finset.mul_sum]
      congr 1
      refine Finset.sum_congr rfl fun layer below => ?_
      rw [Finset.prod_Ico_succ_top (Finset.mem_range.mp below)]
      ring
    rw [unrolled]
    exact add_le_add le_rfl (mul_le_mul_of_nonneg_left so_far (slope depth).coe_nonneg)

end Deep

/-- **What rounding one matrix changes is at most the size of the change times
the size of the layer's input**, when a fold that does not stretch follows. -/
theorem rounding_a_matrix_before_a_fold_changes_the_layer_by_at_most_the_change_times_the_input
    {Inputs Outputs : Type*} [NormedAddCommGroup Inputs] [NormedSpace ℝ Inputs]
    [NormedAddCommGroup Outputs] [NormedSpace ℝ Outputs]
    (fold : Outputs → Outputs) (fold_does_not_stretch : LipschitzWith 1 fold)
    (matrix rounded_matrix : Inputs →L[ℝ] Outputs) (input : Inputs) :
    dist (fold (matrix input)) (fold (rounded_matrix input))
      ≤ ‖matrix - rounded_matrix‖ * ‖input‖ := by
  refine (fold_does_not_stretch.dist_le_mul _ _).trans ?_
  rw [NNReal.coe_one, one_mul, dist_eq_norm]
  exact (matrix - rounded_matrix).le_opNorm input

end SquigglyLine
