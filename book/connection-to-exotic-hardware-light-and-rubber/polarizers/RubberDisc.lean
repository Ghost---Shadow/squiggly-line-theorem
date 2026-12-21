/-
A squeezed rubber disc: a wave plate whose setting is a squeeze.

`book/connection-to-exotic-hardware-light-and-rubber/rubber-disc-plate/README.md` has the plain English of every proof
here. A relaxed disc of clear rubber does nothing to light. Squeezed, it
delays the light that vibrates across the squeeze against the light that
vibrates along it (**recollected** physics: photoelasticity). So a squeezed disc
is a wave plate: its axis is the direction of the squeeze, and its delay grows
with the force.

* `relaxed_disc_changes_nothing`: with no delay, the light is unchanged.
* `disc_keeps_all_the_light`: a disc blocks nothing; the brightness that
  leaves is the brightness that came in. A polarizer plate cannot do that.
* `disc_on_horizontal_light`: horizontal light through a disc at angle
  `axis_angle` with delay `delay` has an up part of
  `sin(2 * axis_angle) / 2 * (1 - exp(delay * i))`.
* `disc_between_crossed_polarizers`: so between crossed polarizers the disc
  passes `sin(2 * axis_angle) ^ 2 * sin(delay / 2) ^ 2` of the light.
* `half_wave_disc_is_twice_a_polarizer_plate`: a disc squeezed to a delay
  of half a wave, at any angle, passes twice the amplitude of the polarizer
  plate of the chapter “Layers as polarizers” at the same angle, with the same sign. That is four
  times the light.
* `squeezing_one_more_wave_changes_nothing`: the fringes wrap; a delay of
  one more full wave gives the same light.
* `squeeze_across_is_a_negative_squeeze`: turning the squeeze by a quarter
  turn is the same as a negative delay, up to a phase that is the same
  everywhere.

| Name                      | Meaning                                              |
|---------------------------|------------------------------------------------------|
| `PASS_THROUGH_WAVE_PLATE` | a wave plate with an axis and a delay, at one point   |

How to read the notation: as in `../polarizer-classifier/TrainedPlate.lean`. `Complex.I` is `i`,
`Complex.exp (delay * Complex.I)` shifts a wave by `delay` and keeps its
size, and `Complex.normSq z` is the brightness `|z| ^ 2`.
-/
import «connection-to-exotic-hardware-light-and-rubber».«polarizer-classifier».TrainedPlate

namespace SquigglyLine

open Real

/-- A wave plate at one point: the part of the light along `axis_angle` goes
through as it is, and the part across it comes out `delay` later.

    def PASS_THROUGH_WAVE_PLATE(axis_angle, delay, light):
        along_axis = light[0] * cos(axis_angle) + light[1] * sin(axis_angle)
        across_axis = -light[0] * sin(axis_angle) + light[1] * cos(axis_angle)
        delayed_across = across_axis * exp(delay * 1j)
        return (along_axis * cos(axis_angle) - delayed_across * sin(axis_angle),
                along_axis * sin(axis_angle) + delayed_across * cos(axis_angle))
-/
noncomputable def PASS_THROUGH_WAVE_PLATE
    (axis_angle : ℝ)
    (delay : ℝ)
    (light : ComplexLight) : ComplexLight :=
  let along_axis : ℂ :=
    light.1 * (cos axis_angle : ℝ) + light.2 * (sin axis_angle : ℝ)
  let across_axis : ℂ :=
    -light.1 * (sin axis_angle : ℝ) + light.2 * (cos axis_angle : ℝ)
  let delayed_across : ℂ := across_axis * Complex.exp (delay * Complex.I)   -- the slow part, late by `delay`
  (along_axis * (cos axis_angle : ℝ) - delayed_across * (sin axis_angle : ℝ),
   along_axis * (sin axis_angle : ℝ) + delayed_across * (cos axis_angle : ℝ))

/-! ## A disc blocks nothing -/

/-- **A relaxed disc changes nothing.** With no delay the light leaves as it
came. -/
theorem relaxed_disc_changes_nothing
    (axis_angle : ℝ)
    (light : ComplexLight) :
    PASS_THROUGH_WAVE_PLATE axis_angle 0 light = light := by
  have circle : ((cos axis_angle : ℝ) : ℂ) ^ 2 + ((sin axis_angle : ℝ) : ℂ) ^ 2 = 1 := by
    exact_mod_cast cos_sq_add_sin_sq axis_angle
  simp only [PASS_THROUGH_WAVE_PLATE, Complex.ofReal_zero, zero_mul, Complex.exp_zero, mul_one,
    Prod.ext_iff]
  constructor
  · linear_combination light.1 * circle
  · linear_combination light.2 * circle

