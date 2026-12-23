/-
# Real architectures: questions the proofs answer

Each theorem is about a piece of a model that people train every day, and each
answers a question that the piece raises in practice.

**1. How do I keep a very deep residual network from blowing up?**
A residual layer `x + branch(x)` is at most `1 + L` times as steep as its
input when the branch has slope `L`, so a stack of them is at most
`(1 + L) ^ depth` (`residual_stack_slope_is_at_most_compound_growth`). Give the
whole stack a *budget* of slope and each branch the share `budget / depth`.
Then `1 + budget / depth ≤ e ^ (budget / depth)`, and the product over the
layers is at most `e ^ budget`, whatever the depth
(`a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget`).
From below, by Bernoulli's inequality, `(1 - budget / depth) ^ depth` is at
least `1 - budget`
(`kept_share_of_a_stack_with_a_slope_budget_is_at_least_one_minus_the_budget`).
Every layer keeps the share `1 - budget / depth` of a distance, so the stack
keeps at least `1 - budget` of the distance between any two inputs
(`a_residual_stack_with_a_slope_budget_keeps_one_minus_the_budget_of_every_distance`).
This is what Fixup, SkipInit, ReZero and LayerScale do: they scale each branch
down as the depth goes up.

**2. Why warm up Adam?**
At the first step the two running averages hold one gradient each. After the
bias correction the first is the gradient and the second is its square, so the
step is the learning rate times `gradient / |gradient|`: its size is the
learning rate, whatever the size of the gradient
(`first_adam_step_has_the_size_of_the_learning_rate`). Every weight moves a
full learning rate at step one, also the weights whose gradient is nearly
zero. A warm-up makes that first move small.

**3. What rank does a LoRA adapter need?**
The adapter adds `up * down` to the frozen weights, and `up` has
`adapter_rank` columns, so the change of the weights has rank at most
`adapter_rank`
(`low_rank_adapter_changes_the_weights_by_a_matrix_of_at_most_its_rank`). A
change of higher rank cannot be made by any setting of the adapter
(`a_change_of_higher_rank_is_out_of_reach_of_the_adapter`).

**4. How many heads at a given width?**
A head of an attention layer with `embedding_size` numbers and `head_count`
heads has `embedding_size / head_count` numbers per query and per key. Its
table of scores is a product through that many numbers, so its rank is at most
`embedding_size / head_count`
(`more_heads_at_one_width_give_score_tables_of_lower_rank`, an instance of
`softmax_bottleneck`).
At a head size of one the score of a pair is a product of two numbers, so two
queries of the same sign put any two tokens in the same order: dividing by a
positive number, or by a negative one on both sides, keeps the comparison
(`a_head_of_size_one_ranks_the_tokens_in_one_order_or_its_reverse`).

**5. How large does the stream of a pre-norm transformer get?**
Each block adds its branch to the stream. If no branch output is larger than
a limit (true after a normalisation in front of a branch of bounded slope),
the stream after `block_count` blocks is at most the start plus
`block_count` times the limit, by the triangle inequality at every block
(`a_stream_fed_by_bounded_branches_grows_at_most_linearly`).
The ceiling is reached when every block adds the same vector
(`equal_branches_add_up_to_the_count_times_one_branch`), which is the case
at the start of a stack built from copies of one layer. When the vectors are
at right angles the sum grows only like the square root of the block count
(`branches_at_right_angles_add_in_squares`): the square of a sum is the
squares plus twice the overlaps, and the overlaps are zero.

**6. How deep must a convolution stack be to see a whole object?**
Call a layer a *window layer* of some radius when its output at a position
depends only on the inputs within that radius. A convolution, followed by any
function applied position by position, is one. Stack `layer_count` of them.
The output at a position depends on the layer below within the radius, and
each of those depends on the layer below that within the radius, so the output
depends on the input only within `layer_count × radius`
(`a_stack_of_window_layers_reads_a_window_of_depth_times_radius`).
With a radius of its own for every layer (kernels of different sizes, or a
dilation, which multiplies the radius of its layer) the same argument gives
the sum of the radii
(`a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii`).

## A second batch of pieces

**7. What does batch normalisation do with the rest of the batch?** The
normalised values of a batch add to zero
(`batch_normalised_values_of_a_batch_add_to_zero`), so they are not a function
of each example alone. In a batch of two the larger value always comes out as
exactly one, whatever the two values are
(`in_a_batch_of_two_batch_norm_keeps_only_which_example_is_larger`).

**8. How large can the memory of an LSTM get?** The two gates lie between zero
and one and the candidate between minus one and one, so the memory grows by at
most one at each step
(`the_memory_of_an_lstm_grows_by_at_most_one_at_each_step`).

**9. What does weight tying do before the blocks have learned anything?** The
last layer scores a token by the inner product with its embedding. If all
embeddings have one length, a stream that is still the embedding of the token
read scores that token above every other
(`with_tied_weights_a_stream_that_did_not_move_predicts_the_token_it_read`).

The causal mask and the key-value cache of the same batch are proved in
`LongContext.lean` (`causal_attention_layer_is_causal`,
`stored_outputs_stay_right_when_tokens_are_added`).

**10. What do strides and pooling do to the window?** A layer with a stride
reads around `stride * position`. In a stack every layer widens the window by
its reach times the product of the strides before it
(`a_stack_with_strides_and_pooling_reads_a_window_of_the_reaches_times_the_jumps`).

**11. What about Adam with an `eps`, and after the first step?** With a
gradient that does not change, every step is the learning rate times
`gradient / (|gradient| + eps)`
(`with_a_gradient_that_does_not_change_every_adam_step_is_the_rate_times_the_share_above_eps`).
With gradients of any kind, no step is larger than the learning rate times a
number that only the two decays and the step count set
(`no_adam_step_is_larger_than_the_rate_times_a_number_set_by_the_two_decays`),
and some gradients reach it
(`some_gradients_make_the_adam_step_reach_the_number_set_by_the_two_decays`).

**12. Why does a stack with a slope budget learn slowly under plain gradient
descent?** A branch scaled by `scale` has a gradient `scale` times as large,
and its output is scaled by `scale` again, so one step moves the stack by the
scale squared
(`one_gradient_step_moves_a_stack_of_scaled_branches_by_the_scale_squared`).
With the budget shared over the depth the whole stack moves one over the depth
as far, and the rate of the branch weights times the depth takes this out
(`a_stack_with_a_slope_budget_moves_one_over_the_depth_as_far_at_each_step`).
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.LinearAlgebra.Matrix.Rank
import «reading-the-proofs».«reading-a-proof».Style
import «fundamentals-skips-and-normalisation».«skips-and-normalisation».Residual
import «connection-to-the-shape-of-a-network».«capacity-and-compression».Mixtures

namespace SquigglyLine

open NNReal

/-! ## 1. A residual stack with a slope budget -/

