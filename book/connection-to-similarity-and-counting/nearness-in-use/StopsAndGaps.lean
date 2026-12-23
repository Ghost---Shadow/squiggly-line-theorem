/-
k-means stops, the contrastive loss has a gradient in the query, and a few
points cannot be near all of a cube. For the page "Nearness in use".

In plain English.

* **k-means stops.** Call the cost of a grouping the sum of squared distances
  of the points to the mean of their own group. A round that moves a point,
  and moves points only to strictly nearer centres, lowers this cost: the
  move itself lowers the sum, and taking the new means lowers it no less. So
  a grouping that was left never comes back. There are finitely many
  groupings, so only finitely many rounds move anything. Ties keep the old
  group; without such a rule a method can swap a point back and forth between
  two equally near centres.
* **The gradient in the query.** The loss is the log of the sum of the
  exponentials minus the score of the right key. Its gradient is the
  share-weighted mean of the keys minus the right key, over the temperature.
* **The gap in the cube.** The points within `r` of one point in every
  coordinate form a box of volume `(2r)^d`. `n` boxes cover at most
  `n (2r)^d`. If that is below one, some point of the unit cube is in no box.
  Its straight-line distance is no smaller than its largest coordinate gap.

Theorems:
* `k_means_moves_points_only_finitely_often`
* `contrastive_loss_is_minus_the_log_of_the_share_of_the_right_key`
* `gradient_of_the_contrastive_loss_in_the_query`
* `some_point_of_the_cube_is_far_from_all_of_a_few_points`
-/
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.Analysis.Calculus.Gradient.Basic
import Mathlib.Analysis.InnerProductSpace.Calculus
import «connection-to-similarity-and-counting».neighbours.Neighbours

namespace SquigglyLine

open Real MeasureTheory

/-! ### k-means stops -/

section Stops

variable {Examples Clusters Space : Type*} [Fintype Examples] [Fintype Clusters]
  [DecidableEq Clusters] [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]

