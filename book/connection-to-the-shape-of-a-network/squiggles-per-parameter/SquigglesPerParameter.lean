/-
Squiggles per parameter: steps at any depth, and one wave.

Every model here draws a squiggly line: a step network out of flat pieces, a
ReLU network out of straight pieces, a sine smooth. One squiggle is one
crossing of a level (`MAKES_SQUIGGLES`). The question is how many squiggles
one number buys. The page is `book/connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md`.

Already in the library: a ReLU layer of `unit_count` units makes at most
`unit_count + 1` squiggles (`relu_layer_makes_at_most_unit_count_plus_one_squiggles`),
a stack of `layer_count` tents makes `2 ^ layer_count`
(`tent_zigzag_makes_two_to_the_layers_squiggles`), and seen through a fixed
lens that stack is one wave of frequency `2 ^ layer_count`
(`folds_are_one_fourier_term`). This file adds the other kinds: steps, one
wave, and leaky ReLU.

Part 1, steps. A network whose first layer is `unit_count` Heaviside steps,
with anything after it:
* `step_unit_changes_at_most_once` : along increasing inputs one step unit
  changes its output at most once.
* `step_network_makes_at_most_one_squiggle_per_unit` : so the network makes at
  most `unit_count` squiggles, whatever the later layers are. Depth does not
  help a step network on one input.

Part 2, one wave `bias + amplitude * sin(frequency * x + phase)`:
* `opposite_signs_of_sine_are_in_different_half_turns` : two angles at which
  the sine has opposite signs are in different half turns.
* `wave_squiggles_are_paid_for_by_the_frequency` : `squiggle_count` squiggles
  around the middle line need
  `(squiggle_count - 1) * π < frequency * (last checkpoint - first checkpoint)`.
* `wave_makes_squiggles_inside_the_unit_stretch` : and the frequency
  `(squiggle_count + 3 / 2) * π` is enough to make them inside `[0, 1]`.

Part 3, leaky ReLU, `max(x, leak * x)` with `leak` at most 1 (PyTorch's
default leak is 0.01):
* `leaky_relu_is_a_relu_plus_a_straight_line` : `leak * x + (1 - leak) * relu(x)`.
* `leaky_layer_is_a_relu_layer_with_one_more_unit` : so right of any anchor a
  leaky layer is a ReLU layer with one more unit, plus a constant.
* `leaky_layer_makes_at_most_unit_count_plus_two_squiggles` : the count for one
  layer. (The straight line adds no kink, so `unit_count + 1` is the true
  bound; that is argued on the page, not proved here.)
* `leaky_tent_is_the_tent`, `leaky_tent_stack_makes_two_to_the_layers_squiggles` :
  two leaky units fold like the tent, so a stack of them doubles its squiggles
  with every layer, as the ReLU stack does.

| Name               | Meaning                                                      |
|--------------------|--------------------------------------------------------------|
| `APPLY_STEP`       | the Heaviside step: 1 from zero on, 0 below                  |
| `GET_STEP_NETWORK` | a first layer of step units, then any function of their outputs |
| `GET_LEAKY_LAYER`  | one hidden layer of leaky ReLU units on one input            |
| `APPLY_LEAKY_TENT` | the tent made of two leaky ReLU units                        |

Not here: that `unit_count` steps do reach `unit_count` squiggles (an example
is on the page); the ceiling `(2 * width) ^ depth` on the straight pieces of a
ReLU stack; sums of waves; more than one input; any claim about training.
-/
import «connection-to-the-shape-of-a-network».«squiggles-per-parameter».SwiGLUTrade
import «connection-to-the-wind-tunnel».folds.Bridge
import «fundamentals-signals-through-depth».«signals-through-depth».Activations
import «connection-to-the-shape-of-a-network».«squiggles-per-parameter».WaveAgainstRamps

namespace SquigglyLine

open Real

/-! ## Part 1: steps -/

/-- The Heaviside step.
Python: `1.0 if value >= 0 else 0.0`. -/
noncomputable def APPLY_STEP
    (value : ℝ) : ℝ :=
  if 0 ≤ value then 1 else 0

