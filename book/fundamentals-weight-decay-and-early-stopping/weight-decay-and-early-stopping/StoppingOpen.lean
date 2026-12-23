/-
Four things that `WhenToStop.lean` left open.

**One threshold for the whole residual.** The rule in use stops when the summed
residual falls to `patterns × σ²`. At that step the summed error is
`2σ² × (summed share learned)`, because pattern by pattern the error is the
residual minus `σ² × (2 × share - 1)`… more exactly `residual + σ² (1 - 2 ρ)`.
From this, no earlier step is better than half of it. A later step can be: there
are patterns (many noise patterns learned slowly, one signal pattern learned
slowly too) on which the step the rule picks costs any multiple of the next one.

**The held-out estimate.** An average of `m` losses between `0` and `loss_bound`
is off its mean by `gap` or more with chance at most
`2 exp(-2 m gap² / loss_bound²)` (Hoeffding), and a union bound covers all the
candidate steps.

**The test error does not split along the patterns.** The noise part does,
because the noise on two patterns is uncorrelated; the unlearned signal does
not, because the images of two patterns on new inputs need not be at right
angles.

**Two dips.** Ten fast patterns with a small signal and one slow pattern with a
large one: the summed error falls, rises, falls again and rises again.
-/
import Mathlib.Probability.Moments.SubGaussian
import «fundamentals-weight-decay-and-early-stopping».«weight-decay-and-early-stopping».WhenToStop

namespace SquigglyLine

open MeasureTheory ProbabilityTheory
open scoped NNReal

/-! ### One threshold for the whole residual -/

section OneThreshold

variable {Patterns : Type*} [Fintype Patterns]

/-- The expected summed residual when the share `left` of each pattern is still
to be learned. Python: `np.sum(left ** 2 * (a ** 2 + var))`. -/
def GET_SUMMED_RESIDUAL (signal left : Patterns → ℝ) (noise_variance : ℝ) : ℝ :=
  ∑ pattern, left pattern ^ 2 * (signal pattern ^ 2 + noise_variance)

/-- The expected summed error when the share `left` of each pattern is still to
be learned: unlearned signal plus learned noise. -/
def GET_SUMMED_ERROR (signal left : Patterns → ℝ) (noise_variance : ℝ) : ℝ :=
  ∑ pattern, GET_PATTERN_ERROR (signal pattern) noise_variance (1 - left pattern)

/-- **At the step where the summed residual is at the noise level, the summed
error is twice the noise times the summed share learned.** -/
theorem error_where_the_summed_residual_is_at_the_noise_level_is_twice_noise_times_learned
    (signal left : Patterns → ℝ) (noise_variance : ℝ)
    (residual_is_at_the_noise_level :
      GET_SUMMED_RESIDUAL signal left noise_variance
        = Fintype.card Patterns * noise_variance) :
    let summed_share_learned := ∑ pattern, (1 - left pattern)
    GET_SUMMED_ERROR signal left noise_variance
      = 2 * noise_variance * summed_share_learned := by
  unfold_named_pieces
  have pattern_by_pattern : ∀ pattern,
      GET_PATTERN_ERROR (signal pattern) noise_variance (1 - left pattern)
        = left pattern ^ 2 * (signal pattern ^ 2 + noise_variance)
          - noise_variance + 2 * noise_variance * (1 - left pattern) := by
    intro pattern
    unfold GET_PATTERN_ERROR
    ring
  unfold GET_SUMMED_ERROR
  simp only [pattern_by_pattern]
  rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum]
  unfold GET_SUMMED_RESIDUAL at residual_is_at_the_noise_level
  rw [residual_is_at_the_noise_level, Finset.sum_const, nsmul_eq_mul, Finset.card_univ]
  ring

