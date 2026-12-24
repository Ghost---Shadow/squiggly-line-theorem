/-
The hyper egg carton with no dominant term: closer, in distribution.

`HyperEggCartonTheorem.lean` proves "closer" for every draw when one term is
larger than all the others together. Without such a term a draw can cancel,
and no band is reached by every draw. This file proves what is still true for
any amplitudes and any number of inputs: the share of the draws that reach a
label within a distance is the same at every point, and squeezing by a factor
divides that distance by the factor and leaves the share unchanged. So the
whole distribution of the distance to a label is divided by the squeeze.

The plain English is in `book/connection-to-egg-cartons/hyper-egg-carton-reach/README.md`.

Definitions:

| Name                    | Meaning                                              |
|-------------------------|------------------------------------------------------|
| `GET_PHASES_THAT_REACH` | the draws whose surface takes a label within a reach |

Theorems: `moving_the_point_shifts_the_phases`,
`phases_that_reach_from_a_moved_point`,
`share_of_draws_that_reach_is_the_same_at_every_point`,
`phases_that_reach_after_a_squeeze`,
`squeezing_divides_the_reach_and_keeps_the_share`.
-/
import «connection-to-egg-cartons».«the-egg-carton».HyperEggCartonTheorem

namespace SquigglyLine

open MeasureTheory Real

variable {Term Axis : Type} [Fintype Term] [Fintype Axis]

/-- The draws of the phases for which the surface takes the value `label`
somewhere within `reach` of `point`.
Python: `{phases for phases in draws
if any(value(phases, other) == label for other in ball(point, reach))}`. -/
def GET_PHASES_THAT_REACH
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (point : Axis → ℝ)
    (reach label : ℝ) : Set (HyperPhases Term Axis) :=
  {phases | ∃ other_point : Axis → ℝ,
    dist point other_point ≤ reach
      ∧ GET_HYPER_EGG_CARTON_VALUE amplitude frequency phases other_point
        = label}

/-- Moving the point by an offset is the same as adding
`frequency * offset` to every phase. -/
theorem moving_the_point_shifts_the_phases
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (phases : HyperPhases Term Axis)
    (point offset : Axis → ℝ) :
    let shift : HyperPhases Term Axis :=
      fun term axis => ↑(frequency term axis * offset axis)
    let value_at_moved_point :=
      GET_HYPER_EGG_CARTON_VALUE amplitude frequency phases (point + offset)
    let value_with_shifted_phases :=
      GET_HYPER_EGG_CARTON_VALUE amplitude frequency (shift + phases) point
    value_at_moved_point = value_with_shifted_phases := by
  intro shift value_at_moved_point value_with_shifted_phases
  simp only [value_at_moved_point, value_with_shifted_phases]
  unfold GET_HYPER_EGG_CARTON_VALUE
  refine Finset.sum_congr rfl fun term _ => ?_
  congr 1
  refine Finset.prod_congr rfl fun axis _ => ?_
  congr 1
  simp only [Pi.add_apply, shift, mul_add]
  rw [QuotientAddGroup.mk_add]
  abel

/-- The draws that reach a label from a moved point are the draws whose
shifted phases reach it from the point itself. -/
theorem phases_that_reach_from_a_moved_point
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (point offset : Axis → ℝ)
    (reach label : ℝ) :
    let shift : HyperPhases Term Axis :=
      fun term axis => ↑(frequency term axis * offset axis)
    let draws_from_moved_point :=
      GET_PHASES_THAT_REACH amplitude frequency (point + offset) reach label
    let draws_whose_shift_reaches :=
      (fun phases => shift + phases) ⁻¹'
        GET_PHASES_THAT_REACH amplitude frequency point reach label
    draws_from_moved_point = draws_whose_shift_reaches := by
  intro shift draws_from_moved_point draws_whose_shift_reaches
  simp only [draws_from_moved_point, draws_whose_shift_reaches]
  ext phases
  constructor
  · rintro ⟨other_point, is_near, hits_the_label⟩
    refine ⟨other_point - offset, ?_, ?_⟩
    · have same_distance :
          dist point (other_point - offset)
            = dist (point + offset) other_point := by
        rw [← dist_add_right point (other_point - offset) offset,
          sub_add_cancel]
      rw [same_distance]
      exact is_near
    · have moved := moving_the_point_shifts_the_phases amplitude frequency
        phases (other_point - offset) offset
      simp only [sub_add_cancel] at moved
      rw [← moved]
      exact hits_the_label
  · rintro ⟨other_point, is_near, hits_the_label⟩
    refine ⟨other_point + offset, ?_, ?_⟩
    · rw [dist_add_right]
      exact is_near
    · have moved := moving_the_point_shifts_the_phases amplitude frequency
        phases other_point offset
      simp only at moved
      rw [moved]
      exact hits_the_label

