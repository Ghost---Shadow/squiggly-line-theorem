/-
A rare count, many copies, and a smoothed step.
For the page "Counting: why a model can draw six fingers".

In plain English.

* **Two counts with copies.** The training set holds `m` copies of the count
  `a` and `n` copies of the count `a + gap`. At any input the ideal denoiser
  returns the two counts weighted by copies times bell value.
* **At the rare count.** There the rare bell is 1 and the common bell is
  `exp(-gap² / (2 noise²))`. The output is below half way exactly when the
  common copies, times their bell, outweigh the rare ones:
  `m exp(-gap²/(2 noise²)) > n`, that is `noise > gap / √(2 ln(m/n))`.
* **Half way.** There the two bells are equal and only the copies count: the
  output is `a + gap × n / (m + n)`.
* **Low noise with copies.** If the nearest example is in the data `k` times,
  each of the other `N - k` examples has at most `tail / k` of the weight, so
  the miss is at most `width × (N - k) / k × exp(-margin / (2 noise²))`.
* **The smoothed step.** At zero noise the denoiser is a step at the half-way
  point. Averaged over a bell curve of width `smoothing` around the input it
  is `a + gap × (share of the bell above the half-way point)`, whose slope is
  at most `gap / (smoothing √(2π))`, reached only at the half-way point. If
  `smoothing ≥ gap / √(2π)` the slope is below one except at one point, so
  "output minus input" only falls and there is **one** fixed point, the
  half-way point. If the smoothing is smaller the slope at the middle is above
  one and there are fixed points on both sides too, so "only fixed point" needs
  the condition.

The tighter window of a stack of convolutions, the fifth claim of the same
list, is `convolution_stack_reads_only_its_exact_window` in `Convolution.lean`
and is not repeated here.

Theorems:
* `the_ideal_denoiser_of_two_counts_with_copies_is_a_weighted_average`
* `a_rare_count_is_pulled_below_half_way_exactly_when_the_noise_is_high`
* `half_way_between_two_counts_the_output_is_the_share_of_copies`
* `at_low_noise_the_ideal_denoiser_returns_a_nearest_example_held_several_times`
* `the_smoothed_step_has_one_fixed_point_when_the_smoothing_is_wide`
* `the_smoothed_step_has_three_fixed_points_when_the_smoothing_is_narrow`
-/
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.DerivativeTest
import «connection-to-transformers».«test-time-compute».Averaging

namespace SquigglyLine

open Real MeasureTheory ProbabilityTheory
open scoped NNReal

/-! ### Two counts, with copies -/

section Copies

/-- The training set: `common` copies of the count `count` and `rare` copies of
the count `count + gap`.
Python: `[count] * common + [count + gap] * rare`. -/
def GET_TWO_COUNTS
    (common rare : ℕ)
    (count gap : ℝ) : Fin common ⊕ Fin rare → ℝ :=
  Sum.elim (fun _ => count) (fun _ => count + gap)

