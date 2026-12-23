/-
The two sides of the double descent peak: when is the model on the left the
better one, and where on the left is the best model?

Every statement here rests on the split of `DoubleDescentNoise.lean`: the
expected test error is a clean part plus the noise variance times an
amplification.

The plain English of every proof here is in
`book/connection-to-double-descent/double-descent-sides/README.md`.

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
* `GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK` and the theorems after it: the
  right side of the peak in the same model. A target that fits in half the points is
  best learned on the left; with equally weak features the right side wins
  exactly when the signal per feature is above the noise per spare feature.
-/
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.Trace
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

/-! ### Left against right: two straight lines in the noise variance -/

section Crossing

/-- **The left model is better exactly when the noise is above the crossing
level.** Each side's expected error is its clean error plus the noise variance
times its amplification. If the right model amplifies more, the left one has
the smaller expected error exactly when the noise variance is above
`(left_clean - right_clean) / (right_amplification - left_amplification)`. -/
theorem left_model_is_better_exactly_when_the_noise_is_above_the_crossing_level
    {left_clean left_amplification right_clean right_amplification
        noise_variance : ℝ}
    (right_amplifies_more : left_amplification < right_amplification) :
    let left_error     := left_clean + noise_variance * left_amplification
    let right_error    := right_clean + noise_variance * right_amplification
    let crossing_level :=
      (left_clean - right_clean) / (right_amplification - left_amplification)
    left_error < right_error ↔ crossing_level < noise_variance := by
  unfold_named_pieces
  have extra_amplification_is_positive :
      0 < right_amplification - left_amplification := by
    linarith
  -- Idea: clearing the denominator, both sides are one straight line in
  -- `noise_variance`, and they meet at the crossing level.
  rw [div_lt_iff₀ extra_amplification_is_positive]
  constructor <;> intro given <;> nlinarith

/-- **When the right model amplifies no more, noise never helps the left.** If
the right model has the smaller clean error and no larger amplification, it has
the smaller expected error at every noise level. -/
theorem with_no_more_amplification_on_the_right_the_noise_never_makes_the_left_better
    {left_clean left_amplification right_clean right_amplification
        noise_variance : ℝ}
    (right_is_cleaner : right_clean < left_clean)
    (right_amplifies_no_more : right_amplification ≤ left_amplification)
    (noise_variance_is_not_negative : 0 ≤ noise_variance) :
    let left_error  := left_clean + noise_variance * left_amplification
    let right_error := right_clean + noise_variance * right_amplification
    right_error < left_error := by
  unfold_named_pieces
  -- The right model is cleaner, and noise adds no more to it than to the left.
  nlinarith [mul_le_mul_of_nonneg_left right_amplifies_no_more
    noise_variance_is_not_negative]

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
      clean_error (best_count + 1) + noise_variance * amplification
          (best_count + 1)
        ≤ clean_error best_count + noise_variance * amplification best_count)
    (no_worse_than_one_more :
      clean_error (best_count + 1) + noise_variance * amplification
          (best_count + 1)
        ≤ clean_error (best_count + 2) + noise_variance * amplification
            (best_count + 2)) :
    let last_clean_gain    :=
        clean_error best_count - clean_error (best_count + 1)
    let last_noise_let_in  :=
      noise_variance * (amplification (best_count + 1) - amplification best_count)
    let next_clean_gain    := clean_error (best_count + 1) - clean_error (best_count + 2)
    let next_noise_let_in  :=
      noise_variance * (amplification (best_count + 2) - amplification (best_count + 1))
    last_noise_let_in ≤ last_clean_gain ∧ next_clean_gain ≤ next_noise_let_in := by
  unfold_named_pieces
  -- Each claim is one of the two neighbour comparisons, rearranged.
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
noncomputable def GET_FITTED_LABEL_MATRIX (feature_matrix :
    Matrix Points Features ℝ) :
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
  -- Idea: a trace can be rotated, so `tr (A (AᵀA)⁻¹ Aᵀ)` is
  -- `tr ((AᵀA)⁻¹ AᵀA)`, the trace of the identity (the feature count).
  rw [Matrix.mul_assoc, Matrix.trace_mul_comm, Matrix.mul_assoc,
    Matrix.nonsing_inv_mul _ features_are_independent, Matrix.trace_one]

/-- The fitted-label matrix is its own transpose. -/
theorem fitted_label_matrix_is_symmetric
    (feature_matrix : Matrix Points Features ℝ) :
    (GET_FITTED_LABEL_MATRIX feature_matrix)ᵀ
        = GET_FITTED_LABEL_MATRIX feature_matrix := by
  unfold GET_FITTED_LABEL_MATRIX
  -- Idea: transposing reverses the product, and `AᵀA` is its own transpose.
  rw [Matrix.transpose_mul, Matrix.transpose_mul, Matrix.transpose_transpose,
    Matrix.transpose_nonsing_inv, Matrix.transpose_mul,
    Matrix.transpose_transpose, Matrix.mul_assoc]

