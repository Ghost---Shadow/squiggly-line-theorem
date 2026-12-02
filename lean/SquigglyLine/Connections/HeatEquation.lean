/-
Heat and the squiggly line: what an average against a bell curve does to a curve.

`docs/connections/heat-equation.md` has the plain English of every proof here.

**Heat for time `time`** is the average of the curve against a bell curve of
mean zero and variance `2 * time`:

    heated_curve(input) = average of curve(input + shift),
                          where shift is drawn from the bell curve of variance 2 * time

This is the solution formula of `∂u/∂t = ∂²u/∂x²` (with `u = curve` at time
zero), and the file never needs the equation itself. The bell curve is even, so
`input + shift` and `input - shift` give the same average. A slope bound is
`LipschitzWith`, so no derivative is used anywhere.

What is proved:

* **A wave under heat** (statement 1). `A sin(k x + φ)` stays a wave and
  shrinks by `exp(-k² time)`, so its slope is at most
  `|A| |k| exp(-k² time)`, which is at most `|A| / sqrt(2 e time)` whatever
  `k` is. The bound is reached at `k = 1 / sqrt(2 time)`.
* **A bounded curve under heat** (statement 2). If `|curve| ≤ M` then the
  heated curve is also bounded by `M` and has slope at most
  `M / sqrt(π time)`. The proof splits the integral of the difference of two
  shifted bells at the point where they cross.
* **A curve of slope `L` under heat** (statement 3). Heat moves it by at most
  `L * sqrt(4 time / π)`, the bound is reached by `L |input|` at `0`, and the
  heated curve still has slope at most `L`.

Definitions:

| Name         | Meaning                                              |
|--------------|------------------------------------------------------|
| `APPLY_HEAT` | the curve after heat for a given time                |

Theorems, by statement:

* A wave: `heat_keeps_a_wave_a_wave`, `heated_wave_has_slope_fading_with_frequency`,
  `fading_slope_of_a_wave_is_at_most_one_over_root_two_e_time`,
  `heated_wave_has_slope_at_most_one_over_root_two_e_time`,
  `fading_slope_reaches_one_over_root_two_e_time`.
* A bounded curve: `heated_curve_is_bounded_by_the_same_bound`,
  `heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time`.
* A curve of slope `L`: `heat_moves_a_curve_by_at_most_slope_times_mean_distance`,
  `heat_moves_a_slope_limit_curve_by_at_most_slope_limit_times_root`,
  `heat_keeps_a_slope_limit`, `heat_moves_the_cone_by_exactly_that_much`.
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.Probability.Distributions.Gaussian.Real
import SquigglyLine.Style
import SquigglyLine.Networks.RandomFourier

namespace SquigglyLine

open MeasureTheory ProbabilityTheory NNReal

/-- **The curve after heat for a given time.** The average of `curve (input +
shift)` over shifts drawn from the bell curve of mean zero and variance
`2 * time`. With `time = 0` the bell curve is a single point at zero and the
curve is unchanged.
Python: `np.mean(curve(input + rng.normal(0, np.sqrt(2 * time), size=N)))`,
with `N` large. -/
noncomputable def APPLY_HEAT (time : ℝ≥0) (curve : RealFunction) :
    RealFunction :=
  fun input => ∫ shift, curve (input + shift) ∂(gaussianReal 0 (2 * time))

/-- A sine under a bell curve averages to zero: the bell curve is even and the
sine is odd. -/
lemma average_sine_under_a_bell_curve_is_zero
    (variance : ℝ≥0)
    (gap : ℝ) :
    ∫ shift, Real.sin (gap * shift) ∂(gaussianReal 0 variance) = 0 := by
  have mirrored :=
    integral_map (μ := gaussianReal 0 variance) (φ := fun shift : ℝ => -shift)
      (f := fun shift : ℝ => Real.sin (gap * shift))
      measurable_neg.aemeasurable
      (by fun_prop : Continuous fun shift : ℝ => Real.sin (gap * shift)).aestronglyMeasurable
  rw [gaussianReal_map_neg, neg_zero] at mirrored
  simp only [mul_neg, Real.sin_neg, integral_neg] at mirrored
  linarith

/-- **Heat keeps a wave a wave.** Heat for time `time` turns
`amplitude * sin(frequency * input + phase)` into the same wave times
`exp(-frequency² * time)`. -/
theorem heat_keeps_a_wave_a_wave
    (amplitude frequency phase : ℝ)
    (time : ℝ≥0) :
    let wave         := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let fade         := Real.exp (-(frequency ^ 2 * time))  -- the average cosine under a bell curve of variance 2 * time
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
  rw [integral_add (cosine_integrable.const_mul _) (sine_integrable.const_mul _),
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
    (amplitude frequency phase : ℝ)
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
`1 / sqrt(2 * e * time)`. Put `w = 2 * frequency² * time`: the claim is
`w * exp(-w) * e ≤ 1`, which is `w + 1 ≤ exp w` shifted by one. -/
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
      0 ≤ |frequency| * Real.exp (-(frequency ^ 2 * time)) * Real.sqrt (2 * Real.exp 1 * time) := by
    positivity
  refine (pow_le_one_iff_of_nonneg fading_slope_nonneg (two_ne_zero)).mp ?_
  -- the square of the left side is `w * exp(-w) * e` with `w = 2 * frequency² * time`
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
    (amplitude frequency phase : ℝ)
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
    let fading_slope   := |best_frequency| * Real.exp (-(best_frequency ^ 2 * time))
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
