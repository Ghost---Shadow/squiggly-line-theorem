/-
The egg carton: a sum of terms, each the product of a wave across and a wave
up, with random phases. Two inputs, one output: a surface over the plane.

    z(x, y) = sum over term of
        amplitude[term] * sin(frequency_x[term] * x + phase_x[term])
                        * sin(frequency_y[term] * y + phase_y[term])

`Term` is any finite type of terms; `Fin K × Fin M` gives the `K * M` terms of
the double sum. The amplitudes and frequencies are chosen. The phases are
drawn, independently and uniformly on the circle.

The plain English of every proof here is in `book/connection-to-egg-cartons/the-egg-carton/README.md`.

What is proved, in the three parts of the squiggly line theorem:

* **No better.** At every input the output has the distribution of the same
  sum with only the phases left, so neither the frequencies nor the input
  change it.
* **Steeper.** Every draw has slope at most the sum of
  `|amplitude| * (|frequency_x| + |frequency_y|)`. A squeeze turns into larger
  frequencies, and the sandwich then gives the slope tax.
* **Closer.** A squeeze divides the reach. For one term the reach is half a
  wave: the sine argument used twice. With one term larger than all the
  others together, the band is the gap and the reach is that term's half wave.
  With no dominant term it is open: draws can cancel.

Definitions:

| Name                           | Meaning                                   |
|--------------------------------|-------------------------------------------|
| `CirclePoint`                  | a point on the circle of circumference 2π |
| `SurfaceInput`                   | a point of the plane: an input pair       |
| `GET_CIRCLE_SINE`              | the sine of a point on the circle         |
| `EggCartonPhases`              | one pair of phases per term               |
| `GET_EGG_CARTON_VALUE`         | the sum at one point, for given phases    |
| `MAKE_RANDOM_EGG_CARTON`       | the sum with uniformly random phases      |
| `GET_EGG_CARTON_BASE`          | the sum with only the phases left         |

Theorems, by part:

* No better: `egg_carton_base_is_measurable`,
  `egg_carton_output_is_the_base_at_uniform_phases`,
  `egg_carton_has_the_same_output_distribution_at_every_input`,
  `squeezing_an_egg_carton_scales_its_frequencies`,
  `squeezing_an_egg_carton_changes_no_one_point_distribution`.
* Steeper: `circle_sine_is_a_real_sine`,
  `product_of_sines_changes_by_at_most_the_angle_changes`,
  `every_egg_carton_has_bounded_slope`, `egg_carton_pays_the_slope_tax`.
* Closer: `squeezed_egg_carton_covers_its_band_within_a_shorter_reach`,
  `one_term_egg_carton_covers_its_band_within_half_a_wave`,
  `dominant_term_egg_carton_covers_its_band_within_half_a_wave`.
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.Fourier.AddCircle
import «the-squiggly-line-theorem».«the-sine».RandomPhase
import «the-squiggly-line-theorem».«any-function».Compression
import «the-squiggly-line-theorem».slope.Sandwich
import «the-squiggly-line-theorem».«the-sine».SineCloser

namespace SquigglyLine

open MeasureTheory Real

variable {Term : Type} [Fintype Term]

/-- A point on the circle of circumference `2 * PI`: an angle, taken modulo a
full turn. -/
abbrev CirclePoint := AddCircle (2 * PI)

/-- A point of the plane: the pair of inputs `(across, up)`. -/
abbrev SurfaceInput := ℝ × ℝ

/-- The sine of a point on the circle of circumference `2 * PI`.
Python: `math.sin(angle)`, with `angle` taken modulo `2 * PI`. -/
noncomputable abbrev GET_CIRCLE_SINE (angle : CirclePoint) : ℝ :=
  Angle.sin angle

/-- The phases of every term: one pair of angles per term. -/
abbrev EggCartonPhases (Term : Type) :=
  Term → CirclePoint × CirclePoint

