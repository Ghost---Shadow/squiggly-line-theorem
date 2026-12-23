/-
The loss of the whole trained layer is the sum of the losses of its directions.

The trained layer is linear in its weights: `features weights` is what it
says at the training places, one number per place. The loss is the squared
error plus weight decay times the squared length of the weights.

**The proof in plain English.** The matrix `featuresᵀ features` is symmetric,
so there are directions of the weights, each of length one and at right
angles to each other, that it only stretches. The stretch is the strength of
the direction. In these directions the squared length of the weights is the
sum of the squares of its parts (Pythagoras), and the squared length of the
outputs is the sum of `strength × part²`, because two different directions
give outputs at right angles. So the loss has one parabola for each direction
and no term that mixes two directions. Completing each square gives the loss
of one readout weight, plus a number that no weight can change.

A direction with no strength gives no output. Its pull from the labels is
then zero too, so its target is zero and the formula holds for it as well.

A step of gradient descent on the whole layer, read in one direction, is the
step on that one weight.
-/
import Mathlib.Analysis.InnerProductSpace.Spectrum
import Mathlib.Analysis.InnerProductSpace.Adjoint
import «reading-the-proofs».«reading-a-proof».Style
import «why-networks-obey-it».«a-tent-stack-on-a-clock».TentClock

namespace SquigglyLine

namespace TentClock

section WholeLayer

variable {Weights Outputs Direction : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights] [FiniteDimensional ℝ Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs] [FiniteDimensional ℝ Outputs]
  [Fintype Direction]

/-- **A trained layer has directions of its own.** `featuresᵀ features` is
symmetric, so the weights have an orthonormal basis of directions that it
only stretches. -/
theorem a_trained_layer_has_orthonormal_directions_that_it_only_stretches
    (features : Weights →ₗ[ℝ] Outputs) :
    ∃ (directions : OrthonormalBasis (Fin (Module.finrank ℝ Weights)) ℝ Weights)
      (strength : Fin (Module.finrank ℝ Weights) → ℝ),
      ∀ i, LinearMap.adjoint features (features (directions i)) = strength i • directions i := by
  have is_symmetric := features.isSymmetric_adjoint_comp_self
  refine ⟨is_symmetric.eigenvectorBasis rfl, is_symmetric.eigenvalues rfl, fun i => ?_⟩
  exact is_symmetric.apply_eigenvectorBasis rfl i

