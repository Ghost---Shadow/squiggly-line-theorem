/-
The sine model: a sum of sines, one for each whole frequency.

The chapter “The theorem for sines” is about one sine. A model that learns needs parameters to learn, so the sine model is the
sum of `num_terms` sines. The term number `term` (counted from zero) has the fixed frequency
`term + 1`, and its amplitude and its phase are the parameters:

    def DRAW_SINE_MODEL(amplitudes, phases):
        return lambda x: sum(amplitudes[term] * sin((term + 1) * x + phases[term])
                             for term in range(num_terms))

Its steepest slope is at most the sum of `frequency * |amplitude|` over the terms. The slope sandwich
of the chapter “Slope” then gives the lower bound of claim 1 of the chapter “The theorem for sines” for the model: the nearest distance
is at least the vertical error divided by `√(1 + slope_limit²)`.

Theorems:

* `sine_model_slope_is_at_most_the_sum_of_frequency_times_amplitude`   the slope limit of the model;
* `nearest_distance_of_a_sine_model_is_at_least_the_slope_bound`       the lower bound of claim 1, for the
                                                                       model, at every parameter value.
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import «the-squiggly-line-theorem».slope.Sandwich
import «the-squiggly-line-theorem».«the-sine».SineCloser

namespace SquigglyLine

open Real NNReal

/-- The sine model: the sum of the sines of the terms.

    def DRAW_SINE_MODEL(amplitudes, phases):
        return lambda x: sum(amplitudes[term] * sin((term + 1) * x + phases[term])
                             for term in range(num_terms))
-/
noncomputable abbrev DRAW_SINE_MODEL
    {num_terms : ℕ}
    (amplitudes phases : Fin num_terms → ℝ) : RealFunction :=
  fun input =>
    ∑ term, amplitudes term * sin (((term : ℕ) + 1 : ℝ) * input + phases term)

/-- The steepest slope of the sine model: each term climbs at most `frequency * |amplitude|`.

    def GET_SINE_MODEL_SLOPE_LIMIT(amplitudes):
        return sum((term + 1) * abs(amplitudes[term]) for term in range(num_terms))
-/
noncomputable abbrev GET_SINE_MODEL_SLOPE_LIMIT
    {num_terms : ℕ}
    (amplitudes : Fin num_terms → ℝ) : SlopeLimit :=
  ∑ term, ‖amplitudes term‖₊ * ((term : ℕ) + 1)

/-- **The slope of a sum of sines is at most the sum of `frequency * |amplitude|`.** -/
theorem sine_model_slope_is_at_most_the_sum_of_frequency_times_amplitude
    {num_terms : ℕ}
    (amplitudes phases : Fin num_terms → ℝ) :
    LipschitzWith (GET_SINE_MODEL_SLOPE_LIMIT amplitudes)
      (DRAW_SINE_MODEL amplitudes phases) := by
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  -- One term at a time: the slope of a single sine.
  have each_term : ∀ term : Fin num_terms,
      |amplitudes term * sin (((term : ℕ) + 1 : ℝ) * input + phases term)
          - amplitudes term * sin (((term : ℕ) + 1 : ℝ) * other_input + phases term)|
        ≤ ((‖amplitudes term‖₊ * ((term : ℕ) + 1) : ℝ≥0) : ℝ) * |input - other_input| := by
    intro term
    have one_sine := sine_slope_is_at_most_amplitude_times_frequency
      (amplitudes term) (((term : ℕ) + 1 : ℝ)) (phases term)
    dsimp only at one_sine
    have gap := one_sine.dist_le_mul input other_input
    have frequency_norm : ‖(((term : ℕ) + 1 : ℝ))‖₊ = ((term : ℕ) + 1 : ℝ≥0) := by
      ext
      simp only [coe_nnnorm, Real.norm_eq_abs, NNReal.coe_add, NNReal.coe_natCast, NNReal.coe_one]
      exact abs_of_nonneg (by positivity)
    rw [frequency_norm] at gap
    rw [Real.dist_eq, Real.dist_eq] at gap
    exact gap
  rw [Real.dist_eq]
  simp only [DRAW_SINE_MODEL]
  rw [← Finset.sum_sub_distrib]
  calc |∑ term, (amplitudes term * sin (((term : ℕ) + 1 : ℝ) * input + phases term)
          - amplitudes term * sin (((term : ℕ) + 1 : ℝ) * other_input + phases term))|
      ≤ ∑ term, |amplitudes term * sin (((term : ℕ) + 1 : ℝ) * input + phases term)
          - amplitudes term * sin (((term : ℕ) + 1 : ℝ) * other_input + phases term)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ term, ((‖amplitudes term‖₊ * ((term : ℕ) + 1) : ℝ≥0) : ℝ) * |input - other_input| :=
        Finset.sum_le_sum fun term _ => each_term term
    _ = ((GET_SINE_MODEL_SLOPE_LIMIT amplitudes : ℝ≥0) : ℝ) * |input - other_input| := by
        rw [← Finset.sum_mul]
        simp [GET_SINE_MODEL_SLOPE_LIMIT]

/-- **Claim 1 of the chapter “The theorem for sines”, lower bound, for the sine model.** At every value of the parameters, the
nearest distance is at least the vertical error divided by `√(1 + slope_limit²)`. -/
theorem nearest_distance_of_a_sine_model_is_at_least_the_slope_bound
    {num_terms : ℕ}
    (amplitudes phases : Fin num_terms → ℝ)
    (data_point : DataPoint ℝ) :
    let model := DRAW_SINE_MODEL amplitudes phases
    let slope_limit := GET_SINE_MODEL_SLOPE_LIMIT amplitudes
    let vertical_error   := GET_VERTICAL_ERROR model data_point
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let slope_bound      := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    let lower_bound      := vertical_error / slope_bound   -- a curve no steeper than that cannot pass any closer
    lower_bound ≤ nearest_distance := by
  intro model slope_limit vertical_error nearest_distance slope_bound lower_bound
  have sandwich := vertical_error_is_at_most_stretch_times_nearest_distance
    (sine_model_slope_is_at_most_the_sum_of_frequency_times_amplitude amplitudes phases) data_point
  have slope_bound_pos : 0 < slope_bound := by positivity
  exact (div_le_iff₀' slope_bound_pos).2 sandwich

end SquigglyLine
