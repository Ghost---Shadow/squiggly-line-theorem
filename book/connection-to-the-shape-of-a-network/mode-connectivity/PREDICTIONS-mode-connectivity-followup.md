# Predictions for `hill_with_activation.ipynb` and the re-run of the control of C4

Written on 23 Dec 2026, before `hill_with_activation.ipynb` was written or run. This file is not edited after the run.
The theorems are in [`ShuffledUnits.lean`](ShuffledUnits.lean). D1 to D3 check proved formulas on numbers (numpy,
float64, CPU, one seed, 0); each has a control that must fail.

**D1. The hill of a network with an activation.** 10 000 draws: 1 to 32 hidden units, the activations tanh, ReLU and
sine, standard normal weights, one input from −3 to 3, one fraction from 0 to 1. The output on the line equals the blend
of the two outputs, less the product term, plus the bending term, to 1e-9 of the sum of the sizes of the terms. Control:
with the bending term left out the gap is above 1e-3 in at least 90% of the draws.

**D2. The bound.** The same draws (slope limit 1 for all three activations). No draw has a hill larger than the bound
(allowance 1e-12). Control: 1 000 draws with the same outer layer in both networks, where the bound without its
`2 × blended outer` part is zero: the hill is above that in at least 90% of them.

**D3. The curved path.** 1 000 draws each at 2, 3, 10 and 100 hidden units, a target from −4 to 4, two fits. On the path
of the proof (41 points per leg) the output stays on the target to 1e-9 of `1 + |target| + squared lengths`, and the
path begins at the first fit and ends at the second to 1e-9. Control: the straight line between the same two fits leaves
the target by more than 1e-3 in at least 90% of the draws.

**C4, its control again.** The first run (`PREDICTIONS-mode-connectivity.md`) drew any order of the units, 16 of 1 000
orders moved no unit, and the control failed in 98.4% where 99% was written. The control is now drawn only from orders
that move a unit. The threshold stays 99%. This is not a new test: the first run already showed that all 984 orders
that moved a unit changed the output. It is a correction of the draw.
