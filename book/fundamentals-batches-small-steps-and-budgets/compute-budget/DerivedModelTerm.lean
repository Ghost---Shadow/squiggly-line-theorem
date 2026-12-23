/-
The best split is the only one, how the two sizes grow, and a model term that is
derived from a bound.

`ComputeBudget.lean` (in the folder `batches-steps-and-budgets`) gives a best
split of a budget and a formula for it. This file adds three things.

The plain English of the proofs.

* **It is the only best split.** Write the two terms at the formula's split as
  `best_model_term` and `best_data_term`. Move the parameter count by the factor
  `exp shift`. The data count moves by `exp (-shift)`, so the model term is
  `best_model_term * exp (-param_power * shift)` and the data term is
  `best_data_term * exp (data_power * shift)`. For a number that is not zero,
  `exp number` is more than `1 + number`. So for `shift` not zero the sum is
  more than `best_model_term + best_data_term
  + shift * (data_power * best_data_term - param_power * best_model_term)`, and
  the bracket is zero at the formula's split.
* **How they grow.** The formula is a constant times
  `budget ^ (data_power / (param_power + data_power))`, and the data count, which
  is the budget divided by it, is another constant times
  `budget ^ (param_power / (param_power + data_power))`.
* **A derived model term.** A curve of one input with slope at most
  `slope_limit`, on the inputs from 0 to 1, is within `2 * slope_limit / units`
  of a ReLU network with `units` pieces (`relu_network_close`). So its mean
  squared error on any list of inputs is at most
  `4 * slope_limit ^ 2 / units ^ 2`. That is a model term `param_cost /
  param_count ^ 2` that nobody chose. It is an upper bound: the best network of
  that size may do better.
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import «connection-to-the-wind-tunnel».folds.UniversalApproximation
import «fundamentals-batches-small-steps-and-budgets».«batches-steps-and-budgets».ComputeBudget

namespace SquigglyLine

