/-
Chinchilla: how to split a compute budget.

The loss above the floor is

    param_cost / param_count + data_cost / data_count

with `param_count` parameters and `data_count` data. The budget fixes
`param_count * data_count`.

| Name                   | Meaning                                         |
|------------------------|-------------------------------------------------|
| `GET_LOSS_ABOVE_FLOOR` | the two terms of the loss, added                |
| `IS_BALANCED_SPLIT`    | the two terms of the loss are equal             |

* `sum_with_fixed_product_is_at_least_twice_the_root` : for any split, the loss above the floor squared is
  at least `4 * param_cost * data_cost / (param_count * data_count)`.
* `balanced_split_loss_squared` : a balanced split reaches that bound.
* `balanced_is_optimal` : so no split with the same budget does better.
* `balanced_split_has_a_fixed_ratio` : at the best split `param_count / data_count` is
  `param_cost / data_cost`, whatever the budget.
* `balanced_split_scales_together` : scaling parameters and data by the same factor keeps the
  split balanced.
* `chinchilla_optimal` : the same with the floor added.
* `balanced_is_optimal_for_any_common_power` : the same when both terms fall as a common
  power of their size.
* `with_unequal_powers_the_two_terms_of_the_best_split_are_in_the_ratio_of_the_powers` :
  when the model term falls as `param_count ^ param_power` and the data term as
  `data_count ^ data_power`, the sum of the two terms is never under a number that the
  budget fixes, and it equals that number when `param_power * param_term = data_power * data_term`.
* `the_budget_fixes_a_product_of_powers_of_the_two_terms` : the product behind that number.
* `with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers` :
  the two joined: no split of the same budget does better.

In plain English, for unequal powers. Write `u` for the model term and `v` for the data
term. The budget fixes `u ^ data_power * v ^ param_power`. The weighted inequality of the
means says `u + v` is at least `(param_power + data_power)` times a weighted product of
`u / data_power` and `v / param_power`, and that product depends only on what the budget
fixes. The two are equal when `u / data_power = v / param_power`. So at the best split the
term with the smaller power is the larger one.
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.MeanInequalities
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

/-! ## Helper functions -/

/-- The loss above the floor for one split of the budget. One term falls as
the parameters grow, the other as the data grows.
Python: `param_cost / param_count + data_cost / data_count`. -/
noncomputable abbrev GET_LOSS_ABOVE_FLOOR
    (param_cost data_cost : ℝ)
    (param_count data_count : ℝ) : ℝ :=
  param_cost / param_count + data_cost / data_count

/-- A split is balanced when the two terms of the loss are equal.
Python: `param_cost / param_count == data_cost / data_count`. -/
abbrev IS_BALANCED_SPLIT
    (param_cost data_cost : ℝ)
    (param_count data_count : ℝ) : Prop :=
  param_cost / param_count = data_cost / data_count

/-! ## The theorems -/

/-- **A sum with a fixed product.** For any split of the budget, the loss
above the floor squared is at least `4 * param_cost * data_cost` over the
budget. -/
theorem sum_with_fixed_product_is_at_least_twice_the_root
    (param_cost data_cost : ℝ)
    (param_count data_count : ℝ) :
    let loss_above_floor :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost param_count data_count
    let budget      := param_count * data_count               -- compute spent: every parameter sees every piece of data
    let lower_bound := 4 * (param_cost * data_cost / budget)  -- the product of the two terms, times 4: (a + b)² ≥ 4ab
    lower_bound ≤ loss_above_floor ^ 2 :=
  -- A sum of two numbers, squared, is at least four times their product.
  calc 4 * (param_cost * data_cost / (param_count * data_count))
      = 4 * (param_cost / param_count) * (data_cost / data_count) := by
        rw [← div_mul_div_comm, mul_assoc]
    _ ≤ (param_cost / param_count + data_cost / data_count) ^ 2 :=
        four_mul_le_sq_add _ _