/-- A network whose first layer is `unit_count` step units on one input, with
any function of their outputs after it: a sum with gains, more layers of
steps, or anything else.
Python: `later_layers([step(weights[u] * input + biases[u]) for u in units])`. -/
noncomputable def GET_STEP_NETWORK
    {unit_count : ℕ}
    (later_layers : (Fin unit_count → ℝ) → ℝ)
    (weights : Fin unit_count → ℝ)
    (biases : Fin unit_count → ℝ) : RealFunction :=
  fun input => later_layers
    (fun unit => APPLY_STEP (weights unit * input + biases unit))

/-- **A step unit changes at most once.** Along four inputs in order, a step
unit whose output differs at the first two has the same output at the last
two: its jump is behind it. -/
theorem step_unit_changes_at_most_once
    (weight : ℝ)
    (bias : ℝ)
    {first second third fourth : ℝ}
    (first_lt_second : first < second)
    (second_le_third : second ≤ third)
    (third_lt_fourth : third < fourth)
    (changes_between_the_first_two :
      APPLY_STEP (weight * first + bias) ≠ APPLY_STEP (weight * second + bias)) :
    let third_output  := APPLY_STEP (weight * third + bias)
    let fourth_output := APPLY_STEP (weight * fourth + bias)
    third_output = fourth_output := by
  unfold_named_pieces
  unfold APPLY_STEP at *
  rcases le_total 0 weight with weight_nonneg | weight_nonpos
  · -- The reading `weight * input + bias` does not fall: the unit went from 0 to 1.
    have first_step := mul_le_mul_of_nonneg_left first_lt_second.le weight_nonneg
    have second_step := mul_le_mul_of_nonneg_left second_le_third weight_nonneg
    have third_step := mul_le_mul_of_nonneg_left third_lt_fourth.le weight_nonneg
    split_ifs at changes_between_the_first_two ⊢ <;>
      first
        | rfl
        | (exfalso; exact changes_between_the_first_two rfl)
        | (exfalso; linarith)
  · -- The reading does not rise: the unit went from 1 to 0.
    have first_step := mul_le_mul_of_nonpos_left first_lt_second.le weight_nonpos
    have second_step := mul_le_mul_of_nonpos_left second_le_third weight_nonpos
    have third_step := mul_le_mul_of_nonpos_left third_lt_fourth.le weight_nonpos
    split_ifs at changes_between_the_first_two ⊢ <;>
      first
        | rfl
        | (exfalso; exact changes_between_the_first_two rfl)
        | (exfalso; linarith)

