/-
Two facts about averages: the median, and random directions.

* **The median.** Squared error is least at the mean (`../../connection-to-transformers/test-time-compute/Averaging.lean`).
  Absolute error is least at a median: a value with at most half the points
  below it and at most half above.
* **Random directions are nearly at right angles, on average.** If the
  coordinates of a random direction are uncorrelated, each with mean square
  `mean_square`, its overlap with a fixed direction has mean square
  `mean_square` times the squared length of that direction. With
  `mean_square = 1 / dimension` and a direction of length one that is
  `1 / dimension`: the more dimensions, the smaller the overlap.

Theorems:
* `moving_a_centre_away_from_the_median_does_not_help`   moving a centre up from a value with at most half
                           the points above it does not lower the error;
* `absolute_error_is_least_at_a_median`  absolute error is least at a median;
* `random_directions_are_nearly_at_right_angles`     the mean square overlap of a random direction.
-/
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

/-- A random vector: for each outcome, one number per coordinate.
Python: `vector[outcome][coordinate]`. -/
abbrev RandomVector (Outcomes Coordinates : Type*) :=
  Outcomes → Coordinates → ℝ

variable {Points : Type*} [Fintype Points]

/-- Moving the centre up costs a point at or below the old centre the whole
shift, and saves a point above it at most the shift. -/
theorem moving_the_centre_up_changes_one_error_by_at_least_the_shift
    (value : ℝ)
    {centre other_centre : ℝ}
    (centre_le_other : centre ≤ other_centre) :
    let shift         := other_centre - centre
    let above_count   := if centre < value then (1 : ℝ) else 0
    let signed_shift  := shift * (1 - 2 * above_count)  -- `-shift` above, `+shift` otherwise
    let shifted_error := |value - centre| + signed_shift
    shifted_error ≤ |value - other_centre| := by
  unfold_named_pieces
  split_ifs with is_above <;>
    rcases abs_cases (value - centre) with ⟨centre_cases, _⟩
      | ⟨centre_cases, _⟩ <;>
    rcases abs_cases (value - other_centre) with ⟨other_cases, _⟩
      | ⟨other_cases, _⟩ <;>
    linarith

/-- Added over all points, the signed shifts are the shift times "all the
points minus twice the points above the centre". -/
theorem signed_shifts_add_up_to_the_shift_times_the_surplus
    (values : Points → ℝ)
    (centre shift : ℝ) :
    let above := Finset.univ.filter fun i => centre < values i
    let signed_shifts :=
      ∑ i, shift * (1 - 2 * (if centre < values i then (1 : ℝ) else 0))
    let surplus := (Fintype.card Points : ℝ) - 2 * above.card
    signed_shifts = shift * surplus := by
  unfold_named_pieces
  rw [← Finset.mul_sum, Finset.sum_sub_distrib, ← Finset.mul_sum,
    Finset.sum_boole]
  simp

/-- Moving a centre up, away from a value that has at most half the points
above it, does not lower the summed absolute error. -/
theorem moving_a_centre_away_from_the_median_does_not_help
    (values : Points → ℝ)
    {centre other_centre : ℝ}
    (few_above :
      2 * (Finset.univ.filter fun i => centre < values i).card
        ≤ Fintype.card Points)  -- at most half the points lie above the centre
    (centre_le_other : centre ≤ other_centre) :
    let centre_error := ∑ i, |values i - centre|
    let other_error  := ∑ i, |values i - other_centre|
    centre_error ≤ other_error := by
  unfold_named_pieces
  -- A point at or below `centre` ends up `other_centre - centre` further; a
  -- point above ends up at most that much nearer.
  have summed_effect :
      ∑ i, (|values i - centre| + (other_centre - centre)
          * (1 - 2 * (if centre < values i then (1 : ℝ) else 0)))
        ≤ ∑ i, |values i - other_centre| :=
    Finset.sum_le_sum fun i _ =>
      moving_the_centre_up_changes_one_error_by_at_least_the_shift (values i)
        centre_le_other
  have shift_sum :
      ∑ i, (other_centre - centre)
          * (1 - 2 * (if centre < values i then (1 : ℝ) else 0))
        = (other_centre - centre)
          * (Fintype.card Points
            - 2 * (Finset.univ.filter fun i => centre < values i).card) :=
    signed_shifts_add_up_to_the_shift_times_the_surplus values centre
      (other_centre - centre)
  rw [Finset.sum_add_distrib, shift_sum] at summed_effect
  have few_above_real :
      (2 * (Finset.univ.filter fun i => centre < values i).card : ℝ)
        ≤ Fintype.card Points := by
    exact_mod_cast few_above
  have shift_sum_nonneg :
      0 ≤ (other_centre - centre)
        * ((Fintype.card Points : ℝ)
          - 2 * (Finset.univ.filter fun i => centre < values i).card) :=
    mul_nonneg (sub_nonneg.mpr centre_le_other)
      (sub_nonneg.mpr few_above_real)
  linarith

