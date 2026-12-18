/-
Long context: two bounds that need no new model.

* **Dropped tokens** (items B4 and D1 of the proposal of 1 Dec 2026). If the
  tokens that are left out had shares that add to `dropped_share`, an average
  of values in a range moves, when the rest is averaged again, by at most
  `dropped_share` times the range.
  `dropping_tokens_moves_the_average_by_at_most_the_dropped_share`.
* **The key-value cache** (item C1). With a causal mask, the output at a
  position does not change when tokens are added after it, in one layer or
  in any stack of layers, so what was computed for the earlier tokens can be
  stored and used again.
  `causal_attention_layer_is_causal`, `a_stack_of_causal_layers_is_causal`,
  `stored_outputs_stay_right_when_tokens_are_added`.

The plain English is in `book/connection-to-transformers/long-context/README.md`.

| Name                     | Meaning                                    |
|--------------------------|--------------------------------------------|
| `TokenSequence`          | one value per position, 0, 1, 2, ...       |
| `SequenceLayer`          | a map from a sequence to a sequence        |
| `IS_CAUSAL`              | a layer that reads no later position       |
| `ATTEND_CAUSALLY`        | one causal attention head, at one position |
| `APPLY_CAUSAL_ATTENTION` | a layer of causal attention heads          |

Theorems, in the order of the file:

* `dropping_tokens_moves_the_average_by_at_most_the_dropped_share`;
* `causal_attention_layer_is_causal`, `a_stack_of_causal_layers_is_causal`,
  `stored_outputs_stay_right_when_tokens_are_added`.
-/
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import «reading-the-proofs».«reading-a-proof».Style

namespace SquigglyLine

open Real

/-! ## Dropped tokens -/

section Dropped

variable {Tokens : Type*} [Fintype Tokens] [DecidableEq Tokens]

/-- **Dropping tokens.** Average values in the range
`[lower_bound, upper_bound]` with weights that are not negative and add to 1.
Keep some of the tokens and average their values with their own weights,
scaled to add to 1. The two averages differ by at most the weight of the
dropped tokens times the range. -/
theorem dropping_tokens_moves_the_average_by_at_most_the_dropped_share
    (weights : Tokens → ℝ)
    (values : Tokens → ℝ)
    (kept : Finset Tokens)
    {lower_bound : ℝ}
    {upper_bound : ℝ}
    (weights_not_negative : ∀ i, 0 ≤ weights i)
    (weights_sum_to_one : ∑ i, weights i = 1)
    (values_above_lower : ∀ i, lower_bound ≤ values i)
    (values_below_upper : ∀ i, values i ≤ upper_bound)
    (kept_share_is_positive : 0 < ∑ i ∈ kept, weights i) :
    let average          := ∑ i, weights i * values i
    let kept_share       := ∑ i ∈ kept, weights i
    let dropped_share    := ∑ i ∈ keptᶜ, weights i  -- the tokens that are left out
    let kept_average     := (∑ i ∈ kept, weights i * values i) / kept_share  -- the kept tokens, averaged again
    let value_range      := upper_bound - lower_bound
    let change_of_average := |average - kept_average|
    let change_bound     := dropped_share * value_range  -- the dropped share can move the average across the whole range
    change_of_average ≤ change_bound := by
  unfold_named_pieces
  set kept_share := ∑ i ∈ kept, weights i with kept_share_def
  set kept_sum := ∑ i ∈ kept, weights i * values i with kept_sum_def
  set kept_average := kept_sum / kept_share with kept_average_def
  -- The kept average is itself between the bounds.
  have kept_average_above : lower_bound ≤ kept_average := by
    rw [kept_average_def, le_div_iff₀ kept_share_is_positive, kept_sum_def,
      kept_share_def, Finset.mul_sum]
    exact Finset.sum_le_sum fun i _ => by
      nlinarith [weights_not_negative i, values_above_lower i]
  have kept_average_below : kept_average ≤ upper_bound := by
    rw [kept_average_def, div_le_iff₀ kept_share_is_positive, kept_sum_def,
      kept_share_def, Finset.mul_sum]
    exact Finset.sum_le_sum fun i _ => by
      nlinarith [weights_not_negative i, values_below_upper i]
  -- The weights that are left out add to one minus the kept share.
  have dropped_share_is_the_rest :
      ∑ i ∈ keptᶜ, weights i = 1 - kept_share := by
    rw [← weights_sum_to_one, kept_share_def,
      ← Finset.sum_add_sum_compl kept weights]
    ring
  have split : ∑ i, weights i * values i
      = kept_sum + ∑ i ∈ keptᶜ, weights i * values i := by
    rw [kept_sum_def]
    exact (Finset.sum_add_sum_compl kept fun i => weights i * values i).symm
  -- The difference is the dropped tokens' distance from the kept average.
  have difference_is_the_dropped_distance :
      ∑ i, weights i * values i - kept_average
        = ∑ i ∈ keptᶜ, weights i * (values i - kept_average) := by
    have kept_sum_is_share_times_average :
        kept_sum = kept_share * kept_average := by
      rw [kept_average_def]; field_simp
    rw [split]
    simp only [mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul,
      dropped_share_is_the_rest, kept_sum_is_share_times_average]
    ring
  rw [difference_is_the_dropped_distance]
  refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
  rw [Finset.sum_mul]
  refine Finset.sum_le_sum fun i _ => ?_
  rw [abs_mul, abs_of_nonneg (weights_not_negative i)]
  refine mul_le_mul_of_nonneg_left ?_ (weights_not_negative i)
  rw [abs_le]
  constructor <;> linarith [values_above_lower i, values_below_upper i]

