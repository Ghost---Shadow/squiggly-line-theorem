/-
Why a flat place can mean a small gap: the PAC-Bayes bound.

This is the standard bound (McAllester; in this form Catoni and Alquier). It is
about a model whose weights are drawn at random around the trained ones.
`prior` is the law of the weights chosen before seeing the data, `posterior`
the law chosen after. The bound has three parts.

* **Change of measure**
  (`the_mean_of_a_score_is_at_most_the_divergence_plus_the_log_mean_exponential`):
  the mean of any score under the posterior is at most the Kullback-Leibler
  divergence from the prior plus the log of the mean exponential of the score
  under the prior.
* **The gap of one setting of the weights is small in the exponential mean**
  (`the_gap_of_an_average_of_independent_bounded_losses_is_sub_gaussian`): for
  `n` independent examples and a loss between 0 and 1.
* **So with probability at least `1 − δ` over the data, for every posterior at
  once** (`for_every_posterior_at_once_the_mean_gap_is_bounded_by_the_divergence`),
  the mean gap is at most `(divergence + log (1/δ)) / λ + λ / (8 n)`.

A flat place is one where the training loss of the randomly shifted weights is
close to the training loss at the weights themselves, and a fit near the start
is one with a small divergence. The bound turns the two into a small test loss
of the randomly shifted model.
-/
import Mathlib.InformationTheory.KullbackLeibler.Basic
import Mathlib.Probability.Moments.SubGaussian
import Mathlib.Probability.Independence.Basic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace PacBayes

open MeasureTheory ProbabilityTheory InformationTheory Real

section ChangeOfMeasure

variable {Weights : Type*} [MeasurableSpace Weights]

/-- **The mean of a score is at most the divergence plus the log mean
exponential** (the Donsker-Varadhan inequality). -/
theorem the_mean_of_a_score_is_at_most_the_divergence_plus_the_log_mean_exponential
    (posterior prior : Measure Weights)
    [IsProbabilityMeasure posterior] [IsProbabilityMeasure prior]
    (score : Weights → ℝ)
    (the_posterior_lives_on_the_prior : posterior ≪ prior)
    (the_divergence_is_finite : Integrable (llr posterior prior) posterior)
    (the_score_has_a_mean : Integrable score posterior)
    (the_exponential_has_a_mean : Integrable (fun weights => exp (score weights)) prior) :
    let mean_score := ∫ weights, score weights ∂posterior
    let divergence := (klDiv posterior prior).toReal
    let log_mean_exponential := log (∫ weights, exp (score weights) ∂prior)
    mean_score ≤ divergence + log_mean_exponential := by
  unfold_named_pieces
  have tilted_is_probability : IsProbabilityMeasure (prior.tilted score) :=
    isProbabilityMeasure_tilted the_exponential_has_a_mean
  have on_the_tilted : posterior ≪ prior.tilted score :=
    the_posterior_lives_on_the_prior.trans
      (absolutelyContinuous_tilted the_exponential_has_a_mean)
  have integrable_on_the_tilted : Integrable (llr posterior (prior.tilted score)) posterior :=
    integrable_llr_tilted_right the_posterior_lives_on_the_prior the_score_has_a_mean
      the_divergence_is_finite the_exponential_has_a_mean
  have divergence_is_the_mean := toReal_klDiv_of_measure_eq the_posterior_lives_on_the_prior
    (by simp : posterior Set.univ = prior Set.univ)
  have tilted_divergence_is_the_mean := toReal_klDiv_of_measure_eq on_the_tilted
    (by simp : posterior Set.univ = (prior.tilted score) Set.univ)
  have tilted_divergence_nonneg : 0 ≤ (klDiv posterior (prior.tilted score)).toReal :=
    ENNReal.toReal_nonneg
  rw [tilted_divergence_is_the_mean,
    integral_llr_tilted_right the_posterior_lives_on_the_prior the_score_has_a_mean
      the_exponential_has_a_mean the_divergence_is_finite] at tilted_divergence_nonneg
  rw [divergence_is_the_mean]
  linarith

end ChangeOfMeasure

section Examples

variable {Example : Type*} [MeasurableSpace Example]

