/-
Stacks of convolutions, stacks with strides, odd shifts, upsampling and
aliasing. For the page "Convolution, stride and upsampling".

In plain English.

* **A stack moves by at most the product.** One layer changes an output by at
  most the summed sizes of its weights times the change of the input, so
  `layer_count` layers change it by at most that sum to the power
  `layer_count`.
* **When the bound is reached.** For one layer always: let each input under
  the kernel move in the direction of the sign of its weight. For a stack it
  is reached when no weight is negative, by moving every input by the same
  amount. In general it is not reached: two layers of the kernel `[1, 1, -1]`
  are one kernel `[1, 2, -1, -2, 1]`, whose sizes add to 7 and not 9.
* **The window of a strided stack.** Output `position` of one strided layer
  reads the inputs from `2 * position` to `2 * position + width - 1`. Going
  back layer by layer the start doubles and the far end doubles and moves on
  by `width - 1`. The far end is really read: a change there alone moves the
  output by the last weight to the power `layer_count`.
* **A shift by one is not carried by a stride.** On the signal 0, 1, 0, 1 the
  strided layer reads the odd weights, and on the shifted signal the even
  weights. Both outputs are constant, so if the two sums differ no shift of
  one output is the other.
* **Stride and then repeat loses the signal.** On the same signal the stride
  keeps only the zeros.
* **Aliasing.** A stride of a wave of frequency `f` reads it at the whole
  positions `2p`. Take from `2f` the nearest whole number: whole turns do not
  show at whole positions, and the sign of what is left only turns the phase
  round.

Theorems:
* `a_stack_of_convolutions_moves_by_at_most_the_summed_kernel_to_the_power_of_the_layer_count`
* `the_one_layer_bound_is_reached`
* `the_stack_bound_is_reached_when_no_weight_is_negative`
* `the_stack_bound_is_not_reached_by_two_layers_of_one_one_minus_one`
* `a_strided_stack_reads_only_its_window`
* `the_far_end_of_the_window_of_a_strided_stack_is_read`
* `a_shift_by_one_is_not_carried_by_a_strided_layer`
* `repeating_after_a_stride_does_not_give_every_signal_back`
* `a_stride_reads_a_wave_as_the_wave_of_the_folded_frequency`
-/
import Mathlib.Basic.Real.Sign
import «fundamentals-convolution».«convolution-stride-and-upsampling».ConvolutionShift

namespace SquigglyLine

open Real

