/-
Batch size and learning rate.

One set of weights and two batches of data, with features `first_predict` and
`second_predict` and labels `first_labels` and `second_labels`.

* `two_small_steps_against_one_big_step` : a step on the first batch and then a step on
  the second is one step on both at once, minus `learning_rate ^ 2` times the
  second batch's view of what the first step changed.
* `two_small_steps_equal_one_big_step_for_separate_batches` : if the model sees no input of one
  batch as like any input of the other, the two are equal.
* `linear_scaling_rule` : with the push averaged over a batch of size
  `batch_size`, two steps at learning rate `learning_rate` are, up to that
  correction, one step on the batch of size `2 * batch_size` at learning rate
  `2 * learning_rate`.
* `three_small_steps_against_one_big_step_have_a_term_of_order_the_step_size_cubed` :
  with three batches the steps one after another are one step on all three, minus
  `learning_rate ^ 2` times three terms (one for each pair of batches, the later
  batch looking at what the earlier step changed), plus `learning_rate ^ 3` times
  one term that passes through all three batches.

In plain English, for three batches. Each step moves the weights by the learning
rate times the push of its batch. The push of a later batch is computed after the
earlier steps, so it differs from the push at the start by the learning rate times
what the earlier steps did to the outputs of that batch. The third push is changed
by the first step, by the second step, and by the part of the second step that was
itself changed by the first: that last part carries three factors of the learning rate.
-/
import «connection-to-generalisation-and-robustness».«pruning-and-forgetting».Forgetting

namespace SquigglyLine

open ContinuousLinearMap

variable {Weights FirstOutputs SecondOutputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup FirstOutputs] [InnerProductSpace ℝ FirstOutputs]
  [CompleteSpace FirstOutputs]
  [NormedAddCommGroup SecondOutputs] [InnerProductSpace ℝ SecondOutputs]
  [CompleteSpace SecondOutputs]
  (first_predict : Weights →L[ℝ] FirstOutputs)
  (second_predict : Weights →L[ℝ] SecondOutputs)
  (first_labels : FirstOutputs) (second_labels : SecondOutputs)

