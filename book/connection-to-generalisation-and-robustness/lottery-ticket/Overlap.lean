/-
# Deleting one weight when the features overlap

Near the trained weights the loss rises by `δᵀ H δ / 2`, where `δ` is the move of
the weights and `H` is the Hessian. Overlapping features make `H` not diagonal.
Deleting the weight `q`, of size `w_q`, and retraining the others is the cheapest
move with `δ_q = -w_q`.

Let `G = H⁻¹` and `e_q` the direction of weight `q`. The move
`δ* = -(w_q / G_qq) G e_q` has `δ*_q = -w_q`, and `H δ* = -(w_q / G_qq) e_q`.
Any other allowed move is `δ* + u` with `u_q = 0`. Then the cross term `uᵀ H δ*`
is zero, so the cost is the cost of `δ*`, which is `w_q² / (2 G_qq)`, plus
`uᵀ H u / 2`, which is not negative.

With `w_q = -1` the move `e_q` alone is allowed and costs `H_qq / 2`. So
`1 / G_qq ≤ H_qq`, which is `H_qq × (H⁻¹)_qq ≥ 1`.

**Equal strengths keep the order.** Trained from zero, each weight is its best
value times a share that depends only on its strength. Two weights of the same
strength have the same share, so the one with the smaller best value stays the
smaller one at every step.
-/
import Mathlib.Analysis.Matrix.PosDef
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import «connection-to-generalisation-and-robustness».«lottery-ticket».LotteryTicket

namespace SquigglyLine

namespace LotteryTicket

open Matrix

variable {Weights : Type*} [Fintype Weights] [DecidableEq Weights]

/-- **The cost of deleting one weight when features overlap is
`w² / (2 × (H⁻¹)_qq)`**: it is the least rise of the loss `δᵀHδ / 2` over all
moves `δ` of the weights that take weight `q` to zero. -/
theorem deleting_one_weight_and_retraining_costs_its_square_over_twice_the_inverse_entry
    (hessian : Matrix Weights Weights ℝ) (hessian_is_positive : hessian.PosDef)
    (weights : Weights → ℝ) (q : Weights) :
    let inverse_entry := hessian⁻¹ q q
    let cost := weights q ^ 2 / (2 * inverse_entry)
    let get_rise := fun move : Weights → ℝ => move ⬝ᵥ (hessian *ᵥ move) / 2
    IsLeast (get_rise '' {move | move q = -weights q}) cost := by
  intro inverse_entry cost get_rise
  have inverse_entry_pos : 0 < inverse_entry := hessian_is_positive.inv.diag_pos
  have cancels : hessian * hessian⁻¹ = 1 :=
    mul_nonsing_inv _ ((isUnit_iff_isUnit_det _).mp hessian_is_positive.isUnit)
  set size := -(weights q / inverse_entry) with size_def
  set best : Weights → ℝ := size • (hessian⁻¹ *ᵥ Pi.single q 1) with best_def
  have best_at_q : best q = -weights q := by
    rw [best_def, Pi.smul_apply, mulVec_single_one, col_apply, smul_eq_mul]
    change size * inverse_entry = _
    rw [size_def]; field_simp
  have pushed : hessian *ᵥ best = Pi.single q size := by
    rw [best_def, mulVec_smul, mulVec_mulVec, cancels, one_mulVec]
    rw [← Pi.single_smul, smul_eq_mul, mul_one]
  have symmetric : ∀ a b : Weights → ℝ,
      a ⬝ᵥ (hessian *ᵥ b) = b ⬝ᵥ (hessian *ᵥ a) := by
    intro a b
    have transposed : hessianᵀ = hessian := by
      simpa using hessian_is_positive.isHermitian.eq
    rw [dotProduct_mulVec, ← mulVec_transpose, transposed, dotProduct_comm]
  have best_rise : best ⬝ᵥ (hessian *ᵥ best) = weights q ^ 2 / inverse_entry := by
    rw [pushed, dotProduct_single, best_at_q, size_def]; ring
  have rise_of_any : ∀ move : Weights → ℝ, move q = -weights q →
      get_rise move = cost + (move - best) ⬝ᵥ (hessian *ᵥ (move - best)) / 2 := by
    intro move allowed
    set other := move - best with other_def
    have split : move = best + other := by rw [other_def]; abel
    have other_at_q : other q = 0 := by
      rw [other_def, Pi.sub_apply, allowed, best_at_q, sub_self]
    have cross : other ⬝ᵥ (hessian *ᵥ best) = 0 := by
      rw [pushed, dotProduct_single, other_at_q, zero_mul]
    have other_cross : best ⬝ᵥ (hessian *ᵥ other) = 0 := by
      rw [symmetric, cross]
    simp only [get_rise, cost]
    rw [split, mulVec_add, add_dotProduct, dotProduct_add, dotProduct_add, cross,
      other_cross, best_rise]
    ring
  refine ⟨⟨best, best_at_q, ?_⟩, ?_⟩
  · simp only [get_rise, cost, best_rise]; ring
  · rintro _ ⟨move, allowed, rfl⟩
    rw [rise_of_any move allowed]
    have nonneg := hessian_is_positive.posSemidef.dotProduct_mulVec_nonneg (move - best)
    simp only [star_trivial] at nonneg
    linarith

