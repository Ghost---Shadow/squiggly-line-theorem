/-
The simplex: it exists, it is the only arrangement at the limit, and it needs
`K - 1` directions. For the page "Neural collapse".

In plain English. `K` arrows of length one, one for each class.

* **Only the simplex reaches the limit.** Suppose every pair overlaps by at
  most `-1/(K-1)`. The squared length of the sum is the sum of all overlaps,
  `K` from the arrows with themselves and at most `-K` from the pairs, so it
  is zero: the arrows add to zero. Then one arrow's overlaps with all the
  others add to exactly `-1`, and `K - 1` numbers that are each at most
  `-1/(K-1)` and add to `-1` are all equal to it.
* **It exists in `K - 1` directions.** Take the `K` unit arrows along the axes
  of `K` directions, measure them from their centre and scale them to length
  one. Their entries add to zero, so they live in the `K - 1` directions at
  right angles to `(1, …, 1)`.
* **It does not exist in fewer.** Leave one arrow out: the other `K - 1` are
  independent. If `Σ cⱼ aⱼ = 0`, overlapping with `aᵢ` gives `cᵢ K/(K-1) =
  (Σ cⱼ)/(K-1)`, so all `cᵢ` equal `(Σ c)/K`; adding the `K - 1` of them
  gives `Σ c = (K-1)/K × Σ c`, so `Σ c = 0`.
* **Some pair is close.** Some pair overlaps by at least `-1/(K-1)`, so its
  squared distance `2 - 2 × overlap` is at most `2K/(K-1)`.
* **Three arrows that add to zero** overlap by `-1/2` each: the third is minus
  the sum of the other two, and its length is one.

Theorems:
* `arrows_at_the_limit_add_to_zero_and_every_pair_is_at_the_limit`
* `a_simplex_exists_in_one_fewer_directions_than_classes`
* `a_simplex_needs_at_least_one_fewer_directions_than_classes`
* `some_pair_of_unit_arrows_is_close`
* `three_unit_arrows_that_add_to_zero_all_overlap_by_minus_one_half`
-/
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Orthogonal
import «connection-to-the-shape-of-a-network».«the-landscape».NeuralCollapse

namespace SquigglyLine

open Finset

variable {Space Classes : Type*}
  [NormedAddCommGroup Space] [InnerProductSpace ℝ Space] [Fintype Classes]
  [DecidableEq Classes]

