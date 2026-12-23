/-
The tent network is an instance of the squiggly line theorem for any function.

The tent of `Depth.lean` lives on the unit interval. Continue it to every
input by repeating it: the **tent wave** `2 * |x - round(x)|`, which is twice
the distance from the input to the nearest whole number (a triangle wave of
period 1). Then

* on the unit interval the tent wave is the tent;
* `layer_count + 1` tent layers are the tent wave squeezed by
  `2 ^ layer_count`, so depth is a squeeze by a power of two;
* the tent wave with a uniformly random shift meets the three conditions of
  `squiggly_line_theorem_general`: every draw takes every value of the unit
  interval within half a period, no draw is steeper than 2, and the output has
  the same distribution at every input.

So the four claims of the theorem hold for the randomly shifted tent wave
squeezed by any factor, and the tent network is the draw with shift zero,
squeezed by `2 ^ layer_count` and read on the unit interval.

What this does not say: the network itself has no random shift. Claims 1, 2
and 4 are statements about every draw, so they hold for the draw with shift
zero. Claim 3, the flat loss, is an average over the shift.

| Name                     | Meaning                                              |
|--------------------------|------------------------------------------------------|
| `GET_TENT_WAVE`          | twice the distance to the nearest whole number       |
| `GET_TENT_WAVE_PROFILE`  | one period of the tent wave, as a function on a circle |
| `MAKE_RANDOM_TENT_WAVE`  | the tent wave with a uniformly random shift          |

Theorems: `tent_wave_is_the_tent_on_the_unit_interval`,
`tent_layers_are_the_tent_wave_squeezed`,
`tent_wave_has_slope_at_most_two`,
`shifted_tent_wave_covers_the_unit_interval_within_half_a_period`,
`the_tent_wave_meets_the_conditions_of_the_theorem`,
`tent_layers_fit_any_target_after_a_small_warp`.
-/
import «connection-to-the-wind-tunnel».folds.TentCloser
import «the-squiggly-line-theorem».«the-sine».RandomPhase
import «the-squiggly-line-theorem».«any-function».Instances

namespace SquigglyLine

open MeasureTheory Filter Topology NNReal

/-- The tent wave: twice the distance from the input to the nearest whole
number. Python: `2 * abs(input - round(input))`. -/
noncomputable def GET_TENT_WAVE (input : ℝ) : ℝ :=
  2 * |input - round input|

/-! ## The tent wave repeats, and it is even -/

/-- Adding a whole number to the input does not change the tent wave. -/
theorem tent_wave_ignores_a_whole_number_shift
    (input : ℝ)
    (whole_number : ℤ) :
    let shifted_input : ℝ := input + whole_number
    GET_TENT_WAVE shifted_input = GET_TENT_WAVE input := by
  unfold_named_pieces
  unfold GET_TENT_WAVE
  rw [round_add_intCast]
  push_cast
  congr 2
  ring

/-- The tent wave repeats every whole number. -/
theorem tent_wave_repeats_every_whole_number :
    let period : ℝ := 1  -- the gap between two whole numbers
    Function.Periodic GET_TENT_WAVE period := by
  unfold_named_pieces
  intro input
  simpa using tent_wave_ignores_a_whole_number_shift input 1

/-- The tent wave is even: it has the same value at `-input` and `input`. -/
theorem tent_wave_is_even
    (input : ℝ) :
    let mirrored_input := -input
    GET_TENT_WAVE mirrored_input = GET_TENT_WAVE input := by
  unfold_named_pieces
  unfold GET_TENT_WAVE
  congr 1
  -- The nearest whole number to `-input` is no further than `-round(input)`, and the other way round.
  have minus_is_no_further :
      |-input - round (-input)| ≤ |input - round input| := by
    have nearest := round_le (-input) (-round input)
    push_cast at nearest
    rwa [show -input - -(round input : ℝ) = -(input - round input) by ring,
      abs_neg] at nearest
  have plus_is_no_further :
      |input - round input| ≤ |-input - round (-input)| := by
    have nearest := round_le input (-round (-input))
    push_cast at nearest
    rwa [show input - -(round (-input) : ℝ)
        = -(-input - round (-input)) by ring,
      abs_neg] at nearest
  exact le_antisymm minus_is_no_further plus_is_no_further

