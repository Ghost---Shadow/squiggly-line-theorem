/-
Long context: five bounds, with the plain English in
`book/connection-to-transformers/long-context-bounds/README.md`.

* **F1.** A token repeated `copy_count` times gets, all copies together, the
  share of one copy with `log copy_count` added to its score
  (`repeated_token_gets_the_share_of_one_copy_with_log_added`), and the head's
  output is the same
  (`repeated_token_gives_the_output_of_one_copy_with_log_added`).
* **A2.** With a penalty on distance, the tokens further than `distance_limit`
  steps get a share that falls geometrically
  (`far_tokens_get_a_share_that_falls_geometrically`), so reading only the
  near tokens is close to reading all
  (`reading_only_near_tokens_is_close_to_reading_all`).
* **A1.** A layer whose scores read only the gap gives the same outputs when
  every position is shifted
  (`relative_attention_layer_does_not_change_under_a_shift`).
* **B3.** With a global token, a position is in the reach of any other after
  two layers (`global_token_reaches_every_position_in_two_layers`).
* **B2.** With gaps that double from layer to layer, `layer_count` layers
  reach exactly `2 ^ layer_count` positions
  (`doubling_gaps_reach_exactly_a_power_of_two`).

A share is `APPLY_SOFTMAX`. The reach of a stack of masked attention layers is
`GET_REACHED_POSITIONS`, and `masked_stack_reads_only_its_reach` says an output
does not change when the input is changed outside it.

| Name                       | Meaning                                         |
|----------------------------|-------------------------------------------------|
| `TokensWithCopies`         | `copy_count` copies of one token, and others    |
| `TokensWithOneCopy`        | one copy of that token, and the others          |
| `PositionedSequence`       | one value for each whole-number position        |
| `ATTEND_BY_GAP`            | one head at a position, scores read the gap     |
| `APPLY_ATTENTION_BY_GAP`   | a layer of such heads                           |
| `SHIFT_TOKENS`             | move every token the same number of places      |
| `ATTEND_OVER`              | one head over a given set of positions          |
| `APPLY_MASKED_ATTENTION`   | a layer of such heads, with a pattern           |
| `RUN_MASKED_STACK`         | a stack of masked layers                        |
| `GET_REACHED_POSITIONS`    | the positions an output can depend on           |
-/
import Mathlib.Algebra.Order.Field.GeomSum
import «connection-to-transformers».«attending-to-less».LongContext
import «fundamentals-attention».attention.Attention
import «connection-to-the-shape-of-a-network».«the-lift».Positions

namespace SquigglyLine

open Real

/-! ## F1: a token repeated `copy_count` times -/

section Repeated

variable {Others : Type*} [Fintype Others]

/-- The tokens of a context with `copy_count` copies of one token and some
other tokens. Python: `[token] * copy_count + others`. -/
abbrev TokensWithCopies
    (Others : Type*)
    (copy_count : ℕ) :=
  Fin copy_count ⊕ Others

/-- The tokens of a context with a single copy of that token and the same
other tokens. Python: `[token] + others`. -/
abbrev TokensWithOneCopy (Others : Type*) := Unit ⊕ Others

/-- The scores of a context with copies: every copy has `repeated_score`. -/
def GET_SCORES_WITH_COPIES
    (copy_count : ℕ)
    (repeated_score : ℝ)
    (other_scores : Others → ℝ) :
    TokensWithCopies Others copy_count → ℝ :=
  Sum.elim (fun _ => repeated_score) other_scores

/-- The scores of a context with one copy, whose score is raised by
`log copy_count`. -/
noncomputable def GET_SCORES_WITH_ONE_COPY
    (copy_count : ℕ)
    (repeated_score : ℝ)
    (other_scores : Others → ℝ) :
    TokensWithOneCopy Others → ℝ :=
  Sum.elim (fun _ => repeated_score + log copy_count) other_scores
  -- `exp (log copy_count) = copy_count`: one copy now weighs as much as all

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

