# Predictions: kernel agreement against curve distance through the threshold (K3)

Written on 23 December 2026, before `same_kernel_through_the_threshold.ipynb` existed and before any run of it.
It is item K3 of [the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md). The models are matched by
rank, as the ReLU pages found they must be. The bounds are not moved after the run. Numpy on the CPU, one seed.

## Setting

20 training points uniform on [-1, 1], labels `0.8 sin(1.5 pi x)` plus noise of size 0.2, nearest fit from zero.
Both kernels are scaled so that their mean diagonal on the training points is 1; a fit does not change under
this scaling. 200 data sets; every number is a median over them.

- **Model F (waves):** `1`, `cos k pi x`, `sin k pi x`, all of height 1, with `P` = 5, 9, 13, 17, 19, 21, 25, 41,
  101, 201, 513 features.
- **Model R (random ReLU):** `max(0, a (x - t))`, `a` standard normal, `t` uniform on [-1, 1], units nested in
  one draw. Below the threshold (`P < 20`): the smallest number of units whose rank at the training points is at
  least `P`. From `P = 21` on: `m` = the smallest number of units with rank 20, and `round(m * P / 21)` units.
  At most 6000 units are drawn; a data set that never reaches rank 20 is left out and counted.

Measured at each `P`:

- the **curve distance**, the root mean square difference of the two fitted curves on 500 inputs between the
  smallest and the largest training input;
- the **neighbour score**: for 200 probe inputs on [-1, 1], the share of the 10 nearest neighbours (distance
  `K(x,x) + K(z,z) - 2 K(x,z)`) that the two models have in common (chance is about 0.05);
- the **alignment**, centred kernel alignment of the two kernels on the probe inputs;
- the vertical residual of each fit at the training points;
- from `P = 21` on, the two-term bound of `nearly_same_kernel_gives_nearly_same_fitted_curve` at the 500 inputs.

## Predictions

- **K3a.** The median curve distance at `P` = 21 is larger than at every other `P` of the list.
- **K3b.** The kernel score is not low where the curves part: the median neighbour score at `P` = 21 is at
  least 0.5.
- **Stop rule.** If the median curve distance at `P` = 21 is not larger than at each of `P` = 25, 41, 101, 201
  and 513, the reading of K2 (near the threshold, agreement of kernels does not mean agreement of curves) is
  wrong, and the chapter says so.
- **A check that cannot fail** (the bound is proved): the observed difference is never above the bound by more
  than a factor `1 + 1e-6`. A failure means the code is wrong.
