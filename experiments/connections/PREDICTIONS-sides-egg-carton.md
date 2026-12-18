# Predictions: the two sides of the peak for the egg carton (two inputs)

Written on 18 Dec 2026 by the manager session, **before** the notebook
[`../../book/connection-to-double-descent/double-descent/double_descent_sides_egg_carton.ipynb`](../../book/connection-to-double-descent/double-descent/double_descent_sides_egg_carton.ipynb) exists, and
committed before it is run. The page is
[`double-descent-sides.md`](../../book/connection-to-double-descent/double-descent-sides/README.md) (a new section "Two
inputs: the egg carton") and the Lean file is
[`DoubleDescentSides.lean`](../../book/connection-to-double-descent/double-descent/DoubleDescentSides.lean) (the three
theorems about how fast the unexplained part falls).

Each item is a **prediction** (it can fail), a **check of a proved statement** (it can fail only on
a bug or a broken hypothesis), or a **re-measurement** (a number seen before; said so). A failed
prediction is reported as failed and is not edited.

## The reasoning, written before the run

With one input, `p` wave features reach frequency about `p / 2`. With two inputs, `p` product
features (ordered by `k1^2 + k2^2`) reach only a radius of about `sqrt(p) / 2`. Both targets below
are not periodic on the square, so their wave coefficients fall as one over the frequency along
each axis. For one input the unexplained energy after `p` features then falls as about `1 / p`
(measured before: slope -1.1). For the egg carton it should fall as about `1 / sqrt(p)`, because
the terms next to the axes dominate. In the Gaussian-features model a tail `1 / p^b` puts the best
model on the left at about `b / (b + 1)` of the points
(`slowly_falling_tail_stops_the_best_model_early`,
`quickly_falling_tail_keeps_the_next_feature_worth_adding`): one half for `b = 1`, one third for
`b = 1/2`.

## The setting

- **One input:** inputs uniform on `[-1, 1]`, target `0.8 sin(1.5 pi x)`, features: constant,
  `cos(k pi x)`, `sin(k pi x)`, in that order.
- **Two inputs (the egg carton):** inputs uniform on `[-1, 1]^2`, target
  `0.8 sin(1.5 pi x1) sin(1.5 pi x2)`. Features: the products of one wave in `x1` and one in `x2`,
  each of constant, `cos(k pi t)`, `sin(k pi t)`. A product has the frequency pair `(k1, k2)`. The
  features are ordered by `k1^2 + k2^2`, then by `k1`, then cos before sin in `x1`, then in `x2`.
- **Height 1** means the features as written. **Height `1/k`** means each feature divided by
  `max(1, k)` (one input) or by `max(1, sqrt(k1^2 + k2^2))` (two inputs); it matters only for the
  model on the right of the peak.
- The **tail** `T(p)`: the mean square of what is left of the target after its best fit by the
  first `p` features over the whole domain (a dense grid: 4001 points for one input, 121 by 121 for
  two; orthogonalise the features on the grid once and subtract the squared coefficients).
- The **Gaussian-features risk** for `n` points and `p` features, no noise:
  `T(p) (n - 1) / (n - p - 1)`; with noise `(T(p) + sigma^2) (n - 1) / (n - p - 1)`.
- Test error: the mean squared distance to the noise-free target on 2000 fresh inputs.

## Items

**Section 1. The tail.**

- **E1a (prediction).** For the egg carton, the slope of `log T(p)` against `log p` (least squares
  line over `p = 20 ... 400`) is between -0.70 and -0.35.
- **E1b (re-measurement; -1.1 was measured on 18 Dec).** For one input the same slope is between
  -1.3 and -0.8.

**Section 2. The Gaussian-features model with these tails.**

- **C2a (check of proved statements).** For power tails `C / (p + 1)^b` with `b` in 0.25, 0.5, 1
  and every pair `n` in 20 ... 200, `0 <= p < n - 2` with `b (n - p - 2) <= p + 1`: the risk does
  not fall from `p` to `p + 1` (`slowly_falling_tail_stops_the_best_model_early`). For `b` in 1,
  2, 3 and every pair with `(b + 1) p + 2 b + 1 < b n`: the risk falls
  (`quickly_falling_tail_keeps_the_next_feature_worth_adding`; the hypothesis that the tail falls
  fast enough is checked numerically for each pair and the pair is skipped where it does not
  hold; print how many were skipped). Zero exceptions.
- **P2b (prediction).** With the measured tails in the formula (no noise), for `n` = 40, 80, 160:
  the best feature count over `n` is between 0.20 and 0.45 for the egg carton, and between 0.40
  and 0.55 for one input.
- **P2c (prediction).** At each of the three `n`, the egg carton's best share is below the one
  input's.
- **C2d (check of the formula by simulation).** Gaussian features: `n = 40` rows of independent
  standard Gaussian numbers, the target a sum of the features with coefficients `sqrt(e_j)`,
  `e_j = T(j - 1) - T(j)` from the egg carton's tail (the first 400 features; `T(0)` is the mean
  square of the target; negative `e_j` from rounding set to 0), no noise. For `p` in 5, 10, 15,
  20, 30: the mean test error of least squares on the first `p` features over 2000 draws equals
  `T(p) (n - 1) / (n - p - 1)` within 4 standard errors, where the test error of one draw is
  computed exactly as `T(p) + |fitted coefficients - true coefficients|^2` over the first `p`
  features.

**Section 3. The waves themselves, two inputs.** 200 draws of the inputs for each `n`, no noise,
height 1, every `p` from 1 to `n - 2`.

- **P3a (prediction).** For the egg carton the median over the draws of (best `p`) / `n` is at
  most 0.30 at `n` = 40, 80 and 160.
- **P3b (prediction).** At each `n` it is below the one-input value measured in the same run (the
  earlier notebook gave 0.35, 0.33, 0.31 for `n` = 20, 40, 80).

**Section 4. Which side wins.** `n = 40`, noise `N(0, 0.2^2)` on every label, 200 draws. The right
model has 1025 features of height `1/k` (one input) or 1089 features of height `1/k` (two inputs:
all pairs with `k1, k2 <= 16`), fitted by minimum norm. The left model is the best `p < n - 1` of
height 1 **chosen in hindsight on the test error of that draw** (this favours the left).

- **P4a (prediction).** The right side wins (lower test error than the best left model) in a
  larger share of the draws with two inputs than with one input.
- **P4b (prediction).** With two inputs the right side wins in at least 50% of the draws.

Printed with no prediction: the fitted slopes; the best shares; the median test errors of the
best left model and of the right model for one and two inputs; the share of the target's energy
explained by the first 10, 20 and 40 features in each case.
