/-
Training a squeezed model: it is training the model on stretched data.

The theorem for any function (`Compression.lean`) is about the model before
training. This file is about training, for a family of models with weights.

**Plain English of the proofs.**

*Squeezing the model is stretching the data.* The squeezed model at an input
is the model at `squeeze_factor • input`. So the outputs of the squeezed family
at the training inputs are the outputs of the family at the stretched training
inputs, for every setting of the weights. Anything a training rule computes
from those outputs (a loss, a gradient, a step) is then the same thing, so the
weights are the same at every step, and the trained squeezed model answers a
new input as the model trained on the stretched data answers the stretched new
input. Every question about a trained squeezed model is a question about the
model on stretched data.

*Collisions.* A model that repeats with a period, squeezed by a factor, repeats
with the period divided by the factor. Two inputs whose gap, stretched, is a
whole number of periods get the same output from the squeezed model, whatever
the weights. If their labels differ, this is one input with two labels: by
`two_labels_at_one_input_cost_twice_the_miss_of_the_mean_plus_half_their_squared_gap`
(the page "Two labels, one input") the squared loss on the two points is at
least half the squared gap of the labels. On whole-number inputs a squeeze
and that squeeze plus the period give the same outputs, so the squeeze is only
known up to the period.

*Spectral bias.* A Fourier series with frequencies `1` to `frequency_count`,
squeezed by a whole number `squeeze`, is a Fourier series with the frequencies
`squeeze, 2 * squeeze, ...`: its kernel is a sum of cosines of the gap at those
frequencies, each with the amplitude the series had at the frequency divided
by the squeeze. On evenly spaced inputs the kernel of such a sum stretches each
sampled wave by `input_count / 2` times its squared amplitude
(`fourier_direction_is_stretched`). So the error along the wave of frequency
`squeeze * k` shrinks on the clock that the wave of frequency `k` had before
the squeeze, and the error along a wave whose frequency the squeeze does not
divide never changes.

| Name                     | Meaning                                                    |
|--------------------------|------------------------------------------------------------|
| `GET_OUTPUTS_ON_DATA`    | the outputs of a family of models at the training inputs, as a function of the weights |
| `GET_SQUEEZED_AMPLITUDE` | the amplitude a squeezed Fourier series has at a frequency |

Theorems:

* `squeezed_family_on_the_data_is_the_family_on_the_stretched_data`,
  `a_training_rule_that_reads_only_the_outputs_on_the_data_takes_the_same_path`,
  `gradient_descent_on_a_squeezed_lift_is_gradient_descent_on_the_stretched_data`:
  squeezing the model is stretching the data.
* `squeezing_divides_the_period`,
  `a_squeezed_periodic_model_gives_one_output_at_inputs_whole_periods_apart_after_the_stretch`,
  `on_whole_number_inputs_a_squeeze_and_the_squeeze_plus_the_period_give_the_same_outputs`,
  `a_squeeze_that_makes_two_inputs_collide_costs_at_least_half_the_squared_gap_of_their_labels`,
  `on_an_even_grid_a_whole_number_squeeze_makes_two_points_collide`,
  `a_squeezed_wave_cannot_fit_two_points_that_the_wave_fits`: collisions.
* `squeezed_fourier_series_kernel_is_a_sum_of_cosines_at_the_multiplied_frequencies`,
  `squeezed_fourier_series_stretches_each_sampled_wave_by_its_squeezed_amplitude`,
  `squeezed_fourier_series_learns_the_multiplied_frequency_on_the_clock_of_the_frequency`,
  `squeezed_fourier_series_never_learns_a_frequency_that_the_squeeze_does_not_divide`,
  `with_amplitudes_one_over_the_frequency_the_squeeze_multiplies_the_strength_of_its_multiples_by_its_square`:
  spectral bias.
-/
import «the-squiggly-line-theorem».«any-function».Compression
import «connection-to-the-shape-of-a-network».«the-lift».FourierLift
import «fundamentals-strong-directions-first».«strong-directions-first».KernelSpectrum
import «connection-to-double-descent».«contradicting-labels».ContradictingLabels

namespace SquigglyLine

open Real Finset ContinuousLinearMap

/-- A training rule: from the outputs of the family at the training inputs, as
a function of the weights, the next weights. -/
abbrev TrainingRule (Weights Examples : Type*) :=
  (Weights → NumberPerExample Examples) → Weights → Weights

/-- The weights of a Fourier series with frequencies `1` to `frequency_count`:
a cosine weight and a sine weight for each. -/
abbrev FourierSeriesWeights (frequency_count : ℕ) :=
  EuclideanSpace ℝ (↥(Icc 1 frequency_count) × Fin 2)

/-! ### Squeezing the model is stretching the data -/

section Stretch

variable {Inputs : Type*} [SeminormedAddCommGroup Inputs] [NormedSpace ℝ Inputs]
  {Weights Examples : Type*}

