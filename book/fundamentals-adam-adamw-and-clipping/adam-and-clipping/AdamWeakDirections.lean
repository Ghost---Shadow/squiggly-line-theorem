import Mathlib

/-!
# Adam with no memory and the wait of a weak direction

Page: `book/fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md`.

Adam with no memory moves each weight by the rate, against the sign of its own gradient. The
question is whether that removes the wait that gradient descent has in a weak direction.

**Plain English, weak direction along a weight.** The loss of one weight is `strength × gap²`.
While `step_count × rate` is at most the gap, the sign step has moved exactly
`step_count × rate`. Gradient descent leaves `(1 - 2 × rate × strength) ^ step_count × gap`, and
Bernoulli's inequality says it has moved at most `step_count × 2 × rate × strength × gap`. So
when `2 × strength × gap < 1`, the sign step has moved further at every step count. With label
noise `noise` on a feature of size `size`, `strength = size²` and `gap = noise / size`, so the
condition is `2 × size × noise < 1`: the weaker the feature, the more of its noise the sign step
has fitted first.

**Plain English, weak direction not along a weight.** Two weights `first` and `second`, the strong
direction `u = (first + second) / 2` and the weak one `v = (first - second) / 2`, loss
`strong × u² + weak × v²`. The two gradients are `strong × u + weak × v` and
`strong × u - weak × v`. While `weak × |v| < strong × |u|` both have the sign of `u`, so the two
weights move by the same amount and `v` does not change at all. Adam does not remove the wait
here: the weak direction does not move until the strong one is nearly done.
-/

namespace AdamWeakDirections

/-- The gap of one weight after `step_count` steps that each move it by the rate against its
sign, on the loss `strength × gap²`. -/
noncomputable def GAP_AFTER_SIGN_STEPS (rate strength start_gap : ℝ) : ℕ → ℝ
  | 0 => start_gap
  | step_count + 1 =>
      let gap := GAP_AFTER_SIGN_STEPS rate strength start_gap step_count
      gap - rate * Real.sign (2 * strength * gap)

/-- Until it arrives, the sign step has moved exactly the number of steps times the rate,
whatever the strength. -/
theorem sign_steps_move_by_the_rate_each_step_whatever_the_strength
    {rate strength start_gap : ℝ} (rate_pos : 0 < rate) (strength_pos : 0 < strength)
    (step_count : ℕ) (not_yet_arrived : step_count * rate ≤ start_gap) :
    GAP_AFTER_SIGN_STEPS rate strength start_gap step_count = start_gap - step_count * rate := by
  induction step_count with
  | zero => simp [GAP_AFTER_SIGN_STEPS]
  | succ step_count induction_step =>
    push_cast at not_yet_arrived ⊢
    have earlier := induction_step (by nlinarith)
    have gap_pos : 0 < start_gap - step_count * rate := by nlinarith
    have sign_is_one : Real.sign (2 * strength * (start_gap - step_count * rate)) = 1 :=
      Real.sign_of_pos (by positivity)
    simp only [GAP_AFTER_SIGN_STEPS, earlier, sign_is_one]
    ring

