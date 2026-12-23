/-
The clock of a squeezed model on random inputs.

`SqueezeTraining.lean` proves the clock of a squeezed Fourier series on evenly
spaced inputs, where the sampled waves are directions of the kernel. On random
inputs they are not, and no factor per step is exact. What is exact is a
statement about the draw.

The plain proof. Draw the inputs uniformly on the circle, independently. The
squeezed model at an input is the model at `squeeze • input`, and a target of
the form `target (squeeze • input)` is the target at the same place. So
training the squeezed model on `inputs` is, weight for weight, training the
model on `squeeze • inputs` with the target as it is. Multiplying a uniform
point of the circle by a whole number that is not zero gives a uniform point
again, and independent points stay independent. So the two trainings have the
same law: whatever is counted on one (steps to a loss, the error along a wave)
has the same distribution on the other.

For a target of frequency `frequency`, `target (squeeze • input)` has the
frequency `squeeze × frequency`. So the squeezed model learns the frequency
`squeeze × frequency` from random inputs exactly as fast, in law, as the model
learns `frequency`.

Theorems:

* `on_random_inputs_a_squeeze_changes_the_target_and_not_the_law_of_training`
* `the_weights_of_a_series_after_gradient_descent_depend_continuously_on_the_inputs`
* `on_random_inputs_a_squeezed_fourier_series_has_the_clock_of_the_series_in_law`
-/
import Mathlib.Dynamics.Ergodic.AddCircle
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.Analysis.Normed.Lp.MeasurableSpace
import «the-squiggly-line-theorem».«any-function».SqueezeTraining

namespace SquigglyLine

open MeasureTheory Real Finset ContinuousLinearMap

/-- A full turn has a positive length, so the circle has its uniform measure. -/
local instance the_length_of_a_turn_is_positive : Fact (0 < 2 * π) :=
  ⟨Real.two_pi_pos⟩

/-- **On random inputs a squeeze changes the target and not the law of
training.** Draw the inputs uniformly on the circle, independently. Train the
squeezed family on the target read at `squeeze • input`, and train the family
itself on the target, with any training rule that reads the model through its
outputs on the data. The trained weights have the same law. -/
theorem on_random_inputs_a_squeeze_changes_the_target_and_not_the_law_of_training
    {period : ℝ}
    [Fact (0 < period)]
    {Examples Weights : Type*}
    [Fintype Examples]
    [MeasurableSpace Weights]
    (family : Weights → Model (AddCircle period))
    (target : Model (AddCircle period))
    (squeeze : ℕ)
    (squeeze_pos : 1 ≤ squeeze)
    (training_step :
      (Weights → NumberPerExample Examples) → NumberPerExample Examples
        → Weights → Weights)
    (start_weights : Weights)
    (step_count : ℕ)
    (training_is_measurable :
      Measurable fun inputs : Examples → AddCircle period =>
        (training_step (GET_OUTPUTS_ON_DATA family inputs)
          fun index => target (inputs index))^[step_count] start_weights) :
    let train_on_target := fun inputs : Examples → AddCircle period =>
      (training_step (GET_OUTPUTS_ON_DATA family inputs)
        fun index => target (inputs index))^[step_count] start_weights
    let squeezed_family := fun weights input => family weights (squeeze • input)
    let train_squeezed := fun inputs : Examples → AddCircle period =>
      (training_step (GET_OUTPUTS_ON_DATA squeezed_family inputs)
        fun index => target (squeeze • inputs index))^[step_count] start_weights
    let uniform_inputs :=
      Measure.pi fun _ : Examples => (volume : Measure (AddCircle period))
    let law_of_the_squeezed_training := uniform_inputs.map train_squeezed
    let law_of_the_plain_training    := uniform_inputs.map train_on_target
    law_of_the_squeezed_training = law_of_the_plain_training := by
  unfold_named_pieces
  -- Multiplying every input by the squeeze keeps the draw uniform.
  have stretch_keeps_one_input :
      MeasurePreserving (fun input : AddCircle period => squeeze • input)
        volume volume := by
    have := MeasureTheory.Measure.measurePreserving_zsmul (volume : Measure (AddCircle period))
      (n := (squeeze : ℤ)) (by exact_mod_cast (by omega : squeeze ≠ 0))
    simpa using this
  have stretch_keeps_the_draw :=
    measurePreserving_pi (ι := Examples)
      (fun _ => (volume : Measure (AddCircle period)))
      (fun _ => (volume : Measure (AddCircle period)))
      (fun _ => stretch_keeps_one_input)
  conv_rhs => rw [← stretch_keeps_the_draw.map_eq]
  rw [Measure.map_map training_is_measurable stretch_keeps_the_draw.measurable]
  rfl