/-- **Only the simplex reaches the limit.** At least two classes, arrows of
length one, every pair overlapping by at most `-1/(K-1)`: the arrows add to
zero and every pair overlaps by exactly `-1/(K-1)`. -/
theorem arrows_at_the_limit_add_to_zero_and_every_pair_is_at_the_limit
    {arrows : ClassArrows Classes Space}
    (at_least_two_classes : 2 ≤ Fintype.card Classes)
    (arrows_have_length_one : ∀ this_class, ‖arrows this_class‖ = 1)
    (overlaps_at_most_limit :
      ∀ this_class other_class, this_class ≠ other_class →
        inner ℝ (arrows this_class) (arrows other_class)
          ≤ -1 / ((Fintype.card Classes : ℝ) - 1)) :
    let limit : ℝ := -1 / ((Fintype.card Classes : ℝ) - 1)
    ∑ i, arrows i = 0
      ∧ ∀ this_class other_class, this_class ≠ other_class →
          inner ℝ (arrows this_class) (arrows other_class) = limit := by
  intro limit
  have two_or_more : (2 : ℝ) ≤ Fintype.card Classes := by
    exact_mod_cast at_least_two_classes
  have others_pos : (0 : ℝ) < (Fintype.card Classes : ℝ) - 1 := by linarith
  have others_times_limit : ((Fintype.card Classes : ℝ) - 1) * limit = -1 := by
    show ((Fintype.card Classes : ℝ) - 1) * (-1 / ((Fintype.card Classes : ℝ) - 1)) = -1
    field_simp
  have sum_is_short :
      ‖∑ i, arrows i‖ ^ 2 ≤ Fintype.card Classes
        * (1 + (Fintype.card Classes - 1) * limit) :=
    sum_of_arrows_is_short_when_overlaps_are_small arrows_have_length_one
      overlaps_at_most_limit
  rw [others_times_limit] at sum_is_short
  have sum_is_zero : ∑ i, arrows i = 0 := by
    have square_zero : ‖∑ i, arrows i‖ ^ 2 = 0 :=
      le_antisymm (by linarith) (sq_nonneg _)
    exact norm_eq_zero.mp ((pow_eq_zero_iff two_ne_zero).mp square_zero)
  refine ⟨sum_is_zero, fun this_class other_class different => ?_⟩
  -- One arrow's overlaps with the others add to `-1`.
  have with_all :
      ∑ j, inner ℝ (arrows this_class) (arrows j) = 0 := by
    rw [← inner_sum, sum_is_zero, inner_zero_right]
  have with_others :
      ∑ j ∈ univ.erase this_class, inner ℝ (arrows this_class) (arrows j) = -1 := by
    have split :
        ∑ j, inner ℝ (arrows this_class) (arrows j)
          = 1 + ∑ j ∈ univ.erase this_class, inner ℝ (arrows this_class) (arrows j) :=
      overlaps_of_one_arrow_with_all_arrows arrows_have_length_one this_class
    linarith
  have other_count :
      (((univ : Finset Classes).erase this_class).card : ℝ)
        = Fintype.card Classes - 1 := by
    have count : (((univ : Finset Classes).erase this_class).card : ℝ) + 1
        = Fintype.card Classes := all_classes_but_one this_class
    linarith
  have gaps_add_to_zero :
      ∑ j ∈ univ.erase this_class,
        (limit - inner ℝ (arrows this_class) (arrows j)) = 0 := by
    rw [sum_sub_distrib, with_others, sum_const, nsmul_eq_mul, other_count,
      others_times_limit, sub_self]
  have each_gap_zero :=
    (sum_eq_zero_iff_of_nonneg fun j j_is_another =>
      sub_nonneg.mpr (overlaps_at_most_limit this_class j
        (ne_of_mem_erase j_is_another).symm)).mp gaps_add_to_zero
  have this_gap := each_gap_zero other_class
    (mem_erase.mpr ⟨different.symm, mem_univ _⟩)
  linarith

