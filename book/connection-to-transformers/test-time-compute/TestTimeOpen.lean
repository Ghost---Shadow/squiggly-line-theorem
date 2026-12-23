/-
Test-time compute: three things `TestTimeCompute.lean` left open.

**A vote of any number.** Each sample is right with chance `p > 1/2`, apart from
the others. The majority is wrong only if the number right falls short of its
mean by `k (p - 1/2)`, and Hoeffding's inequality bounds that chance by
`exp(-2 k (p - 1/2)²)`.

**A noisy checker on bell-curve numbers.** The quality `q` and the checker's
noise `n` of each candidate are standard bell-curve numbers, and the checker
sees the score `s = q + τ n`. What is left of the quality after taking off
`s / (1 + τ²)` has covariance zero with every score, so, the numbers being
jointly Gaussian, it is independent of the scores and averages to zero whichever
candidate the scores pick. So the quality of the pick averages to the score of
the pick over `1 + τ²`. The scores are themselves independent bell-curve numbers
of variance `1 + τ²`, so the highest of them averages to `√(1 + τ²)` times the
highest of `k` standard numbers: the pick of the highest score is worth the pick
of an exact checker divided by `√(1 + τ²)`.

**One budget, loops against samples.** With `budget` passes of the layer in all,
`loops` per sample leave `budget / loops` samples. The error `start² shrink^(2 loops)
+ variance × loops / budget` falls with one more loop exactly while what that loop
removes is more than the noise it lets back in.
-/
import Mathlib.Probability.Moments.SubGaussian
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Probability.Distributions.Gaussian.HasGaussianLaw.Independence
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open MeasureTheory ProbabilityTheory
open scoped NNReal

/-! ### A vote of any number -/

/-- **A vote of `vote_count` samples that each beat a coin is wrong with a chance
that falls geometrically.** `right k` is 1 when sample `k` is right and 0 when
it is wrong. -/
theorem majority_of_any_number_of_samples_is_wrong_with_chance_at_most_hoeffding
    {Outcomes : Type*} [MeasurableSpace Outcomes]
    (chance : Measure Outcomes) [IsProbabilityMeasure chance]
    (right : ℕ → Outcomes → ℝ)
    (right_chance : ℝ) (beats_a_coin : 1 / 2 ≤ right_chance)
    (answers_are_measurable : ∀ k, AEMeasurable (right k) chance)
    (answers_are_yes_or_no : ∀ k, ∀ᵐ outcome ∂chance, right k outcome ∈ Set.Icc (0 : ℝ) 1)
    (each_is_right_with_the_chance : ∀ k, ∫ outcome, right k outcome ∂chance = right_chance)
    (answers_are_apart : iIndepFun right chance)
    (vote_count : ℕ) :
    let majority_is_not_right :=
      {outcome | ∑ k ∈ Finset.range vote_count, right k outcome ≤ vote_count / 2}
    chance.real majority_is_not_right
      ≤ Real.exp (-(2 * vote_count * (right_chance - 1 / 2) ^ 2)) := by
  intro majority_is_not_right
  rcases Nat.eq_zero_or_pos vote_count with none | some_votes
  · subst none
    simpa using measureReal_le_one
  set width : ℝ≥0 := (‖(1 : ℝ) - 0‖₊ / 2) ^ 2 with width_name
  have width_value : (width : ℝ) = 1 / 4 := by
    rw [width_name]; push_cast; norm_num
  have shortfall : ∀ k, HasSubgaussianMGF
      (fun outcome => right_chance - right k outcome) width chance := by
    intro k
    have centred := hasSubgaussianMGF_of_mem_Icc (μ := chance) (answers_are_measurable k)
      (answers_are_yes_or_no k)
    rw [each_is_right_with_the_chance k] at centred
    refine centred.neg.congr (ae_of_all _ fun outcome => ?_)
    simp
  have apart : iIndepFun (fun k outcome => right_chance - right k outcome) chance :=
    answers_are_apart.comp (fun _ value => right_chance - value) (fun _ => by fun_prop)
  have total_gap_is_not_negative : 0 ≤ (vote_count : ℝ) * (right_chance - 1 / 2) :=
    mul_nonneg (Nat.cast_nonneg _) (by linarith)
  have hoeffding := HasSubgaussianMGF.measure_sum_range_ge_le_of_iIndepFun (n := vote_count)
    apart (fun k _ => shortfall k) total_gap_is_not_negative
  have exponent : -((vote_count : ℝ) * (right_chance - 1 / 2)) ^ 2 / (2 * vote_count * (width : ℝ))
      = -(2 * vote_count * (right_chance - 1 / 2) ^ 2) := by
    have : (vote_count : ℝ) ≠ 0 := by positivity
    rw [width_value]; field_simp; ring
  rw [exponent] at hoeffding
  refine le_trans (measureReal_mono fun outcome not_right => ?_) hoeffding
  simp only [majority_is_not_right, Set.mem_setOf_eq] at not_right ⊢
  rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_range, nsmul_eq_mul]
  linarith

