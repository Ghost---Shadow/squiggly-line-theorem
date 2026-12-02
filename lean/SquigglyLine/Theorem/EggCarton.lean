/-
The egg carton: a sum of terms, each the product of a wave across and a wave
up, with random phases. Two inputs, one output: a surface over the plane.

    z(x, y) = sum over term of
        amplitude[term] * sin(frequency_x[term] * x + phase_x[term])
                        * sin(frequency_y[term] * y + phase_y[term])

`Term` is any finite type of terms; `Fin K × Fin M` gives the `K * M` terms of
the double sum. The amplitudes and frequencies are chosen. The phases are
drawn, independently and uniformly on the circle.

The plain English of every proof here is in `docs/connections/egg-carton.md`.

What is proved, in the three parts of the squiggly line theorem:

* **No better.** `egg_carton_output_is_the_base_at_uniform_phases`: at every
  input, the output has the distribution of the same sum with only the phases
  left, so neither the frequencies nor the input change it.
  `egg_carton_has_the_same_output_distribution_at_every_input` and
  `squeezing_an_egg_carton_changes_no_one_point_distribution` follow.
* **Steeper.** `every_egg_carton_has_bounded_slope`: every draw has slope at
  most the sum of `|amplitude| * (|frequency_x| + |frequency_y|)`, and
  `squeezing_an_egg_carton_scales_its_frequencies` turns a squeeze into larger
  frequencies. `egg_carton_pays_the_slope_tax` is the sandwich for it.
* **Closer.** `squeezed_egg_carton_covers_its_band_within_a_shorter_reach`:
  a squeeze divides the reach. `one_term_egg_carton_covers_its_band_within_half_a_wave`:
  for one term it is the sine argument twice. For many terms it is open.

| Name                           | Meaning                                        |
|--------------------------------|------------------------------------------------|
| `GET_CIRCLE_SINE`              | the sine of a point on the circle              |
| `EggCartonPhases`              | one pair of phases per term                    |
| `GET_EGG_CARTON_VALUE`         | the sum at one point, for given phases         |
| `MAKE_RANDOM_EGG_CARTON`       | the sum with uniformly random phases           |
| `GET_EGG_CARTON_BASE`          | the sum with only the phases left              |
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.Fourier.AddCircle
import SquigglyLine.Theorem.RandomPhase
import SquigglyLine.Theorem.Compression
import SquigglyLine.Theorem.Sandwich
import SquigglyLine.Theorem.SineCloser

namespace SquigglyLine

open MeasureTheory Real

variable {Term : Type} [Fintype Term]

/-- The sine of a point on the circle of circumference `2 * PI`.
Python: `math.sin(angle)`, with `angle` taken modulo `2 * PI`. -/
noncomputable abbrev GET_CIRCLE_SINE (angle : AddCircle (2 * π)) : ℝ := Angle.sin angle

/-- The phases of every term: one pair of angles per term. -/
abbrev EggCartonPhases (Term : Type) :=
  Term → AddCircle (2 * π) × AddCircle (2 * π)

/-- The sum of egg-carton terms at one point, for given phases. -/
noncomputable def GET_EGG_CARTON_VALUE
    (amplitude frequency_x frequency_y : Term → ℝ)
    (phases : EggCartonPhases Term)
    (point : ℝ × ℝ) : ℝ :=
  ∑ term,
    amplitude term
      * GET_CIRCLE_SINE (↑(frequency_x term * point.1) + (phases term).1)
      * GET_CIRCLE_SINE (↑(frequency_y term * point.2) + (phases term).2)

