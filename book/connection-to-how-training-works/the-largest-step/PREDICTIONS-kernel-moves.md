# Predictions: does a direction stay stretched when the kernel moves?

Written on 24 Dec 2026, before the run. CPU. Notebook: `guides_to_the_largest_step.ipynb`.

Network: `sum over j of v_j relu(w_j x + b_j) / sqrt(width)`, weights standard normal, 8 inputs evenly spaced
on [-1, 1], labels `sin(3x)`, full-batch gradient descent, step `1 / largest strength at the start`, 500 steps.
Widths 16, 256 and 4096, three seeds. For each of the three strongest directions `d` of the starting kernel,
"turn" at a step = `|K d - (d·K d) d| / |K d|` with `K` the kernel at that step: 0 when `d` is still only
stretched.

- K1: at width 4096 the largest turn (over steps, directions and seeds) is below 0.1.
- K2: at width 16 it is above 0.1.
- K3: the median over seeds of the largest turn falls as the width grows.

A prediction fails if its number is not as written.
