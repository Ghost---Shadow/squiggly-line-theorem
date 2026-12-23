/-
A denoiser that runs heat backwards.

`book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md`
has the pictures, the numbers and the measurements. The plain English of every
proof is here.

Add noise from a bell curve to the points of a data set. Whatever you measure
on the noisy points is the heated version of what you would measure on the
clean ones (the definition of `APPLY_HEAT` says exactly this). A denoiser takes
a noisy point back towards where it came from. The question of the page: is
that heat run backwards?

**It is not.** Two things are proved, and they pull apart.

*Heat cannot be run backwards on a curve.* Heat multiplies a wave by
`exp(-frequency² * time)`, so undoing it multiplies by
`exp(frequency² * time)`. Take a wave of amplitude `exp(frequency² * time)`.
Heat turns it into a wave of amplitude one.
So two curves that are within one of each other after heat can have been any
distance apart before it: nothing with a slope limit undoes heat. The squeeze
moves this cliff. Squeezing a curve by a factor and heating it is heating it
for the factor squared times as long and then squeezing it, so the squeeze and
the heat time are one dial.

*The ideal denoiser does something else, and it is tame.* It returns the
average of the training examples, each weighted by how likely it is to be the
clean one. On the line:

* Its pull on a noisy point, over the noise squared, is the slope of the log
  of the density of the noisy points (Tweedie's formula).
* Its slope is the weighted spread of the examples over the noise squared. So
  the error that no denoiser can remove is the noise squared times the slope
  of the ideal denoiser: the denoiser is steep exactly where it cannot know.
* It keeps the order of its inputs, and its slope is at most half the width of
  the data over the noise, squared. Two examples reach that slope at the point
  half way between them, where the denoiser is `half_gap * tanh(half_gap *
  input / noise²)`.
* At low noise it returns the nearest training example, up to an error that is
  exponentially small in one over the noise squared. It copies the data set.
* Only the ratio of the gaps to the noise counts: scale the examples, the
  input and the noise by one factor and the output scales by that factor.
* For two examples, lowering the noise by a factor is squeezing the denoiser
  by the factor squared. So every theorem about a squeezed model applies: the
  smallest change of the input that changes the answer is divided by the
  factor squared, exactly.
* Unlike the squeeze of the theorem for sines, this squeeze is not free of
  charge in the loss, and not without gain. For two examples the least
  possible error at a noisy input is `half_gap²` minus the output squared.
  Half way between the examples it is `half_gap²` at every noise level. At
  every other input less noise means a strictly lower least error.

*The price for a network.* A model with a slope limit cannot rise as fast as
a steeper target, and it misses the target by at least half of the shortfall.
For two examples the shortfall is `2 * half_gap * tanh(half_gap * reach /
noise²) - slope_limit * 2 * reach` at the inputs `-reach` and `reach`.

Definitions:

| Name           | Meaning                                                       |
|----------------|---------------------------------------------------------------|
| `GET_BELL_SUM` | the sum of one bell per example: the density of the noisy points, up to a constant factor |

Theorems:

* Heat and the squeeze:
  `heat_after_a_squeeze_is_a_squeeze_after_heat_for_the_squeeze_squared_times_as_long`.
* Heat backwards on a curve:
  `heat_turns_the_wave_grown_by_exp_frequency_squared_time_back_into_the_wave`,
  `two_curves_within_one_after_heat_can_be_any_distance_apart_before_it`,
  `noise_on_the_points_fades_every_wave_measured_on_them`.
* The ideal denoiser on the line:
  `ideal_denoiser_on_the_line_is_a_ratio_of_two_sums`,
  `log_of_the_bell_sum_has_the_slope_of_the_pull_of_the_ideal_denoiser_over_noise_squared`,
  `ideal_denoiser_is_the_input_plus_noise_squared_times_the_slope_of_the_log_density`,
  `ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared`,
  `error_no_denoiser_removes_is_noise_squared_times_the_slope_of_the_ideal_denoiser`,
  `ideal_denoiser_on_the_line_keeps_the_order_of_its_inputs`,
  `ideal_denoiser_slope_is_at_most_half_the_width_over_the_noise_squared`,
  `two_examples_reach_that_slope_at_the_point_half_way`,
  `ideal_denoiser_of_two_examples_is_a_tanh`.
* The noise level is a squeeze:
  `lowering_the_noise_squeezes_the_denoiser_of_two_examples_by_the_factor_squared`,
  `lowering_the_noise_divides_the_smallest_move_of_the_denoiser_of_two_examples`.
* The error is not flat in the noise:
  `least_error_of_two_examples_is_half_gap_squared_minus_the_output_squared`,
  `less_noise_means_a_lower_least_error_for_two_examples_away_from_the_point_half_way`.
* Any number of dimensions:
  `scaling_the_examples_the_input_and_the_noise_scales_the_ideal_denoiser`,
  `ideal_denoiser_at_low_noise_returns_the_nearest_example`.
* The price for a network:
  `a_model_with_a_slope_limit_misses_a_steeper_target_by_half_the_shortfall`,
  `a_model_with_a_slope_limit_misses_the_ideal_denoiser_of_two_examples`.
-/
import «connection-to-heat-and-smoothing».heat.HeatFourClaims
import «the-squiggly-line-theorem».«any-function».SqueezeRobustness
import «connection-to-transformers».«test-time-compute».Averaging
import «fundamentals-attention».«attention-one-step-of-training».HardChoices
import «connection-to-similarity-and-counting».counting.Counting
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.SpecialFunctions.Artanh

namespace SquigglyLine

open MeasureTheory ProbabilityTheory NNReal

/-! ### Heat and the squeeze are one dial -/

/-- **Squeeze, then heat.** Heating a curve squeezed by `squeeze_factor` for
`time` is heating the curve for `squeeze_factor² * time` and then squeezing
it. A squeezed curve has shorter waves, and heat removes short waves sooner.

The proof changes the variable of the average: a shift of the squeezed input
is a shift `squeeze_factor` times as large of the input of the curve, and a
bell curve stretched by `squeeze_factor` is the bell curve of
`squeeze_factor²` times the variance. -/
theorem heat_after_a_squeeze_is_a_squeeze_after_heat_for_the_squeeze_squared_times_as_long
    (squeeze_factor : ℝ)
    (time : ℝ≥0)
    (curve : RealFunction)
    (squeeze_factor_ne_zero : squeeze_factor ≠ 0) :
    let factor_squared : ℝ≥0 := ⟨squeeze_factor ^ 2, sq_nonneg squeeze_factor⟩
    let longer_time := factor_squared * time                 -- `squeeze_factor² * time`
    let heated_longer := APPLY_HEAT longer_time curve
    let squeezed_then_heated := APPLY_HEAT time (COMPRESS squeeze_factor curve)
    let heated_then_squeezed := COMPRESS squeeze_factor heated_longer
    squeezed_then_heated = heated_then_squeezed := by
  unfold_named_pieces
  funext input
  simp only [APPLY_HEAT, COMPRESS, smul_eq_mul]
  -- a bell curve stretched by the factor is the bell curve of the longer time
  have stretched_bell :
      (gaussianReal 0 (2 * time)).map (squeeze_factor * ·)
        = gaussianReal 0
            (2 * (⟨squeeze_factor ^ 2, sq_nonneg squeeze_factor⟩ * time)) := by
    rw [gaussianReal_map_const_mul, mul_zero]
    congr 1
    exact mul_left_comm _ _ _
  rw [← stretched_bell]
  have stretch_is_an_equivalence :
      (gaussianReal 0 (2 * time)).map (squeeze_factor * ·)
        = (gaussianReal 0 (2 * time)).map
            (MeasurableEquiv.mulLeft₀ squeeze_factor
              squeeze_factor_ne_zero) := rfl
  rw [stretch_is_an_equivalence, integral_map_equiv]
  simp only [MeasurableEquiv.coe_mulLeft₀, mul_add]

/-! ### Heat backwards on a curve -/

/-- **Heat backwards on one wave.** The curve that heat for `time` turns into
the wave `amplitude * sin(frequency * input + phase)` is that wave times
`exp(frequency² * time)`. Undoing heat multiplies a wave by a factor that
grows with the square of its frequency. -/
theorem heat_turns_the_wave_grown_by_exp_frequency_squared_time_back_into_the_wave
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (time : ℝ≥0) :
    let wave        := fun input : ℝ =>
      amplitude * Real.sin (frequency * input + phase)
    let growth      := Real.exp (frequency ^ 2 * time)  -- one over the fade
    let grown_wave  := fun input : ℝ =>
      amplitude * growth * Real.sin (frequency * input + phase)
    let heated_grown_wave := APPLY_HEAT time grown_wave
    heated_grown_wave = wave := by
  unfold_named_pieces
  have heat_fades_the_grown_wave :
      APPLY_HEAT time (fun input : ℝ =>
          amplitude * Real.exp (frequency ^ 2 * time)
            * Real.sin (frequency * input + phase))
        = fun input : ℝ =>
          amplitude * Real.exp (frequency ^ 2 * time)
            * Real.exp (-(frequency ^ 2 * time))
            * Real.sin (frequency * input + phase) :=
    heat_keeps_a_wave_a_wave (amplitude * Real.exp (frequency ^ 2 * time))
      frequency phase time
  rw [heat_fades_the_grown_wave]
  funext input
  rw [mul_assoc amplitude, ← Real.exp_add, add_neg_cancel, Real.exp_zero,
    mul_one]

/-- **Nothing with a slope limit undoes heat.** Fix a heat time greater than
zero and any distance. There are two curves that are within one of each other
at every input after heat, and that distance apart at some input before it.
So a map from the heated curve back to the curve would have to turn a change
of one into a change of any size.

The two curves are a wave of a high frequency, grown by `exp(frequency² *
time)`, and the flat curve at zero. -/
theorem two_curves_within_one_after_heat_can_be_any_distance_apart_before_it
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (distance : ℝ) :
    let heat := APPLY_HEAT time
    let close_after_heat := fun curve other_curve : RealFunction =>
      ∀ any_input, |heat curve any_input - heat other_curve any_input| ≤ 1
    let far_apart_before := fun (curve other_curve : RealFunction) (input : ℝ) =>
      distance < |curve input - other_curve input|
    ∃ curve other_curve : RealFunction, ∃ input : ℝ,
      close_after_heat curve other_curve
        ∧ far_apart_before curve other_curve input := by
  unfold_named_pieces
  have time_real_pos : (0 : ℝ) < time := by exact_mod_cast time_pos
  -- a frequency at least one, with `frequency * time` above the distance
  let frequency : ℝ := (|distance| + 1) / time + 1
  have frequency_at_least_one : 1 ≤ frequency :=
    le_add_of_nonneg_left (div_nonneg (by positivity) time_real_pos.le)
  have frequency_times_time : frequency * time = |distance| + 1 + time := by
    simp only [frequency]
    field_simp
  have exponent_is_above_the_distance : distance < frequency ^ 2 * time := by
    have square_is_at_least_the_frequency : frequency ≤ frequency ^ 2 := by
      nlinarith
    have times_time_too : frequency * time ≤ frequency ^ 2 * time :=
      mul_le_mul_of_nonneg_right square_is_at_least_the_frequency
        time_real_pos.le
    have distance_is_at_most_its_size : distance ≤ |distance| :=
      le_abs_self distance
    linarith
  -- the two curves: a grown wave that peaks at zero, and the flat curve
  refine ⟨fun input => 1 * Real.exp (frequency ^ 2 * time)
            * Real.sin (frequency * input + PI / 2),
          fun _ => 0, 0, ?_, ?_⟩
  · intro any_input
    have heated_is_the_wave :
        APPLY_HEAT time (fun input : ℝ => 1 * Real.exp (frequency ^ 2 * time)
            * Real.sin (frequency * input + PI / 2))
          = fun input : ℝ => 1 * Real.sin (frequency * input + PI / 2) :=
      heat_turns_the_wave_grown_by_exp_frequency_squared_time_back_into_the_wave
        1 frequency (PI / 2) time
    have heated_flat_is_flat : APPLY_HEAT time (fun _ => 0) any_input = 0 := by
      simp [APPLY_HEAT]
    rw [heated_is_the_wave, heated_flat_is_flat]
    simp only [sub_zero, one_mul]
    exact Real.abs_sin_le_one _
  · simp only [mul_zero, zero_add, Real.sin_pi_div_two, sub_zero, one_mul,
      mul_one]
    rw [abs_of_pos (Real.exp_pos _)]
    have exp_is_above_its_exponent :
        frequency ^ 2 * time + 1 ≤ Real.exp (frequency ^ 2 * time) :=
      Real.add_one_le_exp _
    linarith

/-- **Noise on the points is heat on what you measure.** Measure a wave on a
data set by averaging it over the points. Add noise of variance `2 * time` to
every point and the measured wave is the clean one times the fade
`exp(-frequency² * time)`. This is the sense in which the density of the noisy
points is the heated density of the clean ones: every wave in it has faded. -/
theorem noise_on_the_points_fades_every_wave_measured_on_them
    {Examples : Type*} [Fintype Examples]
    (examples : Examples → ℝ)
    (amplitude : ℝ)
    (frequency : ℝ)
    (phase : ℝ)
    (time : ℝ≥0) :
    let angle := fun input : ℝ => frequency * input + phase
    let wave := fun input : ℝ => amplitude * Real.sin (angle input)
    let fade := Real.exp (-(frequency ^ 2 * time))
    let clean_measure := ∑ i, wave (examples i)
    let noisy_measure :=
      ∑ i, ∫ noise, wave (examples i + noise) ∂(gaussianReal 0 (2 * time))  -- the average over the noise
    noisy_measure = fade * clean_measure := by
  unfold_named_pieces
  have heated_wave_is_faded :
      APPLY_HEAT time (fun input : ℝ =>
          amplitude * Real.sin (frequency * input + phase))
        = fun input : ℝ =>
          amplitude * Real.exp (-(frequency ^ 2 * time))
            * Real.sin (frequency * input + phase) :=
    heat_keeps_a_wave_a_wave amplitude frequency phase time
  have each_point (i : Examples) :
      ∫ noise, amplitude * Real.sin (frequency * (examples i + noise) + phase)
          ∂(gaussianReal 0 (2 * time))
        = Real.exp (-(frequency ^ 2 * time))
          * (amplitude * Real.sin (frequency * examples i + phase)) := by
    have at_the_point := congrFun heated_wave_is_faded (examples i)
    simp only [APPLY_HEAT] at at_the_point
    rw [at_the_point]
    ring
  rw [Finset.sum_congr rfl fun i _ => each_point i, ← Finset.mul_sum]

/-! ### The ideal denoiser on the line -/

section OnTheLine

variable {Examples : Type*} [Fintype Examples]

/-- The sum of one bell per example, each of width `noise_level`, at
`noisy_input`. Divided by the number of examples and by
`sqrt(2 * pi) * noise_level` it is the density of the noisy points.
Python:
`np.exp(-(noisy_input - examples) ** 2 / (2 * noise_level ** 2)).sum()`. -/
noncomputable def GET_BELL_SUM
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ) : ℝ :=
  ∑ i, Real.exp (-(noisy_input - examples i) ^ 2 / (2 * noise_level ^ 2))

