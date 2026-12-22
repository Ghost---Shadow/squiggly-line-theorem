# Predictions for flat minima, follow-up, written before the run

Written on 22 Dec 2026, after the run of [`PREDICTIONS-flat-minima.md`](PREDICTIONS-flat-minima.md)
and before the new sections of [`flat_minima.ipynb`](flat_minima.ipynb). The first file is
not changed and its verdicts stand. This file is not edited after its run. The page is
[Flat minima: flatter is farther](README.md). The words are those of the first file.

## Checks of formulas

- **F1. Shifting each layer by a share of itself** (theorem
  `the_cost_of_shifting_each_layer_by_a_share_of_itself_does_not_change_under_scaling_the_layers`).
  10 000 draws: `outer`, `inner` uniform in [−3, 3], the two shares uniform in [−1, 1], `c`
  log-uniform in [0.01, 100], target `outer × inner`. The cost after `outer / c`, `c × inner`
  equals the cost before and equals
  `target² × (outer_share + inner_share + outer_share × inner_share)² / 2`, both to 1e-9
  relative (absolute 1e-12 where the value is under 1e-6). Control: shifts by fixed amounts
  (the shares used as amounts) change their cost under the scaling by more than 1e-3 in at
  least one draw.
- **F2. Sharpness times the squared size of the weights.** In the product model at a fit with
  target 1, written as `(1/c, c)`, it is `(c² + 1/c²)²` (1e-9 relative). In the least-squares
  model of C7, written with parameters `c × θ`, the sharpness times the squared length of the
  best parameters is the same for `c` of 0.1, 0.5, 2 and 10 (1e-9 relative). Control: the
  product-model value judged as unchanged between `c = 1` and `c = 10` must fail.

## Hypotheses

The network is that of P1, trained again in the same way.

- **H4. Sharpness times size is not a flatness under layer scaling in a network.** The
  sharpness times the squared length of all weights and biases is at least 10 times its
  value at `c = 1`, at `c = 0.1` and at `c = 10`.
- **H5. Scaling each hidden unit by its own number.** Every unit of both hidden layers gets
  its own `c`, log-uniform in [0.1, 10] (seed 7): its incoming weights and bias are
  multiplied by `c` and its outgoing weights divided by `c`. (a) The outputs on the 2 000 new
  inputs change by less than 1e-9 of their largest size; (b) the sharpness changes by a
  factor of at least 2; (c) the relative sharpness is the same to 1e-6 relative.
- **H6. Which activations pass a positive scale.** On the draws of C1, a leaky ReLU (slope
  0.01) keeps the unit's output to 1e-9 relative (absolute 1e-12 near zero); tanh changes it
  by more than 1e-3 in at least half of the draws.
- **H7. Noise and rounding of fixed size cost less in the rescaled, flatter model.** The
  model of C7 at its best parameters, `c` of 1, 2 and 10, 20 000 draws (seed 8). Gaussian
  noise of standard deviation 0.01 on each parameter costs on average
  `0.01² × trace(H) / (2 c²)`, and rounding to a grid of step 0.01 with a random offset costs
  on average `0.01² × trace(H) / (24 c²)`, each within 10%, where `H` is the Hessian at
  `c = 1`.
- **H8. A change of the labels does not cost less in a flat place.** Same model, a change of
  the labels of length 1 (seed 9). The cost of keeping the old best parameters (loss on the
  new labels at the old parameters, minus the lowest loss on the new labels) is the same for
  `c` of 0.1, 1 and 10 to 1e-9 relative, while the best parameters move `c` times as far (1e-9
  relative). And for a change of length 1 along the output pattern of each of the 8
  eigenvectors, the cost is 0.5 for every one of them (1e-9), whatever its strength.
- **H9. The floor of a chain of L weights.** For `output = w_1 × … × w_L`, with `L` from 2 to
  6 and 10 000 draws each (weights log-uniform in size in [0.1, 10], random signs, seed 10),
  the strength `Σ_j Π_{i≠j} w_i²` is at least `L × |output|^(2 (L − 1) / L)` (allow 1e-9
  relative), and the weights all of size `|output|^(1/L)` reach it to 1e-9. Control: a floor
  1% higher is broken by the balanced weights.

A hypothesis with a part that fails is reported as failed, with its numbers.
