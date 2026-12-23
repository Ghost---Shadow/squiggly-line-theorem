/-
Cover's count, independent features, the sharp count of turns, the output of a
cold softmax memory, and the distance of a narrow table from the identity. For
the page "Storage capacity".

In plain English.

* **Cover's count.** Add the points one at a time. A labelling of the old
  points that a boundary through the origin makes can be continued by one sign
  of the new point, or by both. It can be continued by both exactly when some
  such boundary makes it and passes through the new point: mix a weight vector
  that says plus there with one that says minus, or nudge one that says zero.
  Boundaries through the new point are boundaries in one dimension less. So
  `C(n + 1, d) = C(n, d) + C(n, d - 1)`, Pascal's rule, and
  `C(n, d) = 2 (C(n-1, 0) + ... + C(n-1, d-1))`.
* **Independent features.** A table with independent rows has as many
  independent columns as rows, so it reaches every list of labels.
* **Turns.** A rise then a fall needs a unit with a negative output weight to
  kink in between, or the network is convex there. A fall then a rise needs a
  positive one. `t` turns need `t` of the first kind and `t - 1` of the
  second, so `2 t ≤ units + 1`. For `t ≥ 2` a triangle wave uses exactly
  `2 t - 1` units.
* **A cold memory.** The output differs from the leading key by the other
  shares times the offsets of their keys.
* **The identity.** Vectors that a table sends to zero are moved by their full
  length by `identity - table`. A table of rank `d` sends `n - d`
  orthonormal vectors to zero, and by Bessel's inequality the squared entries
  of `identity - table` add to at least that.

Theorems:
* `covers_count_of_the_labellings_a_boundary_through_the_origin_can_make`
* `independent_feature_rows_fit_any_labels`
* `twice_the_turns_is_at_most_the_units_plus_one`
* `a_triangle_wave_with_one_unit_fewer_than_twice_the_turns`
* `softmax_recall_is_close_to_the_leading_key`
* `a_table_of_low_rank_is_far_from_the_identity`
-/
import Mathlib.Analysis.Convex.Function
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import «connection-to-the-wind-tunnel».folds.DepthSeparation
import «fundamentals-attention».«attention-one-step-of-training».HardChoices

namespace SquigglyLine

open Real Filter Topology Module

/-! ### Cover's count -/

/-- The labellings of the points that some flat boundary through the origin
makes, with no point on the boundary. -/
def GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN
    {Space : Type*} [AddCommGroup Space] [Module ℝ Space]
    {point_count : ℕ}
    (points : Fin point_count → Space) : Set (Fin point_count → Bool) :=
  {labelling | ∃ score : Space →ₗ[ℝ] ℝ, ∀ i,
    if labelling i then 0 < score (points i) else score (points i) < 0}

/-- General position: any choice of at most as many points as there are
dimensions is linearly independent. -/
def ARE_IN_GENERAL_POSITION
    {Space : Type*} [AddCommGroup Space] [Module ℝ Space]
    {point_count : ℕ}
    (points : Fin point_count → Space) : Prop :=
  ∀ chosen : Finset (Fin point_count), chosen.card ≤ finrank ℝ Space →
    LinearIndepOn ℝ points (chosen : Set (Fin point_count))

/-- A labelling that is made strictly is still made after a small nudge of the
weights in any direction. -/
theorem a_made_labelling_survives_a_small_nudge
    {Space : Type*} [AddCommGroup Space] [Module ℝ Space]
    {point_count : ℕ}
    (points : Fin point_count → Space)
    (labelling : Fin point_count → Bool)
    (score nudge : Space →ₗ[ℝ] ℝ)
    (made : ∀ i,
      if labelling i then 0 < score (points i) else score (points i) < 0) :
    ∀ᶠ size in 𝓝 (0 : ℝ), ∀ i,
      if labelling i then 0 < (score + size • nudge) (points i)
      else (score + size • nudge) (points i) < 0 := by
  refine eventually_all.mpr fun i => ?_
  have moves : Tendsto (fun size : ℝ => (score + size • nudge) (points i)) (𝓝 0)
      (𝓝 (score (points i))) := by
    have : Continuous fun size : ℝ => score (points i) + size * nudge (points i) := by
      fun_prop
    have := this.tendsto 0
    rw [zero_mul, add_zero] at this
    simpa using this
  have here := made i
  split
  · rename_i yes
    rw [if_pos yes] at here
    exact moves.eventually_const_lt here
  · rename_i no
    rw [if_neg no] at here
    exact moves.eventually_lt_const here

