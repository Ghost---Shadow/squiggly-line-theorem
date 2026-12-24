import Mathlib

/-!
# What a warm-up can and cannot do to the largest step

Page: `book/connection-to-how-training-works/the-largest-step/README.md`.

One direction of the error has a strength (the sharpness along it). A step at rate `rate`
multiplies the error by `1 - rate × strength`. A warm-up is a schedule of rates that starts small
and ends at a final rate.

**Plain English, fixed sharpness.** Say the schedule is at the final rate from step
`warmup_length` on, the final rate is past the edge (`final_rate × strength > 2`), and the warm-up
left some error in the direction. After the warm-up every step multiplies the error by
`1 - final_rate × strength`, which is larger than 1 in size. So the error grows without bound.
How small the first steps were does not enter. A warm-up therefore cannot raise the largest rate
of a direction whose sharpness stays the same.

**Plain English, changing sharpness.** If the sharpness changes from step to step, a factor has
size at most one exactly while `rate × current sharpness` is between 0 and 2. So a schedule whose
rate stays below twice over the current sharpness never grows the error. A warm-up can end above
`2 / (first sharpness)` without growth only if the sharpness has fallen by then. Whether it falls
in a real network is not a matter of this file.
-/

namespace Warmup

open Finset Filter

/-- With a fixed sharpness, a warm-up that ends at a rate past the edge still ends in an error
that grows without bound. -/
theorem warmup_cannot_make_a_final_rate_past_the_edge_stable
    (learning_rates : ℕ → ℝ) (final_rate strength start_error : ℝ) (warmup_length : ℕ)
    (after_the_warmup : ∀ step, warmup_length ≤ step → learning_rates step = final_rate)
    (past_the_edge : 2 < final_rate * strength)
    (some_error_is_left_by_the_warmup :
      (∏ step ∈ range warmup_length, (1 - learning_rates step * strength)) * start_error ≠ 0) :
    let error_after := fun step_count : ℕ =>
      (∏ step ∈ range step_count, (1 - learning_rates step * strength)) * start_error
    Tendsto (fun more_steps => |error_after (warmup_length + more_steps)|) atTop atTop := by
  intro error_after
  have factor_is_large : 1 < |1 - final_rate * strength| := by
    rw [abs_of_neg (by linarith)]
    linarith
  have split : ∀ more_steps,
      |error_after (warmup_length + more_steps)|
        = |error_after warmup_length| * |1 - final_rate * strength| ^ more_steps := by
    intro more_steps
    have later_factors :
        ∏ step ∈ range more_steps, (1 - learning_rates (warmup_length + step) * strength)
          = (1 - final_rate * strength) ^ more_steps := by
      rw [prod_congr rfl fun step _ => by
        rw [after_the_warmup (warmup_length + step) (Nat.le_add_right _ _)]]
      rw [prod_const, card_range]
    simp only [error_after]
    rw [prod_range_add, later_factors, mul_right_comm, abs_mul, abs_pow]
  simp only [split]
  exact (tendsto_pow_atTop_atTop_of_one_lt factor_is_large).const_mul_atTop
    (abs_pos.mpr some_error_is_left_by_the_warmup)

/-- With a sharpness that changes from step to step, the error never grows while each rate times
the sharpness of its own step is between zero and two. -/
theorem a_schedule_under_twice_over_the_current_sharpness_never_grows_the_error
    (learning_rates strengths : ℕ → ℝ) (start_error : ℝ) (step_count : ℕ)
    (under_the_current_edge :
      ∀ step, 0 ≤ learning_rates step * strengths step ∧ learning_rates step * strengths step ≤ 2) :
    let error_after :=
      (∏ step ∈ range step_count, (1 - learning_rates step * strengths step)) * start_error
    |error_after| ≤ |start_error| := by
  intro error_after
  have factors_are_small : |∏ step ∈ range step_count,
      (1 - learning_rates step * strengths step)| ≤ 1 := by
    rw [abs_prod]
    have each_is_small : ∀ step ∈ range step_count,
        |1 - learning_rates step * strengths step| ≤ 1 := by
      intro step _
      rw [abs_le]
      constructor <;> linarith [(under_the_current_edge step).1, (under_the_current_edge step).2]
    exact Finset.prod_le_one₀ (fun step _ => abs_nonneg _) each_is_small
  simp only [error_after, abs_mul]
  exact mul_le_of_le_one_left (abs_nonneg _) factors_are_small

end Warmup
