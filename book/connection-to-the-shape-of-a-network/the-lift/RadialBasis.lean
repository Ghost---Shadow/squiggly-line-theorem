/-
Radial basis functions: the width of a bump is its slope.

A radial basis network is a sum of Gaussian bumps of one width. A bump of
width `width` is the unit bump squeezed sideways by `1 / width`, so the
squiggly line theorem for squeezed functions applies with `1 / width` in the
place of the frequency: narrow bumps reach every label and are steep, wide
bumps of modest height are gentle and cannot reach.

Definitions:

* `GET_BUMP`               the Gaussian bump of a given width;
* `EVALUATE_BUMP_NETWORK`  bumps of one width at the centres, with heights;
* `LIFT_BY_BUMPS`          the list of bump values at an input.

Theorems:

* `bump_is_greater_than_zero`, `bump_is_at_most_one`,
  `bump_at_its_centre_equals_one`, `bump_is_the_same_on_both_sides`,
  `bump_does_not_change_under_a_shift` : the bump is positive, at most one,
  one at its centre, and depends only on the distance to its centre;
* `bump_is_the_unit_bump_squeezed` : a bump is the unit bump squeezed by `1 / width`;
* `size_of_the_unit_bump_slope_is_at_most_one`,
  `unit_bump_slope_is_at_most_one`, `bump_slope_is_at_most_one_over_width` : the slope of a bump is
  at most one over its width;
* `bump_network_slope_is_at_most_heights_over_width`,
  `vertical_error_of_bump_network_is_at_most_stretch_times_nearest_distance` :
  so a network is no steeper than its heights over its width, and the slope sandwich
  applies;
* `bump_network_is_a_lifted_model` : a network is a flat model on the lift by
  bumps;
* `table_of_small_bump_overlaps_has_a_determinant_that_is_not_zero`,
  `bump_away_from_its_centre_is_small`, `narrow_bumps_fit_anything`,
  `bumps_fit_when_narrower_than_the_gap` : narrow enough bumps fit any labels exactly.
-/
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.LinearAlgebra.Matrix.Gershgorin
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import «connection-to-the-shape-of-a-network».«the-lift».Lift
import «the-squiggly-line-theorem».«any-function».Compression

namespace SquigglyLine

open Real NNReal

/-- The Gaussian bump of the given width, at an offset from its centre.
Python: `exp(-(offset / width) ** 2 / 2)`. -/
noncomputable def GET_BUMP
    (width : ℝ)
    (offset : ℝ) : ℝ :=
  exp (-(offset / width) ^ 2 / 2)  -- the Gaussian: minus half the squared offset, counted in widths

/-- A bump is always above zero. -/
theorem bump_is_greater_than_zero
    (width : ℝ)
    (offset : ℝ) :
    let bump := GET_BUMP width offset
    0 < bump := by
  unfold_named_pieces
  exact exp_pos _

/-- A bump is never higher than one. -/
theorem bump_is_at_most_one
    (width : ℝ)
    (offset : ℝ) :
    let bump := GET_BUMP width offset
    let highest : ℝ := 1  -- the exponent is never positive, and `exp 0 = 1`
    bump ≤ highest := by
  unfold_named_pieces
  rw [GET_BUMP, ← exp_zero]
  exact exp_le_exp.mpr (by nlinarith [sq_nonneg (offset / width)])

/-- At its centre a bump is one. -/
theorem bump_at_its_centre_equals_one
    (width : ℝ) :
    let bump_at_centre := GET_BUMP width 0
    let full_height : ℝ := 1
    bump_at_centre = full_height := by
  unfold_named_pieces
  simp [GET_BUMP]

/-- A bump is the same on both sides of its centre. -/
theorem bump_is_the_same_on_both_sides
    (width : ℝ)
    (offset : ℝ) :
    let mirrored_bump := GET_BUMP width (-offset)
    let bump          := GET_BUMP width offset
    mirrored_bump = bump := by
  unfold_named_pieces
  simp [GET_BUMP, neg_div]

/-- A bump sees only the distance between input and centre: shifting both
changes nothing. -/
theorem bump_does_not_change_under_a_shift
    (width : ℝ)
    (input : ℝ)
    (centre : ℝ)
    (shift : ℝ) :
    let shifted_bump := GET_BUMP width ((input + shift) - (centre + shift))
    let bump         := GET_BUMP width (input - centre)
    shifted_bump = bump := by
  unfold_named_pieces
  rw [add_sub_add_right_eq_sub]

