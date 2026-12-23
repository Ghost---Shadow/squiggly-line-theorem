/-
# A one-head layer crosses a level at most `tokens - 1` times

## The argument, in plain English

The score of token `i` for a query number `q` is `steepness i × q + offset i`.
The head's output equals `level` exactly when
`Σ exp(offset i) × (value i - level) × exp(steepness i × q) = 0`, because the
softmax divides by a positive number. That is a sum of exponentials of `q`.

**A sum of `n` exponentials with different rates, not all with weight zero,
has at most `n - 1` zeros**
(`a_sum_of_exponentials_has_fewer_zeros_than_terms`). By induction on the
number of terms: divide by one exponential, which moves no zero, and take the
derivative, which removes that term. Between two zeros there is a zero of the
derivative (Rolle), so the sum has at most one zero more than its derivative.
This is Descartes' rule of signs for exponential sums, in its count of terms
form.

Tokens with the same steepness are gathered into one term first. If every
gathered weight is zero, the output equals the level for every query
(`a_one_head_layer_crosses_a_level_fewer_times_than_it_has_tokens`).
-/
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Data.Finset.Sort
import «fundamentals-attention».«attention-one-step-of-training».AttentionHeads

namespace SquigglyLine

open Real

/-- A sum of exponentials of one number. -/
noncomputable def GET_EXPONENTIAL_SUM
    (rates : Finset ℝ) (weight : ℝ → ℝ) (query : ℝ) : ℝ :=
  ∑ rate ∈ rates, weight rate * exp (rate * query)