/-- **A step network makes at most one squiggle per unit, at any depth.** If a
network whose first layer is `unit_count` step units makes `squiggle_count`
squiggles, then `squiggle_count ≤ unit_count`, whatever comes after the first
layer. Each gap between two neighbouring checkpoints holds the jump of some
unit, and no unit has two jumps. -/
theorem step_network_makes_at_most_one_squiggle_per_unit
    {unit_count : ℕ}
    (later_layers : (Fin unit_count → ℝ) → ℝ)
    (weights : Fin unit_count → ℝ)
    (biases : Fin unit_count → ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (GET_STEP_NETWORK later_layers weights biases)
      checkpoints level squiggle_count) :
    squiggle_count ≤ unit_count := by
  obtain ⟨checkpoints_increase, is_low_at_even, is_high_at_odd⟩ := makes_squiggles
  -- Every gap holds a unit whose output differs at its two ends.
  have gap_holds_a_changing_unit : ∀ gap : Fin squiggle_count,
      ∃ unit : Fin unit_count,
        APPLY_STEP (weights unit * checkpoints (gap : ℕ) + biases unit)
          ≠ APPLY_STEP (weights unit * checkpoints ((gap : ℕ) + 1) + biases unit) := by
    intro gap
    by_contra no_unit_changes
    have every_unit_agrees : ∀ unit : Fin unit_count,
        APPLY_STEP (weights unit * checkpoints (gap : ℕ) + biases unit)
          = APPLY_STEP (weights unit * checkpoints ((gap : ℕ) + 1) + biases unit) :=
      fun unit => by_contra fun differs => no_unit_changes ⟨unit, differs⟩
    have same_output :
        GET_STEP_NETWORK later_layers weights biases (checkpoints (gap : ℕ))
          = GET_STEP_NETWORK later_layers weights biases
              (checkpoints ((gap : ℕ) + 1)) := by
      unfold GET_STEP_NETWORK
      exact congrArg later_layers (funext every_unit_agrees)
    have gap_le : (gap : ℕ) ≤ squiggle_count := gap.isLt.le
    have next_le : (gap : ℕ) + 1 ≤ squiggle_count := gap.isLt
    rcases Nat.even_or_odd (gap : ℕ) with gap_even | gap_odd
    · have low := is_low_at_even (gap : ℕ) gap_le gap_even
      have high := is_high_at_odd ((gap : ℕ) + 1) next_le
        (fun next_even => (Nat.even_add_one.mp next_even) gap_even)
      linarith
    · have high := is_high_at_odd (gap : ℕ) gap_le (Nat.not_even_iff_odd.mpr gap_odd)
      have low := is_low_at_even ((gap : ℕ) + 1) next_le
        (Nat.even_add_one.mpr (Nat.not_even_iff_odd.mpr gap_odd))
      linarith
  choose changing_unit unit_changes using gap_holds_a_changing_unit
  -- No unit is given two gaps.
  have no_unit_gets_two_gaps : Function.Injective changing_unit := by
    intro first_gap second_gap same_unit
    by_contra gaps_differ
    rcases lt_or_gt_of_ne gaps_differ with first_is_earlier | second_is_earlier
    · have settled := step_unit_changes_at_most_once
        (weights (changing_unit first_gap)) (biases (changing_unit first_gap))
        (checkpoints_increase (Nat.lt_add_one (first_gap : ℕ)))
        (checkpoints_increase.monotone
          (Nat.succ_le_of_lt (Fin.lt_def.mp first_is_earlier)))
        (checkpoints_increase (Nat.lt_add_one (second_gap : ℕ)))
        (unit_changes first_gap)
      rw [same_unit] at settled
      exact unit_changes second_gap settled
    · have settled := step_unit_changes_at_most_once
        (weights (changing_unit second_gap)) (biases (changing_unit second_gap))
        (checkpoints_increase (Nat.lt_add_one (second_gap : ℕ)))
        (checkpoints_increase.monotone
          (Nat.succ_le_of_lt (Fin.lt_def.mp second_is_earlier)))
        (checkpoints_increase (Nat.lt_add_one (first_gap : ℕ)))
        (unit_changes second_gap)
      rw [← same_unit] at settled
      exact unit_changes first_gap settled
  have count := Fintype.card_le_of_injective changing_unit no_unit_gets_two_gaps
  simpa using count

/-! ## Part 2: one wave -/

/-- An angle is at least the half turns below it. -/
theorem angle_is_at_least_its_half_turns
    (angle : ℝ) :
    let half_turn_start := (⌊angle / π⌋ : ℝ) * π  -- whole half turns below
    half_turn_start ≤ angle := by
  unfold_named_pieces
  have floor_le := Int.floor_le (angle / π)
  have scaled := mul_le_mul_of_nonneg_right floor_le pi_pos.le
  have cancel : angle / π * π = angle := div_mul_cancel₀ angle pi_ne_zero
  linarith

/-- An angle is below its next half turn. -/
theorem angle_is_below_its_next_half_turn
    (angle : ℝ) :
    let next_half_turn := ((⌊angle / π⌋ : ℝ) + 1) * π
    angle < next_half_turn := by
  unfold_named_pieces
  have lt_floor := Int.lt_floor_add_one (angle / π)
  have scaled := mul_lt_mul_of_pos_right lt_floor pi_pos
  have cancel : angle / π * π = angle := div_mul_cancel₀ angle pi_ne_zero
  linarith

