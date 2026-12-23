/-
Gradient descent from zero ends at the shortest weights that fit.

In plain English. The model is linear in its weights: `predict weights` is
the list of its outputs on the training set. The loss is half the squared
error, so one step of gradient descent moves the weights by the learning rate
times `adjoint predict` applied to the error (the features, each weighted by
its error).

1. A direction the features cannot see is a `direction` with
   `predict direction = 0`: moving the weights along it changes no output.
   Every step of gradient descent is at right angles to every such direction,
   because the inner product of `adjoint predict error` with `direction` is the
   inner product of `error` with `predict direction`, which is zero. Zero is
   at right angles to everything. So weights that start at zero stay at right
   angles to every direction the features cannot see, after any number of
   steps and for any learning rate
   (`gradient_descent_from_zero_never_moves_along_a_direction_the_features_cannot_see`).

2. Among all weights with the same outputs, the ones at right angles to every
   unseen direction are the shortest. Two weights with the same outputs differ
   by an unseen direction, and by Pythagoras the other one is longer by the
   length of that difference
   (`weights_with_no_part_the_features_cannot_see_are_the_shortest_with_their_outputs`).

3. Being at right angles survives a limit. So if gradient descent from zero
   converges, and its limit fits the labels, the limit is the shortest weights
   that fit (`gradient_descent_from_zero_ends_at_the_shortest_weights_that_fit`).

The standard names: the unseen directions are the kernel (null space) of the
feature map, the weights at right angles to it are in the closure of the row
space, and the shortest weights that fit are the minimum-norm interpolant, the
pseudoinverse solution. This is the implicit bias of gradient descent for
least squares.
-/
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Topology.Algebra.Order.LiminfLimsup

namespace SquigglyLine

namespace TentClock

open ContinuousLinearMap Filter Topology

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights] [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs] [CompleteSpace Outputs]

/-- **Gradient descent from zero never moves along a direction the features
cannot see.** After any number of steps, with any learning rate, the weights
are at right angles to every direction that changes no output. -/
theorem gradient_descent_from_zero_never_moves_along_a_direction_the_features_cannot_see
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : ℕ → Weights)
    (starts_at_zero : weights 0 = 0)
    (takes_gradient_steps :
      ∀ step, weights (step + 1)
        = weights step
          - learning_rate • adjoint predict (predict (weights step) - labels))
    (step : ℕ)
    {direction : Weights}
    (features_cannot_see_it : predict direction = 0) :
    inner ℝ (weights step) direction = 0 := by
  induction step with
  | zero => rw [starts_at_zero, inner_zero_left]
  | succ earlier_step earlier_claim =>
    -- The step is at right angles to the direction, and so were the earlier weights.
    rw [takes_gradient_steps, inner_sub_left, inner_smul_left, earlier_claim,
      adjoint_inner_left, features_cannot_see_it, inner_zero_right]
    simp

omit [CompleteSpace Weights] [CompleteSpace Outputs] in
/-- **Weights with no part the features cannot see are the shortest with their
outputs.** If the weights are at right angles to every direction that changes
no output, any other weights with the same outputs are at least as long. -/
theorem weights_with_no_part_the_features_cannot_see_are_the_shortest_with_their_outputs
    (predict : Weights →L[ℝ] Outputs)
    {weights other_weights : Weights}
    (no_unseen_part :
      ∀ direction, predict direction = 0 → inner ℝ weights direction = 0)
    (same_outputs : predict other_weights = predict weights) :
    ‖weights‖ ≤ ‖other_weights‖ := by
  -- The two differ by a direction the features cannot see.
  have difference_is_unseen : predict (other_weights - weights) = 0 := by
    rw [map_sub, same_outputs, sub_self]
  have at_right_angles : inner ℝ weights (other_weights - weights) = 0 :=
    no_unseen_part _ difference_is_unseen
  -- Pythagoras: the other weights are longer by the length of the difference.
  have pythagoras :
      ‖other_weights‖ ^ 2 = ‖weights‖ ^ 2 + ‖other_weights - weights‖ ^ 2 := by
    have split : other_weights = weights + (other_weights - weights) := by abel
    conv_lhs => rw [split]
    rw [norm_add_sq_real, at_right_angles]
    ring
  have squares : ‖weights‖ ^ 2 ≤ ‖other_weights‖ ^ 2 := by
    rw [pythagoras]
    nlinarith [sq_nonneg ‖other_weights - weights‖]
  exact le_of_sq_le_sq squares (norm_nonneg _)

/-- **Gradient descent from zero ends at the shortest weights that fit.** If
gradient descent on half the squared error, started at zero, converges, and
its limit fits the labels, then no other weights that fit are shorter. -/
theorem gradient_descent_from_zero_ends_at_the_shortest_weights_that_fit
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (weights : ℕ → Weights)
    (starts_at_zero : weights 0 = 0)
    (takes_gradient_steps :
      ∀ step, weights (step + 1)
        = weights step
          - learning_rate • adjoint predict (predict (weights step) - labels))
    {final_weights : Weights}
    (converges : Tendsto weights atTop (𝓝 final_weights))
    (final_weights_fit : predict final_weights = labels)
    {other_weights : Weights}
    (other_weights_fit : predict other_weights = labels) :
    ‖final_weights‖ ≤ ‖other_weights‖ := by
  refine weights_with_no_part_the_features_cannot_see_are_the_shortest_with_their_outputs
    predict ?_ (other_weights_fit.trans final_weights_fit.symm)
  intro direction features_cannot_see_it
  -- Every iterate is at right angles to the direction, and so is the limit.
  have inner_products_converge :
      Tendsto (fun step => inner ℝ (weights step) direction) atTop
        (𝓝 (inner ℝ final_weights direction)) :=
    (converges.inner tendsto_const_nhds)
  have every_inner_product_is_zero :
      (fun step => inner ℝ (weights step) direction) = fun _ => (0 : ℝ) := by
    funext step
    exact gradient_descent_from_zero_never_moves_along_a_direction_the_features_cannot_see
      predict labels learning_rate weights starts_at_zero takes_gradient_steps step
      features_cannot_see_it
  rw [every_inner_product_is_zero] at inner_products_converge
  exact tendsto_nhds_unique inner_products_converge tendsto_const_nhds

end TentClock

end SquigglyLine