/-- One step of gradient descent on the lifted inputs, written out: each
example pushes the weights along its own lift, by its own miss. -/
theorem a_gradient_step_adds_each_lift_times_its_miss
    {Examples Weights : Type*}
    [Fintype Examples]
    [NormedAddCommGroup Weights]
    [InnerProductSpace ℝ Weights]
    [CompleteSpace Weights]
    (lifted_inputs : Examples → Weights)
    (labels : EuclideanSpace ℝ Examples)
    (learning_rate : ℝ)
    (weights : Weights) :
    let predict := PREDICT_ON_EXAMPLES lifted_inputs
    let step := TAKE_GRADIENT_STEP predict labels learning_rate weights
    let miss := fun index => labels index - inner ℝ (lifted_inputs index) weights
    let push := ∑ index, miss index • lifted_inputs index
    step = weights + learning_rate • push := by
  unfold_named_pieces
  unfold TAKE_GRADIENT_STEP
  congr 2
  refine ext_inner_right ℝ fun other_weights => ?_
  rw [adjoint_inner_left, PiLp.inner_apply, sum_inner]
  refine sum_congr rfl fun index _ => ?_
  rw [real_inner_smul_left]
  simp [GET_RESIDUAL, PREDICT_ON_EXAMPLES, mul_comm]

