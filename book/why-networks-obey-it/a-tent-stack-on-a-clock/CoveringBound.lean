/-
No set of `n` points can be near to everything.

A model on a clock of `n` places is read at `n` inputs only, so its curve is
`n` points of the plane, whatever the squeeze. Draw a target uniformly from a
region of area one, such as the unit square. Its mean distance to the nearest
of the `n` points is at least `2 / (3 × √(PI × n))`, about `0.376 / √n`
(a covering bound).

**The proof in plain English.** The part of the plane within `radius` of the
points is at most `n` discs, so its area is at most `n × PI × radius²`. The
region has area one, so the chance that the target is further than `radius`
from every point is at least `1 − n × PI × radius²`. The mean of a distance
that is never negative is the integral, over `radius`, of the chance of being
further than `radius`. Integrate only up to `radius = 1 / √(n × PI)`, where
the lower bound on the chance reaches zero. The integral is two thirds of that
radius.
-/
import Mathlib.MeasureTheory.Integral.Layercake
import Mathlib.MeasureTheory.Measure.Lebesgue.VolumeOfBalls
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

namespace TentClock

open MeasureTheory Set

/-- The plane: an input and an output. -/
abbrev Plane := EuclideanSpace ℝ (Fin 2)

/-- The distance from `target` to the nearest of the points of the model.

    Python: `min(dist(target, point) for point in points)` -/
noncomputable def GET_DISTANCE_TO_THE_NEAREST_POINT {count : ℕ} [NeZero count]
    (points : Fin count → Plane) (target : Plane) : ℝ :=
  Finset.univ.inf' Finset.univ_nonempty (fun i => dist target (points i))