/-- The ideal denoiser of the two counts is their average, weighted by copies
times bell value. -/
theorem the_ideal_denoiser_of_two_counts_with_copies_is_a_weighted_average
    (common rare : ℕ)
    (count gap noise_level noisy_input : ℝ) :
    let common_bell := exp (-‖noisy_input - count‖ ^ 2 / (2 * noise_level ^ 2))
    let rare_bell := exp (-‖noisy_input - (count + gap)‖ ^ 2 / (2 * noise_level ^ 2))
    let denoised :=
      DENOISE_IDEALLY noise_level (GET_TWO_COUNTS common rare count gap) noisy_input
    denoised = (common * common_bell * count + rare * rare_bell * (count + gap))
      / (common * common_bell + rare * rare_bell) := by
  intro common_bell rare_bell denoised
  have total :
      ∑ j : Fin common ⊕ Fin rare,
          exp (-‖noisy_input - GET_TWO_COUNTS common rare count gap j‖ ^ 2
            / (2 * noise_level ^ 2))
        = common * common_bell + rare * rare_bell := by
    rw [Fintype.sum_sum_type]
    simp [GET_TWO_COUNTS, common_bell, rare_bell]
  show ∑ i, APPLY_SOFTMAX (fun j =>
        -‖noisy_input - GET_TWO_COUNTS common rare count gap j‖ ^ 2
          / (2 * noise_level ^ 2)) i • GET_TWO_COUNTS common rare count gap i = _
  simp only [APPLY_SOFTMAX, total, smul_eq_mul, Fintype.sum_sum_type]
  simp only [GET_TWO_COUNTS, Sum.elim_inl, Sum.elim_inr, Finset.sum_const,
    Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  simp only [common_bell, rare_bell]
  ring

/-- **At the rare count the output is below half way exactly when the noise is
above `gap / √(2 ln (common / rare))`.** -/
theorem a_rare_count_is_pulled_below_half_way_exactly_when_the_noise_is_high
    {common rare : ℕ}
    (rare_is_present : 0 < rare)
    (rare_is_rarer : rare < common)
    {count gap noise_level : ℝ}
    (gap_pos : 0 < gap)
    (noise_pos : 0 < noise_level) :
    let denoised :=
      DENOISE_IDEALLY noise_level (GET_TWO_COUNTS common rare count gap) (count + gap)
    let half_way := count + gap / 2
    let crossing_noise := gap / √(2 * log (common / rare))
    denoised < half_way ↔ crossing_noise < noise_level := by
  intro denoised half_way crossing_noise
  have rare_real : (0 : ℝ) < rare := by exact_mod_cast rare_is_present
  have common_real : (rare : ℝ) < common := by exact_mod_cast rare_is_rarer
  have common_pos : (0 : ℝ) < common := rare_real.trans common_real
  have log_pos : 0 < log (common / rare) :=
    Real.log_pos ((one_lt_div rare_real).mpr common_real)
  set bell := exp (-gap ^ 2 / (2 * noise_level ^ 2)) with bell_def
  have bell_pos : 0 < bell := exp_pos _
  have value : denoised
      = (common * bell * count + rare * (count + gap)) / (common * bell + rare) := by
    have formula :=
      the_ideal_denoiser_of_two_counts_with_copies_is_a_weighted_average
        common rare count gap noise_level (count + gap)
    simp only at formula
    have far : -‖count + gap - count‖ ^ 2 / (2 * noise_level ^ 2)
        = -gap ^ 2 / (2 * noise_level ^ 2) := by
      rw [add_sub_cancel_left, Real.norm_eq_abs, sq_abs]
    have near : -‖count + gap - (count + gap)‖ ^ 2 / (2 * noise_level ^ 2) = 0 := by
      simp
    rw [far, near, exp_zero, mul_one] at formula
    exact formula
  have weights_pos : 0 < common * bell + rare := by positivity
  have below_iff_rare_outweighed : denoised < half_way ↔ (rare : ℝ) < common * bell := by
    rw [value, div_lt_iff₀ weights_pos]
    show common * bell * count + rare * (count + gap)
        < (count + gap / 2) * (common * bell + rare) ↔ _
    constructor
    · intro below
      by_contra not_below
      have := mul_le_mul_of_nonneg_left (not_lt.mp not_below) (half_pos gap_pos).le
      nlinarith
    · intro below
      have := mul_lt_mul_of_pos_left below (half_pos gap_pos)
      nlinarith
  have outweighed_iff_log : (rare : ℝ) < common * bell
      ↔ gap ^ 2 / (2 * noise_level ^ 2) < log (common / rare) := by
    have first : (rare : ℝ) < common * bell ↔ (rare : ℝ) / common < bell := by
      rw [div_lt_iff₀' common_pos]
    have second : (rare : ℝ) / common < bell
        ↔ log (rare / common) < -gap ^ 2 / (2 * noise_level ^ 2) := by
      rw [bell_def, Real.log_lt_iff_lt_exp (div_pos rare_real common_pos)]
    have third : log ((rare : ℝ) / common) = -log (common / rare) := by
      rw [← Real.log_inv, inv_div]
    rw [first, second, third, neg_div, neg_lt_neg_iff]
  have log_iff_noise : gap ^ 2 / (2 * noise_level ^ 2) < log (common / rare)
      ↔ crossing_noise < noise_level := by
    have root_pos : 0 < √(2 * log (common / rare)) := by positivity
    have squares : gap < noise_level * √(2 * log (common / rare))
        ↔ gap ^ 2 < (noise_level * √(2 * log (common / rare))) ^ 2 :=
      (pow_lt_pow_iff_left₀ gap_pos.le (by positivity) two_ne_zero).symm
    show _ ↔ gap / √(2 * log (common / rare)) < noise_level
    rw [div_lt_iff₀ root_pos, squares, mul_pow, Real.sq_sqrt (by positivity),
      div_lt_iff₀ (by positivity)]
    constructor <;> intro h <;> nlinarith
  rw [below_iff_rare_outweighed, outweighed_iff_log, log_iff_noise]

/-- **Half way between two counts** the output is the count plus the gap times
the share of the copies that hold the higher count. -/
theorem half_way_between_two_counts_the_output_is_the_share_of_copies
    {common rare : ℕ}
    (some_copies : 0 < common + rare)
    (count gap noise_level : ℝ) :
    let half_way := count + gap / 2
    let denoised :=
      DENOISE_IDEALLY noise_level (GET_TWO_COUNTS common rare count gap) half_way
    denoised = count + gap * rare / (common + rare) := by
  intro half_way denoised
  have formula :=
    the_ideal_denoiser_of_two_counts_with_copies_is_a_weighted_average
      common rare count gap noise_level half_way
  simp only at formula
  have equal_bells : ‖half_way - (count + gap)‖ = ‖half_way - count‖ := by
    rw [show half_way - (count + gap) = -(half_way - count) by
      simp only [half_way]; ring, norm_neg]
  rw [equal_bells] at formula
  have total_ne : (common : ℝ) + rare ≠ 0 := by
    have : (0 : ℝ) < common + rare := by exact_mod_cast some_copies
    exact this.ne'
  have bell_ne := (exp_pos (-‖half_way - count‖ ^ 2 / (2 * noise_level ^ 2))).ne'
  show denoised = _
  rw [show denoised = _ from formula]
  field_simp
  ring

/-- **At low noise with copies.** If every example either is the value `nearest`
or is further from the input by `margin` in squared distance, and `nearest` is
held `copies` times, the miss is at most the width of the data times the other
examples per copy times the tail. -/
theorem at_low_noise_the_ideal_denoiser_returns_a_nearest_example_held_several_times
    {Examples Space : Type*} [Fintype Examples] [Nonempty Examples]
    [NormedAddCommGroup Space] [InnerProductSpace ℝ Space] [DecidableEq Space]
    {examples : Examples → Space}
    {noisy_input nearest : Space}
    {margin noise_level width : ℝ}
    (nearest_is_an_example : ∃ i, examples i = nearest)
    (others_are_further : ∀ j, examples j ≠ nearest →
      ‖noisy_input - nearest‖ ^ 2 + margin ≤ ‖noisy_input - examples j‖ ^ 2)
    (examples_are_within_the_width : ∀ j, ‖examples j - nearest‖ ≤ width) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let copies : ℝ := (Finset.univ.filter fun i => examples i = nearest).card
    let others : ℝ := (Finset.univ.filter fun i => examples i ≠ nearest).card
    let tail := exp (-margin / (2 * noise_level ^ 2))
    ‖denoised - nearest‖ ≤ width * (others / copies * tail) := by
  intro denoised copies others tail
  set score : Examples → ℝ :=
    fun j => -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2) with score_def
  have shares_add_to_one : ∑ i, APPLY_SOFTMAX score i = 1 := softmax_shares_add_to_one score
  have copies_pos : 0 < copies := by
    obtain ⟨i, is_nearest⟩ := nearest_is_an_example
    have : 0 < (Finset.univ.filter fun i => examples i = nearest).card :=
      Finset.card_pos.mpr ⟨i, by simp [is_nearest]⟩
    exact Nat.cast_pos.mpr this
  have width_nonneg : 0 ≤ width := by
    obtain ⟨i, _⟩ := nearest_is_an_example
    exact (norm_nonneg _).trans (examples_are_within_the_width i)
  set nearest_score := -‖noisy_input - nearest‖ ^ 2 / (2 * noise_level ^ 2)
    with nearest_score_def
  have share_bound : ∀ j, examples j ≠ nearest →
      APPLY_SOFTMAX score j ≤ tail / copies := by
    intro j not_nearest
    have denominator_at_least : copies * exp nearest_score ≤ ∑ i, exp (score i) := by
      have over_copies :
          ∑ i ∈ Finset.univ.filter (fun i => examples i = nearest), exp (score i)
            = copies * exp nearest_score := by
        rw [Finset.sum_congr rfl (g := fun _ => exp nearest_score), Finset.sum_const,
          nsmul_eq_mul]
        intro i i_mem
        rw [score_def, nearest_score_def]
        simp only [(Finset.mem_filter.mp i_mem).2]
      rw [← over_copies]
      exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
        fun i _ _ => (exp_pos _).le
    have score_at_most : exp (score j) ≤ exp nearest_score * tail := by
      rw [← exp_add]
      refine exp_le_exp.mpr ?_
      rw [score_def, nearest_score_def]
      simp only
      rw [← add_div]
      exact div_le_div_of_nonneg_right
        (by linarith [others_are_further j not_nearest]) (by positivity)
    have denominator_pos : 0 < ∑ i, exp (score i) :=
      Finset.sum_pos (fun i _ => exp_pos _) Finset.univ_nonempty
    rw [APPLY_SOFTMAX, div_le_div_iff₀ denominator_pos copies_pos]
    calc exp (score j) * copies
        ≤ exp nearest_score * tail * copies :=
          mul_le_mul_of_nonneg_right score_at_most copies_pos.le
      _ = tail * (copies * exp nearest_score) := by ring
      _ ≤ tail * ∑ i, exp (score i) :=
          mul_le_mul_of_nonneg_left denominator_at_least (exp_pos _).le
  have miss_is_pull :
      denoised - nearest = ∑ i, APPLY_SOFTMAX score i • (examples i - nearest) := by
    simp only [smul_sub]
    rw [Finset.sum_sub_distrib, ← Finset.sum_smul, shares_add_to_one, one_smul]
    rfl
  have only_others :
      ∑ i, APPLY_SOFTMAX score i • (examples i - nearest)
        = ∑ i ∈ Finset.univ.filter (fun i => examples i ≠ nearest),
            APPLY_SOFTMAX score i • (examples i - nearest) := by
    refine (Finset.sum_filter_of_ne (p := fun i => examples i ≠ nearest)
      fun i _ term_ne is_nearest => term_ne ?_).symm
    rw [is_nearest, sub_self, smul_zero]
  rw [miss_is_pull, only_others]
  calc ‖∑ i ∈ Finset.univ.filter (fun i => examples i ≠ nearest),
          APPLY_SOFTMAX score i • (examples i - nearest)‖
      ≤ ∑ _i ∈ Finset.univ.filter (fun i => examples i ≠ nearest),
          tail / copies * width := by
        refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun i i_mem => ?_)
        have share_nonneg : 0 ≤ APPLY_SOFTMAX score i :=
          div_nonneg (exp_pos _).le (Finset.sum_nonneg fun _ _ => (exp_pos _).le)
        rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg share_nonneg]
        exact mul_le_mul (share_bound i (Finset.mem_filter.mp i_mem).2)
          (examples_are_within_the_width i) (norm_nonneg _)
          (div_nonneg (exp_pos _).le copies_pos.le)
    _ = width * (others / copies * tail) := by
        rw [Finset.sum_const, nsmul_eq_mul]
        show others * (tail / copies * width) = _
        ring

