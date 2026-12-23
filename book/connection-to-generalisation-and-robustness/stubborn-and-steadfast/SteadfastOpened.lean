/-
Steadfastness, opened up.

Three questions that the two orders of `Steadfastness.lean` leave.

**Are the points learned last the points that resist longest?** Gradient descent
takes `learning_rate × K residual` off the residual at each step, so the error at
a point uses the point's whole row of the kernel. If the row is zero away from
the point itself, the point is on its own clock, `(1 - learning_rate × K[i, i])`
per step, and a steadier point is learned no sooner. If the row is not zero, the
two orders can disagree: two copies of one point help each other, so each is
learned faster than a lone point with a larger `K[i, i]`.

**How much does a point's own label move the fit there?** With a ridge penalty
the fitted values are `K (K + penalty)⁻¹ labels`. Let `x` solve
`(K + penalty) x = own`, with `own` the pattern that is 1 at the point. The
influence is `⟪own, K x⟫ = 1 - penalty × ⟪own, x⟫`, and Cauchy-Schwarz for the
positive form `K + penalty` gives `⟪own, x⟫ ≥ 1 / (K[i, i] + penalty)`. So the
influence is at most `K[i, i] / (K[i, i] + penalty)`.

**What are the limits of `K[i, i] / features`?** They are expectations, and the
strong law of large numbers takes the average to them. For a random ReLU feature
`max(w x + b, 0)` the sign change `(w, b) → (-w, -b)` keeps the law, so the
square of the positive part averages to half the average of the square, which is
`(x² + 1/3) / 2`. For a wave with a uniform phase the square of a cosine
averages to a half over one full period.
-/
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Probability.StrongLaw
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import «connection-to-generalisation-and-robustness».«stubborn-and-steadfast».Steadfastness

namespace SquigglyLine

open MeasureTheory ProbabilityTheory Filter Topology
open scoped ENNReal NNReal

/-! ### The order of learning against the order of resisting -/

/-- What is left of the errors after `steps` steps of gradient descent: each step
takes `learning_rate × K residual` off the residual.
Python: `for t in range(steps): r -= eta * K @ r`. -/
noncomputable def GET_RESIDUAL_AFTER_KERNEL_STEPS
    {Points : Type*} [Fintype Points]
    (kernel : Points → Points → ℝ) (learning_rate : ℝ) (start : Points → ℝ) :
    ℕ → Points → ℝ
  | 0, point => start point
  | steps + 1, point =>
      GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate start steps point
        - learning_rate * ∑ other, kernel point other
            * GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate start steps other

/-- **A point that looks like no other point runs on its own clock.** If the
point's row of the kernel is zero away from the point, its error is multiplied by
`1 - learning_rate × K[i, i]` at every step. -/
theorem error_at_a_point_unlike_all_others_is_multiplied_by_one_minus_rate_times_steadfastness
    {Points : Type*} [Fintype Points] [DecidableEq Points]
    (kernel : Points → Points → ℝ)
    (learning_rate : ℝ)
    (start : Points → ℝ)
    (point : Points)
    (unlike_all_others : ∀ other, other ≠ point → kernel point other = 0)
    (steps : ℕ) :
    let factor := 1 - learning_rate * kernel point point
    GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate start steps point
      = factor ^ steps * start point := by
  unfold_named_pieces
  induction steps with
  | zero => simp [GET_RESIDUAL_AFTER_KERNEL_STEPS]
  | succ steps earlier =>
    have row_is_the_diagonal :
        ∑ other, kernel point other
            * GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate start steps other
          = kernel point point
            * GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate start steps point :=
      Finset.sum_eq_single point
        (fun other _ other_is_not_it => by
          rw [unlike_all_others other other_is_not_it, zero_mul])
        (fun absent => absurd (Finset.mem_univ point) absent)
    rw [GET_RESIDUAL_AFTER_KERNEL_STEPS, row_is_the_diagonal, earlier, pow_succ]
    ring

