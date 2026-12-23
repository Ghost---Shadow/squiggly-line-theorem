/-
# An exponent for the width, when the readout is solved

A network of `width` random features with its readout solved by least squares
is a trained network: every block of the model with a slope budget is one.

## The argument, in plain English

Say the target on the training inputs is an average of features,
`target = E[coefficient × feature]`, and `‖coefficient × feature‖ ≤ bound` for
every draw. Draw `width` features.

1. **Weights that need no training**: give feature `j` the weight
   `coefficient j / width`. The model is then the mean of `width` independent
   draws whose average is the target. The mean square of the miss of a mean of
   independent draws is at most `bound² / width`
   (`the_mean_of_width_random_draws_misses_their_average_by_bound_squared_over_width`).
2. **The solved weights are no worse** on the training inputs, by the meaning
   of least squares. So the training error of the solved network is at most
   `bound² / width` on average over the draws of the features
   (`a_solved_readout_over_width_random_features_has_mean_squared_error_at_most_bound_squared_over_width`).

So the squared error has exponent at least 1 in the width and the error itself
(its square root) exponent at least one half, for any dimension of the input.
This is the Monte Carlo rate of Maurey and Barron, and of random features
(Rahimi and Recht). It is an upper limit, on the training inputs, for targets
of this form. It says nothing about a network whose features are trained.
-/
import Mathlib.Probability.Moments.Variance
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.Normed.Lp.MeasurableSpace

namespace SquigglyLine

open MeasureTheory ProbabilityTheory