/-- The egg-carton sum with uniformly random, independent phases. -/
noncomputable def MAKE_RANDOM_EGG_CARTON
    (amplitude frequency_x frequency_y : Term → ℝ) :
    RandomFunction (ℝ × ℝ) where
  Param := EggCartonPhases Term
  prior := Measure.pi fun _ =>
    AddCircle.haarAddCircle.prod AddCircle.haarAddCircle
  eval phases point :=
    GET_EGG_CARTON_VALUE amplitude frequency_x frequency_y phases point
  measurable_eval point := by
    unfold GET_EGG_CARTON_VALUE
    refine Finset.measurable_sum _ fun term _ => ?_
    have first : Measurable fun phases : EggCartonPhases Term =>
        GET_CIRCLE_SINE (↑(frequency_x term * point.1) + (phases term).1) :=
      sine_on_the_circle_is_continuous.measurable.comp
        ((measurable_const_add _).comp
          (measurable_fst.comp (measurable_pi_apply term)))
    have second : Measurable fun phases : EggCartonPhases Term =>
        GET_CIRCLE_SINE (↑(frequency_y term * point.2) + (phases term).2) :=
      sine_on_the_circle_is_continuous.measurable.comp
        ((measurable_const_add _).comp
          (measurable_snd.comp (measurable_pi_apply term)))
    exact (first.const_mul (amplitude term)).mul second

/-- The same sum with every frequency-times-input set to zero: only the phases
are left. Python: `sum(a * sin(p1) * sin(p2) for ...)`. -/
noncomputable def GET_EGG_CARTON_BASE
    (amplitude : Term → ℝ) (phases : EggCartonPhases Term) : ℝ :=
  ∑ term,
    amplitude term
      * GET_CIRCLE_SINE (phases term).1
      * GET_CIRCLE_SINE (phases term).2

/-- The sum with only the phases left depends on the phases in a measurable
way, so its distribution is defined. -/
theorem egg_carton_base_is_measurable (amplitude : Term → ℝ) :
    Measurable (GET_EGG_CARTON_BASE amplitude) := by
  unfold GET_EGG_CARTON_BASE
  refine Finset.measurable_sum _ fun term _ => ?_
  have first : Measurable fun phases : EggCartonPhases Term =>
      GET_CIRCLE_SINE (phases term).1 :=
    sine_on_the_circle_is_continuous.measurable.comp
      (measurable_fst.comp (measurable_pi_apply term))
  have second : Measurable fun phases : EggCartonPhases Term =>
      GET_CIRCLE_SINE (phases term).2 :=
    sine_on_the_circle_is_continuous.measurable.comp
      (measurable_snd.comp (measurable_pi_apply term))
  exact (first.const_mul (amplitude term)).mul second

/-! ## No better -/

