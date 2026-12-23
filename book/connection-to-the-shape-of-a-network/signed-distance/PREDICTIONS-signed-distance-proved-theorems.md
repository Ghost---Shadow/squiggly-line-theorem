# Predictions for the theorems of `SafeSteps.lean`

Written before the run of the section of [`signed_distance.ipynb`](signed_distance.ipynb) that checks
them. This file is not edited after that run. One seed. A step "crosses" when, in one of 64 directions,
its end is on the other side of the surface. Steps are 0.999 times the bound.

## P1. `surface_is_at_least_score_over_slope_away`, `a_step_shorter_than_score_over_slope_misses_the_surface`

Two scores that are not distances, 3 000 random points of the box `[-3, 3] x [-2, 2]` each:

- **ellipse:** `tanh(3 (sqrt(x^2/4 + y^2) - 1))`, zero on the ellipse, slope limit `L = 3`;
- **height:** `y - sin(4x)`, zero on the line, slope limit `L = sqrt(17)`.

Predictions: the distance to the surface (to a polyline of 400 001 samples of it) is at least
`|score|/L - 1e-6` at every point, and no step of length `|score|/L` crosses, for both scores.

**Control that must fail** (the claimed slope limit is too small, `L/2`): at least 10 per cent of
points can cross, for both scores.

## P2. `a_step_shorter_than_the_learned_distance_less_its_error_misses_the_surface`

The network fitted to the signed distance of `sin(4x)` in the first run; the learned distance is `|g|`.
The error bound `e` is the largest `| |g| - field |` over 400 000 random points of the box. It is a
bound measured on samples, not a proved one. Test: 3 000 fresh points.

Predictions: no fresh point has an error above `e`; no step of length `|g| - e` crosses; and on the
rays of the earlier check (ending at the box edge) steps `|g| - e` pass through on none.

**Control that must fail** (the margin is left out, or too small): full steps `|g|` can cross from at
least 10 per cent of points; a margin equal to the median error can cross from at least 1 per cent.
