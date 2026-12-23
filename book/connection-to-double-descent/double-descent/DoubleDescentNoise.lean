/-
Noise on the double descent curve. A fit that is linear in the labels reads a
new input's prediction off the labels with fixed weights, the `influence` of
each label. Then the expected test error is the error without noise plus the
noise variance times a number that depends on the inputs only, the
amplification `‖influence‖ ^ 2`.

The plain English of every proof here is in
`book/connection-to-double-descent/noise-on-double-descent/README.md`.

Theorems:

* `prediction_from_noisy_labels_is_clean_prediction_plus_recorded_noise`: the
  noise is fitted beside the pattern, not instead of it.
* `uncorrelated_label_noise_has_the_same_variance_along_every_direction`:
  independent label noise of variance `σ²` has mean square `σ² ‖direction‖²`
  along any direction.
* `expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification`:
  the split.
* `gap_to_the_noise_free_curve_is_noise_variance_times_amplification` and
  `noise_variance_is_the_gap_over_the_amplification`: the author's readings 2
  and 1 of the curve.
* `amplification_is_at_least_use_squared_over_strength`: the peak. A new
  input that uses a weight direction the training points barely feel amplifies
  the noise.
* `amplification_is_at_most_feature_length_squared_over_kernel_floor` and
  `noise_part_is_at_most_noise_variance_times_feature_length_squared_over_kernel_floor`:
  the second descent. Past the threshold the amplification is at most the
  squared feature length over the weakest strength.
-/
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import «connection-to-double-descent».«double-descent».DoubleDescent
import «connection-to-double-descent».«noise-on-double-descent».BiasVariance

namespace SquigglyLine

open ContinuousLinearMap MeasureTheory

/-! ### The noise is fitted beside the pattern -/

section Superposition

variable {Outputs : Type*} [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]

/-- **The noise is recorded beside the pattern.** The prediction from noisy
labels is the prediction from the clean labels plus what the same fit makes of
the noise alone. -/
theorem prediction_from_noisy_labels_is_clean_prediction_plus_recorded_noise
    (influence : Outputs)
    (clean_labels : Outputs)
    (noise : Outputs) :
    let noisy_prediction := inner ℝ influence (clean_labels + noise)
    let clean_prediction := inner ℝ influence clean_labels
    let recorded_noise   := inner ℝ influence noise
    noisy_prediction = clean_prediction + recorded_noise := by
  unfold_named_pieces
  exact inner_add_right _ _ _

end Superposition

/-! ### The split: clean error plus noise variance times amplification -/

section Split

variable {Outcomes : Type*} [MeasurableSpace Outcomes]
  (noise_distribution : Measure Outcomes)
  [IsProbabilityMeasure noise_distribution]

