/-
# A norm limit that can be checked in whole numbers

The theorems of `SlopeBudget.lean` assume that no weight matrix stretches: its
norm is at most one. A norm computed in floating point does not show that.
This file gives a condition on the stored numbers that does, and that needs
only additions and multiplications of whole numbers.

## The argument, in plain English

Store the matrix `A` as whole numbers over `2 ^ bits`. Find any second matrix
`R` (in practice a rounded Cholesky factor of `1 - Aᵀ A`) and form what is
left over, `E = 1 - Aᵀ A - Rᵀ R`. If in every row of `E` the diagonal entry is
at least the sum of the sizes of the other entries, then for every `x`
`x · E x ≥ 0`
(`a_symmetric_matrix_whose_diagonal_outweighs_each_row_has_no_negative_direction`),
so `‖x‖² ≥ ‖A x‖² + ‖R x‖² ≥ ‖A x‖²`
(`a_matrix_with_a_diagonally_dominant_leftover_does_not_stretch`). Where `R`
came from does not matter: a bad `R` makes the condition fail, never pass
wrongly. Multiplying by `4 ^ bits` turns the condition into one on whole
numbers
(`whole_number_weights_that_pass_the_check_do_not_stretch`).
-/
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Matrix.Normed

namespace SquigglyLine

open Matrix