/-- Fitting the fitted labels again changes nothing. -/
theorem fitting_twice_is_fitting_once
    (feature_matrix : Matrix Points Features ℝ)
    (features_are_independent : IsUnit (feature_matrixᵀ * feature_matrix).det) :
    GET_FITTED_LABEL_MATRIX feature_matrix
        * GET_FITTED_LABEL_MATRIX feature_matrix
      = GET_FITTED_LABEL_MATRIX feature_matrix := by
  unfold GET_FITTED_LABEL_MATRIX
  -- Idea: the middle `AᵀA (AᵀA)⁻¹` is the identity, so fitting twice is
  -- fitting once.
  have middle_cancels :
      feature_matrixᵀ
          * (feature_matrix
              * ((feature_matrixᵀ * feature_matrix)⁻¹ * feature_matrixᵀ))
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
  -- Idea: the sum of the squared entries is the trace of the matrix times its
  -- transpose. The matrix is symmetric and fits twice as once, so that is the
  -- trace of the matrix itself.
  have squares_are_a_trace :
      ∑ point, ∑ label,
          GET_FITTED_LABEL_MATRIX feature_matrix point label ^ 2
        = (GET_FITTED_LABEL_MATRIX feature_matrix
            * (GET_FITTED_LABEL_MATRIX feature_matrix)ᵀ).trace := by
    simp [Matrix.trace, Matrix.mul_apply, pow_two]
  rw [squares_are_a_trace, fitted_label_matrix_is_symmetric,
    fitting_twice_is_fitting_once feature_matrix features_are_independent]
  exact fitted_labels_of_least_squares_add_up_to_one_share_per_feature
    feature_matrix features_are_independent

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
  -- The noise variance factors out; what is left adds up to the feature count.
  rw [← Finset.mul_sum,
    squared_influences_at_the_training_inputs_add_up_to_the_feature_count
      feature_matrix features_are_independent]
  ring

end AtTheTrainingInputs

/-! ### A stated model: independent Gaussian features