omit [IsProbabilityMeasure noise_distribution] in
/-- **Independent label noise looks the same along every direction.** If the
noise on two different labels is uncorrelated and each has mean square
`noise_variance`, then the weighted sum of the noise with weights `direction`
has mean square `noise_variance` times the sum of the squared weights. -/
theorem uncorrelated_label_noise_has_the_same_variance_along_every_direction
    {Points : Type*} [Fintype Points] [DecidableEq Points]
    (noise : Outcomes → Points → ℝ)
    (direction : Points → ℝ)
    {noise_variance : ℝ}
    (products_have_mean :
      ∀ point other, Integrable
          (fun outcome => noise outcome point * noise outcome other)
        noise_distribution)
    (noise_is_uncorrelated :
      ∀ point other,
        ∫ outcome, noise outcome point * noise outcome other ∂noise_distribution
          = if point = other then noise_variance else 0) :
    let noise_along_direction : NoiseTerm Outcomes :=
      fun outcome => ∑ point, direction point * noise outcome point
    ∫ outcome, noise_along_direction outcome ^ 2 ∂noise_distribution
      = noise_variance * ∑ point, direction point ^ 2 := by
  unfold_named_pieces
  -- The square of a sum is the sum over all pairs.
  have square_is_a_sum_over_pairs :
      (fun outcome => (∑ point, direction point * noise outcome point) ^ 2)
        = fun outcome => ∑ point, ∑ other,
            (direction point * direction other)
              * (noise outcome point * noise outcome other) := by
    funext outcome
    rw [pow_two, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl fun point _ =>
      Finset.sum_congr rfl fun other _ => ?_
    ring
  rw [square_is_a_sum_over_pairs]
  -- Average pair by pair: only a label with itself is left.
  rw [integral_finsetSum _ fun point _ =>
    integrable_finsetSum _ fun other _ =>
      (products_have_mean point other).const_mul _]
  have one_row : ∀ point,
      ∫ outcome, ∑ other,
          (direction point * direction other)
            * (noise outcome point * noise outcome other)
          ∂noise_distribution
        = noise_variance * direction point ^ 2 := by
    intro point
    rw [integral_finsetSum _ fun other _ =>
      (products_have_mean point other).const_mul _]
    simp only [integral_const_mul, noise_is_uncorrelated]
    simp [pow_two, mul_comm]
  simp only [one_row, Finset.mul_sum]

variable {Outputs : Type*} [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]

/-- **The expected test error is the clean error plus the noise variance times
the amplification.** The fit reads the prediction at a new input off the
labels with the fixed weights `influence`. The label noise is zero on average
along `influence` and has mean square `noise_variance * ‖influence‖ ^ 2` there
(as independent noise of variance `noise_variance` on every label has). Then
the expected squared error at the new input is the squared error of the fit
to the clean labels, plus `noise_variance * ‖influence‖ ^ 2`. -/
theorem expected_test_error_is_the_clean_error_plus_noise_variance_times_amplification
    (influence : Outputs)
    (clean_labels : Outputs)
    (truth : ℝ)
    {noise : Outcomes → Outputs}
    {noise_variance : ℝ}
    (recorded_noise_has_mean :
      Integrable (fun outcome => inner ℝ influence
          (noise outcome)) noise_distribution)
    (recorded_noise_sq_has_mean :
      Integrable (fun outcome => inner ℝ influence
          (noise outcome) ^ 2) noise_distribution)
    (recorded_noise_mean_zero :
      ∫ outcome, inner ℝ influence (noise outcome) ∂noise_distribution = 0)
    (recorded_noise_mean_square :
      ∫ outcome, inner ℝ influence (noise outcome) ^ 2 ∂noise_distribution
        = noise_variance * ‖influence‖ ^ 2) :
    let clean_prediction := inner ℝ influence clean_labels
    let clean_error      := (clean_prediction - truth) ^ 2
    let amplification    := ‖influence‖ ^ 2                        -- it depends on the inputs only
    let expected_error   :=
      ∫ outcome, (inner ℝ influence (clean_labels + noise outcome) - truth) ^ 2
        ∂noise_distribution
    expected_error = clean_error + noise_variance * amplification := by
  unfold_named_pieces
  -- The error is the clean miss plus the recorded noise, squared. The noise
  -- averages to zero, so the cross term vanishes and the mean squares add.
  have error_is_clean_miss_plus_recorded_noise :
      (fun outcome =>
          (inner ℝ influence (clean_labels + noise outcome) - truth) ^ 2)
        = fun outcome =>
            ((inner ℝ influence clean_labels - truth)
              + inner ℝ influence (noise outcome)) ^ 2 := by
    funext outcome
    rw [inner_add_right]
    ring
  rw [error_is_clean_miss_plus_recorded_noise,
    bias_variance noise_distribution recorded_noise_has_mean
      recorded_noise_sq_has_mean recorded_noise_mean_zero,
    recorded_noise_mean_square]

end Split

/-! ### The author's readings 2 and 1 -/

section Readings

/-- **Reading 2: the gap to the noise-free curve.** What removing all the
label noise would gain is the noise variance times the amplification. -/
theorem gap_to_the_noise_free_curve_is_noise_variance_times_amplification
    {expected_error clean_error noise_variance amplification : ℝ}
    (error_splits : expected_error
        = clean_error + noise_variance * amplification) :
    let gap := expected_error - clean_error
    gap = noise_variance * amplification := by
  unfold_named_pieces
  -- The gap is the noise term, moved to the other side.
  linarith

/-- **Reading 1: the height says how much noise.** The noise variance is the
height of the curve above the noise-free curve, divided by the amplification.
The height alone does not give it: the amplification has to be known. -/
theorem noise_variance_is_the_gap_over_the_amplification
    {expected_error clean_error noise_variance amplification : ℝ}
    (error_splits : expected_error
        = clean_error + noise_variance * amplification)
    (amplification_is_positive : 0 < amplification) :
    let gap := expected_error - clean_error
    noise_variance = gap / amplification := by
  unfold_named_pieces
  -- Multiply out the division; what is left is the split.
  rw [eq_div_iff amplification_is_positive.ne']
  linarith

end Readings

/-! ### The peak and the second descent -/

section PeakAndDescent

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights] [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs] [CompleteSpace Outputs]

omit [CompleteSpace Weights] [CompleteSpace Outputs] in
/-- **The peak: a new input that uses a weak weight direction amplifies the
noise.** Suppose the fit gets every label set the model itself can produce
exactly right at the new input (least squares does, with no more features than
points). Then for every weight direction, the amplification times the
direction's strength is at least the square of how much the new input uses
that direction. -/
theorem amplification_is_at_least_use_squared_over_strength
    (predict : Weights →L[ℝ] Outputs)
    (influence : Outputs)
    (features : Weights)
    (exact_on_the_models_own_labels :
      ∀ weights, inner ℝ influence (predict weights) = inner ℝ features weights)
    (direction : Weights) :
    let use           := inner ℝ features direction    -- how much the new input uses the direction
    let strength      := ‖predict direction‖ ^ 2        -- how much the training points feel it
    let amplification := ‖influence‖ ^ 2
    use ^ 2 ≤ amplification * strength := by
  unfold_named_pieces
  -- The use is the fit's reading of the labels, and Cauchy-Schwarz bounds
  -- that reading by the influence length times the label length.
  have use_is_read_off_the_labels :
      inner ℝ features direction = inner ℝ influence (predict direction) :=
    (exact_on_the_models_own_labels direction).symm
  have cauchy_schwarz :
      |inner ℝ influence (predict direction)|
        ≤ ‖influence‖ * ‖predict direction‖ :=
    abs_real_inner_le_norm _ _
  calc inner ℝ features direction ^ 2
      = |inner ℝ influence (predict direction)| ^ 2 := by
        rw [use_is_read_off_the_labels, sq_abs]
    _ ≤ (‖influence‖ * ‖predict direction‖) ^ 2 :=
        pow_le_pow_left₀ (abs_nonneg _) cauchy_schwarz 2
    _ = ‖influence‖ ^ 2 * ‖predict direction‖ ^ 2 := by ring

/-- **The second descent: a strong kernel keeps the amplification small.**
For the fit nearest to the start, the influence solves the kernel equation
`K influence = predict features`. If the kernel is at least `kernel_floor` in
every direction, then `kernel_floor` times the amplification is at most the
squared length of the new input's features. -/
theorem amplification_is_at_most_feature_length_squared_over_kernel_floor
    (predict : Weights →L[ℝ] Outputs)
    (influence : Outputs)
    (features : Weights)
    (influence_solves_the_kernel_equation :
      predict (adjoint predict influence) = predict features)
    {kernel_floor : ℝ}
    (kernel_above_floor : ∀ vector,
      kernel_floor * ‖vector‖ ^ 2
        ≤ inner ℝ (predict (adjoint predict vector)) vector) :
    let amplification := ‖influence‖ ^ 2
    kernel_floor * amplification ≤ ‖features‖ ^ 2 := by
  unfold_named_pieces
  -- Pull the influence back to weight space. Its squared length is the
  -- kernel's value on the influence, and that is at most the features' squared
  -- length, because the overlap of the features with it is at most the product
  -- of their lengths.
  set pulled_back := adjoint predict influence with pulled_back_def
  -- The kernel's value on the influence is the squared length of the pulled-back vector.
  have kernel_value_is_squared_length :
      inner ℝ (predict pulled_back) influence = ‖pulled_back‖ ^ 2 := by
    rw [← adjoint_inner_right predict pulled_back influence,
      ← pulled_back_def, real_inner_self_eq_norm_sq]
  -- It is also the overlap of the features with the pulled-back vector.
  have kernel_value_is_an_overlap :
      inner ℝ (predict pulled_back) influence
        = inner ℝ features pulled_back := by
    rw [influence_solves_the_kernel_equation,
      ← adjoint_inner_right predict features influence]
  have overlap_is_small :
      inner ℝ features pulled_back ≤ ‖features‖ * ‖pulled_back‖ :=
    real_inner_le_norm _ _
  have pulled_back_is_short : ‖pulled_back‖ ^ 2 ≤ ‖features‖ ^ 2 := by
    rcases eq_or_lt_of_le (norm_nonneg pulled_back) with zero | positive
    · rw [← zero, zero_pow two_ne_zero]
      exact sq_nonneg _
    · have shorter : ‖pulled_back‖ ≤ ‖features‖ := by
        have times_length :
            ‖pulled_back‖ * ‖pulled_back‖ ≤ ‖features‖ * ‖pulled_back‖ := by
          nlinarith [kernel_value_is_squared_length,
            kernel_value_is_an_overlap, overlap_is_small]
        exact le_of_mul_le_mul_right times_length positive
      exact pow_le_pow_left₀ (norm_nonneg _) shorter 2
  calc kernel_floor * ‖influence‖ ^ 2
      ≤ inner ℝ (predict (adjoint predict influence)) influence :=
        kernel_above_floor influence
    _ = ‖pulled_back‖ ^ 2 := kernel_value_is_squared_length
    _ ≤ ‖features‖ ^ 2 := pulled_back_is_short

/-- **Reading 3: what the recorded noise costs at a new input.** Past the
threshold the noise part of the expected test error is at most the noise
variance times the squared feature length of the new input, over the weakest
strength of the kernel. The weakest strength rises as features are added
(`weakest_output_strength_rises_as_features_are_added`), so this ceiling falls
whenever the feature length does not grow as fast. -/
theorem noise_part_is_at_most_noise_variance_times_feature_length_squared_over_kernel_floor
    (predict : Weights →L[ℝ] Outputs)
    (influence : Outputs)
    (features : Weights)
    (influence_solves_the_kernel_equation :
      predict (adjoint predict influence) = predict features)
    {kernel_floor : ℝ}
    (kernel_floor_pos : 0 < kernel_floor)
    (kernel_above_floor : ∀ vector,
      kernel_floor * ‖vector‖ ^ 2
        ≤ inner ℝ (predict (adjoint predict vector)) vector)
    {noise_variance : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance) :
    let noise_part := noise_variance * ‖influence‖ ^ 2
    noise_part ≤ noise_variance * (‖features‖ ^ 2 / kernel_floor) := by
  unfold_named_pieces
  -- Bound the amplification by the second-descent theorem, then scale it by
  -- the noise variance.
  have amplification_is_small :
      ‖influence‖ ^ 2 ≤ ‖features‖ ^ 2 / kernel_floor := by
    rw [le_div_iff₀ kernel_floor_pos, mul_comm]
    exact amplification_is_at_most_feature_length_squared_over_kernel_floor
      predict influence features influence_solves_the_kernel_equation
      kernel_above_floor
  exact mul_le_mul_of_nonneg_left
    amplification_is_small noise_variance_is_not_negative

end PeakAndDescent

end SquigglyLine
