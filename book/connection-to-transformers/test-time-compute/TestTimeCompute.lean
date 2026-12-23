/-
Test-time compute: what more samples buy.

A model can spend more computation on one question in three ways: run more
loops, take more steps before the answer, or draw more samples and combine
them. The loops are in `../looped-transformers/LoopedNetworks.lean` and the steps in
`../../connection-to-double-descent/amplification/Amplification.lean`. This file has the samples: averaged, checked, and voted
on.

The plain English of every proof here is in
`book/connection-to-transformers/test-time-compute/README.md`.

Theorems:

* `averaging_correlated_samples_stalls_at_the_shared_part`,
  `average_of_samples_keeps_the_bias_and_divides_the_noise_by_the_count`,
  `averaging_samples_never_gets_below_the_bias`,
  `doubling_the_samples_halves_the_noise_part`,
  `sample_count_for_a_target_noise_part`: samples that are averaged.
* `chance_that_every_try_fails_is_the_failure_chance_to_the_power_of_tries`,
  `chance_that_every_try_fails_falls_geometrically`,
  `enough_tries_make_failure_as_rare_as_wanted`,
  `questions_of_mixed_difficulty_fail_more_often_than_the_average_chance_says`:
  tries with an exact checker.
* `majority_of_three_beats_one_sample_exactly_when_one_sample_beats_a_coin`:
  votes.
-/
import Mathlib.Analysis.MeanInequalitiesPow
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.MeasureTheory.Measure.Real
import «connection-to-double-descent».«double-descent».DoubleDescentNoise

namespace SquigglyLine

open MeasureTheory

/-! ### Samples that are averaged -/

section Averaged

variable {Outcomes : Type*} [MeasurableSpace Outcomes]
  (sampling_distribution : Measure Outcomes)
  [IsProbabilityMeasure sampling_distribution]