/-- The sum of egg-carton terms at one point, for given phases.
Python: `sum(a * sin(fx * x + px) * sin(fy * y + py) for ...)`. -/
noncomputable def GET_EGG_CARTON_VALUE
    (amplitude frequency_x frequency_y : Model Term)
    (phases : EggCartonPhases Term)
    (point : SurfaceInput) : ℝ :=
  ∑ term,
    amplitude term
      * GET_CIRCLE_SINE (↑(frequency_x term * point.1) + (phases term).1)
      * GET_CIRCLE_SINE (↑(frequency_y term * point.2) + (phases term).2)

/-- The egg-carton sum with uniformly random, independent phases. -/
noncomputable def MAKE_RANDOM_EGG_CARTON
    (amplitude frequency_x frequency_y : Model Term) :
    RandomFunction SurfaceInput where
  Param := EggCartonPhases Term
  prior := Measure.pi fun _ =>
    AddCircle.haarAddCircle.prod AddCircle.haarAddCircle
  eval phases point :=
    GET_EGG_CARTON_VALUE amplitude frequency_x frequency_y phases point
  measurable_eval point := by
    unfold GET_EGG_CARTON_VALUE
    refine Finset.measurable_sum _ fun term _ => ?_
    have sine_across_is_measurable :
        Measurable fun phases : EggCartonPhases Term =>
          GET_CIRCLE_SINE (↑(frequency_x term * point.1) + (phases term).1) :=
      sine_on_the_circle_is_continuous.measurable.comp
        ((measurable_const_add _).comp
          (measurable_fst.comp (measurable_pi_apply term)))
    have sine_up_is_measurable :
        Measurable fun phases : EggCartonPhases Term =>
          GET_CIRCLE_SINE (↑(frequency_y term * point.2) + (phases term).2) :=
      sine_on_the_circle_is_continuous.measurable.comp
        ((measurable_const_add _).comp
          (measurable_snd.comp (measurable_pi_apply term)))
    exact (sine_across_is_measurable.const_mul (amplitude term)).mul
      sine_up_is_measurable

/-- The same sum with every frequency-times-input set to zero: only the phases
are left. Python: `sum(a * sin(p1) * sin(p2) for ...)`. -/
noncomputable def GET_EGG_CARTON_BASE
    (amplitude : Model Term) (phases : EggCartonPhases Term) : ℝ :=
  ∑ term,
    amplitude term
      * GET_CIRCLE_SINE (phases term).1
      * GET_CIRCLE_SINE (phases term).2

/-- The sum with only the phases left depends on the phases in a measurable
way, so its distribution is defined. -/
theorem egg_carton_base_is_measurable
    (amplitude : Model Term) :
    Measurable (GET_EGG_CARTON_BASE amplitude) := by
  unfold GET_EGG_CARTON_BASE
  refine Finset.measurable_sum _ fun term _ => ?_
  have sine_across_is_measurable :
      Measurable fun phases : EggCartonPhases Term =>
        GET_CIRCLE_SINE (phases term).1 :=
    sine_on_the_circle_is_continuous.measurable.comp
      (measurable_fst.comp (measurable_pi_apply term))
  have sine_up_is_measurable :
      Measurable fun phases : EggCartonPhases Term =>
        GET_CIRCLE_SINE (phases term).2 :=
    sine_on_the_circle_is_continuous.measurable.comp
      (measurable_snd.comp (measurable_pi_apply term))
  exact (sine_across_is_measurable.const_mul (amplitude term)).mul
    sine_up_is_measurable

/-! ## No better -/