/-- **The output at any input is the egg carton at uniform phases.** Neither
the frequencies nor the input appear on the right. -/
theorem egg_carton_output_is_the_base_at_uniform_phases
    (amplitude frequency_x frequency_y : Term → ℝ)
    (point : ℝ × ℝ) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let output_distribution := egg_carton.marginal point
    let base_at_uniform_phases :=
      Measure.map (GET_EGG_CARTON_BASE amplitude) egg_carton.prior
    output_distribution = base_at_uniform_phases := by
  intro egg_carton output_distribution base_at_uniform_phases
  -- Adding the fixed angles `frequency * input` to every phase.
  let shift : EggCartonPhases Term :=
    fun term => (↑(frequency_x term * point.1), ↑(frequency_y term * point.2))
  have shift_measurable : Measurable (shift + ·) := measurable_const_add shift
  have eval_is_base_of_shifted :
      (fun phases => egg_carton.eval phases point)
        = GET_EGG_CARTON_BASE amplitude ∘ (shift + ·) := by
    funext phases
    let phases_as_angles : EggCartonPhases Term := phases
    change GET_EGG_CARTON_VALUE amplitude frequency_x frequency_y phases_as_angles
        point
      = GET_EGG_CARTON_BASE amplitude (shift + phases_as_angles)
    simp only [GET_EGG_CARTON_VALUE, GET_EGG_CARTON_BASE, Pi.add_apply,
      Prod.fst_add, Prod.snd_add, shift]
  have prior_is_unchanged :
      Measure.map (shift + ·) egg_carton.prior = egg_carton.prior := by
    -- The prior is a product of uniform measures, so adding a fixed vector keeps it.
    show Measure.map (shift + ·) (Measure.pi fun _ =>
        AddCircle.haarAddCircle.prod AddCircle.haarAddCircle) = _
    have each_term_is_invariant : ∀ _ : Term,
        (AddCircle.haarAddCircle.prod AddCircle.haarAddCircle :
          Measure (AddCircle (2 * π) × AddCircle (2 * π))).IsAddLeftInvariant :=
      fun _ => inferInstance
    have pair_is_measurable_add :
        MeasurableAdd (AddCircle (2 * π) × AddCircle (2 * π)) := inferInstance
    have := Measure.pi.isAddLeftInvariant fun _ : Term =>
      (AddCircle.haarAddCircle.prod AddCircle.haarAddCircle :
        Measure (AddCircle (2 * π) × AddCircle (2 * π)))
    exact map_add_left_eq_self _ _
  calc output_distribution
      = egg_carton.prior.map (fun phases => egg_carton.eval phases point) := rfl
    _ = egg_carton.prior.map (GET_EGG_CARTON_BASE amplitude ∘ (shift + ·)) := by
        exact congrArg (fun f => egg_carton.prior.map f) eval_is_base_of_shifted
    _ = (egg_carton.prior.map (shift + ·)).map (GET_EGG_CARTON_BASE amplitude) :=
        (Measure.map_map (egg_carton_base_is_measurable amplitude)
          shift_measurable).symm
    _ = base_at_uniform_phases := by rw [prior_is_unchanged]; rfl

/-- **The egg carton has the same output distribution at every input.** -/
theorem egg_carton_has_the_same_output_distribution_at_every_input
    (amplitude frequency_x frequency_y : Term → ℝ) :
    HAS_HOMOGENEOUS_MARGINALS
      (MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y) := by
  intro point other_point
  rw [egg_carton_output_is_the_base_at_uniform_phases,
    egg_carton_output_is_the_base_at_uniform_phases]

/-- **Squeezing the egg carton scales its frequencies.** The squeezed sum is
the same sum with every frequency multiplied by the squeeze. -/
theorem squeezing_an_egg_carton_scales_its_frequencies
    (amplitude frequency_x frequency_y : Term → ℝ)
    (squeeze_factor : ℝ)
    (phases : EggCartonPhases Term) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let squeezed_carton := MAKE_RANDOM_EGG_CARTON amplitude
      (fun term => squeeze_factor * frequency_x term)
      (fun term => squeeze_factor * frequency_y term)
    COMPRESS squeeze_factor (egg_carton.eval phases)
      = squeezed_carton.eval phases := by
  intro egg_carton squeezed_carton
  funext point
  simp [egg_carton, squeezed_carton, MAKE_RANDOM_EGG_CARTON, COMPRESS,
    GET_EGG_CARTON_VALUE, mul_assoc, mul_left_comm]

/-- **No better.** Squeezing changes no one-point distribution: the squeezed
egg carton at any input has the output distribution of the unsqueezed one at
any other input. -/
theorem squeezing_an_egg_carton_changes_no_one_point_distribution
    (amplitude frequency_x frequency_y : Term → ℝ)
    (squeeze_factor : ℝ)
    (point other_point : ℝ × ℝ) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let squeezed_carton := MAKE_RANDOM_EGG_CARTON amplitude
      (fun term => squeeze_factor * frequency_x term)
      (fun term => squeeze_factor * frequency_y term)
    squeezed_carton.marginal point = egg_carton.marginal other_point := by
  intro egg_carton squeezed_carton
  rw [egg_carton_output_is_the_base_at_uniform_phases,
    egg_carton_output_is_the_base_at_uniform_phases]
  rfl

/-! ## Steeper -/

