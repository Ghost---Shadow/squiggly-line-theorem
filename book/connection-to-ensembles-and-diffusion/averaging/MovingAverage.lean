/-
A moving average of the weights, and a weight average that overshoots both
of its members. For the page on ensembles and diffusion.

In plain English.

* **What a moving average holds.** Start the average at zero and at every
  step replace it by `decay` times itself plus `1 - decay` times the current
  weights. After `step_count` steps the average is a weighted sum of the past
  weights: the weights of `age` steps ago count `(1 - decay) * decay ^ age`.
  Each new step multiplies every older share by `decay` and adds the newest
  with share `1 - decay`.
* **The shares add to `1 - decay ^ step_count`.** They do not add to one: the
  rest, `decay ^ step_count`, still sits on the starting value zero. Early in
  training the average is too small by that factor, which is why it is
  divided by `1 - decay ^ step_count` (the bias correction of Adam and of
  moving-average weights).
* **An average of weights can overshoot both members.** Two fits of the
  two-weight model `first * second` to the same target. The blend of the
  weights has the product `target - share * (1 - share) * (first gap) *
  (second gap)`. When one fit has the larger first weight and the other the
  larger second weight, the gaps have opposite signs and the blended product
  is above the target (for a target that is at least zero, the blended model
  is steeper than both members). So averaging weights is not averaging
  outputs. The same hill is `two_layer_hill_exactly`, written there along a
  path.

Theorems:
* `moving_average_is_a_weighted_sum_of_the_past_weights`
* `moving_average_shares_add_to_one_minus_decay_to_the_steps`
* `blend_of_two_fits_of_a_product_misses_by_the_product_of_the_gaps`
* `blend_of_two_crossed_fits_is_above_the_target`
-/
import Mathlib.Tactic.LinearCombination
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

/-- The moving average of the weights after `step_count` steps, started at
zero. Python: `average = 0; for w in weights: average = decay * average +
(1 - decay) * w`. -/
def GET_MOVING_AVERAGE
    (decay : ℝ)
    (weights_at : ℕ → ℝ) : ℕ → ℝ
  | 0 => 0
  | step_count + 1 =>
    decay * GET_MOVING_AVERAGE decay weights_at step_count
      + (1 - decay) * weights_at step_count

/-- **A moving average is a weighted sum of the past weights.** The weights of
step `step` count `(1 - decay) * decay ^ (step_count - 1 - step)`: the newest
count `1 - decay`, and each step back in time multiplies the share by
`decay`. -/
theorem moving_average_is_a_weighted_sum_of_the_past_weights
    (decay : ℝ)
    (weights_at : ℕ → ℝ)
    (step_count : ℕ) :
    let share_of := fun step : ℕ => (1 - decay) * decay ^ (step_count - 1 - step)
    GET_MOVING_AVERAGE decay weights_at step_count
      = ∑ step ∈ Finset.range step_count, share_of step * weights_at step := by
  intro share_of
  show GET_MOVING_AVERAGE decay weights_at step_count
    = ∑ step ∈ Finset.range step_count,
        (1 - decay) * decay ^ (step_count - 1 - step) * weights_at step
  induction step_count with
  | zero => simp [GET_MOVING_AVERAGE]
  | succ previous_steps average_so_far =>
    rw [GET_MOVING_AVERAGE, average_so_far, Finset.sum_range_succ, Finset.mul_sum]
    have newest : previous_steps + 1 - 1 - previous_steps = 0 := by omega
    rw [newest, pow_zero, mul_one]
    congr 1
    apply Finset.sum_congr rfl
    intro step step_is_earlier
    have step_lt : step < previous_steps := Finset.mem_range.mp step_is_earlier
    have one_older :
        previous_steps + 1 - 1 - step = (previous_steps - 1 - step) + 1 := by omega
    rw [one_older, pow_succ]
    ring

/-- **The shares add to `1 - decay ^ step_count`.** -/
theorem moving_average_shares_add_to_one_minus_decay_to_the_steps
    (decay : ℝ)
    (step_count : ℕ) :
    let share_of := fun step : ℕ => (1 - decay) * decay ^ (step_count - 1 - step)
    ∑ step ∈ Finset.range step_count, share_of step = 1 - decay ^ step_count := by
  intro share_of
  -- A moving average of the constant weights 1 is the sum of the shares.
  have as_average :=
    moving_average_is_a_weighted_sum_of_the_past_weights decay (fun _ => 1) step_count
  simp only [mul_one] at as_average
  show ∑ step ∈ Finset.range step_count,
      (1 - decay) * decay ^ (step_count - 1 - step) = 1 - decay ^ step_count
  rw [← as_average]
  induction step_count with
  | zero => simp [GET_MOVING_AVERAGE]
  | succ previous_steps average_so_far =>
    have earlier :=
      moving_average_is_a_weighted_sum_of_the_past_weights decay (fun _ => 1)
        previous_steps
    simp only [mul_one] at earlier
    rw [GET_MOVING_AVERAGE, average_so_far earlier, pow_succ]
    ring

/-- **A blend of two fits of a product misses by the product of the gaps.**
Two pairs of weights with the same product `target`. The blend of the weights
with share `share` has the product `target` minus `share * (1 - share)` times
the gap of the first weights times the gap of the second weights. -/
theorem blend_of_two_fits_of_a_product_misses_by_the_product_of_the_gaps
    {first second other_first other_second target : ℝ}
    (first_fit : first * second = target)
    (second_fit : other_first * other_second = target)
    (share : ℝ) :
    let blended_first  := share * first + (1 - share) * other_first
    let blended_second := share * second + (1 - share) * other_second
    blended_first * blended_second
      = target
        - share * (1 - share) * (first - other_first) * (second - other_second) := by
  intro blended_first blended_second
  show (share * first + (1 - share) * other_first)
      * (share * second + (1 - share) * other_second)
    = target
      - share * (1 - share) * (first - other_first) * (second - other_second)
  linear_combination
    (share ^ 2 + share * (1 - share)) * first_fit
      + ((1 - share) ^ 2 + share * (1 - share)) * second_fit

/-- **A blend of two crossed fits is above the target.** If one fit has the
larger first weight and the other the larger second weight, every blend
strictly between them has a product above the target. -/
theorem blend_of_two_crossed_fits_is_above_the_target
    {first second other_first other_second target : ℝ}
    (first_fit : first * second = target)
    (second_fit : other_first * other_second = target)
    (fits_are_crossed : (first - other_first) * (second - other_second) < 0)
    {share : ℝ}
    (share_pos : 0 < share)
    (share_lt_one : share < 1) :
    let blended_first  := share * first + (1 - share) * other_first
    let blended_second := share * second + (1 - share) * other_second
    target < blended_first * blended_second := by
  intro blended_first blended_second
  have miss :=
    blend_of_two_fits_of_a_product_misses_by_the_product_of_the_gaps
      first_fit second_fit share
  simp only at miss
  show target < (share * first + (1 - share) * other_first)
      * (share * second + (1 - share) * other_second)
  rw [miss]
  have weight_pos : 0 < share * (1 - share) :=
    mul_pos share_pos (by linarith)
  nlinarith

end SquigglyLine
