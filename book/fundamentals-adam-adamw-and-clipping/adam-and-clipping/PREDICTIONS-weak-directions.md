# Predictions: does Adam remove the wait of a weak direction that is not along the axes

Written on 23 December 2026, before the first run of `adam_weak_directions.ipynb`.

The Lean file `AdamWeakDirections.lean` proves the two cases for Adam **with no memory**. The run
asks the same of `torch.optim.Adam` with its default memory (0.9, 0.999).

**Set-up.** Loss `strong × u² + weak × v²` with `strong = 1`, `weak = 0.001`, start `u = v = 1`,
rate 0.001, on the processor, double precision, no randomness (so one run is the whole
measurement). **Aligned:** the weights are `u` and `v`. **Rotated:** the weights are `x = u + v`
and `y = u − v`, both divided by the square root of 2 (a turn, so that lengths are kept). The clock of the weak direction is the first step with `|v| <= 0.5`.

**Predictions.**

- H1: with Adam aligned, the weak direction halves within a factor 2 of the strong one's clock.
- H2: with Adam rotated, the weak direction takes at least 3 times as many steps as aligned.
- H3: plain gradient descent (rate 0.1) has the same weak clock aligned and rotated, within 1 step.

A failed prediction is reported as failed. No threshold is changed after the run.
