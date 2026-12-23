/-
Averaging under log loss, a strictly better ensemble, the two noise limits of
the ideal denoiser, and where its sampler ends. For the page "Averages:
ensembles, weight averaging and the ideal denoiser".

In plain English.

* **Jensen.** The log loss is convex, so the loss of an averaged score is at
  most the average of the losses. `-log` is convex too, so the same holds for
  averaged probabilities.
* **Strictly better.** The ensemble error is the average error minus the
  spread. If every share is positive and two members differ, the spread is
  positive, so the ensemble is strictly better than the average member.
* **Much noise.** All the exponents go to zero, so every share goes to
  `1 / count` and the output goes to the plain average.
* **Little noise.** Divide above and below by the weight of the nearest
  examples. Their weights stay one, the others go to zero, so the output goes
  to the plain average of the nearest examples.
* **The sampler.** One step is `x' = D + (s'/s) (x - D)`: the new point is a
  blend of the old one and the denoiser's output `D`. The kept parts multiply
  to `s_last / s_first`, which goes to zero. So if the outputs settle, the
  point settles at the same place. Hence a limit with one nearest example is
  that example. A start half way between two examples never leaves it, so "a
  sampler ends at a training example" is false for every start. With two
  examples `-a` and `a` on a line it is true for every other start.

Theorems:
* `log_loss_of_the_average_score_is_at_most_the_average_loss`
* `log_loss_of_the_average_probability_is_at_most_the_average_loss`
* `ensemble_of_differing_members_is_strictly_better_than_the_average_member`
* `ideal_denoiser_at_high_noise_tends_to_the_plain_average`
* `ideal_denoiser_at_low_noise_tends_to_the_average_of_the_nearest`
* `sampler_limit_with_one_nearest_example_is_that_example`
* `sampler_started_half_way_between_two_examples_stays_there`
* `sampler_with_two_examples_on_a_line_ends_at_the_one_on_its_side`
-/
import «connection-to-transformers».«test-time-compute».Averaging
import «connection-to-heat-and-smoothing».«a-denoiser-that-runs-heat-backwards».HeatBackwards

namespace SquigglyLine

open Real Filter Topology

/-! ### Jensen's step for log loss -/

section Jensen

variable {Members : Type*} [Fintype Members]

/-- **The log loss of the average score is at most the average loss.** -/
theorem log_loss_of_the_average_score_is_at_most_the_average_loss
    (shares scores : Members → ℝ)
    (shares_nonneg : ∀ i, 0 ≤ shares i)
    (shares_sum_to_one : ∑ i, shares i = 1)
    (label : ℝ) :
    let average_score := ∑ i, shares i * scores i
    let loss_of_average := GET_LOG_LOSS label average_score
    let average_of_losses := ∑ i, shares i * GET_LOG_LOSS label (scores i)
    loss_of_average ≤ average_of_losses := by
  unfold_named_pieces
  have jensen := (log_loss_is_convex label).map_sum_le
    (t := Finset.univ) (w := shares) (p := scores)
    (fun i _ => shares_nonneg i) shares_sum_to_one (fun i _ => Set.mem_univ _)
  simpa only [smul_eq_mul] using jensen

/-- **Averaging probabilities cannot lose either.** `-log` of the average
probability is at most the average of the `-log`s. -/
theorem log_loss_of_the_average_probability_is_at_most_the_average_loss
    (shares probabilities : Members → ℝ)
    (shares_nonneg : ∀ i, 0 ≤ shares i)
    (shares_sum_to_one : ∑ i, shares i = 1)
    (probabilities_pos : ∀ i, 0 < probabilities i) :
    let average_probability := ∑ i, shares i * probabilities i
    let loss_of_average := -log average_probability
    let average_of_losses := ∑ i, shares i * -log (probabilities i)
    loss_of_average ≤ average_of_losses := by
  unfold_named_pieces
  have jensen := strictConcaveOn_log_Ioi.concaveOn.le_map_sum
    (t := Finset.univ) (w := shares) (p := probabilities)
    (fun i _ => shares_nonneg i) shares_sum_to_one
    (fun i _ => probabilities_pos i)
  simp only [smul_eq_mul] at jensen
  simp only [mul_neg, Finset.sum_neg_distrib]
  exact neg_le_neg jensen

