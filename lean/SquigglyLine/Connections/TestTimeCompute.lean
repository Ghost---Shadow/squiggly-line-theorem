/-
Test-time compute: what more samples buy.

A model can spend more computation on one question in three ways: run more
loops, take more steps before the answer, or draw more samples and combine
them. The loops are in `LoopedNetworks.lean` and the steps in
`Amplification.lean`. This file has the samples: averaged, checked, and voted
on.

The plain English of every proof here is in
`book/notes/connections/test-time-compute.md`.

Theorems:

* `average_of_samples_keeps_the_bias_and_divides_the_noise_by_the_count`,
  `averaging_samples_never_gets_below_the_bias`,
  `doubling_the_samples_halves_the_noise_part`,
  `sample_count_for_a_target_noise_part`: samples that are averaged.
* `chance_that_every_try_fails_is_the_failure_chance_to_the_power_of_tries`,
  `chance_that_every_try_fails_falls_geometrically`,
  `enough_tries_make_failure_as_rare_as_wanted`: tries with an exact checker.
* `majority_of_three_beats_one_sample_exactly_when_one_sample_beats_a_coin`:
  votes.
-/
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Measure.Real
import SquigglyLine.Networks.DoubleDescentNoise

namespace SquigglyLine

open MeasureTheory

/-! ### Samples that are averaged -/

section Averaged

variable {Outcomes : Type*} [MeasurableSpace Outcomes]
  (sampling_distribution : Measure Outcomes)
  [IsProbabilityMeasure sampling_distribution]

/-- **Averaging samples keeps the bias and divides the noise by the count.**
Each sample is the truth, plus a `bias` that every sample shares, plus its own
noise. The noise of a sample has average zero and variance `noise_variance`,
and the noise of two different samples is uncorrelated. Then the expected
squared distance from the average of the samples to the truth is `bias²` plus
`noise_variance` over the number of samples. -/
theorem average_of_samples_keeps_the_bias_and_divides_the_noise_by_the_count
    {Samples : Type*} [Fintype Samples] [DecidableEq Samples] [Nonempty Samples]
    (noise : Outcomes → Samples → ℝ)
    (truth bias : ℝ)
    {noise_variance : ℝ}
    (noise_has_mean :
      ∀ sample, Integrable (fun outcome => noise outcome sample) sampling_distribution)
    (noise_mean_zero :
      ∀ sample, ∫ outcome, noise outcome sample ∂sampling_distribution = 0)
    (products_have_mean :
      ∀ sample other, Integrable (fun outcome => noise outcome sample * noise outcome other)
        sampling_distribution)
    (noise_is_uncorrelated :
      ∀ sample other,
        ∫ outcome, noise outcome sample * noise outcome other ∂sampling_distribution
          = if sample = other then noise_variance else 0) :
    let sample_count : ℝ := Fintype.card Samples
    let average_of_samples : Outcomes → ℝ :=
      fun outcome => (∑ sample, (truth + bias + noise outcome sample)) / sample_count
    ∫ outcome, (average_of_samples outcome - truth) ^ 2 ∂sampling_distribution
      = bias ^ 2 + noise_variance / sample_count := by
  unfold_named_pieces
  have count_is_positive : (0 : ℝ) < Fintype.card Samples := by
    exact_mod_cast Fintype.card_pos
  -- The average of the noise, written as a weighted sum with equal weights.
  let equal_weight : Samples → ℝ := fun _ => 1 / (Fintype.card Samples : ℝ)
  let average_noise : NoiseTerm Outcomes :=
    fun outcome => ∑ sample, equal_weight sample * noise outcome sample
  have miss_is_bias_plus_average_noise :
      (fun outcome =>
          ((∑ sample, (truth + bias + noise outcome sample)) / (Fintype.card Samples : ℝ)
            - truth) ^ 2)
        = fun outcome => (bias + average_noise outcome) ^ 2 := by
    funext outcome
    have sum_splits :
        (∑ sample, (truth + bias + noise outcome sample))
          = (Fintype.card Samples : ℝ) * (truth + bias) + ∑ sample, noise outcome sample := by
      rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
    have average_noise_is_sum_over_count :
        average_noise outcome
          = (∑ sample, noise outcome sample) / (Fintype.card Samples : ℝ) := by
      show (∑ sample, 1 / (Fintype.card Samples : ℝ) * noise outcome sample) = _
      rw [← Finset.mul_sum]
      ring
    rw [sum_splits, average_noise_is_sum_over_count]
    congr 1
    field_simp
    ring
  have average_noise_has_mean : Integrable average_noise sampling_distribution :=
    integrable_finsetSum _ (fun sample _ => (noise_has_mean sample).const_mul _)
  have average_noise_mean_zero :
      ∫ outcome, average_noise outcome ∂sampling_distribution = 0 := by
    show ∫ outcome, (∑ sample, equal_weight sample * noise outcome sample)
      ∂sampling_distribution = 0
    rw [integral_finsetSum _ (fun sample _ => (noise_has_mean sample).const_mul _)]
    apply Finset.sum_eq_zero
    intro sample _
    rw [integral_const_mul, noise_mean_zero, mul_zero]
  have average_noise_sq_is_a_sum_over_pairs :
      (fun outcome => average_noise outcome ^ 2)
        = fun outcome => ∑ sample, ∑ other,
            (equal_weight sample * equal_weight other)
              * (noise outcome sample * noise outcome other) := by
    funext outcome
    show (∑ sample, equal_weight sample * noise outcome sample) ^ 2 = _
    rw [pow_two, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl fun sample _ => Finset.sum_congr rfl fun other _ => ?_
    ring
  have average_noise_sq_has_mean :
      Integrable (fun outcome => average_noise outcome ^ 2) sampling_distribution := by
    rw [average_noise_sq_is_a_sum_over_pairs]
    exact integrable_finsetSum _ (fun sample _ =>
      integrable_finsetSum _ (fun other _ => (products_have_mean sample other).const_mul _))
  have average_noise_mean_square :
      ∫ outcome, average_noise outcome ^ 2 ∂sampling_distribution
        = noise_variance * ∑ sample, equal_weight sample ^ 2 :=
    uncorrelated_label_noise_has_the_same_variance_along_every_direction
      sampling_distribution noise equal_weight products_have_mean noise_is_uncorrelated
  rw [miss_is_bias_plus_average_noise,
    bias_variance sampling_distribution average_noise_has_mean average_noise_sq_has_mean
      average_noise_mean_zero,
    average_noise_mean_square]
  show bias ^ 2 + noise_variance * ∑ _sample : Samples, (1 / (Fintype.card Samples : ℝ)) ^ 2
    = bias ^ 2 + noise_variance / (Fintype.card Samples : ℝ)
  rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]
  field_simp

