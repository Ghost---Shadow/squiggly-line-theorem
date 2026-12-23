/-
Three things the skip page only argued: a branch of slope one can merge two
inputs, the angle after plates with a bypass halves its tangent at every plate
and never reaches zero, and the length grows without limit.

The plain English of the proofs.

* **A branch of slope one merges inputs.** The branch `-input` has slope one.
  The layer is `input + (-input)`, which is zero for every input.
* **The tangent.** The part of the light off the axis never changes and the part
  along it doubles at every plate (`SkipAndNorm.lean`). The angle to the axis
  has the tangent `off / along`, so the tangent halves at every plate. A
  positive number halved any number of times is still positive, so the angle
  never reaches zero.
* **The length.** The light is at least as long as its part along the axis, which
  is `2 ^ plate_count` times the start, and that grows past every bound.
-/
import Mathlib.Geometry.Euclidean.Angle.Unoriented.Basic
import Mathlib.Analysis.SpecificLimits.Basic
import «fundamentals-signals-through-depth».«signals-through-depth».SkipAndNorm
import «fundamentals-skips-and-normalisation».«skips-and-normalisation».Residual

namespace SquigglyLine

open NNReal Filter InnerProductGeometry

variable {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
  {axis : Space}

/-- **A branch of slope one can merge two inputs.** The branch `-input` has
slope limit one, and the residual layer sends every input to zero. -/
theorem a_branch_of_slope_one_can_merge_two_inputs
    {Vectors : Type*} [NormedAddCommGroup Vectors]
    (input other_input : Vectors)
    (the_inputs_differ : input ≠ other_input) :
    let branch : Vectors → Vectors := fun vector => -vector
    let layer := ADD_SKIP branch
    LipschitzWith 1 branch ∧ layer input = layer other_input
      ∧ ¬ Function.Injective layer := by
  intro branch layer
  have merged : layer input = layer other_input := by
    simp [layer, branch, ADD_SKIP]
  refine ⟨?_, merged, fun injective => the_inputs_differ (injective merged)⟩
  refine LipschitzWith.of_dist_le_mul fun first second => ?_
  simp [branch]

/-- The tangent of the angle between a vector and a unit axis is the length off
the axis over the length along it. -/
theorem the_tangent_of_the_angle_to_a_unit_axis_is_the_part_off_over_the_part_along
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space)
    (overlap_is_positive : 0 < inner ℝ axis light) :
    let off_axis_part := light - PASS_THROUGH_PLATE axis light
    Real.tan (angle axis light) = ‖off_axis_part‖ / inner ℝ axis light := by
  intro off_axis_part
  set overlap := inner ℝ axis light with overlap_def
  have light_ne_zero : light ≠ 0 := by
    intro light_is_zero
    rw [overlap_def, light_is_zero, inner_zero_right] at overlap_is_positive
    exact lt_irrefl _ overlap_is_positive
  have light_pos : 0 < ‖light‖ := norm_pos_iff.mpr light_ne_zero
  have pythagoras : ‖off_axis_part‖ ^ 2 = ‖light‖ ^ 2 - overlap ^ 2 := by
    simp only [off_axis_part, PASS_THROUGH_PLATE, ← overlap_def]
    rw [norm_sub_sq_real, real_inner_smul_right, real_inner_comm, ← overlap_def,
      norm_smul, axis_has_length_one, mul_one, Real.norm_eq_abs, sq_abs]
    ring
  have cosine : Real.cos (angle axis light) = overlap / ‖light‖ := by
    rw [cos_angle, axis_has_length_one, one_mul]
  have sine : Real.sin (angle axis light) = ‖off_axis_part‖ / ‖light‖ := by
    rw [Real.sin_eq_sqrt_one_sub_cos_sq (angle_nonneg _ _) (angle_le_pi _ _), cosine,
      show 1 - (overlap / ‖light‖) ^ 2 = (‖off_axis_part‖ / ‖light‖) ^ 2 by
        rw [div_pow, div_pow, pythagoras]
        field_simp,
      Real.sqrt_sq (div_nonneg (norm_nonneg _) light_pos.le)]
  rw [Real.tan_eq_sin_div_cos, sine, cosine]
  field_simp