/-- **A sum of exponentials has fewer zeros than terms**, unless every weight
is zero. -/
theorem a_sum_of_exponentials_has_fewer_zeros_than_terms
    (rates : Finset ℝ) (weight : ℝ → ℝ)
    (some_weight_is_not_zero : ∃ rate ∈ rates, weight rate ≠ 0)
    (zeros : Finset ℝ)
    (each_is_a_zero : ∀ query ∈ zeros, GET_EXPONENTIAL_SUM rates weight query = 0) :
    zeros.card < rates.card := by
  induction h : rates.card generalizing rates weight zeros with
  | zero =>
    obtain ⟨rate, rate_in, _⟩ := some_weight_is_not_zero
    rw [Finset.card_eq_zero] at h
    simp [h] at rate_in
  | succ term_count fewer_terms =>
    obtain ⟨dropped, dropped_in⟩ : rates.Nonempty := Finset.card_pos.mp (by omega)
    set rest := rates.erase dropped with rest_def
    have rest_card : rest.card = term_count := by
      rw [rest_def, Finset.card_erase_of_mem dropped_in, h]; omega
    -- divide by the dropped exponential
    set divided : ℝ → ℝ := fun query =>
      weight dropped + ∑ rate ∈ rest, weight rate * exp ((rate - dropped) * query)
      with divided_def
    have divided_times : ∀ query,
        GET_EXPONENTIAL_SUM rates weight query = exp (dropped * query) * divided query := by
      intro query
      unfold GET_EXPONENTIAL_SUM
      rw [← Finset.add_sum_erase _ _ dropped_in, ← rest_def, divided_def]
      simp only [mul_add, Finset.mul_sum]
      rw [mul_comm]
      congr 1
      refine Finset.sum_congr rfl fun rate _ => ?_
      rw [show rate * query = dropped * query + (rate - dropped) * query by ring, exp_add]
      ring
    have zeros_of_divided : ∀ query ∈ zeros, divided query = 0 := by
      intro query query_in
      have := each_is_a_zero query query_in
      rw [divided_times] at this
      exact (mul_eq_zero.mp this).resolve_left (exp_pos _).ne'
    by_cases rest_is_silent : ∀ rate ∈ rest, weight rate = 0
    · -- only the dropped term has weight, so there is no zero
      have dropped_weight : weight dropped ≠ 0 := by
        obtain ⟨rate, rate_in, not_zero⟩ := some_weight_is_not_zero
        by_cases same : rate = dropped
        · rwa [same] at not_zero
        · exact absurd (rest_is_silent rate (Finset.mem_erase.mpr ⟨same, rate_in⟩)) not_zero
      have no_zero : zeros = ∅ := by
        refine Finset.eq_empty_of_forall_notMem fun query query_in => ?_
        have := zeros_of_divided query query_in
        rw [divided_def] at this
        simp only at this
        rw [Finset.sum_eq_zero (fun rate rate_in => by rw [rest_is_silent rate rate_in, zero_mul]),
          add_zero] at this
        exact dropped_weight this
      simp [no_zero]
    · -- the derivative is a sum with one term fewer
      set new_rates := rest.image (fun rate => rate - dropped) with new_rates_def
      set new_weight : ℝ → ℝ := fun new_rate => weight (new_rate + dropped) * new_rate
        with new_weight_def
      have shift_injective : Set.InjOn (fun rate : ℝ => rate - dropped) rest :=
        fun _ _ _ _ same => sub_left_injective same
      have new_card : new_rates.card = term_count := by
        rw [new_rates_def, Finset.card_image_of_injOn shift_injective, rest_card]
      have derivative : ∀ query,
          HasDerivAt divided (GET_EXPONENTIAL_SUM new_rates new_weight query) query := by
        intro query
        have each : ∀ rate ∈ rest,
            HasDerivAt (fun q => weight rate * exp ((rate - dropped) * q))
              (weight rate * (exp ((rate - dropped) * query) * (rate - dropped))) query := by
          intro rate _
          have inner : HasDerivAt (fun q : ℝ => (rate - dropped) * q) (rate - dropped) query := by
            simpa using (hasDerivAt_id query).const_mul (rate - dropped)
          exact (inner.exp).const_mul _
        have total := (HasDerivAt.fun_sum each).const_add (weight dropped)
        have same_value :
            GET_EXPONENTIAL_SUM new_rates new_weight query
              = ∑ rate ∈ rest,
                  weight rate * (exp ((rate - dropped) * query) * (rate - dropped)) := by
          unfold GET_EXPONENTIAL_SUM
          rw [new_rates_def, Finset.sum_image shift_injective]
          refine Finset.sum_congr rfl fun rate _ => ?_
          simp only [new_weight_def, sub_add_cancel]
          ring
        rw [same_value]
        exact total
      have new_weight_not_silent : ∃ new_rate ∈ new_rates, new_weight new_rate ≠ 0 := by
        push Not at rest_is_silent
        obtain ⟨rate, rate_in, not_zero⟩ := rest_is_silent
        refine ⟨rate - dropped, Finset.mem_image_of_mem _ rate_in, ?_⟩
        simp only [new_weight_def, sub_add_cancel]
        exact mul_ne_zero not_zero (sub_ne_zero.mpr (Finset.ne_of_mem_erase rate_in))
      set derivative_zeros : Set ℝ :=
        {query | GET_EXPONENTIAL_SUM new_rates new_weight query = 0} with derivative_zeros_def
      have finite : derivative_zeros.Finite := by
        by_contra infinite
        obtain ⟨many, inside, many_card⟩ :=
          Set.Infinite.exists_subset_card_eq infinite term_count
        have := fewer_terms new_rates new_weight new_weight_not_silent many
          (fun query query_in => inside query_in) new_card
        omega
      have fewer := fewer_terms new_rates new_weight new_weight_not_silent finite.toFinset
        (fun query query_in => by simpa [derivative_zeros_def] using query_in) new_card
      have one_more : zeros.card ≤ finite.toFinset.card + 1 := by
        refine Finset.card_le_of_interleaved fun low low_in high high_in below _ => ?_
        have continuous : ContinuousOn divided (Set.Icc low high) :=
          fun query _ => (derivative query).continuousAt.continuousWithinAt
        obtain ⟨between, between_in, flat⟩ := exists_hasDerivAt_eq_zero below continuous
          (by rw [zeros_of_divided low low_in, zeros_of_divided high high_in])
          (fun query _ => derivative query)
        exact ⟨between, by simpa [derivative_zeros_def] using flat, between_in.1, between_in.2⟩
      omega

