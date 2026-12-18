/-
Long context: putting less in, and carrying a state. The plain English is in
`book/connection-to-transformers/long-context-state/README.md`.

* **D3.** Stored tokens with the same value can be merged into one token whose
  weight is the sum of theirs, and an attention head's output does not change
  (`merging_tokens_with_the_same_value_keeps_the_output`,
  `two_tokens_with_the_same_value_merge_into_one`).
* **D2.** A summary loses nothing for an answer that depends only on what the
  summary keeps
  (`summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps`). A
  summary with fewer values than there are contexts gives two different
  contexts the same value
  (`two_contexts_get_the_same_summary_when_there_are_too_few_summaries`).
* **E1.** A memory cell that keeps a fraction of a difference over
  `step_count` steps has forget gates whose shortfalls from one add up to at
  most `log (1 / threshold)`
  (`remembering_a_difference_bounds_the_total_gate_shortfall`).
* **E2.** With a cache of the segment before, `layer_count` layers reach
  exactly the positions at most `layer_count` segments back
  (`carried_cache_reach_is_the_positions_at_most_layer_count_segments_back`).

Definitions of the file:

| Name                        | Meaning                                       |
|-----------------------------|-----------------------------------------------|
| `GET_MERGED_SCORE`          | the score of one token that stands for a group |
| `IS_ANSWERED_BY_SUMMARY`    | the answer is a function of the summary       |
| `FixedContext`              | a context of `context_length` tokens          |
| `REMEMBERS_A_FRACTION`      | a gap keeps at least `threshold` of its size  |
| `GET_SEGMENT_NUMBER`        | the segment a position is in                  |
| `GET_CARRIED_CACHE_PATTERN` | the positions a layer reads, with the cache   |

Around these are the supporting theorems: the weight and the shares of a merged
token, the counting of contexts against summaries, the constant-gate bounds
(`a_constant_gate_must_be_within_log_over_step_count_of_one`,
`a_constant_gate_must_be_at_least_the_root_of_the_threshold`,
`the_root_gate_remembers_exactly_the_threshold`,
`the_shortfall_of_the_root_gate_is_between_two_log_bounds`), and the reach of a
carried cache for one layer and for a stack. Statements name each quantity with
a `let`; hypotheses and exists/forall forms stay as they are.
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Card
import «connection-to-transformers».«positions-that-carry-over».LongContextBounds
import «fundamentals-attention».attention.Attention
import «fundamentals-skips-and-normalisation».«skips-and-normalisation».Residual

namespace SquigglyLine

open Real

/-! ## D3: merging tokens with the same value -/

section Merge

variable {Group Others Values : Type*} [Fintype Group] [Nonempty Group]
  [Fintype Others] [AddCommGroup Values] [Module ℝ Values]

/-- The score of the one token that stands for a group of tokens: the
logarithm of the sum of the `exp` of their scores, so that its weight
`exp (merged score)` is the sum of their weights.
Python: `log(sum(exp(score) for score in group_scores))`. -/
noncomputable def GET_MERGED_SCORE (group_scores : Group → ℝ) : ℝ :=
  log (∑ token, exp (group_scores token))

/-- The weight of the merged token is the sum of the weights of the group. -/
theorem merged_token_carries_the_weights_of_the_group
    (group_scores : Group → ℝ) :
    let merged_weight := exp (GET_MERGED_SCORE group_scores)
    let group_weights := ∑ token, exp (group_scores token)
    merged_weight = group_weights := by
  unfold_named_pieces
  have weights_are_positive : 0 < ∑ token, exp (group_scores token) :=
    Finset.sum_pos (fun token _ => exp_pos _) Finset.univ_nonempty
  exact exp_log weights_are_positive

/-- The two softmax denominators are the same number: the tokens of the group
and the one merged token weigh the same in total. -/
theorem merged_context_has_the_same_total
    (group_scores : Group → ℝ)
    (other_scores : Others → ℝ) :
    let total_before :=
      ∑ token, exp (Sum.elim group_scores other_scores token)
    let total_merged :=
      ∑ token, exp (Sum.elim (fun _ : Unit => GET_MERGED_SCORE group_scores)
        other_scores token)
    total_before = total_merged := by
  unfold_named_pieces
  have merged_weight := merged_token_carries_the_weights_of_the_group
    group_scores
  simp only [Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr,
    Finset.univ_unique, Finset.sum_singleton]
  rw [merged_weight]