/-- **What the best split buys.** With the two terms balanced, the loss above
the floor squared is `4 * param_cost * data_cost` over the budget. -/
theorem balanced_split_loss_squared
    {param_cost data_cost : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count) :
    let loss_above_floor :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost
        balanced_param_count balanced_data_count
    let budget      := balanced_param_count * balanced_data_count
    let lower_bound := 4 * (param_cost * data_cost / budget)  -- the bound of `sum_with_fixed_product_is_at_least_twice_the_root`: (a + b)² = 4ab when a = b
    loss_above_floor ^ 2 = lower_bound := by
  unfold_named_pieces
  unfold GET_LOSS_ABOVE_FLOOR
  unfold IS_BALANCED_SPLIT at split_is_balanced
  rw [← div_mul_div_comm, ← split_is_balanced]
  ring

/-- **The best split balances the two terms.** If a split is balanced, no
other split with the same budget has a smaller loss. -/
theorem balanced_is_optimal
    {param_cost data_cost : ℝ}
    {param_count data_count : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (param_cost_nonneg : 0 ≤ param_cost)
    (data_cost_nonneg : 0 ≤ data_cost)
    (balanced_param_count_pos : 0 < balanced_param_count)
    (balanced_data_count_pos : 0 < balanced_data_count)
    (param_count_pos : 0 < param_count)
    (data_count_pos : 0 < data_count)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count)
    (same_budget :
      balanced_param_count * balanced_data_count = param_count * data_count) :
    let balanced_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost
        balanced_param_count balanced_data_count
    let other_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost param_count data_count
    balanced_loss ≤ other_loss := by
  unfold_named_pieces
  unfold GET_LOSS_ABOVE_FLOOR
  have balanced_loss_nonneg :
      0 ≤ param_cost / balanced_param_count
        + data_cost / balanced_data_count :=
    add_nonneg (div_nonneg param_cost_nonneg balanced_param_count_pos.le)
      (div_nonneg data_cost_nonneg balanced_data_count_pos.le)
  have other_loss_nonneg :
      0 ≤ param_cost / param_count + data_cost / data_count :=
    add_nonneg (div_nonneg param_cost_nonneg param_count_pos.le)
      (div_nonneg data_cost_nonneg data_count_pos.le)
  -- Both losses are nonnegative, so it is enough to compare their squares.
  refine (sq_le_sq₀ balanced_loss_nonneg other_loss_nonneg).mp ?_
  -- The balanced split meets the lower bound that every split obeys.
  calc (param_cost / balanced_param_count
          + data_cost / balanced_data_count) ^ 2
      = 4 * (param_cost * data_cost
          / (balanced_param_count * balanced_data_count)) :=
        balanced_split_loss_squared split_is_balanced
    _ = 4 * (param_cost * data_cost / (param_count * data_count)) := by
        rw [same_budget]
    _ ≤ (param_cost / param_count + data_cost / data_count) ^ 2 :=
        sum_with_fixed_product_is_at_least_twice_the_root param_cost data_cost
          param_count data_count

/-- **A fixed ratio.** At the best split, parameters over data is
`param_cost / data_cost`, whatever the budget. -/
theorem balanced_split_has_a_fixed_ratio
    {param_cost data_cost : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (data_cost_ne_zero : data_cost ≠ 0)
    (balanced_param_count_ne_zero : balanced_param_count ≠ 0)
    (balanced_data_count_ne_zero : balanced_data_count ≠ 0)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count) :
    let params_per_data := balanced_param_count / balanced_data_count
    let cost_ratio      := param_cost / data_cost  -- the budget is not in it: the ratio is the same at every size
    params_per_data = cost_ratio := by
  unfold_named_pieces
  unfold IS_BALANCED_SPLIT at split_is_balanced
  -- Clear the fractions on both sides; what is left is the same equation.
  rw [div_eq_div_iff balanced_param_count_ne_zero
    balanced_data_count_ne_zero] at split_is_balanced
  rw [div_eq_div_iff balanced_data_count_ne_zero data_cost_ne_zero]
  linarith

/-- **They grow together.** Scaling parameters and data by the same factor
keeps the split balanced. -/
theorem balanced_split_scales_together
    {param_cost data_cost : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (scale : ℝ)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count) :
    let scaled_param_count := scale * balanced_param_count
    let scaled_data_count  := scale * balanced_data_count  -- the same factor on both: each term is divided by it
    IS_BALANCED_SPLIT param_cost data_cost
      scaled_param_count scaled_data_count := by
  unfold_named_pieces
  unfold IS_BALANCED_SPLIT at split_is_balanced ⊢
  rw [mul_comm scale balanced_param_count,
    mul_comm scale balanced_data_count, ← div_div, ← div_div,
    split_is_balanced]

