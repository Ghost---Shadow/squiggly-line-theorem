/-
Bias and variance: many directions, the best floor with two directions, and the
best decay of one real fit.

**Uncorrelated noise.** Square the sum `∑ weight * noise` and average term by
term. A product of two different noises averages to zero, so only the squares
are left.

**Many directions.** At a new input the answer is one number: the biases of the
directions add, and then bias squared plus variance applies.

**A real fit.** One weight, rows `feature`, labels `target * feature + noise`.
The ridge weight is `∑ feature * label / (strength + decay)` with
`strength = ∑ feature²`. Its error is a fixed part,
`-target * decay / (strength + decay)`, plus `∑ feature * noise` over the raised
strength, whose mean square is `noise² * strength / (strength + decay)²`.

**The best floor with two directions.** The derivative of the error has the sign
of `target² * s * floor * (r + floor)³ - variance * (s + floor)³`, where `s` is
the signal strength and `r` the noise strength. Dividing by `(s + floor)³`,
the first part is `target² * s * floor * ((r + floor) / (s + floor))³`, and its
derivative has the sign of `floor² + (4 s - 2 r) floor + r s`. That is positive
when `r < 4 s`: then there is one root and it is the minimum. When the noise
direction is much stronger than the signal direction there can be three roots.

* `the_mean_square_of_a_weighted_sum_of_uncorrelated_noises_is_the_weighted_sum`
* `expected_squared_error_splits_over_many_directions_with_uncorrelated_noise`
* `the_expected_squared_error_of_a_ridge_fit_of_one_weight_is_least_at_noise_over_target_squared`
* `the_best_floor_with_two_directions_is_the_only_root_and_the_minimum`
* `the_best_floor_equation_can_have_three_roots`
-/
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Topology.Order.IntermediateValue
import «connection-to-double-descent».«noise-on-double-descent».BiasVariance
import «why-networks-obey-it».«a-tent-stack-on-a-clock».TentClock

namespace SquigglyLine

open MeasureTheory

/-! ### Uncorrelated noise -/

section Uncorrelated

variable {Outcomes Directions : Type*} [MeasurableSpace Outcomes] [Fintype Directions]
  (noise_distribution : Measure Outcomes)

