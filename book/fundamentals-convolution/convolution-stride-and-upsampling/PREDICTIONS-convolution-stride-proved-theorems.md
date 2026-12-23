# Predictions for the theorems of `ConvolutionShift.lean`

Written after the theorems were proved and before the notebook section that checks them was run. One
seed (11). No threshold is changed after the run.

- **P1, a convolution moves with its input** (`convolution_moves_with_its_input`). Kernel widths 1 to 9,
  20 random kernels each, signals of length 128, shifts 1 to 16. Predicted: the convolution of the
  shifted signal equals the shifted convolution, largest difference at most 1e-12. Control: comparing
  with a shift one place larger must differ by more than 0.1 somewhere.
- **P2, after a stride an even shift moves the output half as far**
  (`strided_convolution_moves_half_as_far_for_an_even_shift`). The same kernels, input shifts `2k` for
  `k` from 1 to 8, stride 2. Predicted: the strided output of the shifted input equals the strided
  output moved by `k`, largest difference at most 1e-12. Control: for input shifts `2k + 1` neither a
  move by `k` nor by `k + 1` may match: for each of the two, the median over all cases of the largest
  difference is above 0.1.
- **P3, repeat then stride gives the signal back**
  (`keeping_every_second_after_repeating_gives_the_signal_back`). 200 white-noise signals of length
  1024. Predicted: difference exactly 0. Control: stride then repeat must differ by more than 0.1 in
  every one of the 200.
- **P4, the small blur** (`small_blur_weakens_a_wave_by_the_squared_cosine_of_its_frequency`). 10,000
  draws of a frequency in [-2, 2], a phase in [0, 2 pi] and a real position in [-10, 10]. Predicted: the
  blurred value equals `cos(pi f)^2` times the middle value within 1e-12. Control: with `cos(pi f)`
  in place of its square, the largest difference must be above 0.1.
