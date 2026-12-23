/-
Lottery tickets: what retraining the other weights can win back, for any
Hessian.

`LotteryTicket.lean` treats two cases by hand: orthogonal features, where
retraining wins nothing back, and two weights that share a job. This file is
the general formula, known as Optimal Brain Surgeon (Hassibi and Stork 1992).

The plain English of the proof.

The model. The loss above its lowest value is
`0.5 × (weights − best_weights) · H (weights − best_weights)`, where `H` is the
Hessian and is positive definite. Delete one weight, `deleted`, which means
holding it at zero, and move all the other weights to lower the loss.

Write `gap = weights − best_weights`. The constraint is that the gap of the
deleted weight is `−best_weights deleted`. Let `response` be the column of the
inverse Hessian that belongs to the deleted weight, so `H response` is one at
the deleted weight and zero elsewhere, and let `s` be the entry of `response`
at the deleted weight (the diagonal entry of the inverse, which is above zero).
Every gap that meets the constraint is `a × response + rest`, with
`a = −best_weights deleted / s` and `rest` zero at the deleted weight. In the
loss, the cross term between `response` and `rest` is the value of `rest` at
the deleted weight, which is zero. So the loss is
`0.5 × (a² × s + rest · H rest)`. The second term is not negative, so the
smallest loss is at `rest = 0`, and it is `best_weights deleted² / (2 × s)`.
-/

import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.Analysis.Matrix.PosDef
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace LotteryTicket

open Matrix

variable {Weights : Type*} [Fintype Weights] [DecidableEq Weights]

/-- The loss above its lowest value, for a quadratic loss with the Hessian
`hessian`. -/
noncomputable def GET_QUADRATIC_LOSS_ABOVE_THE_BEST
    (hessian : Matrix Weights Weights ℝ)
    (best_weights weights : Weights → ℝ) : ℝ :=
  (weights - best_weights) ⬝ᵥ (hessian *ᵥ (weights - best_weights)) / 2

/-- The weights that have the lowest loss with `deleted` held at zero: the best
weights moved along the column of the inverse Hessian of the deleted weight. -/
noncomputable def GET_RETRAINED_WEIGHTS
    (hessian : Matrix Weights Weights ℝ)
    (best_weights : Weights → ℝ)
    (deleted : Weights) : Weights → ℝ :=
  best_weights
    - (best_weights deleted / hessian⁻¹ deleted deleted) • (hessian⁻¹ *ᵥ Pi.single deleted 1)

