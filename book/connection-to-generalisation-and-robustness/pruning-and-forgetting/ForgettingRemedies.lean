/-
Catastrophic forgetting: the three remedies, and what more parameters do.

`Forgetting.lean` proves that a step on a new task reaches the old task only
through the cross kernel. This file is about what is done against it, in the
same model: one set of weights, an old task with features `predict` and labels
`labels`, a new task with features `new_predict` and labels `new_labels`, and a
model that is linear in its weights.

The plain English of the proofs.

* **Frozen directions.** If the old features cannot see a move of the weights
  (`predict move = 0`), the old errors after the move are the old errors
  before it (`a_move_the_old_features_cannot_see_forgets_nothing`). A model
  that is linear in its weights adds the effect of a move to its output, and
  here that effect is zero. Projecting each step on the new task onto such
  moves is called orthogonal gradient descent.
* **Replay.** A step on the sum of the two losses changes the old errors by
  two terms: the old task's own kernel applied to the old errors, which pulls
  them towards zero, and the cross kernel applied to the new errors, which is
  the forgetting (`a_replay_step_pulls_the_old_errors_back`). The proof
  multiplies out.
* **A penalty on important weights.** Let `best_weights` be weights at which
  the old loss has no slope. Then for any weights the squared old error is its
  value at `best_weights` plus the squared size of `predict (weights −
  best_weights)`
  (`the_old_loss_is_its_lowest_value_plus_a_penalty_on_the_move`). The cross
  term is the old error at the best weights matched against a change of the
  old outputs, and the no-slope condition says that is zero. So the penalty
  that weighs a move by the old task's curvature is the old loss itself, and
  its slope is the slope of the old loss
  (`the_slope_of_the_penalty_is_the_slope_of_the_old_loss`): a step with the
  penalty is a replay step. Keeping the curvature is as good as keeping the
  old data, in this model.
* **More parameters.** Take one old input with the features `old_feature` and
  one new input with the features `new_feature`. The nearest move of the
  weights that corrects the new output by `new_error` is
  `(new_error / new_kernel) × new_feature`, where `new_kernel` is the squared
  size of `new_feature`. It changes the old output by
  `cross_kernel / new_kernel × new_error`
  (`fitting_one_new_input_changes_an_old_output_by_the_similarity_ratio`), and
  no move that corrects the new output is shorter
  (`no_move_that_fits_the_new_input_is_shorter`, by the Cauchy–Schwarz
  inequality). So the forgetting is the similarity ratio
  `cross_kernel / new_kernel` and nothing else. More parameters help exactly
  when they make that ratio smaller, and it is zero when the two feature
  vectors are at right angles
  (`inputs_at_right_angles_forget_nothing`).
-/
import «connection-to-generalisation-and-robustness».«pruning-and-forgetting».Forgetting

namespace SquigglyLine

namespace ForgettingRemedies

open ContinuousLinearMap

