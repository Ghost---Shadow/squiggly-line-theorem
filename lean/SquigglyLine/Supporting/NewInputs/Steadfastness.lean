/-
Stubbornness and steadfastness: the two orders of the preliminaries, as
definitions, and what happens to the order of the points as the model grows.

A pattern's **strength** is how far the weights can move the outputs along it.
Patterns of low strength are **stubborn** (slow to learn) and **steadfast**
(hard to disturb): for patterns the two orders are one order, by strength. A
single point is ordered by `K[i, i]`, the sum of its squared features, and that
number is the strength of the pattern that is 1 at the point and 0 elsewhere.

The plain English of every proof here is in
`book/notes/supporting/new-inputs/stubborn-and-steadfast.md`.

Theorems:

* `outputs_along_a_pattern_move_at_most_root_strength_times_distance` and
  `some_weight_change_moves_a_pattern_by_root_strength_times_its_length`: the
  bound of the preliminaries along a pattern, and that it is reached.
* `strength_of_an_eigen_pattern_is_its_eigenvalue`: on the eigen-patterns the
  order by strength is the spectrum.
* `more_stubborn_pattern_is_moved_less_by_every_weight_change_budget`: for
  patterns the steadfastness order is the stubbornness order.
* `output_at_a_point_moves_at_most_root_steadfastness_times_distance`,
  `point_steadfastness_is_the_strength_of_the_points_own_pattern`: the same
  for one point.
* `adding_features_never_makes_a_point_more_steadfast`,
  `order_of_two_points_is_kept_while_the_added_features_differ_by_less_than_the_gap`:
  what growing the model does to the order.
* `points_with_different_limits_keep_their_order_from_some_size_on`,
  `set_of_most_steadfast_points_settles_when_the_limits_separate_it`: the set
  of the most steadfast points settles when the limits differ.
* `sine_and_cosine_pairs_make_every_point_equally_steadfast`: a family where
  every point ties.
* `doubling_the_features_leaves_a_correlation_of_one_over_root_two`: when the
  limits tie, the order is decided by the fluctuations, and half of those are
  new after each doubling.
-/
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Data.Matrix.Mul
import Mathlib.Topology.Order.Basic
import SquigglyLine.Style

namespace SquigglyLine

open ContinuousLinearMap

/-! ### Patterns: one order, by strength -/

section Patterns

variable {Weights Outputs : Type*}
  [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights] [CompleteSpace Weights]
  [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs] [CompleteSpace Outputs]

/-- The strength of an output pattern: `u @ K @ u` with the kernel
`K = A @ A.T`. Python: `np.sum((A.T @ u) ** 2)`. -/
noncomputable def GET_PATTERN_STRENGTH
    (predict : Weights →L[ℝ] Outputs) (pattern : Outputs) : ℝ :=
  ‖adjoint predict pattern‖ ^ 2

/-- The first pattern is at least as stubborn as the second: its strength is
no larger. The stubbornness order lists patterns by this, weakest first. -/
def IS_AT_LEAST_AS_STUBBORN
    (predict : Weights →L[ℝ] Outputs) (first second : Outputs) : Prop :=
  GET_PATTERN_STRENGTH predict first ≤ GET_PATTERN_STRENGTH predict second

/-- **The outputs along a pattern move by at most root strength times the
distance.** However the weights move, the outputs along a pattern change by at
most the root of the pattern's strength times the length of the weight change. -/
theorem outputs_along_a_pattern_move_at_most_root_strength_times_distance
    (predict : Weights →L[ℝ] Outputs)
    (pattern : Outputs)
    (weights start_weights : Weights) :
    let move_along_pattern :=
      |inner ℝ pattern (predict weights - predict start_weights)|
    let strength       := GET_PATTERN_STRENGTH predict pattern
    let distance_moved := ‖weights - start_weights‖
    move_along_pattern ≤ √strength * distance_moved := by
  unfold_named_pieces
  unfold GET_PATTERN_STRENGTH
  rw [← map_sub, ← adjoint_inner_left, Real.sqrt_sq (norm_nonneg _)]
  exact abs_real_inner_le_norm _ _

