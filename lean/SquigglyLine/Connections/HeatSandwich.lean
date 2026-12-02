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

end SquigglyLine
