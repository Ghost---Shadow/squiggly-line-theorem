import Mathlib

/-!
# The angle that weight decay sets at the resting length

Page: `book/connection-to-regularisation-losses-and-games/symmetry/README.md`.

For a loss that ignores the length of the weights (the weights feed a normalisation), the
gradient is at right angles to the weights. A step of plain gradient descent with weight decay is
`next = (1 - rate × decay) × weights - rate × gradient`.

**Plain English.** The part of `next` along the old weights is `(1 - rate × decay) × weights`,
since the gradient has no part there. If the length is at rest (`next` is as long as the old
weights), the cosine of the angle between them is that part over the length: it is
`1 - rate × decay`. So the angle turned per step is `arccos (1 - rate × decay)` whatever the size
of the gradient and the length of the weights. Since `1 - x² / 2 ≤ cos x`, it is at least
`√(2 × rate × decay)`, and since `cos x ≤ 1 - 2 x² / π²` on `[-π, π]` it is at most
`π / 2` times that. The rest is Pythagoras: `rate × |gradient|` is
`√(rate × decay × (2 - rate × decay))` times the length.

Not covered: momentum, Adam, and whether the length comes to rest.
-/

namespace RestingTurn

open InnerProductGeometry
open scoped RealInnerProductSpace

/-- At the resting length, one step of gradient descent with weight decay turns the weights by
`arccos (1 - rate × decay)`, whatever the gradient. -/
theorem at_the_resting_length_each_step_turns_the_weights_by_the_same_angle
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    (weights gradient : Weights) (rate decay : ℝ)
    (weights_are_not_zero : weights ≠ 0)
    (gradient_is_at_right_angles : ⟪weights, gradient⟫ = 0)
    (length_is_at_rest : ‖(1 - rate * decay) • weights - rate • gradient‖ = ‖weights‖) :
    let next := (1 - rate * decay) • weights - rate • gradient
    angle weights next = Real.arccos (1 - rate * decay) := by
  intro next
  have length_pos : 0 < ‖weights‖ := norm_pos_iff.mpr weights_are_not_zero
  have overlap : ⟪weights, next⟫ = (1 - rate * decay) * ‖weights‖ ^ 2 := by
    simp only [next, inner_sub_right, inner_smul_right, gradient_is_at_right_angles,
      real_inner_self_eq_norm_sq]
    ring
  have next_length : ‖next‖ = ‖weights‖ := length_is_at_rest
  unfold angle
  rw [overlap, next_length]
  congr 1
  field_simp

/-- That angle is between `√(2 × rate × decay)` and `π / 2` times it. -/
theorem the_turn_at_rest_is_about_the_root_of_twice_rate_times_decay
    (rate_times_decay : ℝ) (not_negative : 0 ≤ rate_times_decay)
    (at_most_two : rate_times_decay ≤ 2) :
    let turn := Real.arccos (1 - rate_times_decay)
    Real.sqrt (2 * rate_times_decay) ≤ turn ∧
      turn ≤ Real.pi / 2 * Real.sqrt (2 * rate_times_decay) := by
  intro turn
  have turn_not_negative : 0 ≤ turn := Real.arccos_nonneg _
  have cosine : Real.cos turn = 1 - rate_times_decay :=
    Real.cos_arccos (by linarith) (by linarith)
  have pi_pos := Real.pi_pos
  constructor
  · have lower := Real.one_sub_sq_div_two_le_cos (x := turn)
    rw [Real.sqrt_le_left turn_not_negative]
    linarith
  · have size : |turn| ≤ Real.pi := by
      rw [abs_of_nonneg turn_not_negative]
      exact Real.arccos_le_pi _
    have upper := Real.cos_le_one_sub_mul_cos_sq size
    rw [cosine] at upper
    have square_bound : turn ^ 2 ≤ Real.pi ^ 2 / 4 * (2 * rate_times_decay) := by
      have : 2 / Real.pi ^ 2 * turn ^ 2 ≤ rate_times_decay := by linarith
      rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity)] at this
      nlinarith
    have root_square := Real.sq_sqrt (show (0 : ℝ) ≤ 2 * rate_times_decay by linarith)
    refine le_of_pow_le_pow_left₀ two_ne_zero (by positivity) ?_
    rw [mul_pow, root_square]
    linarith [square_bound]

/-- At the resting length the step along the gradient has a fixed size beside the weights. -/
theorem at_the_resting_length_the_gradient_step_is_a_fixed_share_of_the_length
    {Weights : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    (weights gradient : Weights) (rate decay : ℝ)
    (gradient_is_at_right_angles : ⟪weights, gradient⟫ = 0)
    (length_is_at_rest : ‖(1 - rate * decay) • weights - rate • gradient‖ = ‖weights‖) :
    ‖rate • gradient‖ ^ 2
      = rate * decay * (2 - rate * decay) * ‖weights‖ ^ 2 := by
  have pythagoras :
      ‖(1 - rate * decay) • weights - rate • gradient‖ ^ 2
        = ‖(1 - rate * decay) • weights‖ ^ 2 + ‖rate • gradient‖ ^ 2 := by
    rw [norm_sub_sq_real, inner_smul_left, inner_smul_right, gradient_is_at_right_angles]
    simp
  rw [length_is_at_rest, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs] at pythagoras
  linear_combination -pythagoras

end RestingTurn
