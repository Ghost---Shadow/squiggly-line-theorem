/-
A sum of bumps: small far from every centre, and with bounded heights when
the bumps barely overlap. For the page "Radial basis functions".

In plain English. A radial basis model is a sum of bumps,
`Σ heights i * bump (input - centres i)`.

* **Far from every centre the model is near zero.** If the input is at least
  `gap` from every centre, each bump is at most the bump value at distance
  `gap` (`bump_away_from_its_centre_is_small`), so the model is at most the
  summed sizes of the heights times that value. A radial basis model says
  "nothing" far from its data. It does not shoot off as a ReLU network does.
* **Heights are bounded when the bumps barely overlap.** To fit the labels
  exactly, the heights solve `heights i + Σ_{j ≠ i} overlap i j * heights j =
  labels i`, where `overlap i j` is the bump of point `j` read at point `i`.
  If in every row the other overlaps add to at most `overlap_bound < 1`, no
  height is larger than the largest label over `1 - overlap_bound`. Look at
  the largest height: the other terms of its row can cancel at most
  `overlap_bound` times it.
* **Two points with opposite labels.** With overlap `overlap` between the two
  bumps, the heights are the labels over `1 - overlap`. As the bumps widen
  the overlap tends to one and the heights grow without bound: wide bumps fit
  close points with opposite labels only by subtracting two huge numbers.

Theorems:
* `sum_of_bumps_far_from_every_centre_is_small`
* `heights_are_bounded_when_the_bumps_barely_overlap`
* `two_close_points_with_opposite_labels_need_heights_of_label_over_one_minus_overlap`
-/
import «connection-to-the-shape-of-a-network».«the-lift».RadialBasis

namespace SquigglyLine

open Real

section BumpSums

variable {Centres : Type*} [Fintype Centres]

/-- **Far from every centre, a sum of bumps is small.** At an input that is at
least `gap` from every centre, the model is at most the summed sizes of the
heights times the bump value at distance `gap`. -/
theorem sum_of_bumps_far_from_every_centre_is_small
    {width gap : ℝ}
    (gap_nonneg : 0 ≤ gap)
    (heights centres : Centres → ℝ)
    (input : ℝ)
    (input_is_far : ∀ i, gap ≤ |input - centres i|) :
    let model_value := ∑ i, heights i * GET_BUMP width (input - centres i)
    let bump_at_the_gap := exp (-(gap / width) ^ 2 / 2)
    |model_value| ≤ (∑ i, |heights i|) * bump_at_the_gap := by
  intro model_value bump_at_the_gap
  show |∑ i, heights i * GET_BUMP width (input - centres i)|
    ≤ (∑ i, |heights i|) * exp (-(gap / width) ^ 2 / 2)
  have bump_nonneg : ∀ i, 0 ≤ GET_BUMP width (input - centres i) := by
    intro i
    unfold GET_BUMP
    positivity
  calc |∑ i, heights i * GET_BUMP width (input - centres i)|
      ≤ ∑ i, |heights i * GET_BUMP width (input - centres i)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ = ∑ i, |heights i| * GET_BUMP width (input - centres i) := by
        apply Finset.sum_congr rfl
        intro i _
        rw [abs_mul, abs_of_nonneg (bump_nonneg i)]
    _ ≤ ∑ i, |heights i| * exp (-(gap / width) ^ 2 / 2) := by
        apply Finset.sum_le_sum
        intro i _
        exact mul_le_mul_of_nonneg_left
          (bump_away_from_its_centre_is_small gap_nonneg (input_is_far i))
          (abs_nonneg _)
    _ = (∑ i, |heights i|) * exp (-(gap / width) ^ 2 / 2) := by
        rw [Finset.sum_mul]

variable [DecidableEq Centres] [Nonempty Centres]

/-- **Heights are bounded when the bumps barely overlap.** If the heights fit
the labels exactly and in every row the overlaps with the other points add to
at most `overlap_bound`, which is below one, then every height is at most
`label_bound / (1 - overlap_bound)` in size. -/
theorem heights_are_bounded_when_the_bumps_barely_overlap
    (overlap : Centres → Centres → ℝ)
    (heights labels : Centres → ℝ)
    {overlap_bound label_bound : ℝ}
    (heights_fit_the_labels :
      ∀ i, heights i + ∑ j ∈ Finset.univ.erase i, overlap i j * heights j
        = labels i)
    (rows_overlap_little :
      ∀ i, ∑ j ∈ Finset.univ.erase i, |overlap i j| ≤ overlap_bound)
    (overlap_bound_lt_one : overlap_bound < 1)
    (labels_are_bounded : ∀ i, |labels i| ≤ label_bound)
    (point : Centres) :
    |heights point| ≤ label_bound / (1 - overlap_bound) := by
  -- Look at the largest height.
  obtain ⟨top, top_is_largest⟩ := Finite.exists_max fun i => |heights i|
  have largest_nonneg : 0 ≤ |heights top| := abs_nonneg _
  have others :
      |∑ j ∈ Finset.univ.erase top, overlap top j * heights j|
        ≤ overlap_bound * |heights top| := by
    calc |∑ j ∈ Finset.univ.erase top, overlap top j * heights j|
        ≤ ∑ j ∈ Finset.univ.erase top, |overlap top j * heights j| :=
          Finset.abs_sum_le_sum_abs _ _
      _ ≤ ∑ j ∈ Finset.univ.erase top, |overlap top j| * |heights top| := by
          apply Finset.sum_le_sum
          intro j _
          rw [abs_mul]
          exact mul_le_mul_of_nonneg_left (top_is_largest j) (abs_nonneg _)
      _ = (∑ j ∈ Finset.univ.erase top, |overlap top j|) * |heights top| := by
          rw [Finset.sum_mul]
      _ ≤ overlap_bound * |heights top| :=
          mul_le_mul_of_nonneg_right (rows_overlap_little top) largest_nonneg
  have largest_bound : |heights top| ≤ label_bound + overlap_bound * |heights top| := by
    have fit := heights_fit_the_labels top
    have label := labels_are_bounded top
    rw [abs_le] at others label ⊢
    constructor <;> linarith [others.1, others.2, label.1, label.2]
  have room_pos : 0 < 1 - overlap_bound := by linarith
  rw [le_div_iff₀ room_pos]
  have point_le := top_is_largest point
  nlinarith [mul_le_mul_of_nonneg_right point_le room_pos.le]

end BumpSums

/-- **Two close points with opposite labels.** With overlap `overlap` between
the two bumps, which is not one, the heights `label / (1 - overlap)` and its
negative fit the labels `label` and `-label` exactly. -/
theorem two_close_points_with_opposite_labels_need_heights_of_label_over_one_minus_overlap
    {overlap : ℝ}
    (overlap_ne_one : overlap ≠ 1)
    (label : ℝ) :
    let height := label / (1 - overlap)
    let first_fit  := height + overlap * (-height)
    let second_fit := overlap * height + (-height)
    first_fit = label ∧ second_fit = -label := by
  intro height first_fit second_fit
  have room_ne_zero : 1 - overlap ≠ 0 := sub_ne_zero.mpr (Ne.symm overlap_ne_one)
  constructor
  · show label / (1 - overlap) + overlap * (-(label / (1 - overlap))) = label
    field_simp
    ring
  · show overlap * (label / (1 - overlap)) + (-(label / (1 - overlap))) = -label
    field_simp
    ring

end SquigglyLine