/-- **Two small steps against one big step.** A step on the first batch and
then a step on the second equals one step on both batches at once, minus
`learning_rate ^ 2` times a term that passes through the kernel between the
batches. -/
theorem two_small_steps_against_one_big_step
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels learning_rate
        (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
    let first_residual :=
      GET_RESIDUAL first_linear_predict first_labels weights
    let second_residual :=
      GET_RESIDUAL second_linear_predict second_labels weights
    let one_big_step :=
      weights + learning_rate • (adjoint first_predict first_residual
        + adjoint second_predict second_residual)
    let correction :=
      learning_rate ^ 2 •
        adjoint second_predict
          (second_predict (adjoint first_predict first_residual))  -- the first step moved the second batch's outputs
    two_steps = one_big_step - correction := by
  unfold_named_pieces
  -- The second step sees the error as the first step left it.
  have step :
      GET_RESIDUAL (second_predict : Weights →ₗ[ℝ] SecondOutputs) second_labels
          (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
        = GET_RESIDUAL (second_predict : Weights →ₗ[ℝ] SecondOutputs)
            second_labels weights
          - learning_rate • second_predict (adjoint first_predict
            (GET_RESIDUAL (first_predict : Weights →ₗ[ℝ] FirstOutputs)
              first_labels weights)) :=
    forgetting_goes_through_the_cross_kernel second_predict first_predict second_labels
      first_labels learning_rate weights
  rw [TAKE_GRADIENT_STEP, step, map_sub, map_smul, TAKE_GRADIENT_STEP]
  module

/-- **When the batches share nothing, the two are equal.** -/
theorem two_small_steps_equal_one_big_step_for_separate_batches
    (cross_kernel_zero : ∀ vector,
      second_predict (adjoint first_predict vector) = 0)
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels learning_rate
        (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
    let first_residual :=
      GET_RESIDUAL first_linear_predict first_labels weights
    let second_residual :=
      GET_RESIDUAL second_linear_predict second_labels weights
    let one_big_step :=
      weights + learning_rate • (adjoint first_predict first_residual
        + adjoint second_predict second_residual)
    two_steps = one_big_step := by
  unfold_named_pieces
  have step :
      TAKE_GRADIENT_STEP second_predict second_labels learning_rate
          (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
        = weights + learning_rate • (adjoint first_predict
              (GET_RESIDUAL (first_predict : Weights →ₗ[ℝ] FirstOutputs)
                first_labels weights)
            + adjoint second_predict
              (GET_RESIDUAL (second_predict : Weights →ₗ[ℝ] SecondOutputs)
                second_labels weights))
          - learning_rate ^ 2 • adjoint second_predict (second_predict
            (adjoint first_predict
              (GET_RESIDUAL (first_predict : Weights →ₗ[ℝ] FirstOutputs)
                first_labels weights))) :=
    two_small_steps_against_one_big_step first_predict second_predict first_labels
      second_labels learning_rate weights
  rw [step, cross_kernel_zero, map_zero, smul_zero, sub_zero]

/-- **The linear scaling rule.** With the push averaged over a batch of size
`batch_size`, two steps at learning rate `learning_rate` are one step on the
batch of size `2 * batch_size` at learning rate `2 * learning_rate`, minus the
correction, which is of order `learning_rate ^ 2`. -/
theorem linear_scaling_rule
    (learning_rate : ℝ)
    (batch_size : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let averaged_rate := learning_rate / batch_size  -- the push is averaged over the batch
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels averaged_rate
        (TAKE_GRADIENT_STEP first_predict first_labels averaged_rate weights)
    let first_residual :=
      GET_RESIDUAL first_linear_predict first_labels weights
    let second_residual :=
      GET_RESIDUAL second_linear_predict second_labels weights
    let doubled_rate := 2 * learning_rate / (2 * batch_size)  -- twice the batch at twice the rate
    let combined_step :=
      weights + doubled_rate • (adjoint first_predict first_residual
        + adjoint second_predict second_residual)
    let correction :=
      averaged_rate ^ 2 •
        adjoint second_predict
          (second_predict (adjoint first_predict first_residual))
    two_steps = combined_step - correction := by
  unfold_named_pieces
  have step :
      TAKE_GRADIENT_STEP second_predict second_labels (learning_rate / batch_size)
          (TAKE_GRADIENT_STEP first_predict first_labels
            (learning_rate / batch_size) weights)
        = weights + (learning_rate / batch_size) • (adjoint first_predict
              (GET_RESIDUAL (first_predict : Weights →ₗ[ℝ] FirstOutputs)
                first_labels weights)
            + adjoint second_predict
              (GET_RESIDUAL (second_predict : Weights →ₗ[ℝ] SecondOutputs)
                second_labels weights))
          - (learning_rate / batch_size) ^ 2 • adjoint second_predict
            (second_predict (adjoint first_predict
              (GET_RESIDUAL (first_predict : Weights →ₗ[ℝ] FirstOutputs)
                first_labels weights))) :=
    two_small_steps_against_one_big_step first_predict second_predict first_labels
      second_labels (learning_rate / batch_size) weights
  rw [step, mul_div_mul_left learning_rate batch_size two_ne_zero]

variable {ThirdOutputs : Type*}
  [NormedAddCommGroup ThirdOutputs] [InnerProductSpace ℝ ThirdOutputs]
  [CompleteSpace ThirdOutputs]
  (third_predict : Weights →L[ℝ] ThirdOutputs) (third_labels : ThirdOutputs)

/-- **Three small steps against one big step have a term of order the step size
cubed.** A step on each of three batches in turn equals one step on all three at
once, minus `learning_rate ^ 2` times one term for each pair of batches, plus
`learning_rate ^ 3` times a term that passes through all three. -/
theorem three_small_steps_against_one_big_step_have_a_term_of_order_the_step_size_cubed
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let third_linear_predict : LinearPredictor Weights ThirdOutputs :=
      third_predict
    let three_steps :=
      TAKE_GRADIENT_STEP third_predict third_labels learning_rate
        (TAKE_GRADIENT_STEP second_predict second_labels learning_rate
          (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights))
    let first_push :=
      adjoint first_predict (GET_RESIDUAL first_linear_predict first_labels weights)
    let second_push :=
      adjoint second_predict (GET_RESIDUAL second_linear_predict second_labels weights)
    let third_push :=
      adjoint third_predict (GET_RESIDUAL third_linear_predict third_labels weights)
    let one_big_step :=
      weights + learning_rate • (first_push + second_push + third_push)
    let second_order :=
      learning_rate ^ 2 •
        (adjoint second_predict (second_predict first_push)
          + adjoint third_predict (third_predict first_push)
          + adjoint third_predict (third_predict second_push))  -- one term for each pair of batches
    let third_order :=
      learning_rate ^ 3 •
        adjoint third_predict (third_predict
          (adjoint second_predict (second_predict first_push)))  -- through all three batches
    three_steps = one_big_step - second_order + third_order := by
  intro first_linear_predict second_linear_predict third_linear_predict three_steps
    first_push second_push third_push one_big_step second_order third_order
  simp only [three_steps, first_push, second_push, third_push, one_big_step,
    second_order, third_order, first_linear_predict, second_linear_predict,
    third_linear_predict, TAKE_GRADIENT_STEP, GET_RESIDUAL,
    ContinuousLinearMap.coe_coe, map_add, map_sub, map_smul]
  module

/-- **Three small steps equal one big step for separate batches.** If no later
batch sees an input of an earlier batch as like any of its own, a step on each
of the three in turn is one step on all three at once. -/
theorem three_small_steps_equal_one_big_step_for_separate_batches
    (second_sees_nothing_of_the_first : ∀ vector,
      second_predict (adjoint first_predict vector) = 0)
    (third_sees_nothing_of_the_first : ∀ vector,
      third_predict (adjoint first_predict vector) = 0)
    (third_sees_nothing_of_the_second : ∀ vector,
      third_predict (adjoint second_predict vector) = 0)
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let third_linear_predict : LinearPredictor Weights ThirdOutputs :=
      third_predict
    let three_steps :=
      TAKE_GRADIENT_STEP third_predict third_labels learning_rate
        (TAKE_GRADIENT_STEP second_predict second_labels learning_rate
          (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights))
    let one_big_step :=
      weights + learning_rate •
        (adjoint first_predict (GET_RESIDUAL first_linear_predict first_labels weights)
          + adjoint second_predict
              (GET_RESIDUAL second_linear_predict second_labels weights)
          + adjoint third_predict
              (GET_RESIDUAL third_linear_predict third_labels weights))
    three_steps = one_big_step := by
  intro first_linear_predict second_linear_predict third_linear_predict three_steps
    one_big_step
  have the_three_steps :=
    three_small_steps_against_one_big_step_have_a_term_of_order_the_step_size_cubed
      first_predict second_predict first_labels second_labels third_predict third_labels
      learning_rate weights
  simp only [second_sees_nothing_of_the_first, third_sees_nothing_of_the_first,
    third_sees_nothing_of_the_second, map_zero, add_zero, smul_zero, sub_zero]
    at the_three_steps
  exact the_three_steps

/-- **Two small steps are within the step size squared of one big step.** The
distance between them is at most `learning_rate ^ 2` times the squared size of
the second batch's features times the size of the first push. -/
theorem two_small_steps_are_within_the_step_size_squared_of_one_big_step
    (learning_rate : ℝ)
    (weights : Weights) :
    let first_linear_predict : LinearPredictor Weights FirstOutputs :=
      first_predict
    let second_linear_predict : LinearPredictor Weights SecondOutputs :=
      second_predict
    let two_steps :=
      TAKE_GRADIENT_STEP second_predict second_labels learning_rate
        (TAKE_GRADIENT_STEP first_predict first_labels learning_rate weights)
    let first_push :=
      adjoint first_predict (GET_RESIDUAL first_linear_predict first_labels weights)
    let second_push :=
      adjoint second_predict (GET_RESIDUAL second_linear_predict second_labels weights)
    let one_big_step := weights + learning_rate • (first_push + second_push)
    ‖two_steps - one_big_step‖
      ≤ learning_rate ^ 2 * ‖second_predict‖ ^ 2 * ‖first_push‖ := by
  intro first_linear_predict second_linear_predict two_steps first_push second_push
    one_big_step
  have the_two_steps :=
    two_small_steps_against_one_big_step first_predict second_predict first_labels
      second_labels learning_rate weights
  have the_gap :
      two_steps - one_big_step
        = -(learning_rate ^ 2 • adjoint second_predict (second_predict first_push)) := by
    simp only [two_steps, one_big_step, first_push, second_push, first_linear_predict,
      second_linear_predict]
    rw [the_two_steps]
    abel
  rw [the_gap, norm_neg, norm_smul, Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _), mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ (sq_nonneg _)
  calc ‖adjoint second_predict (second_predict first_push)‖
      ≤ ‖adjoint second_predict‖ * ‖second_predict first_push‖ :=
        (adjoint second_predict).le_opNorm _
    _ ≤ ‖adjoint second_predict‖ * (‖second_predict‖ * ‖first_push‖) :=
        mul_le_mul_of_nonneg_left (second_predict.le_opNorm _) (norm_nonneg _)
    _ = ‖second_predict‖ ^ 2 * ‖first_push‖ := by
        rw [LinearIsometryEquiv.norm_map]
        ring

end SquigglyLine
