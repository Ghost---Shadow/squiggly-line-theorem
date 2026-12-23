/-
The table of bump values: it can always be inverted, ridge fits are bounded by
the labels, and leaving one point out costs no refit. For the page "Radial
basis functions".

In plain English. Put a bump on each data point. The *bump table* has in row
`i` and column `j` the bump of point `j` read at point `i`.

* **Positive definite.** For points that are all different, every list of
  heights that is not all zero gives `Σᵢ Σⱼ hᵢ hⱼ table[i, j] > 0`. Why: a
  bump of the distance between `a` and `b` (in widths) is
  `exp(-|a|²/2) × exp(-|b|²/2) × exp(a · b)`. The last factor is the series
  `Σₖ (a · b)ᵏ / k!`, and each term of the series makes the double sum a sum
  of squares. So the double sum is never negative, and it is zero only if
  `Σᵢ gᵢ (v · aᵢ)ᵏ = 0` for every power `k` and every direction `v`. Take a
  direction in which all the points have different heights `v · aᵢ`: a
  Vandermonde table of different numbers has only the zero solution. So at
  every width an exact fit exists.
* **The leading bumps at one input** also: a bump table with a ridge `λ` added
  to its diagonal has exactly one solution, and the heights are at most the
  length of the label list over `λ`. Multiply the equations by the heights:
  the table part is never negative, so `λ |h|² ≤ h · y ≤ |h| |y|`.
* **Leave one out.** Fit without point `i` and read the fit at point `i`. The
  miss is `hᵢ / Bᵢᵢ`, where `h` are the heights of the full fit and `B` is the
  inverse of the full table. Why: taking `hᵢ / Bᵢᵢ` times column `i` of the
  inverse away from the heights sets height `i` to zero, keeps every equation
  but the one of point `i`, and moves that one by exactly `hᵢ / Bᵢᵢ`.