/-- The weights after any number of steps of gradient descent move
continuously with the inputs, when the features and the target do. -/
theorem the_weights_of_a_series_after_gradient_descent_depend_continuously_on_the_inputs
    {Inputs Examples Weights : Type*}
    [TopologicalSpace Inputs]
    [Fintype Examples]
    [NormedAddCommGroup Weights]
    [InnerProductSpace ℝ Weights]
    [CompleteSpace Weights]
    (features : FeatureMap Inputs Weights)
    (features_are_continuous : Continuous features)
    (target : Model Inputs)
    (target_is_continuous : Continuous target)
    (learning_rate : ℝ)
    (start_weights : Weights)
    (step_count : ℕ) :
    Continuous fun inputs : Examples → Inputs =>
      (TAKE_GRADIENT_STEP
        (PREDICT_ON_EXAMPLES fun index => features (inputs index))
        (WithLp.toLp 2 fun index => target (inputs index))
        learning_rate)^[step_count] start_weights := by
  induction step_count with
  | zero => exact continuous_const
  | succ step_count so_far =>
    simp only [Function.iterate_succ_apply']
    simp only [a_gradient_step_adds_each_lift_times_its_miss]
    refine so_far.add (Continuous.const_smul ?_ learning_rate)
    refine continuous_finsetSum _ fun index _ => ?_
    have feature_moves : Continuous fun inputs : Examples → Inputs =>
        features (inputs index) :=
      features_are_continuous.comp (continuous_apply index)
    have target_moves : Continuous fun inputs : Examples → Inputs =>
        target (inputs index) :=
      target_is_continuous.comp (continuous_apply index)
    exact (target_moves.sub (feature_moves.inner so_far)).smul feature_moves

/-- The features of a Fourier series repeat after `2 * PI`, so they are
features of a point of the circle. -/
theorem the_features_of_a_fourier_series_repeat_every_turn
    (frequency_count : ℕ)
    (amplitude : ℕ → ℝ) :
    Function.Periodic (LIFT_BY_FOURIER_SERIES frequency_count amplitude) (2 * π) := by
  intro input
  unfold LIFT_BY_FOURIER_SERIES
  congr 1
  funext feature
  have turns : ((feature.1 : ℕ) : ℝ) * (input + 2 * π)
      = (feature.1 : ℕ) * input + ((feature.1 : ℕ) : ℕ) * (2 * π) := by ring
  simp only [turns, Real.cos_add_nat_mul_two_pi, Real.sin_add_nat_mul_two_pi]

/-- The Fourier series with frequencies `1` to `frequency_count`, read at a
point of the circle.
Python: `series(angle % (2 * pi))`. -/
noncomputable def LIFT_THE_CIRCLE_BY_FOURIER_SERIES
    (frequency_count : ℕ)
    (amplitude : ℕ → ℝ) :
    FeatureMap (AddCircle (2 * π)) (FourierSeriesWeights frequency_count) :=
  (the_features_of_a_fourier_series_repeat_every_turn frequency_count amplitude).lift

/-- **On random inputs a squeezed Fourier series has the clock of the series,
in law.** Draw the inputs uniformly on the circle, independently, and train by
gradient descent. The squeezed series on the target read at `squeeze • input`
ends with weights of the same law as the series itself on the target. With a
target of frequency `k`, the left side learns the frequency `squeeze × k`. -/
theorem on_random_inputs_a_squeezed_fourier_series_has_the_clock_of_the_series_in_law
    {Examples : Type*}
    [Fintype Examples]
    (frequency_count : ℕ)
    (amplitude : ℕ → ℝ)
    (target : Model (AddCircle (2 * π)))
    (target_is_continuous : Continuous target)
    (squeeze : ℕ)
    (squeeze_pos : 1 ≤ squeeze)
    (learning_rate : ℝ)
    (start_weights : FourierSeriesWeights frequency_count)
    (step_count : ℕ) :
    let features := LIFT_THE_CIRCLE_BY_FOURIER_SERIES frequency_count amplitude
    let train := fun (lift : FeatureMap (AddCircle (2 * π))
          (FourierSeriesWeights frequency_count))
        (goal : Model (AddCircle (2 * π)))
        (inputs : Examples → AddCircle (2 * π)) =>
      (TAKE_GRADIENT_STEP
        (PREDICT_ON_EXAMPLES fun index => lift (inputs index))
        (WithLp.toLp 2 fun index => goal (inputs index))
        learning_rate)^[step_count] start_weights
    let squeezed_features := fun input => features (squeeze • input)
    let multiplied_target := fun input => target (squeeze • input)
    let uniform_inputs :=
      Measure.pi fun _ : Examples => (volume : Measure (AddCircle (2 * π)))
    let law_of_the_squeezed_training :=
      uniform_inputs.map (train squeezed_features multiplied_target)
    let law_of_the_plain_training := uniform_inputs.map (train features target)
    law_of_the_squeezed_training = law_of_the_plain_training := by
  unfold_named_pieces
  have features_are_continuous :
      Continuous (LIFT_THE_CIRCLE_BY_FOURIER_SERIES frequency_count amplitude) := by
    refine continuous_coinduced_dom.mpr ?_
    show Continuous (LIFT_BY_FOURIER_SERIES frequency_count amplitude)
    refine (PiLp.continuous_toLp 2 _).comp (continuous_pi fun feature => ?_)
    split_ifs <;> fun_prop
  have training_is_continuous :=
    the_weights_of_a_series_after_gradient_descent_depend_continuously_on_the_inputs
      (Examples := Examples)
      (LIFT_THE_CIRCLE_BY_FOURIER_SERIES frequency_count amplitude)
      features_are_continuous target target_is_continuous learning_rate
      start_weights step_count
  have stretch_keeps_one_input :
      MeasurePreserving (fun input : AddCircle (2 * π) => squeeze • input)
        volume volume := by
    have := MeasureTheory.Measure.measurePreserving_zsmul (volume : Measure (AddCircle (2 * π)))
      (n := (squeeze : ℤ)) (by exact_mod_cast (by omega : squeeze ≠ 0))
    simpa using this
  have stretch_keeps_the_draw :=
    measurePreserving_pi (ι := Examples)
      (fun _ => (volume : Measure (AddCircle (2 * π))))
      (fun _ => (volume : Measure (AddCircle (2 * π))))
      (fun _ => stretch_keeps_one_input)
  conv_rhs => rw [← stretch_keeps_the_draw.map_eq]
  rw [Measure.map_map training_is_continuous.measurable
    stretch_keeps_the_draw.measurable]
  rfl

end SquigglyLine