/-- **With the floor.** The whole loss, floor included, is smallest at the
balanced split. -/
theorem chinchilla_optimal
    {param_cost data_cost : ℝ}
    {param_count data_count : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (loss_floor : ℝ)
    (param_cost_nonneg : 0 ≤ param_cost)
    (data_cost_nonneg : 0 ≤ data_cost)
    (balanced_param_count_pos : 0 < balanced_param_count)
    (balanced_data_count_pos : 0 < balanced_data_count)
    (param_count_pos : 0 < param_count)
    (data_count_pos : 0 < data_count)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        balanced_param_count balanced_data_count)
    (same_budget :
      balanced_param_count * balanced_data_count = param_count * data_count) :
    let balanced_param_term := param_cost / balanced_param_count
    let balanced_data_term  := data_cost / balanced_data_count
    let param_term          := param_cost / param_count
    let data_term           := data_cost / data_count
    let balanced_loss :=
      loss_floor + balanced_param_term + balanced_data_term  -- the floor is what no amount of compute removes
    let other_loss := loss_floor + param_term + data_term
    balanced_loss ≤ other_loss := by
  unfold_named_pieces
  -- The floor is the same on both sides, so only the part above it matters.
  have balanced_is_best :
      param_cost / balanced_param_count + data_cost / balanced_data_count
        ≤ param_cost / param_count + data_cost / data_count :=
    balanced_is_optimal param_cost_nonneg data_cost_nonneg
      balanced_param_count_pos balanced_data_count_pos param_count_pos
      data_count_pos split_is_balanced same_budget
  linarith [balanced_is_best]

/-- **Any common power.** The same holds when both terms fall as the same
power `exponent` of their size. -/
theorem balanced_is_optimal_for_any_common_power
    {param_cost data_cost : ℝ}
    {param_count data_count : ℝ}
    {balanced_param_count balanced_data_count : ℝ}
    (exponent : ℝ)
    (param_cost_nonneg : 0 ≤ param_cost)
    (data_cost_nonneg : 0 ≤ data_cost)
    (balanced_param_count_pos : 0 < balanced_param_count)
    (balanced_data_count_pos : 0 < balanced_data_count)
    (param_count_pos : 0 < param_count)
    (data_count_pos : 0 < data_count)
    (split_is_balanced :
      IS_BALANCED_SPLIT param_cost data_cost
        (balanced_param_count ^ exponent) (balanced_data_count ^ exponent))
    (same_budget :
      balanced_param_count * balanced_data_count = param_count * data_count) :
    let balanced_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost
        (balanced_param_count ^ exponent) (balanced_data_count ^ exponent)  -- each size enters through its power
    let other_loss :=
      GET_LOSS_ABOVE_FLOOR param_cost data_cost
        (param_count ^ exponent) (data_count ^ exponent)
    balanced_loss ≤ other_loss :=
  -- The powers are sizes too: positive, and with the same product on both
  -- sides, because a power of a product is the product of the powers.
  balanced_is_optimal param_cost_nonneg data_cost_nonneg
    (Real.rpow_pos_of_pos balanced_param_count_pos exponent)
    (Real.rpow_pos_of_pos balanced_data_count_pos exponent)
    (Real.rpow_pos_of_pos param_count_pos exponent)
    (Real.rpow_pos_of_pos data_count_pos exponent) split_is_balanced
    (by rw [← Real.mul_rpow balanced_param_count_pos.le
          balanced_data_count_pos.le,
        ← Real.mul_rpow param_count_pos.le data_count_pos.le, same_budget])

