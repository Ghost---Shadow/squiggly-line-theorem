/-
The hyper egg carton: the egg carton of `EggCarton.lean` with any finite set
of inputs, called axes. Each term is a product of one wave per axis, and the
phases are drawn independently and uniformly on the circle.

    z(point) = sum over term of
        amplitude[term] * product over axis of
            sin(frequency[term][axis] * point[axis] + phase[term][axis])

With two axes this is the egg carton. The distance between two points is the
largest distance along one axis.

The plain English of every proof here is in `book/connection-to-egg-cartons/the-egg-carton/README.md`.

What is proved, in the three parts of the squiggly line theorem:

* **No better.** `hyper_egg_carton_output_is_the_base_at_uniform_phases`: at
  every input, the output has the distribution of the same sum with only the
  phases left. `squeezing_a_hyper_egg_carton_changes_no_one_point_distribution`
  follows.
* **Steeper.** `every_hyper_egg_carton_has_bounded_slope`: every draw has slope
  at most the sum over the terms of `|amplitude|` times the sum of the sizes of
  its frequencies. `hyper_egg_carton_pays_the_slope_tax` is the sandwich.
* **Closer.** `dominant_term_hyper_egg_carton_covers_its_band`: with one term
  larger than all the others together, every draw covers the band the gap
  gives, within any reach that is at least the half wave of that term along
  every axis. `squeezed_hyper_egg_carton_covers_its_band_within_a_shorter_reach`:
  a squeeze divides the reach.

Definitions:

| Name                            | Meaning                                      |
|---------------------------------|----------------------------------------------|
| `HyperPhases`                   | one phase per term and axis                  |
| `GET_HYPER_EGG_CARTON_VALUE`    | the sum at one point, for given phases       |
| `MAKE_RANDOM_HYPER_EGG_CARTON`  | the sum with uniformly random phases         |
| `GET_HYPER_EGG_CARTON_BASE`     | the sum with only the phases left            |
-/
import «connection-to-egg-cartons».«the-egg-carton».EggCartonTheorem

namespace SquigglyLine

open MeasureTheory Real

variable {Term Axis : Type} [Fintype Term] [Fintype Axis]

/-- The phases of every term: one angle per term and axis. -/
abbrev HyperPhases (Term Axis : Type) := Term → Axis → CirclePoint

/-- The sum of hyper egg-carton terms at one point, for given phases.
Python: `sum(a * prod(sin(f * x + p) for ...) for ...)`. -/
noncomputable def GET_HYPER_EGG_CARTON_VALUE
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (phases : HyperPhases Term Axis)
    (point : Axis → ℝ) : ℝ :=
  ∑ term,
    amplitude term
      * ∏ axis,
          GET_CIRCLE_SINE
            (↑(frequency term axis * point axis) + phases term axis)

/-- The hyper egg-carton sum with uniformly random, independent phases. -/
noncomputable def MAKE_RANDOM_HYPER_EGG_CARTON
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ) :
    RandomFunction (Axis → ℝ) where
  Param := HyperPhases Term Axis
  prior := Measure.pi fun _ => Measure.pi fun _ => AddCircle.haarAddCircle
  eval phases point :=
    GET_HYPER_EGG_CARTON_VALUE amplitude frequency phases point
  measurable_eval point := by
    unfold GET_HYPER_EGG_CARTON_VALUE
    refine Finset.measurable_sum _ fun term _ => ?_
    refine Measurable.const_mul (Finset.measurable_prod _ fun axis _ => ?_) _
    exact sine_on_the_circle_is_continuous.measurable.comp
      ((measurable_const_add _).comp
        ((measurable_pi_apply axis).comp (measurable_pi_apply term)))

/-- The same sum with every frequency-times-input set to zero: only the phases
are left. Python: `sum(a * prod(sin(p) for ...) for ...)`. -/
noncomputable def GET_HYPER_EGG_CARTON_BASE
    (amplitude : Model Term) (phases : HyperPhases Term Axis) : ℝ :=
  ∑ term, amplitude term * ∏ axis, GET_CIRCLE_SINE (phases term axis)