/-- **k-means moves points only finitely often.** `group t` says which group
each point is in after `t` rounds and `centre t` holds the centres then: the
mean of every group that has a point. A round may move a point only to a
strictly nearer centre. -/
theorem k_means_moves_points_only_finitely_often
    (points : Examples → Space)
    (group : ℕ → Examples → Clusters)
    (centre : ℕ → Clusters → Space)
    (centres_are_means : ∀ t cluster,
      (Finset.univ.filter fun i => group t i = cluster).Nonempty →
      centre t cluster
        = ((Finset.univ.filter fun i => group t i = cluster).card : ℝ)⁻¹
          • ∑ i ∈ Finset.univ.filter (fun i => group t i = cluster), points i)
    (moves_go_strictly_nearer : ∀ t i, group (t + 1) i ≠ group t i →
      ‖points i - centre t (group (t + 1) i)‖
        < ‖points i - centre t (group t i)‖) :
    ∃ last_round, ∀ t, last_round ≤ t → group (t + 1) = group t := by
  classical
  -- The mean of a grouping's own clusters, as a function of the grouping.
  set mean_of := fun (grouping : Examples → Clusters) (cluster : Clusters) =>
    ((Finset.univ.filter fun i => grouping i = cluster).card : ℝ)⁻¹
      • ∑ i ∈ Finset.univ.filter (fun i => grouping i = cluster), points i
    with mean_of_def
  set cost := fun grouping : Examples → Clusters =>
    ∑ i, ‖points i - mean_of grouping (grouping i)‖ ^ 2 with cost_def
  -- The means are the cheapest centres for their own grouping.
  have means_are_cheapest : ∀ (grouping : Examples → Clusters)
      (other : Clusters → Space),
      cost grouping ≤ ∑ i, ‖points i - other (grouping i)‖ ^ 2 := by
    intro grouping other
    rw [cost_def]
    dsimp only
    rw [← Finset.sum_fiberwise Finset.univ grouping,
      ← Finset.sum_fiberwise Finset.univ grouping]
    refine Finset.sum_le_sum fun cluster _ => ?_
    set members := Finset.univ.filter fun i => grouping i = cluster with members_def
    have in_members : ∀ i ∈ members, grouping i = cluster := fun i member =>
      (Finset.mem_filter.mp member).2
    have left : ∑ i ∈ members, ‖points i - mean_of grouping (grouping i)‖ ^ 2
        = ∑ i ∈ members, ‖points i - mean_of grouping cluster‖ ^ 2 :=
      Finset.sum_congr rfl fun i member => by rw [in_members i member]
    have right : ∑ i ∈ members, ‖points i - other (grouping i)‖ ^ 2
        = ∑ i ∈ members, ‖points i - other cluster‖ ^ 2 :=
      Finset.sum_congr rfl fun i member => by rw [in_members i member]
    rw [left, right]
    rcases members.eq_empty_or_nonempty with none | some_member
    · simp [none]
    have : Nonempty members := some_member.to_subtype
    have best : ∑ i : members, ‖points i
          - GET_WEIGHTED_MEAN (fun _ => (Fintype.card members : ℝ)⁻¹)
            (fun i : members => points i)‖ ^ 2
        ≤ ∑ i : members, ‖points i - other cluster‖ ^ 2 :=
      mean_is_the_best_centre_of_a_cluster (fun i : members => points i) (other cluster)
    have same_mean : GET_WEIGHTED_MEAN (fun _ => (Fintype.card members : ℝ)⁻¹)
        (fun i : members => points i) = mean_of grouping cluster := by
      rw [mean_of_def]
      dsimp only
      rw [← members_def, GET_WEIGHTED_MEAN, ← Finset.smul_sum,
        Finset.sum_coe_sort members points, Fintype.card_coe]
    rw [same_mean,
      Finset.sum_coe_sort members (fun i => ‖points i - mean_of grouping cluster‖ ^ 2),
      Finset.sum_coe_sort members (fun i => ‖points i - other cluster‖ ^ 2)] at best
    exact best
  have centres_give_the_cost : ∀ t,
      ∑ i, ‖points i - centre t (group t i)‖ ^ 2 = cost (group t) := by
    intro t
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [centres_are_means t (group t i)
      ⟨i, Finset.mem_filter.mpr ⟨Finset.mem_univ _, rfl⟩⟩]
  have nearer : ∀ t i, ‖points i - centre t (group (t + 1) i)‖ ^ 2
      ≤ ‖points i - centre t (group t i)‖ ^ 2 := by
    intro t i
    by_cases moved : group (t + 1) i = group t i
    · rw [moved]
    · exact pow_le_pow_left₀ (norm_nonneg _) (moves_go_strictly_nearer t i moved).le 2
  have cost_falls : ∀ t, cost (group (t + 1)) ≤ cost (group t) := fun t =>
    calc cost (group (t + 1))
        ≤ ∑ i, ‖points i - centre t (group (t + 1) i)‖ ^ 2 :=
          means_are_cheapest _ _
      _ ≤ ∑ i, ‖points i - centre t (group t i)‖ ^ 2 :=
          Finset.sum_le_sum fun i _ => nearer t i
      _ = cost (group t) := centres_give_the_cost t
  have cost_falls_strictly : ∀ t, group (t + 1) ≠ group t →
      cost (group (t + 1)) < cost (group t) := by
    intro t changed
    obtain ⟨mover, moved⟩ := Function.ne_iff.mp changed
    calc cost (group (t + 1))
        ≤ ∑ i, ‖points i - centre t (group (t + 1) i)‖ ^ 2 :=
          means_are_cheapest _ _
      _ < ∑ i, ‖points i - centre t (group t i)‖ ^ 2 :=
          Finset.sum_lt_sum (fun i _ => nearer t i)
            ⟨mover, Finset.mem_univ _, pow_lt_pow_left₀
              (moves_go_strictly_nearer t mover moved) (norm_nonneg _) two_ne_zero⟩
      _ = cost (group t) := centres_give_the_cost t
  have cost_antitone : Antitone fun t => cost (group t) :=
    antitone_nat_of_succ_le cost_falls
  -- A grouping that was left never comes back.
  have changes_are_distinct : Set.InjOn group {t | group (t + 1) ≠ group t} := by
    intro early early_changes late late_changes same
    by_contra differ
    rcases Nat.lt_or_gt_of_ne differ with order | order
    · have := (cost_antitone (Nat.succ_le_of_lt order)).trans_lt
        (cost_falls_strictly early early_changes)
      exact absurd (congrArg cost same) this.ne'
    · have := (cost_antitone (Nat.succ_le_of_lt order)).trans_lt
        (cost_falls_strictly late late_changes)
      exact absurd (congrArg cost same) this.ne
  have finitely_many : {t | group (t + 1) ≠ group t}.Finite :=
    Set.Finite.of_finite_image (Set.toFinite _) changes_are_distinct
  obtain ⟨latest, bound⟩ := finitely_many.bddAbove
  refine ⟨latest + 1, fun t late => ?_⟩
  by_contra changed
  have := bound changed
  omega