/-- **A stack moves by at most `(Σ|kernel|) ^ layer_count` times the change of
the input.** -/
theorem a_stack_of_convolutions_moves_by_at_most_the_summed_kernel_to_the_power_of_the_layer_count
    (kernel_width : ℕ)
    (kernel : Kernel)
    (layer_count : ℕ)
    {signal other_signal : Signal}
    {max_gap : ℝ}
    (signals_are_close : ∀ position, |signal position - other_signal position| ≤ max_gap)
    (position : ℕ) :
    let layer := APPLY_CONVOLUTION kernel_width kernel
    let output_gap := |layer^[layer_count] signal position - layer^[layer_count] other_signal position|
    let kernel_size := ∑ j ∈ Finset.range kernel_width, |kernel j|
    output_gap ≤ kernel_size ^ layer_count * max_gap := by
  intro layer output_gap kernel_size
  have everywhere : ∀ any_position,
      |layer^[layer_count] signal any_position - layer^[layer_count] other_signal any_position|
        ≤ kernel_size ^ layer_count * max_gap := by
    induction layer_count with
    | zero =>
      intro any_position
      simpa using signals_are_close any_position
    | succ earlier_count earlier =>
      intro any_position
      rw [Function.iterate_succ_apply', Function.iterate_succ_apply']
      have one_layer := convolution_slope_is_at_most_summed_kernel kernel_width kernel
        earlier any_position
      simp only at one_layer
      refine one_layer.trans (le_of_eq ?_)
      rw [pow_succ']
      ring
  exact everywhere position

/-- **The one-layer bound is reached.** For every kernel some signal that moves
no input by more than `max_gap` moves the output by the summed sizes of the
weights times `max_gap`. -/
theorem the_one_layer_bound_is_reached
    (kernel_width : ℕ)
    (kernel : Kernel)
    {max_gap : ℝ}
    (max_gap_nonneg : 0 ≤ max_gap)
    (position : ℕ) :
    let zero_signal : Signal := fun _ => 0
    let kernel_size := ∑ j ∈ Finset.range kernel_width, |kernel j|
    ∃ signal : Signal,
      (∀ index, |signal index - zero_signal index| ≤ max_gap) ∧
      |APPLY_CONVOLUTION kernel_width kernel signal position
          - APPLY_CONVOLUTION kernel_width kernel zero_signal position|
        = kernel_size * max_gap := by
  intro zero_signal kernel_size
  have sign_size (value : ℝ) : |Real.sign value| ≤ 1 := by
    rcases Real.sign_apply_eq value with h | h | h <;> simp [h]
  have sign_times (value : ℝ) : value * Real.sign value = |value| := by
    rcases lt_trichotomy value 0 with negative | zero | positive
    · rw [Real.sign_of_neg negative, abs_of_neg negative, mul_neg_one]
    · simp [zero]
    · rw [Real.sign_of_pos positive, abs_of_pos positive, mul_one]
  refine ⟨fun index => max_gap * Real.sign (kernel (index - position)), fun index => ?_, ?_⟩
  · simp only [zero_signal, sub_zero, abs_mul, abs_of_nonneg max_gap_nonneg]
    calc max_gap * |Real.sign (kernel (index - position))| ≤ max_gap * 1 :=
          mul_le_mul_of_nonneg_left (sign_size _) max_gap_nonneg
      _ = max_gap := mul_one _
  · have output : APPLY_CONVOLUTION kernel_width kernel
        (fun index => max_gap * Real.sign (kernel (index - position))) position
        = kernel_size * max_gap := by
      show ∑ j ∈ Finset.range kernel_width,
          kernel j * (max_gap * Real.sign (kernel (position + j - position))) = _
      rw [Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [Nat.add_sub_cancel_left, ← sign_times]
      ring
    have zero_output : APPLY_CONVOLUTION kernel_width kernel zero_signal position = 0 := by
      simp [APPLY_CONVOLUTION, zero_signal]
    rw [output, zero_output, sub_zero, abs_of_nonneg]
    exact mul_nonneg (Finset.sum_nonneg fun j _ => abs_nonneg _) max_gap_nonneg

/-- **The stack bound is reached when no weight is negative**, by moving every
input by the same amount. -/
theorem the_stack_bound_is_reached_when_no_weight_is_negative
    (kernel_width : ℕ)
    (kernel : Kernel)
    (no_weight_is_negative : ∀ j, 0 ≤ kernel j)
    (layer_count : ℕ)
    (max_gap : ℝ)
    (position : ℕ) :
    let layer := APPLY_CONVOLUTION kernel_width kernel
    let raised_signal : Signal := fun _ => max_gap
    let zero_signal : Signal := fun _ => 0
    let kernel_size := ∑ j ∈ Finset.range kernel_width, |kernel j|
    layer^[layer_count] raised_signal position - layer^[layer_count] zero_signal position
      = kernel_size ^ layer_count * max_gap := by
  intro layer raised_signal zero_signal kernel_size
  have size_is_sum : kernel_size = ∑ j ∈ Finset.range kernel_width, kernel j :=
    Finset.sum_congr rfl fun j _ => abs_of_nonneg (no_weight_is_negative j)
  have constant (value : ℝ) (count : ℕ) :
      layer^[count] (fun _ => value) = fun _ => kernel_size ^ count * value := by
    induction count with
    | zero => simp
    | succ count earlier =>
      rw [Function.iterate_succ_apply', earlier]
      funext any_position
      show ∑ j ∈ Finset.range kernel_width, kernel j * (kernel_size ^ count * value) = _
      rw [← Finset.sum_mul, ← size_is_sum, pow_succ']
      ring
  simp only [raised_signal, zero_signal, constant]
  ring

/-- **In general the stack bound is not reached.** Two layers of the kernel
`[1, 1, -1]` move an output by at most 7 times the change of the input, while
the product of the two layer bounds is 9. -/
theorem the_stack_bound_is_not_reached_by_two_layers_of_one_one_minus_one
    {signal other_signal : Signal}
    {max_gap : ℝ}
    (signals_are_close : ∀ position, |signal position - other_signal position| ≤ max_gap)
    (position : ℕ) :
    let kernel : Kernel := fun j => if j = 2 then -1 else 1
    let layer := APPLY_CONVOLUTION 3 kernel
    let kernel_size := ∑ j ∈ Finset.range 3, |kernel j|
    kernel_size ^ 2 = 9 ∧
      |layer^[2] signal position - layer^[2] other_signal position| ≤ 7 * max_gap := by
  intro kernel layer kernel_size
  constructor
  · simp [kernel_size, kernel, Finset.sum_range_succ]
    norm_num
  · have unrolled (any_signal : Signal) : layer^[2] any_signal position
        = any_signal position + 2 * any_signal (position + 1) - any_signal (position + 2)
          - 2 * any_signal (position + 3) + any_signal (position + 4) := by
      simp [layer, APPLY_CONVOLUTION, kernel, Finset.sum_range_succ, add_assoc]
      ring
    rw [unrolled, unrolled, abs_le]
    have at_zero := abs_le.mp (signals_are_close position)
    have at_one := abs_le.mp (signals_are_close (position + 1))
    have at_two := abs_le.mp (signals_are_close (position + 2))
    have at_three := abs_le.mp (signals_are_close (position + 3))
    have at_four := abs_le.mp (signals_are_close (position + 4))
    constructor <;> linarith [at_zero.1, at_zero.2, at_one.1, at_one.2, at_two.1, at_two.2,
      at_three.1, at_three.2, at_four.1, at_four.2]

/-! ### A stride after every layer -/

/-- One convolution followed by a stride of two. -/
def APPLY_STRIDED_LAYER
    (kernel_width : ℕ)
    (kernel : Kernel)
    (signal : Signal) : Signal :=
  KEEP_EVERY_SECOND (APPLY_CONVOLUTION kernel_width kernel signal)

/-- **The window of a strided stack.** After `layer_count` layers with a stride
of two, output `position` depends only on the inputs from
`position * 2 ^ layer_count` to
`position * 2 ^ layer_count + (kernel_width - 1) * (2 ^ layer_count - 1)`. -/
theorem a_strided_stack_reads_only_its_window
    (kernel_width : ℕ)
    (kernel : Kernel)
    (layer_count : ℕ) :
    ∀ {signal other_signal : Signal} {position : ℕ},
      let window_start := position * 2 ^ layer_count
      let window_reach := (kernel_width - 1) * (2 ^ layer_count - 1)
      let layers := (APPLY_STRIDED_LAYER kernel_width kernel)^[layer_count]
      (∀ index, window_start ≤ index → index ≤ window_start + window_reach →
        signal index = other_signal index) →
      layers signal position = layers other_signal position := by
  induction layer_count with
  | zero =>
    intro signal other_signal position window_start window_reach layers signals_agree
    exact signals_agree position (by simp [window_start]) (by simp [window_start, window_reach])
  | succ earlier_count earlier =>
    intro signal other_signal position window_start window_reach layers signals_agree
    simp only [layers, Function.iterate_succ_apply]
    refine earlier fun index index_ge index_le => ?_
    refine convolution_reads_only_under_its_kernel kernel_width kernel
      fun input input_ge input_lt => signals_agree input ?_ ?_
    · calc window_start = 2 * (position * 2 ^ earlier_count) := by
            simp only [window_start, pow_succ]; ring
        _ ≤ 2 * index := Nat.mul_le_mul_left 2 index_ge
        _ ≤ input := input_ge
    · have one_le : 1 ≤ 2 ^ earlier_count := Nat.one_le_two_pow
      have reach_splits : window_reach
          = 2 * ((kernel_width - 1) * (2 ^ earlier_count - 1)) + (kernel_width - 1) := by
        obtain ⟨less, is_less⟩ : ∃ less, 2 ^ earlier_count = less + 1 :=
          ⟨2 ^ earlier_count - 1, by omega⟩
        simp only [window_reach, pow_succ, is_less]
        rw [show (less + 1) * 2 - 1 = 2 * less + 1 by omega, Nat.add_sub_cancel]
        ring
      have start_splits : window_start = 2 * (position * 2 ^ earlier_count) := by
        simp only [window_start, pow_succ]; ring
      omega

/-- **The far end of the window is read.** Two signals that differ by `change`
at the far end of the window, and nowhere else inside it, give outputs that
differ by the last weight to the power `layer_count` times `change`. -/
theorem the_far_end_of_the_window_of_a_strided_stack_is_read
    (kernel_width : ℕ)
    (kernel : Kernel)
    (width_pos : 0 < kernel_width)
    (layer_count : ℕ) :
    ∀ {signal other_signal : Signal} {position : ℕ} {change : ℝ},
      let far_end := position * 2 ^ layer_count + (kernel_width - 1) * (2 ^ layer_count - 1)
      let layers := (APPLY_STRIDED_LAYER kernel_width kernel)^[layer_count]
      (∀ index, index < far_end → signal index = other_signal index) →
      signal far_end - other_signal far_end = change →
      layers signal position - layers other_signal position
        = kernel (kernel_width - 1) ^ layer_count * change := by
  induction layer_count with
  | zero =>
    intro signal other_signal position change far_end layers _ differ
    have at_end : far_end = position := by simp [far_end]
    rw [at_end] at differ
    simpa [layers] using differ
  | succ earlier_count earlier =>
    intro signal other_signal position change far_end layers agree_before differ
    set earlier_end := position * 2 ^ earlier_count
      + (kernel_width - 1) * (2 ^ earlier_count - 1) with earlier_end_def
    have end_splits : far_end = 2 * earlier_end + (kernel_width - 1) := by
      have one_le : 1 ≤ 2 ^ earlier_count := Nat.one_le_two_pow
      obtain ⟨less, is_less⟩ : ∃ less, 2 ^ earlier_count = less + 1 :=
        ⟨2 ^ earlier_count - 1, by omega⟩
      simp only [far_end, earlier_end_def, pow_succ, is_less]
      rw [show (less + 1) * 2 - 1 = 2 * less + 1 by omega, Nat.add_sub_cancel]
      ring
    simp only [layers, Function.iterate_succ_apply]
    have before : ∀ index, index < earlier_end →
        APPLY_STRIDED_LAYER kernel_width kernel signal index
          = APPLY_STRIDED_LAYER kernel_width kernel other_signal index := by
      intro index index_lt
      refine convolution_reads_only_under_its_kernel kernel_width kernel
        fun input _ input_lt => agree_before input ?_
      omega
    have at_end : APPLY_STRIDED_LAYER kernel_width kernel signal earlier_end
        - APPLY_STRIDED_LAYER kernel_width kernel other_signal earlier_end
        = kernel (kernel_width - 1) * change := by
      show ∑ j ∈ Finset.range kernel_width, kernel j * signal (2 * earlier_end + j)
        - ∑ j ∈ Finset.range kernel_width, kernel j * other_signal (2 * earlier_end + j) = _
      rw [← Finset.sum_sub_distrib,
        Finset.sum_eq_single_of_mem (kernel_width - 1) (Finset.mem_range.mpr (by omega))]
      · rw [← mul_sub, ← end_splits, differ]
      · intro j j_in j_ne
        have := Finset.mem_range.mp j_in
        rw [agree_before (2 * earlier_end + j) (by omega), sub_self]
    have inner := earlier (position := position)
      (change := kernel (kernel_width - 1) * change) before at_end
    rw [inner, pow_succ]
    ring

/-! ### Odd shifts, upsampling and aliasing -/

/-- The signal 0, 1, 0, 1, and so on. -/
def ALTERNATING_SIGNAL : Signal :=
  fun position => if position % 2 = 0 then 0 else 1

/-- **A shift by one is not carried by a stride.** If the weights at even and
at odd offsets have different sums, the strided output of the signal
0, 1, 0, 1 moved by one place is not the strided output moved by any number
of places. -/
theorem a_shift_by_one_is_not_carried_by_a_strided_layer
    (kernel_width : ℕ)
    (kernel : Kernel)
    (sums_differ :
      ∑ j ∈ Finset.range kernel_width, kernel j * ALTERNATING_SIGNAL j
        ≠ ∑ j ∈ Finset.range kernel_width, kernel j * ALTERNATING_SIGNAL (j + 1))
    (output_shift : ℕ) :
    let strided_of_shifted :=
      APPLY_STRIDED_LAYER kernel_width kernel (SHIFT_SIGNAL 1 ALTERNATING_SIGNAL)
    let shifted_strided :=
      SHIFT_SIGNAL output_shift
        (APPLY_STRIDED_LAYER kernel_width kernel ALTERNATING_SIGNAL)
    strided_of_shifted ≠ shifted_strided := by
  intro strided_of_shifted shifted_strided same
  have at_start := congrFun same 0
  have period (index offset : ℕ) :
      ALTERNATING_SIGNAL (2 * index + offset) = ALTERNATING_SIGNAL offset := by
    simp [ALTERNATING_SIGNAL, Nat.add_mod]
  have left : strided_of_shifted 0
      = ∑ j ∈ Finset.range kernel_width, kernel j * ALTERNATING_SIGNAL (j + 1) := by
    show ∑ j ∈ Finset.range kernel_width,
        kernel j * SHIFT_SIGNAL 1 ALTERNATING_SIGNAL (2 * 0 + j) = _
    refine Finset.sum_congr rfl fun j _ => ?_
    simp [SHIFT_SIGNAL]
  have right : shifted_strided 0
      = ∑ j ∈ Finset.range kernel_width, kernel j * ALTERNATING_SIGNAL j := by
    show ∑ j ∈ Finset.range kernel_width,
        kernel j * ALTERNATING_SIGNAL (2 * (0 + output_shift) + j) = _
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [period]
  rw [left, right] at at_start
  exact sums_differ at_start.symm

/-- **Stride and then repeat does not give every signal back.** -/
theorem repeating_after_a_stride_does_not_give_every_signal_back :
    ∃ signal : Signal, REPEAT_EVERY_SAMPLE (KEEP_EVERY_SECOND signal) ≠ signal := by
  refine ⟨ALTERNATING_SIGNAL, fun same => ?_⟩
  have at_one := congrFun same 1
  simp [REPEAT_EVERY_SAMPLE, KEEP_EVERY_SECOND, ALTERNATING_SIGNAL] at at_one

/-- **Aliasing.** A wave of `frequency` cycles for each sample, read at every
second sample, is a wave of `|2 * frequency - round (2 * frequency)|` cycles
for each sample, which is at most one half. Its phase is the old one or its
negative. -/
theorem a_stride_reads_a_wave_as_the_wave_of_the_folded_frequency
    (frequency phase : ℝ)
    (position : ℕ) :
    let whole_turns := round (2 * frequency)
    let left_over := 2 * frequency - whole_turns
    let folded := |left_over|
    let folded_phase := if 0 ≤ left_over then phase else -phase
    folded ≤ 1 / 2 ∧
      cos (2 * π * frequency * (2 * position) + phase)
        = cos (2 * π * folded * position + folded_phase) := by
  intro whole_turns left_over folded folded_phase
  refine ⟨abs_sub_round (2 * frequency), ?_⟩
  have drop_turns : cos (2 * π * frequency * (2 * position) + phase)
      = cos (2 * π * left_over * position + phase) := by
    have split : 2 * π * frequency * (2 * position) + phase
        = (2 * π * left_over * position + phase)
          + ((whole_turns * position : ℤ) : ℝ) * (2 * π) := by
      simp only [left_over]
      push_cast
      ring
    rw [split, cos_add_int_mul_two_pi]
  rw [drop_turns]
  simp only [folded, folded_phase]
  split_ifs with sign
  · rw [abs_of_nonneg sign]
  · rw [abs_of_neg (not_le.mp sign), ← cos_neg]
    congr 1
    ring

end SquigglyLine