/-- **Averaging correlated samples stalls at the shared part.** Each sample is
the truth, plus a `bias` that every sample shares, plus its own noise of
average zero and variance `noise_variance`. The noise of two different samples
has the share `shared_share` of that variance in common. Then the expected
squared distance from the average of the samples to the truth is `bias²` plus
`noise_variance × (shared_share + (1 - shared_share) / count)`. More samples
remove only the part that is not shared. -/
theorem averaging_correlated_samples_stalls_at_the_shared_part
    {Samples : Type*} [Fintype Samples] [DecidableEq Samples] [Nonempty Samples]
    (noise : Outcomes → Samples → ℝ)
    (truth bias : ℝ)
    {noise_variance shared_share : ℝ}
    (noise_has_mean :
      ∀ sample, Integrable (fun outcome => noise outcome sample)
          sampling_distribution)
    (noise_mean_zero :
      ∀ sample, ∫ outcome, noise outcome sample ∂sampling_distribution = 0)
    (products_have_mean :
      ∀ sample other, Integrable
          (fun outcome => noise outcome sample * noise outcome other)
        sampling_distribution)
    (noise_is_correlated :
      ∀ sample other,
        ∫ outcome, noise outcome sample * noise outcome other
            ∂sampling_distribution
          = if sample = other then noise_variance
              else shared_share * noise_variance) :
    let sample_count : ℝ := Fintype.card Samples
    let average_of_samples : Outcomes → ℝ :=
      fun outcome => (∑ sample, (truth + bias + noise outcome sample)) / sample_count
    ∫ outcome, (average_of_samples outcome - truth) ^ 2 ∂sampling_distribution
      = bias ^ 2
        + noise_variance * (shared_share + (1 - shared_share) / sample_count) := by
  unfold_named_pieces
  have count_is_positive : (0 : ℝ) < Fintype.card Samples := by
    exact_mod_cast Fintype.card_pos
  -- Idea: the miss is the bias plus the average of the noise. The bias gives
  -- `bias²`. The square of the average noise is a sum over pairs of samples,
  -- and a pair of two different samples shares `shared_share` of the variance.
  -- The average of the noise.
  let average_noise : NoiseTerm Outcomes :=
    fun outcome =>
      ∑ sample, 1 / (Fintype.card Samples : ℝ) * noise outcome sample
  have miss_is_bias_plus_average_noise :
      (fun outcome =>
          ((∑ sample, (truth + bias + noise outcome sample))
              / (Fintype.card Samples : ℝ)
            - truth) ^ 2)
        = fun outcome => (bias + average_noise outcome) ^ 2 := by
    funext outcome
    have sum_splits :
        (∑ sample, (truth + bias + noise outcome sample))
          = (Fintype.card Samples : ℝ) * (truth + bias)
            + ∑ sample, noise outcome sample := by
      rw [Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
        nsmul_eq_mul]
    have average_noise_is_sum_over_count :
        average_noise outcome
          = (∑ sample, noise outcome sample)
            / (Fintype.card Samples : ℝ) := by
      show (∑ sample,
        1 / (Fintype.card Samples : ℝ) * noise outcome sample) = _
      rw [← Finset.mul_sum]
      ring
    rw [sum_splits, average_noise_is_sum_over_count]
    congr 1
    field_simp
    ring
  have average_noise_has_mean :
      Integrable average_noise sampling_distribution :=
    integrable_finsetSum _
      (fun sample _ => (noise_has_mean sample).const_mul _)
  have average_noise_mean_zero :
      ∫ outcome, average_noise outcome ∂sampling_distribution = 0 := by
    show ∫ outcome,
        (∑ sample, 1 / (Fintype.card Samples : ℝ) * noise outcome sample)
      ∂sampling_distribution = 0
    rw [integral_finsetSum _
      (fun sample _ => (noise_has_mean sample).const_mul _)]
    apply Finset.sum_eq_zero
    intro sample _
    rw [integral_const_mul, noise_mean_zero, mul_zero]
  -- The square of the average noise is a sum over all pairs of samples.
  have average_noise_sq_is_a_sum_over_pairs :
      (fun outcome => average_noise outcome ^ 2)
        = fun outcome => ∑ sample, ∑ other,
            (1 / (Fintype.card Samples : ℝ)) ^ 2
              * (noise outcome sample * noise outcome other) := by
    funext outcome
    show (∑ sample,
      1 / (Fintype.card Samples : ℝ) * noise outcome sample) ^ 2 = _
    rw [pow_two, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl fun sample _ =>
      Finset.sum_congr rfl fun other _ => ?_
    ring
  have average_noise_sq_has_mean :
      Integrable (fun outcome => average_noise outcome ^ 2)
        sampling_distribution := by
    rw [average_noise_sq_is_a_sum_over_pairs]
    exact integrable_finsetSum _ (fun sample _ =>
      integrable_finsetSum _ (fun other _ =>
        (products_have_mean sample other).const_mul _))
  -- A pair of the same sample counts the variance, a pair of two samples the
  -- shared part.
  have each_pair : ∀ sample other : Samples,
      (1 / (Fintype.card Samples : ℝ)) ^ 2
          * (if sample = other then noise_variance
              else shared_share * noise_variance)
        = (1 / (Fintype.card Samples : ℝ)) ^ 2
            * (shared_share * noise_variance)
          + (if sample = other
              then (1 / (Fintype.card Samples : ℝ)) ^ 2
                * ((1 - shared_share) * noise_variance)
              else 0) := by
    intro sample other
    split_ifs <;> ring
  have average_noise_mean_square :
      ∫ outcome, average_noise outcome ^ 2 ∂sampling_distribution
        = noise_variance
          * (shared_share
            + (1 - shared_share) / (Fintype.card Samples : ℝ)) := by
    rw [average_noise_sq_is_a_sum_over_pairs,
      integral_finsetSum _ fun sample _ =>
        integrable_finsetSum _ fun other _ =>
          (products_have_mean sample other).const_mul _]
    have inner_integral : ∀ sample : Samples,
        ∫ outcome, (∑ other, (1 / (Fintype.card Samples : ℝ)) ^ 2
            * (noise outcome sample * noise outcome other))
            ∂sampling_distribution
          = ∑ other, ((1 / (Fintype.card Samples : ℝ)) ^ 2
                * (shared_share * noise_variance)
              + (if sample = other
                  then (1 / (Fintype.card Samples : ℝ)) ^ 2
                    * ((1 - shared_share) * noise_variance)
                  else 0)) := by
      intro sample
      rw [integral_finsetSum _ fun other _ =>
        (products_have_mean sample other).const_mul _]
      refine Finset.sum_congr rfl fun other _ => ?_
      rw [integral_const_mul, noise_is_correlated, each_pair]
    simp_rw [inner_integral, Finset.sum_add_distrib, Finset.sum_ite_eq,
      Finset.mem_univ, ite_true, Finset.sum_const, Finset.card_univ,
      nsmul_eq_mul]
    field_simp
  rw [miss_is_bias_plus_average_noise,
    bias_variance sampling_distribution average_noise_has_mean
      average_noise_sq_has_mean average_noise_mean_zero,
    average_noise_mean_square]

/-- **Averaging samples keeps the bias and divides the noise by the count.**
The case where the noise of two different samples is uncorrelated: the expected
squared distance from the average of the samples to the truth is `bias²` plus
`noise_variance` over the number of samples. -/
theorem average_of_samples_keeps_the_bias_and_divides_the_noise_by_the_count
    {Samples : Type*} [Fintype Samples] [DecidableEq Samples] [Nonempty Samples]
    (noise : Outcomes → Samples → ℝ)
    (truth bias : ℝ)
    {noise_variance : ℝ}
    (noise_has_mean :
      ∀ sample, Integrable (fun outcome => noise outcome sample)
          sampling_distribution)
    (noise_mean_zero :
      ∀ sample, ∫ outcome, noise outcome sample ∂sampling_distribution = 0)
    (products_have_mean :
      ∀ sample other, Integrable
          (fun outcome => noise outcome sample * noise outcome other)
        sampling_distribution)
    (noise_is_uncorrelated :
      ∀ sample other,
        ∫ outcome, noise outcome sample * noise outcome other
            ∂sampling_distribution
          = if sample = other then noise_variance else 0) :
    let sample_count : ℝ := Fintype.card Samples
    let average_of_samples : Outcomes → ℝ :=
      fun outcome => (∑ sample, (truth + bias + noise outcome sample)) / sample_count
    ∫ outcome, (average_of_samples outcome - truth) ^ 2 ∂sampling_distribution
      = bias ^ 2 + noise_variance / sample_count := by
  unfold_named_pieces
  -- Idea: this is the general case with `shared_share = 0`.
  have nothing_is_shared :
      ∀ sample other,
        ∫ outcome, noise outcome sample * noise outcome other
            ∂sampling_distribution
          = if sample = other then noise_variance else 0 * noise_variance := by
    intro sample other
    rw [noise_is_uncorrelated, zero_mul]
  have general_case :
      ∫ outcome,
          ((∑ sample, (truth + bias + noise outcome sample))
              / (Fintype.card Samples : ℝ)
            - truth) ^ 2 ∂sampling_distribution
        = bias ^ 2
          + noise_variance * (0 + (1 - 0) / (Fintype.card Samples : ℝ)) :=
    averaging_correlated_samples_stalls_at_the_shared_part
      sampling_distribution noise truth bias noise_has_mean noise_mean_zero
      products_have_mean nothing_is_shared
  rw [general_case]
  ring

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
    noise_variance / (2 * sample_count)
        = (noise_variance / sample_count) / 2 := by
  field_simp

/-- **How many samples a target needs.** The noise part is at most `target`
exactly when the number of samples is at least `noise_variance / target`. -/
theorem sample_count_for_a_target_noise_part
    {noise_variance sample_count target : ℝ}
    (sample_count_is_positive : 0 < sample_count)
    (target_is_positive : 0 < target) :
    noise_variance / sample_count ≤ target
        ↔ noise_variance / target ≤ sample_count := by
  -- Multiplying out, both sides say `noise_variance ≤ target * sample_count`.
  rw [div_le_iff₀ sample_count_is_positive, div_le_iff₀ target_is_positive,
    mul_comm]

/-! ### Tries with an exact checker -/

section Checked

/-- **The chance that every try fails.** The tries are drawn independently
from the same distribution of answers. The chance that all of them land in the
set of wrong answers is the chance for one try, to the power of the number of
tries. -/
theorem chance_that_every_try_fails_is_the_failure_chance_to_the_power_of_tries
    {Answers : Type*} [MeasurableSpace Answers]
    (answer_distribution : Measure Answers) [IsProbabilityMeasure
        answer_distribution]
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
    (1 - success_chance) ^ try_count
        ≤ Real.exp (-(try_count * success_chance)) := by
  -- Idea: `1 - x ≤ exp (-x)` (the tangent line of `exp` at 0), raised to the
  -- power `try_count`.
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
    (enough_tries : Real.log (1 / allowed_failure) / success_chance
        ≤ try_count) :
    (1 - success_chance) ^ try_count ≤ allowed_failure := by
  -- Idea: the chance is at most `exp (-(try_count × success_chance))`, and the
  -- assumed count makes that at most `exp (-log (1 / allowed_failure))`, which
  -- is `allowed_failure`.
  have log_is_covered :
      Real.log (1 / allowed_failure) ≤ try_count * success_chance :=
    (div_le_iff₀ success_chance_is_positive).mp enough_tries
  calc (1 - success_chance) ^ try_count
      ≤ Real.exp (-(try_count * success_chance)) :=
        chance_that_every_try_fails_falls_geometrically
          success_chance_is_at_most_one try_count
    _ ≤ Real.exp (-Real.log (1 / allowed_failure)) :=
        Real.exp_le_exp.mpr (by linarith)
    _ = allowed_failure := by
        rw [one_div, Real.log_inv, neg_neg,
          Real.exp_log allowed_failure_is_positive]

/-- **Questions of mixed difficulty fail more often than the average chance
says.** Each question has its own chance of success for one try. The share of
questions on which `try_count` tries all fail is at least what the average
chance would give: the easy questions are solved early and the hard ones stay.
(This is the convexity of the power, Jensen's inequality.) -/
theorem questions_of_mixed_difficulty_fail_more_often_than_the_average_chance_says
    {Questions : Type*} [Fintype Questions] [Nonempty Questions]
    (success_chance : Questions → ℝ)
    (chances_are_at_most_one : ∀ question, success_chance question ≤ 1)
    (try_count : ℕ) :
    let question_count : ℝ := Fintype.card Questions
    let average_chance := (∑ question, success_chance question) / question_count
    let share_of_questions_still_failed :=
      (∑ question, (1 - success_chance question) ^ try_count) / question_count
    (1 - average_chance) ^ try_count ≤ share_of_questions_still_failed := by
  unfold_named_pieces
  have count_is_positive : (0 : ℝ) < Fintype.card Questions := by
    exact_mod_cast Fintype.card_pos
  -- Idea: Jensen's inequality for the power `try_count`, with the equal
  -- weights `1 / question_count` on the failure chances `1 - success_chance`.
  have power_of_the_mean_is_at_most_the_mean_of_the_powers :=
    Real.pow_arith_mean_le_arith_mean_pow Finset.univ
      (fun _ : Questions => 1 / (Fintype.card Questions : ℝ))
      (fun question => 1 - success_chance question)
      (fun _ _ => by positivity)
      (by rw [Finset.sum_const, Finset.card_univ, nsmul_eq_mul]; field_simp)
      (fun question _ => by linarith [chances_are_at_most_one question])
      try_count
  have mean_of_the_failure_chances :
      (∑ question : Questions,
          1 / (Fintype.card Questions : ℝ) * (1 - success_chance question))
        = 1 - (∑ question, success_chance question)
            / (Fintype.card Questions : ℝ) := by
    rw [← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_const,
      Finset.card_univ, nsmul_eq_mul]
    field_simp
  have mean_of_the_powers :
      (∑ question : Questions,
          1 / (Fintype.card Questions : ℝ)
            * (1 - success_chance question) ^ try_count)
        = (∑ question, (1 - success_chance question) ^ try_count)
            / (Fintype.card Questions : ℝ) := by
    rw [← Finset.mul_sum]
    ring
  rw [mean_of_the_failure_chances, mean_of_the_powers]
    at power_of_the_mean_is_at_most_the_mean_of_the_powers
  exact power_of_the_mean_is_at_most_the_mean_of_the_powers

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
  -- Idea: the gain of the majority over one sample factors as
  -- `p (1 - p) (2 p - 1)`, which is positive exactly when `p > 1 / 2`.
  have gain_factors :
      right_chance ^ 3 + 3 * right_chance ^ 2 * (1 - right_chance)
          - right_chance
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
      mul_nonpos_of_nonneg_of_nonpos room_is_positive.le
        last_factor_is_not_positive
    linarith
  · intro better_than_a_coin
    have gain_is_positive :
        0 < right_chance * (1 - right_chance) * (2 * right_chance - 1) :=
      mul_pos room_is_positive (by linarith)
    rw [← gain_factors] at gain_is_positive
    linarith

end SquigglyLine