/-- **The bound is reached.** Moving the weights along the pattern's own
pull-back changes the outputs along the pattern by exactly root strength times
the length of that move. -/
theorem some_weight_change_moves_a_pattern_by_root_strength_times_its_length
    (predict : Weights →L[ℝ] Outputs)
    (pattern : Outputs) :
    let weight_change      := adjoint predict pattern
    let move_along_pattern := inner ℝ pattern (predict weight_change)
    let strength           := GET_PATTERN_STRENGTH predict pattern
    move_along_pattern = √strength * ‖weight_change‖ := by
  unfold_named_pieces
  unfold GET_PATTERN_STRENGTH
  rw [← adjoint_inner_left, real_inner_self_eq_norm_sq, Real.sqrt_sq (norm_nonneg _)]
  ring

/-- **The strength of an eigen-pattern is its eigenvalue.** If the kernel
sends a pattern to `eigenvalue` times itself, the pattern's strength is
`eigenvalue` times its squared length. So on the eigen-patterns the
stubbornness order is the spectrum, smallest eigenvalue first. -/
theorem strength_of_an_eigen_pattern_is_its_eigenvalue
    (predict : Weights →L[ℝ] Outputs)
    (pattern : Outputs)
    (eigenvalue : ℝ)
    (is_an_eigen_pattern : predict (adjoint predict pattern) = eigenvalue • pattern) :
    GET_PATTERN_STRENGTH predict pattern = eigenvalue * ‖pattern‖ ^ 2 := by
  unfold GET_PATTERN_STRENGTH
  rw [← real_inner_self_eq_norm_sq, adjoint_inner_left, is_an_eigen_pattern,
    inner_smul_right, real_inner_self_eq_norm_sq]

/-- **For patterns the steadfastness order is the stubbornness order.** A
pattern that is at least as stubborn has a bound on its movement that is no
larger, for every budget of weight change. -/
theorem more_stubborn_pattern_is_moved_less_by_every_weight_change_budget
    (predict : Weights →L[ℝ] Outputs)
    (first second : Outputs)
    (first_is_at_least_as_stubborn : IS_AT_LEAST_AS_STUBBORN predict first second)
    (weight_change_budget : ℝ)
    (budget_is_not_negative : 0 ≤ weight_change_budget) :
    let largest_move_of_first :=
      √(GET_PATTERN_STRENGTH predict first) * weight_change_budget
    let largest_move_of_second :=
      √(GET_PATTERN_STRENGTH predict second) * weight_change_budget
    largest_move_of_first ≤ largest_move_of_second := by
  unfold_named_pieces
  exact mul_le_mul_of_nonneg_right (Real.sqrt_le_sqrt first_is_at_least_as_stubborn)
    budget_is_not_negative

end Patterns

/-! ### Points: ordered by the diagonal of the kernel -/

section Points

variable {Points Features Extra : Type*} [Fintype Features] [Fintype Extra]

/-- A point's steadfastness number: `K[i, i]`, the sum of its squared features.
The smaller it is, the steadier the point. Python: `np.sum(A[i] ** 2)`. -/
def GET_POINT_STEADFASTNESS
    (feature_matrix : Matrix Points Features ℝ) (point : Points) : ℝ :=
  ∑ feature, feature_matrix point feature ^ 2

/-- **The output at a point moves by at most root steadfastness times the
distance.** Stated with squares: the squared change of the output at a point is
at most `K[i, i]` times the squared length of the weight change. -/
theorem output_at_a_point_moves_at_most_root_steadfastness_times_distance
    (feature_matrix : Matrix Points Features ℝ)
    (point : Points)
    (weight_change : Features → ℝ) :
    let output_change := ∑ feature, feature_matrix point feature * weight_change feature
    let squared_distance_moved := ∑ feature, weight_change feature ^ 2
    output_change ^ 2
      ≤ GET_POINT_STEADFASTNESS feature_matrix point * squared_distance_moved := by
  unfold_named_pieces
  exact Finset.sum_mul_sq_le_sq_mul_sq _ _ _

/-- **A point's steadfastness is the strength of the point's own pattern.**
The pattern that is 1 at the point and 0 elsewhere is pulled back to the
point's row of features, so its strength is `K[i, i]`. This is where the order
of the points and the order of the patterns agree. -/
theorem point_steadfastness_is_the_strength_of_the_points_own_pattern
    [Fintype Points] [DecidableEq Points]
    (feature_matrix : Matrix Points Features ℝ)
    (point : Points) :
    let own_pattern : Points → ℝ := Pi.single point 1
    let pulled_back : Features → ℝ := Matrix.vecMul own_pattern feature_matrix
    ∑ feature, pulled_back feature ^ 2 = GET_POINT_STEADFASTNESS feature_matrix point := by
  unfold_named_pieces
  unfold GET_POINT_STEADFASTNESS
  simp [Matrix.vecMul, dotProduct, Pi.single_apply]