/-- A weak direction that is one of the weights: the sign step has moved further than gradient
descent at every step count up to its arrival. -/
theorem sign_steps_move_a_weak_weight_further_than_gradient_descent
    {rate strength start_gap : ℝ} (rate_pos : 0 < rate) (strength_pos : 0 < strength)
    (start_gap_pos : 0 < start_gap) (weak : 2 * strength * start_gap < 1)
    (rate_is_small : 2 * rate * strength ≤ 1)
    (step_count : ℕ) (at_least_one_step : 0 < step_count)
    (not_yet_arrived : step_count * rate ≤ start_gap) :
    let moved_by_sign_steps :=
      start_gap - GAP_AFTER_SIGN_STEPS rate strength start_gap step_count
    let moved_by_gradient_descent :=
      start_gap - (1 - 2 * rate * strength) ^ step_count * start_gap
    moved_by_gradient_descent < moved_by_sign_steps := by
  intro moved_by_sign_steps moved_by_gradient_descent
  have sign_moved : moved_by_sign_steps = step_count * rate := by
    simp only [moved_by_sign_steps,
      sign_steps_move_by_the_rate_each_step_whatever_the_strength rate_pos strength_pos
        step_count not_yet_arrived]
    ring
  have bernoulli : 1 + (step_count : ℝ) * -(2 * rate * strength)
      ≤ (1 + -(2 * rate * strength)) ^ step_count :=
    one_add_mul_le_pow (by linarith) step_count
  rw [← sub_eq_add_neg] at bernoulli
  have count_pos : (0 : ℝ) < step_count := by exact_mod_cast at_least_one_step
  have descent_is_short :
      moved_by_gradient_descent ≤ step_count * rate * (2 * strength * start_gap) := by
    simp only [moved_by_gradient_descent]
    nlinarith [mul_le_mul_of_nonneg_right bernoulli start_gap_pos.le]
  rw [sign_moved]
  have : step_count * rate * (2 * strength * start_gap) < step_count * rate * 1 :=
    mul_lt_mul_of_pos_left weak (mul_pos count_pos rate_pos)
  linarith

/-- The two weights after `step_count` sign steps on `strong × u² + weak × v²`, where
`u = (first + second) / 2` and `v = (first - second) / 2`. -/
noncomputable def WEIGHTS_AFTER_SIGN_STEPS (rate strong weak : ℝ) (start : ℝ × ℝ) : ℕ → ℝ × ℝ
  | 0 => start
  | step_count + 1 =>
      let weights := WEIGHTS_AFTER_SIGN_STEPS rate strong weak start step_count
      let u := (weights.1 + weights.2) / 2
      let v := (weights.1 - weights.2) / 2
      (weights.1 - rate * Real.sign (strong * u + weak * v),
       weights.2 - rate * Real.sign (strong * u - weak * v))

/-- A weak direction that is not one of the weights: while the strong part of the gradient is the
larger one, the sign step moves the strong direction by the rate and does not move the weak one
at all. -/
theorem sign_steps_leave_a_turned_weak_direction_where_it_was
    {rate strong weak start_u start_v : ℝ} (weak_pos : 0 < weak) (step_count : ℕ)
    (strong_part_still_larger :
      ∀ step < step_count, weak * |start_v| < strong * (start_u - step * rate)) :
    let weights := WEIGHTS_AFTER_SIGN_STEPS rate strong weak
      (start_u + start_v, start_u - start_v) step_count
    (weights.1 + weights.2) / 2 = start_u - step_count * rate ∧
      (weights.1 - weights.2) / 2 = start_v := by
  induction step_count with
  | zero => simp [WEIGHTS_AFTER_SIGN_STEPS]
  | succ step_count induction_step =>
    obtain ⟨u_before, v_before⟩ :=
      induction_step fun step early => strong_part_still_larger step (Nat.lt_succ_of_lt early)
    have larger := strong_part_still_larger step_count (Nat.lt_succ_self _)
    have size_of_weak : |weak * start_v| < strong * (start_u - step_count * rate) := by
      rwa [abs_mul, abs_of_pos weak_pos]
    obtain ⟨above, below⟩ := abs_lt.mp size_of_weak
    have first_sign : Real.sign (strong * (start_u - step_count * rate) + weak * start_v) = 1 :=
      Real.sign_of_pos (by linarith)
    have second_sign : Real.sign (strong * (start_u - step_count * rate) - weak * start_v) = 1 :=
      Real.sign_of_pos (by linarith)
    simp only [WEIGHTS_AFTER_SIGN_STEPS, u_before, v_before, first_sign, second_sign]
    push_cast
    constructor
    · linear_combination u_before
    · linear_combination v_before

end AdamWeakDirections
