/-
The signed field, its gradient, the full step and the whole trace. For the
page "Signed distance functions".

In plain English.

* **The sign costs no steepness.** Give the distance to the line a plus above
  the line and a minus below it. Between two points on the same side the
  change is that of the distance, at most the distance moved. Between two
  points on opposite sides the straight path crosses the line (the height
  above the line changes sign, so it is zero somewhere on the way). The
  distance from each end to the line is at most the distance to that
  crossing, and the two parts add to the whole path.
* **The gradient of a distance field has length one.** Take a point off a
  closed set where the field has a gradient, and a nearest point of the set.
  Walking to it, the field falls by exactly what is walked, so the slope in
  that direction is `-1`. The field never changes faster than one. So the
  gradient has length one and points straight away from the nearest point.
  On the set itself the field is at its smallest, so there a gradient, if
  there is one, is zero.
* **A full step lands on the set.** So walking the field's value against the
  gradient arrives at the nearest point.
* **Sphere tracing never passes the first hit, and ends on it.** If the ray
  has travelled `t` and hits at `T ≥ t`, the field at the ray is at most
  `T - t`, the distance along the ray to the hit. So the next `t` is at most
  `T` again. The travelled lengths only grow and stay below `T`, so they
  settle; the steps go to zero, so the field where they settle is zero.

Theorems:
* `the_signed_field_slope_is_at_most_one`
* `the_signed_field_slope_is_exactly_one_toward_a_nearest_point`
* `the_gradient_of_a_distance_field_has_length_one_off_the_set`
* `the_gradient_of_a_distance_field_is_zero_on_the_set`
* `a_full_step_against_the_gradient_lands_on_the_nearest_point`
* `a_sphere_traced_ray_never_passes_a_hit`
* `a_sphere_traced_ray_ends_on_the_first_hit`
-/
import Mathlib.Analysis.Calculus.FDeriv.Norm
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.Calculus.Gradient.Basic
import Mathlib.Topology.MetricSpace.ProperSpace
import «connection-to-the-shape-of-a-network».«network-slope».SignedDistance

namespace SquigglyLine

open scoped Gradient

/-! ### The sign costs no steepness -/

section SignedField

variable {Inputs : Type*} [NormedAddCommGroup Inputs] [NormedSpace ℝ Inputs]

/-- The signed field: the distance from a point of space to the line, positive
above the line and negative below.
Python: `sign(label - model(input)) * dist_to_line(model, (input, label))`. -/
noncomputable def GET_SIGNED_FIELD
    (model : Model Inputs)
    (ambient_point : Ambient Inputs) : ℝ :=
  (SignType.sign
      ((WithLp.ofLp ambient_point).2 - model (WithLp.ofLp ambient_point).1) : ℝ)
    * GET_DISTANCE_FIELD model ambient_point

/-- Where the height above the line is zero, the distance to the line is. -/
theorem the_field_is_zero_where_the_height_above_the_line_is_zero
    (model : Model Inputs)
    (ambient_point : Ambient Inputs)
    (height_is_zero :
      (WithLp.ofLp ambient_point).2 - model (WithLp.ofLp ambient_point).1 = 0) :
    let field_value := GET_DISTANCE_FIELD model ambient_point
    field_value = 0 := by
  intro field_value
  refine Metric.infDist_zero_of_mem ?_
  exact (data_point_is_on_the_line_exactly_when_label_is_output model
    (WithLp.ofLp ambient_point)).mpr (sub_eq_zero.mp height_is_zero)