/-- **Adding features never makes a point more steadfast.** With the old
features kept, the new `K[i, i]` is the old one plus the squares of the added
features. Python: `np.hstack([A_old, A_added])`. -/
theorem adding_features_never_makes_a_point_more_steadfast
    (old_features : Matrix Points Features ℝ)
    (added_features : Matrix Points Extra ℝ)
    (point : Points) :
    let grown_features : Matrix Points (Features ⊕ Extra) ℝ :=
      Matrix.of (fun point => Sum.elim (old_features point) (added_features point))
    GET_POINT_STEADFASTNESS grown_features point
        = GET_POINT_STEADFASTNESS old_features point
          + GET_POINT_STEADFASTNESS added_features point
      ∧ GET_POINT_STEADFASTNESS old_features point
        ≤ GET_POINT_STEADFASTNESS grown_features point := by
  unfold_named_pieces
  have grown_is_old_plus_added :
      GET_POINT_STEADFASTNESS
          (Matrix.of (fun point => Sum.elim (old_features point) (added_features point)) :
            Matrix Points (Features ⊕ Extra) ℝ) point
        = GET_POINT_STEADFASTNESS old_features point
          + GET_POINT_STEADFASTNESS added_features point := by
    unfold GET_POINT_STEADFASTNESS
    simp [Fintype.sum_sum_type]
  refine ⟨grown_is_old_plus_added, ?_⟩
  rw [grown_is_old_plus_added]
  have added_is_not_negative : 0 ≤ GET_POINT_STEADFASTNESS added_features point :=
    Finset.sum_nonneg (fun feature _ => sq_nonneg _)
  linarith

/-- **The order of two points is kept while the added features differ by less
than the gap.** If the first point is steadier, it stays steadier after the
model grows, unless the added features give it more than the gap in excess. -/
theorem order_of_two_points_is_kept_while_the_added_features_differ_by_less_than_the_gap
    (old_features : Matrix Points Features ℝ)
    (added_features : Matrix Points Extra ℝ)
    (steadier other : Points)
    (excess_is_below_the_gap :
      GET_POINT_STEADFASTNESS added_features steadier
          - GET_POINT_STEADFASTNESS added_features other
        < GET_POINT_STEADFASTNESS old_features other
          - GET_POINT_STEADFASTNESS old_features steadier) :
    let grown_features : Matrix Points (Features ⊕ Extra) ℝ :=
      Matrix.of (fun point => Sum.elim (old_features point) (added_features point))
    GET_POINT_STEADFASTNESS grown_features steadier
      < GET_POINT_STEADFASTNESS grown_features other := by
  unfold_named_pieces
  rw [(adding_features_never_makes_a_point_more_steadfast old_features added_features
      steadier).1,
    (adding_features_never_makes_a_point_more_steadfast old_features added_features other).1]
  linarith

end Points

/-! ### As the model grows: does the set of the most steadfast points settle? -/

section Growth

open Filter Topology

variable {Points : Type*}

/-- **Points with different limits keep their order from some size on.**
`mean_square_feature size point` is `K[i, i]` divided by the number of features
at that model size. If it has a limit at every point, then from some size on
every pair of points whose limits differ is ordered as the limits are. -/
theorem points_with_different_limits_keep_their_order_from_some_size_on
    [Finite Points]
    (mean_square_feature : ℕ → Points → ℝ)
    (limit : Points → ℝ)
    (has_a_limit : ∀ point,
      Tendsto (fun size => mean_square_feature size point) atTop (𝓝 (limit point))) :
    ∀ᶠ size in atTop, ∀ steadier other,
      limit steadier < limit other →
        mean_square_feature size steadier < mean_square_feature size other := by
  rw [eventually_all]
  intro steadier
  rw [eventually_all]
  intro other
  by_cases limits_are_ordered : limit steadier < limit other
  · exact ((has_a_limit steadier).eventually_lt (has_a_limit other) limits_are_ordered).mono
      (fun _ ordered _ => ordered)
  · exact Eventually.of_forall (fun _ ordered => absurd ordered limits_are_ordered)