The features are independent standard Gaussian numbers, the label is a weighted
sum of all of them plus noise, and the model fits the first `feature_count` of
them by least squares on `point_count` points. The signal on the features left
out is the **unexplained** energy. A classical formula (recollected: the mean of an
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
  have points_left_is_positive :
      0 < point_count - feature_count - 1 := by linarith
  have one_fewer_is_positive :
      0 < point_count - (feature_count + 1) - 1 := by linarith
  have point_factor_is_positive : 0 < point_count - 1 := by linarith
  -- Idea: cross-multiplying, the risk falls exactly when the energy of the
  -- next feature beats everything unexplained, spread over the points left.
  rw [div_lt_div_iff₀ one_fewer_is_positive points_left_is_positive,
    div_lt_iff₀ points_left_is_positive]
  constructor
  · intro risk_falls
    by_contra energy_is_too_small
    have energy_bound :
        next_energy * (point_count - feature_count - 1)
          ≤ unexplained + noise_variance := by
      linarith [not_lt.mp energy_is_too_small]
    nlinarith [mul_le_mul_of_nonneg_left energy_bound
      point_factor_is_positive.le]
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
  -- Idea: feature `j` carries `signal_scale / (j (j + 1))`, so the general rule
  -- reduces to comparing `feature_count + 2` with the points left.
  show GET_GAUSSIAN_FEATURES_RISK (signal_scale / (feature_count + 1 + 1)) 0
        point_count (feature_count + 1)
      < GET_GAUSSIAN_FEATURES_RISK (signal_scale / (feature_count + 1)) 0
        point_count feature_count ↔ _
  have count_plus_one_is_positive : 0 < feature_count + 1 := by linarith
  have count_plus_two_is_positive : 0 < feature_count + 1 + 1 := by linarith
  have points_left_is_positive :
      0 < point_count - feature_count - 1 := by linarith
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
        < GET_GAUSSIAN_FEATURES_RISK (signal_scale / (feature_count + 1)) 0
          point_count feature_count
      ↔ (signal_scale / (feature_count + 1) + 0)
          / (point_count - feature_count - 1)
        < signal_scale / ((feature_count + 1) * (feature_count + 1 + 1)) :=
    next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left
      room_for_one_more more_than_one_point
  have energy_beats_noise_exactly_when_points_left_exceed_the_count :
      (signal_scale / (feature_count + 1) + 0)
          / (point_count - feature_count - 1)
          < signal_scale / ((feature_count + 1) * (feature_count + 1 + 1))
        ↔ feature_count + 1 + 1 < point_count - feature_count - 1 := by
    rw [add_zero, div_div,
      div_lt_div_iff₀
        (mul_pos count_plus_one_is_positive points_left_is_positive)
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
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) noise_variance
          point_count
          (feature_count + 1)
        < GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count
            feature_count) :
    GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) 0 point_count
        (feature_count + 1)
      < GET_GAUSSIAN_FEATURES_RISK unexplained 0 point_count feature_count := by
  have points_left_is_positive :
      0 < point_count - feature_count - 1 := by linarith
  have rule_with_noise :
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) noise_variance
          point_count (feature_count + 1)
        < GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count
          feature_count
      ↔ (unexplained + noise_variance) / (point_count - feature_count - 1)
        < next_energy :=
    next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left
      room_for_one_more more_than_one_point
  have rule_without_noise :
      GET_GAUSSIAN_FEATURES_RISK (unexplained - next_energy) 0 point_count
          (feature_count + 1)
        < GET_GAUSSIAN_FEATURES_RISK unexplained 0 point_count feature_count
      ↔ (unexplained + 0) / (point_count - feature_count - 1)
        < next_energy :=
    next_feature_helps_exactly_when_its_energy_is_above_the_noise_per_point_left
      room_for_one_more more_than_one_point
  -- Idea: noise only raises the bar the next feature must clear.
  rw [rule_without_noise]
  have less_to_beat :
      (unexplained + 0) / (point_count - feature_count - 1)
        ≤ (unexplained + noise_variance)
          / (point_count - feature_count - 1) := by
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
  have points_left_is_positive :
      0 < point_count - feature_count - 1 := by linarith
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
  have points_left_is_positive :
      0 < point_count - feature_count - 1 := by linarith
  have one_fewer_is_positive :
      0 < point_count - (feature_count + 1) - 1 := by linarith
  have point_factor_is_positive : 0 < point_count - 1 :=
    sub_pos.mpr more_than_one_point
  have count_plus_one_is_positive : 0 < feature_count + 1 := by linarith
  -- The step lets the unexplained part fall by at most one share of the points
  -- left.
  have gain_is_at_most_one_share :
      unexplained_now * (point_count - feature_count - 2)
        ≤ unexplained_with_one_more * (point_count - feature_count - 1) := by
    have power_share_is_at_most_one :
        falling_power / (feature_count + 1)
            * (point_count - feature_count - 2) ≤ 1 := by
      rw [div_mul_eq_mul_div, div_le_one count_plus_one_is_positive]
      exact past_the_best_share
    have points_after_are_positive :
        0 < point_count - feature_count - 2 := by linarith
    calc unexplained_now * (point_count - feature_count - 2)
        ≤ unexplained_with_one_more
            * (1 + falling_power / (feature_count + 1))
            * (point_count - feature_count - 2) :=
          mul_le_mul_of_nonneg_right tail_falls_slowly
            points_after_are_positive.le
      _ = unexplained_with_one_more
            * ((point_count - feature_count - 2)
              + falling_power / (feature_count + 1)
                * (point_count - feature_count - 2)) := by
          ring
      _ ≤ unexplained_with_one_more
            * ((point_count - feature_count - 2) + 1) :=
          mul_le_mul_of_nonneg_left (by linarith)
            unexplained_with_one_more_is_not_negative
      _ = unexplained_with_one_more
            * (point_count - feature_count - 1) := by ring
  rw [div_le_div_iff₀ points_left_is_positive one_fewer_is_positive]
  -- Idea: with the gain at most one share, the risk can only go up.
  nlinarith [mul_le_mul_of_nonneg_left gain_is_at_most_one_share
      point_factor_is_positive.le,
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
  have points_left_is_positive :
      0 < point_count - feature_count - 1 := by linarith
  have one_fewer_is_positive :
      0 < point_count - (feature_count + 1) - 1 := by linarith
  have point_factor_is_positive : 0 < point_count - 1 :=
    sub_pos.mpr more_than_one_point
  have count_plus_one_is_positive : 0 < feature_count + 1 := by linarith
  have points_after_are_positive :
      0 < point_count - feature_count - 2 := by linarith
  -- The step lets the unexplained part fall by more than one share of the
  -- points left.
  have gain_is_more_than_one_share :
      unexplained_with_one_more * (point_count - feature_count - 1)
        < unexplained_now * (point_count - feature_count - 2) := by
    have power_share_is_more_than_one :
        1 < falling_power / (feature_count + 1)
            * (point_count - feature_count - 2) := by
      rw [div_mul_eq_mul_div, one_lt_div count_plus_one_is_positive]
      linarith
    calc unexplained_with_one_more * (point_count - feature_count - 1)
        = unexplained_with_one_more
            * ((point_count - feature_count - 2) + 1) := by ring
      _ < unexplained_with_one_more
            * ((point_count - feature_count - 2)
              + falling_power / (feature_count + 1)
                * (point_count - feature_count - 2)) :=
          mul_lt_mul_of_pos_left (by linarith)
            unexplained_with_one_more_is_positive
      _ = unexplained_with_one_more * (1 + falling_power / (feature_count + 1))
            * (point_count - feature_count - 2) := by ring
      _ ≤ unexplained_now * (point_count - feature_count - 2) :=
          mul_le_mul_of_nonneg_right tail_falls_quickly
            points_after_are_positive.le
  -- Idea: with the gain above one share, the risk falls.
  rw [add_zero, add_zero,
    div_lt_div_iff₀ one_fewer_is_positive points_left_is_positive]
  nlinarith [mul_lt_mul_of_pos_left gain_is_more_than_one_share
    point_factor_is_positive]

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
    let unexplained_after : ℝ → ℝ :=
        fun count => signal_scale / (count + 1) ^ falling_power
    unexplained_after feature_count
      ≤ unexplained_after (feature_count + 1)
          * (1 + falling_power / (feature_count + 1)) := by
  unfold_named_pieces
  show signal_scale / (feature_count + 1) ^ falling_power
    ≤ signal_scale / (feature_count + 1 + 1) ^ falling_power
      * (1 + falling_power / (feature_count + 1))
  have count_plus_one_is_positive : 0 < feature_count + 1 := by linarith
  have one_over_count_is_positive : 0 < 1 / (feature_count + 1) :=
    one_div_pos.mpr count_plus_one_is_positive
  -- Idea: Bernoulli's inequality for a power between 0 and 1,
  -- `(1 + x) ^ p ≤ 1 + p x`, bounds how fast the tail can fall.
  have ratio_is_bounded :
      (1 + 1 / (feature_count + 1)) ^ falling_power
        ≤ 1 + falling_power * (1 / (feature_count + 1)) :=
    rpow_one_add_le_one_add_mul_self
      (by linarith)
      falling_power_is_not_negative falling_power_is_at_most_one
  have next_count_splits :
      (feature_count + 1 + 1) ^ falling_power
        = (feature_count + 1) ^ falling_power
          * (1 + 1 / (feature_count + 1)) ^ falling_power := by
    rw [← Real.mul_rpow count_plus_one_is_positive.le (by linarith)]
    congr 1
    field_simp
  have power_now_is_positive : 0 < (feature_count + 1) ^ falling_power :=
    Real.rpow_pos_of_pos count_plus_one_is_positive _
  have power_next_is_positive : 0 < (feature_count + 1 + 1) ^ falling_power :=
    Real.rpow_pos_of_pos (by linarith) _
  rw [div_mul_eq_mul_div,
    div_le_div_iff₀ power_now_is_positive power_next_is_positive,
    next_count_splits]
  have next_power_is_at_most :
      (feature_count + 1) ^ falling_power
          * (1 + 1 / (feature_count + 1)) ^ falling_power
        ≤ (feature_count + 1) ^ falling_power
          * (1 + falling_power / (feature_count + 1)) := by
    apply mul_le_mul_of_nonneg_left _ power_now_is_positive.le
    calc (1 + 1 / (feature_count + 1)) ^ falling_power
        ≤ 1 + falling_power * (1 / (feature_count + 1)) := ratio_is_bounded
      _ = 1 + falling_power / (feature_count + 1) := by ring
  nlinarith [mul_le_mul_of_nonneg_left next_power_is_at_most
    signal_scale_is_not_negative]

/-! ### The right side of the peak in the same model

Past the peak there are more features than points, and the fit is the one of
smallest weights among those that pass through every label. In the
Gaussian-features model its expected test error has a classical formula too
(Belkin, Hsu and Xu 2020, Theorem 1). It is taken here as a definition, like the
formula for the left side. -/

/-- The expected test error of the smallest-weights fit in the Gaussian-features
model, for `point_count + 1 < feature_count`. `explained` is the signal energy
on the features in the model, `unexplained` the energy on the features left out.
Python: `explained * (1 - n / p) + (unexplained + noise_variance) * (p - 1) / (p - n - 1)`. -/
noncomputable def GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
    (explained unexplained noise_variance point_count feature_count : ℝ) : ℝ :=
  explained * (1 - point_count / feature_count)
    + (unexplained + noise_variance) * (feature_count - 1) / (feature_count - point_count - 1)

/-- **Past the peak: predicting zero, minus the signal recovered, plus what is
let in.** The model recovers the share `point_count / feature_count` of the
signal on its features, and lets in the share
`point_count / (feature_count - point_count - 1)` of everything it cannot
explain (signal left out, and label noise). -/
theorem past_the_peak_the_risk_is_predicting_zero_minus_signal_recovered_plus_noise_let_in
    {explained unexplained noise_variance point_count feature_count : ℝ}
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < feature_count) :
    let risk_of_predicting_zero := explained + unexplained + noise_variance
    let signal_recovered := explained * (point_count / feature_count)
    let noise_let_in :=
      (unexplained + noise_variance) * (point_count / (feature_count - point_count - 1))
    GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained noise_variance point_count
        feature_count
      = risk_of_predicting_zero - signal_recovered + noise_let_in := by
  unfold_named_pieces
  unfold GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
  have feature_count_is_not_zero : feature_count ≠ 0 := by linarith
  have spare_features_are_not_zero :
      feature_count - point_count - 1 ≠ 0 := by linarith
  field_simp
  ring

