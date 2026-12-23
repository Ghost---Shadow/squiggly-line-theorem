/-
Heat, exactly: answers to questions that the page on heat had left open.

`book/connection-to-heat-and-smoothing/heat/README.md` has the plain English of
every proof here.

The page proved upper bounds and said of four things that they were argued or
not known. This file settles them.

* **The true worst error of one heated wave.** The two-part bound of
  `HeatSandwich.lean` adds the error at the data input to the move away from it.
  The true worst error over inputs within `tolerance` is smaller:
  `|amplitude| * sqrt(1 + fade² - 2 * fade * cos(frequency * tolerance))`. It
  is reached. It is never below `|amplitude| * |sin(frequency * tolerance)|`,
  and it equals that at the time where the fade is `cos(frequency *
  tolerance)`. So one wave has a best time, although its bound has none. With a
  tolerance of half a wavelength or more the worst error is `|amplitude| * (1 +
  fade)`, which only falls with time.
* **The best time of the bound of two waves, as a formula.** `HeatSandwich.lean`
  proved that a best time exists. For one low wave and one high wave it is
  `log(high_pull / low_pull) / (high_frequency² - low_frequency²)`.
* **A sharper price for a curve with a bound and a slope limit.** Heat moves it
  by at most the average of `min(slope_limit * |shift|, 2 * bound)`, which is
  never above the old bound `min(slope_limit * sqrt(4 * time / π), 2 * bound)`,
  and the cone cut off at the bound reaches it.
* **A series of waves without end.** Heat of a summable series of waves is the
  series of the faded waves, and the heated series has a slope limit even when
  the series itself has none.
* **The charge of noise at a kink.** At the tip of the cone the variance of the
  noisy output is `1 - 2 / π` (0.3634) of the ceiling `slope_limit² *
  noise_spread²` that a line reaches.

Definitions:

| Name                   | Meaning                                              |
|------------------------|------------------------------------------------------|
| `GET_WAVE_WORST_ERROR` | the true worst error of a heated wave within a tolerance |

Theorems:

* One wave: `heated_wave_is_within_its_worst_error`,
  `heated_wave_reaches_its_worst_error`,
  `wave_worst_error_is_at_least_the_amplitude_times_the_sine_of_the_turn`,
  `wave_worst_error_is_smallest_where_the_fade_is_the_cosine_of_the_turn`,
  `best_time_of_a_wave_is_about_half_the_tolerance_squared`,
  `wave_worst_error_without_heat_is_twice_the_amplitude_times_the_sine_of_half_the_turn`,
  `wave_worst_error_is_at_least_the_amplitude_when_the_turn_is_a_quarter_or_more`,
  `heated_wave_is_within_the_amplitude_times_one_plus_the_fade`,
  `heated_wave_reaches_the_amplitude_times_one_plus_the_fade_when_the_tolerance_is_long`.
* Two waves: `two_wave_bound_is_smallest_at_a_time_with_a_formula`,
  `two_waves_of_the_example_are_best_at_log_800_over_24_75`.
* A bound and a slope limit:
  `heat_moves_a_bounded_curve_with_a_slope_limit_by_at_most_the_average_capped_distance`,
  `heat_moves_the_clipped_cone_by_exactly_that_much`,
  `average_capped_distance_is_at_most_the_old_error_bound`.
* A series: `heat_keeps_a_summable_series_of_waves_a_series_of_faded_waves`,
  `heated_series_of_waves_has_a_slope_limit`.
* The charge: `noise_charge_at_the_tip_of_a_cone_is_one_minus_two_over_pi_of_the_ceiling`.
-/
import «connection-to-heat-and-smoothing».heat.HeatSandwich
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.Normed.Group.FunctionSeries
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.Analysis.Real.Pi.Bounds

namespace SquigglyLine

open MeasureTheory ProbabilityTheory NNReal

/-! ## 1. The true worst error of one heated wave -/

/-- **The true worst error of a heated wave.** After heat for `time`, the
largest distance between the heated wave at an input within `tolerance` of the
data input and the label of the data point, over all data inputs.
Python: `abs(amplitude) * math.sqrt(1 + fade**2 - 2 * fade *
math.cos(frequency * tolerance))`, with `fade = math.exp(-frequency**2 * time)`. -/
noncomputable def GET_WAVE_WORST_ERROR
    (amplitude : ℝ)
    (frequency : ℝ)
    (tolerance : ℝ)
    (time : ℝ) : ℝ :=
  let fade := Real.exp (-(frequency ^ 2 * time))
  |amplitude| * Real.sqrt (1 + fade ^ 2 - 2 * fade * Real.cos (frequency
      * tolerance))

/-- A faded sine that is turned by an angle, less the sine itself, is a wave in
the angle. Its square is at most `1 + fade² - 2 * fade * cos(turn)`. -/
lemma faded_turned_sine_minus_sine_squared_is_at_most_a_number_free_of_the_angle
    (fade : ℝ)
    (angle : ℝ)
    (turn : ℝ) :
    (fade * Real.sin (angle + turn) - Real.sin angle) ^ 2
      ≤ 1 + fade ^ 2 - 2 * fade * Real.cos turn := by
  rw [Real.sin_add]
  have angle_circle := Real.sin_sq_add_cos_sq angle
  have turn_circle := Real.sin_sq_add_cos_sq turn
  -- the wave and its quarter-turned partner have squares that add up to a constant
  have two_squares :
      (fade * (Real.sin angle * Real.cos turn + Real.cos angle * Real.sin turn)
          - Real.sin angle) ^ 2
        + ((fade * Real.cos turn - 1) * Real.cos angle
          - fade * Real.sin turn * Real.sin angle) ^ 2
        = ((fade * Real.cos turn - 1) ^ 2 + (fade * Real.sin turn) ^ 2)
          * (Real.sin angle ^ 2 + Real.cos angle ^ 2) := by
    ring
  have size_of_the_wave :
      (fade * Real.cos turn - 1) ^ 2 + (fade * Real.sin turn) ^ 2
        = fade ^ 2 * (Real.sin turn ^ 2 + Real.cos turn ^ 2)
          - 2 * fade * Real.cos turn + 1 := by
    ring
  rw [angle_circle, mul_one, size_of_the_wave, turn_circle,
    mul_one] at two_squares
  nlinarith [sq_nonneg ((fade * Real.cos turn - 1) * Real.cos angle
    - fade * Real.sin turn * Real.sin angle)]

