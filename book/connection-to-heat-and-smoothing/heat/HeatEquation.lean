/-
Heat and the squiggly line: what an average against a bell curve does to a
curve.

`book/connection-to-heat-and-smoothing/heat-equation/README.md` has the plain English of every proof here.

**Heat for time `time`** is the average of the curve against a bell curve of
mean zero and variance `2 * time`:

    heated_curve(input) = average of curve(input + shift),
                          where shift is drawn from the bell curve
                          of variance 2 * time

This is the solution formula of the heat equation (`heated_curve` has time
derivative equal to its second derivative in `input`, and starts at `curve`),
and the file never needs the equation itself. The bell curve is even, so
`input + shift` and `input - shift` give the same average. A slope bound is
`LipschitzWith`, so no derivative is used anywhere.

What is proved:

* **A wave under heat** (statement 1). `amplitude * sin(frequency * input +
  phase)` stays a wave and shrinks by `exp(-frequency² * time)`, so its slope
  is at most `|amplitude| * |frequency| * exp(-frequency² * time)`, which is at
  most `|amplitude| / sqrt(2 * e * time)` whatever `frequency` is. The bound is
  reached at `frequency = 1 / sqrt(2 * time)`.
* **A bounded curve under heat** (statement 2). If `|curve| ≤ bound` then the
  heated curve is also bounded by `bound` and has slope at most
  `bound / sqrt(π * time)`. The proof splits the integral of the difference of
  two shifted bells at the point where they cross.
* **A curve of slope `slope_limit` under heat** (statement 3). Heat moves it by
  at most `slope_limit * sqrt(4 * time / π)`, the bound is reached by
  `slope_limit * |input|` at `0`, and the heated curve still has slope at most
  `slope_limit`.

Definitions:

| Name         | Meaning                                              |
|--------------|------------------------------------------------------|
| `APPLY_HEAT` | the curve after heat for a given time                |

Theorems, by statement:

* A wave: `heat_keeps_a_wave_a_wave`,
  `heated_wave_has_slope_fading_with_frequency`,
  `fading_slope_of_a_wave_is_at_most_one_over_root_two_e_time`,
  `heated_wave_has_slope_at_most_one_over_root_two_e_time`,
  `fading_slope_reaches_one_over_root_two_e_time`.
* A bounded curve: `heated_curve_is_bounded_by_the_same_bound`,
  `heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time`, with the
  area between two bells in
  `two_shifted_heat_bells_differ_by_at_most_shift_over_root_pi_time`.
* A curve of slope `slope_limit`:
  `average_distance_under_the_heat_bell_is_root_four_time_over_pi`,
  `heat_moves_a_slope_limit_curve_by_at_most_slope_limit_times_root`,
  `heat_keeps_a_slope_limit`, `heat_moves_the_cone_by_exactly_that_much`.
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.Probability.Distributions.Gaussian.Real
import «reading-the-proofs».«reading-a-proof».Style
import «connection-to-the-shape-of-a-network».«the-lift».RandomFourier

namespace SquigglyLine

open MeasureTheory ProbabilityTheory NNReal

/-- **The curve after heat for a given time.** The average of `curve (input +
shift)` over shifts drawn from the bell curve of mean zero and variance
`2 * time`. With `time = 0` the bell curve is a single point at zero and the
curve is unchanged.
Python: `np.mean(curve(input + rng.normal(0, np.sqrt(2 * time), size=N)))`,
with `N` large. -/
noncomputable def APPLY_HEAT
    (time : ℝ≥0)
    (curve : RealFunction) : RealFunction :=
  fun input => ∫ shift, curve (input + shift) ∂(gaussianReal 0 (2 * time))

/-- A sine under a bell curve averages to zero: the bell curve is even and the
sine is odd. -/
lemma average_sine_under_a_bell_curve_is_zero
    (variance : ℝ≥0)
    (gap : ℝ) :
    ∫ shift, Real.sin (gap * shift) ∂(gaussianReal 0 variance) = 0 := by
  have mirrored :=
    integral_map (μ := gaussianReal 0 variance)
      (φ := fun shift : ℝ => -shift)
      (f := fun shift : ℝ => Real.sin (gap * shift))
      measurable_neg.aemeasurable
      (by fun_prop : Continuous fun shift : ℝ => Real.sin (gap * shift)
        ).aestronglyMeasurable
  rw [gaussianReal_map_neg, neg_zero] at mirrored
  simp only [mul_neg, Real.sin_neg, integral_neg] at mirrored
  linarith

