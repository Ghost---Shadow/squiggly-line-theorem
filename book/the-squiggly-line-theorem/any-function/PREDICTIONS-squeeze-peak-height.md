# Predictions: why the peak of double descent is lower after a larger squeeze

Written on 23 December 2026, before the run; not edited afterwards. Notebook:
[`squeeze_peak_height.ipynb`](squeeze_peak_height.ipynb). Numpy on the CPU.

**The reason to be tested** (argued on the page): the stretched inputs `squeeze × index mod 240` lie on a
grid of `M = 240 / gcd(squeeze, 240)` points, so they sit more evenly than 24 free points do. By Theorem 5
of the page the squeezed model is the model on the stretched inputs, so the test draws `D` distinct
stretched inputs directly from a grid of `M` points and uses no squeeze.

**Setting.** `D` distinct points of the `M`-point grid of `[0, 2π)`, labels `sin(z)` plus noise of standard
deviation 0.3, 200 noise draws, the Fourier series with all amplitudes 1 and `K = 1 .. 24`, least squares
with the shortest weights (cut-off 1e-10). Test error against `sin(z)` at 500 evenly spaced inputs off the
grid, the median over the noise draws. The **peak height** of a draw is the largest of these over `K`. 20
draws of the points; medians over them are compared.

- **W1 (evenness).** With `D = 16` fixed, the median peak height falls at each step `M` = 240, 60, 30, 20,
  and at `M = 20` it is at most a hundredth of that at `M = 240`.
- **W2 (the control: the number of points alone).** On the grid `M = 240`, the median peak heights for
  `D` = 14, 16, 19, 22 and 24 differ from each other by less than a factor of 10.
- **W3 (the failed prediction P2b).** In the setting of P2 (24 indices of 240, squeezes 1, 4, 8, 12, 16
  weights, so `K = 8`, the same seeds 0 to 19), the squeeze with the largest test error is the one whose
  24 x 16 feature matrix has the smallest smallest-nonzero singular value, in at least 14 of 20 draws.
  A singular value counts as nonzero above 1e-10 times the largest.