/-- Inside one half turn the sine keeps one sign: `(-1) ^ n * sin angle` is
not negative, with `n` the number of half turns below the angle. -/
theorem sine_has_the_sign_of_its_half_turn
    (angle : ℝ) :
    let half_turn_sign := (-1 : ℝ) ^ ⌊angle / π⌋  -- the sine flips each half turn
    let signed_sine    := half_turn_sign * sin angle
    0 ≤ signed_sine := by
  unfold_named_pieces
  have low : (⌊angle / π⌋ : ℝ) * π ≤ angle :=
    angle_is_at_least_its_half_turns angle
  have high : angle < ((⌊angle / π⌋ : ℝ) + 1) * π :=
    angle_is_below_its_next_half_turn angle
  rw [← Real.sin_sub_int_mul_pi angle ⌊angle / π⌋]
  exact sin_nonneg_of_nonneg_of_le_pi (by linarith) (by linarith)

/-- **Opposite signs of the sine are in different half turns.** If the sine is
on opposite sides of zero at two angles, the later angle is at least one half
turn further on. -/
theorem opposite_signs_of_sine_are_in_different_half_turns
    {first_angle second_angle : ℝ}
    (first_le_second : first_angle ≤ second_angle)
    (signs_are_opposite : sin first_angle * sin second_angle < 0) :
    let first_half_turn  := ⌊first_angle / π⌋
    let second_half_turn := ⌊second_angle / π⌋
    first_half_turn + 1 ≤ second_half_turn := by
  unfold_named_pieces
  have half_turns_le : ⌊first_angle / π⌋ ≤ ⌊second_angle / π⌋ :=
    Int.floor_le_floor (div_le_div_of_nonneg_right first_le_second pi_pos.le)
  by_contra not_further
  have same_half_turn : ⌊first_angle / π⌋ = ⌊second_angle / π⌋ := by omega
  have first_sign : 0 ≤ (-1 : ℝ) ^ ⌊first_angle / π⌋ * sin first_angle :=
    sine_has_the_sign_of_its_half_turn first_angle
  have second_sign : 0 ≤ (-1 : ℝ) ^ ⌊second_angle / π⌋ * sin second_angle :=
    sine_has_the_sign_of_its_half_turn second_angle
  rw [same_half_turn] at first_sign
  have product_nonneg := mul_nonneg first_sign second_sign
  have sign_squared :
      (-1 : ℝ) ^ ⌊second_angle / π⌋ * (-1 : ℝ) ^ ⌊second_angle / π⌋ = 1 := by
    rw [← mul_zpow]
    norm_num
  have regrouped :
      (-1 : ℝ) ^ ⌊second_angle / π⌋ * sin first_angle
          * ((-1 : ℝ) ^ ⌊second_angle / π⌋ * sin second_angle)
        = (-1 : ℝ) ^ ⌊second_angle / π⌋ * (-1 : ℝ) ^ ⌊second_angle / π⌋
          * (sin first_angle * sin second_angle) := by ring
  rw [regrouped, sign_squared, one_mul] at product_nonneg
  linarith