/-- **No earlier step is better than half of the step the rule picks.** At an
earlier step more of every pattern is left to learn. -/
theorem no_earlier_step_beats_the_noise_level_stop_by_more_than_two
    (signal left earlier_left : Patterns → ℝ)
    {noise_variance : ℝ}
    (noise_variance_is_not_negative : 0 ≤ noise_variance)
    (left_is_a_share : ∀ pattern, 0 ≤ left pattern ∧ left pattern ≤ 1)
    (earlier_has_more_left : ∀ pattern, left pattern ≤ earlier_left pattern)
    (residual_is_at_the_noise_level :
      GET_SUMMED_RESIDUAL signal left noise_variance
        = Fintype.card Patterns * noise_variance) :
    GET_SUMMED_ERROR signal left noise_variance
      ≤ 2 * GET_SUMMED_ERROR signal earlier_left noise_variance := by
  set bias := ∑ pattern, left pattern ^ 2 * signal pattern ^ 2 with bias_name
  set variance := ∑ pattern, (1 - left pattern) ^ 2 * noise_variance with variance_name
  set learned := ∑ pattern, noise_variance * (1 - left pattern) with learned_name
  have error_is_bias_plus_variance :
      GET_SUMMED_ERROR signal left noise_variance = bias + variance := by
    rw [bias_name, variance_name, ← Finset.sum_add_distrib]
    unfold GET_SUMMED_ERROR GET_PATTERN_ERROR
    refine Finset.sum_congr rfl fun pattern _ => ?_
    ring
  have error_is_twice_learned :
      GET_SUMMED_ERROR signal left noise_variance = 2 * learned := by
    rw [error_where_the_summed_residual_is_at_the_noise_level_is_twice_noise_times_learned
      signal left noise_variance residual_is_at_the_noise_level, learned_name, ← Finset.mul_sum]
    ring
  have variance_is_at_most_learned : variance ≤ learned := by
    refine Finset.sum_le_sum fun pattern _ => ?_
    have ⟨not_negative, at_most_one⟩ := left_is_a_share pattern
    have square_is_smaller : (1 - left pattern) ^ 2 ≤ 1 - left pattern := by
      nlinarith
    rw [mul_comm noise_variance]
    exact mul_le_mul_of_nonneg_right square_is_smaller noise_variance_is_not_negative
  have earlier_error_is_at_least_bias :
      bias ≤ GET_SUMMED_ERROR signal earlier_left noise_variance := by
    refine Finset.sum_le_sum fun pattern _ => ?_
    unfold GET_PATTERN_ERROR
    have ⟨not_negative, _⟩ := left_is_a_share pattern
    have more_left : left pattern ^ 2 ≤ earlier_left pattern ^ 2 :=
      pow_le_pow_left₀ not_negative (earlier_has_more_left pattern) 2
    have noise_is_not_negative :
        0 ≤ (1 - (1 - earlier_left pattern)) ^ 2 * noise_variance :=
      mul_nonneg (sq_nonneg _) noise_variance_is_not_negative
    have noise_of_earlier :
        0 ≤ (1 - earlier_left pattern) ^ 2 * noise_variance :=
      mul_nonneg (sq_nonneg _) noise_variance_is_not_negative
    have rearranged : (1 - (1 - earlier_left pattern)) = earlier_left pattern := by ring
    rw [rearranged]
    nlinarith [mul_le_mul_of_nonneg_right more_left (sq_nonneg (signal pattern))]
  linarith

end OneThreshold