/-- **Among points that look like no other, the steadier one is learned no
sooner.** With a step size under `1 / K[i, i]` for both, the share of the first
error that is left is at least as large at the steadier point, at every step. -/
theorem among_points_unlike_all_others_the_steadier_point_is_learned_no_sooner
    {Points : Type*} [Fintype Points] [DecidableEq Points]
    (kernel : Points → Points → ℝ)
    (learning_rate : ℝ)
    (start : Points → ℝ)
    (steadier other_point : Points)
    (steadier_is_unlike_all : ∀ other, other ≠ steadier → kernel steadier other = 0)
    (other_is_unlike_all : ∀ other, other ≠ other_point → kernel other_point other = 0)
    (is_steadier : kernel steadier steadier ≤ kernel other_point other_point)
    (rate_is_not_negative : 0 ≤ learning_rate)
    (step_is_small : learning_rate * kernel other_point other_point ≤ 1)
    (both_start_at_one : start steadier = 1 ∧ start other_point = 1)
    (steps : ℕ) :
    let left_at := GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate start steps
    left_at other_point ≤ left_at steadier := by
  unfold_named_pieces
  rw [error_at_a_point_unlike_all_others_is_multiplied_by_one_minus_rate_times_steadfastness
      kernel learning_rate start other_point other_is_unlike_all steps,
    error_at_a_point_unlike_all_others_is_multiplied_by_one_minus_rate_times_steadfastness
      kernel learning_rate start steadier steadier_is_unlike_all steps,
    both_start_at_one.1, both_start_at_one.2, mul_one, mul_one]
  have smaller_rate_of_learning :=
    mul_le_mul_of_nonneg_left is_steadier rate_is_not_negative
  exact pow_le_pow_left₀ (by linarith) (by linarith) steps

/-- Three points and two features: two copies of one point, and a lone point
with a somewhat longer row. Python: `A = np.array([[1, 0], [1, 0], [0, 1.2]])`. -/
noncomputable def TWINS_AND_A_LONE_POINT : Matrix (Fin 3) (Fin 2) ℝ :=
  !![1, 0; 1, 0; 0, 6 / 5]

/-- **The two orders of points can disagree.** Point 0 is steadier than point 2
(`K[0, 0] = 1` against `K[2, 2] = 1.44`), and yet from errors of 1 everywhere it
is learned faster: its twin learns the same thing at the same time. -/
theorem a_steadier_point_with_a_twin_is_learned_faster_than_a_lone_point
    (learning_rate : ℝ)
    (rate_is_positive : 0 < learning_rate)
    (step_is_small : learning_rate < 1 / 2) :
    let kernel := GET_KERNEL_ENTRY TWINS_AND_A_LONE_POINT
    let left_after_one_step :=
      GET_RESIDUAL_AFTER_KERNEL_STEPS kernel learning_rate (fun _ => 1) 1
    GET_POINT_STEADFASTNESS TWINS_AND_A_LONE_POINT 0
        < GET_POINT_STEADFASTNESS TWINS_AND_A_LONE_POINT 2
      ∧ left_after_one_step 0 < left_after_one_step 2 := by
  unfold_named_pieces
  refine ⟨?_, ?_⟩
  · simp [GET_POINT_STEADFASTNESS, TWINS_AND_A_LONE_POINT, Fin.sum_univ_two]
    norm_num
  · simp [GET_RESIDUAL_AFTER_KERNEL_STEPS, GET_KERNEL_ENTRY, TWINS_AND_A_LONE_POINT,
      Fin.sum_univ_two, Fin.sum_univ_three]
    linarith

/-! ### The influence of a point's own label -/

