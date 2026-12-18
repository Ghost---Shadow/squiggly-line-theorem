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
* `GET_GAUSSIAN_FEATURES_RISK` and
  `next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left`:
  a stated model (independent Gaussian features, a classical formula taken as
  the definition), and the rule for one more feature in it.
* `with_energy_falling_as_one_over_the_square_the_best_model_is_half_way`: in
  that model, with no label noise and signal energy `C / (j (j + 1))` on
  feature `j`, one more feature helps exactly while `2 p + 3 < n`.
* `label_noise_never_moves_the_best_model_to_the_right`.
* `slowly_falling_tail_stops_the_best_model_early`,
  `quickly_falling_tail_keeps_the_next_feature_worth_adding`,
  `power_tail_with_exponent_at_most_one_falls_slowly`: how fast the unexplained
  part falls decides where the best model is (the egg carton, two inputs).
* `in_the_gaussian_model_noise_is_amplified_exactly_past_half_way`.
-/
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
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

/-! ### A stated model: independent Gaussian features

The features are independent standard Gaussian numbers, the label is a weighted
sum of all of them plus noise, and the model fits the first `feature_count` of
them by least squares on `point_count` points. The signal on the features left
out is the **unexplained** energy. A classical formula (recalled: the mean of an
inverse Wishart matrix; Belkin, Hsu and Xu 2019 use it for double descent)
gives the expected squared error at a fresh point, including that point's own
noise. It is taken here as the definition of the model's risk; the notebook
checks it by simulation. -/

section GaussianFeatures

/-- The expected test error of least squares in the Gaussian-features model,
for `feature_count + 1 < point_count`.
Python: `(unexplained + noise_variance) * (n - 1) / (n - p - 1)`. -/
noncomputable def GET_GAUSSIAN_FEATURES_RISK
    (unexplained noise_variance point_count feature_count : ℝ) : ℝ :=
  (unexplained + noise_variance) * (point_count - 1) / (point_count - feature_count - 1)

/-- **One more feature helps exactly when its energy is above the noise per
point left.** The next feature removes `next_energy` from the unexplained
signal. The risk falls exactly when that energy is more than everything the
model cannot explain now (unexplained signal plus label noise) divided by the
points left over, `point_count - feature_count - 1`. -/
theorem next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left
    {unexplained next_energy noise_variance point_count feature_count : ℝ}
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count) :
    let points_left := point_count - feature_count - 1
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) noise_variance point_count
        (feature_count + 1)
    risk_with_one_more < risk_now ↔ (unexplained + noise_variance) / points_left < next_energy := by
  unfold_named_pieces
  unfold GET_GAUSSIAN_FEATURES_RISK
  have points_left_is_positive : 0 < point_count - feature_count - 1 := by linarith
  have one_fewer_is_positive : 0 < point_count - (feature_count + 1) - 1 := by linarith
  have point_factor_is_positive : 0 < point_count - 1 := by linarith
  rw [div_lt_div_iff₀ one_fewer_is_positive points_left_is_positive,
    div_lt_iff₀ points_left_is_positive]
  constructor
  · intro risk_falls
    by_contra energy_is_too_small
    have energy_bound :
        next_energy * (point_count - feature_count - 1) ≤ unexplained + noise_variance := by
      linarith [not_lt.mp energy_is_too_small]
    nlinarith [mul_le_mul_of_nonneg_left energy_bound point_factor_is_positive.le]
  · intro energy_is_enough
    nlinarith [mul_lt_mul_of_pos_left energy_is_enough point_factor_is_positive]