/-- **A later step can be better by any factor.** Take `size²` noise patterns that
have learned the share `1 / size` after one step, and one pattern with signal
`2 size` that has `2 size / (4 size² + 1)` of the square of its share left. The
summed residual is then exactly at the noise level `σ² = 1`, so the rule stops at
step 1; at step 2 the error is at most 6, and at step 1 it is at least `size`. -/
theorem with_one_threshold_a_later_step_can_be_better_by_any_factor
    (size : ℕ) (size_is_at_least_two : 2 ≤ size)
    (signal_left : ℝ)
    (signal_left_is_not_negative : 0 ≤ signal_left)
    (signal_left_squared :
      signal_left ^ 2 = 2 * size / (4 * (size : ℝ) ^ 2 + 1)) :
    let weak_left    : ℝ := 1 - 1 / size
    let signal       : Option (Fin (size ^ 2)) → ℝ := fun pattern =>
      pattern.elim (2 * size) fun _ => 0
    let left_at_one  : Option (Fin (size ^ 2)) → ℝ := fun pattern =>
      pattern.elim signal_left fun _ => weak_left
    let left_at_two  : Option (Fin (size ^ 2)) → ℝ := fun pattern =>
      left_at_one pattern ^ 2
    GET_SUMMED_RESIDUAL signal left_at_one 1 = Fintype.card (Option (Fin (size ^ 2)))
      ∧ (Fintype.card (Option (Fin (size ^ 2))) : ℝ)
          < GET_SUMMED_RESIDUAL signal (fun _ => 1) 1
      ∧ GET_SUMMED_ERROR signal left_at_two 1 ≤ 6
      ∧ (size : ℝ) ≤ GET_SUMMED_ERROR signal left_at_one 1 := by
  intro weak_left signal left_at_one left_at_two
  have two_le : (2 : ℝ) ≤ size := by exact_mod_cast size_is_at_least_two
  have size_ne : (size : ℝ) ≠ 0 := by positivity
  have bottom_is_positive : (0 : ℝ) < 4 * (size : ℝ) ^ 2 + 1 := by positivity
  have count : (Fintype.card (Option (Fin (size ^ 2))) : ℝ) = (size : ℝ) ^ 2 + 1 := by
    simp
  have weak_square_count : (size : ℝ) ^ 2 * weak_left ^ 2 = ((size : ℝ) - 1) ^ 2 := by
    show (size : ℝ) ^ 2 * (1 - 1 / (size : ℝ)) ^ 2 = ((size : ℝ) - 1) ^ 2
    field_simp
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold GET_SUMMED_RESIDUAL
    rw [Fintype.sum_option, count]
    simp only [signal, left_at_one, Option.elim_none, Option.elim_some, Finset.sum_const,
      Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_pow]
    have signal_part : signal_left ^ 2 * ((2 * (size : ℝ)) ^ 2 + 1) = 2 * size := by
      rw [signal_left_squared]
      field_simp
      ring
    have weak_part : (size : ℝ) ^ 2 * (weak_left ^ 2 * (0 ^ 2 + 1)) = ((size : ℝ) - 1) ^ 2 := by
      rw [← weak_square_count]; ring
    rw [signal_part, weak_part]
    ring
  · unfold GET_SUMMED_RESIDUAL
    rw [Fintype.sum_option, count]
    simp only [signal, Option.elim_none, Option.elim_some, Finset.sum_const,
      Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_pow]
    nlinarith
  · unfold GET_SUMMED_ERROR GET_PATTERN_ERROR
    rw [Fintype.sum_option]
    simp only [signal, left_at_two, left_at_one, Option.elim_none, Option.elim_some,
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_pow,
      sub_sub_cancel]
    have bias_of_signal : (signal_left ^ 2) ^ 2 * (2 * (size : ℝ)) ^ 2 ≤ 1 := by
      rw [signal_left_squared]
      rw [div_pow, div_mul_eq_mul_div, div_le_one (by positivity)]
      nlinarith [sq_nonneg ((size : ℝ) ^ 2)]
    have signal_left_at_most_one : signal_left ^ 2 ≤ 1 := by
      rw [signal_left_squared, div_le_one bottom_is_positive]
      nlinarith
    have noise_of_signal : (1 - signal_left ^ 2) ^ 2 * 1 ≤ 1 := by
      have := sq_nonneg signal_left
      nlinarith
    have weak_bias : (weak_left ^ 2) ^ 2 * (0 : ℝ) ^ 2 = 0 := by ring
    have weak_noise : (size : ℝ) ^ 2 * ((1 - weak_left ^ 2) ^ 2 * 1) ≤ 4 := by
      have learned_twice : (size : ℝ) * (1 - weak_left ^ 2) = 2 - 1 / size := by
        show (size : ℝ) * (1 - (1 - 1 / (size : ℝ)) ^ 2) = 2 - 1 / size
        field_simp
        ring
      have small : 0 ≤ 1 / (size : ℝ) := by positivity
      have at_most_one : 1 / (size : ℝ) ≤ 1 := by
        rw [div_le_one (by positivity)]; linarith
      have squared : (size : ℝ) ^ 2 * ((1 - weak_left ^ 2) ^ 2 * 1)
          = (2 - 1 / (size : ℝ)) ^ 2 := by
        rw [← learned_twice]; ring
      rw [squared]
      nlinarith
    rw [weak_bias, zero_add]
    linarith
  · unfold GET_SUMMED_ERROR GET_PATTERN_ERROR
    rw [Fintype.sum_option]
    simp only [signal, left_at_one, Option.elim_none, Option.elim_some, sub_sub_cancel]
    have signal_bias_is_large : (size : ℝ) ≤ signal_left ^ 2 * (2 * (size : ℝ)) ^ 2 := by
      rw [signal_left_squared, div_mul_eq_mul_div, le_div_iff₀ bottom_is_positive]
      nlinarith [mul_nonneg (by positivity : (0 : ℝ) ≤ size) (sq_nonneg ((size : ℝ) - 1))]
    have rest_is_not_negative :
        0 ≤ ∑ pattern : Fin (size ^ 2), (weak_left ^ 2 * (0 : ℝ) ^ 2 + (1 - weak_left) ^ 2 * 1) :=
      Finset.sum_nonneg fun _ _ => by positivity
    have noise_is_not_negative : 0 ≤ (1 - signal_left) ^ 2 * (1 : ℝ) := by positivity
    linarith

