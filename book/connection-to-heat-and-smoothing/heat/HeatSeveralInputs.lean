/-
Heat on inputs of any dimension.

`book/connection-to-heat-and-smoothing/heat/README.md` has the plain English of
every proof here.

The input is now a point of a finite-dimensional space with a length (think of
`R^d`), and heat averages over a ball of noise: the shift is `sqrt(2 * time)`
times a standard normal vector, which has mean square `2 * time * d`.

One fact does most of the work. A standard normal vector can be built as a
standard normal number along any one direction `u`, plus the part across `u`
of an independent standard normal vector. So heat in many dimensions is heat in
ONE dimension along `u`, averaged over the part across. Every bound that holds
for each line holds for the average.

What changes with the dimension `d` and what does not:

* a bounded curve still gets the slope limit `bound / sqrt(π * time)`, with no
  `d` in it, in every direction;
* a curve with a slope limit is moved by at most `slope_limit * sqrt(2 * time *
  d)`, so the cost grows with the dimension, and the product of the two bounds
  is at most `bound * slope_limit * sqrt(2 * d / π)`;
* one wave of frequency vector `waves` is faded by `exp(-|waves|² * time)`,
  and its worst error within a ball is the one-input formula with the length of
  `waves` as the frequency;
* noise on the input is heat plus a charge of at most `slope_limit² *
  spread² * d`.

Definitions:

| Name             | Meaning                                              |
|------------------|------------------------------------------------------|
| `APPLY_HEAT_IN`  | the average of the curve over a ball of noise        |
| `GET_PLANE_WAVE` | `amplitude * sin(<waves, input> + phase)`            |

Theorems:

* `a_standard_normal_vector_is_a_number_along_a_direction_plus_the_rest_across`
* `heated_bounded_curve_of_many_inputs_has_slope_at_most_bound_over_root_pi_time`
* `heat_moves_a_curve_of_many_inputs_by_at_most_the_average_capped_distance`
* `heat_moves_the_clipped_cone_of_many_inputs_by_exactly_that_much`
* `average_length_of_the_noise_is_at_most_root_two_time_dimension`
* `heat_moves_a_slope_limit_curve_of_many_inputs_by_at_most_slope_limit_times_root`
* `heat_keeps_a_slope_limit_on_many_inputs`
* `slope_times_error_on_many_inputs_is_at_most_bound_slope_limit_root_two_dimension_over_pi`
* `heat_fades_a_plane_wave_by_the_length_of_its_frequency_squared`
* `heated_plane_wave_is_within_the_one_input_worst_error`
* `heated_plane_wave_reaches_the_one_input_worst_error`
* `a_short_shift_fits_a_heated_plane_wave_to_any_value_in_its_faded_band`
* `input_noise_on_many_inputs_is_heat_plus_a_charge_at_most_slope_spread_dimension`
-/
import «connection-to-heat-and-smoothing».heat.HeatFourClaims
import Mathlib.Probability.Distributions.Gaussian.Multivariate

namespace SquigglyLine

open MeasureTheory ProbabilityTheory NNReal