/-- **With energy falling as one over the square, the best model is half way.**
No label noise, and the unexplained energy after `count` features is
`signal_scale / (count + 1)`, so feature `j` carries `signal_scale / (j (j + 1))`.
Then one more feature helps exactly while `2 * feature_count + 3 < point_count`:
the risk falls until the model has about half as many features as points, and
rises after. -/
theorem with_energy_falling_as_one_over_the_square_the_best_model_is_half_way
    {signal_scale point_count feature_count : ℝ}
    (signal_scale_is_positive : 0 < signal_scale)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count) :
    let unexplained_after : ℝ → ℝ := fun count => signal_scale / (count + 1)
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK (unexplained_after feature_count) 0 point_count feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK (unexplained_after (feature_count + 1)) 0 point_count
        (feature_count + 1)
    risk_with_one_more < risk_now ↔ 2 * feature_count + 3 < point_count := by
  unfold_named_pieces
  show GET_GAUSSIAN_FEATURES_RISK (signal_scale / (feature_count + 1 + 1)) 0 point_count
        (feature_count + 1)
      < GET_GAUSSIAN_FEATURES_RISK (signal_scale / (feature_count + 1)) 0 point_count
        feature_count ↔ _
  have count_plus_one_is_positive : 0 < feature_count + 1 := by linarith
  have count_plus_two_is_positive : 0 < feature_count + 1 + 1 := by linarith
  have points_left_is_positive : 0 < point_count - feature_count - 1 := by linarith
  have next_energy_is_the_difference :
      signal_scale / (feature_count + 1 + 1)
        = signal_scale / (feature_count + 1)
          - signal_scale / ((feature_count + 1) * (feature_count + 1 + 1)) := by
    field_simp
    ring
  have rule_for_one_more :
      GET_GAUSSIAN_FEATURES_RISK
          (signal_scale / (feature_count + 1)
            - signal_scale / ((feature_count + 1) * (feature_count + 1 + 1)))
          0 point_count (feature_count + 1)
        < GET_GAUSSIAN_FEATURES_RISK (signal_scale / (feature_count + 1)) 0 point_count
          feature_count
      ↔ (signal_scale / (feature_count + 1) + 0) / (point_count - feature_count - 1)
        < signal_scale / ((feature_count + 1) * (feature_count + 1 + 1)) :=
    next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left
      room_for_one_more more_than_one_point
  have energy_beats_noise_exactly_when_points_left_exceed_the_count :
      (signal_scale / (feature_count + 1) + 0) / (point_count - feature_count - 1)
          < signal_scale / ((feature_count + 1) * (feature_count + 1 + 1))
        ↔ feature_count + 1 + 1 < point_count - feature_count - 1 := by
    rw [add_zero, div_div,
      div_lt_div_iff₀ (mul_pos count_plus_one_is_positive points_left_is_positive)
        (mul_pos count_plus_one_is_positive count_plus_two_is_positive)]
    constructor
    · intro scaled
      by_contra too_few_points_left
      have products :=
        mul_le_mul_of_nonneg_left
          (mul_le_mul_of_nonneg_left (not_lt.mp too_few_points_left)
            count_plus_one_is_positive.le)
          signal_scale_is_positive.le
      linarith
    · intro enough_points_left
      exact mul_lt_mul_of_pos_left
        (mul_lt_mul_of_pos_left enough_points_left count_plus_one_is_positive)
        signal_scale_is_positive
  rw [next_energy_is_the_difference, rule_for_one_more,
    energy_beats_noise_exactly_when_points_left_exceed_the_count]
  constructor <;> intro given <;> linarith

/-- **Label noise never moves the best model to the right.** If one more
feature helps when the labels are noisy, it also helps when they are clean. -/
theorem label_noise_never_moves_the_best_model_to_the_right
    {unexplained next_energy noise_variance point_count feature_count : ℝ}
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count)
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (helps_with_noise :
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) noise_variance point_count
          (feature_count + 1)
        < GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count feature_count) :
    GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) 0 point_count (feature_count + 1)
      < GET_GAUSSIAN_FEATURES_RISK unexplained 0 point_count feature_count := by
  have points_left_is_positive : 0 < point_count - feature_count - 1 := by linarith
  have rule_with_noise :
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) noise_variance point_count
          (feature_count + 1)
        < GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count feature_count
      ↔ (unexplained + noise_variance) / (point_count - feature_count - 1) < next_energy :=
    next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left
      room_for_one_more more_than_one_point
  have rule_without_noise :
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) 0 point_count (feature_count + 1)
        < GET_GAUSSIAN_FEATURES_RISK unexplained 0 point_count feature_count
      ↔ (unexplained + 0) / (point_count - feature_count - 1) < next_energy :=
    next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left
      room_for_one_more more_than_one_point
  rw [rule_without_noise]
  have less_to_beat :
      (unexplained + 0) / (point_count - feature_count - 1)
        ≤ (unexplained + noise_variance) / (point_count - feature_count - 1) := by
    apply div_le_div_of_nonneg_right _ points_left_is_positive.le
    linarith
  exact lt_of_le_of_lt less_to_beat (rule_with_noise.mp helps_with_noise)

/-- **In the Gaussian model the noise is amplified exactly past half way.** The
risk is the total noise times `1 + amplification`, with amplification
`feature_count / (point_count - feature_count - 1)`. It is above 1 exactly when
the model has more than half as many features as points (less one). -/
theorem in_the_gaussian_model_noise_is_amplified_exactly_past_half_way
    {point_count feature_count : ℝ}
    (room_for_the_fit : 1 < point_count - feature_count) :
    let amplification := feature_count / (point_count - feature_count - 1)
    1 < amplification ↔ point_count - 1 < 2 * feature_count := by
  unfold_named_pieces
  have points_left_is_positive : 0 < point_count - feature_count - 1 := by linarith
  rw [lt_div_iff₀ points_left_is_positive]
  constructor <;> intro given <;> linarith

/-! ### How fast the unexplained part falls decides where the best model is