/-- **Past the peak, one more feature with no signal helps exactly when it
damps more than it loses.** The extra feature carries no signal, so `explained`
and `unexplained` stay. It spreads the fit over more features, which loses a
little more of the signal and lets a little less of the rest in. -/
theorem past_the_peak_one_more_empty_feature_helps_exactly_when_it_damps_more_than_it_loses
    {explained unexplained noise_variance point_count feature_count : ℝ}
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < feature_count) :
    let risk_now :=
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained noise_variance point_count
        feature_count
    let risk_with_one_more :=
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained noise_variance point_count
        (feature_count + 1)
    let signal_lost := explained / (feature_count * (feature_count + 1))
    let noise_damped :=
      (unexplained + noise_variance)
        / ((feature_count - point_count - 1) * (feature_count - point_count))
    risk_with_one_more < risk_now ↔ signal_lost < noise_damped := by
  unfold_named_pieces
  unfold GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
  have feature_count_is_not_zero : feature_count ≠ 0 := by linarith
  have next_count_is_not_zero : feature_count + 1 ≠ 0 := by linarith
  have spare_features_are_not_zero :
      feature_count - point_count - 1 ≠ 0 := by linarith
  have next_spare_features_are_not_zero :
      feature_count - point_count ≠ 0 := by linarith
  have next_spare_features_again :
      feature_count + 1 - point_count - 1 ≠ 0 := by
    have same :
        feature_count + 1 - point_count - 1 = feature_count - point_count := by
      ring
    rw [same]
    exact next_spare_features_are_not_zero
  -- Idea: the fall in risk from one more feature is `point_count` times what
  -- the damped noise gains less what the lost signal costs.
  have the_fall :
      explained * (1 - point_count / feature_count)
          + (unexplained + noise_variance) * (feature_count - 1)
            / (feature_count - point_count - 1)
        - (explained * (1 - point_count / (feature_count + 1))
          + (unexplained + noise_variance) * (feature_count + 1 - 1)
            / (feature_count + 1 - point_count - 1))
        = point_count
          * ((unexplained + noise_variance)
              / ((feature_count - point_count - 1)
                * (feature_count - point_count))
            - explained / (feature_count * (feature_count + 1))) := by
    have same :
        feature_count + 1 - point_count - 1 = feature_count - point_count := by
      ring
    rw [same]
    field_simp
    ring
  constructor
  · intro risk_falls
    have fall_is_positive :
        0 < point_count
          * ((unexplained + noise_variance)
              / ((feature_count - point_count - 1)
                * (feature_count - point_count))
            - explained / (feature_count * (feature_count + 1))) := by
      rw [← the_fall]
      linarith
    have gap_is_positive :=
      (mul_pos_iff_of_pos_left point_count_is_positive).mp fall_is_positive
    linarith
  · intro damps_more
    have fall_is_positive :
        0 < point_count
          * ((unexplained + noise_variance)
              / ((feature_count - point_count - 1)
                * (feature_count - point_count))
            - explained / (feature_count * (feature_count + 1))) :=
      mul_pos point_count_is_positive (by linarith)
    rw [← the_fall] at fall_is_positive
    linarith