/-- **The output at any input is the egg carton at uniform phases.** Neither
the frequencies nor the input appear on the right. -/
theorem egg_carton_output_is_the_base_at_uniform_phases
    (amplitude frequency_x frequency_y : Model Term)
    (point : SurfaceInput) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let output_distribution := egg_carton.marginal point
    let base_at_uniform_phases :=
      Measure.map (GET_EGG_CARTON_BASE amplitude) egg_carton.prior
    output_distribution = base_at_uniform_phases := by
  unfold_named_pieces
  let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
  -- Adding the fixed angles `frequency * input` to every phase.
  let shift : EggCartonPhases Term :=
    fun term =>
      (↑(frequency_x term * point.1), ↑(frequency_y term * point.2))
  have shift_measurable : Measurable (shift + ·) := measurable_const_add shift
  have eval_is_base_of_shifted :
      (fun phases => egg_carton.eval phases point)
        = GET_EGG_CARTON_BASE amplitude ∘ (shift + ·) := by
    funext phases
    let phases_as_angles : EggCartonPhases Term := phases
    change GET_EGG_CARTON_VALUE amplitude frequency_x frequency_y
        phases_as_angles point
      = GET_EGG_CARTON_BASE amplitude (shift + phases_as_angles)
    simp only [GET_EGG_CARTON_VALUE, GET_EGG_CARTON_BASE, Pi.add_apply,
      Prod.fst_add, Prod.snd_add, shift]
  have prior_is_unchanged :
      Measure.map (shift + ·) egg_carton.prior = egg_carton.prior := by
    -- The prior is a product of uniform measures, so adding a fixed vector
    -- keeps it.
    show Measure.map (shift + ·) (Measure.pi fun _ =>
        AddCircle.haarAddCircle.prod AddCircle.haarAddCircle) = _
    have each_term_is_invariant : ∀ _ : Term,
        (AddCircle.haarAddCircle.prod AddCircle.haarAddCircle :
          Measure (CirclePoint × CirclePoint)).IsAddLeftInvariant :=
      fun _ => inferInstance
    have pair_is_measurable_add :
        MeasurableAdd (CirclePoint × CirclePoint) := inferInstance
    have product_is_invariant :=
      Measure.pi.isAddLeftInvariant fun _ : Term =>
        (AddCircle.haarAddCircle.prod AddCircle.haarAddCircle :
          Measure (CirclePoint × CirclePoint))
    exact map_add_left_eq_self _ _
  calc egg_carton.marginal point
      = egg_carton.prior.map (fun phases => egg_carton.eval phases point) :=
        rfl
    _ = egg_carton.prior.map
          (GET_EGG_CARTON_BASE amplitude ∘ (shift + ·)) := by
        exact congrArg (fun function => egg_carton.prior.map function)
          eval_is_base_of_shifted
    _ = (egg_carton.prior.map (shift + ·)).map
          (GET_EGG_CARTON_BASE amplitude) :=
        (Measure.map_map (egg_carton_base_is_measurable amplitude)
          shift_measurable).symm
    _ = Measure.map (GET_EGG_CARTON_BASE amplitude) egg_carton.prior := by
        rw [prior_is_unchanged]
        rfl

/-- **The egg carton has the same output distribution at every input.** -/
theorem egg_carton_has_the_same_output_distribution_at_every_input
    (amplitude frequency_x frequency_y : Model Term) :
    HAS_HOMOGENEOUS_MARGINALS
      (MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y) := by
  intro point other_point
  rw [egg_carton_output_is_the_base_at_uniform_phases,
    egg_carton_output_is_the_base_at_uniform_phases]

/-- **Squeezing the egg carton scales its frequencies.** The squeezed sum is
the same sum with every frequency multiplied by the squeeze. -/
theorem squeezing_an_egg_carton_scales_its_frequencies
    (amplitude frequency_x frequency_y : Model Term)
    (squeeze_factor : ℝ)
    (phases : EggCartonPhases Term) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let squeezed_carton := MAKE_RANDOM_EGG_CARTON amplitude
      (fun term => squeeze_factor * frequency_x term)
      (fun term => squeeze_factor * frequency_y term)
    COMPRESS squeeze_factor (egg_carton.eval phases)
      = squeezed_carton.eval phases := by
  unfold_named_pieces
  funext point
  simp [MAKE_RANDOM_EGG_CARTON, COMPRESS, GET_EGG_CARTON_VALUE, mul_assoc,
    mul_left_comm]

