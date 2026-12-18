/-
Nearly the same kernel, nearly the same squiggly line, at new inputs.

`SameKernelSameCurve.lean` covers two models whose kernels agree exactly. Here
the kernels agree only nearly. At a new input the two fitted curves differ by
at most the sum of two terms:

* the test rows differ: `‖row - other_row‖ * ‖residual‖ / floor`;
* the kernels differ by `gap`:
  `‖other_row‖ * gap * ‖residual‖ / (floor * other_floor)`.

A kernel's `floor` is a lower bound on how much it stretches any vector (its
smallest eigenvalue, for a symmetric kernel). Near the interpolation
threshold the floors are tiny, so the second term is large even when `gap` is
small.

The plain English is in `book/connection-to-similarity-and-counting/same-kernel-early-access/README.md`.

* `inverses_of_nearly_equal_kernels_differ_by_gap_over_floors`
* `nearly_same_kernel_gives_nearly_same_correction`
* `nearly_same_kernel_gives_nearly_same_fitted_curve`
-/
import «connection-to-similarity-and-counting».«same-kernel-early-access».SameKernelSameCurve

namespace SquigglyLine

open ContinuousLinearMap

section Correction

variable {Outputs : Type*}
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]

/-- **The inverses differ by the gap over both floors.** If two kernels differ
by at most `gap` on every vector, their inverses differ on `residual` by at
most `gap * ‖residual‖ / (floor * other_floor)`. -/
theorem inverses_of_nearly_equal_kernels_differ_by_gap_over_floors
    (kernel other_kernel kernel_inverse other_kernel_inverse :
      Outputs →L[ℝ] Outputs)
    {floor other_floor gap : ℝ}
    (floor_pos : 0 < floor)
    (other_floor_pos : 0 < other_floor)
    (gap_nonneg : 0 ≤ gap)
    (inverse_undoes_kernel : ∀ vector, kernel_inverse (kernel vector) = vector)
    (other_kernel_undoes_inverse : ∀ vector,
      other_kernel (other_kernel_inverse vector) = vector)
    (inverse_is_bounded : ∀ vector,
      ‖kernel_inverse vector‖ ≤ ‖vector‖ / floor)
    (other_inverse_is_bounded : ∀ vector,
      ‖other_kernel_inverse vector‖ ≤ ‖vector‖ / other_floor)
    (kernels_are_near : ∀ vector,
      ‖kernel vector - other_kernel vector‖ ≤ gap * ‖vector‖)
    (residual : Outputs) :
    ‖kernel_inverse residual - other_kernel_inverse residual‖
      ≤ gap * ‖residual‖ / (floor * other_floor) := by
  set other_answer := other_kernel_inverse residual with other_answer_def
  have difference_through_the_kernels :
      kernel_inverse residual - other_answer
        = kernel_inverse (other_kernel other_answer - kernel other_answer) := by
    rw [map_sub, other_kernel_undoes_inverse, inverse_undoes_kernel]
  have other_answer_is_small : ‖other_answer‖ ≤ ‖residual‖ / other_floor :=
    other_inverse_is_bounded residual
  have kernels_near_at_answer :
      ‖other_kernel other_answer - kernel other_answer‖
        ≤ gap * (‖residual‖ / other_floor) := by
    rw [norm_sub_rev]
    exact (kernels_are_near other_answer).trans
      (mul_le_mul_of_nonneg_left other_answer_is_small gap_nonneg)
  calc ‖kernel_inverse residual - other_answer‖
      = ‖kernel_inverse (other_kernel other_answer - kernel other_answer)‖ := by
        rw [difference_through_the_kernels]
    _ ≤ ‖other_kernel other_answer - kernel other_answer‖ / floor :=
        inverse_is_bounded _
    _ ≤ gap * (‖residual‖ / other_floor) / floor := by gcongr
    _ = gap * ‖residual‖ / (floor * other_floor) := by
        field_simp