/-- **A heated wave is within its worst error.** After heat for `time`, at every
input within `tolerance` of the data input, the heated wave is within
`GET_WAVE_WORST_ERROR` of the label, when the tolerance is at most half a
wavelength. -/
theorem heated_wave_is_within_its_worst_error
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (tolerance : ℝ)
    (time : ℝ≥0)
    (data_input : ℝ)
    (input : ℝ)
    (input_is_near : |input - data_input| ≤ tolerance)
    (tolerance_is_at_most_half_a_wavelength : |frequency| * tolerance ≤ PI) :
    let wave         := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let heated_wave  := APPLY_HEAT time wave
    let robust_error := |heated_wave input - wave data_input|
    let worst_error  := GET_WAVE_WORST_ERROR amplitude frequency tolerance time
    robust_error ≤ worst_error := by
  unfold_named_pieces
  unfold GET_WAVE_WORST_ERROR
  simp only
  have heated_is_a_wave := heat_keeps_a_wave_a_wave amplitude frequency phase
      time
  simp only at heated_is_a_wave
  rw [heated_is_a_wave]
  have fade_pos : 0 < Real.exp (-(frequency ^ 2 * time)) := Real.exp_pos _
  have tolerance_is_not_negative : 0 ≤ tolerance := (abs_nonneg _).trans
      input_is_near
  -- the angle at the data input, and the turn from the data input to the input
  have angle_at_input :
      frequency * input + phase
        = (frequency * data_input + phase) + frequency * (input - data_input)
            := by
    ring
  have as_a_faded_turned_sine :
      amplitude * Real.exp (-(frequency ^ 2 * time)) * Real.sin (frequency
          * input + phase)
        - amplitude * Real.sin (frequency * data_input + phase)
      = amplitude * (Real.exp (-(frequency ^ 2 * time))
          * Real.sin ((frequency * data_input + phase) + frequency
              * (input - data_input))
          - Real.sin (frequency * data_input + phase)) := by
    rw [angle_at_input]
    ring
  rw [as_a_faded_turned_sine, abs_mul]
  refine mul_le_mul_of_nonneg_left (Real.abs_le_sqrt ?_) (abs_nonneg _)
  have for_this_turn :=
    faded_turned_sine_minus_sine_squared_is_at_most_a_number_free_of_the_angle
      (Real.exp (-(frequency ^ 2 * time))) (frequency * data_input + phase)
      (frequency * (input - data_input))
  -- the turn is at most `|frequency| * tolerance`, and the cosine falls up to half a turn
  have turn_is_small :
      |frequency * (input - data_input)| ≤ |frequency| * tolerance := by
    rw [abs_mul]
    exact mul_le_mul_of_nonneg_left input_is_near (abs_nonneg _)
  have cosine_of_the_turn :
      Real.cos (frequency * tolerance) ≤ Real.cos (frequency
          * (input - data_input)) := by
    have largest_turn : |frequency * tolerance| = |frequency| * tolerance := by
      rw [abs_mul, abs_of_nonneg tolerance_is_not_negative]
    rw [← Real.cos_abs (frequency * tolerance), ← Real.cos_abs (frequency
        * (input - data_input)),
      largest_turn]
    exact Real.cos_le_cos_of_nonneg_of_le_pi (abs_nonneg _)
      tolerance_is_at_most_half_a_wavelength turn_is_small
  nlinarith [mul_le_mul_of_nonneg_left cosine_of_the_turn fade_pos.le]

/-- **The worst error is reached.** For a wave of frequency other than zero
there is a data input, and an input within `tolerance` of it, at which the
heated wave is exactly `GET_WAVE_WORST_ERROR` from the label. So no smaller
number bounds the error for every data input. -/
theorem heated_wave_reaches_its_worst_error
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (tolerance : ℝ)
    (time : ℝ≥0)
    (frequency_ne_zero : frequency ≠ 0)
    (tolerance_is_not_negative : 0 ≤ tolerance) :
    let wave         := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let heated_wave  := APPLY_HEAT time wave
    let worst_error  := GET_WAVE_WORST_ERROR amplitude frequency tolerance time
    ∃ data_input input,
      let input_is_near  : Prop := |input - data_input| ≤ tolerance
      let error_is_worst : Prop :=
        |heated_wave input - wave data_input| = worst_error
      input_is_near ∧ error_is_worst := by
  unfold_named_pieces
  unfold GET_WAVE_WORST_ERROR
  simp only
  have heated_is_a_wave := heat_keeps_a_wave_a_wave amplitude frequency phase
      time
  simp only at heated_is_a_wave
  rw [heated_is_a_wave]
  beta_reduce
  set fade := Real.exp (-(frequency ^ 2 * time)) with fade_def
  set turn := frequency * tolerance with turn_def
  -- the wave in the angle is `along * sin(angle) + across * cos(angle)`
  set along := fade * Real.cos turn - 1 with along_def
  set across := fade * Real.sin turn with across_def
  have turn_circle := Real.sin_sq_add_cos_sq turn
  have size_squared : 1 + fade ^ 2 - 2 * fade * Real.cos turn = across * across
      + along * along := by
    rw [along_def, across_def]
    nlinarith [turn_circle]
  -- the angle at which that wave is at its top
  set pointer : ℂ := ⟨across, along⟩ with pointer_def
  have pointer_size : Real.sqrt (across * across + along * along) = ‖pointer‖
      := by
    have norm_squared : ‖pointer‖ ^ 2 = across * across + along * along := by
      rw [Complex.sq_norm, Complex.normSq_apply]
    rw [← norm_squared, Real.sqrt_sq (norm_nonneg _)]
  set angle := Complex.arg pointer with angle_def
  refine ⟨(angle - phase) / frequency, (angle - phase) / frequency + tolerance,
      ?_, ?_⟩
  · rw [add_sub_cancel_left, abs_of_nonneg tolerance_is_not_negative]
  · have angle_at_data_input : frequency * ((angle - phase) / frequency)
      + phase = angle := by
      field_simp
      ring
    have angle_at_input :
        frequency * ((angle - phase) / frequency + tolerance) + phase = angle
            + turn := by
      rw [mul_add, turn_def]
      linarith [angle_at_data_input]
    rw [angle_at_data_input, angle_at_input, size_squared, pointer_size,
        Real.sin_add]
    have as_along_and_across :
        amplitude * fade * (Real.sin angle * Real.cos turn + Real.cos angle
            * Real.sin turn)
          - amplitude * Real.sin angle
        = amplitude * (along * Real.sin angle + across * Real.cos angle) := by
      rw [along_def, across_def]
      ring
    rw [as_along_and_across, abs_mul]
    congr 1
    by_cases pointer_is_zero : pointer = 0
    · have across_is_zero : across = 0 := by
        have := congrArg Complex.re pointer_is_zero
        simpa [pointer_def] using this
      have along_is_zero : along = 0 := by
        have := congrArg Complex.im pointer_is_zero
        simpa [pointer_def] using this
      rw [pointer_is_zero, across_is_zero, along_is_zero]
      simp
    · have size_pos : 0 < ‖pointer‖ := norm_pos_iff.mpr pointer_is_zero
      have sine_of_angle : Real.sin angle = along / ‖pointer‖ := by
        rw [angle_def, Complex.sin_arg]
      have cosine_of_angle : Real.cos angle = across / ‖pointer‖ := by
        rw [angle_def, Complex.cos_arg pointer_is_zero]
      have norm_squared : ‖pointer‖ ^ 2 = across * across + along * along := by
        rw [Complex.sq_norm, Complex.normSq_apply]
      have at_the_top : along * Real.sin angle + across * Real.cos angle
          = ‖pointer‖ := by
        rw [sine_of_angle, cosine_of_angle]
        field_simp
        nlinarith [norm_squared]
      rw [at_the_top, abs_of_pos size_pos]

