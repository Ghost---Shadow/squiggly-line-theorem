/-
The sandwich after heat, and noise on the input as heat.

`docs/connections/heat-equation.md` has the plain English of every proof here
(statements 4 and 5 of the page). The heat itself, `APPLY_HEAT`, and the
three facts about it that are used (slope after heat, distance moved, bound
kept) come from `SquigglyLine.Connections.HeatEquation`.

**The sandwich as a function of time** (statements 4a and 4b). Let the curve
have slope at most `slope_limit` and be bounded by `bound`. After heat for
`time` the model has

    slope  at most  GET_SLOPE_AFTER_HEAT  = min(slope_limit, bound / sqrt(π time))
    error  at most  GET_ERROR_AFTER_HEAT  = min(slope_limit * sqrt(4 time / π), 2 bound)

at a data point of the curve, and the library's sandwich puts the distance
between `error / sqrt(1 + slope²)` and `error`. The product of the two bounds
is never more than `2 bound slope_limit / π`, and it equals that exactly while
`time` is between `bound² / (π slope_limit²)` and `π bound² / slope_limit²`.

**The best time** (statements 4c to 4e). The measure is the worst vertical
error when the input may be wrong by up to `tolerance`: the error of the
model at the data point plus `tolerance` times its slope.

* One wave is all or nothing (4c). The bound is
  `|A| (1 - fade) + tolerance |A k| fade` with `fade = exp(-k² time)`. It
  rises for ever if `tolerance |k| < 1`, falls for ever if `tolerance |k| > 1`
  and is constant if `tolerance |k| = 1`. No time in between is best.
* A sum of waves has a best time in the middle (4d): the bound of the sum is
  the sum of the bounds, and where it falls at time `0` and rises at some later
  time, it has a smallest value strictly between.
* For the class of all curves bounded by `bound` of slope at most
  `slope_limit` there is no best time in between (4e). The bound is never
  below the better of the two ends, `tolerance * slope_limit` (do nothing) and
  `2 * bound` (flatten).

**Noise on the input is heat** (statement 5). Noise of spread `noise_spread`
is heat for time `noise_spread² / 2`. The squared error under the noise is the
squared error of the heated curve plus the variance of the noisy output, and
for a curve of slope at most `slope_limit` that variance is at most
`slope_limit² * noise_spread²`. Under any convex loss the noisy loss is at
least the loss of the heated curve.

Definitions:

| Name                    | Meaning                                              |
|-------------------------|------------------------------------------------------|
| `GET_SLOPE_AFTER_HEAT`  | the slope limit of a heated bounded curve            |
| `GET_ERROR_AFTER_HEAT`  | the vertical error bound of a heated curve           |
-/
import SquigglyLine.Connections.HeatEquation
import SquigglyLine.Theorem.Sandwich
import Mathlib.Probability.Moments.Variance
import Mathlib.Analysis.Convex.Integral

namespace SquigglyLine

open MeasureTheory ProbabilityTheory NNReal

/-! ### The two bounds, as functions of time -/

/-- **The slope limit after heat.** A curve of slope at most `slope_limit`
that is bounded by `bound` has, after heat for `time`, slope at most
`min(slope_limit, bound / sqrt(π * time))`: heat keeps the slope limit, and the
bound alone gives `bound / sqrt(π * time)`.
Python: `min(slope_limit, bound / math.sqrt(math.pi * time))`. -/
noncomputable def GET_SLOPE_AFTER_HEAT (bound slope_limit time : ℝ) : ℝ :=
  min slope_limit (bound / Real.sqrt (PI * time))

/-- **The vertical error bound after heat.** Heat moves a curve of slope at
most `slope_limit` by at most `slope_limit * sqrt(4 * time / π)`, and moves a
curve bounded by `bound` by at most `2 * bound`.
Python: `min(slope_limit * math.sqrt(4 * time / math.pi), 2 * bound)`. -/
noncomputable def GET_ERROR_AFTER_HEAT (bound slope_limit time : ℝ) : ℝ :=
  min (slope_limit * Real.sqrt (4 * time / PI)) (2 * bound)

/-- The slope limit after heat is not negative. -/
lemma slope_after_heat_is_at_least_zero
    (bound slope_limit time : ℝ)
    (bound_nonneg : 0 ≤ bound)
    (slope_limit_nonneg : 0 ≤ slope_limit) :
    0 ≤ GET_SLOPE_AFTER_HEAT bound slope_limit time :=
  le_min slope_limit_nonneg (by positivity)

/-- The vertical error bound after heat is not negative. -/
lemma error_after_heat_is_at_least_zero
    (bound slope_limit time : ℝ)
    (bound_nonneg : 0 ≤ bound)
    (slope_limit_nonneg : 0 ≤ slope_limit) :
    0 ≤ GET_ERROR_AFTER_HEAT bound slope_limit time :=
  le_min (by positivity) (by positivity)

/-! ### 4a. The sandwich at time `time` -/