/-- **Heat keeps a wave a wave.** Heat for time `time` turns
`amplitude * sin(frequency * input + phase)` into the same wave times
`exp(-frequency² * time)`. -/
theorem heat_keeps_a_wave_a_wave
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (time : ℝ≥0) :
    let wave         := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let fade         := Real.exp (-(frequency ^ 2 * time))  -- the average cosine under a bell curve of variance `2 * time`
    let faded_wave   := fun input : ℝ =>
      amplitude * fade * Real.sin (frequency * input + phase)
    let heated_wave  := APPLY_HEAT time wave
    heated_wave = faded_wave := by
  unfold_named_pieces
  funext input
  unfold APPLY_HEAT
  have split_sine : ∀ shift : ℝ,
      amplitude * Real.sin (frequency * (input + shift) + phase)
        = (amplitude * Real.sin (frequency * input + phase))
            * Real.cos (frequency * shift)
          + (amplitude * Real.cos (frequency * input + phase))
            * Real.sin (frequency * shift) := fun shift => by
    rw [show frequency * (input + shift) + phase
        = (frequency * input + phase) + frequency * shift by ring,
      Real.sin_add]
    ring
  simp only [split_sine]
  have cosine_integrable :
      Integrable (fun shift : ℝ => Real.cos (frequency * shift))
        (gaussianReal 0 (2 * time)) :=
    (integrable_const (1 : ℝ)).mono'
      (by fun_prop : Continuous fun shift : ℝ =>
        Real.cos (frequency * shift)).aestronglyMeasurable
      (ae_of_all _ fun shift => by simpa using Real.abs_cos_le_one _)
  have sine_integrable :
      Integrable (fun shift : ℝ => Real.sin (frequency * shift))
        (gaussianReal 0 (2 * time)) :=
    (integrable_const (1 : ℝ)).mono'
      (by fun_prop : Continuous fun shift : ℝ =>
        Real.sin (frequency * shift)).aestronglyMeasurable
      (ae_of_all _ fun shift => by simpa using Real.abs_sin_le_one _)
  rw [integral_add (cosine_integrable.const_mul _)
      (sine_integrable.const_mul _),
    integral_const_mul, integral_const_mul,
    average_sine_under_a_bell_curve_is_zero,
    average_cosine_under_a_bell_curve_is_a_bump]
  push_cast
  have exponent_is_fade :
      -(2 * (time : ℝ) * frequency ^ 2) / 2 = -(frequency ^ 2 * time) := by
    ring
  rw [exponent_is_fade]
  ring

/-- **A heated wave has slope `|amplitude| * |frequency| * fade`.** The wave
shrinks by `fade = exp(-frequency² * time)` and keeps its frequency. -/
theorem heated_wave_has_slope_fading_with_frequency
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (time : ℝ≥0) :
    let wave           := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let fade           := Real.exp (-(frequency ^ 2 * time))
    let slope_limit    : ℝ≥0 :=
      Real.toNNReal (|amplitude| * |frequency| * fade)
    let heated_wave    := APPLY_HEAT time wave
    LipschitzWith slope_limit heated_wave := by
  unfold_named_pieces
  rw [heat_keeps_a_wave_a_wave amplitude frequency phase time]
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  have fade_pos : 0 < Real.exp (-(frequency ^ 2 * time)) := Real.exp_pos _
  rw [Real.coe_toNNReal _ (by positivity), Real.dist_eq, Real.dist_eq]
  have sine_gap := Real.abs_sin_sub_sin_le
    (frequency * input + phase) (frequency * other_input + phase)
  have difference_is_a_gap :
      amplitude * Real.exp (-(frequency ^ 2 * time))
          * Real.sin (frequency * input + phase)
        - amplitude * Real.exp (-(frequency ^ 2 * time))
          * Real.sin (frequency * other_input + phase)
      = amplitude * Real.exp (-(frequency ^ 2 * time))
        * (Real.sin (frequency * input + phase)
          - Real.sin (frequency * other_input + phase)) := by ring
  rw [difference_is_a_gap, abs_mul, abs_mul, abs_of_pos fade_pos]
  have angle_gap :
      |frequency * input + phase - (frequency * other_input + phase)|
        = |frequency| * |input - other_input| := by
    rw [← abs_mul]
    congr 1
    ring
  rw [angle_gap] at sine_gap
  calc |amplitude| * Real.exp (-(frequency ^ 2 * time))
        * |Real.sin (frequency * input + phase)
          - Real.sin (frequency * other_input + phase)|
      ≤ |amplitude| * Real.exp (-(frequency ^ 2 * time))
        * (|frequency| * |input - other_input|) := by gcongr
    _ = |amplitude| * |frequency| * Real.exp (-(frequency ^ 2 * time))
        * |input - other_input| := by ring