/-- **Nearly the same kernel, nearly the same correction.** The correction a
fit adds at a new input is `inner test_row (kernel_inverse residual)`. For two
models it differs by at most a term for the test rows plus a term for the
kernels. -/
theorem nearly_same_kernel_gives_nearly_same_correction
    (kernel other_kernel kernel_inverse other_kernel_inverse :
      Outputs →L[ℝ] Outputs)
    {floor other_floor gap : ℝ}
    (floor_pos : 0 < floor)
    (other_floor_pos : 0 < other_floor)
    (gap_nonneg : 0 ≤ gap)
    (inverse_undoes_kernel : ∀ vector, kernel_inverse (kernel vector) = vector)
    (other_kernel_undoes_inverse : ∀ vector,
      other_kernel (other_kernel_inverse vector) = vector)
    (inverse_is_bounded : ∀ vector,
      ‖kernel_inverse vector‖ ≤ ‖vector‖ / floor)
    (other_inverse_is_bounded : ∀ vector,
      ‖other_kernel_inverse vector‖ ≤ ‖vector‖ / other_floor)
    (kernels_are_near : ∀ vector,
      ‖kernel vector - other_kernel vector‖ ≤ gap * ‖vector‖)
    (residual test_row other_test_row : Outputs) :
    |inner ℝ test_row (kernel_inverse residual)
        - inner ℝ other_test_row (other_kernel_inverse residual)|
      ≤ ‖test_row - other_test_row‖ * ‖residual‖ / floor
        + ‖other_test_row‖ * gap * ‖residual‖ / (floor * other_floor) := by
  have split :
      inner ℝ test_row (kernel_inverse residual)
          - inner ℝ other_test_row (other_kernel_inverse residual)
        = inner ℝ (test_row - other_test_row) (kernel_inverse residual)
          + inner ℝ other_test_row
              (kernel_inverse residual - other_kernel_inverse residual) := by
    rw [inner_sub_left, inner_sub_right]
    ring
  have rows_term :
      |inner ℝ (test_row - other_test_row) (kernel_inverse residual)|
        ≤ ‖test_row - other_test_row‖ * ‖residual‖ / floor := by
    calc |inner ℝ (test_row - other_test_row) (kernel_inverse residual)|
        ≤ ‖test_row - other_test_row‖ * ‖kernel_inverse residual‖ :=
          abs_real_inner_le_norm _ _
      _ ≤ ‖test_row - other_test_row‖ * (‖residual‖ / floor) :=
          mul_le_mul_of_nonneg_left (inverse_is_bounded residual)
            (norm_nonneg _)
      _ = ‖test_row - other_test_row‖ * ‖residual‖ / floor := by ring
  have kernels_term :
      |inner ℝ other_test_row
          (kernel_inverse residual - other_kernel_inverse residual)|
        ≤ ‖other_test_row‖ * gap * ‖residual‖ / (floor * other_floor) := by
    calc |inner ℝ other_test_row
            (kernel_inverse residual - other_kernel_inverse residual)|
        ≤ ‖other_test_row‖
            * ‖kernel_inverse residual - other_kernel_inverse residual‖ :=
          abs_real_inner_le_norm _ _
      _ ≤ ‖other_test_row‖ * (gap * ‖residual‖ / (floor * other_floor)) :=
          mul_le_mul_of_nonneg_left
            (inverses_of_nearly_equal_kernels_differ_by_gap_over_floors
              kernel other_kernel kernel_inverse other_kernel_inverse
              floor_pos other_floor_pos gap_nonneg inverse_undoes_kernel
              other_kernel_undoes_inverse inverse_is_bounded
              other_inverse_is_bounded kernels_are_near residual)
            (norm_nonneg _)
      _ = ‖other_test_row‖ * gap * ‖residual‖ / (floor * other_floor) := by
          ring
  rw [split]
  exact (abs_add_le _ _).trans (add_le_add rows_term kernels_term)

end Correction

section FittedCurve

variable {Weights OtherWeights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup OtherWeights] [InnerProductSpace ℝ OtherWeights]
  [CompleteSpace OtherWeights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- **Nearly the same kernel, nearly the same fitted curve, at a new input.**
Two models with the same start residual and the same start curve, whose
kernels `predict ∘ adjoint predict` differ by at most `gap`, draw fitted
curves that differ at every input by at most the two terms. -/
theorem nearly_same_kernel_gives_nearly_same_fitted_curve
    {Inputs : Type*}
    (predict : Weights →L[ℝ] Outputs)
    (other_predict : OtherWeights →L[ℝ] Outputs)
    (kernel_inverse other_kernel_inverse : Outputs →L[ℝ] Outputs)
    {floor other_floor gap : ℝ}
    (floor_pos : 0 < floor)
    (other_floor_pos : 0 < other_floor)
    (gap_nonneg : 0 ≤ gap)
    (inverse_undoes_kernel : ∀ vector,
      kernel_inverse (predict (adjoint predict vector)) = vector)
    (other_kernel_undoes_inverse : ∀ vector,
      other_predict (adjoint other_predict (other_kernel_inverse vector))
        = vector)
    (inverse_is_bounded : ∀ vector,
      ‖kernel_inverse vector‖ ≤ ‖vector‖ / floor)
    (other_inverse_is_bounded : ∀ vector,
      ‖other_kernel_inverse vector‖ ≤ ‖vector‖ / other_floor)
    (kernels_are_near : ∀ vector,
      ‖predict (adjoint predict vector)
          - other_predict (adjoint other_predict vector)‖ ≤ gap * ‖vector‖)
    (residual : Outputs)
    (weights : Weights)
    (other_weights : OtherWeights)
    (features : Inputs → Weights)
    (other_features : Inputs → OtherWeights)
    (same_start_curve : ∀ input,
      inner ℝ (features input) weights
        = inner ℝ (other_features input) other_weights)
    (input : Inputs) :
    let fit := weights + adjoint predict (kernel_inverse residual)
    let other_fit :=
      other_weights + adjoint other_predict (other_kernel_inverse residual)
    let test_row := predict (features input)
    let other_test_row := other_predict (other_features input)
    |inner ℝ (features input) fit - inner ℝ (other_features input) other_fit|
      ≤ ‖test_row - other_test_row‖ * ‖residual‖ / floor
        + ‖other_test_row‖ * gap * ‖residual‖ / (floor * other_floor) := by
  intro fit other_fit test_row other_test_row
  have curves_differ_by_the_corrections :
      inner ℝ (features input) fit - inner ℝ (other_features input) other_fit
        = inner ℝ test_row (kernel_inverse residual)
          - inner ℝ other_test_row (other_kernel_inverse residual) := by
    simp only [fit, other_fit, test_row, other_test_row, inner_add_right,
      adjoint_inner_right, same_start_curve input]
    ring
  rw [curves_differ_by_the_corrections]
  exact nearly_same_kernel_gives_nearly_same_correction
    (predict.comp (adjoint predict))
    (other_predict.comp (adjoint other_predict))
    kernel_inverse other_kernel_inverse floor_pos other_floor_pos gap_nonneg
    inverse_undoes_kernel other_kernel_undoes_inverse inverse_is_bounded
    other_inverse_is_bounded kernels_are_near residual test_row other_test_row

end FittedCurve

end SquigglyLine