/-- The bell sum is greater than zero. -/
lemma bell_sum_is_greater_than_zero [Nonempty Examples]
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ) :
    0 < GET_BELL_SUM noise_level examples noisy_input :=
  Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty

/-- The slope of one bell: the bell times the offset of its centre from the
input, over the noise squared. -/
lemma one_bell_has_the_slope_of_the_bell_times_the_offset_over_noise_squared
    (noise_level : ℝ)
    (example_point : ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let bell  := fun input : ℝ =>
      Real.exp (-(input - example_point) ^ 2 / (2 * noise_level ^ 2))
    let offset := (example_point - noisy_input) / noise_level ^ 2
    let slope := bell noisy_input * offset
    HasDerivAt bell slope noisy_input := by
  unfold_named_pieces
  have exponent_has_slope :
      HasDerivAt
        (fun input : ℝ => -(input - example_point) ^ 2 / (2 * noise_level ^ 2))
        ((example_point - noisy_input) / noise_level ^ 2) noisy_input := by
    have square_has_slope :
        HasDerivAt (fun input : ℝ => (input - example_point) ^ 2)
          (2 * (noisy_input - example_point)) noisy_input := by
      have power_rule :=
        ((hasDerivAt_id' noisy_input).sub_const example_point).fun_pow 2
      simpa using power_rule
    have scaled := (square_has_slope.neg).div_const (2 * noise_level ^ 2)
    convert scaled using 1
    field_simp
    ring
  exact exponent_has_slope.exp

/-- On the line the ideal denoiser is a ratio of two sums: the examples summed
with their bells, over the bell sum. -/
theorem ideal_denoiser_on_the_line_is_a_ratio_of_two_sums
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ) :
    let exponent := fun i =>
      -(noisy_input - examples i) ^ 2 / (2 * noise_level ^ 2)
    let bell := fun i => Real.exp (exponent i)
    let weighted_sum := ∑ i, bell i * examples i
    let bell_sum := GET_BELL_SUM noise_level examples noisy_input
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let ratio    := weighted_sum / bell_sum
    denoised = ratio := by
  unfold_named_pieces
  simp only [DENOISE_IDEALLY, ATTEND, APPLY_SOFTMAX, GET_BELL_SUM, smul_eq_mul,
    Real.norm_eq_abs, sq_abs, Finset.sum_div]
  exact Finset.sum_congr rfl fun i _ => by ring

variable [Nonempty Examples]

/-- **Tweedie's formula, as a slope.** The log of the bell sum has the slope
`(denoised - noisy_input) / noise_level²` at `noisy_input`: the pull of the
ideal denoiser on the noisy point, over the noise squared.

The slope of a log is the slope over the value. The slope of the bell sum is
each bell times its offset over the noise squared, and the bells over the bell
sum are the shares of the ideal denoiser. -/
theorem log_of_the_bell_sum_has_the_slope_of_the_pull_of_the_ideal_denoiser_over_noise_squared
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let log_density := fun input : ℝ =>
      Real.log (GET_BELL_SUM noise_level examples input)
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let pull_over_noise_squared := (denoised - noisy_input) / noise_level ^ 2
    HasDerivAt log_density pull_over_noise_squared noisy_input := by
  unfold_named_pieces
  have bell_sum_pos :=
    bell_sum_is_greater_than_zero noise_level examples noisy_input
  have bell_sum_has_slope :
      HasDerivAt (fun input : ℝ => GET_BELL_SUM noise_level examples input)
        (∑ i, Real.exp (-(noisy_input - examples i) ^ 2 / (2 * noise_level ^ 2))
          * ((examples i - noisy_input) / noise_level ^ 2)) noisy_input := by
    simp only [GET_BELL_SUM]
    exact HasDerivAt.fun_sum fun i _ =>
      one_bell_has_the_slope_of_the_bell_times_the_offset_over_noise_squared
        noise_level (examples i) noisy_input noise_level_ne_zero
  have log_has_slope := bell_sum_has_slope.log bell_sum_pos.ne'
  convert log_has_slope using 1
  rw [ideal_denoiser_on_the_line_is_a_ratio_of_two_sums noise_level examples
    noisy_input]
  have offsets_sum :
      ∑ i, Real.exp (-(noisy_input - examples i) ^ 2 / (2 * noise_level ^ 2))
          * ((examples i - noisy_input) / noise_level ^ 2)
        = ((∑ i,
              Real.exp (-(noisy_input - examples i) ^ 2 / (2 * noise_level ^ 2))
              * examples i)
            - noisy_input * GET_BELL_SUM noise_level examples noisy_input)
          / noise_level ^ 2 := by
    simp only [GET_BELL_SUM, Finset.mul_sum, ← Finset.sum_sub_distrib,
      Finset.sum_div]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [offsets_sum]
  field_simp

/-- **Tweedie's formula.** The ideal denoiser is the noisy input plus the
noise squared times the slope of the log of the density of the noisy points
(the score). -/
theorem ideal_denoiser_is_the_input_plus_noise_squared_times_the_slope_of_the_log_density
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let log_density := fun input : ℝ =>
      Real.log (GET_BELL_SUM noise_level examples input)
    let score    := deriv log_density noisy_input
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    denoised = noisy_input + noise_level ^ 2 * score := by
  unfold_named_pieces
  rw [(log_of_the_bell_sum_has_the_slope_of_the_pull_of_the_ideal_denoiser_over_noise_squared
    noise_level examples noisy_input
    noise_level_ne_zero).deriv]
  field_simp
  ring

/-- **The slope of the ideal denoiser is the spread over the noise squared.**
The spread is the weighted squared distance of the examples from the output,
with the shares of the denoiser as weights. Where the shares sit on one
example the spread is near zero and the denoiser is flat. Where two examples
share the weight the spread is large and the denoiser is steep.

The proof takes the slope of the ratio of the two sums. -/
theorem ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let scores := fun j =>
      -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)
    let shares := APPLY_SOFTMAX scores               -- how likely each example is to be the clean one
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let spread   := ∑ i, shares i * (examples i - denoised) ^ 2
    let denoiser := DENOISE_IDEALLY noise_level examples
    HasDerivAt denoiser (spread / noise_level ^ 2) noisy_input := by
  unfold_named_pieces
  -- the three sums the slope is made of
  set bell : Examples → ℝ := fun i =>
    Real.exp (-(noisy_input - examples i) ^ 2 / (2 * noise_level ^ 2))
    with bell_def
  set bell_sum : ℝ := ∑ i, bell i with bell_sum_def
  set first_sum : ℝ := ∑ i, bell i * examples i with first_sum_def
  set second_sum : ℝ := ∑ i, bell i * examples i ^ 2 with second_sum_def
  have bell_sum_pos : 0 < bell_sum :=
    bell_sum_is_greater_than_zero noise_level examples noisy_input
  have denoiser_is_a_ratio :
      DENOISE_IDEALLY noise_level examples
        = fun input : ℝ =>
          (∑ i,
              Real.exp (-(input - examples i) ^ 2 / (2 * noise_level ^ 2))
                * examples i)
            / ∑ i,
              Real.exp (-(input - examples i) ^ 2 / (2 * noise_level ^ 2)) := by
    funext input
    exact ideal_denoiser_on_the_line_is_a_ratio_of_two_sums noise_level
      examples input
  have top_has_slope :
      HasDerivAt (fun input : ℝ =>
          ∑ i, Real.exp (-(input - examples i) ^ 2 / (2 * noise_level ^ 2))
            * examples i)
        ((second_sum - noisy_input * first_sum) / noise_level ^ 2)
        noisy_input := by
    have term_by_term :=
      HasDerivAt.fun_sum (u := Finset.univ) fun i (_ : i ∈ Finset.univ) =>
        (one_bell_has_the_slope_of_the_bell_times_the_offset_over_noise_squared
          noise_level (examples i) noisy_input noise_level_ne_zero).mul_const
          (examples i)
    convert term_by_term using 1
    simp only [second_sum_def, first_sum_def, bell_def, Finset.mul_sum,
      ← Finset.sum_sub_distrib, Finset.sum_div]
    exact Finset.sum_congr rfl fun i _ => by ring
  have bottom_has_slope :
      HasDerivAt (fun input : ℝ =>
          ∑ i, Real.exp (-(input - examples i) ^ 2 / (2 * noise_level ^ 2)))
        ((first_sum - noisy_input * bell_sum) / noise_level ^ 2)
        noisy_input := by
    have term_by_term :=
      HasDerivAt.fun_sum (u := Finset.univ) fun i (_ : i ∈ Finset.univ) =>
        one_bell_has_the_slope_of_the_bell_times_the_offset_over_noise_squared
          noise_level (examples i) noisy_input noise_level_ne_zero
    convert term_by_term using 1
    simp only [first_sum_def, bell_sum_def, bell_def, Finset.mul_sum,
      ← Finset.sum_sub_distrib, Finset.sum_div]
    exact Finset.sum_congr rfl fun i _ => by ring
  have denoiser_has_the_slope_of_the_ratio :
      HasDerivAt (DENOISE_IDEALLY noise_level examples)
        (((second_sum - noisy_input * first_sum) / noise_level ^ 2 * bell_sum
            - first_sum
              * ((first_sum - noisy_input * bell_sum) / noise_level ^ 2))
          / bell_sum ^ 2) noisy_input := by
    rw [denoiser_is_a_ratio]
    exact top_has_slope.fun_div bottom_has_slope bell_sum_pos.ne'
  convert denoiser_has_the_slope_of_the_ratio using 1
  -- the spread, written with the three sums
  have denoised_is_the_ratio :
      DENOISE_IDEALLY noise_level examples noisy_input = first_sum / bell_sum :=
    ideal_denoiser_on_the_line_is_a_ratio_of_two_sums noise_level examples
      noisy_input
  have share_is_the_bell_over_the_bell_sum (i : Examples) :
      APPLY_SOFTMAX
          (fun j => -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)) i
        = bell i / bell_sum := by
    simp only [APPLY_SOFTMAX, Real.norm_eq_abs, sq_abs]
    rfl
  have spread_in_sums :
      ∑ i, APPLY_SOFTMAX
            (fun j => -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)) i
          * (examples i - first_sum / bell_sum) ^ 2
        = (second_sum - 2 * (first_sum / bell_sum) * first_sum
            + (first_sum / bell_sum) ^ 2 * bell_sum) / bell_sum :=
    calc ∑ i, APPLY_SOFTMAX
              (fun j =>
                -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)) i
            * (examples i - first_sum / bell_sum) ^ 2
        = ∑ i, (bell i * examples i ^ 2
            - 2 * (first_sum / bell_sum) * (bell i * examples i)
            + (first_sum / bell_sum) ^ 2 * bell i) / bell_sum :=
          Finset.sum_congr rfl fun i _ => by
            rw [share_is_the_bell_over_the_bell_sum i]
            ring
      _ = (second_sum - 2 * (first_sum / bell_sum) * first_sum
            + (first_sum / bell_sum) ^ 2 * bell_sum) / bell_sum := by
          rw [← Finset.sum_div, Finset.sum_add_distrib, Finset.sum_sub_distrib,
            ← Finset.mul_sum, ← Finset.mul_sum]
  rw [denoised_is_the_ratio, spread_in_sums]
  field_simp
  ring