/-- **The fade of a wave is at most one over the root of two e times time.**
Whatever the frequency, `|frequency| * exp(-frequency² * time)` is at most
`1 / sqrt(2 * e * time)`. Put `scaled_time = 2 * frequency² * time`: the
claim is `scaled_time * exp(-scaled_time) * e ≤ 1`, which is
`scaled_time + 1 ≤ exp scaled_time` shifted by one. -/
theorem fading_slope_of_a_wave_is_at_most_one_over_root_two_e_time
    (frequency : ℝ)
    (time : ℝ≥0)
    (time_pos : 0 < time) :
    let fading_slope := |frequency| * Real.exp (-(frequency ^ 2 * time))
    let ceiling      := 1 / Real.sqrt (2 * Real.exp 1 * time)
    fading_slope ≤ ceiling := by
  unfold_named_pieces
  have time_real_pos : (0 : ℝ) < time := by exact_mod_cast time_pos
  have root_pos : 0 < Real.sqrt (2 * Real.exp 1 * time) :=
    Real.sqrt_pos.mpr (by positivity)
  rw [le_div_iff₀ root_pos]
  have fading_slope_nonneg :
      0 ≤ |frequency| * Real.exp (-(frequency ^ 2 * time))
        * Real.sqrt (2 * Real.exp 1 * time) := by
    positivity
  refine (pow_le_one_iff_of_nonneg fading_slope_nonneg (two_ne_zero)).mp ?_
  -- the square of the left side is `scaled_time * exp(-scaled_time) * e`,
  -- with `scaled_time = 2 * frequency² * time`
  have square_of_root : Real.sqrt (2 * Real.exp 1 * time) ^ 2
      = 2 * Real.exp 1 * time := Real.sq_sqrt (by positivity)
  have square_of_exp : Real.exp (-(frequency ^ 2 * time)) ^ 2
      = Real.exp (-(2 * frequency ^ 2 * time)) := by
    rw [← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  have wave_bound : 2 * frequency ^ 2 * time * Real.exp 1
      ≤ Real.exp (2 * frequency ^ 2 * time) := by
    have shifted := Real.add_one_le_exp (2 * frequency ^ 2 * time - 1)
    have split : Real.exp (2 * frequency ^ 2 * time)
        = Real.exp (2 * frequency ^ 2 * time - 1) * Real.exp 1 := by
      rw [← Real.exp_add]
      congr 1
      ring
    rw [split]
    have exp_one_pos := Real.exp_pos 1
    nlinarith
  have cancel : Real.exp (-(2 * frequency ^ 2 * time))
      * Real.exp (2 * frequency ^ 2 * time) = 1 := by
    rw [← Real.exp_add]
    simp
  calc (|frequency| * Real.exp (-(frequency ^ 2 * time))
        * Real.sqrt (2 * Real.exp 1 * time)) ^ 2
      = (2 * frequency ^ 2 * time * Real.exp 1)
        * Real.exp (-(2 * frequency ^ 2 * time)) := by
        rw [mul_pow, mul_pow, sq_abs, square_of_exp, square_of_root]
        ring
    _ ≤ Real.exp (2 * frequency ^ 2 * time)
        * Real.exp (-(2 * frequency ^ 2 * time)) := by
        gcongr
    _ = 1 := by rw [mul_comm]; exact cancel
    _ ≤ 1 := le_rfl

/-- **After time `time`, a wave has slope at most `1 / sqrt(2 * e * time)`
times its amplitude, whatever its frequency.** Heat multiplies the slope of a
wave by `exp(-frequency² * time)`, which beats any growth of the frequency. -/
theorem heated_wave_has_slope_at_most_one_over_root_two_e_time
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (time : ℝ≥0)
    (time_pos : 0 < time) :
    let wave           := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let slope_limit    : ℝ≥0 :=
      Real.toNNReal (|amplitude| / Real.sqrt (2 * Real.exp 1 * time))
    let heated_wave    := APPLY_HEAT time wave
    LipschitzWith slope_limit heated_wave := by
  unfold_named_pieces
  have fading := fading_slope_of_a_wave_is_at_most_one_over_root_two_e_time
    frequency time time_pos
  simp only at fading
  refine (heated_wave_has_slope_fading_with_frequency
    amplitude frequency phase time).weaken ?_
  refine Real.toNNReal_le_toNNReal ?_
  calc |amplitude| * |frequency| * Real.exp (-(frequency ^ 2 * time))
      = |amplitude| * (|frequency| * Real.exp (-(frequency ^ 2 * time))) := by
        ring
    _ ≤ |amplitude| * (1 / Real.sqrt (2 * Real.exp 1 * time)) := by
        gcongr
    _ = |amplitude| / Real.sqrt (2 * Real.exp 1 * time) := by ring

/-- **The bound is reached.** At the frequency `1 / sqrt(2 * time)` the fade
times the frequency equals `1 / sqrt(2 * e * time)`: no smaller constant holds
for every frequency. -/
theorem fading_slope_reaches_one_over_root_two_e_time
    (time : ℝ≥0)
    (time_pos : 0 < time) :
    let best_frequency := 1 / Real.sqrt (2 * time)
    let fading_slope   :=
      |best_frequency| * Real.exp (-(best_frequency ^ 2 * time))
    let ceiling        := 1 / Real.sqrt (2 * Real.exp 1 * time)
    fading_slope = ceiling := by
  unfold_named_pieces
  have time_real_pos : (0 : ℝ) < time := by exact_mod_cast time_pos
  have root_pos : 0 < Real.sqrt (2 * (time : ℝ)) :=
    Real.sqrt_pos.mpr (by positivity)
  have exponent_is_half :
      -((1 / Real.sqrt (2 * (time : ℝ))) ^ 2 * time) = -(1 / 2) := by
    rw [div_pow, Real.sq_sqrt (by positivity)]
    field_simp
  have root_splits : Real.sqrt (2 * Real.exp 1 * time)
      = Real.sqrt (2 * time) * Real.exp (1 / 2) := by
    rw [Real.exp_half, ← Real.sqrt_mul (by positivity)]
    congr 1
    ring
  rw [exponent_is_half, root_splits, abs_of_pos (by positivity),
    Real.exp_neg]
  have exp_half_pos := Real.exp_pos (1 / 2)
  field_simp

/-! ### Two bells, one shifted

The next lemma is the heart of statement 2. Two copies of a bump, one moved
by `shift`, cross at the middle point `-shift / 2`. The shifted copy is higher
on the left of the middle and lower on the right, and the two areas between
the copies are equal because the totals are equal. So the area between them
is twice the area of the shifted copy minus the copy, left of the middle. That
area is at most `shift * peak`. -/

/-- **Two copies of a bump, one moved by `shift`, differ by at most twice
`shift * peak` in area.** The bump rises up to the middle point `-shift / 2`
(where the two copies cross) and falls after it, and its highest value is
`peak`. -/
lemma two_shifted_copies_differ_by_at_most_shift_times_two_peaks
    (bump : RealFunction)
    (bump_is_integrable : Integrable bump)
    (shift : ℝ)
    (peak : ℝ)
    (shift_nonneg : 0 ≤ shift)
    (bump_is_at_most_peak : ∀ point, bump point ≤ peak)
    (bump_rises_before_middle :
      ∀ point, point ≤ -shift / 2 → bump point ≤ bump (point + shift))
    (bump_falls_after_middle :
      ∀ point, -shift / 2 ≤ point → bump (point + shift) ≤ bump point) :
    ∫ point, |bump (point + shift) - bump point| ≤ 2 * (shift * peak) := by
  set middle := -shift / 2 with middle_def
  have shifted_is_integrable : Integrable (fun point => bump (point + shift)) :=
    bump_is_integrable.comp_add_right shift
  have difference_is_integrable :
      Integrable (fun point => bump (point + shift) - bump point) :=
    shifted_is_integrable.sub bump_is_integrable
  -- the shifted copy and the copy have the same area
  have total_is_zero : ∫ point, (bump (point + shift) - bump point) = 0 := by
    rw [integral_sub shifted_is_integrable bump_is_integrable,
      integral_add_right_eq_self bump shift, sub_self]
  -- left of the middle, the difference is the area of the bump from `middle`
  -- to `middle + shift`
  have left_part :
      ∫ point in Set.Iic middle, (bump (point + shift) - bump point)
      = ∫ point in middle..(middle + shift), bump point := by
    rw [integral_sub shifted_is_integrable.integrableOn
      bump_is_integrable.integrableOn]
    have moved := (measurePreserving_add_right volume shift
      ).setIntegral_preimage_emb (measurableEmbedding_addRight shift) bump
      (Set.Iic (middle + shift))
    rw [Set.preimage_add_const_Iic, add_sub_cancel_right] at moved
    rw [moved, intervalIntegral.integral_Iic_sub_Iic
      bump_is_integrable.integrableOn bump_is_integrable.integrableOn]
  have left_part_is_at_most_shift_times_peak :
      ∫ point in Set.Iic middle, (bump (point + shift) - bump point)
        ≤ shift * peak := by
    rw [left_part]
    have area_bound := intervalIntegral.integral_mono_on
      (a := middle) (b := middle + shift) (by linarith) (f := bump)
      (g := fun _ => peak) bump_is_integrable.intervalIntegrable
      intervalIntegrable_const (fun point _ => bump_is_at_most_peak point)
    simpa using area_bound
  -- right of the middle, minus the difference has the same area
  have right_part :
      ∫ point in Set.Ioi middle, -(bump (point + shift) - bump point)
        = ∫ point in Set.Iic middle, (bump (point + shift) - bump point) := by
    rw [integral_neg]
    have split := intervalIntegral.integral_Iic_add_Ioi
      difference_is_integrable.integrableOn
      difference_is_integrable.integrableOn (b := middle)
    linarith [split, total_is_zero]
  have absolute_value_on_the_left :
      ∫ point in Set.Iic middle, |bump (point + shift) - bump point|
        = ∫ point in Set.Iic middle, (bump (point + shift) - bump point) := by
    refine setIntegral_congr_fun measurableSet_Iic fun point point_left => ?_
    exact abs_of_nonneg
      (sub_nonneg.mpr (bump_rises_before_middle point point_left))
  have absolute_value_on_the_right :
      ∫ point in Set.Ioi middle, |bump (point + shift) - bump point|
        = ∫ point in Set.Ioi middle, -(bump (point + shift) - bump point) :=
      by
    refine setIntegral_congr_fun measurableSet_Ioi fun point point_right => ?_
    exact abs_of_nonpos
      (sub_nonpos.mpr (bump_falls_after_middle point (le_of_lt point_right)))
  rw [← intervalIntegral.integral_Iic_add_Ioi
      difference_is_integrable.abs.integrableOn
      difference_is_integrable.abs.integrableOn (b := middle),
    absolute_value_on_the_left, absolute_value_on_the_right, right_part]
  linarith

/-- **Two bells of variance `2 * time`, one moved by `shift`, differ in area by
at most `shift / sqrt(π * time)`.** This is the fifth fact about the heat
kernel (K5 of the page). -/
lemma two_shifted_heat_bells_differ_by_at_most_shift_over_root_pi_time
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (shift : ℝ)
    (shift_nonneg : 0 ≤ shift) :
    let bell        := gaussianPDFReal 0 (2 * time)
    let bell_gap    := ∫ point, |bell (point + shift) - bell point|
    let ceiling     := shift / Real.sqrt (PI * time)  -- twice `shift * peak`, with peak `1 / (2 * sqrt (PI * time))`
    bell_gap ≤ ceiling := by
  unfold_named_pieces
  have variance_ne : (2 * time : ℝ≥0) ≠ 0 :=
    mul_ne_zero two_ne_zero time_pos.ne'
  have time_real_pos : (0 : ℝ) < time := by exact_mod_cast time_pos
  have variance_real_pos : (0 : ℝ) < ((2 * time : ℝ≥0) : ℝ) := by
    exact_mod_cast pos_iff_ne_zero.mpr variance_ne
  have peak_value : gaussianPDFReal 0 (2 * time) 0
      = (Real.sqrt (2 * Real.pi * ((2 * time : ℝ≥0) : ℝ)))⁻¹ := by
    simp [gaussianPDFReal]
  have root_of_variance :
      Real.sqrt (2 * Real.pi * ((2 * time : ℝ≥0) : ℝ))
        = 2 * Real.sqrt (Real.pi * time) := by
    rw [show 2 * Real.pi * ((2 * time : ℝ≥0) : ℝ)
        = 2 ^ 2 * (Real.pi * time) by push_cast; ring,
      Real.sqrt_mul (by positivity), Real.sqrt_sq (by norm_num)]
  -- the bell is higher where the point is nearer zero
  have bell_is_higher_nearer_zero : ∀ point other_point : ℝ,
      other_point ^ 2 ≤ point ^ 2 →
      gaussianPDFReal 0 (2 * time) point
        ≤ gaussianPDFReal 0 (2 * time) other_point := by
    intro point other_point nearer
    unfold gaussianPDFReal
    refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr ?_) (by positivity)
    simp only [sub_zero]
    refine div_le_div_of_nonneg_right ?_ (by linarith)
    linarith
  have area_bound :=
    two_shifted_copies_differ_by_at_most_shift_times_two_peaks
      (gaussianPDFReal 0 (2 * time))
      (integrable_gaussianPDFReal 0 (2 * time))
      shift (gaussianPDFReal 0 (2 * time) 0) shift_nonneg
      (fun point =>
        bell_is_higher_nearer_zero point 0 (by nlinarith [sq_nonneg point]))
      (fun point point_left =>
        bell_is_higher_nearer_zero _ _ (by nlinarith))
      (fun point point_right =>
        bell_is_higher_nearer_zero _ _ (by nlinarith))
  refine area_bound.trans (le_of_eq ?_)
  rw [peak_value, root_of_variance]
  have root_pos : 0 < Real.sqrt (Real.pi * time) :=
    Real.sqrt_pos.mpr (by positivity)
  field_simp