/-- Twice the geometric mean of two numbers that are not negative is at most
their sum. -/
theorem twice_the_geometric_mean_is_at_most_the_sum
    {first second : ℝ} (first_is_not_negative : 0 ≤ first)
    (second_is_not_negative : 0 ≤ second) :
    2 * Real.sqrt (first * second) ≤ first + second := by
  -- Idea: `(√first - √second) ^ 2` is not negative.
  rw [Real.sqrt_mul first_is_not_negative]
  nlinarith [sq_nonneg (Real.sqrt first - Real.sqrt second),
    Real.mul_self_sqrt first_is_not_negative,
    Real.mul_self_sqrt second_is_not_negative]

/-- Past the peak the risk is above the kept share of the signal plus the rest
divided by the kept share. The kept share is `1 - point_count / feature_count`. -/
theorem past_the_peak_the_risk_is_above_kept_signal_plus_the_rest_over_the_kept_share
    {explained unexplained noise_variance point_count feature_count : ℝ}
    (the_rest_is_positive : 0 < unexplained + noise_variance)
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < feature_count) :
    explained * (1 - point_count / feature_count)
        + (unexplained + noise_variance) * (feature_count /
            (feature_count - point_count))
      < GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained
          noise_variance
          point_count feature_count := by
  unfold GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
  have spare_features_are_positive :
      0 < feature_count - point_count - 1 := by linarith
  have features_beyond_points_are_positive :
      0 < feature_count - point_count := by linarith
  -- Idea: taking one off the top and the bottom makes the ratio larger.
  have amplification_is_larger :
      feature_count / (feature_count - point_count)
        < (feature_count - 1) / (feature_count - point_count - 1) := by
    rw [div_lt_div_iff₀ features_beyond_points_are_positive
      spare_features_are_positive]
    nlinarith
  have scaled :=
    mul_lt_mul_of_pos_left amplification_is_larger the_rest_is_positive
  rw [mul_div_assoc]
  linarith