variable {Weights Outputs NewOutputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
  [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
  [CompleteSpace Outputs]
  [NormedAddCommGroup NewOutputs] [InnerProductSpace ℝ NewOutputs]
  [CompleteSpace NewOutputs]

omit [CompleteSpace Weights] [CompleteSpace Outputs] in
/-- **A move the old features cannot see forgets nothing.** -/
theorem a_move_the_old_features_cannot_see_forgets_nothing
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (weights move : Weights)
    (old_features_cannot_see_the_move : predict move = 0) :
    let old_error_before := labels - predict weights
    let old_error_after := labels - predict (weights + move)
    old_error_after = old_error_before := by
  unfold_named_pieces
  rw [map_add, old_features_cannot_see_the_move, add_zero]

/-- **A replay step pulls the old errors back.** A step on the sum of the two
losses changes the old errors by the old kernel applied to the old errors and
by the cross kernel applied to the new errors. -/
theorem a_replay_step_pulls_the_old_errors_back
    (predict : Weights →L[ℝ] Outputs)
    (new_predict : Weights →L[ℝ] NewOutputs)
    (labels : Outputs)
    (new_labels : NewOutputs)
    (learning_rate : ℝ)
    (weights : Weights) :
    let old_error := labels - predict weights
    let new_error := new_labels - new_predict weights
    let stepped_weights :=
      weights + learning_rate • (adjoint predict old_error + adjoint new_predict new_error)
    let old_error_after := labels - predict stepped_weights
    let own_pull := predict (adjoint predict old_error)          -- the old kernel applied to the old error
    let cross_push := predict (adjoint new_predict new_error)    -- the cross kernel applied to the new error
    old_error_after = old_error - learning_rate • own_pull - learning_rate • cross_push := by
  unfold_named_pieces
  simp only [map_add, map_smul, smul_add]
  abel

/-- **The old loss is its lowest value plus a penalty on the move.** At weights
where the old loss has no slope, the squared old error at any other weights is
the squared old error there plus the squared change of the old outputs. -/
theorem the_old_loss_is_its_lowest_value_plus_a_penalty_on_the_move
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (best_weights weights : Weights)
    (old_loss_has_no_slope_at_the_best_weights :
      adjoint predict (labels - predict best_weights) = 0) :
    let old_error := labels - predict weights
    let lowest_old_error := labels - predict best_weights
    let change_of_the_old_outputs := predict (weights - best_weights)
    ‖old_error‖ ^ 2 = ‖lowest_old_error‖ ^ 2 + ‖change_of_the_old_outputs‖ ^ 2 := by
  unfold_named_pieces
  have split_the_error :
      labels - predict weights
        = (labels - predict best_weights) -
            predict (weights - best_weights) := by
    rw [map_sub]
    abel
  have cross_term_is_zero :
      inner ℝ (labels - predict best_weights) (predict (weights - best_weights))
          = 0 := by
    rw [← adjoint_inner_left, old_loss_has_no_slope_at_the_best_weights,
        inner_zero_left]
  rw [split_the_error, norm_sub_sq_real, cross_term_is_zero]
  ring

/-- **The slope of the penalty is the slope of the old loss.** So a step on
the new loss plus the penalty is a replay step. -/
theorem the_slope_of_the_penalty_is_the_slope_of_the_old_loss
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (best_weights weights : Weights)
    (old_loss_has_no_slope_at_the_best_weights :
      adjoint predict (labels - predict best_weights) = 0) :
    let old_error := labels - predict weights
    let slope_of_the_penalty := adjoint predict (predict (weights - best_weights))
    let slope_of_the_old_loss := - adjoint predict old_error
    slope_of_the_penalty = slope_of_the_old_loss := by
  unfold_named_pieces
  have split_the_error :
      labels - predict weights
        = (labels - predict best_weights) -
            predict (weights - best_weights) := by
    rw [map_sub]
    abel
  have slope_split :
      adjoint predict (labels - predict weights)
        = adjoint predict (labels - predict best_weights)
          - adjoint predict (predict (weights - best_weights)) := by
    rw [split_the_error, map_sub (adjoint predict)]
  rw [slope_split, old_loss_has_no_slope_at_the_best_weights]
  simp

omit [CompleteSpace Weights] in
/-- **Fitting one new input changes an old output by the similarity ratio.**
The move `(new_error / new_kernel) • new_feature` corrects the new output by
`new_error` and changes the old output by `cross_kernel / new_kernel` times
`new_error`. -/
theorem fitting_one_new_input_changes_an_old_output_by_the_similarity_ratio
    (old_feature : Weights)
    {new_feature : Weights}
    (new_feature_ne_zero : new_feature ≠ 0)
    (new_error : ℝ) :
    let new_kernel := inner ℝ new_feature new_feature
    let cross_kernel := inner ℝ old_feature new_feature
    let move := (new_error / new_kernel) • new_feature
    let change_of_the_new_output := inner ℝ new_feature move
    let change_of_the_old_output := inner ℝ old_feature move
    change_of_the_new_output = new_error
      ∧ change_of_the_old_output = cross_kernel / new_kernel * new_error := by
  unfold_named_pieces
  have new_kernel_ne_zero : inner ℝ new_feature new_feature ≠ 0 :=
    inner_self_ne_zero.mpr new_feature_ne_zero
  constructor
  · rw [real_inner_smul_right]
    field_simp
  · rw [real_inner_smul_right]
    ring

omit [CompleteSpace Weights] in
/-- **No move that fits the new input is shorter.** -/
theorem no_move_that_fits_the_new_input_is_shorter
    {new_feature : Weights}
    (new_feature_ne_zero : new_feature ≠ 0)
    (new_error : ℝ)
    (other_move : Weights)
    (other_move_fits_the_new_input : inner ℝ new_feature other_move = new_error) :
    let new_kernel := inner ℝ new_feature new_feature
    let nearest_move := (new_error / new_kernel) • new_feature
    ‖nearest_move‖ ≤ ‖other_move‖ := by
  unfold_named_pieces
  have feature_size_pos : 0 < ‖new_feature‖ :=
      norm_pos_iff.mpr new_feature_ne_zero
  have new_kernel_is_the_squared_size :
      inner ℝ new_feature new_feature = ‖new_feature‖ ^ 2 :=
    real_inner_self_eq_norm_sq new_feature
  have size_of_the_nearest_move :
      ‖(new_error / inner ℝ new_feature new_feature) • new_feature‖
        = |new_error| / ‖new_feature‖ := by
    rw [norm_smul, Real.norm_eq_abs, abs_div, new_kernel_is_the_squared_size,
      abs_of_pos (pow_pos feature_size_pos 2)]
    field_simp
  have cauchy_schwarz : |new_error| ≤ ‖new_feature‖ * ‖other_move‖ := by
    rw [← other_move_fits_the_new_input]
    exact abs_real_inner_le_norm new_feature other_move
  rw [size_of_the_nearest_move, div_le_iff₀ feature_size_pos]
  linarith [cauchy_schwarz, mul_comm ‖new_feature‖ ‖other_move‖]

omit [CompleteSpace Weights] in
/-- **Inputs at right angles forget nothing.** If the old and the new feature
vectors are at right angles, fitting the new input leaves the old output
alone. -/
theorem inputs_at_right_angles_forget_nothing
    {old_feature new_feature : Weights}
    (features_are_at_right_angles : inner ℝ old_feature new_feature = 0)
    (new_error : ℝ) :
    let new_kernel := inner ℝ new_feature new_feature
    let move := (new_error / new_kernel) • new_feature
    inner ℝ old_feature move = 0 := by
  unfold_named_pieces
  rw [real_inner_smul_right, features_are_at_right_angles, mul_zero]

end ForgettingRemedies

end SquigglyLine