end Copies

/-! ### The smoothed zero-noise step -/

section SmoothedStep

/-- The zero-noise denoiser of two counts: the nearer of the two.
Python: `count if x <= count + gap / 2 else count + gap`. -/
noncomputable def GET_NEAREST_COUNT_STEP
    (count gap input : ℝ) : ℝ :=
  if count + gap / 2 < input then count + gap else count

/-- The step averaged over a bell curve of width `smoothing` around the input. -/
noncomputable def GET_SMOOTHED_STEP
    (count gap smoothing input : ℝ) : ℝ :=
  ∫ shift, GET_NEAREST_COUNT_STEP count gap (input + shift)
    ∂gaussianReal 0 (smoothing ^ 2).toNNReal

/-- The smoothed step is the count plus the gap times one half plus the area of
the bell from zero to the offset from the half-way point. -/
theorem the_smoothed_step_is_the_area_under_the_bell
    {smoothing : ℝ}
    (smoothing_pos : 0 < smoothing)
    (count gap input : ℝ) :
    let variance := (smoothing ^ 2).toNNReal
    let offset := input - (count + gap / 2)
    GET_SMOOTHED_STEP count gap smoothing input
      = count + gap * (1 / 2 + ∫ y in (0 : ℝ)..offset, gaussianPDFReal 0 variance y) := by
  intro variance offset
  have variance_ne : variance ≠ 0 := by
    simp only [variance, ne_eq, Real.toNNReal_eq_zero, not_le]
    positivity
  set bell := gaussianReal 0 variance with bell_def
  have no_atoms : NullSingletonClass bell := nullSingletonClass_gaussianReal variance_ne
  have integrable : Integrable (gaussianPDFReal 0 variance) := integrable_gaussianPDFReal _ _
  have as_indicator : ∀ shift, GET_NEAREST_COUNT_STEP count gap (input + shift)
      = count + (Set.Ioi (-offset)).indicator (fun _ => gap) shift := by
    intro shift
    unfold GET_NEAREST_COUNT_STEP
    by_cases above : count + gap / 2 < input + shift
    · have member : shift ∈ Set.Ioi (-offset) := by
        show -offset < shift
        simp only [offset]; linarith
      rw [ite_eq_left above, Set.indicator_of_mem member]
    · have absent : shift ∉ Set.Ioi (-offset) := by
        show ¬ -offset < shift
        simp only [offset]; intro h; apply above; linarith
      rw [ite_eq_right above, Set.indicator_of_notMem absent, add_zero]
  have average : GET_SMOOTHED_STEP count gap smoothing input
      = count + gap * bell.real (Set.Ioi (-offset)) := by
    unfold GET_SMOOTHED_STEP
    rw [show (smoothing ^ 2).toNNReal = variance from rfl, ← bell_def]
    simp only [as_indicator]
    rw [integral_add (integrable_const _)
        ((integrable_const gap).indicator measurableSet_Ioi),
      integral_const, integral_indicator_const _ measurableSet_Ioi]
    simp [mul_comm]
  have symmetric : bell.real (Set.Ioi (-offset)) = bell.real (Set.Iio offset) := by
    have mirrored : bell.map (fun x => -x) = bell := by
      rw [bell_def, gaussianReal_map_neg, neg_zero]
    conv_lhs => rw [← mirrored]
    rw [measureReal_def, measureReal_def,
      Measure.map_apply measurable_neg measurableSet_Ioi]
    congr 2
    ext x
    simp
  have area : ∀ edge, bell.real (Set.Iio edge) = ∫ y in Set.Iic edge, gaussianPDFReal 0 variance y := by
    intro edge
    rw [measureReal_def, measure_congr Iio_ae_eq_Iic, bell_def,
      gaussianReal_apply_eq_integral 0 variance_ne,
      ENNReal.toReal_ofReal (integral_nonneg fun y => gaussianPDFReal_nonneg _ _ _)]
  have at_zero : bell.real (Set.Iio 0) = 1 / 2 := by
    have both : bell.real (Set.Iio 0) + bell.real (Set.Ioi 0) = 1 := by
      have split : bell.real (Set.Iio 0) + bell.real (Set.Ici 0) = 1 := by
        rw [← Set.compl_Iio, measureReal_add_measureReal_compl measurableSet_Iio,
          probReal_univ]
      rwa [measureReal_congr (μ := bell) Ioi_ae_eq_Ici]
    have same : bell.real (Set.Ioi 0) = bell.real (Set.Iio 0) := by
      have mirrored : bell.map (fun x => -x) = bell := by
        rw [bell_def, gaussianReal_map_neg, neg_zero]
      conv_lhs => rw [← mirrored]
      rw [measureReal_def, measureReal_def,
        Measure.map_apply measurable_neg measurableSet_Ioi]
      congr 2
      ext x
      simp
    linarith
  have difference :
      (∫ y in Set.Iic offset, gaussianPDFReal 0 variance y)
        - (∫ y in Set.Iic (0 : ℝ), gaussianPDFReal 0 variance y)
        = ∫ y in (0 : ℝ)..offset, gaussianPDFReal 0 variance y :=
    intervalIntegral.integral_Iic_sub_Iic integrable.integrableOn integrable.integrableOn
  rw [← area, ← area, at_zero] at difference
  rw [average, symmetric]
  congr 2
  linarith