/-- **The worst error is never below the amplitude times the sine of the
turn.** Whatever the time. The number under the root is `(fade - cos)² + sin²`. -/
theorem wave_worst_error_is_at_least_the_amplitude_times_the_sine_of_the_turn
    (amplitude : ℝ)
    (frequency : ℝ)
    (tolerance : ℝ)
    (time : ℝ) :
    let floor := |amplitude| * |Real.sin (frequency * tolerance)|
    floor ≤ GET_WAVE_WORST_ERROR amplitude frequency tolerance time := by
  unfold_named_pieces
  unfold GET_WAVE_WORST_ERROR
  simp only
  refine mul_le_mul_of_nonneg_left (Real.abs_le_sqrt ?_) (abs_nonneg _)
  nlinarith [Real.sin_sq_add_cos_sq (frequency * tolerance),
    sq_nonneg (Real.exp (-(frequency ^ 2 * time)) - Real.cos (frequency
        * tolerance))]

/-- **One wave has a best time.** When the turn `frequency * tolerance` has a
positive cosine (the tolerance is under a quarter of a wavelength), the worst
error at the time `-log(cos(turn)) / frequency²` is exactly the floor
`|amplitude| * |sin(turn)|`. At that time the fade equals the cosine of the
turn. By the theorem above no time does better. -/
theorem wave_worst_error_is_smallest_where_the_fade_is_the_cosine_of_the_turn
    (amplitude : ℝ)
    (frequency : ℝ)
    (tolerance : ℝ)
    (frequency_ne_zero : frequency ≠ 0)
    (turn_is_under_a_quarter : 0 < Real.cos (frequency * tolerance)) :
    let best_time := -Real.log (Real.cos (frequency * tolerance)) / frequency ^
        2
    let floor     := |amplitude| * |Real.sin (frequency * tolerance)|
    let worst_at_best := GET_WAVE_WORST_ERROR amplitude frequency tolerance
        best_time
    let time_is_not_negative : Prop := 0 ≤ best_time
    let floor_is_reached     : Prop := worst_at_best = floor
    time_is_not_negative ∧ floor_is_reached := by
  unfold_named_pieces
  have frequency_squared_pos : 0 < frequency ^ 2 := by positivity
  refine ⟨?_, ?_⟩
  · have log_is_not_positive : Real.log (Real.cos (frequency * tolerance))
      ≤ 0 :=
      Real.log_nonpos turn_is_under_a_quarter.le (Real.cos_le_one _)
    exact div_nonneg (by linarith) frequency_squared_pos.le
  · unfold GET_WAVE_WORST_ERROR
    simp only
    have fade_is_the_cosine :
        Real.exp (-(frequency ^ 2
          * (-Real.log (Real.cos (frequency * tolerance)) / frequency ^ 2)))
          = Real.cos (frequency * tolerance) := by
      have exponent :
          -(frequency ^ 2 * (-Real.log (Real.cos (frequency * tolerance)) /
              frequency ^ 2))
            = Real.log (Real.cos (frequency * tolerance)) := by
        field_simp
      rw [exponent, Real.exp_log turn_is_under_a_quarter]
    rw [fade_is_the_cosine]
    congr 1
    have under_the_root :
        1 + Real.cos (frequency * tolerance) ^ 2
          - 2 * Real.cos (frequency * tolerance) * Real.cos (frequency
              * tolerance)
          = Real.sin (frequency * tolerance) ^ 2 := by
      nlinarith [Real.sin_sq_add_cos_sq (frequency * tolerance)]
    rw [under_the_root, Real.sqrt_sq_eq_abs]

/-- **The best time of one wave is about half the tolerance squared.** With
`turn = frequency * tolerance` and `turn² < 2`, the best time
`-log(cos(turn)) / frequency²` lies between `log(1 + turn²) / (2 * frequency²)`
and `-log(1 - turn² / 2) / frequency²`. Both ends are `tolerance² / 2` to first
order in `turn²`. Heat for time `tolerance² / 2` is input noise of spread
`tolerance`. -/
theorem best_time_of_a_wave_is_about_half_the_tolerance_squared
    (frequency : ℝ)
    (tolerance : ℝ)
    (frequency_ne_zero : frequency ≠ 0)
    (turn_is_small : (frequency * tolerance) ^ 2 < 2) :
    let turn      := frequency * tolerance
    let best_time := -Real.log (Real.cos turn) / frequency ^ 2
    let lower_end := Real.log (1 + turn ^ 2) / (2 * frequency ^ 2)
    let upper_end := -Real.log (1 - turn ^ 2 / 2) / frequency ^ 2
    let above_the_lower_end : Prop := lower_end ≤ best_time
    let below_the_upper_end : Prop := best_time ≤ upper_end
    above_the_lower_end ∧ below_the_upper_end := by
  unfold_named_pieces
  have frequency_squared_pos : 0 < frequency ^ 2 := by positivity
  have turn_is_under_three_halves : |frequency * tolerance| < 3 / 2 := by
    rw [abs_lt]
    constructor <;> nlinarith
  have turn_bounds := abs_lt.mp turn_is_under_three_halves
  have pi_is_above_three := Real.pi_gt_three
  have cosine_pos : 0 < Real.cos (frequency * tolerance) :=
    Real.cos_pos_of_mem_Ioo ⟨by linarith, by linarith⟩
  refine ⟨?_, ?_⟩
  · have cosine_is_at_most :=
      Real.cos_le_one_div_sqrt_sq_add_one (x := frequency * tolerance)
        (by linarith) (by linarith)
    have under_the_root_pos : 0 < 1 + (frequency * tolerance) ^ 2 := by
        positivity
    have log_of_the_cosine :
        Real.log (Real.cos (frequency * tolerance))
          ≤ -(Real.log (1 + (frequency * tolerance) ^ 2) / 2) := by
      have step := Real.log_le_log cosine_pos cosine_is_at_most
      rw [one_div, Real.log_inv, Real.log_sqrt (by positivity)] at step
      rwa [add_comm 1 ((frequency * tolerance) ^ 2)]
    rw [← div_div]
    gcongr
    linarith
  · have cosine_is_at_least := Real.one_sub_sq_div_two_le_cos (x := frequency
      * tolerance)
    have lower_side_pos : 0 < 1 - (frequency * tolerance) ^ 2 / 2 := by linarith
    have log_of_the_cosine := Real.log_le_log lower_side_pos cosine_is_at_least
    gcongr