/-- **The mean of `width` independent draws misses their average by at most
`bound² / width` in mean square.** -/
theorem the_mean_of_width_random_draws_misses_their_average_by_bound_squared_over_width
    {Draw : Type*} [MeasurableSpace Draw] (law : Measure Draw) [IsProbabilityMeasure law]
    {points : ℕ} (value : Draw → EuclideanSpace ℝ (Fin points))
    (value_measurable : Measurable value)
    {bound : ℝ} (value_is_bounded : ∀ draw, ‖value draw‖ ≤ bound)
    (target : EuclideanSpace ℝ (Fin points))
    (target_is_the_average : ∀ point, target point = ∫ draw, value draw point ∂law)
    (width : ℕ) (width_pos : 0 < width) :
    let draws := Measure.pi fun _ : Fin width => law
    let mean  := fun chosen : Fin width → Draw => (width : ℝ)⁻¹ • ∑ j, value (chosen j)
    Integrable (fun chosen => ‖mean chosen - target‖ ^ 2) draws
      ∧ ∫ chosen, ‖mean chosen - target‖ ^ 2 ∂draws ≤ bound ^ 2 / width := by
  intro draws mean
  have width_pos_real : (0 : ℝ) < width := by exact_mod_cast width_pos
  have coordinate_measurable : ∀ point, Measurable fun draw => value draw point := fun point =>
    (PiLp.continuous_apply 2 (fun _ : Fin points => ℝ) point).measurable.comp value_measurable
  have coordinate_bounded : ∀ draw point, ‖value draw point‖ ≤ bound := fun draw point =>
    (PiLp.norm_apply_le (value draw) point).trans (value_is_bounded draw)
  have coordinate_square : ∀ point, MemLp (fun draw => value draw point) 2 law := fun point =>
    MemLp.of_bound (coordinate_measurable point).aestronglyMeasurable bound
      (Filter.Eventually.of_forall fun draw => coordinate_bounded draw point)
  set total : Fin points → (Fin width → Draw) → ℝ := fun point chosen =>
    ∑ j, (width : ℝ)⁻¹ * value (chosen j) point with total_def
  have scaled_square : ∀ point,
      MemLp (fun draw => (width : ℝ)⁻¹ * value draw point) 2 law := fun point =>
    (coordinate_square point).const_mul _
  have total_square : ∀ point, MemLp (total point) 2 draws := fun point =>
    memLp_finsetSum _ fun j _ =>
      (scaled_square point).comp_measurePreserving (measurePreserving_eval _ j)
  have total_mean : ∀ point, ∫ chosen, total point chosen ∂draws = target point := by
    intro point
    have each : ∀ j : Fin width,
        ∫ chosen, (width : ℝ)⁻¹ * value (chosen j) point ∂draws
          = (width : ℝ)⁻¹ * target point := by
      intro j
      have preserved := measurePreserving_eval (fun _ : Fin width => law) j
      have mapped := integral_map (μ := draws) preserved.measurable.aemeasurable
        (f := fun draw => (width : ℝ)⁻¹ * value draw point)
        ((coordinate_measurable point).const_mul _).aestronglyMeasurable
      rw [preserved.map_eq, integral_const_mul] at mapped
      rw [target_is_the_average point]
      exact mapped.symm
    have integrable : ∀ j ∈ Finset.univ,
        Integrable (fun chosen : Fin width → Draw => (width : ℝ)⁻¹ * value (chosen j) point)
          draws :=
      fun j _ => ((scaled_square point).comp_measurePreserving
        (measurePreserving_eval _ j)).integrable (by norm_num)
    rw [total_def, integral_finsetSum _ integrable]
    simp only [each, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
    field_simp
  have split : ∀ chosen, ‖mean chosen - target‖ ^ 2
      = ∑ point, (total point chosen - target point) ^ 2 := by
    intro chosen
    rw [EuclideanSpace.real_norm_sq_eq]
    refine Finset.sum_congr rfl fun point _ => ?_
    simp [mean, total_def, Finset.mul_sum]
  have each_integrable : ∀ point ∈ Finset.univ,
      Integrable (fun chosen => (total point chosen - target point) ^ 2) draws := fun point _ =>
    ((total_square point).sub (memLp_const _)).integrable_sq
  have integrable : Integrable (fun chosen => ‖mean chosen - target‖ ^ 2) draws := by
    simp only [split]
    exact integrable_finsetSum _ each_integrable
  refine ⟨integrable, ?_⟩
  have one_point : ∀ point,
      ∫ chosen, (total point chosen - target point) ^ 2 ∂draws
        ≤ (width : ℝ)⁻¹ * ∫ draw, value draw point ^ 2 ∂law := by
    intro point
    have is_variance : ∫ chosen, (total point chosen - target point) ^ 2 ∂draws
        = Var[total point; draws] := by
      rw [variance_eq_integral (total_square point).aemeasurable, total_mean point]
    have sum_of_variances : Var[total point; draws]
        = ∑ _j : Fin width, Var[fun draw => (width : ℝ)⁻¹ * value draw point; law] := by
      have := variance_sum_pi (μ := fun _ : Fin width => law)
        (X := fun _ draw => (width : ℝ)⁻¹ * value draw point) (fun _ => scaled_square point)
      have as_function :
          (∑ j : Fin width, fun chosen : Fin width → Draw =>
              (width : ℝ)⁻¹ * value (chosen j) point) = total point := by
        funext chosen; simp [total_def]
      rwa [as_function] at this
    have at_most_square : Var[fun draw => value draw point; law]
        ≤ ∫ draw, value draw point ^ 2 ∂law := by
      have := variance_le_expectation_sq (μ := law)
        (coordinate_measurable point).aestronglyMeasurable
      simpa only [Pi.pow_apply] using this
    rw [is_variance, sum_of_variances, variance_const_mul, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul]
    have simplify : (width : ℝ) * ((width : ℝ)⁻¹ ^ 2 * Var[fun draw => value draw point; law])
        = (width : ℝ)⁻¹ * Var[fun draw => value draw point; law] := by field_simp
    rw [simplify]
    exact mul_le_mul_of_nonneg_left at_most_square (by positivity)
  have square_integrable : ∀ point ∈ Finset.univ,
      Integrable (fun draw => value draw point ^ 2) law := fun point _ =>
    (coordinate_square point).integrable_sq
  have all_points : ∑ point, ∫ draw, value draw point ^ 2 ∂law ≤ bound ^ 2 := by
    rw [← integral_finsetSum _ square_integrable]
    refine (integral_mono (integrable_finsetSum _ square_integrable)
      (integrable_const (bound ^ 2)) fun draw => ?_).trans (by simp)
    simp only
    rw [← EuclideanSpace.real_norm_sq_eq]
    exact pow_le_pow_left₀ (norm_nonneg _) (value_is_bounded draw) 2
  calc ∫ chosen, ‖mean chosen - target‖ ^ 2 ∂draws
      = ∑ point, ∫ chosen, (total point chosen - target point) ^ 2 ∂draws := by
        simp only [split]
        exact integral_finsetSum _ each_integrable
    _ ≤ ∑ point, (width : ℝ)⁻¹ * ∫ draw, value draw point ^ 2 ∂law :=
        Finset.sum_le_sum fun point _ => one_point point
    _ = (width : ℝ)⁻¹ * ∑ point, ∫ draw, value draw point ^ 2 ∂law :=
        (Finset.mul_sum _ _ _).symm
    _ ≤ (width : ℝ)⁻¹ * bound ^ 2 := mul_le_mul_of_nonneg_left all_points (by positivity)
    _ = bound ^ 2 / width := by ring

/-- **A solved readout over `width` random features has a mean squared training
error of at most `bound² / width`.** `solved` is any choice of weights that is
at least as good as every other on the drawn features. -/
theorem a_solved_readout_over_width_random_features_has_mean_squared_error_at_most_bound_squared_over_width
    {Draw : Type*} [MeasurableSpace Draw] (law : Measure Draw) [IsProbabilityMeasure law]
    {points : ℕ} (feature : Draw → EuclideanSpace ℝ (Fin points)) (coefficient : Draw → ℝ)
    (feature_measurable : Measurable feature) (coefficient_measurable : Measurable coefficient)
    {bound : ℝ} (their_product_is_bounded : ∀ draw, ‖coefficient draw • feature draw‖ ≤ bound)
    (target : EuclideanSpace ℝ (Fin points))
    (target_is_the_average :
      ∀ point, target point = ∫ draw, coefficient draw * feature draw point ∂law)
    (width : ℕ) (width_pos : 0 < width)
    (solved : (Fin width → Draw) → Fin width → ℝ)
    (the_solved_weights_are_the_best :
      ∀ (chosen : Fin width → Draw) (weights : Fin width → ℝ),
      ‖∑ j, solved chosen j • feature (chosen j) - target‖ ^ 2
        ≤ ‖∑ j, weights j • feature (chosen j) - target‖ ^ 2) :
    ∫ chosen, ‖∑ j, solved chosen j • feature (chosen j) - target‖ ^ 2
        ∂(Measure.pi fun _ : Fin width => law)
      ≤ bound ^ 2 / width := by
  have product_measurable : Measurable fun draw => coefficient draw • feature draw :=
    coefficient_measurable.smul feature_measurable
  obtain ⟨integrable, at_most⟩ :=
    the_mean_of_width_random_draws_misses_their_average_by_bound_squared_over_width
      law (fun draw => coefficient draw • feature draw) product_measurable
      their_product_is_bounded target (fun point => by
        rw [target_is_the_average point]
        simp) width width_pos
  refine (integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ => sq_nonneg _)
    integrable (Filter.Eventually.of_forall fun chosen => ?_)).trans at_most
  have better := the_solved_weights_are_the_best chosen
    (fun j => (width : ℝ)⁻¹ * coefficient (chosen j))
  refine better.trans (le_of_eq ?_)
  have same_model : ∑ j, ((width : ℝ)⁻¹ * coefficient (chosen j)) • feature (chosen j)
      = (width : ℝ)⁻¹ • ∑ j, coefficient (chosen j) • feature (chosen j) := by
    rw [Finset.smul_sum]
    exact Finset.sum_congr rfl fun j _ => mul_smul _ _ _
  show ‖∑ j, ((width : ℝ)⁻¹ * coefficient (chosen j)) • feature (chosen j) - target‖ ^ 2
    = ‖(width : ℝ)⁻¹ • ∑ j, coefficient (chosen j) • feature (chosen j) - target‖ ^ 2
  rw [same_model]

end SquigglyLine
