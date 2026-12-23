/-
The four claims of the squiggly line theorem, after heat.

`book/connection-to-heat-and-smoothing/heat/README.md` has the plain English of
every proof here.

The theorem for sines makes four claims about a sine with a random phase: its
distance to a data point is squeezed, the distance vanishes as the frequency
grows, the average loss is flat in the frequency, and a small warp of the input
fits any target in the band. The page on heat had answered only the first for a
curve after heat. This file answers the other three for the sine after heat.

Everything follows from one fact: **heat keeps a random-phase sine a
random-phase sine, with its amplitude multiplied by the fade**
`exp(-frequency² * time)`. So every theorem about sines applies to a heated
sine, with the smaller amplitude. The fade depends on the frequency, and that
is what changes the claims.

* **Vanishes.** A heated sine is still within half a wave of every label in
  its faded band. At a fixed heat time the band closes as the frequency grows,
  and the nearest distance goes to the size of the label, not to zero.
* **Flat.** The average loss of a heated sine depends on the fade alone, so it
  is the same at every frequency and time with the same `frequency² * time`.
  It is not the same otherwise: the average squared miss is the label squared
  plus half the squared faded amplitude, so more heat means a lower loss.
* **Warp.** A warp of at most half a wave fits a heated sine to any target in
  its faded band, and no warp fits it to a target that leaves that band.
* **All four, when the heat is in proportion.** With `frequency² * time` held
  fixed (smoothing over a fixed share of the wavelength) the heated sines are
  the sines of one smaller amplitude, and the theorem for sines holds for them
  as it stands.

Definitions:

| Name                             | Meaning                                         |
|----------------------------------|-------------------------------------------------|
| `GET_FADE`                       | what heat leaves of a wave: `exp(-frequency² * time)` |
| `MAKE_HEATED_RANDOM_PHASE_SINE`  | the sine with a random phase, after heat        |

Theorems:

* The one fact: `heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude`,
  `draws_of_the_heated_random_phase_sine_are_the_heated_draws`.
* Vanishes: `heated_sine_is_within_half_a_wave_of_a_label_in_its_faded_band`,
  `nearest_distance_to_a_bounded_curve_is_at_least_the_label_size_minus_the_bound`,
  `nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size`,
  `at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sine_goes_to_the_label_size`.
* Flat: `average_loss_of_a_heated_sine_is_the_same_wherever_the_fade_is_the_same`,
  `average_squared_miss_of_a_random_phase_sine_is_the_label_squared_plus_half_the_amplitude_squared`,
  `average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared`,
  `more_heat_lowers_the_average_squared_miss_of_a_random_phase_sine`.
* Warp: `a_small_warp_fits_a_heated_sine_to_any_target_in_its_faded_band`,
  `no_warp_fits_a_heated_sine_to_a_target_that_leaves_its_faded_band`.
* In proportion:
  `heat_in_proportion_to_the_wavelength_squared_turns_every_sine_into_the_sine_of_one_smaller_amplitude`,
  `squiggly_line_theorem_after_heat_in_proportion_to_the_wavelength_squared`.
-/
import «connection-to-heat-and-smoothing».heat.HeatExact
import «the-squiggly-line-theorem».«the-sine».SquigglyLineTheorem

namespace SquigglyLine

open MeasureTheory Filter Topology NNReal

/-! ## The one fact: a heated sine is a sine of a faded amplitude -/

/-- **What heat leaves of a wave.** Heat for `time` multiplies a wave of
frequency `frequency` by this number, which is between 0 and 1.
Python: `np.exp(-frequency**2 * time)`. -/
noncomputable abbrev GET_FADE
    (frequency : ℝ)
    (time : ℝ≥0) : ℝ :=
  Real.exp (-(frequency ^ 2 * time))