/-- The slope of the smoothed step is the gap times the bell at the offset from
the half-way point. -/
theorem the_slope_of_the_smoothed_step_is_the_gap_times_the_bell
    {smoothing : ℝ}
    (smoothing_pos : 0 < smoothing)
    (count gap input : ℝ) :
    let variance := (smoothing ^ 2).toNNReal
    let offset := input - (count + gap / 2)
    HasDerivAt (GET_SMOOTHED_STEP count gap smoothing)
      (gap * gaussianPDFReal 0 variance offset) input := by
  intro variance offset
  have formula : GET_SMOOTHED_STEP count gap smoothing = fun x =>
      count + gap * (1 / 2 + ∫ y in (0 : ℝ)..(x - (count + gap / 2)),
        gaussianPDFReal 0 variance y) :=
    funext fun x => the_smoothed_step_is_the_area_under_the_bell smoothing_pos count gap x
  have continuous_bell : Continuous (gaussianPDFReal 0 variance) := by
    unfold gaussianPDFReal
    fun_prop
  have area : HasDerivAt (fun edge => ∫ y in (0 : ℝ)..edge, gaussianPDFReal 0 variance y)
      (gaussianPDFReal 0 variance offset) offset :=
    intervalIntegral.integral_hasDerivAt_right
      (continuous_bell.intervalIntegrable _ _)
      (continuous_bell.stronglyMeasurableAtFilter _ _) continuous_bell.continuousAt
  have shifted := area.comp input ((hasDerivAt_id input).sub_const (count + gap / 2))
  rw [formula]
  exact (((shifted.const_add (1 / 2)).const_mul gap).const_add count).congr_deriv (by rw [mul_one])