/-- **A bump of width `width` is the unit bump, squeezed by `1 / width`.** -/
theorem bump_is_the_unit_bump_squeezed
    (width : ℝ) :
    let bump          := GET_BUMP width
    let squeezed_bump :=COMPRESS (1 / width) (GET_BUMP 1)  -- the unit bump, squeezed sideways
    bump = squeezed_bump := by
  unfold_named_pieces
  funext offset
  simp [GET_BUMP, COMPRESS, div_eq_inv_mul]

/-! ### Is one bump an instance of the theorem for any function?

In plain English. The theorem for any function asks that the model reach every
label of the range from every input, within one fixed distance. One bump does
this only near its centre. From its centre, a bump of width `width` reaches a
label at `width` times the distance at which the unit bump reaches it, so the
reach from the centre is divided by the squeeze `1 / width`: this is the reach
half of claim 1, at the centre. Away from the centre it fails. The bump is 1
only at its centre, so an input further than the reach from the centre has no
input within the reach where the bump is 1. So one bump does not meet the first
condition of the theorem on the whole line, for any reach, and the claims that
need it (closer by the squeeze, the vanishing distance, the warp) are not
given by that theorem for a bump placed far from the data. -/

/-- **From its centre, a narrower bump reaches each label sooner.** If the unit
bump takes the value `label` within `reach` of its centre, the bump of width
`width` takes it within `width * reach` of its centre. -/
theorem a_bump_reaches_each_label_from_its_centre_within_width_times_the_unit_reach
    {width reach label : ℝ}
    (width_pos : 0 < width)
    (unit_bump_reaches :
      ∃ unit_offset, |unit_offset| ≤ reach ∧ GET_BUMP 1 unit_offset = label) :
    let squeezed_reach := width * reach  -- the squeeze is `1 / width`
    ∃ offset, |offset| ≤ squeezed_reach ∧ GET_BUMP width offset = label := by
  intro squeezed_reach
  obtain ⟨unit_offset, unit_offset_is_near, unit_bump_hits⟩ := unit_bump_reaches
  refine ⟨width * unit_offset, ?_, ?_⟩
  · rw [abs_mul, abs_of_pos width_pos]
    exact mul_le_mul_of_nonneg_left unit_offset_is_near width_pos.le
  · rw [← unit_bump_hits]
    simp only [GET_BUMP]
    rw [mul_div_cancel_left₀ _ width_pos.ne', div_one]

/-- **One bump does not reach every label from far away.** The bump is 1 only
at its centre. So for any reach, an input further than the reach from the
centre has no input within the reach where the bump is 1: one bump does not
meet the covering condition of the theorem for any function on the whole
line. -/
theorem one_bump_does_not_cover_the_whole_line
    {width : ℝ}
    (width_ne_zero : width ≠ 0)
    (reach : ℝ)
    {label_range : Set ℝ}
    (one_is_a_label : (1 : ℝ) ∈ label_range) :
    ¬ COVERS_WITHIN (GET_BUMP width) reach label_range := by
  intro bump_covers
  -- An input further than the reach from the centre.
  obtain ⟨other_input, is_near, hits_one⟩ :=
    bump_covers (|reach| + 1) 1 one_is_a_label
  -- The bump is 1 only at the centre.
  have exponent_is_zero : -(other_input / width) ^ 2 / 2 = 0 :=
    Real.exp_eq_one_iff _ |>.mp hits_one
  have other_input_is_the_centre : other_input = 0 := by
    have square_is_zero : (other_input / width) ^ 2 = 0 := by linarith
    have ratio_is_zero : other_input / width = 0 := by
      simpa using square_is_zero
    rcases div_eq_zero_iff.mp ratio_is_zero with at_centre | no_width
    · exact at_centre
    · exact absurd no_width width_ne_zero
  -- But the centre is further than the reach from that input.
  rw [other_input_is_the_centre, Real.dist_eq, sub_zero,
    abs_of_nonneg (by positivity)] at is_near
  linarith [le_abs_self reach]

/-- At every offset the size of the slope of the unit bump,
`exp (-offset² / 2) * |offset|`, is at most one. -/
theorem size_of_the_unit_bump_slope_is_at_most_one
    (offset : ℝ) :
    let slope_size := exp (-offset ^ 2 / 2) * |offset|  -- the bump value times the offset
    slope_size ≤ 1 := by
  unfold_named_pieces
  -- `|offset| ≤ offset² / 2 + 1 ≤ exp (offset² / 2)`
  have abs_le_quadratic : |offset| ≤ offset ^ 2 / 2 + 1 := by
    nlinarith [sq_abs offset, sq_nonneg (|offset| - 1)]
  have quadratic_le_exp : offset ^ 2 / 2 + 1 ≤ exp (offset ^ 2 / 2) :=
    add_one_le_exp _
  calc exp (-offset ^ 2 / 2) * |offset|
      ≤ exp (-offset ^ 2 / 2) * exp (offset ^ 2 / 2) :=
        mul_le_mul_of_nonneg_left (abs_le_quadratic.trans quadratic_le_exp)
          (exp_pos _).le
    _ = 1 := by rw [← exp_add]; simp [neg_div]

/-- The unit bump never climbs faster than one. -/
theorem unit_bump_slope_is_at_most_one :
    let unit_bump := GET_BUMP 1
    let slope_limit : SlopeLimit := 1  -- true steepest slope is 1 / √e; one is a bound that is easy to prove
    LipschitzWith slope_limit unit_bump := by
  unfold_named_pieces
  have unit_bump_formula :
      GET_BUMP 1 = fun offset : ℝ => exp (-offset ^ 2 / 2) := by
    funext offset
    simp [GET_BUMP]
  rw [unit_bump_formula]
  have bump_derivative :
      ∀ offset : ℝ,
        HasDerivAt (fun offset : ℝ => exp (-offset ^ 2 / 2))
          (exp (-offset ^ 2 / 2) * (-(2 * offset) / 2)) offset := by
    intro offset
    have chain_rule := ((hasDerivAt_pow 2 offset).neg.div_const 2).exp
    simpa using chain_rule
  refine lipschitzWith_of_nnnorm_deriv_le
    (fun offset => (bump_derivative offset).differentiableAt)
    fun offset => ?_
  rw [(bump_derivative offset).deriv, ← NNReal.coe_le_coe, coe_nnnorm,
    NNReal.coe_one, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs,
    abs_of_pos (exp_pos _)]
  have abs_derivative_factor : |-(2 * offset) / 2| = |offset| := by
    rw [show -(2 * offset) / 2 = -offset by ring, abs_neg]
  rw [abs_derivative_factor]
  exact size_of_the_unit_bump_slope_is_at_most_one offset

/-- **A narrow bump is a steep one.** A bump of width `width` has slope at
most `1 / width`. -/
theorem bump_slope_is_at_most_one_over_width
    (width : ℝ≥0) :
    let bump := GET_BUMP (width : ℝ)
    let squeeze_factor : ℝ≥0 := width⁻¹     -- the unit bump is squeezed by one over the width
    let unit_slope_limit : SlopeLimit := 1  -- the unit bump's slope bound
    let slope_limit := squeeze_factor * unit_slope_limit  -- squeezing multiplies the slope by the factor
    LipschitzWith slope_limit bump := by
  unfold_named_pieces
  have bump_is_squeezed :
      GET_BUMP (width : ℝ) = COMPRESS (1 / (width : ℝ)) (GET_BUMP 1) :=
    bump_is_the_unit_bump_squeezed width
  have unit_bump_slope : LipschitzWith 1 (GET_BUMP 1) :=
    unit_bump_slope_is_at_most_one
  rw [bump_is_squeezed]
  have squeezed_slope :=
    squeezing_multiplies_the_slope_limit unit_bump_slope width⁻¹
  simpa using squeezed_slope

variable {Examples : Type*} [Fintype Examples]

/-- A radial basis network: bumps of one width at the centres, with the given
heights.
Python: `sum(heights[i] * GET_BUMP(width, input - centres[i])
for i in centres)`. -/
noncomputable def EVALUATE_BUMP_NETWORK
    (width : ℝ)
    (centres : InputPerExample Examples ℝ)
    (heights : NumberPerExample Examples)
    (input : ℝ) : ℝ :=
  ∑ i, heights i * GET_BUMP width (input - centres i)

/-- **The network is no steeper than its heights over its width.** -/
theorem bump_network_slope_is_at_most_heights_over_width
    (width : ℝ≥0)
    (centres : InputPerExample Examples ℝ)
    (heights : NumberPerExample Examples) :
    let network := EVALUATE_BUMP_NETWORK (width : ℝ) centres heights
    let total_height : ℝ≥0 := ∑ i, ‖heights i‖₊
    let slope_limit := total_height * width⁻¹  -- each bump has slope `width⁻¹`, scaled by its height
    LipschitzWith slope_limit network := by
  unfold_named_pieces
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  have bump_slope : LipschitzWith (width⁻¹ * 1) (GET_BUMP (width : ℝ)) :=
    bump_slope_is_at_most_one_over_width width
  have bump_change_le :
      ∀ i,
        |GET_BUMP (width : ℝ) (input - centres i)
            - GET_BUMP (width : ℝ) (other_input - centres i)|
          ≤ (width⁻¹ : ℝ≥0) * |input - other_input| := by
    intro i
    have step :=
      bump_slope.dist_le_mul (input - centres i) (other_input - centres i)
    simpa [Real.dist_eq] using step
  simp only [Real.dist_eq, EVALUATE_BUMP_NETWORK, NNReal.coe_mul,
    NNReal.coe_sum, coe_nnnorm, Real.norm_eq_abs]
  rw [← Finset.sum_sub_distrib]
  -- The change of the sum is the sum of the changes, each at most its
  -- height times the slope of a bump.
  calc |∑ i, (heights i * GET_BUMP (width : ℝ) (input - centres i)
          - heights i * GET_BUMP (width : ℝ) (other_input - centres i))|
      ≤ ∑ i, |heights i * GET_BUMP (width : ℝ) (input - centres i)
          - heights i * GET_BUMP (width : ℝ) (other_input - centres i)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i, |heights i| * ((width⁻¹ : ℝ≥0) * |input - other_input|) := by
        refine Finset.sum_le_sum fun i _ => ?_
        rw [← mul_sub, abs_mul]
        exact mul_le_mul_of_nonneg_left (bump_change_le i) (abs_nonneg _)
    _ = (∑ i, |heights i|) * (width⁻¹ : ℝ≥0) * |input - other_input| := by
        rw [Finset.sum_mul, Finset.sum_mul]
        exact Finset.sum_congr rfl fun i _ => by ring

/-- **Near needs narrow or tall.** The vertical error of a radial basis
network is at most `√(1 + (heights / width)²)` times its distance to the data
point. -/
theorem vertical_error_of_bump_network_is_at_most_stretch_times_nearest_distance
    (width : ℝ≥0)
    (centres : InputPerExample Examples ℝ)
    (heights : NumberPerExample Examples)
    (data_point : DataPoint ℝ) :
    let network          := EVALUATE_BUMP_NETWORK (width : ℝ) centres heights
    let vertical_error   := GET_VERTICAL_ERROR network data_point
    let nearest_distance := GET_NEAREST_DISTANCE network data_point
    let total_height : ℝ≥0 := ∑ i, ‖heights i‖₊
    let slope_limit : SlopeLimit := total_height * width⁻¹  -- heights over width
    let stretch := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * nearest_distance := by
  unfold_named_pieces
  have network_slope :
      LipschitzWith ((∑ i, ‖heights i‖₊) * width⁻¹)
        (EVALUATE_BUMP_NETWORK (width : ℝ) centres heights) :=
    bump_network_slope_is_at_most_heights_over_width width centres heights
  exact vertical_error_is_at_most_stretch_times_nearest_distance
    network_slope data_point

/-- The lift of a radial basis network: the list of bump values at an input.
Python: `[GET_BUMP(width, input - centres[i]) for i in centres]`. -/
noncomputable def LIFT_BY_BUMPS
    (width : ℝ)
    (centres : InputPerExample Examples ℝ)
    (input : ℝ) : EuclideanSpace ℝ Examples :=
  WithLp.toLp 2 fun i => GET_BUMP width (input - centres i)

/-- **A radial basis network is a flat model on the lift by bumps.** -/
theorem bump_network_is_a_lifted_model
    (width : ℝ)
    (centres : InputPerExample Examples ℝ)
    (heights : NumberPerExample Examples)
    (input : ℝ) :
    let network_value := EVALUATE_BUMP_NETWORK width centres heights input
    let features : FeatureMap ℝ (EuclideanSpace ℝ Examples) :=
      LIFT_BY_BUMPS width centres
    let height_vector : EuclideanSpace ℝ Examples := WithLp.toLp 2 heights
    let lifted_value := EVALUATE_LIFTED_MODEL features height_vector input
    network_value = lifted_value := by
  unfold_named_pieces
  simp [EVALUATE_BUMP_NETWORK, EVALUATE_LIFTED_MODEL, LIFT_BY_BUMPS,
    PiLp.inner_apply, mul_comm]

/-- Away from its centre by at least `gap`, a bump is at most
`exp (-(gap / width)² / 2)`. -/
theorem bump_away_from_its_centre_is_small
    {width gap offset : ℝ}
    (gap_nonneg : 0 ≤ gap)
    (gap_le_offset : gap ≤ |offset|) :
    let bump  := GET_BUMP width offset
    let bound := exp (-(gap / width) ^ 2 / 2)  -- the bump value at distance exactly `gap`
    bump ≤ bound := by
  unfold_named_pieces
  rw [GET_BUMP]
  refine exp_le_exp.mpr ?_
  have gap_sq_le_offset_sq : (gap / width) ^ 2 ≤ (offset / width) ^ 2 := by
    rw [div_pow, div_pow]
    refine div_le_div_of_nonneg_right ?_ (sq_nonneg width)
    calc gap ^ 2 ≤ |offset| ^ 2 := pow_le_pow_left₀ gap_nonneg gap_le_offset 2
      _ = offset ^ 2 := sq_abs offset
  linarith

/-- **The table of bump overlaps can be inverted.** Its diagonal entries are
one. If the other entries of each row add up to less than one, its
determinant is not zero (Gershgorin). -/
theorem table_of_small_bump_overlaps_has_a_determinant_that_is_not_zero
    [DecidableEq Examples]
    (width : ℝ)
    (inputs : InputPerExample Examples ℝ)
    (overlaps_are_small :
      ∀ i,
        let overlap_with_others :=
          ∑ j ∈ Finset.univ.erase i, GET_BUMP width (inputs i - inputs j)
        overlap_with_others < 1) :
    let overlap_table : Matrix Examples Examples ℝ :=
      Matrix.of fun i j => GET_BUMP width (inputs i - inputs j)
    overlap_table.det ≠ 0 := by
  intro overlap_table
  refine det_ne_zero_of_sum_row_lt_diag fun i => ?_
  have bump_at_centre : GET_BUMP width 0 = 1 :=
    bump_at_its_centre_equals_one width
  have diagonal_is_one : ‖overlap_table i i‖ = 1 := by  -- a bump at its own centre
    simp [overlap_table, bump_at_centre]
  rw [diagonal_is_one]
  calc ∑ j ∈ Finset.univ.erase i, ‖overlap_table i j‖
      = ∑ j ∈ Finset.univ.erase i, GET_BUMP width (inputs i - inputs j) :=
        Finset.sum_congr rfl fun j _ => by
          have bump_positive : 0 < GET_BUMP width (inputs i - inputs j) :=
            bump_is_greater_than_zero _ _
          simp [overlap_table, Real.norm_eq_abs, abs_of_pos bump_positive]
    _ < 1 := overlaps_are_small i

/-- **Narrow bumps fit anything.** Put a bump on every data point. If at each
point the other bumps together are worth less than one, some heights fit any
labels exactly. -/
theorem narrow_bumps_fit_anything
    [DecidableEq Examples]
    (width : ℝ)
    (inputs : InputPerExample Examples ℝ)
    (labels : NumberPerExample Examples)
    (overlaps_are_small :
      ∀ i,
        let overlap_with_others :=
          ∑ j ∈ Finset.univ.erase i, GET_BUMP width (inputs i - inputs j)
        overlap_with_others < 1) :  -- the bump at its own point is worth exactly one
    ∃ heights : NumberPerExample Examples,
      ∀ i,
        let network_value :=
          EVALUATE_BUMP_NETWORK width inputs heights (inputs i)
        network_value = labels i := by
  -- The table of overlaps has ones on its diagonal and small entries off it,
  -- so it can be inverted.
  let overlap_table : Matrix Examples Examples ℝ :=
    Matrix.of fun i j => GET_BUMP width (inputs i - inputs j)
  have table_det_ne_zero : overlap_table.det ≠ 0 :=
    table_of_small_bump_overlaps_has_a_determinant_that_is_not_zero
      width inputs overlaps_are_small
  refine ⟨overlap_table⁻¹.mulVec labels, fun i => ?_⟩
  unfold_named_pieces
  have table_times_inverse :
      overlap_table.mulVec (overlap_table⁻¹.mulVec labels) = labels := by
    rw [Matrix.mulVec_mulVec,
      Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr table_det_ne_zero),
      Matrix.one_mulVec]
  have row_equation := congrFun table_times_inverse i
  simpa [EVALUATE_BUMP_NETWORK, Matrix.mulVec, dotProduct, overlap_table,
    mul_comm] using row_equation

