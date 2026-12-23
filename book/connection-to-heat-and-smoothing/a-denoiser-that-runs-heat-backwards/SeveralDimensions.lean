/-
The denoiser that runs heat backwards, in several dimensions, and the density
of the noisy points.

`book/connection-to-heat-and-smoothing/a-denoiser-that-runs-heat-backwards/README.md`
has the pictures and the measurements. The plain English of the proofs is here.

**The slope in several dimensions.** The ideal denoiser is the average of the
training points, each weighted by its share. Move the noisy input by a small
step `v`. The score of the point `x_i` changes by `⟨x_i - input, v⟩ / noise²`,
so its share changes by the share times the part of that change that is above
the average change. Adding up the points, the output moves by
`(1 / noise²) * sum_i share_i * ⟨x_i - output, v⟩ * (x_i - output)`. That is
the weighted covariance of the training points about the output, applied to
`v`, over the noise squared.

**Depth.** The squared distance `‖input - x_i‖²` is
`‖input‖² - 2⟨x_i, input⟩ + ‖x_i‖²`. The first term is the same for every
point and a softmax does not see it. What is left is linear in the input. So
the ideal denoiser is one linear layer, a softmax and one linear layer, in
every number of dimensions.

**The density of the noisy points.** Pick a training point at random and add
noise from a bell curve of variance `2 * time`. The average of any bounded
function over the result is the average over the points of the heated function,
and also the integral of the function against one bell per point, averaged. So
that average of bells is the density of the noisy points, and it is what heat
for `time` makes of the training points. Heating it for `more` time gives the
density for `time + more`: two bells multiply to a bell, by completing the
square. It is a constant times the bell sum, so its log has the same slope, and
Tweedie's formula holds with heat time in place of the noise level.

Definitions:

| Name                  | Meaning                                                   |
|-----------------------|-----------------------------------------------------------|
| `GET_HEATED_DENSITY`  | one bell of variance `2 * time` per point, averaged       |

Theorems:

* `ideal_denoiser_in_any_number_of_dimensions_has_the_slope_of_the_weighted_covariance_over_noise_squared`
* `the_ideal_denoiser_in_any_number_of_dimensions_is_one_hidden_softmax_layer`
* `the_average_over_noisy_points_is_the_integral_against_the_heated_density`
* `heating_the_density_of_the_noisy_points_gives_the_density_at_more_noise`
* `tweedies_formula_holds_for_the_heated_density_of_the_training_points`
-/
import «connection-to-heat-and-smoothing».«a-denoiser-that-runs-heat-backwards».HeatBackwards
import Mathlib.Analysis.InnerProductSpace.Calculus

namespace SquigglyLine

open MeasureTheory ProbabilityTheory NNReal
open scoped RealInnerProductSpace

section AnyDimension

variable {Examples : Type*} [Fintype Examples] [Nonempty Examples]
variable {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]

