/-
Looped networks: one layer used again and again, as in a looped transformer.
The number of loops can be chosen at test time, and the parameter count does
not change with it.

The plain English of every proof here is in
`book/connection-to-transformers/looped-transformers/README.md`.

Theorems:

* `loop_is_a_stack_of_copies_of_one_layer`: a loop is a stack whose layers are
  all the same layer.
* `a_stack_is_a_loop_with_a_step_counter`: any stack is a loop of one layer on
  a state that also carries the number of the step.
* `tent_loop_zigzags_on_the_grid` and
  `tent_loop_outgrows_any_squiggles_per_parameter`: the folding loop makes
  `2 ^ loop_count` squiggles with a parameter count that does not grow.
* `retained_tent_loops_fit_the_parabola_within_one_over_four_to_the_loops_plus_one`:
  keeping every loop's output, with weights one over the square of the
  frequency, gives the parabola (Yarotsky 2017).
* `readout_of_retained_tent_loops_misses_a_target_by_half_its_mirror_gap`: the
  retained outputs are not a full series of waves.
* `scaling_the_retained_outputs_does_not_change_what_a_readout_can_reach`.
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
import «connection-to-the-wind-tunnel».folds.Bridge
import «connection-to-the-wind-tunnel».folds.Depth
import «connection-to-the-wind-tunnel».folds.TentWave
import «fundamentals-attention».«attention-one-step-of-training».MarkovChains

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
    RUN_LOOP (ADD_STEP_COUNTER all_layers) later_layers.length
        (earlier_layers.length, state)
      = (earlier_layers.length + later_layers.length,
          RUN_LAYERS later_layers state) := by
  unfold_named_pieces
  -- Induction on the later layers: one loop runs the next layer and moves the
  -- counter on by one, and what is left is the same claim for the rest.
  induction later_layers generalizing earlier_layers state with
  | nil => rfl
  | cons layer rest earlier_claim =>
    have one_loop :
        ADD_STEP_COUNTER (earlier_layers ++ layer :: rest)
            (earlier_layers.length, state)
          = ((earlier_layers ++ [layer]).length, layer state) := by
      simp [ADD_STEP_COUNTER]
    have the_rest := earlier_claim (earlier_layers ++ [layer]) (layer state)
    rw [List.append_assoc, List.singleton_append] at the_rest
    show (ADD_STEP_COUNTER (earlier_layers ++ layer :: rest))^[rest.length + 1]
        (earlier_layers.length, state) = _
    rw [Function.iterate_succ_apply, one_loop]
    show RUN_LOOP (ADD_STEP_COUNTER (earlier_layers ++ layer :: rest))
        rest.length ((earlier_layers ++ [layer]).length, layer state) = _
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
  -- Start the counter at zero: no layer has run, every layer is a later layer.
  have from_the_start :=
    loop_with_a_step_counter_runs_the_later_layers
      ([] : LayerStack State) layers input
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

/-! ### The tent loop as an instance of the theorem for any function

In plain English. The tent wave is the tent repeated along the whole line, and
the random tent wave is the tent wave with a random shift. It meets the three
conditions of the theorem for any function
(`the_tent_wave_meets_the_conditions_of_the_theorem`), so the four claims hold
for it. A loop is the same layer run again and again, so the tent loop is the
tent stack, and on the unit interval the tent stack is the draw of the random
tent wave with shift zero, squeezed by a power of two
(`tent_layers_are_the_tent_wave_squeezed`). Each loop doubles the squeeze. So
the looped tent is a draw of an instance, squeezed, and the number of loops is
the dial of the theorem. -/

/-- **The tent loop is a draw of the squeezed tent wave.** On the unit
interval, `loop_count + 1` runs of the tent layer are the random tent wave
with shift zero, squeezed by `2 ^ loop_count`. -/
theorem the_tent_loop_is_a_draw_of_the_squeezed_tent_wave
    (loop_count : ℕ)
    {input : ℝ}
    (input_in_unit : input ∈ Set.Icc (0 : ℝ) 1) :
    let loop_output := RUN_LOOP APPLY_TENT (loop_count + 1) input
    let squeeze_factor : ℝ := 2 ^ loop_count  -- each loop doubles the frequency
    let no_shift : AddCircle (1 : ℝ) := ((0 : ℝ) : AddCircle (1 : ℝ))
    let squeezed_tent_wave :=
      (MAKE_RANDOM_TENT_WAVE.compress squeeze_factor).eval no_shift
    loop_output = squeezed_tent_wave input :=
  tent_layers_are_the_tent_wave_squeezed loop_count input_in_unit