variable {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
  [FiniteDimensional ℝ Space] [MeasurableSpace Space] [BorelSpace Space]

/-- **Heat on many inputs**: the average of the curve over a ball of noise.
Python: `curve(input + sqrt(2 * time) * randn(draws, d)).mean(0)`. -/
noncomputable def APPLY_HEAT_IN (time : ℝ≥0) (curve : Space → ℝ) : Space → ℝ :=
  fun input => ∫ shift, curve (input + √(2 * (time : ℝ)) • shift) ∂(stdGaussian Space)

/-- The part of a vector across a unit direction. -/
noncomputable abbrev GET_PART_ACROSS (direction vector : Space) : Space :=
  vector - (inner ℝ direction vector) • direction

/-- **A standard normal vector is a number along a direction plus the rest
across.** Both have the same Fourier transform. -/
theorem a_standard_normal_vector_is_a_number_along_a_direction_plus_the_rest_across
    (direction : Space)
    (direction_is_a_unit : ‖direction‖ = 1) :
    let built := fun pair : ℝ × Space =>
      pair.1 • direction + GET_PART_ACROSS direction pair.2
    let two_draws := (gaussianReal 0 1).prod (stdGaussian Space)
    two_draws.map built = stdGaussian Space := by
  unfold_named_pieces
  have built_is_continuous : Continuous fun pair : ℝ × Space =>
      pair.1 • direction + GET_PART_ACROSS direction pair.2 := by
    unfold GET_PART_ACROSS
    fun_prop
  refine Measure.ext_of_charFun (funext fun frequency => ?_)
  set along := inner ℝ direction frequency with along_def
  set across := GET_PART_ACROSS direction frequency with across_def
  have direction_with_itself : inner ℝ direction direction = (1 : ℝ) := by
    rw [real_inner_self_eq_norm_sq, direction_is_a_unit, one_pow]
  have inner_splits : ∀ pair : ℝ × Space,
      inner ℝ (pair.1 • direction + GET_PART_ACROSS direction pair.2) frequency
        = pair.1 * along + inner ℝ pair.2 across := by
    intro pair
    rw [across_def, along_def]
    unfold GET_PART_ACROSS
    rw [inner_add_left, inner_sub_left, inner_sub_right, real_inner_smul_left,
      real_inner_smul_left, real_inner_smul_right, real_inner_comm pair.2 direction]
    ring
  have lengths_add : along ^ 2 + ‖across‖ ^ 2 = ‖frequency‖ ^ 2 := by
    rw [across_def]
    unfold GET_PART_ACROSS
    rw [← along_def, norm_sub_sq_real, real_inner_smul_right, norm_smul,
      real_inner_comm, ← along_def, direction_is_a_unit, mul_one,
      Real.norm_eq_abs, sq_abs]
    ring
  rw [charFun_stdGaussian, charFun_apply,
    integral_map built_is_continuous.aemeasurable (by fun_prop)]
  have factored : ∀ pair : ℝ × Space,
      Complex.exp ((inner ℝ (pair.1 • direction
          + GET_PART_ACROSS direction pair.2) frequency : ℝ) * Complex.I)
        = Complex.exp ((along : ℂ) * (pair.1 : ℂ) * Complex.I)
          * Complex.exp ((inner ℝ pair.2 across : ℝ) * Complex.I) := by
    intro pair
    rw [← Complex.exp_add, inner_splits]
    congr 1
    push_cast
    ring
  simp only [factored]
  rw [integral_prod_mul (μ := gaussianReal 0 1) (ν := stdGaussian Space)
    (fun number : ℝ => Complex.exp ((along : ℂ) * (number : ℂ) * Complex.I))
    (fun vector : Space => Complex.exp ((inner ℝ vector across : ℝ) * Complex.I)),
    ← charFun_apply_real, ← charFun_apply, charFun_gaussianReal,
    charFun_stdGaussian, ← Complex.exp_add]
  congr 1
  have : (‖frequency‖ : ℂ) ^ 2 = (along : ℂ) ^ 2 + (‖across‖ : ℂ) ^ 2 := by
    exact_mod_cast lengths_add.symm
  rw [this]
  push_cast
  ring

/-- **Heat in many dimensions is heat along a line, averaged over the rest.** -/
private lemma heat_is_heat_along_a_line_averaged_over_the_rest
    (time : ℝ≥0)
    (curve : Space → ℝ)
    (curve_is_measurable : Measurable curve)
    (direction : Space)
    (direction_is_a_unit : ‖direction‖ = 1)
    (input : Space)
    (is_integrable : Integrable
      (fun shift => curve (input + √(2 * (time : ℝ)) • shift)) (stdGaussian Space)) :
    let base := fun other : Space =>
      input + √(2 * (time : ℝ)) • GET_PART_ACROSS direction other
    let line := fun other : Space => fun along : ℝ =>
      curve (base other + along • direction)
    ∀ step : ℝ, Integrable (fun shift =>
        curve (input + step • direction + √(2 * (time : ℝ)) • shift))
          (stdGaussian Space) →
      APPLY_HEAT_IN time curve (input + step • direction)
          = ∫ other, APPLY_HEAT time (line other) step ∂(stdGaussian Space)
        ∧ Integrable (fun other => APPLY_HEAT time (line other) step)
          (stdGaussian Space) := by
  intro base line step step_is_integrable
  set spread := √(2 * (time : ℝ)) with spread_def
  set built := fun pair : ℝ × Space =>
    pair.1 • direction + GET_PART_ACROSS direction pair.2 with built_def
  have built_is_measurable : Measurable built := by
    rw [built_def]
    unfold GET_PART_ACROSS
    fun_prop
  have law := a_standard_normal_vector_is_a_number_along_a_direction_plus_the_rest_across
    direction direction_is_a_unit
  simp only at law
  rw [← built_def] at law
  set integrand := fun shift : Space =>
    curve (input + step • direction + spread • shift) with integrand_def
  have integrand_measurable : Measurable integrand := by
    rw [integrand_def]
    exact curve_is_measurable.comp
      (measurable_const.add (measurable_id.const_smul spread))
  have on_pairs : Integrable (fun pair => integrand (built pair))
      ((gaussianReal 0 1).prod (stdGaussian Space)) := by
    have := (law.symm ▸ step_is_integrable :
      Integrable integrand (Measure.map built
        ((gaussianReal 0 1).prod (stdGaussian Space))))
    exact this.comp_measurable built_is_measurable
  have inner_is_heat : ∀ other : Space,
      ∫ number, integrand (built (number, other)) ∂(gaussianReal 0 1)
        = APPLY_HEAT time (line other) step := by
    intro other
    unfold APPLY_HEAT
    have scaled : gaussianReal 0 (2 * time)
        = (gaussianReal 0 1).map (spread * ·) := by
      rw [gaussianReal_map_const_mul, mul_zero, mul_one]
      congr 1
      apply NNReal.eq
      push_cast
      rw [spread_def, Real.sq_sqrt (by positivity)]
    have line_measurable : Measurable (line other) :=
      curve_is_measurable.comp
        (measurable_const.add (measurable_id.smul_const direction))
    have on_the_line : AEStronglyMeasurable
        (fun shift => line other (step + shift))
        ((gaussianReal 0 1).map (spread * ·)) :=
      (line_measurable.comp (measurable_const_add step)).aestronglyMeasurable
    rw [scaled, integral_map (measurable_const_mul spread).aemeasurable
      on_the_line]
    refine integral_congr_ae (ae_of_all _ fun number => ?_)
    show curve (input + step • direction
        + spread • (number • direction + GET_PART_ACROSS direction other))
      = curve (input + spread • GET_PART_ACROSS direction other
        + (step + spread * number) • direction)
    congr 1
    rw [smul_add, add_smul, mul_smul]
    abel
  constructor
  · show ∫ shift, integrand shift ∂(stdGaussian Space) = _
    conv_lhs => rw [← law]
    rw [integral_map built_is_measurable.aemeasurable
      integrand_measurable.aestronglyMeasurable, integral_prod_symm _ on_pairs]
    exact integral_congr_ae (ae_of_all _ inner_is_heat)
  · exact on_pairs.integral_prod_right.congr (ae_of_all _ inner_is_heat)

private lemma bounded_curve_is_integrable_under_the_noise
    (curve : Space → ℝ)
    (bound : ℝ)
    (curve_is_measurable : Measurable curve)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (spread : ℝ)
    (input : Space) :
    Integrable (fun shift => curve (input + spread • shift)) (stdGaussian Space) :=
  (integrable_const bound).mono'
    (curve_is_measurable.comp
      (measurable_const.add (measurable_id.const_smul spread))).aestronglyMeasurable
    (ae_of_all _ fun shift => by
      rw [Real.norm_eq_abs]; exact curve_is_bounded _)

/-- **A bounded curve of many inputs gets a slope limit, and the dimension is
not in it.** `bound / sqrt(π * time)` in every direction. -/
theorem heated_bounded_curve_of_many_inputs_has_slope_at_most_bound_over_root_pi_time
    (curve : Space → ℝ)
    (bound : ℝ≥0)
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (curve_is_measurable : Measurable curve)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound) :
    let slope_limit  : ℝ≥0 := Real.toNNReal (bound / Real.sqrt (PI * time))
    let heated_curve := APPLY_HEAT_IN time curve
    LipschitzWith slope_limit heated_curve := by
  unfold_named_pieces
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  by_cases same : other_input = input
  · simp [same]
  set gap := ‖other_input - input‖ with gap_def
  have gap_pos : 0 < gap := norm_pos_iff.mpr (sub_ne_zero.mpr same)
  set direction := gap⁻¹ • (other_input - input) with direction_def
  have direction_is_a_unit : ‖direction‖ = 1 := by
    rw [direction_def, norm_smul, norm_inv, Real.norm_of_nonneg gap_pos.le,
      ← gap_def, inv_mul_cancel₀ gap_pos.ne']
  have reaches : input + gap • direction = other_input := by
    rw [direction_def, smul_smul, mul_inv_cancel₀ gap_pos.ne', one_smul]
    abel
  have integrable_at := fun point =>
    bounded_curve_is_integrable_under_the_noise curve bound curve_is_measurable
      curve_is_bounded (√(2 * (time : ℝ))) point
  have split := heat_is_heat_along_a_line_averaged_over_the_rest time curve
    curve_is_measurable direction direction_is_a_unit input (integrable_at input)
  simp only at split
  have at_start := split 0 (integrable_at _)
  have at_end := split gap (integrable_at _)
  rw [zero_smul, add_zero] at at_start
  rw [reaches] at at_end
  set line := fun other : Space => fun along : ℝ =>
    curve (input + √(2 * (time : ℝ)) • GET_PART_ACROSS direction other
      + along • direction) with line_def
  have on_each_line : ∀ other : Space,
      ‖APPLY_HEAT time (line other) 0 - APPLY_HEAT time (line other) gap‖
        ≤ (Real.toNNReal (bound / Real.sqrt (PI * time)) : ℝ) * gap := by
    intro other
    have lipschitz :=
      heated_bounded_curve_has_slope_at_most_bound_over_root_pi_time (line other)
        bound time time_pos
        (curve_is_measurable.comp
          (measurable_const.add (measurable_id.smul_const direction)))
        (fun along => curve_is_bounded _)
    have := lipschitz.dist_le_mul 0 gap
    rwa [dist_eq_norm, Real.dist_eq, zero_sub, abs_neg,
      abs_of_pos gap_pos] at this
  rw [dist_eq_norm, dist_eq_norm, at_start.1, at_end.1,
    ← integral_sub at_start.2 at_end.2, norm_sub_rev input, ← gap_def]
  exact (norm_integral_le_of_norm_le_const (ae_of_all _ on_each_line)).trans
    (by simp)

/-- The length of the noise has a finite average. -/
private lemma length_of_the_noise_is_square_integrable :
    MemLp (fun shift : Space => ‖shift‖) 2 (stdGaussian Space) :=
  (IsGaussian.memLp_two_id (μ := stdGaussian Space)).norm

private lemma length_of_the_noise_is_integrable :
    Integrable (fun shift : Space => ‖shift‖) (stdGaussian Space) :=
  length_of_the_noise_is_square_integrable.integrable one_le_two

/-- The mean square length of a standard normal vector is the dimension. -/
private lemma mean_square_length_of_the_noise_is_the_dimension :
    ∫ shift : Space, ‖shift‖ ^ 2 ∂(stdGaussian Space)
      = Module.finrank ℝ Space := by
  set basis := stdOrthonormalBasis ℝ Space
  have each_coordinate : ∀ index,
      ∫ shift : Space, (inner ℝ (basis index) shift) ^ 2 ∂(stdGaussian Space)
        = 1 := by
    intro index
    have spread := variance_dual_stdGaussian (innerSL ℝ (basis index))
    rw [variance_of_integral_eq_zero (by fun_prop)
      (integral_strongDual_stdGaussian _)] at spread
    simpa [basis.orthonormal.1 index] using spread
  have coordinate_is_integrable : ∀ index, Integrable
      (fun shift : Space => (inner ℝ (basis index) shift) ^ 2)
      (stdGaussian Space) := fun index =>
    ((IsGaussian.memLp_two_id (μ := stdGaussian Space)).const_inner
      (𝕜 := ℝ) (basis index)).integrable_sq
  have as_coordinates : ∀ shift : Space,
      ‖shift‖ ^ 2 = ∑ index, (inner ℝ (basis index) shift) ^ 2 := by
    intro shift
    exact (basis.sum_sq_inner_right shift).symm
  simp only [as_coordinates]
  rw [integral_finsetSum _ fun index _ => coordinate_is_integrable index]
  simp [each_coordinate]

/-- **The average length of the noise is at most `sqrt(2 * time * d)`.** -/
theorem average_length_of_the_noise_is_at_most_root_two_time_dimension
    (time : ℝ≥0) :
    let dimension      := (Module.finrank ℝ Space : ℝ)
    let average_length :=
      ∫ shift : Space, ‖√(2 * (time : ℝ)) • shift‖ ∂(stdGaussian Space)
    average_length ≤ √(2 * time * dimension) := by
  unfold_named_pieces
  have mean_is_at_most :
      ∫ shift : Space, ‖shift‖ ∂(stdGaussian Space)
        ≤ √(Module.finrank ℝ Space) := by
    have spread_is_not_negative := variance_nonneg
      (fun shift : Space => ‖shift‖) (stdGaussian Space)
    rw [variance_eq_sub length_of_the_noise_is_square_integrable] at spread_is_not_negative
    simp only [Pi.pow_apply] at spread_is_not_negative
    rw [mean_square_length_of_the_noise_is_the_dimension] at spread_is_not_negative
    exact Real.le_sqrt_of_sq_le (by linarith)
  simp only [norm_smul, Real.norm_of_nonneg (Real.sqrt_nonneg _)]
  rw [integral_const_mul,
    Real.sqrt_mul (show (0 : ℝ) ≤ 2 * time by positivity),
    Real.sqrt_mul (show (0 : ℝ) ≤ 2 by norm_num)]
  exact mul_le_mul_of_nonneg_left mean_is_at_most (by positivity)

/-- **The exact cost on many inputs.** A curve bounded by `bound` with slope
limit `slope_limit` is moved by at most the average of
`min(slope_limit * |shift|, 2 * bound)`. -/
theorem heat_moves_a_curve_of_many_inputs_by_at_most_the_average_capped_distance
    (curve : Space → ℝ)
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (input : Space) :
    let movement := |APPLY_HEAT_IN time curve input - curve input|
    let ceiling  := ∫ shift : Space,
      min ((slope_limit : ℝ) * ‖√(2 * (time : ℝ)) • shift‖) (2 * bound)
        ∂(stdGaussian Space)
    movement ≤ ceiling := by
  unfold_named_pieces
  have curve_is_integrable :=
    bounded_curve_is_integrable_under_the_noise curve bound
      slope_is_bounded.continuous.measurable curve_is_bounded
      (√(2 * (time : ℝ))) input
  have capped_is_integrable : Integrable (fun shift : Space =>
      min ((slope_limit : ℝ) * ‖√(2 * (time : ℝ)) • shift‖) (2 * bound))
      (stdGaussian Space) := by
    refine (integrable_const (2 * (bound : ℝ))).mono' (by fun_prop)
      (ae_of_all _ fun shift => ?_)
    rw [Real.norm_of_nonneg (le_min (by positivity) (by positivity))]
    exact min_le_right _ _
  have centred : APPLY_HEAT_IN time curve input - curve input
      = ∫ shift, (curve (input + √(2 * (time : ℝ)) • shift) - curve input)
        ∂(stdGaussian Space) := by
    unfold APPLY_HEAT_IN
    rw [integral_sub curve_is_integrable (integrable_const _)]
    simp
  rw [centred, ← Real.norm_eq_abs]
  refine norm_integral_le_of_norm_le capped_is_integrable
    (ae_of_all _ fun shift => ?_)
  rw [Real.norm_eq_abs]
  refine le_min ?_ ?_
  · have gap := slope_is_bounded.dist_le_mul
      (input + √(2 * (time : ℝ)) • shift) input
    rwa [Real.dist_eq, dist_eq_norm, add_sub_cancel_left] at gap
  · refine (abs_sub _ _).trans ?_
    linarith [curve_is_bounded (input + √(2 * (time : ℝ)) • shift),
      curve_is_bounded input]

/-- **The cost is reached** by the cone cut off at the bound. -/
theorem heat_moves_the_clipped_cone_of_many_inputs_by_exactly_that_much
    (bound : ℝ≥0)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0) :
    let clipped_cone := fun input : Space =>
      min ((slope_limit : ℝ) * ‖input‖) (2 * bound) - bound
    let movement     := APPLY_HEAT_IN time clipped_cone 0 - clipped_cone 0
    let ceiling      := ∫ shift : Space,
      min ((slope_limit : ℝ) * ‖√(2 * (time : ℝ)) • shift‖) (2 * bound)
        ∂(stdGaussian Space)
    movement = ceiling := by
  unfold_named_pieces
  have capped_is_integrable : Integrable (fun shift : Space =>
      min ((slope_limit : ℝ) * ‖√(2 * (time : ℝ)) • shift‖) (2 * bound))
      (stdGaussian Space) := by
    refine (integrable_const (2 * (bound : ℝ))).mono' (by fun_prop)
      (ae_of_all _ fun shift => ?_)
    rw [Real.norm_of_nonneg (le_min (by positivity) (by positivity))]
    exact min_le_right _ _
  have tip : min ((slope_limit : ℝ) * ‖(0 : Space)‖) (2 * (bound : ℝ)) = 0 := by
    rw [norm_zero, mul_zero]
    exact min_eq_left (by positivity)
  unfold APPLY_HEAT_IN
  simp only [zero_add]
  rw [tip, integral_sub capped_is_integrable (integrable_const _)]
  simp

/-- **A curve of slope limit `slope_limit` is moved by at most `slope_limit *
sqrt(2 * time * d)`.** The dimension is in the cost. -/
theorem heat_moves_a_slope_limit_curve_of_many_inputs_by_at_most_slope_limit_times_root
    (curve : Space → ℝ)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (slope_is_bounded : LipschitzWith slope_limit curve)
    (input : Space) :
    let dimension := (Module.finrank ℝ Space : ℝ)
    let movement  := |APPLY_HEAT_IN time curve input - curve input|
    movement ≤ slope_limit * √(2 * time * dimension) := by
  unfold_named_pieces
  set spread := √(2 * (time : ℝ)) with spread_def
  have gap_is_small : ∀ shift : Space,
      ‖curve (input + spread • shift) - curve input‖
        ≤ slope_limit * ‖spread • shift‖ := by
    intro shift
    have gap := slope_is_bounded.dist_le_mul (input + spread • shift) input
    rwa [dist_eq_norm, dist_eq_norm, add_sub_cancel_left] at gap
  have length_is_integrable : Integrable
      (fun shift : Space => (slope_limit : ℝ) * ‖spread • shift‖)
      (stdGaussian Space) := by
    simp only [norm_smul]
    exact (length_of_the_noise_is_integrable.const_mul _).const_mul _
  have difference_is_integrable : Integrable
      (fun shift : Space => curve (input + spread • shift) - curve input)
      (stdGaussian Space) :=
    length_is_integrable.mono'
      ((slope_is_bounded.continuous.comp
        (continuous_const.add (continuous_id.const_smul spread))).sub
          continuous_const).aestronglyMeasurable
      (ae_of_all _ gap_is_small)
  have curve_is_integrable : Integrable
      (fun shift : Space => curve (input + spread • shift)) (stdGaussian Space) := by
    refine (difference_is_integrable.add (integrable_const (curve input))).congr
      (ae_of_all _ fun shift => ?_)
    simp
  have centred : APPLY_HEAT_IN time curve input - curve input
      = ∫ shift, (curve (input + spread • shift) - curve input)
        ∂(stdGaussian Space) := by
    unfold APPLY_HEAT_IN
    rw [integral_sub curve_is_integrable (integrable_const _)]
    simp [spread_def]
  rw [centred, ← Real.norm_eq_abs]
  refine (norm_integral_le_of_norm_le length_is_integrable
    (ae_of_all _ gap_is_small)).trans ?_
  rw [integral_const_mul]
  exact mul_le_mul_of_nonneg_left
    (average_length_of_the_noise_is_at_most_root_two_time_dimension
      (Space := Space) time) slope_limit.coe_nonneg

/-- **Heat keeps a slope limit on many inputs.** -/
theorem heat_keeps_a_slope_limit_on_many_inputs
    (curve : Space → ℝ)
    (bound : ℝ)
    (slope_limit : ℝ≥0)
    (time : ℝ≥0)
    (curve_is_bounded : ∀ input, |curve input| ≤ bound)
    (slope_is_bounded : LipschitzWith slope_limit curve) :
    LipschitzWith slope_limit (APPLY_HEAT_IN time curve) := by
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  have integrable_at := fun point =>
    bounded_curve_is_integrable_under_the_noise curve bound
      slope_is_bounded.continuous.measurable curve_is_bounded
      (√(2 * (time : ℝ))) point
  unfold APPLY_HEAT_IN
  rw [dist_eq_norm, ← integral_sub (integrable_at input) (integrable_at other_input)]
  refine (norm_integral_le_of_norm_le_const
    (C := slope_limit * dist input other_input)
    (ae_of_all _ fun shift => ?_)).trans (by simp)
  have gap := slope_is_bounded.dist_le_mul
    (input + √(2 * (time : ℝ)) • shift) (other_input + √(2 * (time : ℝ)) • shift)
  rwa [dist_add_right, dist_eq_norm] at gap

/-- **The product of the two bounds on many inputs** is at most `bound *
slope_limit * sqrt(2 * d / π)`, whatever the time. -/
theorem slope_times_error_on_many_inputs_is_at_most_bound_slope_limit_root_two_dimension_over_pi
    (bound slope_limit dimension time : ℝ)
    (bound_is_not_negative : 0 ≤ bound)
    (slope_limit_is_not_negative : 0 ≤ slope_limit)
    (dimension_is_not_negative : 0 ≤ dimension)
    (time_pos : 0 < time) :
    let slope_bound := bound / √(PI * time)
    let error_bound := slope_limit * √(2 * time * dimension)
    let ceiling     := bound * slope_limit * √(2 * dimension / PI)
    slope_bound * error_bound = ceiling := by
  unfold_named_pieces
  have pi_pos := Real.pi_pos
  have root_pi_time : 0 < √(PI * time) := Real.sqrt_pos.mpr (mul_pos pi_pos time_pos)
  have roots : √(2 * time * dimension) = √(PI * time) * √(2 * dimension / PI) := by
    rw [← Real.sqrt_mul (by positivity)]
    congr 1
    show 2 * time * dimension = Real.pi * time * (2 * dimension / Real.pi)
    field_simp
  rw [roots]
  field_simp

/-- **A wave on many inputs.**
Python: `amplitude * sin(waves @ input + phase)`. -/
noncomputable def GET_PLANE_WAVE
    (amplitude : ℝ) (waves : Space) (phase : ℝ) : Space → ℝ :=
  fun input => amplitude * Real.sin (inner ℝ waves input + phase)

private lemma plane_wave_is_bounded
    (amplitude : ℝ) (waves : Space) (phase : ℝ) (input : Space) :
    |GET_PLANE_WAVE amplitude waves phase input| ≤ |amplitude| := by
  unfold GET_PLANE_WAVE
  rw [abs_mul]
  exact mul_le_of_le_one_right (abs_nonneg _) (Real.abs_sin_le_one _)

/-- **Heat fades a wave by the length of its frequency vector squared.** -/
theorem heat_fades_a_plane_wave_by_the_length_of_its_frequency_squared
    (amplitude : ℝ)
    (waves : Space)
    (phase : ℝ)
    (time : ℝ≥0) :
    let fade        := Real.exp (-(‖waves‖ ^ 2 * time))
    let heated_wave := APPLY_HEAT_IN time (GET_PLANE_WAVE amplitude waves phase)
    let faded_wave  := GET_PLANE_WAVE (amplitude * fade) waves phase
    heated_wave = faded_wave := by
  unfold_named_pieces
  funext input
  by_cases waves_are_zero : waves = 0
  · simp [APPLY_HEAT_IN, GET_PLANE_WAVE, waves_are_zero]
  set length := ‖waves‖ with length_def
  have length_pos : 0 < length := norm_pos_iff.mpr waves_are_zero
  set direction := length⁻¹ • waves with direction_def
  have direction_is_a_unit : ‖direction‖ = 1 := by
    rw [direction_def, norm_smul, norm_inv, Real.norm_of_nonneg length_pos.le,
      ← length_def, inv_mul_cancel₀ length_pos.ne']
  have along_the_direction : inner ℝ waves direction = length := by
    rw [direction_def, real_inner_smul_right, real_inner_self_eq_norm_sq,
      ← length_def]
    field_simp
  have wave_is_measurable : Measurable (GET_PLANE_WAVE amplitude waves phase) := by
    unfold GET_PLANE_WAVE
    fun_prop
  have integrable_at := fun point =>
    bounded_curve_is_integrable_under_the_noise _ |amplitude| wave_is_measurable
      (plane_wave_is_bounded amplitude waves phase) (√(2 * (time : ℝ))) point
  have split := heat_is_heat_along_a_line_averaged_over_the_rest time _
    wave_is_measurable direction direction_is_a_unit input (integrable_at input)
  simp only at split
  have here := (split 0 (integrable_at _)).1
  rw [zero_smul, add_zero] at here
  rw [here]
  have across_is_unseen : ∀ other : Space,
      inner ℝ waves (GET_PART_ACROSS direction other) = 0 := by
    intro other
    unfold GET_PART_ACROSS
    rw [inner_sub_right, real_inner_smul_right, along_the_direction,
      direction_def, real_inner_smul_left]
    field_simp
    ring
  have on_each_line : ∀ other : Space,
      APPLY_HEAT time (fun along : ℝ => GET_PLANE_WAVE amplitude waves phase
          (input + √(2 * (time : ℝ)) • GET_PART_ACROSS direction other
            + along • direction)) 0
        = GET_PLANE_WAVE (amplitude * Real.exp (-(length ^ 2 * time)))
            waves phase input := by
    intro other
    have as_a_wave : (fun along : ℝ => GET_PLANE_WAVE amplitude waves phase
          (input + √(2 * (time : ℝ)) • GET_PART_ACROSS direction other
            + along • direction))
        = fun along => amplitude
            * Real.sin (length * along + (inner ℝ waves input + phase)) := by
      funext along
      unfold GET_PLANE_WAVE
      rw [inner_add_right, inner_add_right, real_inner_smul_right,
        real_inner_smul_right, across_is_unseen, along_the_direction]
      congr 2
      ring
    rw [as_a_wave]
    have heated := heat_keeps_a_wave_a_wave amplitude length
      (inner ℝ waves input + phase) time
    simp only at heated
    rw [heated]
    unfold GET_PLANE_WAVE
    simp
  simp only [on_each_line]
  simp

/-- **The worst error of a heated plane wave is the one-input formula**, with
the length of the frequency vector as the frequency: at every input within
`tolerance` of the data input. -/
theorem heated_plane_wave_is_within_the_one_input_worst_error
    (amplitude : ℝ)
    (waves : Space)
    (phase : ℝ)
    (tolerance : ℝ)
    (time : ℝ≥0)
    (data_input input : Space)
    (input_is_near : ‖input - data_input‖ ≤ tolerance)
    (tolerance_is_at_most_half_a_wavelength : ‖waves‖ * tolerance ≤ PI) :
    let wave         := GET_PLANE_WAVE amplitude waves phase
    let heated_wave  := APPLY_HEAT_IN time wave
    let robust_error := |heated_wave input - wave data_input|
    let worst_error  := GET_WAVE_WORST_ERROR amplitude ‖waves‖ tolerance time
    robust_error ≤ worst_error := by
  unfold_named_pieces
  rw [heat_fades_a_plane_wave_by_the_length_of_its_frequency_squared]
  -- the turn, written as `‖waves‖` times a distance along a line
  have turn_is_small : |inner ℝ waves (input - data_input)| ≤ ‖waves‖ * tolerance :=
    (abs_real_inner_le_norm _ _).trans
      (mul_le_mul_of_nonneg_left input_is_near (norm_nonneg _))
  have tolerance_is_not_negative : 0 ≤ tolerance :=
    (norm_nonneg _).trans input_is_near
  by_cases waves_are_zero : waves = 0
  · simp [GET_PLANE_WAVE, GET_WAVE_WORST_ERROR, waves_are_zero]
    ring_nf
    simp
  have length_pos : 0 < ‖waves‖ := norm_pos_iff.mpr waves_are_zero
  set along := inner ℝ waves (input - data_input) / ‖waves‖ with along_def
  have along_is_near : |along - 0| ≤ tolerance := by
    rw [sub_zero, along_def, abs_div, abs_of_pos length_pos, div_le_iff₀ length_pos,
      mul_comm tolerance]
    exact turn_is_small
  have on_the_line := heated_wave_is_within_its_worst_error amplitude ‖waves‖
    (inner ℝ waves data_input + phase) tolerance time 0 along along_is_near
    (by rwa [abs_of_pos length_pos])
  have heated := heat_keeps_a_wave_a_wave amplitude ‖waves‖
    (inner ℝ waves data_input + phase) time
  simp only at on_the_line heated
  rw [heated] at on_the_line
  have angle : ‖waves‖ * along + (inner ℝ waves data_input + phase)
      = inner ℝ waves input + phase := by
    rw [along_def, mul_div_cancel₀ _ length_pos.ne', inner_sub_right]
    ring
  simp only [angle, mul_zero, zero_add] at on_the_line
  exact on_the_line

/-- **The formula is reached** in the ball, for a frequency vector that is not
zero. -/
theorem heated_plane_wave_reaches_the_one_input_worst_error
    (amplitude : ℝ)
    (waves : Space)
    (waves_are_not_zero : waves ≠ 0)
    (phase : ℝ)
    (tolerance : ℝ)
    (tolerance_is_not_negative : 0 ≤ tolerance)
    (time : ℝ≥0) :
    let wave        := GET_PLANE_WAVE amplitude waves phase
    let heated_wave := APPLY_HEAT_IN time wave
    let worst_error := GET_WAVE_WORST_ERROR amplitude ‖waves‖ tolerance time
    ∃ data_input input,
      ‖input - data_input‖ ≤ tolerance
        ∧ |heated_wave input - wave data_input| = worst_error := by
  unfold_named_pieces
  have length_pos : 0 < ‖waves‖ := norm_pos_iff.mpr waves_are_not_zero
  obtain ⟨data_along, along, is_near, reached⟩ :=
    heated_wave_reaches_its_worst_error amplitude ‖waves‖ phase tolerance time
      length_pos.ne' tolerance_is_not_negative
  have heated := heat_keeps_a_wave_a_wave amplitude ‖waves‖ phase time
  simp only at heated
  rw [heated] at reached
  set direction := ‖waves‖⁻¹ • waves with direction_def
  have direction_is_a_unit : ‖direction‖ = 1 := by
    rw [direction_def, norm_smul, norm_inv, norm_norm,
      inv_mul_cancel₀ length_pos.ne']
  have angle_at : ∀ number : ℝ,
      inner ℝ waves (number • direction) = ‖waves‖ * number := by
    intro number
    rw [direction_def, real_inner_smul_right, real_inner_smul_right,
      real_inner_self_eq_norm_sq]
    field_simp
  refine ⟨data_along • direction, along • direction, ?_, ?_⟩
  · rw [← sub_smul, norm_smul, direction_is_a_unit, mul_one, Real.norm_eq_abs]
    exact is_near
  · rw [heat_fades_a_plane_wave_by_the_length_of_its_frequency_squared]
    unfold GET_PLANE_WAVE
    rw [angle_at, angle_at]
    exact reached

/-- **A short shift fits a heated plane wave to any value in its faded band.**
The shift is at most half a wave long. No shift reaches a value outside the
band, since the heated wave stays inside it. -/
theorem a_short_shift_fits_a_heated_plane_wave_to_any_value_in_its_faded_band
    (amplitude : ℝ)
    (waves : Space)
    (waves_are_not_zero : waves ≠ 0)
    (phase : ℝ)
    (time : ℝ≥0)
    (input : Space)
    (target : ℝ)
    (target_is_in_the_band :
      |target| ≤ |amplitude| * Real.exp (-(‖waves‖ ^ 2 * time))) :
    let heated_wave := APPLY_HEAT_IN time (GET_PLANE_WAVE amplitude waves phase)
    let half_wave   := PI / ‖waves‖
    ∃ warped, ‖warped - input‖ ≤ half_wave ∧ heated_wave warped = target := by
  unfold_named_pieces
  have length_pos : 0 < ‖waves‖ := norm_pos_iff.mpr waves_are_not_zero
  set direction := ‖waves‖⁻¹ • waves with direction_def
  have direction_is_a_unit : ‖direction‖ = 1 := by
    rw [direction_def, norm_smul, norm_inv, norm_norm,
      inv_mul_cancel₀ length_pos.ne']
  set faded := amplitude * Real.exp (-(‖waves‖ ^ 2 * time)) with faded_def
  set curve := fun number : ℝ =>
    faded * Real.sin (‖waves‖ * number + (inner ℝ waves input + phase))
    with curve_def
  -- the one-input warp, along the line through `input` in the direction of the waves
  obtain ⟨number, number_is_short, number_hits⟩ :
      ∃ number : ℝ, |number| ≤ PI / ‖waves‖ ∧ curve number = target := by
    have size : |target| ≤ |faded| := by
      rw [faded_def, abs_mul, abs_of_pos (Real.exp_pos _)]
      exact target_is_in_the_band
    have fits := sine_fits_any_target_in_its_band_after_a_small_warp
      faded length_pos ((inner ℝ waves input + phase : ℝ) : AddCircle (2 * PI))
      (fun _ => target) (fun _ => abs_le.mp size)
    simp only at fits
    obtain ⟨warp, moves_little, hits⟩ := fits
    refine ⟨warp 0, ?_, ?_⟩
    · have := moves_little 0
      rwa [Real.dist_eq, zero_sub, abs_neg] at this
    · have := hits 0
      rwa [random_phase_sine_is_the_usual_sine] at this
  refine ⟨input + number • direction, ?_, ?_⟩
  · rw [add_sub_cancel_left, norm_smul, direction_is_a_unit, mul_one,
      Real.norm_eq_abs]
    exact number_is_short
  · rw [heat_fades_a_plane_wave_by_the_length_of_its_frequency_squared, ← number_hits]
    unfold GET_PLANE_WAVE
    rw [curve_def, faded_def]
    simp only
    congr 2
    rw [inner_add_right, direction_def, real_inner_smul_right,
      real_inner_smul_right, real_inner_self_eq_norm_sq]
    field_simp
    ring

/-- **Noise on many inputs is heat plus a charge**, and the charge is at most
`slope_limit² * spread² * d`. -/
theorem input_noise_on_many_inputs_is_heat_plus_a_charge_at_most_slope_spread_dimension
    (curve : Space → ℝ)
    (bound : ℝ)
    (slope_limit : ℝ≥0)
    (noise_spread : ℝ≥0)
    (input : Space)
    (label : ℝ)
    (curve_is_bounded : ∀ point, |curve point| ≤ bound)
    (slope_is_bounded : LipschitzWith slope_limit curve) :
    let noisy_output := fun shift : Space => curve (input + (noise_spread : ℝ) • shift)
    let time         : ℝ≥0 := noise_spread ^ 2 / 2
    let noisy_loss   :=
      ∫ shift, (noisy_output shift - label) ^ 2 ∂(stdGaussian Space)
    let heated_loss  := (APPLY_HEAT_IN time curve input - label) ^ 2
    let charge       := variance noisy_output (stdGaussian Space)
    let ceiling      :=
      (slope_limit : ℝ) ^ 2 * noise_spread ^ 2 * Module.finrank ℝ Space
    noisy_loss = heated_loss + charge ∧ charge ≤ ceiling := by
  unfold_named_pieces
  have same_spread : √(2 * ((noise_spread ^ 2 / 2 : ℝ≥0) : ℝ)) = noise_spread := by
    push_cast
    rw [mul_div_cancel₀ _ two_ne_zero, Real.sqrt_sq noise_spread.coe_nonneg]
  have output_is_measurable : Measurable fun shift : Space =>
      curve (input + (noise_spread : ℝ) • shift) :=
    slope_is_bounded.continuous.measurable.comp
      (measurable_const.add (measurable_id.const_smul _))
  have output_is_square_integrable : MemLp
      (fun shift : Space => curve (input + (noise_spread : ℝ) • shift)) 2
      (stdGaussian Space) :=
    MemLp.of_bound output_is_measurable.aestronglyMeasurable bound
      (ae_of_all _ fun shift => by
        rw [Real.norm_eq_abs]; exact curve_is_bounded _)
  constructor
  · have output_is_integrable :=
      output_is_square_integrable.integrable one_le_two
    have square_is_integrable := output_is_square_integrable.integrable_sq
    -- expand the square around the mean of the noisy output, which is the heat
    unfold APPLY_HEAT_IN
    rw [same_spread, variance_eq_sub output_is_square_integrable]
    simp only [Pi.pow_apply]
    have expanded : ∀ shift : Space,
        (curve (input + (noise_spread : ℝ) • shift) - label) ^ 2
          = curve (input + (noise_spread : ℝ) • shift) ^ 2
            - 2 * label * curve (input + (noise_spread : ℝ) • shift)
            + label ^ 2 := fun shift => by ring
    simp only [expanded]
    have first_two : Integrable (fun shift : Space =>
        curve (input + (noise_spread : ℝ) • shift) ^ 2
          - 2 * label * curve (input + (noise_spread : ℝ) • shift))
        (stdGaussian Space) :=
      square_is_integrable.sub (output_is_integrable.const_mul _)
    rw [integral_add first_two (integrable_const _),
      integral_sub square_is_integrable (output_is_integrable.const_mul _),
      integral_const_mul]
    simp
    ring
  · have centred := variance_sub_const (μ := stdGaussian Space)
      output_is_measurable.aestronglyMeasurable (curve input)
    rw [← centred]
    refine (variance_le_expectation_sq
      (output_is_measurable.sub_const _).aestronglyMeasurable).trans ?_
    have square_of_length : Integrable (fun shift : Space => ‖shift‖ ^ 2)
        (stdGaussian Space) :=
      length_of_the_noise_is_square_integrable.integrable_sq
    have each : ∀ shift : Space,
        (curve (input + (noise_spread : ℝ) • shift) - curve input) ^ 2
          ≤ (slope_limit : ℝ) ^ 2 * noise_spread ^ 2 * ‖shift‖ ^ 2 := by
      intro shift
      have gap := slope_is_bounded.dist_le_mul
        (input + (noise_spread : ℝ) • shift) input
      rw [Real.dist_eq, dist_eq_norm, add_sub_cancel_left, norm_smul,
        Real.norm_of_nonneg noise_spread.coe_nonneg] at gap
      have := mul_self_le_mul_self (abs_nonneg _) gap
      rw [abs_mul_abs_self] at this
      nlinarith
    refine (integral_mono_of_nonneg (ae_of_all _ fun _ => sq_nonneg _)
      (square_of_length.const_mul _) (ae_of_all _ each)).trans (le_of_eq ?_)
    rw [integral_const_mul, mean_square_length_of_the_noise_is_the_dimension]

end SquigglyLine
