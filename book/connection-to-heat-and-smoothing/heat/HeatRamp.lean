/-
The steepest heated curve of the class, and the average capped distance in
closed form.

`book/connection-to-heat-and-smoothing/heat/README.md` has the plain English of
every proof here.

Take all curves bounded by `bound` with slope limit `slope_limit`. After heat
for `time` their slope is at most

    slope_limit * erf(bound / (slope_limit * sqrt(4 * time)))

and the ramp `slope_limit * input`, cut off at `-bound` and `bound`, has no
smaller slope limit. So this is the largest heated slope of the class.

The proof. The heated slope at a point is the average, under the bell, of the
slope of the curve. Pair each shift `r` with the shift `-r` and integrate by
parts: the average is an average of the rise `curve(r) - curve(-r)` against
the positive weight `r / variance * bell(r)`. The rise is at most
`2 * slope_limit * r` and at most `2 * bound`, and the ramp has exactly the
smaller of the two. Integrating by parts back gives `slope_limit` times the
weight of the bell on the ramp.

The second result is the closed form of the average of
`min(slope_limit * |shift|, 2 * bound)`, the exact cost of heat.

Definitions:

| Name       | Meaning                                              |
|------------|------------------------------------------------------|
| `GET_ERF`  | the error function `2 / sqrt(π) * integral of exp(-u²)` from 0 |
| `GET_RAMP` | `slope_limit * input`, cut off at `-bound` and `bound` |

Theorems:

* `heated_curve_has_slope_at_most_slope_limit_times_erf`
* `no_smaller_slope_limit_holds_for_the_heated_ramp`
* `average_capped_distance_has_a_closed_form`
-/
import «connection-to-heat-and-smoothing».heat.HeatExact
import Mathlib.MeasureTheory.Integral.IntegralEqImproper

namespace SquigglyLine

open MeasureTheory ProbabilityTheory NNReal Filter Topology Set

/-- **The error function.**
Python: `math.erf(x)`. -/
noncomputable def GET_ERF (end_point : ℝ) : ℝ :=
  2 / √PI * ∫ point in (0 : ℝ)..end_point, Real.exp (-point ^ 2)

/-- **The ramp cut off at the bound.**
Python: `max(-bound, min(bound, slope_limit * input))`. -/
noncomputable def GET_RAMP (bound slope_limit : ℝ) : RealFunction :=
  fun input => max (-bound) (min bound (slope_limit * input))

/-- The bell density with mean 0. -/
private noncomputable abbrev BELL (variance : ℝ≥0) (shift : ℝ) : ℝ :=
  gaussianPDFReal 0 variance shift

private lemma bell_is_the_exponential
    (variance : ℝ≥0) (shift : ℝ) :
    BELL variance shift
      = (√(2 * Real.pi * variance))⁻¹ * Real.exp (-shift ^ 2 / (2 * variance)) := by
  simp [BELL, gaussianPDFReal]

private lemma bell_is_continuous (variance : ℝ≥0) : Continuous (BELL variance) := by
  have : BELL variance = fun shift => (√(2 * Real.pi * variance))⁻¹
      * Real.exp (-shift ^ 2 / (2 * variance)) :=
    funext (bell_is_the_exponential variance)
  rw [this]
  fun_prop

private lemma bell_is_even (variance : ℝ≥0) (shift : ℝ) :
    BELL variance (-shift) = BELL variance shift := by
  simp [bell_is_the_exponential]

/-- The slope of the bell is `-shift / variance` times the bell. -/
private lemma bell_has_this_slope
    {variance : ℝ≥0} (variance_is_not_zero : variance ≠ 0) (shift : ℝ) :
    HasDerivAt (BELL variance) (-(shift / variance * BELL variance shift)) shift := by
  have variance_ne : (variance : ℝ) ≠ 0 := by exact_mod_cast variance_is_not_zero
  have written : BELL variance = fun shift => (√(2 * Real.pi * variance))⁻¹
      * Real.exp (-shift ^ 2 / (2 * variance)) :=
    funext (bell_is_the_exponential variance)
  rw [bell_is_the_exponential, written]
  have inner : HasDerivAt (fun shift : ℝ => -shift ^ 2 / (2 * variance))
      (-(shift / variance)) shift := by
    refine ((hasDerivAt_pow 2 shift).neg.div_const (2 * (variance : ℝ))).congr_deriv ?_
    push_cast
    field_simp
  refine (inner.exp.const_mul _).congr_deriv ?_
  ring

private lemma bell_goes_to_zero
    {variance : ℝ≥0} (variance_is_not_zero : variance ≠ 0) :
    Tendsto (BELL variance) atTop (𝓝 0) := by
  have variance_pos : (0 : ℝ) < variance := by
    exact_mod_cast pos_iff_ne_zero.mpr variance_is_not_zero
  have written : BELL variance = fun shift => (√(2 * Real.pi * variance))⁻¹
      * Real.exp (-shift ^ 2 / (2 * variance)) :=
    funext (bell_is_the_exponential variance)
  have exponent_falls :
      Tendsto (fun shift : ℝ => -shift ^ 2 / (2 * variance)) atTop atBot :=
    (tendsto_neg_atTop_atBot.comp (tendsto_pow_atTop two_ne_zero)).atBot_div_const
      (by positivity)
  rw [written]
  simpa using (Real.tendsto_exp_atBot.comp exponent_falls).const_mul
    (√(2 * Real.pi * variance))⁻¹

private lemma bell_is_integrable (variance : ℝ≥0) : Integrable (BELL variance) :=
  integrable_gaussianPDFReal 0 variance

/-- `shift * bell` is integrable. -/
private lemma shift_times_bell_is_integrable
    {variance : ℝ≥0} (variance_is_not_zero : variance ≠ 0) :
    Integrable (fun shift => shift / variance * BELL variance shift) := by
  have variance_pos : (0 : ℝ) < variance := by
    exact_mod_cast pos_iff_ne_zero.mpr variance_is_not_zero
  have base := integrable_mul_exp_neg_mul_sq
    (b := 1 / (2 * (variance : ℝ))) (by positivity)
  refine (base.const_mul ((variance : ℝ)⁻¹ * (√(2 * Real.pi * variance))⁻¹)).congr
    (ae_of_all _ fun shift => ?_)
  simp only [bell_is_the_exponential]
  rw [show -(1 / (2 * (variance : ℝ))) * shift ^ 2
    = -shift ^ 2 / (2 * variance) by ring]
  ring

