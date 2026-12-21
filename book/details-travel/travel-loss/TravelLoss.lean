/-
A loss that measures travel.

The ordinary loss reads the error at one training point at a time, so it
cannot tell a squiggly curve from a smooth one (the chapter “What the loss cannot see”). The travel loss
measures the residual with the inverse kernel:

    travel_loss = ⟪K⁻¹ residual, residual⟫.

For a model that is linear in its weights it equals the squared distance from
the current weights to the nearest fit. It is the squared length of the
residual in the kernel's own space, not a new quantity.

The plain English is in `book/details-travel/travel-loss/README.md`.

* `travel_loss_equals_travel_squared`
* `travel_loss_does_not_read_one_input_at_a_time`
* `more_features_never_lengthen_the_trip`
* `start_and_its_mirror_average_to_zero_start_plus_start`
* `start_and_its_mirror_travel_no_less_on_average_than_the_zero_start`
-/
import «connection-to-the-wind-tunnel».«fourier-and-relu-bridge».Kernel

namespace SquigglyLine

open ContinuousLinearMap

variable {Weights BiggerWeights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup BiggerWeights] [InnerProductSpace ℝ BiggerWeights]
  [CompleteSpace BiggerWeights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]

/-- The travel loss: the residual measured by the inverse kernel.
Python: `residual @ solve(K, residual)` with `K = A @ A.T` and
`residual = labels - A @ weights`. -/
noncomputable def GET_TRAVEL_LOSS
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (labels : Outputs)
    (weights : Weights) : ℝ :=
  inner ℝ
    (kernel_inverse
      (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights))
    (GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights)

/-- **The travel loss is the travel, squared.** At any weights, the travel
loss equals the squared distance from those weights to the nearest fit. -/
theorem travel_loss_equals_travel_squared
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (labels : Outputs)
    (weights : Weights) :
    let linear_predict : LinearPredictor Weights Outputs := predict
    GET_TRAVEL_LOSS predict kernel_inverse labels weights
      = GET_TRAVEL linear_predict labels weights ^ 2 := by
  intro linear_predict
  have travel_is_pullback_length :
      GET_TRAVEL linear_predict labels weights
        = ‖adjoint predict
            (kernel_inverse (GET_RESIDUAL linear_predict labels weights))‖ :=
    travel_depends_on_the_kernel_only predict kernel_inverse
      kernel_inverse_works labels weights
  have pullback_length_squared :
      ‖adjoint predict
          (kernel_inverse (GET_RESIDUAL linear_predict labels weights))‖ ^ 2
        = inner ℝ
            (kernel_inverse (GET_RESIDUAL linear_predict labels weights))
            (GET_RESIDUAL linear_predict labels weights) :=
    length_of_pulled_back_solution_depends_on_kernel_only predict
      kernel_inverse kernel_inverse_works _
  rw [travel_is_pullback_length, pullback_length_squared]
  rfl

/-- **The travel loss does not read one input at a time.** Two models can have
the same output at the training point and the same label there, and
different travel losses. So the travel loss is not a function of the outputs
and the labels, which is what every loss of the chapter “What the loss cannot see” is. -/
theorem travel_loss_does_not_read_one_input_at_a_time :
    ∃ (predict other_predict : ℝ →L[ℝ] ℝ)
      (kernel_inverse other_kernel_inverse : ℝ → ℝ)
      (labels weights other_weights : ℝ),
      (∀ vector, predict (adjoint predict (kernel_inverse vector)) = vector)
      ∧ (∀ vector,
          other_predict (adjoint other_predict (other_kernel_inverse vector))
            = vector)
      ∧ predict weights = other_predict other_weights
      ∧ GET_TRAVEL_LOSS predict kernel_inverse labels weights
          ≠ GET_TRAVEL_LOSS other_predict other_kernel_inverse labels
              other_weights := by
  -- One feature of size 1 against one feature of size 2, both starting at
  -- zero with the label 1: the travel losses are 1 and 1/4.
  set double : ℝ →L[ℝ] ℝ := (2 : ℝ) • ContinuousLinearMap.id ℝ ℝ with double_def
  have double_is_its_own_adjoint : adjoint double = double := by
    symm
    rw [ContinuousLinearMap.eq_adjoint_iff]
    intro left right
    simp [double_def]
    ring
  refine ⟨ContinuousLinearMap.id ℝ ℝ, double, id, fun vector => vector / 4,
    1, 0, 0, ?_, ?_, ?_, ?_⟩
  · intro vector
    have identity_is_its_own_adjoint :
        adjoint (ContinuousLinearMap.id ℝ ℝ) = ContinuousLinearMap.id ℝ ℝ := by
      symm
      rw [ContinuousLinearMap.eq_adjoint_iff]
      intro left right
      simp
    rw [identity_is_its_own_adjoint]
    simp
  · intro vector
    rw [double_is_its_own_adjoint]
    simp [double_def]
    ring
  · simp
  · simp [GET_TRAVEL_LOSS, GET_RESIDUAL]

