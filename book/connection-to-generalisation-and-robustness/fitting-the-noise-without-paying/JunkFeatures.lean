/-
Benign overfitting: junk features that are uneven, where the noise lies, and
why more junk means less damage.

`BenignOverfitting.lean` (in the folder `bias-variance`) proves that junk
features of the same strength in every direction cap the damage that fitted
noise does at a new input. It left three things assumed: that the junk is
spread evenly, that the noise lies in weak directions, and that the junk of a
new input is unrelated to the junk of the training inputs. This file removes
the first, and turns the other two into counts.

The plain English of the proofs.

* Junk does not have to be even. Let the kernel with junk be any linear map
  whose strength is at least `floor` in every direction: the inner product of
  `kernel x` with `x` is at least `floor × |x|²`. Then `|x|` is at most
  `|kernel x| / floor` (`a_kernel_with_a_floor_shrinks_what_it_solves_for`):
  by Cauchy and Schwarz that inner product is at most `|kernel x| × |x|`, so
  `floor × |x|² ≤ |kernel x| × |x|`, and dividing by `floor × |x|` gives it.
* The fit of the noise is the vector of weights that the kernel sends to the
  noise. So its length is at most the length of the noise over the floor, and
  what it adds at a new input, the inner product with the overlap of the new
  input, is at most `|overlap| × |noise| / floor`
  (`the_damage_of_fitted_noise_is_at_most_overlap_times_noise_over_the_floor`).
  This is the cap of `noise_damage_at_a_new_input_is_at_most_its_cap` without
  the assumption that the junk is even or orthogonal to anything.
* Second moments. If the entries of a random vector have the same variance
  and are uncorrelated, the mean square of its part along a fixed vector is
  the variance times the squared length of that vector
  (`the_mean_square_along_a_direction_is_the_variance_times_the_squared_length`).
  The proof is the double sum with the off-diagonal terms zero. It is stated
  for the table of second moments, so it needs no probability theory.
* Read it for the noise: along every direction of length one the mean square
  of the noise is the variance. Noise does not choose weak directions. It is
  spread evenly, so `strong_count` directions out of `direction_count` hold the
  share `strong_count / direction_count` of it
  (`noise_puts_an_equal_share_in_every_direction`). With few strong directions
  almost all the noise is in the weak ones.
* Read it for the junk of a new input: its overlap with the junk of a training
  input has mean square `variance × |junk of the training input|²`. The junk
  strength of that training input is `|junk|²`. With `junk_count` junk features
  of that variance the squared length is `junk_count × variance`, and the mean
  square overlap over the squared strength is `1 / junk_count`
  (`the_junk_overlap_over_the_junk_strength_falls_as_one_over_the_junk_count`).
  So the damage falls as the number of junk features grows.

No definitions: the statements are about any vectors.
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Tactic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace JunkFeatures

open scoped RealInnerProductSpace

/-! ### Junk that is uneven -/

/-- **A kernel with a floor shrinks what it solves for.** If the kernel has
strength at least `floor` in every direction, a vector is no longer than its
image over the floor. -/
theorem a_kernel_with_a_floor_shrinks_what_it_solves_for
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (kernel : Space → Space)
    {floor : ℝ}
    (floor_pos : 0 < floor)
    (strength_is_at_least_the_floor : ∀ x, floor * ‖x‖ ^ 2 ≤ ⟪kernel x, x⟫)
    (weights : Space) :
    ‖weights‖ ≤ ‖kernel weights‖ / floor := by
  rw [le_div_iff₀ floor_pos]
  by_cases weights_are_zero : ‖weights‖ = 0
  · rw [weights_are_zero]
    simp
  · have length_pos : 0 < ‖weights‖ :=
      lt_of_le_of_ne (norm_nonneg _) (Ne.symm weights_are_zero)
    have cauchy_schwarz : ⟪kernel weights, weights⟫ ≤
        ‖kernel weights‖ * ‖weights‖ :=
      real_inner_le_norm _ _
    have floor_bound := strength_is_at_least_the_floor weights
    have squared : floor * ‖weights‖ ^ 2 ≤ ‖kernel weights‖ * ‖weights‖ :=
      le_trans floor_bound cauchy_schwarz
    have divided : ‖weights‖ * floor * ‖weights‖ ≤
        ‖kernel weights‖ * ‖weights‖ := by
      nlinarith
    exact le_of_mul_le_mul_right divided length_pos