/-- The mean square of a weighted sum of noises that are uncorrelated in pairs
is the sum of the squared weights times the mean squares. -/
theorem the_mean_square_of_a_weighted_sum_of_uncorrelated_noises_is_the_weighted_sum
    (weight : Directions → ℝ)
    (noise : Directions → NoiseTerm Outcomes)
    (products_have_means : ∀ first second,
      Integrable (fun outcome => noise first outcome * noise second outcome) noise_distribution)
    (noises_are_uncorrelated : ∀ first second, first ≠ second →
      ∫ outcome, noise first outcome * noise second outcome ∂noise_distribution = 0) :
    let mean_square_of_the_sum :=
      ∫ outcome, (∑ direction, weight direction * noise direction outcome) ^ 2 ∂noise_distribution
    let weighted_sum_of_mean_squares :=
      ∑ direction, weight direction ^ 2
        * ∫ outcome, noise direction outcome ^ 2 ∂noise_distribution
    mean_square_of_the_sum = weighted_sum_of_mean_squares := by
  intro mean_square_of_the_sum weighted_sum_of_mean_squares
  have multiplied_out :
      (fun outcome => (∑ direction, weight direction * noise direction outcome) ^ 2)
        = fun outcome => ∑ first, ∑ second,
            weight first * weight second * (noise first outcome * noise second outcome) := by
    funext outcome
    rw [sq, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl (fun first _ => Finset.sum_congr rfl (fun second _ => ?_))
    ring
  have each_has_a_mean : ∀ first second, Integrable
      (fun outcome => weight first * weight second * (noise first outcome * noise second outcome))
      noise_distribution :=
    fun first second => (products_have_means first second).const_mul _
  show ∫ outcome, (∑ direction, weight direction * noise direction outcome) ^ 2 ∂noise_distribution
    = ∑ direction, weight direction ^ 2
        * ∫ outcome, noise direction outcome ^ 2 ∂noise_distribution
  rw [multiplied_out,
    integral_finsetSum _ (fun first _ =>
      integrable_finsetSum _ (fun second _ => each_has_a_mean first second))]
  refine Finset.sum_congr rfl (fun first _ => ?_)
  rw [integral_finsetSum _ (fun second _ => each_has_a_mean first second),
    Finset.sum_eq_single first]
  · rw [integral_const_mul]
    simp only [sq]
  · intro second _ different
    rw [integral_const_mul, noises_are_uncorrelated first second different.symm, mul_zero]
  · exact fun missing => absurd (Finset.mem_univ first) missing

/-- **Bias and variance over many directions.** Each direction has its own
strength, signal overlap and noise overlap, and the noises are zero on average
and uncorrelated in pairs. At a new input the expected squared error of the fit
with a floor is the square of the *summed* biases plus the *sum* of the
variances. -/
theorem expected_squared_error_splits_over_many_directions_with_uncorrelated_noise
    [IsProbabilityMeasure noise_distribution]
    (signal_overlap : Directions → ℝ)
    (strength : Directions → ℝ)
    (floor : ℝ)
    (noise_overlap : Directions → NoiseTerm Outcomes)
    (noises_have_means : ∀ direction, Integrable (noise_overlap direction) noise_distribution)
    (products_have_means : ∀ first second, Integrable
      (fun outcome => noise_overlap first outcome * noise_overlap second outcome)
      noise_distribution)
    (noises_have_mean_zero : ∀ direction,
      ∫ outcome, noise_overlap direction outcome ∂noise_distribution = 0)
    (noises_are_uncorrelated : ∀ first second, first ≠ second →
      ∫ outcome, noise_overlap first outcome * noise_overlap second outcome
        ∂noise_distribution = 0)
    (strengths_are_not_zero : ∀ direction, strength direction ≠ 0)
    (raised_strengths_are_not_zero : ∀ direction, strength direction + floor ≠ 0) :
    let true_answer := ∑ direction, signal_overlap direction / strength direction
    let fitted_answer := fun outcome => ∑ direction,
      (signal_overlap direction + noise_overlap direction outcome) / (strength direction + floor)
    let mean_squared_error :=
      ∫ outcome, (fitted_answer outcome - true_answer) ^ 2 ∂noise_distribution
    let summed_bias := ∑ direction,
      signal_overlap direction / strength direction * GET_BIAS_FACTOR (strength direction) floor
    let summed_variance := ∑ direction,
      (∫ outcome, noise_overlap direction outcome ^ 2 ∂noise_distribution)
        / (strength direction + floor) ^ 2
    mean_squared_error = summed_bias ^ 2 + summed_variance := by
  intro true_answer fitted_answer mean_squared_error summed_bias summed_variance
  let weight := fun direction => (strength direction + floor)⁻¹
  let noise_part := fun outcome => ∑ direction, weight direction * noise_overlap direction outcome
  have error_is_bias_plus_noise :
      (fun outcome => (fitted_answer outcome - true_answer) ^ 2)
        = fun outcome => (-summed_bias + noise_part outcome) ^ 2 := by
    funext outcome
    have each : fitted_answer outcome - true_answer
        = -summed_bias + noise_part outcome := by
      simp only [fitted_answer, true_answer, summed_bias, noise_part, weight]
      rw [← Finset.sum_neg_distrib, ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl (fun direction _ => ?_)
      have shrink := floor_shrinks_the_signal_term (signal_overlap direction)
        (strengths_are_not_zero direction) (raised_strengths_are_not_zero direction)
      simp only at shrink
      rw [← shrink]
      ring
    rw [each]
  have noise_part_has_mean : Integrable noise_part noise_distribution :=
    integrable_finsetSum _ (fun direction _ => (noises_have_means direction).const_mul _)
  have noise_part_sq_has_mean :
      Integrable (fun outcome => noise_part outcome ^ 2) noise_distribution := by
    have multiplied_out : (fun outcome => noise_part outcome ^ 2)
        = fun outcome => ∑ first, ∑ second, weight first * weight second
            * (noise_overlap first outcome * noise_overlap second outcome) := by
      funext outcome
      simp only [noise_part]
      rw [sq, Finset.sum_mul_sum]
      refine Finset.sum_congr rfl (fun first _ => Finset.sum_congr rfl (fun second _ => ?_))
      ring
    rw [multiplied_out]
    exact integrable_finsetSum _ (fun first _ =>
      integrable_finsetSum _ (fun second _ => (products_have_means first second).const_mul _))
  have noise_part_mean_zero : ∫ outcome, noise_part outcome ∂noise_distribution = 0 := by
    simp only [noise_part]
    rw [integral_finsetSum _ (fun direction _ => (noises_have_means direction).const_mul _)]
    refine Finset.sum_eq_zero (fun direction _ => ?_)
    rw [integral_const_mul, noises_have_mean_zero, mul_zero]
  have split := bias_variance noise_distribution noise_part_has_mean noise_part_sq_has_mean
    noise_part_mean_zero (-summed_bias)
  simp only at split
  have variance :=
    the_mean_square_of_a_weighted_sum_of_uncorrelated_noises_is_the_weighted_sum
      noise_distribution weight noise_overlap products_have_means noises_are_uncorrelated
  simp only at variance
  show ∫ outcome, (fitted_answer outcome - true_answer) ^ 2 ∂noise_distribution
    = summed_bias ^ 2 + summed_variance
  rw [error_is_bias_plus_noise, split, neg_sq]
  congr 1
  refine variance.trans (Finset.sum_congr rfl (fun direction _ => ?_))
  simp only [weight, inv_pow]
  rw [inv_mul_eq_div]

/-- **The best decay, for a fit with random noise.** One weight is fitted by
ridge regression to the labels `target * feature + noise` on a finite set of
rows. The noises have mean zero and variance `noise ^ 2` and are uncorrelated.
The expected squared error of the fitted weight is at least
`noise² target² / (target² strength + noise²)`, and the decay `noise² / target²`
reaches it. -/
theorem the_expected_squared_error_of_a_ridge_fit_of_one_weight_is_least_at_noise_over_target_squared
    [IsProbabilityMeasure noise_distribution]
    (feature : Directions → ℝ)
    (label_noise : Directions → NoiseTerm Outcomes)
    (target noise decay : ℝ)
    (the_target_is_not_zero : target ≠ 0)
    (some_feature_is_not_zero : ∃ row, feature row ≠ 0)
    (the_decay_is_not_negative : 0 ≤ decay)
    (noises_have_means : ∀ row, Integrable (label_noise row) noise_distribution)
    (products_have_means : ∀ first second, Integrable
      (fun outcome => label_noise first outcome * label_noise second outcome) noise_distribution)
    (noises_have_mean_zero : ∀ row, ∫ outcome, label_noise row outcome ∂noise_distribution = 0)
    (noises_have_the_variance : ∀ row,
      ∫ outcome, label_noise row outcome ^ 2 ∂noise_distribution = noise ^ 2)
    (noises_are_uncorrelated : ∀ first second, first ≠ second →
      ∫ outcome, label_noise first outcome * label_noise second outcome
        ∂noise_distribution = 0) :
    let strength := ∑ row, feature row ^ 2
    let fitted_weight := fun (a_decay : ℝ) (outcome : Outcomes) =>
      (∑ row, feature row * (target * feature row + label_noise row outcome))
        / (strength + a_decay)
    let expected_error := fun (a_decay : ℝ) =>
      ∫ outcome, (fitted_weight a_decay outcome - target) ^ 2 ∂noise_distribution
    let best_decay := noise ^ 2 / target ^ 2
    let least_error := noise ^ 2 * target ^ 2 / (target ^ 2 * strength + noise ^ 2)
    let no_decay_does_better := least_error ≤ expected_error decay
    let the_best_decay_reaches_it := expected_error best_decay = least_error
    no_decay_does_better ∧ the_best_decay_reaches_it := by
  intro strength fitted_weight expected_error best_decay least_error _ _
  have strength_pos : 0 < strength := by
    obtain ⟨row, not_zero⟩ := some_feature_is_not_zero
    exact Finset.sum_pos' (fun _ _ => sq_nonneg _)
      ⟨row, Finset.mem_univ _, by positivity⟩
  -- the expected error at any decay is squared bias plus variance
  have error_formula : ∀ a_decay : ℝ, 0 ≤ a_decay →
      expected_error a_decay
        = (target * a_decay / (strength + a_decay)) ^ 2
          + noise ^ 2 * strength / (strength + a_decay) ^ 2 := by
    intro a_decay a_decay_nonneg
    have raised_pos : 0 < strength + a_decay := by linarith
    let weight := fun row => feature row / (strength + a_decay)
    let noise_part := fun outcome => ∑ row, weight row * label_noise row outcome
    have error_is_bias_plus_noise :
        (fun outcome => (fitted_weight a_decay outcome - target) ^ 2)
          = fun outcome =>
            (-(target * a_decay / (strength + a_decay)) + noise_part outcome) ^ 2 := by
      funext outcome
      have labels_split :
          ∑ row, feature row * (target * feature row + label_noise row outcome)
            = target * strength + ∑ row, feature row * label_noise row outcome := by
        simp only [strength, Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl (fun row _ => by ring)
      have noise_is : noise_part outcome
          = (∑ row, feature row * label_noise row outcome) / (strength + a_decay) := by
        simp only [noise_part, weight, Finset.sum_div]
        refine Finset.sum_congr rfl (fun row _ => by ring)
      simp only [fitted_weight]
      rw [labels_split, noise_is]
      congr 1
      field_simp
      ring
    have noise_part_has_mean : Integrable noise_part noise_distribution :=
      integrable_finsetSum _ (fun row _ => (noises_have_means row).const_mul _)
    have noise_part_sq_has_mean :
        Integrable (fun outcome => noise_part outcome ^ 2) noise_distribution := by
      have multiplied_out : (fun outcome => noise_part outcome ^ 2)
          = fun outcome => ∑ first, ∑ second, weight first * weight second
              * (label_noise first outcome * label_noise second outcome) := by
        funext outcome
        simp only [noise_part]
        rw [sq, Finset.sum_mul_sum]
        refine Finset.sum_congr rfl (fun first _ => Finset.sum_congr rfl (fun second _ => ?_))
        ring
      rw [multiplied_out]
      exact integrable_finsetSum _ (fun first _ =>
        integrable_finsetSum _ (fun second _ => (products_have_means first second).const_mul _))
    have noise_part_mean_zero : ∫ outcome, noise_part outcome ∂noise_distribution = 0 := by
      simp only [noise_part]
      rw [integral_finsetSum _ (fun row _ => (noises_have_means row).const_mul _)]
      refine Finset.sum_eq_zero (fun row _ => ?_)
      rw [integral_const_mul, noises_have_mean_zero, mul_zero]
    have split := bias_variance noise_distribution noise_part_has_mean noise_part_sq_has_mean
      noise_part_mean_zero (-(target * a_decay / (strength + a_decay)))
    simp only at split
    have variance :=
      the_mean_square_of_a_weighted_sum_of_uncorrelated_noises_is_the_weighted_sum
        noise_distribution weight label_noise products_have_means noises_are_uncorrelated
    simp only at variance
    have variance_is : ∑ row, weight row ^ 2
          * ∫ outcome, label_noise row outcome ^ 2 ∂noise_distribution
        = noise ^ 2 * strength / (strength + a_decay) ^ 2 := by
      simp only [noises_have_the_variance, weight, div_pow, strength]
      rw [Finset.mul_sum, Finset.sum_div]
      refine Finset.sum_congr rfl (fun row _ => by ring)
    show ∫ outcome, (fitted_weight a_decay outcome - target) ^ 2 ∂noise_distribution = _
    rw [error_is_bias_plus_noise, split, neg_sq]
    congr 1
    exact variance.trans variance_is
  have best_decay_nonneg : 0 ≤ best_decay := by positivity
  have algebra :=
    TentClock.the_expected_squared_error_of_a_readout_weight_is_least_at_the_decay_noise_squared_over_target_squared
      strength target noise decay strength_pos the_target_is_not_zero the_decay_is_not_negative
  simp only at algebra
  refine ⟨?_, ?_⟩
  · show least_error ≤ expected_error decay
    rw [error_formula decay the_decay_is_not_negative]
    exact algebra.1
  · show expected_error best_decay = least_error
    rw [error_formula best_decay best_decay_nonneg]
    exact algebra.2

end Uncorrelated

/-! ### The best floor with two directions -/

/-- **One root, and it is the minimum.** The signal lies along a direction of
strength `s`, the noise along one of strength `r`, with `r < 4 s`. The equation
`target² s floor (r + floor)³ = variance (s + floor)³` has exactly one root
above zero, and every other floor from zero on has a larger bias squared plus
variance. -/
theorem the_best_floor_with_two_directions_is_the_only_root_and_the_minimum
    {signal_strength noise_strength noise_variance target : ℝ}
    (the_signal_strength_is_positive : 0 < signal_strength)
    (the_noise_strength_is_positive : 0 < noise_strength)
    (the_noise_is_not_far_stronger : noise_strength < 4 * signal_strength)
    (the_noise_variance_is_positive : 0 < noise_variance)
    (the_target_is_not_zero : target ≠ 0) :
    let get_error := fun floor : ℝ =>
      (target * floor / (signal_strength + floor)) ^ 2
        + noise_variance / (noise_strength + floor) ^ 2
    let is_a_root := fun floor : ℝ =>
      target ^ 2 * signal_strength * floor * (noise_strength + floor) ^ 3
        = noise_variance * (signal_strength + floor) ^ 3
    ∃ best_floor, 0 < best_floor ∧ is_a_root best_floor
      ∧ (∀ floor, 0 ≤ floor → is_a_root floor → floor = best_floor)
      ∧ (∀ floor, 0 ≤ floor → floor ≠ best_floor → get_error best_floor < get_error floor) := by
  intro get_error is_a_root
  let rising := fun floor : ℝ =>
    target ^ 2 * signal_strength * floor * ((noise_strength + floor) / (signal_strength + floor)) ^ 3
  have signal_pos : ∀ floor : ℝ, 0 ≤ floor → 0 < signal_strength + floor :=
    fun floor nonneg => by linarith
  have noise_pos : ∀ floor : ℝ, 0 ≤ floor → 0 < noise_strength + floor :=
    fun floor nonneg => by linarith
  have target_sq_pos : 0 < target ^ 2 := by positivity
  -- the derivative of the rising part
  have rising_derivative : ∀ floor : ℝ, 0 ≤ floor → HasDerivAt rising
      (target ^ 2 * signal_strength * (noise_strength + floor) ^ 2 / (signal_strength + floor) ^ 4
        * (floor ^ 2 + (4 * signal_strength - 2 * noise_strength) * floor
            + noise_strength * signal_strength)) floor := by
    intro floor nonneg
    have below_ne : signal_strength + floor ≠ 0 := (signal_pos floor nonneg).ne'
    have ratio := ((hasDerivAt_id floor).const_add noise_strength).div
      ((hasDerivAt_id floor).const_add signal_strength) below_ne
    have whole := ((hasDerivAt_id floor).const_mul (target ^ 2 * signal_strength)).mul
      (ratio.pow 3)
    refine HasDerivAt.congr_deriv (show HasDerivAt rising _ floor from whole) ?_
    simp only [id_eq, Pi.pow_apply, Pi.div_apply]
    push_cast
    field_simp
    ring
  have quadratic_pos : ∀ floor : ℝ, 0 < floor →
      0 < floor ^ 2 + (4 * signal_strength - 2 * noise_strength) * floor
            + noise_strength * signal_strength := by
    intro floor floor_pos
    have product_pos : 0 < noise_strength * signal_strength :=
      mul_pos the_noise_strength_is_positive the_signal_strength_is_positive
    rcases le_or_gt noise_strength (2 * signal_strength) with weak | strong
    · nlinarith [mul_nonneg (show 0 ≤ 4 * signal_strength - 2 * noise_strength by linarith)
        floor_pos.le]
    · -- here the discriminant is negative
      nlinarith [sq_nonneg (floor + 2 * signal_strength - noise_strength),
        mul_pos (show 0 < noise_strength - signal_strength by linarith)
          (show 0 < 4 * signal_strength - noise_strength by linarith)]
  have rising_is_rising : StrictMonoOn rising (Set.Ici 0) := by
    refine strictMonoOn_of_deriv_pos (convex_Ici 0)
      (fun floor inside => (rising_derivative floor inside).continuousAt.continuousWithinAt) ?_
    intro floor inside
    rw [interior_Ici] at inside
    have floor_pos : 0 < floor := inside
    rw [(rising_derivative floor floor_pos.le).deriv]
    have first := signal_pos floor floor_pos.le
    have second := noise_pos floor floor_pos.le
    exact mul_pos (div_pos (mul_pos (mul_pos target_sq_pos the_signal_strength_is_positive)
      (pow_pos second 2)) (pow_pos first 4)) (quadratic_pos floor floor_pos)
  have root_iff : ∀ floor : ℝ, 0 ≤ floor → (is_a_root floor ↔ rising floor = noise_variance) := by
    intro floor nonneg
    have cube_pos : 0 < (signal_strength + floor) ^ 3 := pow_pos (signal_pos floor nonneg) 3
    simp only [is_a_root, rising]
    rw [div_pow, ← mul_div_assoc, div_eq_iff cube_pos.ne']
  -- a root exists, between zero and a floor that is large enough
  have root_exists : ∃ floor, 0 < floor ∧ rising floor = noise_variance := by
    let large := max signal_strength (8 * noise_variance / (target ^ 2 * signal_strength)) + 1
    have large_pos : 0 < large := by
      have := le_max_left signal_strength (8 * noise_variance / (target ^ 2 * signal_strength))
      simp only [large]
      linarith
    have enough : noise_variance ≤ rising large := by
      have over_signal : signal_strength ≤ large := by
        have := le_max_left signal_strength (8 * noise_variance / (target ^ 2 * signal_strength))
        simp only [large]
        linarith
      have over_noise : 8 * noise_variance / (target ^ 2 * signal_strength) ≤ large := by
        have := le_max_right signal_strength (8 * noise_variance / (target ^ 2 * signal_strength))
        simp only [large]
        linarith
      rw [div_le_iff₀ (mul_pos target_sq_pos the_signal_strength_is_positive)] at over_noise
      have ratio_at_least_half :
          1 / 2 ≤ (noise_strength + large) / (signal_strength + large) := by
        rw [div_le_div_iff₀ two_pos (signal_pos large large_pos.le)]
        linarith
      have cube := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 1 / 2) ratio_at_least_half 3
      have scaled := mul_le_mul_of_nonneg_left cube
        (mul_nonneg (mul_nonneg target_sq_pos.le the_signal_strength_is_positive.le) large_pos.le)
      simp only [rising]
      linarith
    have continuous : ContinuousOn rising (Set.Icc 0 large) := fun floor inside =>
      (rising_derivative floor inside.1).continuousAt.continuousWithinAt
    have at_zero : rising 0 = 0 := by simp [rising]
    obtain ⟨floor, inside, value⟩ := intermediate_value_Icc large_pos.le continuous
      (show noise_variance ∈ Set.Icc (rising 0) (rising large) from
        ⟨by rw [at_zero]; exact the_noise_variance_is_positive.le, enough⟩)
    refine ⟨floor, lt_of_le_of_ne inside.1 ?_, value⟩
    intro zero
    rw [← zero, at_zero] at value
    exact the_noise_variance_is_positive.ne value
  obtain ⟨best_floor, best_pos, best_value⟩ := root_exists
  -- the derivative of the error has the sign of `rising floor - noise_variance`
  have error_derivative : ∀ floor : ℝ, 0 ≤ floor → HasDerivAt get_error
      (2 / (noise_strength + floor) ^ 3 * (rising floor - noise_variance)) floor := by
    intro floor nonneg
    have first_ne : signal_strength + floor ≠ 0 := (signal_pos floor nonneg).ne'
    have second_ne : noise_strength + floor ≠ 0 := (noise_pos floor nonneg).ne'
    have bias := (((hasDerivAt_id floor).const_mul target).div
      ((hasDerivAt_id floor).const_add signal_strength) first_ne).pow 2
    have variance := (hasDerivAt_const floor noise_variance).div
      (((hasDerivAt_id floor).const_add noise_strength).pow 2) (pow_ne_zero 2 second_ne)
    have whole := bias.add variance
    refine HasDerivAt.congr_deriv (show HasDerivAt get_error _ floor from whole) ?_
    simp only [id_eq, Pi.pow_apply, Pi.div_apply, rising]
    push_cast
    field_simp
    ring
  have error_falls : StrictAntiOn get_error (Set.Icc 0 best_floor) := by
    refine strictAntiOn_of_deriv_neg (convex_Icc 0 best_floor)
      (fun floor inside => (error_derivative floor inside.1).continuousAt.continuousWithinAt) ?_
    intro floor inside
    rw [interior_Icc] at inside
    rw [(error_derivative floor inside.1.le).deriv]
    have below : rising floor < noise_variance := by
      rw [← best_value]
      exact rising_is_rising (Set.mem_Ici.mpr inside.1.le) (Set.mem_Ici.mpr best_pos.le) inside.2
    exact mul_neg_of_pos_of_neg
      (div_pos two_pos (pow_pos (noise_pos floor inside.1.le) 3)) (by linarith)
  have error_rises : StrictMonoOn get_error (Set.Ici best_floor) := by
    refine strictMonoOn_of_deriv_pos (convex_Ici best_floor)
      (fun floor inside =>
        (error_derivative floor (best_pos.le.trans inside)).continuousAt.continuousWithinAt) ?_
    intro floor inside
    rw [interior_Ici] at inside
    have above_best : best_floor < floor := inside
    have nonneg : 0 ≤ floor := (best_pos.trans above_best).le
    rw [(error_derivative floor nonneg).deriv]
    have above : noise_variance < rising floor := by
      rw [← best_value]
      exact rising_is_rising (Set.mem_Ici.mpr best_pos.le) (Set.mem_Ici.mpr nonneg) above_best
    exact mul_pos (div_pos two_pos (pow_pos (noise_pos floor nonneg) 3)) (by linarith)
  refine ⟨best_floor, best_pos, (root_iff best_floor best_pos.le).mpr best_value, ?_, ?_⟩
  · intro floor nonneg root
    exact rising_is_rising.injOn (Set.mem_Ici.mpr nonneg) (Set.mem_Ici.mpr best_pos.le)
      (((root_iff floor nonneg).mp root).trans best_value.symm)
  · intro floor nonneg different
    rcases lt_or_gt_of_ne different with below | above
    · exact error_falls ⟨nonneg, below.le⟩ ⟨best_pos.le, le_rfl⟩ below
    · exact error_rises (Set.mem_Ici.mpr le_rfl) (Set.mem_Ici.mpr above.le) above

/-- **The root is not always the only one.** With signal strength 1, noise
strength 100, target 1 and noise variance 10 000 the equation of the best floor
has three roots. So the condition `r < 4 s` of the theorem above cannot simply
be dropped. -/
theorem the_best_floor_equation_can_have_three_roots :
    let gap := fun floor : ℝ =>
      1 ^ 2 * 1 * floor * (100 + floor) ^ 3 - 10000 * (1 + floor) ^ 3
    ∃ first second third : ℝ, 0 < first ∧ first < second ∧ second < third
      ∧ gap first = 0 ∧ gap second = 0 ∧ gap third = 0 := by
  intro gap
  have continuous : Continuous gap := by
    simp only [gap]
    fun_prop
  -- the signs at 0, 1/2, 100 and 20 000 are minus, plus, minus, plus
  have at_zero : gap 0 < 0 := by norm_num [gap]
  have at_half : 0 < gap (1 / 2) := by norm_num [gap]
  have at_hundred : gap 100 < 0 := by norm_num [gap]
  have at_large : 0 < gap 20000 := by norm_num [gap]
  obtain ⟨first, first_inside, first_root⟩ :=
    intermediate_value_Ioo (by norm_num : (0 : ℝ) ≤ 1 / 2) continuous.continuousOn
      ⟨at_zero, at_half⟩
  obtain ⟨second, second_inside, second_root⟩ :=
    intermediate_value_Ioo' (by norm_num : (1 / 2 : ℝ) ≤ 100) continuous.continuousOn
      ⟨at_hundred, at_half⟩
  obtain ⟨third, third_inside, third_root⟩ :=
    intermediate_value_Ioo (by norm_num : (100 : ℝ) ≤ 20000) continuous.continuousOn
      ⟨at_hundred, at_large⟩
  exact ⟨first, second, third, first_inside.1, first_inside.2.trans second_inside.1,
    second_inside.2.trans third_inside.1, first_root, second_root, third_root⟩

end SquigglyLine
