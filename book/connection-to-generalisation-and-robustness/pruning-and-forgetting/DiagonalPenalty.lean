/-
How much of the curvature the diagonal penalty keeps.

For a model linear in its weights, moving weight `i` by `move i` changes the
old outputs by `∑ i, move i • feature i`, where `feature i` is the column of
old features of weight `i`. The old loss rises by half the squared length of
that sum (the **full curvature**). The diagonal penalty keeps only
`∑ i, ‖move i • feature i‖²` (the **diagonal curvature**).

So the question is about the squared length of a sum of vectors against the sum
of their squared lengths. Write `part i = move i • feature i`.

* Averaged over all choices of the signs of the parts, the full curvature is
  the diagonal curvature
  (`the_mean_of_the_full_curvature_over_all_signs_is_the_diagonal_curvature`).
* It is never more than the number of parts times the diagonal curvature
  (`the_full_curvature_is_at_most_the_count_times_the_diagonal_curvature`).
* If every two features are at a cosine of at most `coherence` in size, the two
  differ by at most `coherence × (count − 1)` times the diagonal curvature
  (`with_nearly_orthogonal_features_the_diagonal_curvature_is_nearly_the_full_one`).
  That is when the diagonal is enough.
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.Order.Chebyshev
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace DiagonalPenalty

open scoped RealInnerProductSpace

variable {Outputs : Type*} [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]

/-- The squared length of the sum of the parts. -/
noncomputable def GET_FULL_CURVATURE {count : ℕ} (part : Fin count → Outputs) : ℝ :=
  ‖∑ index, part index‖ ^ 2

/-- The sum of the squared lengths of the parts. -/
noncomputable def GET_DIAGONAL_CURVATURE {count : ℕ} (part : Fin count → Outputs) : ℝ :=
  ∑ index, ‖part index‖ ^ 2

/-- A part with its sign kept or turned. -/
def FLIP (keep : Bool) (part : Outputs) : Outputs :=
  if keep then part else -part

/-- **The mean of the full curvature over all signs is the diagonal
curvature.** -/
theorem the_mean_of_the_full_curvature_over_all_signs_is_the_diagonal_curvature
    {count : ℕ}
    (part : Fin count → Outputs) :
    let with_signs := fun signs : Fin count → Bool => fun index => FLIP (signs index) (part index)
    let sum_over_signs := ∑ signs : Fin count → Bool, GET_FULL_CURVATURE (with_signs signs)
    sum_over_signs = 2 ^ count * GET_DIAGONAL_CURVATURE part := by
  unfold_named_pieces
  unfold GET_FULL_CURVATURE GET_DIAGONAL_CURVATURE
  induction count with
  | zero => simp
  | succ count step =>
      have split_signs : ∀ f : (Fin (count + 1) → Bool) → ℝ,
          ∑ signs, f signs = ∑ rest : Fin count → Bool, (f (Fin.cons true rest)
            + f (Fin.cons false rest)) := by
        intro f
        rw [← (Fin.consEquiv (fun _ : Fin (count + 1) => Bool)).sum_comp,
          Fintype.sum_prod_type, Fintype.sum_bool, ← Finset.sum_add_distrib]
        rfl
      rw [split_signs]
      have pair : ∀ rest : Fin count → Bool,
          ‖∑ index, FLIP ((Fin.cons true rest : Fin (count + 1) → Bool) index) (part index)‖ ^ 2
            + ‖∑ index, FLIP ((Fin.cons false rest : Fin (count + 1) → Bool) index)
                (part index)‖ ^ 2
          = 2 * ‖part 0‖ ^ 2
            + 2 * ‖∑ index, FLIP (rest index) (part index.succ)‖ ^ 2 := by
        intro rest
        simp only [Fin.sum_univ_succ, Fin.cons_zero, Fin.cons_succ, FLIP, ite_true,
          Bool.false_eq_true, ite_false]
        rw [norm_add_sq_real, norm_add_sq_real, inner_neg_left, norm_neg]
        ring
      simp only [pair]
      rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum,
        step (fun index => part index.succ), Finset.sum_const, Finset.card_univ,
        Fin.sum_univ_succ (fun index => ‖part index‖ ^ 2)]
      simp only [Fintype.card_fun, Fintype.card_bool, Fintype.card_fin, nsmul_eq_mul,
        Nat.cast_pow, Nat.cast_ofNat]
      ring