/-- **How narrow is narrow enough.** If every two inputs are at least `gap`
apart and the bumps are narrow enough that `count - 1` of them at that
distance are together worth less than one, the network with a bump on every
input fits any labels exactly. -/
theorem bumps_fit_when_narrower_than_the_gap
    [DecidableEq Examples]
    {width gap : ℝ}
    (gap_nonneg : 0 ≤ gap)
    (inputs : InputPerExample Examples ℝ)
    (labels : NumberPerExample Examples)
    (inputs_are_apart :
      ∀ i j,
        let are_different := i ≠ j
        let distance      := |inputs i - inputs j|
        let is_far_enough := gap ≤ distance
        are_different → is_far_enough)
    (bumps_are_narrow :
      let other_count : ℝ := ((Fintype.card Examples - 1 : ℕ) : ℝ)  -- the other bumps at one input
      let worst_bump := exp (-(gap / width) ^ 2 / 2)  -- no other bump is higher than at distance `gap`
      other_count * worst_bump < 1) :
    ∃ heights : NumberPerExample Examples,
      ∀ i,
        let network_value :=
          EVALUATE_BUMP_NETWORK width inputs heights (inputs i)
        network_value = labels i := by
  refine narrow_bumps_fit_anything width inputs labels fun i => ?_
  unfold_named_pieces
  -- Each other bump is at most the bump at distance `gap`, and there are
  -- `count - 1` of them.
  calc ∑ j ∈ Finset.univ.erase i, GET_BUMP width (inputs i - inputs j)
      ≤ ∑ _j ∈ Finset.univ.erase i, exp (-(gap / width) ^ 2 / 2) :=
        Finset.sum_le_sum fun j other_mem =>
          bump_away_from_its_centre_is_small gap_nonneg
            (inputs_are_apart i j (Finset.ne_of_mem_erase other_mem).symm)
    _ = ((Fintype.card Examples - 1 : ℕ) : ℝ)
          * exp (-(gap / width) ^ 2 / 2) := by
        rw [Finset.sum_const, Finset.card_erase_of_mem (Finset.mem_univ i),
          Finset.card_univ, nsmul_eq_mul]
    _ < 1 := bumps_are_narrow