/-- **The loss after the best retraining is the weight squared over twice its
entry in the inverse Hessian.** The retrained weights hold the deleted weight at
zero and have that loss, and no other weights that hold it at zero have a lower
one. -/
theorem the_loss_after_the_best_retraining_is_the_weight_squared_over_twice_its_inverse_hessian_entry
    (hessian : Matrix Weights Weights ℝ)
    (hessian_is_positive_definite : hessian.PosDef)
    (best_weights : Weights → ℝ)
    (deleted : Weights) :
    let retrained := GET_RETRAINED_WEIGHTS hessian best_weights deleted
    let inverse_entry := hessian⁻¹ deleted deleted
    let cost_after_retraining := best_weights deleted ^ 2 / (2 * inverse_entry)
    retrained deleted = 0
      ∧ GET_QUADRATIC_LOSS_ABOVE_THE_BEST hessian best_weights retrained = cost_after_retraining
      ∧ ∀ weights : Weights → ℝ, weights deleted = 0 →
          cost_after_retraining
            ≤ GET_QUADRATIC_LOSS_ABOVE_THE_BEST hessian best_weights weights := by
  unfold_named_pieces
  set response : Weights → ℝ := hessian⁻¹ *ᵥ Pi.single deleted 1 with response_def
  set s : ℝ := hessian⁻¹ deleted deleted with s_def
  have s_pos : 0 < s := hessian_is_positive_definite.inv.diag_pos
  have response_at_the_deleted : response deleted = s := by
    rw [response_def, mulVec_single_one]
    rfl
  have hessian_sends_response_to_the_unit : hessian *ᵥ response = Pi.single deleted 1 := by
    have determinant_is_a_unit : IsUnit hessian.det :=
      (Matrix.isUnit_iff_isUnit_det _).mp hessian_is_positive_definite.isUnit
    rw [response_def, mulVec_mulVec, mul_nonsing_inv _ determinant_is_a_unit, one_mulVec]
  have hessian_is_symmetric : hessianᵀ = hessian := by
    have := hessian_is_positive_definite.isHermitian
    rwa [Matrix.IsHermitian, conjTranspose_eq_transpose_of_trivial] at this
  -- the loss of a gap that is `scale × response + rest`, with `rest` zero at the deleted weight
  have loss_splits : ∀ (scale : ℝ) (rest : Weights → ℝ), rest deleted = 0 →
      (scale • response + rest) ⬝ᵥ (hessian *ᵥ (scale • response + rest))
        = scale ^ 2 * s + rest ⬝ᵥ (hessian *ᵥ rest) := by
    intro scale rest rest_is_zero_there
    have rest_against_the_unit : rest ⬝ᵥ (hessian *ᵥ response) = 0 := by
      rw [hessian_sends_response_to_the_unit, dotProduct_single, rest_is_zero_there, zero_mul]
    have response_against_rest : response ⬝ᵥ (hessian *ᵥ rest) = 0 := by
      rw [dotProduct_mulVec, ← mulVec_transpose, hessian_is_symmetric, dotProduct_comm]
      exact rest_against_the_unit
    have response_against_itself : response ⬝ᵥ (hessian *ᵥ response) = s := by
      rw [hessian_sends_response_to_the_unit, dotProduct_single, mul_one,
        response_at_the_deleted]
    rw [mulVec_add, mulVec_smul, add_dotProduct, dotProduct_add, dotProduct_add,
      smul_dotProduct, smul_dotProduct, dotProduct_smul, dotProduct_smul,
      response_against_itself, response_against_rest, rest_against_the_unit]
    simp only [smul_eq_mul]
    ring
  have retrained_is_zero_there :
      GET_RETRAINED_WEIGHTS hessian best_weights deleted deleted = 0 := by
    unfold GET_RETRAINED_WEIGHTS
    rw [← response_def, ← s_def]
    simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul, response_at_the_deleted]
    rw [div_mul_cancel₀ _ s_pos.ne', sub_self]
  set scale : ℝ := -(best_weights deleted / s) with scale_def
  have the_square_of_the_scale :
      scale ^ 2 * s = best_weights deleted ^ 2 / s := by
    rw [scale_def]
    field_simp
  refine ⟨retrained_is_zero_there, ?_, ?_⟩
  · have gap : GET_RETRAINED_WEIGHTS hessian best_weights deleted - best_weights
        = scale • response + 0 := by
      unfold GET_RETRAINED_WEIGHTS
      rw [← response_def, ← s_def, scale_def, neg_smul, add_zero]
      abel
    unfold GET_QUADRATIC_LOSS_ABOVE_THE_BEST
    rw [gap, loss_splits scale 0 rfl, the_square_of_the_scale]
    simp only [zero_dotProduct, add_zero]
    ring
  · intro weights weight_is_deleted
    set rest : Weights → ℝ := weights - best_weights - scale • response with rest_def
    have rest_is_zero_there : rest deleted = 0 := by
      simp only [rest_def, scale_def, Pi.sub_apply, Pi.smul_apply, smul_eq_mul,
        response_at_the_deleted, weight_is_deleted]
      field_simp
      ring
    have gap : weights - best_weights = scale • response + rest := by
      rw [rest_def]
      abel
    have rest_part_is_not_negative : 0 ≤ rest ⬝ᵥ (hessian *ᵥ rest) := by
      have := hessian_is_positive_definite.posSemidef.dotProduct_mulVec_nonneg rest
      simpa using this
    unfold GET_QUADRATIC_LOSS_ABOVE_THE_BEST
    rw [gap, loss_splits scale rest rest_is_zero_there, the_square_of_the_scale]
    have : best_weights deleted ^ 2 / (2 * s) = best_weights deleted ^ 2 / s / 2 := by
      ring
    rw [this]
    linarith

end LotteryTicket

end SquigglyLine