/-- **More features never lengthen the trip.** If a bigger model contains a
smaller one (`embed` puts the smaller model's weights inside the bigger
model's, keeping lengths and outputs), then from the same start the bigger
model's travel loss is no larger. This holds for every family of features and
says nothing about squiggle. -/
theorem more_features_never_lengthen_the_trip
    (predict : Weights →L[ℝ] Outputs)
    (bigger_predict : BiggerWeights →L[ℝ] Outputs)
    (embed : Weights →ₗᵢ[ℝ] BiggerWeights)
    (bigger_model_contains_smaller : ∀ weights,
      bigger_predict (embed weights) = predict weights)
    (kernel_inverse bigger_kernel_inverse : Outputs → Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (bigger_kernel_inverse_works : ∀ vector,
      bigger_predict (adjoint bigger_predict (bigger_kernel_inverse vector))
        = vector)
    (labels : Outputs)
    (weights : Weights) :
    GET_TRAVEL_LOSS bigger_predict bigger_kernel_inverse labels (embed weights)
      ≤ GET_TRAVEL_LOSS predict kernel_inverse labels weights := by
  set residual := GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels weights
    with residual_def
  have same_residual :
      GET_RESIDUAL (bigger_predict : BiggerWeights →ₗ[ℝ] Outputs) labels
        (embed weights) = residual := by
    simp [residual_def, GET_RESIDUAL, bigger_model_contains_smaller]
  set small_move := adjoint predict (kernel_inverse residual)
    with small_move_def
  set bigger_move := adjoint bigger_predict (bigger_kernel_inverse residual)
    with bigger_move_def
  have small_loss_is_length_squared :
      GET_TRAVEL_LOSS predict kernel_inverse labels weights
        = ‖small_move‖ ^ 2 :=
    (length_of_pulled_back_solution_depends_on_kernel_only predict
      kernel_inverse kernel_inverse_works residual).symm
  have bigger_loss_is_length_squared :
      GET_TRAVEL_LOSS bigger_predict bigger_kernel_inverse labels
          (embed weights) = ‖bigger_move‖ ^ 2 := by
    unfold GET_TRAVEL_LOSS
    rw [same_residual]
    exact (length_of_pulled_back_solution_depends_on_kernel_only
      bigger_predict bigger_kernel_inverse bigger_kernel_inverse_works
      residual).symm
  -- The smaller model's move, carried into the bigger model, cancels the
  -- same residual. The bigger model's own move is the shortest that does.
  have carried_move_cancels_residual :
      bigger_predict (embed small_move) = residual := by
    rw [bigger_model_contains_smaller, small_move_def,
      kernel_inverse_works residual]
  have bigger_move_squared_le :
      ‖bigger_move‖ ^ 2 ≤ ‖bigger_move‖ * ‖small_move‖ := by
    have squared_is_inner :
        ‖bigger_move‖ ^ 2 = inner ℝ bigger_move (embed small_move) := by
      rw [bigger_move_def, adjoint_inner_left, carried_move_cancels_residual]
      exact length_of_pulled_back_solution_depends_on_kernel_only
        bigger_predict bigger_kernel_inverse bigger_kernel_inverse_works
        residual
    rw [squared_is_inner]
    calc inner ℝ bigger_move (embed small_move)
        ≤ ‖bigger_move‖ * ‖embed small_move‖ := real_inner_le_norm _ _
      _ = ‖bigger_move‖ * ‖small_move‖ := by rw [embed.norm_map]
  have bigger_move_is_shorter : ‖bigger_move‖ ≤ ‖small_move‖ := by
    rcases eq_or_lt_of_le (norm_nonneg bigger_move) with is_zero | is_pos
    · rw [← is_zero]
      exact norm_nonneg _
    · have := bigger_move_squared_le
      rw [pow_two] at this
      exact le_of_mul_le_mul_left this is_pos
  rw [small_loss_is_length_squared, bigger_loss_is_length_squared]
  exact pow_le_pow_left₀ (norm_nonneg _) bigger_move_is_shorter 2

omit [CompleteSpace Weights] [CompleteSpace Outputs] in
/-- **A start and its mirror image.** A starting curve with outputs `start` at
the training points leaves the residual `labels - start`; its mirror image
`-start` leaves `labels + start`. The average of the two travel losses is the
zero start's travel loss plus the travel loss of the start curve itself. -/
theorem start_and_its_mirror_average_to_zero_start_plus_start
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs →L[ℝ] Outputs)
    (labels start : Outputs) :
    (GET_TRAVEL_LOSS predict kernel_inverse (labels - start) 0
        + GET_TRAVEL_LOSS predict kernel_inverse (labels + start) 0) / 2
      = GET_TRAVEL_LOSS predict kernel_inverse labels 0
        + GET_TRAVEL_LOSS predict kernel_inverse start 0 := by
  simp only [GET_TRAVEL_LOSS, GET_RESIDUAL, map_zero, sub_zero, map_sub,
    map_add, inner_sub_left, inner_sub_right, inner_add_left, inner_add_right]
  ring

/-- **A start and its mirror image travel no less, on average, than the zero
start.** A random-phase sine start is as likely as its mirror image (move the
phase by a half turn), so on average it does not shorten the trip. -/
theorem start_and_its_mirror_travel_no_less_on_average_than_the_zero_start
    (predict : Weights →L[ℝ] Outputs)
    (kernel_inverse : Outputs →L[ℝ] Outputs)
    (kernel_inverse_works : ∀ vector,
      predict (adjoint predict (kernel_inverse vector)) = vector)
    (labels start : Outputs) :
    GET_TRAVEL_LOSS predict kernel_inverse labels 0
      ≤ (GET_TRAVEL_LOSS predict kernel_inverse (labels - start) 0
          + GET_TRAVEL_LOSS predict kernel_inverse (labels + start) 0) / 2 := by
  rw [start_and_its_mirror_average_to_zero_start_plus_start]
  have start_loss_nonneg :
      0 ≤ GET_TRAVEL_LOSS predict kernel_inverse start 0 := by
    have loss_is_length_squared :
        GET_TRAVEL_LOSS predict kernel_inverse start 0
          = ‖adjoint predict (kernel_inverse start)‖ ^ 2 := by
      simp only [GET_TRAVEL_LOSS, GET_RESIDUAL, map_zero, sub_zero]
      exact (length_of_pulled_back_solution_depends_on_kernel_only predict
        kernel_inverse kernel_inverse_works start).symm
    rw [loss_is_length_squared]
    positivity
  linarith

end SquigglyLine
