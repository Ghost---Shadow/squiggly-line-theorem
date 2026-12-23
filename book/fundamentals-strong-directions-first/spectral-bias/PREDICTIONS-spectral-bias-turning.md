# Predictions for the turning condition and the strengths of a ReLU layer, written before the run

Written on 23 Dec 2026, before [`turning_and_smoothness.ipynb`](turning_and_smoothness.ipynb) was run.
This file is not edited after the run. The proofs are in [`TurningTwice.lean`](TurningTwice.lean) and
[`ReluStrengths.lean`](ReluStrengths.lean).

- **T1 (the condition holds where it says).** 20 000 random draws of three rates (log-uniform in
  [1e-6, 1], sorted), three amounts (log-uniform in [0.1, 10]), `leftover` and `started` (uniform in
  [0.01, 0.5]). Draws that satisfy the five conditions of
  `the_error_turns_twice_when_the_clocks_are_far_apart`: at least 100, and in every one the error, computed
  at the two checkpoints of the proof and at a late step, falls, rises and falls. No exception.
- **T2 (the condition is not necessary).** Among the draws that do not satisfy the conditions, some have an
  error that turns twice all the same.
- **R1 (the closed form).** The integral that defines the ReLU kernel, on a grid of 2e6 directions, agrees
  with `(sin gap + (π − gap) cos gap) / 2` to 1e-5 at 50 gaps.
- **R2 (the strengths).** On 4 096 equally spaced inputs on the circle, the eigenvalues of the kernel matrix
  times `2π / 4096` for the waves of frequency 0, 2, 4, 6, 8 agree with `4 / (m² − 1)²` to 1%, and those of
  frequencies 3, 5, 7 are under 1e-6.
- **R3 (finite width, the circle).** Random ReLU features without a bias, 4 096 units, 20 seeds, 512 inputs:
  in every seed the strength of the waves (the Rayleigh quotient of the cosine) falls from frequency 0 to 1,
  2, 4, 6, 8.