/-- The outputs of a family of models at the training inputs, as a function of
the weights. A training rule that looks at the model only through its outputs
on the data looks at this.
Python: `lambda weights: [family(weights)(x) for x in data_inputs]`. -/
def GET_OUTPUTS_ON_DATA
    (family : Weights → Model Inputs)
    (data_inputs : InputPerExample Examples Inputs) :
    Weights → NumberPerExample Examples :=
  fun weights example_index => family weights (data_inputs example_index)

/-- **Squeezing the model is stretching the data.** The outputs of the squeezed
family at the training inputs are the outputs of the family at the training
inputs multiplied by the squeeze factor, for every setting of the weights. -/
theorem squeezed_family_on_the_data_is_the_family_on_the_stretched_data
    (family : Weights → Model Inputs)
    (squeeze_factor : ℝ)
    (data_inputs : InputPerExample Examples Inputs) :
    let squeezed_family :=
      fun weights => COMPRESS squeeze_factor (family weights)
    let stretched_inputs : InputPerExample Examples Inputs :=
      fun example_index => squeeze_factor • data_inputs example_index   -- every input, moved `squeeze_factor` times as far from zero
    let outputs_of_the_squeezed_family :=
      GET_OUTPUTS_ON_DATA squeezed_family data_inputs
    let outputs_on_the_stretched_data :=
      GET_OUTPUTS_ON_DATA family stretched_inputs
    outputs_of_the_squeezed_family = outputs_on_the_stretched_data :=
  rfl

/-- **Same path, same answers.** Take any training rule that looks at the
model only through its outputs at the training inputs: gradient descent on any
loss is one. Run it on the squeezed family with the data, and on the family
with the stretched data. The weights are the same after every step, and the
trained squeezed model answers a new input as the other answers the stretched
new input. -/
theorem a_training_rule_that_reads_only_the_outputs_on_the_data_takes_the_same_path
    (family : Weights → Model Inputs)
    (squeeze_factor : ℝ)
    (data_inputs : InputPerExample Examples Inputs)
    (training_step : TrainingRule Weights Examples)
    (start_weights : Weights)
    (step_count : ℕ)
    (new_input : Inputs) :
    let squeezed_family :=
      fun weights => COMPRESS squeeze_factor (family weights)
    let stretched_inputs : InputPerExample Examples Inputs :=
      fun example_index => squeeze_factor • data_inputs example_index
    let outputs_of_the_squeezed_family :=
      GET_OUTPUTS_ON_DATA squeezed_family data_inputs
    let outputs_on_the_stretched_data :=
      GET_OUTPUTS_ON_DATA family stretched_inputs
    let trained_squeezed :=
      (training_step outputs_of_the_squeezed_family)^[step_count] start_weights
    let trained_on_stretched :=
      (training_step outputs_on_the_stretched_data)^[step_count] start_weights
    let same_weights := trained_squeezed = trained_on_stretched
    let same_answer  :=
      squeezed_family trained_squeezed new_input
        = family trained_on_stretched (squeeze_factor • new_input)
    same_weights ∧ same_answer :=
  ⟨rfl, rfl⟩

variable [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]

/-- A squeezed model that is linear in its weights is the model with the lift
read at the stretched input. -/
theorem squeezed_lifted_model_reads_the_lift_at_the_stretched_input
    (features : FeatureMap Inputs Weights)
    (squeeze_factor : ℝ)
    (weights : Weights) :
    let squeezed_features : FeatureMap Inputs Weights :=
      fun input => features (squeeze_factor • input)
    let model          := EVALUATE_LIFTED_MODEL features weights
    let squeezed_model := COMPRESS squeeze_factor model
    squeezed_model = EVALUATE_LIFTED_MODEL squeezed_features weights :=
  rfl

variable [CompleteSpace Weights] [Fintype Examples]

/-- **Gradient descent on a squeezed lift is gradient descent on the stretched
data.** For a model linear in its weights, with the squared error: the weights
after any number of steps are the same, and so is the answer at a new input. -/
theorem gradient_descent_on_a_squeezed_lift_is_gradient_descent_on_the_stretched_data
    (features : FeatureMap Inputs Weights)
    (squeeze_factor : ℝ)
    (data_inputs : InputPerExample Examples Inputs)
    (labels : EuclideanSpace ℝ Examples)
    (learning_rate : ℝ)
    (start_weights : Weights)
    (step_count : ℕ)
    (new_input : Inputs) :
    let squeezed_features : FeatureMap Inputs Weights :=
      fun input => features (squeeze_factor • input)
    let predict_squeezed :=
      PREDICT_ON_EXAMPLES fun example_index =>
        squeezed_features (data_inputs example_index)
    let predict_on_stretched :=
      PREDICT_ON_EXAMPLES fun example_index =>
        features (squeeze_factor • data_inputs example_index)
    let squeezed_step  :=
      TAKE_GRADIENT_STEP predict_squeezed labels learning_rate
    let stretched_step :=
      TAKE_GRADIENT_STEP predict_on_stretched labels learning_rate
    let trained_squeezed     := squeezed_step^[step_count] start_weights
    let trained_on_stretched := stretched_step^[step_count] start_weights
    let same_weights := trained_squeezed = trained_on_stretched
    let answer_of_the_squeezed_model :=
      EVALUATE_LIFTED_MODEL squeezed_features trained_squeezed new_input
    let answer_on_the_stretched_input :=
      EVALUATE_LIFTED_MODEL features trained_on_stretched
        (squeeze_factor • new_input)
    let same_answer  :=
      answer_of_the_squeezed_model = answer_on_the_stretched_input
    same_weights ∧ same_answer :=
  ⟨rfl, rfl⟩

