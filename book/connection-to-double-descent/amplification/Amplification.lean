/-
Amplification and distillation: a policy that gets the answer in several
steps is distilled into a model that gives it in one. The step is a function
from a state to a state, and the amplified policy is the step applied several
times.

The plain English of every proof here is in
`book/connection-to-double-descent/amplification/README.md`.

Theorems:

* `steps_multiply_the_slope_limit`: `step_count` steps have slope limit
  `slope_limit ^ step_count`.
* `distilled_step_used_many_times_stays_within_the_error_sum`: a student
  within `error` of the step, used `step_count` times, is within
  `error * (1 + L + ... + L ^ (step_count - 1))` of the step used as often.
* `shrinking_steps_keep_the_error_bounded`: with slope limit below one that
  is at most `error / (1 - slope_limit)`, for any number of steps.
* `rounds_of_amplifying_raise_the_steps_to_a_power`: `round_count` rounds of
  amplifying `step_count` steps give `step_count ^ round_count` steps.
* `one_layer_student_of_tent_steps_needs_a_unit_per_inner_grid_point` and
  `one_layer_student_of_amplified_tent_needs_a_unit_per_inner_grid_point`:
  the width a one-layer student needs for the tent.
-/
import Mathlib.Algebra.Ring.GeomSum
import «connection-to-the-wind-tunnel».folds.DepthSeparation

namespace SquigglyLine

open scoped NNReal

section Steps

variable {State : Type*} [PseudoMetricSpace State]

/-- **The slope limits multiply.** If one step moves two states at most
`slope_limit` times as far apart, `step_count` steps move them at most
`slope_limit ^ step_count` times as far apart. -/
theorem steps_multiply_the_slope_limit
    {step : State → State}
    {slope_limit : ℝ≥0}
    (step_has_slope_limit : LipschitzWith slope_limit step)
    (step_count : ℕ) :
    LipschitzWith (slope_limit ^ step_count) step^[step_count] :=
  step_has_slope_limit.iterate step_count

/-- **The error of a distilled step, used many times.** A student within
`error` of the step at every state, used `step_count` times in a row, is
within `error * (1 + L + ... + L ^ (step_count - 1))` of the step used
`step_count` times, where `L` is the step's slope limit. -/
theorem distilled_step_used_many_times_stays_within_the_error_sum
    {step student : State → State}
    {slope_limit : ℝ≥0}
    {error : ℝ}
    (step_has_slope_limit : LipschitzWith slope_limit step)
    (student_is_near : ∀ state, dist (student state) (step state) ≤ error)
    (step_count : ℕ)
    (state : State) :
    dist (student^[step_count] state) (step^[step_count] state)
      ≤ error * ∑ power ∈ Finset.range step_count, (slope_limit : ℝ) ^ power := by
  induction step_count with
  | zero => simp
  | succ earlier_count earlier_bound =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply',
      Finset.sum_range_succ']
    calc dist (student (student^[earlier_count] state))
          (step (step^[earlier_count] state))
        ≤ dist (student (student^[earlier_count] state))
              (step (student^[earlier_count] state))
            + dist (step (student^[earlier_count] state))
              (step (step^[earlier_count] state)) := dist_triangle _ _ _
      _ ≤ error + slope_limit
            * dist (student^[earlier_count] state) (step^[earlier_count] state) :=
          add_le_add (student_is_near _)
            (step_has_slope_limit.dist_le_mul _ _)
      _ ≤ error + slope_limit
            * (error * ∑ power ∈ Finset.range earlier_count,
                (slope_limit : ℝ) ^ power) := by
          gcongr
      _ = error * (∑ power ∈ Finset.range earlier_count,
              (slope_limit : ℝ) ^ (power + 1) + (slope_limit : ℝ) ^ 0) := by
          simp only [pow_succ, pow_zero]
          rw [← Finset.sum_mul]
          ring

/-- **Shrinking steps.** With slope limit below one, the error of the student
used any number of times is at most `error / (1 - slope_limit)`. -/
theorem shrinking_steps_keep_the_error_bounded
    {step student : State → State}
    {slope_limit : ℝ≥0}
    {error : ℝ}
    (step_has_slope_limit : LipschitzWith slope_limit step)
    (slope_limit_below_one : slope_limit < 1)
    (student_is_near : ∀ state, dist (student state) (step state) ≤ error)
    (step_count : ℕ)
    (state : State) :
    dist (student^[step_count] state) (step^[step_count] state)
      ≤ error / (1 - slope_limit) := by
  have error_nonneg : 0 ≤ error := dist_nonneg.trans (student_is_near state)
  have slope_below_one : (slope_limit : ℝ) < 1 := by
    exact_mod_cast slope_limit_below_one
  have room_pos : (0 : ℝ) < 1 - slope_limit := by linarith
  have sum_is_small :
      ∑ power ∈ Finset.range step_count, (slope_limit : ℝ) ^ power
        ≤ 1 / (1 - slope_limit) := by
    rw [le_div_iff₀ room_pos]
    have telescoped := mul_neg_geom_sum (slope_limit : ℝ) step_count
    have last_power_nonneg : 0 ≤ (slope_limit : ℝ) ^ step_count := by positivity
    linarith
  calc dist (student^[step_count] state) (step^[step_count] state)
      ≤ error * ∑ power ∈ Finset.range step_count, (slope_limit : ℝ) ^ power :=
        distilled_step_used_many_times_stays_within_the_error_sum
          step_has_slope_limit student_is_near step_count state
    _ ≤ error * (1 / (1 - slope_limit)) := by gcongr
    _ = error / (1 - slope_limit) := by ring