/-- Pascal's rule, summed: the recursion of Cover's count. -/
theorem summed_pascal_rule
    (point_count dimension : ℕ) :
    ∑ k ∈ Finset.range (dimension + 1), (point_count + 1).choose k
      = ∑ k ∈ Finset.range (dimension + 1), point_count.choose k
        + ∑ k ∈ Finset.range dimension, point_count.choose k := by
  rw [Finset.sum_range_succ' (fun k => (point_count + 1).choose k),
    Finset.sum_range_succ' (fun k => point_count.choose k)]
  simp only [Nat.choose_succ_succ', Finset.sum_add_distrib, Nat.choose_zero_right]
  ring

/-- **Cover's count.** `n ≥ 1` points in general position in `d` dimensions
have `2 (C(n-1, 0) + ... + C(n-1, d-1))` labellings made by a flat boundary
through the origin. -/
theorem covers_count_of_the_labellings_a_boundary_through_the_origin_can_make
    (more_points : ℕ)
    {Space : Type*} [AddCommGroup Space] [Module ℝ Space]
    [FiniteDimensional ℝ Space]
    (points : Fin (more_points + 1) → Space)
    (general : ARE_IN_GENERAL_POSITION points) :
    (GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points).ncard
      = 2 * ∑ k ∈ Finset.range (finrank ℝ Space), more_points.choose k := by
  induction more_points generalizing Space with
  | zero =>
    rcases Nat.eq_zero_or_pos (finrank ℝ Space) with flat | roomy
    · have : Subsingleton Space := finrank_zero_iff.mp flat
      have none : GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points = ∅ := by
        refine Set.eq_empty_of_forall_notMem fun labelling ⟨score, made⟩ => ?_
        have := made 0
        rw [Subsingleton.elim (points 0) 0, map_zero] at this
        simp at this
      simp [none, flat]
    · have nonzero : points 0 ≠ 0 := by
        have := general {0} (by rw [Finset.card_singleton]; omega)
        rw [Finset.coe_singleton] at this
        exact this.ne_zero rfl
      obtain ⟨score, hits⟩ := Module.Projective.exists_dual_ne_zero ℝ nonzero
      have all : GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points = Set.univ := by
        refine Set.eq_univ_of_forall fun labelling => ?_
        refine ⟨(if labelling 0 then (score (points 0))⁻¹
          else -(score (points 0))⁻¹) • score, fun i => ?_⟩
        obtain rfl : i = 0 := Subsingleton.elim (α := Fin 1) _ _
        cases labelling 0 <;> simp [hits]
      obtain ⟨dimension, size⟩ := Nat.exists_eq_succ_of_ne_zero roomy.ne'
      rw [all, Set.ncard_univ, Nat.card_eq_fintype_card, size,
        Finset.sum_range_succ']
      simp
  | succ more_points earlier =>
    rcases Nat.eq_zero_or_pos (finrank ℝ Space) with flat | roomy
    · have : Subsingleton Space := finrank_zero_iff.mp flat
      have none : GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points = ∅ := by
        refine Set.eq_empty_of_forall_notMem fun labelling ⟨score, made⟩ => ?_
        have := made 0
        rw [Subsingleton.elim (points 0) 0, map_zero] at this
        simp at this
      simp [none, flat]
    obtain ⟨dimension, size⟩ := Nat.exists_eq_succ_of_ne_zero roomy.ne'
    set newest := points (Fin.last (more_points + 1)) with newest_def
    set old : Fin (more_points + 1) → Space := fun i => points i.castSucc
      with old_def
    set line := Submodule.span ℝ {newest} with line_def
    set projected : Fin (more_points + 1) → Space ⧸ line :=
      fun i => line.mkQ (old i) with projected_def
    have nonzero : newest ≠ 0 := by
      have := general {Fin.last (more_points + 1)}
        (by rw [Finset.card_singleton]; omega)
      rw [Finset.coe_singleton] at this
      exact this.ne_zero rfl
    have smaller : finrank ℝ (Space ⧸ line) = dimension := by
      have split := Submodule.finrank_quotient_add_finrank line
      rw [line_def, finrank_span_singleton nonzero, ← line_def] at split
      omega
    have old_general : ARE_IN_GENERAL_POSITION old := by
      intro chosen small
      have image := general (chosen.map Fin.castSuccEmb) (by simpa using small)
      rw [Finset.coe_map] at image
      exact image.comp_of_image (Fin.castSucc_injective _).injOn
    have projected_general : ARE_IN_GENERAL_POSITION projected := by
      intro chosen small
      rw [smaller] at small
      set lifted := chosen.map Fin.castSuccEmb with lifted_def
      have newest_out : Fin.last (more_points + 1) ∉ lifted := by
        rw [lifted_def, Finset.mem_map]
        rintro ⟨i, _, same⟩
        exact (Fin.castSucc_lt_last i).ne same
      have joined := general (insert (Fin.last (more_points + 1)) lifted)
        (by rw [Finset.card_insert_of_notMem newest_out, lifted_def,
          Finset.card_map]; omega)
      rw [linearIndepOn_finset_iff] at joined ⊢
      intro weights zero i member
      have in_line : ∑ j ∈ chosen, weights j • old j ∈ line := by
        have : line.mkQ (∑ j ∈ chosen, weights j • old j) = 0 := by
          rw [map_sum]
          simpa only [map_smul] using zero
        rwa [Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero] at this
      obtain ⟨multiple, along⟩ := Submodule.mem_span_singleton.mp in_line
      set all_weights : Fin (more_points + 2) → ℝ :=
        Fin.snoc (α := fun _ => ℝ) weights (-multiple) with all_def
      have at_old : ∀ j : Fin (more_points + 1), all_weights j.castSucc = weights j :=
        fun j => Fin.snoc_castSucc (α := fun _ => ℝ) _ _ _
      have at_new : all_weights (Fin.last (more_points + 1)) = -multiple :=
        Fin.snoc_last (α := fun _ => ℝ) _ _
      have total : ∑ j ∈ insert (Fin.last (more_points + 1)) lifted,
          all_weights j • points j = 0 := by
        rw [Finset.sum_insert newest_out, lifted_def, Finset.sum_map]
        simp only [Fin.castSuccEmb_apply, at_old, at_new, ← newest_def]
        rw [neg_smul, along, neg_add_eq_zero]
      have := joined all_weights total i.castSucc (Finset.mem_insert_of_mem
        (Finset.mem_map.mpr ⟨i, member, rfl⟩))
      rwa [at_old] at this
    set made_old := GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN old with made_old_def
    set through := GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN projected with through_def
    set extends_by := fun sign : Bool =>
      {labelling : Fin (more_points + 1) → Bool |
        Fin.snoc (α := fun _ => Bool) labelling sign
          ∈ GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points} with extends_def
    have read : ∀ (labelling : Fin (more_points + 1) → Bool) (sign : Bool),
        labelling ∈ extends_by sign ↔ ∃ score : Space →ₗ[ℝ] ℝ,
          (∀ i, if labelling i then 0 < score (old i) else score (old i) < 0)
          ∧ (if sign then 0 < score newest else score newest < 0) := by
      intro labelling sign
      refine exists_congr fun score => ?_
      rw [Fin.forall_fin_succ']
      simp only [Fin.snoc_castSucc, Fin.snoc_last, old_def, newest_def]
    -- Every old labelling continues with at least one sign.
    have either : extends_by true ∪ extends_by false = made_old := by
      ext labelling
      rw [Set.mem_union, read, read]
      constructor
      · rintro (⟨score, made, _⟩ | ⟨score, made, _⟩) <;> exact ⟨score, made⟩
      · rintro ⟨score, made⟩
        rcases lt_trichotomy (score newest) 0 with below | on | above
        · exact Or.inr ⟨score, made, by simpa using below⟩
        · obtain ⟨nudge, hits⟩ := Module.Projective.exists_dual_ne_zero ℝ nonzero
          have nudged := a_made_labelling_survives_a_small_nudge old labelling score
            ((nudge newest)⁻¹ • nudge) made
          obtain ⟨step, still, step_pos⟩ :=
            ((nudged.filter_mono nhdsWithin_le_nhds).and
              (self_mem_nhdsWithin : ∀ᶠ s in 𝓝[>] (0 : ℝ), s ∈ Set.Ioi 0)).exists
          refine Or.inl ⟨_, still, ?_⟩
          simp only [if_true, LinearMap.add_apply, LinearMap.smul_apply, on,
            zero_add, smul_eq_mul, inv_mul_cancel₀ hits, mul_one]
          exact step_pos
        · exact Or.inl ⟨score, made, by simpa using above⟩
    -- It continues with both exactly when a boundary through the new point
    -- makes it.
    have both : extends_by true ∩ extends_by false = through := by
      ext labelling
      rw [Set.mem_inter_iff, read, read]
      constructor
      · rintro ⟨⟨plus, plus_made, plus_new⟩, minus, minus_made, minus_new⟩
        simp only [if_true] at plus_new
        simp only [Bool.false_eq_true, if_false] at minus_new
        set mixed := (-minus newest) • plus + plus newest • minus with mixed_def
        have mixed_new : mixed newest = 0 := by
          simp only [mixed_def, LinearMap.add_apply, LinearMap.smul_apply, smul_eq_mul]
          ring
        have vanishes : line ≤ LinearMap.ker mixed := by
          rw [line_def, Submodule.span_singleton_le_iff_mem, LinearMap.mem_ker]
          exact mixed_new
        refine ⟨line.liftQ mixed vanishes, fun i => ?_⟩
        have value : line.liftQ mixed vanishes (projected i)
            = (-minus newest) * plus (old i) + plus newest * minus (old i) := rfl
        rw [value]
        have first := plus_made i
        have second := minus_made i
        have minus_pos : 0 < -minus newest := neg_pos.mpr minus_new
        split
        · rename_i yes
          rw [if_pos yes] at first second
          exact add_pos (mul_pos minus_pos first) (mul_pos plus_new second)
        · rename_i no
          rw [if_neg no] at first second
          exact add_neg (mul_neg_of_pos_of_neg minus_pos first)
            (mul_neg_of_pos_of_neg plus_new second)
      · rintro ⟨score, made⟩
        set lifted := score.comp line.mkQ with lifted_def
        have lifted_made : ∀ i,
            if labelling i then 0 < lifted (old i) else lifted (old i) < 0 := made
        have lifted_new : lifted newest = 0 := by
          have : line.mkQ newest = 0 := by
            rw [Submodule.mkQ_apply, Submodule.Quotient.mk_eq_zero, line_def]
            exact Submodule.mem_span_singleton_self _
          rw [lifted_def, LinearMap.comp_apply, this, map_zero]
        obtain ⟨nudge, hits⟩ := Module.Projective.exists_dual_ne_zero ℝ nonzero
        set unit_nudge := (nudge newest)⁻¹ • nudge with unit_def
        have unit_new : unit_nudge newest = 1 := by
          rw [unit_def, LinearMap.smul_apply, smul_eq_mul, inv_mul_cancel₀ hits]
        have nudged : ∀ direction : Space →ₗ[ℝ] ℝ, ∃ step : ℝ, 0 < step ∧ ∀ i,
            if labelling i then 0 < (lifted + step • direction) (old i)
            else (lifted + step • direction) (old i) < 0 := by
          intro direction
          have small := a_made_labelling_survives_a_small_nudge old labelling lifted
            direction lifted_made
          obtain ⟨step, still, step_pos⟩ :=
            ((small.filter_mono nhdsWithin_le_nhds).and
              (self_mem_nhdsWithin : ∀ᶠ s in 𝓝[>] (0 : ℝ), s ∈ Set.Ioi 0)).exists
          exact ⟨step, step_pos, still⟩
        obtain ⟨up, up_pos, up_made⟩ := nudged unit_nudge
        obtain ⟨down, down_pos, down_made⟩ := nudged (-unit_nudge)
        refine ⟨⟨_, up_made, ?_⟩, _, down_made, ?_⟩
        · simp only [if_true, LinearMap.add_apply, LinearMap.smul_apply, lifted_new,
            unit_new, zero_add, smul_eq_mul, mul_one]
          exact up_pos
        · simp only [Bool.false_eq_true, if_false, LinearMap.add_apply,
            LinearMap.smul_apply, LinearMap.neg_apply, lifted_new, unit_new,
            zero_add, smul_eq_mul, mul_neg, mul_one]
          exact neg_neg_of_pos down_pos
    have snoc_one_to_one : ∀ sign : Bool, Function.Injective
        fun labelling : Fin (more_points + 1) → Bool =>
          (Fin.snoc (α := fun _ => Bool) labelling sign : Fin (more_points + 2) → Bool) := by
      intro sign first second same
      have := congrArg (Fin.init (α := fun _ => Bool)) same
      simpa only [Fin.init_snoc] using this
    have splits : GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points
        = (fun l => Fin.snoc (α := fun _ => Bool) l true) '' extends_by true
          ∪ (fun l => Fin.snoc (α := fun _ => Bool) l false) '' extends_by false := by
      ext labelling
      constructor
      · intro member
        have rebuilt := Fin.snoc_init_self (α := fun _ => Bool) labelling
        cases last : labelling (Fin.last (more_points + 1))
        · rw [last] at rebuilt
          refine Or.inr ⟨Fin.init labelling, ?_, rebuilt⟩
          change Fin.snoc (α := fun _ => Bool) (Fin.init labelling) false
            ∈ GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points
          rwa [rebuilt]
        · rw [last] at rebuilt
          refine Or.inl ⟨Fin.init labelling, ?_, rebuilt⟩
          change Fin.snoc (α := fun _ => Bool) (Fin.init labelling) true
            ∈ GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points
          rwa [rebuilt]
      · rintro (⟨old_labelling, member, rfl⟩ | ⟨old_labelling, member, rfl⟩) <;>
          exact member
    have apart : Disjoint
        ((fun l => Fin.snoc (α := fun _ => Bool) l true) '' extends_by true)
        ((fun l => Fin.snoc (α := fun _ => Bool) l false) '' extends_by false) := by
      rw [Set.disjoint_left]
      rintro labelling ⟨first, _, rfl⟩ ⟨second, _, same⟩
      have := congrFun same (Fin.last (more_points + 1))
      simp only [Fin.snoc_last, Bool.false_eq_true] at this
    have counted : (GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points).ncard
        = made_old.ncard + through.ncard := by
      rw [splits, Set.ncard_union_eq apart (Set.toFinite _) (Set.toFinite _),
        Set.ncard_image_of_injective _ (snoc_one_to_one true),
        Set.ncard_image_of_injective _ (snoc_one_to_one false), ← either, ← both,
        Set.ncard_union_add_ncard_inter _ _ (Set.toFinite _) (Set.toFinite _)]
    rw [counted, made_old_def, through_def, earlier old old_general,
      earlier projected projected_general, smaller, size, summed_pascal_rule,
      mul_add]

/-! ### Independent feature rows -/

/-- **Linearly independent feature rows fit any labels.** -/
theorem independent_feature_rows_fit_any_labels
    {Points Features : Type*} [Fintype Points] [Fintype Features]
    (feature_table : Matrix Points Features ℝ)
    (rows_are_independent : LinearIndependent ℝ feature_table.row)
    (labels : Points → ℝ) :
    ∃ weights : Features → ℝ, feature_table.mulVec weights = labels := by
  have full := rows_are_independent.rank_matrix
  have everything : LinearMap.range feature_table.mulVecLin = ⊤ := by
    refine Submodule.eq_top_of_finrank_eq ?_
    rw [finrank_fintype_fun_eq_card]
    exact full
  have reached : labels ∈ LinearMap.range feature_table.mulVecLin := by
    rw [everything]
    trivial
  exact reached

/-! ### The sharp count of turns -/

section Turns

variable {Index : Type*}

/-- A rise and then a fall needs a unit with a negative output weight whose
kink is strictly inside. Without one the network is convex there. -/
theorem an_up_and_down_needs_a_kink_of_a_unit_with_negative_gain
    (units : Finset Index)
    (unit_gain unit_slope unit_bias : Index → ℝ)
    {left middle right : ℝ}
    (left_lt_middle : left < middle)
    (middle_lt_right : middle < right)
    (left_below_middle :
      EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias left
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias middle)
    (right_below_middle :
      EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias right
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          middle) :
    ∃ unit ∈ units, unit_gain unit < 0 ∧ unit_slope unit ≠ 0
      ∧ ∃ kink, left < kink ∧ kink < right
        ∧ unit_slope unit * kink + unit_bias unit = 0 := by
  by_contra none
  push Not at none
  have left_le_right := (left_lt_middle.trans middle_lt_right).le
  have each_convex : ∀ j ∈ units, ConvexOn ℝ (Set.Icc left right)
      fun input => unit_gain j * max (unit_slope j * input + unit_bias j) 0 := by
    intro j member
    by_cases sign : 0 ≤ unit_gain j
    · have affine : ConvexOn ℝ (Set.Icc left right)
          fun input => unit_slope j * input + unit_bias j := by
        refine ⟨convex_Icc _ _, fun x _ y _ a b _ _ total => le_of_eq ?_⟩
        simp only [smul_eq_mul]
        linear_combination (-unit_bias j) * total
      have relu := affine.sup (convexOn_const (0 : ℝ) (convex_Icc left right))
      exact relu.smul sign
    · have straight : IS_AFFINE_ON
          (fun input => max (unit_slope j * input + unit_bias j) 0)
          (Set.Icc left right) := by
        by_cases flat : unit_slope j = 0
        · exact ⟨0, max (unit_bias j) 0, fun input _ => by simp [flat]⟩
        · exact relu_unit_is_straight_away_from_its_kink
            (left_lt_middle.trans middle_lt_right)
            fun kink low high => none j member (lt_of_not_ge sign) flat kink low high
      obtain ⟨slope, start, line⟩ := straight
      refine ⟨convex_Icc _ _, fun x x_in y y_in a b a_nonneg b_nonneg total =>
        le_of_eq ?_⟩
      have mixed_in := convex_Icc left right x_in y_in a_nonneg b_nonneg total
      simp only [smul_eq_mul] at mixed_in ⊢
      have at_mixed := line _ mixed_in
      have at_x := line x x_in
      have at_y := line y y_in
      simp only at at_mixed at_x at_y
      rw [at_mixed, at_x, at_y]
      linear_combination (-(unit_gain j * start)) * total
  have convex : ConvexOn ℝ (Set.Icc left right)
      (EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias) := by
    have summed : ∀ chosen ⊆ units, ConvexOn ℝ (Set.Icc left right)
        fun input => ∑ j ∈ chosen,
          unit_gain j * max (unit_slope j * input + unit_bias j) 0 := by
      intro chosen
      classical
      induction chosen using Finset.induction with
      | empty =>
        intro _
        simpa only [Finset.sum_empty] using
          convexOn_const (0 : ℝ) (convex_Icc left right)
      | insert new chosen new_out earlier =>
        intro inside
        simp only [Finset.sum_insert new_out]
        exact (each_convex new (inside (Finset.mem_insert_self _ _))).add
          (earlier fun x member => inside (Finset.mem_insert_of_mem member))
    exact summed units subset_rfl
  have below := convex.le_max_of_mem_Icc (Set.left_mem_Icc.mpr left_le_right)
    (Set.right_mem_Icc.mpr left_le_right)
    ⟨left_lt_middle.le, middle_lt_right.le⟩
  exact absurd below (not_le.mpr (max_lt left_below_middle right_below_middle))

/-- **Twice the number of turns is at most the number of units plus one**, so a
network with `u` units has at most `(u + 1) / 2` up-and-downs. -/
theorem twice_the_turns_is_at_most_the_units_plus_one
    (units : Finset Index)
    (unit_gain unit_slope unit_bias : Index → ℝ)
    {checkpoints : ℕ → ℝ}
    (checkpoints_increase : StrictMono checkpoints)
    {turn_count : ℕ}
    (zigzags_at_checkpoints : ∀ i < turn_count,
      EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i))
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 1))
      ∧ EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 2))
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 1))) :
    2 * turn_count ≤ units.card + 1 := by
  classical
  have tops : ∀ i : Fin turn_count, ∃ unit ∈ units,
      unit_gain unit < 0 ∧ unit_slope unit ≠ 0
      ∧ ∃ kink, checkpoints (2 * i) < kink ∧ kink < checkpoints (2 * i + 2)
        ∧ unit_slope unit * kink + unit_bias unit = 0 := fun i =>
    an_up_and_down_needs_a_kink_of_a_unit_with_negative_gain units unit_gain
      unit_slope unit_bias (checkpoints_increase (by omega))
      (checkpoints_increase (by omega))
      (zigzags_at_checkpoints i i.isLt).1 (zigzags_at_checkpoints i i.isLt).2
  have negated : ∀ input,
      EVALUATE_SHALLOW_NETWORK units (fun j => -unit_gain j) unit_slope unit_bias input
        = -EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias input := by
    intro input
    simp only [EVALUATE_SHALLOW_NETWORK, neg_mul, Finset.sum_neg_distrib]
  have bottoms : ∀ i : Fin (turn_count - 1), ∃ unit ∈ units,
      0 < unit_gain unit ∧ unit_slope unit ≠ 0
      ∧ ∃ kink, checkpoints (2 * i + 1) < kink ∧ kink < checkpoints (2 * i + 3)
        ∧ unit_slope unit * kink + unit_bias unit = 0 := by
    intro i
    have within := i.isLt
    have before := (zigzags_at_checkpoints i (by omega)).2
    have after := (zigzags_at_checkpoints (i + 1) (by omega)).1
    rw [show 2 * ((i : ℕ) + 1) = 2 * i + 2 by ring,
      show 2 * (i : ℕ) + 2 + 1 = 2 * i + 3 by ring] at after
    obtain ⟨unit, member, gain, rest⟩ :=
      an_up_and_down_needs_a_kink_of_a_unit_with_negative_gain units
        (fun j => -unit_gain j) unit_slope unit_bias
        (left := checkpoints (2 * i + 1)) (middle := checkpoints (2 * i + 2))
        (right := checkpoints (2 * i + 3))
        (checkpoints_increase (by omega)) (checkpoints_increase (by omega))
        (by rw [negated, negated]; exact neg_lt_neg before)
        (by rw [negated, negated]; exact neg_lt_neg after)
    exact ⟨unit, member, neg_lt_zero.mp gain, rest⟩
  choose top top_in top_gain top_slope top_kink using tops
  choose bottom bottom_in bottom_gain bottom_slope bottom_kink using bottoms
  -- One kink for each unit, and the stretches do not overlap.
  have one_kink : ∀ (unit : Index) (first second : ℝ), unit_slope unit ≠ 0 →
      unit_slope unit * first + unit_bias unit = 0 →
      unit_slope unit * second + unit_bias unit = 0 → first = second := by
    intro unit first second slope a b
    exact mul_left_cancel₀ slope (by linarith)
  have apart : ∀ (first second start_first start_second : ℕ) (kink : ℝ),
      start_first + 2 ≤ start_second →
      kink < checkpoints (start_first + 2) →
      checkpoints start_second < kink → False := by
    intro _ _ start_first start_second kink far below above
    exact lt_irrefl kink
      ((below.trans_le (checkpoints_increase.monotone far)).trans above)
  have top_one_to_one : Function.Injective top := by
    intro i j same
    obtain ⟨a, a_low, a_high, a_zero⟩ := top_kink i
    obtain ⟨b, b_low, b_high, b_zero⟩ := top_kink j
    rw [← same] at b_zero
    obtain rfl := one_kink _ a b (top_slope i) a_zero b_zero
    refine Fin.ext (le_antisymm ?_ ?_) <;> by_contra order
    · exact apart 0 0 (2 * j) (2 * i) a (by omega) b_high a_low
    · exact apart 0 0 (2 * i) (2 * j) a (by omega) a_high b_low
  have bottom_one_to_one : Function.Injective bottom := by
    intro i j same
    obtain ⟨a, a_low, a_high, a_zero⟩ := bottom_kink i
    obtain ⟨b, b_low, b_high, b_zero⟩ := bottom_kink j
    rw [← same] at b_zero
    obtain rfl := one_kink _ a b (bottom_slope i) a_zero b_zero
    refine Fin.ext (le_antisymm ?_ ?_) <;> by_contra order
    · exact apart 0 0 (2 * j + 1) (2 * i + 1) a (by omega) b_high a_low
    · exact apart 0 0 (2 * i + 1) (2 * j + 1) a (by omega) a_high b_low
  have disjoint : Disjoint (Finset.univ.image top) (Finset.univ.image bottom) := by
    rw [Finset.disjoint_left]
    intro unit is_top is_bottom
    obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp is_top
    obtain ⟨j, _, same⟩ := Finset.mem_image.mp is_bottom
    have := bottom_gain j
    rw [same] at this
    exact lt_asymm this (top_gain i)
  have inside : Finset.univ.image top ∪ Finset.univ.image bottom ⊆ units := by
    intro unit member
    rcases Finset.mem_union.mp member with a | a
    · obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp a
      exact top_in i
    · obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp a
      exact bottom_in i
  have count := Finset.card_le_card inside
  rw [Finset.card_union_of_disjoint disjoint,
    Finset.card_image_of_injective _ top_one_to_one,
    Finset.card_image_of_injective _ bottom_one_to_one,
    Finset.card_univ, Finset.card_univ, Fintype.card_fin, Fintype.card_fin] at count
  omega

