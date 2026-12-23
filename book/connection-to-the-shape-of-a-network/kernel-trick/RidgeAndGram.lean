/-
Invertible ridge matrices, leave-one-out from one solve, gradient descent as a
sum of kernels, and a table with no negative strength as a table of inner
products. For the page "The kernel trick".

In plain English.

* **Invertible.** `v (AᵀA + λ) v` is the squared length of `A v` plus `λ`
  times that of `v`. For positive `λ` it is positive for every `v` that is not
  zero, so no such `v` is sent to zero. The same for `A Aᵀ + λ`.
* **Leave-one-out.** `G` is the kernel table plus the penalty and
  `c = G⁻¹ y`. Coefficients fitted without example `i` are zero at `i` and
  solve every other row. Subtracting the right multiple of column `i` of
  `G⁻¹` from `c` does both, and then row `i` of `G` gives the label minus the
  multiple. The multiple is `c_i / (G⁻¹)_ii`.
* **Gradient steps.** Every step adds a combination of the features of the
  examples. So the weights stay at the start plus such a combination, and the
  output at a new input is the start's output plus a sum of kernels.
* **Factoring a kernel.** A symmetric table with no negative value of
  `cᵀ K c` is positive semidefinite and has a square root `X`, so
  `K = A Aᵀ`. Without symmetry it is false: the quarter turn has `cᵀ K c = 0`
  for every `c` and is not symmetric, while `A Aᵀ` always is.

Theorems:
* `both_ridge_matrices_are_invertible_for_a_positive_decay`
* `there_are_coefficients_that_leave_one_example_out`
* `leave_one_out_error_is_coefficient_over_diagonal_of_the_inverse`
* `after_any_number_of_gradient_steps_the_model_is_start_plus_kernels`
* `a_symmetric_table_with_no_negative_strength_is_a_table_of_inner_products`
* `without_symmetry_no_negative_strength_is_not_enough`
-/
import Mathlib.Analysis.Matrix.PosDef
import Mathlib.Analysis.Matrix.Order
import Mathlib.Analysis.InnerProductSpace.Basic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open Matrix

/-- **Both ridge matrices are invertible for a positive decay.** -/
theorem both_ridge_matrices_are_invertible_for_a_positive_decay
    {Examples Features : Type*} [Fintype Examples] [Fintype Features]
    [DecidableEq Examples] [DecidableEq Features]
    (feature_table : Matrix Examples Features ℝ)
    {decay : ℝ}
    (decay_pos : 0 < decay) :
    let feature_side :=
      feature_tableᵀ * feature_table + decay • (1 : Matrix Features Features ℝ)
    let kernel_side :=
      feature_table * feature_tableᵀ + decay • (1 : Matrix Examples Examples ℝ)
    IsUnit feature_side.det ∧ IsUnit kernel_side.det := by
  unfold_named_pieces
  refine ⟨?_, ?_⟩
  · have semi := posSemidef_conjTranspose_mul_self feature_table
    rw [conjTranspose_eq_transpose_of_trivial] at semi
    exact (isUnit_iff_isUnit_det _).mp
      (PosDef.posSemidef_add semi (PosDef.one.smul decay_pos)).isUnit
  · have semi := posSemidef_self_mul_conjTranspose feature_table
    rw [conjTranspose_eq_transpose_of_trivial] at semi
    exact (isUnit_iff_isUnit_det _).mp
      (PosDef.posSemidef_add semi (PosDef.one.smul decay_pos)).isUnit

section LeaveOneOut

variable {Examples : Type*} [Fintype Examples] [DecidableEq Examples]

/-- Coefficients that are zero at one example and solve every other row exist. -/
theorem there_are_coefficients_that_leave_one_example_out
    (table : Matrix Examples Examples ℝ)
    (table_is_definite : table.PosDef)
    (labels : Examples → ℝ)
    (left_out : Examples) :
    ∃ coefficients : Examples → ℝ,
      coefficients left_out = 0
        ∧ ∀ j, j ≠ left_out → (table *ᵥ coefficients) j = labels j := by
  have invertible : IsUnit table.det :=
    (isUnit_iff_isUnit_det _).mp table_is_definite.isUnit
  have diagonal_pos : 0 < table⁻¹ left_out left_out := table_is_definite.inv.diag_pos
  set multiple := (table⁻¹ *ᵥ labels) left_out / table⁻¹ left_out left_out
    with multiple_def
  refine ⟨table⁻¹ *ᵥ (labels - Pi.single left_out multiple), ?_, fun j other => ?_⟩
  · rw [mulVec_sub, Pi.sub_apply, mulVec_single]
    simp only [Pi.smul_apply, col_apply, op_smul_eq_smul, smul_eq_mul]
    rw [multiple_def]
    field_simp
    ring
  · rw [mulVec_mulVec, mul_nonsing_inv _ invertible, one_mulVec, Pi.sub_apply,
      Pi.single_eq_of_ne other, sub_zero]