/-- **The best split of a budget is the only one.** Any other split of the same
budget whose loss is no larger than the loss of the split given by the formula
is that split. -/
theorem no_other_split_of_the_same_budget_does_as_well_as_the_one_in_closed_form
    {param_cost data_cost param_power data_power budget : ℝ}
    {param_count data_count : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (budget_pos : 0 < budget)
    (param_count_pos : 0 < param_count)
    (data_count_pos : 0 < data_count)
    (same_budget : param_count * data_count = budget) :
    let best_param_count :=
      (param_power * param_cost * budget ^ data_power / (data_power * data_cost))
        ^ (1 / (param_power + data_power))
    let best_data_count := budget / best_param_count
    let best_loss :=
      param_cost / best_param_count ^ param_power
        + data_cost / best_data_count ^ data_power
    let loss :=
      param_cost / param_count ^ param_power + data_cost / data_count ^ data_power
    best_loss ≤ loss ∧ (loss ≤ best_loss → param_count = best_param_count) := by
  intro best_param_count best_data_count best_loss loss
  have closed_form :=
    the_best_split_of_a_budget_in_closed_form param_cost_pos data_cost_pos
      param_power_pos data_power_pos budget_pos
  obtain ⟨best_param_pos, best_data_pos, best_budget, in_the_ratio⟩ := closed_form
  change 0 < best_param_count at best_param_pos
  change 0 < best_data_count at best_data_pos
  change best_param_count * best_data_count = budget at best_budget
  change param_power * (param_cost / best_param_count ^ param_power)
    = data_power * (data_cost / best_data_count ^ data_power) at in_the_ratio
  -- The other split, as a factor `exp shift` on the best parameter count.
  set shift := Real.log (param_count / best_param_count) with shift_def
  have param_count_is : param_count = best_param_count * Real.exp shift := by
    rw [shift_def, Real.exp_log (div_pos param_count_pos best_param_pos)]
    field_simp
  have data_count_is : data_count = best_data_count * Real.exp (-shift) := by
    have both : param_count * data_count = best_param_count * best_data_count := by
      rw [same_budget, best_budget]
    rw [param_count_is] at both
    have cancelled : Real.exp shift * data_count = best_data_count := by
      refine mul_left_cancel₀ best_param_pos.ne' ?_
      rw [← mul_assoc]
      exact both
    rw [← cancelled, Real.exp_neg]
    field_simp
  set best_model_term := param_cost / best_param_count ^ param_power with model_def
  set best_data_term := data_cost / best_data_count ^ data_power with data_def
  have best_model_term_pos : 0 < best_model_term :=
    div_pos param_cost_pos (Real.rpow_pos_of_pos best_param_pos _)
  have best_data_term_pos : 0 < best_data_term :=
    div_pos data_cost_pos (Real.rpow_pos_of_pos best_data_pos _)
  have model_term_is :
      param_cost / param_count ^ param_power
        = best_model_term * Real.exp (-(shift * param_power)) := by
    rw [param_count_is, Real.mul_rpow best_param_pos.le (Real.exp_pos _).le,
      ← Real.exp_mul, Real.exp_neg, model_def]
    field_simp
  have data_term_is :
      data_cost / data_count ^ data_power
        = best_data_term * Real.exp (shift * data_power) := by
    rw [data_count_is, Real.mul_rpow best_data_pos.le (Real.exp_pos _).le,
      ← Real.exp_mul, neg_mul, Real.exp_neg, data_def]
    field_simp
  have loss_is :
      loss = best_model_term * Real.exp (-(shift * param_power))
        + best_data_term * Real.exp (shift * data_power) := by
    simp only [loss]
    rw [model_term_is, data_term_is]
  have the_slopes_cancel :
      best_model_term * (-(shift * param_power) + 1)
          + best_data_term * (shift * data_power + 1)
        = best_model_term + best_data_term := by
    linear_combination (-shift) * in_the_ratio
  have the_model_side :
      best_model_term * (-(shift * param_power) + 1)
        ≤ best_model_term * Real.exp (-(shift * param_power)) :=
    mul_le_mul_of_nonneg_left (Real.add_one_le_exp _) best_model_term_pos.le
  have the_data_side :
      best_data_term * (shift * data_power + 1)
        ≤ best_data_term * Real.exp (shift * data_power) :=
    mul_le_mul_of_nonneg_left (Real.add_one_le_exp _) best_data_term_pos.le
  refine ⟨?_, ?_⟩
  · change best_model_term + best_data_term ≤ loss
    rw [loss_is]
    linarith
  · intro loss_is_no_larger
    change loss ≤ best_model_term + best_data_term at loss_is_no_larger
    by_contra not_the_best
    have shift_ne_zero : shift ≠ 0 := by
      intro shift_is_zero
      apply not_the_best
      rw [param_count_is, shift_is_zero, Real.exp_zero, mul_one]
    have strictly_on_the_data_side :
        best_data_term * (shift * data_power + 1)
          < best_data_term * Real.exp (shift * data_power) :=
      mul_lt_mul_of_pos_left
        (Real.add_one_lt_exp (mul_ne_zero shift_ne_zero data_power_pos.ne'))
        best_data_term_pos
    rw [loss_is] at loss_is_no_larger
    linarith

/-- **The two sizes of the best split grow as powers of the budget.** The
parameter count of the formula is a constant times
`budget ^ (data_power / (param_power + data_power))`, and the data count is a
constant times `budget ^ (param_power / (param_power + data_power))`. -/
theorem the_best_param_and_data_counts_grow_as_powers_of_the_budget
    {param_cost data_cost param_power data_power budget : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (budget_pos : 0 < budget) :
    let best_param_count :=
      (param_power * param_cost * budget ^ data_power / (data_power * data_cost))
        ^ (1 / (param_power + data_power))
    let best_data_count := budget / best_param_count
    let constant :=
      (param_power * param_cost / (data_power * data_cost))
        ^ (1 / (param_power + data_power))
    best_param_count
        = constant * budget ^ (data_power / (param_power + data_power))
      ∧ best_data_count
        = budget ^ (param_power / (param_power + data_power)) / constant := by
  intro best_param_count best_data_count constant
  have total_pos : 0 < param_power + data_power := by linarith
  have ratio_pos : 0 < param_power * param_cost / (data_power * data_cost) :=
    div_pos (mul_pos param_power_pos param_cost_pos)
      (mul_pos data_power_pos data_cost_pos)
  have param_count_is :
      best_param_count
        = constant * budget ^ (data_power / (param_power + data_power)) := by
    simp only [best_param_count, constant]
    rw [mul_div_right_comm,
      Real.mul_rpow ratio_pos.le (Real.rpow_nonneg budget_pos.le _),
      ← Real.rpow_mul budget_pos.le, mul_one_div]
  refine ⟨param_count_is, ?_⟩
  have the_powers_add_to_one :
      param_power / (param_power + data_power)
        + data_power / (param_power + data_power) = 1 := by
    rw [← add_div]
    exact div_self total_pos.ne'
  have budget_is :
      budget = budget ^ (param_power / (param_power + data_power))
        * budget ^ (data_power / (param_power + data_power)) := by
    rw [← Real.rpow_add budget_pos, the_powers_add_to_one, Real.rpow_one]
  have constant_pos : 0 < constant := Real.rpow_pos_of_pos ratio_pos _
  have data_power_of_budget_pos :
      0 < budget ^ (data_power / (param_power + data_power)) :=
    Real.rpow_pos_of_pos budget_pos _
  simp only [best_data_count]
  rw [param_count_is, div_eq_div_iff
    (mul_pos constant_pos data_power_of_budget_pos).ne' constant_pos.ne']
  linear_combination constant * budget_is

/-- **A model term derived from a bound.** A curve with slope at most
`slope_limit`, on inputs from 0 to 1, has a ReLU network with `unit_count`
pieces whose mean squared error on any list of inputs is at most
`4 * slope_limit ^ 2 / unit_count ^ 2`. -/
theorem a_relu_network_with_more_units_has_a_mean_squared_error_at_most_a_constant_over_units_squared
    {Points : Type*} [Fintype Points]
    {curve : RealFunction}
    {slope_limit : ℝ}
    (slope_is_bounded : ∀ input other_input,
      |curve input - curve other_input| ≤ slope_limit * |input - other_input|)
    {unit_count : ℕ}
    (unit_count_pos : (0 : ℝ) < unit_count)
    (inputs : Points → ℝ)
    (inputs_nonneg : ∀ point, 0 ≤ inputs point)
    (inputs_le_one : ∀ point, inputs point ≤ 1) :
    let network := INTERPOLATE_WITH_RELU curve unit_count unit_count
    let mean_squared_error :=
      (∑ point, (network (inputs point) - curve (inputs point)) ^ 2)
        / Fintype.card Points
    let model_term := 4 * slope_limit ^ 2 / (unit_count : ℝ) ^ (2 : ℝ)
    mean_squared_error ≤ model_term := by
  intro network mean_squared_error model_term
  have model_term_is : model_term = (2 * slope_limit / unit_count) ^ 2 := by
    simp only [model_term]
    rw [Real.rpow_two]
    ring
  have each_point : ∀ point : Points,
      (network (inputs point) - curve (inputs point)) ^ 2 ≤ model_term := by
    intro point
    have close :=
      relu_network_close slope_is_bounded unit_count_pos (inputs_nonneg point)
        (inputs_le_one point)
    rw [model_term_is, ← sq_abs]
    exact pow_le_pow_left₀ (abs_nonneg _) close 2
  have model_term_nonneg : 0 ≤ model_term := by
    rw [model_term_is]
    exact sq_nonneg _
  refine div_le_of_le_mul₀ (Nat.cast_nonneg _) model_term_nonneg ?_
  calc ∑ point, (network (inputs point) - curve (inputs point)) ^ 2
      ≤ ∑ _point : Points, model_term := Finset.sum_le_sum fun point _ => each_point point
    _ = model_term * Fintype.card Points := by
        rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_comm]

end SquigglyLine