/-- The sum with only the phases left depends on the phases in a measurable
way, so its distribution is defined. -/
theorem hyper_egg_carton_base_is_measurable (amplitude : Model Term) :
    Measurable (GET_HYPER_EGG_CARTON_BASE (Axis := Axis) amplitude) := by
  unfold GET_HYPER_EGG_CARTON_BASE
  refine Finset.measurable_sum _ fun term _ => ?_
  refine Measurable.const_mul (Finset.measurable_prod _ fun axis _ => ?_) _
  exact sine_on_the_circle_is_continuous.measurable.comp
    ((measurable_pi_apply axis).comp (measurable_pi_apply term))

/-! ## No better -/

/-- **The output at any input is the hyper egg carton at uniform phases.**
Neither the frequencies nor the input appear on the right. -/
theorem hyper_egg_carton_output_is_the_base_at_uniform_phases
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (point : Axis → ℝ) :
    let egg_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency
    let output_distribution := egg_carton.marginal point
    let base_at_uniform_phases :=
      Measure.map (GET_HYPER_EGG_CARTON_BASE amplitude) egg_carton.prior
    output_distribution = base_at_uniform_phases := by
  unfold_named_pieces
  let egg_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency
  -- Adding the fixed angles `frequency * input` to every phase.
  let shift : HyperPhases Term Axis :=
    fun term axis => ↑(frequency term axis * point axis)
  have shift_measurable : Measurable (shift + ·) := measurable_const_add shift
  have eval_is_base_of_shifted :
      (fun phases => egg_carton.eval phases point)
        = GET_HYPER_EGG_CARTON_BASE (Axis := Axis) amplitude ∘ (shift + ·) := by
    funext phases
    let phases_as_angles : HyperPhases Term Axis := phases
    change GET_HYPER_EGG_CARTON_VALUE amplitude frequency phases_as_angles point
      = GET_HYPER_EGG_CARTON_BASE amplitude (shift + phases_as_angles)
    simp only [GET_HYPER_EGG_CARTON_VALUE, GET_HYPER_EGG_CARTON_BASE,
      Pi.add_apply, shift]
  have prior_is_unchanged :
      Measure.map (fun phases : HyperPhases Term Axis => shift + phases)
        egg_carton.prior = egg_carton.prior := by
    -- The prior is a product of products of uniform measures, so adding a
    -- fixed vector keeps it.
    show Measure.map (fun phases : HyperPhases Term Axis => shift + phases)
        (Measure.pi fun _ : Term =>
        Measure.pi fun _ : Axis => AddCircle.haarAddCircle) = _
    have product_is_invariant :=
      Measure.pi.isAddLeftInvariant fun _ : Term =>
        (Measure.pi fun _ : Axis => AddCircle.haarAddCircle :
          Measure (Axis → CirclePoint))
    exact map_add_left_eq_self _ _
  calc egg_carton.marginal point
      = egg_carton.prior.map (fun phases => egg_carton.eval phases point) :=
        rfl
    _ = egg_carton.prior.map
          (GET_HYPER_EGG_CARTON_BASE (Axis := Axis) amplitude
            ∘ (shift + ·)) := by
        exact congrArg (fun function => egg_carton.prior.map function)
          eval_is_base_of_shifted
    _ = (egg_carton.prior.map (shift + ·)).map
          (GET_HYPER_EGG_CARTON_BASE amplitude) :=
        (Measure.map_map (hyper_egg_carton_base_is_measurable amplitude)
          shift_measurable).symm
    _ = Measure.map (GET_HYPER_EGG_CARTON_BASE amplitude) egg_carton.prior := by
        rw [prior_is_unchanged]
        rfl

/-- **The hyper egg carton has the same output distribution at every input.** -/
theorem hyper_egg_carton_has_the_same_output_distribution_at_every_input
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ) :
    HAS_HOMOGENEOUS_MARGINALS
      (MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency) := by
  intro point other_point
  rw [hyper_egg_carton_output_is_the_base_at_uniform_phases,
    hyper_egg_carton_output_is_the_base_at_uniform_phases]