/-- **The share of draws that reach a label is the same at every point.** -/
theorem share_of_draws_that_reach_is_the_same_at_every_point
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (point other_point : Axis → ℝ)
    (reach label : ℝ) :
    let uniform_phases :=
      (MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency).prior
    let share_at_other_point :=
      uniform_phases
        (GET_PHASES_THAT_REACH amplitude frequency other_point reach label)
    let share_at_point :=
      uniform_phases
        (GET_PHASES_THAT_REACH amplitude frequency point reach label)
    share_at_other_point = share_at_point := by
  intro uniform_phases share_at_other_point share_at_point
  simp only [share_at_other_point, share_at_point, uniform_phases]
  have other_point_is_moved : other_point = point + (other_point - point) := by
    abel
  rw [other_point_is_moved, phases_that_reach_from_a_moved_point]
  show (Measure.pi fun _ : Term =>
      Measure.pi fun _ : Axis => AddCircle.haarAddCircle) _ = _
  have product_is_invariant :=
    Measure.pi.isAddLeftInvariant fun _ : Term =>
      (Measure.pi fun _ : Axis => AddCircle.haarAddCircle :
        Measure (Axis → CirclePoint))
  exact measure_preimage_add _ _ _

/-- The draws for which the squeezed surface reaches a label within
`reach / squeeze_factor` of a point are the draws for which the plain surface
reaches it within `reach` of the point scaled by the squeeze. -/
theorem phases_that_reach_after_a_squeeze
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (point : Axis → ℝ)
    (reach label : ℝ)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor) :
    let draws_after_squeeze :=
      GET_PHASES_THAT_REACH amplitude
        (fun term axis => squeeze_factor * frequency term axis)
        point (reach / squeeze_factor) label
    let draws_at_scaled_point :=
      GET_PHASES_THAT_REACH amplitude frequency
        (squeeze_factor • point) reach label
    draws_after_squeeze = draws_at_scaled_point := by
  intro draws_after_squeeze draws_at_scaled_point
  simp only [draws_after_squeeze, draws_at_scaled_point]
  have squeezed_value : ∀ (phases : HyperPhases Term Axis) (place : Axis → ℝ),
      GET_HYPER_EGG_CARTON_VALUE amplitude
          (fun term axis => squeeze_factor * frequency term axis) phases place
        = GET_HYPER_EGG_CARTON_VALUE amplitude frequency phases
          (squeeze_factor • place) := by
    intro phases place
    simp [GET_HYPER_EGG_CARTON_VALUE, mul_assoc, mul_left_comm]
  have scaled_distance : ∀ place other_place : Axis → ℝ,
      dist (squeeze_factor • place) (squeeze_factor • other_place)
        = squeeze_factor * dist place other_place := by
    intro place other_place
    rw [dist_smul₀, Real.norm_eq_abs, abs_of_pos squeeze_pos]
  ext phases
  constructor
  · rintro ⟨other_point, is_near, hits_the_label⟩
    refine ⟨squeeze_factor • other_point, ?_, ?_⟩
    · rw [scaled_distance]
      have times_squeeze_is_within_reach :=
        (le_div_iff₀ squeeze_pos).mp is_near
      linarith
    · rw [← squeezed_value]
      exact hits_the_label
  · rintro ⟨other_point, is_near, hits_the_label⟩
    have other_point_is_scaled :
        squeeze_factor • (squeeze_factor⁻¹ • other_point) = other_point := by
      rw [smul_smul, mul_inv_cancel₀ squeeze_pos.ne', one_smul]
    refine ⟨squeeze_factor⁻¹ • other_point, ?_, ?_⟩
    · rw [le_div_iff₀ squeeze_pos, mul_comm, ← scaled_distance,
        other_point_is_scaled]
      exact is_near
    · rw [squeezed_value, other_point_is_scaled]
      exact hits_the_label

/-- **Closer, in distribution, with no dominant term.** For any amplitudes and
any number of inputs: the share of the draws for which the squeezed surface
reaches a label within `reach / squeeze_factor` of a point equals the share
for which the plain surface reaches it within `reach` of the same point. -/
theorem squeezing_divides_the_reach_and_keeps_the_share
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (point : Axis → ℝ)
    (reach label : ℝ)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor) :
    let plain_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency
    let squeezed_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude
      (fun term axis => squeeze_factor * frequency term axis)
    let squeezed_share :=
      squeezed_carton.prior
        (GET_PHASES_THAT_REACH amplitude
          (fun term axis => squeeze_factor * frequency term axis)
          point (reach / squeeze_factor) label)
    let plain_share :=
      plain_carton.prior
        (GET_PHASES_THAT_REACH amplitude frequency point reach label)
    squeezed_share = plain_share := by
  intro plain_carton squeezed_carton squeezed_share plain_share
  simp only [squeezed_share, plain_share, plain_carton, squeezed_carton]
  rw [phases_that_reach_after_a_squeeze amplitude frequency point reach label
    squeeze_pos]
  exact share_of_draws_that_reach_is_the_same_at_every_point amplitude
    frequency point (squeeze_factor • point) reach label

end SquigglyLine
