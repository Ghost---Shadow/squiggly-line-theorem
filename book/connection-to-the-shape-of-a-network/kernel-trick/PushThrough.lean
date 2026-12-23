/-
Ridge regression on the features and ridge regression on the kernel give the
same weights. For the page "The kernel trick".

In plain English. Write `A` for the table of features, one row for each
example. Ridge regression with decay `λ` has the weights
`(AᵀA + λ)⁻¹ Aᵀ y`. The matrix inverted there has one row for each feature.
The kernel form is `Aᵀ (AAᵀ + λ)⁻¹ y`, and the matrix inverted there, the
kernel matrix plus `λ`, has one row for each example. The two are equal for
every list of labels `y`, because

    (AᵀA + λ) Aᵀ = Aᵀ (AAᵀ + λ):

both sides are `AᵀAAᵀ + λAᵀ`. Multiply by the two inverses.

This is the kernel trick for ridge regression: with far more features than
examples, solve the small system of the examples; the answer is the same.
Both matrices are invertible whenever `λ` is positive. That is assumed here
and not proved.

Theorem:
* `ridge_on_features_equals_ridge_on_the_kernel`
-/
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open Matrix

variable {Examples Features : Type*} [Fintype Examples] [Fintype Features]
  [DecidableEq Examples] [DecidableEq Features]

/-- **Ridge on the features equals ridge on the kernel.** The matrix that
turns labels into ridge weights, `(AᵀA + λ)⁻¹ Aᵀ`, equals `Aᵀ (AAᵀ + λ)⁻¹`. -/
theorem ridge_on_features_equals_ridge_on_the_kernel
    (feature_table : Matrix Examples Features ℝ)
    (decay : ℝ)
    (feature_side_is_invertible :
      IsUnit (feature_tableᵀ * feature_table
        + decay • (1 : Matrix Features Features ℝ)).det)
    (kernel_side_is_invertible :
      IsUnit (feature_table * feature_tableᵀ
        + decay • (1 : Matrix Examples Examples ℝ)).det) :
    let feature_side :=
      feature_tableᵀ * feature_table + decay • (1 : Matrix Features Features ℝ)
    let kernel_side :=
      feature_table * feature_tableᵀ + decay • (1 : Matrix Examples Examples ℝ)
    feature_side⁻¹ * feature_tableᵀ = feature_tableᵀ * kernel_side⁻¹ := by
  intro feature_side kernel_side
  -- Both sides of the swap are `AᵀAAᵀ + λAᵀ`.
  have swap : feature_side * feature_tableᵀ = feature_tableᵀ * kernel_side := by
    show (feature_tableᵀ * feature_table + decay • (1 : Matrix Features Features ℝ))
        * feature_tableᵀ
      = feature_tableᵀ
        * (feature_table * feature_tableᵀ + decay • (1 : Matrix Examples Examples ℝ))
    rw [Matrix.add_mul, Matrix.mul_add, Matrix.smul_mul, Matrix.mul_smul,
      Matrix.one_mul, Matrix.mul_one, Matrix.mul_assoc]
  calc feature_side⁻¹ * feature_tableᵀ
      = feature_side⁻¹ * feature_tableᵀ * (kernel_side * kernel_side⁻¹) := by
        rw [Matrix.mul_nonsing_inv _ kernel_side_is_invertible, Matrix.mul_one]
    _ = feature_side⁻¹ * (feature_tableᵀ * kernel_side) * kernel_side⁻¹ := by
        simp only [Matrix.mul_assoc]
    _ = feature_side⁻¹ * (feature_side * feature_tableᵀ) * kernel_side⁻¹ := by
        rw [swap]
    _ = feature_side⁻¹ * feature_side * feature_tableᵀ * kernel_side⁻¹ := by
        simp only [Matrix.mul_assoc]
    _ = feature_tableᵀ * kernel_side⁻¹ := by
        rw [Matrix.nonsing_inv_mul _ feature_side_is_invertible, Matrix.one_mul]

end SquigglyLine
