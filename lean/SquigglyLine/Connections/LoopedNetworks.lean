/-
Looped networks: one layer used again and again, as in a looped transformer.
The number of loops can be chosen at test time, and the parameter count does
not change with it.

The plain English of every proof here is in
`book/notes/connections/looped-transformers.md`.

Theorems:

* `loop_is_a_stack_of_copies_of_one_layer`: a loop is a stack whose layers are
  all the same layer.
* `a_stack_is_a_loop_with_a_step_counter`: any stack is a loop of one layer on
  a state that also carries the number of the step.
* `tent_loop_zigzags_on_the_grid` and
  `tent_loop_outgrows_any_squiggles_per_parameter`: the folding loop makes
  `2 ^ loop_count` squiggles with a parameter count that does not grow.
* `each_loop_multiplies_the_distance_to_the_answer_by_the_shrink_factor`: a
  shrinking loop gets `shrink_factor` times closer to its answer per loop.
* `last_step_bounds_the_distance_to_the_answer`: a stopping rule, the distance
  to the answer is at most the last step over `1 - shrink_factor`.
* `looped_answer_slope_is_at_most_input_slope_over_one_minus_shrink_factor`:
  with the input fed in at every loop, the answer has a slope limit that does
  not depend on the number of loops.
* `mixing_the_input_back_in_makes_a_shrinking_loop`: a step that never moves
  two states apart, mixed with the input, is a shrinking step.
-/
import Mathlib.Analysis.Normed.Module.Basic
import SquigglyLine.Networks.Depth
import SquigglyLine.Networks.MarkovChains

namespace SquigglyLine

/-! ### A loop and a stack -/

section LoopAndStack

variable {State : Type*}

/-- Run one layer `loop_count` times.
Python: `for _ in range(loop_count): state = layer(state)`. -/
def RUN_LOOP (layer : Layer State) (loop_count : ℕ) : State → State :=
  layer^[loop_count]

/-- **A loop is a stack with tied weights.** Running one layer `loop_count`
times is running a stack of `loop_count` copies of it. The proof uses no
axiom. -/
theorem loop_is_a_stack_of_copies_of_one_layer
    (layer : Layer State)
    (loop_count : ℕ) :
    let stack_of_copies : LayerStack State := List.replicate loop_count layer
    RUN_LAYERS stack_of_copies = RUN_LOOP layer loop_count := by
  unfold_named_pieces
  induction loop_count with
  | zero => rfl
  | succ earlier_count earlier_claim =>
    -- Both sides start with `layer`; what follows is the earlier case.
    exact congrArg (fun run_the_rest => run_the_rest ∘ layer) earlier_claim

/-- One layer that does the work of a whole stack. The state carries the
number of the step, the layer reads it, runs the stack's layer of that number,
and adds one. Past the end of the stack it only counts.
Python: `lambda step, state: (step + 1, layers[step](state))`. -/
def ADD_STEP_COUNTER (layers : LayerStack State) : Layer (ℕ × State) :=
  fun counted_state =>
    (counted_state.1 + 1, (layers.getD counted_state.1 id) counted_state.2)

/-- The loop with a counter, started part of the way through the stack. -/
theorem loop_with_a_step_counter_runs_the_later_layers
    (earlier_layers later_layers : LayerStack State)
    (state : State) :
    let all_layers := earlier_layers ++ later_layers
    RUN_LOOP (ADD_STEP_COUNTER all_layers) later_layers.length (earlier_layers.length, state)
      = (earlier_layers.length + later_layers.length, RUN_LAYERS later_layers state) := by
  unfold_named_pieces
  induction later_layers generalizing earlier_layers state with
  | nil => rfl
  | cons layer rest earlier_claim =>
    have one_loop :
        ADD_STEP_COUNTER (earlier_layers ++ layer :: rest) (earlier_layers.length, state)
          = ((earlier_layers ++ [layer]).length, layer state) := by
      simp [ADD_STEP_COUNTER]
    have the_rest := earlier_claim (earlier_layers ++ [layer]) (layer state)
    rw [List.append_assoc, List.singleton_append] at the_rest
    show (ADD_STEP_COUNTER (earlier_layers ++ layer :: rest))^[rest.length + 1]
        (earlier_layers.length, state) = _
    rw [Function.iterate_succ_apply, one_loop]
    show RUN_LOOP (ADD_STEP_COUNTER (earlier_layers ++ layer :: rest)) rest.length
        ((earlier_layers ++ [layer]).length, layer state) = _
    rw [the_rest, List.length_append, List.length_singleton, List.length_cons]
    exact Prod.ext (by show _ + 1 + _ = _ + (_ + 1); omega) rfl