/-- **Squeezing the hyper egg carton scales its frequencies.** -/
theorem squeezing_a_hyper_egg_carton_scales_its_frequencies
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (squeeze_factor : ℝ)
    (phases : HyperPhases Term Axis) :
    let egg_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency
    let squeezed_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude
      (fun term axis => squeeze_factor * frequency term axis)
    COMPRESS squeeze_factor (egg_carton.eval phases)
      = squeezed_carton.eval phases := by
  unfold_named_pieces
  funext point
  simp [MAKE_RANDOM_HYPER_EGG_CARTON, COMPRESS, GET_HYPER_EGG_CARTON_VALUE,
    mul_assoc, mul_left_comm]

/-- **No better.** Squeezing changes no one-point distribution. -/
theorem squeezing_a_hyper_egg_carton_changes_no_one_point_distribution
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (squeeze_factor : ℝ)
    (point other_point : Axis → ℝ) :
    let egg_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency
    let squeezed_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude
      (fun term axis => squeeze_factor * frequency term axis)
    squeezed_carton.marginal point = egg_carton.marginal other_point := by
  intro egg_carton squeezed_carton
  rw [hyper_egg_carton_output_is_the_base_at_uniform_phases,
    hyper_egg_carton_output_is_the_base_at_uniform_phases]
  rfl

/-! ## Steeper -/

/-- A product of numbers that are at most 1 in size changes by at most the sum
of the changes of its factors. -/
theorem product_of_bounded_numbers_changes_by_at_most_the_sum_of_the_changes
    (factor other_factor : Axis → ℝ)
    (factor_bounded : ∀ axis, |factor axis| ≤ 1)
    (other_factor_bounded : ∀ axis, |other_factor axis| ≤ 1) :
    let product_change :=
      |∏ axis, factor axis - ∏ axis, other_factor axis|
    let total_factor_change := ∑ axis, |factor axis - other_factor axis|
    product_change ≤ total_factor_change := by
  unfold_named_pieces
  classical
  -- Induction on the set of axes that are multiplied.
  have by_induction : ∀ axes : Finset Axis,
      |∏ axis ∈ axes, factor axis - ∏ axis ∈ axes, other_factor axis|
        ≤ ∑ axis ∈ axes, |factor axis - other_factor axis| := by
    intro axes
    induction axes using Finset.induction_on with
    | empty => simp
    | insert new_axis axes new_axis_not_in holds_for_the_rest =>
      rw [Finset.prod_insert new_axis_not_in,
        Finset.prod_insert new_axis_not_in,
        Finset.sum_insert new_axis_not_in]
      have change_splits_in_two :
          factor new_axis * ∏ axis ∈ axes, factor axis
            - other_factor new_axis * ∏ axis ∈ axes, other_factor axis
          = factor new_axis
              * (∏ axis ∈ axes, factor axis - ∏ axis ∈ axes, other_factor axis)
            + (∏ axis ∈ axes, other_factor axis)
              * (factor new_axis - other_factor new_axis) := by ring
      have other_product_bounded :
          |∏ axis ∈ axes, other_factor axis| ≤ 1 := by
        rw [Finset.abs_prod]
        exact Finset.prod_le_one₀ (fun _ _ => abs_nonneg _)
          fun axis _ => other_factor_bounded axis
      rw [change_splits_in_two]
      calc _ ≤ |factor new_axis
              * (∏ axis ∈ axes, factor axis - ∏ axis ∈ axes, other_factor axis)|
            + |(∏ axis ∈ axes, other_factor axis)
              * (factor new_axis - other_factor new_axis)| := abs_add_le _ _
        _ ≤ 1 * |∏ axis ∈ axes, factor axis - ∏ axis ∈ axes, other_factor axis|
            + 1 * |factor new_axis - other_factor new_axis| := by
          rw [abs_mul, abs_mul]
          gcongr
          all_goals
            first
            | exact other_product_bounded
            | exact factor_bounded new_axis
        _ ≤ |factor new_axis - other_factor new_axis|
            + ∑ axis ∈ axes, |factor axis - other_factor axis| := by
          linarith
  exact by_induction Finset.univ