/-- **Absolute error is least at a median.** If at most half the points are
below `centre` and at most half are above it, no other centre has a smaller
summed absolute error. -/
theorem absolute_error_is_least_at_a_median
    (values : Points → ℝ)
    {centre : ℝ}
    (few_below :
      2 * (Finset.univ.filter fun i => values i < centre).card
        ≤ Fintype.card Points)  -- at most half the points lie below the centre
    (few_above :
      2 * (Finset.univ.filter fun i => centre < values i).card
        ≤ Fintype.card Points)  -- at most half the points lie above the centre
    (other_centre : ℝ) :
    let centre_error := ∑ i, |values i - centre|
    let other_error  := ∑ i, |values i - other_centre|
    centre_error ≤ other_error := by
  unfold_named_pieces
  rcases le_total centre other_centre with centre_le_other | other_le_centre
  · exact moving_a_centre_away_from_the_median_does_not_help values few_above
      centre_le_other
  · -- Turn the line over: "below" becomes "above".
    have flipped_few_above :
        2 * (Finset.univ.filter fun i => -centre < -values i).card
          ≤ Fintype.card Points := by
      simpa using few_below
    have flipped_bound :
        ∑ i, |(fun i => -values i) i - -centre|
          ≤ ∑ i, |(fun i => -values i) i - -other_centre| :=
      moving_a_centre_away_from_the_median_does_not_help (fun i => -values i)
        flipped_few_above (neg_le_neg other_le_centre)
    have flip_invariant : ∀ any_centre : ℝ,
        ∑ i, |-values i - -any_centre| = ∑ i, |values i - any_centre| :=
      fun any_centre => Finset.sum_congr rfl fun i _ => by
        rw [← abs_neg]
        ring_nf
    simp only [] at flipped_bound
    rwa [flip_invariant, flip_invariant] at flipped_bound

variable {Coordinates : Type*} [Fintype Coordinates]
  {Outcomes : Type*} [Fintype Outcomes] [DecidableEq Coordinates]

omit [DecidableEq Coordinates] in
/-- The squared overlap of one vector, times a weight, is one term for every
pair of coordinates. -/
theorem squared_overlap_is_a_sum_over_pairs_of_coordinates
    (weight : ℝ)
    (direction vector : Coordinates → ℝ) :
    let squared_overlap := weight * (∑ i, direction i * vector i) ^ 2
    let sum_over_pairs :=
      ∑ i, ∑ j, direction i * direction j * (weight * (vector i * vector j))
    squared_overlap = sum_over_pairs := by
  unfold_named_pieces
  rw [sq, Finset.sum_mul_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun j _ => by ring

/-- **Random directions are nearly at right angles, on average.** Let
`vector` be a random vector, taking the value `vector outcome` with chance
`chance outcome`, whose coordinates are uncorrelated with mean square
`mean_square`. Its overlap with a fixed vector `direction` has mean square
`mean_square` times the squared length of `direction`. -/
theorem random_directions_are_nearly_at_right_angles
    {chance : Outcomes → ℝ}
    {vector : RandomVector Outcomes Coordinates}
    {mean_square : ℝ}
    (uncorrelated :
      ∀ i j, ∑ outcome, chance outcome * (vector outcome i * vector outcome j)
        = if i = j then mean_square else 0)  -- each coordinate has mean square `mean_square`; distinct ones average to zero
    (direction : Coordinates → ℝ) :
    let overlap_mean_square :=
      ∑ outcome, chance outcome
        * (∑ i, direction i * vector outcome i) ^ 2
    let predicted := mean_square * ∑ i, direction i ^ 2
    overlap_mean_square = predicted := by
  unfold_named_pieces
  -- Squaring the overlap gives one term for every pair of coordinates.
  calc ∑ outcome, chance outcome
        * (∑ i, direction i * vector outcome i) ^ 2
      = ∑ outcome, ∑ i, ∑ j, direction i * direction j
          * (chance outcome * (vector outcome i * vector outcome j)) :=
        Finset.sum_congr rfl fun outcome _ =>
          squared_overlap_is_a_sum_over_pairs_of_coordinates (chance outcome)
            direction (vector outcome)
    _ = ∑ i, ∑ j, ∑ outcome, direction i * direction j
          * (chance outcome * (vector outcome i * vector outcome j)) := by
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun i _ => Finset.sum_comm
    _ = ∑ i, ∑ j, direction i * direction j
          * (if i = j then mean_square else 0) := by
        simp only [← Finset.mul_sum, uncorrelated]
    _ = mean_square * ∑ i, direction i ^ 2 := by
        simp only [mul_ite, mul_zero, Finset.sum_ite_eq, Finset.mem_univ,
          ite_true]
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun i _ => by ring

end SquigglyLine