/-- **A one-head layer crosses a level fewer times than it has tokens.** The
score of token `i` for the query is `steepness i × query + offset i`. Unless
the output equals the level for every query, fewer queries than there are
tokens give the level. -/
theorem a_one_head_layer_crosses_a_level_fewer_times_than_it_has_tokens
    {Tokens : Type*} [Fintype Tokens] [Nonempty Tokens]
    (steepness offset values : Tokens → ℝ)
    (level : ℝ)
    (the_output_is_not_the_level_everywhere :
      ∃ query : ℝ, ATTEND (fun i => steepness i * query + offset i) values ≠ level)
    (crossings : Finset ℝ)
    (each_gives_the_level :
      ∀ query ∈ crossings, ATTEND (fun i => steepness i * query + offset i) values = level) :
    crossings.card < Fintype.card Tokens := by
  classical
  set rates := Finset.univ.image steepness with rates_def
  set weight : ℝ → ℝ := fun rate =>
    ∑ i ∈ Finset.univ.filter (fun i => steepness i = rate), exp (offset i) * (values i - level)
    with weight_def
  have level_iff : ∀ query : ℝ,
      ATTEND (fun i => steepness i * query + offset i) values = level
        ↔ GET_EXPONENTIAL_SUM rates weight query = 0 := by
    intro query
    set total := ∑ j, exp (steepness j * query + offset j) with total_def
    have total_pos : 0 < total :=
      Finset.sum_pos (fun j _ => exp_pos _) Finset.univ_nonempty
    have gathered :
        GET_EXPONENTIAL_SUM rates weight query
          = ∑ i, exp (steepness i * query + offset i) * values i - level * total := by
      have by_tokens :
          GET_EXPONENTIAL_SUM rates weight query
            = ∑ i, exp (steepness i * query + offset i) * (values i - level) := by
        unfold GET_EXPONENTIAL_SUM
        rw [← Finset.sum_fiberwise_of_maps_to (t := rates) (g := steepness)
          (fun i _ => Finset.mem_image_of_mem _ (Finset.mem_univ i))]
        refine Finset.sum_congr rfl fun rate _ => ?_
        rw [weight_def]
        simp only [Finset.sum_mul]
        refine Finset.sum_congr rfl fun i i_in => ?_
        rw [(Finset.mem_filter.mp i_in).2.symm, exp_add]
        ring
      rw [by_tokens, total_def, Finset.mul_sum, ← Finset.sum_sub_distrib]
      exact Finset.sum_congr rfl fun i _ => by ring
    have output :
        ATTEND (fun i => steepness i * query + offset i) values
          = (∑ i, exp (steepness i * query + offset i) * values i) / total := by
      simp only [ATTEND, APPLY_SOFTMAX, smul_eq_mul, Finset.sum_div]
      exact Finset.sum_congr rfl fun i _ => by rw [← total_def]; ring
    rw [output, gathered, div_eq_iff total_pos.ne', sub_eq_zero]
  have some_weight : ∃ rate ∈ rates, weight rate ≠ 0 := by
    by_contra silent
    push Not at silent
    obtain ⟨query, differs⟩ := the_output_is_not_the_level_everywhere
    refine differs ((level_iff query).mpr ?_)
    exact Finset.sum_eq_zero fun rate rate_in => by rw [silent rate rate_in, zero_mul]
  have fewer := a_sum_of_exponentials_has_fewer_zeros_than_terms rates weight some_weight
    crossings (fun query query_in => (level_iff query).mp (each_gives_the_level query query_in))
  exact lt_of_lt_of_le fewer (by simpa using Finset.card_image_le (s := Finset.univ) (f := steepness))

end SquigglyLine