/-- Turning light by an angle keeps its brightness: the two parts, written
along and across a turned axis, have the same total brightness. -/
theorem turning_keeps_the_brightness
    (first_part : ℂ)
    (second_part : ℂ)
    (angle : ℝ) :
    Complex.normSq (first_part * (cos angle : ℝ) + second_part * (sin angle : ℝ))
        + Complex.normSq (-first_part * (sin angle : ℝ) + second_part * (cos angle : ℝ))
      = Complex.normSq first_part + Complex.normSq second_part := by
  have circle := sin_sq_add_cos_sq angle
  simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.mul_re,
    Complex.mul_im, Complex.neg_re, Complex.neg_im, Complex.ofReal_re, Complex.ofReal_im]
  linear_combination
    (first_part.re ^ 2 + first_part.im ^ 2 + second_part.re ^ 2 + second_part.im ^ 2) * circle

/-- Turning back keeps the brightness too. -/
theorem turning_back_keeps_the_brightness
    (along_part : ℂ)
    (across_part : ℂ)
    (angle : ℝ) :
    Complex.normSq (along_part * (cos angle : ℝ) - across_part * (sin angle : ℝ))
        + Complex.normSq (along_part * (sin angle : ℝ) + across_part * (cos angle : ℝ))
      = Complex.normSq along_part + Complex.normSq across_part := by
  have circle := sin_sq_add_cos_sq angle
  simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.sub_re,
    Complex.sub_im, Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im]
  linear_combination
    (along_part.re ^ 2 + along_part.im ^ 2 + across_part.re ^ 2 + across_part.im ^ 2) * circle

/-- **A disc keeps all the light.** The brightness that leaves a disc is the
brightness that came in, whatever its axis and its delay. -/
theorem disc_keeps_all_the_light
    (axis_angle : ℝ)
    (delay : ℝ)
    (light : ComplexLight) :
    let outgoing_light := PASS_THROUGH_WAVE_PLATE axis_angle delay light
    Complex.normSq outgoing_light.1 + Complex.normSq outgoing_light.2
      = Complex.normSq light.1 + Complex.normSq light.2 := by
  unfold_named_pieces
  -- A delay shifts a wave and keeps its size.
  have delay_keeps_size : Complex.normSq (Complex.exp (delay * Complex.I)) = 1 := by
    rw [Complex.normSq_eq_norm_sq, Complex.norm_exp_ofReal_mul_I, one_pow]
  simp only [PASS_THROUGH_WAVE_PLATE]
  rw [turning_back_keeps_the_brightness, Complex.normSq_mul, delay_keeps_size, mul_one]
  exact turning_keeps_the_brightness light.1 light.2 axis_angle

/-! ## A disc between crossed polarizers -/

/-- **A disc on horizontal light.** The up part of the light that leaves is
`sin(2θ) / 2` times `1 - exp(delay * i)`. -/
theorem disc_on_horizontal_light
    (axis_angle : ℝ)
    (delay : ℝ) :
    let outgoing_light := PASS_THROUGH_WAVE_PLATE axis_angle delay ((1, 0) : ComplexLight)
    let up_part : ℂ :=
      ((sin (2 * axis_angle) / 2 : ℝ) : ℂ) * (1 - Complex.exp (delay * Complex.I))
    outgoing_light.2 = up_part := by
  unfold_named_pieces
  simp only [PASS_THROUGH_WAVE_PLATE]
  rw [sin_two_mul]
  push_cast
  ring

