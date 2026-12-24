# Predictions: does the rank predict the peak (R2, R3, R4)

Written on 23 December 2026, before `relu_rank_and_the_peak.ipynb` existed and before any run of it.
The claims are items R2, R3 and R4 of
[the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md). The bounds below are not moved after
the run. A prediction that fails is reported as failed, with its number. Numpy on the CPU, one seed.

## Setting

20 training points. In one dimension the inputs are uniform on [-1, 1] and the clean target is
`0.8 sin(1.5 pi x)`; the labels add noise of size 0.2. The fit is the nearest fit from zero
(`numpy.linalg.lstsq`, default cut-off), the rank is `numpy.linalg.matrix_rank` with its default cut-off,
the test error is the mean squared error against the clean target on 500 fresh inputs, and every number
is a median over 300 data sets. The features of one data set are nested: `P` units are the first `P` of
one long draw.

## R2: the families and the numbers

Families: (1) standard ReLU start, `max(0, a x + b)` with `a`, `b` standard normal; (2) spread start,
`max(0, a (x - t))` with `a` standard normal and `t` uniform on [-1, 1]; (3) spread start with the two
columns `1` and `x` always included (`P` counts the ReLU units only); (4) to (8) input dimension `d` in
1, 2, 5, 10, 20, with inputs standard normal in `d` dimensions, units `max(0, w . x + b)` with `w` and
`b` standard normal, and clean target `0.8 sin(1.5 pi u . x)` for a random unit vector `u` (the proposal
does not fix a target in `d` dimensions; this choice is made here).

Grid of `P`: from 3 to 1025, each value about 1.05 times the one before, with 19, 20, 21, 22, 23 added.
`P*` = the first `P` of the grid at which the median rank is 20. `P_peak` = the `P` of the grid with the
largest median test error.

- **R2a.** `1/1.5 <= P_peak / P* <= 1.5` in every family.
- **Stop rule.** In a family where `P_peak / P*` is outside `[1/2, 2]`, Reading A (the peak is where the
  rank reaches 20) is false for that family.
- **R2b.** `P*` does not rise as `d` goes 1, 2, 5, 10, 20, and `P* <= 22` for `d` = 10 and 20.
- **R2c.** For `d` = 10 and 20 the sharp peak at 20 comes back: `19 <= P_peak <= 23`, and the median test
  error at `P_peak` is at least 2 times the larger of the errors at the grid points nearest 10 and 65.

## R3: the spectrum at P = 513

Four families: flat waves (`1`, `cos k pi x`, `sin k pi x`, 513 columns), waves with wave `k` scaled by
`1/k`, standard ReLU, spread ReLU. The strengths are the eigenvalues of `K = A @ A.T` (the squared singular
values of `A`). The fall-off of a data set is the 10th largest strength divided by the smallest.

- **R3a.** The `1/k` waves have the smallest median test error.
- **R3b.** The two ReLU starts have the two largest.
- **R3c.** The flat waves have the largest median smallest strength and not the smallest test error, so the
  smallest strength alone does not rank the families.
- **Stop rule.** Order the four families by median fall-off (smallest first) and by median test error
  (smallest first). Reading B (the fall-off of the whole spectrum orders the test error) is kept only if at
  least three of the four families have the same place in both orders.

## R4: two repairs of the spread start at P = 513

(a) Each column divided by its length at the training points (a column that is zero there stays zero), then
the nearest fit. (b) A ridge: weights `A.T @ (K + lambda I)^-1 @ y` with `lambda` = `10^-3` times the largest
strength of that data set.

- **R4a.** The ridge has median test error below 0.32 (predicting zero).
- **R4b.** Column scaling alone does not: median test error at least 0.32.
- **Stop rule.** If the ridge is not below 0.32, the cap `|r| / (2 sqrt(lambda))` on the travel does not repair
  this layer.
