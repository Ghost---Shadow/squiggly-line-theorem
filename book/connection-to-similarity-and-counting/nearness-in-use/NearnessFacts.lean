/-
Three facts about nearness in use: the error of the nearest neighbour against
the best possible error, a place where k-means stops short of the best, and a
change of units that changes the nearest neighbour. For the page on nearest
neighbours, k-means and contrastive learning.

In plain English.

* **The nearest neighbour is at most twice as wrong as the best possible
  rule** (the limit of Cover and Hart, for finitely many regions). Split the
  inputs into regions. In region `i`, which holds the share `shares i` of the
  inputs, the less likely of the two labels has chance `minority i`. The best
  possible rule is wrong there with chance `minority i`, so its error is the
  average `best_error`. With very many data points the nearest neighbour of
  an input in region `i` carries a label drawn the same way, and the two
  disagree with chance `2 * minority i * (1 - minority i)`. The average of
  that is `2 * best_error - 2 * (average of minority²)`, and an average of
  squares is at least the square of the average. So the error of the nearest
  neighbour is at most `2 * best_error * (1 - best_error)`.
* **k-means can stop short of the best.** Four points at the corners of a
  rectangle four wide and one high, and two centres at the middles of the
  long sides. Each point is strictly nearer to the centre on its own side,
  and each centre is the mean of its two points, so neither half of a round
  of k-means changes anything. The cost is 16. Centres at the middles of the
  short sides cost 1.
* **Units decide who is nearest.** A query at the origin with the points
  `(0, 1)` and `(2, 0)`: the first is nearer. Measure the first coordinate in
  a unit four times as large and the second point is nearer.

Theorems:
* `average_of_squares_is_at_least_the_square_of_the_average`
* `nearest_neighbour_error_is_at_most_twice_the_best_error`
* `k_means_can_stop_short_of_the_best`
* `a_change_of_units_changes_the_nearest_neighbour`
-/
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

section CoverAndHart

variable {Regions : Type*} [Fintype Regions]

