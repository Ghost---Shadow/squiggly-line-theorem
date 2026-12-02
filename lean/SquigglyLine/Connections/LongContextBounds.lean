/-
Long context: five bounds, with the plain English in
`docs/connections/long-context-bounds.md`.

* **F1.** A token repeated `k` times gets, all copies together, the share of one
  copy with `log k` added to its score
  (`repeated_token_gets_the_share_of_one_copy_with_log_added`), and the head's
  output is the same (`repeated_token_gives_the_output_of_one_copy_with_log_added`).
* **A2.** With a penalty on distance, the tokens further than `distance_limit`
  steps get a share that falls geometrically
  (`far_tokens_get_a_share_that_falls_geometrically`), so reading only the near
  tokens is close to reading all (`reading_only_near_tokens_is_close_to_reading_all`).
* **A1.** A layer whose scores read only the gap gives the same outputs when every
  position is shifted (`relative_attention_layer_does_not_change_under_a_shift`).
* **B3.** With a global token, a position is in the reach of any other after two
  layers (`global_token_reaches_every_position_in_two_layers`).
* **B2.** With gaps that double from layer to layer, `layer_count` layers reach
  exactly `2 ^ layer_count` positions
  (`doubling_gaps_reach_exactly_a_power_of_two`).

A share is `APPLY_SOFTMAX`. The reach of a stack of masked attention layers is
`GET_REACHED_POSITIONS`, and `masked_stack_reads_only_its_reach` says an output
does not change when the input is changed outside it.

| Name                       | Meaning                                         |
|----------------------------|-------------------------------------------------|
| `TokensWithCopies`         | `copy_count` copies of one token, and the others |
| `TokensWithOneCopy`        | one copy of that token, and the others          |
| `PositionedSequence`       | one value for each whole-number position        |
| `ATTEND_BY_GAP`            | one head at one position, scores read the gap   |
| `APPLY_ATTENTION_BY_GAP`   | a layer of such heads                           |
| `SHIFT_TOKENS`             | move every token the same number of places      |
| `ATTEND_OVER`              | one head over a given set of positions          |
| `APPLY_MASKED_ATTENTION`   | a layer of such heads, with a pattern           |
| `RUN_MASKED_STACK`         | a stack of masked layers                        |
| `GET_REACHED_POSITIONS`    | the positions an output can depend on           |
-/
import Mathlib.Analysis.SpecificLimits.Basic
import SquigglyLine.Connections.LongContext
import SquigglyLine.Supporting.NetworkShape.Attention
import SquigglyLine.Networks.Positions

namespace SquigglyLine

open Real

/-! ## F1: a token repeated `k` times -/

section Repeated

variable {Others : Type*} [Fintype Others]

/-- The tokens of a context with `copy_count` copies of one token and some
other tokens. Python: `[token] * copy_count + others`. -/
abbrev TokensWithCopies (Others : Type*) (copy_count : ℕ) :=
  Fin copy_count ⊕ Others

/-- The tokens of a context with a single copy of that token and the same
other tokens. Python: `[token] + others`. -/
abbrev TokensWithOneCopy (Others : Type*) := Unit ⊕ Others

/-- The scores of a context with copies: every copy has `repeated_score`. -/
def GET_SCORES_WITH_COPIES (copy_count : ℕ) (repeated_score : ℝ)
    (other_scores : Others → ℝ) : TokensWithCopies Others copy_count → ℝ :=
  Sum.elim (fun _ => repeated_score) other_scores

/-- The scores of a context with one copy, whose score is raised by
`log copy_count`. -/
noncomputable def GET_SCORES_WITH_ONE_COPY (copy_count : ℕ)
    (repeated_score : ℝ) (other_scores : Others → ℝ) :
    TokensWithOneCopy Others → ℝ :=
  Sum.elim (fun _ => repeated_score + log copy_count) other_scores

/-- The two softmax denominators are the same number: `copy_count` copies of
`exp repeated_score` are one copy of `exp (repeated_score + log copy_count)`. -/
theorem copies_and_one_raised_copy_have_the_same_total
    (copy_count : ℕ)
    [NeZero copy_count]
    (repeated_score : ℝ)
    (other_scores : Others → ℝ) :
    let total_with_copies   := ∑ token,
      exp (GET_SCORES_WITH_COPIES copy_count repeated_score other_scores token)
    let total_with_one_copy := ∑ token,
      exp (GET_SCORES_WITH_ONE_COPY copy_count repeated_score other_scores
        token)
    total_with_copies = total_with_one_copy := by
  unfold_named_pieces
  have copy_count_is_positive : (0 : ℝ) < copy_count := by
    exact_mod_cast NeZero.pos copy_count
  simp only [GET_SCORES_WITH_COPIES, GET_SCORES_WITH_ONE_COPY,
    Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr, Finset.sum_const,
    Finset.card_univ, Fintype.card_fin, Fintype.card_unit, exp_add,
    exp_log copy_count_is_positive, nsmul_eq_mul, Nat.cast_one, one_mul]
  ring