/-- **Heat does not make a curve larger.** If `|curve| ≤ bound` then the
heated curve is also at most `bound`: an average of numbers at most `bound` is
at most `bound`. -/
theorem heated_curve_is_bounded_by_the_same_bound
    (curve : RealFunction)
    (bound : ℝ)
    (time : ℝ≥0)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (input : ℝ) :
    let heated_curve := APPLY_HEAT time curve
    |heated_curve input| ≤ bound := by
  unfold_named_pieces
  unfold APPLY_HEAT
  have average_bound := norm_integral_le_of_norm_le_const
    (μ := gaussianReal 0 (2 * time)) (f := fun shift => curve (input + shift))
    (C := bound)
    (ae_of_all _ fun shift => by simpa using curve_is_bounded (input + shift))
  simpa using average_bound

/-- **After time `time`, a curve bounded by `bound` has slope at most
`bound / sqrt(π * time)`.** However squiggly the curve is, it only has to be
bounded and measurable. The slope of the heated curve falls like
`1 / sqrt(time)`.

The proof moves the average at `input` by the gap `other_input - input`, so
the two heated values are averages of the same curve against two bells, one
moved by the gap. Their difference is at most `bound` times the area between
the two bells. -/
theorem heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time
    (curve : RealFunction)
    (bound : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (curve_is_measurable : Measurable curve)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound) :
    let slope_limit  : ℝ≥0 := Real.toNNReal (bound / Real.sqrt (PI * time))  -- `bound` times the area between two bells
    let heated_curve := APPLY_HEAT time curve
    LipschitzWith slope_limit heated_curve := by
  unfold_named_pieces
  have variance_ne : (2 * time : ℝ≥0) ≠ 0 :=
    mul_ne_zero two_ne_zero time_pos.ne'
  have time_real_pos : (0 : ℝ) < time := by exact_mod_cast time_pos
  -- the heated curve as an integral against the density of the bell
  have heated_is_an_integral : ∀ input : ℝ, APPLY_HEAT time curve input
      = ∫ shift,
          gaussianPDFReal 0 (2 * time) shift * curve (input + shift) := by
    intro input
    unfold APPLY_HEAT
    rw [integral_gaussianReal_eq_integral_smul variance_ne]
    simp only [smul_eq_mul]
  have slope_when_ordered :
      ∀ input other_input : ℝ, input ≤ other_input →
      |APPLY_HEAT time curve input - APPLY_HEAT time curve other_input|
        ≤ (bound : ℝ) / Real.sqrt (PI * time) * |input - other_input| := by
    intro input other_input input_is_left
    set gap := other_input - input with gap_def
    have gap_nonneg : 0 ≤ gap := by linarith
    -- move the first integral by `gap`: both are then averages of
    -- `curve (other_input + _)`, against a moved bell and the bell
    have moved : APPLY_HEAT time curve input
        = ∫ shift, gaussianPDFReal 0 (2 * time) (shift + gap)
            * curve (other_input + shift) := by
      rw [heated_is_an_integral,
        ← integral_add_right_eq_self (fun shift =>
          gaussianPDFReal 0 (2 * time) shift * curve (input + shift)) gap]
      refine integral_congr_ae (ae_of_all _ fun shift => ?_)
      simp only [gap_def]
      congr 2
      ring
    have moved_is_integrable : Integrable (fun shift =>
        gaussianPDFReal 0 (2 * time) (shift + gap)
          * curve (other_input + shift)) :=
      ((integrable_gaussianPDFReal 0 (2 * time)).comp_add_right gap).mul_bdd
        (c := bound)
        (curve_is_measurable.comp (measurable_const_add _)).aestronglyMeasurable
        (ae_of_all _ fun shift => by simpa using curve_is_bounded _)
    have bell_is_integrable : Integrable (fun shift =>
        gaussianPDFReal 0 (2 * time) shift * curve (other_input + shift)) :=
      (integrable_gaussianPDFReal 0 (2 * time)).mul_bdd
        (c := bound)
        (curve_is_measurable.comp (measurable_const_add _)).aestronglyMeasurable
        (ae_of_all _ fun shift => by simpa using curve_is_bounded _)
    have difference : APPLY_HEAT time curve input
        - APPLY_HEAT time curve other_input
        = ∫ shift, (gaussianPDFReal 0 (2 * time) (shift + gap)
            - gaussianPDFReal 0 (2 * time) shift)
            * curve (other_input + shift) := by
      rw [moved, heated_is_an_integral other_input,
        ← integral_sub moved_is_integrable bell_is_integrable]
      refine integral_congr_ae (ae_of_all _ fun shift => ?_)
      simp only
      ring
    have bells_are_close :=
      two_shifted_heat_bells_differ_by_at_most_shift_over_root_pi_time
        time time_pos gap gap_nonneg
    simp only at bells_are_close
    have ceiling_is_integrable : Integrable (fun shift =>
        (bound : ℝ) * |gaussianPDFReal 0 (2 * time) (shift + gap)
          - gaussianPDFReal 0 (2 * time) shift|) :=
      (((integrable_gaussianPDFReal 0 (2 * time)).comp_add_right gap).sub
        (integrable_gaussianPDFReal 0 (2 * time))).abs.const_mul _
    rw [difference, ← Real.norm_eq_abs]
    refine (norm_integral_le_of_norm_le ceiling_is_integrable
      (ae_of_all _ fun shift => ?_)).trans ?_
    · rw [norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, mul_comm]
      exact mul_le_mul_of_nonneg_right (by simpa using curve_is_bounded _)
        (abs_nonneg _)
    · rw [integral_const_mul,
        abs_of_nonpos (by linarith : input - other_input ≤ 0), neg_sub,
        ← gap_def]
      calc (bound : ℝ) * ∫ shift,
            |gaussianPDFReal 0 (2 * time) (shift + gap)
              - gaussianPDFReal 0 (2 * time) shift|
          ≤ bound * (gap / Real.sqrt (PI * time)) := by gcongr
        _ = bound / Real.sqrt (PI * time) * gap := by ring
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  rw [Real.coe_toNNReal _ (by positivity), Real.dist_eq, Real.dist_eq]
  rcases le_total input other_input with input_is_left | input_is_right
  · exact slope_when_ordered input other_input input_is_left
  · rw [abs_sub_comm, abs_sub_comm input]
    exact slope_when_ordered other_input input input_is_right