/-- **The error that no denoiser removes is the noise squared times the slope
of the ideal denoiser.** The left side is the least possible weighted squared
error at this noisy input (`ideal_denoiser_is_the_best_guess`). So the ideal
denoiser is steep exactly where the clean point cannot be known. -/
theorem error_no_denoiser_removes_is_noise_squared_times_the_slope_of_the_ideal_denoiser
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let scores := fun j =>
      -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)
    let shares := APPLY_SOFTMAX scores
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let least_error := ∑ i, shares i * (examples i - denoised) ^ 2
    let slope       := deriv (DENOISE_IDEALLY noise_level examples) noisy_input
    least_error = noise_level ^ 2 * slope := by
  unfold_named_pieces
  rw [(ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared
    noise_level examples noisy_input noise_level_ne_zero).deriv]
  field_simp

/-- **The ideal denoiser keeps the order of its inputs.** Its slope is a
spread over a square, so it is never below zero: a noisy point further right
is taken to a point at least as far right. -/
theorem ideal_denoiser_on_the_line_keeps_the_order_of_its_inputs
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    Monotone (DENOISE_IDEALLY noise_level examples) := by
  have has_slope (input : ℝ) :=
    ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared
      noise_level examples input noise_level_ne_zero
  refine monotone_of_deriv_nonneg
    (fun input => (has_slope input).differentiableAt) ?_
  intro input
  rw [(has_slope input).deriv]
  refine div_nonneg
    (Finset.sum_nonneg fun i _ => mul_nonneg ?_ (sq_nonneg _)) (sq_nonneg _)
  exact (softmax_share_is_greater_than_zero _ i).le

