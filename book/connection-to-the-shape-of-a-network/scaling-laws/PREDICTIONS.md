# Predictions for "Scaling laws", written before any run

Written 23 Dec 2026, before the first run of `scaling_laws.ipynb`. No pilot run was made. This file is
not edited after a run; a follow-up gets `PREDICTIONS-2.md`.

**C** lines check a proved statement. **H** lines are hypotheses that no theorem proves. An exponent
`exponent` means `error ≈ constant × size ^ (-exponent)`, fitted by least squares on the logarithms.
Distances in C1, C2, H1 and H2 are the largest difference over the coordinates (the supremum
distance), as in the Lean file.

## Checks of proved statements

- **C1, the law on a grid.** Dimensions 1 to 4. Targets: (a) a mean of triangle waves, one wave of
  slope 3 along each coordinate, so its slope limit is 3; (b) the distance to the nearest grid point
  (slope 1; it changes with the grid). Models fitted on the grid: (i) the label of the nearest grid
  point (not slope limited, so for it the limit is `target slope / (2 × grid_size)`, from the target
  alone and not from the theorem), (ii) the lowest function of slope `model slope` through the labels,
  `max over grid points of (label - model slope × distance)`, with `model slope` twice the target's.
  Prediction: the largest error over the test points is at most the limit (plus 1e-9) for every
  dimension, grid size, target and model. **Control:** the limit with `grid_size` replaced by
  `2 × grid_size` is broken for at least one case. For target (b) with model (ii) the error reaches
  the limit exactly at the cell corners, so there the control must break by construction of the case.
- **C2, the exponent.** Worst target (b) with model (ii), error taken on random test points only (no
  corners). Prediction: the fitted exponent is within 0.02 of `1 / dimension` for dimensions 1 to 4.
  This can hardly fail: the worst target is built so that the error is a fixed share of
  `1 / grid_size`. It checks the code and the count, not a new fact.
- **C3, the grid and the count.** Every random point is within half a step of a grid point, and the
  grid has `grid_size ^ dimension` distinct points. This cannot fail by construction.
- **C4, the split of a budget.** `loss = model_cost / model_size ^ model_power +
  data_cost / data_size ^ data_power` with `model_size × data_size` fixed, four choices of the
  numbers. Prediction: the best split of a search over 200001 points, equally spaced in the logarithm,
  is within one step of the split with `model_power × model term = data_power × data term`.
  **Control:** where the powers differ, the split with two equal terms has a loss at least 0.1 percent
  above the best.

## Hypotheses

- **H1, random inputs instead of a grid.** Training inputs uniform in the cube. The quantity is the
  largest distance from a test point to its nearest training input (times the two slopes it is the
  limit of the error). Counts 100, 300, 1000, 3000, 10000, 30000; mean over 5 seeds. Prediction: the
  fitted exponent lies between `0.75 / dimension` and `1.05 / dimension` for dimensions 1 to 4 (below
  `1 / dimension` because of a logarithm, recollected).
- **H2, a smooth target.** Target: the mean over coordinates of `sin(2π × coordinate)`. Model:
  piecewise linear interpolation on the grid of the theorem (linear in each coordinate), continued
  linearly beyond the outermost grid points. Dimensions 1, 2, 3. Prediction: the fitted exponent of
  the largest error against the count lies between `1.7 / dimension` and `2.3 / dimension`, about
  twice the law's.
- **H3, real data has a small dimension.** MNIST, Euclidean distance on pixels in [0, 1]. The mean
  distance from 2000 test digits to the nearest of `count` training digits, `count` = 1000, 2000,
  4000, 8000, 16000, 32000, 60000. The dimension is one over the fitted exponent. Prediction: between
  8 and 30, far below 784. The estimate is rough.
- **H4, the learning curve.** Test error (share of wrong digits, 10000 test digits) against count
  500, 1000, ..., 32000, 60000, for (a) one nearest neighbour and (b) ridge regression to the ten
  one-hot labels on 2000 random fold features `|x @ first.T + bias| / sqrt(2000)`, `first` with rows
  of norm one, `bias` uniform in [-1, 1], both drawn once, decay 1e-4, one linear solve. One seed.
  Prediction: both exponents lie between 0.2 and 0.5, so both are closer to `1 / (dimension of H3)`
  than to `1 / 784`, and both are **above** `1 / dimension`: the learning curve is faster than the
  law's worst case. (The first guess is coloured by the recollection that nearest neighbour on MNIST
  errs on roughly 3 percent at 60000 digits.) The classification error is not the quantity of the
  theorem.
- **H5, width.** Model (b) of H4 at count 60000 with 125, 250, 500, 1000, 2000, 4000 features (drawn
  with the same seed). Prediction: the test error falls at every doubling, and the fitted exponent
  against the width lies between 0.1 and 0.5. Nothing here is proved.
