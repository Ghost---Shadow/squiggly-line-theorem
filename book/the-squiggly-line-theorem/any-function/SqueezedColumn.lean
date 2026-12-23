/-
Claim 1, "Squeezed", for the models of the tables of the variants that have no
page proof of it.

**The proof in plain English.** Two facts about a curve are enough. It takes
every value it ever takes within `reach` of every input, and it is no steeper
than `slope_limit`. Squeeze it by a factor: the reach is divided by the factor
and the slope limit is multiplied by it. So the nearest distance to a data point
whose label is one of the values is at most `reach / squeeze`, and it is at
least the vertical error divided by `√(1 + (squeeze × slope_limit)²)`, because a
curve that is not steep cannot pass close beside a point that is far below it.

A curve that repeats has a reach: its period. A curve of two inputs that repeats
in each of them has a reach too, the period (the distance in the plane of the
inputs is the larger of the two gaps).

* A network whose first layer is sines at whole multiples of one frequency
  repeats, whatever comes after that layer. This holds a stack of sine layers
  with whole-number first weights, a trained series of waves with a
  whole-number ratio, and a sum of the waves `cos(k × PI × x)`.
* A stack of tent layers on the unit interval needs no period: the reach there
  is `1 / 2 ^ layer_count`, proved in the page on folds.
-/
import «the-squiggly-line-theorem».«any-function».Compression
import «the-squiggly-line-theorem».«any-function».VariantRows
import «connection-to-the-wind-tunnel».folds.TentCloser

namespace SquigglyLine

open Real
open scoped NNReal