/-- **The squiggles of a wave are paid for by its frequency.** If the wave
`bias + amplitude * sin(frequency * x + phase)` makes `squiggle_count`
squiggles around its middle line `bias`, then
`(squiggle_count - 1) * π < frequency * (last checkpoint - first checkpoint)`.
On a stretch of fixed length the number of squiggles is bounded by the size of
the frequency, not by the number of parameters. -/
theorem wave_squiggles_are_paid_for_by_the_frequency
    {bias amplitude frequency phase : ℝ}
    (frequency_nonneg : 0 ≤ frequency)
    {checkpoints : ℕ → ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (fun input => bias + amplitude * sin (frequency * input + phase))
      checkpoints bias squiggle_count) :
    let needed_angle :=
      ((squiggle_count : ℝ) - 1) * π  -- one half turn per gap but one
    let angle_covered :=
      frequency * (checkpoints squiggle_count - checkpoints 0)
    needed_angle < angle_covered := by
  unfold_named_pieces
  obtain ⟨checkpoints_increase, is_low_at_even, is_high_at_odd⟩ := makes_squiggles
  have angles_do_not_decrease : ∀ i : ℕ,
      frequency * checkpoints i + phase ≤ frequency * checkpoints (i + 1) + phase := by
    intro i
    have step := (checkpoints_increase (Nat.lt_add_one i)).le
    have scaled := mul_le_mul_of_nonneg_left step frequency_nonneg
    linarith
  -- Neighbouring checkpoints see sines of opposite signs.
  have signs_are_opposite : ∀ i < squiggle_count,
      sin (frequency * checkpoints i + phase)
        * sin (frequency * checkpoints (i + 1) + phase) < 0 := by
    intro i i_lt
    have scaled_product_is_negative :
        amplitude * sin (frequency * checkpoints i + phase)
          * (amplitude * sin (frequency * checkpoints (i + 1) + phase)) < 0 := by
      rcases Nat.even_or_odd i with i_even | i_odd
      · have low : bias + amplitude * sin (frequency * checkpoints i + phase) < bias :=
          is_low_at_even i i_lt.le i_even
        have high : bias
            < bias + amplitude * sin (frequency * checkpoints (i + 1) + phase) :=
          is_high_at_odd (i + 1) i_lt
            (fun next_even => (Nat.even_add_one.mp next_even) i_even)
        exact mul_neg_of_neg_of_pos (by linarith) (by linarith)
      · have high : bias < bias + amplitude * sin (frequency * checkpoints i + phase) :=
          is_high_at_odd i i_lt.le (Nat.not_even_iff_odd.mpr i_odd)
        have low : bias + amplitude * sin (frequency * checkpoints (i + 1) + phase)
            < bias :=
          is_low_at_even (i + 1) i_lt
            (Nat.even_add_one.mpr (Nat.not_even_iff_odd.mpr i_odd))
        exact mul_neg_of_pos_of_neg (by linarith) (by linarith)
    by_contra not_negative
    have scaled_nonneg := mul_nonneg (sq_nonneg amplitude) (not_lt.mp not_negative)
    have regrouped :
        amplitude ^ 2 * (sin (frequency * checkpoints i + phase)
            * sin (frequency * checkpoints (i + 1) + phase))
          = amplitude * sin (frequency * checkpoints i + phase)
            * (amplitude * sin (frequency * checkpoints (i + 1) + phase)) := by ring
    linarith
  -- So every step moves on by at least one half turn.
  have half_turns_advance : ∀ i ≤ squiggle_count,
      ⌊(frequency * checkpoints 0 + phase) / π⌋ + (i : ℤ)
        ≤ ⌊(frequency * checkpoints i + phase) / π⌋ := by
    intro i
    induction i with
    | zero => intro _; simp
    | succ i advance_so_far =>
      intro next_le
      have so_far := advance_so_far (Nat.le_of_succ_le next_le)
      have one_more : ⌊(frequency * checkpoints i + phase) / π⌋ + 1
          ≤ ⌊(frequency * checkpoints (i + 1) + phase) / π⌋ :=
        opposite_signs_of_sine_are_in_different_half_turns
          (angles_do_not_decrease i)
          (signs_are_opposite i (Nat.lt_of_succ_le next_le))
      push_cast
      omega
  have advance_in_reals :
      (⌊(frequency * checkpoints 0 + phase) / π⌋ : ℝ) + (squiggle_count : ℝ)
        ≤ (⌊(frequency * checkpoints squiggle_count + phase) / π⌋ : ℝ) := by
    exact_mod_cast half_turns_advance squiggle_count le_rfl
  have scaled_advance := mul_le_mul_of_nonneg_right advance_in_reals pi_pos.le
  have last_is_high :
      (⌊(frequency * checkpoints squiggle_count + phase) / π⌋ : ℝ) * π
        ≤ frequency * checkpoints squiggle_count + phase :=
    angle_is_at_least_its_half_turns _
  have first_is_low : frequency * checkpoints 0 + phase
      < ((⌊(frequency * checkpoints 0 + phase) / π⌋ : ℝ) + 1) * π :=
    angle_is_below_its_next_half_turn _
  nlinarith [scaled_advance, last_is_high, first_is_low]