With one input, `p` wave features reach frequency about `p / 2`. With two
inputs (the egg carton) they reach only about the square root of `p`. So the
same target leaves a tail that falls more slowly in the feature count when
there are more inputs. The two theorems below say what the speed of the tail
does to the best model on the left. -/

/-- **A slowly falling tail stops the best model early.** `falling_power`
measures how fast the unexplained part falls over this step: the hypothesis
says it falls no faster than a tail `1 / (count + 1) ^ falling_power` would.
If `falling_power × (points left after the step) ≤ feature_count + 1`, one more
feature does not lower the risk. So the best model has at most about
`falling_power / (falling_power + 1)` of the points as features. -/
theorem slowly_falling_tail_stops_the_best_model_early
    {unexplained_now unexplained_with_one_more noise_variance : ℝ}
    {point_count feature_count falling_power : ℝ}
    (unexplained_with_one_more_is_not_negative : 0 ≤ unexplained_with_one_more)
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count)
    (tail_falls_slowly :
      unexplained_now
        ≤ unexplained_with_one_more * (1 + falling_power / (feature_count + 1)))
    (past_the_best_share :
      falling_power * (point_count - feature_count - 2) ≤ feature_count + 1) :
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK unexplained_now noise_variance point_count feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK unexplained_with_one_more noise_variance point_count
        (feature_count + 1)
    risk_now ≤ risk_with_one_more := by
  unfold_named_pieces
  unfold GET_GAUSSIAN_FEATURES_RISK
  have points_left_is_positive : 0 < point_count - feature_count - 1 := by linarith
  have one_fewer_is_positive : 0 < point_count - (feature_count + 1) - 1 := by linarith
  have point_factor_is_positive : 0 < point_count - 1 := sub_pos.mpr more_than_one_point
  have count_plus_one_is_positive : 0 < feature_count + 1 := by linarith
  -- The step lets the unexplained part fall by at most one share of the points left.
  have gain_is_at_most_one_share :
      unexplained_now * (point_count - feature_count - 2)
        ≤ unexplained_with_one_more * (point_count - feature_count - 1) := by
    have power_share_is_at_most_one :
        falling_power / (feature_count + 1) * (point_count - feature_count - 2) ≤ 1 := by
      rw [div_mul_eq_mul_div, div_le_one count_plus_one_is_positive]
      exact past_the_best_share
    have points_after_are_positive : 0 < point_count - feature_count - 2 := by linarith
    calc unexplained_now * (point_count - feature_count - 2)
        ≤ unexplained_with_one_more * (1 + falling_power / (feature_count + 1))
            * (point_count - feature_count - 2) :=
          mul_le_mul_of_nonneg_right tail_falls_slowly points_after_are_positive.le
      _ = unexplained_with_one_more
            * ((point_count - feature_count - 2)
              + falling_power / (feature_count + 1) * (point_count - feature_count - 2)) := by
          ring
      _ ≤ unexplained_with_one_more * ((point_count - feature_count - 2) + 1) :=
          mul_le_mul_of_nonneg_left (by linarith) unexplained_with_one_more_is_not_negative
      _ = unexplained_with_one_more * (point_count - feature_count - 1) := by ring
  rw [div_le_div_iff₀ points_left_is_positive one_fewer_is_positive]
  nlinarith [mul_le_mul_of_nonneg_left gain_is_at_most_one_share point_factor_is_positive.le,
    mul_nonneg noise_variance_is_not_negative point_factor_is_positive.le]