/-- **Steeper.** Every draw of the hyper egg carton has slope at most the sum
over the terms of `|amplitude|` times the sum of the sizes of its frequencies.
The distance between two points is the largest distance along one axis. -/
theorem every_hyper_egg_carton_has_bounded_slope
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (phases : HyperPhases Term Axis) :
    let egg_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency
    let slope_limit : SlopeLimit :=  -- a term climbs at most amplitude * (all frequencies)
      ∑ term, ‖amplitude term‖₊ * ∑ axis, ‖frequency term axis‖₊
    LipschitzWith slope_limit (egg_carton.eval phases) := by
  unfold_named_pieces
  refine LipschitzWith.of_dist_le_mul fun point other_point => ?_
  -- Each axis is near: its distance is at most the distance between points.
  have axis_is_near : ∀ axis,
      |point axis - other_point axis| ≤ dist point other_point := fun axis =>
    by simpa [Real.dist_eq] using dist_le_pi_dist point other_point axis
  -- One term changes by at most its amplitude times the sum of angle changes.
  have one_term_changes_little : ∀ term,
      |amplitude term
          * ∏ axis, GET_CIRCLE_SINE
              (↑(frequency term axis * point axis) + phases term axis)
        - amplitude term
          * ∏ axis, GET_CIRCLE_SINE
              (↑(frequency term axis * other_point axis) + phases term axis)|
      ≤ |amplitude term| * (∑ axis, |frequency term axis|)
          * dist point other_point := by
    intro term
    obtain ⟨real_phase, circle_is_real⟩ := Classical.axiomOfChoice
      fun axis => circle_sine_is_a_real_sine (phases term axis)
    simp only [circle_is_real]
    rw [← mul_sub, abs_mul]
    have products :=
      product_of_bounded_numbers_changes_by_at_most_the_sum_of_the_changes
      (fun axis => sin (frequency term axis * point axis + real_phase axis))
      (fun axis =>
        sin (frequency term axis * other_point axis + real_phase axis))
      (fun axis => abs_sin_le_one _) (fun axis => abs_sin_le_one _)
    have sum_bound :
        ∑ axis, |sin (frequency term axis * point axis + real_phase axis)
          - sin (frequency term axis * other_point axis + real_phase axis)|
        ≤ (∑ axis, |frequency term axis|) * dist point other_point := by
      rw [Finset.sum_mul]
      refine Finset.sum_le_sum fun axis _ => ?_
      refine (abs_sin_sub_sin_le _ _).trans ?_
      have angles_differ_by_frequency_times_step :
          frequency term axis * point axis + real_phase axis
            - (frequency term axis * other_point axis + real_phase axis)
          = frequency term axis * (point axis - other_point axis) := by ring
      rw [angles_differ_by_frequency_times_step, abs_mul]
      exact mul_le_mul_of_nonneg_left (axis_is_near axis) (abs_nonneg _)
    calc |amplitude term| * |∏ axis, sin (frequency term axis * point axis
              + real_phase axis)
            - ∏ axis, sin (frequency term axis * other_point axis
              + real_phase axis)|
        ≤ |amplitude term| * ((∑ axis, |frequency term axis|)
            * dist point other_point) :=
          mul_le_mul_of_nonneg_left (products.trans sum_bound) (abs_nonneg _)
      _ = _ := by ring
  have slope_limit_is_the_sum :
      ((∑ term, ‖amplitude term‖₊ * ∑ axis, ‖frequency term axis‖₊
          : SlopeLimit) : ℝ)
        = ∑ term, |amplitude term| * ∑ axis, |frequency term axis| := by
    simp only [NNReal.coe_sum, NNReal.coe_mul, coe_nnnorm, Real.norm_eq_abs]
  rw [Real.dist_eq, slope_limit_is_the_sum, Finset.sum_mul]
  change |GET_HYPER_EGG_CARTON_VALUE amplitude frequency phases point
      - GET_HYPER_EGG_CARTON_VALUE amplitude frequency phases other_point| ≤ _
  unfold GET_HYPER_EGG_CARTON_VALUE
  rw [← Finset.sum_sub_distrib]
  exact (Finset.abs_sum_le_sum_abs _ _).trans
    (Finset.sum_le_sum fun term _ => one_term_changes_little term)