/-- **A ceiling on the slope.** If every example lies between `lowest` and
`highest`, the slope of the ideal denoiser is at most half the width of the
data over the noise, squared.

The spread about the output is at most the spread about any other point
(`weighted_mean_is_the_best_single_guess`). About the middle of the data no
example is further than half the width. -/
theorem ideal_denoiser_slope_is_at_most_half_the_width_over_the_noise_squared
    (noise_level : ℝ)
    (examples : Examples → ℝ)
    (noisy_input : ℝ)
    {lowest highest : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (examples_are_between : ∀ i, lowest ≤ examples i ∧ examples i ≤ highest) :
    let slope   := deriv (DENOISE_IDEALLY noise_level examples) noisy_input
    let ceiling := ((highest - lowest) / (2 * noise_level)) ^ 2
    slope ≤ ceiling := by
  unfold_named_pieces
  rw [(ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared
    noise_level examples noisy_input noise_level_ne_zero).deriv]
  set shares := APPLY_SOFTMAX fun j =>
    -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2) with shares_def
  have shares_sum_to_one : ∑ i, shares i = 1 := softmax_shares_add_to_one _
  have share_nonneg (i : Examples) : 0 ≤ shares i :=
    (softmax_share_is_greater_than_zero _ i).le
  -- the spread about the output is at most the spread about the middle
  have spread_about_middle :
      ∑ i, shares i * ‖examples i - GET_WEIGHTED_MEAN shares examples‖ ^ 2
        ≤ ∑ i, shares i * ‖examples i - (lowest + highest) / 2‖ ^ 2 :=
    weighted_mean_is_the_best_single_guess shares_sum_to_one examples
      ((lowest + highest) / 2)
  have mean_is_the_denoiser :
      GET_WEIGHTED_MEAN shares examples
        = DENOISE_IDEALLY noise_level examples noisy_input := rfl
  simp only [mean_is_the_denoiser, Real.norm_eq_abs, sq_abs]
    at spread_about_middle
  have middle_is_within_half_the_width (i : Examples) :
      shares i * (examples i - (lowest + highest) / 2) ^ 2
        ≤ shares i * ((highest - lowest) / 2) ^ 2 := by
    refine mul_le_mul_of_nonneg_left ?_ (share_nonneg i)
    have ⟨above, below⟩ := examples_are_between i
    exact sq_le_sq' (by linarith) (by linarith)
  have spread_is_at_most_half_width_squared :
      ∑ i, shares i
          * (examples i
            - DENOISE_IDEALLY noise_level examples noisy_input) ^ 2
        ≤ ((highest - lowest) / 2) ^ 2 :=
    calc ∑ i, shares i
          * (examples i
            - DENOISE_IDEALLY noise_level examples noisy_input) ^ 2
        ≤ ∑ i, shares i * (examples i - (lowest + highest) / 2) ^ 2 :=
          spread_about_middle
      _ ≤ ∑ i, shares i * ((highest - lowest) / 2) ^ 2 :=
          Finset.sum_le_sum fun i _ => middle_is_within_half_the_width i
      _ = ((highest - lowest) / 2) ^ 2 := by
          rw [← Finset.sum_mul, shares_sum_to_one, one_mul]
  have noise_squared_pos : 0 < noise_level ^ 2 := by positivity
  calc (∑ i, shares i
          * (examples i
            - DENOISE_IDEALLY noise_level examples noisy_input) ^ 2)
          / noise_level ^ 2
      ≤ ((highest - lowest) / 2) ^ 2 / noise_level ^ 2 :=
        div_le_div_of_nonneg_right spread_is_at_most_half_width_squared
          noise_squared_pos.le
    _ = ((highest - lowest) / (2 * noise_level)) ^ 2 := by
        field_simp