/-- **Heat keeps a random-phase sine a random-phase sine.** Same frequency,
same phase, and the amplitude multiplied by the fade. -/
theorem heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude
    (amplitude frequency : ℝ)
    (time : ℝ≥0)
    (phase : AddCircle (2 * PI)) :
    let fade        := GET_FADE frequency time
    let sine        := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase
    let faded_sine  := (MAKE_RANDOM_PHASE_SINE (amplitude * fade)
        frequency).eval phase
    let heated_sine := APPLY_HEAT time sine
    heated_sine = faded_sine := by
  unfold_named_pieces
  -- A point of the circle is some real angle, wrapped round.
  obtain ⟨real_phase, rfl⟩ :
      ∃ real_phase : ℝ, (real_phase : AddCircle (2 * Real.pi)) = phase :=
    QuotientAddGroup.mk_surjective phase
  rw [random_phase_sine_is_the_usual_sine, random_phase_sine_is_the_usual_sine]
  exact heat_keeps_a_wave_a_wave amplitude frequency real_phase time

/-- **The sine with a random phase, after heat.**

    phase = uniform(0, 2 * PI)
    heated_sine = APPLY_HEAT(time, lambda input: amplitude * sin(frequency * input + phase))
-/
noncomputable def MAKE_HEATED_RANDOM_PHASE_SINE
    (amplitude frequency : ℝ)
    (time : ℝ≥0) : RandomFunction ℝ :=
  MAKE_RANDOM_PHASE_SINE (amplitude * GET_FADE frequency time) frequency

/-- The definition above is the right one: each of its draws is a draw of the
sine, heated. -/
theorem draws_of_the_heated_random_phase_sine_are_the_heated_draws
    (amplitude frequency : ℝ)
    (time : ℝ≥0)
    (phase : AddCircle (2 * PI)) :
    let heated_family := MAKE_HEATED_RANDOM_PHASE_SINE amplitude frequency time
    let sine          := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase
    heated_family.eval phase = APPLY_HEAT time sine :=
  (heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude
      amplitude frequency time phase).symm