/-- **The full curvature is at most the number of parts times the diagonal
curvature.** -/
theorem the_full_curvature_is_at_most_the_count_times_the_diagonal_curvature
    {count : ℕ}
    (part : Fin count → Outputs) :
    GET_FULL_CURVATURE part ≤ count * GET_DIAGONAL_CURVATURE part := by
  unfold GET_FULL_CURVATURE GET_DIAGONAL_CURVATURE
  have triangle : ‖∑ index, part index‖ ≤ ∑ index, ‖part index‖ := norm_sum_le _ _
  have squares := sq_sum_le_card_mul_sum_sq (s := Finset.univ)
    (f := fun index => ‖part index‖)
  rw [Finset.card_univ, Fintype.card_fin] at squares
  exact (pow_le_pow_left₀ (norm_nonneg _) triangle 2).trans squares

/-- **With nearly orthogonal features the diagonal curvature is nearly the full
one.** `coherence` bounds the size of the cosine between any two parts. -/
theorem with_nearly_orthogonal_features_the_diagonal_curvature_is_nearly_the_full_one
    {count : ℕ}
    (part : Fin count → Outputs)
    {coherence : ℝ}
    (coherence_nonneg : 0 ≤ coherence)
    (every_two_are_nearly_orthogonal : ∀ first second, first ≠ second →
      |⟪part first, part second⟫| ≤ coherence * ‖part first‖ * ‖part second‖) :
    let full := GET_FULL_CURVATURE part
    let diagonal := GET_DIAGONAL_CURVATURE part
    |full - diagonal| ≤ coherence * (count - 1) * diagonal := by
  unfold_named_pieces
  unfold GET_FULL_CURVATURE GET_DIAGONAL_CURVATURE
  set size := fun index => ‖part index‖ with size_def
  have cross_terms : ‖∑ index, part index‖ ^ 2 - ∑ index, ‖part index‖ ^ 2
      = ∑ first, ∑ second ∈ Finset.univ.erase first, ⟪part first, part second⟫ := by
    rw [← real_inner_self_eq_norm_sq, sum_inner, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun first _ => ?_
    rw [inner_sum, ← Finset.add_sum_erase _ _ (Finset.mem_univ first),
      real_inner_self_eq_norm_sq]
    ring
  have cross_of_sizes : ∑ first, ∑ second ∈ Finset.univ.erase first, size first * size second
      = (∑ index, size index) ^ 2 - ∑ index, size index ^ 2 := by
    rw [sq, Finset.sum_mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun first _ => ?_
    rw [← Finset.add_sum_erase _ _ (Finset.mem_univ first)]
    ring
  have squares := sq_sum_le_card_mul_sum_sq (s := Finset.univ) (f := size)
  rw [Finset.card_univ, Fintype.card_fin] at squares
  rw [cross_terms]
  calc |∑ first, ∑ second ∈ Finset.univ.erase first, ⟪part first, part second⟫|
      ≤ ∑ first, ∑ second ∈ Finset.univ.erase first, coherence * (size first * size second) := by
        refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun first _ => ?_)
        refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun second member => ?_)
        rw [size_def]
        simp only
        rw [← mul_assoc]
        exact every_two_are_nearly_orthogonal first second (Finset.ne_of_mem_erase member).symm
    _ = coherence * ((∑ index, size index) ^ 2 - ∑ index, size index ^ 2) := by
        rw [← cross_of_sizes, Finset.mul_sum]
        simp only [Finset.mul_sum]
    _ ≤ coherence * (count - 1) * ∑ index, size index ^ 2 := by
        rw [mul_assoc]
        exact mul_le_mul_of_nonneg_left (by linarith) coherence_nonneg

end DiagonalPenalty

end SquigglyLine