/-- **Two examples reach the ceiling.** Half way between two examples the
ideal denoiser has slope `(gap / (2 * noise_level))²`: half the gap over the
noise, squared. Half the noise means four times the slope. -/
theorem two_examples_reach_that_slope_at_the_point_half_way
    (noise_level : ℝ)
    (examples : Fin 2 → ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let half_way := (examples 0 + examples 1) / 2
    let gap      := examples 1 - examples 0
    let slope    := deriv (DENOISE_IDEALLY noise_level examples) half_way
    slope = (gap / (2 * noise_level)) ^ 2 := by
  unfold_named_pieces
  rw [(ideal_denoiser_has_the_slope_of_the_spread_over_noise_squared
    noise_level examples _ noise_level_ne_zero).deriv]
  have output_is_half_way :
      DENOISE_IDEALLY noise_level examples ((examples 0 + examples 1) / 2)
        = (examples 0 + examples 1) / 2 := by
    have equally_far :
        ‖(examples 0 + examples 1) / 2 - examples 1‖
          = ‖(examples 0 + examples 1) / 2 - examples 0‖ := by
      rw [Real.norm_eq_abs, Real.norm_eq_abs, ← abs_neg]
      congr 1
      ring
    have blend := ideal_denoiser_blends_two_equally_far_examples noise_level
      examples equally_far
    simp only [smul_eq_mul] at blend
    rw [blend]
    ring
  rw [output_is_half_way]
  have each_example_is_half_a_gap_away (i : Fin 2) :
      (examples i - (examples 0 + examples 1) / 2) ^ 2
        = ((examples 1 - examples 0) / 2) ^ 2 := by
    fin_cases i <;> simp <;> ring
  simp only [each_example_is_half_a_gap_away, ← Finset.sum_mul]
  rw [softmax_shares_add_to_one, one_mul]
  field_simp

/-- **Two examples: the ideal denoiser is a tanh.** With the examples at
`-half_gap` and `half_gap` the ideal denoiser is `half_gap * tanh(half_gap *
noisy_input / noise_level²)`. The only number that sets its shape is
`half_gap / noise_level`. -/
theorem ideal_denoiser_of_two_examples_is_a_tanh
    (noise_level : ℝ)
    (half_gap : ℝ)
    (noisy_input : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let tilt := half_gap * noisy_input / noise_level ^ 2     -- how far the input leans to the right example
    denoised = half_gap * Real.tanh tilt := by
  unfold_named_pieces
  rw [ideal_denoiser_on_the_line_is_a_ratio_of_two_sums]
  simp only [GET_BELL_SUM, Fin.sum_univ_two, Matrix.cons_val_zero,
    Matrix.cons_val_one, Real.tanh_eq]
  -- each bell is a common bell times a tilt towards its side
  have left_bell :
      Real.exp (-(noisy_input - -half_gap) ^ 2 / (2 * noise_level ^ 2))
        = Real.exp (-(noisy_input ^ 2 + half_gap ^ 2) / (2 * noise_level ^ 2))
          * Real.exp (-(half_gap * noisy_input / noise_level ^ 2)) := by
    rw [← Real.exp_add]
    congr 1
    field_simp
    ring
  have right_bell :
      Real.exp (-(noisy_input - half_gap) ^ 2 / (2 * noise_level ^ 2))
        = Real.exp (-(noisy_input ^ 2 + half_gap ^ 2) / (2 * noise_level ^ 2))
          * Real.exp (half_gap * noisy_input / noise_level ^ 2) := by
    rw [← Real.exp_add]
    congr 1
    field_simp
    ring
  rw [left_bell, right_bell]
  have common_bell_pos :
      0 < Real.exp
        (-(noisy_input ^ 2 + half_gap ^ 2) / (2 * noise_level ^ 2)) :=
    Real.exp_pos _
  have tilt_pos : 0 < Real.exp (half_gap * noisy_input / noise_level ^ 2) :=
    Real.exp_pos _
  have other_tilt_pos :
      0 < Real.exp (-(half_gap * noisy_input / noise_level ^ 2)) :=
    Real.exp_pos _
  field_simp
  ring

end OnTheLine

/-! ### The noise level is a squeeze -/

/-- **Lowering the noise squeezes the denoiser.** For two examples, the ideal
denoiser at the noise `noise_level / factor` is the ideal denoiser at
`noise_level`, squeezed sideways by `factor²`. A third of the noise is a
squeeze by nine.

Both sides are `half_gap * tanh(half_gap * factor² * input / noise_level²)`. -/
theorem lowering_the_noise_squeezes_the_denoiser_of_two_examples_by_the_factor_squared
    (noise_level : ℝ)
    (half_gap : ℝ)
    (factor : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0)
    (factor_ne_zero : factor ≠ 0) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let lower_noise := noise_level / factor
    let denoiser_at_lower_noise := DENOISE_IDEALLY lower_noise examples
    let denoiser := DENOISE_IDEALLY noise_level examples
    let squeezed_denoiser := COMPRESS (factor ^ 2) denoiser
    denoiser_at_lower_noise = squeezed_denoiser := by
  unfold_named_pieces
  funext input
  have at_lower_noise :=
    ideal_denoiser_of_two_examples_is_a_tanh (noise_level / factor) half_gap
      input (div_ne_zero noise_level_ne_zero factor_ne_zero)
  have at_the_stretched_input :=
    ideal_denoiser_of_two_examples_is_a_tanh noise_level half_gap
      (factor ^ 2 * input) noise_level_ne_zero
  simp only at at_lower_noise at_the_stretched_input
  simp only [COMPRESS, smul_eq_mul]
  rw [at_lower_noise, at_the_stretched_input]
  congr 2
  field_simp

/-- **Lowering the noise divides the smallest move.** For two examples, the
smallest change of a noisy input that changes the answer of the ideal denoiser
to a given point is divided by `factor²` when the noise is divided by `factor`
(read at the stretched input, as for any squeezed model). The denoiser at low
noise is easy to tip from one example to the other. -/
theorem lowering_the_noise_divides_the_smallest_move_of_the_denoiser_of_two_examples
    (noise_level : ℝ)
    (half_gap : ℝ)
    {factor : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (factor_pos : 0 < factor)
    (noisy_input : ℝ)
    (answer : ℝ) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let stretched_input := factor ^ 2 * noisy_input   -- the input the denoiser at the higher noise reads
    let lower_noise := noise_level / factor
    let denoiser_at_lower_noise := DENOISE_IDEALLY lower_noise examples
    let denoiser := DENOISE_IDEALLY noise_level examples
    let move_at_lower_noise :=
      GET_SMALLEST_MOVE_TO_LABEL denoiser_at_lower_noise noisy_input answer
    let move_at_the_noise :=
      GET_SMALLEST_MOVE_TO_LABEL denoiser stretched_input answer
    move_at_lower_noise = move_at_the_noise / factor ^ 2 := by
  unfold_named_pieces
  rw [lowering_the_noise_squeezes_the_denoiser_of_two_examples_by_the_factor_squared
    noise_level half_gap factor noise_level_ne_zero
    factor_pos.ne']
  exact squeezing_divides_the_smallest_move_to_a_label_by_the_factor
    (DENOISE_IDEALLY noise_level ![-half_gap, half_gap]) (pow_pos factor_pos 2)
    noisy_input answer

/-! ### The error is not flat in the noise -/

/-- The tanh written with one exponential: `1 - 2 / (exp(2 * input) + 1)`. -/
lemma tanh_is_one_minus_two_over_exp_of_twice_plus_one (input : ℝ) :
    Real.tanh input = 1 - 2 / (Real.exp (2 * input) + 1) := by
  have exp_of_twice :
      Real.exp (2 * input) = Real.exp input * Real.exp input := by
    rw [← Real.exp_add]
    ring_nf
  have exp_pos := Real.exp_pos input
  rw [Real.tanh_eq, Real.exp_neg, exp_of_twice]
  field_simp
  ring

/-- The tanh rises strictly: a larger input gives a larger value. -/
lemma tanh_of_a_larger_input_is_larger
    {input other_input : ℝ}
    (input_is_smaller : input < other_input) :
    Real.tanh input < Real.tanh other_input := by
  rw [tanh_is_one_minus_two_over_exp_of_twice_plus_one input,
    tanh_is_one_minus_two_over_exp_of_twice_plus_one other_input]
  have exp_is_smaller : Real.exp (2 * input) < Real.exp (2 * other_input) :=
    Real.exp_lt_exp.mpr (by linarith)
  have bottom_pos : 0 < Real.exp (2 * input) + 1 := by positivity
  have two_over_the_smaller_is_larger :
      2 / (Real.exp (2 * other_input) + 1) < 2 / (Real.exp (2 * input) + 1) :=
    div_lt_div_of_pos_left two_pos bottom_pos (by linarith)
  linarith

/-- **The least error of two examples.** With the examples at `-half_gap` and
`half_gap`, the least possible weighted squared error at a noisy input is
`half_gap²` minus the square of the output of the ideal denoiser. Half way
between the examples the output is zero and the error is `half_gap²`, at every
noise level. -/
theorem least_error_of_two_examples_is_half_gap_squared_minus_the_output_squared
    (noise_level : ℝ)
    (half_gap : ℝ)
    (noisy_input : ℝ) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let scores := fun j =>
      -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)
    let shares := APPLY_SOFTMAX scores
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let least_error := ∑ i, shares i * (examples i - denoised) ^ 2
    least_error = half_gap ^ 2 - denoised ^ 2 := by
  unfold_named_pieces
  set examples : Fin 2 → ℝ := ![-half_gap, half_gap] with examples_def
  set shares := APPLY_SOFTMAX fun j =>
    -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2) with shares_def
  have shares_sum_to_one : ∑ i, shares i = 1 := softmax_shares_add_to_one _
  have denoised_is_the_mean :
      DENOISE_IDEALLY noise_level examples noisy_input
        = ∑ i, shares i * examples i := rfl
  have each_example_squared (i : Fin 2) : examples i ^ 2 = half_gap ^ 2 := by
    fin_cases i <;> simp [examples_def]
  have squares_sum : ∑ i, shares i * examples i ^ 2 = half_gap ^ 2 := by
    simp only [each_example_squared, ← Finset.sum_mul, shares_sum_to_one,
      one_mul]
  calc ∑ i, shares i
        * (examples i - DENOISE_IDEALLY noise_level examples noisy_input) ^ 2
      = ∑ i, (shares i * examples i ^ 2
          - 2 * DENOISE_IDEALLY noise_level examples noisy_input
            * (shares i * examples i)
          + DENOISE_IDEALLY noise_level examples noisy_input ^ 2 * shares i) :=
        Finset.sum_congr rfl fun i _ => by ring
    _ = half_gap ^ 2
          - DENOISE_IDEALLY noise_level examples noisy_input ^ 2 := by
        rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum,
          ← Finset.mul_sum, squares_sum, shares_sum_to_one,
          ← denoised_is_the_mean]
        ring

/-- **The error is not flat in the noise.** Two examples at `-half_gap` and
`half_gap`, and a noisy input that is not half way between them (here to the
right; the left is the mirror image). At a lower noise level the least
possible error at that input is strictly lower.

In the theorem for sines a squeeze leaves the expected loss where it was. Here
lowering the noise is a squeeze of the denoiser
(`lowering_the_noise_squeezes_the_denoiser_of_two_examples_by_the_factor_squared`),
and it does lower the error: the denoiser is paid for being steeper. -/
theorem less_noise_means_a_lower_least_error_for_two_examples_away_from_the_point_half_way
    {noise_level lower_noise_level half_gap noisy_input : ℝ}
    (half_gap_pos : 0 < half_gap)
    (noisy_input_pos : 0 < noisy_input)
    (lower_noise_level_pos : 0 < lower_noise_level)
    (noise_is_lower : lower_noise_level < noise_level) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let scores := fun (level : ℝ) j =>
      -‖noisy_input - examples j‖ ^ 2 / (2 * level ^ 2)
    let shares := fun level : ℝ => APPLY_SOFTMAX (scores level)
    let denoised := fun level : ℝ => DENOISE_IDEALLY level examples noisy_input
    let least_error := fun level : ℝ =>
      ∑ i, shares level i * (examples i - denoised level) ^ 2
    least_error lower_noise_level < least_error noise_level := by
  unfold_named_pieces
  have noise_level_pos : 0 < noise_level :=
    lower_noise_level_pos.trans noise_is_lower
  have error_at_the_lower_noise :=
    least_error_of_two_examples_is_half_gap_squared_minus_the_output_squared
      lower_noise_level half_gap noisy_input
  have error_at_the_noise :=
    least_error_of_two_examples_is_half_gap_squared_minus_the_output_squared
      noise_level half_gap noisy_input
  have output_at_the_lower_noise :=
    ideal_denoiser_of_two_examples_is_a_tanh lower_noise_level half_gap
      noisy_input lower_noise_level_pos.ne'
  have output_at_the_noise :=
    ideal_denoiser_of_two_examples_is_a_tanh noise_level half_gap noisy_input
      noise_level_pos.ne'
  simp only at error_at_the_lower_noise error_at_the_noise
  simp only at output_at_the_lower_noise output_at_the_noise
  beta_reduce
  rw [error_at_the_lower_noise, error_at_the_noise, output_at_the_lower_noise,
    output_at_the_noise]
  -- the argument of the tanh is larger at the lower noise
  have argument_pos : 0 < half_gap * noisy_input / noise_level ^ 2 := by
    positivity
  have argument_is_larger :
      half_gap * noisy_input / noise_level ^ 2
        < half_gap * noisy_input / lower_noise_level ^ 2 :=
    div_lt_div_of_pos_left (by positivity) (by positivity)
      (pow_lt_pow_left₀ noise_is_lower lower_noise_level_pos.le two_ne_zero)
  have tanh_at_zero_is_below :
      0 < Real.tanh (half_gap * noisy_input / noise_level ^ 2) := by
    have above_the_tanh_of_zero :=
      tanh_of_a_larger_input_is_larger argument_pos
    rwa [Real.tanh_zero] at above_the_tanh_of_zero
  have tanh_is_larger := tanh_of_a_larger_input_is_larger argument_is_larger
  have output_is_larger :
      half_gap * Real.tanh (half_gap * noisy_input / noise_level ^ 2)
        < half_gap
          * Real.tanh (half_gap * noisy_input / lower_noise_level ^ 2) :=
    mul_lt_mul_of_pos_left tanh_is_larger half_gap_pos
  have output_pos :
      0 < half_gap * Real.tanh (half_gap * noisy_input / noise_level ^ 2) :=
    mul_pos half_gap_pos tanh_at_zero_is_below
  nlinarith [output_is_larger, output_pos]

/-! ### Any number of dimensions -/

section AnyDimension

variable {Examples Space : Type*} [Fintype Examples] [Nonempty Examples]
  [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]

omit [Nonempty Examples] in
/-- **Only the ratio of the gaps to the noise counts.** Scale the examples,
the noisy input and the noise level by one factor and the output of the ideal
denoiser scales by that factor. So data spread twice as wide at twice the noise
is the same problem, and squeezing the data is the same as raising the noise. -/
theorem scaling_the_examples_the_input_and_the_noise_scales_the_ideal_denoiser
    (scale : ℝ)
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space)
    (scale_ne_zero : scale ≠ 0) :
    let scaled_examples := fun i => scale • examples i
    let scaled_denoised :=
      DENOISE_IDEALLY (scale * noise_level) scaled_examples
        (scale • noisy_input)
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    scaled_denoised = scale • denoised := by
  unfold_named_pieces
  have same_scores :
      (fun i => -‖scale • noisy_input - scale • examples i‖ ^ 2
          / (2 * (scale * noise_level) ^ 2))
        = fun i => -‖noisy_input - examples i‖ ^ 2 / (2 * noise_level ^ 2) := by
    funext i
    rw [← smul_sub, norm_smul, Real.norm_eq_abs, mul_pow, sq_abs, mul_pow,
      show -(scale ^ 2 * ‖noisy_input - examples i‖ ^ 2)
          / (2 * (scale ^ 2 * noise_level ^ 2))
        = scale ^ 2 * -‖noisy_input - examples i‖ ^ 2
          / (scale ^ 2 * (2 * noise_level ^ 2)) by ring,
      mul_div_mul_left _ _ (pow_ne_zero 2 scale_ne_zero)]
  simp only [DENOISE_IDEALLY, ATTEND, same_scores, Finset.smul_sum]
  exact Finset.sum_congr rfl fun i _ => smul_comm _ _ _