/-- The bell is highest at zero, where it is `1 / (smoothing √(2π))`. -/
theorem the_bell_is_highest_at_zero
    {smoothing : ℝ}
    (smoothing_pos : 0 < smoothing)
    (offset : ℝ) :
    let variance := (smoothing ^ 2).toNNReal
    let peak := (smoothing * √(2 * π))⁻¹
    gaussianPDFReal 0 variance offset ≤ peak
      ∧ (offset ≠ 0 → gaussianPDFReal 0 variance offset < peak)
      ∧ gaussianPDFReal 0 variance 0 = peak := by
  intro variance peak
  have variance_value : (variance : ℝ) = smoothing ^ 2 :=
    Real.coe_toNNReal _ (sq_nonneg _)
  have front : (√(2 * π * variance))⁻¹ = peak := by
    rw [variance_value, Real.sqrt_mul (by positivity), Real.sqrt_sq smoothing_pos.le]
    simp only [peak, mul_comm]
  have peak_pos : 0 < peak := by positivity
  have value : ∀ x, gaussianPDFReal 0 variance x
      = peak * exp (-x ^ 2 / (2 * smoothing ^ 2)) := by
    intro x
    rw [gaussianPDFReal, front, sub_zero, variance_value]
  refine ⟨?_, fun offset_ne => ?_, ?_⟩
  · rw [value]
    refine mul_le_of_le_one_right peak_pos.le (exp_le_one_iff.mpr ?_)
    exact div_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr (sq_nonneg _)) (by positivity)
  · rw [value]
    refine mul_lt_of_lt_one_right peak_pos (exp_lt_one_iff.mpr ?_)
    exact div_neg_of_neg_of_pos (neg_neg_of_pos (by positivity)) (by positivity)
  · rw [value]
    simp