/-! ### A checker that is itself noisy -/

/-- The law of `candidate_count` qualities and as many checker noises, all
standard bell-curve numbers drawn apart. Python: `rng.standard_normal((2, k))`. -/
noncomputable def QUALITIES_AND_NOISES (candidate_count : ℕ) :
    Measure (Fin candidate_count ⊕ Fin candidate_count → ℝ) :=
  Measure.pi fun _ => gaussianReal 0 1

instance (candidate_count : ℕ) : IsProbabilityMeasure (QUALITIES_AND_NOISES candidate_count) := by
  unfold QUALITIES_AND_NOISES; infer_instance

/-- The score the checker sees for each candidate: quality plus `noise_size` times
its own noise. -/
def GET_SCORES {candidate_count : ℕ} (noise_size : ℝ)
    (draw : Fin candidate_count ⊕ Fin candidate_count → ℝ) : Fin candidate_count → ℝ :=
  fun i => draw (Sum.inl i) + noise_size * draw (Sum.inr i)

/-- One coordinate of the draw, as a number that is Gaussian with the others. -/
theorem qualities_and_noises_are_jointly_gaussian (candidate_count : ℕ) :
    HasGaussianLaw (fun draw : Fin candidate_count ⊕ Fin candidate_count → ℝ => draw)
      (QUALITIES_AND_NOISES candidate_count) := by
  have each : ∀ a : Fin candidate_count ⊕ Fin candidate_count,
      HasGaussianLaw (fun draw : Fin candidate_count ⊕ Fin candidate_count → ℝ => draw a)
        (QUALITIES_AND_NOISES candidate_count) := by
    intro a
    have law : (QUALITIES_AND_NOISES candidate_count).map (fun draw => draw a)
        = gaussianReal 0 1 :=
      (measurePreserving_eval (fun _ => gaussianReal 0 1) a).map_eq
    have : IsGaussian ((QUALITIES_AND_NOISES candidate_count).map (fun draw => draw a)) := by
      rw [law]; infer_instance
    exact IsGaussian.hasGaussianLaw (measurable_pi_apply a).aemeasurable
  have apart : iIndepFun
      (fun (a : Fin candidate_count ⊕ Fin candidate_count)
        (draw : Fin candidate_count ⊕ Fin candidate_count → ℝ) => draw a)
      (QUALITIES_AND_NOISES candidate_count) :=
    iIndepFun_pi (X := fun _ x => x) fun _ => aemeasurable_id
  exact apart.hasGaussianLaw each

