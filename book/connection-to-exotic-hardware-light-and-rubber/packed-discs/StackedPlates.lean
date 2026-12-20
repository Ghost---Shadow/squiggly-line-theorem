/-
Why one plate cannot steer light and two plates with a gap can.

Measured (`book/connection-to-exotic-hardware-light-and-rubber/packed-discs/packed_discs_turns_and_stacks.ipynb`): one
wall-pressed plate of discs reads the digits at 0.54, two plates with a gap
between them at 0.81, three at 0.89. This file is the mechanism, in the
smallest setting where it shows.

A plate acts on each pixel by itself: it multiplies the light of the pixel by
one number (`mask`). Only the gap moves light sideways. So with one plate the
order is *mask, then gap*: the mask has acted before the light has moved, and
the light of one lit pixel lands on the screen in a pattern the mask cannot
change. With two plates the order is *mask, gap, mask, gap*: the second mask
acts on light that has already spread, and the second gap turns its phases
into a choice of where the light lands. In the standard words this is a
Mach-Zehnder interferometer (**recollected**), and stacks of masks with gaps are
how multi-plane light converters work (**recollected**).

The two-pixel gap here (`MIX_TWO_PIXELS`) is a toy: each pixel's light goes
half to each pixel, with a sign. The real gap spreads light by diffraction.
The first theorem is not a toy: it holds for any gap.

* `one_disc_only_dims_its_pixel`: between the polarizers a disc passes at
  most the light that came in.
* `one_plate_cannot_steer_the_light_of_one_pixel`: for any gap and any mask,
  the light of one lit pixel reaches two screen points in the same proportion
  whatever the mask is.
* `one_mask_then_a_gap_splits_one_pixel_evenly`: in the two-pixel toy, one
  mask and one gap send half the light each way, whatever the mask.
* `two_masks_with_a_gap_between_steer_one_pixel`: mask, gap, mask, gap sends
  `(1 + cos(difference)) / 2` one way and `(1 - cos(difference)) / 2` the
  other, where `difference` is the difference of the second mask's two
  phases. At 0 all the light goes one way, at half a turn all goes the other.

What this does not say: one plate is not powerless on a digit, because a digit
lights many pixels and their light interferes after the gap. The theorems say
what one plate cannot do with the light of a single pixel, not what accuracy
it reaches.

| Name               | Meaning                                                  |
|--------------------|----------------------------------------------------------|
| `GET_SCREEN_LIGHT` | the light at a screen point after one mask and one gap   |
| `MASK_TWO_PIXELS`  | a plate on two pixels: one phase for each                |
| `MIX_TWO_PIXELS`   | a toy gap on two pixels: sum and difference, each halved in brightness |
-/
import «connection-to-exotic-hardware-light-and-rubber».«packed-discs».PackedDiscs

namespace SquigglyLine

open Real

/-! ## One plate, any gap -/

/-- **A disc only dims its pixel.** Between the polarizers a disc passes at
most the light that came in. It cannot add light to its pixel. This is a
passive disc, one that only delays light: a disc pressed until it glows red
hot gives off light of its own, and that is outside the model. -/
theorem one_disc_only_dims_its_pixel
    (axis_angle : ℝ)
    (delay : ℝ) :
    Complex.normSq (PASS_THROUGH_WAVE_PLATE axis_angle delay ((1, 0) : ComplexLight)).2 ≤ 1 := by
  rw [disc_between_crossed_polarizers]
  have axis_part := sin_sq_le_one (2 * axis_angle)
  have delay_part := sin_sq_le_one (delay / 2)
  nlinarith [mul_nonneg (sub_nonneg.mpr axis_part) (sq_nonneg (sin (delay / 2)))]

/-- The light at a screen point after one mask and one gap.

    def GET_SCREEN_LIGHT(gap, mask, light, screen_point):
        return sum(gap[screen_point][pixel] * mask[pixel] * light[pixel] for pixel in pixels)
