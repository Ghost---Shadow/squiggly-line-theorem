/-
More training places never raise the noise.

`book/why-networks-obey-it/a-tent-stack-on-a-clock/README.md`, "The questions
people ask", has the measurement. The plain English of the proof is here.

A least squares fit with Gram matrix `G` (the sum over the training places of
`features * featuresᵀ`) and label noise of variance `noise²` predicts, at a
place with the features `u`, with the variance `noise² * uᵀ y`, where `y`
solves `G y = u`. One more training place with the features `v` adds `v vᵀ` to
`G`; the new solution `x` solves `G x + (vᵀ x) v = u`. Then

    uᵀ y - uᵀ x = (x - y)ᵀ G (x - y) + (vᵀ x)²,

and both terms on the right are not negative, because `G` is positive
semidefinite. So the variance at every new place only falls, and the noise part
of the test error, an average of these variances, only falls.

The theorem assumes that the two systems have solutions, which holds once the
training places determine the weights.
-/
import Mathlib.LinearAlgebra.Matrix.DotProduct
import Mathlib.LinearAlgebra.Matrix.Symmetric
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace SquigglyLine.TentClock

open Matrix

/-- **One more training place never raises the noise part.** With `G` symmetric
and positive semidefinite, `y` the solution before and `x` the solution after
one more place with the features `v`, the variance of the prediction at the
features `u` (per unit of noise variance) does not rise. -/
theorem one_more_training_place_never_raises_the_variance_of_a_prediction
    {Weights : Type*} [Fintype Weights]
    (gram : Matrix Weights Weights ℝ)
    (gram_is_symmetric : gram.IsSymm)
    (gram_is_positive_semidefinite : ∀ z, 0 ≤ z ⬝ᵥ (gram *ᵥ z))
    (new_place new_input before after : Weights → ℝ)
    (before_solves : gram *ᵥ before = new_input)
    (after_solves :
      gram *ᵥ after + (new_place ⬝ᵥ after) • new_place = new_input) :
    let variance_before := new_input ⬝ᵥ before
    let variance_after := new_input ⬝ᵥ after
    variance_after ≤ variance_before := by
  intro variance_before variance_after
  show new_input ⬝ᵥ after ≤ new_input ⬝ᵥ before
  have gram_moves_across (a b : Weights → ℝ) :
      a ⬝ᵥ (gram *ᵥ b) = b ⬝ᵥ (gram *ᵥ a) := by
    rw [dotProduct_mulVec, ← mulVec_transpose, gram_is_symmetric.eq,
      dotProduct_comm]
  have gram_after :
      gram *ᵥ after = new_input - (new_place ⬝ᵥ after) • new_place :=
    eq_sub_of_add_eq after_solves
  have gap_is_not_negative := gram_is_positive_semidefinite (after - before)
  have expand :
      (after - before) ⬝ᵥ (gram *ᵥ (after - before))
        = new_input ⬝ᵥ before - new_input ⬝ᵥ after
          - (new_place ⬝ᵥ after) ^ 2 := by
    have after_after : after ⬝ᵥ (gram *ᵥ after)
        = new_input ⬝ᵥ after - (new_place ⬝ᵥ after) ^ 2 := by
      rw [gram_after, dotProduct_sub, dotProduct_smul, smul_eq_mul,
        dotProduct_comm after new_input, dotProduct_comm after new_place]
      ring
    have after_before : after ⬝ᵥ (gram *ᵥ before) = new_input ⬝ᵥ after := by
      rw [before_solves, dotProduct_comm]
    have before_after : before ⬝ᵥ (gram *ᵥ after) = new_input ⬝ᵥ after := by
      rw [gram_moves_across, after_before]
    have before_before : before ⬝ᵥ (gram *ᵥ before) = new_input ⬝ᵥ before := by
      rw [before_solves, dotProduct_comm]
    rw [mulVec_sub, dotProduct_sub, sub_dotProduct, sub_dotProduct,
      after_after, after_before, before_after, before_before]
    ring
  nlinarith [sq_nonneg (new_place ⬝ᵥ after)]

end SquigglyLine.TentClock
