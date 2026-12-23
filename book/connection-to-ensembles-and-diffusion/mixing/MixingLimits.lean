/-
What the page "Mixing: graph networks, diffusion schedules, augmentation,
guidance" had left open: sparse graphs, a link back to the input, the noise
of a baseline, and how often random directions overlap. (That an averaged
model ignores the moves it was averaged over is
`averaged_model_ignores_the_moves`, in `Mixing.lean`.)

In plain English.

* **A sparse graph mixes in blocks.** `block_size` layers are one layer whose
  weights are the matrix of the layer to the power `block_size`. Its rows
  still add to one. If all its entries have a floor, `depth_blurs_the_nodes`
  applies to blocks.
* **When there is a floor.** Let each node give itself some weight and let
  every node reach every other along edges of positive weight. A path of
  length `k` makes the `k`-th power positive there, and the self weight keeps
  it positive for every larger power. There are finitely many pairs, so one
  power is positive everywhere. Without the self weight this can fail: two
  nodes that swap their values never come together.
* **A link to the input.** The layer `(1 - share) * input + share * W values`
  moves two sets of values apart by at most `share` times their largest gap,
  so it has one fixed point and the layers approach it. If the fixed point
  were the same number at every node, `W` would leave it alone, and the fixed
  point equation would give `input` = that number at every node. So an input
  that differs between two nodes leaves a spread at the fixed point.
* **A baseline.** The push is `(reward - baseline) * (taken - share)`. Its
  average does not depend on the baseline. Its variance is a parabola in the
  baseline, so the baseline changes the noise.
* **Random directions.** The overlap has mean square `s * |direction|²`
  (`random_directions_are_nearly_at_right_angles`), so by Chebyshev it
  exceeds `limit` with chance at most `s * |direction|² / limit²`.

Theorems:
* `depth_blurs_a_sparse_graph_in_blocks_of_layers`
* `a_connected_graph_with_self_weights_has_a_power_with_no_zeros`
* `two_nodes_that_swap_their_values_never_blur`
* `a_link_to_the_input_has_one_fixed_point_and_the_layers_approach_it`
* `the_fixed_point_with_a_link_to_the_input_keeps_a_spread`
* `a_baseline_changes_the_variance_of_the_push_by_a_square_around_the_best_baseline`
* `random_directions_overlap_beyond_a_limit_with_small_chance`
-/
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Topology.MetricSpace.Contracting
import «connection-to-ensembles-and-diffusion».mixing.Mixing
import «connection-to-ensembles-and-diffusion».mixing.OnAverage

namespace SquigglyLine

open Filter Topology NNReal

section Graph

variable {Nodes : Type*} [Fintype Nodes] [DecidableEq Nodes]

