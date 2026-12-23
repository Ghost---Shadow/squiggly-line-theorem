# Predictions for the landing, momentum and the way back, written before the run

Written on 23 Dec 2026, before [`edge_of_stability_returns.ipynb`](edge_of_stability_returns.ipynb) was run.
This file is not edited after the run. Everything runs on the processor.

## Where the product model lands (the failed prediction P1)

Set-up of P1: `outer × inner = 0.99 × label`, `outer > inner > 0`, with the start strength `r` times the edge
`2 / lr`, 100 000 steps (more if the miss is above 1e-8).

- **L1 (the reflection rule near the edge).** For `r` in 1.005, 1.01, 1.02, 1.05 and the settings
  (`lr`, `label`) in (0.2, 1), (0.05, 1), (0.1, 3): the end strength over the edge is within
  `0.3 × (r − 1)` of `2 − r`.
- **L2 (the rule gets worse far from the edge).** At `r = 1.5`, (0.2, 1), the rule is off by more than 0.2.
  (Known from P1; this is a control, not a new prediction.)
- **L3 (the proved ceiling).** For 200 random starts (`r` uniform in [1.001, 1.6], `lr` uniform in
  [0.02, 0.3], `label` uniform in [0.5, 2] with the flattest fit under the edge) every run that ends at a fit
  ends at a strength of at most the edge.

## Momentum (the failed prediction P5)

The network, data, reference run and learning rate of P5 (`lr = 0.0625`, momentum 0.9, level
`3.8 / lr = 60.8`), seeds 0, 1 and 2 of the network, 16 000 steps (20 times as long as P5), the sharpness
every 40 steps.

- **M1.** In every seed the median sharpness over the last quarter is below `0.8 × 60.8 = 48.6`: a longer run
  does not bring it to the momentum edge.
- **M2.** In every seed the sharpness is steady over the last quarter (largest minus smallest at most 10% of
  the median).
- **M3.** In every seed that median is between `0.75 × 32` and `1.25 × 32`, near the edge without momentum,
  `2 / lr`.

## The way back for the network (no momentum)

Run A of P4 (`lr = 0.0329`, seed 0), second half of the run, at every step the top eigenvalue `S` of the
Hessian, its eigenvector `u` and the slope along it `x = gradient · u` (every step, at most 20 000 steps).

- **N1 (a large swing lowers the sharpness).** Among the steps with `x²` in the top tenth, the mean change of
  `S` over one step is negative; among the steps with `x²` in the bottom half it is positive.
- **N2 (past the edge the swing grows).** Among steps with `S > 1.02 × 2 / lr`, `|x|` after two steps is
  larger than now in at least 80%. Among steps with `S < 0.98 × 2 / lr` it is smaller in at least 80%.