end Stretch

/-! ### Collisions: a squeeze can make two inputs the same input -/

section Collisions

variable {model : Model ℝ} {period : ℝ} {squeeze_factor : ℝ}

/-- **Squeezing divides the period.** A model that repeats every `period`,
squeezed by a factor, repeats every `period / squeeze_factor`. -/
theorem squeezing_divides_the_period
    (model_repeats : Function.Periodic model period)
    (squeeze_ne_zero : squeeze_factor ≠ 0) :
    let squeezed_model  := COMPRESS squeeze_factor model
    let squeezed_period := period / squeeze_factor
    Function.Periodic squeezed_model squeezed_period := by
  unfold_named_pieces
  intro input
  show model (squeeze_factor • (input + period / squeeze_factor))
    = model (squeeze_factor • input)
  have stretched_input_moves_one_period :
      squeeze_factor • (input + period / squeeze_factor)
        = squeeze_factor • input + period := by
    simp only [smul_eq_mul]
    field_simp
  rw [stretched_input_moves_one_period]
  exact model_repeats _

/-- **Two inputs a whole number of periods apart, after the stretch, get one
output.** The squeezed model cannot tell them apart, whatever it is made of. -/
theorem a_squeezed_periodic_model_gives_one_output_at_inputs_whole_periods_apart_after_the_stretch
    (model_repeats : Function.Periodic model period)
    {input : ℝ}
    {other_input : ℝ}
    {period_count : ℤ}
    (stretched_gap_is_whole_periods :
      squeeze_factor * (input - other_input) = period_count * period) :
    let squeezed_model := COMPRESS squeeze_factor model
    squeezed_model input = squeezed_model other_input := by
  unfold_named_pieces
  show model (squeeze_factor • input) = model (squeeze_factor • other_input)
  have stretched_input_is_whole_periods_on :
      squeeze_factor • input
        = squeeze_factor • other_input + period_count * period := by
    simp only [smul_eq_mul]
    linarith
  rw [stretched_input_is_whole_periods_on]
  exact (model_repeats.int_mul period_count) _

/-- **On whole-number inputs the squeeze is known only up to the period.** A
squeeze and that squeeze plus the period give the same output at every whole
number. For the sine this is aliasing
(`frequency_and_its_alias_agree_on_whole_numbers`). -/
theorem on_whole_number_inputs_a_squeeze_and_the_squeeze_plus_the_period_give_the_same_outputs
    (model_repeats : Function.Periodic model period)
    (squeeze_factor : ℝ)
    (position : ℤ) :
    let squeezed_model         := COMPRESS squeeze_factor model
    let further_squeezed_model := COMPRESS (squeeze_factor + period) model
    further_squeezed_model (position : ℝ) = squeezed_model (position : ℝ) := by
  unfold_named_pieces
  show model ((squeeze_factor + period) • (position : ℝ))
    = model (squeeze_factor • (position : ℝ))
  have further_stretch_is_whole_periods_on :
      (squeeze_factor + period) • (position : ℝ)
        = squeeze_factor • (position : ℝ) + position * period := by
    simp only [smul_eq_mul]
    ring
  rw [further_stretch_is_whole_periods_on]
  exact (model_repeats.int_mul position) _

/-- **A collision costs half the squared gap of the labels.** If the squeeze
makes two inputs collide and their labels differ, the squared loss of the
squeezed model on the two points is at least half the squared gap of the
labels: it is one input with two labels. -/
theorem a_squeeze_that_makes_two_inputs_collide_costs_at_least_half_the_squared_gap_of_their_labels
    (model_repeats : Function.Periodic model period)
    {input : ℝ}
    {other_input : ℝ}
    {period_count : ℤ}
    (stretched_gap_is_whole_periods :
      squeeze_factor * (input - other_input) = period_count * period)
    (label : ℝ)
    (other_label : ℝ) :
    let squeezed_model := COMPRESS squeeze_factor model
    let loss_at_the_input := (squeezed_model input - label) ^ 2
    let loss_at_the_other :=
      (squeezed_model other_input - other_label) ^ 2
    let loss_on_the_two_points := loss_at_the_input + loss_at_the_other
    let floor := (label - other_label) ^ 2 / 2      -- what one answer for two labels costs at least
    floor ≤ loss_on_the_two_points := by
  unfold_named_pieces
  set squeezed_model := COMPRESS squeeze_factor model
  -- The two inputs are one input to the squeezed model.
  have same_output : squeezed_model input = squeezed_model other_input :=
    a_squeezed_periodic_model_gives_one_output_at_inputs_whole_periods_apart_after_the_stretch
      model_repeats stretched_gap_is_whole_periods
  set output := squeezed_model input with output_def
  have one_answer_for_two_labels :
      (output - label) ^ 2 + (output - other_label) ^ 2
        = 2 * (output - (label + other_label) / 2) ^ 2
          + (label - other_label) ^ 2 / 2 :=
    ContradictingLabels.two_labels_at_one_input_cost_twice_the_miss_of_the_mean_plus_half_their_squared_gap
      output label other_label
  rw [← same_output, one_answer_for_two_labels]
  have twice_a_square_is_not_negative :
      0 ≤ 2 * (output - (label + other_label) / 2) ^ 2 := by positivity
  linarith