/-- **With unequal powers the two terms of the best split are in the ratio of the
powers.** The sum of the two terms is at least a number that depends only on a
weighted product of them, and equals it when
`param_power * param_term = data_power * data_term`. -/
theorem with_unequal_powers_the_two_terms_of_the_best_split_are_in_the_ratio_of_the_powers
    {param_power data_power param_term data_term : ℝ}
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (param_term_pos : 0 < param_term) (data_term_pos : 0 < data_term) :
    let total_power := param_power + data_power
    let least_sum :=
      total_power * ((param_term / data_power) ^ (data_power / total_power)
        * (data_term / param_power) ^ (param_power / total_power))
    least_sum ≤ param_term + data_term
      ∧ (param_power * param_term = data_power * data_term →
          least_sum = param_term + data_term) := by
  intro total_power least_sum
  have total_power_pos : 0 < total_power := by simp only [total_power]; linarith
  have the_weights_add_to_one :
      data_power / total_power + param_power / total_power = 1 := by
    rw [← add_div, add_comm]
    exact div_self total_power_pos.ne'
  have the_means := Real.geom_mean_le_arith_mean2_weighted
    (div_nonneg data_power_pos.le total_power_pos.le)
    (div_nonneg param_power_pos.le total_power_pos.le)
    (div_nonneg param_term_pos.le data_power_pos.le)
    (div_nonneg data_term_pos.le param_power_pos.le) the_weights_add_to_one
  have the_arithmetic_mean :
      data_power / total_power * (param_term / data_power)
        + param_power / total_power * (data_term / param_power)
        = (param_term + data_term) / total_power := by
    field_simp
  rw [the_arithmetic_mean] at the_means
  constructor
  · calc least_sum
        ≤ total_power * ((param_term + data_term) / total_power) :=
          mul_le_mul_of_nonneg_left the_means total_power_pos.le
      _ = param_term + data_term := by field_simp
  · intro in_the_ratio_of_the_powers
    have the_same_base : data_term / param_power = param_term / data_power := by
      rw [div_eq_div_iff param_power_pos.ne' data_power_pos.ne']
      linarith
    simp only [least_sum]
    rw [the_same_base, ← Real.rpow_add (div_pos param_term_pos data_power_pos),
      the_weights_add_to_one, Real.rpow_one]
    simp only [total_power]
    field_simp
    linarith

/-- **The budget fixes a product of powers of the two terms.** With the model term
`param_cost / param_count ^ param_power` and the data term
`data_cost / data_count ^ data_power`, the product
`model_term ^ data_power * data_term ^ param_power` depends on the two counts only
through `param_count * data_count`. -/
theorem the_budget_fixes_a_product_of_powers_of_the_two_terms
    {param_cost data_cost param_count data_count param_power data_power : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_count_pos : 0 < param_count) (data_count_pos : 0 < data_count) :
    (param_cost / param_count ^ param_power) ^ data_power
        * (data_cost / data_count ^ data_power) ^ param_power
      = param_cost ^ data_power * data_cost ^ param_power
          / (param_count * data_count) ^ (param_power * data_power) := by
  rw [Real.div_rpow param_cost_pos.le (Real.rpow_nonneg param_count_pos.le _),
    Real.div_rpow data_cost_pos.le (Real.rpow_nonneg data_count_pos.le _),
    ← Real.rpow_mul param_count_pos.le, ← Real.rpow_mul data_count_pos.le,
    Real.mul_rpow param_count_pos.le data_count_pos.le,
    mul_comm data_power param_power]
  field_simp

/-- The weighted product of the two shares of a sum depends on the two terms
only through `model_term ^ data_power * data_term ^ param_power`. -/
theorem weighted_product_of_two_terms_depends_only_on_a_product_of_powers
    {param_power data_power model_term data_term : ℝ}
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (model_term_pos : 0 < model_term) (data_term_pos : 0 < data_term) :
    let total_power := param_power + data_power
    let weighted_product :=
      (model_term / data_power) ^ (data_power / total_power)
        * (data_term / param_power) ^ (param_power / total_power)
    let product_of_powers := model_term ^ data_power * data_term ^ param_power
    let normaliser := data_power ^ data_power * param_power ^ param_power
    let root := (product_of_powers / normaliser) ^ (1 / total_power)
    weighted_product = root := by
  unfold_named_pieces
  have model_share_nonneg := (div_pos model_term_pos data_power_pos).le
  have data_share_nonneg := (div_pos data_term_pos param_power_pos).le
  rw [div_eq_mul_one_div data_power (param_power + data_power),
    div_eq_mul_one_div param_power (param_power + data_power),
    Real.rpow_mul model_share_nonneg,
    Real.rpow_mul data_share_nonneg,
    ← Real.mul_rpow (Real.rpow_nonneg model_share_nonneg _)
      (Real.rpow_nonneg data_share_nonneg _),
    Real.div_rpow model_term_pos.le data_power_pos.le,
    Real.div_rpow data_term_pos.le param_power_pos.le, div_mul_div_comm]