/-- **A token repeated `copy_count` times.** The shares of the `copy_count`
copies, added up, equal the share of one copy whose score is raised by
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
    let output_with_one_copy :=
      ATTEND scores_with_one_copy values_with_one_copy
    output_with_copies = output_with_one_copy := by
  intro scores_with_copies scores_with_one_copy values_with_copies
    values_with_one_copy
  have same_total : ∑ token, exp (Sum.elim (fun _ => repeated_score)
        other_scores token : ℝ)
      = ∑ token, exp (Sum.elim (fun _ => repeated_score + log copy_count)
        other_scores token : ℝ) :=
    copies_and_one_raised_copy_have_the_same_total
      copy_count repeated_score other_scores
  have share_of_copies :=
    repeated_token_gets_the_share_of_one_copy_with_log_added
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

/-! ## A2: a penalty on distance -/

section Penalty

/-- The scores of a head with a penalty on distance: the token `distance`
steps back has its own part of the score, `other_part distance`, minus
`penalty_per_step` for each step.
Python: `[other_part[d] - penalty_per_step * d for d in range(n)]`. -/
def GET_SCORES_WITH_PENALTY
    {context_length : ℕ}
    (penalty_per_step : ℝ)
    (other_part : Fin context_length → ℝ) : Fin context_length → ℝ :=
  fun distance => other_part distance - penalty_per_step * distance

/-- The tokens more than `distance_limit` steps back. -/
def GET_FAR_TOKENS
    {context_length : ℕ}
    (distance_limit : ℕ) : Finset (Fin context_length) :=
  Finset.univ.filter fun distance => distance_limit < distance.val
  -- distance numbers the tokens, so `distance_limit + 1` is the first far one

/-- The most the far tokens can get: the geometric tail
`exp (-penalty * (distance_limit + 1)) / (1 - exp (-penalty))`, times
`exp (2 * bound)` for the other part of the score.
Python: `exp(2*bound) * exp(-penalty*(limit+1)) / (1 - exp(-penalty))`. -/
noncomputable def GET_FAR_SHARE_LIMIT
    (penalty_per_step : ℝ)
    (bound_on_other_part : ℝ)
    (distance_limit : ℕ) : ℝ :=
  exp (2 * bound_on_other_part)  -- `exp b` above and `1 / exp (-b)` below
    * exp (-penalty_per_step * (distance_limit + 1))
    / (1 - exp (-penalty_per_step))