/-- **The loss of the whole trained layer is the sum of the losses of its
directions**, plus a part that no weight can change. -/
theorem the_loss_of_the_whole_trained_layer_is_the_sum_of_the_losses_of_its_directions
    (features : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay : ℝ)
    (the_decay_is_not_negative : 0 ≤ decay)
    (directions : OrthonormalBasis Direction ℝ Weights)
    (strength : Direction → ℝ)
    (each_direction_is_only_stretched :
      ∀ i, LinearMap.adjoint features (features (directions i)) = strength i • directions i)
    (weights : Weights) :
    let weight_in := fun i => inner ℝ (directions i) weights
    let target := fun i => inner ℝ (directions i) (LinearMap.adjoint features labels) / strength i
    let loss_of_the_layer := ‖labels - features weights‖ ^ 2 + decay * ‖weights‖ ^ 2
    let what_no_weight_can_change := ‖labels‖ ^ 2 - ∑ i, strength i * target i ^ 2
    loss_of_the_layer
      = what_no_weight_can_change
        + ∑ i, GET_READOUT_LOSS (strength i) decay (target i) (weight_in i) := by
  intro weight_in target loss_of_the_layer what_no_weight_can_change
  have _the_decay := the_decay_is_not_negative
  have strength_is_the_output_energy : ∀ i, strength i = ‖features (directions i)‖ ^ 2 := by
    intro i
    have both_ways : inner ℝ (directions i)
          (LinearMap.adjoint features (features (directions i)))
        = ‖features (directions i)‖ ^ 2 := by
      rw [LinearMap.adjoint_inner_right, real_inner_self_eq_norm_sq]
    rw [each_direction_is_only_stretched, real_inner_smul_right, real_inner_self_eq_norm_sq,
      directions.orthonormal.1 i] at both_ways
    simpa using both_ways
  -- A direction with no strength is not pulled by the labels either.
  have the_pull_is_strength_times_target : ∀ i,
      inner ℝ (directions i) (LinearMap.adjoint features labels) = strength i * target i := by
    intro i
    by_cases no_strength : strength i = 0
    · have no_output : features (directions i) = 0 := by
        have zero_energy := strength_is_the_output_energy i
        rw [no_strength] at zero_energy
        exact norm_eq_zero.mp (pow_eq_zero_iff two_ne_zero |>.mp zero_energy.symm)
      rw [LinearMap.adjoint_inner_right, no_output, inner_zero_left, no_strength, zero_mul]
    · simp only [target]
      field_simp
  have split : ∀ first second : Weights,
      inner ℝ first second
        = ∑ i, inner ℝ (directions i) first * inner ℝ (directions i) second := by
    intro first second
    rw [← directions.sum_inner_mul_inner first second]
    exact Finset.sum_congr rfl fun i _ => by rw [real_inner_comm]
  have length_of_the_weights : ‖weights‖ ^ 2 = ∑ i, weight_in i ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, split]
    exact Finset.sum_congr rfl fun i _ => (sq _).symm
  have pull_on_the_weights :
      inner ℝ labels (features weights) = ∑ i, strength i * target i * weight_in i := by
    rw [← LinearMap.adjoint_inner_left, split]
    exact Finset.sum_congr rfl fun i _ => by rw [the_pull_is_strength_times_target]
  have energy_of_the_outputs :
      ‖features weights‖ ^ 2 = ∑ i, strength i * weight_in i ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, ← LinearMap.adjoint_inner_right, split]
    refine Finset.sum_congr rfl fun i _ => ?_
    have moved_over : inner ℝ (directions i)
          (LinearMap.adjoint features (features weights))
        = strength i * weight_in i := by
      rw [LinearMap.adjoint_inner_right, ← LinearMap.adjoint_inner_left,
        each_direction_is_only_stretched, real_inner_smul_left]
    rw [moved_over]
    simp only [weight_in]
    ring
  have the_parabolas :
      ∑ i, GET_READOUT_LOSS (strength i) decay (target i) (weight_in i)
        = ∑ i, strength i * target i ^ 2 - ∑ i, 2 * (strength i * target i * weight_in i)
          + ∑ i, strength i * weight_in i ^ 2 + ∑ i, decay * weight_in i ^ 2 := by
    rw [← Finset.sum_sub_distrib, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    simp only [GET_READOUT_LOSS]
    ring
  simp only [loss_of_the_layer, what_no_weight_can_change]
  rw [norm_sub_sq_real, pull_on_the_weights, energy_of_the_outputs, length_of_the_weights,
    the_parabolas]
  simp only [Finset.mul_sum]
  ring

/-- **A step of gradient descent on the whole layer is one step in each
direction, each on its own.** The gradient of the loss is
`2 × (featuresᵀ features weights − featuresᵀ labels) + 2 × decay × weights`. -/
theorem a_step_of_the_whole_layer_is_a_step_of_each_direction_on_its_own
    (features : Weights →ₗ[ℝ] Outputs)
    (labels : Outputs)
    (decay learning_rate : ℝ)
    (directions : OrthonormalBasis Direction ℝ Weights)
    (strength : Direction → ℝ)
    (each_direction_is_only_stretched :
      ∀ i, LinearMap.adjoint features (features (directions i)) = strength i • directions i)
    (weights : Weights)
    (i : Direction) :
    let target := inner ℝ (directions i) (LinearMap.adjoint features labels) / strength i
    let gradient := (2 : ℝ) • LinearMap.adjoint features (features weights - labels)
      + (2 * decay) • weights
    let weights_after := weights - learning_rate • gradient
    inner ℝ (directions i) weights_after
      = TAKE_READOUT_STEP (strength i) decay target learning_rate
          (inner ℝ (directions i) weights) := by
  intro target gradient weights_after
  have the_stretch : inner ℝ (directions i)
        (LinearMap.adjoint features (features weights))
      = strength i * inner ℝ (directions i) weights := by
    rw [LinearMap.adjoint_inner_right, ← LinearMap.adjoint_inner_left,
      each_direction_is_only_stretched, real_inner_smul_left]
  have the_pull :
      inner ℝ (directions i) (LinearMap.adjoint features labels) = strength i * target := by
    by_cases no_strength : strength i = 0
    · have no_output : features (directions i) = 0 := by
        have both_ways : inner ℝ (directions i)
              (LinearMap.adjoint features (features (directions i)))
            = ‖features (directions i)‖ ^ 2 := by
          rw [LinearMap.adjoint_inner_right, real_inner_self_eq_norm_sq]
        rw [each_direction_is_only_stretched, no_strength, zero_smul, inner_zero_right]
          at both_ways
        exact norm_eq_zero.mp (pow_eq_zero_iff two_ne_zero |>.mp both_ways.symm)
      rw [LinearMap.adjoint_inner_right, no_output, inner_zero_left, no_strength, zero_mul]
    · simp only [target]
      field_simp
  simp only [weights_after, gradient, map_sub, inner_sub_right, inner_add_right,
    real_inner_smul_right, the_stretch, the_pull, TAKE_READOUT_STEP]
  ring

end WholeLayer

end TentClock

end SquigglyLine