/-- **Past the peak the risk is above twice the geometric mean of the signal in
the model and the rest.** However many features are added. Predicting zero costs
their sum. -/
theorem past_the_peak_the_risk_is_above_twice_the_geometric_mean_of_signal_and_the_rest
    {explained unexplained noise_variance point_count feature_count : ℝ}
    (explained_is_not_negative : 0 ≤ explained)
    (the_rest_is_positive : 0 < unexplained + noise_variance)
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < feature_count) :
    2 * Real.sqrt (explained * (unexplained + noise_variance))
      < GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained
          noise_variance
          point_count feature_count := by
  have feature_count_is_positive : 0 < feature_count := by linarith
  have features_beyond_points_are_positive :
      0 < feature_count - point_count := by linarith
  have kept_share_is_positive : 0 < 1 - point_count / feature_count := by
    rw [sub_pos, div_lt_one feature_count_is_positive]
    linarith
  have the_two_factors_cancel :
      explained * (1 - point_count / feature_count)
          * ((unexplained + noise_variance)
              * (feature_count / (feature_count - point_count)))
        = explained * (unexplained + noise_variance) := by
    have feature_count_is_not_zero : feature_count ≠ 0 :=
      feature_count_is_positive.ne'
    have beyond_is_not_zero : feature_count - point_count ≠ 0 :=
      features_beyond_points_are_positive.ne'
    field_simp
  -- Idea: scale the two terms so that their product is `explained × the rest`,
  -- then use that twice the geometric mean is at most the sum.
  calc 2 * Real.sqrt (explained * (unexplained + noise_variance))
      = 2 * Real.sqrt (explained * (1 - point_count / feature_count)
          * ((unexplained + noise_variance)
            * (feature_count / (feature_count - point_count)))) := by
        rw [the_two_factors_cancel]
    _ ≤ explained * (1 - point_count / feature_count)
          + (unexplained + noise_variance)
            * (feature_count / (feature_count - point_count)) :=
        twice_the_geometric_mean_is_at_most_the_sum
          (mul_nonneg explained_is_not_negative kept_share_is_positive.le)
          (mul_nonneg the_rest_is_positive.le
            (div_nonneg feature_count_is_positive.le
              features_beyond_points_are_positive.le))
    _ < _ :=
        past_the_peak_the_risk_is_above_kept_signal_plus_the_rest_over_the_kept_share
          the_rest_is_positive point_count_is_positive past_the_peak

/-- **A target that fits in half the points is best learned on the left when
the signal is above the noise.** The left model has `left_feature_count`
features, at most half the points, and they carry all the signal. Then it beats
every model on the right of the peak, whatever number of features that model
has and whatever part of the signal its features carry. -/
theorem target_that_fits_in_half_the_points_is_best_learned_on_the_left_when_signal_is_above_noise
    {signal explained unexplained noise_variance : ℝ}
    {point_count left_feature_count right_feature_count : ℝ}
    (explained_is_not_negative : 0 ≤ explained)
    (unexplained_is_not_negative : 0 ≤ unexplained)
    (the_two_parts_are_the_signal : explained + unexplained = signal)
    (noise_variance_is_positive : 0 < noise_variance)
    (signal_is_above_noise : noise_variance < signal)
    (at_most_half_the_points : 2 * left_feature_count + 1 ≤ point_count)
    (more_than_one_point : 1 < point_count)
    (past_the_peak : point_count + 1 < right_feature_count) :
    let left_risk :=
      GET_GAUSSIAN_FEATURES_RISK 0 noise_variance point_count left_feature_count
    let right_risk :=
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK explained unexplained noise_variance point_count
        right_feature_count
    left_risk < right_risk := by
  unfold_named_pieces
  have point_count_is_positive : 0 < point_count := by linarith
  have the_rest_is_positive : 0 < unexplained + noise_variance := by linarith
  have feature_count_is_positive : 0 < right_feature_count := by linarith
  have features_beyond_points_are_positive :
      0 < right_feature_count - point_count := by
    linarith
  -- The left model costs at most twice the noise.
  have left_is_at_most_twice_the_noise :
      GET_GAUSSIAN_FEATURES_RISK 0 noise_variance point_count left_feature_count
        ≤ 2 * noise_variance := by
    unfold GET_GAUSSIAN_FEATURES_RISK
    have points_left_are_positive :
        0 < point_count - left_feature_count - 1 := by linarith
    rw [div_le_iff₀ points_left_are_positive]
    nlinarith
  -- The right model costs more than twice the noise.
  have kept_share_is_positive : 0 < 1 - point_count / right_feature_count := by
    rw [sub_pos, div_lt_one feature_count_is_positive]
    linarith
  have kept_share_is_at_most_one :
      1 - point_count / right_feature_count ≤ 1 := by
    have share_is_positive :=
      div_pos point_count_is_positive feature_count_is_positive
    linarith
  have amplification_is_positive :
      0 < right_feature_count / (right_feature_count - point_count) :=
    div_pos feature_count_is_positive features_beyond_points_are_positive
  have the_two_cancel :
      (1 - point_count / right_feature_count)
          * (right_feature_count / (right_feature_count - point_count))
        = 1 := by
    have feature_count_is_not_zero : right_feature_count ≠ 0 :=
      feature_count_is_positive.ne'
    have beyond_is_not_zero : right_feature_count - point_count ≠ 0 :=
      features_beyond_points_are_positive.ne'
    field_simp
  have right_is_above :=
    past_the_peak_the_risk_is_above_kept_signal_plus_the_rest_over_the_kept_share
      (explained := explained) the_rest_is_positive point_count_is_positive
      past_the_peak
  have lower_bound_is_at_least_twice_the_noise :
      2 * noise_variance
        ≤ explained * (1 - point_count / right_feature_count)
          + (unexplained + noise_variance)
            * (right_feature_count / (right_feature_count - point_count)) := by
    generalize 1 - point_count / right_feature_count = kept at *
    generalize right_feature_count / (right_feature_count - point_count)
      = amplification at *
    have amplification_is_at_least_one : 1 ≤ amplification := by nlinarith
    by_cases rest_is_larger : explained ≤ unexplained + noise_variance
    · -- Then the bound is at least the cost of predicting zero.
      have sum_is_at_least_two : 2 ≤ kept + amplification := by
        nlinarith [sq_nonneg (amplification - kept)]
      have rest_gains :
          explained * (amplification - 1)
            ≤ (unexplained + noise_variance) * (amplification - 1) :=
        mul_le_mul_of_nonneg_right rest_is_larger (by linarith)
      have signal_loses :
          explained * (1 - kept) ≤ explained * (amplification - 1) :=
        mul_le_mul_of_nonneg_left (by linarith) explained_is_not_negative
      nlinarith
    · -- Then the product of the two parts is above the square of the noise.
      have signal_in_the_model_is_larger :
          unexplained + noise_variance < explained :=
        not_le.mp rest_is_larger
      have product_is_above :
          noise_variance * noise_variance
            ≤ explained * (unexplained + noise_variance) := by
        nlinarith [mul_nonneg unexplained_is_not_negative
          (by linarith : 0 ≤ explained - noise_variance)]
      have product_of_the_two_terms :
          explained * kept * ((unexplained + noise_variance) * amplification)
            = explained * (unexplained + noise_variance) := by
        calc explained * kept * ((unexplained + noise_variance) * amplification)
            = explained * (unexplained + noise_variance)
              * (kept * amplification) := by ring
          _ = explained * (unexplained + noise_variance) := by
            rw [the_two_cancel, mul_one]
      have first_term_is_not_negative : 0 ≤ explained * kept :=
        mul_nonneg explained_is_not_negative kept_share_is_positive.le
      have second_term_is_not_negative :
          0 ≤ (unexplained + noise_variance) * amplification :=
        mul_nonneg the_rest_is_positive.le amplification_is_positive.le
      by_contra bound_fails
      have sum_is_small := not_le.mp bound_fails
      nlinarith [sq_nonneg (explained * kept
          - (unexplained + noise_variance) * amplification),
        mul_pos noise_variance_is_positive noise_variance_is_positive]
  linarith