end Dropped

/-! ## The key-value cache -/

section Cache

variable {Value : Type*}

/-- A sequence of values, one for each position 0, 1, 2, ...
Python: `list[Value]` (unbounded). -/
abbrev TokenSequence (Value : Type*) := ℕ → Value

/-- A layer of a model: it takes a sequence and gives a sequence.
Python: `Callable[[list[Value]], list[Value]]`. -/
abbrev SequenceLayer (Value : Type*) :=
  TokenSequence Value → TokenSequence Value

/-- A layer is causal when its output at a position reads no later position:
two inputs that agree up to a position give outputs that agree up to it.
Python: `layer(inputs[:last + 1])[position] == layer(inputs)[position]` for
`position <= last`. -/
def IS_CAUSAL (layer : SequenceLayer Value) : Prop :=
  ∀ (inputs : TokenSequence Value)
    (other_inputs : TokenSequence Value)
    (last : ℕ),
    (∀ position ≤ last, inputs position = other_inputs position) →
    ∀ position ≤ last, layer inputs position = layer other_inputs position

variable [AddCommGroup Value] [Module ℝ Value]

/-- One causal attention head at one position: the values of the tokens up to
and including the position, averaged with the softmax of their scores
(written as the exponentials divided by their sum). The score and the value
may look at any token, the position's own included.
Python: `sum(exp(score(inputs[position], inputs[other])) * value(inputs[other])
for other in range(position + 1))
/ sum(exp(score(inputs[position], inputs[other]))
for other in range(position + 1))`. -/
noncomputable def ATTEND_CAUSALLY
    (score : Value → Value → ℝ)
    (value : Value → Value)
    (inputs : TokenSequence Value)
    (position : ℕ) : Value :=
  (∑ other ∈ Finset.range (position + 1),
      exp (score (inputs position) (inputs other)))⁻¹
    • ∑ other ∈ Finset.range (position + 1),
        exp (score (inputs position) (inputs other)) • value (inputs other)

