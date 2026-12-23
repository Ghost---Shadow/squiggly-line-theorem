# Predictions: why the stack with a slope budget did not learn under plain SGD

Written on 23 Dec 2026, before `slope_budget_training.ipynb` was run. Not edited afterwards. The task,
network, initialisation and plain SGD at 0.05 are those of the depth-64 runs of
`real_architectures.ipynb` (branch scale `1 / depth`, batch 128, 2000 steps). One seed, CPU,
`float32`. The measure is the test mean squared error after 2000 steps; "half the linear error" is
half the error of the same network with no branch, in this notebook.

**Reason proposed (argued from a theorem).** One gradient step moves the output of a branch scaled
by `s` by `s ^ 2` times what it would move unscaled, so a stack of `depth` branches of scale
`1 / depth` moves `1 / depth` as far at each step as one unscaled branch.

| name | prediction | held if |
|---|---|---|
| C15 | with the branch weights at rate `0.05 * depth` (the rest at 0.05), the first step moves the output of the stack by about the same amount at depths 16, 64 and 256 | the three movements are within a factor of 2 of each other. Control: with every weight at 0.05 they are not (depth 16 against depth 256 differs by more than 5) |
| H20 | the repair works at depth 64 | the error with branch rate `0.05 * 64` is below half the linear error |
| H21 | and at depths 16 and 256 | the same threshold at both depths |
| H22 | the failure is the rate, not the number of steps being a little short: four times the steps at rate 0.05 do not repair it | the error at depth 64, all rates 0.05, 8000 steps, is above half the linear error |