/-- **The average distance under a bell curve is twice the variance times its
peak.** For the bell curve of variance `variance`, the mean of `|shift|` is
`2 * variance * density at zero`. The bell has the antiderivative
`-variance * bell` for `shift * bell`, which goes to zero at infinity. -/
lemma average_distance_under_a_bell_curve_is_twice_variance_times_peak
    (variance : ℝ≥0)
    (variance_ne : variance ≠ 0) :
    let bell_curve       := gaussianReal 0 variance
    let average_distance := ∫ shift, |shift| ∂bell_curve
    let peak             := gaussianPDFReal 0 variance 0
    average_distance = 2 * (variance * peak) := by
  unfold_named_pieces
  have variance_pos : (0 : ℝ) < variance := by
    exact_mod_cast pos_iff_ne_zero.mpr variance_ne
  set peak : ℝ := (Real.sqrt (2 * Real.pi * variance))⁻¹ with peak_def
  have density_form : ∀ point : ℝ, gaussianPDFReal 0 variance point
      = peak * Real.exp (-(1 / (2 * variance)) * point ^ 2) := by
    intro point
    unfold gaussianPDFReal
    rw [← peak_def]
    congr 2
    field_simp
    ring
  have density_is_even : ∀ point : ℝ, gaussianPDFReal 0 variance |point|
      = gaussianPDFReal 0 variance point := by
    intro point
    rw [density_form, density_form, sq_abs]
  rw [integral_gaussianReal_eq_integral_smul variance_ne]
  simp only [smul_eq_mul]
  have as_function_of_abs : ∀ point : ℝ,
      gaussianPDFReal 0 variance point * |point|
        = (fun input => input * gaussianPDFReal 0 variance input) |point| := by
    intro point
    simp only [density_is_even]
    ring
  simp only [as_function_of_abs]
  -- the bell is even, so the integral is twice the integral over `0 < shift`
  rw [integral_comp_abs
    (f := fun input => input * gaussianPDFReal 0 variance input)]
  congr 1
  have antiderivative : ∀ point ∈ Set.Ici (0 : ℝ),
      HasDerivAt
        (fun input => -((variance : ℝ) * gaussianPDFReal 0 variance input))
        (point * gaussianPDFReal 0 variance point) point := by
    intro point _
    have exponent : HasDerivAt
        (fun input : ℝ => -(1 / (2 * (variance : ℝ))) * input ^ 2)
        (-(1 / (2 * (variance : ℝ))) * (2 * point)) point := by
      simpa using
        ((hasDerivAt_pow 2 point).const_mul (-(1 / (2 * (variance : ℝ)))))
    have whole := (((exponent.exp).const_mul peak).const_mul
      (variance : ℝ)).neg
    simp only [density_form]
    convert whole using 1
    field_simp
  have derivative_is_integrable : IntegrableOn
      (fun input => input * gaussianPDFReal 0 variance input) (Set.Ioi 0) := by
    have := (integrable_mul_exp_neg_mul_sq
      (b := 1 / (2 * (variance : ℝ))) (by positivity)).const_mul peak
    refine this.integrableOn.congr_fun (fun point _ => ?_) measurableSet_Ioi
    simp only [density_form]
    ring_nf
  have antiderivative_goes_to_zero : Filter.Tendsto
      (fun input => -((variance : ℝ) * gaussianPDFReal 0 variance input))
      Filter.atTop (nhds 0) := by
    have exponent_goes_down : Filter.Tendsto
        (fun input : ℝ => -(1 / (2 * (variance : ℝ))) * input ^ 2)
        Filter.atTop Filter.atBot := by
      refine Filter.Tendsto.const_mul_atTop_of_neg (by simp; positivity) ?_
      exact Filter.tendsto_pow_atTop (by norm_num)
    have := ((Real.tendsto_exp_atBot.comp exponent_goes_down).const_mul
      peak).const_mul (variance : ℝ) |>.neg
    simpa [density_form] using this
  have fundamental := integral_Ioi_of_hasDerivAt_of_tendsto' (m := 0)
    antiderivative derivative_is_integrable antiderivative_goes_to_zero
  rw [fundamental]
  simp