-/
noncomputable def GET_SCREEN_LIGHT {Pixel Screen : Type*} [Fintype Pixel]
    (gap : Screen → Pixel → ℂ)
    (mask : Pixel → ℂ)
    (light : Pixel → ℂ)
    (screen_point : Screen) : ℂ :=
  ∑ pixel, gap screen_point pixel * (mask pixel * light pixel)

/-- **One plate cannot steer the light of one pixel.** Light only one pixel.
Whatever the mask, the light at two screen points stays in the proportion the
gap alone fixes: the mask can dim the pattern and shift its phase, and cannot
move it. -/
theorem one_plate_cannot_steer_the_light_of_one_pixel
    {Pixel Screen : Type*} [Fintype Pixel] [DecidableEq Pixel]
    (gap : Screen → Pixel → ℂ)
    (mask : Pixel → ℂ)
    (lit_pixel : Pixel)
    (amplitude : ℂ)
    (here there : Screen) :
    let light := fun pixel => if pixel = lit_pixel then amplitude else 0
    GET_SCREEN_LIGHT gap mask light here * gap there lit_pixel
      = GET_SCREEN_LIGHT gap mask light there * gap here lit_pixel := by
  intro light
  simp only [GET_SCREEN_LIGHT, light, mul_ite, mul_zero, Finset.sum_ite_eq', Finset.mem_univ,
    ite_true]
  ring

/-! ## Two pixels: mask, gap, mask, gap -/

/-- A plate on two pixels: one phase for each.

    def MASK_TWO_PIXELS(first_phase, second_phase, light):
        return (exp(1j * first_phase) * light[0], exp(1j * second_phase) * light[1])
-/
noncomputable def MASK_TWO_PIXELS
    (first_phase second_phase : ℝ)
    (light : ℂ × ℂ) : ℂ × ℂ :=
  (Complex.exp (first_phase * Complex.I) * light.1,
   Complex.exp (second_phase * Complex.I) * light.2)

/-- A toy gap on two pixels: the sum and the difference, scaled to keep the
total brightness.

    def MIX_TWO_PIXELS(light):
        return (sqrt(1/2) * (light[0] + light[1]), sqrt(1/2) * (light[0] - light[1]))
-/
noncomputable def MIX_TWO_PIXELS (light : ℂ × ℂ) : ℂ × ℂ :=
  (((Real.sqrt (1 / 2) : ℝ) : ℂ) * (light.1 + light.2),
   ((Real.sqrt (1 / 2) : ℝ) : ℂ) * (light.1 - light.2))

/-- A phase has brightness one. -/
theorem phase_has_brightness_one (phase : ℝ) :
    Complex.normSq (Complex.exp (phase * Complex.I)) = 1 := by
  rw [Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin]
  simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.mul_re,
    Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]
  linear_combination sin_sq_add_cos_sq phase

/-- Two phases added have brightness `2 + 2 cos(difference)`. -/
theorem sum_of_two_phases_has_brightness
    (first_phase second_phase : ℝ) :
    Complex.normSq
        (Complex.exp (first_phase * Complex.I) + Complex.exp (second_phase * Complex.I))
      = 2 + 2 * cos (first_phase - second_phase) := by
  rw [Complex.exp_mul_I, Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin,
    ← Complex.ofReal_cos, ← Complex.ofReal_sin, cos_sub]
  simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.mul_re,
    Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]
  linear_combination sin_sq_add_cos_sq first_phase + sin_sq_add_cos_sq second_phase

/-- Two phases subtracted have brightness `2 - 2 cos(difference)`. -/
theorem difference_of_two_phases_has_brightness
    (first_phase second_phase : ℝ) :
    Complex.normSq
        (Complex.exp (first_phase * Complex.I) - Complex.exp (second_phase * Complex.I))
      = 2 - 2 * cos (first_phase - second_phase) := by
  rw [Complex.exp_mul_I, Complex.exp_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin,
    ← Complex.ofReal_cos, ← Complex.ofReal_sin, cos_sub]
  simp only [Complex.normSq_apply, Complex.sub_re, Complex.sub_im, Complex.add_re,
    Complex.add_im, Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
    Complex.I_re, Complex.I_im]
  linear_combination sin_sq_add_cos_sq first_phase + sin_sq_add_cos_sq second_phase