/-- Two coordinates of the draw have the average product 1 when they are the
same coordinate and 0 otherwise. -/
theorem average_product_of_two_coordinates_of_the_draw
    (candidate_count : ℕ) (a b : Fin candidate_count ⊕ Fin candidate_count) :
    ∫ draw, draw a * draw b ∂QUALITIES_AND_NOISES candidate_count
      = if a = b then 1 else 0 := by
  have mean : ∀ c, ∫ draw, draw c ∂QUALITIES_AND_NOISES candidate_count = 0 := by
    intro c
    have law := measurePreserving_eval (fun _ => gaussianReal 0 1) c
    have := integral_map (μ := QUALITIES_AND_NOISES candidate_count)
      (measurable_pi_apply c).aemeasurable (f := fun x : ℝ => x) (by fun_prop)
    rw [QUALITIES_AND_NOISES] at this ⊢
    rw [show (Measure.pi fun _ => gaussianReal 0 1).map (fun draw => draw c) = gaussianReal 0 1
      from law.map_eq] at this
    rw [← this, integral_id_gaussianReal]
  split_ifs with same
  · subst same
    have law := measurePreserving_eval (fun _ => gaussianReal 0 1) a
    have moved := integral_map (μ := QUALITIES_AND_NOISES candidate_count)
      (measurable_pi_apply a).aemeasurable (f := fun x : ℝ => x ^ 2) (by fun_prop)
    rw [QUALITIES_AND_NOISES] at moved ⊢
    rw [show (Measure.pi fun _ => gaussianReal 0 1).map (fun draw => draw a) = gaussianReal 0 1
      from law.map_eq] at moved
    have second_moment : ∫ x, x ^ 2 ∂gaussianReal 0 1 = 1 := by
      have variance_is_one := variance_id_gaussianReal (μ := 0) (v := 1)
      rw [variance_of_integral_eq_zero aemeasurable_id (by simp)] at variance_is_one
      simpa using variance_is_one
    rw [second_moment] at moved
    simp only [← pow_two]
    exact moved.symm
  · have apart : iIndepFun
        (fun (c : Fin candidate_count ⊕ Fin candidate_count)
          (draw : Fin candidate_count ⊕ Fin candidate_count → ℝ) => draw c)
        (QUALITIES_AND_NOISES candidate_count) :=
      iIndepFun_pi (X := fun _ x => x) fun _ => aemeasurable_id
    rw [(apart.indepFun same).integral_fun_mul_eq_mul_integral
      (measurable_pi_apply a).aestronglyMeasurable
      (measurable_pi_apply b).aestronglyMeasurable, mean a, zero_mul]

