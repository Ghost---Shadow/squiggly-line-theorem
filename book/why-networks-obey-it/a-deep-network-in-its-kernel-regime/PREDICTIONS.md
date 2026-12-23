# Predictions for a deep network in its kernel regime

Written on 23 Dec 2026, before [`tangent_kernel.ipynb`](tangent_kernel.ipynb) was written or run. Not edited after the
run. One seed (0), float64, CPU.

**Setting.** The input is a point of the circle, `(cos t, sin t)`, at 64 evenly spaced `t`. The network has `depth`
ReLU layers of width `w` with biases, weights drawn from the standard bell curve and each layer scaled by
`sqrt(2 / width of its input)` (the tangent kernel parametrisation), and a linear read-out. With skips, a hidden layer
after the first takes `h` to `(h + relu layer of h) / sqrt(2)`. The tangent kernel is the matrix of dot products of the
derivatives of the output by all weights. The strength of frequency `k` is `v* K v` for the unit waves at that
frequency (cosine and sine averaged).

**K1, depth.** At width 2048, the strength of frequency 8 over that of frequency 1 is larger at depth 4 than at depth 1
by a factor of at least 1.5, and depth 2 lies between them.

**K2, skips.** At width 2048 and depth 4 the same ratio is smaller with skips than without.

**K3, the linear model.** Depth 2, target `sin(3t)`, 500 full-batch gradient steps on the mean squared error at the
learning rate `1 / (largest eigenvalue of 2K / 64)`, widths 64, 256 and 1024. The largest gap over the 64 inputs between
the trained network and the linear model around its start (same steps) falls as the width grows, and at width 1024 is
under half of that at width 64.