/-! ### The size of the held-out estimate's error -/

/-- **Hoeffding and a union bound for the held-out estimate.** At each candidate
step the estimate is the average of `point_count` losses, one per held-out point,
drawn apart from each other, each between `0` and `loss_bound` and with mean the
true error of that step. The chance that some candidate step is off by `gap` or
more is at most `2 × candidates × exp(-2 point_count gap² / loss_bound²)`. -/
theorem chance_that_some_held_out_estimate_is_off_is_at_most_hoeffding_times_candidates
    {Outcomes Steps : Type*} [MeasurableSpace Outcomes]
    (chance : Measure Outcomes) [IsProbabilityMeasure chance]
    (candidate_steps : Finset Steps)
    (loss : Steps → ℕ → Outcomes → ℝ)
    (true_error : Steps → ℝ)
    (point_count : ℕ) (point_count_is_positive : 0 < point_count)
    {loss_bound gap : ℝ} (loss_bound_is_positive : 0 < loss_bound)
    (gap_is_not_negative : 0 ≤ gap)
    (losses_are_measurable : ∀ step k, AEMeasurable (loss step k) chance)
    (losses_are_bounded : ∀ step k, ∀ᵐ outcome ∂chance,
      loss step k outcome ∈ Set.Icc 0 loss_bound)
    (losses_have_the_true_error_as_mean : ∀ step k,
      ∫ outcome, loss step k outcome ∂chance = true_error step)
    (points_are_apart : ∀ step, iIndepFun (loss step) chance) :
    let estimate := fun step outcome =>
      (∑ k ∈ Finset.range point_count, loss step k outcome) / point_count
    let some_step_is_off :=
      {outcome | ∃ step ∈ candidate_steps, gap ≤ |estimate step outcome - true_error step|}
    chance.real some_step_is_off
      ≤ candidate_steps.card
          * (2 * Real.exp (-(2 * point_count * gap ^ 2 / loss_bound ^ 2))) := by
  intro estimate some_step_is_off
  set width : ℝ≥0 := (‖loss_bound - 0‖₊ / 2) ^ 2 with width_name
  have width_value : (width : ℝ) = loss_bound ^ 2 / 4 := by
    rw [width_name]
    push_cast
    rw [sub_zero, Real.norm_of_nonneg loss_bound_is_positive.le]
    ring
  have total_gap_is_not_negative : 0 ≤ (point_count : ℝ) * gap :=
    mul_nonneg (Nat.cast_nonneg _) gap_is_not_negative
  have exponent :
      -((point_count : ℝ) * gap) ^ 2 / (2 * point_count * (width : ℝ))
        = -(2 * point_count * gap ^ 2 / loss_bound ^ 2) := by
    have : (point_count : ℝ) ≠ 0 := by positivity
    rw [width_value]
    field_simp
    ring
  -- One step and one side at a time.
  have one_side : ∀ step, ∀ sign : ℝ, (sign = 1 ∨ sign = -1) →
      chance.real {outcome | (point_count : ℝ) * gap
          ≤ ∑ k ∈ Finset.range point_count, sign * (loss step k outcome - true_error step)}
        ≤ Real.exp (-(2 * point_count * gap ^ 2 / loss_bound ^ 2)) := by
    intro step sign sign_is_a_sign
    have centred : ∀ k, HasSubgaussianMGF
        (fun outcome => loss step k outcome - true_error step) width chance := by
      intro k
      have := hasSubgaussianMGF_of_mem_Icc (μ := chance) (losses_are_measurable step k)
        (losses_are_bounded step k)
      rwa [losses_have_the_true_error_as_mean step k] at this
    have signed : ∀ k, HasSubgaussianMGF
        (fun outcome => sign * (loss step k outcome - true_error step)) width chance := by
      intro k
      rcases sign_is_a_sign with plus | minus
      · subst plus; simpa only [one_mul] using centred k
      · subst minus
        refine (centred k).neg.congr (ae_of_all _ fun outcome => ?_)
        simp
    have apart : iIndepFun
        (fun k outcome => sign * (loss step k outcome - true_error step)) chance :=
      (points_are_apart step).comp (fun _ value => sign * (value - true_error step))
        (fun _ => by fun_prop)
    have hoeffding := HasSubgaussianMGF.measure_sum_range_ge_le_of_iIndepFun (n := point_count)
      apart (fun k _ => signed k) total_gap_is_not_negative
    rw [exponent] at hoeffding
    exact hoeffding
  have one_step : ∀ step,
      chance.real {outcome | gap ≤ |estimate step outcome - true_error step|}
        ≤ 2 * Real.exp (-(2 * point_count * gap ^ 2 / loss_bound ^ 2)) := by
    intro step
    have covered : {outcome | gap ≤ |estimate step outcome - true_error step|}
        ⊆ {outcome | (point_count : ℝ) * gap
              ≤ ∑ k ∈ Finset.range point_count, 1 * (loss step k outcome - true_error step)}
          ∪ {outcome | (point_count : ℝ) * gap
              ≤ ∑ k ∈ Finset.range point_count,
                  (-1) * (loss step k outcome - true_error step)} := by
      intro outcome is_off
      have positive_count : (0 : ℝ) < point_count := by exact_mod_cast point_count_is_positive
      have summed : ∑ k ∈ Finset.range point_count, (loss step k outcome - true_error step)
          = point_count * (estimate step outcome - true_error step) := by
        rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
        simp only [estimate]
        field_simp
      rcases le_abs.mp (show gap ≤ |estimate step outcome - true_error step| from is_off)
        with above | below
      · refine Or.inl ?_
        simp only [Set.mem_setOf_eq, one_mul, summed]
        exact mul_le_mul_of_nonneg_left above positive_count.le
      · refine Or.inr ?_
        simp only [Set.mem_setOf_eq, neg_one_mul, Finset.sum_neg_distrib, summed, ← mul_neg]
        exact mul_le_mul_of_nonneg_left below positive_count.le
    calc chance.real {outcome | gap ≤ |estimate step outcome - true_error step|}
        ≤ _ := measureReal_mono covered
      _ ≤ _ := measureReal_union_le _ _
      _ ≤ _ := by
          rw [two_mul]
          exact add_le_add (one_side step 1 (Or.inl rfl)) (one_side step (-1) (Or.inr rfl))
  have is_a_union : some_step_is_off
      = ⋃ step ∈ candidate_steps,
          {outcome | gap ≤ |estimate step outcome - true_error step|} := by
    ext outcome
    simp [some_step_is_off]
  rw [is_a_union]
  refine (measureReal_biUnion_finset_le _ _).trans ?_
  rw [← nsmul_eq_mul, ← Finset.sum_const]
  exact Finset.sum_le_sum fun step _ => one_step step