/-- **A frequency of `(squiggle_count + 3 / 2) * π` is enough inside the unit
stretch.** The wave `sin(frequency * x)` with that frequency makes
`squiggle_count` squiggles around zero, and all its checkpoints are in
`(0, 1]`. -/
theorem wave_makes_squiggles_inside_the_unit_stretch
    (squiggle_count : ℕ) :
    let frequency : ℝ := ((squiggle_count : ℝ) + 3 / 2) * π
    let wave : RealFunction := fun input => sin (frequency * input)
    let checkpoints : ℕ → ℝ := GET_WAVE_CHECKPOINT frequency
    let first_is_inside := 0 < checkpoints 0
    let last_is_inside := checkpoints squiggle_count ≤ 1
    let makes_them := MAKES_SQUIGGLES wave checkpoints 0 squiggle_count
    makes_them ∧ first_is_inside ∧ last_is_inside := by
  unfold_named_pieces
  have frequency_is_positive : 0 < ((squiggle_count : ℝ) + 3 / 2) * π := by positivity
  refine ⟨⟨?_, fun i _ i_even => ?_, fun i _ i_not_even => ?_⟩, ?_, ?_⟩
  · intro first second first_lt_second
    unfold GET_WAVE_CHECKPOINT
    have cast_lt : (first : ℝ) < second := by exact_mod_cast first_lt_second
    have step : (first : ℝ) * π < second * π := mul_lt_mul_of_pos_right cast_lt pi_pos
    exact div_lt_div_of_pos_right (by linarith) frequency_is_positive
  · beta_reduce
    rw [wave_is_low_then_high_at_its_checkpoints frequency_is_positive,
      i_even.neg_one_pow]
    norm_num
  · beta_reduce
    rw [wave_is_low_then_high_at_its_checkpoints frequency_is_positive,
      (Nat.not_even_iff_odd.mp i_not_even).neg_one_pow]
    norm_num
  · unfold GET_WAVE_CHECKPOINT
    positivity
  · unfold GET_WAVE_CHECKPOINT
    rw [div_le_one frequency_is_positive]
    exact le_of_eq (by ring)

/-! ## Part 3: leaky ReLU -/

/-- **A leaky ReLU is a ReLU plus a straight line.** -/
theorem leaky_relu_is_a_relu_plus_a_straight_line
    {leak : ℝ}
    (leak_le_one : leak ≤ 1)
    (input : ℝ) :
    let leaky_output  := APPLY_LEAKY_RELU leak input
    let straight_line := leak * input
    let ramp          := (1 - leak) * max input 0  -- what the leak leaves over
    leaky_output = straight_line + ramp := by
  unfold_named_pieces
  unfold APPLY_LEAKY_RELU
  rcases le_total 0 input with input_nonneg | input_nonpos
  · have leaked_is_smaller : leak * input ≤ input := by
      nlinarith [mul_nonneg (sub_nonneg.mpr leak_le_one) input_nonneg]
    rw [max_eq_left input_nonneg, max_eq_left leaked_is_smaller]
    ring
  · have leaked_is_larger : input ≤ leak * input := by
      nlinarith [mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.mpr leak_le_one) input_nonpos]
    rw [max_eq_right input_nonpos, max_eq_right leaked_is_larger]
    ring

/-- One hidden layer of leaky ReLU units on one input.
Python: `output_bias + sum(gains[u] * leaky_relu(weights[u] * input + biases[u]))`. -/
noncomputable def GET_LEAKY_LAYER
    {unit_count : ℕ}
    (leak : ℝ)
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ) : RealFunction :=
  fun input => output_bias
    + ∑ unit, gains unit * APPLY_LEAKY_RELU leak (weights unit * input + biases unit)