/-- **The mean distance from a target to the nearest of `count` points is at
least `2 / (3 × √(PI × count))`**, for a target drawn uniformly from any
bounded region of area one. -/
theorem the_mean_distance_to_the_nearest_of_the_points_is_at_least_two_over_three_root_pi_count
    {count : ℕ} [NeZero count]
    (points : Fin count → Plane)
    (region : Set Plane)
    (the_region_has_area_one : volume region = 1)
    (the_region_is_bounded : Bornology.IsBounded region) :
    let mean_distance := ∫ target in region, GET_DISTANCE_TO_THE_NEAREST_POINT points target
    let bound := 2 / (3 * √(Real.pi * count))
    bound ≤ mean_distance := by
  intro mean_distance bound
  set nearest := GET_DISTANCE_TO_THE_NEAREST_POINT points with nearest_def
  set furthest_radius := (√(Real.pi * count))⁻¹ with radius_def
  have count_pos : (0 : ℝ) < count := by
    exact_mod_cast Nat.pos_of_ne_zero (NeZero.ne count)
  have radius_pos : 0 < furthest_radius := by
    have := Real.pi_pos
    positivity
  have radius_squared : Real.pi * count * furthest_radius ^ 2 = 1 := by
    have := Real.pi_pos
    rw [radius_def, inv_pow, Real.sq_sqrt (by positivity)]
    field_simp
  have nearest_is_continuous : Continuous nearest := by
    rw [nearest_def]
    exact Continuous.finset_inf'_apply _ (fun i _ => continuous_id.dist continuous_const)
  have nearest_is_not_negative : ∀ target, 0 ≤ nearest target := fun target =>
    Finset.le_inf' _ _ (fun i _ => dist_nonneg)
  have is_probability : IsProbabilityMeasure (volume.restrict region) :=
    ⟨by rw [Measure.restrict_apply_univ, the_region_has_area_one]⟩
  have nearest_is_integrable : IntegrableOn nearest region :=
    (nearest_is_continuous.continuousOn.integrableOn_compact
      the_region_is_bounded.isCompact_closure).mono_set subset_closure
  -- The part of the region within `radius` of a point is at most `count` discs.
  have near_is_small : ∀ radius : ℝ, 0 ≤ radius →
      (volume.restrict region).real {target | nearest target ≤ radius}
        ≤ count * (Real.pi * radius ^ 2) := by
    intro radius radius_nonneg
    have inside_the_discs : {target | nearest target ≤ radius}
        ⊆ ⋃ i, Metric.closedBall (points i) radius := by
      intro target target_is_near
      obtain ⟨i, _, is_the_nearest⟩ := Finset.exists_mem_eq_inf' Finset.univ_nonempty
        (fun i => dist target (points i))
      refine mem_iUnion.mpr ⟨i, ?_⟩
      rw [Metric.mem_closedBall, ← is_the_nearest]
      exact target_is_near
    have one_disc : ∀ i, volume (Metric.closedBall (points i) radius)
        = ENNReal.ofReal (Real.pi * radius ^ 2) := by
      intro i
      rw [EuclideanSpace.volume_closedBall_fin_two, ← ENNReal.ofReal_pow radius_nonneg,
        ← ENNReal.ofReal_mul (sq_nonneg _), mul_comm]
    have measured : (volume.restrict region) {target | nearest target ≤ radius}
        ≤ ENNReal.ofReal (count * (Real.pi * radius ^ 2)) := by
      calc (volume.restrict region) {target | nearest target ≤ radius}
          ≤ volume (⋃ i, Metric.closedBall (points i) radius) :=
            (Measure.restrict_apply_le _ _).trans (measure_mono inside_the_discs)
        _ ≤ ∑ i, volume (Metric.closedBall (points i) radius) :=
            measure_iUnion_fintype_le _ _
        _ = ENNReal.ofReal (count * (Real.pi * radius ^ 2)) := by
            simp only [one_disc, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
              nsmul_eq_mul]
            rw [ENNReal.ofReal_mul (Nat.cast_nonneg _), ENNReal.ofReal_natCast]
    exact ENNReal.toReal_le_of_le_ofReal
      (by have := Real.pi_pos; positivity) measured
  have far_is_likely : ∀ radius : ℝ, 0 ≤ radius →
      1 - count * (Real.pi * radius ^ 2)
        ≤ (volume.restrict region).real {target | radius < nearest target} := by
    intro radius radius_nonneg
    have the_rest : {target | radius < nearest target}
        = {target | nearest target ≤ radius}ᶜ := by
      ext target
      simp
    rw [the_rest, probReal_compl_eq_one_sub
      (measurableSet_le nearest_is_continuous.measurable measurable_const)]
    linarith [near_is_small radius radius_nonneg]
  -- The mean is the integral of the chance of being further than `radius`.
  have layers : mean_distance
      = ∫ radius in Ioi (0 : ℝ),
          (volume.restrict region).real {target | radius < nearest target} :=
    Integrable.integral_eq_integral_meas_lt nearest_is_integrable
      (Filter.Eventually.of_forall nearest_is_not_negative)
  have chance_is_integrable : IntegrableOn
      (fun radius => (volume.restrict region).real {target | radius < nearest target})
      (Ioi (0 : ℝ)) := by
    obtain ⟨largest, is_largest⟩ := the_region_is_bounded.isCompact_closure.exists_bound_of_continuousOn
      nearest_is_continuous.continuousOn
    have antitone : Antitone
        (fun radius => (volume.restrict region).real {target | radius < nearest target}) :=
      fun a b a_le_b => measureReal_mono (fun target far => lt_of_le_of_lt a_le_b far)
    have nothing_is_that_far : ∀ radius, largest < radius →
        (volume.restrict region).real {target | radius < nearest target} = 0 := by
      intro radius beyond
      have none : (volume.restrict region) {target | radius < nearest target} = 0 := by
        rw [Measure.restrict_apply
          (measurableSet_lt measurable_const nearest_is_continuous.measurable)]
        refine measure_mono_null (t := ∅) ?_ measure_empty
        rintro target ⟨far, inside⟩
        have close := is_largest target (subset_closure inside)
        rw [Real.norm_of_nonneg (nearest_is_not_negative target)] at close
        exact absurd (lt_of_lt_of_le (lt_of_lt_of_le beyond far.le) close) (lt_irrefl _)
      rw [measureReal_def, none, ENNReal.toReal_zero]
    have on_the_near_part : IntegrableOn
        (fun radius => (volume.restrict region).real {target | radius < nearest target})
        (Ioc 0 (max largest 0)) :=
      (antitone.locallyIntegrable.integrableOn_isCompact isCompact_Icc).mono_set Ioc_subset_Icc_self
    have on_the_far_part : IntegrableOn
        (fun radius => (volume.restrict region).real {target | radius < nearest target})
        (Ioi (max largest 0)) := by
      refine integrableOn_zero.congr_fun (fun radius beyond => ?_) measurableSet_Ioi
      exact (nothing_is_that_far radius (lt_of_le_of_lt (le_max_left _ _) beyond)).symm
    rw [← Ioc_union_Ioi_eq_Ioi (le_max_right largest 0)]
    exact on_the_near_part.union on_the_far_part
  have the_integral_of_the_lower_bound :
      ∫ radius in Ioc 0 furthest_radius, (1 - count * (Real.pi * radius ^ 2)) = bound := by
    rw [← intervalIntegral.integral_of_le radius_pos.le,
      intervalIntegral.integral_sub intervalIntegrable_const
        ((by fun_prop : Continuous fun radius : ℝ => (count : ℝ) * (Real.pi * radius ^ 2)).intervalIntegrable _ _),
      intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul, integral_pow,
      intervalIntegral.integral_const]
    have two_thirds : furthest_radius - 0 - count * (Real.pi * ((furthest_radius ^ 3 - 0) / 3))
        = 2 / 3 * furthest_radius := by
      linear_combination (-(furthest_radius / 3)) * radius_squared
    simp only [smul_eq_mul, mul_one]
    norm_num only
    rw [sub_zero] at two_thirds
    simp only [bound]
    rw [show (2 : ℝ) / (3 * √(Real.pi * count)) = 2 / 3 * furthest_radius by
      rw [radius_def]; ring]
    linear_combination two_thirds
  calc bound = ∫ radius in Ioc 0 furthest_radius, (1 - count * (Real.pi * radius ^ 2)) :=
        the_integral_of_the_lower_bound.symm
    _ ≤ ∫ radius in Ioc 0 furthest_radius,
          (volume.restrict region).real {target | radius < nearest target} :=
        setIntegral_mono_on
          ((by fun_prop : Continuous fun radius : ℝ => 1 - (count : ℝ) * (Real.pi * radius ^ 2)).integrableOn_Ioc)
          (chance_is_integrable.mono_set Ioc_subset_Ioi_self) measurableSet_Ioc
          (fun radius inside => far_is_likely radius inside.1.le)
    _ ≤ ∫ radius in Ioi (0 : ℝ),
          (volume.restrict region).real {target | radius < nearest target} :=
        setIntegral_mono_set chance_is_integrable
          (Filter.Eventually.of_forall fun _ => measureReal_nonneg)
          (Filter.Eventually.of_forall Ioc_subset_Ioi_self)
    _ = mean_distance := layers.symm

end TentClock

end SquigglyLine