/-! ### Equally weak features: the case where the right side wins

All `all_feature_count` features carry the same share of the signal. A model
with `feature_count` of them explains `signal * feature_count / all_feature_count`. -/

/-- **With equally weak features no model on the left beats predicting zero.**
There are at least as many features in all as points less one. -/
theorem with_equally_weak_features_no_model_on_the_left_beats_predicting_zero
    {signal noise_variance point_count feature_count all_feature_count : ℝ}
    (signal_is_not_negative : 0 ≤ signal)
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (feature_count_is_not_negative : 0 ≤ feature_count)
    (before_the_peak : feature_count + 1 < point_count)
    (at_least_as_many_features_as_points : point_count - 1
        ≤ all_feature_count) :
    let unexplained := signal * (1 - feature_count / all_feature_count)
    signal + noise_variance
      ≤ GET_GAUSSIAN_FEATURES_RISK unexplained noise_variance point_count
          feature_count := by
  unfold_named_pieces
  unfold GET_GAUSSIAN_FEATURES_RISK
  have points_left_are_positive :
      0 < point_count - feature_count - 1 := by linarith
  have all_feature_count_is_positive : 0 < all_feature_count := by linarith
  have share_of_the_points_is_at_most_one :
      (point_count - 1) / all_feature_count ≤ 1 := by
    rw [div_le_one all_feature_count_is_positive]
    exact at_least_as_many_features_as_points
  -- Idea: with at least as many features as points less one, the signal the
  -- model explains, times the points less one, is at most
  -- `signal * feature_count`.
  have explained_times_points :
      signal * (feature_count / all_feature_count) * (point_count - 1)
        ≤ signal * feature_count := by
    calc signal * (feature_count / all_feature_count) * (point_count - 1)
        = signal * feature_count
            * ((point_count - 1) / all_feature_count) := by ring
      _ ≤ signal * feature_count * 1 :=
          mul_le_mul_of_nonneg_left share_of_the_points_is_at_most_one
            (mul_nonneg signal_is_not_negative feature_count_is_not_negative)
      _ = signal * feature_count := by ring
  rw [le_div_iff₀ points_left_are_positive]
  nlinarith [mul_nonneg noise_variance_is_not_negative
    feature_count_is_not_negative]

