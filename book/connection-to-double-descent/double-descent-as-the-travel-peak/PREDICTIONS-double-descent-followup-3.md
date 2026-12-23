# Predictions: where the random ReLU peak sits against the rank

Written before the run, 23 December 2026. Code:
[double_descent_peak_and_rank.ipynb](double_descent_peak_and_rank.ipynb). Numpy on the CPU, one seed.

**Setting.** 20 training points uniform on [-1, 1], target `0.8 sin(1.5 pi x)` plus noise of size 0.2,
features `max(0, a x + b)` with `a` and `b` standard normal, the nearest fit (`np.linalg.lstsq`,
default cut-off), 300 draws of points, noise and features. The features of one draw are nested. The number
of features `p` runs over a grid from 3 to 4097, each value about 1.1 times the one before. The rank is
`np.linalg.matrix_rank` with its default cut-off. `p_full` is the first `p` of the grid at which the rank
is 20, and `p_peak` is the `p` of the grid with the largest test error of that draw.

**R1.** Sorted by rank instead of by the number of features (all draws and all sizes pooled), the median
test error is largest at rank 19 or 20.

**R2.** Among the draws that reach rank 20, `p_peak` is within a factor of 2 of `p_full`
(`0.5 <= p_peak / p_full <= 2`) in at least half.

**Control.** The same two quantities for Legendre polynomials, where the rank is `min(p, 20)`: `p_full`
is 20 or the first grid value from 20 on, and `p_peak / p_full` is within a factor of 2 in at least half.
A failure of the control means the code is wrong.

A prediction that fails is reported as failed, with its number. No threshold changes after the run.