/-- **Members that differ make a strictly better ensemble.** -/
theorem ensemble_of_differing_members_is_strictly_better_than_the_average_member
    (shares predictions : Members → ℝ)
    (shares_pos : ∀ i, 0 < shares i)
    (shares_sum_to_one : ∑ i, shares i = 1)
    (two_members_differ : ∃ i j, predictions i ≠ predictions j)
    (label : ℝ) :
    let blend_error := (BLEND Finset.univ shares predictions - label) ^ 2
    let average_error := ∑ i, shares i * (predictions i - label) ^ 2
    blend_error < average_error := by
  unfold_named_pieces
  have split : (BLEND Finset.univ shares predictions - label) ^ 2
      = ∑ i, shares i * (predictions i - label) ^ 2
        - ∑ i, shares i *
          (predictions i - BLEND Finset.univ shares predictions) ^ 2 :=
    error_of_the_average_equals_average_error_minus_spread
      Finset.univ shares predictions shares_sum_to_one label
  -- One of the two differing members is away from the blend.
  have one_is_away : ∃ i, predictions i ≠ BLEND Finset.univ shares predictions := by
    obtain ⟨i, j, differ⟩ := two_members_differ
    by_contra none_away
    push Not at none_away
    exact differ ((none_away i).trans (none_away j).symm)
  have spread_pos : 0 < ∑ i, shares i *
      (predictions i - BLEND Finset.univ shares predictions) ^ 2 := by
    obtain ⟨i, away⟩ := one_is_away
    refine Finset.sum_pos'
      (fun j _ => mul_nonneg (shares_pos j).le (sq_nonneg _))
      ⟨i, Finset.mem_univ _, mul_pos (shares_pos i) ?_⟩
    exact pow_two_pos_of_ne_zero (sub_ne_zero.mpr away)
  rw [split]
  linarith

end Jensen

/-! ### The two noise limits -/

section Limits

variable {Examples Space : Type*} [Fintype Examples] [Nonempty Examples]
  [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]