/-- **With equally weak features every feature added past the peak helps.** So
the best model on the right is the one with all the features. -/
theorem with_equally_weak_features_every_feature_added_past_the_peak_helps
    {signal noise_variance point_count feature_count all_feature_count : ℝ}
    (signal_is_positive : 0 < signal)
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < feature_count)
    (not_the_last_feature : feature_count + 1 ≤ all_feature_count) :
    let risk_with : ℝ → ℝ := fun count =>
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
          (signal * (count / all_feature_count))
        (signal * (1 - count / all_feature_count))
            noise_variance point_count count
    risk_with (feature_count + 1) < risk_with feature_count := by
  unfold_named_pieces
  have all_feature_count_is_positive : 0 < all_feature_count := by linarith
  have closed_form : ∀ count : ℝ, point_count + 1 < count →
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
          (signal * (count / all_feature_count))
          (signal * (1 - count / all_feature_count))
          noise_variance point_count count
        = signal * (1 - point_count / all_feature_count) + noise_variance
          + point_count
            * (signal * (1 - count / all_feature_count) + noise_variance)
            / (count - point_count - 1) := by
    intro count count_is_past_the_peak
    unfold GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
    have count_is_not_zero : count ≠ 0 := by linarith
    have spare_is_not_zero : count - point_count - 1 ≠ 0 := by linarith
    have all_is_not_zero : all_feature_count ≠ 0 :=
      all_feature_count_is_positive.ne'
    field_simp
    ring
  -- Idea: in closed form the risk is a fixed part plus `point_count` times the
  -- rest of the signal and the noise over the spare features; the rest falls
  -- and the spare features grow, so the risk falls.
  show GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
        (signal * ((feature_count + 1) / all_feature_count))
        (signal * (1 - (feature_count + 1) / all_feature_count))
        noise_variance point_count (feature_count + 1)
      < GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK
        (signal * (feature_count / all_feature_count))
        (signal * (1 - feature_count / all_feature_count))
        noise_variance point_count feature_count
  rw [closed_form (feature_count + 1) (by linarith),
    closed_form feature_count past_the_peak]
  have spare_is_positive : 0 < feature_count - point_count - 1 := by linarith
  have next_spare_is_positive :
      0 < feature_count + 1 - point_count - 1 := by linarith
  have share_step :
      (feature_count + 1) / all_feature_count
        = feature_count / all_feature_count + 1 / all_feature_count := by ring
  have one_share_is_positive : 0 < 1 / all_feature_count :=
    one_div_pos.mpr all_feature_count_is_positive
  have share_after_is_at_most_one :
      (feature_count + 1) / all_feature_count ≤ 1 := by
    rw [div_le_one all_feature_count_is_positive]
    exact not_the_last_feature
  have rest_after_is_not_negative :
      0 ≤ signal * (1 - (feature_count + 1) / all_feature_count)
        + noise_variance := by
    have signal_left_is_not_negative := mul_nonneg signal_is_positive.le
      (by linarith : 0 ≤ 1 - (feature_count + 1) / all_feature_count)
    linarith
  have rest_falls :
      signal * (1 - (feature_count + 1) / all_feature_count) + noise_variance
        < signal * (1 - feature_count / all_feature_count)
          + noise_variance := by
    rw [share_step]
    nlinarith [mul_pos signal_is_positive one_share_is_positive]
  have quotient_falls :
      point_count
          * (signal * (1 - (feature_count + 1) / all_feature_count)
            + noise_variance)
          / (feature_count + 1 - point_count - 1)
        < point_count
          * (signal * (1 - feature_count / all_feature_count) + noise_variance)
          / (feature_count - point_count - 1) := by
    rw [div_lt_div_iff₀ next_spare_is_positive spare_is_positive]
    nlinarith [mul_lt_mul_of_pos_left rest_falls point_count_is_positive,
      mul_nonneg point_count_is_positive.le rest_after_is_not_negative]
  linarith

/-- **With equally weak features, going beyond the wall is worth it exactly
when the signal per feature is above the noise per spare feature.** The model
with all the features beats predicting zero, which is the best the left side
can do (`with_equally_weak_features_no_model_on_the_left_beats_predicting_zero`),
exactly when `noise_variance / (spare features) < signal / (all features)`. -/
theorem with_equally_weak_features_all_of_them_beat_predicting_zero_exactly_when_signal_per_feature_is_above_noise_per_spare_feature
    {signal noise_variance point_count all_feature_count : ℝ}
    (point_count_is_positive : 0 < point_count)
    (past_the_peak : point_count + 1 < all_feature_count) :
    let risk_with_all_features :=
      GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK signal 0 noise_variance point_count
        all_feature_count
    let risk_of_predicting_zero := signal + noise_variance
    risk_with_all_features < risk_of_predicting_zero
      ↔ noise_variance / (all_feature_count - point_count - 1) < signal / all_feature_count := by
  unfold_named_pieces
  -- Idea: the risk is predicting zero, less the signal recovered, plus the
  -- noise let in; each of the last two is `point_count` times a share.
  have split :=
    past_the_peak_the_risk_is_predicting_zero_minus_signal_recovered_plus_noise_let_in
      (explained := signal) (unexplained := 0)
      (noise_variance := noise_variance) point_count_is_positive past_the_peak
  simp only [add_zero, zero_add] at split
  rw [split]
  have recovered_is_points_times_share :
      signal * (point_count / all_feature_count)
        = point_count * (signal / all_feature_count) := by ring
  have let_in_is_points_times_share :
      noise_variance * (point_count / (all_feature_count - point_count - 1))
        = point_count
            * (noise_variance / (all_feature_count - point_count - 1)) := by ring
  rw [recovered_is_points_times_share, let_in_is_points_times_share]
  constructor
  · intro all_features_win
    have scaled :
        point_count * (noise_variance / (all_feature_count - point_count - 1))
          < point_count * (signal / all_feature_count) := by linarith
    exact lt_of_mul_lt_mul_left scaled point_count_is_positive.le
  · intro signal_per_feature_is_larger
    have scaled :=
      mul_lt_mul_of_pos_left signal_per_feature_is_larger
        point_count_is_positive
    linarith

end GaussianFeatures

end SquigglyLine
