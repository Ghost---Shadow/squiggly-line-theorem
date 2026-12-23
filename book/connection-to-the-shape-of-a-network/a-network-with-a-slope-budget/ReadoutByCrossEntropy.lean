/-
# A readout trained with cross-entropy with nothing to tune

The blocks of the page "A network with a slope budget" are frozen, so the
readout is a linear map of fixed features, and the cross-entropy is convex in
it. This file gives a training step with no learning rate.

The standard names: multinomial logistic regression; the quadratic upper bound
of Böhning; a majorise-minimise step; Hoeffding's lemma.

## In plain English

1. For one example, raise the score of class `c` by `h_c`. The cross-entropy
   rises by at most

       (slope of the loss along h) + (highest h - lowest h) ^ 2 / 8.

   The slope is `sum of (probability - one-hot) × h`. The second term is
   Hoeffding's lemma: the variance of a number that stays between two limits is
   at most the square of the gap over four.
2. `(highest - lowest) ^ 2` is at most `2 × sum of h ^ 2`. So the second term
   is at most `sum of h ^ 2 / 4`.
3. A change `Δ` of the readout changes the scores of example `n` by
   `h_n = Δ x_n`. Adding over the examples, the loss after the change is at
   most the loss before, plus the slope, plus a quarter of the summed squares
   of the changes of the scores. The right side is a quadratic in `Δ`.
4. Minimise the quadratic: one linear solve, with the same matrix
   `X'X` at every step. There the right side is below the loss before by a
   quarter of the summed squares of the changes of the scores. So the step
   never raises the loss, and no number had to be chosen.
-/
import Mathlib.Probability.Moments.SubGaussian
import Mathlib.Probability.ProbabilityMassFunction.Integrals
import «reading-the-proofs».«reading-a-proof».Style
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».SlopeBudget

namespace SquigglyLine

open MeasureTheory ProbabilityTheory NNReal

/-- The probability the softmax gives to a class.
Python: `torch.softmax(scores, dim=-1)[chosen]`. -/
noncomputable def GET_PROBABILITY {Class : Type*} [Fintype Class]
    (scores : Class → ℝ) (chosen : Class) : ℝ :=
  Real.exp (scores chosen) / ∑ other, Real.exp (scores other)

