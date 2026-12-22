# Predictions for `heat_exact.ipynb`, written before the runs

Written on 22 Dec 2026 by the manager session, before the notebook existed. The notebook
checks the theorems of `HeatExact.lean` and four hypotheses that no theorem covers. Each
prediction says what result counts against it. One seed everywhere unless a line says
otherwise.

Words: **heat for time `t`** is the average of the curve against a bell curve of variance
`2 × t`. `fade = exp(-frequency² × t)`. `turn = frequency × tolerance`. `bound` is the largest
size of the curve, `slope_limit` its Lipschitz constant, `ceiling = 2 × bound × slope_limit / π`.

## Checks of proved statements (a failure is a bug in the notebook or in my reading of the Lean)

- **C1.** One wave, `|turn| ≤ π`. The largest distance between the heated wave at an input
  within `tolerance` and the label, over a fine grid of data inputs, equals
  `|amplitude| × √(1 + fade² − 2 × fade × cos(turn))` to 1e-6. The heat is done by numerical
  integration, not by the fade formula.
- **C2.** The same quantity, over a grid of times, is smallest at
  `−log(cos(turn)) / frequency²` (to the grid spacing), where it is `|amplitude| × |sin(turn)|`.
  At time 0 it is `2 × |amplitude| × |sin(turn / 2)|`.
- **C3.** With `|turn| ≥ π` the largest distance is `|amplitude| × (1 + fade)`.
- **C4.** The two-part bound of the two waves of the page (amplitudes 1 and 1, frequencies 0.5
  and 5, tolerance 1) is smallest at `log(800) / 24.75 = 0.27009`, and the general formula
  gives the smallest point for 5 seeded draws of a low and a high wave.
- **C5.** For curves bounded by `bound` with slope at most `slope_limit`, heat moves no point by
  more than the average of `min(slope_limit × |shift|, 2 × bound)`, and that average is at most
  `min(slope_limit × √(4 × t / π), 2 × bound)`.
- **C6.** The heated partial sums of the series with amplitudes `2^-k` and frequencies `3^k`
  (`k` from 1) equal the faded series, and their slope is at most `1 / √(π × t)`.

## Hypotheses

- **P1 (the control of C1).** With `|turn| > π` the short-tolerance formula of C1 is too small:
  for frequency 5 and tolerance 1 at time 0.01 the measured largest distance is
  `1 + fade = 1.7788` and the formula gives 1.38 or less. Fails if the formula is within 1% of
  the measurement.
- **P2 (the steepest curve of the class, argued and not proved).** Among curves bounded by
  `bound` with slope at most `slope_limit`, the largest slope of the heated curve is
  `slope_limit × erf(bound / (slope_limit × √(4 × t)))`, reached by the ramp cut off at the
  bound. A linear programme over curves on a grid, for `(bound, slope_limit)` in
  `(1, 3), (1, 0.5), (2, 1)` and six times from 0.01 to 3, finds a largest slope within 1% of
  that number, and its best curve is within `0.02 × bound` of the cut-off ramp where the bell
  curve has weight. Fails if the programme finds a slope more than 1% above the formula
  (then the argued sharp value is wrong) or more than 1% below (then the grid is too coarse:
  refine once and say so).
- **P3 (the open problem of the page: does one curve come closer to the ceiling than 0.66?).**
  A curve with a ramp from `−bound` to `bound` and, far from it, a dip from `bound` to `−bound`
  and back has both extremes at once. Its largest heated slope times its largest movement,
  over the ceiling, is at its best time within 1% of the largest value over time of
  `erf(bound / (slope_limit × √(4 × t))) × average of min(slope_limit × |shift|, 2 × bound) / ceiling`.
  I expect that largest value to be 0.85 (between 0.84 and 0.86), at a time near
  `0.72 × (bound / slope_limit)²`. Fails if the measured ratio of the ramp-and-dip curve is
  under 0.80, or if it is above the formula value by more than 1%.
- **P4 (how little heat helps long waves).** For a sum of six waves with frequencies between 0.3
  and 1.2 (seeded amplitudes and phases) and tolerance 0.4, the smallest over time of the
  measured largest distance is between 0.96 and 1.00 of its value at time 0. The largest turn
  is 0.48 and `cos(0.24) = 0.971`. Fails outside that range.
- **P5 (training with noise on the input is not heat of the trained curve).** A model that is
  linear in the weights of the waves of frequencies 1 to 15 (31 features with the constant) is
  fitted by least squares to 30 points of `sin(2 × input) + 0.5 × sin(5 × input)` plus label
  noise of spread 0.1. Three models: (a) the plain fit, (b) the plain fit after heat for time
  `spread² / 2` with `spread = 0.2`, (c) the fit to the same points with 200 noisy copies of
  each input (spread 0.2). On 2,000 test inputs with input noise of spread 0.2, I expect the
  average squared error to be smallest for (c), then (b), then (a), and the weights of (c) to
  differ from those of (b) by more than 10% of the size of (b). Fails on any other order or a
  smaller difference.
