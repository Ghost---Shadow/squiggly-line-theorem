/-
Many small steps.

Cover a distance `distance` in `step_count` equal steps.

* `square_law_cost_shrinks_with_step_count` : if a step of size `step_size` costs
  `cost_rate * step_size²`, the steps cost `cost_rate * distance² / step_count`
  in all. More steps, less cost.
* `proportional_cost_does_not_shrink` : if a step of size `step_size` costs
  `cost_rate * step_size`, the steps cost `cost_rate * distance` in all. More
  steps gain nothing.
* `small_steps_keep` : if a step of size `step_size` keeps at least
  `1 - cost_rate * step_size²`, the `step_count` steps together keep at least
  `1 - cost_rate * distance² / step_count`.
* `any_turn_in_enough_plates_keeps_almost_everything` : polarizers. Turning light through any angle `angle`
  in `plate_count` plates keeps at least `1 - angle² / (2 * plate_count)` of
  its length.
* `more_plates_never_hurt` : replacing every plate by two of half the turn
  never loses.

Also here: `one_plate_keeps_at_most_two_half_plates` (one plate keeps no more than two plates of
half the turn).
-/
import Mathlib.Algebra.Order.Chebyshev
import «fundamentals-the-shortest-trip».«the-shortest-trip».LeastAction
import «connection-to-double-descent».«double-descent-as-the-travel-peak».SpectralBias
import «fundamentals-batches-small-steps-and-budgets».«small-steps».ThreePolarizers

namespace SquigglyLine

/-! ### Counting the cost -/

section Counting

variable {step_count : ℕ}

/-- **A square-law cost shrinks with the number of steps.** -/
theorem square_law_cost_shrinks_with_step_count
    (step_count_pos : 0 < step_count)
    (cost_rate : ℝ)
    (distance : ℝ) :
    let step_size  := distance / step_count
    let step_cost  := cost_rate * step_size ^ 2  -- a square-law cost
    let total_cost := step_count * step_cost
    let formula    := cost_rate * distance ^ 2 / step_count
    total_cost = formula := by
  unfold_named_pieces
  have step_count_ne_zero : (step_count : ℝ) ≠ 0 :=
    Nat.cast_ne_zero.mpr step_count_pos.ne'
  field_simp

/-- **A cost in proportion to the step does not.** -/
theorem proportional_cost_does_not_shrink
    (step_count_pos : 0 < step_count)
    (cost_rate : ℝ)
    (distance : ℝ) :
    let step_size  := distance / step_count
    let step_cost  := cost_rate * step_size
    let total_cost := step_count * step_cost
    let formula    := cost_rate * distance
    total_cost = formula := by
  unfold_named_pieces
  have step_count_ne_zero : (step_count : ℝ) ≠ 0 :=
    Nat.cast_ne_zero.mpr step_count_pos.ne'
  field_simp

/-- **Many small steps.** Suppose a step of size `step_size` keeps at least
`1 - cost_rate * step_size²` of what there is. Then `step_count` steps of size
`distance / step_count` keep at least
`1 - cost_rate * distance² / step_count`. -/
theorem small_steps_keep
    (step_count_pos : 0 < step_count)
    {cost_rate : ℝ}
    {distance : ℝ}
    {keep : RealFunction}
    (step_keeps : ∀ step_size,
      1 - cost_rate * step_size ^ 2 ≤ keep step_size)
    (step_is_small : cost_rate * (distance / step_count) ^ 2 ≤ 1) :
    let step_size  := distance / step_count
    let guaranteed := 1 - cost_rate * distance ^ 2 / step_count
    let kept       := keep step_size ^ step_count
    guaranteed ≤ kept := by
  unfold_named_pieces
  have total_cost :
      (step_count : ℝ) * (cost_rate * (distance / step_count) ^ 2)
        = cost_rate * distance ^ 2 / step_count :=
    square_law_cost_shrinks_with_step_count step_count_pos cost_rate distance
  -- Bernoulli: `step_count` steps of cost `step_cost` keep `1 - total cost`.
  calc 1 - cost_rate * distance ^ 2 / step_count
      = 1 - step_count * (cost_rate * (distance / step_count) ^ 2) := by
        rw [total_cost]
    _ ≤ (1 - cost_rate * (distance / step_count) ^ 2) ^ step_count :=
        learning_cannot_be_hurried step_is_small step_count
    _ ≤ keep (distance / step_count) ^ step_count :=
        pow_le_pow_left₀ (by linarith) (step_keeps _) step_count

