/-
One wave against a layer of ramps: three numbers against one unit per half
wave.

A wave `amplitude * sin(frequency * x)` is set by three numbers however fast
it wiggles (the third, a phase, is zero here). A one-hidden-layer ReLU network
is a sum of ramps, and `../../connection-to-the-wind-tunnel/folds/DepthSeparation.lean` proves that it pays one unit per
crossing. Put together: a layer of ramps that stays closer to the wave than
the wave's own amplitude, over `wave_count` half waves, has at least
`wave_count - 1` units, which is three times as many parameters.

What this does **not** say. It is about one hidden layer; a deep stack of
ramps doubles its turns with every layer (`tent_layers_zigzag_on_the_grid`).
It counts parameters, not the digits each parameter needs: a frequency that
puts `wave_count` half waves in a fixed stretch needs about `log wave_count`
more digits than a slow one. And it is about what can be stored, not about
what gradient descent finds: `learning_claim_fails_for_random_phase_waves`
says fast waves are hard to learn.

* `wave_is_low_then_high_at_its_checkpoints`: at the checkpoints
  `(3π/2 + i·π) / frequency` the sine is `-1` for even `i` and `+1` for odd `i`.
* `layer_of_ramps_following_a_wave_needs_a_unit_per_half_wave`: the count.

| Name                  | Meaning                                              |
|-----------------------|------------------------------------------------------|
| `GET_WAVE_CHECKPOINT` | the input where the wave reaches its `i`-th trough or crest |
-/
import «connection-to-the-wind-tunnel».folds.DepthSeparation
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

namespace SquigglyLine

open Real

variable {Index : Type*}

/-- The input where the wave reaches its `i`-th trough (even `i`) or crest
(odd `i`).

    def GET_WAVE_CHECKPOINT(frequency, i):
        return (3 * pi / 2 + i * pi) / frequency
-/
noncomputable def GET_WAVE_CHECKPOINT (frequency : ℝ) (i : ℕ) : ℝ :=
  (3 * π / 2 + i * π) / frequency

/-- **The wave is low, then high, at its checkpoints.** -/
theorem wave_is_low_then_high_at_its_checkpoints
    {frequency : ℝ}
    (frequency_is_positive : 0 < frequency)
    (i : ℕ) :
    sin (frequency * GET_WAVE_CHECKPOINT frequency i) = -(-1) ^ i := by
  have cancel : frequency * GET_WAVE_CHECKPOINT frequency i = 3 * π / 2 + i * π := by
    unfold GET_WAVE_CHECKPOINT
    field_simp
  have trough : sin (3 * π / 2) = -1 := by
    have split : 3 * π / 2 = π / 2 + π := by ring
    rw [split, sin_add_pi, sin_pi_div_two]
  rw [cancel, sin_add_nat_mul_pi, trough]
  ring

/-- **A layer of ramps that follows a wave needs a unit per half wave.** If a
one-hidden-layer ReLU network is closer to `amplitude * sin(frequency * x)`
than `amplitude` at the first `wave_count + 1` troughs and crests, it has at
least `wave_count - 1` units. The wave itself is set by its amplitude and its
frequency, whatever `wave_count` is. -/
theorem layer_of_ramps_following_a_wave_needs_a_unit_per_half_wave
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    {frequency amplitude : ℝ}
    (frequency_is_positive : 0 < frequency)
    (wave_count : ℕ)
    (is_closer_than_the_amplitude : ∀ i ≤ wave_count,
      |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (GET_WAVE_CHECKPOINT frequency i)
        - amplitude * sin (frequency * GET_WAVE_CHECKPOINT frequency i)| < amplitude) :
    wave_count - 1 ≤ units.card := by
  have checkpoints_increase : StrictMono (GET_WAVE_CHECKPOINT frequency) := by
    intro first second first_lt_second
    unfold GET_WAVE_CHECKPOINT
    have cast_lt : (first : ℝ) < second := by exact_mod_cast first_lt_second
    have step : (first : ℝ) * π < second * π := by
      exact mul_lt_mul_of_pos_right cast_lt pi_pos
    exact div_lt_div_of_pos_right (by linarith) frequency_is_positive
  refine one_unit_per_crossing_less_one units unit_gain unit_slope unit_bias
    checkpoints_increase (level := 0) (step_count := wave_count) ?_ ?_
  · intro i in_range is_even
    have close := abs_lt.mp (is_closer_than_the_amplitude i in_range)
    rw [wave_is_low_then_high_at_its_checkpoints frequency_is_positive, is_even.neg_one_pow]
      at close
    linarith [close.2]
  · intro i in_range is_not_even
    have close := abs_lt.mp (is_closer_than_the_amplitude i in_range)
    rw [wave_is_low_then_high_at_its_checkpoints frequency_is_positive,
      (Nat.not_even_iff_odd.mp is_not_even).neg_one_pow] at close
    linarith [close.1]

end SquigglyLine
