/-
The slope of a Fourier-series lift, a lower bound on how far it moves,
aliasing of a sampled wave, the variance of random features, and the Gaussian
kernel for vectors. For the page on Fourier features and position signals.

In plain English.

* **The slope of the series lift** is `√Σ (amplitude k × k)²`. Each circle
  moves two inputs apart by at most its frequency times their gap, and the
  squares of the circles add. No smaller number works: the lift moves at
  exactly that speed at every input.
* **A lower bound.** A chord of an angle of at most half a turn is at least
  `2 / π` times its arc (Jordan's inequality). So while the fastest circle has
  turned by at most half a turn, the lifted points are at least `2 / π` times
  the slope times the gap apart.
* **Aliasing.** At the inputs `2π i / count` a wave of frequency `frequency`
  is the wave of frequency `frequency + turns × count`, and the wave of
  frequency `turns × count - frequency` with its phase turned round: the
  extra angle is a whole number of turns at every sample.
* **The variance of random features.** The kernel of `count` random
  frequencies is the average of `count` cosines. Each is between `-1` and `1`,
  so its variance is at most one, and the variances of independent terms add.
* **The Gaussian kernel for vectors.** With independent bell-curve
  frequencies, one for each coordinate, `exp (i × Σ frequency × gap)` is a
  product of independent factors, and each factor averages to a bell of its
  own gap.

Theorems:
* `series_lift_stretches_at_most_by_the_root_of_the_summed_squares`
* `no_smaller_slope_limit_fits_the_series_lift`
* `series_lift_moves_at_least_two_over_pi_of_its_slope_within_half_a_turn`
* `sampled_wave_is_the_same_at_frequencies_a_multiple_of_the_count_apart`
* `variance_of_the_average_of_independent_random_cosines_is_at_most_one_over_the_count`
* `random_vector_frequencies_give_the_bump_of_the_length_of_the_gap`
-/
import Mathlib.Probability.Moments.Variance
import Mathlib.Analysis.Calculus.Deriv.Pi
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.MeasureTheory.Integral.Pi
import «fundamentals-strong-directions-first».«strong-directions-first».KernelSpectrum
import «connection-to-the-shape-of-a-network».«the-lift».RandomFourier

namespace SquigglyLine

open Real Finset MeasureTheory ProbabilityTheory
open scoped NNReal

section SeriesLift

variable (frequency_count : ℕ) (amplitude : ℕ → ℝ)

/-- The slope of the series lift: `√Σ (amplitude k × k)²`. -/
noncomputable def GET_SERIES_LIFT_SLOPE : ℝ :=
  √(∑ frequency ∈ Icc 1 frequency_count, (amplitude frequency * frequency) ^ 2)

/-- The squared distance of two lifted inputs is a sum of squared chords. -/
theorem squared_distance_of_series_lifts_is_a_sum_of_chords
    (input other_input : ℝ) :
    ‖LIFT_BY_FOURIER_SERIES frequency_count amplitude input
        - LIFT_BY_FOURIER_SERIES frequency_count amplitude other_input‖ ^ 2
      = ∑ frequency ∈ Icc 1 frequency_count,
          amplitude frequency ^ 2 * (2 - 2 * cos (frequency * (input - other_input))) := by
  rw [EuclideanSpace.norm_sq_eq, Fintype.sum_prod_type, ← Finset.sum_coe_sort (Icc 1 frequency_count)]
  refine Finset.sum_congr rfl fun frequency _ => ?_
  simp only [Fin.sum_univ_two, LIFT_BY_FOURIER_SERIES, PiLp.sub_apply, Real.norm_eq_abs, sq_abs,
    if_true, one_ne_zero, if_false]
  rw [mul_sub ((frequency : ℕ) : ℝ), cos_sub]
  linear_combination
    amplitude frequency ^ 2 * sin_sq_add_cos_sq (((frequency : ℕ) : ℝ) * input)
      + amplitude frequency ^ 2 * sin_sq_add_cos_sq (((frequency : ℕ) : ℝ) * other_input)

/-- **The series lift stretches by at most `√Σ (amplitude k × k)²`.** -/
theorem series_lift_stretches_at_most_by_the_root_of_the_summed_squares :
    let slope_limit : ℝ≥0 := ⟨GET_SERIES_LIFT_SLOPE frequency_count amplitude, sqrt_nonneg _⟩
    LipschitzWith slope_limit (LIFT_BY_FOURIER_SERIES frequency_count amplitude) := by
  intro slope_limit
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  have sum_nonneg_here : 0 ≤ ∑ frequency ∈ Icc 1 frequency_count,
      (amplitude frequency * frequency) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
  have squares : dist (LIFT_BY_FOURIER_SERIES frequency_count amplitude input)
        (LIFT_BY_FOURIER_SERIES frequency_count amplitude other_input) ^ 2
      ≤ (GET_SERIES_LIFT_SLOPE frequency_count amplitude * dist input other_input) ^ 2 := by
    rw [dist_eq_norm, squared_distance_of_series_lifts_is_a_sum_of_chords, mul_pow,
      GET_SERIES_LIFT_SLOPE, sq_sqrt sum_nonneg_here, Real.dist_eq, sq_abs, Finset.sum_mul]
    refine Finset.sum_le_sum fun frequency _ => ?_
    have chord := one_sub_sq_div_two_le_cos (x := (frequency : ℝ) * (input - other_input))
    nlinarith [sq_nonneg (amplitude frequency)]
  exact le_of_pow_le_pow_left₀ two_ne_zero
    (mul_nonneg (sqrt_nonneg _) dist_nonneg) squares

/-- **And no smaller slope limit fits.** -/
theorem no_smaller_slope_limit_fits_the_series_lift
    {slope_limit : ℝ≥0}
    (slope_is_bounded :
      LipschitzWith slope_limit (LIFT_BY_FOURIER_SERIES frequency_count amplitude)) :
    GET_SERIES_LIFT_SLOPE frequency_count amplitude ≤ slope_limit := by
  set velocity : EuclideanSpace ℝ (↥(Icc 1 frequency_count) × Fin 2) :=
    WithLp.toLp 2 fun feature =>
      if feature.2 = 0 then 0 else amplitude (feature.1 : ℕ) * (feature.1 : ℕ) with velocity_def
  have moves : HasDerivAt (LIFT_BY_FOURIER_SERIES frequency_count amplitude) velocity 0 := by
    have each : HasDerivAt
        (fun (input : ℝ) (feature : ↥(Icc 1 frequency_count) × Fin 2) =>
          if feature.2 = 0
            then amplitude (feature.1 : ℕ) * cos ((feature.1 : ℕ) * input)
            else amplitude (feature.1 : ℕ) * sin ((feature.1 : ℕ) * input))
        (fun feature => if feature.2 = 0 then 0 else amplitude (feature.1 : ℕ) * (feature.1 : ℕ))
        0 := by
      refine hasDerivAt_pi.mpr fun feature => ?_
      have inner : HasDerivAt (fun input : ℝ => ((feature.1 : ℕ) : ℝ) * input)
          ((feature.1 : ℕ) : ℝ) 0 := by
        simpa using (hasDerivAt_id (0 : ℝ)).const_mul ((feature.1 : ℕ) : ℝ)
      by_cases is_cosine : feature.2 = 0
      · simp only [is_cosine, if_true]
        simpa using (inner.cos).const_mul (amplitude (feature.1 : ℕ))
      · simp only [is_cosine, if_false]
        simpa using (inner.sin).const_mul (amplitude (feature.1 : ℕ))
    exact ((PiLp.continuousLinearEquiv 2 ℝ
      (fun _ : ↥(Icc 1 frequency_count) × Fin 2 => ℝ)).symm.hasFDerivAt.comp_hasDerivAt
      (0 : ℝ) each)
  have speed : ‖velocity‖ = GET_SERIES_LIFT_SLOPE frequency_count amplitude := by
    rw [EuclideanSpace.norm_eq, GET_SERIES_LIFT_SLOPE, Fintype.sum_prod_type,
      ← Finset.sum_coe_sort (Icc 1 frequency_count)]
    refine congrArg _ (Finset.sum_congr rfl fun frequency _ => ?_)
    simp [velocity_def, Fin.sum_univ_two]
  rw [← speed]
  exact moves.le_of_lipschitz slope_is_bounded

/-- **A lower bound.** While the fastest circle has turned by at most half a
turn, the lifted points are at least `2 / π × slope × gap` apart. -/
theorem series_lift_moves_at_least_two_over_pi_of_its_slope_within_half_a_turn
    {input other_input : ℝ}
    (within_half_a_turn : frequency_count * |input - other_input| ≤ π) :
    let lifted := LIFT_BY_FOURIER_SERIES frequency_count amplitude
    let slope := GET_SERIES_LIFT_SLOPE frequency_count amplitude
    2 / π * slope * dist input other_input ≤ dist (lifted input) (lifted other_input) := by
  intro lifted slope
  have sum_nonneg_here : 0 ≤ ∑ frequency ∈ Icc 1 frequency_count,
      (amplitude frequency * frequency) ^ 2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
  have squares : (2 / π * slope * dist input other_input) ^ 2
      ≤ dist (lifted input) (lifted other_input) ^ 2 := by
    rw [dist_eq_norm (lifted input), squared_distance_of_series_lifts_is_a_sum_of_chords,
      mul_pow, mul_pow]
    simp only [slope, GET_SERIES_LIFT_SLOPE, sq_sqrt sum_nonneg_here, Real.dist_eq, sq_abs]
    rw [Finset.mul_sum, Finset.sum_mul]
    refine Finset.sum_le_sum fun frequency inside => ?_
    set half_angle := (frequency : ℝ) * |input - other_input| / 2 with half_angle_def
    have half_nonneg : 0 ≤ half_angle := by positivity
    have half_small : half_angle ≤ π / 2 := by
      have frequency_le : (frequency : ℝ) ≤ frequency_count := by
        exact_mod_cast (Finset.mem_Icc.mp inside).2
      have := mul_le_mul_of_nonneg_right frequency_le (abs_nonneg (input - other_input))
      rw [half_angle_def]
      linarith
    have jordan := mul_le_sin half_nonneg half_small
    have chord : 2 - 2 * cos (frequency * (input - other_input)) = 4 * sin half_angle ^ 2 := by
      have same_cos : cos (frequency * (input - other_input)) = cos (2 * half_angle) := by
        rw [← cos_abs, abs_mul, Nat.abs_cast]
        congr 1
        rw [half_angle_def]
        ring
      rw [same_cos, cos_two_mul']
      linear_combination -2 * sin_sq_add_cos_sq half_angle
    have squared_jordan := pow_le_pow_left₀ (by positivity) jordan 2
    have expand : (2 / π) ^ 2 * (amplitude frequency * frequency) ^ 2 * (input - other_input) ^ 2
        = amplitude frequency ^ 2 * (4 * (2 / π * half_angle) ^ 2) := by
      rw [half_angle_def, ← sq_abs (input - other_input)]
      ring
    rw [chord, expand]
    exact mul_le_mul_of_nonneg_left (by linarith) (sq_nonneg _)
  exact le_of_pow_le_pow_left₀ two_ne_zero dist_nonneg squares

end SeriesLift

/-- **Aliasing.** At the inputs `2π index / count`, a wave has the same values
at the frequencies `frequency`, `frequency + turns × count` and, with the phase
turned round, `turns × count - frequency`. -/
theorem sampled_wave_is_the_same_at_frequencies_a_multiple_of_the_count_apart
    {input_count : ℕ}
    (input_count_pos : 0 < input_count)
    (frequency turns : ℤ)
    (phase : ℝ)
    (index : ℕ) :
    let input := 2 * π * index / input_count
    let wave := cos (frequency * input - phase)
    cos ((frequency + turns * input_count : ℤ) * input - phase) = wave
      ∧ cos ((turns * input_count - frequency : ℤ) * input + phase) = wave := by
  intro input wave
  have count_ne : (input_count : ℝ) ≠ 0 := by exact_mod_cast input_count_pos.ne'
  have whole : ((turns * input_count : ℤ) : ℝ) * input
      = ((turns * index : ℤ) : ℝ) * (2 * π) := by
    simp only [input]
    push_cast
    field_simp
  constructor
  · have split : ((frequency + turns * input_count : ℤ) : ℝ) * input - phase
        = (frequency * input - phase) + ((turns * index : ℤ) : ℝ) * (2 * π) := by
      rw [← whole]
      push_cast
      ring
    rw [split, cos_add_int_mul_two_pi]
  · have split : ((turns * input_count - frequency : ℤ) : ℝ) * input + phase
        = -(frequency * input - phase) + ((turns * index : ℤ) : ℝ) * (2 * π) := by
      rw [← whole]
      push_cast
      ring
    rw [split, cos_add_int_mul_two_pi, cos_neg]

/-- **The variance of random features is at most one over their number.** -/
theorem variance_of_the_average_of_independent_random_cosines_is_at_most_one_over_the_count
    {Outcomes : Type*} [MeasurableSpace Outcomes]
    (probability : Measure Outcomes) [IsProbabilityMeasure probability]
    {count : ℕ}
    (count_pos : 0 < count)
    (frequencies : Fin count → Outcomes → ℝ)
    (frequencies_measurable : ∀ j, Measurable (frequencies j))
    (independent : Pairwise fun j other => frequencies j ⟂ᵢ[probability] frequencies other)
    (gap : ℝ) :
    let average_kernel : Outcomes → ℝ := fun outcome =>
      (∑ j, cos (frequencies j outcome * gap)) / count
    variance average_kernel probability ≤ 1 / count := by
  intro average_kernel
  have wave_measurable : Measurable fun frequency : ℝ => cos (frequency * gap) := by fun_prop
  set term : Fin count → Outcomes → ℝ := fun j outcome => cos (frequencies j outcome * gap)
    with term_def
  have term_in_square : ∀ j, MemLp (term j) 2 probability := fun j =>
    MemLp.of_bound (wave_measurable.comp (frequencies_measurable j)).aestronglyMeasurable 1
      (Filter.Eventually.of_forall fun outcome => by
        rw [Real.norm_eq_abs]
        exact abs_cos_le_one _)
  have each_at_most_one : ∀ j, variance (term j) probability ≤ 1 := by
    intro j
    have mean_square := variance_le_expectation_sq (μ := probability)
      (X := term j) (term_in_square j).aestronglyMeasurable
    refine mean_square.trans ?_
    calc ∫ outcome, (term j ^ 2) outcome ∂probability
        ≤ ∫ _outcome, (1 : ℝ) ∂probability := by
          refine integral_mono (term_in_square j).integrable_sq (integrable_const _) fun outcome => ?_
          exact cos_sq_le_one _
      _ = 1 := by simp
  have variance_of_sum : variance (∑ j, term j) probability ≤ count := by
    rw [IndepFun.variance_sum (fun j _ => term_in_square j)
      fun j _ other _ differ => (independent differ).comp wave_measurable wave_measurable]
    calc ∑ j, variance (term j) probability ≤ ∑ _j : Fin count, (1 : ℝ) :=
          Finset.sum_le_sum fun j _ => each_at_most_one j
      _ = count := by simp
  have as_scaled : average_kernel = fun outcome => (count : ℝ)⁻¹ * (∑ j, term j) outcome := by
    funext outcome
    simp only [average_kernel, term_def, Finset.sum_apply, div_eq_inv_mul]
  have count_real : (0 : ℝ) < count := by exact_mod_cast count_pos
  rw [as_scaled, variance_const_mul]
  calc (count : ℝ)⁻¹ ^ 2 * variance (∑ j, term j) probability
      ≤ (count : ℝ)⁻¹ ^ 2 * count :=
        mul_le_mul_of_nonneg_left variance_of_sum (sq_nonneg _)
    _ = 1 / count := by field_simp

/-- **The Gaussian kernel for vectors.** Draw one frequency for each
coordinate, independently, from the bell curve of variance `variance`. The
mean of `cos (Σ frequency × gap)` is `exp (-variance × |gap|² / 2)`. -/
theorem random_vector_frequencies_give_the_bump_of_the_length_of_the_gap
    {Coordinates : Type*} [Fintype Coordinates]
    (variance : ℝ≥0)
    (gap : Coordinates → ℝ) :
    let bell_curve := gaussianReal 0 variance
    let frequency_law := Measure.pi fun _ : Coordinates => bell_curve
    let average_kernel := ∫ frequencies, cos (∑ i, frequencies i * gap i) ∂frequency_law
    let squared_length := ∑ i, gap i ^ 2
    average_kernel = exp (-(variance * squared_length) / 2) := by
  intro bell_curve frequency_law average_kernel squared_length
  set factor : Coordinates → ℝ → ℂ := fun i frequency =>
    Complex.exp ((frequency * gap i : ℝ) * Complex.I) with factor_def
  have one_coordinate (i : Coordinates) :
      ∫ frequency, factor i frequency ∂bell_curve
        = Complex.exp (-(variance * gap i ^ 2) / 2) := by
    have characteristic := charFun_gaussianReal (μ := 0) (v := variance) (gap i)
    rw [charFun_apply_real] at characteristic
    have same : (fun frequency => factor i frequency)
        = fun x : ℝ => Complex.exp ((gap i : ℂ) * x * Complex.I) := by
      funext x
      simp only [factor_def]
      push_cast
      ring_nf
    rw [same, characteristic]
    congr 1
    push_cast
    ring
  have product : ∫ frequencies, ∏ i, factor i (frequencies i) ∂frequency_law
      = ∏ i, ∫ frequency, factor i frequency ∂bell_curve :=
    integral_fintype_prod_eq_prod (μ := fun _ : Coordinates => bell_curve) factor
  have joined (frequencies : Coordinates → ℝ) :
      ∏ i, factor i (frequencies i)
        = Complex.exp ((∑ i, frequencies i * gap i : ℝ) * Complex.I) := by
    simp only [factor_def]
    rw [← Complex.exp_sum, Complex.ofReal_sum, Finset.sum_mul]
  have integrable : Integrable
      (fun frequencies : Coordinates → ℝ =>
        Complex.exp ((∑ i, frequencies i * gap i : ℝ) * Complex.I)) frequency_law := by
    refine Integrable.of_bound (Measurable.aestronglyMeasurable (by fun_prop)) 1
      (Filter.Eventually.of_forall fun frequencies => ?_)
    rw [Complex.norm_exp_ofReal_mul_I]
  have real_part : average_kernel
      = (∫ frequencies, Complex.exp ((∑ i, frequencies i * gap i : ℝ) * Complex.I)
          ∂frequency_law).re := by
    rw [← RCLike.re_eq_complex_re, ← integral_re integrable]
    refine integral_congr_ae (Filter.Eventually.of_forall fun frequencies => ?_)
    simp only [RCLike.re_eq_complex_re, Complex.exp_ofReal_mul_I_re]
  have value : ∫ frequencies, Complex.exp ((∑ i, frequencies i * gap i : ℝ) * Complex.I)
        ∂frequency_law
      = ((exp (-(variance * squared_length) / 2) : ℝ) : ℂ) := by
    simp only [← joined]
    rw [product, Finset.prod_congr rfl fun i _ => one_coordinate i, ← Complex.exp_sum,
      Complex.ofReal_exp]
    congr 1
    simp only [squared_length]
    push_cast
    rw [Finset.mul_sum, ← Finset.sum_neg_distrib, Finset.sum_div]
  rw [real_part, value, Complex.ofReal_re]

end SquigglyLine