/-- **A steadier point has a lower ceiling on the influence of its own label.**
`kernel` is symmetric and never negative, `own` is the pattern that is 1 at the
point, and `solved` is `(kernel + penalty)⁻¹ own`, so that `⟪own, kernel solved⟫`
is how far the ridge fit at the point moves per unit of the point's own label. -/
theorem influence_of_a_points_own_label_is_at_most_steadfastness_over_itself_plus_penalty
    {Outputs : Type*} [NormedAddCommGroup Outputs] [InnerProductSpace ℝ Outputs]
    (kernel : Outputs →ₗ[ℝ] Outputs)
    (kernel_is_symmetric : ∀ u v, inner ℝ (kernel u) v = inner ℝ u (kernel v))
    (kernel_is_never_negative : ∀ u, 0 ≤ inner ℝ u (kernel u))
    (own solved : Outputs)
    (own_has_length_one : ‖own‖ = 1)
    {penalty : ℝ}
    (penalty_is_positive : 0 < penalty)
    (solves : kernel solved + penalty • solved = own) :
    let steadfastness := inner ℝ own (kernel own)
    let influence     := inner ℝ own (kernel solved)
    influence ≤ steadfastness / (steadfastness + penalty) := by
  unfold_named_pieces
  have steadfastness_is_not_negative := kernel_is_never_negative own
  have own_with_own : inner ℝ own own = (1 : ℝ) := by
    rw [real_inner_self_eq_norm_sq, own_has_length_one, one_pow]
  -- The influence is one minus the penalty times the share of `solved` along `own`.
  have influence_is_one_minus :
      inner ℝ own (kernel solved) = 1 - penalty * inner ℝ own solved := by
    have along_own := congrArg (fun v => inner ℝ own v) solves
    simp only [inner_add_right, real_inner_smul_right, own_with_own] at along_own
    linarith
  -- Cauchy-Schwarz for the form `kernel + penalty`, from a square that is never negative.
  have cauchy_schwarz :
      1 ≤ inner ℝ own solved * (inner ℝ own (kernel own) + penalty) := by
    set share := inner ℝ own solved with share_name
    set total := inner ℝ own (kernel own) + penalty with total_name
    have total_is_positive : 0 < total := by linarith
    have square := kernel_is_never_negative (solved - (1 / total) • own)
    have square_of_length := real_inner_self_nonneg (x := solved - (1 / total) • own)
    have never_negative :
        0 ≤ inner ℝ (solved - (1 / total) • own) (kernel (solved - (1 / total) • own))
          + penalty * inner ℝ (solved - (1 / total) • own) (solved - (1 / total) • own) :=
      add_nonneg square (mul_nonneg penalty_is_positive.le square_of_length)
    have image_of_solved : kernel solved = own - penalty • solved := by
      rw [← solves]; abel
    have solved_along_image_of_own :
        inner ℝ solved (kernel own) = 1 - penalty * share := by
      rw [← kernel_is_symmetric, image_of_solved, inner_sub_left, real_inner_smul_left,
        own_with_own, real_inner_comm own solved, ← share_name]
    have expanded :
        inner ℝ (solved - (1 / total) • own) (kernel (solved - (1 / total) • own))
          + penalty * inner ℝ (solved - (1 / total) • own) (solved - (1 / total) • own)
          = share - 1 / total := by
      simp only [map_sub, map_smul, inner_sub_left, inner_sub_right, real_inner_smul_left,
        real_inner_smul_right, image_of_solved, solved_along_image_of_own, own_with_own,
        real_inner_comm own solved, ← share_name]
      have own_along_image : inner ℝ own (kernel own) = total - penalty := by
        rw [total_name]; ring
      rw [own_along_image]
      field_simp
      ring
    rw [expanded] at never_negative
    have share_is_large : 1 / total ≤ share := by linarith
    calc (1 : ℝ) = 1 / total * total := by field_simp
      _ ≤ share * total := mul_le_mul_of_nonneg_right share_is_large total_is_positive.le
  rw [influence_is_one_minus,
    le_div_iff₀ (by linarith : (0 : ℝ) < inner ℝ own (kernel own) + penalty)]
  nlinarith [mul_le_mul_of_nonneg_left cauchy_schwarz penalty_is_positive.le]