/-- A random-phase sine never leaves its band. -/
private lemma random_phase_sine_stays_in_its_band
    (amplitude frequency : ℝ)
    (phase : AddCircle (2 * PI))
    (input : ℝ) :
    |(MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase input|
        ≤ |amplitude| := by
  obtain ⟨real_phase, rfl⟩ :
      ∃ real_phase : ℝ, (real_phase : AddCircle (2 * Real.pi)) = phase :=
    QuotientAddGroup.mk_surjective phase
  rw [random_phase_sine_is_the_usual_sine, abs_mul]
  exact mul_le_of_le_one_right (abs_nonneg amplitude) (Real.abs_sin_le_one _)

/-- The size of the faded amplitude. -/
private lemma size_of_the_faded_amplitude
    (amplitude frequency : ℝ)
    (time : ℝ≥0) :
    |amplitude * GET_FADE frequency time| = |amplitude| * GET_FADE frequency
        time := by
  rw [abs_mul, abs_of_pos (Real.exp_pos _)]

/-! ## Claim 2, vanishes: only inside the faded band -/

/-- **A heated sine is within half a wave of every label in its faded band.**
The upper bound of the theorem for sines, for the band that heat leaves. -/
theorem heated_sine_is_within_half_a_wave_of_a_label_in_its_faded_band
    (amplitude : ℝ)
    {frequency : ℝ}
    (frequency_pos : 0 < frequency)
    (time : ℝ≥0)
    (phase : AddCircle (2 * PI))
    (data_point : DataPoint ℝ)
    (label_in_faded_band :
      IS_IN_SINE_BAND (amplitude * GET_FADE frequency time)
          (GET_LABEL data_point)) :
    let sine             := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval
        phase
    let heated_sine      := APPLY_HEAT time sine
    let nearest_distance := GET_NEAREST_DISTANCE heated_sine data_point
    let half_wave        := PI / frequency
    nearest_distance ≤ half_wave := by
  unfold_named_pieces
  rw [heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude]
  exact (nearest_distance_of_sine_is_between_two_bounds (amplitude * GET_FADE
      frequency time)
    frequency_pos phase data_point label_in_faded_band).2

/-- **A curve that stays within a bound is far from a label outside it.** The
nearest distance to the curve is at least the size of the label minus the
bound: every point of the curve is at a height of at most `bound`. -/
theorem nearest_distance_to_a_bounded_curve_is_at_least_the_label_size_minus_the_bound
    (model : RealFunction)
    {bound : ℝ}
    (model_is_bounded : ∀ input, |model input| ≤ bound)
    (data_point : DataPoint ℝ) :
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let label_size       := |GET_LABEL data_point|
    label_size - bound ≤ nearest_distance := by
  unfold_named_pieces
  have graph_is_nonempty : (GET_GRAPH model).Nonempty :=
    ⟨_, Set.mem_range_self (0 : ℝ)⟩
  refine (Metric.le_infDist graph_is_nonempty).mpr ?_
  rintro _ ⟨input, rfl⟩
  -- The gap in height alone is at least that much, and the distance is at
  -- least the gap in height.
  calc |GET_LABEL data_point| - bound
      ≤ |GET_LABEL data_point| - |model input| := by
        linarith [model_is_bounded input]
    _ ≤ |GET_LABEL data_point - model input| := abs_sub_abs_le_abs_sub _ _
    _ = dist (GET_LABEL data_point) (model input) := (Real.dist_eq _ _).symm
    _ ≤ √(dist (GET_INPUT data_point) input ^ 2
          + dist (GET_LABEL data_point) (model input) ^ 2) :=
        Real.le_sqrt_of_sq_le
          (by nlinarith [sq_nonneg (dist (GET_INPUT data_point) input)])
    _ = dist (EMBED_DATA_POINT data_point) (EMBED_DATA_POINT (input,
        model input)) :=
        (distance_between_data_points_is_by_pythagoras data_point (input,
            model input)).symm

/-- **The nearest distance to a heated sine is the size of the label, give or
take the faded amplitude.** At every data point and every phase. -/
theorem nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size
    (amplitude frequency : ℝ)
    (time : ℝ≥0)
    (phase : AddCircle (2 * PI))
    (data_point : DataPoint ℝ) :
    let fade             := GET_FADE frequency time
    let sine             := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval
        phase
    let heated_sine      := APPLY_HEAT time sine
    let nearest_distance := GET_NEAREST_DISTANCE heated_sine data_point
    let label_size       := |GET_LABEL data_point|
    |nearest_distance - label_size| ≤ |amplitude| * fade := by
  unfold_named_pieces
  rw [heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude]
  set faded_sine :=
    (MAKE_RANDOM_PHASE_SINE (amplitude * GET_FADE frequency time)
        frequency).eval phase
    with faded_sine_def
  have faded_sine_is_bounded :
      ∀ input, |faded_sine input| ≤ |amplitude| * GET_FADE frequency time := by
    intro input
    rw [← size_of_the_faded_amplitude]
    exact random_phase_sine_stays_in_its_band _ frequency phase input
  -- From below: the curve never leaves the faded band.
  have at_least :=
    nearest_distance_to_a_bounded_curve_is_at_least_the_label_size_minus_the_bound
      faded_sine faded_sine_is_bounded data_point
  -- From above: straight up or down is one way to reach the curve.
  have at_most_vertical :=
    nearest_distance_is_at_most_vertical_distance faded_sine data_point
  have vertical_is_small :
      GET_VERTICAL_ERROR faded_sine data_point
        ≤ |GET_LABEL data_point| + |amplitude| * GET_FADE frequency time := by
    show |GET_LABEL data_point - faded_sine (GET_INPUT data_point)| ≤ _
    calc |GET_LABEL data_point - faded_sine (GET_INPUT data_point)|
        ≤ |GET_LABEL data_point| + |faded_sine (GET_INPUT data_point)|
            := abs_sub _ _
      _ ≤ |GET_LABEL data_point| + |amplitude| * GET_FADE frequency time := by
          linarith [faded_sine_is_bounded (GET_INPUT data_point)]
  simp only at at_least at_most_vertical
  rw [abs_le]
  constructor <;> linarith

/-- **At a fixed heat time the distance does not vanish.** As the frequency
grows, the fade goes to zero, the heated sine goes flat, and the nearest
distance from a data point to it goes to the size of the label. The phase may
change with the frequency in any way. -/
theorem at_a_fixed_heat_time_the_nearest_distance_to_a_heated_sine_goes_to_the_label_size
    (amplitude : ℝ)
    {time : ℝ≥0}
    (time_pos : 0 < time)
    (phases : ℝ → AddCircle (2 * PI))
    (data_point : DataPoint ℝ) :
    let nearest_distance := fun frequency : ℝ =>
      let sine := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval
          (phases frequency)
      GET_NEAREST_DISTANCE (APPLY_HEAT time sine) data_point
    let label_size := |GET_LABEL data_point|
    Tendsto nearest_distance atTop (𝓝 label_size) := by
  unfold_named_pieces
  have fade_goes_to_zero :
      Tendsto (fun frequency : ℝ => |amplitude| * GET_FADE frequency time)
          atTop (𝓝 0) := by
    have exponent_falls :
        Tendsto (fun frequency : ℝ => -(frequency ^ 2 * (time : ℝ))) atTop
            atBot :=
      tendsto_neg_atTop_atBot.comp
        ((tendsto_pow_atTop two_ne_zero).atTop_mul_const (by exact_mod_cast
            time_pos))
    simpa using (Real.tendsto_exp_atBot.comp exponent_falls).const_mul
        |amplitude|
  rw [tendsto_iff_norm_sub_tendsto_zero]
  refine squeeze_zero (fun _ => norm_nonneg _) (fun frequency => ?_)
      fade_goes_to_zero
  rw [Real.norm_eq_abs]
  exact nearest_distance_to_a_heated_sine_is_within_the_faded_amplitude_of_the_label_size
    amplitude frequency time (phases frequency) data_point

/-! ## Claim 3, flat: only along a fixed fade -/

/-- **The average loss of a heated sine depends on the fade alone.** Two
frequencies and two heat times with the same `frequency² * time` give the same
average loss, for every loss on the residual. -/
theorem average_loss_of_a_heated_sine_is_the_same_wherever_the_fade_is_the_same
    (amplitude : ℝ)
    {loss_fn : RealFunction}
    (loss_is_measurable : Measurable loss_fn)
    (data_distribution : DataDistribution)
    (frequency other_frequency : ℝ)
    (time other_time : ℝ≥0)
    (same_fade : frequency ^ 2 * time = other_frequency ^ 2 * other_time) :
    let loss_here :=
      (MAKE_HEATED_RANDOM_PHASE_SINE amplitude frequency time).expected
        (GET_RESIDUAL_LOSS loss_fn) data_distribution
    let loss_there :=
      (MAKE_HEATED_RANDOM_PHASE_SINE amplitude other_frequency
          other_time).expected
        (GET_RESIDUAL_LOSS loss_fn) data_distribution
    loss_here = loss_there := by
  unfold_named_pieces
  have fades_agree : GET_FADE frequency time = GET_FADE other_frequency
      other_time := by
    show Real.exp _ = Real.exp _
    rw [same_fade]
  unfold MAKE_HEATED_RANDOM_PHASE_SINE
  rw [fades_agree]
  exact the_average_loss_of_a_sine_does_not_change_with_frequency _
      loss_is_measurable
    data_distribution frequency other_frequency

/-- The sine as a function on the circle of circumference `2 * PI`. -/
private noncomputable def CIRCLE_SINE (angle : AddCircle (2 * PI)) : ℝ :=
  Real.Angle.sin angle

/-- The cosine as a function on the circle of circumference `2 * PI`. -/
private noncomputable def CIRCLE_COSINE (angle : AddCircle (2 * PI)) : ℝ :=
  Real.Angle.cos angle

/-- The sine on the circle is continuous. -/
private lemma circle_sine_is_continuous : Continuous CIRCLE_SINE :=
  Real.Angle.continuous_sin

/-- The cosine on the circle is continuous. -/
private lemma circle_cosine_is_continuous : Continuous CIRCLE_COSINE :=
  Real.Angle.continuous_cos

/-- Half a turn on, the sine is its own negative. -/
private lemma circle_sine_half_a_turn_on (angle : AddCircle (2 * PI)) :
    CIRCLE_SINE (((Real.pi : ℝ) : AddCircle (2 * PI)) + angle) = -CIRCLE_SINE
        angle := by
  rw [add_comm]
  exact Real.Angle.sin_add_pi angle

/-- A quarter turn on, the sine is the cosine. -/
private lemma circle_sine_a_quarter_turn_on (angle : AddCircle (2 * PI)) :
    CIRCLE_SINE (((Real.pi / 2 : ℝ) : AddCircle (2 * PI)) + angle)
        = CIRCLE_COSINE angle := by
  rw [add_comm]
  exact Real.Angle.sin_add_pi_div_two angle

/-- Pythagoras on the circle. -/
private lemma circle_cosine_squared_plus_sine_squared_is_one (angle : AddCircle (2 * PI)) :
    CIRCLE_COSINE angle ^ 2 + CIRCLE_SINE angle ^ 2 = 1 :=
  Real.Angle.cos_sq_add_sin_sq angle

/-- The sine has an average over the circle. -/
private lemma circle_sine_is_integrable :
    Integrable CIRCLE_SINE (AddCircle.haarAddCircle : Measure
        (AddCircle (2 * PI))) :=
  circle_sine_is_continuous.integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)

