/-
The bridge, part 2: for training, a model is its kernel.

Take a model whose outputs on the data are linear in its weights: a Fourier
series in its coefficients, or a ReLU network in its last layer. Write
`predict` for the map from weights to outputs. The kernel is
`predict (adjoint predict vector)`, that is `K = A A†` with `A = predict`.

* `gradient_step_changes_residual_by_the_kernel`: one gradient step sends the error `residual` to
  `residual - learning_rate • K residual`. The weights do not appear.
* `travel_depends_on_the_kernel_only`: the distance to the nearest fit is the
  length of `A† K⁻¹ residual`, whose square is `⟪K⁻¹ residual, residual⟫`.

So two models with the same kernel are the same learner
(`same_kernel_gives_same_training_path`, `same_kernel_gives_same_travel`): gradient
descent takes them through the same errors, and their nearest fits are equally
far away. This is the exact sense in which the Fourier model and the ReLU
model can be equivalent.

* `TAKE_GRADIENT_STEP`                  one step of gradient descent;
* `gradient_step_changes_residual_by_the_kernel`               one step, seen on the residual;
* `length_of_pulled_back_solution_depends_on_kernel_only`       the squared length of `A† K⁻¹ residual`;
* `pulled_back_solution_is_at_most_as_long_as_any_move_with_that_change`
                                        no move that cancels the error is shorter;
* `travel_depends_on_the_kernel_only`     travel is the length of
                                        `A† K⁻¹ residual`;
* `same_kernel_gives_same_training_path`    same kernel, same training path;
* `same_kernel_gives_same_travel`              same kernel, same travel.
-/
import «connection-to-the-wind-tunnel».«wind-tunnel-and-polarizers».ExchangeRate

namespace SquigglyLine

open ContinuousLinearMap

variable {Weights OtherWeights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup OtherWeights] [InnerProductSpace ℝ OtherWeights]
  [CompleteSpace OtherWeights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- One step of gradient descent on the squared error
`‖labels - predict weights‖² / 2`.
Python: `weights + learning_rate * predict.T @ (labels - predict @ weights)`. -/
noncomputable def TAKE_GRADIENT_STEP
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : Weights) : Weights :=
  weights + learning_rate
    • adjoint predict
        (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights)

/-- **Gradient descent sees only the kernel.** One step sends the error
`residual` to `residual - learning_rate • K residual`. -/
theorem gradient_step_changes_residual_by_the_kernel
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let stepped_weights :=
      TAKE_GRADIENT_STEP predict labels learning_rate weights
    let residual_after := GET_RESIDUAL linear_predict labels stepped_weights
    let residual_before := GET_RESIDUAL linear_predict labels weights
    let kernel_applied  := predict (adjoint predict residual_before)  -- `K r`, with `K = A A†`
    residual_after = residual_before - learning_rate • kernel_applied := by
  unfold_named_pieces
  simp only [GET_RESIDUAL, TAKE_GRADIENT_STEP, ContinuousLinearMap.coe_coe,
    map_add, map_smul]
  abel

/-- The squared length of `A† K⁻¹ residual` is `⟪K⁻¹ residual, residual⟫`: it
depends on the kernel only. -/
theorem length_of_pulled_back_solution_depends_on_kernel_only
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (residual : Outputs) :
    let pullback_size := ‖adjoint predict (kernel_inverse residual)‖ ^ 2
    let kernel_form   := inner ℝ (kernel_inverse residual) residual
    pullback_size = kernel_form := by
  unfold_named_pieces
  rw [← real_inner_self_eq_norm_sq, adjoint_inner_left,
    kernel_inverse_works residual]

/-- **The move along the features is the shortest.** Any move of the weights
that changes the outputs by `residual` is at least as long as
`A† K⁻¹ residual`. -/
theorem pulled_back_solution_is_at_most_as_long_as_any_move_with_that_change
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (residual : Outputs)
    (move : Weights)
    (move_cancels : predict move = residual) :
    let pullback        := adjoint predict (kernel_inverse residual)
    let pullback_length := ‖pullback‖
    let move_length     := ‖move‖
    pullback_length ≤ move_length := by
  unfold_named_pieces
  have pullback_form_eq :
      inner ℝ (adjoint predict (kernel_inverse residual)) move
        = inner ℝ (kernel_inverse residual) residual := by
    rw [adjoint_inner_left, move_cancels]
  have squared_eq : ‖adjoint predict (kernel_inverse residual)‖ ^ 2
      = inner ℝ (kernel_inverse residual) residual :=
    length_of_pulled_back_solution_depends_on_kernel_only predict
      kernel_inverse kernel_inverse_works residual
  -- Cauchy-Schwarz: the squared length is the overlap with the move.
  have squared_le : ‖adjoint predict (kernel_inverse residual)‖ ^ 2
      ≤ ‖adjoint predict (kernel_inverse residual)‖ * ‖move‖ := by
    rw [squared_eq, ← pullback_form_eq]
    exact real_inner_le_norm _ _
  rcases eq_or_lt_of_le
    (norm_nonneg (adjoint predict (kernel_inverse residual)))
    with zero | positive
  · rw [← zero]
    exact norm_nonneg _
  · rw [sq] at squared_le
    exact le_of_mul_le_mul_left squared_le positive