/-- **The damage of fitted noise is at most overlap times noise over the
floor.** The weights that fit the noise are sent to the noise by the kernel.
What they add at a new input is their inner product with the overlap of the
new input. It is at most the length of the overlap times the length of the
noise over the floor of the kernel, however uneven the junk is. -/
theorem the_damage_of_fitted_noise_is_at_most_overlap_times_noise_over_the_floor
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (kernel : Space → Space)
    {floor : ℝ}
    (floor_pos : 0 < floor)
    (strength_is_at_least_the_floor : ∀ x, floor * ‖x‖ ^ 2 ≤ ⟪kernel x, x⟫)
    (noise weights overlap : Space)
    (weights_fit_the_noise : kernel weights = noise) :
    let damage := |⟪overlap, weights⟫|
    let cap := ‖overlap‖ * ‖noise‖ / floor
    damage ≤ cap := by
  unfold_named_pieces
  have weights_are_short :=
    a_kernel_with_a_floor_shrinks_what_it_solves_for kernel floor_pos
      strength_is_at_least_the_floor weights
  rw [weights_fit_the_noise] at weights_are_short
  calc |⟪overlap, weights⟫|
      ≤ ‖overlap‖ * ‖weights‖ := abs_real_inner_le_norm _ _
    _ ≤ ‖overlap‖ * (‖noise‖ / floor) :=
        mul_le_mul_of_nonneg_left weights_are_short (norm_nonneg _)
    _ = ‖overlap‖ * ‖noise‖ / floor := by ring

/-! ### Second moments -/

/-- **The mean square along a direction is the variance times the squared
length.** `second_moment a b` is the mean of the product of entries `a` and
`b` of a random vector. If it is `variance` for `a = b` and zero otherwise,
the mean square of the part of the vector along `direction`, which is the
double sum below, is the variance times the squared length of `direction`. -/
theorem the_mean_square_along_a_direction_is_the_variance_times_the_squared_length
    {Index : Type*} [Fintype Index] [DecidableEq Index]
    (direction : Index → ℝ)
    (variance : ℝ)
    (second_moment : Index → Index → ℝ)
    (entries_are_uncorrelated_with_equal_variance :
      ∀ a b, second_moment a b = if a = b then variance else 0) :
    let mean_square_along_the_direction :=
      ∑ a, ∑ b, direction a * direction b * second_moment a b
    let squared_length := ∑ a, direction a ^ 2
    mean_square_along_the_direction = variance * squared_length := by
  unfold_named_pieces
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl ?_
  intro a _
  simp only [entries_are_uncorrelated_with_equal_variance, mul_ite, mul_zero,
    Finset.sum_ite_eq, Finset.mem_univ, ite_true]
  ring

/-- **Noise puts an equal share in every direction.** If each of
`direction_count` directions holds the mean square `variance` of the noise,
then `strong_count` of them hold the share `strong_count / direction_count` of
the whole. -/
theorem noise_puts_an_equal_share_in_every_direction
    {variance : ℝ}
    (variance_pos : 0 < variance)
    (strong_count : ℕ)
    {direction_count : ℕ}
    (direction_count_pos : 0 < direction_count) :
    let noise_in_the_strong_directions := (strong_count : ℝ) * variance
    let all_the_noise := (direction_count : ℝ) * variance
    noise_in_the_strong_directions / all_the_noise
      = (strong_count : ℝ) / (direction_count : ℝ) := by
  unfold_named_pieces
  have direction_count_ne_zero : (direction_count : ℝ) ≠ 0 := by
    exact_mod_cast direction_count_pos.ne'
  have variance_ne_zero : variance ≠ 0 := variance_pos.ne'
  field_simp

/-- **The junk overlap over the junk strength falls as one over the junk
count.** A training input has `junk_count` junk features of squared length
`junk_count × variance` in all, which is its junk strength. The junk of a new
input overlaps it with the mean square `variance × junk strength`. That mean
square over the squared junk strength is `1 / junk_count`. -/
theorem the_junk_overlap_over_the_junk_strength_falls_as_one_over_the_junk_count
    {variance : ℝ}
    (variance_pos : 0 < variance)
    {junk_count : ℕ}
    (junk_count_pos : 0 < junk_count) :
    let junk_strength := (junk_count : ℝ) * variance
    let mean_square_overlap := variance * junk_strength
    mean_square_overlap / junk_strength ^ 2 = 1 / (junk_count : ℝ) := by
  unfold_named_pieces
  have junk_count_ne_zero : (junk_count : ℝ) ≠ 0 := by
    exact_mod_cast junk_count_pos.ne'
  have variance_ne_zero : variance ≠ 0 := variance_pos.ne'
  field_simp

end JunkFeatures

end SquigglyLine