/-- **A simplex exists in `K - 1` directions.** For at least two classes there
are arrows of length one in `K - 1` directions with every pair overlapping by
`-1/(K-1)`. -/
theorem a_simplex_exists_in_one_fewer_directions_than_classes
    (class_count : ℕ)
    (at_least_two_classes : 2 ≤ class_count) :
    ∃ arrows : ClassArrows (Fin class_count) (EuclideanSpace ℝ (Fin (class_count - 1))),
      (∀ this_class, ‖arrows this_class‖ = 1)
        ∧ ∀ this_class other_class, this_class ≠ other_class →
            inner ℝ (arrows this_class) (arrows other_class)
              = -1 / ((class_count : ℝ) - 1) := by
  have two_or_more : (2 : ℝ) ≤ class_count := by exact_mod_cast at_least_two_classes
  have others_pos : (0 : ℝ) < (class_count : ℝ) - 1 := by linarith
  have count_pos : (0 : ℝ) < (class_count : ℝ) := by linarith
  let all_ones : EuclideanSpace ℝ (Fin class_count) := WithLp.toLp 2 fun _ => 1
  let axis : Fin class_count → EuclideanSpace ℝ (Fin class_count) :=
    fun i => EuclideanSpace.single i 1
  let centred : Fin class_count → EuclideanSpace ℝ (Fin class_count) :=
    fun i => axis i - (class_count : ℝ)⁻¹ • all_ones
  have ones_squared : inner ℝ all_ones all_ones = (class_count : ℝ) := by
    rw [real_inner_self_eq_norm_sq, EuclideanSpace.norm_sq_eq]
    simp [all_ones]
  have axis_with_ones : ∀ i, inner ℝ (axis i) all_ones = (1 : ℝ) := by
    intro i
    simp [axis, all_ones, EuclideanSpace.inner_single_left]
  have ones_with_axis : ∀ i, inner ℝ all_ones (axis i) = (1 : ℝ) := fun i => by
    rw [real_inner_comm]; exact axis_with_ones i
  have axis_with_axis : ∀ i j, inner ℝ (axis i) (axis j) = if i = j then (1 : ℝ) else 0 := by
    intro i j
    simp [axis, EuclideanSpace.inner_single_left, PiLp.single_apply]
  have centred_overlap : ∀ i j,
      inner ℝ (centred i) (centred j)
        = (if i = j then (1 : ℝ) else 0) - (class_count : ℝ)⁻¹ := by
    intro i j
    simp only [centred, inner_sub_left, inner_sub_right, real_inner_smul_left,
      real_inner_smul_right, axis_with_axis, axis_with_ones, ones_with_axis, ones_squared]
    field_simp
    ring
  -- They lie at right angles to `(1, …, 1)`.
  have ones_ne_zero : all_ones ≠ 0 := by
    intro zero
    rw [zero, inner_zero_left] at ones_squared
    linarith
  let plane := (ℝ ∙ all_ones)ᗮ
  have plane_directions : Module.finrank ℝ plane = class_count - 1 := by
    have both := Submodule.finrank_add_finrank_orthogonal (ℝ ∙ all_ones)
    rw [finrank_span_singleton ones_ne_zero, finrank_euclideanSpace_fin] at both
    show Module.finrank ℝ (ℝ ∙ all_ones)ᗮ = class_count - 1
    omega
  have centred_in_plane : ∀ i, centred i ∈ plane := by
    intro i
    refine Submodule.mem_orthogonal_singleton_iff_inner_right.mpr ?_
    simp only [centred, inner_sub_right, real_inner_smul_right, ones_with_axis, ones_squared]
    field_simp
    ring
  let flatten : plane ≃ₗᵢ[ℝ] EuclideanSpace ℝ (Fin (class_count - 1)) :=
    (stdOrthonormalBasis ℝ plane).repr.trans
      (LinearIsometryEquiv.piLpCongrLeft 2 ℝ ℝ (finCongr plane_directions))
  let scale : ℝ := √((class_count : ℝ) / ((class_count : ℝ) - 1))
  let arrows : Fin class_count → EuclideanSpace ℝ (Fin (class_count - 1)) :=
    fun i => scale • flatten ⟨centred i, centred_in_plane i⟩
  have arrow_overlap : ∀ i j,
      inner ℝ (arrows i) (arrows j)
        = (class_count : ℝ) / ((class_count : ℝ) - 1)
          * ((if i = j then (1 : ℝ) else 0) - (class_count : ℝ)⁻¹) := by
    intro i j
    have scale_squared : scale * scale = (class_count : ℝ) / ((class_count : ℝ) - 1) :=
      Real.mul_self_sqrt (div_nonneg count_pos.le others_pos.le)
    show inner ℝ (scale • flatten ⟨centred i, centred_in_plane i⟩)
      (scale • flatten ⟨centred j, centred_in_plane j⟩) = _
    rw [real_inner_smul_left, real_inner_smul_right, ← mul_assoc, scale_squared,
      LinearIsometryEquiv.inner_map_map, Submodule.coe_inner]
    rw [centred_overlap]
  refine ⟨arrows, fun i => ?_, fun i j different => ?_⟩
  · have square : ‖arrows i‖ ^ 2 = 1 := by
      rw [← real_inner_self_eq_norm_sq, arrow_overlap, if_pos rfl]
      field_simp
    nlinarith [norm_nonneg (arrows i)]
  · rw [arrow_overlap, if_neg different]
    field_simp
    ring