/-- **A residual stack with a slope budget.** Give each of `layer_count`
branches the slope `budget / layer_count`. The stack is then at most
`e ^ budget` times as steep as its input, whatever the depth.
Python: `for branch in branches: x = x + branch(x) / len(branches)`. -/
theorem a_residual_stack_with_a_slope_budget_is_no_steeper_than_e_to_the_budget
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index)) :
    let stack             := RUN_RESIDUAL_LAYERS branches layer_count
    let stack_slope_limit := Real.toNNReal (Real.exp budget)
    LipschitzWith stack_slope_limit stack := by
  intro stack stack_slope_limit
  show LipschitzWith (Real.toNNReal (Real.exp budget))
    (RUN_RESIDUAL_LAYERS branches layer_count)
  have compound_growth :
      LipschitzWith ((1 + budget / layer_count) ^ layer_count)
        (RUN_RESIDUAL_LAYERS branches layer_count) :=
    residual_stack_slope_is_at_most_compound_growth
      each_branch_has_its_share layer_count
  refine compound_growth.weaken ?_
  rw [Real.le_toNNReal_iff_coe_le (Real.exp_pos _).le]
  push_cast
  have count_pos : (0 : ℝ) < layer_count := by exact_mod_cast layer_count_pos
  have share_nonneg : 0 ≤ (budget : ℝ) / layer_count :=
    div_nonneg budget.coe_nonneg count_pos.le
  have one_layer :
      1 + (budget : ℝ) / layer_count ≤ Real.exp ((budget : ℝ) / layer_count) := by
    have exp_is_above_its_tangent :=
      Real.add_one_le_exp ((budget : ℝ) / layer_count)
    linarith
  calc (1 + (budget : ℝ) / layer_count) ^ layer_count
      ≤ Real.exp ((budget : ℝ) / layer_count) ^ layer_count :=
        pow_le_pow_left₀ (by linarith) one_layer layer_count
    _ = Real.exp budget := by
        rw [← Real.exp_nat_mul]
        congr 1
        field_simp

/-- **The kept share of a stack with a slope budget.** A residual layer with a
branch of slope `budget / layer_count` keeps at least the share
`1 - budget / layer_count` of every distance. Over `layer_count` layers the
kept share is at least `1 - budget`, whatever the depth. -/
theorem kept_share_of_a_stack_with_a_slope_budget_is_at_least_one_minus_the_budget
    {budget : ℝ}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (budget_le_layer_count : budget ≤ layer_count) :
    let kept_share_of_one_layer := 1 - budget / layer_count
    let kept_share_of_the_stack := kept_share_of_one_layer ^ layer_count
    1 - budget ≤ kept_share_of_the_stack := by
  intro kept_share_of_one_layer kept_share_of_the_stack
  show 1 - budget ≤ (1 - budget / layer_count) ^ layer_count
  have count_pos : (0 : ℝ) < layer_count := by exact_mod_cast layer_count_pos
  have share_le_one : budget / layer_count ≤ 1 := by
    rw [div_le_one count_pos]
    exact budget_le_layer_count
  have bernoulli :=
    one_add_mul_le_pow (a := -(budget / layer_count)) (by linarith) layer_count
  have left_side :
      1 + (layer_count : ℝ) * -(budget / layer_count) = 1 - budget := by
    field_simp
    ring
  have right_side :
      1 + -(budget / layer_count) = 1 - budget / layer_count := by ring
  rw [left_side, right_side] at bernoulli
  exact bernoulli

/-- **A residual stack with a slope budget keeps its inputs apart.** With
branches of slope `budget / layer_count` and a budget of at most one, two
outputs of the stack are at least `1 - budget` of the distance between their
inputs, whatever the depth. Each layer keeps the share
`1 - budget / layer_count`
(`a_stack_of_different_residual_layers_keeps_the_kept_share_to_the_depth`),
and the product of the shares is at least `1 - budget`. -/
theorem a_residual_stack_with_a_slope_budget_keeps_one_minus_the_budget_of_every_distance
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (budget_le_one : budget ≤ 1)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    (input other_input : Space) :
    (1 - (budget : ℝ)) * dist input other_input
      ≤ dist (RUN_RESIDUAL_LAYERS branches layer_count input)
          (RUN_RESIDUAL_LAYERS branches layer_count other_input) := by
  have count_pos : (0 : ℝ) < layer_count := by exact_mod_cast layer_count_pos
  have one_le_count : (1 : ℝ) ≤ layer_count := by exact_mod_cast layer_count_pos
  have budget_le_one_as_real : (budget : ℝ) ≤ 1 := by exact_mod_cast budget_le_one
  have share_le_one : budget / (layer_count : ℝ≥0) ≤ 1 := by
    rw [← NNReal.coe_le_coe]
    push_cast
    rw [div_le_one count_pos]
    linarith
  have shares_multiply :=
    a_stack_of_different_residual_layers_keeps_the_kept_share_to_the_depth
      each_branch_has_its_share share_le_one layer_count input other_input
  push_cast at shares_multiply
  have product_of_the_shares :
      1 - (budget : ℝ) ≤ (1 - (budget : ℝ) / layer_count) ^ layer_count :=
    kept_share_of_a_stack_with_a_slope_budget_is_at_least_one_minus_the_budget
      layer_count layer_count_pos (by linarith)
  calc (1 - (budget : ℝ)) * dist input other_input
      ≤ (1 - (budget : ℝ) / layer_count) ^ layer_count * dist input other_input :=
        mul_le_mul_of_nonneg_right product_of_the_shares dist_nonneg
    _ ≤ _ := shares_multiply

/-! ## 2. The first step of Adam -/

/-- **The first step of Adam has the size of the learning rate.** With the bias
correction and no `eps`, the first step is the learning rate times the gradient
over its own size. A gradient of `1e-8` moves its weight as far as a gradient
of `1e8`.
Python: `torch.optim.Adam(params, lr=learning_rate, eps=0)`, step one. -/
theorem first_adam_step_has_the_size_of_the_learning_rate
    {gradient : ℝ}
    (gradient_ne_zero : gradient ≠ 0)
    (learning_rate first_decay second_decay : ℝ)
    (first_decay_lt_one : first_decay < 1)
    (second_decay_lt_one : second_decay < 1) :
    let first_average    := (1 - first_decay) * gradient
    let second_average   := (1 - second_decay) * gradient ^ 2
    let corrected_first  := first_average / (1 - first_decay ^ 1)
    let corrected_second := second_average / (1 - second_decay ^ 1)
    let step := learning_rate * corrected_first / Real.sqrt corrected_second
    |step| = |learning_rate| := by
  intro first_average second_average corrected_first corrected_second step
  show |learning_rate * ((1 - first_decay) * gradient / (1 - first_decay ^ 1))
      / Real.sqrt ((1 - second_decay) * gradient ^ 2 / (1 - second_decay ^ 1))|
    = |learning_rate|
  have first_share_ne_zero : 1 - first_decay ≠ 0 := by
    have : 0 < 1 - first_decay := by linarith
    exact this.ne'
  have second_share_ne_zero : 1 - second_decay ≠ 0 := by
    have : 0 < 1 - second_decay := by linarith
    exact this.ne'
  have corrected_first_is_the_gradient :
      (1 - first_decay) * gradient / (1 - first_decay ^ 1) = gradient := by
    rw [pow_one]
    field_simp
  have corrected_second_is_its_square :
      (1 - second_decay) * gradient ^ 2 / (1 - second_decay ^ 1) = gradient ^ 2 := by
    rw [pow_one]
    field_simp
  rw [corrected_first_is_the_gradient, corrected_second_is_its_square,
    Real.sqrt_sq_eq_abs, abs_div, abs_mul, abs_abs]
  have size_ne_zero : |gradient| ≠ 0 := abs_ne_zero.mpr gradient_ne_zero
  field_simp

/-! ## 3. A low-rank adapter (LoRA) -/