/-- **The average distance under the heat bell is `sqrt(4 * time / π)`.**
The mean of `|shift|` for a shift drawn from the bell curve of variance
`2 * time` (K3 of the page). It grows like `sqrt(time)`. -/
theorem average_distance_under_the_heat_bell_is_root_four_time_over_pi
    (time : ℝ≥0)
    (time_pos : 0 < time) :
    let bell_curve       := gaussianReal 0 (2 * time)
    let average_distance := ∫ shift, |shift| ∂bell_curve
    average_distance = Real.sqrt (4 * time / PI) := by  -- twice `variance * peak`, with variance `2 * time`
  unfold_named_pieces
  have variance_ne : (2 * time : ℝ≥0) ≠ 0 :=
    mul_ne_zero two_ne_zero time_pos.ne'
  have time_real_pos : (0 : ℝ) < time := by exact_mod_cast time_pos
  have formula :=
    average_distance_under_a_bell_curve_is_twice_variance_times_peak
      (2 * time) variance_ne
  simp only at formula
  rw [formula]
  have peak_value : gaussianPDFReal 0 (2 * time) 0
      = (Real.sqrt (2 * Real.pi * ((2 * time : ℝ≥0) : ℝ)))⁻¹ := by
    simp [gaussianPDFReal]
  have root_of_variance :
      Real.sqrt (2 * Real.pi * ((2 * time : ℝ≥0) : ℝ))
        = 2 * Real.sqrt (Real.pi * time) := by
    rw [show 2 * Real.pi * ((2 * time : ℝ≥0) : ℝ)
        = 2 ^ 2 * (Real.pi * time) by push_cast; ring,
      Real.sqrt_mul (by positivity), Real.sqrt_sq (by norm_num)]
  rw [peak_value, root_of_variance]
  have pi_pos := Real.pi_pos
  have root_pi_pos : 0 < Real.sqrt Real.pi := Real.sqrt_pos.mpr pi_pos
  have root_time_pos : 0 < Real.sqrt time := Real.sqrt_pos.mpr time_real_pos
  rw [show (4 : ℝ) * time = 2 ^ 2 * time by ring,
    Real.sqrt_div (by positivity),
    Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2 ^ 2) (time : ℝ),
    Real.sqrt_sq (by norm_num), Real.sqrt_mul pi_pos.le (time : ℝ)]
  push_cast
  have time_is_a_square : (time : ℝ) = Real.sqrt time * Real.sqrt time :=
    (Real.mul_self_sqrt time_real_pos.le).symm
  field_simp
  nlinarith [time_is_a_square]