/-- **The signed field never changes faster than one**, for a continuous
model, also across the line. -/
theorem the_signed_field_slope_is_at_most_one
    {model : Model Inputs}
    (model_is_continuous : Continuous model) :
    let signed_field := GET_SIGNED_FIELD model
    LipschitzWith 1 signed_field := by
  intro signed_field
  refine LipschitzWith.of_dist_le_mul fun point other => ?_
  rw [NNReal.coe_one, one_mul, Real.dist_eq]
  let height : Ambient Inputs → ℝ := fun ambient_point =>
    (WithLp.ofLp ambient_point).2 - model (WithLp.ofLp ambient_point).1
  have height_is_continuous : Continuous height :=
    (continuous_snd.comp (WithLp.prod_continuous_ofLp 2 Inputs ℝ)).sub
      (model_is_continuous.comp
        (continuous_fst.comp (WithLp.prod_continuous_ofLp 2 Inputs ℝ)))
  set field := GET_DISTANCE_FIELD model with field_def
  have field_nonneg : ∀ a, 0 ≤ field a := fun a => Metric.infDist_nonneg
  have field_changes : ∀ a b, |field a - field b| ≤ dist a b := by
    intro a b
    exact distance_field_changes_at_most_by_the_distance_moved model a b
  -- The case of opposite sides, or one end on the line: the path meets the line.
  have across : ∀ a b : Ambient Inputs, height a ≤ 0 → 0 ≤ height b →
      field a + field b ≤ dist a b := by
    intro a b a_below b_above
    let path : ℝ → Ambient Inputs := fun t => a + t • (b - a)
    have path_is_continuous : Continuous path :=
      continuous_const.add (continuous_id.smul continuous_const)
    have starts : path 0 = a := by simp [path]
    have ends : path 1 = b := by simp [path]
    obtain ⟨t, t_in_range, height_zero⟩ :=
      intermediate_value_Icc (zero_le_one' ℝ)
        (height_is_continuous.comp path_is_continuous).continuousOn
        (show (0 : ℝ) ∈ Set.Icc (height (path 0)) (height (path 1)) by
          rw [starts, ends]; exact ⟨a_below, b_above⟩)
    have field_zero : field (path t) = 0 :=
      the_field_is_zero_where_the_height_above_the_line_is_zero model (path t) height_zero
    have to_crossing : dist a (path t) = t * ‖b - a‖ := by
      rw [dist_eq_norm, show a - path t = -(t • (b - a)) by simp [path], norm_neg,
        norm_smul, Real.norm_eq_abs, abs_of_nonneg t_in_range.1]
    have from_crossing : dist b (path t) = (1 - t) * ‖b - a‖ := by
      rw [dist_eq_norm, show b - path t = (1 - t) • (b - a) by
          simp only [path, sub_smul, one_smul]; abel,
        norm_smul, Real.norm_eq_abs, abs_of_nonneg (by linarith [t_in_range.2])]
    have first := (abs_le.mp (field_changes a (path t))).2
    have second := (abs_le.mp (field_changes b (path t))).2
    have whole : dist a b = ‖b - a‖ := by rw [dist_comm, dist_eq_norm]
    rw [field_zero] at first second
    rw [to_crossing] at first
    rw [from_crossing] at second
    rw [whole]
    linarith
  have signed_value : ∀ a, signed_field a = (SignType.sign (height a) : ℝ) * field a :=
    fun a => rfl
  have value_above : ∀ a, 0 ≤ height a → signed_field a = field a := by
    intro a above
    rcases eq_or_lt_of_le above with zero | positive
    · have field_zero : field a = 0 :=
        the_field_is_zero_where_the_height_above_the_line_is_zero model a zero.symm
      rw [signed_value, field_zero, mul_zero]
    · rw [signed_value, sign_pos positive]
      simp
  have value_below : ∀ a, height a ≤ 0 → signed_field a = -field a := by
    intro a below
    rcases eq_or_lt_of_le below with zero | negative
    · have field_zero : field a = 0 :=
        the_field_is_zero_where_the_height_above_the_line_is_zero model a zero
      rw [signed_value, field_zero, mul_zero, neg_zero]
    · rw [signed_value, sign_neg negative]
      simp
  rcases le_total 0 (height point) with point_above | point_below
  <;> rcases le_total 0 (height other) with other_above | other_below
  · rw [value_above _ point_above, value_above _ other_above]
    exact field_changes point other
  · rw [value_above _ point_above, value_below _ other_below, sub_neg_eq_add,
      abs_of_nonneg (add_nonneg (field_nonneg _) (field_nonneg _)), add_comm, dist_comm]
    exact across other point other_below point_above
  · rw [value_below _ point_below, value_above _ other_above,
      show -field point - field other = -(field point + field other) by ring, abs_neg,
      abs_of_nonneg (add_nonneg (field_nonneg _) (field_nonneg _))]
    exact across point other point_below other_above
  · rw [value_below _ point_below, value_below _ other_below, neg_sub_neg, abs_sub_comm]
    exact field_changes point other

/-- **And it does change at rate one**: from a point to a nearest point of the
line the signed field changes by exactly the distance between them, so no
slope limit below one holds once a point is off the line. -/
theorem the_signed_field_slope_is_exactly_one_toward_a_nearest_point
    (model : Model Inputs)
    (point nearest : Ambient Inputs)
    (nearest_is_on_the_line : nearest ∈ GET_GRAPH model)
    (nearest_is_nearest : GET_DISTANCE_FIELD model point = dist point nearest)
    (point_is_off_the_line :
      (WithLp.ofLp point).2 - model (WithLp.ofLp point).1 ≠ 0) :
    let change := |GET_SIGNED_FIELD model point - GET_SIGNED_FIELD model nearest|
    change = dist point nearest := by
  intro change
  have on_line : (WithLp.ofLp nearest).2 = model (WithLp.ofLp nearest).1 :=
    (data_point_is_on_the_line_exactly_when_label_is_output model
      (WithLp.ofLp nearest)).mp nearest_is_on_the_line
  have nearest_value : GET_SIGNED_FIELD model nearest = 0 := by
    unfold GET_SIGNED_FIELD
    rw [on_line, sub_self]
    simp
  have size_of_sign :
      |(SignType.sign ((WithLp.ofLp point).2 - model (WithLp.ofLp point).1) : ℝ)| = 1 := by
    rcases lt_or_gt_of_ne point_is_off_the_line with below | above
    · rw [sign_neg below]
      simp
    · rw [sign_pos above]
      simp
  show |GET_SIGNED_FIELD model point - GET_SIGNED_FIELD model nearest| = dist point nearest
  rw [nearest_value, sub_zero, GET_SIGNED_FIELD, abs_mul, size_of_sign, one_mul,
    nearest_is_nearest, abs_of_nonneg dist_nonneg]

end SignedField

/-! ### The gradient and the full step -/

section Gradient

variable {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
  [CompleteSpace Space]

/-- Toward a nearest point the derivative of the distance field is minus the
distance walked. -/
theorem the_derivative_toward_a_nearest_point_is_minus_the_distance
    {surface : Set Space}
    {point nearest : Space}
    (nearest_is_on_the_surface : nearest ∈ surface)
    (nearest_is_nearest : Metric.infDist point surface = dist point nearest)
    (field_is_differentiable :
      DifferentiableAt ℝ (fun x => Metric.infDist x surface) point) :
    let derivative := fderiv ℝ (fun x => Metric.infDist x surface) point
    let direction := nearest - point
    derivative direction = -‖direction‖ := by
  intro derivative direction
  let along : ℝ → ℝ := fun t => Metric.infDist (point + t • direction) surface
  have length : dist point nearest = ‖direction‖ := by rw [dist_comm, dist_eq_norm]
  have falls : ∀ t ∈ Set.Icc (0 : ℝ) 1, along t = (1 - t) * ‖direction‖ := by
    intro t t_in_range
    have moved : dist point (point + t • direction) = t * ‖direction‖ := by
      rw [dist_self_add_right, norm_smul, Real.norm_eq_abs, abs_of_nonneg t_in_range.1]
    have remaining : dist (point + t • direction) nearest = (1 - t) * ‖direction‖ := by
      rw [dist_comm, dist_eq_norm,
        show nearest - (point + t • direction) = (1 - t) • direction by
          simp only [direction, sub_smul, one_smul]; abel,
        norm_smul, Real.norm_eq_abs, abs_of_nonneg (by linarith [t_in_range.2])]
    refine le_antisymm ?_ ?_
    · exact (Metric.infDist_le_dist_of_mem nearest_is_on_the_surface).trans_eq remaining
    · have lower := Metric.infDist_le_infDist_add_dist
        (s := surface) (x := point) (y := point + t • direction)
      rw [nearest_is_nearest, length, moved] at lower
      show (1 - t) * ‖direction‖ ≤ Metric.infDist (point + t • direction) surface
      linarith
  have line_derivative : HasDerivAt (fun t : ℝ => point + t • direction) direction 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const direction).const_add point
  have field_derivative :
      HasFDerivAt (fun x => Metric.infDist x surface) derivative
        (point + (0 : ℝ) • direction) := by
    rw [zero_smul, add_zero]
    exact field_is_differentiable.hasFDerivAt
  have chain : HasDerivAt along (derivative direction) 0 :=
    HasFDerivAt.comp_hasDerivAt (l := fun x => Metric.infDist x surface)
      (f := fun t : ℝ => point + t • direction) (0 : ℝ) field_derivative line_derivative
  have straight :
      HasDerivWithinAt along (-‖direction‖) (Set.Icc (0 : ℝ) 1) 0 := by
    have formula : HasDerivAt (fun t : ℝ => (1 - t) * ‖direction‖) (-‖direction‖) 0 := by
      simpa using ((hasDerivAt_id (0 : ℝ)).const_sub 1).mul_const ‖direction‖
    exact formula.hasDerivWithinAt.congr falls (falls 0 (by simp))
  have unique : UniqueDiffWithinAt ℝ (Set.Icc (0 : ℝ) 1) 0 :=
    uniqueDiffOn_Icc zero_lt_one 0 (by simp)
  exact unique.eq_deriv _ chain.hasDerivWithinAt straight

/-- **The gradient of a distance field has length one** wherever the field has
a gradient off a closed set. -/
theorem the_gradient_of_a_distance_field_has_length_one_off_the_set
    [ProperSpace Space]
    {surface : Set Space}
    (surface_is_closed : IsClosed surface)
    (surface_is_not_empty : surface.Nonempty)
    {point : Space}
    (point_is_off_the_surface : point ∉ surface)
    (field_is_differentiable :
      DifferentiableAt ℝ (fun x => Metric.infDist x surface) point) :
    let steepness := ‖∇ (fun x => Metric.infDist x surface) point‖
    steepness = 1 := by
  intro steepness
  obtain ⟨nearest, on_surface, nearest_distance⟩ :=
    surface_is_closed.exists_infDist_eq_dist surface_is_not_empty point
  set derivative := fderiv ℝ (fun x => Metric.infDist x surface) point with derivative_def
  have gradient_length : steepness = ‖derivative‖ := by
    show ‖(InnerProductSpace.toDual ℝ Space).symm derivative‖ = ‖derivative‖
    exact LinearIsometryEquiv.norm_map _ _
  have at_most_one : ‖derivative‖ ≤ 1 := by
    have bound := norm_fderiv_le_of_lipschitz ℝ (x₀ := point)
      (Metric.lipschitz_infDist_pt surface)
    rwa [NNReal.coe_one] at bound
  have walk : derivative (nearest - point) = -‖nearest - point‖ :=
    the_derivative_toward_a_nearest_point_is_minus_the_distance on_surface nearest_distance
      field_is_differentiable
  have walk_length_pos : 0 < ‖nearest - point‖ := by
    refine norm_pos_iff.mpr (sub_ne_zero.mpr fun same => point_is_off_the_surface ?_)
    exact same ▸ on_surface
  have at_least_one : 1 ≤ ‖derivative‖ := by
    have bound := derivative.le_opNorm (nearest - point)
    rw [walk, norm_neg, norm_norm] at bound
    exact le_of_mul_le_mul_right (by rwa [one_mul]) walk_length_pos
  rw [gradient_length]
  exact le_antisymm at_most_one at_least_one

omit [CompleteSpace Space] in
/-- **On the set itself a gradient, if there is one, is zero**: the field is at
its smallest there. So "length one" holds only off the set. -/
theorem the_gradient_of_a_distance_field_is_zero_on_the_set
    {surface : Set Space}
    {point : Space}
    (point_is_on_the_surface : point ∈ surface) :
    let derivative := fderiv ℝ (fun x => Metric.infDist x surface) point
    derivative = 0 := by
  intro derivative
  refine IsLocalMin.fderiv_eq_zero (Filter.Eventually.of_forall fun x => ?_)
  show Metric.infDist point surface ≤ Metric.infDist x surface
  rw [Metric.infDist_zero_of_mem point_is_on_the_surface]
  exact Metric.infDist_nonneg

/-- **A full step lands on the set.** Walking the field's value against the
gradient, from a point off the set, arrives at every nearest point of the set
(so there is only one). -/
theorem a_full_step_against_the_gradient_lands_on_the_nearest_point
    {surface : Set Space}
    {point nearest : Space}
    (nearest_is_on_the_surface : nearest ∈ surface)
    (nearest_is_nearest : Metric.infDist point surface = dist point nearest)
    (point_is_not_the_nearest : point ≠ nearest)
    (field_is_differentiable :
      DifferentiableAt ℝ (fun x => Metric.infDist x surface) point) :
    let gradient_at_point := ∇ (fun x => Metric.infDist x surface) point
    let landing_point := point - Metric.infDist point surface • gradient_at_point
    landing_point = nearest := by
  intro gradient_at_point landing_point
  set direction := nearest - point with direction_def
  have direction_length_pos : 0 < ‖direction‖ :=
    norm_pos_iff.mpr (sub_ne_zero.mpr point_is_not_the_nearest.symm)
  have walk :
      inner ℝ gradient_at_point direction = -‖direction‖ := by
    show inner ℝ ((InnerProductSpace.toDual ℝ Space).symm
      (fderiv ℝ (fun x => Metric.infDist x surface) point)) direction = -‖direction‖
    rw [InnerProductSpace.toDual_symm_apply]
    exact the_derivative_toward_a_nearest_point_is_minus_the_distance
      nearest_is_on_the_surface nearest_is_nearest field_is_differentiable
  have at_most_one : ‖gradient_at_point‖ ≤ 1 := by
    show ‖(InnerProductSpace.toDual ℝ Space).symm
      (fderiv ℝ (fun x => Metric.infDist x surface) point)‖ ≤ 1
    rw [LinearIsometryEquiv.norm_map]
    have bound := norm_fderiv_le_of_lipschitz ℝ (x₀ := point)
      (Metric.lipschitz_infDist_pt surface)
    rwa [NNReal.coe_one] at bound
  let unit := ‖direction‖⁻¹ • direction
  have unit_length : ‖unit‖ = 1 := by
    rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ direction_length_pos.ne']
  have overlap : inner ℝ gradient_at_point unit = -1 := by
    rw [real_inner_smul_right, walk]
    field_simp
  have sum_is_zero : gradient_at_point + unit = 0 := by
    have square : ‖gradient_at_point + unit‖ ^ 2 ≤ 0 := by
      rw [norm_add_sq_real, overlap, unit_length]
      nlinarith [norm_nonneg gradient_at_point]
    exact norm_eq_zero.mp
      ((pow_eq_zero_iff two_ne_zero).mp (le_antisymm square (sq_nonneg _)))
  have gradient_is : gradient_at_point = -unit := eq_neg_of_add_eq_zero_left sum_is_zero
  have walked : Metric.infDist point surface = ‖direction‖ := by
    rw [nearest_is_nearest, dist_comm, dist_eq_norm]
  show point - Metric.infDist point surface • gradient_at_point = nearest
  rw [walked, gradient_is, smul_neg, sub_neg_eq_add, smul_smul,
    mul_inv_cancel₀ direction_length_pos.ne', one_smul, direction_def]
  abel

end Gradient

/-! ### The whole trace -/

section Trace

variable {Points : Type*} [PseudoMetricSpace Points]

/-- **A sphere-traced ray never passes a hit.** The ray moves at most one unit
per unit of length, each step is the field's value, and `hit` is any length at
which the ray is on the surface. -/
theorem a_sphere_traced_ray_never_passes_a_hit
    {surface : Set Points}
    {ray : ℝ → Points}
    (ray_has_unit_speed : LipschitzWith 1 ray)
    {travelled : ℕ → ℝ}
    (starts_at_zero : travelled 0 = 0)
    (steps_by_the_field : ∀ n,
      travelled (n + 1) = travelled n + Metric.infDist (ray (travelled n)) surface)
    {hit : ℝ}
    (hit_is_ahead : 0 ≤ hit)
    (ray_hits : ray hit ∈ surface) :
    ∀ n, travelled n ≤ hit := by
  intro n
  induction n with
  | zero => rw [starts_at_zero]; exact hit_is_ahead
  | succ n behind =>
    have field_le : Metric.infDist (ray (travelled n)) surface ≤ hit - travelled n := by
      refine (Metric.infDist_le_dist_of_mem ray_hits).trans ?_
      refine (ray_has_unit_speed.dist_le_mul _ _).trans_eq ?_
      rw [NNReal.coe_one, one_mul, Real.dist_eq, abs_sub_comm, abs_of_nonneg (by linarith)]
    rw [steps_by_the_field]
    linarith

/-- **And it ends on the first hit.** If the ray hits a closed surface at all,
the travelled lengths settle at a length where the ray is on the surface, and
no hit comes before it. -/
theorem a_sphere_traced_ray_ends_on_the_first_hit
    {surface : Set Points}
    (surface_is_closed : IsClosed surface)
    {ray : ℝ → Points}
    (ray_has_unit_speed : LipschitzWith 1 ray)
    {travelled : ℕ → ℝ}
    (starts_at_zero : travelled 0 = 0)
    (steps_by_the_field : ∀ n,
      travelled (n + 1) = travelled n + Metric.infDist (ray (travelled n)) surface)
    {some_hit : ℝ}
    (hit_is_ahead : 0 ≤ some_hit)
    (ray_hits : ray some_hit ∈ surface) :
    ∃ first_hit,
      Filter.Tendsto travelled Filter.atTop (nhds first_hit)
        ∧ ray first_hit ∈ surface
        ∧ ∀ hit, 0 ≤ hit → ray hit ∈ surface → first_hit ≤ hit := by
  have below : ∀ hit, 0 ≤ hit → ray hit ∈ surface → ∀ n, travelled n ≤ hit :=
    fun hit ahead hits =>
      a_sphere_traced_ray_never_passes_a_hit ray_has_unit_speed starts_at_zero
        steps_by_the_field ahead hits
  have grows : Monotone travelled := monotone_nat_of_le_succ fun n => by
    rw [steps_by_the_field]
    exact le_add_of_nonneg_right Metric.infDist_nonneg
  have bounded : BddAbove (Set.range travelled) :=
    ⟨some_hit, by rintro _ ⟨n, rfl⟩; exact below some_hit hit_is_ahead ray_hits n⟩
  have settles := tendsto_atTop_ciSup grows bounded
  set first_hit := ⨆ n, travelled n
  have steps_vanish :
      Filter.Tendsto (fun n => travelled (n + 1) - travelled n) Filter.atTop (nhds 0) := by
    simpa using (settles.comp (Filter.tendsto_add_atTop_nat 1)).sub settles
  have field_settles :
      Filter.Tendsto (fun n => Metric.infDist (ray (travelled n)) surface) Filter.atTop
        (nhds (Metric.infDist (ray first_hit) surface)) :=
    (((Metric.continuous_infDist_pt surface).comp
      ray_has_unit_speed.continuous).tendsto first_hit).comp settles
  have field_is_zero : Metric.infDist (ray first_hit) surface = 0 := by
    refine tendsto_nhds_unique field_settles (steps_vanish.congr fun n => ?_)
    rw [steps_by_the_field]
    ring
  refine ⟨first_hit, settles,
    (surface_is_closed.mem_iff_infDist_zero ⟨_, ray_hits⟩).mpr field_is_zero,
    fun hit ahead hits => ?_⟩
  exact ciSup_le (below hit ahead hits)

end Trace

end SquigglyLine