end Steps

/-- Running `first_count + second_count` steps is running `second_count` of them and then
`first_count` more. Proved with `congrArg` alone, so it uses no axiom. -/
theorem running_a_sum_of_steps_is_running_one_count_after_the_other
    {State : Type*}
    (step : State → State)
    (first_count second_count : ℕ) :
    step^[first_count + second_count] = step^[first_count] ∘ step^[second_count] := by
  induction second_count with
  | zero => rfl
  | succ earlier_count earlier_claim =>
    exact congrArg (fun run_the_rest => run_the_rest ∘ step) earlier_claim

/-- Repeating `outer_count` times a step that is itself `inner_count` steps gives
`inner_count * outer_count` steps. It uses no axiom. -/
theorem repeating_a_repeat_multiplies_the_counts
    {State : Type*}
    (step : State → State)
    (inner_count outer_count : ℕ) :
    (step^[inner_count])^[outer_count] = step^[inner_count * outer_count] := by
  induction outer_count with
  | zero => rfl
  | succ earlier_count earlier_claim =>
    exact (congrArg (fun run_the_rest => run_the_rest ∘ step^[inner_count]) earlier_claim).trans
      (running_a_sum_of_steps_is_running_one_count_after_the_other
        step (inner_count * earlier_count) inner_count).symm

/-- **Rounds of amplifying.** One round turns a step into the step applied
`step_count` times. `round_count` rounds give the step applied
`step_count ^ round_count` times. This holds for a step on any set. -/
theorem rounds_of_amplifying_raise_the_steps_to_a_power
    {State : Type*}
    (step : State → State)
    (step_count round_count : ℕ) :
    let amplify : (State → State) → (State → State) :=
      fun policy => policy^[step_count]
    amplify^[round_count] step = step^[step_count ^ round_count] := by
  intro amplify
  -- The proof uses no lemma about functions being equal point by point, so its
  -- only axiom is the one the statement itself carries (`propext`).
  induction round_count generalizing step with
  | zero => rfl
  | succ earlier_rounds earlier_claim =>
    -- One more round first amplifies the step, then runs the earlier rounds on the result.
    have earlier : amplify^[earlier_rounds] (step^[step_count])
        = (step^[step_count])^[step_count ^ earlier_rounds] := earlier_claim (step^[step_count])
    have counted : (step^[step_count])^[step_count ^ earlier_rounds]
        = step^[step_count * step_count ^ earlier_rounds] :=
      repeating_a_repeat_multiplies_the_counts step step_count (step_count ^ earlier_rounds)
    have same_count : step_count * step_count ^ earlier_rounds = step_count ^ (earlier_rounds + 1) :=
      (Nat.mul_comm _ _).trans (Nat.pow_succ ..).symm
    exact earlier.trans (counted.trans (congrArg (fun count => step^[count]) same_count))

section Tent

variable {Index : Type*}

/-- **What a one-layer student of the tent needs.** A network with one hidden
layer that stays within one half of `step_count` steps of the tent, at the
grid points where the tent turns, has at least `2 ^ step_count - 1` units. -/
theorem one_layer_student_of_tent_steps_needs_a_unit_per_inner_grid_point
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    (step_count : ℕ)
    (step_count_pos : 0 < step_count)
    (student_is_near : ∀ grid_index : ℕ, grid_index ≤ 2 ^ step_count →
      |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          ((grid_index : ℝ) / 2 ^ step_count)
        - APPLY_TENT^[step_count] ((grid_index : ℝ) / 2 ^ step_count)|
        < 1 / 2) :
    2 ^ step_count - 1 ≤ units.card := by
  obtain ⟨layer_count, rfl⟩ :
      ∃ layer_count, step_count = layer_count + 1 :=
    Nat.exists_eq_succ_of_ne_zero step_count_pos.ne'
  exact depth_separation_one_unit_per_inner_grid_point units unit_gain
    unit_slope unit_bias layer_count student_is_near

/-- **The student after rounds of amplifying.** After `round_count` rounds of
amplifying `step_count` steps of the tent, a one-layer student that stays
within one half of the amplified policy at its grid points has at least
`2 ^ (step_count ^ round_count) - 1` units. -/
theorem one_layer_student_of_amplified_tent_needs_a_unit_per_inner_grid_point
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    (step_count round_count : ℕ)
    (step_count_pos : 0 < step_count)
    (student_is_near :
      ∀ grid_index : ℕ, grid_index ≤ 2 ^ (step_count ^ round_count) →
      |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          ((grid_index : ℝ) / 2 ^ (step_count ^ round_count))
        - (fun policy : ℝ → ℝ => policy^[step_count])^[round_count] APPLY_TENT
            ((grid_index : ℝ) / 2 ^ (step_count ^ round_count))|
        < 1 / 2) :
    2 ^ (step_count ^ round_count) - 1 ≤ units.card := by
  have amplified_is_many_steps :=
    rounds_of_amplifying_raise_the_steps_to_a_power APPLY_TENT step_count
      round_count
  simp only at amplified_is_many_steps
  rw [amplified_is_many_steps] at student_is_near
  exact one_layer_student_of_tent_steps_needs_a_unit_per_inner_grid_point
    units unit_gain unit_slope unit_bias (step_count ^ round_count)
    (pow_pos step_count_pos round_count) student_is_near

end Tent

end SquigglyLine