/-! ### The limits of the average squared feature -/

/-- The law of a phase or a bias drawn evenly from `[-1, 1]`.
Python: `rng.uniform(-1, 1)`. -/
noncomputable def UNIFORM_FROM_MINUS_ONE_TO_ONE : Measure ℝ :=
  (2 : ℝ≥0∞)⁻¹ • volume.restrict (Set.Icc (-1) 1)

instance : IsProbabilityMeasure UNIFORM_FROM_MINUS_ONE_TO_ONE := by
  constructor
  have length_is_two : volume (Set.Icc (-1 : ℝ) 1) = 2 := by
    rw [Real.volume_Icc]; norm_num
  rw [UNIFORM_FROM_MINUS_ONE_TO_ONE, Measure.smul_apply, Measure.restrict_apply_univ,
    length_is_two, smul_eq_mul, ENNReal.inv_mul_cancel two_ne_zero ENNReal.ofNat_ne_top]

/-- The average over the uniform law is half the integral over `[-1, 1]`. -/
theorem average_over_the_uniform_law_is_half_the_integral (f : ℝ → ℝ) :
    ∫ b, f b ∂UNIFORM_FROM_MINUS_ONE_TO_ONE = (1 / 2) * ∫ b in (-1 : ℝ)..1, f b := by
  rw [UNIFORM_FROM_MINUS_ONE_TO_ONE, integral_smul_measure,
    intervalIntegral.integral_of_le (by norm_num : (-1 : ℝ) ≤ 1),
    ← integral_Icc_eq_integral_Ioc]
  norm_num

/-- **The average square of a wave with a uniform phase is one half**, whatever
the rest of the argument is, so the limit of `K[i, i] / features` is the same at
every point. -/
theorem average_square_of_a_wave_with_a_uniform_phase_is_one_half (argument : ℝ) :
    ∫ phase, Real.cos (argument + Real.pi * phase) ^ 2 ∂UNIFORM_FROM_MINUS_ONE_TO_ONE
      = 1 / 2 := by
  rw [average_over_the_uniform_law_is_half_the_integral]
  have shift_of_variable :
      ∫ phase in (-1 : ℝ)..1, Real.cos (argument + Real.pi * phase) ^ 2
        = Real.pi⁻¹ * ∫ angle in (argument - Real.pi)..(argument + Real.pi),
            Real.cos angle ^ 2 := by
    have := intervalIntegral.integral_comp_add_mul (a := (-1 : ℝ)) (b := 1)
      (fun angle => Real.cos angle ^ 2) Real.pi_ne_zero argument
    rw [this, smul_eq_mul]
    ring_nf
  have one_full_period :
      ∫ angle in (argument - Real.pi)..(argument + Real.pi), Real.cos angle ^ 2
        = Real.pi := by
    rw [integral_cos_sq, Real.cos_add_pi, Real.sin_add_pi, Real.cos_sub_pi, Real.sin_sub_pi]
    ring
  rw [shift_of_variable, one_full_period, inv_mul_cancel₀ Real.pi_ne_zero, mul_one]

/-- The law of a random ReLU feature: a standard bell-curve weight and a uniform
bias, drawn apart from each other. -/
noncomputable def RELU_FEATURE_LAW : Measure (ℝ × ℝ) :=
  (gaussianReal 0 1).prod UNIFORM_FROM_MINUS_ONE_TO_ONE

instance : IsProbabilityMeasure RELU_FEATURE_LAW := by
  unfold RELU_FEATURE_LAW; infer_instance