/-- **A noisy checker on bell-curve numbers keeps the share `1 / (1 + τ²)` of the
score of its pick.** Whatever rule picks a candidate from the scores, the quality
of the pick averages to the score of the pick over `1 + noise_size²`. -/
theorem quality_of_the_pick_averages_to_its_score_over_one_plus_noise_squared
    (candidate_count : ℕ) (noise_size : ℝ)
    (pick : (Fin candidate_count → ℝ) → Fin candidate_count)
    (pick_is_measurable : Measurable pick) :
    let quality_of_the_pick := fun draw =>
      draw (Sum.inl (pick (GET_SCORES noise_size draw)))
    let score_of_the_pick := fun draw =>
      GET_SCORES noise_size draw (pick (GET_SCORES noise_size draw))
    ∫ draw, quality_of_the_pick draw ∂QUALITIES_AND_NOISES candidate_count
      = (∫ draw, score_of_the_pick draw ∂QUALITIES_AND_NOISES candidate_count)
          / (1 + noise_size ^ 2) := by
  intro quality_of_the_pick score_of_the_pick
  set law := QUALITIES_AND_NOISES candidate_count with law_name
  have total_is_positive : (0 : ℝ) < 1 + noise_size ^ 2 := by positivity
  have gaussian := qualities_and_noises_are_jointly_gaussian candidate_count
  have coordinate_in_L2 : ∀ a : Fin candidate_count ⊕ Fin candidate_count,
      MemLp (fun draw : Fin candidate_count ⊕ Fin candidate_count → ℝ => draw a) 2 law :=
    fun a => (gaussian.eval a).memLp_two
  have coordinate_mean : ∀ a : Fin candidate_count ⊕ Fin candidate_count,
      ∫ draw, draw a ∂law = 0 := by
    intro a
    have moved := integral_map (μ := law)
      (measurable_pi_apply a).aemeasurable (f := fun x : ℝ => x) (by fun_prop)
    rw [show law.map (fun draw => draw a) = gaussianReal 0 1 from
      (measurePreserving_eval (fun _ => gaussianReal 0 1) a).map_eq] at moved
    rw [← moved, integral_id_gaussianReal]
  -- What is left of the quality after taking off its share of the score.
  set left_over : Fin candidate_count → (Fin candidate_count ⊕ Fin candidate_count → ℝ) → ℝ :=
    fun j draw => draw (Sum.inl j) - GET_SCORES noise_size draw j / (1 + noise_size ^ 2)
    with left_over_name
  have score_in_L2 : ∀ i, MemLp (fun draw => GET_SCORES noise_size draw i) 2 law := fun i =>
    (coordinate_in_L2 (Sum.inl i)).add ((coordinate_in_L2 (Sum.inr i)).const_mul noise_size)
  have left_over_in_L2 : ∀ j, MemLp (left_over j) 2 law := fun j => by
    have := (coordinate_in_L2 (Sum.inl j)).sub
      ((score_in_L2 j).const_mul (1 + noise_size ^ 2)⁻¹)
    refine this.ae_eq (ae_of_all _ fun draw => ?_)
    simp [left_over_name, div_eq_inv_mul]
  have score_mean : ∀ i, ∫ draw, GET_SCORES noise_size draw i ∂law = 0 := fun i => by
    unfold GET_SCORES
    rw [integral_add ((coordinate_in_L2 _).integrable one_le_two)
      (((coordinate_in_L2 _).integrable one_le_two).const_mul _), integral_const_mul,
      coordinate_mean, coordinate_mean, mul_zero, add_zero]
  have left_over_mean : ∀ j, ∫ draw, left_over j draw ∂law = 0 := fun j => by
    simp only [left_over_name]
    rw [integral_sub ((coordinate_in_L2 _).integrable one_le_two)
      (((score_in_L2 j).integrable one_le_two).div_const _), integral_div, coordinate_mean,
      score_mean, zero_div, sub_zero]
  have no_covariance : ∀ j i,
      cov[left_over j, fun draw => GET_SCORES noise_size draw i; law] = 0 := by
    intro j i
    rw [covariance_eq_sub (left_over_in_L2 j) (score_in_L2 i), left_over_mean, zero_mul, sub_zero]
    have product : ∀ a b : Fin candidate_count ⊕ Fin candidate_count,
        Integrable (fun draw : Fin candidate_count ⊕ Fin candidate_count → ℝ =>
          draw a * draw b) law :=
      fun a b => (coordinate_in_L2 a).integrable_mul (coordinate_in_L2 b)
    have expanded : (left_over j * fun draw => GET_SCORES noise_size draw i)
        = fun draw =>
          (draw (Sum.inl j) * draw (Sum.inl i)
            + noise_size * (draw (Sum.inl j) * draw (Sum.inr i)))
          - (1 + noise_size ^ 2)⁻¹ *
            (draw (Sum.inl j) * draw (Sum.inl i)
              + noise_size * (draw (Sum.inl j) * draw (Sum.inr i))
              + noise_size * (draw (Sum.inr j) * draw (Sum.inl i))
              + noise_size ^ 2 * (draw (Sum.inr j) * draw (Sum.inr i))) := by
      funext draw
      simp only [Pi.mul_apply, left_over_name, GET_SCORES]
      ring
    have first : Integrable (fun draw : Fin candidate_count ⊕ Fin candidate_count → ℝ =>
        draw (Sum.inl j) * draw (Sum.inl i)
          + noise_size * (draw (Sum.inl j) * draw (Sum.inr i))) law :=
      (product _ _).add ((product _ _).const_mul _)
    have second : Integrable (fun draw : Fin candidate_count ⊕ Fin candidate_count → ℝ =>
        draw (Sum.inl j) * draw (Sum.inl i)
          + noise_size * (draw (Sum.inl j) * draw (Sum.inr i))
          + noise_size * (draw (Sum.inr j) * draw (Sum.inl i))) law :=
      first.add ((product _ _).const_mul _)
    have all_four : Integrable (fun draw : Fin candidate_count ⊕ Fin candidate_count → ℝ =>
        draw (Sum.inl j) * draw (Sum.inl i)
          + noise_size * (draw (Sum.inl j) * draw (Sum.inr i))
          + noise_size * (draw (Sum.inr j) * draw (Sum.inl i))
          + noise_size ^ 2 * (draw (Sum.inr j) * draw (Sum.inr i))) law :=
      second.add ((product _ _).const_mul _)
    have value := average_product_of_two_coordinates_of_the_draw candidate_count
    rw [← law_name] at value
    rw [expanded, integral_sub first (all_four.const_mul _), integral_const_mul,
      integral_add second ((product _ _).const_mul _),
      integral_add first ((product _ _).const_mul _),
      integral_add (product _ _) ((product _ _).const_mul _)]
    simp only [integral_const_mul, value, Sum.inl.injEq, Sum.inr.injEq, reduceCtorEq, if_false,
      mul_zero, add_zero]
    split_ifs
    · field_simp
      ring
    · ring
  -- The left over of one candidate is independent of all the scores.
  have apart : ∀ j, IndepFun (left_over j) (GET_SCORES noise_size) law := by
    intro j
    let both : (Fin candidate_count ⊕ Fin candidate_count → ℝ)
        →L[ℝ] (Unit → ℝ) × (Fin candidate_count → ℝ) :=
      (ContinuousLinearMap.pi fun _ : Unit =>
          ContinuousLinearMap.proj (Sum.inl j)
            - (1 + noise_size ^ 2)⁻¹ • (ContinuousLinearMap.proj (Sum.inl j)
              + noise_size • ContinuousLinearMap.proj (Sum.inr j))).prod
        (ContinuousLinearMap.pi fun i =>
          ContinuousLinearMap.proj (Sum.inl i)
            + noise_size • ContinuousLinearMap.proj (Sum.inr i))
    have joint : HasGaussianLaw
        (fun draw => ((fun _ : Unit => left_over j draw),
          (fun i => GET_SCORES noise_size draw i))) law := by
      refine (gaussian.map_fun both).congr (ae_of_all _ fun draw => ?_)
      refine Prod.ext (funext fun _ => ?_) (funext fun i => ?_)
      · simp [both, left_over_name, GET_SCORES, div_eq_inv_mul]
        ring
      · simp [both, GET_SCORES]
    have independent := HasGaussianLaw.indepFun_of_covariance_eval
      (X := fun _ : Unit => left_over j)
      (Y := fun i draw => GET_SCORES noise_size draw i) joint (fun _ i => no_covariance j i)
    exact independent.comp (measurable_pi_apply ()) measurable_id
  have scores_are_measurable : Measurable (GET_SCORES (candidate_count := candidate_count)
      noise_size) := by
    unfold GET_SCORES; fun_prop
  -- So the left over of the pick averages to zero.
  set picks : Fin candidate_count → (Fin candidate_count → ℝ) → ℝ :=
    fun j scores => if pick scores = j then 1 else 0 with picks_name
  have picks_are_measurable : ∀ j, Measurable (picks j) := fun j =>
    Measurable.ite (pick_is_measurable (measurableSet_singleton j)) measurable_const
      measurable_const
  have picked_left_over : ∀ j,
      Integrable (fun draw => picks j (GET_SCORES noise_size draw) * left_over j draw) law
        ∧ ∫ draw, picks j (GET_SCORES noise_size draw) * left_over j draw ∂law = 0 := by
    intro j
    have indicator_apart : IndepFun (fun draw => picks j (GET_SCORES noise_size draw))
        (left_over j) law :=
      ((apart j).symm).comp (picks_are_measurable j) measurable_id
    constructor
    · refine ((left_over_in_L2 j).integrable one_le_two).bdd_mul (c := 1)
        ((picks_are_measurable j).comp scores_are_measurable).aestronglyMeasurable
        (ae_of_all _ fun draw => ?_)
      simp only [picks_name]
      split_ifs <;> norm_num
    · rw [indicator_apart.integral_fun_mul_eq_mul_integral
        ((picks_are_measurable j).comp scores_are_measurable).aestronglyMeasurable
        (left_over_in_L2 j).aestronglyMeasurable, left_over_mean, mul_zero]
  have left_over_of_the_pick : ∀ draw,
      quality_of_the_pick draw - score_of_the_pick draw / (1 + noise_size ^ 2)
        = ∑ j, picks j (GET_SCORES noise_size draw) * left_over j draw := by
    intro draw
    simp only [picks_name, ite_mul, one_mul, zero_mul, Finset.sum_ite_eq, Finset.mem_univ, if_true]
    rfl
  have score_of_pick_is_a_sum : ∀ draw, score_of_the_pick draw
      = ∑ j, picks j (GET_SCORES noise_size draw) * GET_SCORES noise_size draw j := by
    intro draw
    simp only [picks_name, ite_mul, one_mul, zero_mul, Finset.sum_ite_eq, Finset.mem_univ, if_true]
    rfl
  have score_of_pick_integrable : Integrable score_of_the_pick law := by
    rw [show score_of_the_pick = fun draw =>
      ∑ j, picks j (GET_SCORES noise_size draw) * GET_SCORES noise_size draw j from
      funext score_of_pick_is_a_sum]
    refine integrable_finsetSum _ fun j _ => ?_
    refine ((score_in_L2 j).integrable one_le_two).bdd_mul (c := 1)
      ((picks_are_measurable j).comp scores_are_measurable).aestronglyMeasurable
      (ae_of_all _ fun draw => ?_)
    simp only [picks_name]
    split_ifs <;> norm_num
  have quality_splits : quality_of_the_pick = fun draw =>
      score_of_the_pick draw / (1 + noise_size ^ 2)
        + ∑ j, picks j (GET_SCORES noise_size draw) * left_over j draw := by
    funext draw
    rw [← left_over_of_the_pick]
    ring
  rw [quality_splits, integral_add (score_of_pick_integrable.div_const _)
      (integrable_finsetSum _ fun j _ => (picked_left_over j).1),
    integral_div, integral_finsetSum _ fun j _ => (picked_left_over j).1,
    Finset.sum_eq_zero fun j _ => (picked_left_over j).2, add_zero]