/-- Within half a step of zero, the nearest whole number is zero: the tent
wave is twice the size of the input. -/
theorem tent_wave_near_zero
    {input : ℝ}
    (input_is_small : |input| ≤ 1 / 2) :
    let twice_the_size := 2 * |input|  -- there and back to the nearest whole number, 0
    GET_TENT_WAVE input = twice_the_size := by
  unfold_named_pieces
  unfold GET_TENT_WAVE
  congr 1
  refine le_antisymm (by simpa using round_le input 0) ?_
  by_cases nearest_is_zero : round input = 0
  · simp [nearest_is_zero]
  · -- Any other whole number is at least half a step away.
    have whole_number_is_far : (1 : ℝ) ≤ |(round input : ℝ)| := by
      exact_mod_cast Int.one_le_abs nearest_is_zero
    have gap : |(round input : ℝ)| - |input| ≤ |(round input : ℝ) - input| :=
      abs_sub_abs_le_abs_sub _ _
    rw [abs_sub_comm] at gap
    linarith

/-! ## The tent network is the tent wave, squeezed -/

/-- On the unit interval the tent wave is the tent of `Depth.lean`. -/
theorem tent_wave_is_the_tent_on_the_unit_interval
    {input : ℝ}
    (input_in_unit : input ∈ Set.Icc (0 : ℝ) 1) :
    let wave_value := GET_TENT_WAVE input
    let tent_value := APPLY_TENT input
    wave_value = tent_value := by
  unfold_named_pieces
  rcases le_total input (1 / 2) with input_in_left_half | input_in_right_half
  · -- Left half: the nearest whole number is 0.
    rw [tent_wave_near_zero
        (by rw [abs_of_nonneg input_in_unit.1]; exact input_in_left_half),
      abs_of_nonneg input_in_unit.1,
      tent_rises_left_of_the_fold input_in_unit.1 input_in_left_half]
  · -- Right half: the nearest whole number is 1.
    have shifted : GET_TENT_WAVE input = GET_TENT_WAVE (input - 1) := by
      have one_step_on := tent_wave_ignores_a_whole_number_shift (input - 1) 1
      simpa using one_step_on
    rw [shifted,
      tent_wave_near_zero
        (by rw [abs_of_nonpos (by linarith [input_in_unit.2])]; linarith),
      abs_of_nonpos (by linarith [input_in_unit.2]),
      tent_falls_right_of_the_fold input_in_right_half]
    ring

/-- **Depth is a squeeze by a power of two.** On the unit interval,
`layer_count + 1` tent layers are the tent wave read at `2 ^ layer_count`
times the input. -/
theorem tent_layers_are_the_tent_wave_at_a_scaled_input
    (layer_count : ℕ)
    {input : ℝ}
    (input_in_unit : input ∈ Set.Icc (0 : ℝ) 1) :
    let tent_network := APPLY_TENT^[layer_count + 1]
    let scaled_input := 2 ^ layer_count * input  -- each layer doubles the frequency
    tent_network input = GET_TENT_WAVE scaled_input := by
  unfold_named_pieces
  induction layer_count generalizing input with
  | zero =>
    -- One layer is the tent itself.
    rw [pow_zero, one_mul,
      tent_wave_is_the_tent_on_the_unit_interval input_in_unit]
    rfl
  | succ layer_count fewer_layers =>
    -- Peel off the first layer, and use the shorter network on its output.
    rw [Function.iterate_succ_apply,
      fewer_layers
        (tent_keeps_the_unit_interval input_in_unit.1 input_in_unit.2)]
    rcases le_total input (1 / 2) with input_in_left_half | input_in_right_half
    · -- Left half: the first layer doubles the input.
      rw [tent_rises_left_of_the_fold input_in_unit.1 input_in_left_half]
      congr 1
      rw [pow_succ]
      ring
    · -- Right half: the first layer mirrors the input, and the tent wave is even and repeats.
      rw [tent_falls_right_of_the_fold input_in_right_half]
      have mirrored :
          (2 : ℝ) ^ layer_count * (2 - 2 * input)
            = -(2 ^ (layer_count + 1) * input)
              + ((2 ^ (layer_count + 1) : ℤ) : ℝ) := by
        push_cast
        rw [pow_succ]
        ring
      rw [mirrored, tent_wave_ignores_a_whole_number_shift, tent_wave_is_even]