/-! ### One bump stays away from a data point off its centre

In plain English. Take a data point with label 1 at the place `place`, away
from the centre of the bump. A point of the bump's curve is either over an
input within `place / 2` of the centre, and then it is at least `place / 2`
to the side of the data point; or it is over an input further out, and there
the bump is at most its value half way, `exp (-(place / 2 / width)² / 2)`, so
the point is at least `1` minus that below the data point. Either way the
curve is not near. As the width goes to zero the second number goes to 1, so
the nearest distance does not go to zero: it stays above the smaller of
`place / 2` and about 1. This is claim 2 (the distance vanishes) proved false
for one bump placed away from the data. -/

/-- **One bump stays away from a data point off its centre.** For a data point
with label 1 at the place `place > 0`, the nearest distance to the curve of a
bump centred at 0 is at least the smaller of `place / 2` and `1` minus the
value of the bump half way to the point. -/
theorem one_bump_stays_away_from_a_data_point_off_its_centre
    {width : ℝ}
    {place : ℝ}
    (place_pos : 0 < place) :
    let data_point : DataPoint ℝ := (place, 1)
    let nearest_distance := GET_NEAREST_DISTANCE (GET_BUMP width) data_point
    let value_half_way := exp (-(place / 2 / width) ^ 2 / 2)  -- the bump at distance `place / 2` from its centre
    min (place / 2) (1 - value_half_way) ≤ nearest_distance := by
  intro data_point nearest_distance value_half_way
  have graph_is_nonempty : (GET_GRAPH (GET_BUMP width)).Nonempty :=
    ⟨_, Set.mem_range_self (0 : ℝ)⟩
  refine (Metric.le_infDist graph_is_nonempty).mpr ?_
  rintro _ ⟨input, rfl⟩
  rw [distance_between_data_points_is_by_pythagoras data_point
    (input, GET_BUMP width input)]
  show min (place / 2) (1 - value_half_way)
    ≤ √(dist place input ^ 2 + dist (1 : ℝ) (GET_BUMP width input) ^ 2)
  -- Each side of the right triangle is at most its diagonal.
  have side_is_at_most_diagonal : dist place input
      ≤ √(dist place input ^ 2 + dist (1 : ℝ) (GET_BUMP width input) ^ 2) :=
    Real.le_sqrt_of_sq_le
      (by nlinarith [sq_nonneg (dist (1 : ℝ) (GET_BUMP width input))])
  have height_is_at_most_diagonal : dist (1 : ℝ) (GET_BUMP width input)
      ≤ √(dist place input ^ 2 + dist (1 : ℝ) (GET_BUMP width input) ^ 2) :=
    Real.le_sqrt_of_sq_le (by nlinarith [sq_nonneg (dist place input)])
  by_cases input_is_near_the_centre : |input| ≤ place / 2
  · -- Then the input is at least `place / 2` to the side of the data point.
    have gap_in_input : place / 2 ≤ dist place input := by
      rw [Real.dist_eq]
      have := abs_sub_abs_le_abs_sub place input
      rw [abs_of_pos place_pos] at this
      linarith
    calc min (place / 2) (1 - value_half_way)
        ≤ place / 2 := min_le_left _ _
      _ ≤ dist place input := gap_in_input
      _ ≤ √(dist place input ^ 2 + dist (1 : ℝ) (GET_BUMP width input) ^ 2) :=
          side_is_at_most_diagonal
  · -- Otherwise the bump is small there, so the point is well below the label.
    have bump_is_small : GET_BUMP width input ≤ value_half_way :=
      bump_away_from_its_centre_is_small (by positivity)
        (le_of_lt (not_le.mp input_is_near_the_centre))
    have gap_in_label :
        1 - value_half_way ≤ dist (1 : ℝ) (GET_BUMP width input) := by
      rw [Real.dist_eq]
      have := le_abs_self (1 - GET_BUMP width input)
      linarith
    calc min (place / 2) (1 - value_half_way)
        ≤ 1 - value_half_way := min_le_right _ _
      _ ≤ dist (1 : ℝ) (GET_BUMP width input) := gap_in_label
      _ ≤ √(dist place input ^ 2 + dist (1 : ℝ) (GET_BUMP width input) ^ 2) :=
          height_is_at_most_diagonal