/-- **The logarithm of the summed exponentials is below its tangent plus an
eighth of the squared spread.** Raise the scores by `rise`. The logarithm of
the summed exponentials rises by at most the probability-weighted average of
the rises plus `(highest rise - lowest rise) ^ 2 / 8`.
This is Hoeffding's lemma for the class drawn by the softmax. -/
theorem the_log_of_the_summed_exponentials_is_at_most_its_tangent_plus_an_eighth_of_the_squared_spread
    {Class : Type*} [Fintype Class] [Nonempty Class]
    (scores rise : Class → ℝ)
    (lowest highest : ℝ)
    (rise_stays_between : ∀ label, rise label ∈ Set.Icc lowest highest) :
    Real.log (∑ label, Real.exp (scores label + rise label))
      ≤ Real.log (∑ label, Real.exp (scores label))
        + ∑ label, GET_PROBABILITY scores label * rise label
        + (highest - lowest) ^ 2 / 8 := by
  classical
  let : MeasurableSpace Class := ⊤
  have : MeasurableSingletonClass Class := ⟨fun _ => trivial⟩
  set total := ∑ label, Real.exp (scores label) with total_def
  have total_pos : 0 < total :=
    Finset.sum_pos (fun label _ => Real.exp_pos _) Finset.univ_nonempty
  have probability_nonneg : ∀ label, 0 ≤ GET_PROBABILITY scores label := fun label =>
    div_nonneg (Real.exp_pos _).le total_pos.le
  have probabilities_add_to_one : ∑ label, GET_PROBABILITY scores label = 1 := by
    unfold GET_PROBABILITY
    rw [← Finset.sum_div, div_self total_pos.ne']
  set drawn : PMF Class :=
    PMF.ofFintype (fun label => ENNReal.ofReal (GET_PROBABILITY scores label)) (by
      rw [← ENNReal.ofReal_sum_of_nonneg fun label _ => probability_nonneg label,
        probabilities_add_to_one, ENNReal.ofReal_one]) with drawn_def
  have average : ∀ amount : Class → ℝ,
      ∫ label, amount label ∂drawn.toMeasure
        = ∑ label, GET_PROBABILITY scores label * amount label := by
    intro amount
    rw [PMF.integral_eq_sum]
    refine Finset.sum_congr rfl fun label _ => ?_
    rw [drawn_def, PMF.ofFintype_apply, ENNReal.toReal_ofReal (probability_nonneg label),
      smul_eq_mul]
  have hoeffding :=
    (hasSubgaussianMGF_of_mem_Icc (μ := drawn.toMeasure) (X := rise) (a := lowest)
      (b := highest) (measurable_of_finite rise).aemeasurable
      (ae_of_all _ rise_stays_between)).mgf_le 1
  set mean := ∑ label, GET_PROBABILITY scores label * rise label with mean_def
  unfold mgf at hoeffding
  rw [average, average, ← mean_def] at hoeffding
  have spread : ((((‖highest - lowest‖₊ / 2) ^ 2 : ℝ≥0)) : ℝ) * (1 : ℝ) ^ 2 / 2
      = (highest - lowest) ^ 2 / 8 := by
    push_cast
    rw [Real.norm_eq_abs, div_pow, sq_abs]
    ring
  rw [spread] at hoeffding
  have left_side :
      ∑ label, GET_PROBABILITY scores label * Real.exp (1 * (rise label - mean))
        = (∑ label, Real.exp (scores label + rise label)) / total * Real.exp (-mean) := by
    rw [Finset.sum_div, Finset.sum_mul]
    refine Finset.sum_congr rfl fun label _ => ?_
    unfold GET_PROBABILITY
    rw [← total_def, one_mul, sub_eq_add_neg, Real.exp_add, Real.exp_add]
    ring
  rw [left_side] at hoeffding
  have risen_pos : 0 < ∑ label, Real.exp (scores label + rise label) :=
    Finset.sum_pos (fun label _ => Real.exp_pos _) Finset.univ_nonempty
  have logs := Real.log_le_log
    (mul_pos (div_pos risen_pos total_pos) (Real.exp_pos _)) hoeffding
  rw [Real.log_mul (div_pos risen_pos total_pos).ne' (Real.exp_pos _).ne',
    Real.log_div risen_pos.ne' total_pos.ne', Real.log_exp, Real.log_exp] at logs
  linarith

/-- **The squared spread is at most twice the sum of the squares.** For any
two entries, `(a - b) ^ 2 ≤ 2 a ^ 2 + 2 b ^ 2`. -/
theorem the_squared_spread_is_at_most_twice_the_sum_of_the_squares
    {Class : Type*} [Fintype Class] [Nonempty Class]
    (rise : Class → ℝ) :
    ∃ lowest highest, (∀ label, rise label ∈ Set.Icc lowest highest)
      ∧ (highest - lowest) ^ 2 ≤ 2 * ∑ label, rise label ^ 2 := by
  classical
  obtain ⟨top, _, top_is_highest⟩ :=
    Finset.exists_max_image Finset.univ rise Finset.univ_nonempty
  obtain ⟨bottom, _, bottom_is_lowest⟩ :=
    Finset.exists_min_image Finset.univ rise Finset.univ_nonempty
  refine ⟨rise bottom, rise top,
    fun label => ⟨bottom_is_lowest label (Finset.mem_univ _),
      top_is_highest label (Finset.mem_univ _)⟩, ?_⟩
  by_cases same : top = bottom
  · rw [same, sub_self, zero_pow two_ne_zero]
    exact mul_nonneg zero_le_two (Finset.sum_nonneg fun _ _ => sq_nonneg _)
  have two_of_them : rise top ^ 2 + rise bottom ^ 2 ≤ ∑ label, rise label ^ 2 := by
    rw [← Finset.sum_pair (f := fun label => rise label ^ 2) same]
    exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
      (fun _ _ _ => sq_nonneg _)
  nlinarith [sq_nonneg (rise top + rise bottom)]

/-- **The cross-entropy is below a quadratic in the change of the scores.**
For one example, changing the scores by `change` raises the cross-entropy by at
most its slope along the change plus a quarter of the summed squares. -/
theorem the_cross_entropy_rises_by_at_most_its_slope_plus_a_quarter_of_the_squared_change
    {Class : Type*} [Fintype Class] [DecidableEq Class] [Nonempty Class]
    (scores change : Class → ℝ)
    (answer : Class) :
    -GET_LOG_PROBABILITY (fun label => scores label + change label) answer
      ≤ -GET_LOG_PROBABILITY scores answer
        + ∑ label, (GET_PROBABILITY scores label - if label = answer then 1 else 0)
            * change label
        + (∑ label, change label ^ 2) / 4 := by
  obtain ⟨lowest, highest, between, spread⟩ :=
    the_squared_spread_is_at_most_twice_the_sum_of_the_squares change
  have tangent :=
    the_log_of_the_summed_exponentials_is_at_most_its_tangent_plus_an_eighth_of_the_squared_spread
      scores change lowest highest between
  have slope :
      ∑ label, (GET_PROBABILITY scores label - if label = answer then 1 else 0) * change label
        = ∑ label, GET_PROBABILITY scores label * change label - change answer := by
    simp only [sub_mul, Finset.sum_sub_distrib, ite_mul, one_mul, zero_mul,
      Finset.sum_ite_eq', Finset.mem_univ, ite_true]
  unfold GET_LOG_PROBABILITY
  rw [slope]
  linarith

/-- **A step of the readout with no step size never raises the cross-entropy.**
`features` sends the weights of the readout to the scores of all examples (it is
linear in the weights). `step` solves the normal equations of the quadratic
bound: half its scores, against the scores of any direction, cancel the slope of
the loss along that direction. A `damping` times the inner product of the step
with the direction may be added, which makes the solve possible when the
features are linearly dependent. Then the summed cross-entropy falls by at least
a quarter of the summed squares of the changes of the scores. No learning rate
appears anywhere. -/
theorem a_readout_step_that_solves_the_quadratic_bound_never_raises_the_cross_entropy
    {Weights Example Class : Type*} [NormedAddCommGroup Weights] [InnerProductSpace ℝ Weights]
    [Fintype Example] [Fintype Class] [DecidableEq Class] [Nonempty Class]
    (features : Weights →ₗ[ℝ] (Example → Class → ℝ))
    (answers : Example → Class)
    (weights step : Weights)
    {damping : ℝ}
    (damping_nonneg : 0 ≤ damping)
    (step_solves_the_normal_equations : ∀ direction : Weights,
      (∑ sample, ∑ label,
        (features step sample label / 2
          + (GET_PROBABILITY (features weights sample) label
              - if label = answers sample then 1 else 0))
          * features direction sample label)
        + damping * inner ℝ step direction = 0) :
    let loss := fun any_weights : Weights =>
      ∑ sample, -GET_LOG_PROBABILITY (features any_weights sample) (answers sample)
    loss (weights + step)
      ≤ loss weights - (∑ sample, ∑ label, features step sample label ^ 2) / 4 := by
  intro loss
  have each_example : ∀ sample,
      -GET_LOG_PROBABILITY (features (weights + step) sample) (answers sample)
        ≤ -GET_LOG_PROBABILITY (features weights sample) (answers sample)
          + ∑ label, (GET_PROBABILITY (features weights sample) label
              - if label = answers sample then 1 else 0) * features step sample label
          + (∑ label, features step sample label ^ 2) / 4 := by
    intro sample
    have new_scores : features (weights + step) sample
        = fun label => features weights sample label + features step sample label := by
      rw [map_add]
      rfl
    rw [new_scores]
    exact the_cross_entropy_rises_by_at_most_its_slope_plus_a_quarter_of_the_squared_change
      (features weights sample) (features step sample) (answers sample)
  have summed := Finset.sum_le_sum fun sample (_ : sample ∈ Finset.univ) => each_example sample
  rw [Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.sum_div] at summed
  have at_the_step := step_solves_the_normal_equations step
  have split :
      ∑ sample, ∑ label,
          (features step sample label / 2
            + (GET_PROBABILITY (features weights sample) label
                - if label = answers sample then 1 else 0))
            * features step sample label
        = (∑ sample, ∑ label, features step sample label ^ 2) / 2
          + ∑ sample, ∑ label, (GET_PROBABILITY (features weights sample) label
              - if label = answers sample then 1 else 0) * features step sample label := by
    rw [Finset.sum_div, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun sample _ => ?_
    rw [Finset.sum_div, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun label _ => ?_
    ring
  rw [split, real_inner_self_eq_norm_sq] at at_the_step
  have damped := mul_nonneg damping_nonneg (sq_nonneg ‖step‖)
  change loss (weights + step) ≤ loss weights + _ + _ at summed
  linarith

end SquigglyLine