/-- **Without heat the worst error of a wave is `2 * |amplitude| * |sin(turn /
2)|`.** With the floor `|amplitude| * |sin(turn)|` of the best time, and `sin(turn)
= 2 * sin(turn / 2) * cos(turn / 2)`: the best heat multiplies the worst error
by `cos(turn / 2)` and no less. For a tolerance much shorter than the
wavelength that factor is close to one. -/
theorem wave_worst_error_without_heat_is_twice_the_amplitude_times_the_sine_of_half_the_turn
    (amplitude : ℝ)
    (frequency : ℝ)
    (tolerance : ℝ) :
    GET_WAVE_WORST_ERROR amplitude frequency tolerance 0
      = 2 * |amplitude| * |Real.sin (frequency * tolerance / 2)| := by
  unfold GET_WAVE_WORST_ERROR
  simp only [mul_zero, neg_zero, Real.exp_zero]
  have double_angle :
      Real.cos (frequency * tolerance)
        = 2 * Real.cos (frequency * tolerance / 2) ^ 2 - 1 := by
    rw [← Real.cos_two_mul]
    congr 1
    ring
  have circle := Real.sin_sq_add_cos_sq (frequency * tolerance / 2)
  have under_the_root :
      1 + 1 ^ 2 - 2 * 1 * Real.cos (frequency * tolerance)
        = (2 * Real.sin (frequency * tolerance / 2)) ^ 2 := by
    rw [double_angle]
    nlinarith [circle]
  rw [under_the_root, Real.sqrt_sq_eq_abs, abs_mul,
      abs_of_pos (two_pos : (0 : ℝ) < 2)]
  ring

/-- **With a tolerance of a quarter wavelength or more, flattening is best.**
When the cosine of the turn is not positive, the worst error at every time is
at least `|amplitude|`, the error of the flat curve that heat tends to. -/
theorem wave_worst_error_is_at_least_the_amplitude_when_the_turn_is_a_quarter_or_more
    (amplitude : ℝ)
    (frequency : ℝ)
    (tolerance : ℝ)
    (time : ℝ)
    (turn_is_a_quarter_or_more : Real.cos (frequency * tolerance) ≤ 0) :
    |amplitude| ≤ GET_WAVE_WORST_ERROR amplitude frequency tolerance time := by
  unfold GET_WAVE_WORST_ERROR
  simp only
  have fade_pos : 0 < Real.exp (-(frequency ^ 2 * time)) := Real.exp_pos _
  have root_is_at_least_one :
      1 ≤ Real.sqrt (1 + Real.exp (-(frequency ^ 2 * time)) ^ 2
        - 2 * Real.exp (-(frequency ^ 2 * time)) * Real.cos (frequency
            * tolerance)) := by
    rw [Real.one_le_sqrt]
    nlinarith [mul_nonneg fade_pos.le (neg_nonneg.mpr
        turn_is_a_quarter_or_more),
      sq_nonneg (Real.exp (-(frequency ^ 2 * time)))]
  calc |amplitude| = |amplitude| * 1 := (mul_one _).symm
    _ ≤ _ := mul_le_mul_of_nonneg_left root_is_at_least_one (abs_nonneg _)

/-- **A heated wave is never farther than `|amplitude| * (1 + fade)` from a
label.** Whatever the two inputs are: the heated wave is at most `|amplitude| *
fade` in size and the label at most `|amplitude|`. -/
theorem heated_wave_is_within_the_amplitude_times_one_plus_the_fade
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (time : ℝ≥0)
    (data_input : ℝ)
    (input : ℝ) :
    let wave         := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let heated_wave  := APPLY_HEAT time wave
    let fade         := Real.exp (-(frequency ^ 2 * time))
    let robust_error := |heated_wave input - wave data_input|
    robust_error ≤ |amplitude| * (1 + fade) := by
  unfold_named_pieces
  have heated_is_a_wave := heat_keeps_a_wave_a_wave amplitude frequency phase
      time
  simp only at heated_is_a_wave
  rw [heated_is_a_wave]
  beta_reduce
  have fade_pos : 0 < Real.exp (-(frequency ^ 2 * time)) := Real.exp_pos _
  refine (abs_sub _ _).trans ?_
  have heated_part :
      |amplitude * Real.exp (-(frequency ^ 2 * time)) * Real.sin (frequency
          * input + phase)|
        ≤ |amplitude| * Real.exp (-(frequency ^ 2 * time)) := by
    rw [abs_mul, abs_mul, abs_of_pos fade_pos]
    exact mul_le_of_le_one_right (by positivity) (Real.abs_sin_le_one _)
  have label_part :
      |amplitude * Real.sin (frequency * data_input + phase)| ≤ |amplitude|
          := by
    rw [abs_mul]
    exact mul_le_of_le_one_right (abs_nonneg _) (Real.abs_sin_le_one _)
  linarith