/-! ## The three conditions -/

/-- **Steeper.** The tent wave has slope at most 2. -/
theorem tent_wave_has_slope_at_most_two :
    let steepest_slope : SlopeLimit := 2  -- the tent climbs 1 over half a period
    LipschitzWith steepest_slope GET_TENT_WAVE := by
  unfold_named_pieces
  -- The distance to the nearest whole number changes by at most the change of the input.
  have one_way : ∀ input other_input : ℝ,
      |input - round input| - |other_input - round other_input|
        ≤ |input - other_input| := by
    intro input other_input
    have nearest := round_le input (round other_input)
    have triangle := abs_sub_le input other_input (round other_input : ℝ)
    linarith
  refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
  rw [Real.dist_eq, Real.dist_eq]
  unfold GET_TENT_WAVE
  rw [← mul_sub, abs_mul, abs_two]
  have forwards := one_way input other_input
  have backwards := one_way other_input input
  rw [abs_sub_comm other_input input] at backwards
  have change_is_small :
      |(|input - round input| - |other_input - round other_input|)|
        ≤ |input - other_input| :=
    abs_le.mpr ⟨by linarith, by linarith⟩
  simpa using mul_le_mul_of_nonneg_left change_is_small
    (by norm_num : (0 : ℝ) ≤ 2)

/-- **Closer.** The tent wave, shifted by any amount, takes every value of
the unit interval within half a period of every input. -/
theorem shifted_tent_wave_covers_the_unit_interval_within_half_a_period
    (shift : ℝ) :
    let shifted_tent_wave : Model ℝ :=
      fun input => GET_TENT_WAVE (input + shift)
    let half_period : ℝ := 1 / 2
    let unit_interval := Set.Icc (0 : ℝ) 1
    COVERS_WITHIN shifted_tent_wave half_period unit_interval := by
  unfold_named_pieces
  intro input label label_in_unit
  -- Write the shifted input as its nearest whole number plus an offset of at most a half.
  set offset : ℝ := input + shift - round (input + shift) with offset_def
  have offset_is_small : |offset| ≤ 1 / 2 := abs_sub_round (input + shift)
  -- The wave is at height `label` at the offsets `label / 2` and `-label / 2`. Take the one on the side of `offset`.
  rcases le_total 0 offset with offset_nonneg | offset_nonpos
  · refine ⟨input + (label / 2 - offset), ?_, ?_⟩
    · have offset_bounds := abs_le.mp offset_is_small
      rw [Real.dist_eq, abs_le]
      constructor <;> linarith [label_in_unit.1, label_in_unit.2]
    · have at_the_new_offset :
          input + (label / 2 - offset) + shift
            = label / 2 + (round (input + shift) : ℝ) := by
        rw [offset_def]
        ring
      show GET_TENT_WAVE (input + (label / 2 - offset) + shift) = label
      rw [at_the_new_offset, tent_wave_ignores_a_whole_number_shift,
        tent_wave_near_zero (by
          rw [abs_of_nonneg (by linarith [label_in_unit.1])]
          linarith [label_in_unit.2]),
        abs_of_nonneg (by linarith [label_in_unit.1])]
      ring
  · refine ⟨input + (-(label / 2) - offset), ?_, ?_⟩
    · have offset_bounds := abs_le.mp offset_is_small
      rw [Real.dist_eq, abs_le]
      constructor <;> linarith [label_in_unit.1, label_in_unit.2]
    · have at_the_new_offset :
          input + (-(label / 2) - offset) + shift
            = -(label / 2) + (round (input + shift) : ℝ) := by
        rw [offset_def]
        ring
      show GET_TENT_WAVE (input + (-(label / 2) - offset) + shift) = label
      rw [at_the_new_offset, tent_wave_ignores_a_whole_number_shift,
        tent_wave_is_even,
        tent_wave_near_zero (by
          rw [abs_of_nonneg (by linarith [label_in_unit.1])]
          linarith [label_in_unit.2]),
        abs_of_nonneg (by linarith [label_in_unit.1])]
      ring