/-- **The sandwich after heat.** Take a curve of slope at most `slope_limit`
and bounded by `bound`, and a data point on it. After heat for `time > 0`:
the heated curve has slope at most `GET_SLOPE_AFTER_HEAT`, its vertical error
at the data point is at most `GET_ERROR_AFTER_HEAT`, and the distance from the
data point to the heated curve is between the vertical error over
`sqrt(1 + slope²)` and the vertical error. -/
theorem sandwich_after_heat
    (curve : RealFunction)
    (bound slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (data_input : ℝ) :
    let heated_curve     := APPLY_HEAT time curve
    let data_point       : DataPoint ℝ := (data_input, curve data_input)
    let slope_after_heat := GET_SLOPE_AFTER_HEAT bound slope_limit time
    let error_ceiling    := GET_ERROR_AFTER_HEAT bound slope_limit time
    let vertical_error   := GET_VERTICAL_ERROR heated_curve data_point
    let nearest_distance := GET_NEAREST_DISTANCE heated_curve data_point
    let stretch          := √(1 + slope_after_heat ^ 2)  -- Pythagoras: 1 across, slope up
    let slope_is_at_most_that : Prop :=
      LipschitzWith (Real.toNNReal slope_after_heat) heated_curve
    let error_is_at_most_that : Prop := vertical_error ≤ error_ceiling
    let distance_is_at_least  : Prop :=
      vertical_error / stretch ≤ nearest_distance
    let distance_is_at_most   : Prop := nearest_distance ≤ vertical_error
    slope_is_at_most_that ∧ error_is_at_most_that
      ∧ distance_is_at_least ∧ distance_is_at_most := by
  unfold_named_pieces
  have time_real_pos : (0 : ℝ) < time := by exact_mod_cast time_pos
  have curve_is_measurable : Measurable curve :=
    slope_is_bounded.continuous.measurable
  have kept_slope := heat_keeps_a_slope_limit curve slope_limit time
    slope_is_bounded
  have bounded_slope :=
    heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time curve bound
      time time_pos curve_is_measurable curve_is_bounded
  have moved := heat_moves_a_slope_limit_curve_by_at_most_slope_limit_times_root
    curve slope_limit time time_pos slope_is_bounded data_input
  have kept_bound := heated_curve_is_bounded_by_the_same_bound curve bound time
    curve_is_bounded data_input
  simp only at kept_slope bounded_slope moved kept_bound
  have slope_nonneg : 0 ≤ GET_SLOPE_AFTER_HEAT bound slope_limit time :=
    slope_after_heat_is_at_least_zero bound slope_limit time bound.coe_nonneg
      slope_limit.coe_nonneg
  have heated_slope :
      LipschitzWith
        (Real.toNNReal (GET_SLOPE_AFTER_HEAT bound slope_limit time))
        (APPLY_HEAT time curve) := by
    unfold GET_SLOPE_AFTER_HEAT
    rcases min_cases (slope_limit : ℝ) (bound / Real.sqrt (PI * time)) with
      ⟨is_first, _⟩ | ⟨is_second, _⟩
    · rw [is_first, Real.toNNReal_coe]
      exact kept_slope
    · rw [is_second]
      exact bounded_slope
  have vertical_error_is : GET_VERTICAL_ERROR (APPLY_HEAT time curve)
      (data_input, curve data_input)
      = |APPLY_HEAT time curve data_input - curve data_input| := by
    simp only [GET_VERTICAL_ERROR, GET_RESIDUAL_LOSS, GET_LABEL, GET_INPUT]
    exact abs_sub_comm _ _
  have sandwich := vertical_error_is_at_most_stretch_times_nearest_distance
    (model := APPLY_HEAT time curve) heated_slope (data_input, curve data_input)
  have stretch_pos : 0 < √(1 + (GET_SLOPE_AFTER_HEAT bound slope_limit time) ^ 2) := by
    positivity
  simp only [Real.coe_toNNReal _ slope_nonneg] at sandwich
  refine ⟨heated_slope, ?_, ?_,
    nearest_distance_is_at_most_vertical_distance _ _⟩
  · rw [vertical_error_is]
    refine le_min ?_ ?_
    · exact moved
    · calc |APPLY_HEAT time curve data_input - curve data_input|
          ≤ |APPLY_HEAT time curve data_input| + |curve data_input| :=
            abs_sub _ _
        _ ≤ 2 * bound := by linarith [curve_is_bounded data_input]
  · rw [div_le_iff₀ stretch_pos, mul_comm]
    exact sandwich

/-! ### 4b. The product of the two bounds is free of time -/

/-- **The two roots of time cancel.** The slope bound `bound / sqrt(π * time)`
falls like `1 / sqrt(time)` and the error bound
`slope_limit * sqrt(4 * time / π)` rises like `sqrt(time)`, so their product
is `2 * bound * slope_limit / π` whatever the time. -/
lemma uncapped_slope_times_uncapped_error_is_free_of_time
    (bound slope_limit time : ℝ)
    (time_pos : 0 < time) :
    let uncapped_slope := bound / Real.sqrt (PI * time)
    let uncapped_error := slope_limit * Real.sqrt (4 * time / PI)
    uncapped_slope * uncapped_error = 2 * bound * slope_limit / PI := by
  unfold_named_pieces
  have pi_pos := Real.pi_pos
  have slope_root_pos : 0 < Real.sqrt (PI * time) :=
    Real.sqrt_pos.mpr (by unfold PI; positivity)
  have roots_multiply : Real.sqrt (PI * time) * Real.sqrt (4 * time / PI)
      = 2 * time := by
    rw [← Real.sqrt_mul (by unfold PI; positivity),
      show PI * time * (4 * time / PI) = (2 * time) ^ 2 by
        unfold PI; field_simp; ring]
    exact Real.sqrt_sq (by positivity)
  have slope_root_squared : Real.sqrt (PI * time) * Real.sqrt (PI * time)
      = PI * time := Real.mul_self_sqrt (by unfold PI; positivity)
  have error_root_in_terms : PI * Real.sqrt (4 * time / PI)
      = 2 * Real.sqrt (PI * time) := by
    refine mul_left_cancel₀ time_pos.ne' ?_
    nlinarith
  rw [div_mul_eq_mul_div, div_eq_div_iff slope_root_pos.ne' pi_pos.ne']
  calc bound * (slope_limit * Real.sqrt (4 * time / PI)) * PI
      = bound * slope_limit * (PI * Real.sqrt (4 * time / PI)) := by ring
    _ = 2 * bound * slope_limit * Real.sqrt (PI * time) := by
      rw [error_root_in_terms]; ring

/-- **The product of the two bounds is at most `2 * bound * slope_limit / π`,
at every time.** Each bound is at most its uncapped form, and the uncapped
forms multiply to that number. -/
theorem slope_times_error_after_heat_is_at_most_two_bound_slope_limit_over_pi
    (bound slope_limit time : ℝ)
    (bound_nonneg : 0 ≤ bound)
    (slope_limit_nonneg : 0 ≤ slope_limit)
    (time_pos : 0 < time) :
    let slope_after_heat := GET_SLOPE_AFTER_HEAT bound slope_limit time
    let error_after_heat := GET_ERROR_AFTER_HEAT bound slope_limit time
    let ceiling          := 2 * bound * slope_limit / PI
    slope_after_heat * error_after_heat ≤ ceiling := by
  unfold_named_pieces
  rw [← uncapped_slope_times_uncapped_error_is_free_of_time bound slope_limit
    time time_pos]
  exact mul_le_mul (min_le_right _ _) (min_le_left _ _)
    (error_after_heat_is_at_least_zero bound slope_limit time bound_nonneg
      slope_limit_nonneg)
    (by positivity)

/-- The slope bound is its second argument exactly from the time
`bound² / (π * slope_limit²)` on. -/
lemma slope_after_heat_is_the_bound_form_exactly_from_the_first_time
    (bound slope_limit time : ℝ)
    (bound_nonneg : 0 ≤ bound)
    (slope_limit_pos : 0 < slope_limit)
    (time_pos : 0 < time) :
    let uncapped_slope := bound / Real.sqrt (PI * time)
    let first_time     := bound ^ 2 / (PI * slope_limit ^ 2)
    uncapped_slope ≤ slope_limit ↔ first_time ≤ time := by
  unfold_named_pieces
  have pi_pos := Real.pi_pos
  have root_pos : 0 < Real.sqrt (PI * time) :=
    Real.sqrt_pos.mpr (by unfold PI; positivity)
  have root_squared : Real.sqrt (PI * time) ^ 2 = PI * time :=
    Real.sq_sqrt (by unfold PI; positivity)
  have denominator_pos : 0 < PI * slope_limit ^ 2 := by
    unfold PI; positivity
  rw [div_le_iff₀ root_pos, div_le_iff₀ denominator_pos,
    ← sq_le_sq₀ bound_nonneg (by positivity), mul_pow, root_squared]
  constructor <;> intro inequality <;> nlinarith

/-- The error bound is its first argument exactly up to the time
`π * bound² / slope_limit²`. -/
lemma error_after_heat_is_the_slope_form_exactly_until_the_last_time
    (bound slope_limit time : ℝ)
    (bound_nonneg : 0 ≤ bound)
    (slope_limit_pos : 0 < slope_limit)
    (time_pos : 0 < time) :
    let uncapped_error := slope_limit * Real.sqrt (4 * time / PI)
    let last_time      := PI * bound ^ 2 / slope_limit ^ 2
    uncapped_error ≤ 2 * bound ↔ time ≤ last_time := by
  unfold_named_pieces
  have pi_pos := Real.pi_pos
  have root_squared : Real.sqrt (4 * time / PI) ^ 2 = 4 * time / PI :=
    Real.sq_sqrt (by unfold PI; positivity)
  rw [le_div_iff₀ (by positivity),
    ← sq_le_sq₀ (by positivity) (by positivity), mul_pow, root_squared]
  have quarter : slope_limit ^ 2 * (4 * time / PI) ≤ (2 * bound) ^ 2
      ↔ time * slope_limit ^ 2 ≤ PI * bound ^ 2 := by
    rw [show slope_limit ^ 2 * (4 * time / PI)
        = 4 * (time * slope_limit ^ 2) / PI by ring,
      div_le_iff₀ (by unfold PI; positivity)]
    constructor <;> intro inequality <;> nlinarith
  exact quarter

/-- **The product of the two bounds equals `2 * bound * slope_limit / π`
exactly between two times.** The slope bound is `bound / sqrt(π * time)` from
the time `bound² / (π * slope_limit²)` on, and the error bound is
`slope_limit * sqrt(4 * time / π)` up to the time
`π * bound² / slope_limit²`. Between the two times both are present and the
roots of time cancel. Before the first time the product is smaller, since the
error is still growing from nothing; after the last time it is smaller, since
the slope is still falling to nothing. -/
theorem slope_times_error_after_heat_equals_the_ceiling_exactly_between_two_times
    (bound slope_limit time : ℝ)
    (bound_pos : 0 < bound)
    (slope_limit_pos : 0 < slope_limit)
    (time_pos : 0 < time) :
    let slope_after_heat := GET_SLOPE_AFTER_HEAT bound slope_limit time
    let error_after_heat := GET_ERROR_AFTER_HEAT bound slope_limit time
    let ceiling          := 2 * bound * slope_limit / PI
    let first_time       := bound ^ 2 / (PI * slope_limit ^ 2)
    let last_time        := PI * bound ^ 2 / slope_limit ^ 2
    let product_is_the_ceiling : Prop :=
      slope_after_heat * error_after_heat = ceiling
    let time_is_between : Prop := first_time ≤ time ∧ time ≤ last_time
    product_is_the_ceiling ↔ time_is_between := by
  have pi_pos := Real.pi_pos
  have slope_form :=
    slope_after_heat_is_the_bound_form_exactly_from_the_first_time bound
      slope_limit time bound_pos.le slope_limit_pos time_pos
  have error_form :=
    error_after_heat_is_the_slope_form_exactly_until_the_last_time bound
      slope_limit time bound_pos.le slope_limit_pos time_pos
  have free_of_time :=
    uncapped_slope_times_uncapped_error_is_free_of_time bound slope_limit time
      time_pos
  simp only at slope_form error_form free_of_time
  unfold_named_pieces
  unfold GET_SLOPE_AFTER_HEAT GET_ERROR_AFTER_HEAT
  rw [← slope_form, ← error_form, ← free_of_time]
  set uncapped_slope := bound / Real.sqrt (PI * time) with uncapped_slope_def
  set uncapped_error := slope_limit * Real.sqrt (4 * time / PI)
    with uncapped_error_def
  have slope_pos : 0 < uncapped_slope := by positivity
  have error_pos : 0 < uncapped_error := by
    have : 0 < Real.sqrt (4 * time / PI) :=
      Real.sqrt_pos.mpr (by positivity)
    positivity
  have cap_pos : 0 < 2 * bound := by positivity
  constructor
  · intro product_is_the_ceiling
    constructor
    · by_contra slope_is_capped_not
      have slope_is_capped := not_le.mp slope_is_capped_not
      have slope_is_the_limit : min slope_limit uncapped_slope = slope_limit :=
        min_eq_left slope_is_capped.le
      have error_bound : min uncapped_error (2 * bound) ≤ uncapped_error :=
        min_le_left _ _
      rw [slope_is_the_limit] at product_is_the_ceiling
      nlinarith [min_le_left uncapped_error (2 * bound),
        lt_min error_pos cap_pos]
    · by_contra error_is_capped_not
      have error_is_capped := not_le.mp error_is_capped_not
      have error_is_the_cap : min uncapped_error (2 * bound) = 2 * bound :=
        min_eq_right error_is_capped.le
      rw [error_is_the_cap] at product_is_the_ceiling
      nlinarith [min_le_right slope_limit uncapped_slope,
        lt_min slope_limit_pos slope_pos]
  · rintro ⟨slope_is_free, error_is_free⟩
    rw [min_eq_right slope_is_free, min_eq_left error_is_free]

/-! ### 4c. One wave: the best time is all or nothing

The measure is the worst vertical error when the input may be wrong by up to
`tolerance`: the error at the data point plus `tolerance` times the slope. For
the wave `amplitude * sin(frequency * input + phase)` after heat for `time`
both are exact in `fade = exp(-frequency² * time)`: the wave is
`amplitude * fade * sin(...)`, so it is off the original by at most
`|amplitude| * (1 - fade)`, and its slope is `|amplitude| * |frequency| * fade`. -/

/-- **The two-part bound for one wave.** After heat for `time`, a wave is off
by at most `|amplitude| * (1 - fade)` at its own input, and moves by at most
`tolerance * (|amplitude| * |frequency| * fade)` when the input is wrong by
`tolerance`.
Python: `abs(a) * (1 - fade) + tol * (abs(a) * abs(k) * fade)`, with
`fade = math.exp(-k**2 * t)`. -/
noncomputable def GET_WAVE_ROBUST_BOUND
    (amplitude frequency tolerance time : ℝ) : ℝ :=
  let fade := Real.exp (-(frequency ^ 2 * time))
  |amplitude| * (1 - fade) + tolerance * (|amplitude| * |frequency| * fade)

/-- **The two-part bound holds.** After heat for `time`, at every input within
`tolerance` of the data input, the heated wave is within
`GET_WAVE_ROBUST_BOUND` of the label of the data point. -/
theorem heated_wave_is_within_the_two_part_bound
    (amplitude frequency phase tolerance : ℝ)
    (time : ℝ≥0)
    (data_input input : ℝ)
    (input_is_near : |input - data_input| ≤ tolerance) :
    let wave         := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let heated_wave  := APPLY_HEAT time wave
    let robust_error := |heated_wave input - wave data_input|
    let ceiling      := GET_WAVE_ROBUST_BOUND amplitude frequency tolerance time
    robust_error ≤ ceiling := by
  unfold_named_pieces
  unfold GET_WAVE_ROBUST_BOUND
  simp only
  have fade_pos : 0 < Real.exp (-(frequency ^ 2 * time)) := Real.exp_pos _
  have fade_at_most_one : Real.exp (-(frequency ^ 2 * time)) ≤ 1 := by
    rw [Real.exp_le_one_iff]
    have : 0 ≤ frequency ^ 2 * (time : ℝ) := by positivity
    linarith
  have heated_is_a_wave := heat_keeps_a_wave_a_wave amplitude frequency phase
    time
  have heated_slope := heated_wave_has_slope_fading_with_frequency amplitude
    frequency phase time
  simp only at heated_is_a_wave heated_slope
  have slope_gap := heated_slope.dist_le_mul input data_input
  rw [Real.coe_toNNReal _ (by positivity), Real.dist_eq, Real.dist_eq]
    at slope_gap
  -- the error at the data input, then the move from the data input to the input
  have error_at_data_input :
      |APPLY_HEAT time (fun input : ℝ =>
          amplitude * Real.sin (frequency * input + phase)) data_input
        - amplitude * Real.sin (frequency * data_input + phase)|
      ≤ |amplitude| * (1 - Real.exp (-(frequency ^ 2 * time))) := by
    rw [heated_is_a_wave]
    have difference : amplitude * Real.exp (-(frequency ^ 2 * time))
          * Real.sin (frequency * data_input + phase)
        - amplitude * Real.sin (frequency * data_input + phase)
        = -(amplitude * (1 - Real.exp (-(frequency ^ 2 * time)))
          * Real.sin (frequency * data_input + phase)) := by ring
    rw [difference, abs_neg, abs_mul, abs_mul,
      abs_of_nonneg (sub_nonneg.mpr fade_at_most_one)]
    calc |amplitude| * (1 - Real.exp (-(frequency ^ 2 * time)))
          * |Real.sin (frequency * data_input + phase)|
        ≤ |amplitude| * (1 - Real.exp (-(frequency ^ 2 * time))) * 1 :=
          mul_le_mul_of_nonneg_left (Real.abs_sin_le_one _)
            (mul_nonneg (abs_nonneg _) (sub_nonneg.mpr fade_at_most_one))
      _ = _ := mul_one _
  have move_from_data_input :
      |APPLY_HEAT time (fun input : ℝ =>
          amplitude * Real.sin (frequency * input + phase)) input
        - APPLY_HEAT time (fun input : ℝ =>
          amplitude * Real.sin (frequency * input + phase)) data_input|
      ≤ tolerance * (|amplitude| * |frequency|
          * Real.exp (-(frequency ^ 2 * time))) := by
    refine slope_gap.trans ?_
    rw [mul_comm tolerance]
    exact mul_le_mul_of_nonneg_left input_is_near (by positivity)
  calc |APPLY_HEAT time (fun input : ℝ =>
          amplitude * Real.sin (frequency * input + phase)) input
        - amplitude * Real.sin (frequency * data_input + phase)|
      ≤ |APPLY_HEAT time (fun input : ℝ =>
            amplitude * Real.sin (frequency * input + phase)) input
          - APPLY_HEAT time (fun input : ℝ =>
            amplitude * Real.sin (frequency * input + phase)) data_input|
        + |APPLY_HEAT time (fun input : ℝ =>
            amplitude * Real.sin (frequency * input + phase)) data_input
          - amplitude * Real.sin (frequency * data_input + phase)| :=
        abs_sub_le _ _ _
    _ ≤ _ := by linarith

/-- The two-part bound, written as `|amplitude|` plus a multiple of the fade:
`|amplitude| + |amplitude| * (tolerance * |frequency| - 1) * fade`. -/
lemma wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade
    (amplitude frequency tolerance time : ℝ) :
    GET_WAVE_ROBUST_BOUND amplitude frequency tolerance time
      = |amplitude| + |amplitude| * (tolerance * |frequency| - 1)
        * Real.exp (-(frequency ^ 2 * time)) := by
  unfold GET_WAVE_ROBUST_BOUND
  simp only
  ring

/-- **The slope of the two-part bound in time.** The bound has derivative
`|amplitude| * frequency² * fade * (1 - tolerance * |frequency|)`. Its sign is
the sign of `1 - tolerance * |frequency|`, at every time. -/
theorem wave_bound_has_the_slope_in_time
    (amplitude frequency tolerance time : ℝ) :
    let fade         := Real.exp (-(frequency ^ 2 * time))
    let bound_slope  :=
      |amplitude| * frequency ^ 2 * fade * (1 - tolerance * |frequency|)
    HasDerivAt (GET_WAVE_ROBUST_BOUND amplitude frequency tolerance)
      bound_slope time := by
  unfold_named_pieces
  have exponent : HasDerivAt (fun time : ℝ => -(frequency ^ 2 * time))
      (-(frequency ^ 2)) time := by
    have negated := ((hasDerivAt_id time).const_mul (frequency ^ 2)).neg
    convert negated using 1
    · funext other_time
      simp
    · simp
  have fade := exponent.exp
  have whole := (((fade.const_sub 1).const_mul |amplitude|).add
    ((fade.const_mul (|amplitude| * |frequency|)).const_mul tolerance))
  convert whole using 1
  · funext other_time
    unfold GET_WAVE_ROBUST_BOUND
    simp only [Pi.add_apply]
  · ring

/-- **A short tolerance keeps the wave: the bound only rises.** If
`tolerance * |frequency| < 1` the two-part bound is strictly increasing in
time, so the smallest value is at time `0`: leave the wave alone. -/
theorem wave_bound_rises_when_the_tolerance_is_short
    (amplitude frequency tolerance : ℝ)
    (amplitude_ne : amplitude ≠ 0)
    (frequency_ne : frequency ≠ 0)
    (tolerance_is_short : tolerance * |frequency| < 1) :
    StrictMonoOn (GET_WAVE_ROBUST_BOUND amplitude frequency tolerance)
      (Set.Ici 0) := by
  intro time _ other_time _ time_is_before
  rw [wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade,
    wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade]
  have frequency_pos : 0 < frequency ^ 2 := by positivity
  have fade_falls : Real.exp (-(frequency ^ 2 * other_time))
      < Real.exp (-(frequency ^ 2 * time)) :=
    Real.exp_lt_exp.mpr (by nlinarith)
  have amplitude_pos : 0 < |amplitude| := abs_pos.mpr amplitude_ne
  have factor_neg : |amplitude| * (tolerance * |frequency| - 1) < 0 :=
    mul_neg_of_pos_of_neg amplitude_pos (by linarith)
  nlinarith

/-- **A long tolerance flattens the wave: the bound only falls, and never
reaches its limit.** If `1 < tolerance * |frequency|` the two-part bound is
strictly decreasing in time, always above `|amplitude|`, and tends to
`|amplitude|`: flatten the wave completely. No finite time is best. -/
theorem wave_bound_falls_when_the_tolerance_is_long
    (amplitude frequency tolerance : ℝ)
    (amplitude_ne : amplitude ≠ 0)
    (frequency_ne : frequency ≠ 0)
    (tolerance_is_long : 1 < tolerance * |frequency|) :
    let bound_in_time := GET_WAVE_ROBUST_BOUND amplitude frequency tolerance
    let bound_falls : Prop := StrictAntiOn bound_in_time (Set.Ici 0)
    let bound_stays_above : Prop := ∀ time, |amplitude| < bound_in_time time
    let bound_tends_to_the_amplitude : Prop :=
      Filter.Tendsto bound_in_time Filter.atTop (nhds |amplitude|)
    bound_falls ∧ bound_stays_above ∧ bound_tends_to_the_amplitude := by
  unfold_named_pieces
  have frequency_pos : 0 < frequency ^ 2 := by positivity
  have amplitude_pos : 0 < |amplitude| := abs_pos.mpr amplitude_ne
  have factor_pos : 0 < |amplitude| * (tolerance * |frequency| - 1) :=
    mul_pos amplitude_pos (by linarith)
  refine ⟨?_, ?_, ?_⟩
  · intro time _ other_time _ time_is_before
    rw [wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade,
      wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade]
    have fade_falls : Real.exp (-(frequency ^ 2 * other_time))
        < Real.exp (-(frequency ^ 2 * time)) :=
      Real.exp_lt_exp.mpr (by nlinarith)
    nlinarith
  · intro time
    rw [wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade]
    have fade_pos := Real.exp_pos (-(frequency ^ 2 * time))
    nlinarith
  · have fade_tends_to_zero : Filter.Tendsto
        (fun time : ℝ => Real.exp (-(frequency ^ 2 * time)))
        Filter.atTop (nhds 0) := by
      have inner : Filter.Tendsto (fun time : ℝ => frequency ^ 2 * time)
          Filter.atTop Filter.atTop :=
        Filter.Tendsto.const_mul_atTop frequency_pos Filter.tendsto_id
      exact Real.tendsto_exp_atBot.comp
        (Filter.tendsto_neg_atTop_atBot.comp inner)
    have limit := (fade_tends_to_zero.const_mul
      (|amplitude| * (tolerance * |frequency| - 1))).const_add |amplitude|
    simp only [mul_zero, add_zero] at limit
    refine limit.congr fun time => ?_
    rw [wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade]

/-- **At the dividing frequency the bound does not move.** If
`tolerance * |frequency| = 1` the two-part bound is `|amplitude|` at every
time. -/
theorem wave_bound_is_flat_when_the_tolerance_is_the_wavelength_over_two_pi
    (amplitude frequency tolerance time : ℝ)
    (tolerance_is_dividing : tolerance * |frequency| = 1) :
    GET_WAVE_ROBUST_BOUND amplitude frequency tolerance time = |amplitude| := by
  rw [wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade,
    tolerance_is_dividing]
  ring

/-- **One wave has no best time in between.** Unless the tolerance is exactly
at the dividing frequency (where every time is as good as every other), no
time after `0` is a smallest value of the two-part bound over all times from
`0` on: when the tolerance is short, time `0` is better; when it is long, a
later time is better. -/
theorem wave_bound_has_no_best_time_after_zero
    (amplitude frequency tolerance : ℝ)
    (amplitude_ne : amplitude ≠ 0)
    (frequency_ne : frequency ≠ 0)
    (tolerance_is_not_dividing : tolerance * |frequency| ≠ 1)
    (time : ℝ)
    (time_pos : 0 < time) :
    let bound_in_time := GET_WAVE_ROBUST_BOUND amplitude frequency tolerance
    ¬ IsMinOn bound_in_time (Set.Ici 0) time := by
  unfold_named_pieces
  intro is_best
  rcases lt_or_gt_of_ne tolerance_is_not_dividing with short | long
  · have worse := wave_bound_rises_when_the_tolerance_is_short amplitude
      frequency tolerance amplitude_ne frequency_ne short
      (Set.mem_Ici.mpr le_rfl) (Set.mem_Ici.mpr time_pos.le) time_pos
    exact absurd (is_best (Set.mem_Ici.mpr le_rfl)) (not_le.mpr worse)
  · have fall := (wave_bound_falls_when_the_tolerance_is_long amplitude
      frequency tolerance amplitude_ne frequency_ne long).1
    have better := fall (Set.mem_Ici.mpr time_pos.le)
      (Set.mem_Ici.mpr (by linarith : (0 : ℝ) ≤ time + 1))
      (by linarith)
    exact absurd (is_best (Set.mem_Ici.mpr (by linarith : (0 : ℝ) ≤ time + 1)))
      (not_le.mpr better)

/-! ### 4e. For the class "bounded by `bound`, slope at most `slope_limit`", no time in between is best

With only the two numbers known, the worst vertical error when the input may be
wrong by up to `tolerance` is at most the error bound plus `tolerance` times
the slope bound. -/

/-- **The robust bound for the class.** The vertical error bound after heat
plus `tolerance` times the slope bound after heat.
Python: `error_after_heat(...) + tol * slope_after_heat(...)`. -/
noncomputable def GET_CLASS_ROBUST_BOUND
    (bound slope_limit tolerance time : ℝ) : ℝ :=
  GET_ERROR_AFTER_HEAT bound slope_limit time
    + tolerance * GET_SLOPE_AFTER_HEAT bound slope_limit time

/-- **The uncapped robust bound for the class.** The same, without the two
minima: `slope_limit * sqrt(4 * time / π) + tolerance * bound / sqrt(π * time)`.
Python: `L * math.sqrt(4 * t / math.pi) + tol * M / math.sqrt(math.pi * t)`. -/
noncomputable def GET_UNCAPPED_CLASS_ROBUST_BOUND
    (bound slope_limit tolerance time : ℝ) : ℝ :=
  slope_limit * Real.sqrt (4 * time / PI)
    + tolerance * (bound / Real.sqrt (PI * time))

/-- **Without the minima the bound has a floor, at every time.** For every time
the uncapped robust bound is at least `sqrt(8 * tolerance * bound * slope_limit
/ π)`. The two terms multiply to `2 * tolerance * bound * slope_limit / π`,
whatever the time, and a sum is at least twice the root of its product. -/
theorem uncapped_class_bound_is_at_least_its_floor
    (bound slope_limit tolerance time : ℝ)
    (bound_nonneg : 0 ≤ bound)
    (slope_limit_nonneg : 0 ≤ slope_limit)
    (tolerance_nonneg : 0 ≤ tolerance)
    (time_pos : 0 < time) :
    let uncapped_bound :=
      GET_UNCAPPED_CLASS_ROBUST_BOUND bound slope_limit tolerance time
    let floor := Real.sqrt (8 * tolerance * bound * slope_limit / PI)
    floor ≤ uncapped_bound := by
  unfold_named_pieces
  unfold GET_UNCAPPED_CLASS_ROBUST_BOUND
  have product := uncapped_slope_times_uncapped_error_is_free_of_time bound
    slope_limit time time_pos
  simp only at product
  have error_part_nonneg : 0 ≤ slope_limit * Real.sqrt (4 * time / PI) :=
    by positivity
  have slope_part_nonneg : 0 ≤ tolerance * (bound / Real.sqrt (PI * time)) :=
    by positivity
  refine Real.sqrt_le_iff.mpr ⟨by positivity, ?_⟩
  -- the product of the two terms, then `(a + b)² ≥ 4 a b`
  have terms_multiply :
      slope_limit * Real.sqrt (4 * time / PI)
        * (tolerance * (bound / Real.sqrt (PI * time)))
      = tolerance * (2 * bound * slope_limit / PI) := by
    rw [← product]; ring
  have : 8 * tolerance * bound * slope_limit / PI
      = 4 * (tolerance * (2 * bound * slope_limit / PI)) := by ring
  rw [this, ← terms_multiply]
  nlinarith [sq_nonneg (slope_limit * Real.sqrt (4 * time / PI)
    - tolerance * (bound / Real.sqrt (PI * time)))]

/-- **The floor is reached, at the balance time.** At the time
`tolerance * bound / (2 * slope_limit)` the two terms of the uncapped robust
bound are equal, and the bound is its floor. -/
theorem uncapped_class_bound_reaches_its_floor_at_the_balance_time
    (bound slope_limit tolerance : ℝ)
    (bound_pos : 0 < bound)
    (slope_limit_pos : 0 < slope_limit)
    (tolerance_pos : 0 < tolerance) :
    let balance_time   := tolerance * bound / (2 * slope_limit)
    let uncapped_bound :=
      GET_UNCAPPED_CLASS_ROBUST_BOUND bound slope_limit tolerance balance_time
    let floor          := Real.sqrt (8 * tolerance * bound * slope_limit / PI)
    uncapped_bound = floor := by
  unfold_named_pieces
  unfold GET_UNCAPPED_CLASS_ROBUST_BOUND
  have pi_pos := Real.pi_pos
  have balance_pos : 0 < tolerance * bound / (2 * slope_limit) := by positivity
  set error_part := slope_limit
    * Real.sqrt (4 * (tolerance * bound / (2 * slope_limit)) / PI)
    with error_part_def
  set slope_part := tolerance
    * (bound / Real.sqrt (PI * (tolerance * bound / (2 * slope_limit))))
    with slope_part_def
  have error_part_nonneg : 0 ≤ error_part := by positivity
  have slope_part_nonneg : 0 ≤ slope_part := by positivity
  have error_part_squared :
      error_part ^ 2 = 2 * tolerance * bound * slope_limit / PI := by
    rw [error_part_def, mul_pow, Real.sq_sqrt (by unfold PI; positivity)]
    unfold PI
    field_simp
    norm_num
  have slope_part_squared :
      slope_part ^ 2 = 2 * tolerance * bound * slope_limit / PI := by
    rw [slope_part_def, mul_pow, div_pow,
      Real.sq_sqrt (by unfold PI; positivity)]
    unfold PI
    field_simp
  have parts_agree : error_part = slope_part :=
    (sq_eq_sq₀ error_part_nonneg slope_part_nonneg).mp
      (error_part_squared.trans slope_part_squared.symm)
  rw [← parts_agree, ← two_mul]
  symm
  rw [Real.sqrt_eq_iff_mul_self_eq (by positivity) (by positivity)]
  linear_combination -4 * error_part_squared

/-- **The robust bound for the class is never below the better end.** At every
time `time > 0`, `GET_CLASS_ROBUST_BOUND` is at least
`min(tolerance * slope_limit, 2 * bound)`. The first is the bound as time goes
to zero (do nothing) and the second as time goes to infinity (flatten). So
for the class of all curves bounded by `bound` of slope at most `slope_limit`,
heat for a time in between never beats the better of the two ends.

The proof is by cases. If the slope bound is `slope_limit` the bound is at
least `tolerance * slope_limit`. If the error bound is `2 * bound` it is at
least `2 * bound`. Otherwise both uncapped terms are present, the bound is at
least its floor, and the floor is at least `sqrt(a * b)` for the two ends `a`
and `b`, since `8 / π` is more than `1`. -/
theorem class_bound_is_never_below_the_better_end
    (bound slope_limit tolerance time : ℝ)
    (bound_nonneg : 0 ≤ bound)
    (slope_limit_nonneg : 0 ≤ slope_limit)
    (tolerance_nonneg : 0 ≤ tolerance)
    (time_pos : 0 < time) :
    let class_bound := GET_CLASS_ROBUST_BOUND bound slope_limit tolerance time
    let better_end  := min (tolerance * slope_limit) (2 * bound)
    better_end ≤ class_bound := by
  unfold_named_pieces
  unfold GET_CLASS_ROBUST_BOUND GET_ERROR_AFTER_HEAT GET_SLOPE_AFTER_HEAT
  have pi_pos := Real.pi_pos
  have error_nonneg : 0 ≤ slope_limit * Real.sqrt (4 * time / PI) :=
    by positivity
  have slope_nonneg : 0 ≤ bound / Real.sqrt (PI * time) := by positivity
  rcases min_cases slope_limit (bound / Real.sqrt (PI * time)) with
    ⟨slope_is_the_limit, _⟩ | ⟨slope_is_the_bound_form, slope_is_below⟩
  · -- the slope bound is the slope limit: the slope term alone is enough
    rw [slope_is_the_limit]
    have : 0 ≤ min (slope_limit * Real.sqrt (4 * time / PI)) (2 * bound) :=
      le_min error_nonneg (by positivity)
    nlinarith [min_le_left (tolerance * slope_limit) (2 * bound)]
  · rcases min_cases (slope_limit * Real.sqrt (4 * time / PI)) (2 * bound)
      with ⟨error_is_the_slope_form, _⟩ | ⟨error_is_the_cap, _⟩
    · -- both uncapped terms are present
      rw [slope_is_the_bound_form, error_is_the_slope_form]
      have floor := uncapped_class_bound_is_at_least_its_floor bound
        slope_limit tolerance time bound_nonneg slope_limit_nonneg
        tolerance_nonneg time_pos
      simp only [GET_UNCAPPED_CLASS_ROBUST_BOUND] at floor
      refine le_trans ?_ floor
      refine Real.le_sqrt_of_sq_le ?_
      have product_bound : min (tolerance * slope_limit) (2 * bound) ^ 2
          ≤ tolerance * slope_limit * (2 * bound) := by
        rw [sq]
        exact mul_le_mul (min_le_left _ _) (min_le_right _ _)
          (le_min (by positivity) (by positivity)) (by positivity)
      have pi_at_most_four := Real.pi_le_four
      have product_nonneg : 0 ≤ tolerance * slope_limit * bound := by
        positivity
      unfold PI
      rw [le_div_iff₀ pi_pos]
      nlinarith
    · -- the error bound is the cap
      rw [error_is_the_cap]
      have : 0 ≤ tolerance * min slope_limit (bound / Real.sqrt (PI * time)) :=
        mul_nonneg tolerance_nonneg (le_min slope_limit_nonneg slope_nonneg)
      linarith [min_le_right (tolerance * slope_limit) (2 * bound)]

/-- **The first end: as time goes to zero the robust bound tends to
`tolerance * slope_limit`.** Doing nothing costs the slope times the
tolerance. -/
theorem class_bound_tends_to_do_nothing_as_time_goes_to_zero
    (bound slope_limit tolerance : ℝ)
    (bound_pos : 0 < bound)
    (slope_limit_pos : 0 < slope_limit) :
    Filter.Tendsto (GET_CLASS_ROBUST_BOUND bound slope_limit tolerance)
      (nhdsWithin 0 (Set.Ioi 0)) (nhds (tolerance * slope_limit)) := by
  have pi_pos := Real.pi_pos
  have first_time_pos : 0 < bound ^ 2 / (PI * slope_limit ^ 2) := by
    unfold PI; positivity
  have last_time_pos : 0 < PI * bound ^ 2 / slope_limit ^ 2 := by
    unfold PI; positivity
  have early : ∀ᶠ time in nhdsWithin (0 : ℝ) (Set.Ioi 0),
      time ∈ Set.Ioo 0 (min (bound ^ 2 / (PI * slope_limit ^ 2))
        (PI * bound ^ 2 / slope_limit ^ 2)) :=
    Ioo_mem_nhdsGT (lt_min first_time_pos last_time_pos)
  have simple_form : Filter.Tendsto
      (fun time : ℝ => slope_limit * Real.sqrt (4 * time / PI)
        + tolerance * slope_limit)
      (nhdsWithin 0 (Set.Ioi 0)) (nhds (tolerance * slope_limit)) := by
    have continuous_form : Continuous (fun time : ℝ =>
        slope_limit * Real.sqrt (4 * time / PI) + tolerance * slope_limit) := by
      unfold PI
      fun_prop
    have at_zero := continuous_form.tendsto 0
    simp only [mul_zero, zero_div, Real.sqrt_zero, zero_add] at at_zero
    exact at_zero.mono_left nhdsWithin_le_nhds
  refine simple_form.congr' ?_
  filter_upwards [early] with time time_is_early
  obtain ⟨time_pos, time_before⟩ := time_is_early
  have before_first := lt_of_lt_of_le time_before (min_le_left _ _)
  have before_last := lt_of_lt_of_le time_before (min_le_right _ _)
  have slope_form :=
    slope_after_heat_is_the_bound_form_exactly_from_the_first_time bound
      slope_limit time bound_pos.le slope_limit_pos time_pos
  have error_form :=
    error_after_heat_is_the_slope_form_exactly_until_the_last_time bound
      slope_limit time bound_pos.le slope_limit_pos time_pos
  simp only at slope_form error_form
  have slope_is_the_limit : min slope_limit (bound / Real.sqrt (PI * time))
      = slope_limit :=
    min_eq_left (not_le.mp (fun slope_is_below =>
      absurd (slope_form.mp slope_is_below) (not_le.mpr before_first))).le
  have error_is_the_slope_form :
      min (slope_limit * Real.sqrt (4 * time / PI)) (2 * bound)
      = slope_limit * Real.sqrt (4 * time / PI) :=
    min_eq_left (error_form.mpr before_last.le)
  unfold GET_CLASS_ROBUST_BOUND GET_ERROR_AFTER_HEAT GET_SLOPE_AFTER_HEAT
  rw [slope_is_the_limit, error_is_the_slope_form]

/-- **The second end: as time goes to infinity the robust bound tends to
`2 * bound`.** Flattening the curve costs at most the whole range. -/
theorem class_bound_tends_to_flatten_as_time_goes_to_infinity
    (bound slope_limit tolerance : ℝ)
    (bound_pos : 0 < bound)
    (slope_limit_pos : 0 < slope_limit) :
    Filter.Tendsto (GET_CLASS_ROBUST_BOUND bound slope_limit tolerance)
      Filter.atTop (nhds (2 * bound)) := by
  have pi_pos := Real.pi_pos
  have late : ∀ᶠ time in Filter.atTop,
      max (bound ^ 2 / (PI * slope_limit ^ 2))
        (PI * bound ^ 2 / slope_limit ^ 2) < time :=
    Filter.eventually_gt_atTop _
  have root_grows : Filter.Tendsto (fun time : ℝ => Real.sqrt (PI * time))
      Filter.atTop Filter.atTop :=
    Real.tendsto_sqrt_atTop.comp
      (Filter.Tendsto.const_mul_atTop pi_pos Filter.tendsto_id)
  have simple_form : Filter.Tendsto
      (fun time : ℝ => 2 * bound + tolerance * (bound / Real.sqrt (PI * time)))
      Filter.atTop (nhds (2 * bound)) := by
    have slope_falls := (tendsto_const_nhds (x := bound)).div_atTop root_grows
    simpa using ((slope_falls.const_mul tolerance).const_add (2 * bound))
  refine simple_form.congr' ?_
  filter_upwards [late] with time time_is_late
  have time_pos : 0 < time :=
    lt_of_le_of_lt (le_trans (by unfold PI; positivity)
      (le_max_left _ _)) time_is_late
  have after_first := lt_of_le_of_lt (le_max_left _ _) time_is_late
  have after_last := lt_of_le_of_lt (le_max_right _ _) time_is_late
  have slope_form :=
    slope_after_heat_is_the_bound_form_exactly_from_the_first_time bound
      slope_limit time bound_pos.le slope_limit_pos time_pos
  have error_form :=
    error_after_heat_is_the_slope_form_exactly_until_the_last_time bound
      slope_limit time bound_pos.le slope_limit_pos time_pos
  simp only at slope_form error_form
  have slope_is_the_bound_form :
      min slope_limit (bound / Real.sqrt (PI * time))
      = bound / Real.sqrt (PI * time) :=
    min_eq_right (slope_form.mpr after_first.le)
  have error_is_the_cap :
      min (slope_limit * Real.sqrt (4 * time / PI)) (2 * bound)
      = 2 * bound :=
    min_eq_right (not_lt.mp (fun error_is_below =>
      absurd (error_form.mp error_is_below.le) (not_le.mpr after_last)))
  unfold GET_CLASS_ROBUST_BOUND GET_ERROR_AFTER_HEAT GET_SLOPE_AFTER_HEAT
  rw [slope_is_the_bound_form, error_is_the_cap]

/-! ### 4d. A sum of waves has a best time in the middle

For a finite sum of waves the bound is the sum of the two-part bounds. Heat
fades each wave by its own `exp(-frequency² * time)`, the highest waves first.
Those are the waves with a long tolerance, which pull the bound down while
they last, so the bound can fall first and rise later. -/

/-- **The two-part bound of a sum of waves.** The sum of the two-part bounds
of the waves.
Python: `sum(wave_bound(a, k, tol, t) for a, k in zip(amplitudes, frequencies))`. -/
noncomputable def GET_WAVE_SUM_ROBUST_BOUND
    {Waves : Type*} [Fintype Waves]
    (amplitudes frequencies : Waves → ℝ) (tolerance time : ℝ) : ℝ :=
  ∑ wave, GET_WAVE_ROBUST_BOUND (amplitudes wave) (frequencies wave) tolerance
    time

/-- **The slope in time of the two-part bound of a sum of waves.** The sum of
`|amplitude| * frequency² * fade * (1 - tolerance * |frequency|)` over the
waves. -/
noncomputable def GET_WAVE_SUM_BOUND_SLOPE
    {Waves : Type*} [Fintype Waves]
    (amplitudes frequencies : Waves → ℝ) (tolerance time : ℝ) : ℝ :=
  ∑ wave, |amplitudes wave| * frequencies wave ^ 2
    * Real.exp (-(frequencies wave ^ 2 * time))
    * (1 - tolerance * |frequencies wave|)

/-- **Heat of a sum of waves is within the sum of the two-part bounds.** After
heat for `time`, at every input within `tolerance` of the data input, the
heated sum of waves is within the sum of the two-part bounds of the waves of
the value of the sum at the data input. Heat of a finite sum is the sum of the
heats, and the error of a sum is at most the sum of the errors. -/
theorem heated_sum_of_waves_is_within_the_sum_of_the_bounds
    {Waves : Type*} [Fintype Waves]
    (amplitudes frequencies phases : Waves → ℝ)
    (tolerance : ℝ)
    (time : ℝ≥0)
    (data_input input : ℝ)
    (input_is_near : |input - data_input| ≤ tolerance) :
    let wave_sum     := fun input : ℝ => ∑ wave,
      amplitudes wave * Real.sin (frequencies wave * input + phases wave)
    let heated_sum   := APPLY_HEAT time wave_sum
    let robust_error := |heated_sum input - wave_sum data_input|
    let ceiling      :=
      GET_WAVE_SUM_ROBUST_BOUND amplitudes frequencies tolerance time
    robust_error ≤ ceiling := by
  unfold_named_pieces
  unfold GET_WAVE_SUM_ROBUST_BOUND
  -- each wave is bounded and continuous, so each has a finite average
  have wave_is_integrable : ∀ wave : Waves,
      Integrable (fun shift : ℝ => amplitudes wave
        * Real.sin (frequencies wave * (input + shift) + phases wave))
        (gaussianReal 0 (2 * time)) := fun wave =>
    (integrable_const |amplitudes wave|).mono'
      (by fun_prop : Continuous fun shift : ℝ => amplitudes wave
        * Real.sin (frequencies wave * (input + shift) + phases wave)
        ).aestronglyMeasurable
      (ae_of_all _ fun shift => by
        rw [Real.norm_eq_abs, abs_mul]
        calc |amplitudes wave| * |Real.sin (frequencies wave * (input + shift)
              + phases wave)|
            ≤ |amplitudes wave| * 1 :=
              mul_le_mul_of_nonneg_left (Real.abs_sin_le_one _) (abs_nonneg _)
          _ = _ := mul_one _)
  -- heat of the sum is the sum of the heats
  have heat_of_sum : APPLY_HEAT time (fun input : ℝ => ∑ wave,
      amplitudes wave * Real.sin (frequencies wave * input + phases wave))
        input
      = ∑ wave, APPLY_HEAT time (fun input : ℝ => amplitudes wave
        * Real.sin (frequencies wave * input + phases wave)) input := by
    unfold APPLY_HEAT
    exact integral_finsetSum _ fun wave _ => wave_is_integrable wave
  rw [heat_of_sum, ← Finset.sum_sub_distrib]
  refine (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum ?_)
  intro wave _
  exact heated_wave_is_within_the_two_part_bound (amplitudes wave)
    (frequencies wave) (phases wave) tolerance time data_input input
    input_is_near

/-- **The bound of a sum of waves changes at the summed slope.** -/
theorem wave_sum_bound_has_the_summed_slope_in_time
    {Waves : Type*} [Fintype Waves]
    (amplitudes frequencies : Waves → ℝ)
    (tolerance time : ℝ) :
    HasDerivAt (GET_WAVE_SUM_ROBUST_BOUND amplitudes frequencies tolerance)
      (GET_WAVE_SUM_BOUND_SLOPE amplitudes frequencies tolerance time)
      time := by
  have sum_of_parts := HasDerivAt.fun_sum (u := Finset.univ)
    (A := fun wave time => GET_WAVE_ROBUST_BOUND (amplitudes wave)
      (frequencies wave) tolerance time)
    (A' := fun wave => |amplitudes wave| * frequencies wave ^ 2
      * Real.exp (-(frequencies wave ^ 2 * time))
      * (1 - tolerance * |frequencies wave|))
    (x := time)
    (fun wave _ => wave_bound_has_the_slope_in_time (amplitudes wave)
      (frequencies wave) tolerance time)
  exact sum_of_parts

/-- The summed slope of the bound of a sum of waves is continuous in time. -/
lemma wave_sum_bound_slope_is_continuous
    {Waves : Type*} [Fintype Waves]
    (amplitudes frequencies : Waves → ℝ)
    (tolerance : ℝ) :
    Continuous (GET_WAVE_SUM_BOUND_SLOPE amplitudes frequencies tolerance) := by
  unfold GET_WAVE_SUM_BOUND_SLOPE
  fun_prop

/-- A curve that has a negative slope at its start falls soon after it. -/
lemma curve_with_a_negative_slope_at_the_start_is_lower_soon_after
    (curve slope : ℝ → ℝ)
    (slope_in_time : ∀ time, HasDerivAt curve (slope time) time)
    (slope_is_continuous : Continuous slope)
    (start finish : ℝ)
    (start_is_before_finish : start < finish)
    (slope_is_negative_at_start : slope start < 0) :
    ∃ time, start < time ∧ time ≤ finish ∧ curve time < curve start := by
  obtain ⟨reach, reach_pos, negative_nearby⟩ := Metric.eventually_nhds_iff.mp
    (slope_is_continuous.continuousAt.eventually (gt_mem_nhds
      slope_is_negative_at_start))
  set time := min (start + reach / 2) finish with time_def
  have start_is_before_time : start < time :=
    lt_min (by linarith) start_is_before_finish
  refine ⟨time, start_is_before_time, min_le_right _ _, ?_⟩
  have falls : StrictAntiOn curve (Set.Icc start time) := by
    refine strictAntiOn_of_deriv_neg (convex_Icc start time)
      (fun point _ => (slope_in_time point).continuousAt.continuousWithinAt)
      fun point point_inside => ?_
    rw [interior_Icc] at point_inside
    rw [(slope_in_time point).deriv]
    refine negative_nearby ?_
    rw [Real.dist_eq, abs_lt]
    have : time ≤ start + reach / 2 := min_le_left _ _
    constructor <;> linarith [point_inside.1, point_inside.2]
  exact falls (Set.left_mem_Icc.mpr start_is_before_time.le)
    (Set.right_mem_Icc.mpr start_is_before_time.le) start_is_before_time

/-- A curve that has a positive slope at its end is lower soon before it. -/
lemma curve_with_a_positive_slope_at_the_end_is_lower_soon_before
    (curve slope : ℝ → ℝ)
    (slope_in_time : ∀ time, HasDerivAt curve (slope time) time)
    (slope_is_continuous : Continuous slope)
    (start finish : ℝ)
    (start_is_before_finish : start < finish)
    (slope_is_positive_at_finish : 0 < slope finish) :
    ∃ time, start ≤ time ∧ time < finish ∧ curve time < curve finish := by
  obtain ⟨reach, reach_pos, positive_nearby⟩ := Metric.eventually_nhds_iff.mp
    (slope_is_continuous.continuousAt.eventually (lt_mem_nhds
      slope_is_positive_at_finish))
  set time := max (finish - reach / 2) start with time_def
  have time_is_before_finish : time < finish :=
    max_lt (by linarith) start_is_before_finish
  refine ⟨time, le_max_right _ _, time_is_before_finish, ?_⟩
  have rises : StrictMonoOn curve (Set.Icc time finish) := by
    refine strictMonoOn_of_deriv_pos (convex_Icc time finish)
      (fun point _ => (slope_in_time point).continuousAt.continuousWithinAt)
      fun point point_inside => ?_
    rw [interior_Icc] at point_inside
    rw [(slope_in_time point).deriv]
    refine positive_nearby ?_
    rw [Real.dist_eq, abs_lt]
    have : finish - reach / 2 ≤ time := le_max_left _ _
    constructor <;> linarith [point_inside.1, point_inside.2]
  exact rises (Set.left_mem_Icc.mpr time_is_before_finish.le)
    (Set.right_mem_Icc.mpr time_is_before_finish.le) time_is_before_finish

/-- **The bound of a sum of waves has a best time in the middle.** Suppose the
two-part bound of a sum of waves is falling at time `0` and rising at some
later time `end_time`. Then there is a time strictly between, at which the
bound is smallest over all times from `0` to `end_time`, and at which its slope
is zero. (The bound falls at time `0` when the waves with a long tolerance
dominate, and rises later when a wave with a short tolerance is left, since
heat kills the highest waves first.) -/
theorem wave_sum_bound_has_a_best_time_in_the_middle
    {Waves : Type*} [Fintype Waves]
    (amplitudes frequencies : Waves → ℝ)
    (tolerance end_time : ℝ)
    (end_time_pos : 0 < end_time)
    (bound_falls_at_the_start :
      GET_WAVE_SUM_BOUND_SLOPE amplitudes frequencies tolerance 0 < 0)
    (bound_rises_at_the_end :
      0 < GET_WAVE_SUM_BOUND_SLOPE amplitudes frequencies tolerance end_time) :
    let bound_in_time :=
      GET_WAVE_SUM_ROBUST_BOUND amplitudes frequencies tolerance
    let slope_in_time :=
      GET_WAVE_SUM_BOUND_SLOPE amplitudes frequencies tolerance
    let is_in_the_middle := fun best_time : ℝ =>
      0 < best_time ∧ best_time < end_time
    let is_the_smallest  := fun best_time : ℝ =>
      IsMinOn bound_in_time (Set.Icc 0 end_time) best_time
    let is_level         := fun best_time : ℝ => slope_in_time best_time = 0
    ∃ best_time, is_in_the_middle best_time ∧ is_the_smallest best_time
      ∧ is_level best_time := by
  unfold_named_pieces
  set bound_in_time :=
    GET_WAVE_SUM_ROBUST_BOUND amplitudes frequencies tolerance with bound_def
  set slope_in_time :=
    GET_WAVE_SUM_BOUND_SLOPE amplitudes frequencies tolerance with slope_def
  have slope_of_bound : ∀ time, HasDerivAt bound_in_time (slope_in_time time)
      time := fun time =>
    wave_sum_bound_has_the_summed_slope_in_time amplitudes frequencies
      tolerance time
  have slope_is_continuous : Continuous slope_in_time :=
    wave_sum_bound_slope_is_continuous amplitudes frequencies tolerance
  have bound_is_continuous : ContinuousOn bound_in_time (Set.Icc 0 end_time) :=
    fun time _ => (slope_of_bound time).continuousAt.continuousWithinAt
  -- the smallest value over the closed interval is reached somewhere
  obtain ⟨best_time, best_time_inside, best_time_is_smallest⟩ :=
    isCompact_Icc.exists_isMinOn (Set.nonempty_Icc.mpr end_time_pos.le)
      bound_is_continuous
  -- it is not the start, since the bound falls soon after the start
  have not_the_start : best_time ≠ 0 := by
    rintro rfl
    obtain ⟨time, _, time_is_inside, lower⟩ :=
      curve_with_a_negative_slope_at_the_start_is_lower_soon_after
        bound_in_time slope_in_time slope_of_bound slope_is_continuous 0
        end_time end_time_pos bound_falls_at_the_start
    exact absurd (best_time_is_smallest
      (Set.mem_Icc.mpr ⟨by linarith, time_is_inside⟩)) (not_le.mpr lower)
  -- it is not the end, since the bound is lower soon before the end
  have not_the_end : best_time ≠ end_time := by
    rintro rfl
    obtain ⟨time, time_is_inside, _, lower⟩ :=
      curve_with_a_positive_slope_at_the_end_is_lower_soon_before
        bound_in_time slope_in_time slope_of_bound slope_is_continuous 0
        best_time end_time_pos bound_rises_at_the_end
    exact absurd (best_time_is_smallest
      (Set.mem_Icc.mpr ⟨time_is_inside, by linarith⟩)) (not_le.mpr lower)
  have best_time_is_after_the_start : 0 < best_time :=
    lt_of_le_of_ne best_time_inside.1 (Ne.symm not_the_start)
  have best_time_is_before_the_end : best_time < end_time :=
    lt_of_le_of_ne best_time_inside.2 not_the_end
  -- an interior smallest value is level
  have is_a_local_minimum : IsLocalMin bound_in_time best_time :=
    best_time_is_smallest.isLocalMin (Icc_mem_nhds best_time_is_after_the_start
      best_time_is_before_the_end)
  exact ⟨best_time, ⟨best_time_is_after_the_start,
    best_time_is_before_the_end⟩, best_time_is_smallest,
    is_a_local_minimum.hasDerivAt_eq_zero (slope_of_bound best_time)⟩

end SquigglyLine