/-- **On an even grid a whole-number squeeze makes points collide.** Take
`input_count` evenly spaced inputs over one period `2 * PI`. Two of them get
the same output from the model squeezed by `squeeze` when `input_count` divides
`squeeze` times the gap of their indices. So the squeezed model tells apart at
most `input_count / gcd(squeeze, input_count)` of the inputs. -/
theorem on_an_even_grid_a_whole_number_squeeze_makes_two_points_collide
    (model_repeats : Function.Periodic model (2 * PI))
    {input_count : ℕ}
    (count_pos : 0 < input_count)
    (squeeze : ℕ)
    {index : ℤ}
    {other_index : ℤ}
    {period_count : ℤ}
    (count_divides_the_stretched_gap :
      (squeeze : ℤ) * (index - other_index) = period_count * input_count) :
    let input_at := fun index : ℤ => 2 * PI * index / input_count
    let squeezed_model := COMPRESS (squeeze : ℝ) model
    let output       := squeezed_model (input_at index)
    let other_output := squeezed_model (input_at other_index)
    output = other_output := by
  unfold_named_pieces
  have count_ne_zero : (input_count : ℝ) ≠ 0 := by positivity
  have stretched_gap_in_reals :
      (squeeze : ℝ) * ((index : ℝ) - other_index)
        = period_count * input_count := by
    exact_mod_cast count_divides_the_stretched_gap
  refine a_squeezed_periodic_model_gives_one_output_at_inputs_whole_periods_apart_after_the_stretch
    model_repeats (period_count := period_count) ?_
  show (squeeze : ℝ)
      * (2 * PI * index / input_count - 2 * PI * other_index / input_count)
    = period_count * (2 * PI)
  calc (squeeze : ℝ)
        * (2 * PI * index / input_count - 2 * PI * other_index / input_count)
      = 2 * PI / input_count
          * ((squeeze : ℝ) * ((index : ℝ) - other_index)) := by ring
    _ = 2 * PI / input_count * (period_count * input_count) := by
          rw [stretched_gap_in_reals]
    _ = period_count * (2 * PI) * ((input_count : ℝ) / input_count) := by ring
    _ = period_count * (2 * PI) := by rw [div_self count_ne_zero, mul_one]

/-- **A squeezed wave can be unable to fit two points that the wave fits.**
The wave `cosine_weight * cos input + sine_weight * sin input` fits the label 1
at the input 0 and the label -1 at the input `PI / 2`. Squeezed by 4 it is
nearer to every label, and it reads the two inputs as one, so every setting of
its weights has a squared loss of at least 2 on the two points. Starting
nearer is not learning faster. -/
theorem a_squeezed_wave_cannot_fit_two_points_that_the_wave_fits :
    let wave := fun weights : CosineSinePair =>
      EVALUATE_LIFTED_MODEL (LIFT_BY_FOURIER 1) weights
    let the_wave_fits_both_points :=
      ∃ weights, wave weights 0 = 1 ∧ wave weights (PI / 2) = -1
    let the_squeezed_wave_fits_neither_way :=
      ∀ weights,
        2 ≤ (COMPRESS 4 (wave weights) 0 - 1) ^ 2
          + (COMPRESS 4 (wave weights) (PI / 2) - (-1)) ^ 2
    the_wave_fits_both_points ∧ the_squeezed_wave_fits_neither_way := by
  unfold_named_pieces
  set wave := fun weights : CosineSinePair =>
    EVALUATE_LIFTED_MODEL (LIFT_BY_FOURIER 1) weights with wave_def
  -- The wave, written out.
  have wave_written_out : ∀ (cosine_weight sine_weight input : ℝ),
      wave !₂[cosine_weight, sine_weight] input
        = cosine_weight * Real.cos (1 * input)
          + sine_weight * Real.sin (1 * input) :=
    fun cosine_weight sine_weight input =>
      flat_plane_over_the_circle_is_a_wave 1 cosine_weight sine_weight input
  refine ⟨⟨!₂[1, -1], ?_, ?_⟩, ?_⟩
  · rw [wave_written_out]
    simp
  · rw [wave_written_out]
    simp
  · intro weights
    -- Every pair of weights is a cosine weight and a sine weight.
    obtain ⟨cosine_weight, sine_weight, weights_are_a_pair⟩ :
        ∃ cosine_weight sine_weight : ℝ,
          weights = !₂[cosine_weight, sine_weight] :=
      ⟨weights 0, weights 1, by ext i; fin_cases i <;> simp⟩
    subst weights_are_a_pair
    have wave_repeats :
        Function.Periodic (wave !₂[cosine_weight, sine_weight]) (2 * PI) := by
      intro input
      rw [wave_written_out, wave_written_out, one_mul, one_mul,
        show (2 * PI : ℝ) = 2 * π from rfl, Real.cos_add_two_pi,
        Real.sin_add_two_pi]
    have floor :=
      a_squeeze_that_makes_two_inputs_collide_costs_at_least_half_the_squared_gap_of_their_labels
        wave_repeats (squeeze_factor := 4) (input := 0) (other_input := PI / 2)
        (period_count := -1) (by push_cast; ring) 1 (-1)
    have floor_is_two : ((1 : ℝ) - (-1)) ^ 2 / 2 = 2 := by norm_num
    simp only at floor
    linarith