/-- Several layers with the weights `node_weights` are one layer with the
weights of the matrix power. -/
theorem several_layers_are_one_layer_of_the_matrix_power
    (node_weights : Matrix Nodes Nodes ℝ)
    (layer_count : ℕ)
    (node_values : Nodes → ℝ) :
    (APPLY_MESSAGE_PASSING node_weights)^[layer_count] node_values
      = APPLY_MESSAGE_PASSING (node_weights ^ layer_count) node_values := by
  have as_matrix (weights : Matrix Nodes Nodes ℝ) (values : Nodes → ℝ) :
      APPLY_MESSAGE_PASSING weights values = weights.mulVec values := rfl
  induction layer_count with
  | zero => simp [as_matrix]
  | succ layer_count earlier =>
    rw [Function.iterate_succ_apply', earlier, as_matrix, as_matrix, as_matrix,
      Matrix.mulVec_mulVec, pow_succ']

/-- The rows of a power of a table whose rows add to one still add to one. -/
theorem rows_of_a_power_still_add_to_one
    {node_weights : Matrix Nodes Nodes ℝ}
    (rows_sum_to_one : ∀ i, ∑ j, node_weights i j = 1)
    (layer_count : ℕ)
    (node : Nodes) :
    ∑ j, (node_weights ^ layer_count) node j = 1 := by
  have keeps_one (count : ℕ) :
      (node_weights ^ count).mulVec (fun _ => 1) = fun _ => 1 := by
    induction count with
    | zero => simp
    | succ count earlier =>
      have one_layer : node_weights.mulVec (fun _ => (1 : ℝ)) = fun _ => 1 := by
        funext i
        simp [Matrix.mulVec, dotProduct, rows_sum_to_one]
      rw [pow_succ, ← Matrix.mulVec_mulVec, one_layer, earlier]
  have := congrFun (keeps_one layer_count) node
  simpa [Matrix.mulVec, dotProduct] using this

/-- **A sparse graph mixes in blocks.** If every entry of the `block_size`-th
power of the table is at least `weight_floor`, then after `block_count` blocks
two nodes differ by at most `(1 - node_count * weight_floor) ^ block_count`
times the range at the start. -/
theorem depth_blurs_a_sparse_graph_in_blocks_of_layers
    [Nonempty Nodes]
    {node_weights : Matrix Nodes Nodes ℝ}
    {block_size : ℕ}
    {weight_floor lower_bound upper_bound : ℝ}
    (shrink_nonneg : 0 ≤ 1 - Fintype.card Nodes * weight_floor)
    (block_above_floor : ∀ i j, weight_floor ≤ (node_weights ^ block_size) i j)
    (rows_sum_to_one : ∀ i, ∑ j, node_weights i j = 1)
    {node_values : Nodes → ℝ}
    (values_above_lower : ∀ j, lower_bound ≤ node_values j)
    (values_below_upper : ∀ j, node_values j ≤ upper_bound)
    (block_count : ℕ)
    (node other_node : Nodes) :
    let after := (APPLY_MESSAGE_PASSING node_weights)^[block_size * block_count] node_values
    let gap_size := |after node - after other_node|
    let shrink := 1 - Fintype.card Nodes * weight_floor
    let value_range := upper_bound - lower_bound
    gap_size ≤ shrink ^ block_count * value_range := by
  intro after gap_size shrink value_range
  have one_block : (APPLY_MESSAGE_PASSING node_weights)^[block_size]
      = APPLY_MESSAGE_PASSING (node_weights ^ block_size) :=
    funext (several_layers_are_one_layer_of_the_matrix_power node_weights block_size)
  have blocks := depth_blurs_the_nodes (node_weights := node_weights ^ block_size)
    (weight_floor := weight_floor) shrink_nonneg block_above_floor
    (rows_of_a_power_still_add_to_one rows_sum_to_one block_size)
    values_above_lower values_below_upper block_count node other_node
  simp only [← one_block, ← Function.iterate_mul] at blocks
  exact blocks

/-- **A connected graph with self weights has a power with no zeros**, so a
floor for blocks of layers exists. -/
theorem a_connected_graph_with_self_weights_has_a_power_with_no_zeros
    [Nonempty Nodes]
    {node_weights : Matrix Nodes Nodes ℝ}
    (weights_nonneg : ∀ i j, 0 ≤ node_weights i j)
    (self_weights_pos : ∀ i, 0 < node_weights i i)
    (every_node_reaches_every_other :
      ∀ i j, Relation.ReflTransGen (fun from_node to_node => 0 < node_weights from_node to_node) i j) :
    ∃ block_size : ℕ, ∀ i j, 0 < (node_weights ^ block_size) i j := by
  have power_nonneg (count : ℕ) : ∀ i j, 0 ≤ (node_weights ^ count) i j := by
    induction count with
    | zero =>
      intro i j
      rw [pow_zero, Matrix.one_apply]
      split_ifs <;> norm_num
    | succ count earlier =>
      intro i j
      rw [pow_succ, Matrix.mul_apply]
      exact Finset.sum_nonneg fun k _ => mul_nonneg (earlier i k) (weights_nonneg k j)
  have one_more_step (count : ℕ) (i middle j : Nodes)
      (there : 0 < (node_weights ^ count) i middle) (step : 0 < node_weights middle j) :
      0 < (node_weights ^ (count + 1)) i j := by
    rw [pow_succ, Matrix.mul_apply]
    exact Finset.sum_pos' (fun k _ => mul_nonneg (power_nonneg count i k) (weights_nonneg k j))
      ⟨middle, Finset.mem_univ _, mul_pos there step⟩
  have some_power (i j : Nodes) : ∃ count, 0 < (node_weights ^ count) i j := by
    induction every_node_reaches_every_other i j with
    | refl => exact ⟨0, by simp⟩
    | tail _ step earlier =>
      obtain ⟨count, there⟩ := earlier
      exact ⟨count + 1, one_more_step count i _ _ there step⟩
  have stays (i j : Nodes) (count more : ℕ) (there : 0 < (node_weights ^ count) i j) :
      0 < (node_weights ^ (count + more)) i j := by
    induction more with
    | zero => simpa using there
    | succ more earlier =>
      exact one_more_step (count + more) i j j earlier (self_weights_pos j)
  choose needed needed_pos using some_power
  refine ⟨Finset.univ.sup fun pair : Nodes × Nodes => needed pair.1 pair.2, fun i j => ?_⟩
  have enough : needed i j ≤ Finset.univ.sup fun pair : Nodes × Nodes => needed pair.1 pair.2 :=
    Finset.le_sup (f := fun pair : Nodes × Nodes => needed pair.1 pair.2) (Finset.mem_univ (i, j))
  obtain ⟨more, more_eq⟩ := Nat.exists_eq_add_of_le enough
  rw [more_eq]
  exact stays i j _ more (needed_pos i j)

/-- **Without self weights the blur can fail.** Two nodes that each take the
other's value keep their gap for ever, though each reaches the other. -/
theorem two_nodes_that_swap_their_values_never_blur
    (node_values : Bool → ℝ)
    (layer_count : ℕ) :
    let swap : Bool → Bool → ℝ := fun node other => if other = !node then 1 else 0
    let after := (APPLY_MESSAGE_PASSING swap)^[layer_count] node_values
    |after true - after false| = |node_values true - node_values false| := by
  intro swap after
  have one_layer (values : Bool → ℝ) :
      APPLY_MESSAGE_PASSING swap values = fun node => values (!node) := by
    funext node
    cases node <;> simp [APPLY_MESSAGE_PASSING, swap, Fintype.sum_bool]
  have gap (count : ℕ) (values : Bool → ℝ) :
      |(APPLY_MESSAGE_PASSING swap)^[count] values true
          - (APPLY_MESSAGE_PASSING swap)^[count] values false|
        = |values true - values false| := by
    induction count generalizing values with
    | zero => rfl
    | succ count earlier =>
      rw [Function.iterate_succ_apply, earlier, one_layer]
      exact abs_sub_comm _ _
  exact gap layer_count node_values

/-- One layer with a link back to the input: the share `link_share` of the
averaged values and the rest of the input. -/
def APPLY_LAYER_WITH_INPUT_LINK
    (link_share : ℝ)
    (node_weights : Matrix Nodes Nodes ℝ)
    (input_values node_values : Nodes → ℝ) : Nodes → ℝ :=
  fun node => (1 - link_share) * input_values node
    + link_share * APPLY_MESSAGE_PASSING node_weights node_values node

/-- **One fixed point, and the layers approach it.** -/
theorem a_link_to_the_input_has_one_fixed_point_and_the_layers_approach_it
    {link_share : ℝ}
    (share_nonneg : 0 ≤ link_share)
    (share_lt_one : link_share < 1)
    {node_weights : Matrix Nodes Nodes ℝ}
    (weights_nonneg : ∀ i j, 0 ≤ node_weights i j)
    (rows_sum_to_one : ∀ i, ∑ j, node_weights i j = 1)
    (input_values : Nodes → ℝ) :
    let layer := APPLY_LAYER_WITH_INPUT_LINK link_share node_weights input_values
    ∃ fixed_values : Nodes → ℝ,
      layer fixed_values = fixed_values
        ∧ (∀ other, layer other = other → other = fixed_values)
        ∧ Tendsto (fun layer_count => layer^[layer_count] input_values) atTop (𝓝 fixed_values) := by
  intro layer
  have contracting : ContractingWith ⟨link_share, share_nonneg⟩ layer := by
    refine ⟨by exact_mod_cast share_lt_one, LipschitzWith.of_dist_le_mul fun values other => ?_⟩
    have gap_nonneg : 0 ≤ link_share * dist values other := mul_nonneg share_nonneg dist_nonneg
    refine (dist_pi_le_iff gap_nonneg).mpr fun node => ?_
    have averaged : |∑ j, node_weights node j * (values j - other j)| ≤ dist values other := by
      calc |∑ j, node_weights node j * (values j - other j)|
          ≤ ∑ j, |node_weights node j * (values j - other j)| := Finset.abs_sum_le_sum_abs _ _
        _ ≤ ∑ j, node_weights node j * dist values other := by
            refine Finset.sum_le_sum fun j _ => ?_
            rw [abs_mul, abs_of_nonneg (weights_nonneg node j), ← Real.dist_eq]
            exact mul_le_mul_of_nonneg_left (dist_le_pi_dist values other j)
              (weights_nonneg node j)
        _ = dist values other := by rw [← Finset.sum_mul, rows_sum_to_one, one_mul]
    have difference : layer values node - layer other node
        = link_share * ∑ j, node_weights node j * (values j - other j) := by
      simp only [layer, APPLY_LAYER_WITH_INPUT_LINK, APPLY_MESSAGE_PASSING, mul_sub,
        Finset.sum_sub_distrib]
      ring
    rw [Real.dist_eq, difference, abs_mul, abs_of_nonneg share_nonneg]
    exact mul_le_mul_of_nonneg_left averaged share_nonneg
  refine ⟨contracting.fixedPoint layer, contracting.fixedPoint_isFixedPt, ?_,
    contracting.tendsto_iterate_fixedPoint input_values⟩
  intro other other_fixed
  exact contracting.fixedPoint_unique other_fixed

/-- **The spread stays.** If the input differs between two nodes, the fixed
point differs between some two nodes. -/
theorem the_fixed_point_with_a_link_to_the_input_keeps_a_spread
    {link_share : ℝ}
    (share_lt_one : link_share < 1)
    {node_weights : Matrix Nodes Nodes ℝ}
    (rows_sum_to_one : ∀ i, ∑ j, node_weights i j = 1)
    {input_values fixed_values : Nodes → ℝ}
    (is_fixed : APPLY_LAYER_WITH_INPUT_LINK link_share node_weights input_values fixed_values
      = fixed_values)
    {node other_node : Nodes}
    (inputs_differ : input_values node ≠ input_values other_node) :
    ∃ first second, fixed_values first ≠ fixed_values second := by
  by_contra all_same
  push Not at all_same
  have input_is_that (any_node : Nodes) : input_values any_node = fixed_values node := by
    have at_node := congrFun is_fixed any_node
    have average : APPLY_MESSAGE_PASSING node_weights fixed_values any_node = fixed_values node := by
      simp only [APPLY_MESSAGE_PASSING, all_same _ node, ← Finset.sum_mul, rows_sum_to_one, one_mul]
    simp only [APPLY_LAYER_WITH_INPUT_LINK, average, all_same any_node node] at at_node
    have : (1 - link_share) * (input_values any_node - fixed_values node) = 0 := by
      linear_combination at_node
    rcases mul_eq_zero.mp this with zero | zero
    · linarith
    · exact sub_eq_zero.mp zero
  exact inputs_differ ((input_is_that node).trans (input_is_that other_node).symm)

end Graph

/-! ### The noise of a baseline -/

/-- **A baseline changes the noise by a square.** The one-sample push on the
score of action `i`, when action `a` is taken, is `(reward a - baseline) *
(taken - share)`. Its average is the same for every baseline
(`subtracting_a_baseline_keeps_the_average_push`), and its total variance is
its value at the best baseline plus a square. -/
theorem a_baseline_changes_the_variance_of_the_push_by_a_square_around_the_best_baseline
    {Actions : Type*} [Fintype Actions] [DecidableEq Actions]
    {policy : Actions → ℝ}
    (policy_sums_to_one : ∑ i, policy i = 1)
    (rewards : Actions → ℝ)
    (baseline : ℝ) :
    let score_step : Actions → Actions → ℝ := fun taken i =>
      (if i = taken then 1 else 0) - policy i
    let average_push : ℝ → Actions → ℝ := fun any_baseline i =>
      ∑ a, policy a * ((rewards a - any_baseline) * score_step a i)
    let variance_of_push : ℝ → ℝ := fun any_baseline =>
      ∑ a, policy a *
        ∑ i, ((rewards a - any_baseline) * score_step a i - average_push any_baseline i) ^ 2
    let step_size : Actions → ℝ := fun a => ∑ i, score_step a i ^ 2
    let mean_step_size := ∑ a, policy a * step_size a
    let best_baseline := (∑ a, policy a * (rewards a * step_size a)) / mean_step_size
    mean_step_size ≠ 0 →
    variance_of_push baseline
      = variance_of_push best_baseline + mean_step_size * (baseline - best_baseline) ^ 2 := by
  intro score_step average_push variance_of_push step_size mean_step_size best_baseline
    size_ne_zero
  have same_average (any_baseline : ℝ) (i : Actions) :
      average_push any_baseline i = average_push 0 i := by
    have push (b : ℝ) : average_push b i
        = ∑ a, policy a * (rewards a - b) * ((if a = i then 1 else 0) - policy i) := by
      refine Finset.sum_congr rfl fun a _ => ?_
      simp only [score_step, eq_comm, mul_assoc]
    rw [push, push]
    exact (subtracting_a_baseline_keeps_the_average_push policy_sums_to_one rewards
        any_baseline i).trans
      (subtracting_a_baseline_keeps_the_average_push policy_sums_to_one rewards 0 i).symm
  -- The variance is the mean square minus a part that does not move.
  have variance_splits (any_baseline : ℝ) :
      variance_of_push any_baseline
        = ∑ a, policy a * ((rewards a - any_baseline) ^ 2 * step_size a)
          - ∑ i, average_push 0 i ^ 2 := by
    have each (a : Actions) :
        ∑ i, ((rewards a - any_baseline) * score_step a i - average_push any_baseline i) ^ 2
          = (rewards a - any_baseline) ^ 2 * step_size a
            - 2 * ∑ i, (rewards a - any_baseline) * score_step a i * average_push 0 i
            + ∑ i, average_push 0 i ^ 2 := by
      simp only [step_size, Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib,
        same_average any_baseline]
      exact Finset.sum_congr rfl fun i _ => by ring
    have cross : ∑ a, policy a
          * ∑ i, (rewards a - any_baseline) * score_step a i * average_push 0 i
        = ∑ i, average_push 0 i ^ 2 := by
      simp only [Finset.mul_sum]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun i _ => ?_
      have mean : ∑ a, policy a * ((rewards a - any_baseline) * score_step a i)
          = average_push 0 i := same_average any_baseline i
      calc ∑ a, policy a * ((rewards a - any_baseline) * score_step a i * average_push 0 i)
          = (∑ a, policy a * ((rewards a - any_baseline) * score_step a i))
              * average_push 0 i := by
            rw [Finset.sum_mul]
            exact Finset.sum_congr rfl fun a _ => by ring
        _ = average_push 0 i ^ 2 := by rw [mean, sq]
    simp only [variance_of_push, each, mul_add, mul_sub, Finset.sum_add_distrib,
      Finset.sum_sub_distrib, ← Finset.sum_mul, policy_sums_to_one, one_mul]
    have doubled : ∑ a, policy a
          * (2 * ∑ i, (rewards a - any_baseline) * score_step a i * average_push 0 i)
        = 2 * ∑ i, average_push 0 i ^ 2 := by
      rw [← cross, Finset.mul_sum]
      exact Finset.sum_congr rfl fun a _ => by ring
    rw [doubled]
    ring
  have mean_square_is_a_parabola (any_baseline : ℝ) :
      ∑ a, policy a * ((rewards a - any_baseline) ^ 2 * step_size a)
        = ∑ a, policy a * (rewards a ^ 2 * step_size a)
          - 2 * any_baseline * ∑ a, policy a * (rewards a * step_size a)
          + any_baseline ^ 2 * mean_step_size := by
    simp only [mean_step_size, Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun a _ => by ring
  have overlap : ∑ a, policy a * (rewards a * step_size a) = best_baseline * mean_step_size := by
    simp only [best_baseline]
    field_simp
  rw [variance_splits, variance_splits, mean_square_is_a_parabola,
    mean_square_is_a_parabola best_baseline, overlap]
  ring

/-! ### Random directions -/

/-- **Random directions rarely overlap** (Chebyshev). Under the conditions of
`random_directions_are_nearly_at_right_angles`, the chance that the overlap is
at least `limit` in size is at most `mean_square × |direction|² / limit²`. -/
theorem random_directions_overlap_beyond_a_limit_with_small_chance
    {Coordinates Outcomes : Type*} [Fintype Coordinates] [Fintype Outcomes]
    [DecidableEq Coordinates]
    {chance : Outcomes → ℝ}
    (chances_nonneg : ∀ outcome, 0 ≤ chance outcome)
    {vector : RandomVector Outcomes Coordinates}
    {mean_square : ℝ}
    (uncorrelated :
      ∀ i j, ∑ outcome, chance outcome * (vector outcome i * vector outcome j)
        = if i = j then mean_square else 0)
    (direction : Coordinates → ℝ)
    {limit : ℝ}
    (limit_pos : 0 < limit) :
    let overlap : Outcomes → ℝ := fun outcome => ∑ i, direction i * vector outcome i
    let chance_of_large :=
      ∑ outcome ∈ Finset.univ.filter (fun outcome => limit ≤ |overlap outcome|), chance outcome
    let chance_limit := mean_square * (∑ i, direction i ^ 2) / limit ^ 2
    chance_of_large ≤ chance_limit := by
  intro overlap chance_of_large chance_limit
  have mean_square_of_overlap := random_directions_are_nearly_at_right_angles
    uncorrelated direction
  simp only at mean_square_of_overlap
  simp only [chance_of_large, chance_limit]
  rw [le_div_iff₀ (by positivity), ← mean_square_of_overlap, Finset.sum_mul]
  refine le_trans ?_ (Finset.sum_le_sum_of_subset_of_nonneg
    (Finset.filter_subset (fun outcome => limit ≤ |overlap outcome|) Finset.univ)
    fun outcome _ _ => mul_nonneg (chances_nonneg outcome) (sq_nonneg _))
  refine Finset.sum_le_sum fun outcome inside => ?_
  have large := (Finset.mem_filter.mp inside).2
  refine mul_le_mul_of_nonneg_left ?_ (chances_nonneg outcome)
  calc limit ^ 2 ≤ |overlap outcome| ^ 2 := pow_le_pow_left₀ limit_pos.le large 2
    _ = overlap outcome ^ 2 := sq_abs _

end SquigglyLine
