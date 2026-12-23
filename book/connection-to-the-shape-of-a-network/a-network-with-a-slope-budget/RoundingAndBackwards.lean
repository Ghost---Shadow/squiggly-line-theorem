/-
# The rounded readout, the certificate after rounding, and the whole stack run backwards

Three statements the page "A network with a slope budget" had only argued.

## In plain English

1. **The readout is rounded too.** The computed scores differ from the ideal
   ones for two reasons: the features moved (by at most what the rounding
   theorem of the stack gives), which the readout multiplies by at most its
   slope; and the readout itself rounds. Add the two.
2. **The certificate after rounding.** Suppose every computed gap is within
   `gap_error` of the ideal gap. Read the computed gap at the input. The ideal
   gap there is at least that minus `gap_error`; within a nudge it falls by at
   most slope times distance; the computed gap at the nudged input is at least
   the ideal one minus `gap_error`. So the computed network keeps its answer
   while `slope × distance` is below `computed gap - 2 × gap_error`.
3. **The whole stack run backwards.** A layer `point + branch(point)` with a
   branch of slope `s < 1` keeps at least `1 - s` of every distance and reaches
   every output. So the stack is one-to-one and onto. If each block is undone
   only approximately, with a leftover of at most `leftover` in its output,
   the errors add up: each earlier block can enlarge what came before by at
   most `1 / (1 - s)`.
-/
import «reading-the-proofs».«reading-a-proof».Style
import «connection-to-the-shape-of-a-network».«a-network-with-a-slope-budget».SlopeBudget

namespace SquigglyLine

open NNReal

/-- **The scores of a rounded network.** Every block as computed is within
`rounding_error` of the ideal block, and the computed readout is within
`readout_error` of the ideal readout. Then the computed score is within
`readout slope × layer count × e ^ budget × rounding_error + readout_error` of
the ideal score. -/
theorem a_rounded_stack_with_a_rounded_readout_moves_a_score_by_at_most_slope_times_the_stream_error_plus_the_readout_error
    {Space : Type*} [NormedAddCommGroup Space]
    {branches rounded_branches : ℕ → Space → Space}
    {budget : ℝ≥0}
    (layer_count : ℕ)
    (layer_count_pos : 0 < layer_count)
    (each_branch_has_its_share :
      ∀ layer_index, LipschitzWith (budget / layer_count) (branches layer_index))
    {rounding_error : ℝ}
    (each_branch_is_rounded_by_at_most :
      ∀ layer_index point,
        dist (branches layer_index point) (rounded_branches layer_index point)
          ≤ rounding_error)
    (score rounded_score : Space → ℝ)
    {score_slope : ℝ≥0}
    (score_is_no_steeper : LipschitzWith score_slope score)
    {readout_error : ℝ}
    (the_readout_is_rounded_by_at_most :
      ∀ features, |rounded_score features - score features| ≤ readout_error)
    (input : Space) :
    |rounded_score (RUN_RESIDUAL_LAYERS rounded_branches layer_count input)
        - score (RUN_RESIDUAL_LAYERS branches layer_count input)|
      ≤ score_slope * (layer_count * Real.exp budget * rounding_error) + readout_error := by
  have streams :=
    a_stack_with_a_slope_budget_and_rounded_branches_stays_within_depth_times_e_to_the_budget_times_the_rounding_error
      layer_count layer_count_pos each_branch_has_its_share
      each_branch_is_rounded_by_at_most input
  set ideal := RUN_RESIDUAL_LAYERS branches layer_count input with ideal_def
  set computed := RUN_RESIDUAL_LAYERS rounded_branches layer_count input with computed_def
  have through_the_readout := score_is_no_steeper.dist_le_mul computed ideal
  rw [Real.dist_eq, dist_comm computed ideal] at through_the_readout
  have split := abs_sub_le (rounded_score computed) (score computed) (score ideal)
  have carried := mul_le_mul_of_nonneg_left streams score_slope.coe_nonneg
  have rounded := the_readout_is_rounded_by_at_most computed
  linarith