/-- The sine of a real angle plus a phase on the circle is an ordinary sine:
the phase can be written as a real number. -/
theorem circle_sine_is_a_real_sine
    (phase : AddCircle (2 * π)) :
    ∃ real_phase : ℝ, ∀ angle : ℝ,
      GET_CIRCLE_SINE (↑angle + phase) = sin (angle + real_phase) := by
  obtain ⟨real_phase, real_phase_is_the_phase⟩ := QuotientAddGroup.mk_surjective phase
  refine ⟨real_phase, fun angle => ?_⟩
  rw [← real_phase_is_the_phase]
  exact Real.Angle.sin_coe (angle + real_phase)

/-- A product of two sines changes by at most the change in its two angles. -/
theorem product_of_sines_changes_by_at_most_the_angle_changes
    (first_angle second_angle other_first_angle other_second_angle : ℝ) :
    |sin first_angle * sin second_angle - sin other_first_angle * sin other_second_angle|
      ≤ |first_angle - other_first_angle| + |second_angle - other_second_angle| := by
  have split :
      sin first_angle * sin second_angle - sin other_first_angle * sin other_second_angle
        = sin first_angle * (sin second_angle - sin other_second_angle)
          + sin other_second_angle * (sin first_angle - sin other_first_angle) := by
    ring
  rw [split]
  calc |sin first_angle * (sin second_angle - sin other_second_angle)
          + sin other_second_angle * (sin first_angle - sin other_first_angle)|
      ≤ |sin first_angle * (sin second_angle - sin other_second_angle)|
          + |sin other_second_angle * (sin first_angle - sin other_first_angle)| :=
        abs_add_le _ _
    _ = |sin first_angle| * |sin second_angle - sin other_second_angle|
          + |sin other_second_angle| * |sin first_angle - sin other_first_angle| := by
        rw [abs_mul, abs_mul]
    _ ≤ 1 * |second_angle - other_second_angle| + 1 * |first_angle - other_first_angle| :=
        add_le_add
          (mul_le_mul (abs_sin_le_one _) (abs_sin_sub_sin_le _ _) (abs_nonneg _) zero_le_one)
          (mul_le_mul (abs_sin_le_one _) (abs_sin_sub_sin_le _ _) (abs_nonneg _) zero_le_one)
    _ = |first_angle - other_first_angle| + |second_angle - other_second_angle| := by ring