/-- **With unequal powers no split of the same budget beats the one whose terms
are in the ratio of the powers.** Take a split with
`param_power * model term = data_power * data term`. Any other split with the
same `param_count * data_count` has a loss above the floor at least as large.
In plain English: the two theorems above, joined. The least sum depends on the
two terms only through `model_term ^ data_power * data_term ^ param_power`,
which the budget fixes, and the split in the ratio of the powers reaches it. -/
theorem with_unequal_powers_no_split_of_the_same_budget_beats_the_one_in_the_ratio_of_the_powers
    {param_cost data_cost param_power data_power : ℝ}
    {best_param_count best_data_count param_count data_count : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (best_param_count_pos : 0 < best_param_count)
    (best_data_count_pos : 0 < best_data_count)
    (param_count_pos : 0 < param_count) (data_count_pos : 0 < data_count)
    (same_budget : best_param_count * best_data_count = param_count * data_count)
    (in_the_ratio_of_the_powers :
      param_power * (param_cost / best_param_count ^ param_power)
        = data_power * (data_cost / best_data_count ^ data_power)) :
    param_cost / best_param_count ^ param_power + data_cost / best_data_count ^ data_power
      ≤ param_cost / param_count ^ param_power + data_cost / data_count ^ data_power := by
  have best_model_term_pos : 0 < param_cost / best_param_count ^ param_power :=
    div_pos param_cost_pos (Real.rpow_pos_of_pos best_param_count_pos _)
  have best_data_term_pos : 0 < data_cost / best_data_count ^ data_power :=
    div_pos data_cost_pos (Real.rpow_pos_of_pos best_data_count_pos _)
  have model_term_pos : 0 < param_cost / param_count ^ param_power :=
    div_pos param_cost_pos (Real.rpow_pos_of_pos param_count_pos _)
  have data_term_pos : 0 < data_cost / data_count ^ data_power :=
    div_pos data_cost_pos (Real.rpow_pos_of_pos data_count_pos _)
  have the_budget_fixes_the_product :
      (param_cost / best_param_count ^ param_power) ^ data_power
          * (data_cost / best_data_count ^ data_power) ^ param_power
        = (param_cost / param_count ^ param_power) ^ data_power
          * (data_cost / data_count ^ data_power) ^ param_power := by
    rw [the_budget_fixes_a_product_of_powers_of_the_two_terms param_cost_pos
        data_cost_pos best_param_count_pos best_data_count_pos,
      the_budget_fixes_a_product_of_powers_of_the_two_terms param_cost_pos
        data_cost_pos param_count_pos data_count_pos, same_budget]
  have the_best_split_reaches_the_least :=
    (with_unequal_powers_the_two_terms_of_the_best_split_are_in_the_ratio_of_the_powers
      param_power_pos data_power_pos best_model_term_pos best_data_term_pos).2
      in_the_ratio_of_the_powers
  have any_split_is_above_the_least :=
    (with_unequal_powers_the_two_terms_of_the_best_split_are_in_the_ratio_of_the_powers
      param_power_pos data_power_pos model_term_pos data_term_pos).1
  -- The weighted product depends on the two terms only through one product of
  -- powers, so both splits have the same least sum.
  have best_as_root :=
    weighted_product_of_two_terms_depends_only_on_a_product_of_powers
      param_power_pos data_power_pos best_model_term_pos best_data_term_pos
  have other_as_root :=
    weighted_product_of_two_terms_depends_only_on_a_product_of_powers
      param_power_pos data_power_pos model_term_pos data_term_pos
  dsimp only at best_as_root other_as_root
  rw [best_as_root, the_budget_fixes_the_product]
    at the_best_split_reaches_the_least
  rw [other_as_root] at any_split_is_above_the_least
  linarith

/-- A parameter count whose two powers multiply to the right number, with the
rest of the budget as data, has its two terms in the ratio of the powers. -/
theorem the_count_that_solves_the_balance_puts_the_terms_in_the_ratio
    {param_cost data_cost param_power data_power budget param_count : ℝ}
    (data_cost_pos : 0 < data_cost) (data_power_pos : 0 < data_power)
    (budget_pos : 0 < budget) (param_count_pos : 0 < param_count)
    (count_solves_the_balance :
      param_count ^ param_power * param_count ^ data_power
        = param_power * param_cost * budget ^ data_power
          / (data_power * data_cost)) :
    let data_count := budget / param_count
    let model_side := param_power * (param_cost / param_count ^ param_power)
    let data_side := data_power * (data_cost / data_count ^ data_power)
    model_side = data_side := by
  unfold_named_pieces
  rw [Real.div_rpow budget_pos.le param_count_pos.le]
  have the_first_power_is_positive : 0 < param_count ^ param_power :=
    Real.rpow_pos_of_pos param_count_pos _
  have the_second_power_is_positive : 0 < param_count ^ data_power :=
    Real.rpow_pos_of_pos param_count_pos _
  have the_budget_power_is_positive : 0 < budget ^ data_power :=
    Real.rpow_pos_of_pos budget_pos _
  have cleared :
      param_count ^ param_power * param_count ^ data_power
          * (data_power * data_cost)
        = param_power * param_cost * budget ^ data_power := by
    rw [count_solves_the_balance]
    field_simp
  field_simp
  linarith

/-- **The best split of a budget, in closed form.** For every budget the
parameter count
`(param_power * param_cost * budget ^ data_power / (data_power * data_cost))
  ^ (1 / (param_power + data_power))`,
with the rest of the budget as data, uses the whole budget and has its two terms
in the ratio of the powers. By the theorem above no split of that budget does
better. -/
theorem the_best_split_of_a_budget_in_closed_form
    {param_cost data_cost param_power data_power budget : ℝ}
    (param_cost_pos : 0 < param_cost) (data_cost_pos : 0 < data_cost)
    (param_power_pos : 0 < param_power) (data_power_pos : 0 < data_power)
    (budget_pos : 0 < budget) :
    let best_param_count :=
      (param_power * param_cost * budget ^ data_power / (data_power * data_cost))
        ^ (1 / (param_power + data_power))
    let best_data_count := budget / best_param_count
    0 < best_param_count ∧ 0 < best_data_count
      ∧ best_param_count * best_data_count = budget
      ∧ param_power * (param_cost / best_param_count ^ param_power)
          = data_power * (data_cost / best_data_count ^ data_power) := by
  intro best_param_count best_data_count
  have total_power_pos : 0 < param_power + data_power := by linarith
  have the_base_is_positive :
      0 < param_power * param_cost * budget ^ data_power
        / (data_power * data_cost) :=
    div_pos (mul_pos (mul_pos param_power_pos param_cost_pos)
      (Real.rpow_pos_of_pos budget_pos _))
      (mul_pos data_power_pos data_cost_pos)
  have best_param_count_pos : 0 < best_param_count :=
    Real.rpow_pos_of_pos the_base_is_positive _
  have best_data_count_pos : 0 < best_data_count :=
    div_pos budget_pos best_param_count_pos
  have the_count_to_the_total_power :
      best_param_count ^ param_power * best_param_count ^ data_power
        = param_power * param_cost * budget ^ data_power
          / (data_power * data_cost) := by
    rw [← Real.rpow_add best_param_count_pos]
    simp only [best_param_count]
    rw [← Real.rpow_mul the_base_is_positive.le,
      one_div_mul_cancel total_power_pos.ne', Real.rpow_one]
  refine ⟨best_param_count_pos, best_data_count_pos, ?_, ?_⟩
  · simp only [best_data_count]
    field_simp
  · exact the_count_that_solves_the_balance_puts_the_terms_in_the_ratio
      data_cost_pos data_power_pos budget_pos best_param_count_pos
      the_count_to_the_total_power

end SquigglyLine
