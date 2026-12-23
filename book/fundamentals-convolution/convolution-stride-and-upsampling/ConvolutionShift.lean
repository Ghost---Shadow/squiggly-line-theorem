/-
A convolution moves with its input, a stride halves the move, and a small
blur weakens a fast wave. For the page "Convolution, stride and upsampling".

In plain English.

* **A convolution moves with its input** (shift equivariance). Shift the
  signal by `shift` places and convolve: the result is the convolved signal,
  shifted by `shift` places. Each output reads the same kernel on the inputs
  that start at its own position, so moving the inputs moves the outputs.
* **After a stride, only even shifts carry over.** Keep every second output.
  A shift of the input by `2 * shift` places becomes a shift of the output by
  `shift` places. A shift by one place has no such partner, which is why a
  strided network is not shift invariant.
* **Stride after upsampling by repetition gives the signal back.** Repeat
  every sample twice and keep every second one: the signal is as it was.
* **The blur `[1, 2, 1] / 4` weakens a wave of frequency `frequency` by
  `cos² (π * frequency)`.** A slow wave passes almost whole; the fastest wave
  a grid can hold (half a cycle for each sample) is removed. This is the
  blur placed before a stride to stop fast waves from being read as slow
  ones.

Definitions: `SHIFT_SIGNAL`, `KEEP_EVERY_SECOND`, `REPEAT_EVERY_SAMPLE`.

Theorems:
* `convolution_moves_with_its_input`
* `strided_convolution_moves_half_as_far_for_an_even_shift`
* `keeping_every_second_after_repeating_gives_the_signal_back`
* `small_blur_weakens_a_wave_by_the_squared_cosine_of_its_frequency`
-/
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import «fundamentals-convolution».convolution.Convolution

namespace SquigglyLine

open Real

/-- The signal moved by `shift` places.
Python: `[signal[position + shift] for position in positions]`. -/
def SHIFT_SIGNAL
    (shift : ℕ)
    (signal : Signal) : Signal :=
  fun position => signal (position + shift)

/-- Keep every second sample of a signal (a stride of two).
Python: `signal[::2]`. -/
def KEEP_EVERY_SECOND
    (signal : Signal) : Signal :=
  fun position => signal (2 * position)

/-- Repeat every sample twice (upsampling by repetition).
Python: `[signal[position // 2] for position in positions]`. -/
def REPEAT_EVERY_SAMPLE
    (signal : Signal) : Signal :=
  fun position => signal (position / 2)

/-- **A convolution moves with its input.** Convolving a shifted signal gives
the convolved signal, shifted by the same number of places. -/
theorem convolution_moves_with_its_input
    (kernel_width : ℕ)
    (kernel : Kernel)
    (signal : Signal)
    (shift : ℕ) :
    let convolved_shifted := APPLY_CONVOLUTION kernel_width kernel (SHIFT_SIGNAL shift signal)
    let shifted_convolved := SHIFT_SIGNAL shift (APPLY_CONVOLUTION kernel_width kernel signal)
    convolved_shifted = shifted_convolved := by
  intro convolved_shifted shifted_convolved
  funext position
  show ∑ j ∈ Finset.range kernel_width, kernel j * signal (position + j + shift)
    = ∑ j ∈ Finset.range kernel_width, kernel j * signal (position + shift + j)
  exact Finset.sum_congr rfl fun j _ => by rw [Nat.add_right_comm]

/-- **After a stride, an even shift moves the output half as far.** Shift the
input by `2 * shift` places, convolve, and keep every second output: the
result is the strided output of the unshifted input, moved by `shift`
places. -/
theorem strided_convolution_moves_half_as_far_for_an_even_shift
    (kernel_width : ℕ)
    (kernel : Kernel)
    (signal : Signal)
    (shift : ℕ) :
    let strided_of_shifted :=
      KEEP_EVERY_SECOND
        (APPLY_CONVOLUTION kernel_width kernel (SHIFT_SIGNAL (2 * shift) signal))
    let shifted_strided :=
      SHIFT_SIGNAL shift
        (KEEP_EVERY_SECOND (APPLY_CONVOLUTION kernel_width kernel signal))
    strided_of_shifted = shifted_strided := by
  intro strided_of_shifted shifted_strided
  funext position
  show ∑ j ∈ Finset.range kernel_width,
        kernel j * signal (2 * position + j + 2 * shift)
    = ∑ j ∈ Finset.range kernel_width,
        kernel j * signal (2 * (position + shift) + j)
  exact Finset.sum_congr rfl fun j _ => by
    rw [show 2 * position + j + 2 * shift = 2 * (position + shift) + j by ring]

/-- **Stride after upsampling by repetition gives the signal back.** -/
theorem keeping_every_second_after_repeating_gives_the_signal_back
    (signal : Signal) :
    let repeated_then_strided := KEEP_EVERY_SECOND (REPEAT_EVERY_SAMPLE signal)
    repeated_then_strided = signal := by
  intro repeated_then_strided
  funext position
  show signal (2 * position / 2) = signal position
  rw [Nat.mul_div_cancel_left position (by norm_num : 0 < 2)]

/-- **The small blur weakens a wave by `cos² (π * frequency)`.** Average
three neighbouring samples of the wave `cos (2π * frequency * position +
phase)` with the weights one quarter, one half, one quarter. The result is
the middle sample times `cos (π * frequency) ^ 2`. -/
theorem small_blur_weakens_a_wave_by_the_squared_cosine_of_its_frequency
    (frequency phase position : ℝ) :
    let wave := fun any_position : ℝ =>
      cos (2 * π * frequency * any_position + phase)
    let blurred :=
      (wave (position - 1) + 2 * wave position + wave (position + 1)) / 4
    let gain := cos (π * frequency) ^ 2
    blurred = gain * wave position := by
  intro wave blurred gain
  show (cos (2 * π * frequency * (position - 1) + phase)
        + 2 * cos (2 * π * frequency * position + phase)
        + cos (2 * π * frequency * (position + 1) + phase)) / 4
    = cos (π * frequency) ^ 2 * cos (2 * π * frequency * position + phase)
  have before : 2 * π * frequency * (position - 1) + phase
      = (2 * π * frequency * position + phase) - 2 * (π * frequency) := by ring
  have after : 2 * π * frequency * (position + 1) + phase
      = (2 * π * frequency * position + phase) + 2 * (π * frequency) := by ring
  rw [before, after]
  set middle_angle := 2 * π * frequency * position + phase with middle_angle_def
  rw [cos_sub middle_angle (2 * (π * frequency)),
    cos_add middle_angle (2 * (π * frequency)), cos_sq (π * frequency)]
  ring

end SquigglyLine
