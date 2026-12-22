# Follow-up predictions for `spectral_bias.ipynb`

Written on 23 Dec 2026, before the new cells were written or run. It adds to
[`PREDICTIONS-spectral-bias.md`](PREDICTIONS-spectral-bias.md), which is not changed. This file is
not edited after the run. A prediction that fails is reported as failed on the page. One seed
throughout; learning rate 1 unless said, so the rate of a direction is its strength.

Momentum is heavy ball on the weights: `move = momentum × move − learning_rate × gradient`,
starting with no move, unless a check says otherwise.

## Checks of proved statements

| | Claim | Tolerance | Control that must fail |
|---|---|---|---|
| M1 | Over the momentum edge (1.1 times it, momentum 0, 0.5, 0.9), from the state `(factor × a, a)` the error along the direction is `factor^step` times its start, with `factor < −1`, for 30 steps | relative gap 1e-9 | at 0.9 times the edge no run from rest is larger than its start after 200 steps |
| M2 | Under the edge, where the two growth factors are real, they lie in `(−1, 1)`, and the measured late factor per step is the root of larger size | 1e-6 | at 1.1 times the edge one root is below −1 |
| M3 | Along every direction the energy after a step is `momentum` times the energy before, first 200 steps, momentum 0.9 | relative gap 1e-6 | `now² + momentum × before²` is not multiplied by the momentum (gap over 1%) |
| Z1 | A direction of strength zero keeps all of its error for 1 000 steps, with and without momentum | 1e-12 | a direction of strength 0.01 does not |

## Hypotheses

| | Prediction |
|---|---|
| H1 | With momentum 0.9 the directions of strength 1, 0.1 and 0.01 die at one speed: a straight line fitted to `log(energy)` over steps 1 to 200 gives a factor per step of the error within 0.5% of `√0.9` for each. |
| H2 | With momentum 0.9 the strong directions still reach half of their start first: the first step with `|error| ≤ 1/2` strictly increases over strengths 1, 0.1, 0.01, 0.001. |
| H3 | With momentum 0.9 the last step with `|error| > 1%` of strengths 1, 0.1 and 0.01 are within a factor of 2 of each other; with no momentum they differ by a factor over 50. |
| H4 | The direction of strength 0.001 reaches half 7 to 11 times sooner with momentum 0.9 than without. |
| H5 | The window of early stopping closes as the strengths come together. Signal rate 0.5, amounts 1: the number of steps with error at new inputs under 0.05 strictly decreases over noise rates 0.001, 0.01, 0.03 and is zero at 0.1 and 0.3. |
| H6 | In a ReLU network of 1, 256, 256, 1 units at its starting weights (256 inputs on `[−1, 1]`, PyTorch defaults, seed 0) the strength of the kernel `J Jᵀ` along `sin(k π x)` (Rayleigh quotient) strictly decreases for `k` from 1 to 8, and `k = 1` is at least 10 times `k = 8`. |
| H7 | With a fixed kernel a warmup does not move the edge: with a final rate of 2.1, a constant step and a 20-step linear warmup both leave the error over its start after 400 steps. A final rate of 1.9 leaves it under its start in both (the control). |
| H8 | For strengths from 1 to 100, among 4 001 constant steps from 0 to 0.02 the largest factor in size is smallest at `2 / (m + M)`, within one grid spacing. |
| H9 | In the model of P5, raising the weak strength from 0.001 to 0.01 cuts the steps to 10% of its squared error by a factor of 9 to 11. |
| H10 | In the Fourier model (64 inputs, `a_k = 1 / k`, `k ≤ 31`, step 1/64, white noise labels, 20 draws) the slope limit `Σ k × size of the fitted wave k` grows at every step for 200 steps, and at step 4 it is under 25% of its final value. |