end Collisions

/-! ### Spectral bias: the squeeze multiplies the frequencies that are learned -/

section SpectralBias

/-- The amplitude that a Fourier series with frequencies `1` to
`frequency_count`, squeezed by a whole number, has at a frequency: the
amplitude it had at `frequency / squeeze` when the squeeze divides the
frequency, and 0 at every other frequency.
Python: `amplitude[f // squeeze] if f % squeeze == 0 and 1 <= f // squeeze <= count else 0`. -/
noncomputable def GET_SQUEEZED_AMPLITUDE
    (squeeze : ℕ)
    (frequency_count : ℕ)
    (amplitude : ℕ → ℝ)
    (frequency : ℕ) : ℝ :=
  if squeeze ∣ frequency ∧ frequency / squeeze ∈ Icc 1 frequency_count
    then amplitude (frequency / squeeze)
    else 0

/-- At a multiple of the squeeze, the squeezed amplitude is the amplitude of
the frequency that was multiplied. -/
theorem squeezed_amplitude_at_a_multiple_of_the_squeeze
    {squeeze : ℕ}
    {frequency_count : ℕ}
    {base_frequency : ℕ}
    (amplitude : ℕ → ℝ)
    (squeeze_pos : 1 ≤ squeeze)
    (base_pos : 1 ≤ base_frequency)
    (base_le_count : base_frequency ≤ frequency_count) :
    let squeezed_amplitude :=
      GET_SQUEEZED_AMPLITUDE squeeze frequency_count amplitude
    let multiplied_frequency := squeeze * base_frequency
    squeezed_amplitude multiplied_frequency = amplitude base_frequency := by
  unfold_named_pieces
  have quotient : squeeze * base_frequency / squeeze = base_frequency :=
    Nat.mul_div_cancel_left base_frequency (by omega)
  unfold GET_SQUEEZED_AMPLITUDE
  rw [quotient]
  split_ifs with the_squeeze_divides_and_the_quotient_is_in_range
  · rfl
  · exact absurd
      ⟨Dvd.intro base_frequency rfl, mem_Icc.mpr ⟨base_pos, base_le_count⟩⟩
      the_squeeze_divides_and_the_quotient_is_in_range

/-- At a frequency the squeeze does not divide, the squeezed amplitude is 0. -/
theorem squeezed_amplitude_is_zero_where_the_squeeze_does_not_divide
    {squeeze : ℕ}
    {frequency : ℕ}
    (frequency_count : ℕ)
    (amplitude : ℕ → ℝ)
    (squeeze_does_not_divide : ¬ squeeze ∣ frequency) :
    GET_SQUEEZED_AMPLITUDE squeeze frequency_count amplitude frequency = 0 := by
  unfold GET_SQUEEZED_AMPLITUDE
  split_ifs with the_squeeze_divides_and_the_quotient_is_in_range
  · exact absurd the_squeeze_divides_and_the_quotient_is_in_range.1
      squeeze_does_not_divide
  · rfl