/-- **A penalty on distance.** Tokens are numbered by distance (token `d` is
`d` steps back). Each step takes `penalty_per_step` off the score, and the
rest of the score is at most `bound_on_other_part` in size. Then all the
tokens more than `distance_limit` steps back together get at most the limit
above, which falls geometrically as `distance_limit` grows. -/
theorem far_tokens_get_a_share_that_falls_geometrically
    {context_length : ℕ}
    (context_is_not_empty : 0 < context_length)
    (distance_limit : ℕ)
    (penalty_per_step : ℝ)
    (bound_on_other_part : ℝ)
    (penalty_is_positive : 0 < penalty_per_step)
    (other_part : Fin context_length → ℝ)
    (other_part_is_bounded : ∀ distance,
      |other_part distance| ≤ bound_on_other_part) :
    let scores    := GET_SCORES_WITH_PENALTY penalty_per_step other_part
    let far_share := ∑ token ∈ GET_FAR_TOKENS distance_limit,
      APPLY_SOFTMAX scores token
    let limit     :=
      GET_FAR_SHARE_LIMIT penalty_per_step bound_on_other_part distance_limit
    far_share ≤ limit := by
  unfold_named_pieces
  set decay := exp (-penalty_per_step) with decay_def
  have decay_is_positive : 0 < decay := exp_pos _
  have decay_is_less_than_one : decay < 1 := by
    rw [decay_def, exp_lt_one_iff]; linarith
  have one_minus_decay_is_positive : 0 < 1 - decay := by linarith
  set first : Fin context_length := ⟨0, context_is_not_empty⟩ with first_def
  -- Every score is below its own part plus a decay per step.
  have far_term_is_at_most (token : Fin context_length) :
      exp (GET_SCORES_WITH_PENALTY penalty_per_step other_part token)
        ≤ exp bound_on_other_part * decay ^ token.val := by
    have part_is_at_most : other_part token ≤ bound_on_other_part :=
      (abs_le.mp (other_part_is_bounded token)).2
    have decay_power :
        decay ^ token.val = exp (-penalty_per_step * token.val) := by
      rw [decay_def, ← exp_nat_mul]; ring_nf
    rw [decay_power, ← exp_add]
    apply exp_le_exp.mpr
    simp only [GET_SCORES_WITH_PENALTY]
    linarith
  -- The geometric tail, summed over the far tokens.
  have far_decays_add_up_to_at_most :
      ∑ token ∈ GET_FAR_TOKENS (context_length := context_length)
          distance_limit,
        decay ^ token.val ≤ decay ^ (distance_limit + 1) / (1 - decay) := by
    have sum_over_fin :
        ∑ token ∈ GET_FAR_TOKENS (context_length := context_length)
          distance_limit, decay ^ token.val
        = ∑ distance ∈ Finset.Ico (distance_limit + 1) context_length,
          decay ^ distance := by
      simp only [GET_FAR_TOKENS, Finset.sum_filter]
      rw [Fin.sum_univ_eq_sum_range
        (fun distance => if distance_limit < distance then decay ^ distance
          else 0) context_length, ← Finset.sum_filter]
      refine Finset.sum_congr ?_ fun _ _ => rfl
      ext distance
      simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_Ico]
      omega
    rw [sum_over_fin]
    exact geom_sum_Ico_le_of_lt_one decay_is_positive.le decay_is_less_than_one
  -- The total is at least the term of the nearest token.
  have total_is_at_least_the_first :
      exp (-bound_on_other_part) ≤ ∑ token,
        exp (GET_SCORES_WITH_PENALTY penalty_per_step other_part token) := by
    have part_is_at_least : -bound_on_other_part ≤ other_part first :=
      (abs_le.mp (other_part_is_bounded first)).1
    calc exp (-bound_on_other_part)
        ≤ exp (GET_SCORES_WITH_PENALTY penalty_per_step
            other_part first) := by
          apply exp_le_exp.mpr
          simpa [GET_SCORES_WITH_PENALTY, first_def] using part_is_at_least
      _ ≤ _ := Finset.single_le_sum (f := fun token => exp
          (GET_SCORES_WITH_PENALTY penalty_per_step other_part token))
          (fun token _ => (exp_pos _).le) (Finset.mem_univ first)
  have total_is_positive : 0 < exp (-bound_on_other_part) := exp_pos _
  simp only [APPLY_SOFTMAX, ← Finset.sum_div]
  have far_sum_is_at_most :
      ∑ token ∈ GET_FAR_TOKENS (context_length := context_length)
          distance_limit,
          exp (GET_SCORES_WITH_PENALTY penalty_per_step other_part token)
        ≤ exp bound_on_other_part
          * (decay ^ (distance_limit + 1) / (1 - decay)) :=
    calc _ ≤ ∑ token ∈ GET_FAR_TOKENS (context_length := context_length)
            distance_limit, exp bound_on_other_part * decay ^ token.val :=
          Finset.sum_le_sum fun token _ => far_term_is_at_most token
      _ = exp bound_on_other_part * ∑ token ∈ GET_FAR_TOKENS
            (context_length := context_length) distance_limit,
            decay ^ token.val := by rw [Finset.mul_sum]
      _ ≤ _ := mul_le_mul_of_nonneg_left far_decays_add_up_to_at_most
            (exp_pos _).le
  have exp_two_bound : exp (2 * bound_on_other_part)
      = exp bound_on_other_part / exp (-bound_on_other_part) := by
    rw [← exp_sub]; ring_nf
  have decay_power : decay ^ (distance_limit + 1)
      = exp (-penalty_per_step * (distance_limit + 1)) := by
    rw [decay_def, ← exp_nat_mul]; push_cast; ring_nf
  have total_is_positive' : 0 < ∑ token,
      exp (GET_SCORES_WITH_PENALTY penalty_per_step other_part token) :=
    lt_of_lt_of_le total_is_positive total_is_at_least_the_first
  rw [div_le_iff₀ total_is_positive']
  simp only [GET_FAR_SHARE_LIMIT, ← decay_def, exp_two_bound, ← decay_power]
  have tail_is_not_negative :
      0 ≤ decay ^ (distance_limit + 1) / (1 - decay) :=
    div_nonneg (pow_nonneg decay_is_positive.le _)
      one_minus_decay_is_positive.le
  have rescale :
      exp bound_on_other_part / exp (-bound_on_other_part)
        * decay ^ (distance_limit + 1) / (1 - decay)
      = exp bound_on_other_part / exp (-bound_on_other_part)
        * (decay ^ (distance_limit + 1) / (1 - decay)) := by ring
  rw [rescale]
  refine far_sum_is_at_most.trans ?_
  have factor_is_not_negative :
      0 ≤ exp bound_on_other_part / exp (-bound_on_other_part)
        * (decay ^ (distance_limit + 1) / (1 - decay)) :=
    mul_nonneg (div_nonneg (exp_pos _).le total_is_positive.le)
      tail_is_not_negative
  calc exp bound_on_other_part * (decay ^ (distance_limit + 1) / (1 - decay))
      = (exp bound_on_other_part / exp (-bound_on_other_part)
        * (decay ^ (distance_limit + 1) / (1 - decay)))
        * exp (-bound_on_other_part) := by field_simp
    _ ≤ _ := mul_le_mul_of_nonneg_left total_is_at_least_the_first
        factor_is_not_negative

/-- **Reading only the near tokens.** With the penalty above, average real
values in `[lower_bound, upper_bound]` with the shares, and again with only the
tokens at most `distance_limit` steps back (their shares scaled to add to 1).
The two averages differ by at most the limit above times the range of the
values. -/
theorem reading_only_near_tokens_is_close_to_reading_all
    {context_length : ℕ}
    (context_is_not_empty : 0 < context_length)
    (distance_limit : ℕ)
    (penalty_per_step : ℝ)
    (bound_on_other_part : ℝ)
    (penalty_is_positive : 0 < penalty_per_step)
    (other_part : Fin context_length → ℝ)
    (other_part_is_bounded : ∀ distance,
      |other_part distance| ≤ bound_on_other_part)
    (values : Fin context_length → ℝ)
    {lower_bound : ℝ}
    {upper_bound : ℝ}
    (values_above_lower : ∀ token, lower_bound ≤ values token)
    (values_below_upper : ∀ token, values token ≤ upper_bound) :
    let scores       := GET_SCORES_WITH_PENALTY penalty_per_step other_part
    let near_tokens  := (GET_FAR_TOKENS (context_length := context_length)
      distance_limit)ᶜ
    let near_share   := ∑ token ∈ near_tokens, APPLY_SOFTMAX scores token
    let average      := ∑ token, APPLY_SOFTMAX scores token * values token
    let near_average := (∑ token ∈ near_tokens,
      APPLY_SOFTMAX scores token * values token) / near_share
    let limit        :=
      GET_FAR_SHARE_LIMIT penalty_per_step bound_on_other_part distance_limit
    let value_range  := upper_bound - lower_bound
    |average - near_average| ≤ limit * value_range := by
  intro scores near_tokens near_share average near_average limit value_range
  have : Nonempty (Fin context_length) := ⟨⟨0, context_is_not_empty⟩⟩
  have shares_are_positive := softmax_share_is_greater_than_zero scores
  have near_share_is_positive : 0 < near_share := by
    refine Finset.sum_pos (fun token _ => shares_are_positive token)
      ⟨⟨0, context_is_not_empty⟩, ?_⟩
    simp [near_tokens, GET_FAR_TOKENS]
  have dropped := dropping_tokens_moves_the_average_by_at_most_the_dropped_share
    (fun token => APPLY_SOFTMAX scores token) values near_tokens
    (fun token => (shares_are_positive token).le)
    (softmax_shares_add_to_one scores) values_above_lower values_below_upper
    near_share_is_positive
  simp only [compl_compl, near_tokens] at dropped
  have far_share_is_small := far_tokens_get_a_share_that_falls_geometrically
    context_is_not_empty distance_limit penalty_per_step bound_on_other_part
    penalty_is_positive other_part other_part_is_bounded
  have range_is_not_negative : 0 ≤ upper_bound - lower_bound :=
    sub_nonneg.mpr ((values_above_lower ⟨0, context_is_not_empty⟩).trans
      (values_below_upper ⟨0, context_is_not_empty⟩))
  refine dropped.trans ?_
  exact mul_le_mul_of_nonneg_right far_share_is_small range_is_not_negative

end Penalty

/-! ## A1: relative scores and a shift -/

section Shift

variable {Value : Type*} [AddCommGroup Value] [Module ℝ Value]

/-- A sequence with a value at every whole-number position, so that a shift
has no edge. Python: a `dict[int, Value]`. -/
abbrev PositionedSequence (Value : Type*) := ℤ → Value

/-- Move every token `shift` places along: the token that was at `position`
is now at `position + shift`. Python: `{p + shift: x[p] for p in x}`. -/
def SHIFT_TOKENS
    (shift : ℤ)
    (inputs : PositionedSequence Value) : PositionedSequence Value :=
  fun position => inputs (position - shift)

/-- One attention head at one position, over the tokens at the positions in
`context`. The score reads the query token, the key token and the **gap**
`position - other`, and nothing else.
Python: `sum(exp(score(x[i], x[j], i - j)) * value(x[j]) for j in context)
/ sum(exp(score(x[i], x[j], i - j)) for j in context)`. -/
noncomputable def ATTEND_BY_GAP
    (score : Value → Value → ℤ → ℝ)
    (value : Value → Value)
    (context : Finset ℤ)
    (inputs : PositionedSequence Value)
    (position : ℤ) : Value :=
  (∑ other ∈ context,
      exp (score (inputs position) (inputs other) (position - other)))⁻¹
    • ∑ other ∈ context,
        exp (score (inputs position) (inputs other) (position - other))
          • value (inputs other)

/-- A layer of such heads: the query at `position` reads the positions in
`reads position`. -/
noncomputable def APPLY_ATTENTION_BY_GAP
    (score : Value → Value → ℤ → ℝ)
    (value : Value → Value)
    (reads : ℤ → Finset ℤ) :
    PositionedSequence Value → PositionedSequence Value :=
  fun inputs position =>
    ATTEND_BY_GAP score value (reads position) inputs position

/-- The positions of a window: the position and the `width` before it. -/
def GET_WINDOW
    (width : ℕ)
    (position : ℤ) : Finset ℤ :=
  Finset.Icc (position - width) position

/-- **One head, shifted.** Move every token `shift` places along, and the
positions that the head reads with them. The output at the moved position is
the output at the old one. -/
theorem relative_head_does_not_change_under_a_shift
    (score : Value → Value → ℤ → ℝ)
    (value : Value → Value)
    (context : Finset ℤ)
    (inputs : PositionedSequence Value)
    (position : ℤ)
    (shift : ℤ) :
    let shifted_context := context.image fun other => other + shift
    let shifted_output  := ATTEND_BY_GAP score value shifted_context
      (SHIFT_TOKENS shift inputs) (position + shift)
    let plain_output    := ATTEND_BY_GAP score value context inputs position
    shifted_output = plain_output := by
  unfold_named_pieces
  have add_is_injective : Function.Injective fun other : ℤ => other + shift :=
    fun _ _ same => by simpa using same
  simp only [ATTEND_BY_GAP,
    Finset.sum_image fun _ _ _ _ same => add_is_injective same,
    SHIFT_TOKENS, add_sub_cancel_right]
  -- The gap `(position + shift) - (other + shift)` is `position - other`.
  simp only [add_sub_add_right_eq_sub]

/-- **A layer with relative scores, shifted.** Suppose the positions a query
reads move with the shift: what `position + shift` reads is what `position`
reads, moved along. Then the layer's output at `position + shift`, on the
moved tokens, is its output at `position` on the tokens as they were. -/
theorem relative_attention_layer_does_not_change_under_a_shift
    (score : Value → Value → ℤ → ℝ)
    (value : Value → Value)
    (reads : ℤ → Finset ℤ)
    (shift : ℤ)
    (reads_move_with_the_shift : ∀ position,
      reads (position + shift)
        = (reads position).image fun other => other + shift)
    (inputs : PositionedSequence Value)
    (position : ℤ) :
    let layer           := APPLY_ATTENTION_BY_GAP score value reads
    let shifted_output  := layer (SHIFT_TOKENS shift inputs) (position + shift)
    let plain_output    := layer inputs position
    shifted_output = plain_output := by
  unfold_named_pieces
  simp only [APPLY_ATTENTION_BY_GAP, reads_move_with_the_shift]
  exact relative_head_does_not_change_under_a_shift score value (reads position)
    inputs position shift

/-- **A window moves with the shift.** So the theorem above applies to a
layer whose queries read the `width` positions before them (and themselves). -/
theorem window_moves_with_the_shift
    (width : ℕ)
    (shift : ℤ)
    (position : ℤ) :
    let moved_window := GET_WINDOW width (position + shift)
    let window       :=
      (GET_WINDOW width position).image fun other => other + shift
    moved_window = window := by
  unfold_named_pieces
  simp only [GET_WINDOW, Finset.image_add_right_Icc]
  congr 1
  ring

end Shift

/-! ## B3 and B2: the reach of a stack of masked layers -/

section Reach

variable {Value : Type*} [AddCommGroup Value] [Module ℝ Value]

/-- One attention head at one position, over the tokens at the positions in
`context` (a pattern given beforehand).
Python: `sum(exp(score(x[i], x[j])) * value(x[j]) for j in context)
/ sum(exp(score(x[i], x[j])) for j in context)`. -/
noncomputable def ATTEND_OVER
    (score : Value → Value → ℝ)
    (value : Value → Value)
    (context : Finset ℕ)
    (inputs : TokenSequence Value)
    (position : ℕ) : Value :=
  (∑ other ∈ context, exp (score (inputs position) (inputs other)))⁻¹
    • ∑ other ∈ context,
        exp (score (inputs position) (inputs other)) • value (inputs other)

/-- The causal head of `../attending-to-less/LongContext.lean` is this head over the positions
`0 .. position`. -/
theorem causal_head_reads_the_positions_up_to_its_own
    (score : Value → Value → ℝ)
    (value : Value → Value)
    (inputs : TokenSequence Value)
    (position : ℕ) :
    let causal_output := ATTEND_CAUSALLY score value inputs position
    let masked_output := ATTEND_OVER score value (Finset.range (position + 1))
      inputs position
    causal_output = masked_output := rfl

/-- A layer of masked heads: the query at `position` reads the positions in
`reads position`. -/
noncomputable def APPLY_MASKED_ATTENTION
    (score : Value → Value → ℝ)
    (value : Value → Value)
    (reads : ℕ → Finset ℕ) : SequenceLayer Value :=
  fun inputs position =>
    ATTEND_OVER score value (reads position) inputs position

/-- A stack of masked layers. Layer number `layer` (the first applied is number
0) has its own scores, values and pattern.
Python: `for layer in range(layer_count): x = attend(x, layer)`. -/
noncomputable def RUN_MASKED_STACK
    (scores : ℕ → Value → Value → ℝ)
    (values : ℕ → Value → Value)
    (reads : ℕ → ℕ → Finset ℕ) : ℕ → SequenceLayer Value
  | 0 => id
  | layer_count + 1 => fun inputs =>
      APPLY_MASKED_ATTENTION (scores layer_count) (values layer_count)
        (reads layer_count)
        (RUN_MASKED_STACK scores values reads layer_count inputs)

/-- The input positions that the output at `position` can depend on after
`layer_count` layers. With no layer, the position itself. One more layer: what
the position's own value below depended on (the query is read by its own
score), and what each position it reads depended on.
Python: `reach[0] = {q}`;
`reach[l + 1] = reach[l][q] | union(reach[l][p] for p in reads[l][q])`. -/
def GET_REACHED_POSITIONS
    (reads : ℕ → ℕ → Finset ℕ) : ℕ → ℕ → Finset ℕ
  | 0, position => {position}
  | layer_count + 1, position =>
      GET_REACHED_POSITIONS reads layer_count position
        ∪ (reads layer_count position).biUnion
          (GET_REACHED_POSITIONS reads layer_count)