/-- **The slope of the ideal denoiser in several dimensions.** Moving the noisy
input by `step` moves the output by the weighted covariance of the examples
about the output, applied to `step`, over the noise squared. The weights are
the shares of the denoiser. -/
theorem ideal_denoiser_in_any_number_of_dimensions_has_the_slope_of_the_weighted_covariance_over_noise_squared
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space) :
    let scores := fun j =>
      -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)
    let shares := APPLY_SOFTMAX scores
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    let offset := fun i => examples i - denoised   -- from the output to an example
    let covariance :=
      ∑ i, shares i • (innerSL ℝ (offset i)).smulRight (offset i)
    let denoiser := DENOISE_IDEALLY noise_level examples
    HasFDerivAt denoiser ((noise_level ^ 2)⁻¹ • covariance) noisy_input := by
  unfold_named_pieces
  set bell : Examples → Space → ℝ := fun i input =>
    Real.exp (-‖input - examples i‖ ^ 2 / (2 * noise_level ^ 2)) with bell_def
  set total : ℝ := ∑ j, bell j noisy_input with total_def
  have total_pos : 0 < total :=
    Finset.sum_pos (fun _ _ => Real.exp_pos _) Finset.univ_nonempty
  have denoiser_is_a_ratio :
      DENOISE_IDEALLY noise_level examples
        = fun input => (∑ j, bell j input)⁻¹ • ∑ i, bell i input • examples i := by
    funext input
    simp only [DENOISE_IDEALLY, ATTEND, APPLY_SOFTMAX, Finset.smul_sum,
      smul_smul, bell_def]
    exact Finset.sum_congr rfl fun i _ => by rw [div_eq_inv_mul]
  have bell_has_slope (i : Examples) :
      HasFDerivAt (bell i)
        (bell i noisy_input • (noise_level ^ 2)⁻¹ •
          innerSL ℝ (examples i - noisy_input)) noisy_input := by
    have square := ((hasFDerivAt_id noisy_input).sub_const (examples i)).norm_sq
    have exponent : HasFDerivAt
        (fun input : Space => -‖input - examples i‖ ^ 2 / (2 * noise_level ^ 2))
        ((noise_level ^ 2)⁻¹ • innerSL ℝ (examples i - noisy_input))
        noisy_input := by
      have scaled := square.const_mul (-(2 * noise_level ^ 2)⁻¹)
      simp only [id_eq] at scaled
      have same_function :
          (fun input : Space => -‖input - examples i‖ ^ 2 / (2 * noise_level ^ 2))
            = fun input => -(2 * noise_level ^ 2)⁻¹ * ‖input - examples i‖ ^ 2 := by
        funext input
        ring
      rw [same_function]
      refine scaled.congr_fderiv ?_
      ext step
      simp [two_smul]
      ring
    exact exponent.exp
  have total_has_slope := HasFDerivAt.fun_sum (u := Finset.univ)
    fun i (_ : i ∈ Finset.univ) => bell_has_slope i
  have top_has_slope := HasFDerivAt.fun_sum (u := Finset.univ)
    fun i (_ : i ∈ Finset.univ) => (bell_has_slope i).smul_const (examples i)
  have inverse_has_slope :=
    (hasDerivAt_inv total_pos.ne').comp_hasFDerivAt noisy_input total_has_slope
  have ratio_has_slope := inverse_has_slope.smul top_has_slope
  rw [denoiser_is_a_ratio]
  refine ratio_has_slope.congr_fderiv ?_
  ext step
  set output : Space := total⁻¹ • ∑ i, bell i noisy_input • examples i
    with output_def
  have share_is_the_bell_over_the_total (i : Examples) :
      APPLY_SOFTMAX
          (fun j => -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)) i
        = total⁻¹ * bell i noisy_input := by
    simp only [APPLY_SOFTMAX, total_def, bell_def, div_eq_inv_mul]
  have denoised_is_the_output :
      DENOISE_IDEALLY noise_level examples noisy_input = output :=
    congrFun denoiser_is_a_ratio noisy_input
  have denoised_output :
      (∑ j, bell j noisy_input)⁻¹ • ∑ i, bell i noisy_input • examples i
        = output := rfl
  rw [denoiser_is_a_ratio] at denoised_is_the_output
  simp only [share_is_the_bell_over_the_total, denoised_output]
  simp only [add_apply, smul_apply,
    ContinuousLinearMap.smulRight_apply, sum_apply,
    innerSL_apply_apply, Function.comp_apply, smul_eq_mul, ← total_def]
  -- the weighted sum of the offsets is zero
  have offsets_cancel :
      ∑ i, (total⁻¹ * bell i noisy_input) • (examples i - output) = 0 := by
    have shares_add_to_one : ∑ i, total⁻¹ * bell i noisy_input = 1 := by
      rw [← Finset.mul_sum, ← total_def, inv_mul_cancel₀ total_pos.ne']
    simp only [smul_sub, Finset.sum_sub_distrib, ← Finset.sum_smul,
      shares_add_to_one, one_smul]
    rw [sub_eq_zero, output_def, Finset.smul_sum]
    exact Finset.sum_congr rfl fun i _ => by rw [smul_smul]
  have output_as_a_sum :
      ∑ i, (total⁻¹ * bell i noisy_input) • examples i = output := by
    rw [output_def, Finset.smul_sum]
    exact Finset.sum_congr rfl fun i _ => by rw [smul_smul]
  set second : Space :=
    ∑ i, (total⁻¹ * bell i noisy_input * ⟪examples i, step⟫) • examples i
    with second_def
  have covariance_side :
      ∑ i, (total⁻¹ * bell i noisy_input) •
          (⟪examples i - output, step⟫ • (examples i - output))
        = second - ⟪output, step⟫ • output := by
    have split (i : Examples) :
        (total⁻¹ * bell i noisy_input) •
            (⟪examples i - output, step⟫ • (examples i - output))
          = ((total⁻¹ * bell i noisy_input * ⟪examples i, step⟫) • examples i
              - (total⁻¹ * bell i noisy_input * ⟪examples i, step⟫) • output)
            - ⟪output, step⟫ •
                ((total⁻¹ * bell i noisy_input) • (examples i - output)) := by
      rw [inner_sub_left]
      module
    have first_moment :
        ∑ i, total⁻¹ * bell i noisy_input * ⟪examples i, step⟫
          = ⟪output, step⟫ := by
      rw [← output_as_a_sum, sum_inner]
      exact Finset.sum_congr rfl fun i _ => by rw [real_inner_smul_left]
    rw [Finset.sum_congr rfl fun i _ => split i, Finset.sum_sub_distrib,
      ← Finset.smul_sum, offsets_cancel, smul_zero, sub_zero,
      Finset.sum_sub_distrib, ← Finset.sum_smul, first_moment, ← second_def]
  rw [covariance_side]
  -- the two sums of the slope of the ratio
  have top_side :
      total⁻¹ • ∑ i, (bell i noisy_input *
          ((noise_level ^ 2)⁻¹ * ⟪examples i - noisy_input, step⟫)) • examples i
        = (noise_level ^ 2)⁻¹ • (second - ⟪noisy_input, step⟫ • output) := by
    rw [← output_as_a_sum, second_def, Finset.smul_sum, Finset.smul_sum,
      ← Finset.sum_sub_distrib, Finset.smul_sum]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [inner_sub_left]
    module
  have bottom_side :
      (-(total ^ 2)⁻¹ * ∑ i, bell i noisy_input *
          ((noise_level ^ 2)⁻¹ * ⟪examples i - noisy_input, step⟫)) •
        (∑ i, bell i noisy_input • examples i)
        = -((noise_level ^ 2)⁻¹ *
            (⟪output, step⟫ - ⟪noisy_input, step⟫)) • output := by
    have slope_of_total :
        total⁻¹ * ∑ i, bell i noisy_input *
            ((noise_level ^ 2)⁻¹ * ⟪examples i - noisy_input, step⟫)
          = (noise_level ^ 2)⁻¹ *
              (⟪output, step⟫ - ⟪noisy_input, step⟫) := by
      have expand :
          ⟪output, step⟫ - ⟪noisy_input, step⟫
            = ∑ i, total⁻¹ * bell i noisy_input *
                (⟪examples i, step⟫ - ⟪noisy_input, step⟫) := by
        simp only [mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul,
          ← Finset.mul_sum]
        rw [← total_def, inv_mul_cancel₀ total_pos.ne', one_mul,
          ← output_as_a_sum, sum_inner]
        simp only [real_inner_smul_left]
      rw [expand, Finset.mul_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ => ?_
      rw [inner_sub_left]
      ring
    rw [← slope_of_total, output_def]
    module
  rw [top_side, bottom_side]
  module

omit [Nonempty Examples] in
/-- **One hidden softmax layer is enough, in every number of dimensions.** The
ideal denoiser scores each example by a linear layer (weights
`example / noise²`, bias `-‖example‖² / (2 noise²)`), takes a softmax and
returns the examples weighted by it. More layers add no function. -/
theorem the_ideal_denoiser_in_any_number_of_dimensions_is_one_hidden_softmax_layer
    (noise_level : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space) :
    let weights := fun i => (noise_level ^ 2)⁻¹ • examples i
    let bias := fun i => -‖examples i‖ ^ 2 / (2 * noise_level ^ 2)
    let hidden := APPLY_SOFTMAX fun i => ⟪weights i, noisy_input⟫ + bias i
    let two_layers := ∑ i, hidden i • examples i
    DENOISE_IDEALLY noise_level examples noisy_input = two_layers := by
  unfold_named_pieces
  unfold DENOISE_IDEALLY ATTEND
  refine Finset.sum_congr rfl fun i _ => ?_
  congr 1
  set common : ℝ := -‖noisy_input‖ ^ 2 / (2 * noise_level ^ 2) with common_def
  have split_the_score (j : Examples) :
      Real.exp (-‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2))
        = Real.exp common * Real.exp
            (⟪(noise_level ^ 2)⁻¹ • examples j, noisy_input⟫
              + -‖examples j‖ ^ 2 / (2 * noise_level ^ 2)) := by
    rw [← Real.exp_add, norm_sub_sq_real, real_inner_smul_left,
      real_inner_comm noisy_input (examples j), common_def]
    congr 1
    ring
  simp only [APPLY_SOFTMAX, split_the_score, ← Finset.mul_sum]
  rw [mul_div_mul_left _ _ (Real.exp_pos common).ne']

end AnyDimension

/-! ### The density of the noisy points is the heated density of the training points -/

section Density

variable {Examples : Type*} [Fintype Examples]

/-- One bell of variance `2 * time` on each training point, averaged over the
points. Python:
`np.mean(np.exp(-(point - examples) ** 2 / (4 * time))) / np.sqrt(4 * np.pi * time)`. -/
noncomputable def GET_HEATED_DENSITY
    (time : ℝ≥0)
    (examples : Examples → ℝ)
    (point : ℝ) : ℝ :=
  (Fintype.card Examples : ℝ)⁻¹ *
    ∑ i, gaussianPDFReal (examples i) (2 * time) point

/-- **The density of the noisy points.** For every bounded function, the average
over the training points of the function heated for `time` (the average over a
random point plus noise of variance `2 * time`) is the integral of the function
against the average of one bell per point. -/
theorem the_average_over_noisy_points_is_the_integral_against_the_heated_density
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (examples : Examples → ℝ)
    (test : ℝ → ℝ)
    (test_is_measurable : Measurable test)
    (ceiling : ℝ)
    (test_is_bounded : ∀ point, |test point| ≤ ceiling) :
    let count := (Fintype.card Examples : ℝ)
    let average_over_noisy_points :=
      count⁻¹ * ∑ i, APPLY_HEAT time test (examples i)
    let integral_against_the_density :=
      ∫ point, test point * GET_HEATED_DENSITY time examples point
    average_over_noisy_points = integral_against_the_density := by
  unfold_named_pieces
  have variance_ne : (2 * time : ℝ≥0) ≠ 0 :=
    mul_ne_zero two_ne_zero time_pos.ne'
  have heated_at (centre : ℝ) :
      APPLY_HEAT time test centre
        = ∫ point, gaussianPDFReal centre (2 * time) point * test point := by
    have moved :
        APPLY_HEAT time test centre
          = ∫ point, test point ∂(gaussianReal centre (2 * time)) := by
      have shifted := gaussianReal_map_const_add
        (μ := 0) (v := 2 * time) centre
      rw [zero_add] at shifted
      rw [← shifted, integral_map (by fun_prop)
        test_is_measurable.aestronglyMeasurable]
      rfl
    rw [moved, integral_gaussianReal_eq_integral_smul variance_ne]
    simp only [smul_eq_mul]
  have each_is_integrable (centre : ℝ) :
      Integrable fun point =>
        test point * gaussianPDFReal centre (2 * time) point :=
    (integrable_gaussianPDFReal centre (2 * time)).bdd_mul
      test_is_measurable.aestronglyMeasurable
      (ae_of_all _ fun point => by
        rw [Real.norm_eq_abs]; exact test_is_bounded point)
  simp only [GET_HEATED_DENSITY]
  have pull_the_count_out :
      (fun point => test point * ((Fintype.card Examples : ℝ)⁻¹ *
          ∑ i, gaussianPDFReal (examples i) (2 * time) point))
        = fun point => (Fintype.card Examples : ℝ)⁻¹ *
            ∑ i, test point * gaussianPDFReal (examples i) (2 * time) point := by
    funext point
    rw [← Finset.mul_sum]
    ring
  rw [pull_the_count_out, integral_const_mul,
    integral_finsetSum _ fun i _ => each_is_integrable (examples i)]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [heated_at]
  exact integral_congr_ae (ae_of_all _ fun point => mul_comm _ _)

/-- Heating one bell adds the variances: completing the square. -/
lemma heating_one_bell_gives_the_wider_bell
    (time more_time : ℝ≥0)
    (time_pos : 0 < time)
    (more_time_pos : 0 < more_time)
    (centre point : ℝ) :
    APPLY_HEAT more_time (gaussianPDFReal centre (2 * time)) point
      = gaussianPDFReal centre (2 * (time + more_time)) point := by
  have noise_ne : (2 * more_time : ℝ≥0) ≠ 0 :=
    mul_ne_zero two_ne_zero more_time_pos.ne'
  set v : ℝ := ((2 * time : ℝ≥0) : ℝ) with v_def
  set w : ℝ := ((2 * more_time : ℝ≥0) : ℝ) with w_def
  have v_pos : 0 < v := by
    rw [v_def]; exact_mod_cast mul_pos two_pos time_pos
  have w_pos : 0 < w := by
    rw [w_def]; exact_mod_cast mul_pos two_pos more_time_pos
  have sum_is_the_variance :
      ((2 * (time + more_time) : ℝ≥0) : ℝ) = v + w := by
    rw [v_def, w_def]; push_cast; ring
  set narrow : ℝ≥0 := ⟨v * w / (v + w), by positivity⟩ with narrow_def
  have narrow_ne : narrow ≠ 0 := by
    intro is_zero
    have value : v * w / (v + w) = 0 := congrArg NNReal.toReal is_zero
    have : 0 < v * w / (v + w) := by positivity
    linarith
  have product_is_a_bell (shift : ℝ) :
      gaussianPDFReal 0 (2 * more_time) shift
          * gaussianPDFReal centre (2 * time) (point + shift)
        = gaussianPDFReal centre (2 * (time + more_time)) point
          * gaussianPDFReal ((centre - point) * w / (v + w)) narrow shift := by
    have narrow_value : (narrow : ℝ) = v * w / (v + w) := rfl
    simp only [gaussianPDFReal, ← v_def, ← w_def, sum_is_the_variance,
      narrow_value]
    have constants :
        (Real.sqrt (2 * Real.pi * w))⁻¹ * (Real.sqrt (2 * Real.pi * v))⁻¹
          = (Real.sqrt (2 * Real.pi * (v + w)))⁻¹
            * (Real.sqrt (2 * Real.pi * (v * w / (v + w))))⁻¹ := by
      rw [← mul_inv, ← mul_inv, ← Real.sqrt_mul (by positivity),
        ← Real.sqrt_mul (by positivity)]
      congr 2
      field_simp
    have exponents :
        Real.exp (-(shift - 0) ^ 2 / (2 * w))
            * Real.exp (-(point + shift - centre) ^ 2 / (2 * v))
          = Real.exp (-(point - centre) ^ 2 / (2 * (v + w)))
            * Real.exp (-(shift - (centre - point) * w / (v + w)) ^ 2
                / (2 * (v * w / (v + w)))) := by
      rw [← Real.exp_add, ← Real.exp_add]
      congr 1
      have : v + w ≠ 0 := by positivity
      field_simp
      ring
    linear_combination
      (Real.exp (-(shift - 0) ^ 2 / (2 * w))
          * Real.exp (-(point + shift - centre) ^ 2 / (2 * v))) * constants
      + ((Real.sqrt (2 * Real.pi * (v + w)))⁻¹
          * (Real.sqrt (2 * Real.pi * (v * w / (v + w))))⁻¹) * exponents
  unfold APPLY_HEAT
  rw [integral_gaussianReal_eq_integral_smul noise_ne]
  simp only [smul_eq_mul, product_is_a_bell]
  rw [integral_const_mul, integral_gaussianPDFReal_eq_one _ narrow_ne, mul_one]

/-- **Heating the density.** Heat for `more_time` turns the density of the noisy
points at heat time `time` into the density at `time + more_time`. -/
theorem heating_the_density_of_the_noisy_points_gives_the_density_at_more_noise
    (time more_time : ℝ≥0)
    (time_pos : 0 < time)
    (more_time_pos : 0 < more_time)
    (examples : Examples → ℝ) :
    let density := GET_HEATED_DENSITY time examples
    let density_at_more_noise := GET_HEATED_DENSITY (time + more_time) examples
    APPLY_HEAT more_time density = density_at_more_noise := by
  unfold_named_pieces
  funext point
  have each_is_integrable (i : Examples) :
      Integrable (fun shift =>
          gaussianPDFReal (examples i) (2 * time) (point + shift))
        (gaussianReal 0 (2 * more_time)) := by
    refine Integrable.of_bound
      ((measurable_gaussianPDFReal _ _).comp
        (measurable_const_add point)).aestronglyMeasurable
      (Real.sqrt (2 * Real.pi * ((2 * time : ℝ≥0) : ℝ)))⁻¹
      (ae_of_all _ fun shift => ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (gaussianPDFReal_nonneg _ _ _),
      gaussianPDFReal]
    refine mul_le_of_le_one_right (by positivity) ?_
    rw [Real.exp_le_one_iff]
    exact div_nonpos_of_nonpos_of_nonneg
      (neg_nonpos.mpr (sq_nonneg _)) (by positivity)
  have one_bell (i : Examples) :=
    heating_one_bell_gives_the_wider_bell time more_time time_pos more_time_pos
      (examples i) point
  simp only [APPLY_HEAT] at one_bell
  simp only [APPLY_HEAT, GET_HEATED_DENSITY]
  rw [integral_const_mul,
    integral_finsetSum _ fun i _ => each_is_integrable i]
  simp only [one_bell]

/-- **Tweedie's formula, stated for heat.** The ideal denoiser at the noise
level `√(2 * time)` is the noisy input plus `2 * time` times the slope of the
log of the heated density of the training points. -/
theorem tweedies_formula_holds_for_the_heated_density_of_the_training_points
    [Nonempty Examples]
    (time : ℝ≥0)
    (time_pos : 0 < time)
    (examples : Examples → ℝ)
    (noisy_input : ℝ) :
    let noise_level := Real.sqrt (2 * time)
    let log_density := fun input : ℝ =>
      Real.log (GET_HEATED_DENSITY time examples input)
    let score := deriv log_density noisy_input
    let denoised := DENOISE_IDEALLY noise_level examples noisy_input
    denoised = noisy_input + 2 * time * score := by
  unfold_named_pieces
  have double_pos : (0 : ℝ) < 2 * time := by
    exact_mod_cast mul_pos two_pos time_pos
  have level_ne : Real.sqrt (2 * time) ≠ 0 := (Real.sqrt_pos.mpr double_pos).ne'
  have level_squared : Real.sqrt (2 * time) ^ 2 = 2 * time :=
    Real.sq_sqrt double_pos.le
  have variance_is : ((2 * time : ℝ≥0) : ℝ) = 2 * time := by push_cast; ring
  set height : ℝ := (Fintype.card Examples : ℝ)⁻¹ *
    (Real.sqrt (2 * Real.pi * (2 * time)))⁻¹ with height_def
  have height_pos : 0 < height := by
    have : (0 : ℝ) < Fintype.card Examples := by
      exact_mod_cast Fintype.card_pos
    rw [height_def]
    have := Real.pi_pos
    positivity
  have density_is_the_bell_sum (input : ℝ) :
      GET_HEATED_DENSITY time examples input
        = height * GET_BELL_SUM (Real.sqrt (2 * time)) examples input := by
    simp only [GET_HEATED_DENSITY, GET_BELL_SUM, gaussianPDFReal, variance_is,
      level_squared, height_def, ← Finset.mul_sum, mul_assoc]
  have logs_differ_by_a_constant :
      (fun input : ℝ => Real.log (GET_HEATED_DENSITY time examples input))
        = fun input => Real.log height
            + Real.log (GET_BELL_SUM (Real.sqrt (2 * time)) examples input) := by
    funext input
    rw [density_is_the_bell_sum, Real.log_mul height_pos.ne'
      (bell_sum_is_greater_than_zero _ _ _).ne']
  rw [logs_differ_by_a_constant, deriv_const_add]
  have tweedie :=
    ideal_denoiser_is_the_input_plus_noise_squared_times_the_slope_of_the_log_density
      (Real.sqrt (2 * time)) examples noisy_input level_ne
  dsimp only at tweedie
  rw [level_squared] at tweedie
  exact tweedie

end Density

end SquigglyLine
