/-
The Occam bound, the chances of a next-label predictor, the length of Laplace's
rule, and the exact number of inputs a stack of folds sends to one level. For
the page "Code length".

In plain English.

* **Occam.** A rule with error `e` gets all `n` drawn examples right with
  chance `(1 - e)^n ≤ exp(-n e)`. If `e` is above
  `(length ln 2 + ln(1/δ)) / n` that is below `δ 2^(-length)`. No codeword
  starts another, so by Kraft the numbers `2^(-length)` add to at most one.
  Add over the rules: the chance that any such rule fits the sample is at most
  `δ`.
* **Chances add to one.** The chance of a string is the product of the chances
  of its labels, each given those before it. Summing over the last label
  gives one, then over the one before, and so on.
* **Laplace's rule.** The product of `(ones + 1) / (seen + 2)` and its
  opposite collects `k!` on top from the ones, `(n - k)!` from the zeros and
  `(n + 1)!` below. So the chance is `1 / ((n + 1) C(n, k))`.
* **Folds.** An output `y` of one tent has the two inputs `y / 2` and
  `1 - y / 2`, which are one input when `y = 1`. After `L` folds the level
  `y` between 0 and 1 is never 0 or 1 on the way, so the count doubles each
  time: `2^L`. The level 0 has two inputs after one fold, `0` and `1`, and
  from then on one of them, `1`, gives one input instead of two:
  `2^(L-1) + 1`.