/-- **The merged token gets the shares of the group.** The shares of the
tokens of the group, added up, equal the share of the merged token in the
context where the group is replaced by it. -/
theorem merged_token_gets_the_shares_of_the_group
    (group_scores : Group → ℝ)
    (other_scores : Others → ℝ) :
    let scores_before :=
      Sum.elim group_scores other_scores
    let scores_merged : TokensWithOneCopy Others → ℝ :=
      Sum.elim (fun _ => GET_MERGED_SCORE group_scores) other_scores
    let share_of_group  :=
      ∑ token, APPLY_SOFTMAX scores_before (Sum.inl token)
    let share_of_merged := APPLY_SOFTMAX scores_merged (Sum.inl ())
    share_of_group = share_of_merged := by
  unfold_named_pieces
  have same_total := merged_context_has_the_same_total group_scores
    other_scores
  have merged_weight := merged_token_carries_the_weights_of_the_group
    group_scores
  simp only [APPLY_SOFTMAX, ← Finset.sum_div]
  rw [same_total]
  congr 1
  simp only [Sum.elim_inl]
  exact merged_weight.symm

/-- **Merging tokens with the same value.** Some stored tokens carry the same
value `shared_value`, with any scores. Replace them by one token with that
value and the score `GET_MERGED_SCORE`, and keep the other tokens. One
attention head gives the same output on both. -/
theorem merging_tokens_with_the_same_value_keeps_the_output
    (group_scores : Group → ℝ)
    (shared_value : Values)
    (other_scores : Others → ℝ)
    (other_values : Others → Values) :
    let scores_before :=
      Sum.elim group_scores other_scores
    let values_before : Group ⊕ Others → Values :=
      Sum.elim (fun _ => shared_value) other_values
    let scores_merged : TokensWithOneCopy Others → ℝ :=
      Sum.elim (fun _ => GET_MERGED_SCORE group_scores) other_scores
    let values_merged : TokensWithOneCopy Others → Values :=
      Sum.elim (fun _ => shared_value) other_values
    let output_before := ATTEND scores_before values_before
    let output_merged := ATTEND scores_merged values_merged
    output_before = output_merged := by
  unfold_named_pieces
  have same_total := merged_context_has_the_same_total group_scores
    other_scores
  have same_share := merged_token_gets_the_shares_of_the_group group_scores
    other_scores
  simp only [ATTEND, Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr,
    Finset.univ_unique, Finset.sum_singleton, ← Finset.sum_smul]
  rw [same_share]
  congr 1
  refine Finset.sum_congr rfl fun other _ => ?_
  simp only [APPLY_SOFTMAX, Sum.elim_inr]
  rw [same_total]

/-- **Two stored tokens with the same value are one token that carries both
weights.** The case of a group of two. -/
theorem two_tokens_with_the_same_value_merge_into_one
    (first_score : ℝ)
    (second_score : ℝ)
    (shared_value : Values)
    (other_scores : Others → ℝ)
    (other_values : Others → Values) :
    let group_scores : Fin 2 → ℝ := ![first_score, second_score]
    let merged_score :=
      log (exp first_score + exp second_score)  -- its `exp` is the sum of the two `exp`
    let scores_before : Fin 2 ⊕ Others → ℝ :=
      Sum.elim group_scores other_scores
    let values_before : Fin 2 ⊕ Others → Values :=
      Sum.elim (fun _ => shared_value) other_values
    let scores_merged : TokensWithOneCopy Others → ℝ :=
      Sum.elim (fun _ => merged_score) other_scores
    let values_merged : TokensWithOneCopy Others → Values :=
      Sum.elim (fun _ => shared_value) other_values
    let output_before := ATTEND scores_before values_before
    let output_merged := ATTEND scores_merged values_merged
    output_before = output_merged := by
  intro group_scores merged_score scores_before values_before scores_merged
    values_merged
  have merged_is_the_group_score :
      GET_MERGED_SCORE group_scores = merged_score := by
    simp [GET_MERGED_SCORE, group_scores, merged_score, Fin.sum_univ_two]
  have key := merging_tokens_with_the_same_value_keeps_the_output
    group_scores shared_value other_scores other_values
  simp only [merged_is_the_group_score] at key
  exact key

end Merge

/-! ## D2: summaries -/

section Summary

variable {Contexts Summaries Answers : Type*}

/-- The answer depends on the context only through its summary: some `read`
from summaries to answers gives the answer of every context from its summary.
Python: `exists read: all(answer(c) == read(summarise(c)) for c in contexts)`.
-/
def IS_ANSWERED_BY_SUMMARY
    (summarise : Contexts → Summaries)
    (answer : Contexts → Answers) : Prop :=
  ∃ read : Summaries → Answers,
    ∀ context, answer context = read (summarise context)