/-! ## The tent wave with a random shift -/

instance : Fact ((0 : ℝ) < 1) := ⟨one_pos⟩

/-- One period of the tent wave, as a function on the circle of circumference 1.
Python: `lambda phase: GET_TENT_WAVE(phase % 1)`. -/
noncomputable def GET_TENT_WAVE_PROFILE : Profile 1 :=
  tent_wave_repeats_every_whole_number.lift

/-- The profile of the tent wave is continuous, so its distribution is defined. -/
theorem tent_wave_profile_is_continuous :
    Continuous GET_TENT_WAVE_PROFILE :=
  tent_wave_has_slope_at_most_two.continuous.quotient_liftOn' _

/-- The tent wave with a uniformly random shift.

    shift = uniform(0, 1)
    tent_wave = lambda input: 2 * abs(input + shift - round(input + shift))
-/
noncomputable def MAKE_RANDOM_TENT_WAVE : RandomFunction ℝ :=
  MAKE_RANDOM_PHASE_WAVE GET_TENT_WAVE_PROFILE
    tent_wave_profile_is_continuous.measurable 1

/-- A draw of the random tent wave is the tent wave shifted by a real number. -/
theorem random_tent_wave_is_the_tent_wave_shifted
    (shift : ℝ) :
    let drawn_phase : AddCircle (1 : ℝ) := (shift : AddCircle (1 : ℝ))
    let drawn_wave := MAKE_RANDOM_TENT_WAVE.eval drawn_phase
    let shifted_wave : Model ℝ := fun input => GET_TENT_WAVE (input + shift)
    drawn_wave = shifted_wave := by
  unfold_named_pieces
  funext input
  show GET_TENT_WAVE_PROFILE (↑(1 * input) + ↑shift)
    = GET_TENT_WAVE (input + shift)
  rw [one_mul, ← AddCircle.coe_add]
  rfl

/-- **The tent wave meets the three conditions of the theorem for any
function.** Every draw takes every value of the unit interval within half a
period, no draw is steeper than 2, and the output has the same distribution at
every input. So `a_model_that_meets_the_conditions_obeys_the_four_claims`
gives the four claims for the tent wave squeezed by any factor. -/
theorem the_tent_wave_meets_the_conditions_of_the_theorem :
    let half_period : ℝ := 1 / 2
    let slope_limit : SlopeLimit := 2
    let unit_interval := Set.Icc (0 : ℝ) 1
    MEETS_THE_CONDITIONS_OF_THE_THEOREM MAKE_RANDOM_TENT_WAVE half_period
      slope_limit unit_interval := by
  unfold_named_pieces
  refine ⟨fun phase => ?_, fun phase => ?_, fun input other_input => ?_⟩
  · -- Every point of the circle is a real shift.
    obtain ⟨shift, rfl⟩ := QuotientAddGroup.mk_surjective phase
    rw [random_tent_wave_is_the_tent_wave_shifted]
    exact shifted_tent_wave_covers_the_unit_interval_within_half_a_period shift
  · obtain ⟨shift, rfl⟩ := QuotientAddGroup.mk_surjective phase
    rw [random_tent_wave_is_the_tent_wave_shifted]
    refine LipschitzWith.of_dist_le_mul fun input other_input => ?_
    simpa using tent_wave_has_slope_at_most_two.dist_le_mul (input + shift)
      (other_input + shift)
  · -- A uniform shift plus a fixed amount is a uniform shift.
    show (MAKE_RANDOM_PHASE_WAVE GET_TENT_WAVE_PROFILE
          tent_wave_profile_is_continuous.measurable 1).marginal input
      = (MAKE_RANDOM_PHASE_WAVE GET_TENT_WAVE_PROFILE
          tent_wave_profile_is_continuous.measurable 1).marginal other_input
    rw [marginal_of_random_phase_wave_is_profile_at_uniform_phase,
      marginal_of_random_phase_wave_is_profile_at_uniform_phase]