/-- The ideal denoiser written as a sum. The same `offset` may be taken from
every squared distance without changing the output. -/
theorem ideal_denoiser_as_a_sum_with_an_offset
    (noise_level offset : ℝ)
    (examples : Examples → Space)
    (noisy_input : Space) :
    let weight := fun i =>
      exp (-(‖noisy_input - examples i‖ ^ 2 - offset)
        * (2 * noise_level ^ 2)⁻¹)
    let sum_form := ∑ i, (weight i / ∑ j, weight j) • examples i
    DENOISE_IDEALLY noise_level examples noisy_input = sum_form := by
  unfold_named_pieces
  change ∑ i, APPLY_SOFTMAX
      (fun j => -‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2)) i
      • examples i = _
  refine Finset.sum_congr rfl fun i _ => ?_
  congr 1
  have shifted : ∀ j,
      exp (-(‖noisy_input - examples j‖ ^ 2 - offset) * (2 * noise_level ^ 2)⁻¹)
        = exp (-‖noisy_input - examples j‖ ^ 2 / (2 * noise_level ^ 2))
          * exp (offset * (2 * noise_level ^ 2)⁻¹) := by
    intro j
    rw [← exp_add]
    congr 1
    ring
  simp only [APPLY_SOFTMAX, shifted, ← Finset.sum_mul]
  rw [mul_div_mul_right _ _ (exp_pos _).ne']

/-- **With much noise the ideal denoiser returns the plain average** of the
training examples, in the limit. -/
theorem ideal_denoiser_at_high_noise_tends_to_the_plain_average
    (examples : Examples → Space)
    (noisy_input : Space) :
    let plain_average := ∑ i, (Fintype.card Examples : ℝ)⁻¹ • examples i
    Tendsto (fun noise_level => DENOISE_IDEALLY noise_level examples noisy_input)
      atTop (𝓝 plain_average) := by
  unfold_named_pieces
  have written : (fun noise_level => DENOISE_IDEALLY noise_level examples noisy_input)
      = fun noise_level => ∑ i,
        (exp (-(‖noisy_input - examples i‖ ^ 2 - 0) * (2 * noise_level ^ 2)⁻¹)
          / ∑ j, exp (-(‖noisy_input - examples j‖ ^ 2 - 0)
            * (2 * noise_level ^ 2)⁻¹)) • examples i := by
    funext noise_level
    exact ideal_denoiser_as_a_sum_with_an_offset noise_level 0 examples noisy_input
  rw [written]
  have scale_vanishes :
      Tendsto (fun noise_level : ℝ => (2 * noise_level ^ 2)⁻¹) atTop (𝓝 0) :=
    tendsto_inv_atTop_zero.comp
      ((tendsto_pow_atTop two_ne_zero).const_mul_atTop two_pos)
  have weight_to_one : ∀ i, Tendsto (fun noise_level : ℝ =>
      exp (-(‖noisy_input - examples i‖ ^ 2 - 0) * (2 * noise_level ^ 2)⁻¹))
      atTop (𝓝 1) := by
    intro i
    have := (scale_vanishes.const_mul (-(‖noisy_input - examples i‖ ^ 2 - 0))).rexp
    rwa [mul_zero, exp_zero] at this
  refine tendsto_finsetSum _ fun i _ => Tendsto.smul_const ?_ _
  have total := tendsto_finsetSum Finset.univ fun j (_ : j ∈ Finset.univ) =>
    weight_to_one j
  simp only [Finset.sum_const, Finset.card_univ, nsmul_eq_mul, mul_one] at total
  have count_ne_zero : (Fintype.card Examples : ℝ) ≠ 0 :=
    Nat.cast_ne_zero.mpr Fintype.card_ne_zero
  have ratio := (weight_to_one i).div total count_ne_zero
  rw [one_div] at ratio
  exact ratio

/-- **With little noise the ideal denoiser returns the average of the nearest
examples**, in the limit. With one nearest example that is a copy of it. -/
theorem ideal_denoiser_at_low_noise_tends_to_the_average_of_the_nearest
    (examples : Examples → Space)
    (noisy_input : Space)
    (nearest_ones : Finset Examples)
    (least_square : ℝ)
    (nearest_ones_nonempty : nearest_ones.Nonempty)
    (nearest_are_at_the_least :
      ∀ i ∈ nearest_ones, ‖noisy_input - examples i‖ ^ 2 = least_square)
    (others_are_further :
      ∀ i ∉ nearest_ones, least_square < ‖noisy_input - examples i‖ ^ 2) :
    let nearest_average := ∑ i ∈ nearest_ones, (nearest_ones.card : ℝ)⁻¹ • examples i
    Tendsto (fun noise_level => DENOISE_IDEALLY noise_level examples noisy_input)
      (𝓝[>] 0) (𝓝 nearest_average) := by
  classical
  unfold_named_pieces
  have written : (fun noise_level => DENOISE_IDEALLY noise_level examples noisy_input)
      = fun noise_level => ∑ i,
        (exp (-(‖noisy_input - examples i‖ ^ 2 - least_square)
              * (2 * noise_level ^ 2)⁻¹)
          / ∑ j, exp (-(‖noisy_input - examples j‖ ^ 2 - least_square)
            * (2 * noise_level ^ 2)⁻¹)) • examples i := by
    funext noise_level
    exact ideal_denoiser_as_a_sum_with_an_offset noise_level least_square examples
      noisy_input
  rw [written]
  have scale_grows :
      Tendsto (fun noise_level : ℝ => (2 * noise_level ^ 2)⁻¹) (𝓝[>] 0) atTop := by
    refine tendsto_inv_nhdsGT_zero.comp ?_
    refine tendsto_nhdsWithin_iff.mpr ⟨?_, ?_⟩
    · have : Tendsto (fun noise_level : ℝ => 2 * noise_level ^ 2) (𝓝 0)
          (𝓝 (2 * 0 ^ 2)) := (continuous_const.mul (continuous_pow 2)).tendsto 0
      rw [zero_pow two_ne_zero, mul_zero] at this
      exact this.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with noise_level noise_pos
      have : 0 < noise_level := noise_pos
      exact Set.mem_Ioi.mpr (by positivity)
  -- The nearest keep weight one, every other weight dies.
  have weight_limit : ∀ i, Tendsto (fun noise_level : ℝ =>
      exp (-(‖noisy_input - examples i‖ ^ 2 - least_square)
        * (2 * noise_level ^ 2)⁻¹))
      (𝓝[>] 0) (𝓝 (if i ∈ nearest_ones then 1 else 0)) := by
    intro i
    by_cases member : i ∈ nearest_ones
    · simp only [if_pos member, nearest_are_at_the_least i member, sub_self,
        neg_zero, zero_mul, exp_zero]
      exact tendsto_const_nhds
    · rw [if_neg member]
      exact tendsto_exp_atBot.comp
        (scale_grows.const_mul_atTop_of_neg
          (neg_neg_of_pos (sub_pos.mpr (others_are_further i member))))
  have total := tendsto_finsetSum Finset.univ fun j (_ : j ∈ Finset.univ) =>
    weight_limit j
  simp only [Finset.sum_ite_mem, Finset.univ_inter, Finset.sum_const,
    nsmul_eq_mul, mul_one] at total
  have count_ne_zero : (nearest_ones.card : ℝ) ≠ 0 :=
    Nat.cast_ne_zero.mpr nearest_ones_nonempty.card_pos.ne'
  have each := fun i => ((weight_limit i).div total count_ne_zero).smul_const (examples i)
  have summed := tendsto_finsetSum Finset.univ fun i (_ : i ∈ Finset.univ) => each i
  have limit_is :
      ∑ i, ((if i ∈ nearest_ones then (1 : ℝ) else 0) / nearest_ones.card) • examples i
        = ∑ i ∈ nearest_ones, (nearest_ones.card : ℝ)⁻¹ • examples i := by
    simp only [ite_div, one_div, zero_div, ite_smul, zero_smul,
      Finset.sum_ite_mem, Finset.univ_inter]
  rw [limit_is] at summed
  exact summed

end Limits

/-! ### The sampler -/

/-- A run of the deterministic sampler: at each step the point moves from
`x` towards the denoiser's output, keeping the share
`next noise level / noise level` of its offset. -/
def IS_A_SAMPLER_RUN
    {Space : Type*} [AddCommGroup Space] [Module ℝ Space]
    (denoise : ℝ → Space → Space)
    (noise_levels : ℕ → ℝ)
    (points : ℕ → Space) : Prop :=
  ∀ k, points (k + 1)
    = denoise (noise_levels k) (points k)
      + (noise_levels (k + 1) / noise_levels k)
        • (points k - denoise (noise_levels k) (points k))

/-- If each new offset is a blend of the old one and a pull, the kept shares
are `level (k+1) / level k`, the levels vanish and the pulls vanish, then the
offset vanishes. -/
theorem running_blend_with_vanishing_pulls_vanishes
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    (offsets pulls : ℕ → Space)
    (levels : ℕ → ℝ)
    (levels_pos : ∀ k, 0 < levels k)
    (levels_fall : ∀ k, levels (k + 1) ≤ levels k)
    (levels_vanish : Tendsto levels atTop (𝓝 0))
    (pulls_vanish : Tendsto pulls atTop (𝓝 0))
    (step : ∀ k, offsets (k + 1)
      = (levels (k + 1) / levels k) • offsets k
        + (1 - levels (k + 1) / levels k) • pulls k) :
    Tendsto offsets atTop (𝓝 0) := by
  rw [Metric.tendsto_atTop]
  intro tolerance tolerance_pos
  obtain ⟨start, pulls_small⟩ :=
    Metric.tendsto_atTop.mp pulls_vanish (tolerance / 2) (half_pos tolerance_pos)
  have bound : ∀ k, start ≤ k →
      ‖offsets k‖ ≤ tolerance / 2 + levels k / levels start * ‖offsets start‖ := by
    intro k start_le
    induction k, start_le using Nat.le_induction with
    | base =>
      rw [div_self (levels_pos start).ne', one_mul]
      linarith
    | succ k start_le earlier =>
      set kept := levels (k + 1) / levels k with kept_def
      have kept_nonneg : 0 ≤ kept := (div_pos (levels_pos _) (levels_pos _)).le
      have kept_le_one : kept ≤ 1 := (div_le_one (levels_pos k)).mpr (levels_fall k)
      have pull_small : ‖pulls k‖ ≤ tolerance / 2 := by
        have := pulls_small k start_le
        rw [dist_zero_right] at this
        exact this.le
      have chain : levels (k + 1) / levels start = kept * (levels k / levels start) := by
        have := (levels_pos k).ne'
        have := (levels_pos start).ne'
        rw [kept_def]
        field_simp
      calc ‖offsets (k + 1)‖
          ≤ ‖kept • offsets k‖ + ‖(1 - kept) • pulls k‖ := by
            rw [step k]
            exact norm_add_le _ _
        _ = kept * ‖offsets k‖ + (1 - kept) * ‖pulls k‖ := by
            rw [norm_smul, norm_smul, Real.norm_of_nonneg kept_nonneg,
              Real.norm_of_nonneg (sub_nonneg.mpr kept_le_one)]
        _ ≤ kept * (tolerance / 2 + levels k / levels start * ‖offsets start‖)
            + (1 - kept) * (tolerance / 2) :=
            add_le_add (mul_le_mul_of_nonneg_left earlier kept_nonneg)
              (mul_le_mul_of_nonneg_left pull_small (sub_nonneg.mpr kept_le_one))
        _ = tolerance / 2 + levels (k + 1) / levels start * ‖offsets start‖ := by
            rw [chain]
            ring
  have tail_vanishes : Tendsto
      (fun k => levels k / levels start * ‖offsets start‖) atTop (𝓝 0) := by
    have := (levels_vanish.div_const (levels start)).mul_const ‖offsets start‖
    rwa [zero_div, zero_mul] at this
  obtain ⟨later, tail_small⟩ :=
    Metric.tendsto_atTop.mp tail_vanishes (tolerance / 2) (half_pos tolerance_pos)
  refine ⟨max start later, fun k k_late => ?_⟩
  have small := tail_small k (le_trans (le_max_right _ _) k_late)
  rw [Real.dist_eq, sub_zero] at small
  rw [dist_zero_right]
  calc ‖offsets k‖
      ≤ tolerance / 2 + levels k / levels start * ‖offsets start‖ :=
        bound k (le_trans (le_max_left _ _) k_late)
    _ < tolerance := by linarith [le_abs_self (levels k / levels start * ‖offsets start‖)]

/-- A sampler run whose denoiser outputs settle at `target` settles there too. -/
theorem sampler_settles_where_the_denoiser_outputs_settle
    {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    (denoise : ℝ → Space → Space)
    (noise_levels : ℕ → ℝ)
    (points : ℕ → Space)
    (target : Space)
    (levels_pos : ∀ k, 0 < noise_levels k)
    (levels_fall : ∀ k, noise_levels (k + 1) ≤ noise_levels k)
    (levels_vanish : Tendsto noise_levels atTop (𝓝 0))
    (run : IS_A_SAMPLER_RUN denoise noise_levels points)
    (outputs_settle :
      Tendsto (fun k => denoise (noise_levels k) (points k)) atTop (𝓝 target)) :
    Tendsto points atTop (𝓝 target) := by
  have offsets_vanish : Tendsto (fun k => points k - target) atTop (𝓝 0) := by
    refine running_blend_with_vanishing_pulls_vanishes _
      (fun k => denoise (noise_levels k) (points k) - target)
      noise_levels levels_pos levels_fall levels_vanish
      (tendsto_sub_nhds_zero_iff.mpr outputs_settle) fun k => ?_
    rw [run k]
    module
  exact tendsto_sub_nhds_zero_iff.mp offsets_vanish

/-- **The sampler cannot end between examples, unless it ends at a tie.** If a
run of the sampler with the ideal denoiser converges, and the limit has one
strictly nearest training example, then the limit is that example. -/
theorem sampler_limit_with_one_nearest_example_is_that_example
    {Examples Space : Type*} [Fintype Examples] [Nonempty Examples]
    [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (examples : Examples → Space)
    (noise_levels : ℕ → ℝ)
    (points : ℕ → Space)
    (limit : Space)
    (nearest : Examples)
    (levels_pos : ∀ k, 0 < noise_levels k)
    (levels_fall : ∀ k, noise_levels (k + 1) ≤ noise_levels k)
    (levels_vanish : Tendsto noise_levels atTop (𝓝 0))
    (run : IS_A_SAMPLER_RUN
      (fun noise_level input => DENOISE_IDEALLY noise_level examples input)
      noise_levels points)
    (points_converge : Tendsto points atTop (𝓝 limit))
    (one_nearest :
      ∀ j, j ≠ nearest → ‖limit - examples nearest‖ < ‖limit - examples j‖) :
    limit = examples nearest := by
  classical
  have outputs_settle : Tendsto
      (fun k => DENOISE_IDEALLY (noise_levels k) examples (points k))
      atTop (𝓝 (examples nearest)) := by
    have offsets_vanish : Tendsto (fun k =>
        DENOISE_IDEALLY (noise_levels k) examples (points k) - examples nearest)
        atTop (𝓝 0) := by
      -- The lead in squared distance stays above one number near the limit.
      have leads : ∃ margin > 0, ∀ᶠ k in atTop, ∀ j, j ≠ nearest →
          ‖points k - examples nearest‖ ^ 2 + margin
            ≤ ‖points k - examples j‖ ^ 2 := by
        have lead_at_limit : ∀ j, ∃ margin > 0, ∀ᶠ k in atTop, j ≠ nearest →
            ‖points k - examples nearest‖ ^ 2 + margin
              ≤ ‖points k - examples j‖ ^ 2 := by
          intro j
          by_cases same : j = nearest
          · exact ⟨1, one_pos, Eventually.of_forall fun _ other => absurd same other⟩
          have gap_pos : 0 < ‖limit - examples j‖ ^ 2 - ‖limit - examples nearest‖ ^ 2 :=
            sub_pos.mpr (pow_lt_pow_left₀ (one_nearest j same) (norm_nonneg _)
              two_ne_zero)
          have gap_tends : Tendsto (fun k => ‖points k - examples j‖ ^ 2
              - ‖points k - examples nearest‖ ^ 2) atTop
              (𝓝 (‖limit - examples j‖ ^ 2 - ‖limit - examples nearest‖ ^ 2)) :=
            (((points_converge.sub_const _).norm).pow 2).sub
              (((points_converge.sub_const _).norm).pow 2)
          refine ⟨_, half_pos gap_pos, ?_⟩
          filter_upwards [gap_tends.eventually_const_lt (half_lt_self gap_pos)]
            with k big _
          linarith
        choose margins margins_pos holds using lead_at_limit
        refine ⟨Finset.univ.inf' Finset.univ_nonempty margins,
          (Finset.lt_inf'_iff _).mpr fun j _ => margins_pos j, ?_⟩
        filter_upwards [eventually_all.mpr holds] with k all j other
        have smallest : Finset.univ.inf' Finset.univ_nonempty margins ≤ margins j :=
          Finset.inf'_le _ (Finset.mem_univ j)
        linarith [all j other]
      obtain ⟨margin, margin_pos, near⟩ := leads
      set width := ∑ j, ‖examples j - examples nearest‖ with width_def
      have width_bounds : ∀ j, ‖examples j - examples nearest‖ ≤ width := fun j =>
        Finset.single_le_sum (f := fun j => ‖examples j - examples nearest‖)
          (fun _ _ => norm_nonneg _) (Finset.mem_univ j)
      have tail_vanishes : Tendsto (fun k => width *
          ((Fintype.card Examples - 1)
            * exp (-margin / (2 * noise_levels k ^ 2)))) atTop (𝓝 0) := by
        have square_vanishes : Tendsto (fun k => 2 * noise_levels k ^ 2) atTop
            (𝓝[>] 0) := by
          refine tendsto_nhdsWithin_iff.mpr ⟨?_, Eventually.of_forall fun k => ?_⟩
          · have := (levels_vanish.pow 2).const_mul 2
            rwa [zero_pow two_ne_zero, mul_zero] at this
          · have := levels_pos k
            exact Set.mem_Ioi.mpr (by positivity)
        have exponent_falls : Tendsto
            (fun k => -margin / (2 * noise_levels k ^ 2)) atTop atBot := by
          have := (tendsto_inv_nhdsGT_zero.comp square_vanishes).const_mul_atTop_of_neg
            (neg_neg_of_pos margin_pos)
          simpa only [Function.comp_def, div_eq_mul_inv] using this
        have := ((tendsto_exp_atBot.comp exponent_falls).const_mul
          ((Fintype.card Examples : ℝ) - 1)).const_mul width
        simpa only [Function.comp_def, mul_zero] using this
      refine squeeze_zero_norm' ?_ tail_vanishes
      filter_upwards [near] with k leads_here
      exact ideal_denoiser_at_low_noise_returns_the_nearest_example
        (levels_pos k).ne' leads_here width_bounds
    exact tendsto_sub_nhds_zero_iff.mp offsets_vanish
  exact tendsto_nhds_unique points_converge
    (sampler_settles_where_the_denoiser_outputs_settle _ noise_levels points _
      levels_pos levels_fall levels_vanish run outputs_settle)

/-- The two training examples `-half_gap` and `half_gap` on a line. -/
def TWO_EXAMPLES (half_gap : ℝ) : Bool → ℝ :=
  fun side => cond side half_gap (-half_gap)

/-- With two examples the ideal denoiser is a hyperbolic tangent. -/
theorem ideal_denoiser_of_two_examples_on_a_line_is_a_tanh
    (half_gap noise_level input : ℝ) :
    let output := DENOISE_IDEALLY noise_level (TWO_EXAMPLES half_gap) input
    let tanh_form := half_gap * tanh (half_gap * input / noise_level ^ 2)
    output = tanh_form := by
  unfold_named_pieces
  set middle := (input ^ 2 + half_gap ^ 2) / (2 * noise_level ^ 2) with middle_def
  set tilt := half_gap * input / noise_level ^ 2 with tilt_def
  have weight_up : exp (-‖input - half_gap‖ ^ 2 / (2 * noise_level ^ 2))
      = exp tilt * exp (-middle) := by
    rw [← exp_add, Real.norm_eq_abs, sq_abs, middle_def, tilt_def]
    congr 1
    ring
  have weight_down : exp (-‖input - -half_gap‖ ^ 2 / (2 * noise_level ^ 2))
      = exp (-tilt) * exp (-middle) := by
    rw [← exp_add, Real.norm_eq_abs, sq_abs, middle_def, tilt_def]
    congr 1
    ring
  change ∑ i, APPLY_SOFTMAX
      (fun j => -‖input - TWO_EXAMPLES half_gap j‖ ^ 2 / (2 * noise_level ^ 2)) i
      • TWO_EXAMPLES half_gap i = _
  simp only [APPLY_SOFTMAX, Fintype.sum_bool, TWO_EXAMPLES, cond_true, cond_false,
    smul_eq_mul, weight_up, weight_down]
  rw [tanh_eq_sinh_div_cosh, sinh_eq, cosh_eq]
  have := (add_pos (exp_pos tilt) (exp_pos (-tilt))).ne'
  have := (exp_pos (-middle)).ne'
  rw [← add_mul]
  field_simp
  ring

/-- **A start half way between two examples never leaves.** So "the sampler
ends at a training example" is false for that start. -/
theorem sampler_started_half_way_between_two_examples_stays_there
    (half_gap : ℝ)
    (noise_levels points : ℕ → ℝ)
    (run : IS_A_SAMPLER_RUN
      (fun noise_level input =>
        DENOISE_IDEALLY noise_level (TWO_EXAMPLES half_gap) input)
      noise_levels points)
    (starts_half_way : points 0 = 0) :
    ∀ k, points k = 0 := by
  intro k
  induction k with
  | zero => exact starts_half_way
  | succ k here =>
    have output_zero : DENOISE_IDEALLY (noise_levels k) (TWO_EXAMPLES half_gap) 0 = 0 := by
      rw [ideal_denoiser_of_two_examples_on_a_line_is_a_tanh]
      simp
    have step := run k
    simp only at step
    rw [step, here, output_zero]
    simp

/-- `tanh` of a number from 0 to 1 is at least half of it. -/
theorem half_the_number_is_at_most_its_tanh
    {number : ℝ}
    (number_nonneg : 0 ≤ number)
    (number_le_one : number ≤ 1) :
    number / 2 ≤ tanh number := by
  have growth : 2 * number + 1 ≤ exp (2 * number) := add_one_le_exp _
  have split : exp (2 * number) = exp number * exp number := by
    rw [two_mul, exp_add]
  have down : exp (-number) * exp number = 1 := by
    rw [← exp_add, neg_add_cancel, exp_zero]
  rw [tanh_eq_sinh_div_cosh, le_div_iff₀ (cosh_pos _), sinh_eq, cosh_eq]
  have up_pos := exp_pos number
  have down_pos := exp_pos (-number)
  -- Multiplied by `exp number` the claim is `number + 2 ≤ (2 - number) exp (2 number)`.
  have scaled : number / 2 * ((exp number + exp (-number)) / 2) * exp number
      ≤ (exp number - exp (-number)) / 2 * exp number := by
    have left : number / 2 * ((exp number + exp (-number)) / 2) * exp number
        = number * (exp number * exp number + 1) / 4 := by
      linear_combination (number / 4) * down
    have right : (exp number - exp (-number)) / 2 * exp number
        = (exp number * exp number - 1) / 2 := by
      linear_combination (-1 / 2 : ℝ) * down
    rw [left, right, ← split]
    nlinarith [mul_le_mul_of_nonneg_left growth (by linarith : (0 : ℝ) ≤ 2 - number)]
  exact le_of_mul_le_mul_right scaled up_pos

/-- **With two examples on a line every start to one side ends at that side's
example.** -/
theorem sampler_with_two_examples_on_a_line_ends_at_the_one_on_its_side
    (half_gap : ℝ)
    (noise_levels points : ℕ → ℝ)
    (half_gap_pos : 0 < half_gap)
    (levels_pos : ∀ k, 0 < noise_levels k)
    (levels_fall : ∀ k, noise_levels (k + 1) ≤ noise_levels k)
    (levels_vanish : Tendsto noise_levels atTop (𝓝 0))
    (run : IS_A_SAMPLER_RUN
      (fun noise_level input =>
        DENOISE_IDEALLY noise_level (TWO_EXAMPLES half_gap) input)
      noise_levels points)
    (starts_on_the_right : 0 < points 0) :
    Tendsto points atTop (𝓝 half_gap) := by
  set output := fun k input =>
    half_gap * tanh (half_gap * input / noise_levels k ^ 2) with output_def
  have blend : ∀ k, points (k + 1)
      = noise_levels (k + 1) / noise_levels k * points k
        + (1 - noise_levels (k + 1) / noise_levels k) * output k (points k) := by
    intro k
    rw [run k]
    simp only [ideal_denoiser_of_two_examples_on_a_line_is_a_tanh, smul_eq_mul, output_def]
    ring
  have kept_nonneg : ∀ k, 0 ≤ noise_levels (k + 1) / noise_levels k := fun k =>
    (div_pos (levels_pos _) (levels_pos _)).le
  have kept_le_one : ∀ k, noise_levels (k + 1) / noise_levels k ≤ 1 := fun k =>
    (div_le_one (levels_pos k)).mpr (levels_fall k)
  have tanh_rises : ∀ a b : ℝ, a ≤ b → tanh a ≤ tanh b := by
    intro a b a_le
    rw [tanh_eq_sinh_div_cosh, tanh_eq_sinh_div_cosh,
      div_le_div_iff₀ (cosh_pos _) (cosh_pos _)]
    have : 0 ≤ sinh (b - a) := sinh_nonneg_iff.mpr (sub_nonneg.mpr a_le)
    rw [sinh_sub] at this
    linarith [mul_comm (cosh b) (sinh a)]
  have output_rises : ∀ k a b, a ≤ b → output k a ≤ output k b := by
    intro k a b a_le
    refine mul_le_mul_of_nonneg_left (tanh_rises _ _ ?_) half_gap_pos.le
    have := levels_pos k
    gcongr
  have output_pos : ∀ k input, 0 < input → 0 < output k input := by
    intro k input input_pos
    have := levels_pos k
    have tilt_pos : 0 < half_gap * input / noise_levels k ^ 2 := by positivity
    refine mul_pos half_gap_pos ?_
    rw [tanh_eq_sinh_div_cosh]
    exact div_pos (sinh_pos_iff.mpr tilt_pos) (cosh_pos _)
  have stays_right : ∀ k, 0 < points k := by
    intro k
    induction k with
    | zero => exact starts_on_the_right
    | succ k here =>
      have pulled := output_pos k _ here
      rw [blend k]
      rcases (kept_le_one k).lt_or_eq with below | one
      · exact add_pos_of_nonneg_of_pos (mul_nonneg (kept_nonneg k) here.le)
          (mul_pos (sub_pos.mpr below) pulled)
      · rw [one]
        linarith
  -- Once the noise is small the point cannot fall below one fixed floor.
  have small_noise : ∀ᶠ k in atTop, noise_levels k ^ 2 ≤ half_gap ^ 2 / 2 := by
    have squares := levels_vanish.pow 2
    rw [zero_pow two_ne_zero] at squares
    filter_upwards [squares.eventually_lt_const
      (by positivity : (0 : ℝ) < half_gap ^ 2 / 2)] with k small
    exact small.le
  obtain ⟨start, quiet⟩ := eventually_atTop.mp small_noise
  set floor_value := min (points start) (half_gap / 2) with floor_def
  have floor_pos : 0 < floor_value := lt_min (stays_right start) (half_pos half_gap_pos)
  have floor_is_pushed_up : ∀ k, start ≤ k → floor_value ≤ output k floor_value := by
    intro k start_le
    have floor_le : floor_value ≤ half_gap / 2 := min_le_right _ _
    have simple_le_one : 2 * floor_value / half_gap ≤ 1 := by
      rw [div_le_one half_gap_pos]
      linarith
    have tilt_is_larger : 2 * floor_value / half_gap
        ≤ half_gap * floor_value / noise_levels k ^ 2 := by
      have := levels_pos k
      rw [div_le_div_iff₀ half_gap_pos (by positivity)]
      nlinarith [mul_le_mul_of_nonneg_left (quiet k start_le)
        (by positivity : (0 : ℝ) ≤ 2 * floor_value)]
    have lower := (half_the_number_is_at_most_its_tanh
      (by positivity : 0 ≤ 2 * floor_value / half_gap) simple_le_one).trans
      (tanh_rises _ _ tilt_is_larger)
    calc floor_value = half_gap * (2 * floor_value / half_gap / 2) := by
          field_simp
      _ ≤ output k floor_value := mul_le_mul_of_nonneg_left lower half_gap_pos.le
  have above_floor : ∀ k, start ≤ k → floor_value ≤ points k := by
    intro k start_le
    induction k, start_le using Nat.le_induction with
    | base => exact min_le_left _ _
    | succ k start_le here =>
      have pulled : floor_value ≤ output k (points k) :=
        (floor_is_pushed_up k start_le).trans (output_rises k _ _ here)
      rw [blend k]
      nlinarith [mul_le_mul_of_nonneg_left here (kept_nonneg k),
        mul_le_mul_of_nonneg_left pulled (sub_nonneg.mpr (kept_le_one k))]
  -- The output at the floor already goes to the right-hand example.
  have floor_output : Tendsto (fun k => output k floor_value) atTop (𝓝 half_gap) := by
    have square_vanishes : Tendsto (fun k => noise_levels k ^ 2) atTop (𝓝[>] 0) := by
      refine tendsto_nhdsWithin_iff.mpr ⟨?_, Eventually.of_forall fun k => ?_⟩
      · have := levels_vanish.pow 2
        rwa [zero_pow two_ne_zero] at this
      · have := levels_pos k
        exact Set.mem_Ioi.mpr (by positivity)
    have tilt_grows : Tendsto
        (fun k => half_gap * floor_value / noise_levels k ^ 2) atTop atTop := by
      have := (tendsto_inv_nhdsGT_zero.comp square_vanishes).const_mul_atTop
        (mul_pos half_gap_pos floor_pos)
      simpa only [Function.comp_def, div_eq_mul_inv] using this
    have tanh_to_one : Tendsto (fun number : ℝ => tanh number) atTop (𝓝 1) := by
      have written : ∀ number : ℝ,
          tanh number = 1 - 2 * (exp (-number) * exp (-number))
            / (1 + exp (-number) * exp (-number)) := by
        intro number
        have undo : exp (-number) * exp number = 1 := by
          rw [← exp_add, neg_add_cancel, exp_zero]
        have := exp_pos number
        have := exp_pos (-number)
        have : 0 < 1 + exp (-number) * exp (-number) := by positivity
        rw [tanh_eq_sinh_div_cosh, sinh_eq, cosh_eq]
        field_simp
        linear_combination (2 * exp (-number)) * undo
      have fall := tendsto_exp_neg_atTop_nhds_zero.mul tendsto_exp_neg_atTop_nhds_zero
      rw [mul_zero] at fall
      have := ((fall.const_mul 2).div (fall.const_add 1)
        (by norm_num : (1 : ℝ) + 0 ≠ 0)).const_sub 1
      simp only [mul_zero, add_zero, zero_div, sub_zero] at this
      exact this.congr fun number => (written number).symm
    have := (tanh_to_one.comp tilt_grows).const_mul half_gap
    rw [mul_one] at this
    exact this
  have outputs_settle : Tendsto (fun k => output k (points k)) atTop (𝓝 half_gap) := by
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le' floor_output
      tendsto_const_nhds ?_ ?_
    · filter_upwards [eventually_ge_atTop start] with k start_le
      exact output_rises k _ _ (above_floor k start_le)
    · refine Eventually.of_forall fun k => ?_
      have below_one : tanh (half_gap * points k / noise_levels k ^ 2) ≤ 1 := by
        rw [tanh_eq_sinh_div_cosh, div_le_one (cosh_pos _)]
        exact (sinh_lt_cosh _).le
      exact mul_le_of_le_one_right half_gap_pos.le below_one
  refine sampler_settles_where_the_denoiser_outputs_settle _ noise_levels points _
    levels_pos levels_fall levels_vanish run (outputs_settle.congr fun k => ?_)
  exact (ideal_denoiser_of_two_examples_on_a_line_is_a_tanh _ _ _).symm

end SquigglyLine