/-- **With a tolerance of half a wavelength or more, that is reached.** There is
a data input at the top of the wave and an input within `tolerance` of it at
the bottom of the heated wave. So the worst error is `|amplitude| * (1 +
fade)`: it falls with time, and the best that heat can do is to flatten the
wave. -/
theorem heated_wave_reaches_the_amplitude_times_one_plus_the_fade_when_the_tolerance_is_long
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (tolerance : ℝ)
    (time : ℝ≥0)
    (frequency_ne_zero : frequency ≠ 0)
    (tolerance_is_at_least_half_a_wavelength : PI ≤ |frequency| * tolerance) :
    let wave         := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let heated_wave  := APPLY_HEAT time wave
    let fade         := Real.exp (-(frequency ^ 2 * time))
    ∃ data_input input,
      let input_is_near    : Prop := |input - data_input| ≤ tolerance
      let error_is_largest : Prop :=
        |heated_wave input - wave data_input| = |amplitude| * (1 + fade)
      input_is_near ∧ error_is_largest := by
  unfold_named_pieces
  have heated_is_a_wave := heat_keeps_a_wave_a_wave amplitude frequency phase
      time
  simp only at heated_is_a_wave
  rw [heated_is_a_wave]
  beta_reduce
  refine ⟨(PI / 2 - phase) / frequency, (PI / 2 - phase) / frequency
      + PI / frequency, ?_, ?_⟩
  · rw [add_sub_cancel_left, abs_div, abs_of_pos Real.pi_pos,
      div_le_iff₀ (abs_pos.mpr frequency_ne_zero)]
    linarith [mul_comm tolerance |frequency|]
  · have angle_at_data_input :
        frequency * ((PI / 2 - phase) / frequency) + phase = PI / 2 := by
      field_simp
      ring
    have half_a_turn : frequency * (PI / frequency) = PI := by
      rw [mul_div_assoc', mul_div_cancel_left₀ _ frequency_ne_zero]
    have angle_at_input :
        frequency * ((PI / 2 - phase) / frequency + PI / frequency) + phase
            = PI / 2 + PI := by
      rw [mul_add, half_a_turn]
      linarith [angle_at_data_input]
    rw [angle_at_data_input, angle_at_input, Real.sin_add, Real.sin_pi_div_two,
      Real.cos_pi_div_two, Real.sin_pi, Real.cos_pi]
    have top_to_bottom :
        amplitude * Real.exp (-(frequency ^ 2 * time)) * (1 * -1 + 0 * 0)
            - amplitude * 1
          = -(amplitude * (1 + Real.exp (-(frequency ^ 2 * time)))) := by
      ring
    rw [top_to_bottom, abs_neg, abs_mul,
      abs_of_pos (by positivity : 0 < 1 + Real.exp (-(frequency ^ 2 * time)))]

/-! ## 2. The best time of the bound of two waves, as a formula -/

/-- **The best time of the two-part bound of two waves.** One low wave, for
which the tolerance is short (`tolerance * |frequency| < 1`), and one high
wave, for which it is long. The low wave's bound rises with time and the high
wave's falls. Their sum is smallest at
`log(high_pull / low_pull) / (high_frequency² - low_frequency²)`, where a pull
is `|amplitude| * |1 - tolerance * |frequency|| * frequency²`: the size of the
slope in time of that wave's bound at time zero. -/
theorem two_wave_bound_is_smallest_at_a_time_with_a_formula
    (low_amplitude : ℝ)
    (high_amplitude : ℝ)
    (low_frequency : ℝ)
    (high_frequency : ℝ)
    (tolerance : ℝ)
    (low_amplitude_ne_zero : low_amplitude ≠ 0)
    (high_amplitude_ne_zero : high_amplitude ≠ 0)
    (low_frequency_ne_zero : low_frequency ≠ 0)
    (frequencies_are_ordered : |low_frequency| < |high_frequency|)
    (tolerance_is_short_for_the_low_wave : tolerance * |low_frequency| < 1)
    (tolerance_is_long_for_the_high_wave : 1 < tolerance * |high_frequency|) :
    let bound     := fun time : ℝ =>
      GET_WAVE_ROBUST_BOUND low_amplitude low_frequency tolerance time
        + GET_WAVE_ROBUST_BOUND high_amplitude high_frequency tolerance time
    let low_pull  := |low_amplitude| * (1 - tolerance * |low_frequency|)
        * low_frequency ^ 2
    let high_pull := |high_amplitude| * (tolerance * |high_frequency| - 1)
        * high_frequency ^ 2
    let best_time := Real.log (high_pull / low_pull) / (high_frequency ^ 2
        - low_frequency ^ 2)
    ∀ time, bound best_time ≤ bound time := by
  intro bound low_pull high_pull best_time time
  have low_rate_pos : 0 < low_frequency ^ 2 := by positivity
  have rates_are_ordered : low_frequency ^ 2 < high_frequency ^ 2 := by
    rw [← sq_abs low_frequency, ← sq_abs high_frequency]
    exact pow_lt_pow_left₀ frequencies_are_ordered (abs_nonneg _) two_ne_zero
  have high_rate_pos : 0 < high_frequency ^ 2 := low_rate_pos.trans
      rates_are_ordered
  have rate_gap_pos : 0 < high_frequency ^ 2 - low_frequency ^ 2 := by linarith
  set low_weight := |low_amplitude| * (1 - tolerance * |low_frequency|)
      with low_weight_def
  set high_weight := |high_amplitude| * (tolerance * |high_frequency| - 1)
      with high_weight_def
  have low_weight_pos : 0 < low_weight :=
    mul_pos (abs_pos.mpr low_amplitude_ne_zero) (by linarith)
  have high_weight_pos : 0 < high_weight :=
    mul_pos (abs_pos.mpr high_amplitude_ne_zero) (by linarith)
  have low_pull_pos : 0 < low_pull := mul_pos low_weight_pos low_rate_pos
  have high_pull_pos : 0 < high_pull := mul_pos high_weight_pos high_rate_pos
  -- the bound is a constant, less a low fade, plus a high fade
  have bound_at : ∀ any_time : ℝ,
      bound any_time
        = |low_amplitude| + |high_amplitude|
          - low_weight * Real.exp (-(low_frequency ^ 2 * any_time))
          + high_weight * Real.exp (-(high_frequency ^ 2 * any_time)) := by
    intro any_time
    show GET_WAVE_ROBUST_BOUND low_amplitude low_frequency tolerance any_time
        + GET_WAVE_ROBUST_BOUND high_amplitude high_frequency tolerance
            any_time = _
    rw [wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade,
      wave_bound_is_the_amplitude_plus_a_multiple_of_the_fade, low_weight_def,
          high_weight_def]
    ring
  set low_fade := Real.exp (-(low_frequency ^ 2 * best_time)) with low_fade_def
  set high_fade := Real.exp (-(high_frequency ^ 2 * best_time))
      with high_fade_def
  have low_fade_pos : 0 < low_fade := Real.exp_pos _
  have high_fade_pos : 0 < high_fade := Real.exp_pos _
  -- at the best time the two pulls balance
  have pulls_balance : low_pull * low_fade = high_pull * high_fade := by
    have gap_times_best_time :
        (high_frequency ^ 2 - low_frequency ^ 2) * best_time = Real.log
            (high_pull / low_pull) := by
      show (high_frequency ^ 2 - low_frequency ^ 2)
          * (Real.log (high_pull / low_pull) / (high_frequency ^ 2
              - low_frequency ^ 2)) = _
      field_simp
    have low_fade_from_high_fade : low_fade = high_fade
        * (high_pull / low_pull) := by
      rw [low_fade_def, high_fade_def, ← Real.exp_log (div_pos high_pull_pos
          low_pull_pos),
        ← gap_times_best_time, ← Real.exp_add]
      congr 1
      ring
    rw [low_fade_from_high_fade]
    field_simp
  -- move from the best time to any time: each fade is multiplied by a power of one number
  set step := Real.exp (-(low_frequency ^ 2 * (time - best_time))) with step_def
  have step_pos : 0 < step := Real.exp_pos _
  set ratio := high_frequency ^ 2 / low_frequency ^ 2 with ratio_def
  have ratio_at_least_one : 1 ≤ ratio := by
    rw [ratio_def, le_div_iff₀ low_rate_pos]
    linarith
  have low_fade_at_time : Real.exp (-(low_frequency ^ 2 * time)) = low_fade
      * step := by
    rw [low_fade_def, step_def, ← Real.exp_add]
    congr 1
    ring
  have high_fade_at_time : Real.exp (-(high_frequency ^ 2 * time)) = high_fade
      * step ^ ratio := by
    rw [high_fade_def, step_def, ← Real.exp_mul, ← Real.exp_add]
    congr 1
    rw [ratio_def]
    field_simp
    ring
  -- Bernoulli: a power of at least one lies above its tangent line at one
  have power_is_above_its_tangent : 1 + ratio * (step - 1) ≤ step ^ ratio := by
    have bernoulli := one_add_mul_self_le_rpow_one_add (s := step - 1)
        (by linarith) ratio_at_least_one
    rwa [add_sub_cancel] at bernoulli
  have high_part :
      high_weight * high_fade * (1 + ratio * (step - 1)) ≤ high_weight
          * high_fade * step ^ ratio :=
    mul_le_mul_of_nonneg_left power_is_above_its_tangent
      (mul_pos high_weight_pos high_fade_pos).le
  have tangent_slopes_agree : high_weight * high_fade * ratio = low_weight
      * low_fade := by
    have balance : low_weight * low_frequency ^ 2 * low_fade
        = high_weight * high_frequency ^ 2 * high_fade := pulls_balance
    rw [ratio_def]
    field_simp
    linarith
  rw [bound_at best_time, bound_at time, low_fade_at_time, high_fade_at_time]
  nlinarith [high_part, tangent_slopes_agree]

/-- **The example of the page.** Amplitudes 1 and 1, frequencies 0.5 and 5,
tolerance 1. The pulls are `0.5 * 0.25 = 0.125` and `4 * 25 = 100`, so the
two-part bound is smallest at `log(800) / 24.75`, which is 0.2701. -/
theorem two_waves_of_the_example_are_best_at_log_800_over_24_75 :
    let bound := fun time : ℝ =>
      GET_WAVE_ROBUST_BOUND 1 (1 / 2) 1 time + GET_WAVE_ROBUST_BOUND 1 5 1 time
    ∀ time, bound (Real.log 800 / (99 / 4)) ≤ bound time := by
  have general := two_wave_bound_is_smallest_at_a_time_with_a_formula 1 1
      (1 / 2) 5 1
    one_ne_zero one_ne_zero (by norm_num) (by norm_num [abs_of_pos])
    (by norm_num [abs_of_pos]) (by norm_num [abs_of_pos])
  simp only at general
  have best_time_of_the_example :
      Real.log (|(1 : ℝ)| * (1 * |(5 : ℝ)| - 1) * 5 ^ 2
          / (|(1 : ℝ)| * (1 - 1 * |(1 / 2 : ℝ)|) * (1 / 2) ^ 2))
        / (5 ^ 2 - (1 / 2 : ℝ) ^ 2)
      = Real.log 800 / (99 / 4) := by
    norm_num [abs_of_pos]
  rw [best_time_of_the_example] at general
  exact general

/-! ## 3. A sharper price for a curve with a bound and a slope limit -/

/-- The distance `slope_limit * |shift|`, cut off at `2 * bound`, has a finite
average under any bell curve. -/
lemma capped_distance_has_a_finite_average
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (variance : ℝ≥0) :
    Integrable (fun shift : ℝ => min ((slope_limit : ℝ) * |shift|) (2 * bound))
      (gaussianReal 0 variance) := by
  refine (integrable_const (2 * (bound : ℝ))).mono' ?_ (ae_of_all _ fun shift
      => ?_)
  · exact ((continuous_const.mul continuous_abs).min
      continuous_const).aestronglyMeasurable
  · have capped_is_not_negative : 0 ≤ min ((slope_limit : ℝ) * |shift|) (2
      * bound) :=
      le_min (by positivity) (by positivity)
    rw [Real.norm_eq_abs, abs_of_nonneg capped_is_not_negative]
    exact min_le_right _ _