/-- A curve with a slope limit has a finite average under any bell curve: it
grows at most linearly, and a bell curve has a finite mean distance. -/
lemma curve_with_a_slope_limit_has_a_finite_average
    (curve : RealFunction)
    (slope_limit : ℝ≥0)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (variance : ℝ≥0)
    (input : ℝ) :
    Integrable (fun shift => curve (input + shift))
      (gaussianReal 0 variance) := by
  have distance_is_integrable :
      Integrable (fun shift : ℝ => |shift|) (gaussianReal 0 variance) :=
    (memLp_id_gaussianReal' (μ := 0) (v := variance) 1
      ENNReal.one_ne_top).integrable le_rfl |>.norm
  refine ((integrable_const |curve input|).add
    (distance_is_integrable.const_mul (slope_limit : ℝ))).mono' ?_
    (ae_of_all _ fun shift => ?_)
  · exact (slope_is_bounded.continuous.comp
      (continuous_const.add continuous_id)).aestronglyMeasurable
  · have gap := slope_is_bounded.dist_le_mul (input + shift) input
    rw [Real.dist_eq, Real.dist_eq] at gap
    simp only [add_sub_cancel_left] at gap
    simp only [Real.norm_eq_abs, Pi.add_apply]
    calc |curve (input + shift)|
        = |curve input + (curve (input + shift) - curve input)| := by ring_nf
      _ ≤ |curve input| + |curve (input + shift) - curve input| :=
        abs_add_le _ _
      _ ≤ _ := by linarith