/-- **The leave-one-out error is `c_i / (G⁻¹)_ii`.** `coefficients` is any fit
on the other examples: zero at the one left out, solving every other row. Row
`left_out` of the table applied to it is that fit's prediction there, plus
nothing, because its own coefficient is zero. -/
theorem leave_one_out_error_is_coefficient_over_diagonal_of_the_inverse
    (table : Matrix Examples Examples ℝ)
    (table_is_definite : table.PosDef)
    (labels : Examples → ℝ)
    (left_out : Examples)
    (coefficients : Examples → ℝ)
    (zero_at_the_left_out : coefficients left_out = 0)
    (solves_the_other_rows :
      ∀ j, j ≠ left_out → (table *ᵥ coefficients) j = labels j) :
    let error := labels left_out - (table *ᵥ coefficients) left_out
    let full_coefficient := (table⁻¹ *ᵥ labels) left_out
    let inverse_diagonal := table⁻¹ left_out left_out
    error = full_coefficient / inverse_diagonal := by
  unfold_named_pieces
  have invertible : IsUnit table.det :=
    (isUnit_iff_isUnit_det _).mp table_is_definite.isUnit
  have diagonal_pos : 0 < table⁻¹ left_out left_out := table_is_definite.inv.diag_pos
  set error := labels left_out - (table *ᵥ coefficients) left_out with error_def
  -- The table sends the coefficients to the labels, but for one row.
  have image : table *ᵥ coefficients = labels - Pi.single left_out error := by
    funext j
    by_cases here : j = left_out
    · subst here
      rw [Pi.sub_apply, Pi.single_eq_same, error_def]
      ring
    · rw [Pi.sub_apply, Pi.single_eq_of_ne here, sub_zero,
        solves_the_other_rows j here]
  have solved := congrArg (fun vector => (table⁻¹ *ᵥ vector) left_out) image
  simp only [mulVec_mulVec, nonsing_inv_mul _ invertible, one_mulVec,
    zero_at_the_left_out, mulVec_sub, Pi.sub_apply, mulVec_single,
    Pi.smul_apply, col_apply, op_smul_eq_smul, smul_eq_mul] at solved
  rw [eq_div_iff diagonal_pos.ne']
  linarith

end LeaveOneOut

/-- **After any number of gradient steps the model is the start plus a sum of
kernels at the examples.** `pushes t i` is whatever the loss asks of example
`i` at step `t`, so any loss is covered. -/
theorem after_any_number_of_gradient_steps_the_model_is_start_plus_kernels
    {Examples Space : Type*} [Fintype Examples]
    [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (features : Examples → Space)
    (weights : ℕ → Space)
    (pushes : ℕ → Examples → ℝ)
    (learning_rate : ℝ)
    (gradient_steps : ∀ t, weights (t + 1)
      = weights t - learning_rate • ∑ i, pushes t i • features i)
    (step_count : ℕ) :
    ∃ coefficients : Examples → ℝ, ∀ input_features : Space,
      let output := inner ℝ (weights step_count) input_features
      let start_output := inner ℝ (weights 0) input_features
      let kernel_sum :=
        ∑ i, coefficients i * inner ℝ (features i) input_features
      output = start_output + kernel_sum := by
  have shape : ∃ coefficients : Examples → ℝ,
      weights step_count = weights 0 + ∑ i, coefficients i • features i := by
    induction step_count with
    | zero => exact ⟨0, by simp⟩
    | succ t earlier =>
      obtain ⟨coefficients, here⟩ := earlier
      refine ⟨fun i => coefficients i - learning_rate * pushes t i, ?_⟩
      rw [gradient_steps t, here]
      simp only [sub_smul, mul_smul, Finset.sum_sub_distrib, ← Finset.smul_sum]
      abel
  obtain ⟨coefficients, shape⟩ := shape
  refine ⟨coefficients, fun input_features => ?_⟩
  unfold_named_pieces
  simp only [shape, inner_add_left, sum_inner, real_inner_smul_left]

/-- **A symmetric table with `cᵀ K c ≥ 0` for every `c` is `A Aᵀ`**, so it is
the kernel of a lift: row `i` of `A` is the lift of example `i`. -/
theorem a_symmetric_table_with_no_negative_strength_is_a_table_of_inner_products
    {Examples : Type*} [Fintype Examples]
    (table : Matrix Examples Examples ℝ)
    (table_is_symmetric : tableᵀ = table)
    (no_negative_strength : ∀ c : Examples → ℝ, 0 ≤ c ⬝ᵥ (table *ᵥ c)) :
    ∃ lifts : Matrix Examples Examples ℝ, table = lifts * liftsᵀ := by
  classical
  open scoped MatrixOrder in
  have semi : table.PosSemidef := by
    refine PosSemidef.of_dotProduct_mulVec_nonneg ?_ fun c => ?_
    · rw [IsHermitian, conjTranspose_eq_transpose_of_trivial, table_is_symmetric]
    · rw [star_trivial]
      exact no_negative_strength c
  open scoped MatrixOrder in
  obtain ⟨root, factored⟩ := CStarAlgebra.nonneg_iff_eq_star_mul_self.mp semi.nonneg
  refine ⟨rootᵀ, ?_⟩
  rw [factored, transpose_transpose, star_eq_conjTranspose,
    conjTranspose_eq_transpose_of_trivial]

/-- **Without symmetry it is false.** The quarter turn of the plane has
`cᵀ K c = 0` for every `c`, and it is not `A Aᵀ` for any `A`. -/
theorem without_symmetry_no_negative_strength_is_not_enough :
    let quarter_turn : Matrix (Fin 2) (Fin 2) ℝ := !![0, 1; -1, 0]
    (∀ c : Fin 2 → ℝ, 0 ≤ c ⬝ᵥ (quarter_turn *ᵥ c))
      ∧ ∀ lifts : Matrix (Fin 2) (Fin 2) ℝ, quarter_turn ≠ lifts * liftsᵀ := by
  intro quarter_turn
  refine ⟨fun c => ?_, fun lifts factored => ?_⟩
  · simp [quarter_turn, dotProduct, mulVec, Fin.sum_univ_two, mul_comm]
  · have symmetric : (lifts * liftsᵀ)ᵀ = lifts * liftsᵀ := by
      rw [transpose_mul, transpose_transpose]
    rw [← factored] at symmetric
    have corner := congrFun (congrFun symmetric 0) 1
    norm_num [quarter_turn] at corner

end SquigglyLine
