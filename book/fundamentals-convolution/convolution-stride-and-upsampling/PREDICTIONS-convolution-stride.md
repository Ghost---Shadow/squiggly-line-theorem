# Predictions for "Convolution, stride and upsampling"

Written before the first run of [`convolution_stride.ipynb`](convolution_stride.ipynb). This file is
not edited after that run. One random seed (7). "Holds" means the number is inside the stated limit.
Each check has a control that must fail; a control that passes is reported as a broken check.

## Checks of theorems

- **T1, strides bring a tent wave closer and leave its loss alone**
  (`strides_bring_a_random_signal_closer_and_leave_its_loss_alone`, with
  `the_tent_wave_meets_the_conditions_of_the_theorem`). The signal is the tent wave with a random
  shift, reach 1/2, labels in [0, 1]. 200 equally spaced shifts `(j + 0.5) / 200`, 200 data points with `x` uniform on [0, 0.2] and
  `y = 5x`, strides `k = 0..6`, the signal evaluated at real positions, nearest distance exact for
  straight pieces. Predicted: the average nearest distance is at most `0.5 / 2^k` at every `k`; the
  average squared loss is within 0.01 of 1/6 at every `k`.
  Controls: the largest distance must break `0.5 / 2^(k+1)` at every `k`; with the shift fixed at 0
  the average loss must differ by more than 0.05 between some two values of `k`.
- **T2, the slope of one layer** (`convolution_slope_is_at_most_summed_kernel`). Kernel widths 1 to 9,
  200 random kernels each, signals of length 64. Predicted: output gap over `sum(|kernel|) * gap` is at
  most `1 + 1e-12` for random perturbations, and equals 1 within 1e-9 when the perturbation follows the
  signs of the kernel. Control: the same ratio with `|sum(kernel)|` in place of `sum(|kernel|)` must
  exceed 1.
- **T3, the window** (`convolution_reads_only_under_its_kernel`,
  `convolution_stack_reads_only_its_exact_window`). Widths 3 and 5, 1 to 6 layers of one random kernel.
  Change one input at a time. Predicted: the largest offset that changes the output is exactly
  `layers * (width - 1)`, and no offset beyond it changes it at all. Control: the window
  `layers * (width - 1) - 1` must be broken.
- **T4, stride is squeezing** (`stride_is_squeezing`). This is true by the definitions, so it is a
  picture and not evidence. Predicted: difference exactly 0. Control: a squeeze by 3 must differ.
- **T5, a stride doubles the slope limit** (`stride_doubles_the_slope`). 100 random signals made of
  straight pieces on real positions. Predicted: steepest slope of `f(2x)` over steepest slope of `f(x)`
  is 2 within 1e-6 (at most 2 is the theorem). Control: the bound 1.9 times must be broken.
- **T6 and T7, upsampling and stride after upsampling**
  (`upsampling_is_squeezing_by_one_half`, `stride_after_upsampling_gives_the_signal_back`). True by the
  definitions on real positions. On 1024 samples: repeat each sample twice, then keep every second one.
  Predicted: the signal comes back with difference exactly 0. Control: keeping the other order (stride
  first, then repeat) must not give it back (see H3).

## Hypotheses (no theorem; a threshold each)

- **H1, a stack is looser than the product bound.** Eight layers of width 3, different Gaussian kernels,
  200 stacks. The true worst case is the sum of sizes of the combined kernel. Predicted: the median of
  true worst case over `product of sum(|kernel|)` is at most 0.5.
- **H2, the far edge of the window hardly matters.** Twenty layers of width 3, different Gaussian
  kernels, linear, 200 stacks (window 41). Predicted: the middle half of the window (offsets within 10
  of the centre) holds at least 0.9 of the summed squared weights, median. Control: one layer of 41
  Gaussian weights must hold less than 0.7.
- **H3, stride then upsample loses the signal.** 1024 samples, stride 2 then repeat. Predicted: relative
  error (root of summed squares) at least 0.7 for white noise, and at most 0.1 for a sine of 0.02 cycles
  per sample.
- **H4, strides widen the window.** `L` layers of width 3, each followed by stride 2, `L = 1..6`.
  Predicted: the number of input samples that can change one output is `2 * (2^L - 1) + 1`. Control:
  the count without strides, `2L + 1`, must be wrong for every `L >= 2`.
- **H5, on samples the slope can rise by less than two.** Largest step between neighbours after a stride
  of 2, over the largest step before. Predicted: never above 2; median below 1.6 over 200 white-noise
  signals of length 256; at least 1.9 for a sine of 0.02 cycles per sample.
- **H6, fast waves fold.** 400 samples, sine of `f` cycles per sample, `f` in 0.05, 0.1, 0.2, 0.3, 0.4,
  0.45, stride 2. Predicted: the strongest frequency of the result is `|2f - round(2f)|`. With the blur
  `[1, 2, 1] / 4` before the stride the amplitude is `cos(pi f)^2` within 1e-9.
- **H7, a strided layer is not shift-proof.** White noise of length 512, 200 random kernels of width 3,
  stride 2. Predicted: shifting the input by 2 shifts the output by 1 (difference at most 1e-12);
  shifting it by 1 changes the output by a relative amount of at least 0.7 (median); with the blur before
  the stride the change is at most 0.75 times the change without it (median of the ratios).
- **H8, transposed convolution stripes a flat signal.** Zeros put between the samples of a signal that is
  all ones, then a kernel `(a, b, c)`, 200 random kernels. Predicted: the outputs alternate between `b`
  and `a + c` (within 1e-12). Control: repeating each sample and then convolving must give a flat output.
- **H9, weight sharing needs fewer examples.** Signals of length 64, a true circular kernel of width 3,
  noise of standard deviation 0.1, least squares, 200 test signals, 20 draws. At 8 training signals:
  convolution test mean squared error at most 0.012, dense layer at least 0.3. Control: with a true map
  whose weights depend on the position, the convolution must stay at 0.1 or more at 128 training signals.
