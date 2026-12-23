/-
The amplification of label noise, written out pattern by pattern.

A fit that is linear in the labels reads a new input's prediction off the labels
with fixed weights, the `influence`; the amplification is `‖influence‖ ^ 2`.
Split the training set into patterns that the fit treats one by one. The
amplification is then a sum over the patterns of `use ^ 2 / strength`: how much
the new input uses the pattern, squared, over how strongly the training points
feel it.

Two readings, one for each side of the threshold.

* At or below the threshold the weights split into directions `direction k`, an
  orthonormal basis in which `adjoint predict ∘ predict` is diagonal with every
  strength positive. The fit is exact on the labels the model can produce, so
  `adjoint predict influence = features`, and the influence is one of those
  label sets. Write the influence as `predict g`. Along each direction,
  `strength × ⟪direction, g⟫ = use`, and `‖influence‖ ^ 2 = ⟪features, g⟫`.
* Past the threshold the outputs split into patterns `pattern k`, an orthonormal
  basis in which the kernel `predict ∘ adjoint predict` is diagonal with every
  strength positive. The influence solves `kernel influence = predict features`,
  so its share along a pattern is `⟪features, adjoint predict (pattern k)⟫`
  over the strength, and Parseval adds the squares.
-/
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.PiL2
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open ContinuousLinearMap

variable {Weights Outputs Patterns : Type*} [Fintype Patterns]
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights] [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs] [CompleteSpace Outputs]

/-- **Below the threshold the amplification is the sum over the weight directions
of use squared over strength.** The directions are an orthonormal basis of the
weights, each stretched by the features into a label set of squared length
`strength`, and they do not mix. -/
theorem amplification_below_the_threshold_is_the_sum_of_use_squared_over_strength
    (predict : Weights →L[ℝ] Outputs)
    (influence : Outputs)
    (features : Weights)
    (direction : OrthonormalBasis Patterns ℝ Weights)
    (strength : Patterns → ℝ)
    (strength_is_positive : ∀ k, 0 < strength k)
    (directions_do_not_mix : ∀ k,
      adjoint predict (predict (direction k)) = strength k • direction k)
    (exact_on_the_models_own_labels : adjoint predict influence = features)
    (influence_is_a_label_set_of_the_model : ∃ weights, predict weights = influence) :
    let use           := fun k => inner ℝ features (direction k)
    let amplification := ‖influence‖ ^ 2
    amplification = ∑ k, use k ^ 2 / strength k := by
  unfold_named_pieces
  dsimp only
  obtain ⟨weights, influence_from_weights⟩ := influence_is_a_label_set_of_the_model
  -- Along each direction the strength times the weight share is the use.
  have share_along_direction : ∀ k,
      strength k * inner ℝ (direction k) weights = inner ℝ features (direction k) := by
    intro k
    have moved_across :
        inner ℝ (adjoint predict (predict (direction k))) weights
          = inner ℝ (predict (direction k)) influence := by
      rw [adjoint_inner_left, influence_from_weights]
    rw [directions_do_not_mix k, real_inner_smul_left] at moved_across
    rw [moved_across, ← exact_on_the_models_own_labels, adjoint_inner_left, real_inner_comm]
  -- The squared length of the influence is the features read against the weights.
  have length_is_features_against_weights :
      ‖influence‖ ^ 2 = inner ℝ features weights := by
    rw [← exact_on_the_models_own_labels, adjoint_inner_left, influence_from_weights,
      real_inner_self_eq_norm_sq]
  rw [length_is_features_against_weights, ← direction.sum_inner_mul_inner features weights]
  refine Finset.sum_congr rfl fun k _ => ?_
  have strength_ne : strength k ≠ 0 := (strength_is_positive k).ne'
  rw [← share_along_direction k]
  field_simp

/-- **Past the threshold the amplification is the sum over the kernel's patterns
of use squared over strength.** The patterns are an orthonormal basis of the
outputs in which the kernel is diagonal. The weight direction that goes with a
pattern is `adjoint predict (pattern k)` divided by the root of the strength, and
the use is read along it. -/
theorem amplification_past_the_threshold_is_the_sum_of_use_squared_over_strength
    (predict : Weights →L[ℝ] Outputs)
    (influence : Outputs)
    (features : Weights)
    (pattern : OrthonormalBasis Patterns ℝ Outputs)
    (strength : Patterns → ℝ)
    (strength_is_positive : ∀ k, 0 < strength k)
    (patterns_do_not_mix : ∀ k,
      predict (adjoint predict (pattern k)) = strength k • pattern k)
    (influence_solves_the_kernel_equation :
      predict (adjoint predict influence) = predict features) :
    let weight_direction := fun k => (Real.sqrt (strength k))⁻¹ • adjoint predict (pattern k)
    let use              := fun k => inner ℝ features (weight_direction k)
    let amplification    := ‖influence‖ ^ 2
    amplification = ∑ k, use k ^ 2 / strength k := by
  unfold_named_pieces
  dsimp only
  -- The strength times the share of the influence along a pattern.
  have share_along_pattern : ∀ k,
      strength k * inner ℝ (pattern k) influence
        = inner ℝ features (adjoint predict (pattern k)) := by
    intro k
    have kernel_moves_across :
        inner ℝ (predict (adjoint predict (pattern k))) influence
          = inner ℝ (pattern k) (predict (adjoint predict influence)) := by
      rw [← adjoint_inner_right, adjoint_inner_left]
    rw [patterns_do_not_mix k, real_inner_smul_left] at kernel_moves_across
    rw [kernel_moves_across, influence_solves_the_kernel_equation, ← adjoint_inner_left,
      real_inner_comm]
  rw [← pattern.sum_sq_inner_right influence]
  refine Finset.sum_congr rfl fun k _ => ?_
  have strength_ne : strength k ≠ 0 := (strength_is_positive k).ne'
  have root_sq : Real.sqrt (strength k) ^ 2 = strength k :=
    Real.sq_sqrt (strength_is_positive k).le
  rw [real_inner_smul_right, ← share_along_pattern k, mul_pow, inv_pow, root_sq]
  field_simp

omit [CompleteSpace Weights] [CompleteSpace Outputs] in
/-- **When the features can express the clean labels, the training residual holds
noise only.** `fit` is any linear map from labels to the fitted values that
returns a label set of the model unchanged, as least squares does. The residual
of the noisy labels is then the residual of the noise alone: there is no clean
term and no cross term between the clean labels and the noise. -/
theorem residual_of_noisy_labels_is_the_residual_of_the_noise_when_features_express_the_clean_labels
    (predict : Weights →L[ℝ] Outputs)
    (fit : Outputs →L[ℝ] Outputs)
    (fit_keeps_the_models_own_labels : ∀ weights, fit (predict weights) = predict weights)
    (clean_labels noise : Outputs)
    (clean_labels_are_a_label_set_of_the_model : ∃ weights, predict weights = clean_labels) :
    let noisy_labels    := clean_labels + noise
    let residual        := noisy_labels - fit noisy_labels
    let noise_residual  := noise - fit noise
    residual = noise_residual := by
  unfold_named_pieces
  obtain ⟨weights, clean_from_weights⟩ := clean_labels_are_a_label_set_of_the_model
  rw [map_add, ← clean_from_weights, fit_keeps_the_models_own_labels]
  abel

end SquigglyLine