/-- **A disc between crossed polarizers.** Horizontal light of brightness one,
a disc, then a vertical polarizer: what is left has brightness
`sin(2θ) ^ 2 * sin(delay / 2) ^ 2`. It is dark when the squeeze is along
either polarizer, and brightest on the diagonal at half a wave. -/
theorem disc_between_crossed_polarizers
    (axis_angle : ℝ)
    (delay : ℝ) :
    let passed_light := (PASS_THROUGH_WAVE_PLATE axis_angle delay ((1, 0) : ComplexLight)).2
    Complex.normSq passed_light = sin (2 * axis_angle) ^ 2 * sin (delay / 2) ^ 2 := by
  unfold_named_pieces
  rw [disc_on_horizontal_light, Complex.normSq_mul, Complex.normSq_ofReal, Complex.exp_mul_I,
    ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  simp only [Complex.normSq_apply, Complex.sub_re, Complex.sub_im, Complex.add_re,
    Complex.add_im, Complex.one_re, Complex.one_im, Complex.mul_re, Complex.mul_im,
    Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]
  -- Write the delay as twice its half.
  have cos_full : cos delay = 2 * cos (delay / 2) ^ 2 - 1 := by
    rw [← cos_two_mul]
    ring_nf
  have sin_full : sin delay = 2 * sin (delay / 2) * cos (delay / 2) := by
    rw [← sin_two_mul]
    ring_nf
  rw [cos_full, sin_full]
  linear_combination
    (sin (2 * axis_angle) ^ 2 * (cos (delay / 2) ^ 2 - 1)) * sin_sq_add_cos_sq (delay / 2)

/-- **A half-wave disc is twice a polarizer plate.** Squeezed to a delay of
half a wave, a disc at any angle passes, between crossed polarizers, twice
the amplitude of the polarizer plate of the chapter “Layers as polarizers” at the same angle
(`plate_between_crossed_polarizers`), with the same sign. So an array of
half-wave discs can stand in for a trained polarizer plate, with four times
the light. -/
theorem half_wave_disc_is_twice_a_polarizer_plate
    (axis_angle : ℝ) :
    let disc_up_part := (PASS_THROUGH_WAVE_PLATE axis_angle π ((1, 0) : ComplexLight)).2
    let plate_up_part := (PASS_THROUGH_POLARIZER axis_angle (MAKE_LIGHT 1 0)).2
    disc_up_part = 2 * (plate_up_part : ℂ) := by
  unfold_named_pieces
  simp only [PASS_THROUGH_WAVE_PLATE, PASS_THROUGH_POLARIZER, MAKE_LIGHT, Complex.exp_pi_mul_I,
    cos_zero, sin_zero]
  push_cast
  ring

/-! ## The fringes -/

/-- **Squeezing one more wave changes nothing.** A delay of one more full wave
gives the same light: the fringes wrap. -/
theorem squeezing_one_more_wave_changes_nothing
    (axis_angle : ℝ)
    (delay : ℝ)
    (light : ComplexLight) :
    PASS_THROUGH_WAVE_PLATE axis_angle (delay + 2 * π) light
      = PASS_THROUGH_WAVE_PLATE axis_angle delay light := by
  have wrap : Complex.exp (((delay + 2 * π : ℝ) : ℂ) * Complex.I)
      = Complex.exp ((delay : ℂ) * Complex.I) := by
    push_cast
    rw [add_mul, Complex.exp_add, Complex.exp_two_pi_mul_I, mul_one]
  simp only [PASS_THROUGH_WAVE_PLATE, wrap]

/-- **A squeeze across is a negative squeeze.** Turning the squeeze by a
quarter turn gives the light of the same squeeze with the delay negated, times
one phase `exp(delay * i)` that is the same at every point. -/
theorem squeeze_across_is_a_negative_squeeze
    (axis_angle : ℝ)
    (delay : ℝ)
    (light : ComplexLight) :
    let turned_light := PASS_THROUGH_WAVE_PLATE (axis_angle + π / 2) delay light
    let negated_light := PASS_THROUGH_WAVE_PLATE axis_angle (-delay) light
    let common_phase : ℂ := Complex.exp (delay * Complex.I)
    turned_light = (common_phase * negated_light.1, common_phase * negated_light.2) := by
  unfold_named_pieces
  have phases_cancel :
      Complex.exp ((delay : ℂ) * Complex.I) * Complex.exp (-(delay : ℂ) * Complex.I) = 1 := by
    rw [← Complex.exp_add, ← add_mul, add_neg_cancel, zero_mul, Complex.exp_zero]
  simp only [PASS_THROUGH_WAVE_PLATE, cos_add_pi_div_two, sin_add_pi_div_two, Prod.ext_iff,
    Complex.ofReal_neg]
  constructor
  · linear_combination
      ((-light.1 * (sin axis_angle : ℂ) + light.2 * (cos axis_angle : ℂ))
        * (sin axis_angle : ℂ)) * phases_cancel
  · linear_combination
      (-(-light.1 * (sin axis_angle : ℂ) + light.2 * (cos axis_angle : ℂ))
        * (cos axis_angle : ℂ)) * phases_cancel

end SquigglyLine