/-- **The gap of an average of independent bounded losses is sub-Gaussian.** The
gap is the mean loss on a new example minus the average loss on `count` drawn
examples. -/
theorem the_gap_of_an_average_of_independent_bounded_losses_is_sub_gaussian
    (data_law : Measure Example) [IsProbabilityMeasure data_law]
    (loss : Example → ℝ)
    (loss_is_measurable : Measurable loss)
    (loss_is_between_zero_and_one : ∀ an_example, loss an_example ∈ Set.Icc (0 : ℝ) 1)
    {count : ℕ}
    (count_pos : 0 < count) :
    let sample_law := Measure.pi fun _ : Fin count => data_law
    let test_loss := ∫ an_example, loss an_example ∂data_law
    let gap := fun sample : Fin count → Example =>
      test_loss - (∑ index, loss (sample index)) / count
    ∀ rate : ℝ, Integrable (fun sample => exp (rate * gap sample)) sample_law
      ∧ ∫ sample, exp (rate * gap sample) ∂sample_law ≤ exp (rate ^ 2 / (8 * count)) := by
  unfold_named_pieces
  intro rate
  have one_example : HasSubgaussianMGF
      (fun an_example => -(loss an_example - ∫ other, loss other ∂data_law))
      ((‖(1 : ℝ) - 0‖₊ / 2) ^ 2) data_law :=
    (hasSubgaussianMGF_of_mem_Icc loss_is_measurable.aemeasurable
      (Filter.Eventually.of_forall loss_is_between_zero_and_one)).neg
  set term := fun an_example => -(loss an_example - ∫ other, loss other ∂data_law) with term_def
  have term_is_measurable : Measurable term := by
    rw [term_def]
    exact (loss_is_measurable.sub_const _).neg
  have independent : iIndepFun (fun (index : Fin count) (sample : Fin count → Example) =>
      term (sample index)) (Measure.pi fun _ : Fin count => data_law) :=
    iIndepFun_pi fun _ => term_is_measurable.aemeasurable
  have each : ∀ index ∈ (Finset.univ : Finset (Fin count)),
      HasSubgaussianMGF (fun sample : Fin count → Example => term (sample index))
        ((‖(1 : ℝ) - 0‖₊ / 2) ^ 2) (Measure.pi fun _ : Fin count => data_law) := by
    intro index _
    refine HasSubgaussianMGF.of_map (Y := fun sample : Fin count → Example => sample index)
      (X := term) (measurable_pi_apply index).aemeasurable ?_
    rw [(measurePreserving_eval (fun _ : Fin count => data_law) index).map_eq]
    exact one_example
  have total := HasSubgaussianMGF.sum_of_iIndepFun independent each
  have averaged := total.const_mul ((count : ℝ)⁻¹)
  have count_ne : (count : ℝ) ≠ 0 := by exact_mod_cast count_pos.ne'
  have the_average_is_the_gap : (fun sample : Fin count → Example =>
        (count : ℝ)⁻¹ * ∑ index, term (sample index))
      = fun sample => (∫ an_example, loss an_example ∂data_law)
          - (∑ index, loss (sample index)) / count := by
    funext sample
    simp only [term_def, neg_sub, Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul]
    field_simp
  rw [the_average_is_the_gap] at averaged
  refine ⟨averaged.integrable_exp_mul rate, ?_⟩
  refine (averaged.mgf_le rate).trans_eq ?_
  congr 1
  have half : ((‖(1 : ℝ) - 0‖₊ / 2) ^ 2 : NNReal) = 1 / 4 := by
    rw [sub_zero, nnnorm_one]
    norm_num
  rw [half, Finset.sum_const, Finset.card_univ, Fintype.card_fin]
  change (count : ℝ)⁻¹ ^ 2 * ((count • (1 / 4 : NNReal) : NNReal) : ℝ) * rate ^ 2 / 2
    = rate ^ 2 / (8 * count)
  rw [nsmul_eq_mul]
  push_cast
  field_simp
  ring

end Examples

section Bound

variable {Weights Sample : Type*} [MeasurableSpace Weights] [MeasurableSpace Sample]