/-- The squared sine has an average over the circle. -/
private lemma circle_sine_squared_is_integrable :
    Integrable (fun angle => CIRCLE_SINE angle ^ 2)
      (AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
  (circle_sine_is_continuous.pow 2).integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)

/-- The squared cosine has an average over the circle. -/
private lemma circle_cosine_squared_is_integrable :
    Integrable (fun angle => CIRCLE_COSINE angle ^ 2)
      (AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
  (circle_cosine_is_continuous.pow 2).integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)

/-- The sine averages to zero round the circle: half a turn on, it is its own
negative, and a uniform angle half a turn on is a uniform angle. -/
private lemma average_sine_round_the_circle_is_zero :
    ∫ angle, CIRCLE_SINE angle
      ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) = 0 := by
  have half_turn_on :
      ∫ angle, CIRCLE_SINE (((Real.pi : ℝ) : AddCircle (2 * PI)) + angle)
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI)))
        = ∫ angle, CIRCLE_SINE angle
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
    integral_add_left_eq_self CIRCLE_SINE _
  have negated :
      ∫ angle, CIRCLE_SINE (((Real.pi : ℝ) : AddCircle (2 * PI)) + angle)
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI)))
        = -∫ angle, CIRCLE_SINE angle
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
    (integral_congr_ae (Eventually.of_forall circle_sine_half_a_turn_on)).trans
      (integral_neg CIRCLE_SINE)
  linarith