end Stops

/-! ### The gradient of the contrastive loss in the query -/

section Query

variable {Keys Space : Type*} [Fintype Keys] [Nonempty Keys]
  [NormedAddCommGroup Space] [InnerProductSpace ℝ Space] [CompleteSpace Space]

/-- The contrastive loss of a query: the log of the summed exponentials of its
scores with all keys, minus its score with the right key. -/
noncomputable def GET_CONTRASTIVE_LOSS
    (keys : Keys → Space)
    (right_key : Keys)
    (temperature : ℝ)
    (query : Space) : ℝ :=
  log (∑ j, exp (inner ℝ (keys j) query / temperature))
    - inner ℝ (keys right_key) query / temperature

/-- The loss is `-log` of the softmax share of the right key. -/
theorem contrastive_loss_is_minus_the_log_of_the_share_of_the_right_key
    (keys : Keys → Space)
    (right_key : Keys)
    (temperature : ℝ)
    (query : Space) :
    let scores := fun j => inner ℝ (keys j) query / temperature
    let loss := GET_CONTRASTIVE_LOSS keys right_key temperature query
    loss = -log (APPLY_SOFTMAX scores right_key) := by
  unfold_named_pieces
  have total_pos : 0 < ∑ j, exp (inner ℝ (keys j) query / temperature) :=
    Finset.sum_pos (fun _ _ => exp_pos _) Finset.univ_nonempty
  rw [GET_CONTRASTIVE_LOSS, APPLY_SOFTMAX, log_div (exp_pos _).ne' total_pos.ne',
    log_exp]
  ring

