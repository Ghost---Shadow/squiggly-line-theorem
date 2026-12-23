# Follow-up predictions: depth, width, steps and blocks (page section 5)

Written 23 Dec 2026, after the first run and before any of the cells below was run. Not edited after
their run. One seed (seed 0).

- **D1, depth.** `layer_count` tent layers built from ReLU (2 units each), `layer_count` 1 to 14. The
  reach is the largest distance from any input to the nearest input where the output is a given label,
  over 101 labels in [0, 1]. Prediction: at most `1 / 2 ^ layer_count` (plus 1e-12) and at least 0.99
  of it. Control: `1 / 2 ^ (layer_count + 1)` is broken at every depth.
- **D2, width.** The one-hidden-layer ramp network of `ramps_follow_the_function_piece_by_piece` with
  the same number of units (`2 × layer_count`, so `piece_count = layer_count`), largest error on
  [0, 1]. Two targets: the distance to the knots (slope 1) and `sin(5x)` (slope 5). Prediction: both
  are at most `2 × slope / piece_count`; for the distance to the knots the error is `1 / (2 ×
  piece_count)`, exponent within 0.01 of 1 (by construction of the target); for `sin(5x)` the fitted
  exponent over 4 to 14 pieces is between 1.7 and 2.3. Control: the limit `slope / (4 × piece_count)`
  is broken by the distance to the knots. The reach of D1 and the error of D2 are different
  quantities: the plot shows the two shapes, not which network is better.
- **D3, steps.** Gradient descent with `torch.autograd` on the denoising loss, spread 1, noise 0.5,
  start gain 0, step sizes 0.1 and 0.6, 30 steps. Prediction: the loss above its lowest value is
  `factor ^ (2 × steps)` times the first, to a relative 1e-6, with `factor = 1 - step × 2.5`.
  Control: step size 0.9 (factor -1.25) makes the loss grow.
- **D4, blocks.** 200 inputs uniform in [-1, 1] squared, target `sin(3 × first) + second`. Twelve
  blocks; each draws 8 random fold features of (input, prediction), solves ridge regression for the
  residual with decay 1e-3, and adds half of the fitted part. Prediction: in every block the squared
  error falls by at least `0.75 × ‖fitted‖²` (less a relative 1e-9), and by at most 1.5 times that.
  Control: with shrinkage 2.5 the squared error rises in at least one block.