/-- **The tangent of the angle left halves at every plate and never reaches
zero.** For light with a positive overlap that is not already on the axis. -/
theorem the_angle_after_bypass_plates_halves_its_tangent_and_never_reaches_zero
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space)
    (overlap_is_positive : 0 < inner ℝ axis light)
    (the_light_is_off_the_axis : light - PASS_THROUGH_PLATE axis light ≠ 0)
    (plate_count : ℕ) :
    let light_after := (PASS_THROUGH_SKIP_PLATE axis)^[plate_count] light
    Real.tan (angle axis light_after)
        = Real.tan (angle axis light) / 2 ^ plate_count
      ∧ 0 < angle axis light_after := by
  intro light_after
  have overlap_after :=
    part_along_the_axis_after_many_bypass_plates axis_has_length_one light plate_count
  have rest_after :=
    bypass_plates_get_closer_and_never_arrive axis_has_length_one light plate_count
  change inner ℝ axis light_after = 2 ^ plate_count * inner ℝ axis light at overlap_after
  change light_after - PASS_THROUGH_PLATE axis light_after
    = light - PASS_THROUGH_PLATE axis light at rest_after
  have after_is_positive : 0 < inner ℝ axis light_after := by
    rw [overlap_after]
    positivity
  have tangent_before :=
    the_tangent_of_the_angle_to_a_unit_axis_is_the_part_off_over_the_part_along
      axis_has_length_one light overlap_is_positive
  have tangent_after :=
    the_tangent_of_the_angle_to_a_unit_axis_is_the_part_off_over_the_part_along
      axis_has_length_one light_after after_is_positive
  change Real.tan (angle axis light)
    = ‖light - PASS_THROUGH_PLATE axis light‖ / inner ℝ axis light at tangent_before
  change Real.tan (angle axis light_after)
    = ‖light_after - PASS_THROUGH_PLATE axis light_after‖ / inner ℝ axis light_after
    at tangent_after
  have halved : Real.tan (angle axis light_after)
      = Real.tan (angle axis light) / 2 ^ plate_count := by
    rw [tangent_after, tangent_before, rest_after, overlap_after]
    field_simp
  refine ⟨halved, ?_⟩
  refine lt_of_le_of_ne (angle_nonneg _ _) fun angle_is_zero => ?_
  have tangent_pos : 0 < Real.tan (angle axis light_after) := by
    rw [halved, tangent_before]
    exact div_pos (div_pos (norm_pos_iff.mpr the_light_is_off_the_axis)
      overlap_is_positive) (by positivity)
  rw [← angle_is_zero, Real.tan_zero] at tangent_pos
  exact lt_irrefl _ tangent_pos

/-- **The length after plates with a bypass grows without limit**, unless the
light is crossed with the axis. -/
theorem the_length_after_bypass_plates_grows_without_limit
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space)
    (overlap_is_not_zero : inner ℝ axis light ≠ 0) :
    let length_after := fun plate_count : ℕ =>
      ‖(PASS_THROUGH_SKIP_PLATE axis)^[plate_count] light‖
    Tendsto length_after atTop atTop := by
  intro length_after
  have along_is_shorter : ∀ plate_count : ℕ,
      |inner ℝ axis light| * 2 ^ plate_count ≤ length_after plate_count := by
    intro plate_count
    have overlap_after :=
      part_along_the_axis_after_many_bypass_plates axis_has_length_one light plate_count
    have cauchy_schwarz := abs_real_inner_le_norm axis
      ((PASS_THROUGH_SKIP_PLATE axis)^[plate_count] light)
    change inner ℝ axis ((PASS_THROUGH_SKIP_PLATE axis)^[plate_count] light)
      = 2 ^ plate_count * inner ℝ axis light at overlap_after
    rw [overlap_after, axis_has_length_one, one_mul, abs_mul,
      abs_of_pos (pow_pos two_pos plate_count), mul_comm] at cauchy_schwarz
    exact cauchy_schwarz
  refine tendsto_atTop_mono along_is_shorter ?_
  exact (tendsto_pow_atTop_atTop_of_one_lt one_lt_two).const_mul_atTop
    (abs_pos.mpr overlap_is_not_zero)

end SquigglyLine
