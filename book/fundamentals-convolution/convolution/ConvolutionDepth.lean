/-
Depth against width, for convolution: what one layer can never do.

A layer of kernel width `kernel_width` reads, for the output at a position,
only the `kernel_width` inputs that start there. That holds for any number of
channels and any way of combining them: one hidden layer is some function of
those inputs. So it cannot compute an output that depends on an input further
away. A stack of `layer_count` layers of the same width reaches
`layer_count × (kernel_width - 1)` positions further, and the kernel that picks
the last input under it moves a value across all of that.

Why. Take two signals that differ only at the far position. The one layer sees
the same inputs, so it gives the same answer. The stack does not.

What this does not say: a single layer with a wider kernel, of width
`layer_count × (kernel_width - 1) + 1`, can do it, and with no more weights.
The separation is at a fixed kernel width.

| Name                  | Meaning                                  |
|-----------------------|------------------------------------------|
| `GET_LAST_TAP_KERNEL` | the kernel that picks the last input     |
-/
import «fundamentals-convolution».convolution.Convolution

namespace SquigglyLine.ConvolutionDepth

/-- The kernel that is 1 on the last input under it and 0 elsewhere. -/
def GET_LAST_TAP_KERNEL (kernel_width : ℕ) : Kernel :=
  fun offset => if offset = kernel_width - 1 then 1 else 0

/-- A layer with the last-tap kernel shifts the signal. -/
theorem a_layer_with_the_last_tap_kernel_reads_the_input_at_the_far_end
    (kernel_width : ℕ)
    (width_positive : 0 < kernel_width)
    (signal : Signal)
    (position : ℕ) :
    APPLY_CONVOLUTION kernel_width (GET_LAST_TAP_KERNEL kernel_width)
        signal position
      = signal (position + (kernel_width - 1)) := by
  unfold APPLY_CONVOLUTION GET_LAST_TAP_KERNEL
  rw [Finset.sum_eq_single (kernel_width - 1)]
  · simp
  · intro offset _ different
    simp [different]
  · intro missing
    exact absurd (Finset.mem_range.mpr (by omega)) missing

/-- A stack of last-tap layers reads the input `layer_count` kernel reaches
away. -/
theorem a_stack_of_last_tap_layers_carries_a_value_across_all_its_layers
    (kernel_width : ℕ)
    (width_positive : 0 < kernel_width)
    (layer_count : ℕ)
    (signal : Signal)
    (position : ℕ) :
    (APPLY_CONVOLUTION kernel_width
        (GET_LAST_TAP_KERNEL kernel_width))^[layer_count] signal position
      = signal (position + layer_count * (kernel_width - 1)) := by
  induction layer_count generalizing position with
  | zero => simp
  | succ layer_count previous =>
    rw [Function.iterate_succ_apply',
      a_layer_with_the_last_tap_kernel_reads_the_input_at_the_far_end
        _ width_positive, previous]
    congr 1
    ring

/-- **No single layer of the same width computes what two or more layers do.**
`one_layer` is any function of the signal that reads only the `kernel_width`
inputs from position 0, whatever its number of channels. -/
theorem no_single_layer_of_the_same_width_computes_what_a_deeper_stack_computes
    (kernel_width : ℕ)
    (width_at_least_two : 2 ≤ kernel_width)
    (layer_count : ℕ)
    (depth_at_least_two : 2 ≤ layer_count)
    (one_layer : Signal → ℝ)
    (reads_only_its_window : ∀ signal other_signal : Signal,
      (∀ index, index < kernel_width → signal index = other_signal index) →
        one_layer signal = one_layer other_signal) :
    ∃ signal : Signal,
      one_layer signal
        ≠ (APPLY_CONVOLUTION kernel_width
            (GET_LAST_TAP_KERNEL kernel_width))^[layer_count] signal 0 := by
  set far := layer_count * (kernel_width - 1) with far_def
  have far_outside : kernel_width ≤ far := by
    have : 2 * (kernel_width - 1) ≤ far :=
      Nat.mul_le_mul_right _ depth_at_least_two
    omega
  set spike : Signal := fun index => if index = far then 1 else 0 with spike_def
  have same_answer : one_layer spike = one_layer (fun _ => 0) := by
    refine reads_only_its_window _ _ (fun index inside => ?_)
    have : index ≠ far := by omega
    simp [spike_def, this]
  have stack : ∀ signal : Signal,
      (APPLY_CONVOLUTION kernel_width
          (GET_LAST_TAP_KERNEL kernel_width))^[layer_count] signal 0
        = signal far := by
    intro signal
    rw [a_stack_of_last_tap_layers_carries_a_value_across_all_its_layers
      _ (by omega), zero_add]
  by_contra none_differs
  push Not at none_differs
  have at_spike := none_differs spike
  have at_zero := none_differs (fun _ => 0)
  rw [stack] at at_spike at_zero
  rw [same_answer, at_zero] at at_spike
  simp [spike_def] at at_spike

end SquigglyLine.ConvolutionDepth