end Averaged

/-- **Averaging never gets below the bias.** However many samples are averaged,
the error stays at least `bias²`: the part every sample shares. -/
theorem averaging_samples_never_gets_below_the_bias
    {bias noise_variance sample_count : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (sample_count_is_positive : 0 < sample_count) :
    bias ^ 2 ≤ bias ^ 2 + noise_variance / sample_count := by
  have noise_part_is_not_negative : 0 ≤ noise_variance / sample_count :=
    div_nonneg noise_variance_is_not_negative sample_count_is_positive.le
  linarith

/-- **Doubling the samples halves the noise part.** Each halving of the noise
costs as many samples again as have been drawn so far. -/
theorem doubling_the_samples_halves_the_noise_part
    (noise_variance : ℝ)
    {sample_count : ℝ}
    (sample_count_is_positive : 0 < sample_count) :
    noise_variance / (2 * sample_count) = (noise_variance / sample_count) / 2 := by
  field_simp

/-- **How many samples a target needs.** The noise part is at most `target`
exactly when the number of samples is at least `noise_variance / target`. -/
theorem sample_count_for_a_target_noise_part
    {noise_variance sample_count target : ℝ}
    (sample_count_is_positive : 0 < sample_count)
    (target_is_positive : 0 < target) :
    noise_variance / sample_count ≤ target ↔ noise_variance / target ≤ sample_count := by
  rw [div_le_iff₀ sample_count_is_positive, div_le_iff₀ target_is_positive, mul_comm]

/-! ### Tries with an exact checker -/

section Checked

/-- **The chance that every try fails.** The tries are drawn independently
from the same distribution of answers. The chance that all of them land in the
set of wrong answers is the chance for one try, to the power of the number of
tries. -/
theorem chance_that_every_try_fails_is_the_failure_chance_to_the_power_of_tries
    {Answers : Type*} [MeasurableSpace Answers]
    (answer_distribution : Measure Answers) [IsProbabilityMeasure answer_distribution]
    (wrong_answers : Set Answers)
    (try_count : ℕ) :
    let independent_tries : Measure (Fin try_count → Answers) :=
      Measure.pi (fun _ => answer_distribution)
    let every_try_fails : Set (Fin try_count → Answers) :=
      Set.pi Set.univ (fun _ => wrong_answers)
    independent_tries.real every_try_fails
      = (answer_distribution.real wrong_answers) ^ try_count := by
  unfold_named_pieces
  simp [Measure.real, Measure.pi_pi, ENNReal.toReal_pow]

/-- **The chance that every try fails falls geometrically.** With a chance
`success_chance` for one try, the chance that `try_count` tries all fail is at
most `exp (-(try_count × success_chance))`. -/
theorem chance_that_every_try_fails_falls_geometrically
    {success_chance : ℝ}
    (success_chance_is_at_most_one : success_chance ≤ 1)
    (try_count : ℕ) :
    (1 - success_chance) ^ try_count ≤ Real.exp (-(try_count * success_chance)) := by
  have one_try : 1 - success_chance ≤ Real.exp (-success_chance) := by
    have tangent := Real.add_one_le_exp (-success_chance)
    linarith
  calc (1 - success_chance) ^ try_count
      ≤ Real.exp (-success_chance) ^ try_count :=
        pow_le_pow_left₀ (by linarith) one_try try_count
    _ = Real.exp (-(try_count * success_chance)) := by
        rw [← Real.exp_nat_mul]
        congr 1
        ring

/-- **Enough tries make failure as rare as wanted.** With at least
`log (1 / allowed_failure) / success_chance` tries, the chance that every try
fails is at most `allowed_failure`. The count grows with the logarithm of
`1 / allowed_failure`, and with one over the chance of a single try. -/
theorem enough_tries_make_failure_as_rare_as_wanted
    {success_chance allowed_failure : ℝ}
    (success_chance_is_positive : 0 < success_chance)
    (success_chance_is_at_most_one : success_chance ≤ 1)
    (allowed_failure_is_positive : 0 < allowed_failure)
    (try_count : ℕ)
    (enough_tries : Real.log (1 / allowed_failure) / success_chance ≤ try_count) :
    (1 - success_chance) ^ try_count ≤ allowed_failure := by
  have log_is_covered : Real.log (1 / allowed_failure) ≤ try_count * success_chance :=
    (div_le_iff₀ success_chance_is_positive).mp enough_tries
  calc (1 - success_chance) ^ try_count
      ≤ Real.exp (-(try_count * success_chance)) :=
        chance_that_every_try_fails_falls_geometrically success_chance_is_at_most_one try_count
    _ ≤ Real.exp (-Real.log (1 / allowed_failure)) :=
        Real.exp_le_exp.mpr (by linarith)
    _ = allowed_failure := by
        rw [one_div, Real.log_inv, neg_neg, Real.exp_log allowed_failure_is_positive]

end Checked

/-! ### Votes -/

/-- **A vote of three helps exactly when one sample beats a coin.** Each of
three independent samples is right with chance `right_chance`. The majority is
right when all three are, or exactly two are: a chance of
`p³ + 3 p² (1 - p)`. That is more than `p` exactly when `p` is above one half.
(Lean checks the comparison; the count of the cases is by hand.) -/
theorem majority_of_three_beats_one_sample_exactly_when_one_sample_beats_a_coin
    {right_chance : ℝ}
    (right_chance_is_positive : 0 < right_chance)
    (right_chance_is_below_one : right_chance < 1) :
    let majority_right_chance :=
      right_chance ^ 3 + 3 * right_chance ^ 2 * (1 - right_chance)
    right_chance < majority_right_chance ↔ 1 / 2 < right_chance := by
  unfold_named_pieces
  have gain_factors :
      right_chance ^ 3 + 3 * right_chance ^ 2 * (1 - right_chance) - right_chance
        = right_chance * (1 - right_chance) * (2 * right_chance - 1) := by
    ring
  have room_is_positive : 0 < right_chance * (1 - right_chance) :=
    mul_pos right_chance_is_positive (by linarith)
  constructor
  · intro vote_is_better
    have gain_is_positive :
        0 < right_chance * (1 - right_chance) * (2 * right_chance - 1) := by
      rw [← gain_factors]
      linarith
    by_contra not_better_than_a_coin
    have last_factor_is_not_positive : 2 * right_chance - 1 ≤ 0 := by linarith
    have gain_is_not_positive :
        right_chance * (1 - right_chance) * (2 * right_chance - 1) ≤ 0 :=
      mul_nonpos_of_nonneg_of_nonpos room_is_positive.le last_factor_is_not_positive
    linarith
  · intro better_than_a_coin
    have gain_is_positive :
        0 < right_chance * (1 - right_chance) * (2 * right_chance - 1) :=
      mul_pos room_is_positive (by linarith)
    rw [← gain_factors] at gain_is_positive
    linarith

end SquigglyLine