/-- The squared sine averages to a half round the circle: a quarter turn on it
is the squared cosine, and the two add up to one. -/
private lemma average_squared_sine_round_the_circle_is_a_half :
    ∫ angle, CIRCLE_SINE angle ^ 2
      ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) = 1 / 2 := by
  have quarter_turn_on :
      ∫ angle, CIRCLE_SINE (((Real.pi / 2 : ℝ) : AddCircle (2 * PI)) + angle) ^
          2
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI)))
        = ∫ angle, CIRCLE_SINE angle ^ 2
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
    integral_add_left_eq_self (fun angle => CIRCLE_SINE angle ^ 2) _
  have turned :
      ∫ angle, CIRCLE_SINE (((Real.pi / 2 : ℝ) : AddCircle (2 * PI)) + angle) ^
          2
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI)))
        = ∫ angle, CIRCLE_COSINE angle ^ 2
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
    integral_congr_ae (Eventually.of_forall fun angle =>
      congrArg (· ^ 2) (circle_sine_a_quarter_turn_on angle))
  have the_two_add_up :
      ∫ angle, CIRCLE_COSINE angle ^ 2
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI)))
        + ∫ angle, CIRCLE_SINE angle ^ 2
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) = 1 := by
    rw [← integral_add circle_cosine_squared_is_integrable
        circle_sine_squared_is_integrable]
    simp [circle_cosine_squared_plus_sine_squared_is_one]
  linarith