/-- **No better.** Squeezing changes no one-point distribution: the squeezed
egg carton at any input has the output distribution of the unsqueezed one at
any other input. -/
theorem squeezing_an_egg_carton_changes_no_one_point_distribution
    (amplitude frequency_x frequency_y : Model Term)
    (squeeze_factor : ℝ)
    (point other_point : SurfaceInput) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let squeezed_carton := MAKE_RANDOM_EGG_CARTON amplitude
      (fun term => squeeze_factor * frequency_x term)
      (fun term => squeeze_factor * frequency_y term)
    squeezed_carton.marginal point = egg_carton.marginal other_point := by
  unfold_named_pieces
  rw [egg_carton_output_is_the_base_at_uniform_phases,
    egg_carton_output_is_the_base_at_uniform_phases]
  rfl

/-! ## Steeper -/

/-- The sine of a real angle plus a phase on the circle is an ordinary sine:
the phase can be written as a real number. -/
theorem circle_sine_is_a_real_sine
    (phase : CirclePoint) :
    ∃ real_phase : ℝ, ∀ angle : ℝ,
      GET_CIRCLE_SINE (↑angle + phase) = sin (angle + real_phase) := by
  obtain ⟨real_phase, real_phase_is_the_phase⟩ :=
    QuotientAddGroup.mk_surjective phase
  refine ⟨real_phase, fun angle => ?_⟩
  rw [← real_phase_is_the_phase]
  exact Real.Angle.sin_coe (angle + real_phase)

/-- A product of two sines changes by at most the change in its two angles. -/
theorem product_of_sines_changes_by_at_most_the_angle_changes
    (first_angle second_angle other_first_angle other_second_angle : ℝ) :
    let product_change :=
      sin first_angle * sin second_angle
        - sin other_first_angle * sin other_second_angle
    let angle_change :=
      |first_angle - other_first_angle| + |second_angle - other_second_angle|
    |product_change| ≤ angle_change := by
  unfold_named_pieces
  -- Change one factor at a time; every sine has size at most one.
  have split :
      sin first_angle * sin second_angle
          - sin other_first_angle * sin other_second_angle
        = sin first_angle * (sin second_angle - sin other_second_angle)
          + sin other_second_angle
            * (sin first_angle - sin other_first_angle) := by
    ring
  rw [split]
  calc |sin first_angle * (sin second_angle - sin other_second_angle)
          + sin other_second_angle * (sin first_angle - sin other_first_angle)|
      ≤ |sin first_angle * (sin second_angle - sin other_second_angle)|
          + |sin other_second_angle
              * (sin first_angle - sin other_first_angle)| :=
        abs_add_le _ _
    _ = |sin first_angle| * |sin second_angle - sin other_second_angle|
          + |sin other_second_angle|
            * |sin first_angle - sin other_first_angle| := by
        rw [abs_mul, abs_mul]
    _ ≤ 1 * |second_angle - other_second_angle|
          + 1 * |first_angle - other_first_angle| :=
        add_le_add
          (mul_le_mul (abs_sin_le_one _) (abs_sin_sub_sin_le _ _)
            (abs_nonneg _) zero_le_one)
          (mul_le_mul (abs_sin_le_one _) (abs_sin_sub_sin_le _ _)
            (abs_nonneg _) zero_le_one)
    _ = |first_angle - other_first_angle|
          + |second_angle - other_second_angle| := by ring

