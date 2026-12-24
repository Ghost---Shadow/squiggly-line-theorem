# Predictions: the zigzag as the side view of a spring

Written before the run of the section "The side view of a spring" of [`folds.ipynb`](folds.ipynb), on 24 Dec
2026. `triangle(t)` is the zigzag of period 4 through 1, 0, −1, 0, 1 at `t = 0, 1, 2, 3, 4`, and the spring is
the curve of points `(t, triangle(t), triangle(t − 1))`. All checks are exact arithmetic on a grid, so the
tolerance is `1e-12`.

1. Every point has `|triangle(t)| + |triangle(t − 1)| = 1`: seen along the axis the spring is a diamond.
   Control: with a shift of one half in place of 1 the sum is not 1.
2. Reading the spring at `s × t`, for `s` = 1, 2, 4 and 8, leaves the points on the same diamond and
   multiplies the number of sign changes of the height in one window of length 4 by `s`.
3. A stack of `L` tent layers, `L` = 1 to 8, has `2^L` straight pieces on the unit interval, and one layer of
   `n` ReLU units with its corners inside the interval, `n` = 2, 4, 8, 16, has `n + 1` pieces.