/-- **A small shift of the input lets the tent loop fit any target.** For any
target with values in the unit interval, each input of the unit interval can be
moved by at most `1 / 2 ^ loop_count`, staying in the unit interval, to a place
where `loop_count` runs of the tent layer give the target's value. This is
claim 4 for the loop itself: one more loop halves the shift. -/
theorem the_tent_loop_fits_any_target_after_a_small_warp
    (loop_count : ℕ)
    (target : Model ℝ)
    (target_stays_in_unit : ∀ input, target input ∈ Set.Icc (0 : ℝ) 1) :
    let unit_interval := Set.Icc (0 : ℝ) 1
    let max_shift : ℝ := 1 / 2 ^ loop_count  -- halves with every loop
    ∃ warp : ℝ → ℝ, ∀ input ∈ unit_interval,
      let stays_in_unit := warp input ∈ unit_interval
      let moves_a_little := |input - warp input| ≤ max_shift
      let hits_the_target := RUN_LOOP APPLY_TENT loop_count (warp input)
          = target input
      stays_in_unit ∧ moves_a_little ∧ hits_the_target :=
  tent_layers_fit_any_target_after_a_small_warp loop_count target target_stays_in_unit

end FoldingLoop

/-! ### Keeping every loop's output

The folding loop above reads only its last output. Here a readout takes a
weighted sum of the outputs after every loop. With the weights
`1 / 4 ^ loop` (one over the square of the loop's frequency) that sum is the
parabola `x (1 - x)` up to `1 / 4 ^ (loop_count + 1)`: the construction of
Yarotsky (2017). The readout is never a full series of waves: every loop's
output is the same at `x` and at `1 - x`, so the sum is too. -/

section RetainedLoops

/-- The readout of a tent loop that keeps every loop's output: a weighted sum
of the outputs after loops 1 to `loop_count`. `weights loop` multiplies the
output after `loop + 1` loops.
Python: `sum(weights[loop] * run_loop(tent, loop + 1)(x) for loop in range(loop_count))`. -/
noncomputable def READ_RETAINED_TENT_LOOPS
    (weights : ℕ → ℝ) (loop_count : ℕ) (input : ℝ) : ℝ :=
  ∑ loop ∈ Finset.range loop_count, weights loop * RUN_LOOP APPLY_TENT (loop + 1) input

/-- **The parabola is a quarter of the tent plus a quarter of the parabola of
the tent.** One fold of `x (1 - x)`: the same parabola comes back at a quarter
of the height, on top of a quarter of the tent. -/
theorem parabola_is_a_quarter_of_the_tent_plus_a_quarter_of_the_parabola_of_the_tent
    {input : ℝ}
    (input_is_not_negative : 0 ≤ input) :
    let folded := APPLY_TENT input
    input * (1 - input) = folded / 4 + folded * (1 - folded) / 4 := by
  unfold_named_pieces
  -- The tent is a straight line on each side of the fold; check both sides.
  by_cases left_of_the_fold : input ≤ 1 / 2
  · have tent_value : APPLY_TENT input = 2 * input :=
      tent_rises_left_of_the_fold input_is_not_negative left_of_the_fold
    rw [tent_value]
    ring
  · have tent_value : APPLY_TENT input = 2 - 2 * input :=
      tent_falls_right_of_the_fold (le_of_lt (not_le.mp left_of_the_fold))
    rw [tent_value]
    ring

/-- **The retained loops, with weights one over four to the loop, leave the
parabola of the last output.** What the sum of the first `loop_count` outputs
misses of `x (1 - x)` is the same parabola of the last output, at
`1 / 4 ^ loop_count` of the height. -/
theorem retained_tent_loops_with_weights_one_over_four_to_the_loop_leave_the_parabola_of_the_last_output
    {input : ℝ}
    (input_is_not_negative : 0 ≤ input)
    (input_is_at_most_one : input ≤ 1)
    (loop_count : ℕ) :
    let weights : ℕ → ℝ := fun loop => 1 / 4 ^ (loop + 1)  -- one over the square of the frequency 2 ^ (loop + 1)
    let readout := READ_RETAINED_TENT_LOOPS weights loop_count input
    let last_output := RUN_LOOP APPLY_TENT loop_count input
    input * (1 - input)
        = readout + last_output * (1 - last_output) / 4 ^ loop_count := by
  unfold_named_pieces
  unfold READ_RETAINED_TENT_LOOPS RUN_LOOP
  -- Each extra loop folds the leftover parabola once more, and the fold splits
  -- it into one more term of the sum and a leftover a quarter as large.
  induction loop_count with
  | zero => simp
  | succ earlier_count earlier_claim =>
    have last_output_is_in_the_unit_interval :=
      tent_layers_keep_the_unit_interval
        input_is_not_negative input_is_at_most_one earlier_count
    have one_more_fold :=
      parabola_is_a_quarter_of_the_tent_plus_a_quarter_of_the_parabola_of_the_tent
        last_output_is_in_the_unit_interval.1
    have next_output :
        APPLY_TENT^[earlier_count + 1] input
          = APPLY_TENT (APPLY_TENT^[earlier_count] input) :=
      Function.iterate_succ_apply' APPLY_TENT earlier_count input
    rw [Finset.sum_range_succ, earlier_claim, one_more_fold, next_output]
    have four_power_is_not_zero : (4 : ℝ) ^ earlier_count ≠ 0 := by
      positivity
    field_simp
    ring

/-- **The retained tent loops fit the parabola within one over four to the
loops plus one.** The readout has fixed weights, `1 / 4 ^ loop`, and no trained
number beyond the six of the tent layer. It never overshoots the parabola, and
each extra loop divides the miss by 4. -/
theorem retained_tent_loops_fit_the_parabola_within_one_over_four_to_the_loops_plus_one
    {input : ℝ}
    (input_is_not_negative : 0 ≤ input)
    (input_is_at_most_one : input ≤ 1)
    (loop_count : ℕ) :
    let weights : ℕ → ℝ := fun loop => 1 / 4 ^ (loop + 1)  -- one over the square of the frequency 2 ^ (loop + 1)
    let readout := READ_RETAINED_TENT_LOOPS weights loop_count input
    let miss := input * (1 - input) - readout
    0 ≤ miss ∧ miss ≤ 1 / 4 ^ (loop_count + 1) := by
  unfold_named_pieces
  -- The miss is the parabola of the last output over `4 ^ loop_count`; that
  -- parabola is between 0 and a quarter, which gives both bounds.
  have what_is_left :=
    retained_tent_loops_with_weights_one_over_four_to_the_loop_leave_the_parabola_of_the_last_output
      input_is_not_negative input_is_at_most_one loop_count
  have last_output_is_in_the_unit_interval :=
    tent_layers_keep_the_unit_interval
      input_is_not_negative input_is_at_most_one loop_count
  simp only [RUN_LOOP] at what_is_left
  set last_output := APPLY_TENT^[loop_count] input with last_output_name
  have four_power_is_positive : (0 : ℝ) < 4 ^ loop_count := by positivity
  have parabola_is_not_negative : 0 ≤ last_output * (1 - last_output) :=
    mul_nonneg last_output_is_in_the_unit_interval.1
      (by linarith [last_output_is_in_the_unit_interval.2])
  have parabola_is_at_most_a_quarter :
      last_output * (1 - last_output) ≤ 1 / 4 := by
    nlinarith [sq_nonneg (last_output - 1 / 2)]
  have miss_is_the_rest :
      input * (1 - input)
          - READ_RETAINED_TENT_LOOPS (fun loop => 1 / 4 ^ (loop + 1))
              loop_count input
        = last_output * (1 - last_output) / 4 ^ loop_count := by
    linarith
  rw [miss_is_the_rest]
  constructor
  · exact div_nonneg parabola_is_not_negative four_power_is_positive.le
  · rw [div_le_div_iff₀ four_power_is_positive (by positivity), pow_succ]
    nlinarith

/-- The tent gives the same output at `x` and at `1 - x`. -/
theorem tent_is_the_same_at_mirrored_inputs
    {input : ℝ}
    (input_is_not_negative : 0 ≤ input)
    (input_is_at_most_one : input ≤ 1) :
    APPLY_TENT (1 - input) = APPLY_TENT input := by
  -- Both sides are straight lines in `input`; compare them on each side.
  by_cases left_of_the_fold : input ≤ 1 / 2
  · have here : APPLY_TENT input = 2 * input :=
      tent_rises_left_of_the_fold input_is_not_negative left_of_the_fold
    have mirrored : APPLY_TENT (1 - input) = 2 - 2 * (1 - input) :=
      tent_falls_right_of_the_fold (by linarith)
    rw [here, mirrored]
    ring
  · have here : APPLY_TENT input = 2 - 2 * input :=
      tent_falls_right_of_the_fold (le_of_lt (not_le.mp left_of_the_fold))
    have mirrored : APPLY_TENT (1 - input) = 2 * (1 - input) :=
      tent_rises_left_of_the_fold (by linarith)
        (by linarith [not_le.mp left_of_the_fold])
    rw [here, mirrored]
    ring

/-- After one loop or more, the tent loop gives the same output at `x` and at
`1 - x`: the first fold has already put the two inputs in the same place. -/
theorem every_tent_loop_output_is_the_same_at_mirrored_inputs
    {input : ℝ}
    (input_is_not_negative : 0 ≤ input)
    (input_is_at_most_one : input ≤ 1)
    (loops_after_the_first : ℕ) :
    RUN_LOOP APPLY_TENT (loops_after_the_first + 1) (1 - input)
      = RUN_LOOP APPLY_TENT (loops_after_the_first + 1) input := by
  unfold RUN_LOOP
  -- The first loop already sends `input` and `1 - input` to the same place.
  rw [Function.iterate_succ_apply, Function.iterate_succ_apply,
    tent_is_the_same_at_mirrored_inputs
      input_is_not_negative input_is_at_most_one]

/-- Whatever the weights, the readout of the retained tent loops is the same
at `x` and at `1 - x`. -/
theorem readout_of_retained_tent_loops_is_the_same_at_mirrored_inputs
    (weights : ℕ → ℝ)
    (loop_count : ℕ)
    {input : ℝ}
    (input_is_not_negative : 0 ≤ input)
    (input_is_at_most_one : input ≤ 1) :
    READ_RETAINED_TENT_LOOPS weights loop_count (1 - input)
      = READ_RETAINED_TENT_LOOPS weights loop_count input := by
  unfold READ_RETAINED_TENT_LOOPS
  -- Every term of the sum is the same at the two inputs.
  refine Finset.sum_congr rfl fun loop _ => ?_
  rw [every_tent_loop_output_is_the_same_at_mirrored_inputs
    input_is_not_negative input_is_at_most_one loop]

/-- **The retained tent loops are not a full series of waves: they miss a
target by half its mirror gap.** Whatever the weights and the offset, at `x` or
at `1 - x` the readout is off by at least half of how much the target differs
between the two. -/
theorem readout_of_retained_tent_loops_misses_a_target_by_half_its_mirror_gap
    (target : ℝ → ℝ)
    (weights : ℕ → ℝ)
    (offset : ℝ)
    (loop_count : ℕ)
    {input : ℝ}
    (input_is_not_negative : 0 ≤ input)
    (input_is_at_most_one : input ≤ 1) :
    let readout : ℝ → ℝ := fun at_input =>
      offset + READ_RETAINED_TENT_LOOPS weights loop_count at_input
    let mirror_gap := |target input - target (1 - input)|
    let miss_here := |readout input - target input|
    let miss_at_the_mirror := |readout (1 - input) - target (1 - input)|
    mirror_gap / 2 ≤ max miss_here miss_at_the_mirror := by
  unfold_named_pieces
  show |target input - target (1 - input)| / 2
    ≤ max
        |offset + READ_RETAINED_TENT_LOOPS weights loop_count input
          - target input|
        |offset + READ_RETAINED_TENT_LOOPS weights loop_count (1 - input)
          - target (1 - input)|
  -- The readout is one number at both inputs. The two misses then add up to at
  -- least the gap between the targets, so the larger one is at least half.
  rw [readout_of_retained_tent_loops_is_the_same_at_mirrored_inputs weights
    loop_count input_is_not_negative input_is_at_most_one]
  generalize offset + READ_RETAINED_TENT_LOOPS weights loop_count input
    = readout_value
  have gap_splits :
      |target input - target (1 - input)|
        ≤ |readout_value - target input|
          + |readout_value - target (1 - input)| := by
    calc |target input - target (1 - input)|
        = |(readout_value - target (1 - input))
            - (readout_value - target input)| := by
          congr 1
          ring
      _ ≤ |readout_value - target (1 - input)|
            + |readout_value - target input| :=
          abs_sub _ _
      _ = _ := add_comm _ _
  have first_is_at_most := le_max_left |readout_value - target input|
    |readout_value - target (1 - input)|
  have second_is_at_most := le_max_right |readout_value - target input|
    |readout_value - target (1 - input)|
  linarith

/-- **Scaling the retained outputs does not change what a readout can reach.**
Multiply the output of each loop by a number that is not zero. Every readout of
the plain outputs is a readout of the scaled ones, with each weight divided by
that loop's scale. So a scale such as one over the frequency changes nothing
for a fit that is free to choose its weights; it matters only when the size of
the weights is penalised. -/
theorem scaling_the_retained_outputs_does_not_change_what_a_readout_can_reach
    (weights scales : ℕ → ℝ)
    (no_scale_is_zero : ∀ loop, scales loop ≠ 0)
    (loop_count : ℕ)
    (input : ℝ) :
    let rescaled_weights : ℕ → ℝ := fun loop => weights loop / scales loop
    ∑ loop ∈ Finset.range loop_count,
        rescaled_weights loop
            * (scales loop * RUN_LOOP APPLY_TENT (loop + 1) input)
      = READ_RETAINED_TENT_LOOPS weights loop_count input := by
  unfold_named_pieces
  unfold READ_RETAINED_TENT_LOOPS
  -- Term by term the scale cancels against the divided weight.
  refine Finset.sum_congr rfl fun loop _ => ?_
  have scale_is_not_zero := no_scale_is_zero loop
  field_simp

end RetainedLoops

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
      ∀ state other, dist (layer state) (layer other)
          ≤ shrink_factor * dist state other)
    (layer_keeps_the_answer : layer answer = answer)
    (start : State)
    (loop_count : ℕ) :
    let state_after_loops := RUN_LOOP layer loop_count start
    dist state_after_loops answer
        ≤ shrink_factor ^ loop_count * dist start answer := by
  unfold_named_pieces
  -- One more loop applies the layer once to the earlier state. The layer
  -- leaves the answer alone, so that step shrinks the distance by the factor.
  induction loop_count with
  | zero => simp [RUN_LOOP]
  | succ earlier_count earlier_claim =>
    have one_more_loop :
        RUN_LOOP layer (earlier_count + 1) start
          = layer (RUN_LOOP layer earlier_count start) :=
      Function.iterate_succ_apply' layer earlier_count start
    calc dist (RUN_LOOP layer (earlier_count + 1) start) answer
        = dist (layer (RUN_LOOP layer earlier_count start)) (layer answer) := by
          rw [one_more_loop, layer_keeps_the_answer]
      _ ≤ shrink_factor * dist (RUN_LOOP layer earlier_count start) answer :=
          layer_shrinks _ _
      _ ≤ shrink_factor
            * (shrink_factor ^ earlier_count * dist start answer) :=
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
      ∀ state other, dist (layer state) (layer other)
          ≤ shrink_factor * dist state other)
    (layer_keeps_the_answer : layer answer = answer)
    (state : State) :
    let last_step   := dist state (layer state)
    let still_to_go := dist state answer
    still_to_go ≤ last_step / (1 - shrink_factor) := by
  unfold_named_pieces
  -- Go to the answer by way of the next state. The second leg is at most the
  -- shrink factor times the whole distance, so the whole distance is boxed in.
  have through_the_next_state :
      dist state answer
        ≤ dist state (layer state) + dist (layer state) answer :=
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
        dist (layer input state) (layer input other)
            ≤ shrink_factor * dist state other)
    (layer_follows_the_input :
      ∀ input other_input state,
        dist (layer input state) (layer other_input state)
            ≤ input_slope * dist input other_input)
    (layer_keeps_the_answer : ∀ input, layer input (answer input)
        = answer input)
    (input other_input : Input) :
    let answer_slope := input_slope / (1 - shrink_factor)
    dist (answer input) (answer other_input)
        ≤ answer_slope * dist input other_input := by
  unfold_named_pieces
  -- Go from one answer to the other in two legs: change the input with the
  -- state held, then change the state with the input held.
  have through_the_mixed_state :
      dist (layer input (answer input)) (layer other_input (answer other_input))
        ≤ dist (layer input (answer input)) (layer other_input (answer input))
          + dist (layer other_input (answer input))
              (layer other_input (answer other_input)) :=
    dist_triangle _ _ _
  have input_part := layer_follows_the_input input other_input (answer input)
  have state_part :=
    layer_shrinks other_input (answer input) (answer other_input)
  -- The layer leaves both answers alone, so the left side is the distance between the answers.
  have answers_apart :
      dist (answer input) (answer other_input)
        = dist (layer input (answer input))
            (layer other_input (answer other_input)) := by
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
    (average_never_spreads : ∀ state other, dist (average state) (average other)
        ≤ dist state other)
    (input : Space)
    (state other : Space) :
    let layer : Layer Space :=
        fun tokens => (1 - mix) • input + mix • average tokens
    dist (layer state) (layer other) ≤ mix * dist state other := by
  unfold_named_pieces
  -- The input part is the same for both states and drops out; what is left is
  -- `mix` times the distance between the two averages.
  rw [dist_add_left, dist_smul₀, Real.norm_of_nonneg mix_is_not_negative]
  exact mul_le_mul_of_nonneg_left
    (average_never_spreads state other) mix_is_not_negative

end InputFedIn

end SquigglyLine