/-- **The kernel of a squeezed Fourier series is a sum of cosines at the
multiplied frequencies.** Squeeze a Fourier series with frequencies `1` to
`frequency_count` by a whole number. Its kernel is the sum over the frequencies
`j` up to any `top_frequency` that is high enough of the squared squeezed
amplitude times `cos (j * gap)`. -/
theorem squeezed_fourier_series_kernel_is_a_sum_of_cosines_at_the_multiplied_frequencies
    (squeeze : ℕ)
    (frequency_count : ℕ)
    (top_frequency : ℕ)
    (amplitude : ℕ → ℝ)
    (squeeze_pos : 1 ≤ squeeze)
    (top_is_high_enough : squeeze * frequency_count ≤ top_frequency)
    (input : ℝ)
    (other_input : ℝ) :
    let features := LIFT_BY_FOURIER_SERIES frequency_count amplitude
    let squeezed_features := fun input : ℝ => features (squeeze * input)
    let kernel :=
      inner ℝ (squeezed_features input) (squeezed_features other_input)
    let squeezed_amplitude :=
      GET_SQUEEZED_AMPLITUDE squeeze frequency_count amplitude
    let gap := input - other_input
    let sum_of_cosines :=
      ∑ j ∈ Icc 1 top_frequency, squeezed_amplitude j ^ 2 * cos (j * gap)
    kernel = sum_of_cosines := by
  unfold_named_pieces
  set squeezed_amplitude :=
    GET_SQUEEZED_AMPLITUDE squeeze frequency_count amplitude
    with squeezed_amplitude_def
  set gap := input - other_input with gap_def
  -- The kernel of the series, read at the stretched inputs.
  have kernel_of_the_series :
      inner ℝ (LIFT_BY_FOURIER_SERIES frequency_count amplitude (squeeze * input))
          (LIFT_BY_FOURIER_SERIES frequency_count amplitude
            (squeeze * other_input))
        = ∑ k ∈ Icc 1 frequency_count,
          amplitude k ^ 2
            * cos (k * (squeeze * input - squeeze * other_input)) :=
    fourier_series_kernel_sees_only_the_gap frequency_count amplitude
      (squeeze * input) (squeeze * other_input)
  -- The frequencies with an amplitude are the multiples of the squeeze.
  have frequencies_with_an_amplitude :
      (Icc 1 top_frequency).filter
          (fun j => squeeze ∣ j ∧ j / squeeze ∈ Icc 1 frequency_count)
        = (Icc 1 frequency_count).image (fun k => squeeze * k) := by
    ext j
    simp only [mem_filter, mem_Icc, mem_image]
    constructor
    · rintro ⟨_, squeeze_divides, quotient_in_range⟩
      exact ⟨j / squeeze, quotient_in_range,
        Nat.mul_div_cancel' squeeze_divides⟩
    · rintro ⟨k, ⟨k_pos, k_le_count⟩, rfl⟩
      have quotient : squeeze * k / squeeze = k :=
        Nat.mul_div_cancel_left k (by omega)
      refine ⟨⟨?_, ?_⟩, Dvd.intro k rfl, ?_⟩
      · exact Nat.one_le_iff_ne_zero.mpr (Nat.mul_ne_zero (by omega) (by omega))
      · exact (Nat.mul_le_mul_left squeeze k_le_count).trans top_is_high_enough
      · rw [quotient]
        exact ⟨k_pos, k_le_count⟩
  have only_the_multiples_count :
      ∑ j ∈ Icc 1 top_frequency, squeezed_amplitude j ^ 2 * cos (j * gap)
        = ∑ j ∈ (Icc 1 top_frequency).filter
              (fun j => squeeze ∣ j ∧ j / squeeze ∈ Icc 1 frequency_count),
            amplitude (j / squeeze) ^ 2 * cos (j * gap) := by
    rw [sum_filter]
    refine sum_congr rfl fun j _ => ?_
    rw [squeezed_amplitude_def]
    unfold GET_SQUEEZED_AMPLITUDE
    split_ifs <;> simp
  rw [kernel_of_the_series, only_the_multiples_count,
    frequencies_with_an_amplitude,
    sum_image fun k _ other_k _ same_multiple =>
      Nat.eq_of_mul_eq_mul_left (by omega) same_multiple]
  refine sum_congr rfl fun k _ => ?_
  rw [Nat.mul_div_cancel_left k (by omega)]
  have same_angle :
      (k : ℝ) * (squeeze * input - squeeze * other_input)
        = ((squeeze * k : ℕ) : ℝ) * gap := by
    rw [gap_def]
    push_cast
    ring
  rw [same_angle]