/-- **The slope tax for the hyper egg carton.** -/
theorem hyper_egg_carton_pays_the_slope_tax
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (phases : HyperPhases Term Axis)
    (data_point : DataPoint (Axis → ℝ)) :
    let egg_carton :=
      (MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency).eval phases
    let slope_limit : SlopeLimit :=
      ∑ term, ‖amplitude term‖₊ * ∑ axis, ‖frequency term axis‖₊
    let vertical_error   := GET_VERTICAL_ERROR egg_carton data_point
    let nearest_distance := GET_NEAREST_DISTANCE egg_carton data_point
    let stretch          := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * nearest_distance :=
  vertical_error_is_at_most_stretch_times_nearest_distance
    (every_hyper_egg_carton_has_bounded_slope amplitude frequency phases)
    data_point

/-! ## Closer -/

/-- **Closer, from the line to the hyper surface.** If one draw covers a band
within a reach, the same draw squeezed by a positive factor covers it within
the reach divided by the factor. -/
theorem squeezed_hyper_egg_carton_covers_its_band_within_a_shorter_reach
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (phases : HyperPhases Term Axis)
    {reach : ℝ}
    {band : Set ℝ}
    {squeeze_factor : ℝ}
    (covers : COVERS_WITHIN
      ((MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency).eval phases)
      reach band)
    (squeeze_pos : 0 < squeeze_factor) :
    let squeezed_surface :=
      (MAKE_RANDOM_HYPER_EGG_CARTON amplitude
        (fun term axis => squeeze_factor * frequency term axis)).eval phases
    let shorter_reach := reach / squeeze_factor  -- every distance is divided
    COVERS_WITHIN squeezed_surface shorter_reach band := by
  unfold_named_pieces
  rw [← squeezing_a_hyper_egg_carton_scales_its_frequencies]
  exact covers.squeezing_divides_the_reach squeeze_pos

/-- **Closer, with one dominant term.** Pick one term, the main term, and one
axis to walk along. Let `main` be the size of its amplitude and `others` the
sum of the sizes of all the other amplitudes. Every draw covers the band
`[-(main - others), main - others]` within any reach that is at least a half
wave of the main term along every axis.