/-- **A summary loses nothing when the answer depends only on what it keeps.**
The answer is a function of the summary exactly when no two contexts with the
same summary have different answers. -/
theorem summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps
    [Nonempty Answers]
    (summarise : Contexts → Summaries)
    (answer : Contexts → Answers) :
    let answered_by_summary := IS_ANSWERED_BY_SUMMARY summarise answer
    let no_confused_pair_differs := ∀ (context other_context : Contexts),
      summarise context = summarise other_context →
        answer context = answer other_context
    answered_by_summary ↔ no_confused_pair_differs := by
  unfold_named_pieces
  constructor
  · rintro ⟨read, answer_is_read⟩ context other_context same_summary
    rw [answer_is_read context, answer_is_read other_context, same_summary]
  · intro no_confused_pair_differs
    classical
    -- Read the answer of any context that has the summary; for a summary no
    -- context has, any answer.
    refine ⟨fun summary =>
      if has_context : ∃ context, summarise context = summary
      then answer has_context.choose else Classical.arbitrary Answers, ?_⟩
    intro context
    have has_context : ∃ other_context, summarise other_context
        = summarise context := ⟨context, rfl⟩
    simp only [has_context, dite_true]
    exact (no_confused_pair_differs _ _ has_context.choose_spec).symm

/-- Contexts of exactly `context_length` tokens: one token for each of the
positions 0, 1, ..., `context_length - 1`.
Python: `tuple[Token, ...]` of length `context_length`. -/
abbrev FixedContext (Token : Type*) (context_length : ℕ) :=
  Fin context_length → Token

section Counting

variable {Token Summary : Type*} [Fintype Token] [Fintype Summary]

/-- **Two contexts with the same summary.** There are
`card Token ^ context_length` contexts. If a summary takes fewer values than
that, two different contexts have the same summary. -/
theorem two_contexts_get_the_same_summary_when_there_are_too_few_summaries
    (context_length : ℕ)
    (summarise : FixedContext Token context_length → Summary)
    (too_few_summaries :
      Fintype.card Summary < Fintype.card Token ^ context_length) :
    let some_pair_is_confused := ∃ (context other_context :
        FixedContext Token context_length),
      context ≠ other_context ∧ summarise context = summarise other_context
    some_pair_is_confused := by
  unfold_named_pieces
  have context_count_is_a_power :
      Fintype.card (FixedContext Token context_length)
      = Fintype.card Token ^ context_length := by
    simp [FixedContext]
  exact Fintype.exists_ne_map_eq_of_card_lt summarise
    (by rw [context_count_is_a_power]; exact too_few_summaries)

/-- **A summary of `bit_count` bits.** If `2 ^ bit_count` is less than the
number of contexts, two different contexts have the same summary of
`bit_count` bits. -/
theorem two_contexts_get_the_same_summary_when_the_summary_is_too_short_in_bits
    (context_length : ℕ)
    (bit_count : ℕ)
    (summarise : FixedContext Token context_length → (Fin bit_count → Bool))
    (too_few_bits :
      2 ^ bit_count < Fintype.card Token ^ context_length) :
    let some_pair_is_confused := ∃ (context other_context :
        FixedContext Token context_length),
      context ≠ other_context ∧ summarise context = summarise other_context
    some_pair_is_confused := by
  unfold_named_pieces
  refine two_contexts_get_the_same_summary_when_there_are_too_few_summaries
    context_length summarise ?_
  simpa [Fintype.card_fun] using too_few_bits

end Counting

/-- **Contexts with the same summary cannot both be answered.** If the answers
of two contexts differ and the summary is the same, a reader of the summary is
wrong on at least one of them. -/
theorem confused_contexts_with_different_answers_cannot_both_be_answered
    (summarise : Contexts → Summaries)
    (answer : Contexts → Answers)
    (read : Summaries → Answers)
    {context : Contexts}
    {other_context : Contexts}
    (same_summary : summarise context = summarise other_context)
    (different_answers : answer context ≠ answer other_context) :
    let right_on_context := answer context = read (summarise context)
    let right_on_other   :=
      answer other_context = read (summarise other_context)
    ¬ (right_on_context ∧ right_on_other) := by
  unfold_named_pieces
  rintro ⟨right_on_context, right_on_other⟩
  exact different_answers
    (right_on_context.trans (by rw [same_summary]) |>.trans
      right_on_other.symm)

/-- **At most one context for each summary can be recovered.** Whatever
`read` does with the summaries, the contexts that it gets back from their own
summary are no more than the summaries there are. -/
theorem at_most_one_context_per_summary_can_be_recovered
    [Fintype Contexts] [Fintype Summaries] [DecidableEq Contexts]
    (summarise : Contexts → Summaries)
    (read : Summaries → Contexts) :
    let recovered := Finset.univ.filter fun context =>
      read (summarise context) = context
    let recovered_count := recovered.card
    let summary_count   := Fintype.card Summaries  -- `summarise` sends the recovered contexts to different summaries
    recovered_count ≤ summary_count := by
  unfold_named_pieces
  classical
  refine Finset.card_le_card_of_injOn summarise (fun _ _ => Finset.mem_univ _)
    ?_
  intro context context_in other_context other_context_in same_summary
  have context_recovered := (Finset.mem_filter.mp context_in).2
  have other_recovered := (Finset.mem_filter.mp other_context_in).2
  rw [← context_recovered, ← other_recovered]
  exact congrArg read same_summary