/-- **A token repeated `k` times.** The shares of the `copy_count` copies,
added up, equal the share of one copy whose score is raised by
`log copy_count`, in a context with the same other tokens. -/
theorem repeated_token_gets_the_share_of_one_copy_with_log_added
    (copy_count : ℕ)
    [NeZero copy_count]
    (repeated_score : ℝ)
    (other_scores : Others → ℝ) :
    let scores_with_copies   :=
      GET_SCORES_WITH_COPIES copy_count repeated_score other_scores
    let scores_with_one_copy :=
      GET_SCORES_WITH_ONE_COPY copy_count repeated_score other_scores
    let share_of_all_copies  :=
      ∑ copy, APPLY_SOFTMAX scores_with_copies (Sum.inl copy)
    let share_of_one_copy    :=
      APPLY_SOFTMAX scores_with_one_copy (Sum.inl ())
    share_of_all_copies = share_of_one_copy := by
  unfold_named_pieces
  have copy_count_is_positive : (0 : ℝ) < copy_count := by
    exact_mod_cast NeZero.pos copy_count
  have same_total := copies_and_one_raised_copy_have_the_same_total
    copy_count repeated_score other_scores
  simp only [APPLY_SOFTMAX, ← Finset.sum_div]
  rw [same_total]
  congr 1
  simp only [GET_SCORES_WITH_COPIES, GET_SCORES_WITH_ONE_COPY, Sum.elim_inl,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul,
    exp_add, exp_log copy_count_is_positive]
  ring

/-- **The output is the same.** If all the copies carry the same value, one
attention head over the context with copies gives the same output as over the
context with one copy and the score raised by `log copy_count`. -/
theorem repeated_token_gives_the_output_of_one_copy_with_log_added
    {Values : Type*} [AddCommGroup Values] [Module ℝ Values]
    (copy_count : ℕ)
    [NeZero copy_count]
    (repeated_score : ℝ)
    (other_scores : Others → ℝ)
    (repeated_value : Values)
    (other_values : Others → Values) :
    let scores_with_copies   :=
      GET_SCORES_WITH_COPIES copy_count repeated_score other_scores
    let scores_with_one_copy :=
      GET_SCORES_WITH_ONE_COPY copy_count repeated_score other_scores
    let values_with_copies   : TokensWithCopies Others copy_count → Values :=
      Sum.elim (fun _ => repeated_value) other_values
    let values_with_one_copy : TokensWithOneCopy Others → Values :=
      Sum.elim (fun _ => repeated_value) other_values
    let output_with_copies   := ATTEND scores_with_copies values_with_copies
    let output_with_one_copy := ATTEND scores_with_one_copy values_with_one_copy
    output_with_copies = output_with_one_copy := by
  intro scores_with_copies scores_with_one_copy values_with_copies
    values_with_one_copy
  have same_total : ∑ token, exp (Sum.elim (fun _ => repeated_score)
        other_scores token : ℝ)
      = ∑ token, exp (Sum.elim (fun _ => repeated_score + log copy_count)
        other_scores token : ℝ) :=
    copies_and_one_raised_copy_have_the_same_total
      copy_count repeated_score other_scores
  have share_of_copies := repeated_token_gets_the_share_of_one_copy_with_log_added
    copy_count repeated_score other_scores
  simp only [ATTEND, Fintype.sum_sum_type, values_with_copies,
    values_with_one_copy, Sum.elim_inl, Sum.elim_inr, Finset.univ_unique,
    Finset.sum_singleton, ← Finset.sum_smul]
  rw [show ∑ copy, APPLY_SOFTMAX scores_with_copies (Sum.inl copy)
      = APPLY_SOFTMAX scores_with_one_copy (Sum.inl ()) from share_of_copies]
  congr 1
  refine Finset.sum_congr rfl fun other _ => ?_
  simp only [APPLY_SOFTMAX, scores_with_copies, scores_with_one_copy,
    GET_SCORES_WITH_COPIES, GET_SCORES_WITH_ONE_COPY, Sum.elim_inr]
  rw [same_total]

end Repeated

end SquigglyLine