/-- **A stack is a loop with a step counter.** Any stack of layers, however
different, is one layer run in a loop, on a state that also carries the number
of the step. The loop loses no power, and it saves no parameter either: the
one layer holds every layer of the stack. -/
theorem a_stack_is_a_loop_with_a_step_counter
    (layers : LayerStack State)
    (input : State) :
    let looped_layer := ADD_STEP_COUNTER layers
    let loop_output  := RUN_LOOP looped_layer layers.length (0, input)
    let stack_output := RUN_LAYERS layers input
    loop_output = (layers.length, stack_output) := by
  unfold_named_pieces
  have from_the_start :=
    loop_with_a_step_counter_runs_the_later_layers ([] : LayerStack State) layers input
  simpa using from_the_start

end LoopAndStack

/-! ### The folding loop: squiggles from loops, not from parameters -/

section FoldingLoop

/-- **The tent in a loop.** The tent layer, run `loop_count` times, goes
0, 1, 0, 1, ... along a grid of `2 ^ loop_count + 1` points: `2 ^ loop_count`
straight pieces from the two units of one layer. This is
`tent_layers_zigzag_on_the_grid`, read as a loop. -/
theorem tent_loop_zigzags_on_the_grid
    (loop_count : ℕ)
    (grid_index : ℕ)
    (index_is_on_grid : grid_index ≤ 2 ^ loop_count) :
    let grid_point : ℝ := (grid_index : ℝ) / 2 ^ loop_count       -- the grid cuts [0, 1] into 2 ^ loop_count equal steps
    let loop_output := RUN_LOOP APPLY_TENT loop_count grid_point  -- the same tent layer, run loop_count times
    let zigzag_value : ℝ := if Even grid_index then 0 else 1      -- 0, 1, 0, 1, ... along the grid
    loop_output = zigzag_value :=
  tent_layers_zigzag_on_the_grid loop_count grid_index index_is_on_grid

/-- **No fixed number of squiggles per parameter holds a loop.** Whatever the
parameter count of the looped layer and whatever rate of squiggles per
parameter is proposed, some number of loops makes more squiggles than that. -/
theorem tent_loop_outgrows_any_squiggles_per_parameter
    (parameter_count : ℕ)
    (squiggles_per_parameter : ℕ) :
    ∃ loop_count, squiggles_per_parameter * parameter_count < 2 ^ loop_count :=
  ⟨squiggles_per_parameter * parameter_count, Nat.lt_two_pow_self⟩

end FoldingLoop

/-! ### The shrinking loop: more loops at test time, a closer answer -/

section ShrinkingLoop

variable {State : Type*} [PseudoMetricSpace State]

/-- **Each loop multiplies the distance to the answer by the shrink factor.**
If the layer moves any two states at most `shrink_factor` times as far apart,
and `answer` is a state the layer leaves alone, then after `loop_count` loops
the state is within `shrink_factor ^ loop_count` times the first distance. -/
theorem each_loop_multiplies_the_distance_to_the_answer_by_the_shrink_factor
    {layer : Layer State}
    {shrink_factor : ℝ}
    {answer : State}
    (shrink_factor_is_not_negative : 0 ≤ shrink_factor)
    (layer_shrinks :
      ∀ state other, dist (layer state) (layer other) ≤ shrink_factor * dist state other)
    (layer_keeps_the_answer : layer answer = answer)
    (start : State)
    (loop_count : ℕ) :
    let state_after_loops := RUN_LOOP layer loop_count start
    dist state_after_loops answer ≤ shrink_factor ^ loop_count * dist start answer := by
  unfold_named_pieces
  induction loop_count with
  | zero => simp [RUN_LOOP]
  | succ earlier_count earlier_claim =>
    have one_more_loop :
        RUN_LOOP layer (earlier_count + 1) start = layer (RUN_LOOP layer earlier_count start) :=
      Function.iterate_succ_apply' layer earlier_count start
    calc dist (RUN_LOOP layer (earlier_count + 1) start) answer
        = dist (layer (RUN_LOOP layer earlier_count start)) (layer answer) := by
          rw [one_more_loop, layer_keeps_the_answer]
      _ ≤ shrink_factor * dist (RUN_LOOP layer earlier_count start) answer :=
          layer_shrinks _ _
      _ ≤ shrink_factor * (shrink_factor ^ earlier_count * dist start answer) :=
          mul_le_mul_of_nonneg_left earlier_claim shrink_factor_is_not_negative
      _ = shrink_factor ^ (earlier_count + 1) * dist start answer := by ring