/-- The smoothed step takes its half-way value at the half-way point. -/
theorem the_smoothed_step_fixes_the_half_way_point
    {smoothing : ℝ}
    (smoothing_pos : 0 < smoothing)
    (count gap : ℝ) :
    let half_way := count + gap / 2
    GET_SMOOTHED_STEP count gap smoothing half_way = half_way := by
  intro half_way
  rw [the_smoothed_step_is_the_area_under_the_bell smoothing_pos]
  simp only [half_way, sub_self, intervalIntegral.integral_same, add_zero]
  ring

/-- **A wide smoothing leaves one fixed point.** If the gap is at most
`smoothing √(2π)`, the only input the smoothed step sends to itself is the
half-way point. -/
theorem the_smoothed_step_has_one_fixed_point_when_the_smoothing_is_wide
    {count gap smoothing : ℝ}
    (smoothing_pos : 0 < smoothing)
    (gap_pos : 0 < gap)
    (smoothing_is_wide : gap ≤ smoothing * √(2 * π))
    (input : ℝ) :
    let half_way := count + gap / 2
    GET_SMOOTHED_STEP count gap smoothing input = input ↔ input = half_way := by
  intro half_way
  set move := fun x => GET_SMOOTHED_STEP count gap smoothing x - x with move_def
  have derivative : ∀ x, HasDerivAt move
      (gap * gaussianPDFReal 0 (smoothing ^ 2).toNNReal (x - half_way) - 1) x := fun x =>
    (the_slope_of_the_smoothed_step_is_the_gap_times_the_bell smoothing_pos count gap x).sub
      (hasDerivAt_id x)
  have falls : ∀ x, x ≠ half_way → deriv move x < 0 := by
    intro x x_ne
    rw [(derivative x).deriv, sub_neg]
    have below_peak :=
      (the_bell_is_highest_at_zero smoothing_pos (x - half_way)).2.1 (sub_ne_zero.mpr x_ne)
    refine (mul_lt_mul_of_pos_left below_peak gap_pos).trans_le ?_
    rw [← div_eq_mul_inv, div_le_one (by positivity)]
    exact smoothing_is_wide
  have continuous_move : Continuous move :=
    continuous_iff_continuousAt.mpr fun x => (derivative x).continuousAt
  have falls_above : StrictAntiOn move (Set.Ici half_way) :=
    strictAntiOn_of_deriv_neg (convex_Ici _) continuous_move.continuousOn fun x x_mem => by
      rw [interior_Ici] at x_mem
      exact falls x (ne_of_gt x_mem)
  have falls_below : StrictAntiOn move (Set.Iic half_way) :=
    strictAntiOn_of_deriv_neg (convex_Iic _) continuous_move.continuousOn fun x x_mem => by
      rw [interior_Iic] at x_mem
      exact falls x (ne_of_lt x_mem)
  have at_half_way : move half_way = 0 := by
    rw [move_def]
    exact sub_eq_zero.mpr
      (the_smoothed_step_fixes_the_half_way_point smoothing_pos count gap)
  constructor
  · intro fixed
    have move_zero : move input = 0 := sub_eq_zero.mpr fixed
    rcases lt_trichotomy input half_way with below | at_it | above
    · have := falls_below (Set.mem_Iic.mpr below.le) Set.self_mem_Iic below
      rw [move_zero, at_half_way] at this
      exact absurd this (lt_irrefl _)
    · exact at_it
    · have := falls_above Set.self_mem_Ici (Set.mem_Ici.mpr above.le) above
      rw [move_zero, at_half_way] at this
      exact absurd this (lt_irrefl _)
  · intro is_half_way
    rw [is_half_way]
    exact the_smoothed_step_fixes_the_half_way_point smoothing_pos count gap