/-- **Heat moves a curve with a bound and a slope limit by at most the average
capped distance.** At a shift the curve changes by at most `slope_limit *
|shift|`, and by at most `2 * bound`, so by at most the smaller of the two.
Heat averages that. -/
theorem heat_moves_a_bounded_curve_with_a_slope_limit_by_at_most_the_average_capped_distance
    (curve : RealFunction)
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (input : ℝ) :
    let heated_curve := APPLY_HEAT time curve
    let movement     := |heated_curve input - curve input|
    let ceiling      :=
      ∫ shift, min ((slope_limit : ℝ) * |shift|) (2 * bound) ∂(gaussianReal 0
          (2 * time))
    movement ≤ ceiling := by
  unfold_named_pieces
  have curve_is_integrable := curve_with_a_slope_limit_has_a_finite_average
    curve slope_limit slope_is_bounded (2 * time) input
  have centred : APPLY_HEAT time curve input - curve input
      = ∫ shift, (curve (input + shift) - curve input)
        ∂(gaussianReal 0 (2 * time)) := by
    unfold APPLY_HEAT
    rw [integral_sub curve_is_integrable (integrable_const _)]
    simp
  rw [centred, ← Real.norm_eq_abs]
  refine norm_integral_le_of_norm_le
    (capped_distance_has_a_finite_average bound slope_limit (2 * time))
    (ae_of_all _ fun shift => ?_)
  have gap := slope_is_bounded.dist_le_mul (input + shift) input
  rw [Real.dist_eq, Real.dist_eq] at gap
  simp only [add_sub_cancel_left] at gap
  rw [Real.norm_eq_abs]
  refine le_min gap ?_
  have here := curve_is_bounded (input + shift)
  have there := curve_is_bounded input
  calc |curve (input + shift) - curve input|
      ≤ |curve (input + shift)| + |curve input| := abs_sub _ _
    _ ≤ 2 * bound := by linarith