/-- **Steeper.** Every draw of the egg carton has slope at most the sum over
the terms of `|amplitude| * (|frequency_x| + |frequency_y|)`. The distance in
the plane is the larger of the two coordinate distances. -/
theorem every_egg_carton_has_bounded_slope
    (amplitude frequency_x frequency_y : Model Term)
    (phases : EggCartonPhases Term) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let slope_limit : SlopeLimit :=  -- a term climbs at most amplitude * (both frequencies)
      ∑ term, ‖amplitude term‖₊ * (‖frequency_x term‖₊ + ‖frequency_y term‖₊)
    LipschitzWith slope_limit (egg_carton.eval phases) := by
  unfold_named_pieces
  refine LipschitzWith.of_dist_le_mul fun point other_point => ?_
  have across_is_near :
      |point.1 - other_point.1| ≤ dist point other_point := by
    rw [Prod.dist_eq, ← Real.dist_eq]
    exact le_max_left _ _
  have up_is_near : |point.2 - other_point.2| ≤ dist point other_point := by
    rw [Prod.dist_eq, ← Real.dist_eq]
    exact le_max_right _ _
  -- Each term moves by at most its own share of the slope limit.
  have each_term :
      ∀ term : Term,
        |amplitude term
              * GET_CIRCLE_SINE
                  (↑(frequency_x term * point.1) + (phases term).1)
              * GET_CIRCLE_SINE
                  (↑(frequency_y term * point.2) + (phases term).2)
            - amplitude term
              * GET_CIRCLE_SINE
                  (↑(frequency_x term * other_point.1) + (phases term).1)
              * GET_CIRCLE_SINE
                  (↑(frequency_y term * other_point.2) + (phases term).2)|
          ≤ |amplitude term| * (|frequency_x term| + |frequency_y term|)
              * dist point other_point := by
    intro term
    obtain ⟨phase_x, circle_x⟩ := circle_sine_is_a_real_sine (phases term).1
    obtain ⟨phase_y, circle_y⟩ := circle_sine_is_a_real_sine (phases term).2
    rw [circle_x, circle_x, circle_y, circle_y, mul_assoc, mul_assoc,
      ← mul_sub, abs_mul]
    have angles_move :=
      product_of_sines_changes_by_at_most_the_angle_changes
        (frequency_x term * point.1 + phase_x)
        (frequency_y term * point.2 + phase_y)
        (frequency_x term * other_point.1 + phase_x)
        (frequency_y term * other_point.2 + phase_y)
    have across_angle :
        |frequency_x term * point.1 + phase_x
            - (frequency_x term * other_point.1 + phase_x)|
          ≤ |frequency_x term| * dist point other_point := by
      rw [show frequency_x term * point.1 + phase_x
              - (frequency_x term * other_point.1 + phase_x)
            = frequency_x term * (point.1 - other_point.1) by ring, abs_mul]
      exact mul_le_mul_of_nonneg_left across_is_near (abs_nonneg _)
    have up_angle :
        |frequency_y term * point.2 + phase_y
            - (frequency_y term * other_point.2 + phase_y)|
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
          mul_le_mul_of_nonneg_left
            (angles_move.trans (add_le_add across_angle up_angle))
            (abs_nonneg _)
      _ = |amplitude term| * (|frequency_x term| + |frequency_y term|)
            * dist point other_point := by ring
  have slope_limit_is_the_sum :
      ((∑ term,
          ‖amplitude term‖₊ * (‖frequency_x term‖₊ + ‖frequency_y term‖₊)
          : SlopeLimit) : ℝ)
        = ∑ term,
          |amplitude term| * (|frequency_x term| + |frequency_y term|) := by
    simp only [NNReal.coe_sum, NNReal.coe_mul, NNReal.coe_add, coe_nnnorm,
      Real.norm_eq_abs]
  rw [Real.dist_eq, slope_limit_is_the_sum, Finset.sum_mul]
  change |GET_EGG_CARTON_VALUE amplitude frequency_x frequency_y phases point
      - GET_EGG_CARTON_VALUE amplitude frequency_x frequency_y phases
          other_point| ≤ _
  unfold GET_EGG_CARTON_VALUE
  rw [← Finset.sum_sub_distrib]
  exact (Finset.abs_sum_le_sum_abs _ _).trans
    (Finset.sum_le_sum fun term _ => each_term term)

/-- **The slope tax for the egg carton.** For every draw and every data point,
the vertical error is at most the stretch `√(1 + slope_limit ^ 2)` times the
distance to the nearest point of the surface. -/
theorem egg_carton_pays_the_slope_tax
    (amplitude frequency_x frequency_y : Model Term)
    (phases : EggCartonPhases Term)
    (data_point : DataPoint SurfaceInput) :
    let egg_carton :=
      (MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y).eval phases
    let slope_limit : SlopeLimit :=
      ∑ term, ‖amplitude term‖₊ * (‖frequency_x term‖₊ + ‖frequency_y term‖₊)
    let vertical_error   := GET_VERTICAL_ERROR egg_carton data_point
    let nearest_distance := GET_NEAREST_DISTANCE egg_carton data_point
    let stretch          := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * nearest_distance :=
  vertical_error_is_at_most_stretch_times_nearest_distance
    (every_egg_carton_has_bounded_slope amplitude frequency_x frequency_y
      phases)
    data_point

