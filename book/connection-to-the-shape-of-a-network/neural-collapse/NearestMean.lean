/-
The nearest class mean is the class mean with the largest overlap. For the
page "Neural collapse".

In plain English. At the end of training the features of a class gather at
the mean of the class, and the last layer reads a feature by its overlap
(dot product) with each class mean. Two facts connect that to nearness.

* **For means of equal length, nearest is the same as largest overlap.** The
  squared distance from a feature to a mean is the squared length of the
  feature, plus the squared length of the mean, minus twice the overlap. The
  first term is the same for every class, and so is the second when the
  means have equal lengths. So a class mean is nearer exactly when its
  overlap is larger: a linear last layer whose rows are the class means is a
  nearest-class-mean classifier.
* **Class means measured from their centre add to zero.** Subtract the mean
  of the class means from each of them: the differences add to zero. This is
  why the limit shape of collapse is described by vectors that add to zero.

Theorems:
* `nearer_mean_is_the_one_with_the_larger_overlap`
* `class_means_measured_from_their_centre_add_to_zero`
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

variable {Features : Type*} [NormedAddCommGroup Features]
  [InnerProductSpace ℝ Features]

/-- **The nearer mean is the one with the larger overlap**, for two class
means of equal length. -/
theorem nearer_mean_is_the_one_with_the_larger_overlap
    (feature mean other_mean : Features)
    (means_have_equal_length : ‖mean‖ = ‖other_mean‖) :
    ‖feature - mean‖ ≤ ‖feature - other_mean‖
      ↔ inner ℝ other_mean feature ≤ inner ℝ mean feature := by
  have squared_distance : ∀ any_mean : Features,
      ‖feature - any_mean‖ ^ 2
        = ‖feature‖ ^ 2 - 2 * inner ℝ any_mean feature + ‖any_mean‖ ^ 2 := by
    intro any_mean
    rw [norm_sub_sq_real, real_inner_comm]
  have compare_squares :
      ‖feature - mean‖ ≤ ‖feature - other_mean‖
        ↔ ‖feature - mean‖ ^ 2 ≤ ‖feature - other_mean‖ ^ 2 := by
    constructor
    · intro nearer
      exact pow_le_pow_left₀ (norm_nonneg _) nearer 2
    · intro nearer_squared
      exact abs_le_of_sq_le_sq' nearer_squared (norm_nonneg _) |>.2
  rw [compare_squares, squared_distance mean, squared_distance other_mean,
    means_have_equal_length]
  constructor <;> intro h <;> linarith

/-- **Class means measured from their centre add to zero.** -/
theorem class_means_measured_from_their_centre_add_to_zero
    {Classes : Type*} [Fintype Classes] [Nonempty Classes]
    (class_mean : Classes → Features) :
    let centre := (Fintype.card Classes : ℝ)⁻¹ • ∑ c, class_mean c
    ∑ c, (class_mean c - centre) = 0 := by
  intro centre
  have class_count_ne_zero : (Fintype.card Classes : ℝ) ≠ 0 := by
    exact_mod_cast Fintype.card_ne_zero
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ]
  show ∑ c, class_mean c
      - Fintype.card Classes • ((Fintype.card Classes : ℝ)⁻¹ • ∑ c, class_mean c) = 0
  rw [← Nat.cast_smul_eq_nsmul ℝ, smul_smul, mul_inv_cancel₀ class_count_ne_zero,
    one_smul, sub_self]

end SquigglyLine