/-- A position is reached after one more layer when it was reached below, or by
a position that the last layer reads. -/
theorem reached_after_one_more_layer
    (reads : ℕ → ℕ → Finset ℕ)
    (layer_count : ℕ)
    (position : ℕ)
    (other : ℕ) :
    other ∈ GET_REACHED_POSITIONS reads (layer_count + 1) position
      ↔ other ∈ GET_REACHED_POSITIONS reads layer_count position
        ∨ ∃ read ∈ reads layer_count position,
          other ∈ GET_REACHED_POSITIONS reads layer_count read := by
  simp [GET_REACHED_POSITIONS, Finset.mem_biUnion]

/-- A position always reaches itself. -/
theorem position_is_in_its_own_reach
    (reads : ℕ → ℕ → Finset ℕ)
    (layer_count : ℕ)
    (position : ℕ) :
    position ∈ GET_REACHED_POSITIONS reads layer_count position := by
  induction layer_count with
  | zero => simp [GET_REACHED_POSITIONS]
  | succ layer_count earlier =>
    exact (reached_after_one_more_layer reads layer_count position position).mpr
      (Or.inl earlier)

/-- **The reach is a real bound.** Two inputs that agree on the reach of a
position give the same output there after any stack of masked layers, whatever
the scores, the values and the inputs elsewhere. -/
theorem masked_stack_reads_only_its_reach
    (scores : ℕ → Value → Value → ℝ)
    (values : ℕ → Value → Value)
    (reads : ℕ → ℕ → Finset ℕ)
    (layer_count : ℕ) :
    ∀ (position : ℕ) (inputs other_inputs : TokenSequence Value),
      let inputs_agree :=
        ∀ other ∈ GET_REACHED_POSITIONS reads layer_count position,
          inputs other = other_inputs other
      let stack := RUN_MASKED_STACK scores values reads layer_count
      inputs_agree → stack inputs position = stack other_inputs position := by
  unfold_named_pieces
  induction layer_count with
  | zero =>
    intro position inputs other_inputs inputs_agree
    exact inputs_agree position (by simp [GET_REACHED_POSITIONS])
  | succ layer_count earlier =>
    intro position inputs other_inputs inputs_agree
    have below_agrees (read : ℕ)
        (read_is_reached :
          ∀ other ∈ GET_REACHED_POSITIONS reads layer_count read,
            other ∈ GET_REACHED_POSITIONS reads (layer_count + 1) position) :
        RUN_MASKED_STACK scores values reads layer_count inputs read
          = RUN_MASKED_STACK scores values reads layer_count other_inputs
              read :=
      earlier read inputs other_inputs fun other other_in =>
        inputs_agree other (read_is_reached other other_in)
    have own_value := below_agrees position fun other other_in =>
      (reached_after_one_more_layer reads layer_count position other).mpr
        (Or.inl other_in)
    have read_value (read : ℕ)
        (read_in : read ∈ reads layer_count position) :=
      below_agrees read fun other other_in =>
        (reached_after_one_more_layer reads layer_count position other).mpr
          (Or.inr ⟨read, read_in, other_in⟩)
    simp only [RUN_MASKED_STACK, APPLY_MASKED_ATTENTION, ATTEND_OVER, own_value]
    refine congrArg₂ (· • ·) (congrArg _ ?_) ?_ <;>
      exact Finset.sum_congr rfl fun read read_in => by
        rw [read_value read read_in]