/-- **The distance to one bump does not vanish as the bump narrows.** Once the
width is at most a quarter of the distance from the centre to the data point,
the nearest distance is at least the smaller of half that distance and
`1 - exp (-2)`, which is about 0.86, whatever the width. -/
theorem the_distance_to_one_bump_does_not_vanish_as_the_bump_narrows
    {width : ℝ}
    (width_pos : 0 < width)
    {place : ℝ}
    (bump_is_narrow : 4 * width ≤ place) :
    let data_point : DataPoint ℝ := (place, 1)
    let nearest_distance := GET_NEAREST_DISTANCE (GET_BUMP width) data_point
    min (place / 2) (1 - exp (-2)) ≤ nearest_distance := by
  intro data_point nearest_distance
  have place_pos : 0 < place := by linarith
  have general_bound :=
    one_bump_stays_away_from_a_data_point_off_its_centre
      (width := width) place_pos
  simp only at general_bound
  -- Half way to the point is at least two widths out, where the bump is at
  -- most `exp (-2)`.
  have two_widths_out : 2 ≤ place / 2 / width := by
    rw [le_div_iff₀ width_pos]
    linarith
  have value_half_way_is_small :
      exp (-(place / 2 / width) ^ 2 / 2) ≤ exp (-2) := by
    refine exp_le_exp.mpr ?_
    nlinarith [two_widths_out]
  exact le_trans (min_le_min le_rfl (by linarith)) general_bound

end SquigglyLine
