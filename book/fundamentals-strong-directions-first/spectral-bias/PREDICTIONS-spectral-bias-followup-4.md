# Fourth follow-up prediction for `spectral_bias.ipynb`

Written on 23 Dec 2026, before the cells were written or run. It checks
`no_learning_rate_shrinks_the_weakest_and_the_strongest_direction_faster_than_the_gap_over_the_sum`
in [`Optimisers.lean`](Optimisers.lean). The earlier predictions files are not changed. A least-squares
model with two directions, strengths `m = 1` and `M`, gradient descent on the weights. The
**condition number** is `κ = M / m`; the **line** is `(κ − 1) / (κ + 1)`.

| | Claim | Tolerance | Control that must fail |
|---|---|---|---|
| R1 | For `M` = 2, 10 and 100 and 1 001 learning rates from 0 to `2.4 / M`, and also at `2 / (m + M)`, the larger of the two measured per-step factors is never under the line, and at `2 / (m + M)` it equals it | 1e-9 | momentum (heavy ball, `β = ((√κ − 1) / (√κ + 1))²`, rate `4 / (√M + √m)²`) goes under the line: for κ = 10, 100, 1 000 the factor `(size after 100 steps / size at start)^(1/100)` of the worse direction is below it |
| H11 | At the best constant rate the measured number of steps until both errors are at most 1% of their start is `ceil(ln 100 / ln(1 / line))`, for κ = 2, 10, 100, 1 000 | exact | |
| H12 | With the momentum above that number of steps is less than half of the plain one for κ = 100 and 1 000 | | |