/-! ### B3: a global token -/

/-- A pattern with a global token at position `global_position`, for a context
of `length` positions: the global token reads every position, and every other
position reads itself and the global token. -/
def GLOBAL_PATTERN
    (length : ℕ)
    (global_position : ℕ)
    (position : ℕ) : Finset ℕ :=
  if position = global_position then Finset.range length
  else {position, global_position}

/-- **Any two tokens are two layers apart.** With a global token (in every
layer), every position of the context is in the reach of every position after
two layers. -/
theorem global_token_reaches_every_position_in_two_layers
    (length : ℕ)
    (global_position : ℕ)
    (global_is_in_the_context : global_position < length)
    (position : ℕ)
    (other : ℕ)
    (other_is_in_the_context : other < length) :
    let reads := fun _ : ℕ => GLOBAL_PATTERN length global_position
    other ∈ GET_REACHED_POSITIONS reads 2 position := by
  intro reads
  rw [reached_after_one_more_layer]
  right
  refine ⟨global_position, ?_, ?_⟩
  · by_cases position_is_global : position = global_position
    · simp [reads, GLOBAL_PATTERN, position_is_global,
        global_is_in_the_context]
    · simp [reads, GLOBAL_PATTERN, position_is_global]
  · rw [reached_after_one_more_layer]
    right
    refine ⟨other, ?_, ?_⟩
    · simp [reads, GLOBAL_PATTERN, other_is_in_the_context]
    · simp [GET_REACHED_POSITIONS]