/-- **A stopping rule.** The distance still to go is at most the size of the
last step over `1 - shrink_factor`. The last step can be measured while the
loop runs; the answer cannot. -/
theorem last_step_bounds_the_distance_to_the_answer
    {layer : Layer State}
    {shrink_factor : ℝ}
    {answer : State}
    (shrink_factor_is_below_one : shrink_factor < 1)
    (layer_shrinks :
      ∀ state other, dist (layer state) (layer other) ≤ shrink_factor * dist state other)
    (layer_keeps_the_answer : layer answer = answer)
    (state : State) :
    let last_step   := dist state (layer state)
    let still_to_go := dist state answer
    still_to_go ≤ last_step / (1 - shrink_factor) := by
  unfold_named_pieces
  have through_the_next_state :
      dist state answer ≤ dist state (layer state) + dist (layer state) answer :=
    dist_triangle _ _ _
  have next_state_is_closer :
      dist (layer state) answer ≤ shrink_factor * dist state answer := by
    have shrunk := layer_shrinks state answer
    rwa [layer_keeps_the_answer] at shrunk
  rw [le_div_iff₀ (by linarith)]
  linarith

end ShrinkingLoop

/-! ### Feeding the input in at every loop -/

section InputFedIn

variable {Input State : Type*} [PseudoMetricSpace Input] [PseudoMetricSpace State]

/-- **The looped answer has a slope limit that the loop count does not
enter.** The layer sees the input at every loop. If it shrinks distances
between states by `shrink_factor` and moves at most `input_slope` times as far
as the input moves, then the answer it settles on moves at most
`input_slope / (1 - shrink_factor)` times as far as the input. -/
theorem looped_answer_slope_is_at_most_input_slope_over_one_minus_shrink_factor
    {layer : Input → Layer State}
    {answer : Input → State}
    {shrink_factor input_slope : ℝ}
    (shrink_factor_is_below_one : shrink_factor < 1)
    (layer_shrinks :
      ∀ input state other,
        dist (layer input state) (layer input other) ≤ shrink_factor * dist state other)
    (layer_follows_the_input :
      ∀ input other_input state,
        dist (layer input state) (layer other_input state) ≤ input_slope * dist input other_input)
    (layer_keeps_the_answer : ∀ input, layer input (answer input) = answer input)
    (input other_input : Input) :
    let answer_slope := input_slope / (1 - shrink_factor)
    dist (answer input) (answer other_input) ≤ answer_slope * dist input other_input := by
  unfold_named_pieces
  have through_the_mixed_state :
      dist (layer input (answer input)) (layer other_input (answer other_input))
        ≤ dist (layer input (answer input)) (layer other_input (answer input))
          + dist (layer other_input (answer input)) (layer other_input (answer other_input)) :=
    dist_triangle _ _ _
  have input_part := layer_follows_the_input input other_input (answer input)
  have state_part := layer_shrinks other_input (answer input) (answer other_input)
  -- The layer leaves both answers alone, so the left side is the distance between the answers.
  have answers_apart :
      dist (answer input) (answer other_input)
        = dist (layer input (answer input)) (layer other_input (answer other_input)) := by
    rw [layer_keeps_the_answer input, layer_keeps_the_answer other_input]
  rw [div_mul_eq_mul_div, le_div_iff₀ (by linarith)]
  linarith

variable {Space : Type*} [NormedAddCommGroup Space] [NormedSpace ℝ Space]

/-- **Mixing the input back in makes a shrinking loop.** Take a step that
never moves two states apart (an average with fixed weights is one). Keep
`mix` of its result and add `1 - mix` of the input. That layer moves two
states at most `mix` times as far apart. -/
theorem mixing_the_input_back_in_makes_a_shrinking_loop
    {average : Space → Space}
    {mix : ℝ}
    (mix_is_not_negative : 0 ≤ mix)
    (average_never_spreads : ∀ state other, dist (average state) (average other) ≤ dist state other)
    (input : Space)
    (state other : Space) :
    let layer : Layer Space := fun tokens => (1 - mix) • input + mix • average tokens
    dist (layer state) (layer other) ≤ mix * dist state other := by
  unfold_named_pieces
  rw [dist_add_left, dist_smul₀, Real.norm_of_nonneg mix_is_not_negative]
  exact mul_le_mul_of_nonneg_left (average_never_spreads state other) mix_is_not_negative

end InputFedIn

end SquigglyLine