/-- A layer of causal attention: every position is a query that reads the
positions up to its own. -/
noncomputable def APPLY_CAUSAL_ATTENTION
    (score : Value → Value → ℝ)
    (value : Value → Value) : SequenceLayer Value :=
  fun inputs position => ATTEND_CAUSALLY score value inputs position

/-- **A causal attention layer is causal.** The output at a position uses only
the tokens up to it. -/
theorem causal_attention_layer_is_causal
    (score : Value → Value → ℝ)
    (value : Value → Value) :
    let attention_layer := APPLY_CAUSAL_ATTENTION score value
    IS_CAUSAL attention_layer := by
  unfold_named_pieces
  intro inputs other_inputs last agree position position_le_last
  unfold APPLY_CAUSAL_ATTENTION ATTEND_CAUSALLY
  have earlier : ∀ other ∈ Finset.range (position + 1),
      inputs other = other_inputs other := fun other other_in =>
    agree other (by have := Finset.mem_range.mp other_in; omega)
  rw [agree position position_le_last]
  refine congrArg₂ (· • ·) (congrArg _ ?_) ?_ <;>
    exact Finset.sum_congr rfl fun other other_in => by
      rw [earlier other other_in]

omit [AddCommGroup Value] [Module ℝ Value] in
/-- **A stack of causal layers is causal.** Layers of any kind, one after the
other, as long as each one is causal. -/
theorem a_stack_of_causal_layers_is_causal
    (layers : List (SequenceLayer Value))
    (every_layer_is_causal : ∀ layer ∈ layers, IS_CAUSAL layer) :
    let stack : SequenceLayer Value :=  -- the first layer runs first
      layers.foldr (fun layer rest => rest ∘ layer) id
    IS_CAUSAL stack := by
  unfold_named_pieces
  induction layers with
  | nil =>
    intro inputs other_inputs last agree position position_le_last
    exact agree position position_le_last
  | cons layer rest_layers rest_layers_are_causal =>
    intro inputs other_inputs last agree position position_le_last
    have rest_is_causal := rest_layers_are_causal fun other other_in =>
      every_layer_is_causal other (List.mem_cons_of_mem _ other_in)
    have layer_is_causal := every_layer_is_causal layer List.mem_cons_self
    exact rest_is_causal _ _ last
      (fun earlier earlier_le => layer_is_causal inputs other_inputs last agree
        earlier earlier_le) position position_le_last

/-- **The key-value cache is right.** With a stack of causal attention layers,
the outputs at the positions up to `last` do not change when tokens are added
after `last`: what was computed for the earlier tokens can be stored and used
again. -/
theorem stored_outputs_stay_right_when_tokens_are_added
    (scores : List (Value → Value → ℝ))
    (values : List (Value → Value))
    (inputs : TokenSequence Value)
    (longer_inputs : TokenSequence Value)
    (last : ℕ)
    (same_up_to_last :
      ∀ position ≤ last, inputs position = longer_inputs position) :
    let layers : List (SequenceLayer Value) :=  -- layer number k uses scores[k] and values[k]
      List.zipWith APPLY_CAUSAL_ATTENTION scores values
    let stack : SequenceLayer Value :=
      layers.foldr (fun layer rest => rest ∘ layer) id
    let outputs_are_unchanged : Prop :=
      ∀ position ≤ last, stack inputs position = stack longer_inputs position
    outputs_are_unchanged := by
  unfold_named_pieces
  refine a_stack_of_causal_layers_is_causal _ ?_ inputs longer_inputs last
    same_up_to_last
  intro layer layer_in
  obtain ⟨score, value, rfl⟩ :
      ∃ score value, layer = APPLY_CAUSAL_ATTENTION score value := by
    obtain ⟨index, _, layer_is⟩ := List.mem_iff_getElem.mp layer_in
    simp only [List.getElem_zipWith] at layer_is
    exact ⟨_, _, layer_is.symm⟩
  exact causal_attention_layer_is_causal score value

end Cache

end SquigglyLine