/-- The scores have the law of bell-curve numbers drawn apart and stretched by
`√(1 + noise_size²)`. -/
theorem scores_are_bell_curve_numbers_drawn_apart_and_stretched
    (candidate_count : ℕ) (noise_size : ℝ) :
    (QUALITIES_AND_NOISES candidate_count).map (GET_SCORES noise_size)
      = (Measure.pi fun _ : Fin candidate_count => gaussianReal 0 1).map
          (fun numbers i => Real.sqrt (1 + noise_size ^ 2) * numbers i) := by
  have total_is_not_negative : (0 : ℝ) ≤ 1 + noise_size ^ 2 := by positivity
  set stretch := fun x : ℝ => Real.sqrt (1 + noise_size ^ 2) * x with stretch_name
  set add_noise := fun pair : ℝ × ℝ => pair.1 + noise_size * pair.2 with add_noise_name
  have one_candidate :
      ((gaussianReal 0 1).prod (gaussianReal 0 1)).map add_noise
        = (gaussianReal 0 1).map stretch := by
    have split : add_noise
        = (fun pair : ℝ × ℝ => pair.1 + pair.2) ∘ Prod.map id (fun x => noise_size * x) := rfl
    rw [split, ← Measure.map_map (by fun_prop) (by fun_prop),
      ← Measure.map_prod_map _ _ measurable_id (by fun_prop), Measure.map_id,
      gaussianReal_map_const_mul]
    show (gaussianReal 0 1) ∗ (gaussianReal _ _) = _
    rw [gaussianReal_conv_gaussianReal, stretch_name, gaussianReal_map_const_mul]
    congr 1
    · ring
    · apply NNReal.eq
      push_cast
      rw [Real.sq_sqrt total_is_not_negative]
      ring
  have split_qualities_from_noises := measurePreserving_sumPiEquivProdPi
    (fun _ : Fin candidate_count ⊕ Fin candidate_count => gaussianReal 0 1)
  have pair_them := (measurePreserving_arrowProdEquivProdArrow ℝ ℝ (Fin candidate_count)
    (fun _ => gaussianReal 0 1) (fun _ => gaussianReal 0 1)).symm
  have add_in_each := measurePreserving_pi
    (fun _ : Fin candidate_count => (gaussianReal 0 1).prod (gaussianReal 0 1))
    (fun _ => (gaussianReal 0 1).map stretch)
    (fun _ => (⟨by fun_prop, one_candidate⟩ : MeasurePreserving add_noise _ _))
  have stretched := measurePreserving_pi
    (fun _ : Fin candidate_count => gaussianReal 0 1)
    (fun _ => (gaussianReal 0 1).map stretch)
    (fun _ => (⟨by fun_prop, rfl⟩ : MeasurePreserving stretch _ _))
  have all := (add_in_each.comp (pair_them.comp split_qualities_from_noises)).map_eq
  exact all.trans stretched.map_eq.symm