/-- **Heat moves a curve of slope at most `slope_limit` by at most
`slope_limit * sqrt(4 * time / π)`.** At every input. The curve moves by at
most `slope_limit * |shift|` at a shift, and the average of `|shift|` is
`sqrt(4 * time / π)`. -/
theorem heat_moves_a_slope_limit_curve_by_at_most_slope_limit_times_root
    (curve : RealFunction)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (input : ℝ) :
    let heated_curve := APPLY_HEAT time curve
    let movement     := |heated_curve input - curve input|
    let ceiling      := slope_limit * Real.sqrt (4 * time / PI)
    movement ≤ ceiling := by
  unfold_named_pieces
  have distance_is_integrable : Integrable (fun shift : ℝ => |shift|)
      (gaussianReal 0 (2 * time)) :=
    (memLp_id_gaussianReal' (μ := 0) (v := 2 * time) 1
      ENNReal.one_ne_top).integrable le_rfl |>.norm
  have curve_is_integrable := curve_with_a_slope_limit_has_a_finite_average
    curve slope_limit slope_is_bounded (2 * time) input
  -- the mean of a constant is the constant, so subtract it inside
  have centred : APPLY_HEAT time curve input - curve input
      = ∫ shift, (curve (input + shift) - curve input)
        ∂(gaussianReal 0 (2 * time)) := by
    unfold APPLY_HEAT
    rw [integral_sub curve_is_integrable (integrable_const _)]
    simp
  rw [centred,
    ← average_distance_under_the_heat_bell_is_root_four_time_over_pi time
      time_pos,
    ← integral_const_mul, ← Real.norm_eq_abs]
  refine norm_integral_le_of_norm_le (distance_is_integrable.const_mul _)
    (ae_of_all _ fun shift => ?_)
  have gap := slope_is_bounded.dist_le_mul (input + shift) input
  rw [Real.dist_eq, Real.dist_eq] at gap
  simpa using gap

/-- **Heat does not steepen a curve.** If the curve has slope at most
`slope_limit`, so has the heated curve: it is an average of shifted copies of
the curve, each of slope at most `slope_limit`. -/
theorem heat_keeps_a_slope_limit
    (curve : RealFunction)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (slope_is_bounded : LipschitzWith slope_limit curve) :
    let heated_curve := APPLY_HEAT time curve
    LipschitzWith slope_limit heated_curve := by
  unfold_named_pieces
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  have first_is_integrable := curve_with_a_slope_limit_has_a_finite_average
    curve slope_limit slope_is_bounded (2 * time) input
  have second_is_integrable := curve_with_a_slope_limit_has_a_finite_average
    curve slope_limit slope_is_bounded (2 * time) other_input
  unfold APPLY_HEAT
  rw [Real.dist_eq, Real.dist_eq,
    ← integral_sub first_is_integrable second_is_integrable,
    ← Real.norm_eq_abs]
  have average_bound := norm_integral_le_of_norm_le_const
    (μ := gaussianReal 0 (2 * time))
    (f := fun shift => curve (input + shift) - curve (other_input + shift))
    (C := slope_limit * |input - other_input|)
    (ae_of_all _ fun shift => by
      have gap := slope_is_bounded.dist_le_mul (input + shift)
        (other_input + shift)
      rw [Real.dist_eq, Real.dist_eq] at gap
      simpa [add_sub_add_right_eq_sub] using gap)
  simpa using average_bound

/-- **The bound is reached.** For the cone `slope_limit * |input|`, heat for
time `time` raises the tip at zero by exactly
`slope_limit * sqrt(4 * time / π)`: no smaller constant holds for every curve
of that slope. -/
theorem heat_moves_the_cone_by_exactly_that_much
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time) :
    let cone         := fun input : ℝ => (slope_limit : ℝ) * |input|
    let heated_cone  := APPLY_HEAT time cone
    let movement     := heated_cone 0 - cone 0
    let ceiling      := slope_limit * Real.sqrt (4 * time / PI)
    movement = ceiling := by
  unfold_named_pieces
  unfold APPLY_HEAT
  simp only [zero_add, abs_zero, mul_zero, sub_zero]
  rw [integral_const_mul,
    average_distance_under_the_heat_bell_is_root_four_time_over_pi time
      time_pos]