/-- **At low noise the ideal denoiser copies the data set.** If one example is
nearer to the noisy input than every other, by `margin` in squared distance,
the output is within `width * (count - 1) * exp(-margin / (2 * noise_level²))`
of that example, where `width` is the largest distance from it to another
example. As the noise goes to zero this goes to zero faster than any power.

The share of the nearest example is within `(count - 1) * exp(...)` of one
(`cold_softmax_picks_the_top_score`), and the others pull the output by at
most their share times the width. -/
theorem ideal_denoiser_at_low_noise_returns_the_nearest_example
    [DecidableEq Examples]
    {examples : Examples → Space}
    {noisy_input : Space}
    {nearest : Examples}
    {margin noise_level width : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (nearest_leads : ∀ j, j ≠ nearest →
      ‖noisy_input - examples nearest‖ ^ 2 + margin
        ≤ ‖noisy_input - examples j‖ ^ 2)
    (examples_are_within_the_width :
      ∀ j, ‖examples j - examples nearest‖ ≤ width) :
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let miss     := ‖denoised - examples nearest‖
    let tail := Real.exp (-margin / (2 * noise_level ^ 2))
    let others_share_bound := (Fintype.card Examples - 1) * tail  -- at most this much weight is off the nearest example
    miss ≤ width * others_share_bound := by
  unfold_named_pieces
  set shares := APPLY_SOFTMAX fun j =>
    -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2) with shares_def
  have shares_sum_to_one : ∑ i, shares i = 1 := softmax_shares_add_to_one _
  have share_nonneg (i : Examples) : 0 ≤ shares i :=
    (softmax_share_is_greater_than_zero _ i).le
  have width_nonneg : 0 ≤ width :=
    (norm_nonneg _).trans (examples_are_within_the_width nearest)
  have temperature_pos : 0 < 2 * noise_level ^ 2 := by positivity
  -- almost all the weight is on the nearest example
  have nearest_has_almost_all_the_weight :
      1 - shares nearest
        ≤ (Fintype.card Examples - 1)
          * Real.exp (-margin / (2 * noise_level ^ 2)) :=
    cold_softmax_picks_the_top_score
      (scores := fun j => -‖noisy_input - examples j‖ ^ 2)
      temperature_pos fun j j_is_other => by
        have lead := nearest_leads j j_is_other
        linarith
  -- the output minus the nearest example is the others' pull
  have miss_is_the_others_pull :
      DENOISE_IDEALLY noise_level examples noisy_input - examples nearest
        = ∑ i, shares i • (examples i - examples nearest) := by
    simp only [smul_sub, Finset.sum_sub_distrib, ← Finset.sum_smul,
      shares_sum_to_one, one_smul]
    rfl
  have each_pull (i : Examples) :
      ‖shares i • (examples i - examples nearest)‖
        ≤ (if i = nearest then 0 else shares i) * width := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (share_nonneg i)]
    split_ifs with i_is_nearest
    · rw [i_is_nearest, sub_self, norm_zero, mul_zero, zero_mul]
    · exact mul_le_mul_of_nonneg_left (examples_are_within_the_width i)
        (share_nonneg i)
  have others_share :
      ∑ i, (if i = nearest then 0 else shares i) = 1 - shares nearest := by
    rw [← shares_sum_to_one,
      ← Finset.sum_erase_eq_sub (Finset.mem_univ nearest),
      ← Finset.sum_erase (a := nearest) Finset.univ (by simp)]
    exact Finset.sum_congr rfl fun i i_is_other => by
      simp [Finset.ne_of_mem_erase i_is_other]
  calc ‖DENOISE_IDEALLY noise_level examples noisy_input - examples nearest‖
      = ‖∑ i, shares i • (examples i - examples nearest)‖ := by
        rw [miss_is_the_others_pull]
    _ ≤ ∑ i, ‖shares i • (examples i - examples nearest)‖ := norm_sum_le _ _
    _ ≤ ∑ i, (if i = nearest then 0 else shares i) * width :=
        Finset.sum_le_sum fun i _ => each_pull i
    _ = (1 - shares nearest) * width := by rw [← Finset.sum_mul, others_share]
    _ ≤ (Fintype.card Examples - 1)
          * Real.exp (-margin / (2 * noise_level ^ 2)) * width :=
        mul_le_mul_of_nonneg_right nearest_has_almost_all_the_weight
          width_nonneg
    _ = width * ((Fintype.card Examples - 1)
          * Real.exp (-margin / (2 * noise_level ^ 2))) := by ring