/-- **The bound is reached.** The cone cut off at the bound, `min(slope_limit *
|input|, 2 * bound) - bound`, is bounded by `bound`, has slope at most
`slope_limit`, and heat raises its tip by exactly the average capped
distance. -/
theorem heat_moves_the_clipped_cone_by_exactly_that_much
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0) :
    let clipped_cone := fun input : ℝ =>
      min ((slope_limit : ℝ) * |input|) (2 * bound) - bound
    let heated_cone  := APPLY_HEAT time clipped_cone
    let movement     := heated_cone 0 - clipped_cone 0
    let ceiling      :=
      ∫ shift, min ((slope_limit : ℝ) * |shift|) (2 * bound) ∂(gaussianReal 0
          (2 * time))
    let is_bounded      : Prop := ∀ input, |clipped_cone input| ≤ bound
    let has_the_slope   : Prop := LipschitzWith slope_limit clipped_cone
    let cost_is_reached : Prop := movement = ceiling
    is_bounded ∧ has_the_slope ∧ cost_is_reached := by
  unfold_named_pieces
  refine ⟨fun input => ?_, ?_, ?_⟩
  · have capped_is_not_negative : 0 ≤ min ((slope_limit : ℝ) * |input|) (2
      * bound) :=
      le_min (by positivity) (by positivity)
    have capped_is_at_most : min ((slope_limit : ℝ) * |input|) (2 * bound) ≤ 2
        * bound :=
      min_le_right _ _
    rw [abs_le]
    constructor <;> linarith
  · refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
    rw [Real.dist_eq, Real.dist_eq]
    have without_the_shift :
        min ((slope_limit : ℝ) * |input|) (2 * bound) - bound
          - (min ((slope_limit : ℝ) * |other_input|) (2 * bound) - bound)
        = min ((slope_limit : ℝ) * |input|) (2 * bound)
          - min ((slope_limit : ℝ) * |other_input|) (2 * bound) := by
      ring
    rw [without_the_shift]
    refine (abs_min_sub_min_le_max _ _ _ _).trans ?_
    rw [sub_self, abs_zero, max_eq_left (abs_nonneg _), ← mul_sub, abs_mul,
      abs_of_nonneg (NNReal.coe_nonneg slope_limit)]
    exact mul_le_mul_of_nonneg_left (abs_abs_sub_abs_le_abs_sub _ _)
        (NNReal.coe_nonneg _)
  · unfold APPLY_HEAT
    simp only [zero_add, abs_zero, mul_zero]
    have tip_is_at_the_bottom : min (0 : ℝ) (2 * (bound : ℝ)) = 0 :=
      min_eq_left (by positivity)
    rw [tip_is_at_the_bottom,
      integral_sub (capped_distance_has_a_finite_average bound slope_limit (2
          * time))
        (integrable_const _)]
    simp

/-- **The new bound is never above the old one.** The average capped distance
is at most `min(slope_limit * sqrt(4 * time / π), 2 * bound)`, the error bound
of `HeatSandwich.lean`. -/
theorem average_capped_distance_is_at_most_the_old_error_bound
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time) :
    ∫ shift, min ((slope_limit : ℝ) * |shift|) (2 * bound) ∂(gaussianReal 0 (2
        * time))
      ≤ GET_ERROR_AFTER_HEAT bound slope_limit time := by
  unfold GET_ERROR_AFTER_HEAT
  have distance_is_integrable : Integrable (fun shift : ℝ => |shift|)
      (gaussianReal 0 (2 * time)) :=
    (memLp_id_gaussianReal' (μ := 0) (v := 2 * time) 1
      ENNReal.one_ne_top).integrable le_rfl |>.norm
  have capped_is_integrable := capped_distance_has_a_finite_average bound
      slope_limit (2 * time)
  refine le_min ?_ ?_
  · rw [← average_distance_under_the_heat_bell_is_root_four_time_over_pi time
      time_pos,
      ← integral_const_mul]
    exact integral_mono capped_is_integrable (distance_is_integrable.const_mul
        _)
      fun shift => min_le_left _ _
  · have at_most_the_cap :=
      integral_mono capped_is_integrable (integrable_const (2 * (bound : ℝ)))
        fun shift => min_le_right _ _
    simpa using at_most_the_cap

/-! ## 4. A series of waves without end -/

/-- **Heat keeps a series of waves a series of faded waves.** If the sizes of
the amplitudes have a finite sum, heat of the series is the series of the
heated waves: each wave keeps its frequency and phase and is multiplied by its
own fade. The fractal curves of the chapter on sums of waves are such series. -/
theorem heat_keeps_a_summable_series_of_waves_a_series_of_faded_waves
    (amplitudes : ℕ → ℝ)
    (frequencies : ℕ → ℝ)
    (phases : ℕ → ℝ)
    (amplitudes_are_summable : Summable fun wave => |amplitudes wave|)
    (time : ℝ≥0)
    (input : ℝ) :
    let series       := fun input : ℝ =>
      ∑' wave, amplitudes wave * Real.sin (frequencies wave * input
          + phases wave)
    let faded_series := fun input : ℝ =>
      ∑' wave, amplitudes wave * Real.exp (-(frequencies wave ^ 2 * time))
        * Real.sin (frequencies wave * input + phases wave)
    APPLY_HEAT time series input = faded_series input := by
  unfold_named_pieces
  unfold APPLY_HEAT
  have each_wave_is_integrable : ∀ wave,
      Integrable (fun shift : ℝ =>
        amplitudes wave * Real.sin (frequencies wave * (input + shift)
            + phases wave))
        (gaussianReal 0 (2 * time)) := by
    intro wave
    refine (integrable_const |amplitudes wave|).mono' ?_ (ae_of_all _ fun shift
        => ?_)
    · exact (by fun_prop : Continuous fun shift : ℝ =>
        amplitudes wave * Real.sin (frequencies wave * (input + shift)
            + phases wave)
        ).aestronglyMeasurable
    · rw [Real.norm_eq_abs, abs_mul]
      exact mul_le_of_le_one_right (abs_nonneg _) (Real.abs_sin_le_one _)
  have sizes_are_summable : Summable fun wave =>
      ∫ shift, ‖amplitudes wave
        * Real.sin (frequencies wave * (input + shift) + phases wave)‖
        ∂(gaussianReal 0 (2 * time)) := by
    refine Summable.of_nonneg_of_le (fun wave => integral_nonneg fun shift =>
        norm_nonneg _)
      (fun wave => ?_) amplitudes_are_summable
    have at_most_the_amplitude :=
      integral_mono (each_wave_is_integrable wave).norm (integrable_const
          |amplitudes wave|)
        fun shift => by
          rw [Real.norm_eq_abs, abs_mul]
          exact mul_le_of_le_one_right (abs_nonneg _) (Real.abs_sin_le_one _)
    simpa using at_most_the_amplitude
  rw [← integral_tsum_of_summable_integral_norm each_wave_is_integrable
      sizes_are_summable]
  refine tsum_congr fun wave => ?_
  have heated_is_a_wave :=
    heat_keeps_a_wave_a_wave (amplitudes wave) (frequencies wave) (phases wave)
        time
  simp only at heated_is_a_wave
  have at_this_input := congrFun heated_is_a_wave input
  unfold APPLY_HEAT at at_this_input
  exact at_this_input