/-- The weight of the bell from 0 to `c` is half the error function. -/
private lemma bell_from_zero_is_half_the_error_function
    {variance : ℝ≥0} (variance_is_not_zero : variance ≠ 0) (cut : ℝ) :
    ∫ shift in (0 : ℝ)..cut, BELL variance shift
      = GET_ERF (cut / √(2 * variance)) / 2 := by
  have variance_pos : (0 : ℝ) < variance := by
    exact_mod_cast pos_iff_ne_zero.mpr variance_is_not_zero
  set scale := √(2 * (variance : ℝ)) with scale_def
  have scale_pos : 0 < scale := Real.sqrt_pos.mpr (by positivity)
  have scale_squared : scale ^ 2 = 2 * variance := Real.sq_sqrt (by positivity)
  have written : ∀ shift, BELL variance shift
      = (√(2 * Real.pi * variance))⁻¹
        * (fun point => Real.exp (-point ^ 2)) (shift / scale) := by
    intro shift
    rw [bell_is_the_exponential]
    simp only
    rw [div_pow, scale_squared, neg_div]
  simp only [written]
  rw [intervalIntegral.integral_const_mul,
    intervalIntegral.integral_comp_div (fun point => Real.exp (-point ^ 2))
      scale_pos.ne', zero_div, smul_eq_mul]
  have roots : √(2 * Real.pi * variance) = scale * √Real.pi := by
    rw [scale_def, ← Real.sqrt_mul (by positivity)]
    congr 1
    ring
  have root_pi_pos : 0 < √Real.pi := Real.sqrt_pos.mpr Real.pi_pos
  unfold GET_ERF
  rw [roots]
  show _ = 2 / √Real.pi * _ / 2
  field_simp

private lemma error_function_is_continuous : Continuous GET_ERF := by
  unfold GET_ERF
  exact continuous_const.mul
    (intervalIntegral.continuous_primitive
      (fun _ _ => (by fun_prop : Continuous fun point : ℝ =>
        Real.exp (-point ^ 2)).intervalIntegrable _ _) 0)

/-- The integral over the line is the integral over the positive half of the
value at `r` plus the value at `-r`. -/
private lemma integral_over_the_line_folds_in_half
    (curve : RealFunction) (curve_is_integrable : Integrable curve) :
    ∫ shift, curve shift = ∫ shift in Ioi (0 : ℝ), (curve shift + curve (-shift)) := by
  have reflected : Integrable (fun shift => curve (-shift)) :=
    curve_is_integrable.comp_neg
  rw [integral_add curve_is_integrable.integrableOn reflected.integrableOn,
    integral_comp_neg_Ioi, neg_zero, add_comm,
    intervalIntegral.integral_Iic_add_Ioi curve_is_integrable.integrableOn
      curve_is_integrable.integrableOn]

private lemma capped_rise_is_integrable
    {variance : ℝ≥0} (variance_is_not_zero : variance ≠ 0)
    {bound slope_limit : ℝ} (bound_is_not_negative : 0 ≤ bound)
    (slope_limit_is_not_negative : 0 ≤ slope_limit) :
    IntegrableOn (fun shift =>
      min (2 * slope_limit * shift) (2 * bound)
        * (shift / variance * BELL variance shift)) (Ioi 0) := by
  have weight_integrable :=
    shift_times_bell_is_integrable variance_is_not_zero
  refine (weight_integrable.integrableOn.const_mul (2 * bound)).mono'
    (by
      have := bell_is_continuous variance
      exact (by fun_prop : Continuous fun shift : ℝ =>
        min (2 * slope_limit * shift) (2 * bound)
          * (shift / variance * BELL variance shift)).aestronglyMeasurable)
    ((ae_restrict_mem measurableSet_Ioi).mono fun shift shift_pos => ?_)
  have shift_pos' : 0 < shift := shift_pos
  have weight_is_not_negative : 0 ≤ shift / variance * BELL variance shift :=
    mul_nonneg (div_nonneg shift_pos'.le variance.coe_nonneg)
      (gaussianPDFReal_nonneg _ _ _)
  have rise_is_not_negative : 0 ≤ min (2 * slope_limit * shift) (2 * bound) :=
    le_min (by positivity) (by positivity)
  rw [Real.norm_eq_abs, abs_of_nonneg
    (mul_nonneg rise_is_not_negative weight_is_not_negative)]
  exact mul_le_mul_of_nonneg_right (min_le_right _ _) weight_is_not_negative

/-- **The integral of the capped rise against the weight of the bell** is the
slope limit times the weight of the bell on the ramp. -/
private lemma capped_rise_against_the_weight
    {variance : ℝ≥0} (variance_is_not_zero : variance ≠ 0)
    {bound slope_limit : ℝ} (bound_is_not_negative : 0 ≤ bound)
    (slope_limit_pos : 0 < slope_limit) :
    ∫ shift in Ioi (0 : ℝ),
        min (2 * slope_limit * shift) (2 * bound)
          * (shift / variance * BELL variance shift)
      = 2 * slope_limit
        * ∫ shift in (0 : ℝ)..(bound / slope_limit), BELL variance shift := by
  set cut := bound / slope_limit with cut_def
  have cut_is_not_negative : 0 ≤ cut := div_nonneg bound_is_not_negative
    slope_limit_pos.le
  have at_the_cut : slope_limit * cut = bound := by
    rw [cut_def]; field_simp
  have weight_integrable :=
    shift_times_bell_is_integrable variance_is_not_zero
  have integrand_integrable := capped_rise_is_integrable variance_is_not_zero
    bound_is_not_negative slope_limit_pos.le
  have bell_falls : ∀ shift,
      HasDerivAt (fun shift => -BELL variance shift)
        (shift / variance * BELL variance shift) shift := fun shift => by
    have flipped := (bell_has_this_slope variance_is_not_zero shift).neg
    rw [neg_neg] at flipped
    exact flipped
  -- beyond the cut the rise is `2 * bound`
  have beyond : ∫ shift in Ioi cut,
      min (2 * slope_limit * shift) (2 * bound)
        * (shift / variance * BELL variance shift)
      = 2 * bound * BELL variance cut := by
    have rise_is_flat : ∫ shift in Ioi cut,
        min (2 * slope_limit * shift) (2 * bound)
          * (shift / variance * BELL variance shift)
        = ∫ shift in Ioi cut,
            2 * bound * (shift / variance * BELL variance shift) := by
      refine setIntegral_congr_fun measurableSet_Ioi fun shift is_beyond => ?_
      have : bound ≤ slope_limit * shift := by
        rw [← at_the_cut]
        exact mul_le_mul_of_nonneg_left (le_of_lt is_beyond) slope_limit_pos.le
      show min (2 * slope_limit * shift) (2 * bound) * _ = _
      rw [min_eq_right (by linarith)]
    have tail : ∫ shift in Ioi cut, shift / variance * BELL variance shift
        = 0 - -BELL variance cut :=
      integral_Ioi_of_hasDerivAt_of_tendsto'
        (f := fun shift => -BELL variance shift)
        (fun shift _ => bell_falls shift) weight_integrable.integrableOn
        (by simpa using (bell_goes_to_zero variance_is_not_zero).neg)
    rw [rise_is_flat, integral_const_mul, tail]
    ring
  -- up to the cut the rise is `2 * slope_limit * shift`
  have up_to : ∫ shift in (0 : ℝ)..cut,
      min (2 * slope_limit * shift) (2 * bound)
        * (shift / variance * BELL variance shift)
      = 2 * slope_limit * (∫ shift in (0 : ℝ)..cut, BELL variance shift)
        - 2 * bound * BELL variance cut := by
    have rise_is_a_line : ∫ shift in (0 : ℝ)..cut,
        min (2 * slope_limit * shift) (2 * bound)
          * (shift / variance * BELL variance shift)
        = ∫ shift in (0 : ℝ)..cut,
            (2 * slope_limit * shift)
              * (shift / variance * BELL variance shift) := by
      refine intervalIntegral.integral_congr fun shift inside => ?_
      rw [uIcc_of_le cut_is_not_negative] at inside
      have : slope_limit * shift ≤ bound := by
        rw [← at_the_cut]
        exact mul_le_mul_of_nonneg_left inside.2 slope_limit_pos.le
      show min (2 * slope_limit * shift) (2 * bound) * _ = _
      rw [min_eq_left (by linarith)]
    have weight_continuous : Continuous
        (fun shift => shift / variance * BELL variance shift) := by
      have := bell_is_continuous variance
      fun_prop
    have by_parts :=
      intervalIntegral.integral_mul_deriv_eq_deriv_mul
        (a := 0) (b := cut)
        (u := fun shift => 2 * slope_limit * shift)
        (u' := fun _ => 2 * slope_limit)
        (v := fun shift => -BELL variance shift)
        (v' := fun shift => shift / variance * BELL variance shift)
        (fun shift _ => by
          simpa using (hasDerivAt_id shift).const_mul (2 * slope_limit))
        (fun shift _ => bell_falls shift)
        intervalIntegrable_const
        (weight_continuous.intervalIntegrable _ _)
    rw [rise_is_a_line, by_parts, intervalIntegral.integral_const_mul,
      intervalIntegral.integral_neg]
    linear_combination (-2 * BELL variance cut) * at_the_cut
  have split := intervalIntegral.integral_interval_add_Ioi
    integrand_integrable
    (integrand_integrable.mono_set (Ioi_subset_Ioi cut_is_not_negative))
  rw [← split, up_to, beyond]
  ring

/-- **The average slope under the bell is at most the slope limit times the
weight of the bell on the ramp.** For a curve with a continuous slope. -/
private lemma average_slope_under_the_bell_is_at_most
    {variance : ℝ≥0} (variance_is_not_zero : variance ≠ 0)
    {bound slope_limit : ℝ} (bound_is_not_negative : 0 ≤ bound)
    (slope_limit_pos : 0 < slope_limit)
    (curve slope : ℝ → ℝ)
    (has_the_slope : ∀ point, HasDerivAt curve (slope point) point)
    (slope_is_continuous : Continuous slope)
    (slope_is_bounded : ∀ point, |slope point| ≤ slope_limit)
    (curve_is_bounded : ∀ point, |curve point| ≤ bound) :
    ∫ shift, slope shift ∂(gaussianReal 0 variance)
      ≤ 2 * slope_limit
        * ∫ shift in (0 : ℝ)..(bound / slope_limit), BELL variance shift := by
  have bell_continuous := bell_is_continuous variance
  have curve_continuous : Continuous curve :=
    continuous_iff_continuousAt.mpr fun point => (has_the_slope point).continuousAt
  have weight_integrable := shift_times_bell_is_integrable variance_is_not_zero
  have product_integrable :
      Integrable (fun shift => BELL variance shift * slope shift) := by
    refine ((bell_is_integrable variance).mul_const slope_limit).mono'
      (by exact (bell_continuous.mul slope_is_continuous).aestronglyMeasurable)
      (ae_of_all _ fun shift => ?_)
    rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg (gaussianPDFReal_nonneg _ _ _)]
    exact mul_le_mul_of_nonneg_left (slope_is_bounded shift)
      (gaussianPDFReal_nonneg _ _ _)
  rw [integral_gaussianReal_eq_integral_smul variance_is_not_zero]
  simp only [smul_eq_mul]
  rw [integral_over_the_line_folds_in_half _ product_integrable]
  set rise := fun shift : ℝ => curve shift - curve (-shift) with rise_def
  have rise_has_slope : ∀ shift,
      HasDerivAt rise (slope shift + slope (-shift)) shift := by
    intro shift
    have mirrored := (has_the_slope (-shift)).comp shift (hasDerivAt_neg shift)
    rw [mul_neg_one] at mirrored
    have both := (has_the_slope shift).sub mirrored
    rw [sub_neg_eq_add] at both
    exact both
  have rise_is_bounded : ∀ shift, |rise shift| ≤ 2 * bound := by
    intro shift
    refine (abs_sub _ _).trans ?_
    linarith [curve_is_bounded shift, curve_is_bounded (-shift)]
  have rise_continuous : Continuous rise := by
    rw [rise_def]; fun_prop
  have rise_against_weight : IntegrableOn
      (fun shift => rise shift * (shift / variance * BELL variance shift)) (Ioi 0) := by
    refine ((weight_integrable.norm.const_mul (2 * bound)).integrableOn).mono'
      (by
        exact (by fun_prop : Continuous fun shift : ℝ =>
          rise shift * (shift / variance * BELL variance shift)
          ).aestronglyMeasurable)
      (ae_of_all _ fun shift => ?_)
    rw [norm_mul, Real.norm_eq_abs (rise shift)]
    exact mul_le_mul_of_nonneg_right (rise_is_bounded shift) (norm_nonneg _)
  have bell_times_slopes : IntegrableOn
      (fun shift => BELL variance shift * (slope shift + slope (-shift))) (Ioi 0) := by
    refine (product_integrable.add product_integrable.comp_neg).integrableOn.congr_fun
      (fun shift _ => ?_) measurableSet_Ioi
    simp only [Pi.add_apply, bell_is_even]
    ring
  -- integrate by parts: the bell loses its value, the rise gains a slope
  have by_parts : ∫ shift in Ioi (0 : ℝ),
        BELL variance shift * (slope shift + slope (-shift))
      = ∫ shift in Ioi (0 : ℝ),
        rise shift * (shift / variance * BELL variance shift) := by
    have at_zero : Tendsto (BELL variance * rise) (𝓝[>] 0) (𝓝 0) := by
      have : Tendsto (BELL variance * rise) (𝓝 0) (𝓝 (BELL variance 0 * rise 0)) :=
        (bell_continuous.tendsto 0).mul (rise_continuous.tendsto 0)
      rw [show rise 0 = 0 by simp [rise_def], mul_zero] at this
      exact this.mono_left nhdsWithin_le_nhds
    have at_infinity : Tendsto (BELL variance * rise) atTop (𝓝 0) := by
      refine squeeze_zero_norm (fun shift => ?_)
        (by simpa using (bell_goes_to_zero variance_is_not_zero).mul_const (2 * bound))
      rw [Pi.mul_apply, norm_mul, Real.norm_of_nonneg (gaussianPDFReal_nonneg _ _ _)]
      exact mul_le_mul_of_nonneg_left (rise_is_bounded shift)
        (gaussianPDFReal_nonneg _ _ _)
    have flipped : IntegrableOn
        ((fun shift => -(shift / variance * BELL variance shift)) * rise) (Ioi 0) := by
      refine rise_against_weight.neg.congr_fun (fun shift _ => ?_) measurableSet_Ioi
      simp only [Pi.neg_apply, Pi.mul_apply]
      ring
    have := integral_Ioi_mul_deriv_eq_deriv_mul
      (u := BELL variance) (v := rise)
      (u' := fun shift => -(shift / variance * BELL variance shift))
      (v' := fun shift => slope shift + slope (-shift))
      (a := 0) (a' := 0) (b' := 0)
      (fun shift _ => bell_has_this_slope variance_is_not_zero shift)
      (fun shift _ => rise_has_slope shift)
      bell_times_slopes flipped at_zero at_infinity
    rw [this, sub_zero, zero_sub, ← integral_neg]
    refine setIntegral_congr_fun measurableSet_Ioi fun shift _ => ?_
    show _ = rise shift * (shift / variance * BELL variance shift)
    ring
  have folded : ∫ shift in Ioi (0 : ℝ),
        (BELL variance shift * slope shift
          + BELL variance (-shift) * slope (-shift))
      = ∫ shift in Ioi (0 : ℝ),
        BELL variance shift * (slope shift + slope (-shift)) := by
    refine setIntegral_congr_fun measurableSet_Ioi fun shift _ => ?_
    simp only [bell_is_even]
    ring
  rw [folded, by_parts,
    ← capped_rise_against_the_weight variance_is_not_zero bound_is_not_negative
      slope_limit_pos]
  refine setIntegral_mono_on rise_against_weight
    (capped_rise_is_integrable variance_is_not_zero bound_is_not_negative
      slope_limit_pos.le) measurableSet_Ioi fun shift shift_pos => ?_
  have shift_pos' : 0 < shift := shift_pos
  refine mul_le_mul_of_nonneg_right (le_min ?_ ?_)
    (mul_nonneg (div_nonneg shift_pos'.le variance.coe_nonneg)
      (gaussianPDFReal_nonneg _ _ _))
  · -- the rise is at most the slope limit times the width
    have gap := Convex.norm_image_sub_le_of_norm_hasDerivWithin_le
      (f := curve) (f' := slope) (s := univ) (C := slope_limit)
      (fun point _ => (has_the_slope point).hasDerivWithinAt)
      (fun point _ => by simpa [Real.norm_eq_abs] using slope_is_bounded point)
      convex_univ (mem_univ (-shift)) (mem_univ shift)
    rw [Real.norm_eq_abs, Real.norm_eq_abs, sub_neg_eq_add,
      abs_of_nonneg (by linarith : 0 ≤ shift + shift)] at gap
    calc rise shift ≤ |curve shift - curve (-shift)| := le_abs_self _
      _ ≤ slope_limit * (shift + shift) := gap
      _ = 2 * slope_limit * shift := by ring
  · exact (le_abs_self _).trans (rise_is_bounded shift)

/-- **The heated slope of the class.** A curve bounded by `bound` with slope
limit `slope_limit` has, after heat for `time`, slope at most `slope_limit *
erf(bound / (slope_limit * sqrt(4 * time)))`. -/
theorem heated_curve_has_slope_at_most_slope_limit_times_erf
    (curve : RealFunction)
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (slope_limit_pos : 0 < slope_limit)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (slope_is_bounded : LipschitzWith slope_limit curve) :
    let heated_curve  := APPLY_HEAT time curve
    let reach         := (bound : ℝ) / (slope_limit * √(4 * time))
    let heated_limit  := (slope_limit : ℝ) * GET_ERF reach
    let has_that_slope : Prop :=
      LipschitzWith (Real.toNNReal heated_limit) heated_curve
    has_that_slope := by
  unfold_named_pieces
  set heated := APPLY_HEAT time curve with heated_def
  set limit := (slope_limit : ℝ)
    * GET_ERF ((bound : ℝ) / (slope_limit * √(4 * time))) with limit_def
  have limit_pos : 0 < (slope_limit : ℝ) := by exact_mod_cast slope_limit_pos
  have variance_is_not_zero : (2 * time : ℝ≥0) ≠ 0 :=
    mul_ne_zero two_ne_zero time_pos.ne'
  have curve_continuous := slope_is_bounded.continuous
  have weight_on_the_ramp :
      2 * (slope_limit : ℝ) * ∫ shift in (0 : ℝ)..((bound : ℝ) / slope_limit),
          BELL (2 * time) shift = limit := by
    rw [bell_from_zero_is_half_the_error_function variance_is_not_zero, limit_def]
    have same_reach : (bound : ℝ) / slope_limit / √(2 * ((2 * time : ℝ≥0) : ℝ))
        = (bound : ℝ) / (slope_limit * √(4 * time)) := by
      rw [div_div]
      congr 3
      push_cast
      ring
    rw [same_reach]
    ring
  have integrable_under_the_bell : ∀ input,
      Integrable (fun shift => curve (input + shift))
        (gaussianReal 0 (2 * time)) := fun input =>
    curve_with_a_slope_limit_has_a_finite_average curve slope_limit
      slope_is_bounded (2 * time) input
  -- one side: the rise of the heated curve over a step is at most the limit
  have rise_is_at_most : ∀ (signed_curve : RealFunction) (start step : ℝ),
      0 < step → Continuous signed_curve
      → (∀ input, |signed_curve input| ≤ bound)
      → LipschitzWith slope_limit signed_curve
      → (∫ shift, signed_curve (start + step + shift)
            ∂(gaussianReal 0 (2 * time)))
          - (∫ shift, signed_curve (start + shift) ∂(gaussianReal 0 (2 * time)))
          ≤ limit * step := by
    intro signed_curve start step step_pos continuous bounded lipschitz
    set slope := fun shift : ℝ =>
      (signed_curve (start + step + shift) - signed_curve (start + shift)) / step
      with slope_def
    set window := fun shift : ℝ =>
      (∫ point in shift..(shift + step), signed_curve (start + point)) / step
      with window_def
    have shifted_continuous : Continuous fun point => signed_curve (start + point) :=
      continuous.comp (continuous_const.add continuous_id)
    have window_has_the_slope : ∀ shift, HasDerivAt window (slope shift) shift := by
      intro shift
      set area := fun end_point : ℝ =>
        ∫ point in (0 : ℝ)..end_point, signed_curve (start + point) with area_def
      have area_has_slope : ∀ end_point,
          HasDerivAt area (signed_curve (start + end_point)) end_point :=
        fun end_point => (shifted_continuous.integral_hasStrictDerivAt 0 end_point
          ).hasDerivAt
      have as_areas : window = fun shift => (area (shift + step) - area shift) / step := by
        funext point
        rw [window_def, area_def]
        simp only
        rw [intervalIntegral.integral_interval_sub_left
          (shifted_continuous.intervalIntegrable _ _)
          (shifted_continuous.intervalIntegrable _ _)]
      rw [as_areas]
      have moved := (area_has_slope (shift + step)).comp_add_const shift step
      refine ((moved.sub (area_has_slope shift)).div_const step).congr_deriv ?_
      rw [slope_def]
      simp only
      rw [add_assoc, add_comm step shift]
    have window_is_bounded : ∀ shift, |window shift| ≤ bound := by
      intro shift
      rw [window_def]
      simp only
      rw [abs_div, abs_of_pos step_pos, div_le_iff₀ step_pos]
      have := intervalIntegral.norm_integral_le_of_norm_le_const
        (a := shift) (b := shift + step) (C := (bound : ℝ))
        (f := fun point => signed_curve (start + point))
        (fun point _ => by rw [Real.norm_eq_abs]; exact bounded _)
      rwa [Real.norm_eq_abs, add_sub_cancel_left, abs_of_pos step_pos] at this
    have slope_is_small : ∀ shift, |slope shift| ≤ slope_limit := by
      intro shift
      rw [slope_def]
      simp only
      rw [abs_div, abs_of_pos step_pos, div_le_iff₀ step_pos]
      have := lipschitz.dist_le_mul (start + step + shift) (start + shift)
      rw [Real.dist_eq, Real.dist_eq] at this
      rwa [show start + step + shift - (start + shift) = step by ring,
        abs_of_pos step_pos] at this
    have slope_continuous : Continuous slope := by
      rw [slope_def]
      exact ((continuous.comp (continuous_const.add continuous_id)).sub
        shifted_continuous).div_const _
    have average := average_slope_under_the_bell_is_at_most variance_is_not_zero
      bound.coe_nonneg limit_pos window slope window_has_the_slope slope_continuous
      slope_is_small window_is_bounded
    rw [weight_on_the_ramp] at average
    have here := curve_with_a_slope_limit_has_a_finite_average signed_curve
      slope_limit lipschitz (2 * time) (start + step)
    have there := curve_with_a_slope_limit_has_a_finite_average signed_curve
      slope_limit lipschitz (2 * time) start
    rw [slope_def] at average
    rw [integral_div, integral_sub here there, div_le_iff₀ step_pos] at average
    exact average
  have one_step : ∀ start step : ℝ, 0 < step →
      |heated (start + step) - heated start| ≤ limit * step := by
    intro start step step_pos
    have up := rise_is_at_most curve start step step_pos curve_continuous
      curve_is_bounded slope_is_bounded
    have down := rise_is_at_most (fun input => -curve input) start step step_pos
      curve_continuous.neg (fun input => by simpa using curve_is_bounded input)
      (LipschitzWith.of_dist_le_mul fun first second => by
        simpa using slope_is_bounded.dist_le_mul first second)
    rw [integral_neg, integral_neg] at down
    rw [abs_le]
    simp only [heated_def, APPLY_HEAT]
    constructor <;> linarith
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  rw [Real.dist_eq, Real.dist_eq]
  refine le_trans ?_ (mul_le_mul_of_nonneg_right (Real.le_coe_toNNReal limit)
    (abs_nonneg _))
  rcases lt_trichotomy other_input input with smaller | same | larger
  · have := one_step other_input (input - other_input) (by linarith)
    rw [add_sub_cancel] at this
    rwa [abs_of_pos (by linarith : 0 < input - other_input)]
  · simp [same]
  · have := one_step input (other_input - input) (by linarith)
    rw [add_sub_cancel] at this
    rw [abs_sub_comm, abs_sub_comm input]
    rwa [abs_of_pos (by linarith : 0 < other_input - input)]

/-- **The ramp reaches it.** The ramp cut off at the bound is bounded by
`bound` and has slope limit `slope_limit`, and no number below `slope_limit *
erf(bound / (slope_limit * sqrt(4 * time)))` is a slope limit of the heated
ramp. -/
theorem no_smaller_slope_limit_holds_for_the_heated_ramp
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (bound_pos : 0 < bound)
    (slope_limit_pos : 0 < slope_limit) :
    let ramp          := GET_RAMP bound slope_limit
    let heated_ramp   := APPLY_HEAT time ramp
    let reach         := (bound : ℝ) / (slope_limit * √(4 * time))
    let heated_limit  := (slope_limit : ℝ) * GET_ERF reach
    let is_bounded       : Prop := ∀ input, |ramp input| ≤ bound
    let has_the_slope    : Prop := LipschitzWith slope_limit ramp
    let nothing_smaller  : Prop :=
      ∀ other_limit : ℝ≥0, LipschitzWith other_limit heated_ramp →
        heated_limit ≤ other_limit
    is_bounded ∧ has_the_slope ∧ nothing_smaller := by
  unfold_named_pieces
  have bound_pos' : 0 < (bound : ℝ) := by exact_mod_cast bound_pos
  have limit_pos : 0 < (slope_limit : ℝ) := by exact_mod_cast slope_limit_pos
  have variance_is_not_zero : (2 * time : ℝ≥0) ≠ 0 :=
    mul_ne_zero two_ne_zero time_pos.ne'
  set ramp := GET_RAMP bound slope_limit with ramp_def
  have is_bounded : ∀ input, |ramp input| ≤ bound := by
    intro input
    rw [abs_le]
    exact ⟨le_max_left _ _, max_le (by linarith) (min_le_left _ _)⟩
  have line_has_the_slope :
      LipschitzWith slope_limit (fun input : ℝ => (slope_limit : ℝ) * input) :=
    LipschitzWith.of_dist_le_mul fun first second => by
      rw [Real.dist_eq, Real.dist_eq, ← mul_sub, abs_mul,
        abs_of_nonneg limit_pos.le]
  have has_the_slope : LipschitzWith slope_limit ramp :=
    (line_has_the_slope.const_min (bound : ℝ)).const_max (-(bound : ℝ))
  refine ⟨is_bounded, has_the_slope, fun other_limit other_holds => ?_⟩
  set cut := (bound : ℝ) / slope_limit with cut_def
  have cut_pos : 0 < cut := div_pos bound_pos' limit_pos
  have at_the_cut : (slope_limit : ℝ) * cut = bound := by
    rw [cut_def]; field_simp
  have ramp_is_monotone : Monotone ramp := fun first second ordered => by
    exact max_le_max le_rfl (min_le_min le_rfl
      (mul_le_mul_of_nonneg_left ordered limit_pos.le))
  have ramp_in_the_middle : ∀ input, |input| ≤ cut →
      ramp input = slope_limit * input := by
    intro input inside
    have := abs_le.mp inside
    have low : -(bound : ℝ) ≤ slope_limit * input := by
      rw [← at_the_cut, ← mul_neg]
      exact mul_le_mul_of_nonneg_left this.1 limit_pos.le
    have high : slope_limit * input ≤ (bound : ℝ) := by
      rw [← at_the_cut]
      exact mul_le_mul_of_nonneg_left this.2 limit_pos.le
    show max _ (min _ _) = _
    rw [min_eq_right high, max_eq_right low]
  set error_at := fun step : ℝ =>
    (slope_limit : ℝ) * GET_ERF ((cut - step) / √(2 * ((2 * time : ℝ≥0) : ℝ)))
    with error_at_def
  have below_the_other : ∀ step ∈ Ioo (0 : ℝ) cut, error_at step ≤ other_limit := by
    rintro step ⟨step_pos, step_is_short⟩
    set middle := Set.Ioc (-(cut - step)) (cut - step) with middle_def
    have integrable_at : ∀ input,
        Integrable (fun shift => ramp (input + shift))
          (gaussianReal 0 (2 * time)) := fun input =>
      curve_with_a_slope_limit_has_a_finite_average ramp slope_limit
        has_the_slope (2 * time) input
    have at_least_on_the_middle :
        ∫ shift, middle.indicator (fun _ => 2 * (slope_limit : ℝ) * step) shift
            ∂(gaussianReal 0 (2 * time))
          ≤ ∫ shift, (ramp (step + shift) - ramp (-step + shift))
            ∂(gaussianReal 0 (2 * time)) := by
      refine integral_mono ((integrable_const _).indicator measurableSet_Ioc)
        ((integrable_at step).sub (integrable_at (-step))) fun shift => ?_
      by_cases inside : shift ∈ middle
      · rw [Set.indicator_of_mem inside]
        have right : |step + shift| ≤ cut := by
          rw [abs_le]; constructor <;> linarith [inside.1, inside.2]
        have left : |-step + shift| ≤ cut := by
          rw [abs_le]; constructor <;> linarith [inside.1, inside.2]
        rw [ramp_in_the_middle _ right, ramp_in_the_middle _ left]
        exact le_of_eq (by ring)
      · rw [Set.indicator_of_notMem inside]
        exact sub_nonneg.mpr (ramp_is_monotone (by linarith))
    have weight_of_the_middle :
        ∫ shift, middle.indicator (fun _ => 2 * (slope_limit : ℝ) * step) shift
            ∂(gaussianReal 0 (2 * time))
          = 2 * step * error_at step := by
      have width_is_not_negative : -(cut - step) ≤ cut - step := by linarith
      have half := bell_from_zero_is_half_the_error_function variance_is_not_zero
        (cut - step)
      have both_halves : ∫ shift in (-(cut - step))..(cut - step),
            BELL (2 * time) shift
          = 2 * ∫ shift in (0 : ℝ)..(cut - step), BELL (2 * time) shift := by
        have integrable : ∀ first second : ℝ,
            IntervalIntegrable (BELL (2 * time)) volume first second :=
          fun first second => (bell_is_continuous _).intervalIntegrable _ _
        have mirrored : ∫ shift in (-(cut - step))..0, BELL (2 * time) shift
            = ∫ shift in (0 : ℝ)..(cut - step), BELL (2 * time) shift := by
          have := intervalIntegral.integral_comp_neg
            (a := (0 : ℝ)) (b := cut - step) (BELL (2 * time))
          simpa only [bell_is_even, neg_zero] using this.symm
        rw [← intervalIntegral.integral_add_adjacent_intervals
          (integrable _ 0) (integrable 0 _), mirrored]
        ring
      rw [integral_gaussianReal_eq_integral_smul variance_is_not_zero]
      have inside_the_integral :
          (fun shift => gaussianPDFReal 0 (2 * time) shift
              • middle.indicator (fun _ => 2 * (slope_limit : ℝ) * step) shift)
            = middle.indicator
              (fun shift => 2 * (slope_limit : ℝ) * step * BELL (2 * time) shift) := by
        funext shift
        by_cases inside : shift ∈ middle
        · simp [Set.indicator_of_mem inside, mul_comm, BELL]
        · simp [Set.indicator_of_notMem inside]
      rw [inside_the_integral, integral_indicator measurableSet_Ioc,
        ← intervalIntegral.integral_of_le width_is_not_negative,
        intervalIntegral.integral_const_mul, both_halves, half, error_at_def]
      ring
    have other := other_holds.dist_le_mul step (-step)
    rw [Real.dist_eq, Real.dist_eq, sub_neg_eq_add,
      abs_of_pos (by linarith : 0 < step + step)] at other
    have rise_is_the_integral :
        APPLY_HEAT time ramp step - APPLY_HEAT time ramp (-step)
          = ∫ shift, (ramp (step + shift) - ramp (-step + shift))
            ∂(gaussianReal 0 (2 * time)) :=
      (integral_sub (integrable_at step) (integrable_at (-step))).symm
    have chain : 2 * step * error_at step ≤ 2 * step * other_limit := by
      rw [← weight_of_the_middle]
      refine at_least_on_the_middle.trans ?_
      rw [← rise_is_the_integral]
      refine (le_abs_self _).trans (other.trans (le_of_eq (by ring)))
    exact le_of_mul_le_mul_left chain (by linarith)
  -- let the step go to zero
  have error_is_continuous : Continuous error_at := by
    rw [error_at_def]
    exact continuous_const.mul (error_function_is_continuous.comp
      ((continuous_const.sub continuous_id).div_const _))
  have at_zero : error_at 0
      = slope_limit * GET_ERF ((bound : ℝ) / (slope_limit * √(4 * time))) := by
    have same_reach : (cut - 0) / √(2 * ((2 * time : ℝ≥0) : ℝ))
        = (bound : ℝ) / (slope_limit * √(4 * time)) := by
      rw [sub_zero, cut_def, div_div]
      congr 3
      push_cast
      ring
    rw [error_at_def]
    simp only
    rw [same_reach]
  rw [← at_zero]
  refine le_of_tendsto ((error_is_continuous.tendsto 0).mono_left
    (nhdsWithin_le_nhds (s := Ioi 0))) ?_
  filter_upwards [Ioo_mem_nhdsGT cut_pos] with step inside
  exact below_the_other step inside

/-! ## The average capped distance in closed form -/

/-- **The average capped distance in closed form.** With `spread² = 2 * time`
and `cut = 2 * bound / slope_limit`, the average of `min(slope_limit * |shift|,
2 * bound)` over the bell is `slope_limit * spread * sqrt(2 / π) * (1 -
exp(-cut² / (2 * spread²))) + 2 * bound * erfc(cut / (spread * sqrt 2))`, with
`erfc = 1 - erf`. -/
theorem average_capped_distance_has_a_closed_form
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (slope_limit_pos : 0 < slope_limit) :
    let average     :=
      ∫ shift, min ((slope_limit : ℝ) * |shift|) (2 * bound)
        ∂(gaussianReal 0 (2 * time))
    let spread      := √(2 * (time : ℝ))
    let cut         := 2 * (bound : ℝ) / slope_limit
    let near_part   := slope_limit * spread * √(2 / PI)
      * (1 - Real.exp (-cut ^ 2 / (2 * spread ^ 2)))
    let far_part    := 2 * bound * (1 - GET_ERF (cut / (spread * √2)))
    average = near_part + far_part := by
  unfold_named_pieces
  set variance : ℝ≥0 := 2 * time with variance_def
  have variance_is_not_zero : variance ≠ 0 := mul_ne_zero two_ne_zero time_pos.ne'
  have variance_pos : (0 : ℝ) < variance := by
    exact_mod_cast pos_iff_ne_zero.mpr variance_is_not_zero
  have variance_is : (variance : ℝ) = 2 * time := by
    rw [variance_def]; push_cast; rfl
  have limit_pos : 0 < (slope_limit : ℝ) := by exact_mod_cast slope_limit_pos
  set cut := 2 * (bound : ℝ) / slope_limit with cut_def
  have cut_is_not_negative : 0 ≤ cut := by positivity
  have at_the_cut : (slope_limit : ℝ) * cut = 2 * bound := by
    rw [cut_def]; field_simp
  have bell_continuous := bell_is_continuous variance
  set capped := fun shift : ℝ => min ((slope_limit : ℝ) * |shift|) (2 * bound)
    with capped_def
  have capped_times_bell : Integrable
      (fun shift => BELL variance shift * capped shift) := by
    refine ((bell_is_integrable variance).mul_const (2 * (bound : ℝ))).mono'
      (by exact (by fun_prop : Continuous fun shift : ℝ =>
        BELL variance shift * capped shift).aestronglyMeasurable)
      (ae_of_all _ fun shift => ?_)
    have capped_is_not_negative : 0 ≤ capped shift :=
      le_min (by positivity) (by positivity)
    rw [Real.norm_eq_abs, abs_of_nonneg
      (mul_nonneg (gaussianPDFReal_nonneg _ _ _) capped_is_not_negative)]
    exact mul_le_mul_of_nonneg_left (min_le_right _ _)
      (gaussianPDFReal_nonneg _ _ _)
  have both_sides : ∫ shift, capped shift ∂(gaussianReal 0 variance)
      = 2 * ∫ shift in Ioi (0 : ℝ), BELL variance shift * capped shift := by
    rw [integral_gaussianReal_eq_integral_smul variance_is_not_zero]
    simp only [smul_eq_mul]
    rw [integral_over_the_line_folds_in_half _ capped_times_bell,
      ← integral_const_mul]
    refine setIntegral_congr_fun measurableSet_Ioi fun shift _ => ?_
    simp only [bell_is_even, capped_def, abs_neg, BELL]
    ring
  -- beyond the cut the distance is the cap
  have bell_tail : ∫ shift in Ioi cut, BELL variance shift
      = 1 / 2 - GET_ERF (cut / √(2 * variance)) / 2 := by
    have whole : ∫ shift in Ioi (0 : ℝ), BELL variance shift = 1 / 2 := by
      have total : ∫ shift, BELL variance shift = 1 :=
        integral_gaussianPDFReal_eq_one 0 variance_is_not_zero
      have folded := integral_over_the_line_folds_in_half _
        (bell_is_integrable variance)
      simp only [bell_is_even] at folded
      rw [total, integral_add (bell_is_integrable variance).integrableOn
        (bell_is_integrable variance).integrableOn] at folded
      linarith
    have split := intervalIntegral.integral_interval_add_Ioi (a := (0 : ℝ))
      (b := cut) (bell_is_integrable variance).integrableOn
      (bell_is_integrable variance).integrableOn
    rw [whole, bell_from_zero_is_half_the_error_function variance_is_not_zero] at split
    linarith
  have beyond : ∫ shift in Ioi cut, BELL variance shift * capped shift
      = 2 * bound * (1 / 2 - GET_ERF (cut / √(2 * variance)) / 2) := by
    rw [← bell_tail, ← integral_const_mul]
    refine setIntegral_congr_fun measurableSet_Ioi fun shift is_beyond => ?_
    have shift_is_large : cut < shift := is_beyond
    have : 2 * (bound : ℝ) ≤ slope_limit * |shift| := by
      rw [← at_the_cut, abs_of_nonneg (cut_is_not_negative.trans shift_is_large.le)]
      exact mul_le_mul_of_nonneg_left shift_is_large.le limit_pos.le
    simp only [capped_def]
    rw [min_eq_right this, mul_comm]
  have up_to : ∫ shift in (0 : ℝ)..cut, BELL variance shift * capped shift
      = slope_limit * variance * (BELL variance 0 - BELL variance cut) := by
    have as_a_slope : ∫ shift in (0 : ℝ)..cut, BELL variance shift * capped shift
        = ∫ shift in (0 : ℝ)..cut, slope_limit * variance
            * (shift / variance * BELL variance shift) := by
      refine intervalIntegral.integral_congr fun shift inside => ?_
      rw [uIcc_of_le cut_is_not_negative] at inside
      have : (slope_limit : ℝ) * |shift| ≤ 2 * bound := by
        rw [abs_of_nonneg inside.1, ← at_the_cut]
        exact mul_le_mul_of_nonneg_left inside.2 limit_pos.le
      simp only [capped_def]
      rw [min_eq_left this, abs_of_nonneg inside.1]
      field_simp
    have bell_falls : ∀ shift,
        HasDerivAt (fun shift => -BELL variance shift)
          (shift / variance * BELL variance shift) shift := fun shift => by
      have flipped := (bell_has_this_slope variance_is_not_zero shift).neg
      rw [neg_neg] at flipped
      exact flipped
    have area : ∫ shift in (0 : ℝ)..cut, shift / variance * BELL variance shift
        = -BELL variance cut - -BELL variance 0 :=
      intervalIntegral.integral_eq_sub_of_hasDerivAt
        (fun shift _ => bell_falls shift)
        ((by fun_prop : Continuous fun shift : ℝ =>
          shift / variance * BELL variance shift).intervalIntegrable _ _)
    rw [as_a_slope, intervalIntegral.integral_const_mul, area]
    ring
  have split := intervalIntegral.integral_interval_add_Ioi (a := (0 : ℝ))
    (b := cut) capped_times_bell.integrableOn capped_times_bell.integrableOn
  rw [both_sides, ← split, up_to, beyond]
  have same_reach : cut / √(2 * (variance : ℝ)) = cut / (√(2 * time) * √2) := by
    rw [variance_is, ← Real.sqrt_mul (by positivity), mul_comm (2 * (time : ℝ)) 2]
  have spread_squared : √(2 * (time : ℝ)) ^ 2 = variance := by
    rw [Real.sq_sqrt (by positivity), variance_is]
  have peak : (variance : ℝ) * BELL variance 0 * 2
      = √(2 * time) * √(2 / Real.pi) := by
    have at_the_top : BELL variance 0 = (√(2 * Real.pi * variance))⁻¹ := by
      rw [bell_is_the_exponential]; simp
    have spread_pos : 0 < √(2 * (time : ℝ)) :=
      Real.sqrt_pos.mpr (by rw [← variance_is]; exact variance_pos)
    have root_two_pi_pos : 0 < √(2 * Real.pi) :=
      Real.sqrt_pos.mpr (by positivity)
    have denominator : √(2 * Real.pi * variance)
        = √(2 * Real.pi) * √(2 * (time : ℝ)) := by
      rw [variance_is, Real.sqrt_mul (by positivity)]
    have ratio : √(2 / Real.pi) = 2 / √(2 * Real.pi) := by
      rw [eq_div_iff root_two_pi_pos.ne',
        ← Real.sqrt_mul (by positivity),
        show 2 / Real.pi * (2 * Real.pi) = 2 ^ 2 by
          field_simp,
        Real.sqrt_sq (by positivity)]
    rw [at_the_top, denominator, ratio, ← spread_squared]
    field_simp
  have at_the_end : BELL variance cut
      = BELL variance 0 * Real.exp (-cut ^ 2 / (2 * √(2 * time) ^ 2)) := by
    rw [spread_squared, bell_is_the_exponential, bell_is_the_exponential]
    simp
  show _ = slope_limit * √(2 * (time : ℝ)) * √(2 / Real.pi)
      * (1 - Real.exp (-cut ^ 2 / (2 * √(2 * time) ^ 2)))
    + 2 * bound * (1 - GET_ERF (cut / (√(2 * time) * √2)))
  rw [at_the_end, same_reach]
  linear_combination
    ((slope_limit : ℝ) * (1 - Real.exp (-cut ^ 2 / (2 * √(2 * time) ^ 2)))) * peak

end SquigglyLine