/-! ### Unequal steps, a price for each step, and any cost of a step

In plain English. Three facts next to the square law.

Equal steps are the cheapest way to cut a distance when a step costs the square
of its size: the squares of `step_count` numbers with a fixed sum add up to at
least the square of the sum over `step_count` (the Cauchy-Schwarz inequality).

If every step also has a fixed price, the price grows with the number of steps
and the square-law cost falls with it, so there is a best number of steps. The
two parts added are never under `2 * |distance| * √(cost_rate * price)`, and they
reach it when the two parts are equal.

For any cost of one step, not only the square: if a step keeps at least
`1 - step_loss` of what there is, `step_count` steps keep at least
`1 - step_count * step_loss` (Bernoulli's inequality). -/

/-- **Equal steps are the cheapest way to cut a distance under a square-law
cost.** Any steps that add up to the distance cost at least what equal steps
cost. -/
theorem equal_steps_are_the_cheapest_way_to_cut_a_distance_under_a_square_law_cost
    {cost_rate : ℝ}
    (the_cost_rate_is_not_negative : 0 ≤ cost_rate)
    (step_count_pos : 0 < step_count)
    (steps : Fin step_count → ℝ) :
    let distance := ∑ step, steps step
    let cost_of_equal_steps := cost_rate * distance ^ 2 / step_count
    let cost_of_these_steps := ∑ step, cost_rate * steps step ^ 2
    cost_of_equal_steps ≤ cost_of_these_steps := by
  intro distance cost_of_equal_steps cost_of_these_steps
  have step_count_is_positive : (0 : ℝ) < step_count :=
    Nat.cast_pos.mpr step_count_pos
  have cauchy_schwarz :
      (∑ step, steps step) ^ 2 ≤ step_count * ∑ step, steps step ^ 2 := by
    have over_all_steps :=
      sq_sum_le_card_mul_sum_sq (s := Finset.univ) (f := steps)
    simpa using over_all_steps
  simp only [cost_of_equal_steps, cost_of_these_steps, distance,
    ← Finset.mul_sum]
  rw [div_le_iff₀ step_count_is_positive]
  nlinarith [mul_le_mul_of_nonneg_left cauchy_schwarz
    the_cost_rate_is_not_negative]

/-- **With a price for each step there is a best number of steps.** The price of
the steps plus their square-law cost is never under
`2 * |distance| * √(cost_rate * price)`, and it is that number when the two
parts are equal. -/
theorem with_a_price_for_each_step_the_total_is_least_when_the_price_equals_the_cost
    {cost_rate price steps_taken : ℝ}
    (the_cost_rate_is_not_negative : 0 ≤ cost_rate)
    (the_price_is_not_negative : 0 ≤ price)
    (steps_taken_pos : 0 < steps_taken)
    (distance : ℝ) :
    let price_of_the_steps := price * steps_taken
    let cost_of_the_steps := cost_rate * distance ^ 2 / steps_taken
    let least_total := 2 * |distance| * Real.sqrt (cost_rate * price)
    least_total ≤ price_of_the_steps + cost_of_the_steps
      ∧ (price_of_the_steps = cost_of_the_steps →
          price_of_the_steps + cost_of_the_steps = least_total) := by
  intro price_of_the_steps cost_of_the_steps least_total
  have the_price_part_is_not_negative : 0 ≤ price_of_the_steps :=
    mul_nonneg the_price_is_not_negative steps_taken_pos.le
  have the_cost_part_is_not_negative : 0 ≤ cost_of_the_steps :=
    div_nonneg (mul_nonneg the_cost_rate_is_not_negative (sq_nonneg _))
      steps_taken_pos.le
  have the_product_of_the_parts :
      price_of_the_steps * cost_of_the_steps
        = cost_rate * price * distance ^ 2 := by
    simp only [price_of_the_steps, cost_of_the_steps]
    field_simp
  have the_least_total_squared :
      least_total ^ 2 = 4 * (price_of_the_steps * cost_of_the_steps) := by
    simp only [least_total]
    rw [the_product_of_the_parts, mul_pow, mul_pow, sq_abs,
      Real.sq_sqrt (mul_nonneg the_cost_rate_is_not_negative
        the_price_is_not_negative)]
    ring
  have the_least_total_is_not_negative : 0 ≤ least_total :=
    mul_nonneg (mul_nonneg zero_le_two (abs_nonneg _)) (Real.sqrt_nonneg _)
  constructor
  · have squares :
        least_total ^ 2 ≤ (price_of_the_steps + cost_of_the_steps) ^ 2 := by
      rw [the_least_total_squared]
      nlinarith [sq_nonneg (price_of_the_steps - cost_of_the_steps)]
    exact le_trans (le_abs_self _)
      (abs_le_of_sq_le_sq squares
        (add_nonneg the_price_part_is_not_negative
          the_cost_part_is_not_negative))
  · intro the_parts_are_equal
    have squares :
        (price_of_the_steps + cost_of_the_steps) ^ 2 = least_total ^ 2 := by
      rw [the_least_total_squared, ← the_parts_are_equal]
      ring
    rw [← Real.sqrt_sq
        (add_nonneg the_price_part_is_not_negative
          the_cost_part_is_not_negative),
      squares, Real.sqrt_sq the_least_total_is_not_negative]

/-- **Steps lose at most the number of steps times the loss of one.** For any
cost of a step, not only a square law: if one step keeps at least
`1 - step_loss`, then `step_count` steps keep at least
`1 - step_count * step_loss`. -/
theorem steps_lose_at_most_the_number_of_steps_times_the_loss_of_one
    {step_loss kept_by_one_step : ℝ}
    (the_step_keeps : 1 - step_loss ≤ kept_by_one_step)
    (the_loss_is_at_most_one : step_loss ≤ 1)
    (step_count : ℕ) :
    1 - step_count * step_loss ≤ kept_by_one_step ^ step_count :=
  calc 1 - step_count * step_loss
      ≤ (1 - step_loss) ^ step_count :=
        learning_cannot_be_hurried the_loss_is_at_most_one step_count
    _ ≤ kept_by_one_step ^ step_count :=
        pow_le_pow_left₀ (by linarith) the_step_keeps step_count

end Counting

/-! ### The polarizers -/

section Plates

open Real

/-- **Any turn, in enough plates.** Turning light through an angle `angle` in
`plate_count` equal plates keeps at least `1 - angle² / (2 * plate_count)` of
its length. -/
theorem any_turn_in_enough_plates_keeps_almost_everything
    {plate_count : ℕ}
    (plate_count_pos : 0 < plate_count)
    {angle : ℝ}
    (turn_is_small : (angle / plate_count) ^ 2 ≤ 2) :
    let plate_turn := angle / plate_count
    let guaranteed := 1 - angle ^ 2 / (2 * plate_count)  -- `cost_rate = 1 / 2`: `cos x ≥ 1 - x² / 2`
    let kept       := cos plate_turn ^ plate_count
    guaranteed ≤ kept := by
  unfold_named_pieces
  have small_steps := small_steps_keep plate_count_pos (cost_rate := 1 / 2)
    (distance := angle) (keep := cos)
    (fun step_size => by linarith [one_sub_sq_div_two_le_cos (x := step_size)])
    (by linarith)
  calc 1 - angle ^ 2 / (2 * plate_count)
      = 1 - 1 / 2 * angle ^ 2 / plate_count := by ring
    _ ≤ cos (angle / plate_count) ^ plate_count := small_steps

/-- One plate keeps no more than two plates of half the turn. -/
theorem one_plate_keeps_at_most_two_half_plates
    (turn : ℝ) :
    let kept_by_one_plate  := cos turn
    let kept_by_two_plates := cos (turn / 2) ^ 2
    kept_by_one_plate ≤ kept_by_two_plates := by
  unfold_named_pieces
  -- Two turns, one of `turn` and one of `0`, keep no more than two halves.
  simpa using two_turns_keep_at_most_two_equal_turns turn 0

/-- **More plates never hurt.** Replacing each of `plate_count` plates by two of
half the turn keeps at least as much. -/
theorem more_plates_never_hurt
    {turn : ℝ}
    (cos_turn_nonneg : 0 ≤ cos turn)
    (plate_count : ℕ) :
    let kept_by_plates := cos turn ^ plate_count
    let kept_by_halves := cos (turn / 2) ^ (2 * plate_count)  -- two plates of half the turn for each plate
    kept_by_plates ≤ kept_by_halves := by
  unfold_named_pieces
  rw [pow_mul]
  exact pow_le_pow_left₀ cos_turn_nonneg
    (one_plate_keeps_at_most_two_half_plates turn) plate_count

end Plates

end SquigglyLine