Along every axis but the walk axis, move to a point where the main term's wave
is at its top. Along the walk axis, find one point where the wave has the sign
of the amplitude and one where it has the opposite sign. The segment between
the two points is within the reach, the main term is at its top at one end and
at its bottom at the other, and the other terms move the surface by at most
`others`. The surface is continuous, so it hits the label on the segment. -/
theorem dominant_term_hyper_egg_carton_covers_its_band
    [DecidableEq Term] [DecidableEq Axis]
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (frequency_pos : ∀ term axis, 0 < frequency term axis)
    (phases : HyperPhases Term Axis)
    (main : Term)
    (walk_axis : Axis)
    {reach : ℝ}
    (reach_is_a_half_wave : ∀ axis, PI / frequency main axis ≤ reach) :
    let egg_carton :=
      (MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency).eval phases
    COVERS_WITHIN egg_carton reach (GET_DOMINANT_BAND amplitude main) := by
  intro egg_carton
  choose phase circle using fun term axis =>
    circle_sine_is_a_real_sine (phases term axis)
  -- The sum of ordinary sines, term by term.
  let piece : Term → (Axis → ℝ) → ℝ := fun term point =>
    amplitude term
      * ∏ axis, sin (frequency term axis * point axis + phase term axis)
  have value : ∀ point, egg_carton point = ∑ term, piece term point := by
    intro point
    simp only [egg_carton, piece, MAKE_RANDOM_HYPER_EGG_CARTON,
      GET_HYPER_EGG_CARTON_VALUE, circle]
  -- Every piece is at most its amplitude.
  have piece_le : ∀ term point, |piece term point| ≤ |amplitude term| := by
    intro term point
    simp only [piece, abs_mul, Finset.abs_prod]
    calc |amplitude term|
          * ∏ axis, |sin (frequency term axis * point axis + phase term axis)|
        ≤ |amplitude term| * 1 :=
          mul_le_mul_of_nonneg_left
            (Finset.prod_le_one₀ (fun _ _ => abs_nonneg _)
              fun axis _ => abs_sin_le_one _) (abs_nonneg _)
      _ = |amplitude term| := mul_one _
  have others_move_little : ∀ point,
      |egg_carton point - piece main point|
        ≤ ∑ term ∈ Finset.univ.erase main, |amplitude term| := by
    intro point
    have split := Finset.add_sum_erase Finset.univ
      (fun term => piece term point) (Finset.mem_univ main)
    rw [value, ← split, add_sub_cancel_left]
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    exact Finset.sum_le_sum fun term _ => piece_le term point
  -- The surface is continuous, because its slope is bounded.
  have continuous_surface : Continuous egg_carton :=
    (every_hyper_egg_carton_has_bounded_slope amplitude frequency
      phases).continuous
  intro point label label_in_band
  obtain ⟨label_at_least_bottom, label_at_most_top⟩ := label_in_band
  have reach_nonneg : 0 ≤ reach :=
    (div_pos pi_pos (frequency_pos main walk_axis)).le.trans
      (reach_is_a_half_wave walk_axis)
  -- The sign that turns the main amplitude into its size.
  obtain ⟨sign, sign_is_one_or_minus_one, amplitude_times_sign⟩ :
      ∃ sign : ℝ, (sign = 1 ∨ sign = -1) ∧
        amplitude main * sign = |amplitude main| := by
    rcases le_total 0 (amplitude main) with
      amplitude_nonneg | amplitude_nonpos
    · exact ⟨1, Or.inl rfl, by rw [mul_one, abs_of_nonneg amplitude_nonneg]⟩
    · exact ⟨-1, Or.inr rfl,
        by rw [mul_neg_one, abs_of_nonpos amplitude_nonpos]⟩
  have sign_in_band : ∀ target : ℝ, (target = 1 ∨ target = -1) →
      target ∈ GET_SINE_BAND (1 : ℝ) := by
    rintro target (rfl | rfl) <;> simp [GET_SINE_BAND]
  have minus_sign_is_one_or_minus_one : -sign = 1 ∨ -sign = -1 := by
    rcases sign_is_one_or_minus_one with sign_value | sign_value <;>
      simp [sign_value]
  -- Every axis: a point within a half wave where the main term's wave is at its top.
  have top_on_every_axis : ∀ axis, ∃ top : ℝ,
      |point axis - top| ≤ PI / frequency main axis ∧
        sin (frequency main axis * top + phase main axis) = 1 := by
    intro axis
    obtain ⟨top, top_near, top_value⟩ :=
      sine_covers_its_band_within_half_a_wave 1 (phase main axis)
        (frequency_pos main axis) (point axis) 1 ⟨by norm_num, by norm_num⟩
    exact ⟨top, by simpa [Real.dist_eq] using top_near,
      by simpa using top_value⟩
  choose top top_near top_value using top_on_every_axis
  -- Along the walk axis: one point with the sign, one with the opposite sign.
  obtain ⟨up_top, up_top_near, up_top_value⟩ :=
    sine_covers_its_band_within_half_a_wave 1 (phase main walk_axis)
      (frequency_pos main walk_axis) (point walk_axis) sign
      (sign_in_band sign sign_is_one_or_minus_one)
  obtain ⟨up_bottom, up_bottom_near, up_bottom_value⟩ :=
    sine_covers_its_band_within_half_a_wave 1 (phase main walk_axis)
      (frequency_pos main walk_axis) (point walk_axis) (-sign)
      (sign_in_band (-sign) minus_sign_is_one_or_minus_one)
  have up_top_value' :
      sin (frequency main walk_axis * up_top + phase main walk_axis)
        = sign := by
    simpa using up_top_value
  have up_bottom_value' :
      sin (frequency main walk_axis * up_bottom + phase main walk_axis)
        = -sign := by
    simpa using up_bottom_value
  have up_top_near' :
      |up_top - point walk_axis| ≤ PI / frequency main walk_axis := by
    rw [abs_sub_comm]; simpa [Real.dist_eq] using up_top_near
  have up_bottom_near' :
      |up_bottom - point walk_axis| ≤ PI / frequency main walk_axis := by
    rw [abs_sub_comm]; simpa [Real.dist_eq] using up_bottom_near
  -- The point whose walk coordinate is `height` and whose other coordinates are the tops.
  let at_height : ℝ → Axis → ℝ :=
    fun height => Function.update top walk_axis height
  -- The main term there: the product of the waves is the wave along the walk axis.
  have main_wave : ∀ height : ℝ,
      piece main (at_height height)
        = amplitude main
          * sin (frequency main walk_axis * height + phase main walk_axis) := by
    intro height
    simp only [piece]
    congr 1
    rw [Finset.prod_eq_single walk_axis]
    · simp [at_height]
    · intro axis _ axis_ne
      simp only [at_height, Function.update_of_ne axis_ne]
      exact top_value axis
    · intro absent; exact absurd (Finset.mem_univ _) absent
  have at_top : piece main (at_height up_top) = |amplitude main| := by
    rw [main_wave, up_top_value', amplitude_times_sign]
  have at_bottom : piece main (at_height up_bottom) = -|amplitude main| := by
    rw [main_wave, up_bottom_value', mul_neg, amplitude_times_sign]
  have top_above : label ≤ egg_carton (at_height up_top) := by
    have others_pull_down_little :=
      (abs_le.mp (others_move_little (at_height up_top))).1
    linarith
  have bottom_below : egg_carton (at_height up_bottom) ≤ label := by
    have others_push_up_little :=
      (abs_le.mp (others_move_little (at_height up_bottom))).2
    linarith
  -- Walk from the top to the bottom along the segment.
  let walk : ℝ → ℝ := fun fraction =>
    egg_carton (at_height ((1 - fraction) * up_top + fraction * up_bottom))
  have walk_continuous : Continuous walk := by
    refine continuous_surface.comp (continuous_pi fun axis => ?_)
    by_cases axis_is_walk : axis = walk_axis
    · subst axis_is_walk
      simp only [at_height, Function.update_self]
      fun_prop
    · simp only [at_height, Function.update_of_ne axis_is_walk]
      exact continuous_const
  obtain ⟨fraction, ⟨fraction_nonneg, fraction_le_one⟩, fraction_hits⟩ :=
    intermediate_value_Icc' (zero_le_one' ℝ) walk_continuous.continuousOn
      ⟨by simpa [walk, at_height] using bottom_below,
        by simpa [walk, at_height] using top_above⟩
  refine ⟨at_height ((1 - fraction) * up_top + fraction * up_bottom), ?_,
    fraction_hits⟩
  rw [dist_pi_le_iff reach_nonneg]
  intro axis
  rw [Real.dist_eq]
  by_cases axis_is_walk : axis = walk_axis
  · subst axis_is_walk
    simp only [at_height, Function.update_self]
    refine le_trans ?_ (reach_is_a_half_wave axis)
    -- A point between two points that are both within a half wave is within a half wave.
    have top_end_is_near : |(1 - fraction) * (up_top - point axis)|
        ≤ (1 - fraction) * (PI / frequency main axis) := by
      rw [abs_mul, abs_of_nonneg (sub_nonneg.mpr fraction_le_one)]
      exact mul_le_mul_of_nonneg_left up_top_near'
        (sub_nonneg.mpr fraction_le_one)
    have bottom_end_is_near : |fraction * (up_bottom - point axis)|
        ≤ fraction * (PI / frequency main axis) := by
      rw [abs_mul, abs_of_nonneg fraction_nonneg]
      exact mul_le_mul_of_nonneg_left up_bottom_near' fraction_nonneg
    calc |point axis - ((1 - fraction) * up_top + fraction * up_bottom)|
        = |(1 - fraction) * (point axis - up_top)
            + fraction * (point axis - up_bottom)| := by ring_nf
      _ ≤ (1 - fraction) * (PI / frequency main axis)
            + fraction * (PI / frequency main axis) := by
          refine (abs_add_le _ _).trans (add_le_add ?_ ?_)
          · simpa [abs_sub_comm, abs_mul] using top_end_is_near
          · simpa [abs_sub_comm, abs_mul] using bottom_end_is_near
      _ = PI / frequency main axis := by ring
  · simp only [at_height, Function.update_of_ne axis_is_walk]
    exact (top_near axis).trans (reach_is_a_half_wave axis)

end SquigglyLine
