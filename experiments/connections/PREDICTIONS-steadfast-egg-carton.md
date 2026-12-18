# Predictions: stubbornness and steadfastness for the egg carton

Written on 18 Dec 2026 by the manager session, **before** the notebook
[`../../book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/steadfast_points_egg_carton.ipynb`](../../book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/steadfast_points_egg_carton.ipynb) exists, and committed
before it is run. The page is
[`stubborn-and-steadfast.md`](../../book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/README.md) (a
new section, "Two inputs: the egg carton") and the Lean is the section `EggCarton` of
[`Steadfastness.lean`](../../book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/Steadfastness.lean). The
one-input notebook is [`../../book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/steadfast_points.ipynb`](../../book/connection-to-generalisation-and-robustness/stubborn-and-steadfast/steadfast_points.ipynb).

The author's ask (18 Dec 2026): extend "Stubbornness and steadfastness: two orders, one ellipse" to
the egg carton model.

Each item is a **prediction** (it can fail), a **check of a derived formula** (it fails if the
manager's derivation is wrong), or a **check of a proved statement** (it can fail only on a bug or
a broken hypothesis). A failed item is reported as failed and is not edited. No number of this file
was computed by a program: the derivations below were done by hand.

## The reasoning, written before the run

- The egg carton's features are products: a feature across times a feature up. With every pair
  kept, the feature matrix on a grid of points is a Kronecker product, the kernel is the product of
  the two kernels, a point's `K[i, i]` is the product of its two coordinates' numbers, and the
  strengths (eigenvalues) are all the products of one strength across and one strength up (the
  first three are **proved**; that the products are *all* the eigenvalues is the standard fact
  about a Kronecker product, **recalled**).
- So the questions of the one-input page have product answers. Where a one-input family has a
  limit `L(x)` for `K[i, i] / p`, the egg carton has `L(x) L(y)`.
- **Random ReLU products** `max(w1 x + b1, 0) × max(w2 y + b2, 0)` (`w ~ N(0, 1)`, `b ~ U(-1, 1)`,
  all four drawn afresh for every feature): the limit is `(x² + 1/3)(y² + 1/3) / 4`. Its level
  curves are not circles: a point on an axis is steadier than a point on the diagonal at the same
  distance from the centre. A ridge feature `max(w1 x + w2 y + b, 0)`, which is not an egg carton,
  has the limit `(x² + y² + 1/3) / 2`, with circles.
- **Sine and cosine products** tie every point, for any set of frequency pairs (**proved**).
- **Tent-wave products** do not tie. For the triangle waves with the zeros and peaks of
  `cos(jπx)` and `sin(jπx)`, the two heights add to 1, so their squares add to `1 − 2 q (1 − q)`
  with `q` the fractional part of `2 j x`. Averaged over `j = 1 ... K` this tends to
  `2/3 + 1 / (3 b²)` when `2x = a / b` in lowest terms, and to `2/3` when `x` is irrational
  (**derived by hand**: for `2x = a/b` the values `q` run evenly through the multiples of `1/b`,
  and the average of `1 − 2 (m/b)(1 − m/b)` over `m = 0 ... b − 1` is `(2 b² + 1) / (3 b²)`). So
  the least steadfast positions are the simple fractions (`x = 0` and `x = 1/2` carry the full 1),
  and the most steadfast are the positions far from every simple fraction.
- **Random product waves** `cos(3 w1 x + π b1) × cos(3 w2 y + π b2)`: every point has the same
  mean square, `1/4`, so the limits tie and the order is decided by the leftovers. The covariance
  of the squared feature at two points is `(e1 + e2) / 32 + e1 e2 / 64` with
  `e1 = exp(−18 (x − x')²)` and `e2 = exp(−18 (y − y')²)` (**derived by hand** from the one-input
  value `1/4 + e/8` of the average of `cos² cos²`, multiplied for the two independent coordinates,
  minus `1/16`). Two far points in the same row (`e2 = 1`, `e1` near 0) have correlation
  `(1/32) / (5/64) = 0.4`: a row and a column tie their points together.

## The setting

- `numpy` only, seeds as `numpy.random.default_rng([18, 12, section, seed])`. Features are nested:
  the model with `p` features is the first `p` columns of the largest one.
- The 5 × 5 grid: positions `numpy.linspace(-0.9, 1.0, 5)` across and the same up, 25 points.
- "The same set at `p` and at `q`": the set of the `N` points with the smallest `K[i, i]` is the
  same for the first `p` and the first `q` features.

## Items

**Section 1. The proved statements, as checks.**

- **C1a (check of proved statements).** For random matrices `A` (4 positions, 6 features) and `B`
  (3 positions, 5 features) and `E = numpy.kron(A, B)`: the kernel `E @ E.T` equals
  `numpy.kron(A @ A.T, B @ B.T)`; its diagonal equals the outer product of the two diagonals; for
  eigen-patterns `u` of `A @ A.T` and `v` of `B @ B.T`, `numpy.kron(u, v)` is an eigen-pattern of
  the kernel with the product of the eigenvalues; and for random patterns `u`, `v`,
  `sum((E.T @ kron(u, v))²) = sum((A.T @ u)²) × sum((B.T @ v)²)`. Largest absolute difference
  below `1e-9` in each (`kernel_of_the_egg_carton_is_the_product_of_the_two_kernels`,
  `steadfastness_of_an_egg_carton_point_is_the_product_of_its_two_coordinates`,
  `product_of_two_eigen_patterns_is_an_eigen_pattern_of_the_egg_carton`,
  `strength_of_a_product_pattern_on_the_egg_carton_is_the_product_of_the_two_strengths`).