end Summary

/-! ## E1: gates and remembering -/

section Gates

/-- The gap after `step_count` steps is at least `threshold` times the gap at
the start: the cell remembers a fraction `threshold` of the difference. -/
def REMEMBERS_A_FRACTION
    (threshold : ℝ)
    (start_gap : ℝ)
    (end_gap : ℝ) : Prop :=
  threshold * |start_gap| ≤ |end_gap|

/-- **Remembering needs the gates to be nearly open.** Two memories differ and
after `step_count` steps their difference is still at least `threshold` times
what it was. Then the forget gates, each short of 1 by `1 - gate`, are short
by at most `log (1 / threshold)` in all. The gates are any numbers that are not
negative, and may be different at every step. -/
theorem remembering_a_difference_bounds_the_total_gate_shortfall
    (forget_gates : ℕ → ℝ)
    (input_gates : ℕ → ℝ)
    (candidates : ℕ → ℝ)
    (step_count : ℕ)
    {threshold : ℝ}
    (threshold_is_positive : 0 < threshold)
    (forget_gates_are_not_negative : ∀ step, 0 ≤ forget_gates step)
    {cell : ℝ}
    {other_cell : ℝ}
    (memories_differ : cell ≠ other_cell)
    (remembered : REMEMBERS_A_FRACTION threshold (cell - other_cell)
      (RUN_CELL forget_gates input_gates candidates step_count cell
        - RUN_CELL forget_gates input_gates candidates step_count
            other_cell)) :
    let total_shortfall := ∑ step ∈ Finset.range step_count,
      (1 - forget_gates step)
    let allowed_shortfall := log (1 / threshold)  -- the gates multiply to at least `threshold`; take logarithms
    total_shortfall ≤ allowed_shortfall := by
  unfold_named_pieces
  have gap_is_the_product := memory_gap_after_many_steps_is_product_of_gates
    forget_gates input_gates candidates step_count cell other_cell
  simp only at gap_is_the_product
  unfold REMEMBERS_A_FRACTION at remembered
  rw [gap_is_the_product] at remembered
  have gates_product_is_not_negative :
      0 ≤ ∏ step ∈ Finset.range step_count, forget_gates step :=
    Finset.prod_nonneg fun step _ => forget_gates_are_not_negative step
  have gap_is_positive : 0 < |cell - other_cell| :=
    abs_pos.mpr (sub_ne_zero.mpr memories_differ)
  rw [abs_mul, abs_of_nonneg gates_product_is_not_negative] at remembered
  have product_is_at_least_threshold :
      threshold ≤ ∏ step ∈ Finset.range step_count, forget_gates step :=
    le_of_mul_le_mul_right remembered gap_is_positive
  have product_is_positive :
      0 < ∏ step ∈ Finset.range step_count, forget_gates step :=
    lt_of_lt_of_le threshold_is_positive product_is_at_least_threshold
  have gates_are_positive : ∀ step ∈ Finset.range step_count,
      0 < forget_gates step := fun step step_in =>
    lt_of_le_of_ne (forget_gates_are_not_negative step)
      (Finset.prod_ne_zero_iff.mp product_is_positive.ne' step step_in).symm
  -- Shortfall of one gate is at most minus its logarithm; the logarithms add.
  have shortfall_is_at_most_minus_log : ∀ step ∈ Finset.range step_count,
      1 - forget_gates step ≤ -log (forget_gates step) :=
    fun step step_in => by
    have := log_le_sub_one_of_pos (gates_are_positive step step_in)
    linarith
  have logs_add_up :
      log (∏ step ∈ Finset.range step_count, forget_gates step)
        = ∑ step ∈ Finset.range step_count, log (forget_gates step) :=
    log_prod fun step step_in => (gates_are_positive step step_in).ne'
  have log_threshold_is_at_most :
      log threshold
        ≤ log (∏ step ∈ Finset.range step_count, forget_gates step) :=
    log_le_log threshold_is_positive product_is_at_least_threshold
  calc ∑ step ∈ Finset.range step_count, (1 - forget_gates step)
      ≤ ∑ step ∈ Finset.range step_count, -log (forget_gates step) :=
        Finset.sum_le_sum shortfall_is_at_most_minus_log
    _ = -log (∏ step ∈ Finset.range step_count, forget_gates step) := by
        rw [logs_add_up, Finset.sum_neg_distrib]
    _ ≤ -log threshold := by linarith
    _ = log (1 / threshold) := by rw [one_div, log_inv]

/-- **A constant gate.** If every forget gate is the same number `gate`, the
gate is short of 1 by at most `log (1 / threshold) / step_count`. -/
theorem a_constant_gate_must_be_within_log_over_step_count_of_one
    (gate : ℝ)
    (input_gates : ℕ → ℝ)
    (candidates : ℕ → ℝ)
    {step_count : ℕ}
    (step_count_is_positive : 0 < step_count)
    {threshold : ℝ}
    (threshold_is_positive : 0 < threshold)
    (gate_is_not_negative : 0 ≤ gate)
    {cell : ℝ}
    {other_cell : ℝ}
    (memories_differ : cell ≠ other_cell)
    (remembered : REMEMBERS_A_FRACTION threshold (cell - other_cell)
      (RUN_CELL (fun _ => gate) input_gates candidates step_count cell
        - RUN_CELL (fun _ => gate) input_gates candidates step_count
            other_cell)) :
    let shortfall := 1 - gate
    let allowed_shortfall := log (1 / threshold) / step_count  -- the total bound, shared evenly by the steps
    shortfall ≤ allowed_shortfall := by
  unfold_named_pieces
  have total := remembering_a_difference_bounds_the_total_gate_shortfall
    (fun _ => gate) input_gates candidates step_count threshold_is_positive
    (fun _ => gate_is_not_negative) memories_differ remembered
  simp only [Finset.sum_const, Finset.card_range, nsmul_eq_mul] at total
  have step_count_real : (0 : ℝ) < step_count := by exact_mod_cast
    step_count_is_positive
  rw [le_div_iff₀ step_count_real]
  linarith

/-- **A constant gate is at least the root of the threshold.** With every
forget gate the same number `gate`, remembering a fraction `threshold` over
`step_count` steps needs `threshold ^ (1 / step_count) ≤ gate`. -/
theorem a_constant_gate_must_be_at_least_the_root_of_the_threshold
    (gate : ℝ)
    (input_gates : ℕ → ℝ)
    (candidates : ℕ → ℝ)
    {step_count : ℕ}
    (step_count_is_positive : 0 < step_count)
    {threshold : ℝ}
    (threshold_is_positive : 0 < threshold)
    (gate_is_not_negative : 0 ≤ gate)
    {cell : ℝ}
    {other_cell : ℝ}
    (memories_differ : cell ≠ other_cell)
    (remembered : REMEMBERS_A_FRACTION threshold (cell - other_cell)
      (RUN_CELL (fun _ => gate) input_gates candidates step_count cell
        - RUN_CELL (fun _ => gate) input_gates candidates step_count
            other_cell)) :
    let smallest_gate := threshold ^ (1 / (step_count : ℝ))  -- gives exactly `threshold` after `step_count` steps
    smallest_gate ≤ gate := by
  unfold_named_pieces
  have gap_is_the_product := memory_gap_after_many_steps_is_product_of_gates
    (fun _ => gate) input_gates candidates step_count cell other_cell
  simp only [Finset.prod_const, Finset.card_range] at gap_is_the_product
  unfold REMEMBERS_A_FRACTION at remembered
  rw [gap_is_the_product, abs_mul,
    abs_of_nonneg (pow_nonneg gate_is_not_negative _)] at remembered
  have gap_is_positive : 0 < |cell - other_cell| :=
    abs_pos.mpr (sub_ne_zero.mpr memories_differ)
  have power_is_at_least_threshold : threshold ≤ gate ^ step_count :=
    le_of_mul_le_mul_right remembered gap_is_positive
  have step_count_ne_zero : step_count ≠ 0 := step_count_is_positive.ne'
  calc threshold ^ (1 / (step_count : ℝ))
      ≤ (gate ^ step_count) ^ (1 / (step_count : ℝ)) :=
        rpow_le_rpow threshold_is_positive.le power_is_at_least_threshold
          (by positivity)
    _ = gate := by
        rw [one_div]
        exact pow_rpow_inv_natCast gate_is_not_negative step_count_ne_zero

/-- **The root is exactly enough.** With the forget gate
`threshold ^ (1 / step_count)` at every step, the difference between two
memories after `step_count` steps is exactly `threshold` times what it was.
So no gate below the root remembers, and the bound above cannot be improved. -/
theorem the_root_gate_remembers_exactly_the_threshold
    (input_gates : ℕ → ℝ)
    (candidates : ℕ → ℝ)
    {step_count : ℕ}
    (step_count_is_positive : 0 < step_count)
    {threshold : ℝ}
    (threshold_is_positive : 0 < threshold)
    (cell : ℝ)
    (other_cell : ℝ) :
    let root_gate := threshold ^ (1 / (step_count : ℝ))
    let end_gap :=
      RUN_CELL (fun _ => root_gate) input_gates candidates step_count cell
        - RUN_CELL (fun _ => root_gate) input_gates candidates step_count
            other_cell
    let start_gap := cell - other_cell
    let kept_gap  := threshold * start_gap  -- the fraction `threshold` of the start gap
    end_gap = kept_gap := by
  unfold_named_pieces
  rw [memory_gap_after_many_steps_is_product_of_gates]
  simp only [Finset.prod_const, Finset.card_range]
  rw [one_div, rpow_inv_natCast_pow threshold_is_positive.le
    step_count_is_positive.ne']

/-- **What "about `1 / step_count`" means.** With `bound = log (1 / threshold)`
and a threshold of at most 1, the shortfall of the root gate lies between
`bound / (step_count + bound)` and `bound / step_count`. -/
theorem the_shortfall_of_the_root_gate_is_between_two_log_bounds
    {step_count : ℕ}
    (step_count_is_positive : 0 < step_count)
    {threshold : ℝ}
    (threshold_is_positive : 0 < threshold)
    (threshold_is_at_most_one : threshold ≤ 1) :
    let bound := log (1 / threshold)
    let shortfall := 1 - threshold ^ (1 / (step_count : ℝ))
    let lower_limit := bound / (step_count + bound)
    let upper_limit := bound / step_count
    let above_lower_limit := lower_limit ≤ shortfall
    let below_upper_limit := shortfall ≤ upper_limit
    above_lower_limit ∧ below_upper_limit := by
  unfold_named_pieces
  have step_count_real : (0 : ℝ) < step_count := by exact_mod_cast
    step_count_is_positive
  have bound_is_not_negative : 0 ≤ log (1 / threshold) := by
    apply log_nonneg
    rw [le_div_iff₀ threshold_is_positive]
    linarith
  -- The root is `exp (-bound / step_count)`.
  have root_is_an_exponential :
      threshold ^ (1 / (step_count : ℝ))
        = exp (-(log (1 / threshold) / step_count)) := by
    rw [rpow_def_of_pos threshold_is_positive]
    congr 1
    simp only [one_div, log_inv]
    ring
  rw [root_is_an_exponential]
  set ratio := log (1 / threshold) / step_count with ratio_def
  have ratio_is_not_negative : 0 ≤ ratio := div_nonneg bound_is_not_negative
    step_count_real.le
  constructor
  · -- `exp x ≥ 1 + x` gives `exp (-x) ≤ 1 / (1 + x)`.
    have exp_is_big : 1 + ratio ≤ exp ratio := by
      linarith [add_one_le_exp ratio]
    have exp_neg_is_small : exp (-ratio) ≤ 1 / (1 + ratio) := by
      rw [exp_neg, one_div]
      exact inv_anti₀ (by linarith) exp_is_big
    have lower_is_ratio :
        log (1 / threshold) / (step_count + log (1 / threshold))
          = ratio / (1 + ratio) := by
      rw [ratio_def]
      field_simp
    rw [lower_is_ratio]
    have : ratio / (1 + ratio) = 1 - 1 / (1 + ratio) := by
      field_simp
      ring
    rw [this]
    linarith
  · have := add_one_le_exp (-ratio)
    linarith

end Gates

/-! ## E2: a cache carried between segments -/

section Segments

/-- The number of the segment a position is in, when segments have
`segment_length` positions: 0 for the first segment, and so on.
Python: `position // segment_length`. -/
def GET_SEGMENT_NUMBER
    (segment_length : ℕ)
    (position : ℕ) : ℕ :=
  position / segment_length

/-- What a layer reads when the states of the segment before are carried
along: every position from the start of the previous segment up to the
position itself. In the first segment, the positions from 0.
Python: `range(segment_length * max(segment_number - 1, 0), position + 1)`. -/
def GET_CARRIED_CACHE_PATTERN
    (segment_length : ℕ)
    (position : ℕ) : Finset ℕ :=
  Finset.Icc (segment_length * (GET_SEGMENT_NUMBER segment_length position - 1))
    position

/-- **One layer.** A position is read when it is not later than the query and
its segment is the query's or the one before. -/
theorem position_is_read_when_it_is_earlier_and_at_most_one_segment_back
    {segment_length : ℕ}
    (segment_length_is_positive : 0 < segment_length)
    (query : ℕ)
    (other : ℕ) :
    let query_segment := GET_SEGMENT_NUMBER segment_length query
    let other_segment := GET_SEGMENT_NUMBER segment_length other
    let is_read := other ∈ GET_CARRIED_CACHE_PATTERN segment_length query
    let is_not_later := other ≤ query
    let is_near      := query_segment ≤ other_segment + 1  -- the query is at most one segment after
    let is_earlier_and_near := is_not_later ∧ is_near
    is_read ↔ is_earlier_and_near := by
  unfold_named_pieces
  simp only [GET_CARRIED_CACHE_PATTERN, GET_SEGMENT_NUMBER, Finset.mem_Icc]
  constructor
  · rintro ⟨start_le_other, other_le_query⟩
    refine ⟨other_le_query, ?_⟩
    have : query / segment_length - 1 ≤ other / segment_length :=
      (Nat.le_div_iff_mul_le segment_length_is_positive).mpr
        (by rw [mul_comm]; exact start_le_other)
    omega
  · rintro ⟨other_le_query, near⟩
    refine ⟨?_, other_le_query⟩
    have : query / segment_length - 1 ≤ other / segment_length := by
      have := Nat.zero_le (other / segment_length)
      omega
    calc segment_length * (query / segment_length - 1)
        ≤ segment_length * (other / segment_length) :=
          Nat.mul_le_mul_left _ this
      _ ≤ other := Nat.mul_div_le other segment_length

/-- **The reach of a carried cache.** After `layer_count + 1` layers, each
reading `GET_CARRIED_CACHE_PATTERN`, a position is reached exactly when it is
not later than the query and is at most `layer_count + 1` segments back. -/
theorem carried_cache_reach_is_the_positions_at_most_layer_count_segments_back
    {segment_length : ℕ}
    (segment_length_is_positive : 0 < segment_length)
    (layer_count : ℕ)
    (query : ℕ)
    (other : ℕ) :
    let reads := fun _ : ℕ => GET_CARRIED_CACHE_PATTERN segment_length
    let query_segment := GET_SEGMENT_NUMBER segment_length query
    let other_segment := GET_SEGMENT_NUMBER segment_length other
    let is_reached :=
      other ∈ GET_REACHED_POSITIONS reads (layer_count + 1) query
    let is_not_later := other ≤ query
    let is_near :=
      query_segment ≤ other_segment + (layer_count + 1)  -- at most `layer_count + 1` segments back
    let is_earlier_and_near := is_not_later ∧ is_near
    is_reached ↔ is_earlier_and_near := by
  unfold_named_pieces
  simp only [GET_SEGMENT_NUMBER]  -- the segment number is a division
  induction layer_count generalizing query with
  | zero =>
    rw [reached_after_one_more_layer]
    have one_layer : other ∈ GET_CARRIED_CACHE_PATTERN segment_length query
        ↔ other ≤ query
          ∧ query / segment_length ≤ other / segment_length + 1 :=
      position_is_read_when_it_is_earlier_and_at_most_one_segment_back
        segment_length_is_positive query other
    simp only [GET_REACHED_POSITIONS, Finset.mem_singleton] at *
    constructor
    · rintro (rfl | ⟨read, read_in, rfl⟩)
      · exact ⟨le_rfl, by omega⟩
      · exact one_layer.mp read_in
    · intro near
      exact Or.inr ⟨other, one_layer.mpr near, rfl⟩
  | succ layer_count earlier =>
    rw [reached_after_one_more_layer]
    simp only [earlier]
    constructor
    · rintro (⟨other_le, near⟩ | ⟨read, read_in, other_le, near⟩)
      · exact ⟨other_le, by omega⟩
      · have read_near : read ≤ query
            ∧ query / segment_length ≤ read / segment_length + 1 :=
          (position_is_read_when_it_is_earlier_and_at_most_one_segment_back
            segment_length_is_positive query read).mp read_in
        exact ⟨other_le.trans read_near.1, by omega⟩
    · rintro ⟨other_le, near⟩
      by_cases close : query / segment_length
          ≤ other / segment_length + (layer_count + 1)
      · exact Or.inl ⟨other_le, close⟩
      · -- Go through the start of the previous segment.
        right
        by_cases other_is_read : other ∈ GET_CARRIED_CACHE_PATTERN
            segment_length query
        · refine ⟨other, other_is_read, le_rfl, by omega⟩
        · have start_is_read :
              segment_length * (query / segment_length - 1)
                ∈ GET_CARRIED_CACHE_PATTERN segment_length query := by
            simp only [GET_CARRIED_CACHE_PATTERN, GET_SEGMENT_NUMBER,
              Finset.mem_Icc, le_refl, true_and]
            calc segment_length * (query / segment_length - 1)
                ≤ segment_length * (query / segment_length) :=
                  Nat.mul_le_mul_left _ (Nat.sub_le _ _)
              _ ≤ query := Nat.mul_div_le query segment_length
          refine ⟨segment_length * (query / segment_length - 1),
            start_is_read, ?_, ?_⟩
          · simp only [GET_CARRIED_CACHE_PATTERN, GET_SEGMENT_NUMBER,
              Finset.mem_Icc, not_and, not_le] at other_is_read
            by_contra later
            have query_is_before := other_is_read (by omega)
            omega
          · rw [Nat.mul_div_cancel_left _ segment_length_is_positive]
            have := Nat.zero_le (other / segment_length)
            have := Nat.zero_le (query / segment_length)
            omega

/-- **Everything within `layer_count * segment_length` is reached.** -/
theorem carried_cache_reaches_everything_within_layer_count_times_segment_length
    {segment_length : ℕ}
    (segment_length_is_positive : 0 < segment_length)
    {layer_count : ℕ}
    (layer_count_is_positive : 0 < layer_count)
    {query : ℕ}
    {other : ℕ}
    (other_is_not_later : other ≤ query)
    (other_is_near : query - other ≤ layer_count * segment_length) :
    let reads := fun _ : ℕ => GET_CARRIED_CACHE_PATTERN segment_length
    let is_reached := other ∈ GET_REACHED_POSITIONS reads layer_count query
    is_reached := by
  intro reads is_reached
  obtain ⟨steps, rfl⟩ : ∃ steps, layer_count = steps + 1 :=
    ⟨layer_count - 1, by omega⟩
  refine (carried_cache_reach_is_the_positions_at_most_layer_count_segments_back
    segment_length_is_positive steps query other).mpr
    ⟨other_is_not_later, ?_⟩
  simp only [GET_SEGMENT_NUMBER]
  have : query ≤ other + (steps + 1) * segment_length := by omega
  calc query / segment_length
      ≤ (other + (steps + 1) * segment_length) / segment_length :=
        Nat.div_le_div_right this
    _ = other / segment_length + (steps + 1) := by
        rw [Nat.add_mul_div_right _ _ segment_length_is_positive]

/-- **Nothing further than `layer_count + 1` segments back is reached.** -/
theorem carried_cache_reach_is_less_than_layer_count_plus_one_segments
    {segment_length : ℕ}
    (segment_length_is_positive : 0 < segment_length)
    {layer_count : ℕ}
    (layer_count_is_positive : 0 < layer_count)
    {query : ℕ}
    {other : ℕ}
    (other_is_reached : other ∈ GET_REACHED_POSITIONS
      (fun _ : ℕ => GET_CARRIED_CACHE_PATTERN segment_length) layer_count
      query) :
    let is_not_later := other ≤ query
    let is_near := query - other < (layer_count + 1) * segment_length
    is_not_later ∧ is_near := by
  unfold_named_pieces
  obtain ⟨steps, rfl⟩ : ∃ steps, layer_count = steps + 1 :=
    ⟨layer_count - 1, by omega⟩
  obtain ⟨other_is_not_later, near⟩ :=
    (carried_cache_reach_is_the_positions_at_most_layer_count_segments_back
      segment_length_is_positive steps query other).mp other_is_reached
  refine ⟨other_is_not_later, ?_⟩
  simp only [GET_SEGMENT_NUMBER] at near
  have query_lt : query < (query / segment_length + 1) * segment_length := by
    have := Nat.lt_div_mul_add (a := query) segment_length_is_positive
    rw [add_mul, one_mul]
    nlinarith [Nat.div_mul_le_self query segment_length]
  have other_ge : (other / segment_length) * segment_length ≤ other :=
    Nat.div_mul_le_self other segment_length
  have next_segment_is_further : (query / segment_length + 1) * segment_length
      ≤ (other / segment_length + (steps + 1) + 1) * segment_length :=
    Nat.mul_le_mul_right _ (by omega)
  have expand : (other / segment_length + (steps + 1) + 1) * segment_length
      = (other / segment_length) * segment_length
        + (steps + 1 + 1) * segment_length := by ring
  have query_is_before : query < other + (steps + 1 + 1) * segment_length := by
    linarith
  omega

/-- **What the reach means for the output.** After `layer_count` layers with
the previous segment carried along, the output at `query` does not change when
the input is changed at any position that is later than the query or more
than `layer_count` segments back. -/
theorem carried_cache_stack_reads_only_its_reach
    {Value : Type*} [AddCommGroup Value] [Module ℝ Value]
    {segment_length : ℕ}
    (segment_length_is_positive : 0 < segment_length)
    (scores : ℕ → Value → Value → ℝ)
    (values : ℕ → Value → Value)
    (layer_count : ℕ)
    (layer_count_is_positive : 0 < layer_count)
    (query : ℕ)
    (inputs : TokenSequence Value)
    (other_inputs : TokenSequence Value)
    (inputs_agree_on_the_reach : ∀ other, other ≤ query →
      query / segment_length ≤ other / segment_length + layer_count →
        inputs other = other_inputs other) :
    let reads := fun _ : ℕ => GET_CARRIED_CACHE_PATTERN segment_length
    let stack := RUN_MASKED_STACK scores values reads layer_count
    let output        := stack inputs query
    let other_output  := stack other_inputs query
    output = other_output := by
  intro reads stack output other_output
  obtain ⟨steps, rfl⟩ : ∃ steps, layer_count = steps + 1 :=
    ⟨layer_count - 1, by omega⟩
  refine masked_stack_reads_only_its_reach scores values reads (steps + 1)
    query inputs other_inputs fun other other_in => ?_
  obtain ⟨other_is_not_later, near⟩ :=
    (carried_cache_reach_is_the_positions_at_most_layer_count_segments_back
      segment_length_is_positive steps query other).mp other_in
  exact inputs_agree_on_the_reach other other_is_not_later near

end Segments

end SquigglyLine