end AnyDimension

/-! ### The price for a network -/

/-- **A model with a slope limit misses a steeper target.** Take two inputs.
The target rises by `rise` between them and the model can rise by at most
`slope_limit` times their distance. At one of the two inputs the model misses
the target by at least half of the shortfall.

The rise of the target is at most the miss at one input, plus the rise of the
model, plus the miss at the other. -/
theorem a_model_with_a_slope_limit_misses_a_steeper_target_by_half_the_shortfall
    {model : RealFunction}
    {slope_limit : ℝ≥0}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (target : RealFunction)
    (input other_input : ℝ) :
    let rise       := |target other_input - target input|
    let allowed    := slope_limit * |other_input - input|  -- the most the model can rise
    let miss       := |model input - target input|
    let other_miss := |model other_input - target other_input|
    let worst_miss := max miss other_miss
    (rise - allowed) / 2 ≤ worst_miss := by
  unfold_named_pieces
  have model_rise :
      |model other_input - model input|
        ≤ slope_limit * |other_input - input| := by
    have bound := slope_is_bounded.dist_le_mul other_input input
    rwa [Real.dist_eq, Real.dist_eq] at bound
  have rise_splits :
      |target other_input - target input|
        ≤ |model other_input - target other_input|
          + |model other_input - model input|
          + |model input - target input| := by
    have rise_in_three_parts : target other_input - target input
        = -(model other_input - target other_input)
          + (model other_input - model input)
          + (model input - target input) := by ring
    have outer := abs_add_le
      (-(model other_input - target other_input)
        + (model other_input - model input))
      (model input - target input)
    have inner := abs_add_le (-(model other_input - target other_input))
      (model other_input - model input)
    rw [abs_neg] at inner
    rw [rise_in_three_parts]
    linarith
  have first_miss := le_max_left |model input - target input|
    |model other_input - target other_input|
  have second_miss := le_max_right |model input - target input|
    |model other_input - target other_input|
  linarith