/-- **The average squared miss of a random-phase sine.** At one data point,
averaged over the phase: the label squared plus half the amplitude squared.
The frequency and the input do not appear. -/
theorem average_squared_miss_of_a_random_phase_sine_is_the_label_squared_plus_half_the_amplitude_squared
    (amplitude frequency : ℝ)
    (data_point : DataPoint ℝ) :
    let sine         := MAKE_RANDOM_PHASE_SINE amplitude frequency
    let squared_miss := fun phase : AddCircle (2 * PI) =>
      GET_RESIDUAL_LOSS (fun residual => residual ^ 2) (sine.eval phase)
          data_point
    let label        := GET_LABEL data_point
    ∫ phase, squared_miss phase ∂sine.prior = label ^ 2 + amplitude ^ 2 / 2
        := by
  unfold_named_pieces
  set label := GET_LABEL data_point with label_def
  -- A uniform phase plus a fixed angle is a uniform phase.
  have fixed_angle_does_not_matter :
      ∫ phase, (label - amplitude * CIRCLE_SINE
            (((frequency * GET_INPUT data_point : ℝ) : AddCircle (2 * PI))
                + phase)) ^ 2
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI)))
        = ∫ angle, (label - amplitude * CIRCLE_SINE angle) ^ 2
          ∂(AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
    integral_add_left_eq_self (fun angle => (label - amplitude * CIRCLE_SINE
        angle) ^ 2) _
  refine Eq.trans fixed_angle_does_not_matter ?_
  -- Multiply the square out: a constant, a multiple of the sine, a multiple
  -- of the squared sine.
  have multiplied_out : ∀ angle : AddCircle (2 * PI),
      (label - amplitude * CIRCLE_SINE angle) ^ 2
        = label ^ 2 - 2 * label * amplitude * CIRCLE_SINE angle
          + amplitude ^ 2 * CIRCLE_SINE angle ^ 2 := fun angle => by ring
  have cross_is_integrable :
      Integrable (fun angle => 2 * label * amplitude * CIRCLE_SINE angle)
        (AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
    circle_sine_is_integrable.const_mul _
  have first_two_are_integrable :
      Integrable (fun angle => label ^ 2 - 2 * label * amplitude * CIRCLE_SINE
          angle)
        (AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
    (integrable_const _).sub cross_is_integrable
  have last_is_integrable :
      Integrable (fun angle => amplitude ^ 2 * CIRCLE_SINE angle ^ 2)
        (AddCircle.haarAddCircle : Measure (AddCircle (2 * PI))) :=
    circle_sine_squared_is_integrable.const_mul _
  simp only [multiplied_out]
  rw [integral_add first_two_are_integrable last_is_integrable,
    integral_sub (integrable_const _) cross_is_integrable,
    integral_const_mul (amplitude ^ 2) (fun angle => CIRCLE_SINE angle ^ 2),
    integral_const_mul (2 * label * amplitude) CIRCLE_SINE,
    average_sine_round_the_circle_is_zero,
        average_squared_sine_round_the_circle_is_a_half]
  simp
  ring

/-- **The average squared miss of a heated sine.** The label squared plus half
the squared faded amplitude. -/
theorem average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared
    (amplitude frequency : ℝ)
    (time : ℝ≥0)
    (data_point : DataPoint ℝ) :
    let heated_sine  := MAKE_HEATED_RANDOM_PHASE_SINE amplitude frequency time
    let squared_miss := fun phase : AddCircle (2 * PI) =>
      GET_RESIDUAL_LOSS (fun residual => residual ^ 2) (heated_sine.eval phase)
          data_point
    let label        := GET_LABEL data_point
    let fade         := GET_FADE frequency time
    ∫ phase, squared_miss phase ∂heated_sine.prior
      = label ^ 2 + (amplitude * fade) ^ 2 / 2 :=
  average_squared_miss_of_a_random_phase_sine_is_the_label_squared_plus_half_the_amplitude_squared
    (amplitude * GET_FADE frequency time) frequency data_point

/-- **More heat, lower loss.** For a sine that is not flat already, the average
squared miss at every data point falls as the heat time grows. So the loss is
not flat in the heat time: it reads the fade. -/
theorem more_heat_lowers_the_average_squared_miss_of_a_random_phase_sine
    {amplitude frequency : ℝ}
    (amplitude_ne_zero : amplitude ≠ 0)
    (frequency_ne_zero : frequency ≠ 0)
    {time later_time : ℝ≥0}
    (time_is_earlier : time < later_time)
    (data_point : DataPoint ℝ) :
    let average_squared_miss := fun heat_time : ℝ≥0 =>
      let heated_sine := MAKE_HEATED_RANDOM_PHASE_SINE amplitude frequency
          heat_time
      ∫ phase : AddCircle (2 * PI),
        GET_RESIDUAL_LOSS (fun residual => residual ^ 2) (heated_sine.eval
            phase) data_point
        ∂heated_sine.prior
    average_squared_miss later_time < average_squared_miss time := by
  unfold_named_pieces
  refine lt_of_eq_of_lt
    (average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared
      amplitude frequency later_time data_point) ?_
  refine lt_of_lt_of_eq ?_
    (average_squared_miss_of_a_heated_sine_is_the_label_squared_plus_half_the_faded_amplitude_squared
      amplitude frequency time data_point).symm
  show GET_LABEL data_point ^ 2 + (amplitude * GET_FADE frequency later_time) ^
      2 / 2
    < GET_LABEL data_point ^ 2 + (amplitude * GET_FADE frequency time) ^ 2 / 2
  have frequency_squared_pos : 0 < frequency ^ 2 := by positivity
  have real_time_is_earlier : (time : ℝ) < later_time := by exact_mod_cast
      time_is_earlier
  have fade_is_smaller : GET_FADE frequency later_time < GET_FADE frequency
      time :=
    Real.exp_lt_exp.mpr (by nlinarith)
  have later_fade_pos : 0 < GET_FADE frequency later_time := Real.exp_pos _
  have amplitude_squared_pos : 0 < amplitude ^ 2 := by positivity
  have squares_are_ordered :
      GET_FADE frequency later_time ^ 2 < GET_FADE frequency time ^ 2 := by
    nlinarith
  nlinarith [mul_lt_mul_of_pos_left squares_are_ordered amplitude_squared_pos]

/-! ## Claim 4, warp: only inside the faded band -/

/-- **A small warp fits a heated sine to any target in its faded band.** The
warp moves each input by at most half a wave, as for the sine before heat. -/
theorem a_small_warp_fits_a_heated_sine_to_any_target_in_its_faded_band
    (amplitude : ℝ)
    {frequency : ℝ}
    (frequency_pos : 0 < frequency)
    (time : ℝ≥0)
    (phase : AddCircle (2 * PI))
    (target : RealFunction)
    (target_stays_in_faded_band :
      ∀ input, IS_IN_SINE_BAND (amplitude * GET_FADE frequency time)
          (target input)) :
    let sine        := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase
    let heated_sine := APPLY_HEAT time sine
    let max_shift   := PI / frequency  -- half a wave
    ∃ warp : Warp,
      let moves_each_input_a_little :=
        ∀ input, dist input (warp input) ≤ max_shift
      let hits_the_target :=
        ∀ input, heated_sine (warp input) = target input
      moves_each_input_a_little ∧ hits_the_target := by
  unfold_named_pieces
  rw [heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude]
  exact sine_fits_any_target_in_its_band_after_a_small_warp
    (amplitude * GET_FADE frequency time) frequency_pos phase target
        target_stays_in_faded_band

/-- **No warp fits a heated sine to a target that leaves its faded band.** A
warp only chooses where to read the curve, and the curve is nowhere that high. -/
theorem no_warp_fits_a_heated_sine_to_a_target_that_leaves_its_faded_band
    (amplitude frequency : ℝ)
    (time : ℝ≥0)
    (phase : AddCircle (2 * PI))
    (target : RealFunction)
    {input : ℝ}
    (target_leaves_the_faded_band :
      |amplitude| * GET_FADE frequency time < |target input|) :
    let sine        := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval phase
    let heated_sine := APPLY_HEAT time sine
    ¬ ∃ warp : Warp, ∀ input, heated_sine (warp input) = target input := by
  unfold_named_pieces
  rw [heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude]
  rintro ⟨warp, hits_the_target⟩
  have curve_is_low :=
    random_phase_sine_stays_in_its_band (amplitude * GET_FADE frequency time)
        frequency phase
      (warp input)
  rw [hits_the_target input, size_of_the_faded_amplitude] at curve_is_low
  linarith

/-! ## All four claims, when the heat is in proportion to the wavelength squared -/

/-- **Heat in proportion.** Give each frequency the heat time `exponent /
frequency²`: smoothing over a fixed share of the wavelength. Then the fade is
the same number `exp(-exponent)` at every frequency, and the heated sines are
the sines of one smaller amplitude. -/
theorem heat_in_proportion_to_the_wavelength_squared_turns_every_sine_into_the_sine_of_one_smaller_amplitude
    (amplitude exponent frequency : ℝ)
    (time : ℝ≥0)
    (time_is_in_proportion : frequency ^ 2 * time = exponent)
    (phase : AddCircle (2 * PI)) :
    let smaller_amplitude := amplitude * Real.exp (-exponent)
    let sine              := (MAKE_RANDOM_PHASE_SINE amplitude frequency).eval
        phase
    let smaller_sine      := (MAKE_RANDOM_PHASE_SINE smaller_amplitude
        frequency).eval phase
    let heated_sine       := APPLY_HEAT time sine
    heated_sine = smaller_sine := by
  unfold_named_pieces
  rw [heat_keeps_a_random_phase_sine_a_random_phase_sine_of_a_faded_amplitude]
  show (MAKE_RANDOM_PHASE_SINE (amplitude * Real.exp (-(frequency ^ 2 * time)))
      frequency).eval phase
    = _
  rw [time_is_in_proportion]

/-- **The squiggly line theorem, after heat in proportion.** By the theorem
above the heated sines are the sines of amplitude `amplitude * exp(-exponent)`,
so the four claims hold for them as they stand, with the smaller amplitude: for
labels and targets in the smaller band. -/
theorem squiggly_line_theorem_after_heat_in_proportion_to_the_wavelength_squared
    (amplitude exponent : ℝ)
    {loss_fn : RealFunction}
    (loss_is_measurable : Measurable loss_fn)
    {data_distribution : DataDistribution}
    [IsProbabilityMeasure data_distribution]
    (labels_in_smaller_band :
      ARE_LABELS_ALMOST_SURELY_IN_BAND (amplitude * Real.exp (-exponent))
          data_distribution) :
    let smaller_amplitude := amplitude * Real.exp (-exponent)
    DISTANCE_IS_SQUEEZED smaller_amplitude ∧
    DISTANCE_VANISHES smaller_amplitude data_distribution ∧
    LOSS_IS_FLAT smaller_amplitude loss_fn data_distribution ∧
    WARP_FITS_ANY_TARGET smaller_amplitude :=
  squiggly_line_theorem (amplitude * Real.exp (-exponent)) loss_is_measurable
      labels_in_smaller_band

end SquigglyLine