* **The unit bump's steepest slope** is exactly `exp(-1/2)`: `|x| ≤
  exp((x² - 1)/2)` because `exp t ≥ 1 + t`, and at `x = 1` both sides are one.
* **Far from every centre in any normed space** a sum of bumps is small.

Theorems:
* `the_bump_table_of_distinct_points_is_positive_definite`
* `the_bump_table_of_distinct_inputs_can_be_inverted_at_every_width`
* `a_ridge_fit_of_a_bump_table_has_exactly_one_solution`
* `ridge_heights_are_at_most_the_length_of_the_labels_over_the_ridge`
* `the_miss_at_a_left_out_point_is_its_height_over_its_entry_of_the_inverse`
* `the_diagonal_of_the_inverse_of_a_ridge_table_is_above_zero`
* `the_unit_bump_slope_limit_is_exactly_the_exponential_of_minus_one_half`
* `a_sum_of_bumps_far_from_every_centre_is_small_in_any_normed_space`
-/
import Mathlib.LinearAlgebra.Matrix.PosDef
import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Analysis.Normed.Algebra.Exponential
import «connection-to-the-shape-of-a-network».«the-lift».RadialBasis

namespace SquigglyLine

open Real Matrix
open scoped NNReal

/-- The bump table: the bump of point `j` read at point `i`.
Python: `[[GET_BUMP(width, norm(x_i - x_j)) for x_j in points] for x_i in points]`. -/
noncomputable def GET_BUMP_TABLE {Examples Points : Type*} [NormedAddCommGroup Points]
    (width : ℝ)
    (points : Examples → Points) : Matrix Examples Examples ℝ :=
  Matrix.of fun i j => GET_BUMP width ‖points i - points j‖

section Table

variable {Examples Coords : Type*} [Fintype Examples] [Fintype Coords]

/-- One term of the series: the double sum of `k`-th powers of dot products is
a sum of squares, one square for each choice of `k` coordinates. -/
theorem the_double_sum_of_powers_of_dot_products_is_a_sum_of_squares
    (weights : Examples → ℝ)
    (scaled : Examples → Coords → ℝ)
    (k : ℕ) :
    let double_sum :=
      ∑ i, ∑ j, weights i * weights j * (∑ m, scaled i m * scaled j m) ^ k
    let sum_of_squares :=
      ∑ choice : Fin k → Coords, (∑ i, weights i * ∏ t, scaled i (choice t)) ^ 2
    double_sum = sum_of_squares := by
  classical
  intro double_sum sum_of_squares
  have power_of_sum : ∀ i j,
      (∑ m, scaled i m * scaled j m) ^ k
        = ∑ choice : Fin k → Coords,
            (∏ t, scaled i (choice t)) * ∏ t, scaled j (choice t) := by
    intro i j
    rw [Fintype.sum_pow]
    exact Finset.sum_congr rfl fun choice _ => Finset.prod_mul_distrib
  show ∑ i, ∑ j, weights i * weights j * (∑ m, scaled i m * scaled j m) ^ k
    = ∑ choice : Fin k → Coords, (∑ i, weights i * ∏ t, scaled i (choice t)) ^ 2
  have expand : ∀ i,
      ∑ j, weights i * weights j * (∑ m, scaled i m * scaled j m) ^ k
        = ∑ choice : Fin k → Coords,
            ∑ j, (weights i * ∏ t, scaled i (choice t))
              * (weights j * ∏ t, scaled j (choice t)) := by
    intro i
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [power_of_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun choice _ => by ring
  simp_rw [expand]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun choice _ => ?_
  rw [sq, Finset.sum_mul_sum]

/-- The double sum of the bump table is the series, term by term. -/
theorem the_quadratic_form_of_the_bump_table_is_a_series_of_sums_of_squares
    (width : ℝ)
    (points : Examples → EuclideanSpace ℝ Coords)
    (heights : Examples → ℝ) :
    let scaled : Examples → Coords → ℝ := fun i m => points i m / width
    let weights : Examples → ℝ :=
      fun i => heights i * exp (-(∑ m, scaled i m ^ 2) / 2)
    let term : ℕ → ℝ := fun k =>
      (∑ choice : Fin k → Coords, (∑ i, weights i * ∏ t, scaled i (choice t)) ^ 2)
        / k.factorial
    let quadratic_form :=
      ∑ i, ∑ j, heights i * heights j * GET_BUMP width ‖points i - points j‖
    HasSum term quadratic_form := by
  intro scaled weights term quadratic_form
  have bump_splits : ∀ i j,
      GET_BUMP width ‖points i - points j‖
        = exp (-(∑ m, scaled i m ^ 2) / 2) * exp (-(∑ m, scaled j m ^ 2) / 2)
          * exp (∑ m, scaled i m * scaled j m) := by
    intro i j
    rw [GET_BUMP, ← exp_add, ← exp_add, div_pow, EuclideanSpace.norm_sq_eq]
    congr 1
    have square_of_gap :
        (∑ m, ‖(points i - points j) m‖ ^ 2) / width ^ 2
          = ∑ m, scaled i m ^ 2 + ∑ m, scaled j m ^ 2
            - 2 * ∑ m, scaled i m * scaled j m := by
      rw [Finset.sum_div, Finset.mul_sum, ← Finset.sum_add_distrib,
        ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun m _ => ?_
      simp only [scaled, PiLp.sub_apply, Real.norm_eq_abs, sq_abs]
      ring
    rw [square_of_gap]
    ring
  have series : ∀ t : ℝ, HasSum (fun k : ℕ => t ^ k / k.factorial) (exp t) := by
    intro t
    rw [Real.exp_eq_exp_ℝ]
    exact NormedSpace.expSeries_div_hasSum_exp t
  have each_pair : ∀ i j,
      HasSum (fun k : ℕ => weights i * weights j
          * (∑ m, scaled i m * scaled j m) ^ k / k.factorial)
        (heights i * heights j * GET_BUMP width ‖points i - points j‖) := by
    intro i j
    have scaled_series :=
      (series (∑ m, scaled i m * scaled j m)).mul_left (weights i * weights j)
    have value :
        weights i * weights j * exp (∑ m, scaled i m * scaled j m)
          = heights i * heights j * GET_BUMP width ‖points i - points j‖ := by
      rw [bump_splits]
      simp only [weights]
      ring
    rw [value] at scaled_series
    exact scaled_series.congr_fun fun k => by ring
  have all_pairs :=
    hasSum_sum (s := Finset.univ) fun i _ =>
      hasSum_sum (s := Finset.univ) fun j _ => each_pair i j
  refine all_pairs.congr_fun fun k => ?_
  simp only [term]
  rw [← the_double_sum_of_powers_of_dot_products_is_a_sum_of_squares weights scaled k,
    Finset.sum_div]
  exact Finset.sum_congr rfl fun i _ => by rw [Finset.sum_div]

/-- The quadratic form of a bump table is never negative, also when points
repeat. -/
theorem the_quadratic_form_of_the_bump_table_is_never_negative
    (width : ℝ)
    (points : Examples → EuclideanSpace ℝ Coords)
    (heights : Examples → ℝ) :
    let quadratic_form :=
      ∑ i, ∑ j, heights i * heights j * GET_BUMP width ‖points i - points j‖
    0 ≤ quadratic_form := by
  intro quadratic_form
  exact (the_quadratic_form_of_the_bump_table_is_a_series_of_sums_of_squares
    width points heights).nonneg fun k =>
      div_nonneg (Finset.sum_nonneg fun _ _ => sq_nonneg _) (Nat.cast_nonneg _)

/-- There is a direction in which finitely many different points all have
different heights. -/
theorem some_direction_tells_distinct_points_apart
    (points : Examples → Coords → ℝ)
    (points_are_distinct : Function.Injective points) :
    ∃ direction : Coords → ℝ,
      Function.Injective fun i => ∑ m, direction m * points i m := by
  classical
  let place : Coords ≃ Fin (Fintype.card Coords) := Fintype.equivFin Coords
  let gap_polynomial : Examples × Examples → Polynomial ℝ := fun pair =>
    ∑ m, Polynomial.C (points pair.1 m - points pair.2 m)
      * Polynomial.X ^ (place m : ℕ)
  have gap_polynomial_ne_zero :
      ∀ pair : Examples × Examples, pair.1 ≠ pair.2 → gap_polynomial pair ≠ 0 := by
    intro pair pair_is_distinct is_zero
    refine pair_is_distinct (points_are_distinct (funext fun m => ?_))
    have coefficient := congrArg (fun p => Polynomial.coeff p (place m : ℕ)) is_zero
    simp only [gap_polynomial, Polynomial.finsetSum_coeff, Polynomial.coeff_C_mul_X_pow,
      Polynomial.coeff_zero] at coefficient
    rw [Finset.sum_eq_single m] at coefficient
    · simp only [ite_true] at coefficient
      linarith
    · intro other _ other_ne
      rw [if_neg]
      exact fun same => other_ne (place.injective (Fin.val_injective same.symm))
    · exact fun absent => absurd (Finset.mem_univ m) absent
  let all_gaps : Polynomial ℝ :=
    ∏ pair ∈ Finset.univ.filter (fun pair : Examples × Examples => pair.1 ≠ pair.2),
      gap_polynomial pair
  have all_gaps_ne_zero : all_gaps ≠ 0 :=
    Finset.prod_ne_zero_iff.mpr fun pair pair_mem =>
      gap_polynomial_ne_zero pair (Finset.mem_filter.mp pair_mem).2
  have some_value : ∃ t : ℝ, all_gaps.eval t ≠ 0 := by
    by_contra none
    push Not at none
    exact all_gaps_ne_zero (Polynomial.funext fun t => by simp [none t])
  obtain ⟨t, value_ne_zero⟩ := some_value
  refine ⟨fun m => t ^ (place m : ℕ), fun i j same_height => ?_⟩
  by_contra different
  refine value_ne_zero ?_
  rw [Polynomial.eval_prod]
  refine Finset.prod_eq_zero (i := (i, j))
    (Finset.mem_filter.mpr ⟨Finset.mem_univ _, different⟩) ?_
  simp only [gap_polynomial, Polynomial.eval_finsetSum, Polynomial.eval_mul,
    Polynomial.eval_C, Polynomial.eval_pow, Polynomial.eval_X, sub_mul,
    Finset.sum_sub_distrib]
  rw [sub_eq_zero]
  simpa [mul_comm] using same_height

/-- **The bump table of distinct points is positive definite**, at every width
and in any number of coordinates. -/
theorem the_bump_table_of_distinct_points_is_positive_definite
    {width : ℝ}
    (width_ne_zero : width ≠ 0)
    (points : Examples → EuclideanSpace ℝ Coords)
    (points_are_distinct : Function.Injective points)
    (heights : Examples → ℝ)
    (heights_are_not_all_zero : heights ≠ 0) :
    let quadratic_form :=
      ∑ i, ∑ j, heights i * heights j * GET_BUMP width ‖points i - points j‖
    0 < quadratic_form := by
  classical
  intro quadratic_form
  refine lt_of_le_of_ne
    (the_quadratic_form_of_the_bump_table_is_never_negative width points heights)
    fun form_is_zero => heights_are_not_all_zero ?_
  let scaled : Examples → Coords → ℝ := fun i m => points i m / width
  let weights : Examples → ℝ :=
    fun i => heights i * exp (-(∑ m, scaled i m ^ 2) / 2)
  -- Every term of the series is zero.
  have series :=
    the_quadratic_form_of_the_bump_table_is_a_series_of_sums_of_squares
      width points heights
  simp only at series
  rw [show (∑ i, ∑ j, heights i * heights j * GET_BUMP width ‖points i - points j‖)
    = (0 : ℝ) from form_is_zero.symm] at series
  have terms_zero :=
    (hasSum_zero_iff_of_nonneg fun k =>
      div_nonneg (Finset.sum_nonneg fun (_ : Fin k → Coords) _ => sq_nonneg _)
        (Nat.cast_nonneg _)).mp series
  have each_square_zero : ∀ (k : ℕ) (choice : Fin k → Coords),
      ∑ i, weights i * ∏ t, scaled i (choice t) = 0 := by
    intro k choice
    have term_zero := congrFun terms_zero k
    have sum_zero := (div_eq_zero_iff.mp term_zero).resolve_right
      (Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero k))
    exact (pow_eq_zero_iff two_ne_zero).mp
      ((Finset.sum_eq_zero_iff_of_nonneg fun _ _ => sq_nonneg _).mp sum_zero
        choice (Finset.mem_univ _))
  -- So every power of the heights along every direction cancels.
  have scaled_distinct : Function.Injective scaled := by
    intro i j same
    refine points_are_distinct (PiLp.ext fun m => ?_)
    have coordinate : points i m / width = points j m / width := congrFun same m
    exact (div_left_inj' width_ne_zero).mp coordinate
  obtain ⟨direction, heights_along_differ⟩ :=
    some_direction_tells_distinct_points_apart scaled scaled_distinct
  have powers_cancel : ∀ k : ℕ,
      ∑ i, weights i * (∑ m, direction m * scaled i m) ^ k = 0 := by
    intro k
    calc ∑ i, weights i * (∑ m, direction m * scaled i m) ^ k
        = ∑ i, ∑ choice : Fin k → Coords,
            (∏ t, direction (choice t)) * (weights i * ∏ t, scaled i (choice t)) := by
          refine Finset.sum_congr rfl fun i _ => ?_
          rw [Fintype.sum_pow, Finset.mul_sum]
          refine Finset.sum_congr rfl fun choice _ => ?_
          rw [Finset.prod_mul_distrib]
          ring
      _ = ∑ choice : Fin k → Coords,
            (∏ t, direction (choice t))
              * ∑ i, weights i * ∏ t, scaled i (choice t) := by
          rw [Finset.sum_comm]
          exact Finset.sum_congr rfl fun choice _ => by rw [Finset.mul_sum]
      _ = 0 := by simp [each_square_zero k]
  -- A Vandermonde table of different numbers: only the zero solution.
  let number : Examples ≃ Fin (Fintype.card Examples) := Fintype.equivFin Examples
  have weights_zero : (fun n => weights (number.symm n)) = 0 := by
    refine Matrix.eq_zero_of_forall_pow_sum_mul_pow_eq_zero
      (f := fun n => ∑ m, direction m * scaled (number.symm n) m)
      (heights_along_differ.comp number.symm.injective) fun k => ?_
    rw [← powers_cancel (k : ℕ)]
    exact Equiv.sum_comp number.symm
      (fun i => weights i * (∑ m, direction m * scaled i m) ^ (k : ℕ))
  funext i
  have weight_zero := congrFun weights_zero (number i)
  simp only [Equiv.symm_apply_apply, Pi.zero_apply] at weight_zero
  exact (mul_eq_zero.mp weight_zero).resolve_right (exp_pos _).ne'

/-- The same as a statement about the matrix, in Mathlib's words. -/
theorem the_bump_table_of_distinct_points_is_a_positive_definite_matrix
    {width : ℝ}
    (width_ne_zero : width ≠ 0)
    (points : Examples → EuclideanSpace ℝ Coords)
    (points_are_distinct : Function.Injective points) :
    let table := GET_BUMP_TABLE width points
    table.PosDef := by
  intro table
  refine Matrix.PosDef.of_dotProduct_mulVec_pos ?_ fun heights heights_ne_zero => ?_
  · refine Matrix.IsHermitian.ext fun i j => ?_
    simp [table, GET_BUMP_TABLE, norm_sub_rev]
  · have positive :=
      the_bump_table_of_distinct_points_is_positive_definite width_ne_zero points
        points_are_distinct heights heights_ne_zero
    have same : star heights ⬝ᵥ (table *ᵥ heights)
        = ∑ i, ∑ j, heights i * heights j * GET_BUMP width ‖points i - points j‖ := by
      simp only [dotProduct, Matrix.mulVec, table, GET_BUMP_TABLE, Matrix.of_apply,
        star_trivial, Finset.mul_sum]
      exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
    rw [same]
    exact positive

/-- **An exact fit exists at every width.** For real inputs that are all
different, some heights fit any labels exactly, however wide the bumps. -/
theorem the_bump_table_of_distinct_inputs_can_be_inverted_at_every_width
    {width : ℝ}
    (width_ne_zero : width ≠ 0)
    (inputs : Examples → ℝ)
    (inputs_are_distinct : Function.Injective inputs)
    (labels : Examples → ℝ) :
    ∃ heights : Examples → ℝ,
      ∀ i,
        let network_value := EVALUATE_BUMP_NETWORK width inputs heights (inputs i)
        network_value = labels i := by
  classical
  let points : Examples → EuclideanSpace ℝ (Fin 1) :=
    fun i => WithLp.toLp 2 fun _ => inputs i
  have points_distinct : Function.Injective points := fun i j same =>
    inputs_are_distinct (by simpa [points] using congrArg (fun p => p 0) same)
  have table_is_positive :=
    the_bump_table_of_distinct_points_is_a_positive_definite_matrix width_ne_zero
      points points_distinct
  have distance : ∀ i j, ‖points i - points j‖ = |inputs i - inputs j| := by
    intro i j
    rw [EuclideanSpace.norm_eq]
    simp [points, Real.sqrt_sq_eq_abs]
  have bump_of_size : ∀ offset : ℝ, GET_BUMP width |offset| = GET_BUMP width offset := by
    intro offset
    simp [GET_BUMP, div_pow, sq_abs]
  set table := GET_BUMP_TABLE width points with table_def
  have det_ne_zero : table.det ≠ 0 := table_is_positive.det_pos.ne'
  refine ⟨table⁻¹ *ᵥ labels, fun i => ?_⟩
  intro network_value
  have solves : table *ᵥ (table⁻¹ *ᵥ labels) = labels := by
    rw [Matrix.mulVec_mulVec,
      Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr det_ne_zero), Matrix.one_mulVec]
  have row := congrFun solves i
  rw [← row]
  simp only [network_value, EVALUATE_BUMP_NETWORK, Matrix.mulVec, dotProduct]
  refine Finset.sum_congr rfl fun j _ => ?_
  have entry : table i j = GET_BUMP width (inputs i - inputs j) := by
    rw [table_def]
    simp only [GET_BUMP_TABLE, Matrix.of_apply, distance, bump_of_size]
  rw [entry, mul_comm]

/-- **Ridge heights are at most the labels over the ridge.** If the heights
solve `(table + ridge) h = y`, then the length of the list of heights is at
most the length of the list of labels over the ridge. -/
theorem ridge_heights_are_at_most_the_length_of_the_labels_over_the_ridge
    {width ridge : ℝ}
    (ridge_pos : 0 < ridge)
    (points : Examples → EuclideanSpace ℝ Coords)
    (heights labels : Examples → ℝ)
    (heights_solve_the_ridge_equations :
      ∀ i, ∑ j, GET_BUMP width ‖points i - points j‖ * heights j + ridge * heights i
        = labels i) :
    let length_of_heights := √(∑ i, heights i ^ 2)
    let length_of_labels := √(∑ i, labels i ^ 2)
    length_of_heights ≤ length_of_labels / ridge := by
  intro length_of_heights length_of_labels
  have heights_times_labels :
      ∑ i, heights i * labels i
        = (∑ i, ∑ j, heights i * heights j * GET_BUMP width ‖points i - points j‖)
          + ridge * ∑ i, heights i ^ 2 := by
    rw [Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← heights_solve_the_ridge_equations i, mul_add, Finset.mul_sum]
    congr 1
    · exact Finset.sum_congr rfl fun j _ => by ring
    · ring
  have table_part :=
    the_quadratic_form_of_the_bump_table_is_never_negative width points heights
  have cauchy_schwarz :
      ∑ i, heights i * labels i ≤ length_of_heights * length_of_labels :=
    Real.sum_mul_le_sqrt_mul_sqrt Finset.univ heights labels
  have square : length_of_heights ^ 2 = ∑ i, heights i ^ 2 :=
    Real.sq_sqrt (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  have main : ridge * length_of_heights ^ 2 ≤ length_of_heights * length_of_labels := by
    rw [square]
    simp only at table_part
    linarith
  have heights_nonneg : 0 ≤ length_of_heights := Real.sqrt_nonneg _
  have labels_nonneg : 0 ≤ length_of_labels := Real.sqrt_nonneg _
  rw [le_div_iff₀ ridge_pos]
  rcases eq_or_lt_of_le heights_nonneg with zero | positive
  · rw [← zero, zero_mul]
    exact labels_nonneg
  · nlinarith

/-- **A ridge fit has exactly one solution.** -/
theorem a_ridge_fit_of_a_bump_table_has_exactly_one_solution
    [DecidableEq Examples]
    {width ridge : ℝ}
    (ridge_pos : 0 < ridge)
    (points : Examples → EuclideanSpace ℝ Coords)
    (labels : Examples → ℝ) :
    let ridge_table := GET_BUMP_TABLE width points + ridge • (1 : Matrix Examples Examples ℝ)
    ∃! heights : Examples → ℝ, ridge_table *ᵥ heights = labels := by
  intro ridge_table
  have only_zero : ∀ heights, ridge_table *ᵥ heights = 0 → heights = 0 := by
    intro heights solves
    have rows : ∀ i,
        ∑ j, GET_BUMP width ‖points i - points j‖ * heights j + ridge * heights i
          = (0 : Examples → ℝ) i := by
      intro i
      have row := congrFun solves i
      simp only [ridge_table, Matrix.add_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec] at row
      simpa [GET_BUMP_TABLE, Matrix.mulVec, dotProduct] using row
    have bound :=
      ridge_heights_are_at_most_the_length_of_the_labels_over_the_ridge
        ridge_pos points heights 0 rows
    simp only [Pi.zero_apply, ne_eq, OfNat.ofNat_ne_zero, not_false_eq_true, zero_pow,
      Finset.sum_const_zero, Real.sqrt_zero, zero_div] at bound
    have length_zero : √(∑ i, heights i ^ 2) = 0 :=
      le_antisymm bound (Real.sqrt_nonneg _)
    have sum_zero : ∑ i, heights i ^ 2 = 0 :=
      (Real.sqrt_eq_zero (Finset.sum_nonneg fun _ _ => sq_nonneg _)).mp length_zero
    funext i
    exact (pow_eq_zero_iff two_ne_zero).mp
      ((Finset.sum_eq_zero_iff_of_nonneg fun _ _ => sq_nonneg _).mp sum_zero i
        (Finset.mem_univ _))
  have det_ne_zero : ridge_table.det ≠ 0 := fun det_zero => by
    obtain ⟨heights, heights_ne_zero, solves⟩ := Matrix.exists_mulVec_eq_zero_iff.mpr det_zero
    exact heights_ne_zero (only_zero heights solves)
  have solves : ridge_table *ᵥ (ridge_table⁻¹ *ᵥ labels) = labels := by
    rw [Matrix.mulVec_mulVec,
      Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr det_ne_zero), Matrix.one_mulVec]
  refine ⟨ridge_table⁻¹ *ᵥ labels, solves, fun other other_solves => ?_⟩
  have difference : ridge_table *ᵥ (other - ridge_table⁻¹ *ᵥ labels) = 0 := by
    rw [Matrix.mulVec_sub, other_solves, solves, sub_self]
  exact sub_eq_zero.mp (only_zero _ difference)

/-- **The diagonal of the inverse of a ridge table is above zero**, so the
leave-one-out formula may divide by it. -/
theorem the_diagonal_of_the_inverse_of_a_ridge_table_is_above_zero
    [DecidableEq Examples]
    {width ridge : ℝ}
    (ridge_pos : 0 < ridge)
    (points : Examples → EuclideanSpace ℝ Coords)
    (left_out : Examples) :
    let ridge_table := GET_BUMP_TABLE width points + ridge • (1 : Matrix Examples Examples ℝ)
    let entry_of_the_inverse := ridge_table⁻¹ left_out left_out
    0 < entry_of_the_inverse := by
  intro ridge_table entry_of_the_inverse
  obtain ⟨column, solves, _⟩ :=
    a_ridge_fit_of_a_bump_table_has_exactly_one_solution (width := width) ridge_pos points
      (Pi.single left_out 1)
  have det_ne_zero : ridge_table.det ≠ 0 := fun det_zero => by
    obtain ⟨other, other_ne_zero, other_solves⟩ :=
      Matrix.exists_mulVec_eq_zero_iff.mpr det_zero
    have unique :=
      a_ridge_fit_of_a_bump_table_has_exactly_one_solution (width := width) ridge_pos points
        (0 : Examples → ℝ)
    exact other_ne_zero (unique.unique other_solves (Matrix.mulVec_zero _))
  have column_is_of_inverse : column = ridge_table⁻¹ *ᵥ Pi.single left_out 1 := by
    rw [← solves, Matrix.mulVec_mulVec,
      Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr det_ne_zero), Matrix.one_mulVec]
  have entry_is_column : entry_of_the_inverse = column left_out := by
    rw [column_is_of_inverse, Matrix.mulVec_single_one]
    rfl
  have rows : ∀ i,
      ∑ j, GET_BUMP width ‖points i - points j‖ * column j + ridge * column i
        = (Pi.single left_out 1 : Examples → ℝ) i := by
    intro i
    have row := congrFun solves i
    simp only [Matrix.add_mulVec, Matrix.smul_mulVec, Matrix.one_mulVec] at row
    simpa [GET_BUMP_TABLE, Matrix.mulVec, dotProduct] using row
  have column_times_labels :
      column left_out
        = (∑ i, ∑ j, column i * column j * GET_BUMP width ‖points i - points j‖)
          + ridge * ∑ i, column i ^ 2 := by
    have left : ∑ i, column i * (Pi.single left_out 1 : Examples → ℝ) i
        = column left_out := by
      simp [Pi.single_apply]
    rw [← left, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← rows i, mul_add, Finset.mul_sum]
    congr 1
    · exact Finset.sum_congr rfl fun j _ => by ring
    · ring
  have column_ne_zero : column ≠ 0 := by
    intro zero
    have row := rows left_out
    simp [zero] at row
  obtain ⟨some_index, some_value⟩ := Function.ne_iff.mp column_ne_zero
  have squares_pos : 0 < ∑ i, column i ^ 2 :=
    Finset.sum_pos' (fun _ _ => sq_nonneg _)
      ⟨some_index, Finset.mem_univ _, by
        have : column some_index ≠ 0 := by simpa using some_value
        positivity⟩
  have table_part :=
    the_quadratic_form_of_the_bump_table_is_never_negative width points column
  simp only at table_part
  rw [entry_is_column, column_times_labels]
  have := mul_pos ridge_pos squares_pos
  linarith

/-- **Leaving one point out costs no refit.** Let `others` be heights with no
bump at the left-out point that solve the equations of every other point. Then
the miss at the left-out point is the height of that point in the full fit
over its diagonal entry of the inverse table. -/
theorem the_miss_at_a_left_out_point_is_its_height_over_its_entry_of_the_inverse
    [DecidableEq Examples]
    (table : Matrix Examples Examples ℝ)
    (table_is_invertible : table.det ≠ 0)
    (labels others : Examples → ℝ)
    (left_out : Examples)
    (no_bump_at_the_left_out_point : others left_out = 0)
    (others_fit_the_other_points :
      ∀ k, k ≠ left_out → (table *ᵥ others) k = labels k)
    (entry_ne_zero : table⁻¹ left_out left_out ≠ 0) :
    let miss := labels left_out - (table *ᵥ others) left_out
    let height := (table⁻¹ *ᵥ labels) left_out
    let entry := table⁻¹ left_out left_out
    miss = height / entry := by
  intro miss height entry
  have one_row_differs :
      table *ᵥ others = labels - miss • Pi.single left_out 1 := by
    funext k
    by_cases at_left_out : k = left_out
    · subst at_left_out
      simp [miss]
    · simp [others_fit_the_other_points k at_left_out, at_left_out]
  have others_from_the_full_fit :
      others = table⁻¹ *ᵥ labels - miss • (table⁻¹ *ᵥ Pi.single left_out 1) := by
    rw [← Matrix.mulVec_smul, ← Matrix.mulVec_sub, ← one_row_differs,
      Matrix.mulVec_mulVec,
      Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr table_is_invertible),
      Matrix.one_mulVec]
  have at_the_left_out_point := congrFun others_from_the_full_fit left_out
  rw [no_bump_at_the_left_out_point, Matrix.mulVec_single_one] at at_the_left_out_point
  have equation : 0 = height - miss * entry := by
    simpa [height, entry] using at_the_left_out_point
  rw [eq_div_iff entry_ne_zero]
  linarith

/-- Such heights exist: take the right multiple of one column of the inverse
away from the full fit. -/
theorem heights_without_the_left_out_bump_exist
    [DecidableEq Examples]
    (table : Matrix Examples Examples ℝ)
    (table_is_invertible : table.det ≠ 0)
    (labels : Examples → ℝ)
    (left_out : Examples)
    (entry_ne_zero : table⁻¹ left_out left_out ≠ 0) :
    ∃ others : Examples → ℝ,
      others left_out = 0 ∧ ∀ k, k ≠ left_out → (table *ᵥ others) k = labels k := by
  let amount := (table⁻¹ *ᵥ labels) left_out / table⁻¹ left_out left_out
  refine ⟨table⁻¹ *ᵥ labels - amount • (table⁻¹ *ᵥ Pi.single left_out 1), ?_, ?_⟩
  · rw [Pi.sub_apply, Pi.smul_apply, Matrix.mulVec_single_one]
    simp only [smul_eq_mul, Matrix.col_apply, amount]
    rw [div_mul_cancel₀ _ entry_ne_zero, sub_self]
  · intro k k_ne
    have inverts : ∀ values : Examples → ℝ, table *ᵥ (table⁻¹ *ᵥ values) = values := by
      intro values
      rw [Matrix.mulVec_mulVec,
        Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr table_is_invertible),
        Matrix.one_mulVec]
    rw [Matrix.mulVec_sub, Matrix.mulVec_smul, inverts, inverts]
    simp [k_ne]

end Table

/-- **The unit bump's steepest slope is exactly `exp(-1/2)`**: it is a slope
limit, and nothing smaller is. -/
theorem the_unit_bump_slope_limit_is_exactly_the_exponential_of_minus_one_half :
    let unit_bump := GET_BUMP 1
    let steepest := exp (-(1 / 2))
    LipschitzWith steepest.toNNReal unit_bump
      ∧ ∀ slope_limit : ℝ≥0, LipschitzWith slope_limit unit_bump → steepest ≤ slope_limit := by
  intro unit_bump steepest
  have unit_bump_formula :
      unit_bump = fun offset : ℝ => exp (-offset ^ 2 / 2) := by
    funext offset
    simp [unit_bump, GET_BUMP]
  have bump_derivative :
      ∀ offset : ℝ,
        HasDerivAt (fun offset : ℝ => exp (-offset ^ 2 / 2))
          (exp (-offset ^ 2 / 2) * (-offset)) offset := by
    intro offset
    have chain_rule := ((hasDerivAt_pow 2 offset).neg.div_const 2).exp
    have same : exp (-offset ^ 2 / 2) * (-(((2 : ℕ) : ℝ) * offset ^ (2 - 1)) / 2)
        = exp (-offset ^ 2 / 2) * (-offset) := by
      norm_num
      ring
    rw [← same]
    exact chain_rule
  rw [unit_bump_formula]
  constructor
  · refine lipschitzWith_of_nnnorm_deriv_le
      (fun offset => (bump_derivative offset).differentiableAt) fun offset => ?_
    rw [(bump_derivative offset).deriv, ← NNReal.coe_le_coe, coe_nnnorm,
      Real.coe_toNNReal _ (exp_pos _).le, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs,
      abs_of_pos (exp_pos _), abs_neg]
    have offset_le : |offset| ≤ exp ((offset ^ 2 - 1) / 2) := by
      have line_below := add_one_le_exp ((offset ^ 2 - 1) / 2)
      nlinarith [sq_abs offset, sq_nonneg (|offset| - 1)]
    calc exp (-offset ^ 2 / 2) * |offset|
        ≤ exp (-offset ^ 2 / 2) * exp ((offset ^ 2 - 1) / 2) :=
          mul_le_mul_of_nonneg_left offset_le (exp_pos _).le
      _ = steepest := by
          rw [← exp_add]
          congr 1
          ring
  · intro slope_limit limit_holds
    have at_one := norm_deriv_le_of_lipschitz (x₀ := (1 : ℝ)) limit_holds
    rw [(bump_derivative 1).deriv] at at_one
    have value : ‖exp (-(1 : ℝ) ^ 2 / 2) * (-1)‖ = steepest := by
      rw [mul_neg_one, norm_neg, Real.norm_eq_abs, abs_of_pos (exp_pos _)]
      show exp (-(1 : ℝ) ^ 2 / 2) = exp (-(1 / 2))
      congr 1
      ring
    rwa [value] at at_one

/-- **Far from every centre, in any normed space**, a sum of bumps of the
distance to the centres is at most the summed sizes of the heights times the
bump value at the gap. -/
theorem a_sum_of_bumps_far_from_every_centre_is_small_in_any_normed_space
    {Centres Space : Type*} [Fintype Centres] [NormedAddCommGroup Space]
    {width gap : ℝ}
    (gap_nonneg : 0 ≤ gap)
    (heights : Centres → ℝ)
    (centres : Centres → Space)
    (input : Space)
    (input_is_far : ∀ i, gap ≤ ‖input - centres i‖) :
    let model_value := ∑ i, heights i * GET_BUMP width ‖input - centres i‖
    let bump_at_the_gap := exp (-(gap / width) ^ 2 / 2)
    |model_value| ≤ (∑ i, |heights i|) * bump_at_the_gap := by
  intro model_value bump_at_the_gap
  calc |model_value|
      ≤ ∑ i, |heights i * GET_BUMP width ‖input - centres i‖| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ i, |heights i| * bump_at_the_gap := by
        refine Finset.sum_le_sum fun i _ => ?_
        have bump_pos : 0 < GET_BUMP width ‖input - centres i‖ :=
          bump_is_greater_than_zero _ _
        rw [abs_mul, abs_of_pos bump_pos]
        refine mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
        exact bump_away_from_its_centre_is_small gap_nonneg
          (by rw [abs_of_nonneg (norm_nonneg _)]; exact input_is_far i)
    _ = (∑ i, |heights i|) * bump_at_the_gap := by rw [Finset.sum_mul]

end SquigglyLine