/-- **A low-rank adapter changes the weights by a matrix of at most its rank.**
Python: `adapted = frozen + up @ down`, with `up.shape == (out, r)` and
`down.shape == (r, inp)`; then `matrix_rank(adapted - frozen) <= r`. -/
theorem low_rank_adapter_changes_the_weights_by_a_matrix_of_at_most_its_rank
    {out_size in_size adapter_rank : ℕ}
    (frozen_weights : Matrix (Fin out_size) (Fin in_size) ℝ)
    (up : Matrix (Fin out_size) (Fin adapter_rank) ℝ)
    (down : Matrix (Fin adapter_rank) (Fin in_size) ℝ) :
    let adapted_weights := frozen_weights + up * down
    let weight_change   := adapted_weights - frozen_weights
    weight_change.rank ≤ adapter_rank := by
  intro adapted_weights weight_change
  show (frozen_weights + up * down - frozen_weights).rank ≤ adapter_rank
  rw [add_sub_cancel_left]
  calc (up * down).rank
      ≤ up.rank := Matrix.rank_mul_le_left _ _
    _ ≤ Fintype.card (Fin adapter_rank) := Matrix.rank_le_card_width _
    _ = adapter_rank := Fintype.card_fin adapter_rank

/-- **A change of higher rank is out of reach.** If the change of the weights
that the new task needs has a rank above the rank of the adapter, no setting of
the adapter makes it. -/
theorem a_change_of_higher_rank_is_out_of_reach_of_the_adapter
    {out_size in_size adapter_rank : ℕ}
    (needed_change : Matrix (Fin out_size) (Fin in_size) ℝ)
    (needed_rank_is_higher : adapter_rank < needed_change.rank)
    (up : Matrix (Fin out_size) (Fin adapter_rank) ℝ)
    (down : Matrix (Fin adapter_rank) (Fin in_size) ℝ) :
    up * down ≠ needed_change := by
  intro adapter_makes_the_change
  have rank_of_the_adapter : (up * down).rank ≤ adapter_rank :=
    calc (up * down).rank
        ≤ up.rank := Matrix.rank_mul_le_left _ _
      _ ≤ Fintype.card (Fin adapter_rank) := Matrix.rank_le_card_width _
      _ = adapter_rank := Fintype.card_fin adapter_rank
  rw [adapter_makes_the_change] at rank_of_the_adapter
  omega

/-! ## 4. The heads of an attention layer -/

/-- **More heads at one width give score tables of lower rank.** A head of a
layer with `embedding_size` numbers and `head_count` heads scores every pair
of tokens through `embedding_size / head_count` numbers, so its table of
scores has at most that rank.
Python: `scores = queries @ keys.T`, with `queries.shape[1] == d // heads`. -/
theorem more_heads_at_one_width_give_score_tables_of_lower_rank
    {Token : Type*} [Fintype Token]
    (embedding_size head_count : ℕ)
    (queries keys : HiddenVectors Token (embedding_size / head_count)) :
    let score_table := queries * keys.transpose
    score_table.rank ≤ embedding_size / head_count := by
  intro score_table
  show (queries * keys.transpose).rank ≤ embedding_size / head_count
  exact softmax_bottleneck queries keys

/-- **A head of size one ranks the tokens in one order or its reverse.** With
one number per query and one per key, the score of a pair is their product.
Two queries of the same sign then put any two tokens in the same order.
Python: `scores = queries[:, None] * keys[None, :]`. -/
theorem a_head_of_size_one_ranks_the_tokens_in_one_order_or_its_reverse
    {Token : Type*}
    (queries keys : Token → ℝ)
    (query other_query : Token)
    (queries_have_the_same_sign : 0 < queries query * queries other_query)
    (token other_token : Token) :
    queries query * keys token ≤ queries query * keys other_token
      ↔ queries other_query * keys token ≤ queries other_query * keys other_token := by
  rcases lt_trichotomy (queries query) 0 with query_neg | query_zero | query_pos
  · have other_neg : queries other_query < 0 := by
      by_contra other_not_neg
      rw [not_lt] at other_not_neg
      nlinarith
    rw [mul_le_mul_left_of_neg query_neg, mul_le_mul_left_of_neg other_neg]
  · rw [query_zero, zero_mul] at queries_have_the_same_sign
    exact absurd queries_have_the_same_sign (lt_irrefl 0)
  · have other_pos : 0 < queries other_query := by
      by_contra other_not_pos
      rw [not_lt] at other_not_pos
      nlinarith
    have positive_factor_keeps_the_order :
        ∀ factor : ℝ, 0 < factor →
          (factor * keys token ≤ factor * keys other_token
            ↔ keys token ≤ keys other_token) :=
      fun factor factor_pos =>
        ⟨fun scaled => le_of_mul_le_mul_left scaled factor_pos,
          fun plain => mul_le_mul_of_nonneg_left plain factor_pos.le⟩
    rw [positive_factor_keeps_the_order _ query_pos,
      positive_factor_keeps_the_order _ other_pos]

/-! ## 5. The stream of a pre-norm transformer -/

/-- **A stream fed by bounded branches grows at most linearly.** If every
block adds at most `branch_size_limit` to the stream, the stream after
`block_count` blocks is at most its start plus `block_count` times the limit.
Python: `for block in blocks: stream = stream + block(norm(stream))`. -/
theorem a_stream_fed_by_bounded_branches_grows_at_most_linearly
    {Space : Type*} [NormedAddCommGroup Space]
    (stream : ℕ → Space)
    (branch_size_limit : ℝ)
    (each_block_adds_at_most_the_limit :
      ∀ block, ‖stream (block + 1) - stream block‖ ≤ branch_size_limit)
    (block_count : ℕ) :
    ‖stream block_count‖ ≤ ‖stream 0‖ + block_count * branch_size_limit := by
  induction block_count with
  | zero => simp
  | succ block_count earlier_blocks =>
    have split_the_stream :
        stream (block_count + 1)
          = stream block_count + (stream (block_count + 1) - stream block_count) := by
      abel
    have triangle :=
      norm_add_le (stream block_count)
        (stream (block_count + 1) - stream block_count)
    rw [← split_the_stream] at triangle
    have this_block := each_block_adds_at_most_the_limit block_count
    push_cast
    linarith

/-- **Equal branches add up to the count times one branch.** If every block
adds the same vector, the sum of `block_count` of them is `block_count` times
as large as one: the ceiling of the theorem above is reached.
Python: `torch.nn.TransformerEncoder` copies one layer, so at the start every
block has the same weights. -/
theorem equal_branches_add_up_to_the_count_times_one_branch
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (branch_output : Space)
    (block_count : ℕ) :
    ‖∑ _block ∈ Finset.range block_count, branch_output‖
      = block_count * ‖branch_output‖ := by
  rw [Finset.sum_const, Finset.card_range, RCLike.norm_nsmul (K := ℝ), nsmul_eq_mul]