/-- **Right of any anchor, a leaky layer is a ReLU layer with one more unit,
plus a constant.** The leaks of all the units add up to one straight line, and
one ReLU unit whose kink is at the anchor draws that line from the anchor on. -/
theorem leaky_layer_is_a_relu_layer_with_one_more_unit
    {unit_count : ℕ}
    {leak : ℝ}
    (leak_le_one : leak ≤ 1)
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (anchor : ℝ) :
    let leaky_layer := GET_LEAKY_LAYER leak gains weights biases output_bias
    let relu_layer  := EVALUATE_SHALLOW_NETWORK  -- one slot more than the units
      (Finset.univ : Finset (Option (Fin unit_count)))
    ∃ (unit_gain unit_slope unit_bias : Option (Fin unit_count) → ℝ)
        (constant : ℝ),
      ∀ input, anchor ≤ input →
        leaky_layer input
          = relu_layer unit_gain unit_slope unit_bias input + constant := by
  unfold_named_pieces
  refine ⟨fun unit => Option.elim unit (∑ unit, gains unit * (leak * weights unit))
      (fun unit => (1 - leak) * gains unit),
    fun unit => Option.elim unit 1 weights,
    fun unit => Option.elim unit (-anchor) biases,
    output_bias + (∑ unit, gains unit * (leak * biases unit))
      + (∑ unit, gains unit * (leak * weights unit)) * anchor, ?_⟩
  intro input anchor_le_input
  unfold GET_LEAKY_LAYER EVALUATE_SHALLOW_NETWORK
  rw [Fintype.sum_option]
  simp only [Option.elim_none, Option.elim_some]
  rw [max_eq_left (show (0 : ℝ) ≤ 1 * input + -anchor by linarith)]
  have split :
      ∑ unit, gains unit * APPLY_LEAKY_RELU leak (weights unit * input + biases unit)
        = (∑ unit, gains unit * (leak * weights unit)) * input
          + ∑ unit, gains unit * (leak * biases unit)
          + ∑ unit, (1 - leak) * gains unit
              * max (weights unit * input + biases unit) 0 := by
    rw [Finset.sum_mul, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun unit _ => ?_
    rw [leaky_relu_is_a_relu_plus_a_straight_line leak_le_one]
    ring
  rw [split]
  ring

/-- **A leaky layer makes at most `unit_count + 2` squiggles.** One hidden
layer of leaky ReLU units pays one unit per squiggle, as a ReLU layer does. -/
theorem leaky_layer_makes_at_most_unit_count_plus_two_squiggles
    {unit_count : ℕ}
    {leak : ℝ}
    (leak_le_one : leak ≤ 1)
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (GET_LEAKY_LAYER leak gains weights biases output_bias)
      checkpoints level squiggle_count) :
    let squiggle_limit := unit_count + 2  -- one for the line, one for the ends
    squiggle_count ≤ squiggle_limit := by
  unfold_named_pieces
  obtain ⟨checkpoints_increase, is_low_at_even, is_high_at_odd⟩ := makes_squiggles
  obtain ⟨unit_gain, unit_slope, unit_bias, constant, layer_formula⟩ :=
    leaky_layer_is_a_relu_layer_with_one_more_unit leak_le_one gains weights biases
      output_bias (checkpoints 0)
  have is_right_of_anchor : ∀ i : ℕ, checkpoints 0 ≤ checkpoints i :=
    fun i => checkpoints_increase.monotone (Nat.zero_le i)
  have units_needed := one_unit_per_crossing_less_one
    (Finset.univ : Finset (Option (Fin unit_count))) unit_gain unit_slope unit_bias
    checkpoints_increase (level := level - constant) (step_count := squiggle_count)
    (fun i i_le i_even => by
      have low := is_low_at_even i i_le i_even
      rw [layer_formula _ (is_right_of_anchor i)] at low
      linarith)
    (fun i i_le i_odd => by
      have high := is_high_at_odd i i_le i_odd
      rw [layer_formula _ (is_right_of_anchor i)] at high
      linarith)
  simp only [Finset.card_univ, Fintype.card_option, Fintype.card_fin] at units_needed
  omega

/-- The tent made of two leaky ReLU units, one on each side of the fold.
Python: `1 - 2 / (1 - leak) * (leaky_relu(input - 1/2) + leaky_relu(1/2 - input))`. -/
noncomputable def APPLY_LEAKY_TENT
    (leak : ℝ)
    (input : ℝ) : ℝ :=
  1 - 2 / (1 - leak)
    * (APPLY_LEAKY_RELU leak (input - 1 / 2) + APPLY_LEAKY_RELU leak (1 / 2 - input))

