# Predictions, written before the run: the right side of the peak in the Gaussian model

For the notebook `../../book/connection-to-double-descent/double-descent-sides/double_descent_sides_right.ipynb` (written 18 Dec 2026, before any of it was run).
It checks the section `GaussianFeatures` of
[`DoubleDescentSides.lean`](../../book/connection-to-double-descent/double-descent/DoubleDescentSides.lean) from
`GET_GAUSSIAN_FEATURES_RISK_PAST_THE_PEAK` on, and the page
[the two sides of the peak](../../book/connection-to-double-descent/double-descent-sides/README.md).

## What is taken on trust, and what is proved

- **Recalled** (Belkin, Hsu and Xu 2020, Theorem 1; a definition in Lean, not proved there). With
  `n` points, `p > n + 1` of the features in the model, features that are independent standard
  normal numbers, and the fit with the smallest weights that passes through every label:

      expected test error = explained × (1 − n/p) + (unexplained + noise variance) × (p − 1)/(p − n − 1)

  `explained` is the sum of the squared true weights on the features in the model and `unexplained`
  the sum on the features left out. The test label is noisy too, so predicting zero costs
  `explained + unexplained + noise variance`.
- **Proved** from that formula (Lean): one more feature with no signal helps exactly when
  `explained / (p (p + 1)) < (unexplained + noise variance) / ((p − n − 1)(p − n))`; the error is
  above `2 √(explained × (unexplained + noise variance))`; a target whose signal sits on at most
  half as many features as there are points is learned better on the left than by any model on the
  right, when the signal is above the noise; with equally weak features every feature added past
  the peak helps, and all of them beat predicting zero exactly when
  `noise variance / (D − n − 1) < signal / D`.

## The setting

- `n = 40` points, `D = 120` features in all, total signal energy 1. One seed
  (`numpy.random.default_rng([18, 12, 61])`), 4000 draws of the inputs and the noise for every
  setting.
- The model uses the first `p` features. The fit is `numpy.linalg.lstsq(..., rcond=None)`.
- The test error of one draw is computed exactly, with no test sample:
  `sum((fitted − true weights on the model's features)²) + unexplained + noise variance`.
- Grid of `p` on the right: 42, 44, 46, 48, 52, 56, 64, 80, 100, 120. At 42 and 44 the error of one
  draw has no finite variance (recalled), so those two are printed and drawn but carry no threshold.
- Energy profiles: **equal** (every feature `1/120`), **falling** (feature `j` in proportion to
  `1/j²`), **first ten** (the first 10 features `1/10` each, the rest none).

## Items

- **F1 (check of the recalled formula).** Profiles equal and falling, noise variance 0 and 0.25,
  `p` from 46 to 120 on the grid: the mean of the 4000 draws is within
  `max(4 standard errors, 3% of the formula)` of the formula, at every one of the 32 points.
- **F2 (check of the recalled formula, left side, for the same draws).** `p` in 5, 10, 20, 30, 36,
  profiles equal and falling, the two noise levels: the mean is within the same margin of
  `(unexplained + noise variance) × (n − 1)/(n − p − 1)`.
- **P3 (prediction: empty features).** Profile first ten, `p` from 46 to 120. With noise variance
  1.5 the measured mean error falls at every step of the grid, and its lowest grid point is
  `p = 120`. With noise variance 0.01 the lowest grid point of the measured mean is the lowest grid
  point of the formula (computed in the notebook before the comparison), and it is below 120.
- **P4 (prediction: equally weak features).** Profile equal. (a) With noise variance 0.25 the
  measured mean error falls at every step of the grid from 46 to 120. (b) The model with all 120
  features has a mean error below `1 + noise variance` (predicting zero) for noise variance 0.25, and
  above it for noise variance 1.5. The theorem puts the border at `79/120`, about 0.66.
- **P5 (prediction: a target that fits in half the points).** Profile first ten, noise variance
  0.25. The left model with 10 features has a lower mean error than the model at every `p` of the
  right-hand grid from 46 to 120.
- **C6 (check of a proved statement, on the measured means).** In every setting above and at every
  `p` from 46 to 120, the measured mean error is above
  `2 √(explained × (unexplained + noise variance))` less 4 standard errors.

## Stop rule

One run, one seed, no tuning after seeing numbers. A failed item is reported as failed. If F1 fails,
the formula as recalled is wrong or the code is, and the notebook stops to say which settings fail
before anything else is read off it.