/-- **Steeper.** Every draw of the egg carton has slope at most the sum over
the terms of `|amplitude| * (|frequency_x| + |frequency_y|)`. The distance in
the plane is the larger of the two coordinate distances. -/
theorem every_egg_carton_has_bounded_slope
    (amplitude frequency_x frequency_y : Term → ℝ)
    (phases : EggCartonPhases Term) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let slope_limit : SlopeLimit :=
      ∑ term, ‖amplitude term‖₊ * (‖frequency_x term‖₊ + ‖frequency_y term‖₊)
    LipschitzWith slope_limit (egg_carton.eval phases) := by
  intro egg_carton slope_limit
  refine LipschitzWith.of_dist_le_mul fun point other_point => ?_
  have across_is_near : |point.1 - other_point.1| ≤ dist point other_point := by
    rw [Prod.dist_eq, ← Real.dist_eq]
    exact le_max_left _ _
  have up_is_near : |point.2 - other_point.2| ≤ dist point other_point := by
    rw [Prod.dist_eq, ← Real.dist_eq]
    exact le_max_right _ _
  -- Each term moves by at most its own share of the slope limit.
  have each_term :
      ∀ term : Term,
        |amplitude term
              * GET_CIRCLE_SINE (↑(frequency_x term * point.1) + (phases term).1)
              * GET_CIRCLE_SINE (↑(frequency_y term * point.2) + (phases term).2)
            - amplitude term
              * GET_CIRCLE_SINE (↑(frequency_x term * other_point.1) + (phases term).1)
              * GET_CIRCLE_SINE (↑(frequency_y term * other_point.2) + (phases term).2)|
          ≤ |amplitude term| * (|frequency_x term| + |frequency_y term|)
              * dist point other_point := by
    intro term
    obtain ⟨phase_x, circle_x⟩ := circle_sine_is_a_real_sine (phases term).1
    obtain ⟨phase_y, circle_y⟩ := circle_sine_is_a_real_sine (phases term).2
    rw [circle_x, circle_x, circle_y, circle_y, mul_assoc, mul_assoc, ← mul_sub, abs_mul]
    have angles_move :=
      product_of_sines_changes_by_at_most_the_angle_changes
        (frequency_x term * point.1 + phase_x) (frequency_y term * point.2 + phase_y)
        (frequency_x term * other_point.1 + phase_x)
        (frequency_y term * other_point.2 + phase_y)
    have across_angle :
        |frequency_x term * point.1 + phase_x - (frequency_x term * other_point.1 + phase_x)|
          ≤ |frequency_x term| * dist point other_point := by
      rw [show frequency_x term * point.1 + phase_x
              - (frequency_x term * other_point.1 + phase_x)
            = frequency_x term * (point.1 - other_point.1) by ring, abs_mul]
      exact mul_le_mul_of_nonneg_left across_is_near (abs_nonneg _)
    have up_angle :
        |frequency_y term * point.2 + phase_y - (frequency_y term * other_point.2 + phase_y)|
          ≤ |frequency_y term| * dist point other_point := by
      rw [show frequency_y term * point.2 + phase_y
              - (frequency_y term * other_point.2 + phase_y)
            = frequency_y term * (point.2 - other_point.2) by ring, abs_mul]
      exact mul_le_mul_of_nonneg_left up_is_near (abs_nonneg _)
    calc |amplitude term|
          * |sin (frequency_x term * point.1 + phase_x)
              * sin (frequency_y term * point.2 + phase_y)
            - sin (frequency_x term * other_point.1 + phase_x)
              * sin (frequency_y term * other_point.2 + phase_y)|
        ≤ |amplitude term|
            * (|frequency_x term| * dist point other_point
              + |frequency_y term| * dist point other_point) :=
          mul_le_mul_of_nonneg_left (angles_move.trans (add_le_add across_angle up_angle))
            (abs_nonneg _)
      _ = |amplitude term| * (|frequency_x term| + |frequency_y term|)
            * dist point other_point := by ring
  have slope_limit_is_the_sum :
      (slope_limit : ℝ)
        = ∑ term, |amplitude term| * (|frequency_x term| + |frequency_y term|) := by
    simp only [slope_limit, NNReal.coe_sum, NNReal.coe_mul, NNReal.coe_add, coe_nnnorm,
      Real.norm_eq_abs]
  rw [Real.dist_eq, slope_limit_is_the_sum, Finset.sum_mul]
  change |GET_EGG_CARTON_VALUE amplitude frequency_x frequency_y phases point
      - GET_EGG_CARTON_VALUE amplitude frequency_x frequency_y phases other_point| ≤ _
  unfold GET_EGG_CARTON_VALUE
  rw [← Finset.sum_sub_distrib]
  exact (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun term _ => each_term term)

/-- **The slope tax for the egg carton.** For every draw and every data point,
the vertical error is at most the stretch `√(1 + slope_limit ^ 2)` times the
distance to the nearest point of the surface. -/
theorem egg_carton_pays_the_slope_tax
    (amplitude frequency_x frequency_y : Term → ℝ)
    (phases : EggCartonPhases Term)
    (data_point : DataPoint (ℝ × ℝ)) :
    let egg_carton := (MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y).eval phases
    let slope_limit : SlopeLimit :=
      ∑ term, ‖amplitude term‖₊ * (‖frequency_x term‖₊ + ‖frequency_y term‖₊)
    let vertical_error   := GET_VERTICAL_ERROR egg_carton data_point
    let nearest_distance := GET_NEAREST_DISTANCE egg_carton data_point
    let stretch          := √(1 + (slope_limit : ℝ) ^ 2)
    vertical_error ≤ stretch * nearest_distance :=
  vertical_error_is_at_most_stretch_times_nearest_distance
    (every_egg_carton_has_bounded_slope amplitude frequency_x frequency_y phases) data_point

