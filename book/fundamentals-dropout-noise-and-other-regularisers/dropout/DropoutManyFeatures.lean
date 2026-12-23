/-
Dropout with many features, the gradient it adds, the mask as a random
variable, and the best keep share. For the page "Dropout is weight decay".

In plain English. By `dropout_adds_a_penalty_over_a_dataset` the expected loss
under dropout is, with `v` the mask variance and `size j` the total squared
size of feature `j`,

    Σ_examples (label - Σ_j value j * weight j)²  +  v * Σ_j size j * weight j².

* **The minimiser.** Call a weight vector a *solution* when for every feature
  `j`: `Σ_examples value j * answer + v * size j * weight j
  = Σ_examples value j * label`. In matrix words
  `(AᵀA + v diag size) w = Aᵀ y`. Expanding the squares around a solution, the
  linear terms cancel, and what is left is the loss at the solution plus a sum
  of squares. So a solution is a minimiser. With `v > 0` and no feature that
  is zero everywhere there is exactly one solution, because the matrix sends
  only zero to zero.
* **The gradient** is the plain gradient plus `2 v size j weight j`.
* **The keep mask** is `1 / p` with probability `p` and `0` otherwise. It is a
  probability measure with mean one and variance `(1 - p) / p`.
* **The length of the minimiser.** Each of two minimisers, for two variances,
  is at least as good as the other for its own loss. Adding the two
  inequalities, the penalty `Σ size j weight j²` cannot rise when the variance
  rises. With features of one size that is the length. With unequal sizes the
  plain length can rise: there is a two by two example.
* **The best keep share.** Let the least-squares weight be the true weight
  plus noise of mean zero (one feature, or features at right angles and of one
  size). Keeping with share `p` multiplies it by `p`. The expected squared
  miss is a parabola in `p`, least at
  `true² / (true² + noise variance)`.

Theorems:
* `dropout_loss_is_its_value_at_a_solution_plus_a_sum_of_squares`
* `dropout_with_many_features_has_exactly_one_minimiser_and_it_solves_the_normal_equations`
* `dropout_gradient_is_the_plain_gradient_plus_twice_variance_size_weight`
* `keep_mask_law_is_a_probability_with_mean_one_and_variance_drop_over_keep`
* `size_weighted_length_of_the_minimiser_falls_as_the_mask_variance_grows`
* `length_of_the_minimiser_falls_as_the_mask_variance_grows_for_features_of_one_size`
* `with_features_of_unequal_size_the_length_of_the_minimiser_can_grow_with_the_mask_variance`
* `expected_miss_is_least_at_the_keep_share_signal_over_signal_plus_noise`
-/
import «fundamentals-dropout-noise-and-other-regularisers».«dropout-and-noise».Dropout
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Probability.Moments.Variance

namespace SquigglyLine

open MeasureTheory ProbabilityTheory

section ManyFeatures

variable {Examples Features : Type*} [Fintype Examples] [Fintype Features]

/-- The model's answer on each example. -/
def GET_LINEAR_ANSWERS
    (feature_values : FeatureTable Examples Features)
    (weights : Features → ℝ) : Examples → ℝ :=
  fun i => ∑ j, feature_values i j * weights j

/-- The total squared size of one feature over the examples. -/
def GET_FEATURE_SIZE
    (feature_values : FeatureTable Examples Features)
    (feature : Features) : ℝ :=
  ∑ i, feature_values i feature ^ 2

/-- The expected loss under dropout, in its closed form: plain loss plus
`mask_variance` times the size-weighted squared length of the weights. -/
def GET_DROPOUT_LOSS
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    (mask_variance : ℝ)
    (weights : Features → ℝ) : ℝ :=
  ∑ i, (labels i - GET_LINEAR_ANSWERS feature_values weights i) ^ 2
    + mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j * weights j ^ 2