/-- **Travel sees only the kernel.** If `kernel_inverse` inverts the kernel,
the distance from the start to the nearest fit is the length of
`A† K⁻¹ residual`. -/
theorem travel_depends_on_the_kernel_only
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (labels : Outputs)
    (start_weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let travel   := GET_TRAVEL linear_predict labels start_weights
    let residual := GET_RESIDUAL linear_predict labels start_weights
    let pullback := adjoint predict (kernel_inverse residual)  -- the move that cancels the residual
    travel = ‖pullback‖ := by
  unfold_named_pieces
  obtain ⟨residual, residual_def⟩ : ∃ residual,
      residual = GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels
        start_weights :=
    ⟨_, rfl⟩
  rw [← residual_def, GET_TRAVEL]
  refine IsLeast.csInf_eq ⟨⟨start_weights + adjoint predict
    (kernel_inverse residual), ?_, by simp⟩, ?_⟩
  · simp only [ContinuousLinearMap.coe_coe, map_add,
      kernel_inverse_works residual]
    simp [residual_def, GET_RESIDUAL]
  · -- Any fit must cancel the same residual; among such moves the one along
    -- the features is the shortest.
    rintro distance ⟨weights, weights_fit, rfl⟩
    have step_gives_residual :
        predict (weights - start_weights) = residual := by
      have predict_weights : predict weights = labels := weights_fit
      simp [residual_def, GET_RESIDUAL, map_sub, predict_weights]
    exact pulled_back_solution_is_at_most_as_long_as_any_move_with_that_change
      predict kernel_inverse kernel_inverse_works residual
      (weights - start_weights) step_gives_residual

variable {predict : Weights →L[ℝ] Outputs}
  {other_predict : OtherWeights →L[ℝ] Outputs}

/-- **Same kernel, same training path.** If two models have the same kernel
and start with the same error, gradient descent keeps their errors equal at
every step. -/
theorem same_kernel_gives_same_training_path
    (same_kernel : ∀ vector,
      predict (adjoint predict vector)
        = other_predict (adjoint other_predict vector))
    (labels : Outputs)
    (learning_rate : ℝ)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights)
    (step_count : ℕ) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let other_linear_predict : LinearPredictor OtherWeights Outputs :=
      other_predict
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] weights
    let other_trained_weights :=
      (TAKE_GRADIENT_STEP other_predict labels learning_rate)^[step_count]
        other_weights
    let residual       := GET_RESIDUAL linear_predict labels trained_weights
    let other_residual :=
      GET_RESIDUAL other_linear_predict labels other_trained_weights
    residual = other_residual := by
  unfold_named_pieces
  induction step_count with
  | zero => exact same_start_residual
  | succ previous_count earlier_case =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply',
      gradient_step_changes_residual_by_the_kernel,
      gradient_step_changes_residual_by_the_kernel, earlier_case,
      same_kernel]

/-- **Same kernel, same travel.** If two models have the same invertible
kernel and start with the same error, their nearest fits are equally far away
in parameter space. -/
theorem same_kernel_gives_same_travel
    (same_kernel : ∀ vector,
      predict (adjoint predict vector)
        = other_predict (adjoint other_predict vector))
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (labels : Outputs)
    {weights : Weights}
    {other_weights : OtherWeights}
    (same_start_residual :
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
        = GET_RESIDUAL (other_predict : OtherWeights →ₗ[ℝ] Outputs) labels
            other_weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    let other_linear_predict : LinearPredictor OtherWeights Outputs :=
      other_predict
    let travel       := GET_TRAVEL linear_predict labels weights
    let other_travel := GET_TRAVEL other_linear_predict labels other_weights
    travel = other_travel := by
  unfold_named_pieces
  have other_kernel_inverse_works : ∀ vector,
      other_predict (adjoint other_predict (kernel_inverse vector)) = vector :=
    fun vector => (same_kernel _).symm.trans (kernel_inverse_works vector)
  rw [travel_depends_on_the_kernel_only predict kernel_inverse
      kernel_inverse_works,
    travel_depends_on_the_kernel_only other_predict kernel_inverse
      other_kernel_inverse_works,
    ← same_start_residual]
  -- Two lengths are equal once their squares are, and both squares are
  -- `⟪K⁻¹ residual, residual⟫`.
  refine (sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _)).mp ?_
  exact (length_of_pulled_back_solution_depends_on_kernel_only predict
      kernel_inverse kernel_inverse_works _).trans
    (length_of_pulled_back_solution_depends_on_kernel_only other_predict
      kernel_inverse other_kernel_inverse_works _).symm

end SquigglyLine
