# Predictions for finite precision (written before the run, 23 Dec 2026)

Notebook: `finite_precision.ipynb`. CPU, numpy, one seed.

For a straight line the sandwich of the slope is an equality: the nearest distance is the vertical error
over `√(1 + slope²)`. So the computed sandwich has no room to spare there.

- **F1.** In `float64` and in `float32`, over 100,000 random lines and data points, the computed
  inequality `vertical ≤ stretch × nearest` fails in at least 1 case in 100, and never by more than 8
  units in the last place of `vertical` (relative, `8 × eps`) when the nearest distance is computed by
  the formula of the foot of the perpendicular and the vertical error is at least a tenth of the size of
  the line's output.
- **F2.** `√(1 + L²)` computed in `float64` is infinite from some `L` between `1e154` and `1e155`, and in
  `float32` from some `L` between `1e19` and `1e20`. Over 1,000,000 pairs of neighbouring numbers it
  never decreases.
- **Q1.** On whole numbers, over 20,000 random quantised models with a slope limit and data points, the
  theorem `vertical² ≤ (1 + slope²) × nearest²` fails in no case.
- **Q2.** When the model's output is a slope-limited curve rounded to the grid, the same inequality
  without the rounding term fails in at least one case, and with `(vertical − 2 × 1)²` on the left in none.

A prediction that fails is reported as failed. No threshold is changed after the run.