/-! ## Closer -/

/-- **Closer, from the line to the surface.** If one draw of the egg carton
covers a band within a reach, the same draw squeezed by a positive factor
covers it within the reach divided by the factor. This is the library's
squeeze theorem, used on the plane. -/
theorem squeezed_egg_carton_covers_its_band_within_a_shorter_reach
    (amplitude frequency_x frequency_y : Model Term)
    (phases : EggCartonPhases Term)
    {reach : ℝ} {band : Set ℝ} {squeeze_factor : ℝ}
    (covers : COVERS_WITHIN
      ((MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y).eval phases)
      reach band)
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
    (amplitude frequency_x frequency_y : Model Term)
    (frequency_x_pos : ∀ term, 0 < frequency_x term)
    (frequency_y_pos : ∀ term, 0 < frequency_y term)
    (phases : EggCartonPhases Term) :
    let egg_carton :=
      (MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y).eval phases
    let half_wave :=  -- half a wave of frequency `f` is `PI / f` wide
      max (PI / frequency_x default) (PI / frequency_y default)
    COVERS_WITHIN egg_carton half_wave (GET_SINE_BAND (amplitude default)) := by
  unfold_named_pieces
  obtain ⟨phase_x, circle_x⟩ :=
    circle_sine_is_a_real_sine (phases default).1
  obtain ⟨phase_y, circle_y⟩ :=
    circle_sine_is_a_real_sine (phases default).2
  -- With one term the sum is a single product of two ordinary sines.
  have value : ∀ point : SurfaceInput,
      (MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y).eval phases
          point
        = amplitude default * sin (frequency_x default * point.1 + phase_x)
          * sin (frequency_y default * point.2 + phase_y) := by
    intro point
    simp only [MAKE_RANDOM_EGG_CARTON, GET_EGG_CARTON_VALUE,
      Finset.univ_unique, Finset.sum_singleton, circle_x, circle_y]
  intro point label label_in_band
  -- Up: the wave up reaches its top.
  obtain ⟨up, up_near, up_top⟩ :=
    sine_covers_its_band_within_half_a_wave 1 phase_y
      (frequency_y_pos default) point.2 1 ⟨by norm_num, by norm_num⟩
  -- Across: the wave across gives the label.
  obtain ⟨across, across_near, across_hit⟩ :=
    sine_covers_its_band_within_half_a_wave (amplitude default) phase_x
      (frequency_x_pos default) point.1 label label_in_band
  refine ⟨(across, up), ?_, ?_⟩
  · rw [Prod.dist_eq]
    exact max_le_max across_near up_near
  · rw [value]
    have top : sin (frequency_y default * up + phase_y) = 1 := by
      simpa using up_top
    simp only at across_hit
    rw [top, mul_one]
    exact across_hit

/-- **Closer, with one dominant term.** Pick one term of the egg carton. Every
draw covers the band `[-(main - others), main - others]` within the larger of
a half wave across and a half wave up of that term, where `main` is the size of
its amplitude and `others` is the sum of the sizes of all the other
amplitudes. When no term dominates the band is empty, and there is nothing to
cover: two equal terms with opposite signs can cancel completely.