/-! ## Closer -/

/-- **Closer, from the line to the surface.** If one draw of the egg carton
covers a band within a reach, the same draw squeezed by a positive factor
covers it within the reach divided by the factor. This is the library's
squeeze theorem, used on the plane. -/
theorem squeezed_egg_carton_covers_its_band_within_a_shorter_reach
    (amplitude frequency_x frequency_y : Term → ℝ)
    (phases : EggCartonPhases Term)
    {reach : ℝ} {band : Set ℝ} {squeeze_factor : ℝ}
    (covers : COVERS_WITHIN
      ((MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y).eval phases) reach band)
    (squeeze_pos : 0 < squeeze_factor) :
    COVERS_WITHIN
      ((MAKE_RANDOM_EGG_CARTON amplitude
        (fun term => squeeze_factor * frequency_x term)
        (fun term => squeeze_factor * frequency_y term)).eval phases)
      (reach / squeeze_factor) band := by
  rw [← squeezing_an_egg_carton_scales_its_frequencies]
  exact covers.squeezing_divides_the_reach squeeze_pos

/-- **Closer, for one term.** An egg carton with one term covers the band
`[-|amplitude|, |amplitude|]` within the larger of a half wave across and a
half wave up: move up until the wave up is at its top, then move across until
the wave across has the right height. -/
theorem one_term_egg_carton_covers_its_band_within_half_a_wave
    [Unique Term]
    (amplitude frequency_x frequency_y : Term → ℝ)
    (frequency_x_pos : ∀ term, 0 < frequency_x term)
    (frequency_y_pos : ∀ term, 0 < frequency_y term)
    (phases : EggCartonPhases Term) :
    let egg_carton := (MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y).eval phases
    let half_wave := max (π / frequency_x default) (π / frequency_y default)
    COVERS_WITHIN egg_carton half_wave (GET_SINE_BAND (amplitude default)) := by
  intro egg_carton half_wave
  obtain ⟨phase_x, hx⟩ := circle_sine_is_a_real_sine (phases default).1
  obtain ⟨phase_y, hy⟩ := circle_sine_is_a_real_sine (phases default).2
  have value : ∀ point : ℝ × ℝ, egg_carton point
      = amplitude default * sin (frequency_x default * point.1 + phase_x)
        * sin (frequency_y default * point.2 + phase_y) := by
    intro point
    simp only [egg_carton, MAKE_RANDOM_EGG_CARTON, GET_EGG_CARTON_VALUE,
      Finset.univ_unique, Finset.sum_singleton, hx, hy]
  intro point label label_in_band
  -- Up: the wave up reaches its top.
  obtain ⟨up, up_near, up_top⟩ :=
    sine_covers_its_band_within_half_a_wave 1 phase_y (frequency_y_pos default)
      point.2 1 ⟨by norm_num, by norm_num⟩
  -- Across: the wave across gives the label.
  obtain ⟨across, across_near, across_hit⟩ :=
    sine_covers_its_band_within_half_a_wave (amplitude default) phase_x
      (frequency_x_pos default) point.1 label label_in_band
  refine ⟨(across, up), ?_, ?_⟩
  · rw [Prod.dist_eq]
    exact max_le_max across_near up_near
  · rw [value]
    have top : sin (frequency_y default * up + phase_y) = 1 := by simpa using up_top
    simp only at across_hit
    rw [top, mul_one]
    exact across_hit

end SquigglyLine