/-- **Branches at right angles add in squares.** If the outputs of the blocks
are at right angles to each other and each has the size `branch_size`, the
square of the size of their sum is `block_count` times `branch_size ^ 2`: the
sum is only the square root of `block_count` times as large as one branch.
In plain English: the square of a sum is the squares plus twice the overlaps
(inner products), and here every overlap is zero. -/
theorem branches_at_right_angles_add_in_squares
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    (branch_outputs : ℕ → Space)
    (branch_size : ℝ)
    (branches_are_at_right_angles :
      ∀ block other_block, block ≠ other_block →
        inner ℝ (branch_outputs block) (branch_outputs other_block) = 0)
    (branches_have_one_size : ∀ block, ‖branch_outputs block‖ = branch_size)
    (block_count : ℕ) :
    ‖∑ block ∈ Finset.range block_count, branch_outputs block‖ ^ 2
      = block_count * branch_size ^ 2 := by
  induction block_count with
  | zero => simp
  | succ block_count earlier_blocks =>
    have no_overlap_with_the_new_branch :
        ∑ block ∈ Finset.range block_count,
          inner ℝ (branch_outputs block) (branch_outputs block_count) = 0 :=
      Finset.sum_eq_zero fun block block_is_earlier =>
        branches_are_at_right_angles block block_count
          (Finset.mem_range.mp block_is_earlier).ne
    rw [Finset.sum_range_succ, norm_add_sq_real, earlier_blocks, sum_inner,
      no_overlap_with_the_new_branch, branches_have_one_size]
    push_cast
    ring

/-! ## 6. The window of a convolution stack -/

/-- A layer whose output at a position depends only on the inputs within
`radius` of that position. A convolution with a kernel of `2 * radius + 1`
taps is one, and so is a convolution followed by a ReLU.
Python: `torch.nn.Conv1d(kernel_size=2 * radius + 1, padding=radius)`. -/
def READS_ONLY_A_WINDOW
    {Value : Type*}
    (radius : ℕ)
    (layer : (ℤ → Value) → (ℤ → Value)) : Prop :=
  ∀ (signal other_signal : ℤ → Value) (position : ℤ),
    (∀ offset : ℤ, |offset| ≤ (radius : ℤ) →
      signal (position + offset) = other_signal (position + offset)) →
    layer signal position = layer other_signal position

/-- A stack of layers on a signal, the first layer applied first.
Python: `for layer in layers[:layer_count]: signal = layer(signal)`. -/
def RUN_WINDOW_LAYERS
    {Value : Type*}
    (layers : ℕ → (ℤ → Value) → (ℤ → Value)) :
    ℕ → (ℤ → Value) → (ℤ → Value)
  | 0 => id
  | layer_index + 1 =>
    layers layer_index ∘ RUN_WINDOW_LAYERS layers layer_index

/-- **A stack of window layers reads a window of depth times radius.** The
output of `layer_count` layers at a position depends only on the inputs within
`layer_count * radius` of it. Nothing farther away can change it. -/
theorem a_stack_of_window_layers_reads_a_window_of_depth_times_radius
    {Value : Type*}
    {layers : ℕ → (ℤ → Value) → (ℤ → Value)}
    {radius : ℕ}
    (each_layer_reads_a_window :
      ∀ layer_index, READS_ONLY_A_WINDOW radius (layers layer_index))
    (layer_count : ℕ) :
    READS_ONLY_A_WINDOW (layer_count * radius)
      (RUN_WINDOW_LAYERS layers layer_count) := by
  unfold READS_ONLY_A_WINDOW at each_layer_reads_a_window ⊢
  induction layer_count with
  | zero =>
    intro signal other_signal position inputs_agree
    have at_the_position := inputs_agree 0 (by simp)
    simpa [RUN_WINDOW_LAYERS] using at_the_position
  | succ layer_count earlier_layers =>
    intro signal other_signal position inputs_agree
    show layers layer_count (RUN_WINDOW_LAYERS layers layer_count signal) position
      = layers layer_count
          (RUN_WINDOW_LAYERS layers layer_count other_signal) position
    apply each_layer_reads_a_window layer_count
    intro first_offset first_offset_is_small
    apply earlier_layers
    intro second_offset second_offset_is_small
    have total_offset_is_small :
        |first_offset + second_offset| ≤ (((layer_count + 1) * radius : ℕ) : ℤ) := by
      push_cast at second_offset_is_small ⊢
      rw [abs_le] at first_offset_is_small second_offset_is_small ⊢
      constructor <;>
        linarith [first_offset_is_small.1, first_offset_is_small.2,
          second_offset_is_small.1, second_offset_is_small.2]
    have agree_there :=
      inputs_agree (first_offset + second_offset) total_offset_is_small
    rwa [← add_assoc] at agree_there

/-- **Layers of different radii: the window is the sum of the radii.** With a
kernel of its own for every layer (or a dilation, which multiplies the radius
of its layer), the output at a position depends only on the inputs within the
sum of the radii.
Python: `window = 1 + 2 * sum(d * (k - 1) // 2 for k, d in zip(kernels, dilations))`. -/
theorem a_stack_of_window_layers_reads_a_window_of_the_sum_of_the_radii
    {Value : Type*}
    {layers : ℕ → (ℤ → Value) → (ℤ → Value)}
    {radii : ℕ → ℕ}
    (each_layer_reads_its_window :
      ∀ layer_index, READS_ONLY_A_WINDOW (radii layer_index) (layers layer_index))
    (layer_count : ℕ) :
    READS_ONLY_A_WINDOW (∑ layer_index ∈ Finset.range layer_count, radii layer_index)
      (RUN_WINDOW_LAYERS layers layer_count) := by
  unfold READS_ONLY_A_WINDOW at each_layer_reads_its_window ⊢
  induction layer_count with
  | zero =>
    intro signal other_signal position inputs_agree
    have at_the_position := inputs_agree 0 (by simp)
    simpa [RUN_WINDOW_LAYERS] using at_the_position
  | succ layer_count earlier_layers =>
    intro signal other_signal position inputs_agree
    show layers layer_count (RUN_WINDOW_LAYERS layers layer_count signal) position
      = layers layer_count
          (RUN_WINDOW_LAYERS layers layer_count other_signal) position
    apply each_layer_reads_its_window layer_count
    intro first_offset first_offset_is_small
    apply earlier_layers
    intro second_offset second_offset_is_small
    have total_offset_is_small :
        |first_offset + second_offset|
          ≤ ((∑ layer_index ∈ Finset.range (layer_count + 1), radii layer_index : ℕ) : ℤ) := by
      rw [Finset.sum_range_succ]
      push_cast at second_offset_is_small ⊢
      rw [abs_le] at first_offset_is_small second_offset_is_small ⊢
      constructor <;>
        linarith [first_offset_is_small.1, first_offset_is_small.2,
          second_offset_is_small.1, second_offset_is_small.2]
    have agree_there :=
      inputs_agree (first_offset + second_offset) total_offset_is_small
    rwa [← add_assoc] at agree_there

/-! ## 7. Batch normalisation -/

/-- One value of a batch after batch normalisation in training mode, with no
`eps` and no learned scale or shift: the value minus the mean of the batch,
over the square root of the mean square of that difference.
Python: `nn.BatchNorm1d(1, eps=0, affine=False)(values)[example]`. -/
noncomputable def NORMALISE_OVER_THE_BATCH
    {batch_size : ℕ}
    (values : Fin batch_size → ℝ)
    (example_index : Fin batch_size) : ℝ :=
  let batch_mean := (∑ other, values other) / batch_size
  let batch_variance := (∑ other, (values other - batch_mean) ^ 2) / batch_size
  (values example_index - batch_mean) / Real.sqrt batch_variance