/-- **A squeezed Fourier series stretches each sampled wave by its squeezed
amplitude.** `input_count` inputs evenly spaced over one period, and a Fourier
series squeezed by a whole number. The sampled wave of frequency `frequency` is
stretched by the kernel, by `input_count / 2` times the squared squeezed
amplitude at that frequency. -/
theorem squeezed_fourier_series_stretches_each_sampled_wave_by_its_squeezed_amplitude
    (input_count : ℕ)
    (frequency_count : ℕ)
    (top_frequency : ℕ)
    (squeeze : ℕ)
    (amplitude : ℕ → ℝ)
    (frequency : ℕ)
    (phase : ℝ)
    (squeeze_pos : 1 ≤ squeeze)
    (top_is_high_enough : squeeze * frequency_count ≤ top_frequency)
    (frequencies_below_half_count : 2 * top_frequency < input_count)
    (frequency_pos : 1 ≤ frequency)
    (frequency_le_top : frequency ≤ top_frequency) :
    let input_at := fun index : ℕ => 2 * PI * index / input_count
    let features := LIFT_BY_FOURIER_SERIES frequency_count amplitude
    let lifted_inputs := fun index : Fin input_count =>
      features (squeeze * input_at index)                      -- the squeezed series, at the data
    let predict := PREDICT_ON_EXAMPLES lifted_inputs
    let wave : EuclideanSpace ℝ (Fin input_count) :=
      WithLp.toLp 2 fun i => cos (frequency * input_at (i : ℕ) - phase)
    let squeezed_amplitude :=
      GET_SQUEEZED_AMPLITUDE squeeze frequency_count amplitude frequency
    let kernel_image := predict (adjoint predict wave)
    let stretched_wave :=
      (input_count / 2 * squeezed_amplitude ^ 2) • wave        -- the strength of the direction
    kernel_image = stretched_wave := by
  unfold_named_pieces
  exact fourier_direction_is_stretched input_count top_frequency
    (GET_SQUEEZED_AMPLITUDE squeeze frequency_count amplitude)
    (fun index : Fin input_count =>
      LIFT_BY_FOURIER_SERIES frequency_count amplitude
        (squeeze * (2 * PI * ((index : ℕ) : ℝ) / input_count)))
    (fun input_index other_index =>
      squeezed_fourier_series_kernel_is_a_sum_of_cosines_at_the_multiplied_frequencies
        squeeze frequency_count top_frequency amplitude squeeze_pos
        top_is_high_enough (2 * PI * ((input_index : ℕ) : ℝ) / input_count)
        (2 * PI * ((other_index : ℕ) : ℝ) / input_count))
    frequency phase frequencies_below_half_count frequency_pos frequency_le_top

/-- **The squeezed series learns frequency `squeeze * k` on the clock of
frequency `k`.** The error along the sampled wave of frequency
`squeeze * base_frequency` is multiplied at every step by
`1 - learning_rate * (input_count / 2 * amplitude base_frequency ^ 2)`: the
factor that the wave of frequency `base_frequency` has without the squeeze
(`fourier_spectral_bias`). -/
theorem squeezed_fourier_series_learns_the_multiplied_frequency_on_the_clock_of_the_frequency
    (input_count : ℕ)
    (frequency_count : ℕ)
    (squeeze : ℕ)
    (amplitude : ℕ → ℝ)
    (base_frequency : ℕ)
    (phase : ℝ)
    (squeeze_pos : 1 ≤ squeeze)
    (frequencies_below_half_count :
      2 * (squeeze * frequency_count) < input_count)
    (base_pos : 1 ≤ base_frequency)
    (base_le_count : base_frequency ≤ frequency_count)
    (labels : EuclideanSpace ℝ (Fin input_count))
    (learning_rate : ℝ)
    (start_weights : FourierSeriesWeights frequency_count)
    (step_count : ℕ) :
    let input_at := fun index : ℕ => 2 * PI * index / input_count
    let features := LIFT_BY_FOURIER_SERIES frequency_count amplitude
    let lifted_inputs := fun index : Fin input_count =>
      features (squeeze * input_at index)
    let predict := PREDICT_ON_EXAMPLES lifted_inputs
    let linear_predict :
        LinearPredictor (FourierSeriesWeights frequency_count)
          (EuclideanSpace ℝ (Fin input_count)) := predict
    let multiplied_frequency : ℕ := squeeze * base_frequency
    let wave : EuclideanSpace ℝ (Fin input_count) :=
      WithLp.toLp 2 fun i =>
        cos (multiplied_frequency * input_at (i : ℕ) - phase)
    let gradient_step := TAKE_GRADIENT_STEP predict labels learning_rate
    let trained_weights := gradient_step^[step_count] start_weights
    let start_residual   := GET_RESIDUAL linear_predict labels start_weights
    let trained_residual := GET_RESIDUAL linear_predict labels trained_weights
    let start_error   := inner ℝ wave start_residual
    let trained_error := inner ℝ wave trained_residual
    let share_left    :=
      (1 - learning_rate * (input_count / 2 * amplitude base_frequency ^ 2))
        ^ step_count  -- the clock of `base_frequency`, not of `squeeze * base_frequency`
    trained_error = share_left * start_error := by
  unfold_named_pieces
  -- The wave of the multiplied frequency has the strength of the base one.
  have same_amplitude :
      GET_SQUEEZED_AMPLITUDE squeeze frequency_count amplitude
          (squeeze * base_frequency)
        = amplitude base_frequency :=
    squeezed_amplitude_at_a_multiple_of_the_squeeze amplitude squeeze_pos
      base_pos base_le_count
  have wave_is_stretched :=
    squeezed_fourier_series_stretches_each_sampled_wave_by_its_squeezed_amplitude
      input_count frequency_count (squeeze * frequency_count) squeeze amplitude
      (squeeze * base_frequency) phase squeeze_pos le_rfl
      frequencies_below_half_count
      (Nat.one_le_iff_ne_zero.mpr (Nat.mul_ne_zero (by omega) (by omega)))
      (Nat.mul_le_mul_left squeeze base_le_count)
  simp only [same_amplitude] at wave_is_stretched
  exact each_direction_runs_on_its_own_clock _ labels learning_rate
    start_weights wave_is_stretched step_count