Theorems:
* `occam_bound_for_prefix_free_rule_descriptions` (rules that fit the sample)
* `occam_bound_with_training_errors_for_prefix_free_descriptions` (any rules,
  by Hoeffding's lemma)
* `chances_of_a_next_label_predictor_add_to_one_over_all_strings`
* `laplaces_rule_gives_a_string_one_over_length_plus_one_times_choose`
* `code_length_of_laplaces_rule`
* `exactly_two_to_the_folds_inputs_reach_a_level_between_zero_and_one`
* `exactly_half_as_many_plus_one_inputs_fold_to_zero`
-/
import Mathlib.InformationTheory.Coding.Kraft
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Fin.Tuple.Basic
import «fundamentals-batches-small-steps-and-budgets».«compute-budget».CodeLength

namespace SquigglyLine

open Real InformationTheory

/-! ### The Occam bound -/

/-- **Kraft's inequality for yes-or-no descriptions**: if no description starts
another, the numbers `2 ^ (-length)` add to at most one. -/
theorem the_kraft_sum_of_prefix_free_descriptions_is_at_most_one
    {Rules : Type*} [Fintype Rules]
    (description : Rules → List Bool)
    (no_description_starts_another : ∀ rule other,
      description rule <+: description other → rule = other) :
    ∑ rule, ((1 : ℝ) / 2) ^ (description rule).length ≤ 1 := by
  classical
  have one_to_one : Function.Injective description := fun rule other same =>
    no_description_starts_another rule other (same ▸ List.prefix_refl _)
  have prefix_free : IsPrefixFree
      ((Finset.univ.image description : Finset (List Bool)) : Set (List Bool)) := by
    intro first first_in second second_in starts
    rw [Finset.coe_image, Finset.coe_univ, Set.image_univ] at first_in second_in
    obtain ⟨rule, rfl⟩ := first_in
    obtain ⟨other, rfl⟩ := second_in
    rw [no_description_starts_another rule other starts]
  have bound := prefix_free.finsetSum_one_div_card_pow_length_le_one
  rwa [Fintype.card_bool, Finset.sum_image one_to_one.injOn, Nat.cast_ofNat]
    at bound

/-- **The Occam bound for prefix-free rule descriptions.** Draw `sample_size`
examples. The chance that some rule gets all of them right while its true
error is above `(length ln 2 + ln (1 / δ)) / sample_size` is at most `δ`. -/
theorem occam_bound_for_prefix_free_rule_descriptions
    {Examples Rules : Type*} [Fintype Examples] [DecidableEq Examples]
    [Fintype Rules]
    (chance : Examples → ℝ)
    (chance_nonneg : ∀ x, 0 ≤ chance x)
    (chances_add_to_one : ∑ x, chance x = 1)
    (is_wrong : Rules → Examples → Prop)
    [∀ rule, DecidablePred (is_wrong rule)]
    (description : Rules → List Bool)
    (no_description_starts_another : ∀ rule other,
      description rule <+: description other → rule = other)
    {sample_size : ℕ}
    (sample_size_pos : 0 < sample_size)
    {failure : ℝ}
    (failure_pos : 0 < failure) :
    let true_error := fun rule =>
      ∑ x ∈ Finset.univ.filter (is_wrong rule), chance x
    let allowance := fun rule =>
      ((description rule).length * log 2 + log (1 / failure)) / sample_size
    let misleading_samples := Finset.univ.filter
      fun sample : Fin sample_size → Examples =>
        ∃ rule, allowance rule < true_error rule
          ∧ ∀ i, ¬is_wrong rule (sample i)
    ∑ sample ∈ misleading_samples, ∏ i, chance (sample i) ≤ failure := by
  intro true_error allowance misleading_samples
  classical
  set bad_rules := Finset.univ.filter fun rule => allowance rule < true_error rule
    with bad_def
  set fitting := fun rule => Fintype.piFinset
    fun _ : Fin sample_size => Finset.univ.filter fun x => ¬is_wrong rule x
    with fitting_def
  have weight_nonneg : ∀ sample : Fin sample_size → Examples,
      0 ≤ ∏ i, chance (sample i) := fun sample =>
    Finset.prod_nonneg fun i _ => chance_nonneg _
  -- A misleading sample is fitted by some bad rule: the union bound.
  have covered : ∑ sample ∈ misleading_samples, ∏ i, chance (sample i)
      ≤ ∑ rule ∈ bad_rules, ∑ sample ∈ fitting rule, ∏ i, chance (sample i) := by
    have each : ∀ sample ∈ misleading_samples, ∏ i, chance (sample i)
        ≤ ∑ rule ∈ bad_rules,
          if sample ∈ fitting rule then ∏ i, chance (sample i) else 0 := by
      intro sample member
      obtain ⟨rule, bad, fits⟩ := (Finset.mem_filter.mp member).2
      have is_bad : rule ∈ bad_rules :=
        Finset.mem_filter.mpr ⟨Finset.mem_univ _, bad⟩
      have in_fitting : sample ∈ fitting rule :=
        Fintype.mem_piFinset.mpr fun i =>
          Finset.mem_filter.mpr ⟨Finset.mem_univ _, fits i⟩
      refine le_trans ?_ (Finset.single_le_sum (fun other _ => ?_) is_bad)
      · rw [if_pos in_fitting]
      · split
        · exact weight_nonneg _
        · exact le_rfl
    refine (Finset.sum_le_sum each).trans ?_
    rw [Finset.sum_comm]
    refine Finset.sum_le_sum fun rule _ => ?_
    rw [Finset.sum_ite_mem]
    exact Finset.sum_le_sum_of_subset_of_nonneg Finset.inter_subset_right
      fun sample _ _ => weight_nonneg sample
  have fitting_chance : ∀ rule, ∑ sample ∈ fitting rule, ∏ i, chance (sample i)
      = (1 - true_error rule) ^ sample_size := by
    intro rule
    have right_chance : ∑ x ∈ Finset.univ.filter (fun x => ¬is_wrong rule x), chance x
        = 1 - true_error rule := by
      rw [← chances_add_to_one, ← Finset.sum_filter_add_sum_filter_not
        Finset.univ (is_wrong rule) chance]
      ring
    rw [← right_chance, fitting_def]
    dsimp only
    rw [Finset.sum_prod_piFinset, Finset.prod_const, Finset.card_univ,
      Fintype.card_fin]
  have each_small : ∀ rule ∈ bad_rules,
      (1 - true_error rule) ^ sample_size
        ≤ failure * (1 / 2) ^ (description rule).length := by
    intro rule bad
    have above := (Finset.mem_filter.mp bad).2
    have at_most_one : true_error rule ≤ 1 := by
      rw [← chances_add_to_one]
      exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
        fun x _ _ => chance_nonneg x
    have size_pos : (0 : ℝ) < sample_size := by exact_mod_cast sample_size_pos
    calc (1 - true_error rule) ^ sample_size
        ≤ exp (-true_error rule) ^ sample_size :=
          pow_le_pow_left₀ (by linarith) (one_sub_le_exp_neg _) _
      _ = exp (sample_size * -true_error rule) := (exp_nat_mul _ _).symm
      _ ≤ exp (sample_size * -allowance rule) :=
          exp_le_exp.mpr (mul_le_mul_of_nonneg_left (by linarith) size_pos.le)
      _ = failure * (1 / 2) ^ (description rule).length := by
          have written : (sample_size : ℝ) * -allowance rule
              = log failure + (description rule).length * log (1 / 2) := by
            simp only [allowance, one_div, log_inv]
            field_simp
            ring
          rw [written, exp_add, exp_log failure_pos, exp_nat_mul,
            exp_log (by norm_num : (0 : ℝ) < 1 / 2)]
  have kraft := the_kraft_sum_of_prefix_free_descriptions_is_at_most_one
    description no_description_starts_another
  calc ∑ sample ∈ misleading_samples, ∏ i, chance (sample i)
      ≤ ∑ rule ∈ bad_rules, ∑ sample ∈ fitting rule, ∏ i, chance (sample i) :=
        covered
    _ ≤ ∑ rule ∈ bad_rules, failure * (1 / 2) ^ (description rule).length :=
        Finset.sum_le_sum fun rule bad =>
          (fitting_chance rule).trans_le (each_small rule bad)
    _ ≤ ∑ rule, failure * (1 / 2) ^ (description rule).length :=
        Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
          fun rule _ _ => mul_nonneg failure_pos.le (by positivity)
    _ ≤ failure := by
        rw [← Finset.mul_sum]
        exact mul_le_of_le_one_right failure_pos.le kraft

/-- Hoeffding's lemma for one yes-or-no quantity: a number that is one with
chance `p` and zero otherwise, less its mean. -/
theorem moment_of_a_centred_yes_or_no_is_at_most_the_bell
    {p : ℝ}
    (p_nonneg : 0 ≤ p)
    (p_le_one : p ≤ 1)
    (tilt : ℝ) :
    (1 - p) * exp (tilt * p) + p * exp (-tilt * (1 - p)) ≤ exp (tilt ^ 2 / 8) := by
  set total := fun m : ℝ => 1 - p + p * exp m with total_def
  have total_pos : ∀ m, 0 < total m := by
    intro m
    have e_pos := exp_pos m
    rcases lt_or_eq_of_le p_le_one with below | one
    · exact add_pos_of_pos_of_nonneg (sub_pos.mpr below) (mul_nonneg p_nonneg e_pos.le)
    · rw [total_def]
      simp [one, e_pos]
  set gap := fun m : ℝ => p * m + m ^ 2 / 8 - log (total m) with gap_def
  set rate := fun m : ℝ => p + m / 4 - p * exp m / total m with rate_def
  have total_rate : ∀ m, HasDerivAt total (p * exp m) m := fun m =>
    ((hasDerivAt_exp m).const_mul p).const_add (1 - p)
  have gap_rate : ∀ m, HasDerivAt gap (rate m) m := by
    intro m
    have square : HasDerivAt (fun x : ℝ => x ^ 2 / 8) (m / 4) m := by
      refine ((hasDerivAt_pow 2 m).div_const 8).congr_deriv ?_
      norm_num
      ring
    have line : HasDerivAt (fun x : ℝ => p * x) p m := by
      simpa only [mul_one, id] using (hasDerivAt_id m).const_mul p
    exact (line.add square).sub ((total_rate m).log (total_pos m).ne')
  have rate_rate : ∀ m, HasDerivAt rate
      (1 / 4 - (p * exp m * total m - p * exp m * (p * exp m)) / total m ^ 2) m := by
    intro m
    have line : HasDerivAt (fun x : ℝ => p + x / 4) (1 / 4) m :=
      ((hasDerivAt_id m).div_const 4).const_add p
    exact line.sub (((hasDerivAt_exp m).const_mul p).div (total_rate m)
      (total_pos m).ne')
  have rate_rises : Monotone rate := by
    refine monotone_of_deriv_nonneg (fun m => (rate_rate m).differentiableAt)
      fun m => ?_
    rw [(rate_rate m).deriv, sub_nonneg, div_le_iff₀ (pow_pos (total_pos m) 2)]
    have : total m = 1 - p + p * exp m := rfl
    nlinarith [sq_nonneg (1 - p - p * exp m)]
  have rate_zero : rate 0 = 0 := by
    simp [rate_def, total_def]
  have gap_zero : gap 0 = 0 := by
    simp [gap_def, total_def]
  have gap_nonneg : ∀ m, 0 ≤ gap m := by
    intro m
    have continuous : Continuous gap :=
      continuous_iff_continuousAt.mpr fun x => (gap_rate x).continuousAt
    rcases le_total 0 m with up | down
    · have rises : MonotoneOn gap (Set.Ici 0) := by
        refine monotoneOn_of_deriv_nonneg (convex_Ici 0) continuous.continuousOn
          (fun x _ => (gap_rate x).differentiableAt.differentiableWithinAt)
          fun x inside => ?_
        rw [interior_Ici] at inside
        rw [(gap_rate x).deriv, ← rate_zero]
        exact rate_rises (le_of_lt inside)
      have := rises Set.self_mem_Ici up up
      rwa [gap_zero] at this
    · have falls : AntitoneOn gap (Set.Iic 0) := by
        refine antitoneOn_of_deriv_nonpos (convex_Iic 0) continuous.continuousOn
          (fun x _ => (gap_rate x).differentiableAt.differentiableWithinAt)
          fun x inside => ?_
        rw [interior_Iic] at inside
        rw [(gap_rate x).deriv, ← rate_zero]
        exact rate_rises (le_of_lt inside)
      have := falls down Set.self_mem_Iic down
      rwa [gap_zero] at this
  have key : total (-tilt) ≤ exp (p * -tilt + (-tilt) ^ 2 / 8) := by
    rw [← log_le_iff_le_exp (total_pos _)]
    have := gap_nonneg (-tilt)
    simp only [gap_def] at this
    linarith
  have shifted : (1 - p) * exp (tilt * p) + p * exp (-tilt * (1 - p))
      = exp (tilt * p) * total (-tilt) := by
    have joined : exp (-tilt * (1 - p)) = exp (tilt * p) * exp (-tilt) := by
      rw [← exp_add]
      congr 1
      ring
    rw [joined, total_def]
    ring
  rw [shifted]
  refine (mul_le_mul_of_nonneg_left key (exp_pos _).le).trans_eq ?_
  rw [← exp_add]
  congr 1
  ring

/-- **The Occam bound with training errors.** With chance at least `1 - δ`,
every rule's true error is at most its training error plus
`√((length ln 2 + ln (1 / δ)) / (2 sample_size))`. -/
theorem occam_bound_with_training_errors_for_prefix_free_descriptions
    {Examples Rules : Type*} [Fintype Examples] [DecidableEq Examples]
    [Fintype Rules]
    (chance : Examples → ℝ)
    (chance_nonneg : ∀ x, 0 ≤ chance x)
    (chances_add_to_one : ∑ x, chance x = 1)
    (is_wrong : Rules → Examples → Prop)
    [∀ rule, DecidablePred (is_wrong rule)]
    (description : Rules → List Bool)
    (no_description_starts_another : ∀ rule other,
      description rule <+: description other → rule = other)
    {sample_size : ℕ}
    (sample_size_pos : 0 < sample_size)
    {failure : ℝ}
    (failure_pos : 0 < failure)
    (failure_le_one : failure ≤ 1) :
    let true_error := fun rule =>
      ∑ x ∈ Finset.univ.filter (is_wrong rule), chance x
    let training_error := fun rule (sample : Fin sample_size → Examples) =>
      ((Finset.univ.filter fun i => is_wrong rule (sample i)).card : ℝ)
        / sample_size
    let allowance := fun rule =>
      √(((description rule).length * log 2 + log (1 / failure))
        / (2 * sample_size))
    let misleading_samples := Finset.univ.filter
      fun sample : Fin sample_size → Examples =>
        ∃ rule, training_error rule sample + allowance rule < true_error rule
    ∑ sample ∈ misleading_samples, ∏ i, chance (sample i) ≤ failure := by
  intro true_error training_error allowance misleading_samples
  classical
  have weight_nonneg : ∀ sample : Fin sample_size → Examples,
      0 ≤ ∏ i, chance (sample i) := fun sample =>
    Finset.prod_nonneg fun i _ => chance_nonneg _
  set misled := fun rule => Finset.univ.filter
    fun sample : Fin sample_size → Examples =>
      training_error rule sample + allowance rule < true_error rule
    with misled_def
  have covered : ∑ sample ∈ misleading_samples, ∏ i, chance (sample i)
      ≤ ∑ rule, ∑ sample ∈ misled rule, ∏ i, chance (sample i) := by
    have each : ∀ sample ∈ misleading_samples, ∏ i, chance (sample i)
        ≤ ∑ rule, if sample ∈ misled rule then ∏ i, chance (sample i) else 0 := by
      intro sample member
      obtain ⟨rule, bad⟩ := (Finset.mem_filter.mp member).2
      have inside : sample ∈ misled rule :=
        Finset.mem_filter.mpr ⟨Finset.mem_univ _, bad⟩
      refine le_trans ?_ (Finset.single_le_sum (fun other _ => ?_)
        (Finset.mem_univ rule))
      · rw [if_pos inside]
      · split
        · exact weight_nonneg _
        · exact le_rfl
    refine (Finset.sum_le_sum each).trans ?_
    rw [Finset.sum_comm]
    refine Finset.sum_le_sum fun rule _ => ?_
    rw [Finset.sum_ite_mem]
    exact Finset.sum_le_sum_of_subset_of_nonneg Finset.inter_subset_right
      fun sample _ _ => weight_nonneg sample
  have each_small : ∀ rule, ∑ sample ∈ misled rule, ∏ i, chance (sample i)
      ≤ failure * (1 / 2) ^ (description rule).length := by
    intro rule
    set error := true_error rule with error_def
    have error_nonneg : 0 ≤ error := Finset.sum_nonneg fun x _ => chance_nonneg x
    have error_le_one : error ≤ 1 := by
      rw [← chances_add_to_one]
      exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _)
        fun x _ _ => chance_nonneg x
    set paid := (description rule).length * log 2 + log (1 / failure) with paid_def
    have paid_nonneg : 0 ≤ paid := by
      have first : 0 ≤ (description rule).length * log 2 :=
        mul_nonneg (Nat.cast_nonneg _) (log_nonneg one_le_two)
      have second : 0 ≤ log (1 / failure) :=
        log_nonneg (by rw [le_div_iff₀ failure_pos, one_mul]; exact failure_le_one)
      linarith
    have size_pos : (0 : ℝ) < sample_size := by exact_mod_cast sample_size_pos
    set allowed := √(paid / (2 * sample_size)) with allowed_def
    have allowed_nonneg : 0 ≤ allowed := Real.sqrt_nonneg _
    have allowed_square : allowed ^ 2 = paid / (2 * sample_size) :=
      Real.sq_sqrt (div_nonneg paid_nonneg (by positivity))
    set tilt := 4 * allowed with tilt_def
    set mark := fun x => if is_wrong rule x then (1 : ℝ) else 0 with mark_def
    set factor := fun x => chance x * exp (tilt * (error - allowed - mark x))
      with factor_def
    -- On a misled sample the exponential is at least one.
    have bounded : ∀ sample ∈ misled rule,
        ∏ i, chance (sample i) ≤ ∏ i, factor (sample i) := by
      intro sample member
      have bad : training_error rule sample + allowed < error :=
        (Finset.mem_filter.mp member).2
      have counted : ∑ i, mark (sample i)
          = ((Finset.univ.filter fun i => is_wrong rule (sample i)).card : ℝ) := by
        simp only [mark_def, Finset.sum_boole]
      have exponent : 0 ≤ ∑ i, tilt * (error - allowed - mark (sample i)) := by
        rw [← Finset.mul_sum, Finset.sum_sub_distrib, counted, Finset.sum_const,
          Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
        refine mul_nonneg (by positivity) ?_
        have := (div_lt_iff₀ size_pos).mp
          (show ((Finset.univ.filter fun i => is_wrong rule (sample i)).card : ℝ)
            / sample_size < error - allowed by
              change training_error rule sample < error - allowed
              linarith)
        linarith
      rw [factor_def, Finset.prod_mul_distrib, ← exp_sum]
      exact le_mul_of_one_le_right (weight_nonneg sample) (one_le_exp exponent)
    have one_draw : ∑ x, factor x ≤ exp (tilt ^ 2 / 8 - tilt * allowed) := by
      have split : ∑ x, factor x
          = ((1 - error) * exp (tilt * error) + error * exp (-tilt * (1 - error)))
            * exp (-(tilt * allowed)) := by
        have each : ∀ x, factor x
            = chance x * (exp (tilt * error) * exp (-(tilt * allowed)))
              + (if is_wrong rule x then chance x else 0)
                * (exp (-tilt * (1 - error)) * exp (-(tilt * allowed))
                  - exp (tilt * error) * exp (-(tilt * allowed))) := by
          intro x
          simp only [factor_def, mark_def]
          split
          · have joined : exp (tilt * (error - allowed - 1))
                = exp (-tilt * (1 - error)) * exp (-(tilt * allowed)) := by
              rw [← exp_add]
              congr 1
              ring
            rw [joined]
            ring
          · have joined : exp (tilt * (error - allowed - 0))
                = exp (tilt * error) * exp (-(tilt * allowed)) := by
              rw [← exp_add]
              congr 1
              ring
            rw [joined]
            ring
        simp only [each, Finset.sum_add_distrib, ← Finset.sum_mul,
          chances_add_to_one, ← Finset.sum_filter]
        rw [show ∑ x ∈ Finset.univ.filter (is_wrong rule), chance x = error from rfl]
        ring
      rw [split, sub_eq_add_neg (tilt ^ 2 / 8), exp_add]
      exact mul_le_mul_of_nonneg_right
        (moment_of_a_centred_yes_or_no_is_at_most_the_bell error_nonneg
          error_le_one tilt) (exp_pos _).le
    have factor_nonneg : ∀ x, 0 ≤ factor x := fun x =>
      mul_nonneg (chance_nonneg x) (exp_pos _).le
    calc ∑ sample ∈ misled rule, ∏ i, chance (sample i)
        ≤ ∑ sample ∈ misled rule, ∏ i, factor (sample i) :=
          Finset.sum_le_sum bounded
      _ ≤ ∑ sample : Fin sample_size → Examples, ∏ i, factor (sample i) :=
          Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
            fun sample _ _ => Finset.prod_nonneg fun i _ => factor_nonneg _
      _ = (∑ x, factor x) ^ sample_size := by
          rw [← Fintype.piFinset_univ, Finset.sum_prod_piFinset, Finset.prod_const,
            Finset.card_univ, Fintype.card_fin]
      _ ≤ exp (tilt ^ 2 / 8 - tilt * allowed) ^ sample_size :=
          pow_le_pow_left₀ (Finset.sum_nonneg fun x _ => factor_nonneg x) one_draw _
      _ = failure * (1 / 2) ^ (description rule).length := by
          have size_ne : (sample_size : ℝ) ≠ 0 := size_pos.ne'
          have written : (sample_size : ℝ) * (tilt ^ 2 / 8 - tilt * allowed)
              = log failure + (description rule).length * log (1 / 2) := by
            have value : (sample_size : ℝ) * (tilt ^ 2 / 8 - tilt * allowed) = -paid := by
              have : tilt ^ 2 / 8 - tilt * allowed = -(2 * allowed ^ 2) := by
                rw [tilt_def]
                ring
              rw [this, allowed_square]
              field_simp
            rw [value, paid_def]
            simp only [one_div, log_inv]
            ring
          rw [← exp_nat_mul, written, exp_add, exp_log failure_pos, exp_nat_mul,
            exp_log (by norm_num : (0 : ℝ) < 1 / 2)]
  have kraft := the_kraft_sum_of_prefix_free_descriptions_is_at_most_one
    description no_description_starts_another
  calc ∑ sample ∈ misleading_samples, ∏ i, chance (sample i)
      ≤ ∑ rule, ∑ sample ∈ misled rule, ∏ i, chance (sample i) := covered
    _ ≤ ∑ rule, failure * (1 / 2) ^ (description rule).length :=
        Finset.sum_le_sum fun rule _ => each_small rule
    _ ≤ failure := by
        rw [← Finset.mul_sum]
        exact mul_le_of_le_one_right failure_pos.le kraft

/-! ### Predicting one label at a time -/

/-- The chance a next-label predictor gives to the string `rest` after it has
seen `seen`: the product of the chances of each label given those before. -/
def GET_CHANCE_OF_STRING {Labels : Type*}
    (predict : List Labels → Labels → ℝ) : List Labels → List Labels → ℝ
  | _, [] => 1
  | seen, label :: rest =>
    predict seen label * GET_CHANCE_OF_STRING predict (seen ++ [label]) rest

/-- **The chances of a next-label predictor add to one over all strings** of
any one length. -/
theorem chances_of_a_next_label_predictor_add_to_one_over_all_strings
    {Labels : Type*} [Fintype Labels]
    (predict : List Labels → Labels → ℝ)
    (next_chances_add_to_one : ∀ seen, ∑ label, predict seen label = 1)
    (length : ℕ)
    (seen : List Labels) :
    ∑ string : Fin length → Labels,
      GET_CHANCE_OF_STRING predict seen (List.ofFn string) = 1 := by
  induction length generalizing seen with
  | zero => simp [GET_CHANCE_OF_STRING]
  | succ length shorter =>
    rw [← (Fin.consEquiv fun _ : Fin (length + 1) => Labels).sum_comp,
      Fintype.sum_prod_type]
    simp only [Fin.consEquiv_apply, List.ofFn_succ, Fin.cons_zero, Fin.cons_succ,
      GET_CHANCE_OF_STRING, ← Finset.mul_sum, shorter, mul_one]
    exact next_chances_add_to_one seen

/-- Laplace's rule: after `seen` labels the next is a one with chance
`(ones + 1) / (seen + 2)`. -/
noncomputable def PREDICT_BY_LAPLACE (seen : List Bool) (label : Bool) : ℝ :=
  ((seen.count label : ℝ) + 1) / ((seen.length : ℝ) + 2)

/-- Laplace's chance of `rest` after `seen`, in factorials. -/
theorem laplaces_chance_after_some_labels_in_factorials
    (rest seen : List Bool) :
    GET_CHANCE_OF_STRING PREDICT_BY_LAPLACE seen rest
      * ((seen.count true).factorial * (seen.count false).factorial
        * (seen.length + rest.length + 1).factorial : ℝ)
    = ((seen.count true + rest.count true).factorial
        * (seen.count false + rest.count false).factorial
        * (seen.length + 1).factorial : ℝ) := by
  induction rest generalizing seen with
  | nil =>
    simp only [GET_CHANCE_OF_STRING, List.count_nil, add_zero, List.length_nil,
      one_mul]
  | cons label rest shorter =>
    have step := shorter (seen ++ [label])
    have longer : seen.length + (label :: rest).length + 1
        = (seen ++ [label]).length + rest.length + 1 := by
      simp only [List.length_cons, List.length_append, List.length_nil]
      omega
    have size : (seen ++ [label]).length = seen.length + 1 := by simp
    have next_total : ((seen ++ [label]).length + 1).factorial
        = (seen.length + 2) * (seen.length + 1).factorial := by
      rw [size, Nat.factorial_succ]
    have length_pos : (seen.length : ℝ) + 2 ≠ 0 := by positivity
    rw [GET_CHANCE_OF_STRING, longer, PREDICT_BY_LAPLACE]
    rw [next_total] at step
    push_cast at step ⊢
    cases label
    · have ones : (seen ++ [false]).count true = seen.count true := by simp
      have zeros : (seen ++ [false]).count false = seen.count false + 1 := by simp
      have rest_ones : (false :: rest).count true = rest.count true := by simp
      have rest_zeros : (false :: rest).count false = rest.count false + 1 := by simp
      rw [ones, zeros, Nat.factorial_succ (seen.count false)] at step
      rw [rest_ones, rest_zeros,
        show seen.count false + (rest.count false + 1)
          = seen.count false + 1 + rest.count false by omega]
      push_cast at step
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_eq_iff length_pos]
      linear_combination step
    · have ones : (seen ++ [true]).count true = seen.count true + 1 := by simp
      have zeros : (seen ++ [true]).count false = seen.count false := by simp
      have rest_ones : (true :: rest).count true = rest.count true + 1 := by simp
      have rest_zeros : (true :: rest).count false = rest.count false := by simp
      rw [ones, zeros, Nat.factorial_succ (seen.count true)] at step
      rw [rest_ones, rest_zeros,
        show seen.count true + (rest.count true + 1)
          = seen.count true + 1 + rest.count true by omega]
      push_cast at step
      rw [div_mul_eq_mul_div, div_mul_eq_mul_div, div_eq_iff length_pos]
      linear_combination step

/-- The ones and the zeros of a string make up its length. -/
theorem ones_and_zeros_add_to_the_length
    (string : List Bool) :
    string.count true + string.count false = string.length := by
  induction string with
  | nil => rfl
  | cons label rest shorter =>
    cases label <;> simp <;> omega

/-- **Laplace's rule gives a string of `n` labels with `k` ones the chance
`1 / ((n + 1) C(n, k))`.** -/
theorem laplaces_rule_gives_a_string_one_over_length_plus_one_times_choose
    (string : List Bool) :
    let chance := GET_CHANCE_OF_STRING PREDICT_BY_LAPLACE [] string
    let length := string.length
    let ones := string.count true
    chance = 1 / ((length + 1 : ℝ) * length.choose ones) := by
  intro chance length ones
  have formula := laplaces_chance_after_some_labels_in_factorials string []
  simp only [List.count_nil, List.length_nil, zero_add, Nat.factorial_zero,
    Nat.cast_one, one_mul, Nat.factorial_one, mul_one] at formula
  have zeros : string.count false = length - ones := by
    have := ones_and_zeros_add_to_the_length string
    omega
  have within : ones ≤ length := List.count_le_length
  have choose_form : (length.choose ones : ℝ) * ones.factorial
      * (length - ones).factorial = length.factorial := by
    exact_mod_cast Nat.choose_mul_factorial_mul_factorial within
  have choose_pos : (0 : ℝ) < length.choose ones := by
    exact_mod_cast Nat.choose_pos within
  rw [eq_div_iff (mul_ne_zero (by positivity) choose_pos.ne')]
  rw [zeros, Nat.factorial_succ] at formula
  push_cast at formula
  have factorial_ne : (length.factorial : ℝ) ≠ 0 := by
    exact_mod_cast length.factorial_ne_zero
  refine mul_right_cancel₀ factorial_ne ?_
  change chance * _ * _ = 1 * _
  have formula' : chance * ((length + 1 : ℝ) * length.factorial)
      = ones.factorial * (length - ones).factorial := formula
  linear_combination (length.choose ones : ℝ) * formula' + choose_form

/-- **The length of Laplace's rule** is `log₂ (n + 1) + log₂ C(n, k)` bits. -/
theorem code_length_of_laplaces_rule
    (string : List Bool) :
    let chance := GET_CHANCE_OF_STRING PREDICT_BY_LAPLACE [] string
    let length := string.length
    let ones := string.count true
    let bits := -logb 2 chance
    bits = logb 2 (length + 1) + logb 2 (length.choose ones) := by
  intro chance length ones bits
  have value : chance = 1 / ((length + 1 : ℝ) * length.choose ones) :=
    laplaces_rule_gives_a_string_one_over_length_plus_one_times_choose string
  have choose_pos : (0 : ℝ) < length.choose ones := by
    exact_mod_cast Nat.choose_pos (List.count_le_length (a := true) (l := string))
  change -logb 2 chance = _
  rw [value, one_div, logb_inv, neg_neg,
    logb_mul (by positivity) choose_pos.ne']

/-! ### Exactly how many inputs fold to one level -/

/-- One tent sends both `level / 2` and `1 - level / 2` to `level`, and
nothing else in the unit interval. -/
theorem tent_reaches_a_level_from_exactly_two_inputs
    {input level : ℝ}
    (input_in_unit : input ∈ Set.Icc (0 : ℝ) 1)
    (level_in_unit : level ∈ Set.Icc (0 : ℝ) 1) :
    APPLY_TENT input = level ↔ input = level / 2 ∨ input = 1 - level / 2 := by
  have left : ∀ x : ℝ, 0 ≤ x → x ≤ 1 / 2 → APPLY_TENT x = 2 * x :=
    fun x low high => tent_rises_left_of_the_fold low high
  have right : ∀ x : ℝ, 1 / 2 ≤ x → APPLY_TENT x = 2 - 2 * x :=
    fun x high => tent_falls_right_of_the_fold high
  obtain ⟨low, high⟩ := input_in_unit
  obtain ⟨level_low, level_high⟩ := level_in_unit
  constructor
  · intro reaches
    rcases le_total input (1 / 2) with first | second
    · rw [left input low first] at reaches
      exact Or.inl (by linarith)
    · rw [right input second] at reaches
      exact Or.inr (by linarith)
  · rintro (rfl | rfl)
    · rw [left _ (by linarith) (by linarith)]
      ring
    · rw [right _ (by linarith)]
      ring

/-- The inputs in the unit interval that `fold_count` tents send to `level`,
built backwards: each fold takes every input back to its two sources. -/
noncomputable def GET_INPUTS_THAT_FOLD_TO (level : ℝ) : ℕ → Finset ℝ
  | 0 => {level}
  | fold_count + 1 =>
    (GET_INPUTS_THAT_FOLD_TO level fold_count).image (fun y => y / 2)
      ∪ (GET_INPUTS_THAT_FOLD_TO level fold_count).image (fun y => 1 - y / 2)

/-- That set is exactly the inputs of the unit interval with that output. -/
theorem the_set_built_backwards_is_every_input_with_that_output
    {level : ℝ}
    (level_in_unit : level ∈ Set.Icc (0 : ℝ) 1)
    (fold_count : ℕ)
    (input : ℝ) :
    input ∈ GET_INPUTS_THAT_FOLD_TO level fold_count
      ↔ input ∈ Set.Icc (0 : ℝ) 1 ∧ APPLY_TENT^[fold_count] input = level := by
  induction fold_count generalizing input with
  | zero =>
    simp only [GET_INPUTS_THAT_FOLD_TO, Finset.mem_singleton,
      Function.iterate_zero, id_eq]
    exact ⟨fun same => ⟨same ▸ level_in_unit, same⟩, fun both => both.2⟩
  | succ fold_count earlier =>
    rw [GET_INPUTS_THAT_FOLD_TO, Finset.mem_union, Finset.mem_image,
      Finset.mem_image, Function.iterate_succ_apply]
    constructor
    · rintro (⟨y, member, rfl⟩ | ⟨y, member, rfl⟩)
      all_goals
        obtain ⟨y_in_unit, y_reaches⟩ := (earlier y).mp member
        have low := y_in_unit.1
        have high := y_in_unit.2
      · have source : y / 2 ∈ Set.Icc (0 : ℝ) 1 :=
          ⟨by linarith, by linarith⟩
        rw [(tent_reaches_a_level_from_exactly_two_inputs source y_in_unit).mpr
          (Or.inl rfl)]
        exact ⟨source, y_reaches⟩
      · have source : 1 - y / 2 ∈ Set.Icc (0 : ℝ) 1 :=
          ⟨by linarith, by linarith⟩
        rw [(tent_reaches_a_level_from_exactly_two_inputs source y_in_unit).mpr
          (Or.inr rfl)]
        exact ⟨source, y_reaches⟩
    · rintro ⟨in_unit, reaches⟩
      have image_in_unit : APPLY_TENT input ∈ Set.Icc (0 : ℝ) 1 :=
        tent_keeps_the_unit_interval in_unit.1 in_unit.2
      have member := (earlier _).mpr ⟨image_in_unit, reaches⟩
      rcases (tent_reaches_a_level_from_exactly_two_inputs in_unit
        image_in_unit).mp rfl with first | second
      · exact Or.inl ⟨_, member, first.symm⟩
      · exact Or.inr ⟨_, member, second.symm⟩

/-- One step back doubles the count, less one when `1` is in the set, because
`1` has a single source. -/
theorem one_fold_back_doubles_the_inputs_less_one_for_the_level_one
    {level : ℝ}
    (level_in_unit : level ∈ Set.Icc (0 : ℝ) 1)
    (fold_count : ℕ) :
    (GET_INPUTS_THAT_FOLD_TO level (fold_count + 1)).card
        + (if (1 : ℝ) ∈ GET_INPUTS_THAT_FOLD_TO level fold_count then 1 else 0)
      = 2 * (GET_INPUTS_THAT_FOLD_TO level fold_count).card := by
  set inputs := GET_INPUTS_THAT_FOLD_TO level fold_count with inputs_def
  have in_unit : ∀ y ∈ inputs, y ∈ Set.Icc (0 : ℝ) 1 := fun y member =>
    ((the_set_built_backwards_is_every_input_with_that_output level_in_unit
      fold_count y).mp member).1
  have lower_one_to_one : Function.Injective fun y : ℝ => y / 2 := by
    intro a b same
    have : a / 2 = b / 2 := same
    linarith
  have upper_one_to_one : Function.Injective fun y : ℝ => 1 - y / 2 := by
    intro a b same
    have : 1 - a / 2 = 1 - b / 2 := same
    linarith
  have overlap : inputs.image (fun y => y / 2) ∩ inputs.image (fun y => 1 - y / 2)
      = if (1 : ℝ) ∈ inputs then {1 / 2} else ∅ := by
    have both : ∀ x, x ∈ inputs.image (fun y => y / 2)
        ∩ inputs.image (fun y => 1 - y / 2) ↔ (1 : ℝ) ∈ inputs ∧ x = 1 / 2 := by
      intro x
      rw [Finset.mem_inter, Finset.mem_image, Finset.mem_image]
      constructor
      · rintro ⟨⟨a, a_in, rfl⟩, b, b_in, same⟩
        have a_one : a = 1 := by
          linarith [(in_unit a a_in).2, (in_unit b b_in).2]
        exact ⟨a_one ▸ a_in, by rw [a_one]⟩
      · rintro ⟨one_in, rfl⟩
        exact ⟨⟨1, one_in, rfl⟩, 1, one_in, by norm_num⟩
    ext x
    rw [both]
    split
    · rename_i one_in
      simp [one_in]
    · rename_i one_out
      simp [one_out]
  have count := Finset.card_union_add_card_inter
    (inputs.image (fun y => y / 2)) (inputs.image (fun y => 1 - y / 2))
  rw [Finset.card_image_of_injective _ lower_one_to_one,
    Finset.card_image_of_injective _ upper_one_to_one, overlap] at count
  rw [GET_INPUTS_THAT_FOLD_TO, ← inputs_def, two_mul, ← count]
  split <;> simp

/-- **Exactly `2 ^ L` inputs fold to a level strictly between 0 and 1.** -/
theorem exactly_two_to_the_folds_inputs_reach_a_level_between_zero_and_one
    {level : ℝ}
    (level_pos : 0 < level)
    (level_below_one : level < 1)
    (fold_count : ℕ) :
    let inputs := GET_INPUTS_THAT_FOLD_TO level fold_count
    inputs.card = 2 ^ fold_count := by
  intro inputs
  have level_in_unit : level ∈ Set.Icc (0 : ℝ) 1 := ⟨level_pos.le, level_below_one.le⟩
  have one_is_out : ∀ folds, (1 : ℝ) ∉ GET_INPUTS_THAT_FOLD_TO level folds := by
    intro folds member
    have reaches := ((the_set_built_backwards_is_every_input_with_that_output
      level_in_unit folds 1).mp member).2
    have tent_one : APPLY_TENT (1 : ℝ) = 0 := by
      have := tent_falls_right_of_the_fold (input := 1) (by norm_num)
      norm_num at this
      exact this
    have tent_zero : APPLY_TENT (0 : ℝ) = 0 := by
      have := tent_rises_left_of_the_fold (input := 0) le_rfl (by norm_num)
      norm_num at this
      exact this
    cases folds with
    | zero => exact level_below_one.ne' (by simpa using reaches)
    | succ folds =>
      rw [Function.iterate_succ_apply, tent_one,
        Function.iterate_fixed tent_zero] at reaches
      exact level_pos.ne reaches
  change (GET_INPUTS_THAT_FOLD_TO level fold_count).card = _
  induction fold_count with
  | zero => simp [GET_INPUTS_THAT_FOLD_TO]
  | succ fold_count earlier =>
    have step := one_fold_back_doubles_the_inputs_less_one_for_the_level_one
      level_in_unit fold_count
    rw [if_neg (one_is_out fold_count), add_zero, earlier] at step
    rw [step, pow_succ, mul_comm]

/-- **Exactly `2 ^ (L - 1) + 1` inputs fold to zero**, for `L` at least one. -/
theorem exactly_half_as_many_plus_one_inputs_fold_to_zero
    (folds_after_the_first : ℕ) :
    let inputs := GET_INPUTS_THAT_FOLD_TO 0 (folds_after_the_first + 1)
    inputs.card = 2 ^ folds_after_the_first + 1 := by
  intro inputs
  have zero_in_unit : (0 : ℝ) ∈ Set.Icc (0 : ℝ) 1 := ⟨le_rfl, zero_le_one⟩
  have one_is_in : ∀ folds, (1 : ℝ) ∈ GET_INPUTS_THAT_FOLD_TO 0 (folds + 1) := by
    intro folds
    refine (the_set_built_backwards_is_every_input_with_that_output
      zero_in_unit _ _).mpr ⟨⟨zero_le_one, le_rfl⟩, ?_⟩
    have tent_one : APPLY_TENT (1 : ℝ) = 0 := by
      have := tent_falls_right_of_the_fold (input := 1) (by norm_num)
      norm_num at this
      exact this
    have tent_zero : APPLY_TENT (0 : ℝ) = 0 := by
      have := tent_rises_left_of_the_fold (input := 0) le_rfl (by norm_num)
      norm_num at this
      exact this
    rw [Function.iterate_succ_apply, tent_one, Function.iterate_fixed tent_zero]
  change (GET_INPUTS_THAT_FOLD_TO 0 (folds_after_the_first + 1)).card = _
  induction folds_after_the_first with
  | zero =>
    have step := one_fold_back_doubles_the_inputs_less_one_for_the_level_one
      zero_in_unit 0
    have no_one : (1 : ℝ) ∉ GET_INPUTS_THAT_FOLD_TO 0 0 := by
      simp [GET_INPUTS_THAT_FOLD_TO]
    rw [if_neg no_one, add_zero] at step
    rw [step]
    simp [GET_INPUTS_THAT_FOLD_TO]
  | succ folds earlier =>
    have step := one_fold_back_doubles_the_inputs_less_one_for_the_level_one
      zero_in_unit (folds + 1)
    rw [if_pos (one_is_in folds), earlier] at step
    have doubled : 2 ^ (folds + 1) = 2 * 2 ^ folds := by rw [pow_succ, mul_comm]
    omega

end SquigglyLine