/-- **The slope tax of denoising.** Two examples at `-half_gap` and
`half_gap`, noise `noise_level`. A model with a slope limit misses the ideal
denoiser, at `-reach` or at `reach`, by at least `half_gap * tanh(half_gap *
reach / noise_level²) - slope_limit * reach`. With `reach = noise_level² /
half_gap` this is `half_gap * tanh(1) - slope_limit * noise_level² /
half_gap`, greater than zero whenever the slope limit is below about three
quarters of `(half_gap / noise_level)²`. -/
theorem a_model_with_a_slope_limit_misses_the_ideal_denoiser_of_two_examples
    {model : RealFunction}
    {slope_limit : ℝ≥0}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (noise_level : ℝ)
    (half_gap : ℝ)
    {reach : ℝ}
    (noise_level_ne_zero : noise_level ≠ 0)
    (half_gap_nonneg : 0 ≤ half_gap)
    (reach_nonneg : 0 ≤ reach) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let denoiser := DENOISE_IDEALLY noise_level examples
    let left_miss := |model (-reach) - denoiser (-reach)|
    let right_miss := |model reach - denoiser reach|
    let worst_miss := max left_miss right_miss
    let height := Real.tanh (half_gap * reach / noise_level ^ 2)
    let shortfall := half_gap * height - slope_limit * reach
    shortfall ≤ worst_miss := by
  unfold_named_pieces
  have half_shortfall :=
    a_model_with_a_slope_limit_misses_a_steeper_target_by_half_the_shortfall
      slope_is_bounded (DENOISE_IDEALLY noise_level ![-half_gap, half_gap])
      (-reach) reach
  simp only at half_shortfall
  have at_reach :=
    ideal_denoiser_of_two_examples_is_a_tanh noise_level half_gap reach
      noise_level_ne_zero
  have at_minus_reach :=
    ideal_denoiser_of_two_examples_is_a_tanh noise_level half_gap (-reach)
      noise_level_ne_zero
  simp only at at_reach at_minus_reach
  rw [at_reach, at_minus_reach] at half_shortfall
  have tanh_is_odd :
      Real.tanh (half_gap * -reach / noise_level ^ 2)
        = -Real.tanh (half_gap * reach / noise_level ^ 2) := by
    rw [mul_neg, neg_div, Real.tanh_neg]
  have tanh_nonneg : 0 ≤ Real.tanh (half_gap * reach / noise_level ^ 2) := by
    rw [Real.tanh_eq_sinh_div_cosh]
    exact div_nonneg (Real.sinh_nonneg_iff.mpr (by positivity))
      (Real.cosh_pos _).le
  rw [tanh_is_odd] at half_shortfall
  have rise_value :
      |half_gap * Real.tanh (half_gap * reach / noise_level ^ 2)
          - half_gap * -Real.tanh (half_gap * reach / noise_level ^ 2)|
        = 2 * (half_gap * Real.tanh (half_gap * reach / noise_level ^ 2)) := by
    rw [abs_of_nonneg (by nlinarith [mul_nonneg half_gap_nonneg tanh_nonneg])]
    ring
  have distance_value : |reach - -reach| = 2 * reach := by
    rw [sub_neg_eq_add, abs_of_nonneg (by linarith)]
    ring
  rw [rise_value, distance_value] at half_shortfall
  rw [at_reach, at_minus_reach, tanh_is_odd]
  linarith

/-! ### A small shift of the input fits any target between two examples -/

/-- **A shift of the input in proportion to the noise squared fits any target
between two examples.** With the examples at `-half_gap` and `half_gap`, the
ideal denoiser returns the target exactly at the input
`noise_level² / half_gap * artanh(target / half_gap)`. With the noise divided
by a factor, that input is divided by the factor squared.

The ideal denoiser is `half_gap * tanh(half_gap * input / noise_level²)`, and
`tanh` undoes `artanh` for a number strictly between -1 and 1. -/
theorem a_shift_of_the_input_in_proportion_to_the_noise_squared_fits_any_target_between_two_examples
    (noise_level : ℝ)
    (half_gap : ℝ)
    (target : ℝ)
    (factor : ℝ)
    (noise_level_ne_zero : noise_level ≠ 0)
    (factor_ne_zero : factor ≠ 0)
    (half_gap_pos : 0 < half_gap)
    (the_target_is_strictly_between_the_examples : |target| < half_gap) :
    let examples : Fin 2 → ℝ := ![-half_gap, half_gap]
    let stretched_target := Real.artanh (target / half_gap)  -- the number whose tanh is the target's share
    let lower_noise := noise_level / factor
    let input_that_fits := noise_level ^ 2 / half_gap * stretched_target
    let lower_input := lower_noise ^ 2 / half_gap * stretched_target  -- the input that fits at the lower noise
    let denoised := DENOISE_IDEALLY noise_level examples input_that_fits
    let denoised_at_lower_noise :=
      DENOISE_IDEALLY lower_noise examples lower_input
    let fits_at_the_noise := denoised = target
    let fits_at_the_lower_noise := denoised_at_lower_noise = target
    let the_input_shrinks := lower_input = input_that_fits / factor ^ 2
    fits_at_the_noise ∧ fits_at_the_lower_noise ∧ the_input_shrinks := by
  unfold_named_pieces
  have the_share_is_inside : target / half_gap ∈ Set.Ioo (-1 : ℝ) 1 := by
    have bounds := abs_lt.mp the_target_is_strictly_between_the_examples
    constructor
    · rw [lt_div_iff₀ half_gap_pos]
      linarith [bounds.1]
    · rw [div_lt_one half_gap_pos]
      exact bounds.2
  have lower_noise_ne_zero : noise_level / factor ≠ 0 :=
    div_ne_zero noise_level_ne_zero factor_ne_zero
  have at_any_noise (any_noise : ℝ) (any_noise_ne_zero : any_noise ≠ 0) :
      DENOISE_IDEALLY any_noise ![-half_gap, half_gap]
          (any_noise ^ 2 / half_gap * Real.artanh (target / half_gap))
        = target := by
    have as_a_tanh :=
      ideal_denoiser_of_two_examples_is_a_tanh any_noise half_gap
        (any_noise ^ 2 / half_gap * Real.artanh (target / half_gap))
        any_noise_ne_zero
    simp only at as_a_tanh
    rw [as_a_tanh]
    have the_inside_of_the_tanh :
        half_gap * (any_noise ^ 2 / half_gap * Real.artanh (target / half_gap))
            / any_noise ^ 2
          = Real.artanh (target / half_gap) := by
      field_simp
    rw [the_inside_of_the_tanh, Real.tanh_artanh the_share_is_inside]
    field_simp
  refine ⟨at_any_noise noise_level noise_level_ne_zero,
    at_any_noise (noise_level / factor) lower_noise_ne_zero, ?_⟩
  field_simp

end SquigglyLine
