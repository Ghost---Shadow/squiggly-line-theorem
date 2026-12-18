/-
The two sides of the double descent peak: when is the model on the left the
better one, and where on the left is the best model?

Every statement here rests on the split of `DoubleDescentNoise.lean`: the
expected test error is a clean part plus the noise variance times an
amplification.

The plain English of every proof here is in
`book/notes/networks/double-descent-sides.md`.

Theorems:

* `left_model_is_better_exactly_when_the_noise_is_above_the_crossing_level`:
  two models' expected errors are two straight lines in the noise variance,
  and they cross at one level.
* `with_no_more_amplification_on_the_right_the_noise_never_makes_the_left_better`:
  the case where the lines do not cross.
* `best_model_on_the_left_balances_clean_gain_against_noise_let_in`: at the
  best model the last feature removed at least as much clean error as the noise
  it let in, and the next one would remove no more than it lets in.
* `fitted_labels_of_least_squares_add_up_to_one_share_per_feature` and
  `squared_influences_at_the_training_inputs_add_up_to_the_feature_count`: at
  the training inputs the amplification adds up to exactly the number of
  features.
* `at_the_training_inputs_each_feature_lets_in_one_share_of_the_noise`: so
  there a feature is worth adding exactly when it removes more clean error
  than `noise_variance / point_count`.
-/
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.Trace
import SquigglyLine.Style

namespace SquigglyLine

/-! ### Left against right: two straight lines in the noise variance -/

section Crossing

/-- **The left model is better exactly when the noise is above the crossing
level.** Each side's expected error is its clean error plus the noise variance
times its amplification. If the right model amplifies more, the left one has
the smaller expected error exactly when the noise variance is above
`(left_clean - right_clean) / (right_amplification - left_amplification)`. -/
theorem left_model_is_better_exactly_when_the_noise_is_above_the_crossing_level
    {left_clean left_amplification right_clean right_amplification noise_variance : ℝ}
    (right_amplifies_more : left_amplification < right_amplification) :
    let left_error     := left_clean + noise_variance * left_amplification
    let right_error    := right_clean + noise_variance * right_amplification
    let crossing_level :=
      (left_clean - right_clean) / (right_amplification - left_amplification)
    left_error < right_error ↔ crossing_level < noise_variance := by
  unfold_named_pieces
  have extra_amplification_is_positive : 0 < right_amplification - left_amplification := by
    linarith
  rw [div_lt_iff₀ extra_amplification_is_positive]
  constructor <;> intro given <;> nlinarith

/-- **When the right model amplifies no more, noise never helps the left.** If
the right model has the smaller clean error and no larger amplification, it has
the smaller expected error at every noise level. -/
theorem with_no_more_amplification_on_the_right_the_noise_never_makes_the_left_better
    {left_clean left_amplification right_clean right_amplification noise_variance : ℝ}
    (right_is_cleaner : right_clean < left_clean)
    (right_amplifies_no_more : right_amplification ≤ left_amplification)
    (noise_variance_is_not_negative : 0 ≤ noise_variance) :
    let left_error  := left_clean + noise_variance * left_amplification
    let right_error := right_clean + noise_variance * right_amplification
    right_error < left_error := by
  unfold_named_pieces
  nlinarith [mul_le_mul_of_nonneg_left right_amplifies_no_more noise_variance_is_not_negative]

end Crossing

/-! ### Where the best model on the left is -/

section BestOnTheLeft

/-- **The best model balances clean gain against noise let in.** Models are
numbered by their feature count. If model `best_count` has the smallest expected
error among its two neighbours, then its last feature removed at least as much
clean error as the noise it let in, and the next feature would remove no more
than it lets in. -/
theorem best_model_on_the_left_balances_clean_gain_against_noise_let_in
    (clean_error amplification : ℕ → ℝ)
    (noise_variance : ℝ)
    (best_count : ℕ)
    (no_worse_than_one_fewer :
      clean_error (best_count + 1) + noise_variance * amplification (best_count + 1)
        ≤ clean_error best_count + noise_variance * amplification best_count)
    (no_worse_than_one_more :
      clean_error (best_count + 1) + noise_variance * amplification (best_count + 1)
        ≤ clean_error (best_count + 2) + noise_variance * amplification (best_count + 2)) :
    let last_clean_gain    := clean_error best_count - clean_error (best_count + 1)
    let last_noise_let_in  :=
      noise_variance * (amplification (best_count + 1) - amplification best_count)
    let next_clean_gain    := clean_error (best_count + 1) - clean_error (best_count + 2)
    let next_noise_let_in  :=
      noise_variance * (amplification (best_count + 2) - amplification (best_count + 1))
    last_noise_let_in ≤ last_clean_gain ∧ next_clean_gain ≤ next_noise_let_in := by
  unfold_named_pieces
  constructor <;> nlinarith

end BestOnTheLeft

/-! ### At the training inputs the amplification adds up to the feature count -/

section AtTheTrainingInputs

open Matrix

variable {Points Features : Type*} [Fintype Points] [Fintype Features]
  [DecidableEq Features]

