/-
What being closer costs, as two bounds on the slope.

Ask a curve to pass within `target_distance` of a data point.

Necessary. The slope sandwich says that the vertical error is at most
`√(1 + slope_limit²)` times the nearest distance, so at most that factor times
`target_distance`. Divide by the target, square and take one away: the slope
limit is at least `√((vertical_error / target_distance)² − 1)`. When the error
is under the target the root is of a negative number, which is read as zero,
and the statement says nothing, as it should.

Enough, for the sine. A sine of frequency `π / target_distance` passes every
height of its band within half a wave, and half a wave is `target_distance`.
Its slope is at most `|amplitude| × π / target_distance`, for every phase.

Both numbers are of the size of one over the target distance.

Theorems:

* `coming_within_a_target_distance_needs_a_slope_of_at_least_the_root_of_the_squared_error_ratio_minus_one`
* `a_sine_of_frequency_pi_over_the_target_distance_comes_within_it_at_a_slope_of_amplitude_times_pi_over_it`
-/
import «the-squiggly-line-theorem».«the-sine».SineCloser

namespace SquigglyLine

open Real

/-- **To pass near, a curve has to be steep.** A model with a slope limit whose
nearest distance to a data point is at most `target_distance` has a slope limit
of at least `√((vertical_error / target_distance)² − 1)`. -/
theorem coming_within_a_target_distance_needs_a_slope_of_at_least_the_root_of_the_squared_error_ratio_minus_one
    {Inputs : Type*} [SeminormedAddCommGroup Inputs] {model : Model Inputs}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (data_point : DataPoint Inputs)
    {target_distance : ℝ}
    (target_pos : 0 < target_distance)
    (nearest_is_within_target :
      GET_NEAREST_DISTANCE model data_point ≤ target_distance) :
    let vertical_error := GET_VERTICAL_ERROR model data_point
    let error_in_targets := vertical_error / target_distance  -- how many targets tall the miss is
    √(error_in_targets ^ 2 - 1) ≤ (slope_limit : ℝ) := by
  intro vertical_error error_in_targets
  have sandwich :=
    vertical_error_is_at_most_stretch_times_nearest_distance slope_is_bounded data_point
  have error_is_at_most_stretch_times_target :
      vertical_error ≤ √(1 + (slope_limit : ℝ) ^ 2) * target_distance :=
    sandwich.trans (mul_le_mul_of_nonneg_left nearest_is_within_target (sqrt_nonneg _))
  have ratio_is_at_most_stretch :
      error_in_targets ≤ √(1 + (slope_limit : ℝ) ^ 2) :=
    (div_le_iff₀ target_pos).mpr error_is_at_most_stretch_times_target
  have ratio_is_not_negative : 0 ≤ error_in_targets :=
    div_nonneg (abs_nonneg _) target_pos.le
  have squared : error_in_targets ^ 2 ≤ 1 + (slope_limit : ℝ) ^ 2 := by
    have both := pow_le_pow_left₀ ratio_is_not_negative ratio_is_at_most_stretch 2
    rwa [sq_sqrt (by positivity)] at both
  calc √(error_in_targets ^ 2 - 1)
      ≤ √((slope_limit : ℝ) ^ 2) := sqrt_le_sqrt (by linarith)
    _ = (slope_limit : ℝ) := sqrt_sq slope_limit.coe_nonneg

/-- **For the sine, a slope of `|amplitude| × π / target_distance` is enough.**
At the frequency `π / target_distance` every draw of the random-phase sine
passes within the target distance of every data point whose label is in its
band. -/
theorem a_sine_of_frequency_pi_over_the_target_distance_comes_within_it_at_a_slope_of_amplitude_times_pi_over_it
    (amplitude : ℝ)
    {target_distance : ℝ}
    (target_pos : 0 < target_distance)
    (phase : SinePhase amplitude (π / target_distance))
    (data_point : DataPoint ℝ)
    (label_in_band : IS_IN_SINE_BAND amplitude (GET_LABEL data_point)) :
    let frequency := π / target_distance  -- half a wave is then the target distance
    let sine := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase
    let nearest_distance := GET_NEAREST_DISTANCE sine data_point
    let slope_limit : SlopeLimit := ‖amplitude‖₊ * ‖frequency‖₊
    nearest_distance ≤ target_distance ∧ LipschitzWith slope_limit sine := by
  intro frequency sine nearest_distance slope_limit
  have frequency_pos : 0 < frequency := div_pos pi_pos target_pos
  constructor
  · have half_wave_is_the_target : π / frequency = target_distance :=
      div_div_cancel₀ pi_ne_zero
    exact (nearest_distance_of_sine_is_between_two_bounds amplitude frequency_pos phase
      data_point label_in_band).2.trans_eq half_wave_is_the_target
  · obtain ⟨real_phase, rfl⟩ := QuotientAddGroup.mk_surjective phase
    have sine_is_usual :
        sine = fun input => amplitude * sin (frequency * input + real_phase) :=
      random_phase_sine_is_the_usual_sine amplitude frequency real_phase
    rw [sine_is_usual]
    exact sine_slope_is_at_most_amplitude_times_frequency amplitude frequency real_phase

end SquigglyLine