/-- **The heated series has a slope limit.** A series of waves whose amplitudes
have a finite sum of sizes `total` may have no slope limit at all. After heat
for any positive time its slope is at most `total / sqrt(π * time)`. -/
theorem heated_series_of_waves_has_a_slope_limit
    (amplitudes : ℕ → ℝ)
    (frequencies : ℕ → ℝ)
    (phases : ℕ → ℝ)
    (amplitudes_are_summable : Summable fun wave => |amplitudes wave|)
    (time : ℝ≥0)
    (time_pos : 0 < time) :
    let series        := fun input : ℝ =>
      ∑' wave, amplitudes wave * Real.sin (frequencies wave * input
          + phases wave)
    let total         : ℝ≥0 := Real.toNNReal (∑' wave, |amplitudes wave|)
    let slope_limit   : ℝ≥0 := Real.toNNReal (total / Real.sqrt (PI * time))
    let heated_series := APPLY_HEAT time series
    LipschitzWith slope_limit heated_series := by
  unfold_named_pieces
  have term_is_at_most_its_amplitude : ∀ wave (input : ℝ),
      ‖amplitudes wave * Real.sin (frequencies wave * input + phases wave)‖
        ≤ |amplitudes wave| := by
    intro wave input
    rw [Real.norm_eq_abs, abs_mul]
    exact mul_le_of_le_one_right (abs_nonneg _) (Real.abs_sin_le_one _)
  have series_is_continuous : Continuous fun input : ℝ =>
      ∑' wave, amplitudes wave * Real.sin (frequencies wave * input
          + phases wave) :=
    continuous_tsum (fun wave => by fun_prop) amplitudes_are_summable
      term_is_at_most_its_amplitude
  have total_is_not_negative : 0 ≤ ∑' wave, |amplitudes wave| :=
    tsum_nonneg fun wave => abs_nonneg _
  have series_is_bounded : ∀ input : ℝ,
      |∑' wave, amplitudes wave * Real.sin (frequencies wave * input
          + phases wave)|
        ≤ (Real.toNNReal (∑' wave, |amplitudes wave|) : ℝ) := by
    intro input
    rw [Real.coe_toNNReal _ total_is_not_negative, ← Real.norm_eq_abs]
    have terms_are_summable : Summable fun wave =>
        ‖amplitudes wave * Real.sin (frequencies wave * input + phases wave)‖ :=
      Summable.of_nonneg_of_le (fun wave => norm_nonneg _)
        (fun wave => term_is_at_most_its_amplitude wave input)
            amplitudes_are_summable
    exact (norm_tsum_le_tsum_norm terms_are_summable).trans
      (terms_are_summable.tsum_le_tsum
        (fun wave => term_is_at_most_its_amplitude wave input)
            amplitudes_are_summable)
  exact heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time _
    (Real.toNNReal (∑' wave, |amplitudes wave|)) time time_pos
    series_is_continuous.measurable series_is_bounded

/-! ## 5. The charge of noise at a kink -/

/-- **At the tip of a cone the charge of noise is `1 - 2 / π` of the ceiling.**
The ceiling `slope_limit² * noise_spread²` is reached by a line
(`noise_charge_of_a_line_is_slope_squared_times_spread_squared`). At the tip of
the cone `slope_limit * |input|` the noisy output is `slope_limit * |shift|`,
whose average square is `slope_limit² * noise_spread²` and whose average is
`slope_limit * noise_spread * sqrt(2 / π)`. -/
theorem noise_charge_at_the_tip_of_a_cone_is_one_minus_two_over_pi_of_the_ceiling
    (slope_limit : ℝ≥0)
    (noise_spread : ℝ≥0)
    (noise_spread_pos : 0 < noise_spread) :
    let noise        := gaussianReal 0 (noise_spread ^ 2)
    let cone         := fun input : ℝ => (slope_limit : ℝ) * |input|
    let noisy_output := fun shift : ℝ => cone (0 + shift)
    let charge       := variance noisy_output noise
    let ceiling      := (slope_limit : ℝ) ^ 2 * (noise_spread : ℝ) ^ 2
    charge = (1 - 2 / PI) * ceiling := by
  unfold_named_pieces
  simp only [zero_add]
  have output_is_square_integrable :
      MemLp (fun shift : ℝ => (slope_limit : ℝ) * |shift|) 2
        (gaussianReal 0 (noise_spread ^ 2)) :=
    (memLp_id_gaussianReal (μ := 0) (v := noise_spread ^ 2) 2).norm.const_mul
      (slope_limit : ℝ)
  rw [variance_eq_sub output_is_square_integrable]
  simp only [Pi.pow_apply]
  have average_square :
      ∫ shift, ((slope_limit : ℝ) * |shift|) ^ 2 ∂(gaussianReal 0 (noise_spread
          ^ 2))
        = (slope_limit : ℝ) ^ 2 * (noise_spread : ℝ) ^ 2 := by
    have square_of_the_output : ∀ shift : ℝ,
        ((slope_limit : ℝ) * |shift|) ^ 2 = (slope_limit : ℝ) ^ 2 * shift ^ 2 :=
      fun shift => by rw [mul_pow, sq_abs]
    simp only [square_of_the_output]
    rw [integral_const_mul, average_square_under_a_bell_curve_is_the_variance,
      NNReal.coe_pow]
  have average :
      ∫ shift, (slope_limit : ℝ) * |shift| ∂(gaussianReal 0 (noise_spread ^ 2))
        = slope_limit * Real.sqrt (2 * (noise_spread : ℝ) ^ 2 / PI) := by
    rw [integral_const_mul]
    have time_fits : (2 * (noise_spread ^ 2 / 2) : ℝ≥0) = noise_spread ^ 2 := by
      rw [mul_div_cancel₀ _ two_ne_zero]
    have formula
        := average_distance_under_the_heat_bell_is_root_four_time_over_pi
      (noise_spread ^ 2 / 2) (div_pos (pow_pos noise_spread_pos 2) two_pos)
    simp only at formula
    rw [time_fits] at formula
    rw [formula]
    congr 2
    push_cast
    ring
  rw [average_square, average, mul_pow, Real.sq_sqrt (by positivity)]
  ring

end SquigglyLine