/-- **The squeezed series never learns a frequency that the squeeze does not
divide.** The error along the sampled wave of such a frequency is the same
after any number of steps as at the start. -/
theorem squeezed_fourier_series_never_learns_a_frequency_that_the_squeeze_does_not_divide
    (input_count : ℕ)
    (frequency_count : ℕ)
    (top_frequency : ℕ)
    (squeeze : ℕ)
    (amplitude : ℕ → ℝ)
    (frequency : ℕ)
    (phase : ℝ)
    (squeeze_pos : 1 ≤ squeeze)
    (top_is_high_enough : squeeze * frequency_count ≤ top_frequency)
    (frequencies_below_half_count : 2 * top_frequency < input_count)
    (frequency_pos : 1 ≤ frequency)
    (frequency_le_top : frequency ≤ top_frequency)
    (squeeze_does_not_divide : ¬ squeeze ∣ frequency)
    (labels : EuclideanSpace ℝ (Fin input_count))
    (learning_rate : ℝ)
    (start_weights : FourierSeriesWeights frequency_count)
    (step_count : ℕ) :
    let input_at := fun index : ℕ => 2 * PI * index / input_count
    let features := LIFT_BY_FOURIER_SERIES frequency_count amplitude
    let lifted_inputs := fun index : Fin input_count =>
      features (squeeze * input_at index)
    let predict := PREDICT_ON_EXAMPLES lifted_inputs
    let linear_predict :
        LinearPredictor (FourierSeriesWeights frequency_count)
          (EuclideanSpace ℝ (Fin input_count)) := predict
    let wave : EuclideanSpace ℝ (Fin input_count) :=
      WithLp.toLp 2 fun i => cos (frequency * input_at (i : ℕ) - phase)
    let gradient_step := TAKE_GRADIENT_STEP predict labels learning_rate
    let trained_weights := gradient_step^[step_count] start_weights
    let start_residual   := GET_RESIDUAL linear_predict labels start_weights
    let trained_residual := GET_RESIDUAL linear_predict labels trained_weights
    let start_error   := inner ℝ wave start_residual
    let trained_error := inner ℝ wave trained_residual
    trained_error = start_error := by
  unfold_named_pieces
  -- The squeezed series has nothing at this frequency: strength 0.
  have no_amplitude :
      GET_SQUEEZED_AMPLITUDE squeeze frequency_count amplitude frequency = 0 :=
    squeezed_amplitude_is_zero_where_the_squeeze_does_not_divide
      frequency_count amplitude squeeze_does_not_divide
  have wave_is_not_stretched :=
    squeezed_fourier_series_stretches_each_sampled_wave_by_its_squeezed_amplitude
      input_count frequency_count top_frequency squeeze amplitude frequency
      phase squeeze_pos top_is_high_enough frequencies_below_half_count
      frequency_pos frequency_le_top
  simp only [no_amplitude] at wave_is_not_stretched
  rw [show (input_count : ℝ) / 2 * (0 : ℝ) ^ 2 = 0 by ring]
    at wave_is_not_stretched
  have clock :=
    each_direction_runs_on_its_own_clock _ labels learning_rate start_weights
      wave_is_not_stretched step_count
  simpa using clock

/-- **With amplitudes one over the frequency, the squeeze multiplies the
strength of its multiples by its square.** The series with amplitude
`scale / k` at frequency `k` has strength `input_count / 2 * (scale / k) ^ 2`
along the wave of frequency `k`. Squeezed by `squeeze`, its strength along the
wave of frequency `squeeze * base_frequency` is that of `base_frequency`, which
is `squeeze ^ 2` times what the wave of frequency `squeeze * base_frequency`
had before. -/
theorem with_amplitudes_one_over_the_frequency_the_squeeze_multiplies_the_strength_of_its_multiples_by_its_square
    (input_count : ℕ)
    (scale : ℝ)
    {squeeze base_frequency : ℕ}
    (squeeze_pos : 1 ≤ squeeze)
    (base_pos : 1 ≤ base_frequency) :
    let amplitude := fun frequency : ℕ => scale / frequency
    let multiplied_frequency : ℕ := squeeze * base_frequency
    let strength_after_the_squeeze : ℝ :=
      input_count / 2 * amplitude base_frequency ^ 2
    let strength_before_the_squeeze : ℝ :=
      input_count / 2 * amplitude multiplied_frequency ^ 2
    strength_after_the_squeeze = squeeze ^ 2 * strength_before_the_squeeze := by
  unfold_named_pieces
  have squeeze_ne_zero : (squeeze : ℝ) ≠ 0 := by positivity
  have base_ne_zero : (base_frequency : ℝ) ≠ 0 := by positivity
  push_cast
  field_simp

end SpectralBias

end SquigglyLine