/-- **The set of the most steadfast points settles when the limits separate
it.** If every point of a set has a smaller limit than every point outside it,
then from some size on every point of the set is steadier than every point
outside: the set is the set of the most steadfast points and stays so. -/
theorem set_of_most_steadfast_points_settles_when_the_limits_separate_it
    [Finite Points]
    (mean_square_feature : ℕ → Points → ℝ)
    (limit : Points → ℝ)
    (has_a_limit : ∀ point,
      Tendsto (fun size => mean_square_feature size point) atTop (𝓝 (limit point)))
    (most_steadfast : Set Points)
    (limits_separate_the_set :
      ∀ inside ∈ most_steadfast, ∀ outside ∉ most_steadfast, limit inside < limit outside) :
    ∀ᶠ size in atTop, ∀ inside ∈ most_steadfast, ∀ outside ∉ most_steadfast,
      mean_square_feature size inside < mean_square_feature size outside := by
  filter_upwards [points_with_different_limits_keep_their_order_from_some_size_on
    mean_square_feature limit has_a_limit] with size order_follows_the_limits
  intro inside inside_is_in outside outside_is_out
  exact order_follows_the_limits inside outside
    (limits_separate_the_set inside inside_is_in outside outside_is_out)

/-- **Sine and cosine pairs make every point equally steadfast.** With
`pair_count` pairs `sin(k x), cos(k x)`, the sum of the squared features is
`pair_count` at every input: all points tie at every size. -/
theorem sine_and_cosine_pairs_make_every_point_equally_steadfast
    (pair_count : ℕ) (input : ℝ) :
    ∑ wave ∈ Finset.range pair_count,
        (Real.sin ((wave + 1) * input) ^ 2 + Real.cos ((wave + 1) * input) ^ 2)
      = pair_count := by
  simp [Real.sin_sq_add_cos_sq]

end Growth

/-! ### When the limits tie: half of the fluctuation is new after a doubling -/

section Doubling

variable {Variables : Type*} [NormedAddCommGroup Variables] [InnerProductSpace ℝ Variables]

/-- **Doubling the features leaves a correlation of one over root two.**
Random numbers with mean zero are vectors, their covariance is the inner
product and their standard deviation the length. Let `first_half` be the gap
between two points' `K[i, i]` from the first half of the features and
`second_half` the gap from the features added by the doubling: uncorrelated,
and of the same size. Then the gap before the doubling and the gap after have
correlation `1 / √2`. -/
theorem doubling_the_features_leaves_a_correlation_of_one_over_root_two
    (first_half second_half : Variables)
    (uncorrelated : inner ℝ first_half second_half = 0)
    (same_size : ‖first_half‖ = ‖second_half‖)
    (first_half_is_not_zero : first_half ≠ 0) :
    let after_doubling := first_half + second_half
    let correlation :=
      inner ℝ first_half after_doubling / (‖first_half‖ * ‖after_doubling‖)
    correlation = 1 / √2 := by
  unfold_named_pieces
  have size_is_positive : 0 < ‖first_half‖ := norm_pos_iff.mpr first_half_is_not_zero
  have covariance_is_the_first_variance :
      inner ℝ first_half (first_half + second_half) = ‖first_half‖ ^ 2 := by
    rw [inner_add_right, uncorrelated, add_zero, real_inner_self_eq_norm_sq]
  have variance_doubles : ‖first_half + second_half‖ ^ 2 = 2 * ‖first_half‖ ^ 2 := by
    rw [← real_inner_self_eq_norm_sq, inner_add_left, inner_add_right, inner_add_right,
      real_inner_comm first_half second_half, uncorrelated, real_inner_self_eq_norm_sq,
      real_inner_self_eq_norm_sq, ← same_size]
    ring
  have size_after : ‖first_half + second_half‖ = √2 * ‖first_half‖ := by
    rw [← Real.sqrt_sq (norm_nonneg (first_half + second_half)), variance_doubles,
      Real.sqrt_mul (by norm_num), Real.sqrt_sq size_is_positive.le]
  have root_two_is_positive : (0 : ℝ) < √2 := Real.sqrt_pos.mpr (by norm_num)
  rw [covariance_is_the_first_variance, size_after]
  field_simp

end Doubling

end SquigglyLine