Find a vertical segment, within that reach of the input, from a point where the
main term is at its top to a point where it is at its bottom. The other terms
move the surface by at most `others`, so the surface is above the label at one
end and below it at the other. The surface is continuous, so it hits the label
somewhere on the segment. -/
theorem dominant_term_egg_carton_covers_its_band_within_half_a_wave
    [DecidableEq Term]
    (amplitude frequency_x frequency_y : Model Term)
    (frequency_x_pos : ∀ term, 0 < frequency_x term)
    (frequency_y_pos : ∀ term, 0 < frequency_y term)
    (phases : EggCartonPhases Term)
    (main : Term) :
    let egg_carton :=
      (MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y).eval phases
    let others := ∑ term ∈ Finset.univ.erase main, |amplitude term|
    let dominant_band := Set.Icc (-(|amplitude main| - others))
      (|amplitude main| - others)
    let half_wave :=  -- half a wave of frequency `f` is `PI / f` wide
      max (PI / frequency_x main) (PI / frequency_y main)
    COVERS_WITHIN egg_carton half_wave dominant_band := by
  intro egg_carton others dominant_band half_wave
  choose phase_x circle_x using fun term =>
    circle_sine_is_a_real_sine (phases term).1
  choose phase_y circle_y using fun term =>
    circle_sine_is_a_real_sine (phases term).2
  -- The sum of ordinary sines, term by term.
  let piece : Term → SurfaceInput → ℝ := fun term point =>
    amplitude term * sin (frequency_x term * point.1 + phase_x term)
      * sin (frequency_y term * point.2 + phase_y term)
  have value : ∀ point, egg_carton point = ∑ term, piece term point := by
    intro point
    simp only [egg_carton, piece, MAKE_RANDOM_EGG_CARTON,
      GET_EGG_CARTON_VALUE, circle_x, circle_y]
  -- Every piece is at most its amplitude, so the others move the sum by at most `others`.
  have piece_le : ∀ term point, |piece term point| ≤ |amplitude term| := by
    intro term point
    simp only [piece, abs_mul]
    have first := abs_sin_le_one (frequency_x term * point.1 + phase_x term)
    have second := abs_sin_le_one (frequency_y term * point.2 + phase_y term)
    calc |amplitude term| * |sin (frequency_x term * point.1 + phase_x term)|
          * |sin (frequency_y term * point.2 + phase_y term)|
        ≤ |amplitude term| * 1 * 1 := by gcongr
      _ = |amplitude term| := by ring
  have others_move_little : ∀ point,
      |egg_carton point - piece main point| ≤ others := by
    intro point
    have split := Finset.add_sum_erase Finset.univ (fun term => piece term point)
      (Finset.mem_univ main)
    rw [value, ← split, add_sub_cancel_left]
    refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
    exact Finset.sum_le_sum fun term _ => piece_le term point
  -- The surface is continuous, because its slope is bounded.
  have continuous_surface : Continuous egg_carton :=
    (every_egg_carton_has_bounded_slope amplitude frequency_x frequency_y
      phases).continuous
  intro point label label_in_band
  obtain ⟨label_ge, label_le⟩ := label_in_band
  -- The sign that turns the main amplitude into its size.
  obtain ⟨sign, sign_is_one_or_minus_one, amplitude_times_sign⟩ :
      ∃ sign : ℝ, (sign = 1 ∨ sign = -1) ∧
        amplitude main * sign = |amplitude main| := by
    rcases le_total 0 (amplitude main) with nonneg | nonpos
    · exact ⟨1, Or.inl rfl, by rw [mul_one, abs_of_nonneg nonneg]⟩
    · exact ⟨-1, Or.inr rfl, by rw [mul_neg_one, abs_of_nonpos nonpos]⟩
  have sign_in_band : ∀ target : ℝ, (target = 1 ∨ target = -1) →
      target ∈ GET_SINE_BAND (1 : ℝ) := by
    rintro target (rfl | rfl) <;> simp [GET_SINE_BAND]
  have minus_sign_is_one_or_minus_one : -sign = 1 ∨ -sign = -1 := by
    rcases sign_is_one_or_minus_one with h | h <;> simp [h]
  -- Across: the wave across of the main term reaches its top.
  obtain ⟨across, across_near, across_top⟩ :=
    sine_covers_its_band_within_half_a_wave 1 (phase_x main)
      (frequency_x_pos main) point.1 1 ⟨by norm_num, by norm_num⟩
  -- Up: one point where the wave up has the sign, one where it has the opposite sign.
  obtain ⟨up_top, up_top_near, up_top_value⟩ :=
    sine_covers_its_band_within_half_a_wave 1 (phase_y main)
      (frequency_y_pos main) point.2 sign
      (sign_in_band sign sign_is_one_or_minus_one)
  obtain ⟨up_bottom, up_bottom_near, up_bottom_value⟩ :=
    sine_covers_its_band_within_half_a_wave 1 (phase_y main)
      (frequency_y_pos main) point.2 (-sign)
      (sign_in_band (-sign) minus_sign_is_one_or_minus_one)
  have across_top' : sin (frequency_x main * across + phase_x main) = 1 := by
    simpa using across_top
  have up_top_value' : sin (frequency_y main * up_top + phase_y main) = sign := by
    simpa using up_top_value
  have up_bottom_value' :
      sin (frequency_y main * up_bottom + phase_y main) = -sign := by
    simpa using up_bottom_value
  -- The main term at the two ends of the segment.
  have at_top : piece main (across, up_top) = |amplitude main| := by
    simp only [piece]
    rw [across_top', up_top_value', mul_one, amplitude_times_sign]
  have at_bottom : piece main (across, up_bottom) = -|amplitude main| := by
    simp only [piece]
    rw [across_top', up_bottom_value', mul_one, mul_neg, amplitude_times_sign]
  have top_above : label ≤ egg_carton (across, up_top) := by
    have := (abs_le.mp (others_move_little (across, up_top))).1
    linarith
  have bottom_below : egg_carton (across, up_bottom) ≤ label := by
    have := (abs_le.mp (others_move_little (across, up_bottom))).2
    linarith
  -- Walk from the top to the bottom along the vertical segment.
  let walk : ℝ → ℝ := fun fraction =>
    egg_carton (across, (1 - fraction) * up_top + fraction * up_bottom)
  have walk_continuous : Continuous walk :=
    continuous_surface.comp (by fun_prop)
  obtain ⟨fraction, ⟨fraction_nonneg, fraction_le_one⟩, fraction_hits⟩ :=
    intermediate_value_Icc' (zero_le_one' ℝ) walk_continuous.continuousOn
      ⟨by simpa [walk] using bottom_below, by simpa [walk] using top_above⟩
  refine ⟨(across, (1 - fraction) * up_top + fraction * up_bottom), ?_, ?_⟩
  · rw [Prod.dist_eq]
    refine max_le (le_trans across_near (le_max_left _ _))
      (le_trans ?_ (le_max_right _ _))
    -- A point between two points that are both within a half wave is within a half wave.
    simp only [Real.dist_eq] at up_top_near up_bottom_near ⊢
    have first : |(1 - fraction) * (up_top - point.2)|
        ≤ (1 - fraction) * (π / frequency_y main) := by
      rw [abs_mul, abs_of_nonneg (sub_nonneg.mpr fraction_le_one)]
      rw [abs_sub_comm]
      exact mul_le_mul_of_nonneg_left up_top_near (sub_nonneg.mpr fraction_le_one)
    have second : |fraction * (up_bottom - point.2)|
        ≤ fraction * (π / frequency_y main) := by
      rw [abs_mul, abs_of_nonneg fraction_nonneg]
      rw [abs_sub_comm]
      exact mul_le_mul_of_nonneg_left up_bottom_near fraction_nonneg
    calc |point.2 - ((1 - fraction) * up_top + fraction * up_bottom)|
        = |(1 - fraction) * (point.2 - up_top)
            + fraction * (point.2 - up_bottom)| := by ring_nf
      _ ≤ (1 - fraction) * (π / frequency_y main)
            + fraction * (π / frequency_y main) := by
          refine (abs_add_le _ _).trans (add_le_add ?_ ?_)
          · simpa [abs_sub_comm, abs_mul] using first
          · simpa [abs_sub_comm, abs_mul] using second
      _ = π / frequency_y main := by ring
  · exact fraction_hits

end SquigglyLine