/-- The matrix that turns the labels into the fitted labels of least squares.
Entry `(i, j)` is the influence of label `j` on the fit at training input `i`.
Python: `A @ np.linalg.inv(A.T @ A) @ A.T`. -/
noncomputable def GET_FITTED_LABEL_MATRIX (feature_matrix : Matrix Points Features ℝ) :
    Matrix Points Points ℝ :=
  feature_matrix * (feature_matrixᵀ * feature_matrix)⁻¹ * feature_matrixᵀ

/-- **One share per feature.** With independent features, the influences of the
labels on their own fitted values add up to the number of features. -/
theorem fitted_labels_of_least_squares_add_up_to_one_share_per_feature
    (feature_matrix : Matrix Points Features ℝ)
    (features_are_independent : IsUnit (feature_matrixᵀ * feature_matrix).det) :
    let fitted_label_matrix := GET_FITTED_LABEL_MATRIX feature_matrix
    fitted_label_matrix.trace = Fintype.card Features := by
  unfold_named_pieces
  unfold GET_FITTED_LABEL_MATRIX
  rw [Matrix.mul_assoc, Matrix.trace_mul_comm, Matrix.mul_assoc,
    Matrix.nonsing_inv_mul _ features_are_independent, Matrix.trace_one]

/-- The fitted-label matrix is its own transpose. -/
theorem fitted_label_matrix_is_symmetric
    (feature_matrix : Matrix Points Features ℝ) :
    (GET_FITTED_LABEL_MATRIX feature_matrix)ᵀ = GET_FITTED_LABEL_MATRIX feature_matrix := by
  unfold GET_FITTED_LABEL_MATRIX
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose,
    Matrix.transpose_nonsing_inv, Matrix.transpose_mul, Matrix.transpose_transpose,
    Matrix.mul_assoc]

/-- Fitting the fitted labels again changes nothing. -/
theorem fitting_twice_is_fitting_once
    (feature_matrix : Matrix Points Features ℝ)
    (features_are_independent : IsUnit (feature_matrixᵀ * feature_matrix).det) :
    GET_FITTED_LABEL_MATRIX feature_matrix * GET_FITTED_LABEL_MATRIX feature_matrix
      = GET_FITTED_LABEL_MATRIX feature_matrix := by
  unfold GET_FITTED_LABEL_MATRIX
  have middle_cancels :
      feature_matrixᵀ
          * (feature_matrix * ((feature_matrixᵀ * feature_matrix)⁻¹ * feature_matrixᵀ))
        = feature_matrixᵀ := by
    rw [← Matrix.mul_assoc, ← Matrix.mul_assoc,
      Matrix.mul_nonsing_inv _ features_are_independent, Matrix.one_mul]
  simp only [Matrix.mul_assoc]
  rw [middle_cancels]

/-- **At the training inputs the amplification adds up to the feature count.**
The amplification at training input `i` is the sum of the squared influences of
all the labels on the fit there. Added up over the training inputs it is
exactly the number of features, whatever the features are. -/
theorem squared_influences_at_the_training_inputs_add_up_to_the_feature_count
    (feature_matrix : Matrix Points Features ℝ)
    (features_are_independent : IsUnit (feature_matrixᵀ * feature_matrix).det) :
    let fitted_label_matrix := GET_FITTED_LABEL_MATRIX feature_matrix
    let amplification_at : Points → ℝ :=
      fun point => ∑ label, fitted_label_matrix point label ^ 2
    ∑ point, amplification_at point = Fintype.card Features := by
  unfold_named_pieces
  have squares_are_a_trace :
      ∑ point, ∑ label, GET_FITTED_LABEL_MATRIX feature_matrix point label ^ 2
        = (GET_FITTED_LABEL_MATRIX feature_matrix
            * (GET_FITTED_LABEL_MATRIX feature_matrix)ᵀ).trace := by
    simp [Matrix.trace, Matrix.mul_apply, pow_two]
  rw [squares_are_a_trace, fitted_label_matrix_is_symmetric,
    fitting_twice_is_fitting_once feature_matrix features_are_independent]
  exact fitted_labels_of_least_squares_add_up_to_one_share_per_feature feature_matrix
    features_are_independent

/-- **At the training inputs each feature lets in one share of the noise.**
The noise part of the expected error, averaged over the training inputs, is the
noise variance times the feature count over the point count. -/
theorem at_the_training_inputs_each_feature_lets_in_one_share_of_the_noise
    [Nonempty Points]
    (feature_matrix : Matrix Points Features ℝ)
    (features_are_independent : IsUnit (feature_matrixᵀ * feature_matrix).det)
    (noise_variance : ℝ) :
    let fitted_label_matrix := GET_FITTED_LABEL_MATRIX feature_matrix
    let point_count : ℝ := Fintype.card Points
    let feature_count : ℝ := Fintype.card Features
    let mean_noise_part :=
      (∑ point, noise_variance * ∑ label, fitted_label_matrix point label ^ 2) / point_count
    mean_noise_part = noise_variance * (feature_count / point_count) := by
  unfold_named_pieces
  rw [← Finset.mul_sum,
    squared_influences_at_the_training_inputs_add_up_to_the_feature_count feature_matrix
      features_are_independent]
  ring

end AtTheTrainingInputs

end SquigglyLine