/-- **A simplex needs at least `K - 1` directions.** -/
theorem a_simplex_needs_at_least_one_fewer_directions_than_classes
    [FiniteDimensional ℝ Space]
    {arrows : ClassArrows Classes Space}
    (at_least_two_classes : 2 ≤ Fintype.card Classes)
    (arrows_have_length_one : ∀ this_class, ‖arrows this_class‖ = 1)
    (overlaps_at_the_limit :
      ∀ this_class other_class, this_class ≠ other_class →
        inner ℝ (arrows this_class) (arrows other_class)
          = -1 / ((Fintype.card Classes : ℝ) - 1)) :
    let directions := Module.finrank ℝ Space
    Fintype.card Classes - 1 ≤ directions := by
  intro directions
  have two_or_more : (2 : ℝ) ≤ Fintype.card Classes := by
    exact_mod_cast at_least_two_classes
  have others_pos : (0 : ℝ) < (Fintype.card Classes : ℝ) - 1 := by linarith
  have count_pos : (0 : ℝ) < (Fintype.card Classes : ℝ) := by linarith
  obtain ⟨left_out⟩ : Nonempty Classes :=
    Fintype.card_pos_iff.mp (by omega)
  let kept := {c : Classes // c ≠ left_out}
  have kept_count : Fintype.card kept = Fintype.card Classes - 1 := by
    show Fintype.card {c : Classes // c ≠ left_out} = Fintype.card Classes - 1
    rw [Fintype.card_subtype_compl, Fintype.card_subtype_eq]
  have kept_count_real : (Fintype.card kept : ℝ) = (Fintype.card Classes : ℝ) - 1 := by
    rw [kept_count, Nat.cast_sub (by omega), Nat.cast_one]
  have independent : LinearIndependent ℝ (fun c : kept => arrows c.1) := by
    refine Fintype.linearIndependent_iff.mpr fun amounts sum_zero => ?_
    set total := ∑ c, amounts c with total_def
    have each : ∀ i : kept, amounts i = total / (Fintype.card Classes : ℝ) := by
      intro i
      have overlap_with_sum :
          ∑ j : kept, amounts j * inner ℝ (arrows i.1) (arrows j.1) = 0 := by
        have zero : inner ℝ (arrows i.1) (∑ j : kept, amounts j • arrows j.1) = 0 := by
          rw [sum_zero, inner_zero_right]
        rw [inner_sum] at zero
        simpa only [real_inner_smul_right] using zero
      have each_overlap : ∀ j : kept,
          amounts j * inner ℝ (arrows i.1) (arrows j.1)
            = -(amounts j) / ((Fintype.card Classes : ℝ) - 1)
              + (if j = i then
                  amounts j * ((Fintype.card Classes : ℝ)
                    / ((Fintype.card Classes : ℝ) - 1))
                else 0) := by
        intro j
        by_cases same : j = i
        · subst same
          rw [ite_eq_left rfl, real_inner_self_eq_norm_sq, arrows_have_length_one]
          field_simp
          ring
        · rw [ite_eq_right same, add_zero,
            overlaps_at_the_limit i.1 j.1 fun values => same (Subtype.ext values.symm)]
          ring
      simp_rw [each_overlap] at overlap_with_sum
      rw [sum_add_distrib, ← sum_div, sum_neg_distrib, sum_ite_eq' univ i,
        if_pos (mem_univ _), ← total_def] at overlap_with_sum
      field_simp at overlap_with_sum
      rw [eq_div_iff count_pos.ne']
      linarith
    have total_zero : total = 0 := by
      have added : total = (Fintype.card kept : ℝ)
          * (total / (Fintype.card Classes : ℝ)) := by
        conv_lhs => rw [total_def]
        rw [sum_congr rfl fun i _ => each i, sum_const, card_univ, nsmul_eq_mul]
      rw [kept_count_real] at added
      field_simp at added
      linarith
    intro i
    rw [each i, total_zero, zero_div]
  have bound := independent.fintype_card_le_finrank
  rw [kept_count] at bound
  exact bound

/-- **Some pair of unit arrows is close**: among at least two, some pair is at
squared distance at most `2K/(K-1)`. -/
theorem some_pair_of_unit_arrows_is_close
    {arrows : ClassArrows Classes Space}
    (at_least_two_classes : 2 ≤ Fintype.card Classes)
    (arrows_have_length_one : ∀ this_class, ‖arrows this_class‖ = 1) :
    let class_count : ℝ := Fintype.card Classes
    let margin := √(2 * class_count / (class_count - 1))
    ∃ this_class other_class, this_class ≠ other_class
      ∧ ‖arrows this_class - arrows other_class‖ ≤ margin := by
  intro class_count margin
  have two_or_more : (2 : ℝ) ≤ class_count := by
    simp only [class_count]
    exact_mod_cast at_least_two_classes
  have others_pos : (0 : ℝ) < class_count - 1 := by linarith
  have some_overlap_is_large :
      ∃ this_class other_class, this_class ≠ other_class
        ∧ -1 / (class_count - 1)
          ≤ inner ℝ (arrows this_class) (arrows other_class) := by
    by_contra none
    push Not at none
    have at_most : ∀ this_class other_class, this_class ≠ other_class →
        inner ℝ (arrows this_class) (arrows other_class) ≤ -1 / (class_count - 1) :=
      fun a b different => (none a b different).le
    obtain ⟨a, b, different⟩ := Fintype.exists_pair_of_one_lt_card
      (show 1 < Fintype.card Classes by omega)
    have equal :=
      (arrows_at_the_limit_add_to_zero_and_every_pair_is_at_the_limit
        at_least_two_classes arrows_have_length_one at_most).2 a b different
    exact (none a b different).ne equal
  obtain ⟨a, b, different, large⟩ := some_overlap_is_large
  refine ⟨a, b, different, Real.le_sqrt_of_sq_le ?_⟩
  rw [norm_sub_sq_real, arrows_have_length_one, arrows_have_length_one]
  have value : 2 * class_count / (class_count - 1)
      = 2 - 2 * (-1 / (class_count - 1)) := by
    field_simp
    ring
  rw [value]
  linarith

/-- **Three unit arrows that add to zero** overlap by `-1/2`, every pair. -/
theorem three_unit_arrows_that_add_to_zero_all_overlap_by_minus_one_half
    {first second third : Space}
    (first_has_length_one : ‖first‖ = 1)
    (second_has_length_one : ‖second‖ = 1)
    (third_has_length_one : ‖third‖ = 1)
    (they_add_to_zero : first + second + third = 0) :
    inner ℝ first second = -(1 / 2 : ℝ)
      ∧ inner ℝ second third = -(1 / 2 : ℝ)
      ∧ inner ℝ third first = -(1 / 2 : ℝ) := by
  have pair : ∀ a b c : Space, ‖a‖ = 1 → ‖b‖ = 1 → ‖c‖ = 1 → a + b + c = 0 →
      inner ℝ a b = -(1 / 2 : ℝ) := by
    intro a b c a_one b_one c_one zero
    have third_is : c = -(a + b) := eq_neg_of_add_eq_zero_right zero
    have square : ‖a + b‖ ^ 2 = 1 := by
      rw [← norm_neg, ← third_is, c_one, one_pow]
    rw [norm_add_sq_real, a_one, b_one] at square
    linarith
  refine ⟨pair _ _ _ first_has_length_one second_has_length_one third_has_length_one
      they_add_to_zero,
    pair _ _ _ second_has_length_one third_has_length_one first_has_length_one
      (by rw [← they_add_to_zero]; abel),
    pair _ _ _ third_has_length_one first_has_length_one second_has_length_one
      (by rw [← they_add_to_zero]; abel)⟩

end SquigglyLine
