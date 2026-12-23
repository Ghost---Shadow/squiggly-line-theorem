# Follow-up predictions for "Convolution, stride and upsampling"

Written after the first run of [`convolution_stride.ipynb`](convolution_stride.ipynb) and before the
second. The first file, [`PREDICTIONS-convolution-stride.md`](PREDICTIONS-convolution-stride.md), had no
check for `a_strided_signal_is_squeezed_between_two_bounds`, which the page now states. All checks of the
first run stay as they were; this adds one.

- **T8, a strided signal is squeezed between two bounds.** The tent wave, slope limit 2 and reach 1/2,
  with the same shifts, data points and strides as T1. Predicted: at every one of the 280,000 pairs of
  point and signal (200 points, 200 shifts, 7 values of `k`), the vertical error over
  `sqrt(1 + (2^k * 2)^2)` is at most the nearest distance (slack 1e-12) and the nearest distance is at
  most `0.5 / 2^k` (slack 1e-12). Control: with the slope left at 2 for every `k`, that is the vertical
  error over `sqrt(5)`, the lower bound must be broken.