/-- **`H_qq × (H⁻¹)_qq ≥ 1`**: retraining never makes deleting a weight cost
more than deleting it and leaving the others alone. -/
theorem a_diagonal_entry_times_the_same_entry_of_the_inverse_is_at_least_one
    (hessian : Matrix Weights Weights ℝ) (hessian_is_positive : hessian.PosDef)
    (q : Weights) :
    1 ≤ hessian q q * hessian⁻¹ q q := by
  have least := deleting_one_weight_and_retraining_costs_its_square_over_twice_the_inverse_entry
    hessian hessian_is_positive (Pi.single q (-1)) q
  have alone := least.2 ⟨Pi.single q 1, by simp, rfl⟩
  have value : (Pi.single q 1 : Weights → ℝ) ⬝ᵥ (hessian *ᵥ Pi.single q 1) = hessian q q := by
    rw [mulVec_single_one, single_one_dotProduct, col_apply]
  have inverse_entry_pos : 0 < hessian⁻¹ q q := hessian_is_positive.inv.diag_pos
  simp only [value, Pi.single_eq_same, neg_one_sq] at alone
  rw [div_le_div_iff₀ (by positivity) two_pos] at alone
  linarith

omit [Fintype Weights] [DecidableEq Weights] in
/-- **With equal strengths the order of the weights is kept through training from
zero.** At every step the weight with the smaller best value is the smaller. -/
theorem with_equal_strengths_training_from_zero_keeps_the_order_of_the_weights
    (strengths best_weights : Weights → ℝ) (learning_rate : ℝ)
    (first second : Weights) (equal_strengths : strengths first = strengths second)
    (order_of_best : |best_weights first| ≤ |best_weights second|)
    (step_count : ℕ) :
    let trained :=
      (TAKE_STEP strengths best_weights learning_rate)^[step_count] (fun _ => 0)
    |trained first| ≤ |trained second| := by
  intro trained
  have first_is : trained first
      = best_weights first * (1 - (1 - learning_rate * strengths first) ^ step_count) :=
    a_weight_started_at_zero_is_its_best_value_times_the_share_trained
      strengths best_weights learning_rate step_count first
  have second_is : trained second
      = best_weights second * (1 - (1 - learning_rate * strengths second) ^ step_count) :=
    a_weight_started_at_zero_is_its_best_value_times_the_share_trained
      strengths best_weights learning_rate step_count second
  rw [first_is, second_is, equal_strengths, abs_mul, abs_mul]
  exact mul_le_mul_of_nonneg_right order_of_best (abs_nonneg _)

end LotteryTicket

end SquigglyLine