/-- **An average of squares is at least the square of the average**, for
shares that are at least zero and add to one. -/
theorem average_of_squares_is_at_least_the_square_of_the_average
    {shares values : Regions → ℝ}
    (shares_nonneg : ∀ i, 0 ≤ shares i)
    (shares_add_to_one : ∑ i, shares i = 1) :
    let average            := ∑ i, shares i * values i
    let average_of_squares := ∑ i, shares i * values i ^ 2
    average ^ 2 ≤ average_of_squares := by
  intro average average_of_squares
  -- The average squared distance from the average is at least zero.
  have spread_nonneg : 0 ≤ ∑ i, shares i * (values i - average) ^ 2 :=
    Finset.sum_nonneg fun i _ => mul_nonneg (shares_nonneg i) (sq_nonneg _)
  have spread_is :
      ∑ i, shares i * (values i - average) ^ 2
        = average_of_squares - 2 * average * average
          + average ^ 2 * ∑ i, shares i := by
    show _ = ∑ i, shares i * values i ^ 2
      - 2 * average * (∑ i, shares i * values i) + average ^ 2 * ∑ i, shares i
    simp only [Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [spread_is, shares_add_to_one] at spread_nonneg
  nlinarith

/-- **The nearest neighbour is at most twice as wrong as the best possible
rule.** With `minority i` the chance of the less likely label in region `i`:
the error of the nearest neighbour with very many data points,
`Σ shares i * 2 * minority i * (1 - minority i)`, is at most
`2 * best_error * (1 - best_error)`, where `best_error` is the error of the
best possible rule. -/
theorem nearest_neighbour_error_is_at_most_twice_the_best_error
    {shares minority : Regions → ℝ}
    (shares_nonneg : ∀ i, 0 ≤ shares i)
    (shares_add_to_one : ∑ i, shares i = 1) :
    let best_error := ∑ i, shares i * minority i
    let nearest_neighbour_error :=
      ∑ i, shares i * (2 * minority i * (1 - minority i))
    nearest_neighbour_error ≤ 2 * best_error * (1 - best_error) := by
  intro best_error nearest_neighbour_error
  have squares :=
    average_of_squares_is_at_least_the_square_of_the_average
      (values := minority) shares_nonneg shares_add_to_one
  simp only at squares
  have error_is :
      nearest_neighbour_error
        = 2 * best_error - 2 * ∑ i, shares i * minority i ^ 2 := by
    show ∑ i, shares i * (2 * minority i * (1 - minority i))
      = 2 * (∑ i, shares i * minority i) - 2 * ∑ i, shares i * minority i ^ 2
    simp only [Finset.mul_sum, ← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [error_is]
  show 2 * best_error - 2 * ∑ i, shares i * minority i ^ 2
    ≤ 2 * best_error * (1 - best_error)
  have squares' : best_error ^ 2 ≤ ∑ i, shares i * minority i ^ 2 := squares
  nlinarith

end CoverAndHart

/-- The squared distance between two points of the plane.
Python: `(p[0] - q[0]) ** 2 + (p[1] - q[1]) ** 2`. -/
def GET_SQUARED_PLANE_DISTANCE
    (point other_point : ℝ × ℝ) : ℝ :=
  (point.1 - other_point.1) ^ 2 + (point.2 - other_point.2) ^ 2

/-- **k-means can stop short of the best.** Four points at the corners of a
rectangle four wide and one high; the centres `(2, 0)` and `(2, 1)`. Every
point is strictly nearer to the centre on its own side, each centre is the
mean of its two points, and the cost is 16; the centres `(0, 1/2)` and
`(4, 1/2)` cost 1. -/
theorem k_means_can_stop_short_of_the_best :
    let lower_left  : ℝ × ℝ := (0, 0)
    let upper_left  : ℝ × ℝ := (0, 1)
    let lower_right : ℝ × ℝ := (4, 0)
    let upper_right : ℝ × ℝ := (4, 1)
    let lower_centre : ℝ × ℝ := (2, 0)
    let upper_centre : ℝ × ℝ := (2, 1)
    let left_centre  : ℝ × ℝ := (0, 1 / 2)
    let right_centre : ℝ × ℝ := (4, 1 / 2)
    let every_point_is_nearer_to_its_own_centre :=
      GET_SQUARED_PLANE_DISTANCE lower_left lower_centre
          < GET_SQUARED_PLANE_DISTANCE lower_left upper_centre
        ∧ GET_SQUARED_PLANE_DISTANCE lower_right lower_centre
          < GET_SQUARED_PLANE_DISTANCE lower_right upper_centre
        ∧ GET_SQUARED_PLANE_DISTANCE upper_left upper_centre
          < GET_SQUARED_PLANE_DISTANCE upper_left lower_centre
        ∧ GET_SQUARED_PLANE_DISTANCE upper_right upper_centre
          < GET_SQUARED_PLANE_DISTANCE upper_right lower_centre
    let every_centre_is_the_mean_of_its_points :=
      lower_centre
          = ((lower_left.1 + lower_right.1) / 2, (lower_left.2 + lower_right.2) / 2)
        ∧ upper_centre
          = ((upper_left.1 + upper_right.1) / 2, (upper_left.2 + upper_right.2) / 2)
    let cost_where_it_stopped :=
      GET_SQUARED_PLANE_DISTANCE lower_left lower_centre
        + GET_SQUARED_PLANE_DISTANCE lower_right lower_centre
        + GET_SQUARED_PLANE_DISTANCE upper_left upper_centre
        + GET_SQUARED_PLANE_DISTANCE upper_right upper_centre
    let cost_of_the_other_pair :=
      GET_SQUARED_PLANE_DISTANCE lower_left left_centre
        + GET_SQUARED_PLANE_DISTANCE upper_left left_centre
        + GET_SQUARED_PLANE_DISTANCE lower_right right_centre
        + GET_SQUARED_PLANE_DISTANCE upper_right right_centre
    every_point_is_nearer_to_its_own_centre
      ∧ every_centre_is_the_mean_of_its_points
      ∧ cost_where_it_stopped = 16
      ∧ cost_of_the_other_pair = 1 := by
  simp only [GET_SQUARED_PLANE_DISTANCE]
  norm_num

/-- **Units decide who is nearest.** From the origin, `(0, 1)` is nearer than
`(2, 0)`. With the first coordinate measured in a unit four times as large,
`(2, 0)` becomes `(1/2, 0)` and is the nearer one. -/
theorem a_change_of_units_changes_the_nearest_neighbour :
    let query        : ℝ × ℝ := (0, 0)
    let first_point  : ℝ × ℝ := (0, 1)
    let second_point : ℝ × ℝ := (2, 0)
    let rescale := fun point : ℝ × ℝ => (point.1 / 4, point.2)
    let first_is_nearer_before :=
      GET_SQUARED_PLANE_DISTANCE query first_point
        < GET_SQUARED_PLANE_DISTANCE query second_point
    let second_is_nearer_after :=
      GET_SQUARED_PLANE_DISTANCE (rescale query) (rescale second_point)
        < GET_SQUARED_PLANE_DISTANCE (rescale query) (rescale first_point)
    first_is_nearer_before ∧ second_is_nearer_after := by
  simp only [GET_SQUARED_PLANE_DISTANCE]
  norm_num

end SquigglyLine