/-- Turning the signs of the weight and the bias round keeps the law. -/
theorem relu_feature_law_is_unchanged_by_turning_both_signs :
    MeasurePreserving (MeasurableEquiv.neg (ℝ × ℝ)) RELU_FEATURE_LAW RELU_FEATURE_LAW := by
  have weight_keeps : MeasurePreserving (Neg.neg : ℝ → ℝ) (gaussianReal 0 1) (gaussianReal 0 1) :=
    ⟨measurable_neg, by rw [gaussianReal_map_neg, neg_zero]⟩
  have bias_keeps : MeasurePreserving (Neg.neg : ℝ → ℝ)
      UNIFORM_FROM_MINUS_ONE_TO_ONE UNIFORM_FROM_MINUS_ONE_TO_ONE := by
    have on_the_interval :=
      (Measure.measurePreserving_neg (volume : Measure ℝ)).restrict_preimage
        (measurableSet_Icc (a := (-1 : ℝ)) (b := 1))
    have same_interval : (Neg.neg : ℝ → ℝ) ⁻¹' Set.Icc (-1) 1 = Set.Icc (-1) 1 := by
      ext b; simp [and_comm, neg_le]
    rw [same_interval] at on_the_interval
    exact on_the_interval.smul_measure _
  exact weight_keeps.prod bias_keeps

/-- The squared input of a random ReLU feature has a finite average, and it is
`input² + 1/3`. -/
theorem average_square_of_the_input_of_a_random_relu_feature (input : ℝ) :
    let before_the_relu := fun feature : ℝ × ℝ => feature.1 * input + feature.2
    Integrable (fun feature => before_the_relu feature ^ 2) RELU_FEATURE_LAW
      ∧ ∫ feature, before_the_relu feature ^ 2 ∂RELU_FEATURE_LAW = input ^ 2 + 1 / 3 := by
  unfold_named_pieces
  dsimp only
  have uniform_integrable : ∀ f : ℝ → ℝ, Continuous f →
      Integrable f UNIFORM_FROM_MINUS_ONE_TO_ONE := fun f f_is_continuous =>
    (f_is_continuous.integrableOn_Icc).smul_measure (by norm_num)
  have weight_in_L2 : MemLp id 2 (gaussianReal 0 1) := memLp_id_gaussianReal 2
  have weight_integrable : Integrable (fun w : ℝ => w) (gaussianReal 0 1) :=
    weight_in_L2.integrable one_le_two
  have weight_square_integrable : Integrable (fun w : ℝ => w ^ 2) (gaussianReal 0 1) :=
    weight_in_L2.integrable_sq
  have weight_mean : ∫ w, w ∂gaussianReal 0 1 = 0 := integral_id_gaussianReal
  have weight_square_mean : ∫ w, w ^ 2 ∂gaussianReal 0 1 = 1 := by
    have variance_is_one := variance_id_gaussianReal (μ := 0) (v := 1)
    rw [variance_of_integral_eq_zero aemeasurable_id (by simpa using weight_mean)]
      at variance_is_one
    simpa using variance_is_one
  have bias_mean : ∫ b, b ∂UNIFORM_FROM_MINUS_ONE_TO_ONE = 0 := by
    rw [average_over_the_uniform_law_is_half_the_integral, integral_id]; norm_num
  have bias_square_mean : ∫ b, b ^ 2 ∂UNIFORM_FROM_MINUS_ONE_TO_ONE = 1 / 3 := by
    rw [average_over_the_uniform_law_is_half_the_integral, integral_pow]; norm_num
  -- The square is three products of a function of the weight and one of the bias.
  have first_term : Integrable
      (fun feature : ℝ × ℝ => input ^ 2 * (feature.1 ^ 2 * 1)) RELU_FEATURE_LAW :=
    (weight_square_integrable.mul_prod
      (uniform_integrable (fun _ => 1) continuous_const)).const_mul _
  have cross_term : Integrable
      (fun feature : ℝ × ℝ => 2 * input * (feature.1 * feature.2)) RELU_FEATURE_LAW :=
    (weight_integrable.mul_prod (uniform_integrable (fun b => b) continuous_id)).const_mul _
  have last_term : Integrable
      (fun feature : ℝ × ℝ => 1 * feature.2 ^ 2) RELU_FEATURE_LAW :=
    (integrable_const (1 : ℝ)).mul_prod (uniform_integrable (fun b => b ^ 2) (by fun_prop))
  have expanded : (fun feature : ℝ × ℝ => (feature.1 * input + feature.2) ^ 2)
      = fun feature => input ^ 2 * (feature.1 ^ 2 * 1)
          + 2 * input * (feature.1 * feature.2) + 1 * feature.2 ^ 2 := by
    funext feature; ring
  rw [expanded]
  refine ⟨(first_term.add cross_term).add last_term, ?_⟩
  have first_and_cross : Integrable
      (fun feature : ℝ × ℝ => input ^ 2 * (feature.1 ^ 2 * 1)
        + 2 * input * (feature.1 * feature.2)) RELU_FEATURE_LAW := first_term.add cross_term
  rw [integral_add first_and_cross last_term, integral_add first_term cross_term,
    integral_const_mul, integral_const_mul]
  unfold RELU_FEATURE_LAW
  rw [integral_prod_mul (fun w : ℝ => w ^ 2) (fun _ : ℝ => (1 : ℝ)),
    integral_prod_mul (fun w : ℝ => w) (fun b : ℝ => b),
    integral_prod_mul (fun _ : ℝ => (1 : ℝ)) (fun b : ℝ => b ^ 2),
    weight_square_mean, weight_mean, bias_square_mean]
  simp