/-- The smoothed step stays between the two counts. -/
theorem the_smoothed_step_stays_between_the_counts
    {count gap : ℝ}
    (gap_nonneg : 0 ≤ gap)
    (smoothing input : ℝ) :
    GET_SMOOTHED_STEP count gap smoothing input ∈ Set.Icc count (count + gap) := by
  have between : ∀ x, GET_NEAREST_COUNT_STEP count gap x ∈ Set.Icc count (count + gap) := by
    intro x
    unfold GET_NEAREST_COUNT_STEP
    split
    · exact ⟨by linarith, le_rfl⟩
    · exact ⟨le_rfl, by linarith⟩
  have measurable_step :
      Measurable fun shift => GET_NEAREST_COUNT_STEP count gap (input + shift) :=
    Measurable.ite (measurableSet_lt measurable_const (measurable_const_add input))
      measurable_const measurable_const
  have integrable : Integrable
      (fun shift => GET_NEAREST_COUNT_STEP count gap (input + shift))
      (gaussianReal 0 (smoothing ^ 2).toNNReal) := by
    refine Integrable.of_bound measurable_step.aestronglyMeasurable
      (|count| + |count + gap|) (ae_of_all _ fun x => ?_)
    rw [Real.norm_eq_abs]
    unfold GET_NEAREST_COUNT_STEP
    split
    · exact le_add_of_nonneg_left (abs_nonneg _)
    · exact le_add_of_nonneg_right (abs_nonneg _)
  refine ⟨?_, ?_⟩
  · have := integral_mono (integrable_const count) integrable
      fun x => (between (input + x)).1
    simpa [GET_SMOOTHED_STEP] using this
  · have := integral_mono integrable (integrable_const (count + gap))
      fun x => (between (input + x)).2
    simpa [GET_SMOOTHED_STEP] using this