- **C1b (check of a recalled fact).** The sorted eigenvalues of `E @ E.T` are the sorted products
  of the eigenvalues of `A @ A.T` and of `B @ B.T`, within `1e-9`.
- **C1c (check of a proved statement).** Sine and cosine products: for the frequency pairs
  `(j, k)` with `j, k = 1 ... 8` and with `j² + k² <= 40`, the sum of the four squared products is
  the number of pairs at 1000 random points of `[-1, 1]²`, within `1e-9`
  (`egg_carton_sine_and_cosine_products_make_every_point_equally_steadfast`).
- **C1d (check of the hypothesis and of two proved statements).** The triangle waves
  `tri_c(θ) = 1 − 2 |θ| / π` for `θ` in `[−π, π]`, continued with period `2π`, and
  `tri_s(θ) = tri_c(θ − π/2)`: at 10 000 random `θ`, `|tri_c| + |tri_s| = 1` within `1e-12`;
  `tri_c² + tri_s²` is between `1/2` and `1`; and the four products at two random angles add to
  between `1/4` and `1` (`tent_wave_pair_adds_to_between_a_half_and_one`,
  `tent_wave_egg_carton_products_add_to_between_a_quarter_and_one`).
- **C1e (the by-hand example of the page).** `A = [[1, 0], [1.2, 0.5]]`, `B = [[2, 0], [1, 1]]`:
  the four points have `K[i, i]` = 4, 2, 6.76, 3.38 (across position 1 then 2, up position 1 then
  2 inside each), and the four strengths are the products of `2.594, 0.096` with `5.236, 0.764`.
  Within 0.005.

**Section 2. Random ReLU products: the set settles on the product limit.** The 5 × 5 grid,
`N = 3`, 100 seeds, sizes 32, 128, 500, 2000, 4000, 8000, 16000.

- **D2a (check of a derived formula).** With 2 000 000 features, `K[i, i] / p` is within 2% of
  `(x² + 1/3)(y² + 1/3) / 4` at every one of the 25 points.
- **P2b (prediction).** The set settles: the share of seeds with the same set at 8000 and at 16000
  features is at least 0.90, and it is larger than the share for 32 and 128.
- **P2c (prediction).** It settles on the limit's set: at 16000 features the set is the three
  points with the smallest `(x² + 1/3)(y² + 1/3)` (the centre `(0.05, 0.05)` and the two points
  `(0.05, −0.425)`, `(−0.425, 0.05)`) in at least 0.90 of the seeds.
- **P2d (prediction).** The egg carton's order is not the round one. Two points, `A = (1, 0)` and
  `B = (0.6, 0.6)`, 32000 features, 100 seeds. With ReLU products `A` is the steadier (smaller
  `K[i, i]`) in at least 0.90 of the seeds. With ridge features `max(w1 x + w2 y + b, 0)`, `B` is
  the steadier in at least 0.95 of the seeds. (Limits: products 0.1111 for `A` against 0.1202 for
  `B`; ridge 0.667 against 0.527.)

**Section 3. Tent-wave products: the simple fractions are the least steadfast.** Whole
frequencies `j = 1 ... K`, the two triangle waves of C1d at `θ = j π x`, no randomness.
`K1(x)` is the sum over `j` of `tri_c² + tri_s²`.

- **D3a (check of a derived formula).** At `K = 4096`, `K1(x) / K` is within 0.002 of
  `2/3 + 1 / (3 b²)` for `x = 0` (`b = 1`), `1/2` (`b = 1`), `1/4` (`b = 2`), `1/3` (`b = 3`),
  `1/8` (`b = 4`), `0.3` (`b = 5`), and within 0.002 of `2/3` for `x = 1/√7`.
- **P3b (prediction).** At `K = 1024` and at `K = 4096`, the seven positions in order of
  `K1(x) / K`, smallest first, are `1/√7`, `0.3`, `1/8`, `1/3`, `1/4`, and then `0` and `1/2`,
  which tie within `1e-9`.
- **P3c (prediction).** The egg carton with every frequency pair up to `K`, on the 49 points made
  of the seven positions across and up: the three most steadfast points are
  `(1/√7, 1/√7)`, `(1/√7, 0.3)` and `(0.3, 1/√7)` at `K = 1024`, 2048 and 4096.
- **C3d (check of a proved statement).** For `K = 16`, the full egg carton feature matrix on the
  49 points (the four products for every pair `j, k`) has `K[i, i]` equal to
  `K1(x) × K1(y)` within `1e-9`.

**Section 4. Random product waves: the limits tie, and the set does not settle.**

- **D4a (check of a derived formula).** With 400 000 draws on the 5 × 5 grid, the mean of the
  squared feature is within 0.002 of `1/4` at every point, and the covariance matrix is within
  0.002 of `(e1 + e2) / 32 + e1 e2 / 64` in every entry.
- **P4b (prediction).** The model with no free number gives the share. Settings: the 3 most
  steadfast of 16 points (a 4 × 4 grid of `linspace(-0.9, 1.0, 4)`), 3 of 25, 5 of 25, 5 of 49
  (7 × 7), 10 of 49. Measured: the share of 400 seeds with the same set at 2000 and at 4000
  features. Model: a Gaussian vector with the covariance of D4a, and the same vector plus an
  independent copy; the share of 200 000 draws in which the `N` smallest entries are the same set.
  The two agree within 0.05 in every setting.
- **P4c (prediction).** The set does not settle: the measured share is below 0.5 in all five
  settings.

Printed with no prediction: for section 2 the share at every pair of neighbouring sizes; for
section 4 the model's share with independent points (the identity as covariance) beside the full
model, and the measured correlation of the leftovers of two far points in the same row; for
section 3, `K1(x) / K` on a fine grid of `x` for the graph.