/-- **The normalised values of a batch add to zero.** Whatever one example
comes out as, the others come out as minus that in total. So the output for an
example is not a function of the example alone. -/
theorem batch_normalised_values_of_a_batch_add_to_zero
    {batch_size : ℕ}
    (batch_size_pos : 0 < batch_size)
    (values : Fin batch_size → ℝ) :
    ∑ example_index, NORMALISE_OVER_THE_BATCH values example_index = 0 := by
  unfold NORMALISE_OVER_THE_BATCH
  have batch_size_ne_zero : (batch_size : ℝ) ≠ 0 := by
    exact_mod_cast batch_size_pos.ne'
  have differences_from_the_mean_add_to_zero :
      ∑ example_index, (values example_index - (∑ other, values other) / batch_size) = 0 := by
    rw [Finset.sum_sub_distrib, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
      nsmul_eq_mul, mul_div_cancel₀ _ batch_size_ne_zero, sub_self]
  rw [← Finset.sum_div, differences_from_the_mean_add_to_zero, zero_div]

/-- **In a batch of two, batch normalisation keeps only which example is
larger.** The larger of the two comes out as exactly one and the smaller as
minus one, whatever the two values are. The same value `0` comes out as `1`
next to `-1` and as `-1` next to `1`. -/
theorem in_a_batch_of_two_batch_norm_keeps_only_which_example_is_larger
    {larger smaller : ℝ}
    (smaller_lt_larger : smaller < larger) :
    let batch : Fin 2 → ℝ := ![larger, smaller]
    NORMALISE_OVER_THE_BATCH batch 0 = 1
      ∧ NORMALISE_OVER_THE_BATCH batch 1 = -1 := by
  intro batch
  have half_gap_pos : 0 < (larger - smaller) / 2 := by linarith
  have variance_is_half_gap_squared :
      (∑ other, (batch other - (∑ each, batch each) / ((2 : ℕ) : ℝ)) ^ 2) / ((2 : ℕ) : ℝ)
        = ((larger - smaller) / 2) ^ 2 := by
    simp [batch, Fin.sum_univ_two]
    ring
  have spread_is_half_gap :
      Real.sqrt ((∑ other, (batch other - (∑ each, batch each) / ((2 : ℕ) : ℝ)) ^ 2)
          / ((2 : ℕ) : ℝ))
        = (larger - smaller) / 2 := by
    rw [variance_is_half_gap_squared, Real.sqrt_sq half_gap_pos.le]
  constructor
  · unfold NORMALISE_OVER_THE_BATCH
    simp only []
    rw [spread_is_half_gap, div_eq_one_iff_eq half_gap_pos.ne']
    simp [batch, Fin.sum_univ_two]
    ring
  · unfold NORMALISE_OVER_THE_BATCH
    simp only []
    rw [spread_is_half_gap, div_eq_iff half_gap_pos.ne']
    simp [batch, Fin.sum_univ_two]
    ring

/-! ## 8. The memory of an LSTM -/

/-- **The memory of an LSTM grows by at most one at each step.** The forget
gate and the input gate lie between zero and one, and the candidate between
minus one and one, as the sigmoid and `tanh` of `torch.nn.LSTM` give them. The
gates may depend on the inputs and the hidden state in any way. -/
theorem the_memory_of_an_lstm_grows_by_at_most_one_at_each_step
    (forget_gates input_gates candidates : ℕ → ℝ)
    (forget_gate_is_a_share : ∀ step, 0 ≤ forget_gates step ∧ forget_gates step ≤ 1)
    (input_gate_is_a_share : ∀ step, 0 ≤ input_gates step ∧ input_gates step ≤ 1)
    (candidate_is_at_most_one : ∀ step, |candidates step| ≤ 1)
    (step_count : ℕ)
    (cell : ℝ) :
    |RUN_CELL forget_gates input_gates candidates step_count cell| ≤ |cell| + step_count := by
  induction step_count with
  | zero => simp [RUN_CELL]
  | succ step_count earlier_steps =>
    have kept_part_is_no_larger :
        |forget_gates step_count
            * RUN_CELL forget_gates input_gates candidates step_count cell|
          ≤ |cell| + step_count := by
      rw [abs_mul, abs_of_nonneg (forget_gate_is_a_share step_count).1]
      exact le_trans
        (mul_le_of_le_one_left (abs_nonneg _) (forget_gate_is_a_share step_count).2)
        earlier_steps
    have added_part_is_at_most_one :
        |input_gates step_count * candidates step_count| ≤ 1 := by
      rw [abs_mul, abs_of_nonneg (input_gate_is_a_share step_count).1]
      exact le_trans
        (mul_le_of_le_one_left (abs_nonneg _) (input_gate_is_a_share step_count).2)
        (candidate_is_at_most_one step_count)
    rw [RUN_CELL, UPDATE_CELL]
    push_cast
    calc |forget_gates step_count
              * RUN_CELL forget_gates input_gates candidates step_count cell
            + input_gates step_count * candidates step_count|
        ≤ |forget_gates step_count
              * RUN_CELL forget_gates input_gates candidates step_count cell|
            + |input_gates step_count * candidates step_count| := abs_add_le _ _
      _ ≤ |cell| + (step_count + 1) := by linarith

/-! ## 9. Weight tying -/

/-- **With tied weights, a stream that did not move predicts the token it
read.** The last layer scores a token by the inner product of the stream with
the embedding of that token. If all embeddings have one length and the stream
is still the embedding of `token_read`, that token scores above every token
with another embedding.
Python: `logits = embedding.weight @ embedding(token_read)`. -/
theorem with_tied_weights_a_stream_that_did_not_move_predicts_the_token_it_read
    {Token Stream : Type*} [NormedAddCommGroup Stream] [InnerProductSpace ℝ Stream]
    (embedding : Token → Stream)
    (length : ℝ)
    (every_embedding_has_one_length : ∀ token, ‖embedding token‖ = length)
    (token_read other_token : Token)
    (embeddings_differ : embedding other_token ≠ embedding token_read) :
    let score := fun token => inner ℝ (embedding token) (embedding token_read)
    score other_token < score token_read := by
  intro score
  show inner ℝ (embedding other_token) (embedding token_read)
    < inner ℝ (embedding token_read) (embedding token_read)
  have squared_gap_is_positive :
      0 < ‖embedding other_token - embedding token_read‖ ^ 2 :=
    pow_pos (norm_pos_iff.mpr (sub_ne_zero.mpr embeddings_differ)) 2
  rw [norm_sub_sq_real, every_embedding_has_one_length, every_embedding_has_one_length]
    at squared_gap_is_positive
  rw [real_inner_self_eq_norm_sq, every_embedding_has_one_length]
  linarith

/-! ## 10. Strides and pooling -/

/-- A layer with a stride: its output at `position` depends only on the inputs
from `stride * position - reach_left` to `stride * position + reach_right`. A
convolution or a pooling layer with a kernel of `k` taps and stride `s` is one,
with `reach_left = 0` and `reach_right = k - 1`, or with the two shifted by the
padding.
Python: `nn.MaxPool1d(kernel_size=k, stride=s)`. -/
def READS_ONLY_A_STRIDED_WINDOW
    {Value : Type*}
    (stride reach_left reach_right : ℕ)
    (layer : (ℤ → Value) → (ℤ → Value)) : Prop :=
  ∀ (signal other_signal : ℤ → Value) (position : ℤ),
    (∀ offset : ℤ, -(reach_left : ℤ) ≤ offset → offset ≤ (reach_right : ℤ) →
      signal (stride * position + offset) = other_signal (stride * position + offset)) →
    layer signal position = layer other_signal position

/-- How many input positions one step of the output of the first `layer_count`
layers stands for: the product of their strides.
Python: `jump = math.prod(strides[:layer_count])`. -/
def JUMP_AFTER
    (strides : ℕ → ℕ)
    (layer_count : ℕ) : ℕ :=
  ∏ layer_index ∈ Finset.range layer_count, strides layer_index

/-- **A stack with strides and pooling reads a window of the reaches times the
jumps.** The output at `position` depends only on the inputs around
`jump * position`, and every layer widens the window by its own reach times the
product of the strides before it. So the window has
`1 + sum of (reach_left + reach_right) * jump` positions.
Python: `window = 1 + sum((k - 1) * d * prod(strides[:i]) for i, (k, d) in enumerate(layers))`. -/
theorem a_stack_with_strides_and_pooling_reads_a_window_of_the_reaches_times_the_jumps
    {Value : Type*}
    {layers : ℕ → (ℤ → Value) → (ℤ → Value)}
    {strides reaches_left reaches_right : ℕ → ℕ}
    (each_layer_reads_its_window :
      ∀ layer_index, READS_ONLY_A_STRIDED_WINDOW (strides layer_index)
        (reaches_left layer_index) (reaches_right layer_index) (layers layer_index))
    (layer_count : ℕ) :
    let jump       := JUMP_AFTER strides layer_count
    let left_edge  := ∑ layer_index ∈ Finset.range layer_count,
      reaches_left layer_index * JUMP_AFTER strides layer_index
    let right_edge := ∑ layer_index ∈ Finset.range layer_count,
      reaches_right layer_index * JUMP_AFTER strides layer_index
    READS_ONLY_A_STRIDED_WINDOW jump left_edge right_edge
      (RUN_WINDOW_LAYERS layers layer_count) := by
  intro jump left_edge right_edge
  simp only [jump, left_edge, right_edge]
  clear jump left_edge right_edge
  unfold READS_ONLY_A_STRIDED_WINDOW at each_layer_reads_its_window ⊢
  induction layer_count with
  | zero =>
    intro signal other_signal position inputs_agree
    have at_the_position := inputs_agree 0 (by simp) (by simp)
    simpa [RUN_WINDOW_LAYERS, JUMP_AFTER] using at_the_position
  | succ layer_count earlier_layers =>
    intro signal other_signal position inputs_agree
    show layers layer_count (RUN_WINDOW_LAYERS layers layer_count signal) position
      = layers layer_count
          (RUN_WINDOW_LAYERS layers layer_count other_signal) position
    apply each_layer_reads_its_window layer_count
    intro first_offset first_at_least first_at_most
    apply earlier_layers
    intro second_offset second_at_least second_at_most
    have jump_step :
        JUMP_AFTER strides (layer_count + 1)
          = JUMP_AFTER strides layer_count * strides layer_count :=
      Finset.prod_range_succ _ _
    have jump_nonneg : (0 : ℤ) ≤ (JUMP_AFTER strides layer_count : ℤ) := Int.natCast_nonneg _
    have first_part_at_least :
        -((reaches_left layer_count : ℤ) * JUMP_AFTER strides layer_count)
          ≤ JUMP_AFTER strides layer_count * first_offset := by
      nlinarith
    have first_part_at_most :
        (JUMP_AFTER strides layer_count : ℤ) * first_offset
          ≤ (reaches_right layer_count : ℤ) * JUMP_AFTER strides layer_count := by
      nlinarith
    have agree_there := inputs_agree
      (JUMP_AFTER strides layer_count * first_offset + second_offset)
      (by rw [Finset.sum_range_succ]; push_cast at second_at_least ⊢; linarith)
      (by rw [Finset.sum_range_succ]; push_cast at second_at_most ⊢; linarith)
    have same_input_position :
        (JUMP_AFTER strides layer_count : ℤ)
              * ((strides layer_count : ℤ) * position + first_offset) + second_offset
          = (JUMP_AFTER strides (layer_count + 1) : ℤ) * position
              + (JUMP_AFTER strides layer_count * first_offset + second_offset) := by
      rw [jump_step]
      push_cast
      ring
    rw [same_input_position]
    exact agree_there

/-! ## 11. Adam with an `eps`, and after the first step -/

/-- The running average that Adam keeps, after `step_count` steps: it starts at
zero, and each step keeps the share `decay` of it and adds the share
`1 - decay` of the new value.
Python: `average = decay * average + (1 - decay) * value`. -/
def RUNNING_AVERAGE
    (decay : ℝ)
    (values : ℕ → ℝ) : ℕ → ℝ
  | 0 => 0
  | step + 1 => decay * RUNNING_AVERAGE decay values step + (1 - decay) * values step

/-- The weight of the gradient of step `earlier_step` in the average after
`step_count` steps, after the bias correction. -/
noncomputable def WEIGHT_IN_THE_AVERAGE
    (decay : ℝ)
    (step_count earlier_step : ℕ) : ℝ :=
  (1 - decay) * decay ^ (step_count - 1 - earlier_step) / (1 - decay ^ step_count)

/-- The running average is the sum of the values, each with the share
`1 - decay` and one factor `decay` for every step since. -/
theorem the_running_average_is_the_sum_of_the_values_each_decayed_for_its_age
    (decay : ℝ)
    (values : ℕ → ℝ)
    (step_count : ℕ) :
    RUNNING_AVERAGE decay values step_count
      = ∑ earlier_step ∈ Finset.range step_count,
          (1 - decay) * decay ^ (step_count - 1 - earlier_step) * values earlier_step := by
  induction step_count with
  | zero => simp [RUNNING_AVERAGE]
  | succ step_count earlier_steps =>
    rw [RUNNING_AVERAGE, earlier_steps, Finset.sum_range_succ, Finset.mul_sum]
    have newest : step_count + 1 - 1 - step_count = 0 := by omega
    rw [newest, pow_zero, mul_one]
    congr 1
    refine Finset.sum_congr rfl fun earlier_step is_earlier => ?_
    have is_before := Finset.mem_range.mp is_earlier
    have one_step_older :
        step_count + 1 - 1 - earlier_step = (step_count - 1 - earlier_step) + 1 := by omega
    rw [one_step_older, pow_succ]
    ring

/-- The size of the step of Adam after `step_count` steps, with the bias
correction and an `eps`.
Python: `lr * corrected_first / (sqrt(corrected_second) + eps)`. -/
noncomputable def ADAM_STEP_AFTER
    (learning_rate first_decay second_decay eps : ℝ)
    (gradients : ℕ → ℝ)
    (step_count : ℕ) : ℝ :=
  let corrected_first :=
    RUNNING_AVERAGE first_decay gradients step_count / (1 - first_decay ^ step_count)
  let corrected_second :=
    RUNNING_AVERAGE second_decay (fun step => gradients step ^ 2) step_count
      / (1 - second_decay ^ step_count)
  learning_rate * corrected_first / (Real.sqrt corrected_second + eps)

/-- **With a gradient that does not change, every Adam step has the size of the
first.** With an `eps`, each step is the learning rate times
`gradient / (|gradient| + eps)`: the whole learning rate when `eps` is zero, a
share `|gradient| / (|gradient| + eps)` of it when it is not. A gradient of
`99 * eps` or more keeps `99` percent. -/
theorem with_a_gradient_that_does_not_change_every_adam_step_is_the_rate_times_the_share_above_eps
    {first_decay second_decay : ℝ}
    (first_decay_nonneg : 0 ≤ first_decay) (first_decay_lt_one : first_decay < 1)
    (second_decay_nonneg : 0 ≤ second_decay) (second_decay_lt_one : second_decay < 1)
    (learning_rate eps gradient : ℝ)
    {step_count : ℕ}
    (at_least_one_step : step_count ≠ 0) :
    ADAM_STEP_AFTER learning_rate first_decay second_decay eps (fun _ => gradient) step_count
      = learning_rate * gradient / (|gradient| + eps) := by
  have average_of_one_value :
      ∀ (decay value : ℝ) (count : ℕ),
        RUNNING_AVERAGE decay (fun _ => value) count = (1 - decay ^ count) * value := by
    intro decay value count
    induction count with
    | zero => simp [RUNNING_AVERAGE]
    | succ count earlier =>
      rw [RUNNING_AVERAGE, earlier, pow_succ]
      ring
  have first_correction_ne_zero : 1 - first_decay ^ step_count ≠ 0 := by
    have := pow_lt_one₀ first_decay_nonneg first_decay_lt_one at_least_one_step
    linarith
  have second_correction_ne_zero : 1 - second_decay ^ step_count ≠ 0 := by
    have := pow_lt_one₀ second_decay_nonneg second_decay_lt_one at_least_one_step
    linarith
  unfold ADAM_STEP_AFTER
  simp only [average_of_one_value]
  rw [mul_div_cancel_left₀ _ first_correction_ne_zero,
    mul_div_cancel_left₀ _ second_correction_ne_zero, Real.sqrt_sq_eq_abs]

/-- **No Adam step is larger than the learning rate times a number set by the
two decays.** Whatever the gradients of all the steps so far, and whatever
`eps` is at least zero, the step is at most the learning rate times the square
root of the sum, over the steps, of the squared weight of the step in the first
average over its weight in the second. -/
theorem no_adam_step_is_larger_than_the_rate_times_a_number_set_by_the_two_decays
    {first_decay second_decay eps : ℝ}
    (second_decay_pos : 0 < second_decay) (second_decay_lt_one : second_decay < 1)
    (eps_nonneg : 0 ≤ eps)
    (learning_rate : ℝ)
    (gradients : ℕ → ℝ)
    {step_count : ℕ}
    (at_least_one_step : step_count ≠ 0) :
    let ceiling := ∑ earlier_step ∈ Finset.range step_count,
      WEIGHT_IN_THE_AVERAGE first_decay step_count earlier_step ^ 2
        / WEIGHT_IN_THE_AVERAGE second_decay step_count earlier_step
    |ADAM_STEP_AFTER learning_rate first_decay second_decay eps gradients step_count|
      ≤ |learning_rate| * Real.sqrt ceiling := by
  intro ceiling
  set first_weight := WEIGHT_IN_THE_AVERAGE first_decay step_count with first_weight_def
  set second_weight := WEIGHT_IN_THE_AVERAGE second_decay step_count with second_weight_def
  have corrected_is_a_sum :
      ∀ (decay : ℝ) (values : ℕ → ℝ),
        RUNNING_AVERAGE decay values step_count / (1 - decay ^ step_count)
          = ∑ earlier_step ∈ Finset.range step_count,
              WEIGHT_IN_THE_AVERAGE decay step_count earlier_step * values earlier_step := by
    intro decay values
    rw [the_running_average_is_the_sum_of_the_values_each_decayed_for_its_age,
      Finset.sum_div]
    refine Finset.sum_congr rfl fun earlier_step _ => ?_
    unfold WEIGHT_IN_THE_AVERAGE
    ring
  have second_weight_pos : ∀ earlier_step, 0 < second_weight earlier_step := by
    intro earlier_step
    have correction_pos : 0 < 1 - second_decay ^ step_count := by
      have := pow_lt_one₀ second_decay_pos.le second_decay_lt_one at_least_one_step
      linarith
    have share_pos : 0 < 1 - second_decay := by linarith
    exact div_pos (mul_pos share_pos (pow_pos second_decay_pos _)) correction_pos
  set first_average := ∑ earlier_step ∈ Finset.range step_count,
    first_weight earlier_step * gradients earlier_step with first_average_def
  set second_average := ∑ earlier_step ∈ Finset.range step_count,
    second_weight earlier_step * gradients earlier_step ^ 2 with second_average_def
  have step_in_sums :
      ADAM_STEP_AFTER learning_rate first_decay second_decay eps gradients step_count
        = learning_rate * first_average / (Real.sqrt second_average + eps) := by
    unfold ADAM_STEP_AFTER
    simp only [corrected_is_a_sum]
    rfl
  have ceiling_nonneg : 0 ≤ ceiling :=
    Finset.sum_nonneg fun earlier_step _ =>
      div_nonneg (sq_nonneg _) (second_weight_pos earlier_step).le
  have second_average_nonneg : 0 ≤ second_average :=
    Finset.sum_nonneg fun earlier_step _ =>
      mul_nonneg (second_weight_pos earlier_step).le (sq_nonneg _)
  have cauchy_schwarz : first_average ^ 2 ≤ ceiling * second_average := by
    refine Finset.sum_sq_le_sum_mul_sum_of_sq_le_mul (Finset.range step_count)
      (fun earlier_step _ => div_nonneg (sq_nonneg _) (second_weight_pos earlier_step).le)
      (fun earlier_step _ => mul_nonneg (second_weight_pos earlier_step).le (sq_nonneg _))
      (fun earlier_step _ => le_of_eq ?_)
    rw [div_mul_eq_mul_div, eq_div_iff (second_weight_pos earlier_step).ne']
    ring
  have average_is_under_the_root :
      |first_average| ≤ Real.sqrt ceiling * Real.sqrt second_average := by
    rw [← Real.sqrt_mul ceiling_nonneg, ← Real.sqrt_sq_eq_abs]
    exact Real.sqrt_le_sqrt cauchy_schwarz
  rw [step_in_sums, abs_div, abs_mul,
    abs_of_nonneg (add_nonneg (Real.sqrt_nonneg _) eps_nonneg)]
  rcases eq_or_lt_of_le (add_nonneg (Real.sqrt_nonneg second_average) eps_nonneg) with
    zero_below | positive_below
  · rw [← zero_below, div_zero]
    exact mul_nonneg (abs_nonneg _) (Real.sqrt_nonneg _)
  · rw [div_le_iff₀ positive_below]
    have average_is_small :
        |first_average| ≤ Real.sqrt ceiling * (Real.sqrt second_average + eps) :=
      le_trans average_is_under_the_root
        (mul_le_mul_of_nonneg_left (le_add_of_nonneg_right eps_nonneg) (Real.sqrt_nonneg _))
    calc |learning_rate| * |first_average|
        ≤ |learning_rate| * (Real.sqrt ceiling * (Real.sqrt second_average + eps)) :=
          mul_le_mul_of_nonneg_left average_is_small (abs_nonneg _)
      _ = |learning_rate| * Real.sqrt ceiling * (Real.sqrt second_average + eps) := by ring

/-- **Some gradients make the Adam step reach that number.** Feed each step the
ratio of its weight in the first average to its weight in the second. With no
`eps` the step is then exactly the learning rate times the square root of the
sum, so the ceiling of
`no_adam_step_is_larger_than_the_rate_times_a_number_set_by_the_two_decays`
cannot be lowered. -/
theorem some_gradients_make_the_adam_step_reach_the_number_set_by_the_two_decays
    {first_decay second_decay : ℝ}
    (second_decay_pos : 0 < second_decay) (second_decay_lt_one : second_decay < 1)
    (learning_rate : ℝ)
    {step_count : ℕ}
    (at_least_one_step : step_count ≠ 0) :
    let ceiling := ∑ earlier_step ∈ Finset.range step_count,
      WEIGHT_IN_THE_AVERAGE first_decay step_count earlier_step ^ 2
        / WEIGHT_IN_THE_AVERAGE second_decay step_count earlier_step
    let gradients := fun earlier_step =>
      WEIGHT_IN_THE_AVERAGE first_decay step_count earlier_step
        / WEIGHT_IN_THE_AVERAGE second_decay step_count earlier_step
    ADAM_STEP_AFTER learning_rate first_decay second_decay 0 gradients step_count
      = learning_rate * Real.sqrt ceiling := by
  intro ceiling gradients
  have corrected_is_a_sum :
      ∀ (decay : ℝ) (values : ℕ → ℝ),
        RUNNING_AVERAGE decay values step_count / (1 - decay ^ step_count)
          = ∑ earlier_step ∈ Finset.range step_count,
              WEIGHT_IN_THE_AVERAGE decay step_count earlier_step * values earlier_step := by
    intro decay values
    rw [the_running_average_is_the_sum_of_the_values_each_decayed_for_its_age,
      Finset.sum_div]
    refine Finset.sum_congr rfl fun earlier_step _ => ?_
    unfold WEIGHT_IN_THE_AVERAGE
    ring
  have second_weight_pos :
      ∀ earlier_step, 0 < WEIGHT_IN_THE_AVERAGE second_decay step_count earlier_step := by
    intro earlier_step
    have correction_pos : 0 < 1 - second_decay ^ step_count := by
      have := pow_lt_one₀ second_decay_pos.le second_decay_lt_one at_least_one_step
      linarith
    have share_pos : 0 < 1 - second_decay := by linarith
    exact div_pos (mul_pos share_pos (pow_pos second_decay_pos _)) correction_pos
  have first_is_the_ceiling :
      ∑ earlier_step ∈ Finset.range step_count,
          WEIGHT_IN_THE_AVERAGE first_decay step_count earlier_step * gradients earlier_step
        = ceiling := by
    refine Finset.sum_congr rfl fun earlier_step _ => ?_
    simp only [gradients]
    ring
  have second_is_the_ceiling :
      ∑ earlier_step ∈ Finset.range step_count,
          WEIGHT_IN_THE_AVERAGE second_decay step_count earlier_step
            * gradients earlier_step ^ 2
        = ceiling := by
    refine Finset.sum_congr rfl fun earlier_step _ => ?_
    have := (second_weight_pos earlier_step).ne'
    simp only [gradients]
    field_simp
  have ceiling_nonneg : 0 ≤ ceiling :=
    Finset.sum_nonneg fun earlier_step _ =>
      div_nonneg (sq_nonneg _) (second_weight_pos earlier_step).le
  unfold ADAM_STEP_AFTER
  simp only [corrected_is_a_sum]
  rw [first_is_the_ceiling, second_is_the_ceiling, add_zero, mul_div_assoc,
    Real.div_sqrt]

/-! ## 12. A scaled branch learns slowly under gradient descent -/

/-- **One gradient step moves a stack of scaled branches by the scale squared.**
Let the output of the stack be a number to which every branch adds `scale`
times the inner product of its weights with its features, and take one step of
gradient descent on the weights, `loss_slope` being the derivative of the loss
by the output. The output moves by `rate * loss_slope` times the scale squared
times the sum of the squared feature sizes: the scale enters once through the
gradient and once through the branch.
Python: `output = base + scale * sum(w[k] @ phi[k] for k in range(depth))`. -/
theorem one_gradient_step_moves_a_stack_of_scaled_branches_by_the_scale_squared
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    {depth : ℕ}
    (weights features : Fin depth → Space)
    (base scale rate loss_slope : ℝ) :
    let output := fun branch_weights : Fin depth → Space =>
      base + ∑ branch, scale * inner ℝ (branch_weights branch) (features branch)
    let stepped_weights := fun branch =>
      weights branch - (rate * (loss_slope * scale)) • features branch
    output stepped_weights - output weights
      = -(rate * loss_slope * (scale ^ 2 * ∑ branch, ‖features branch‖ ^ 2)) := by
  intro output stepped_weights
  show (base + ∑ branch, scale * inner ℝ
          (weights branch - (rate * (loss_slope * scale)) • features branch) (features branch))
      - (base + ∑ branch, scale * inner ℝ (weights branch) (features branch))
    = -(rate * loss_slope * (scale ^ 2 * ∑ branch, ‖features branch‖ ^ 2))
  have one_branch :
      ∀ branch, scale * inner ℝ
          (weights branch - (rate * (loss_slope * scale)) • features branch) (features branch)
        = scale * inner ℝ (weights branch) (features branch)
          - rate * loss_slope * scale ^ 2 * ‖features branch‖ ^ 2 := by
    intro branch
    rw [inner_sub_left, real_inner_smul_left, real_inner_self_eq_norm_sq]
    ring
  simp only [one_branch]
  rw [Finset.sum_sub_distrib]
  simp only [← Finset.mul_sum]
  ring

/-- **With a slope budget the whole stack moves one over the depth as far.**
Give every branch the scale `budget / depth` and let all features have one size.
One gradient step then moves the output by one over the depth times what one
branch of scale `budget` would move it. Raising the rate of the branch weights
by the factor `depth` takes the depth out. -/
theorem a_stack_with_a_slope_budget_moves_one_over_the_depth_as_far_at_each_step
    {Space : Type*} [NormedAddCommGroup Space] [InnerProductSpace ℝ Space]
    {depth : ℕ}
    (depth_pos : 0 < depth)
    (weights features : Fin depth → Space)
    (feature_size : ℝ)
    (features_have_one_size : ∀ branch, ‖features branch‖ = feature_size)
    (base budget rate loss_slope : ℝ) :
    let scale := budget / depth
    let output := fun branch_weights : Fin depth → Space =>
      base + ∑ branch, scale * inner ℝ (branch_weights branch) (features branch)
    let stepped_with := fun step_rate : ℝ => fun branch =>
      weights branch - (step_rate * (loss_slope * scale)) • features branch
    let move_of_one_branch := -(rate * loss_slope * (budget ^ 2 * feature_size ^ 2))
    output (stepped_with rate) - output weights = move_of_one_branch / depth
      ∧ output (stepped_with (rate * depth)) - output weights = move_of_one_branch := by
  intro scale output stepped_with move_of_one_branch
  have depth_ne_zero : (depth : ℝ) ≠ 0 := by exact_mod_cast depth_pos.ne'
  have move_at :
      ∀ step_rate : ℝ, output (stepped_with step_rate) - output weights
        = -(step_rate * loss_slope * (scale ^ 2 * ((depth : ℝ) * feature_size ^ 2))) := by
    intro step_rate
    have move := one_gradient_step_moves_a_stack_of_scaled_branches_by_the_scale_squared
      weights features base scale step_rate loss_slope
    simp only [features_have_one_size, Finset.sum_const, Finset.card_univ,
      Fintype.card_fin, nsmul_eq_mul] at move
    exact move
  constructor
  · rw [move_at]
    simp only [scale, move_of_one_branch]
    field_simp
  · rw [move_at]
    simp only [scale, move_of_one_branch]
    field_simp

end SquigglyLine
