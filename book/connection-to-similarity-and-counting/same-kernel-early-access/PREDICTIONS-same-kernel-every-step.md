# Predictions for `every_step_pictures.ipynb`

Written on 23 Dec 2026, before the notebook was written or run. numpy, float64, CPU, one seed (0). These check two proved
theorems ([`EveryStep.lean`](EveryStep.lean)) on numbers and draw them.

**E1. The limit.** One linear model, 8 training points, 20 weights, a learning rate of 1.5 divided by `‖features‖²` (below
the edge 2), 20 000 steps from a random start. The distance from the weights to the fit formula ends below 1e-8 of its
first value. Control: at a rate of 2.1 divided by `‖features‖²` the distance ends above its first value.

**E2. Every step.** 200 random pairs of models with nearly the same features, rate at most 1 divided by each `‖features‖²`,
2 000 steps. The difference of the two test answers is never above the bound of the theorem (allowance 1e-9). Control:
the bound without its second term is passed in at least one pair where the two test rows are equal.