/-- **The best of the noisy checker is the best of an exact one, shrunk by
`1 / √(1 + noise_size²)`.** `pick` takes a candidate with the highest score. -/
theorem best_of_a_noisy_checker_averages_to_the_exact_best_over_root_of_one_plus_noise_squared
    (candidate_count : ℕ) [NeZero candidate_count] (noise_size : ℝ)
    (pick : (Fin candidate_count → ℝ) → Fin candidate_count)
    (pick_is_measurable : Measurable pick)
    (pick_takes_a_highest_score :
      ∀ (scores : Fin candidate_count → ℝ) i, scores i ≤ scores (pick scores)) :
    let highest := fun numbers : Fin candidate_count → ℝ =>
      Finset.univ.sup' Finset.univ_nonempty numbers
    let best_of_exact_checker :=
      ∫ numbers, highest numbers ∂Measure.pi fun _ : Fin candidate_count => gaussianReal 0 1
    ∫ draw, draw (Sum.inl (pick (GET_SCORES noise_size draw)))
        ∂QUALITIES_AND_NOISES candidate_count
      = best_of_exact_checker / Real.sqrt (1 + noise_size ^ 2) := by
  intro highest best_of_exact_checker
  have total_is_positive : (0 : ℝ) < 1 + noise_size ^ 2 := by positivity
  have pick_has_the_highest_score : ∀ scores, scores (pick scores) = highest scores := fun scores =>
    le_antisymm (Finset.le_sup' scores (Finset.mem_univ _))
      (Finset.sup'_le _ _ fun i _ => pick_takes_a_highest_score scores i)
  have highest_is_continuous : Continuous highest :=
    Continuous.finset_sup'_apply _ fun i _ => continuous_apply i
  have scores_are_measurable : Measurable (GET_SCORES (candidate_count := candidate_count)
      noise_size) := by
    unfold GET_SCORES; fun_prop
  have stretch_is_measurable : Measurable (fun (numbers : Fin candidate_count → ℝ) i =>
      Real.sqrt (1 + noise_size ^ 2) * numbers i) :=
    measurable_pi_iff.mpr fun i => (measurable_pi_apply i).const_mul _
  rw [quality_of_the_pick_averages_to_its_score_over_one_plus_noise_squared
    candidate_count noise_size pick pick_is_measurable]
  simp only [pick_has_the_highest_score]
  rw [← integral_map scores_are_measurable.aemeasurable
      highest_is_continuous.aestronglyMeasurable,
    scores_are_bell_curve_numbers_drawn_apart_and_stretched,
    integral_map stretch_is_measurable.aemeasurable highest_is_continuous.aestronglyMeasurable]
  have stretches_out : ∀ numbers : Fin candidate_count → ℝ,
      highest (fun i => Real.sqrt (1 + noise_size ^ 2) * numbers i)
        = Real.sqrt (1 + noise_size ^ 2) * highest numbers := fun numbers =>
    (Finset.mul₀_sup' (Real.sqrt_nonneg _) numbers _ _).symm
  simp only [stretches_out]
  rw [integral_const_mul]
  have root_is_positive := Real.sqrt_pos.mpr total_is_positive
  rw [div_eq_div_iff total_is_positive.ne' root_is_positive.ne']
  linear_combination best_of_exact_checker * Real.mul_self_sqrt total_is_positive.le

/-! ### One budget: loops against samples -/

/-- **One more loop per sample pays exactly while what it removes is more than the
noise it lets back in.** `budget` passes of the layer are split into samples of
`loops` passes each, so there are `budget / loops` samples. The error is the
squared distance left by the loops, `start² shrink^(2 loops)`, plus the noise of
one sample over the number of samples. Whole numbers of samples are not asked
for. -/
theorem one_more_loop_per_sample_pays_exactly_while_it_removes_more_than_the_noise_it_adds
    (start shrink variance : ℝ) {budget : ℝ} (budget_is_positive : 0 < budget)
    (loops : ℕ) :
    let error := fun t : ℕ => start ^ 2 * shrink ^ (2 * t) + variance * t / budget
    let removed_by_the_loop := start ^ 2 * shrink ^ (2 * loops) * (1 - shrink ^ 2)
    let noise_let_back_in := variance / budget
    error (loops + 1) < error loops ↔ noise_let_back_in < removed_by_the_loop := by
  intro error removed_by_the_loop noise_let_back_in
  have difference : error (loops + 1) - error loops
      = noise_let_back_in - removed_by_the_loop := by
    simp only [error, noise_let_back_in, removed_by_the_loop]
    push_cast
    rw [show 2 * (loops + 1) = 2 * loops + 2 by ring, pow_add]
    field_simp
    ring
  constructor <;> intro h <;> linarith

end SquigglyLine