/-- **The gradient of the contrastive loss in the query** is the share-weighted
mean of the keys minus the right key, over the temperature. -/
theorem gradient_of_the_contrastive_loss_in_the_query
    (keys : Keys → Space)
    (right_key : Keys)
    (temperature : ℝ)
    (query : Space) :
    let scores := fun j => inner ℝ (keys j) query / temperature
    let share_weighted_keys := ∑ j, APPLY_SOFTMAX scores j • keys j
    let gradient := temperature⁻¹ • (share_weighted_keys - keys right_key)
    HasGradientAt (GET_CONTRASTIVE_LOSS keys right_key temperature) gradient query := by
  unfold_named_pieces
  set total := ∑ j, exp (inner ℝ (keys j) query / temperature) with total_def
  have total_pos : 0 < total :=
    Finset.sum_pos (fun _ _ => exp_pos _) Finset.univ_nonempty
  have score_rate : ∀ j, HasFDerivAt
      (fun point : Space => inner ℝ (keys j) point / temperature)
      (temperature⁻¹ • innerSL ℝ (keys j)) query := by
    intro j
    have := ((innerSL ℝ (keys j)).hasFDerivAt (x := query)).const_mul temperature⁻¹
    simpa only [innerSL_apply_apply, div_eq_inv_mul] using this
  have total_rate := HasFDerivAt.fun_sum (u := Finset.univ)
    fun j (_ : j ∈ Finset.univ) => (score_rate j).exp
  have loss_rate := (total_rate.log total_pos.ne').fun_sub (score_rate right_key)
  rw [hasGradientAt_iff_hasFDerivAt]
  refine loss_rate.congr_fderiv ?_
  ext direction
  simp only [ContinuousLinearMap.sub_apply,
    ContinuousLinearMap.smul_apply, ContinuousLinearMap.sum_apply,
    InnerProductSpace.toDual_apply_apply, innerSL_apply_apply, inner_smul_left,
    inner_sub_left, sum_inner, APPLY_SOFTMAX, ← total_def, smul_eq_mul,
    conj_trivial]
  rw [mul_sub, Finset.mul_sum, Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun j _ => ?_
  ring

end Query

/-! ### A few points cannot be near all of a cube -/

/-- **With `n (2 r)^d < 1` some point of the unit cube is farther than `r` from
all `n` points**, already in one coordinate, and so also in straight-line
distance. -/
theorem some_point_of_the_cube_is_far_from_all_of_a_few_points
    {point_count dimension : ℕ}
    (points : Fin point_count → EuclideanSpace ℝ (Fin dimension))
    {reach : ℝ}
    (reach_nonneg : 0 ≤ reach)
    (too_little_volume : (point_count : ℝ) * (2 * reach) ^ dimension < 1) :
    ∃ spot : EuclideanSpace ℝ (Fin dimension),
      (∀ axis, spot axis ∈ Set.Icc (0 : ℝ) 1)
        ∧ ∀ i, reach < ‖spot - points i‖ := by
  set cube : Set (Fin dimension → ℝ) := Set.Icc 0 1 with cube_def
  set boxes := ⋃ i, Metric.closedBall (WithLp.ofLp (points i)) reach with boxes_def
  have cube_volume : volume cube = 1 := by
    rw [cube_def, Real.volume_Icc_pi]
    simp
  have box_volume : ∀ i : Fin point_count,
      volume (Metric.closedBall (WithLp.ofLp (points i)) reach)
        = ENNReal.ofReal ((2 * reach) ^ dimension) := by
    intro i
    rw [Real.volume_pi_closedBall _ reach_nonneg, Fintype.card_fin]
  have boxes_volume : volume boxes < 1 := by
    calc volume boxes
        ≤ ∑ i, volume (Metric.closedBall (WithLp.ofLp (points i)) reach) :=
          measure_iUnion_fintype_le _ _
      _ = ENNReal.ofReal ((point_count : ℝ) * (2 * reach) ^ dimension) := by
          simp only [box_volume, Finset.sum_const, Finset.card_univ,
            Fintype.card_fin, nsmul_eq_mul]
          rw [ENNReal.ofReal_mul (Nat.cast_nonneg _), ENNReal.ofReal_natCast]
      _ < 1 := ENNReal.ofReal_lt_one.mpr too_little_volume
  have not_covered : ¬cube ⊆ boxes := fun covered => by
    have := (measure_mono (μ := volume) covered).trans_lt boxes_volume
    rw [cube_volume] at this
    exact lt_irrefl _ this
  obtain ⟨spot, in_cube, in_no_box⟩ := Set.not_subset.mp not_covered
  refine ⟨WithLp.toLp 2 spot, fun axis => ⟨in_cube.1 axis, in_cube.2 axis⟩,
    fun i => ?_⟩
  have far : reach < dist spot (WithLp.ofLp (points i)) := by
    by_contra near
    exact in_no_box (Set.mem_iUnion.mpr ⟨i, Metric.mem_closedBall.mpr (not_lt.mp near)⟩)
  refine far.trans_le ?_
  rw [dist_eq_norm, pi_norm_le_iff_of_nonneg (norm_nonneg _)]
  intro axis
  exact PiLp.norm_apply_le (WithLp.toLp 2 spot - points i) axis

end SquigglyLine