/-- `(AᵀA + v diag size) w = Aᵀ y`, one row for each feature. -/
def SOLVES_DROPOUT_NORMAL_EQUATIONS
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    (mask_variance : ℝ)
    (weights : Features → ℝ) : Prop :=
  ∀ j, ∑ i, feature_values i j * GET_LINEAR_ANSWERS feature_values weights i
      + mask_variance * GET_FEATURE_SIZE feature_values j * weights j
    = ∑ i, feature_values i j * labels i

/-- Swapping the two sums: a sum over examples against the answers of
`step` is a sum over features. -/
theorem overlap_with_answers_is_a_sum_over_features
    (feature_values : FeatureTable Examples Features)
    (errors : Examples → ℝ)
    (step : Features → ℝ) :
    let over_examples := ∑ i, errors i * GET_LINEAR_ANSWERS feature_values step i
    let over_features := ∑ j, step j * ∑ i, feature_values i j * errors i
    over_examples = over_features := by
  intro over_examples over_features
  simp only [over_examples, over_features, GET_LINEAR_ANSWERS, Finset.mul_sum]
  rw [Finset.sum_comm]
  exact Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun i _ => by ring

/-- **Around a solution the loss is a sum of squares.** -/
theorem dropout_loss_is_its_value_at_a_solution_plus_a_sum_of_squares
    {labels : Examples → ℝ}
    {feature_values : FeatureTable Examples Features}
    {mask_variance : ℝ}
    {solution : Features → ℝ}
    (is_solution :
      SOLVES_DROPOUT_NORMAL_EQUATIONS labels feature_values mask_variance solution)
    (weights : Features → ℝ) :
    let step : Features → ℝ := fun j => weights j - solution j
    let loss := GET_DROPOUT_LOSS labels feature_values mask_variance
    let answer_squares := ∑ i, GET_LINEAR_ANSWERS feature_values step i ^ 2
    let penalty_squares :=
      mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j * step j ^ 2
    loss weights = loss solution + answer_squares + penalty_squares := by
  intro step loss answer_squares penalty_squares
  set errors : Examples → ℝ :=
    fun i => labels i - GET_LINEAR_ANSWERS feature_values solution i with errors_def
  have answers_split (i : Examples) :
      labels i - GET_LINEAR_ANSWERS feature_values weights i
        = errors i - GET_LINEAR_ANSWERS feature_values step i := by
    simp only [errors_def, step, GET_LINEAR_ANSWERS, mul_sub, Finset.sum_sub_distrib]
    ring
  have squares_split :
      ∑ i, (labels i - GET_LINEAR_ANSWERS feature_values weights i) ^ 2
        = ∑ i, errors i ^ 2
          - 2 * ∑ i, errors i * GET_LINEAR_ANSWERS feature_values step i
          + answer_squares := by
    simp only [answers_split, answer_squares, Finset.mul_sum, ← Finset.sum_sub_distrib,
      ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  have penalty_split :
      ∑ j, GET_FEATURE_SIZE feature_values j * weights j ^ 2
        = ∑ j, GET_FEATURE_SIZE feature_values j * solution j ^ 2
          + 2 * ∑ j, step j * (GET_FEATURE_SIZE feature_values j * solution j)
          + ∑ j, GET_FEATURE_SIZE feature_values j * step j ^ 2 := by
    rw [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun j _ => by simp only [step]; ring
  have row (j : Features) :
      ∑ i, feature_values i j * errors i
        = mask_variance * (GET_FEATURE_SIZE feature_values j * solution j) := by
    have equation := is_solution j
    simp only [errors_def, mul_sub, Finset.sum_sub_distrib]
    linarith
  have cross_terms_cancel :
      ∑ i, errors i * GET_LINEAR_ANSWERS feature_values step i
        = mask_variance
          * ∑ j, step j * (GET_FEATURE_SIZE feature_values j * solution j) := by
    rw [overlap_with_answers_is_a_sum_over_features, Finset.mul_sum]
    exact Finset.sum_congr rfl fun j _ => by rw [row j]; ring
  show ∑ i, (labels i - GET_LINEAR_ANSWERS feature_values weights i) ^ 2
        + mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j * weights j ^ 2
    = ∑ i, errors i ^ 2
        + mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j * solution j ^ 2
      + answer_squares
      + mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j * step j ^ 2
  rw [squares_split, penalty_split, cross_terms_cancel]
  ring

/-- A solution of the normal equations is a minimiser. -/
theorem solution_of_the_normal_equations_is_a_minimiser
    {labels : Examples → ℝ}
    {feature_values : FeatureTable Examples Features}
    {mask_variance : ℝ}
    (mask_variance_nonneg : 0 ≤ mask_variance)
    {solution : Features → ℝ}
    (is_solution :
      SOLVES_DROPOUT_NORMAL_EQUATIONS labels feature_values mask_variance solution)
    (weights : Features → ℝ) :
    let loss := GET_DROPOUT_LOSS labels feature_values mask_variance
    loss solution ≤ loss weights := by
  intro loss
  have split := dropout_loss_is_its_value_at_a_solution_plus_a_sum_of_squares
    is_solution weights
  simp only at split
  have first : 0 ≤ ∑ i, GET_LINEAR_ANSWERS feature_values
      (fun j => weights j - solution j) i ^ 2 :=
    Finset.sum_nonneg fun i _ => sq_nonneg _
  have second : 0 ≤ ∑ j, GET_FEATURE_SIZE feature_values j * (weights j - solution j) ^ 2 :=
    Finset.sum_nonneg fun j _ =>
      mul_nonneg (Finset.sum_nonneg fun i _ => sq_nonneg _) (sq_nonneg _)
  have := mul_nonneg mask_variance_nonneg second
  show loss solution ≤ loss weights
  simp only [loss]
  linarith

/-- **One minimiser, and it solves `(AᵀA + v diag size) w = Aᵀ y`.** For a
positive mask variance and no feature that is zero on every example. -/
theorem dropout_with_many_features_has_exactly_one_minimiser_and_it_solves_the_normal_equations
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    {mask_variance : ℝ}
    (mask_variance_pos : 0 < mask_variance)
    (no_feature_is_zero : ∀ j, 0 < GET_FEATURE_SIZE feature_values j) :
    let loss := GET_DROPOUT_LOSS labels feature_values mask_variance
    ∃ solution,
      SOLVES_DROPOUT_NORMAL_EQUATIONS labels feature_values mask_variance solution ∧
      (∀ weights, loss solution ≤ loss weights) ∧
      (∀ other, (∀ weights, loss other ≤ loss weights) → other = solution) := by
  intro loss
  -- The matrix `AᵀA + v diag size`, as a linear map.
  let system : (Features → ℝ) →ₗ[ℝ] (Features → ℝ) :=
    { toFun := fun w j =>
        ∑ i, feature_values i j * GET_LINEAR_ANSWERS feature_values w i
          + mask_variance * GET_FEATURE_SIZE feature_values j * w j
      map_add' := fun u w => by
        funext j
        simp only [GET_LINEAR_ANSWERS, Pi.add_apply, mul_add, Finset.sum_add_distrib]
        ring
      map_smul' := fun scale w => by
        funext j
        have answers (i : Examples) :
            GET_LINEAR_ANSWERS feature_values (scale • w) i
              = scale * GET_LINEAR_ANSWERS feature_values w i := by
          simp only [GET_LINEAR_ANSWERS, Pi.smul_apply, smul_eq_mul, Finset.mul_sum]
          exact Finset.sum_congr rfl fun j _ => by ring
        have pulled :
            ∑ i, feature_values i j * (scale * GET_LINEAR_ANSWERS feature_values w i)
              = scale * ∑ i, feature_values i j * GET_LINEAR_ANSWERS feature_values w i := by
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl fun i _ => by ring
        simp only [answers, pulled, Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
        ring }
  have only_zero_goes_to_zero : ∀ w, system w = 0 → w = 0 := by
    intro w goes_to_zero
    have paired : ∑ j, w j * system w j = 0 := by
      simp [goes_to_zero]
    have as_squares : ∑ j, w j * system w j
        = ∑ i, GET_LINEAR_ANSWERS feature_values w i ^ 2
          + mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j * w j ^ 2 := by
      have answers := overlap_with_answers_is_a_sum_over_features feature_values
        (GET_LINEAR_ANSWERS feature_values w) w
      simp only at answers
      rw [show (∑ i, GET_LINEAR_ANSWERS feature_values w i ^ 2)
          = ∑ i, GET_LINEAR_ANSWERS feature_values w i * GET_LINEAR_ANSWERS feature_values w i
          from Finset.sum_congr rfl fun i _ => sq _, answers, Finset.mul_sum,
        ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun j _ => ?_
      show w j * (∑ i, feature_values i j * GET_LINEAR_ANSWERS feature_values w i
          + mask_variance * GET_FEATURE_SIZE feature_values j * w j) = _
      ring
    have answer_squares_nonneg :
        0 ≤ ∑ i, GET_LINEAR_ANSWERS feature_values w i ^ 2 :=
      Finset.sum_nonneg fun i _ => sq_nonneg _
    have each_nonneg : ∀ j ∈ Finset.univ,
        0 ≤ GET_FEATURE_SIZE feature_values j * w j ^ 2 :=
      fun j _ => mul_nonneg (no_feature_is_zero j).le (sq_nonneg _)
    have penalty_nonneg := Finset.sum_nonneg each_nonneg
    have penalty_zero : ∑ j, GET_FEATURE_SIZE feature_values j * w j ^ 2 = 0 := by
      have : mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j * w j ^ 2 ≤ 0 := by
        linarith
      exact le_antisymm (nonpos_of_mul_nonpos_right this mask_variance_pos) penalty_nonneg
    funext j
    have term := (Finset.sum_eq_zero_iff_of_nonneg each_nonneg).mp penalty_zero j
      (Finset.mem_univ j)
    rcases mul_eq_zero.mp term with size_zero | weight_zero
    · exact absurd size_zero (no_feature_is_zero j).ne'
    · exact (pow_eq_zero_iff two_ne_zero).mp weight_zero
  have injective : Function.Injective system :=
    (injective_iff_map_eq_zero system).mpr only_zero_goes_to_zero
  obtain ⟨solution, solved⟩ :=
    (LinearMap.injective_iff_surjective.mp injective) fun j => ∑ i, feature_values i j * labels i
  have is_solution :
      SOLVES_DROPOUT_NORMAL_EQUATIONS labels feature_values mask_variance solution :=
    fun j => congrFun solved j
  have is_minimiser (weights : Features → ℝ) : loss solution ≤ loss weights :=
    solution_of_the_normal_equations_is_a_minimiser mask_variance_pos.le is_solution weights
  refine ⟨solution, is_solution, is_minimiser, fun other other_is_best => ?_⟩
  have split := dropout_loss_is_its_value_at_a_solution_plus_a_sum_of_squares
    is_solution other
  simp only at split
  have not_above := other_is_best solution
  simp only [loss] at not_above
  have answer_squares_nonneg : 0 ≤ ∑ i, GET_LINEAR_ANSWERS feature_values
      (fun j => other j - solution j) i ^ 2 :=
    Finset.sum_nonneg fun i _ => sq_nonneg _
  have each_nonneg : ∀ j ∈ Finset.univ,
      0 ≤ GET_FEATURE_SIZE feature_values j * (other j - solution j) ^ 2 :=
    fun j _ => mul_nonneg (no_feature_is_zero j).le (sq_nonneg _)
  have penalty_nonneg := Finset.sum_nonneg each_nonneg
  have penalty_zero :
      ∑ j, GET_FEATURE_SIZE feature_values j * (other j - solution j) ^ 2 = 0 := by
    have : mask_variance
        * ∑ j, GET_FEATURE_SIZE feature_values j * (other j - solution j) ^ 2 ≤ 0 := by
      linarith
    exact le_antisymm (nonpos_of_mul_nonpos_right this mask_variance_pos) penalty_nonneg
  funext j
  have term := (Finset.sum_eq_zero_iff_of_nonneg each_nonneg).mp penalty_zero j
    (Finset.mem_univ j)
  rcases mul_eq_zero.mp term with size_zero | gap_zero
  · exact absurd size_zero (no_feature_is_zero j).ne'
  · exact sub_eq_zero.mp ((pow_eq_zero_iff two_ne_zero).mp gap_zero)

/-- **The gradient under dropout** is the plain gradient plus
`2 × mask_variance × size × weight`, feature by feature. -/
theorem dropout_gradient_is_the_plain_gradient_plus_twice_variance_size_weight
    (labels : Examples → ℝ)
    (feature_values : FeatureTable Examples Features)
    (mask_variance : ℝ)
    (weights direction : Features → ℝ) :
    let plain_gradient : Features → ℝ := fun j =>
      -2 * ∑ i, feature_values i j
        * (labels i - GET_LINEAR_ANSWERS feature_values weights i)
    let dropout_gradient : Features → ℝ := fun j =>
      plain_gradient j
        + 2 * mask_variance * GET_FEATURE_SIZE feature_values j * weights j
    HasDerivAt
      (fun fraction : ℝ => GET_DROPOUT_LOSS labels feature_values mask_variance
        (fun j => weights j + fraction * direction j))
      (∑ j, direction j * dropout_gradient j) 0 := by
  intro plain_gradient dropout_gradient
  have answers (i : Examples) (fraction : ℝ) :
      GET_LINEAR_ANSWERS feature_values (fun j => weights j + fraction * direction j) i
        = GET_LINEAR_ANSWERS feature_values weights i
          + fraction * GET_LINEAR_ANSWERS feature_values direction i := by
    simp only [GET_LINEAR_ANSWERS, Finset.mul_sum, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun j _ => by ring
  have line (start slope : ℝ) :
      HasDerivAt (fun fraction : ℝ => start + fraction * slope) slope 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).mul_const slope).const_add start
  have data_part : HasDerivAt
      (fun fraction : ℝ => ∑ i, (labels i
        - (GET_LINEAR_ANSWERS feature_values weights i
          + fraction * GET_LINEAR_ANSWERS feature_values direction i)) ^ 2)
      (∑ i, -2 * ((labels i - GET_LINEAR_ANSWERS feature_values weights i)
        * GET_LINEAR_ANSWERS feature_values direction i)) 0 := by
    refine HasDerivAt.fun_sum fun i _ => ?_
    have inner := (line (GET_LINEAR_ANSWERS feature_values weights i)
      (GET_LINEAR_ANSWERS feature_values direction i)).const_sub (labels i)
    refine (inner.pow 2).congr_deriv ?_
    simp only [zero_mul, add_zero]
    ring
  have penalty_part : HasDerivAt
      (fun fraction : ℝ => mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j
        * (weights j + fraction * direction j) ^ 2)
      (mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j
        * (2 * weights j * direction j)) 0 := by
    refine (HasDerivAt.fun_sum fun j _ => ?_).const_mul mask_variance
    refine (((line (weights j) (direction j)).pow 2).const_mul _).congr_deriv ?_
    simp
  have both := data_part.add penalty_part
  have same : (fun fraction : ℝ => GET_DROPOUT_LOSS labels feature_values mask_variance
        (fun j => weights j + fraction * direction j))
      = fun fraction : ℝ => (∑ i, (labels i
          - (GET_LINEAR_ANSWERS feature_values weights i
            + fraction * GET_LINEAR_ANSWERS feature_values direction i)) ^ 2)
        + mask_variance * ∑ j, GET_FEATURE_SIZE feature_values j
          * (weights j + fraction * direction j) ^ 2 := by
    funext fraction
    simp only [GET_DROPOUT_LOSS, answers]
  rw [same]
  refine both.congr_deriv ?_
  rw [← Finset.mul_sum, overlap_with_answers_is_a_sum_over_features, Finset.mul_sum,
    Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun j _ => by
    simp only [dropout_gradient, plain_gradient]
    ring

/-- **More dropout, shorter weights**, with each weight counted by the size of
its feature. -/
theorem size_weighted_length_of_the_minimiser_falls_as_the_mask_variance_grows
    {labels : Examples → ℝ}
    {feature_values : FeatureTable Examples Features}
    {small_variance large_variance : ℝ}
    (variance_grows : small_variance < large_variance)
    {small_minimiser large_minimiser : Features → ℝ}
    (small_is_best : ∀ weights,
      GET_DROPOUT_LOSS labels feature_values small_variance small_minimiser
        ≤ GET_DROPOUT_LOSS labels feature_values small_variance weights)
    (large_is_best : ∀ weights,
      GET_DROPOUT_LOSS labels feature_values large_variance large_minimiser
        ≤ GET_DROPOUT_LOSS labels feature_values large_variance weights) :
    let weighted_length : (Features → ℝ) → ℝ := fun weights =>
      ∑ j, GET_FEATURE_SIZE feature_values j * weights j ^ 2
    weighted_length large_minimiser ≤ weighted_length small_minimiser := by
  intro weighted_length
  have first := small_is_best large_minimiser
  have second := large_is_best small_minimiser
  simp only [GET_DROPOUT_LOSS] at first second
  show ∑ j, GET_FEATURE_SIZE feature_values j * large_minimiser j ^ 2
    ≤ ∑ j, GET_FEATURE_SIZE feature_values j * small_minimiser j ^ 2
  by_contra longer
  rw [not_le] at longer
  have := mul_pos (sub_pos.mpr variance_grows) (sub_pos.mpr longer)
  nlinarith

/-- With features of one size, the squared length itself falls. -/
theorem length_of_the_minimiser_falls_as_the_mask_variance_grows_for_features_of_one_size
    {labels : Examples → ℝ}
    {feature_values : FeatureTable Examples Features}
    {feature_size : ℝ}
    (feature_size_pos : 0 < feature_size)
    (features_have_equal_size : ∀ j, GET_FEATURE_SIZE feature_values j = feature_size)
    {small_variance large_variance : ℝ}
    (variance_grows : small_variance < large_variance)
    {small_minimiser large_minimiser : Features → ℝ}
    (small_is_best : ∀ weights,
      GET_DROPOUT_LOSS labels feature_values small_variance small_minimiser
        ≤ GET_DROPOUT_LOSS labels feature_values small_variance weights)
    (large_is_best : ∀ weights,
      GET_DROPOUT_LOSS labels feature_values large_variance large_minimiser
        ≤ GET_DROPOUT_LOSS labels feature_values large_variance weights) :
    let squared_length : (Features → ℝ) → ℝ := fun weights => ∑ j, weights j ^ 2
    squared_length large_minimiser ≤ squared_length small_minimiser := by
  intro squared_length
  have weighted := size_weighted_length_of_the_minimiser_falls_as_the_mask_variance_grows
    variance_grows small_is_best large_is_best
  simp only [features_have_equal_size, ← Finset.mul_sum] at weighted
  exact le_of_mul_le_mul_left weighted feature_size_pos

end ManyFeatures

/-- **With unequal sizes the plain length can grow.** Two examples, two
features: the weights `(0, -1)` are the fit with no dropout, and at mask
variance `1 / 4` the fit `(156 / 181, -116 / 181)` is longer. -/
theorem with_features_of_unequal_size_the_length_of_the_minimiser_can_grow_with_the_mask_variance :
    let feature_values : FeatureTable (Fin 2) (Fin 2) := ![![0, 2], ![-1, 3]]
    let labels : Fin 2 → ℝ := ![-2, -3]
    let no_dropout_fit : Fin 2 → ℝ := ![0, -1]
    let dropout_fit : Fin 2 → ℝ := ![156 / 181, -116 / 181]
    SOLVES_DROPOUT_NORMAL_EQUATIONS labels feature_values 0 no_dropout_fit
      ∧ SOLVES_DROPOUT_NORMAL_EQUATIONS labels feature_values (1 / 4) dropout_fit
      ∧ ∑ j, no_dropout_fit j ^ 2 < ∑ j, dropout_fit j ^ 2 := by
  intro feature_values labels no_dropout_fit dropout_fit
  refine ⟨?_, ?_, ?_⟩
  · intro j
    fin_cases j <;>
      norm_num [GET_LINEAR_ANSWERS, GET_FEATURE_SIZE, Fin.sum_univ_two, feature_values,
        labels, no_dropout_fit]
  · intro j
    fin_cases j <;>
      norm_num [GET_LINEAR_ANSWERS, GET_FEATURE_SIZE, Fin.sum_univ_two, feature_values,
        labels, dropout_fit]
  · norm_num [Fin.sum_univ_two, no_dropout_fit, dropout_fit]

/-! ### The keep mask as a random variable -/

/-- The law of the usual mask: `1 / keep_share` with probability `keep_share`,
and `0` otherwise. -/
noncomputable def MAKE_KEEP_MASK_LAW
    (keep_share : ℝ) : Measure ℝ :=
  ENNReal.ofReal keep_share • Measure.dirac (1 / keep_share)
    + ENNReal.ofReal (1 - keep_share) • Measure.dirac 0

/-- **The keep mask has mean one and variance `(1 - p) / p`.** -/
theorem keep_mask_law_is_a_probability_with_mean_one_and_variance_drop_over_keep
    {keep_share : ℝ}
    (keep_share_pos : 0 < keep_share)
    (keep_share_le_one : keep_share ≤ 1) :
    let law := MAKE_KEEP_MASK_LAW keep_share
    IsProbabilityMeasure law
      ∧ ∫ mask, mask ∂law = 1
      ∧ variance (fun mask => mask) law = (1 - keep_share) / keep_share := by
  intro law
  have drop_nonneg : 0 ≤ 1 - keep_share := by linarith
  have probability : IsProbabilityMeasure law := by
    constructor
    simp only [law, MAKE_KEEP_MASK_LAW, Measure.add_apply, Measure.smul_apply,
      measure_univ, smul_eq_mul, mul_one]
    rw [← ENNReal.ofReal_add keep_share_pos.le drop_nonneg]
    simp
  have average (quantity : ℝ → ℝ) :
      ∫ mask, quantity mask ∂law
        = keep_share * quantity (1 / keep_share) + (1 - keep_share) * quantity 0 := by
    have at_point (point : ℝ) : Integrable quantity (Measure.dirac point) :=
      integrable_dirac enorm_lt_top
    simp only [law, MAKE_KEEP_MASK_LAW]
    rw [integral_add_measure ((at_point _).smul_measure ENNReal.ofReal_ne_top)
      ((at_point _).smul_measure ENNReal.ofReal_ne_top), integral_smul_measure,
      integral_smul_measure, integral_dirac, integral_dirac,
      ENNReal.toReal_ofReal keep_share_pos.le, ENNReal.toReal_ofReal drop_nonneg,
      smul_eq_mul, smul_eq_mul]
  have mean_is_one : ∫ mask, mask ∂law = 1 := by
    rw [average fun mask => mask]
    field_simp
    ring
  refine ⟨probability, mean_is_one, ?_⟩
  rw [variance_eq_integral measurable_id'.aemeasurable, mean_is_one,
    average fun mask => (mask - 1) ^ 2]
  field_simp
  ring

/-! ### The best keep share -/

/-- **The best keep share is signal over signal plus noise.** For each feature
`j` the least-squares weight is `true_weights j + noise j`, the noise has mean
zero and variance `noise_variance`, and dropout with keep share `keep_share`
multiplies it by `keep_share`. The expected total squared miss is its least
value plus a square around
`signal / (signal + count × noise_variance)`. -/
theorem expected_miss_is_least_at_the_keep_share_signal_over_signal_plus_noise
    {Outcomes Features : Type*} [MeasurableSpace Outcomes] [Fintype Features]
    (probability : Measure Outcomes) [IsProbabilityMeasure probability]
    (true_weights : Features → ℝ)
    (noise : Features → Outcomes → ℝ)
    (noise_is_square_integrable : ∀ j, MemLp (noise j) 2 probability)
    (noise_is_zero_on_average : ∀ j, ∫ outcome, noise j outcome ∂probability = 0)
    {noise_variance : ℝ}
    (noise_has_this_variance : ∀ j, variance (noise j) probability = noise_variance)
    (total_is_not_zero :
      ∑ j, true_weights j ^ 2 + Fintype.card Features * noise_variance ≠ 0)
    (keep_share : ℝ) :
    let expected_miss : ℝ → ℝ := fun share =>
      ∑ j, ∫ outcome, (share * (true_weights j + noise j outcome) - true_weights j) ^ 2
        ∂probability
    let signal := ∑ j, true_weights j ^ 2
    let total_noise := Fintype.card Features * noise_variance
    let best_share := signal / (signal + total_noise)
    expected_miss keep_share
      = expected_miss best_share + (signal + total_noise) * (keep_share - best_share) ^ 2 := by
  intro expected_miss signal total_noise best_share
  have miss_formula (share : ℝ) :
      expected_miss share = (share - 1) ^ 2 * signal + share ^ 2 * total_noise := by
    have one (j : Features) :
        ∫ outcome, (share * (true_weights j + noise j outcome) - true_weights j) ^ 2
          ∂probability
        = (share - 1) ^ 2 * true_weights j ^ 2 + share ^ 2 * noise_variance := by
      have scaled : MemLp (fun outcome => share * noise j outcome) 2 probability :=
        (noise_is_square_integrable j).const_mul share
      have shifted : MemLp (fun outcome =>
          share * noise j outcome + (share - 1) * true_weights j) 2 probability :=
        scaled.add (memLp_const _)
      have mean : ∫ outcome, share * noise j outcome + (share - 1) * true_weights j
          ∂probability = (share - 1) * true_weights j := by
        rw [integral_add (scaled.integrable one_le_two) (integrable_const _),
          integral_const_mul, noise_is_zero_on_average j]
        simp
      have spread : variance (fun outcome =>
          share * noise j outcome + (share - 1) * true_weights j) probability
          = share ^ 2 * noise_variance := by
        rw [variance_add_const scaled.aestronglyMeasurable, variance_const_mul,
          noise_has_this_variance j]
      have split := variance_eq_sub shifted
      rw [spread, mean] at split
      have same : ∫ outcome, (share * (true_weights j + noise j outcome) - true_weights j) ^ 2
            ∂probability
          = ∫ outcome, ((fun outcome =>
              share * noise j outcome + (share - 1) * true_weights j) ^ 2) outcome
            ∂probability := by
        refine integral_congr_ae (Filter.Eventually.of_forall fun outcome => ?_)
        simp only [Pi.pow_apply]
        ring
      rw [same]
      linear_combination -split
    show (∑ j, ∫ outcome, (share * (true_weights j + noise j outcome) - true_weights j) ^ 2
      ∂probability) = _
    simp only [one, Finset.sum_add_distrib, ← Finset.mul_sum, Finset.sum_const,
      Finset.card_univ, nsmul_eq_mul, signal, total_noise]
  have total_ne : signal + total_noise ≠ 0 := total_is_not_zero
  rw [miss_formula, miss_formula]
  simp only [best_share]
  field_simp
  ring

end SquigglyLine