/-- **The certificate after rounding.** `gap` is the ideal margin between two
classes as a function of the input, `rounded_gap` the computed one, within
`gap_error` of it everywhere. If slope times the nudge is below the computed gap
minus twice the error, the computed network still prefers the winner at the
nudged input. -/
theorem a_rounded_model_keeps_its_answer_within_the_computed_gap_minus_twice_the_error_over_slope
    {Space : Type*} [PseudoMetricSpace Space]
    {gap rounded_gap : Space → ℝ}
    {gap_slope : ℝ≥0}
    (gap_is_no_steeper : LipschitzWith gap_slope gap)
    {gap_error : ℝ}
    (rounded_gap_is_close : ∀ point, |rounded_gap point - gap point| ≤ gap_error)
    (input nudged_input : Space)
    (nudge_is_within_the_radius :
      gap_slope * dist input nudged_input < rounded_gap input - 2 * gap_error) :
    0 < rounded_gap nudged_input := by
  have at_the_input := (abs_le.mp (rounded_gap_is_close input)).2
  have at_the_nudge := (abs_le.mp (rounded_gap_is_close nudged_input)).1
  have gap_moves_little := gap_is_no_steeper.dist_le_mul input nudged_input
  rw [Real.dist_eq] at gap_moves_little
  have falls := (abs_le.mp gap_moves_little).2
  linarith

/-- **A residual layer with a branch of slope below one does not bring two
points closer than by the factor one minus the slope.** -/
theorem two_inputs_of_a_residual_layer_are_at_most_the_outputs_apart_over_one_minus_the_slope
    {Space : Type*} [NormedAddCommGroup Space]
    {branch : Space → Space}
    {slope_limit : ℝ≥0}
    (slope_is_below_one : slope_limit < 1)
    (branch_is_no_steeper : LipschitzWith slope_limit branch)
    (first second : Space) :
    dist first second
      ≤ dist (first + branch first) (second + branch second) / (1 - slope_limit) := by
  have room : (0 : ℝ) < 1 - slope_limit := by
    have : (slope_limit : ℝ) < 1 := by exact_mod_cast slope_is_below_one
    linarith
  rw [le_div_iff₀ room]
  have moves := branch_is_no_steeper.dist_le_mul first second
  have triangle : dist first second
      ≤ dist (first + branch first) (second + branch second)
        + dist (branch first) (branch second) := by
    rw [dist_eq_norm, dist_eq_norm, dist_eq_norm]
    have split : first - second
        = (first + branch first - (second + branch second)) - (branch first - branch second) := by
      abel
    calc ‖first - second‖
        = ‖(first + branch first - (second + branch second))
            - (branch first - branch second)‖ := by rw [← split]
      _ ≤ _ := norm_sub_le _ _
  nlinarith

/-- **The whole stack can be run backwards.** With every branch of the same
slope below one, the stack reaches every output from exactly one input. -/
theorem a_stack_of_branches_of_slope_below_one_has_exactly_one_input_for_every_output
    {Space : Type*} [NormedAddCommGroup Space] [CompleteSpace Space]
    {branches : ℕ → Space → Space}
    {slope_limit : ℝ≥0}
    (slope_is_below_one : slope_limit < 1)
    (branches_are_no_steeper :
      ∀ layer_index, LipschitzWith slope_limit (branches layer_index))
    (layer_count : ℕ) :
    Function.Bijective (RUN_RESIDUAL_LAYERS branches layer_count) := by
  induction layer_count with
  | zero => exact Function.bijective_id
  | succ layer_count earlier_layers =>
    have one_layer : Function.Bijective (ADD_SKIP (branches layer_count)) := by
      constructor
      · intro first second same_output
        have apart :=
          two_inputs_of_a_residual_layer_are_at_most_the_outputs_apart_over_one_minus_the_slope
            slope_is_below_one (branches_are_no_steeper layer_count) first second
        change first + branches layer_count first = second + branches layer_count second
          at same_output
        rw [same_output, dist_self, zero_div] at apart
        exact dist_le_zero.mp apart
      · intro output
        obtain ⟨input, solves, _⟩ :=
          the_input_of_a_residual_layer_is_found_by_repeated_subtraction
            slope_is_below_one (branches_are_no_steeper layer_count) output
        exact ⟨input, solves⟩
    exact one_layer.comp earlier_layers