/-- **The average square of a random ReLU feature is `(input² + 1/3) / 2`.** -/
theorem average_square_of_a_random_relu_feature_is_input_squared_plus_a_third_over_two
    (input : ℝ) :
    let relu_feature := fun feature : ℝ × ℝ => max (feature.1 * input + feature.2) 0
    Integrable (fun feature => relu_feature feature ^ 2) RELU_FEATURE_LAW
      ∧ ∫ feature, relu_feature feature ^ 2 ∂RELU_FEATURE_LAW = (input ^ 2 + 1 / 3) / 2 := by
  unfold_named_pieces
  dsimp only
  obtain ⟨square_is_integrable, square_mean⟩ :=
    average_square_of_the_input_of_a_random_relu_feature input
  have relu_is_integrable : Integrable
      (fun feature : ℝ × ℝ => max (feature.1 * input + feature.2) 0 ^ 2) RELU_FEATURE_LAW := by
    refine square_is_integrable.mono' (by fun_prop) (ae_of_all _ fun feature => ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    rcases le_total (feature.1 * input + feature.2) 0 with negative | positive
    · rw [max_eq_right negative, sq (0 : ℝ), mul_zero]; exact sq_nonneg _
    · rw [max_eq_left positive]
  refine ⟨relu_is_integrable, ?_⟩
  -- The same average with both signs turned round.
  have turned :
      ∫ feature, max (feature.1 * input + feature.2) 0 ^ 2 ∂RELU_FEATURE_LAW
        = ∫ feature, max (-(feature.1 * input + feature.2)) 0 ^ 2 ∂RELU_FEATURE_LAW := by
    rw [← relu_feature_law_is_unchanged_by_turning_both_signs.integral_comp']
    congr 1
    funext feature
    have flips : (-feature).1 * input + (-feature).2 = -(feature.1 * input + feature.2) := by
      simp only [Prod.fst_neg, Prod.snd_neg]; ring
    simp only [MeasurableEquiv.neg_apply, flips]
  have turned_is_integrable : Integrable
      (fun feature : ℝ × ℝ => max (-(feature.1 * input + feature.2)) 0 ^ 2)
      RELU_FEATURE_LAW := by
    refine square_is_integrable.mono' (by fun_prop) (ae_of_all _ fun feature => ?_)
    rw [Real.norm_eq_abs, abs_of_nonneg (sq_nonneg _)]
    rcases le_total (feature.1 * input + feature.2) 0 with negative | positive
    · rw [max_eq_left (neg_nonneg.mpr negative), neg_sq]
    · rw [max_eq_right (neg_nonpos.mpr positive), sq (0 : ℝ), mul_zero]; exact sq_nonneg _
  have halves_add_up :
      (∫ feature, max (feature.1 * input + feature.2) 0 ^ 2 ∂RELU_FEATURE_LAW)
          + ∫ feature, max (-(feature.1 * input + feature.2)) 0 ^ 2 ∂RELU_FEATURE_LAW
        = input ^ 2 + 1 / 3 := by
    rw [← integral_add relu_is_integrable turned_is_integrable, ← square_mean]
    congr 1
    funext feature
    rcases le_total (feature.1 * input + feature.2) 0 with negative | positive
    · rw [max_eq_right negative, max_eq_left (neg_nonneg.mpr negative)]; ring
    · rw [max_eq_left positive, max_eq_right (neg_nonpos.mpr positive)]; ring
  linarith

/-- **For random ReLU features `K[i, i] / features` tends to
`(input² + 1/3) / 2`** as the features are drawn one by one, apart from each
other and from one law (the strong law of large numbers). -/
theorem average_squared_relu_feature_tends_to_input_squared_plus_a_third_over_two
    {Outcomes : Type*} [MeasurableSpace Outcomes] (chance : Measure Outcomes)
    (draw : ℕ → Outcomes → ℝ × ℝ)
    (draws_are_measurable : ∀ k, Measurable (draw k))
    (each_draw_has_the_law : ∀ k, MeasurePreserving (draw k) chance RELU_FEATURE_LAW)
    (draws_are_apart : Pairwise fun j k => IndepFun (draw j) (draw k) chance)
    (input : ℝ) :
    let relu_feature := fun feature : ℝ × ℝ => max (feature.1 * input + feature.2) 0
    let average_square := fun outcome (size : ℕ) =>
      (∑ k ∈ Finset.range size, relu_feature (draw k outcome) ^ 2) / size
    ∀ᵐ outcome ∂chance,
      Tendsto (average_square outcome) atTop (𝓝 ((input ^ 2 + 1 / 3) / 2)) := by
  unfold_named_pieces
  dsimp only
  obtain ⟨square_is_integrable, square_mean⟩ :=
    average_square_of_a_random_relu_feature_is_input_squared_plus_a_third_over_two input
  set square := fun feature : ℝ × ℝ => max (feature.1 * input + feature.2) 0 ^ 2 with square_name
  have square_is_measurable : Measurable square := by fun_prop
  have first_is_integrable : Integrable (fun outcome => square (draw 0 outcome)) chance :=
    (each_draw_has_the_law 0).integrable_comp_of_integrable square_is_integrable
  have squares_are_apart :
      Pairwise fun j k => IndepFun (fun outcome => square (draw j outcome))
        (fun outcome => square (draw k outcome)) chance := fun j k different =>
    (draws_are_apart different).comp square_is_measurable square_is_measurable
  have squares_are_alike : ∀ k, IdentDistrib (fun outcome => square (draw k outcome))
      (fun outcome => square (draw 0 outcome)) chance chance := fun k =>
    (IdentDistrib.mk (draws_are_measurable k).aemeasurable
      (draws_are_measurable 0).aemeasurable
      (by rw [(each_draw_has_the_law k).map_eq, (each_draw_has_the_law 0).map_eq])).comp
      square_is_measurable
  have mean_of_the_first :
      ∫ outcome, square (draw 0 outcome) ∂chance = (input ^ 2 + 1 / 3) / 2 := by
    rw [← square_mean, ← (each_draw_has_the_law 0).map_eq,
      integral_map (draws_are_measurable 0).aemeasurable
        square_is_measurable.aestronglyMeasurable]
  have law_of_large_numbers := strong_law_ae_real
    (fun k outcome => square (draw k outcome)) first_is_integrable squares_are_apart
    squares_are_alike
  rw [mean_of_the_first] at law_of_large_numbers
  exact law_of_large_numbers

end SquigglyLine