/-- **One layer is not enough.** If the three positions are different, one
layer does not carry `other` to `position`. -/
theorem one_layer_does_not_reach_a_third_position
    (length : ℕ)
    (global_position : ℕ)
    (position : ℕ)
    (other : ℕ)
    (position_is_not_global : position ≠ global_position)
    (other_is_not_global : other ≠ global_position)
    (other_is_not_the_position : other ≠ position) :
    let reads := fun _ : ℕ => GLOBAL_PATTERN length global_position
    other ∉ GET_REACHED_POSITIONS reads 1 position := by
  intro reads
  simp [GET_REACHED_POSITIONS, reads, GLOBAL_PATTERN, position_is_not_global,
    other_is_not_global, other_is_not_the_position]

/-! ### B2: doubling gaps -/

/-- The pattern of layer number `layer`: a position reads itself and the
position `2 ^ layer` before it, if there is one. -/
def GET_DOUBLING_PATTERN
    (layer : ℕ)
    (position : ℕ) : Finset ℕ :=
  if 2 ^ layer ≤ position then {position, position - 2 ^ layer}
  else {position}

/-- **The reach of doubling gaps.** With the pattern of layer number `layer` in
layer number `layer`, a position is reached after `layer_count` layers exactly
when it is at or before the query and fewer than `2 ^ layer_count` places
before it. So the reach is `2 ^ layer_count` positions, itself included. -/
theorem doubling_gaps_reach_exactly_a_power_of_two
    (layer_count : ℕ)
    (query : ℕ)
    (other : ℕ) :
    let reach := GET_REACHED_POSITIONS GET_DOUBLING_PATTERN layer_count query
    other ∈ reach ↔
      other ≤ query ∧ query - other < 2 ^ layer_count := by
  unfold_named_pieces
  induction layer_count generalizing query with
  | zero =>
    simp only [GET_REACHED_POSITIONS, Finset.mem_singleton, pow_zero]
    omega
  | succ layer_count earlier =>
    rw [reached_after_one_more_layer]
    simp only [earlier, pow_succ]
    constructor
    · rintro (below | ⟨read, read_in, read_reach⟩)
      · omega
      · simp only [GET_DOUBLING_PATTERN] at read_in
        split_ifs at read_in with has_gap <;> simp at read_in <;> omega
    · intro ⟨other_before_query, within_reach⟩
      by_cases near : query - other < 2 ^ layer_count
      · exact Or.inl ⟨other_before_query, near⟩
      · right
        refine ⟨query - 2 ^ layer_count, ?_, by omega⟩
        simp only [GET_DOUBLING_PATTERN]
        split_ifs with has_gap
        · simp
        · omega

/-- **What the reach means for the output.** After `layer_count` layers with
doubling gaps, the output at `query` does not change when the input is changed
anywhere except the `2 ^ layer_count` positions up to and including `query`. -/
theorem doubling_gap_stack_reads_only_its_window
    (scores : ℕ → Value → Value → ℝ)
    (values : ℕ → Value → Value)
    (layer_count : ℕ)
    (query : ℕ)
    (inputs : TokenSequence Value)
    (other_inputs : TokenSequence Value)
    (inputs_agree_on_the_window : ∀ other, other ≤ query →
      query - other < 2 ^ layer_count → inputs other = other_inputs other) :
    let stack := RUN_MASKED_STACK scores values GET_DOUBLING_PATTERN layer_count
    stack inputs query = stack other_inputs query := by
  intro stack
  refine masked_stack_reads_only_its_reach scores values GET_DOUBLING_PATTERN
    layer_count query inputs other_inputs fun other other_in => ?_
  obtain ⟨other_before_query, within_reach⟩ :=
    (doubling_gaps_reach_exactly_a_power_of_two layer_count query other).mp
      other_in
  exact inputs_agree_on_the_window other other_before_query within_reach

end Reach

end SquigglyLine