/-- **Running the stack backwards with inexact blocks.** `recovered` holds a
guess for the stream before every block: after block `layer_index` is applied to
the guess before it, the result is within `leftover` of the guess after it. The
guess at the input is then within
`leftover × (sum over the blocks of (1 / (1 - slope)) ^ (i + 1))`
of the true input. -/
theorem the_error_of_running_a_stack_backwards_is_at_most_the_leftovers_each_enlarged_by_the_blocks_before
    {Space : Type*} [NormedAddCommGroup Space]
    {branches : ℕ → Space → Space}
    {slope_limit : ℝ≥0}
    (slope_is_below_one : slope_limit < 1)
    (branches_are_no_steeper :
      ∀ layer_index, LipschitzWith slope_limit (branches layer_index))
    (layer_count : ℕ)
    (input : Space)
    (recovered : ℕ → Space)
    {leftover : ℝ}
    (each_block_is_undone_up_to_the_leftover :
      ∀ layer_index, layer_index < layer_count →
        dist (recovered layer_index + branches layer_index (recovered layer_index))
          (recovered (layer_index + 1)) ≤ leftover)
    (starts_at_the_output :
      recovered layer_count = RUN_RESIDUAL_LAYERS branches layer_count input) :
    dist (recovered 0) input
      ≤ leftover * ∑ index ∈ Finset.range layer_count,
          (1 / (1 - (slope_limit : ℝ))) ^ (index + 1) := by
  have room : (0 : ℝ) < 1 - slope_limit := by
    have : (slope_limit : ℝ) < 1 := by exact_mod_cast slope_is_below_one
    linarith
  set growth := 1 / (1 - (slope_limit : ℝ)) with growth_def
  have growth_nonneg : 0 ≤ growth := (div_pos one_pos room).le
  set truth := fun layer_index => RUN_RESIDUAL_LAYERS branches layer_index input
    with truth_def
  -- going down from the output, one block at a time
  have down : ∀ steps, steps ≤ layer_count →
      dist (recovered (layer_count - steps)) (truth (layer_count - steps))
        ≤ leftover * ∑ index ∈ Finset.range steps, growth ^ (index + 1) := by
    intro steps
    induction steps with
    | zero =>
      intro _
      simp [truth_def, starts_at_the_output]
    | succ steps earlier =>
      intro within
      set below := layer_count - (steps + 1) with below_def
      have next : layer_count - steps = below + 1 := by omega
      have before := earlier (by omega)
      rw [next] at before
      have apart :=
        two_inputs_of_a_residual_layer_are_at_most_the_outputs_apart_over_one_minus_the_slope
          slope_is_below_one (branches_are_no_steeper below) (recovered below) (truth below)
      have truth_after : truth (below + 1) = truth below + branches below (truth below) := rfl
      rw [← truth_after] at apart
      have undone := each_block_is_undone_up_to_the_leftover below (by omega)
      have outputs :=
        dist_triangle (recovered below + branches below (recovered below))
          (recovered (below + 1)) (truth (below + 1))
      have total : dist (recovered below) (truth below)
          ≤ (leftover + leftover * ∑ index ∈ Finset.range steps, growth ^ (index + 1))
            * growth := by
        rw [growth_def, mul_one_div]
        exact apart.trans (div_le_div_of_nonneg_right (by rw [← growth_def]; linarith) room.le)
      refine total.trans (le_of_eq ?_)
      rw [Finset.sum_range_succ', zero_add, pow_one, add_mul, mul_add, mul_assoc,
        Finset.sum_mul, add_comm]
      congr 2
  have all := down layer_count le_rfl
  rw [Nat.sub_self] at all
  exact all

end SquigglyLine
