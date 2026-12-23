# Predictions: the loss of a matrix denoiser

Written before the first run of [`matrix_denoiser.ipynb`](matrix_denoiser.ipynb). The theorems
are in [`MatrixDenoiser.lean`](MatrixDenoiser.lean).

## Setup

6 directions with the spreads 4, 2, 1, 0.4, 0.15, 0.05 (mean squares of the clean
coordinates), noise of standard deviation 0.5, 4 000 samples from bell curves, seed 0. 200
random matrices with independent standard normal entries times 0.5. `formula` is
`GET_MATRIX_DENOISING_LOSS`; `measured` is the average squared error on the samples;
`z = |measured - formula| / standard error of measured`.

## Checks

- **M1 (exact moments).** On samples made to satisfy the three conditions of the theorem
  exactly (orthonormal columns, then scaled), `measured` equals `formula` within 1e-10
  (relative) for all 200 matrices.
- **M2 (random samples).** On the random samples every `z` is at most 5 and the median of
  `|measured - formula| / formula` is at most 0.03.
- **M3 (entries off the diagonal).** For one of the matrices, with its entries off the
  diagonal times `t` for 21 values of `t` from 0 to 1: `formula` never falls as `t` rises,
  equals the sum of the direction losses of its diagonal at `t = 0` (within 1e-12, relative),
  and every `measured` is within 5 standard errors of `formula`. For all 200 matrices the
  formula of the diagonal part is at most that of the matrix.
- **M4 (best matrix).** The least squares matrix fitted on the random samples has no entry off
  the diagonal above 0.05 in size, and each diagonal entry is within 0.05 of
  `spread / (spread + noise²)`.
- **M5 (control: correlated coordinates).** Rotate the clean points by a random orthogonal
  matrix (the noise stays as it is) and use the mean square of each new coordinate as its
  spread. Then the formula is wrong: the median `z` over the 200 matrices is above 5. The
  least squares matrix has an entry off the diagonal above 0.1 in size, and its diagonal part
  has a measured loss at least 5% above its own.