/-- **One mask, then a gap, splits one pixel evenly.** Light the first pixel
only. After one mask and one gap, each pixel has half the light, whatever the
two phases of the mask are. -/
theorem one_mask_then_a_gap_splits_one_pixel_evenly
    (first_phase second_phase : ℝ) :
    Complex.normSq (MIX_TWO_PIXELS (MASK_TWO_PIXELS first_phase second_phase (1, 0))).1 = 1 / 2
    ∧ Complex.normSq
        (MIX_TWO_PIXELS (MASK_TWO_PIXELS first_phase second_phase (1, 0))).2 = 1 / 2 := by
  have half : Real.sqrt (1 / 2) * Real.sqrt (1 / 2) = 1 / 2 :=
    Real.mul_self_sqrt (by norm_num)
  simp only [MIX_TWO_PIXELS, MASK_TWO_PIXELS, mul_one, mul_zero, add_zero, sub_zero,
    Complex.normSq_mul, Complex.normSq_ofReal, phase_has_brightness_one, half]
  exact ⟨trivial, trivial⟩

/-- **Two masks with a gap between them steer one pixel.** Light the first
pixel only. After mask, gap, mask, gap, the first pixel has
`(1 + cos(difference)) / 2` of the light and the second has the rest, where
`difference` is the difference of the two phases of the second mask. The
second mask chooses where the light goes. -/
theorem two_masks_with_a_gap_between_steer_one_pixel
    (first_mask_first_phase first_mask_second_phase : ℝ)
    (second_mask_first_phase second_mask_second_phase : ℝ) :
    let screen_light :=
      MIX_TWO_PIXELS (MASK_TWO_PIXELS second_mask_first_phase second_mask_second_phase
        (MIX_TWO_PIXELS (MASK_TWO_PIXELS first_mask_first_phase first_mask_second_phase (1, 0))))
    let difference := second_mask_first_phase - second_mask_second_phase
    Complex.normSq screen_light.1 = (1 + cos difference) / 2
    ∧ Complex.normSq screen_light.2 = (1 - cos difference) / 2 := by
  intro screen_light difference
  have half : Real.sqrt (1 / 2) * Real.sqrt (1 / 2) = 1 / 2 :=
    Real.mul_self_sqrt (by norm_num)
  have first_pixel : screen_light.1
      = (((Real.sqrt (1 / 2) : ℝ) : ℂ) * ((Real.sqrt (1 / 2) : ℝ) : ℂ))
        * Complex.exp (first_mask_first_phase * Complex.I)
        * (Complex.exp (second_mask_first_phase * Complex.I)
          + Complex.exp (second_mask_second_phase * Complex.I)) := by
    simp only [screen_light, MIX_TWO_PIXELS, MASK_TWO_PIXELS, mul_one, mul_zero, add_zero,
      sub_zero]
    ring
  have second_pixel : screen_light.2
      = (((Real.sqrt (1 / 2) : ℝ) : ℂ) * ((Real.sqrt (1 / 2) : ℝ) : ℂ))
        * Complex.exp (first_mask_first_phase * Complex.I)
        * (Complex.exp (second_mask_first_phase * Complex.I)
          - Complex.exp (second_mask_second_phase * Complex.I)) := by
    simp only [screen_light, MIX_TWO_PIXELS, MASK_TWO_PIXELS, mul_one, mul_zero, add_zero,
      sub_zero]
    ring
  constructor
  · rw [first_pixel, Complex.normSq_mul, Complex.normSq_mul, Complex.normSq_mul,
      Complex.normSq_ofReal, phase_has_brightness_one, sum_of_two_phases_has_brightness, half]
    ring
  · rw [second_pixel, Complex.normSq_mul, Complex.normSq_mul, Complex.normSq_mul,
      Complex.normSq_ofReal, phase_has_brightness_one,
      difference_of_two_phases_has_brightness, half]
    ring

end SquigglyLine