/-- **A curve with a reach and a slope limit is squeezed between two bounds.**
`COVERS_WITHIN model reach (Set.range model)` says that every value of the model
is taken within `reach` of every input. -/
theorem a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds
    {Inputs : Type*} [SeminormedAddCommGroup Inputs] [NormedSpace ℝ Inputs]
    {model : Model Inputs}
    {reach : ℝ}
    (model_covers_its_values : COVERS_WITHIN model reach (Set.range model))
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    {squeeze : ℝ}
    (squeeze_pos : 0 < squeeze)
    (data_point : DataPoint Inputs)
    (label_is_a_value : GET_LABEL data_point ∈ Set.range model) :
    let squeezed_model := COMPRESS squeeze model
    let vertical_error := GET_VERTICAL_ERROR squeezed_model data_point
    let nearest_distance := GET_NEAREST_DISTANCE squeezed_model data_point
    let slope_bound := √(1 + (squeeze * slope_limit) ^ 2)
    vertical_error / slope_bound ≤ nearest_distance ∧ nearest_distance ≤ reach / squeeze := by
  intro squeezed_model vertical_error nearest_distance slope_bound
  refine ⟨?_, ?_⟩
  · have sandwich :=
      vertical_error_is_at_most_stretch_times_nearest_distance
        (squeezing_multiplies_the_slope_limit slope_is_bounded ⟨squeeze, squeeze_pos.le⟩)
        data_point
    have the_bound_is_positive : 0 < slope_bound := by
      simp only [slope_bound]
      positivity
    rw [div_le_iff₀' the_bound_is_positive]
    exact sandwich
  · exact nearest_distance_is_at_most_reach
      (model_covers_its_values.squeezing_divides_the_reach squeeze_pos)
      data_point label_is_a_value

/-- **A curve that repeats covers its values within one period.** -/
theorem a_curve_that_repeats_takes_each_of_its_values_within_one_period
    {curve : ℝ → ℝ}
    {period : ℝ}
    (period_pos : 0 < period)
    (curve_repeats : Function.Periodic curve period) :
    COVERS_WITHIN curve period (Set.range curve) := by
  rintro input label ⟨value_input, value_is⟩
  obtain ⟨copy, copy_in_window, same_value⟩ :=
    curve_repeats.exists_mem_Ico period_pos value_input input
  refine ⟨copy, ?_, same_value.symm.trans value_is⟩
  rw [Real.dist_eq, abs_le]
  constructor <;> linarith [copy_in_window.1, copy_in_window.2]

/-- **A curve of two inputs that repeats in each of them covers its values
within one period.** -/
theorem a_surface_that_repeats_in_both_inputs_takes_each_of_its_values_within_one_period
    {surface : ℝ × ℝ → ℝ}
    {period : ℝ}
    (period_pos : 0 < period)
    (repeats_across : ∀ up, Function.Periodic (fun across => surface (across, up)) period)
    (repeats_up : ∀ across, Function.Periodic (fun up => surface (across, up)) period) :
    COVERS_WITHIN surface period (Set.range surface) := by
  rintro ⟨across, up⟩ label ⟨⟨value_across, value_up⟩, value_is⟩
  obtain ⟨copy_across, across_in_window, same_across⟩ :=
    (repeats_across value_up).exists_mem_Ico period_pos value_across across
  obtain ⟨copy_up, up_in_window, same_up⟩ :=
    (repeats_up copy_across).exists_mem_Ico period_pos value_up up
  refine ⟨(copy_across, copy_up), ?_, ?_⟩
  · rw [Prod.dist_eq, max_le_iff, Real.dist_eq, Real.dist_eq, abs_le, abs_le]
    refine ⟨⟨?_, ?_⟩, ?_, ?_⟩ <;>
      linarith [across_in_window.1, across_in_window.2, up_in_window.1, up_in_window.2]
  · exact same_up.symm.trans (same_across.symm.trans value_is)

/-- **A network whose first layer is sines at whole multiples of one frequency
repeats after `2 × PI / base_frequency`**, whatever `rest_of_model` does with
the sines. -/
theorem a_network_on_sines_at_whole_multiples_of_a_frequency_repeats
    {unit_count : ℕ}
    (base_frequency : ℝ)
    (base_frequency_is_not_zero : base_frequency ≠ 0)
    (multiple : Fin unit_count → ℤ)
    (phase : Fin unit_count → ℝ)
    (rest_of_model : (Fin unit_count → ℝ) → ℝ) :
    Function.Periodic
      (fun input =>
        rest_of_model (fun unit => sin (multiple unit * base_frequency * input + phase unit)))
      (2 * π / base_frequency) := by
  intro input
  refine congrArg rest_of_model (funext fun unit => ?_)
  have one_period_later :
      multiple unit * base_frequency * (input + 2 * π / base_frequency) + phase unit
        = multiple unit * base_frequency * input + phase unit + multiple unit * (2 * π) := by
    field_simp
    ring
  rw [one_period_later]
  exact sin_add_int_mul_two_pi _ _

/-- **The tent stack is squeezed between two bounds**, on the unit square. -/
theorem the_tent_stack_is_squeezed_between_two_bounds
    (layer_count : ℕ)
    (data_point : DataPoint ℝ)
    (input_in_unit : data_point.1 ∈ Set.Icc (0 : ℝ) 1)
    (label_in_unit : data_point.2 ∈ Set.Icc (0 : ℝ) 1) :
    let vertical_error := GET_VERTICAL_ERROR (APPLY_TENT^[layer_count]) data_point
    let nearest_distance := GET_NEAREST_DISTANCE (APPLY_TENT^[layer_count]) data_point
    let slope_bound := √(1 + ((2 : ℝ) ^ layer_count) ^ 2)
    vertical_error / slope_bound ≤ nearest_distance
      ∧ nearest_distance ≤ 1 / 2 ^ layer_count := by
  intro vertical_error nearest_distance slope_bound
  refine ⟨?_, nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers
    layer_count data_point input_in_unit label_in_unit⟩
  have sandwich := vertical_error_is_at_most_stretch_times_nearest_distance
    (a_stack_of_tent_layers_has_slope_limit_two_to_the_layers layer_count) data_point
  have the_bound_is_positive : 0 < slope_bound := by
    simp only [slope_bound]
    positivity
  rw [div_le_iff₀' the_bound_is_positive]
  simpa using sandwich

end SquigglyLine