/-- **A narrow smoothing has three fixed points.** If the gap is above
`smoothing √(2π)`, besides the half-way point there is a fixed point below it
and one above it. -/
theorem the_smoothed_step_has_three_fixed_points_when_the_smoothing_is_narrow
    {count gap smoothing : ℝ}
    (smoothing_pos : 0 < smoothing)
    (smoothing_is_narrow : smoothing * √(2 * π) < gap) :
    let half_way := count + gap / 2
    let smoothed := GET_SMOOTHED_STEP count gap smoothing
    ∃ low high, low < half_way ∧ half_way < high
      ∧ smoothed low = low ∧ smoothed half_way = half_way ∧ smoothed high = high := by
  intro half_way smoothed
  have gap_pos : 0 < gap := lt_trans (by positivity) smoothing_is_narrow
  set move := fun x => smoothed x - x with move_def
  have derivative : ∀ x, HasDerivAt move
      (gap * gaussianPDFReal 0 (smoothing ^ 2).toNNReal (x - half_way) - 1) x := fun x =>
    (the_slope_of_the_smoothed_step_is_the_gap_times_the_bell smoothing_pos count gap x).sub
      (hasDerivAt_id x)
  have continuous_move : Continuous move :=
    continuous_iff_continuousAt.mpr fun x => (derivative x).continuousAt
  have at_half_way : move half_way = 0 :=
    sub_eq_zero.mpr (the_smoothed_step_fixes_the_half_way_point smoothing_pos count gap)
  have rises_at_half_way : 0 < deriv move half_way := by
    rw [(derivative half_way).deriv, sub_self, sub_pos,
      (the_bell_is_highest_at_zero smoothing_pos 0).2.2, ← div_eq_mul_inv,
      one_lt_div (by positivity)]
    exact smoothing_is_narrow
  have signs := eventually_nhdsWithin_sign_eq_of_deriv_pos rises_at_half_way at_half_way
  obtain ⟨radius, radius_pos, near⟩ := Metric.eventually_nhds_iff.mp signs
  set step := min (radius / 2) (gap / 4) with step_def
  have step_pos : 0 < step := lt_min (by linarith) (by linarith)
  have step_near : dist (half_way + step) half_way < radius := by
    rw [Real.dist_eq, add_sub_cancel_left, abs_of_pos step_pos]
    exact (min_le_left _ _).trans_lt (by linarith)
  have step_near_below : dist (half_way - step) half_way < radius := by
    rw [Real.dist_eq, sub_sub_cancel_left, abs_neg, abs_of_pos step_pos]
    exact (min_le_left _ _).trans_lt (by linarith)
  have positive_above : 0 < move (half_way + step) := by
    have := near step_near
    rw [add_sub_cancel_left, sign_pos step_pos] at this
    exact sign_eq_one_iff.mp this
  have negative_below : move (half_way - step) < 0 := by
    have := near step_near_below
    rw [sub_sub_cancel_left, sign_neg (neg_neg_of_pos step_pos)] at this
    exact sign_eq_neg_one_iff.mp this
  have step_le : step ≤ gap / 4 := min_le_right _ _
  have at_the_top : move (count + gap) ≤ 0 := by
    have := (the_smoothed_step_stays_between_the_counts (count := count) gap_pos.le
      smoothing (count + gap)).2
    exact sub_nonpos.mpr this
  have at_the_bottom : 0 ≤ move count := by
    have := (the_smoothed_step_stays_between_the_counts (count := count) gap_pos.le
      smoothing count).1
    exact sub_nonneg.mpr this
  obtain ⟨high, high_mem, high_zero⟩ :=
    intermediate_value_Icc' (a := half_way + step) (b := count + gap)
      (by simp only [half_way]; linarith) continuous_move.continuousOn
      (show (0 : ℝ) ∈ Set.Icc (move (count + gap)) (move (half_way + step)) from
        ⟨at_the_top, positive_above.le⟩)
  obtain ⟨low, low_mem, low_zero⟩ :=
    intermediate_value_Icc' (a := count) (b := half_way - step)
      (by simp only [half_way]; linarith) continuous_move.continuousOn
      (show (0 : ℝ) ∈ Set.Icc (move (half_way - step)) (move count) from
        ⟨negative_below.le, at_the_bottom⟩)
  refine ⟨low, high, ?_, ?_, sub_eq_zero.mp low_zero, sub_eq_zero.mp at_half_way,
    sub_eq_zero.mp high_zero⟩
  · linarith [low_mem.2]
  · linarith [high_mem.1]

end SmoothedStep

end SquigglyLine
