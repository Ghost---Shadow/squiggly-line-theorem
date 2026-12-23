/-
# Real architectures: six questions, thirteen theorems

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

end SquigglyLine