end Turns

/-- **The bound is reached**: for `turn_count ≥ 2`, a network with
`2 turn_count - 1` units goes up and comes back down `turn_count` times, at the
checkpoints 0, 1, 2, ... -/
theorem a_triangle_wave_with_one_unit_fewer_than_twice_the_turns
    (turn_count : ℕ)
    (two_or_more : 2 ≤ turn_count) :
    ∃ unit_gain unit_slope unit_bias : ℕ → ℝ,
      let units := Finset.range (2 * turn_count - 1)
      let network :=
        EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
      ∀ i < turn_count,
        network ((2 * i : ℕ) : ℝ) < network ((2 * i + 1 : ℕ) : ℝ)
          ∧ network ((2 * i + 2 : ℕ) : ℝ) < network ((2 * i + 1 : ℕ) : ℝ) := by
  obtain ⟨more, rfl⟩ := Nat.exists_eq_add_of_le two_or_more
  set inner_count := 2 * more + 2 with inner_def   -- units that face right
  set gain : ℕ → ℝ := fun k =>
    if k = 0 then -2 else if k = 1 then -3 else if Even k then 2 else -2 with gain_def
  set slope : ℕ → ℝ := fun k => if k = 0 then -1 else 1 with slope_def
  set bias : ℕ → ℝ := fun k => if k = 0 then (inner_count + 1 : ℕ) else -(k : ℝ)
    with bias_def
  refine ⟨gain, slope, bias, ?_⟩
  intro units network
  have units_count : units = Finset.range (inner_count + 1) := by
    simp only [units, inner_def]
    congr 1
    omega
  have written : ∀ n : ℕ, network n
      = -2 * max ((inner_count + 1 : ℕ) - (n : ℝ)) 0
        + ∑ k ∈ Finset.range inner_count,
          gain (k + 1) * max ((n : ℝ) - (k + 1 : ℕ)) 0 := by
    intro n
    change EVALUATE_SHALLOW_NETWORK units gain slope bias n = _
    rw [EVALUATE_SHALLOW_NETWORK, units_count, Finset.sum_range_succ', add_comm]
    congr 1
    · simp only [gain_def, slope_def, bias_def, if_true]
      congr 2
      ring
    · refine Finset.sum_congr rfl fun k _ => ?_
      simp only [slope_def, bias_def, if_neg (Nat.succ_ne_zero k), one_mul]
      rw [← sub_eq_add_neg]
  have relu_step : ∀ n k : ℕ, max (((n + 1 : ℕ) : ℝ) - k) 0 - max ((n : ℝ) - k) 0
      = if k ≤ n then 1 else 0 := by
    intro n k
    split
    · rename_i below
      have : (k : ℝ) ≤ n := by exact_mod_cast below
      push_cast
      rw [max_eq_left (by linarith), max_eq_left (by linarith)]
      ring
    · rename_i above
      have : (n : ℝ) + 1 ≤ k := by exact_mod_cast Nat.lt_of_not_le above
      push_cast
      rw [max_eq_right (by linarith), max_eq_right (by linarith)]
      ring
  have first_gains : ∀ m : ℕ, ∑ k ∈ Finset.range m, gain (k + 1)
      = if m = 0 then 0 else if Even m then -1 else -3 := by
    intro m
    induction m with
    | zero => simp
    | succ m earlier =>
      rw [Finset.sum_range_succ, earlier, if_neg (Nat.succ_ne_zero m)]
      rcases Nat.eq_zero_or_pos m with rfl | m_pos
      · simp [gain_def]
      have not_first : m + 1 ≠ 1 := by omega
      simp only [gain_def, if_neg (Nat.succ_ne_zero m), if_neg not_first,
        if_neg m_pos.ne', Nat.even_add_one]
      split <;> norm_num
  -- The step from `n` to `n + 1`.
  have step : ∀ n : ℕ, network ((n + 1 : ℕ) : ℝ) - network (n : ℝ)
      = (if n ≤ inner_count then 2 else 0)
        + ∑ k ∈ Finset.range (min n inner_count), gain (k + 1) := by
    intro n
    rw [written, written]
    have left : -2 * max ((inner_count + 1 : ℕ) - ((n + 1 : ℕ) : ℝ)) 0
        - -2 * max ((inner_count + 1 : ℕ) - (n : ℝ)) 0
        = if n ≤ inner_count then 2 else 0 := by
      split
      · rename_i below
        have : (n : ℝ) ≤ inner_count := by exact_mod_cast below
        push_cast
        rw [max_eq_left (by linarith), max_eq_left (by linarith)]
        ring
      · rename_i above
        have : (inner_count : ℝ) + 1 ≤ n := by
          exact_mod_cast Nat.lt_of_not_le above
        push_cast
        rw [max_eq_right (by linarith), max_eq_right (by linarith)]
        ring
    have right : ∑ k ∈ Finset.range inner_count,
          gain (k + 1) * max (((n + 1 : ℕ) : ℝ) - (k + 1 : ℕ)) 0
        - ∑ k ∈ Finset.range inner_count,
          gain (k + 1) * max ((n : ℝ) - (k + 1 : ℕ)) 0
        = ∑ k ∈ Finset.range (min n inner_count), gain (k + 1) := by
      rw [← Finset.sum_sub_distrib]
      have each : ∀ k ∈ Finset.range inner_count,
          gain (k + 1) * max (((n + 1 : ℕ) : ℝ) - (k + 1 : ℕ)) 0
            - gain (k + 1) * max ((n : ℝ) - (k + 1 : ℕ)) 0
          = if k < n then gain (k + 1) else 0 := by
        intro k _
        rw [← mul_sub, relu_step]
        simp only [Nat.add_one_le_iff, mul_ite, mul_one, mul_zero]
      rw [Finset.sum_congr rfl each, ← Finset.sum_filter]
      refine Finset.sum_congr ?_ fun _ _ => rfl
      ext k
      simp only [Finset.mem_filter, Finset.mem_range]
      omega
    linear_combination left + right
  intro i within
  have up : 0 < network ((2 * i + 1 : ℕ) : ℝ) - network ((2 * i : ℕ) : ℝ) := by
    have low : 2 * i ≤ inner_count := by omega
    rw [step, if_pos low, first_gains, min_eq_left low]
    split
    · norm_num
    · rw [if_pos (even_two_mul i)]
      norm_num
  have down : network ((2 * i + 1 + 1 : ℕ) : ℝ) - network ((2 * i + 1 : ℕ) : ℝ) < 0 := by
    rw [step, first_gains]
    by_cases last : 2 * i + 1 ≤ inner_count
    · rw [if_pos last, min_eq_left last, if_neg (Nat.succ_ne_zero _),
        if_neg (Nat.not_even_two_mul_add_one i)]
      norm_num
    · have at_end : inner_count ≤ 2 * i + 1 := by omega
      have even_count : Even inner_count := ⟨more + 1, by omega⟩
      have count_pos : inner_count ≠ 0 := by omega
      rw [if_neg last, min_eq_right at_end, if_neg count_pos, if_pos even_count]
      norm_num
  exact ⟨by linarith, by linarith⟩

/-! ### A cold softmax memory -/

/-- **A softmax memory returns almost the leading key.** The output is within
`width (count - 1) exp(-gap / temperature)` of the key with the top score,
where `width` is the largest distance from it to another key. -/
theorem softmax_recall_is_close_to_the_leading_key
    {Choices Space : Type*} [Fintype Choices] [DecidableEq Choices]
    [Nonempty Choices] [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    (keys : Choices → Space)
    {scores : Choices → ℝ}
    {top : Choices}
    {gap temperature width : ℝ}
    (temperature_pos : 0 < temperature)
    (top_leads : ∀ j, j ≠ top → scores j + gap ≤ scores top)
    (keys_are_within_the_width : ∀ j, ‖keys j - keys top‖ ≤ width) :
    let shares := APPLY_SOFTMAX fun j => scores j / temperature
    let output := ∑ j, shares j • keys j
    let bound := width * ((Fintype.card Choices - 1) * exp (-gap / temperature))
    ‖output - keys top‖ ≤ bound := by
  unfold_named_pieces
  set shares := APPLY_SOFTMAX fun j => scores j / temperature with shares_def
  have shares_one : ∑ j, shares j = 1 := softmax_shares_add_to_one _
  have shares_nonneg : ∀ j, 0 ≤ shares j := fun j =>
    (softmax_share_is_greater_than_zero _ j).le
  have width_nonneg : 0 ≤ width := (norm_nonneg _).trans (keys_are_within_the_width top)
  have offsets : ∑ j, shares j • keys j - keys top
      = ∑ j, shares j • (keys j - keys top) := by
    simp only [smul_sub, Finset.sum_sub_distrib, ← Finset.sum_smul, shares_one,
      one_smul]
  have others : ∑ j ∈ Finset.univ.erase top, shares j = 1 - shares top := by
    rw [Finset.sum_erase_eq_sub (Finset.mem_univ _), shares_one]
  have top_miss : 1 - shares top
      ≤ (Fintype.card Choices - 1) * exp (-gap / temperature) :=
    cold_softmax_picks_the_top_score temperature_pos top_leads
  rw [offsets, ← Finset.sum_erase (a := top) _ (by rw [sub_self, smul_zero])]
  calc ‖∑ j ∈ Finset.univ.erase top, shares j • (keys j - keys top)‖
      ≤ ∑ j ∈ Finset.univ.erase top, shares j * width := by
        refine norm_sum_le_of_le _ fun j _ => ?_
        rw [norm_smul, Real.norm_of_nonneg (shares_nonneg j)]
        exact mul_le_mul_of_nonneg_left (keys_are_within_the_width j) (shares_nonneg j)
    _ = width * (1 - shares top) := by rw [← Finset.sum_mul, others, mul_comm]
    _ ≤ _ := mul_le_mul_of_nonneg_left top_miss width_nonneg

/-! ### A narrow table and the identity -/

/-- **A table of rank `d` is at least `√(n - d)` from the `n` by `n` identity**,
in the root of the summed squares of the entries. -/
theorem a_table_of_low_rank_is_far_from_the_identity
    {size hidden_size : ℕ}
    (table : Matrix (Fin size) (Fin size) ℝ)
    (rank_is_low : table.rank ≤ hidden_size) :
    let distance := √(∑ i, ∑ j, ((1 : Matrix (Fin size) (Fin size) ℝ) i j
      - table i j) ^ 2)
    √((size : ℝ) - hidden_size) ≤ distance := by
  unfold_named_pieces
  refine Real.sqrt_le_sqrt ?_
  set apply := Matrix.toEuclideanLin table with apply_def
  set sent_to_zero := LinearMap.ker apply with zero_def
  set vectors := stdOrthonormalBasis ℝ sent_to_zero with vectors_def
  set family : Fin (finrank ℝ sent_to_zero) → EuclideanSpace ℝ (Fin size) :=
    fun b => (vectors b : EuclideanSpace ℝ (Fin size)) with family_def
  have orthonormal : Orthonormal ℝ family :=
    vectors.orthonormal.comp_linearIsometry sent_to_zero.subtypeₗᵢ
  have enough : (size : ℝ) - hidden_size ≤ finrank ℝ sent_to_zero := by
    have range_rank : finrank ℝ (LinearMap.range apply) = table.rank := by
      rw [apply_def, Matrix.toEuclideanLin_eq_toLin_orthonormal,
        ← Matrix.rank_eq_finrank_range_toLin]
    have total := LinearMap.finrank_range_add_finrank_ker apply
    rw [finrank_euclideanSpace_fin, range_rank, ← zero_def] at total
    have : size ≤ hidden_size + finrank ℝ sent_to_zero := by omega
    have : (size : ℝ) ≤ hidden_size + finrank ℝ sent_to_zero := by exact_mod_cast this
    linarith
  set rows : Fin size → EuclideanSpace ℝ (Fin size) := fun i =>
    WithLp.toLp 2 fun j => (1 : Matrix (Fin size) (Fin size) ℝ) i j - table i j
    with rows_def
  -- `identity - table` leaves a vector that the table kills where it was.
  have kept : ∀ b i, inner ℝ (family b) (rows i) = (family b) i := by
    intro b i
    have killed : table.mulVec (family b).ofLp i = 0 := by
      have inside : apply (family b) = 0 := (vectors b).2
      exact congrFun (congrArg WithLp.ofLp inside) i
    rw [PiLp.inner_apply]
    simp only [rows_def, RCLike.inner_apply, conj_trivial, sub_mul,
      Finset.sum_sub_distrib]
    have identity : ∑ j, (1 : Matrix (Fin size) (Fin size) ℝ) i j * family b j
        = family b i := by
      simp [Matrix.one_apply]
    have product : ∑ j, table i j * family b j = 0 := killed
    rw [identity, product, sub_zero]
  have lengths : ∀ b, ∑ i, (family b i) ^ 2 = 1 := by
    intro b
    rw [← EuclideanSpace.real_norm_sq_eq, orthonormal.1 b, one_pow]
  have bessel : ∀ i, ∑ b, (family b i) ^ 2 ≤ ‖rows i‖ ^ 2 := by
    intro i
    have := orthonormal.sum_inner_products_le (rows i) (s := Finset.univ)
    simpa only [kept, Real.norm_eq_abs, sq_abs] using this
  have row_size : ∀ i, ‖rows i‖ ^ 2
      = ∑ j, ((1 : Matrix (Fin size) (Fin size) ℝ) i j - table i j) ^ 2 := fun i =>
    EuclideanSpace.real_norm_sq_eq _
  refine enough.trans ?_
  calc (finrank ℝ sent_to_zero : ℝ)
      = ∑ b, ∑ i, (family b i) ^ 2 := by simp [lengths]
    _ = ∑ i, ∑ b, (family b i) ^ 2 := Finset.sum_comm
    _ ≤ ∑ i, ‖rows i‖ ^ 2 := Finset.sum_le_sum fun i _ => bessel i
    _ = _ := Finset.sum_congr rfl fun i _ => row_size i

end SquigglyLine