/-- **A symmetric matrix whose diagonal outweighs each row has no negative
direction.** -/
theorem a_symmetric_matrix_whose_diagonal_outweighs_each_row_has_no_negative_direction
    {Index : Type*} [Fintype Index] [DecidableEq Index]
    (leftover : Matrix Index Index ℝ)
    (symmetric : ∀ i j, leftover i j = leftover j i)
    (diagonal_outweighs : ∀ i, ∑ j ∈ Finset.univ.erase i, |leftover i j| ≤ leftover i i)
    (x : Index → ℝ) :
    0 ≤ ∑ i, ∑ j, x i * (leftover i j * x j) := by
  set off : Index → Index → ℝ := fun i j => if j = i then 0 else |leftover i j| with off_def
  have off_symmetric : ∀ i j, off i j = off j i := by
    intro i j
    simp only [off_def, symmetric i j, eq_comm]
  have row_sum : ∀ i, ∑ j, off i j = ∑ j ∈ Finset.univ.erase i, |leftover i j| := by
    intro i
    rw [← Finset.sum_erase (f := off i) Finset.univ (a := i) (by simp [off_def])]
    exact Finset.sum_congr rfl fun j j_in => by
      simp [off_def, Finset.ne_of_mem_erase j_in]
  have each_entry : ∀ i j,
      (if j = i then leftover i i * x i ^ 2 else 0) - off i j * (x i ^ 2 + x j ^ 2) / 2
        ≤ x i * (leftover i j * x j) := by
    intro i j
    by_cases same : j = i
    · subst same
      simp only [off_def, if_true]
      nlinarith
    · simp only [off_def, if_neg same, zero_sub]
      have size : |x i * (leftover i j * x j)| ≤ |leftover i j| * ((x i ^ 2 + x j ^ 2) / 2) := by
        rw [show x i * (leftover i j * x j) = leftover i j * (x i * x j) by ring, abs_mul]
        refine mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
        rw [abs_le]
        constructor <;> nlinarith [sq_nonneg (x i + x j), sq_nonneg (x i - x j)]
      have := (abs_le.mp size).1
      linarith [show |leftover i j| * ((x i ^ 2 + x j ^ 2) / 2)
        = |leftover i j| * (x i ^ 2 + x j ^ 2) / 2 by ring]
  have summed := Finset.sum_le_sum fun i (_ : i ∈ Finset.univ) =>
    Finset.sum_le_sum fun j (_ : j ∈ Finset.univ) => each_entry i j
  refine le_trans ?_ summed
  have halves : ∑ i, ∑ j, off i j * (x i ^ 2 + x j ^ 2) / 2
      = ∑ i, (∑ j, off i j) * x i ^ 2 := by
    have split : ∀ i j, off i j * (x i ^ 2 + x j ^ 2) / 2
        = off i j * x i ^ 2 / 2 + off i j * x j ^ 2 / 2 := fun i j => by ring
    have swapped : ∑ i, ∑ j, off i j * x j ^ 2 / 2 = ∑ i, ∑ j, off i j * x i ^ 2 / 2 := by
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by
        rw [off_symmetric j i]
    simp only [split, Finset.sum_add_distrib]
    rw [swapped, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_mul, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun j _ => by ring
  simp only [Finset.sum_sub_distrib, Finset.sum_ite_eq', Finset.mem_univ, if_true]
  rw [halves, ← Finset.sum_sub_distrib]
  refine Finset.sum_nonneg fun i _ => ?_
  rw [← sub_mul, row_sum]
  exact mul_nonneg (sub_nonneg.mpr (diagonal_outweighs i)) (sq_nonneg _)

/-- `x · Aᵀ A x` is the squared length of `A x`. -/
theorem the_quadratic_form_of_a_gram_matrix_is_a_sum_of_squares
    {Rows Columns : Type*} [Fintype Rows] [Fintype Columns]
    (matrix : Matrix Rows Columns ℝ) (x : Columns → ℝ) :
    x ⬝ᵥ ((matrixᵀ * matrix) *ᵥ x) = ∑ r, (matrix *ᵥ x) r ^ 2 := by
  rw [← mulVec_mulVec, dotProduct_mulVec, vecMul_transpose]
  simp only [dotProduct, sq]

/-- **A matrix with a diagonally dominant leftover does not stretch.** -/
theorem a_matrix_with_a_diagonally_dominant_leftover_does_not_stretch
    {Rows Columns Others : Type*} [Fintype Rows] [Fintype Columns] [Fintype Others]
    [DecidableEq Columns]
    (weights : Matrix Rows Columns ℝ) (helper : Matrix Others Columns ℝ)
    (diagonal_outweighs :
      let leftover : Matrix Columns Columns ℝ := 1 - weightsᵀ * weights - helperᵀ * helper
      ∀ i, ∑ j ∈ Finset.univ.erase i, |leftover i j| ≤ leftover i i)
    (x : Columns → ℝ) :
    ∑ r, (weights *ᵥ x) r ^ 2 ≤ ∑ c, x c ^ 2 := by
  set leftover : Matrix Columns Columns ℝ := 1 - weightsᵀ * weights - helperᵀ * helper
    with leftover_def
  have symmetric : ∀ i j, leftover i j = leftover j i := by
    intro i j
    have is_symmetric : leftoverᵀ = leftover := by
      rw [leftover_def, transpose_sub, transpose_sub, transpose_one, transpose_mul,
        transpose_mul, transpose_transpose, transpose_transpose]
    exact congrFun (congrFun is_symmetric j) i
  have nonneg := a_symmetric_matrix_whose_diagonal_outweighs_each_row_has_no_negative_direction
    leftover symmetric diagonal_outweighs x
  have as_dot : ∑ i, ∑ j, x i * (leftover i j * x j) = x ⬝ᵥ (leftover *ᵥ x) := by
    simp only [dotProduct, mulVec, Finset.mul_sum]
  have whole : x ⬝ᵥ ((1 : Matrix Columns Columns ℝ) *ᵥ x) = ∑ c, x c ^ 2 := by
    rw [one_mulVec]
    simp only [dotProduct, sq]
  rw [as_dot, leftover_def, sub_mulVec, sub_mulVec, dotProduct_sub, dotProduct_sub,
    whole, the_quadratic_form_of_a_gram_matrix_is_a_sum_of_squares weights,
    the_quadratic_form_of_a_gram_matrix_is_a_sum_of_squares helper] at nonneg
  have helper_nonneg : 0 ≤ ∑ r, (helper *ᵥ x) r ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
  linarith

/-- **Whole-number weights that pass the check do not stretch.** The stored
weights are `whole_weights / scale`. The check is made on whole numbers: the
diagonal of `scale² - Pᵀ P - Qᵀ Q` outweighs each row. -/
theorem whole_number_weights_that_pass_the_check_do_not_stretch
    {Rows Columns Others : Type*} [Fintype Rows] [Fintype Columns] [Fintype Others]
    [DecidableEq Columns]
    (whole_weights : Matrix Rows Columns ℤ) (whole_helper : Matrix Others Columns ℤ)
    (scale : ℤ) (scale_pos : 0 < scale)
    (the_check_passes :
      let leftover : Matrix Columns Columns ℤ :=
        scale ^ 2 • (1 : Matrix Columns Columns ℤ)
          - whole_weightsᵀ * whole_weights - whole_helperᵀ * whole_helper
      ∀ i, ∑ j ∈ Finset.univ.erase i, |leftover i j| ≤ leftover i i)
    (x : Columns → ℝ) :
    let weights : Matrix Rows Columns ℝ := Matrix.of fun r c => (whole_weights r c : ℝ) / scale
    ∑ r, (weights *ᵥ x) r ^ 2 ≤ ∑ c, x c ^ 2 := by
  intro weights
  set helper : Matrix Others Columns ℝ := Matrix.of fun r c => (whole_helper r c : ℝ) / scale
    with helper_def
  refine a_matrix_with_a_diagonally_dominant_leftover_does_not_stretch weights helper ?_ x
  intro leftover
  have scale_real : (0 : ℝ) < scale := by exact_mod_cast scale_pos
  set whole_leftover : Matrix Columns Columns ℤ :=
    scale ^ 2 • (1 : Matrix Columns Columns ℤ)
      - whole_weightsᵀ * whole_weights - whole_helperᵀ * whole_helper with whole_leftover_def
  have divided : ∀ i j, leftover i j = (whole_leftover i j : ℝ) / (scale : ℝ) ^ 2 := by
    intro i j
    have first : (weightsᵀ * weights) i j
        = ((whole_weightsᵀ * whole_weights) i j : ℝ) / (scale : ℝ) ^ 2 := by
      simp only [Matrix.mul_apply, transpose_apply, weights, of_apply, Int.cast_sum,
        Int.cast_mul, Finset.sum_div]
      exact Finset.sum_congr rfl fun r _ => by ring
    have second : (helperᵀ * helper) i j
        = ((whole_helperᵀ * whole_helper) i j : ℝ) / (scale : ℝ) ^ 2 := by
      simp only [Matrix.mul_apply, transpose_apply, helper_def, of_apply, Int.cast_sum,
        Int.cast_mul, Finset.sum_div]
      exact Finset.sum_congr rfl fun r _ => by ring
    have identity : (1 : Matrix Columns Columns ℝ) i j
        = ((scale ^ 2 • (1 : Matrix Columns Columns ℤ)) i j : ℝ) / (scale : ℝ) ^ 2 := by
      by_cases same : i = j
      · subst same
        simp [scale_real.ne']
      · simp [one_apply_ne same]
    simp only [leftover, whole_leftover_def, Matrix.sub_apply, Int.cast_sub, sub_div]
    rw [first, second, identity]
  intro i
  have checked := the_check_passes i
  have checked_real :
      ∑ j ∈ Finset.univ.erase i, |(whole_leftover i j : ℝ)| ≤ (whole_leftover i i : ℝ) := by
    exact_mod_cast checked
  simp only [divided, abs_div, abs_of_pos (pow_pos scale_real 2), ← Finset.sum_div]
  exact div_le_div_of_nonneg_right checked_real (pow_pos scale_real 2).le

/-- **A matrix that does not stretch any list of numbers has norm at most
one**, which is the hypothesis of the slope budget theorems. -/
theorem a_matrix_that_does_not_stretch_has_norm_at_most_one
    {rows columns : ℕ}
    (map : EuclideanSpace ℝ (Fin columns) →L[ℝ] EuclideanSpace ℝ (Fin rows))
    (weights : Matrix (Fin rows) (Fin columns) ℝ)
    (map_is_the_matrix : ∀ x r, map x r = (weights *ᵥ (⇑x)) r)
    (does_not_stretch : ∀ x : Fin columns → ℝ, ∑ r, (weights *ᵥ x) r ^ 2 ≤ ∑ c, x c ^ 2) :
    ‖map‖ ≤ 1 := by
  refine ContinuousLinearMap.opNorm_le_bound _ zero_le_one fun x => ?_
  rw [one_mul, ← sq_le_sq₀ (norm_nonneg _) (norm_nonneg _),
    EuclideanSpace.real_norm_sq_eq, EuclideanSpace.real_norm_sq_eq]
  simp only [map_is_the_matrix]
  exact does_not_stretch _

end SquigglyLine