/-! ### The error at new inputs -/

/-- **At new inputs the noise splits along the patterns and the unlearned signal
does not.** `image pattern` is what the pattern adds at the new inputs, `learned`
the share of it learned, `signal` and `noise` its size in the clean labels and in
the noise, and `rest` what the truth holds at the new inputs beyond the patterns,
with its sign reversed. -/
theorem error_at_new_inputs_is_the_square_of_the_summed_miss_plus_the_noise_pattern_by_pattern
    {Outcomes Patterns NewOutputs : Type*} [MeasurableSpace Outcomes] [Fintype Patterns]
    [DecidableEq Patterns] [NormedAddCommGroup NewOutputs] [InnerProductSpace ℝ NewOutputs]
    [CompleteSpace NewOutputs]
    (chance : Measure Outcomes) [IsProbabilityMeasure chance]
    (image : Patterns → NewOutputs)
    (signal learned : Patterns → ℝ)
    (rest : NewOutputs)
    (noise : Patterns → Outcomes → ℝ)
    {noise_variance : ℝ}
    (noise_has_mean : ∀ j, Integrable (noise j) chance)
    (noise_mean_zero : ∀ j, ∫ outcome, noise j outcome ∂chance = 0)
    (products_have_mean : ∀ j k, Integrable (fun outcome => noise j outcome * noise k outcome) chance)
    (noise_is_uncorrelated : ∀ j k, ∫ outcome, noise j outcome * noise k outcome ∂chance
      = if j = k then noise_variance else 0) :
    let fit          := fun outcome =>
      ∑ j, (learned j * (signal j + noise j outcome)) • image j
    let truth        := (∑ j, signal j • image j) - rest
    let summed_miss  := rest - ∑ j, ((1 - learned j) * signal j) • image j
    let noise_part   := noise_variance * ∑ j, learned j ^ 2 * ‖image j‖ ^ 2
    ∫ outcome, ‖fit outcome - truth‖ ^ 2 ∂chance = ‖summed_miss‖ ^ 2 + noise_part := by
  intro fit truth summed_miss noise_part
  have error_splits : ∀ outcome, fit outcome - truth
      = summed_miss + ∑ j, noise j outcome • (learned j • image j) := by
    intro outcome
    simp only [fit, truth, summed_miss]
    have each : ∀ j, (learned j * (signal j + noise j outcome)) • image j
        = (signal j • image j - ((1 - learned j) * signal j) • image j)
          + noise j outcome • (learned j • image j) := by
      intro j
      rw [smul_smul, ← sub_smul, ← add_smul]
      congr 1
      ring
    simp only [each, Finset.sum_add_distrib, Finset.sum_sub_distrib]
    abel
  have square_splits : ∀ outcome, ‖fit outcome - truth‖ ^ 2
      = ‖summed_miss‖ ^ 2
        + 2 * ∑ j, noise j outcome * inner ℝ summed_miss (learned j • image j)
        + ∑ j, ∑ k, (noise j outcome * noise k outcome)
            * inner ℝ (learned j • image j) (learned k • image k) := by
    intro outcome
    have linear : inner ℝ summed_miss (∑ j, noise j outcome • (learned j • image j))
        = ∑ j, noise j outcome * inner ℝ summed_miss (learned j • image j) := by
      rw [inner_sum]
      exact Finset.sum_congr rfl fun j _ => real_inner_smul_right _ _ _
    have square : ‖∑ j, noise j outcome • (learned j • image j)‖ ^ 2
        = ∑ j, ∑ k, (noise j outcome * noise k outcome)
            * inner ℝ (learned j • image j) (learned k • image k) := by
      rw [← real_inner_self_eq_norm_sq, sum_inner]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [inner_sum]
      refine Finset.sum_congr rfl fun k _ => ?_
      rw [real_inner_smul_left (learned j • image j), real_inner_smul_right _ (learned k • image k),
        mul_assoc]
    rw [error_splits, norm_add_sq_real, linear, square]
  have linear_part : Integrable (fun outcome =>
      2 * ∑ j, noise j outcome * inner ℝ summed_miss (learned j • image j)) chance :=
    (integrable_finsetSum _ fun j _ => (noise_has_mean j).mul_const _).const_mul 2
  have square_part : Integrable (fun outcome =>
      ∑ j, ∑ k, (noise j outcome * noise k outcome)
        * inner ℝ (learned j • image j) (learned k • image k)) chance :=
    integrable_finsetSum _ fun j _ =>
      integrable_finsetSum _ fun k _ => (products_have_mean j k).mul_const _
  have linear_mean : ∫ outcome,
      2 * ∑ j, noise j outcome * inner ℝ summed_miss (learned j • image j) ∂chance = 0 := by
    rw [integral_const_mul, integral_finsetSum _ fun j _ => (noise_has_mean j).mul_const _]
    simp [integral_mul_const, noise_mean_zero]
  have square_mean : ∫ outcome, ∑ j, ∑ k, (noise j outcome * noise k outcome)
        * inner ℝ (learned j • image j) (learned k • image k) ∂chance = noise_part := by
    rw [integral_finsetSum _ fun j _ =>
      integrable_finsetSum _ fun k _ => (products_have_mean j k).mul_const _]
    have each_row : ∀ j, ∫ outcome, ∑ k, (noise j outcome * noise k outcome)
          * inner ℝ (learned j • image j) (learned k • image k) ∂chance
        = noise_variance * (learned j ^ 2 * ‖image j‖ ^ 2) := by
      intro j
      rw [integral_finsetSum _ fun k _ => (products_have_mean j k).mul_const _]
      simp only [integral_mul_const, noise_is_uncorrelated, ite_mul, zero_mul,
        Finset.sum_ite_eq, Finset.mem_univ, if_true]
      rw [real_inner_self_eq_norm_sq, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
    simp only [each_row, noise_part, Finset.mul_sum]
  have constant_and_linear : Integrable (fun outcome => ‖summed_miss‖ ^ 2
      + 2 * ∑ j, noise j outcome * inner ℝ summed_miss (learned j • image j)) chance :=
    (integrable_const _).add linear_part
  simp only [square_splits]
  rw [integral_add constant_and_linear square_part,
    integral_add (integrable_const _) linear_part, linear_mean, square_mean]
  simp

/-! ### Two dips -/

/-- **The summed error can fall, rise, fall and rise again.** Ten patterns with
signal 1 that each step halves what is left of, and one pattern with signal 2 that
each step takes a twentieth of what is left of; noise variance 1 on all. -/
theorem summed_error_of_two_kinds_of_pattern_dips_twice :
    let error_after := fun steps : ℕ =>
      10 * GET_PATTERN_ERROR 1 1 (1 - (1 / 2) ^ steps)
        + GET_PATTERN_ERROR 2 1 (1 - (19 / 20) ^ steps)
    error_after 1 < error_after 0 ∧ error_after 1 < error_after 8
      ∧ error_after 32 < error_after 8 ∧ error_after 32 < error_after 100 := by
  intro error_after
  simp only [error_after, GET_PATTERN_ERROR]
  norm_num

end SquigglyLine
