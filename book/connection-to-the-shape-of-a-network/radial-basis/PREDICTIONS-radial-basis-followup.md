# Predictions, follow-up: where to put the centres

Written on 23 Dec 2026, after the first run of `radial_basis.ipynb` and before this one. The first
predictions file is not changed, and its H8 stays **failed** (k-means 0.93 times the error of random data
points, predicted at most 0.8; uniform centres 1.1 times k-means, predicted at least 2).

**Why a second design.** In H8 the target was smooth across a cluster and the chosen widths could be wide,
so 40 centres anywhere reached about the same error: the run did not ask much of the placing.

- **H9 (centres, a target that changes inside a cluster).** The same setting as H8 (five clusters, 400
  inputs, noise 0.1, 40 centres, ridge 1e-6, width chosen on held-out inputs, 30 data sets), with the target
  sin(2 pi x1 / 0.1) sin(2 pi x2 / 0.1). k-means centres give a median test error at most 0.8 times that of
  40 random data points, and 40 centres uniform over the square give at least 2 times the k-means error.