/-- **Two leaky units fold like the tent.** From zero on, the leaky tent is
the tent of two ReLU units. -/
theorem leaky_tent_is_the_tent
    {leak : ℝ}
    (leak_lt_one : leak < 1)
    {input : ℝ}
    (input_nonneg : 0 ≤ input) :
    let leaky_tent := APPLY_LEAKY_TENT leak input
    let relu_tent  := APPLY_TENT input
    leaky_tent = relu_tent := by
  unfold_named_pieces
  have gap_ne_zero : (1 - leak) ≠ 0 := by linarith
  unfold APPLY_LEAKY_TENT
  rw [leaky_relu_is_a_relu_plus_a_straight_line leak_lt_one.le (input - 1 / 2),
    leaky_relu_is_a_relu_plus_a_straight_line leak_lt_one.le (1 / 2 - input)]
  rcases le_total input (1 / 2) with input_in_left_half | input_in_right_half
  · rw [tent_rises_left_of_the_fold input_nonneg input_in_left_half,
      max_eq_right (show input - 1 / 2 ≤ 0 by linarith),
      max_eq_left (show (0 : ℝ) ≤ 1 / 2 - input by linarith)]
    field_simp
    ring
  · rw [tent_falls_right_of_the_fold input_in_right_half,
      max_eq_left (show (0 : ℝ) ≤ input - 1 / 2 by linarith),
      max_eq_right (show 1 / 2 - input ≤ 0 by linarith)]
    field_simp
    ring

/-- A stack of leaky tents is the stack of tents on the unit interval. -/
theorem leaky_tent_stack_is_the_tent_stack
    {leak : ℝ}
    (leak_lt_one : leak < 1)
    {input : ℝ}
    (input_nonneg : 0 ≤ input)
    (input_le_one : input ≤ 1)
    (layer_count : ℕ) :
    let leaky_stack := (APPLY_LEAKY_TENT leak)^[layer_count] input
    let relu_stack  := APPLY_TENT^[layer_count] input
    leaky_stack = relu_stack := by
  unfold_named_pieces
  induction layer_count with
  | zero => rfl
  | succ layer_count same_so_far =>
    rw [Function.iterate_succ_apply', Function.iterate_succ_apply', same_so_far]
    exact leaky_tent_is_the_tent leak_lt_one
      (tent_layers_keep_the_unit_interval input_nonneg input_le_one layer_count).1

/-- **A stack of leaky tents makes `2 ^ layer_count` squiggles.** Two leaky
units per layer, and every layer doubles the squiggles, as for ReLU. -/
theorem leaky_tent_stack_makes_two_to_the_layers_squiggles
    {leak : ℝ}
    (leak_lt_one : leak < 1)
    (layer_count : ℕ) :
    let stack := fun input : ℝ => (APPLY_LEAKY_TENT leak)^[layer_count] input
    let grid  := fun i : ℕ => (i : ℝ) / 2 ^ layer_count
    let squiggle_count := 2 ^ layer_count  -- each layer doubles
    MAKES_SQUIGGLES stack grid (1 / 2) squiggle_count := by
  unfold_named_pieces
  obtain ⟨grid_increases, is_low_at_even, is_high_at_odd⟩ :=
    tent_zigzag_makes_two_to_the_layers_squiggles layer_count
  have same_on_the_grid : ∀ i : ℕ, i ≤ 2 ^ layer_count →
      (APPLY_LEAKY_TENT leak)^[layer_count] ((i : ℝ) / 2 ^ layer_count)
        = APPLY_TENT^[layer_count] ((i : ℝ) / 2 ^ layer_count) := by
    intro i i_le
    refine leaky_tent_stack_is_the_tent_stack leak_lt_one (by positivity) ?_ layer_count
    rw [div_le_one (by positivity)]
    exact_mod_cast i_le
  refine ⟨grid_increases, fun i i_le i_even => ?_, fun i i_le i_odd => ?_⟩
  · beta_reduce
    rw [same_on_the_grid i i_le]
    exact is_low_at_even i i_le i_even
  · beta_reduce
    rw [same_on_the_grid i i_le]
    exact is_high_at_odd i i_le i_odd

end SquigglyLine