/-- **For every posterior at once, the mean gap is bounded by the divergence.**
`gap sample weights` is the test loss minus the training loss. The hypothesis on
one setting of the weights is what
`the_gap_of_an_average_of_independent_bounded_losses_is_sub_gaussian` gives. -/
theorem for_every_posterior_at_once_the_mean_gap_is_bounded_by_the_divergence
    (sample_law : Measure Sample) [IsProbabilityMeasure sample_law]
    (prior : Measure Weights) [IsProbabilityMeasure prior]
    (gap : Sample → Weights → ℝ)
    (gap_is_measurable : Measurable (Function.uncurry gap))
    (gap_is_at_most_one : ∀ sample weights, |gap sample weights| ≤ 1)
    {count rate failure : ℝ}
    (rate_pos : 0 < rate)
    (failure_pos : 0 < failure)
    (each_gap_is_sub_gaussian : ∀ weights,
      ∫ sample, exp (rate * gap sample weights) ∂sample_law ≤ exp (rate ^ 2 / (8 * count))) :
    let the_bound_holds_for := fun (sample : Sample) =>
      ∀ posterior : Measure Weights, IsProbabilityMeasure posterior → posterior ≪ prior →
        Integrable (llr posterior prior) posterior →
        ∫ weights, gap sample weights ∂posterior
          ≤ ((klDiv posterior prior).toReal + log (1 / failure)) / rate + rate / (8 * count)
    sample_law.real {sample | ¬ the_bound_holds_for sample} ≤ failure := by
  unfold_named_pieces
  set score := fun (sample : Sample) (weights : Weights) => exp (rate * gap sample weights)
    with score_def
  have score_is_measurable : Measurable (Function.uncurry score) :=
    measurable_exp.comp (gap_is_measurable.const_mul rate)
  have score_is_bounded : ∀ sample weights, ‖score sample weights‖ ≤ exp rate := by
    intro sample weights
    rw [score_def, Real.norm_eq_abs, abs_exp, exp_le_exp]
    calc rate * gap sample weights ≤ rate * 1 :=
          mul_le_mul_of_nonneg_left ((le_abs_self _).trans (gap_is_at_most_one _ _)) rate_pos.le
      _ = rate := mul_one rate
  have both : Integrable (Function.uncurry score) (sample_law.prod prior) :=
    Integrable.of_bound score_is_measurable.aestronglyMeasurable (exp rate)
      (Filter.Eventually.of_forall fun pair => score_is_bounded pair.1 pair.2)
  set mean_score := fun sample => ∫ weights, score sample weights ∂prior with mean_score_def
  have mean_score_has_a_mean : Integrable mean_score sample_law := both.integral_prod_left
  have mean_score_pos : ∀ sample, 0 < mean_score sample := by
    intro sample
    exact integral_exp_pos (Integrable.of_bound
      (score_is_measurable.comp measurable_prodMk_left).aestronglyMeasurable (exp rate)
      (Filter.Eventually.of_forall (score_is_bounded sample)))
  have its_mean_is_small : ∫ sample, mean_score sample ∂sample_law
      ≤ exp (rate ^ 2 / (8 * count)) := by
    rw [mean_score_def, integral_integral_swap both]
    refine (integral_mono both.integral_prod_right (integrable_const _)
      each_gap_is_sub_gaussian).trans_eq ?_
    simp
  set threshold := exp (rate ^ 2 / (8 * count)) / failure with threshold_def
  have threshold_pos : 0 < threshold := div_pos (exp_pos _) failure_pos
  have markov := mul_meas_ge_le_integral_of_nonneg
    (Filter.Eventually.of_forall fun sample => (mean_score_pos sample).le)
    mean_score_has_a_mean threshold
  have large_is_rare : sample_law.real {sample | threshold ≤ mean_score sample} ≤ failure := by
    have := markov.trans its_mean_is_small
    rw [threshold_def, div_mul_eq_mul_div, div_le_iff₀ failure_pos] at this
    exact le_of_mul_le_mul_left this (exp_pos _)
  refine le_trans (measureReal_mono (fun sample is_bad => ?_)) large_is_rare
  by_contra is_small
  apply is_bad
  intro posterior posterior_is_probability lives_on divergence_is_finite
  have small : mean_score sample < threshold := not_le.mp is_small
  have gap_has_a_mean : Integrable (fun weights => gap sample weights) posterior :=
    Integrable.of_bound (gap_is_measurable.comp measurable_prodMk_left).aestronglyMeasurable 1
      (Filter.Eventually.of_forall fun weights => gap_is_at_most_one sample weights)
  have change := the_mean_of_a_score_is_at_most_the_divergence_plus_the_log_mean_exponential
    posterior prior (fun weights => rate * gap sample weights) lives_on divergence_is_finite
    (gap_has_a_mean.const_mul rate)
    (Integrable.of_bound (score_is_measurable.comp measurable_prodMk_left).aestronglyMeasurable
      (exp rate) (Filter.Eventually.of_forall (score_is_bounded sample)))
  simp only at change
  rw [integral_const_mul] at change
  have log_small : log (mean_score sample) ≤ rate ^ 2 / (8 * count) + log (1 / failure) := by
    have := log_le_log (mean_score_pos sample) small.le
    rwa [threshold_def, div_eq_mul_one_div, log_mul (exp_pos _).ne' (by positivity),
      log_exp] at this
  have all_together : rate * ∫ weights, gap sample weights ∂posterior
      ≤ (klDiv posterior prior).toReal + (rate ^ 2 / (8 * count) + log (1 / failure)) :=
    change.trans (by gcongr)
  have split : ((klDiv posterior prior).toReal + log (1 / failure)) / rate + rate / (8 * count)
      = ((klDiv posterior prior).toReal + (rate ^ 2 / (8 * count) + log (1 / failure))) / rate := by
    have := rate_pos.ne'
    field_simp
    ring
  rw [split, le_div_iff₀ rate_pos, mul_comm]
  exact all_together

end Bound

end PacBayes

end SquigglyLine