/-- **The tent network is a draw of the squeezed tent wave.** On the unit
interval, `layer_count + 1` tent layers are the random tent wave with shift
zero, squeezed by `2 ^ layer_count`. -/
theorem tent_layers_are_the_tent_wave_squeezed
    (layer_count : ℕ)
    {input : ℝ}
    (input_in_unit : input ∈ Set.Icc (0 : ℝ) 1) :
    let tent_network := APPLY_TENT^[layer_count + 1]
    let squeeze_factor : ℝ := 2 ^ layer_count  -- each layer doubles the frequency
    let no_shift : AddCircle (1 : ℝ) := ((0 : ℝ) : AddCircle (1 : ℝ))
    let squeezed_tent_wave :=
      (MAKE_RANDOM_TENT_WAVE.compress squeeze_factor).eval no_shift
    tent_network input = squeezed_tent_wave input := by
  unfold_named_pieces
  show APPLY_TENT^[layer_count + 1] input
    = MAKE_RANDOM_TENT_WAVE.eval ((0 : ℝ) : AddCircle (1 : ℝ))
        ((2 : ℝ) ^ layer_count • input)
  rw [random_tent_wave_is_the_tent_wave_shifted, smul_eq_mul]
  show APPLY_TENT^[layer_count + 1] input
    = GET_TENT_WAVE (2 ^ layer_count * input + 0)
  rw [add_zero]
  exact tent_layers_are_the_tent_wave_at_a_scaled_input layer_count
    input_in_unit

/-! ## The warp, for the network itself -/

/-- **A small shift of the input fits any target.** For any target with
values in the unit interval, each input of the unit interval can be moved by
at most `1 / 2 ^ layer_count`, staying in the unit interval, to a place where
`layer_count` tent layers give the target's value. This is claim 4 for the
network itself, with no periodic continuation. -/
theorem tent_layers_fit_any_target_after_a_small_warp
    (layer_count : ℕ)
    (target : Model ℝ)
    (target_stays_in_unit : ∀ input, target input ∈ Set.Icc (0 : ℝ) 1) :
    let unit_interval := Set.Icc (0 : ℝ) 1
    let tent_network := APPLY_TENT^[layer_count]
    let max_shift : ℝ := 1 / 2 ^ layer_count  -- the reach of `tent_layers_cover_within_one_over_two_to_the_layers`
    ∃ warp : ℝ → ℝ, ∀ input ∈ unit_interval,
      let stays_in_unit := warp input ∈ unit_interval
      let moves_a_little := |input - warp input| ≤ max_shift
      let hits_the_target := tent_network (warp input) = target input
      stays_in_unit ∧ moves_a_little ∧ hits_the_target := by
  unfold_named_pieces
  -- For each input of the unit interval, the covering theorem gives a nearby input with the target's value.
  have covered : ∀ input : ℝ, ∃ other_input : ℝ,
      input ∈ Set.Icc (0 : ℝ) 1 →
        other_input ∈ Set.Icc (0 : ℝ) 1
          ∧ |input - other_input| ≤ 1 / 2 ^ layer_count
          ∧ APPLY_TENT^[layer_count] other_input = target input := by
    intro input
    by_cases input_in_unit : input ∈ Set.Icc (0 : ℝ) 1
    · obtain ⟨other_input, other_in_unit, is_close, hits_label⟩ :=
        tent_layers_cover_within_one_over_two_to_the_layers layer_count
          input_in_unit (target_stays_in_unit input)
      exact ⟨other_input, fun _ => ⟨other_in_unit, is_close, hits_label⟩⟩
    · exact ⟨input, fun input_in_unit' => absurd input_in_unit' input_in_unit⟩
  -- Collect those inputs into one warp.
  choose warp warp_works using covered
  exact ⟨warp, fun input input_in_unit => warp_works input input_in_unit⟩

end SquigglyLine