/-- **A quickly falling tail keeps the next feature worth adding.** No label
noise. If the unexplained part falls at least as fast over this step as a tail
`1 / (count + 1) ^ falling_power` would, and
`(falling_power + 1) × feature_count + 2 × falling_power + 1 < falling_power × point_count`,
one more feature lowers the risk. So the best model has at least about
`falling_power / (falling_power + 1)` of the points as features. -/
theorem quickly_falling_tail_keeps_the_next_feature_worth_adding
    {unexplained_now unexplained_with_one_more : ℝ}
    {point_count feature_count falling_power : ℝ}
    (unexplained_with_one_more_is_positive : 0 < unexplained_with_one_more)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (room_for_one_more : 2 < point_count - feature_count)
    (more_than_one_point : 1 < point_count)
    (tail_falls_quickly :
      unexplained_with_one_more * (1 + falling_power / (feature_count + 1))
        ≤ unexplained_now)
    (before_the_best_share :
      (falling_power + 1) * feature_count + 2 * falling_power + 1
        < falling_power * point_count) :
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK unexplained_now 0 point_count feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK unexplained_with_one_more 0 point_count (feature_count + 1)
    risk_with_one_more < risk_now := by
  unfold_named_pieces
  unfold GET_GAUSSIAN_FEATURES_RISK
  have points_left_is_positive : 0 < point_count - feature_count - 1 := by linarith
  have one_fewer_is_positive : 0 < point_count - (feature_count + 1) - 1 := by linarith
  have point_factor_is_positive : 0 < point_count - 1 := sub_pos.mpr more_than_one_point
  have count_plus_one_is_positive : 0 < feature_count + 1 := by linarith
  have points_after_are_positive : 0 < point_count - feature_count - 2 := by linarith
  -- The step lets the unexplained part fall by more than one share of the points left.
  have gain_is_more_than_one_share :
      unexplained_with_one_more * (point_count - feature_count - 1)
        < unexplained_now * (point_count - feature_count - 2) := by
    have power_share_is_more_than_one :
        1 < falling_power / (feature_count + 1) * (point_count - feature_count - 2) := by
      rw [div_mul_eq_mul_div, one_lt_div count_plus_one_is_positive]
      linarith
    calc unexplained_with_one_more * (point_count - feature_count - 1)
        = unexplained_with_one_more * ((point_count - feature_count - 2) + 1) := by ring
      _ < unexplained_with_one_more
            * ((point_count - feature_count - 2)
              + falling_power / (feature_count + 1) * (point_count - feature_count - 2)) :=
          mul_lt_mul_of_pos_left (by linarith) unexplained_with_one_more_is_positive
      _ = unexplained_with_one_more * (1 + falling_power / (feature_count + 1))
            * (point_count - feature_count - 2) := by ring
      _ ≤ unexplained_now * (point_count - feature_count - 2) :=
          mul_le_mul_of_nonneg_right tail_falls_quickly points_after_are_positive.le
  rw [add_zero, add_zero, div_lt_div_iff₀ one_fewer_is_positive points_left_is_positive]
  nlinarith [mul_lt_mul_of_pos_left gain_is_more_than_one_share point_factor_is_positive]

/-- **A power tail with exponent at most one falls slowly.** The tail
`signal_scale / (count + 1) ^ falling_power`, with `falling_power` between 0
and 1, meets the hypothesis of
`slowly_falling_tail_stops_the_best_model_early` at every count. -/
theorem power_tail_with_exponent_at_most_one_falls_slowly
    {signal_scale feature_count falling_power : ℝ}
    (signal_scale_is_not_negative : 0 ≤ signal_scale)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (falling_power_is_not_negative : 0 ≤ falling_power)
    (falling_power_is_at_most_one : falling_power ≤ 1) :
    let unexplained_after : ℝ → ℝ := fun count => signal_scale / (count + 1) ^ falling_power
    unexplained_after feature_count
      ≤ unexplained_after (feature_count + 1) * (1 + falling_power / (feature_count + 1)) := by
  unfold_named_pieces
  show signal_scale / (feature_count + 1) ^ falling_power
    ≤ signal_scale / (feature_count + 1 + 1) ^ falling_power
      * (1 + falling_power / (feature_count + 1))
  have count_plus_one_is_positive : 0 < feature_count + 1 := by linarith
  have ratio_is_bounded :
      (1 + 1 / (feature_count + 1)) ^ falling_power
        ≤ 1 + falling_power * (1 / (feature_count + 1)) :=
    rpow_one_add_le_one_add_mul_self
      (by have := one_div_pos.mpr count_plus_one_is_positive; linarith)
      falling_power_is_not_negative falling_power_is_at_most_one
  have next_count_splits :
      (feature_count + 1 + 1) ^ falling_power
        = (feature_count + 1) ^ falling_power
          * (1 + 1 / (feature_count + 1)) ^ falling_power := by
    rw [← Real.mul_rpow count_plus_one_is_positive.le
      (by have := one_div_pos.mpr count_plus_one_is_positive; linarith)]
    congr 1
    field_simp
  have power_now_is_positive : 0 < (feature_count + 1) ^ falling_power :=
    Real.rpow_pos_of_pos count_plus_one_is_positive _
  have power_next_is_positive : 0 < (feature_count + 1 + 1) ^ falling_power :=
    Real.rpow_pos_of_pos (by linarith) _
  rw [div_mul_eq_mul_div, div_le_div_iff₀ power_now_is_positive power_next_is_positive,
    next_count_splits]
  have next_power_is_at_most :
      (feature_count + 1) ^ falling_power * (1 + 1 / (feature_count + 1)) ^ falling_power
        ≤ (feature_count + 1) ^ falling_power * (1 + falling_power / (feature_count + 1)) := by
    apply mul_le_mul_of_nonneg_left _ power_now_is_positive.le
    calc (1 + 1 / (feature_count + 1)) ^ falling_power
        ≤ 1 + falling_power * (1 / (feature_count + 1)) := ratio_is_bounded
      _ = 1 + falling_power / (feature_count + 1) := by ring
  nlinarith [mul_le_mul_of_nonneg_left next_power_is_at_most signal_scale_is_not_negative]

end GaussianFeatures

end SquigglyLine
