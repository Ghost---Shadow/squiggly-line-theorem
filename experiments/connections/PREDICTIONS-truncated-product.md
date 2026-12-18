# Predictions: multiplying two matrices on their lowest frequencies only

Written on 8 Dec 2026, before the notebook `../../book/connection-to-egg-cartons/the-egg-carton-transformer/truncated_product.ipynb` exists. The author's
question (8 Dec 2026): take the Fourier transform of two `N × N` matrices, drop the higher
frequencies so that each has a fixed size, and multiply those; the multiply then does not grow
with `N`. The chapter is
[`connection-to-egg-cartons/the-egg-carton-transformer/README.md`](../../book/connection-to-egg-cartons/the-egg-carton-transformer/README.md), section 4.
Keeping a fixed number of components of an attention matrix is an established family of
methods (low-rank attention); this checks what the Fourier version keeps and loses.

## The setting

`N = 256`, float64. `F` is the unitary Fourier matrix. For a matrix `M`, its frequency form is
`F M F*`, and its **truncation** keeps the `k × k` block of the `k` lowest frequencies
(`k / 2` on each side of zero). The **truncated product** multiplies the two `k × k` blocks
(`k³` operations) and is compared with the exact `A @ B` by
`‖approx - exact‖ / ‖exact‖` (Frobenius). 200 draws where a draw is random.

- **smooth:** a sum of 4 terms `amplitude × wave(i) × wave(j)`, grid waves with 1 to 5 waves
  per context, Gaussian amplitudes, uniform phases.
- **look back `s`:** the matrix that moves every token `s` places round the circle.
- **random:** Gaussian entries.

## Predictions, with the stop rule for each

- **U1 (smooth times smooth is exact).** With `k = 16` the relative error is below `1e-9` in
  every draw. *Fails if* any draw is above.
- **U2 (a sharp pattern is lost, by a known amount).** For look back 5 times look back 5, the
  relative error is within 0.01 of `sqrt(1 - k / N)` for `k` = 16, 32, 64, 128, 192. (A shift
  is a diagonal of unit sizes in the frequency form; the truncation keeps `k` of its `N`
  entries.) *Fails if* any is outside.
- **U3 (random content is lost).** Random times random at `k = 16`: median relative error
  above 0.9. *Fails if* it is 0.9 or less.
- **U4 (the softmax makes high frequencies).** `scores[i, j] = a × cos(2π × 3 (i - j) / N)`,
  `weights = softmax(scores)` by rows, multiplied by a smooth matrix, `k = 16`. The relative
  error rises with `a` over 1, 2, 4, 8, and is above 0.3 at `a = 8`. *Fails if* any step falls
  or the last is 0.3 or less.
- **U5 (the count, reported, no stop rule).** For `N` = 256, 1024, 4096 and `k = 16`: the
  multiply `k³` against `N³`; the cost of forming the two transforms from stored tables,
  `2 × 2 N² log2 N`; and the cost of reading a context of `N` tokens into `k` frequencies,
  `N × k`.

## Graphs to draw

- Graph: relative error against `k` for the three kinds (U1 to U3), with `sqrt(1 - k / N)`
  as a line, "(lower is better)" on the axis.
- Graph: U4, relative error against `a`.
- Graph: U5, the three counts against `N`, logarithmic axes, "(lower is better)".
- Diagram (schematic): a smooth matrix and the look-back matrix as heatmaps, each beside the
  sizes of its frequency form, with the kept `k × k` block outlined.

## Verdict (8 Dec 2026, from `results/truncated_product.json`)

- **U1 fails as written, and the rule was badly set.** The median relative error was
  `1.5e-15`, but 5 of 200 draws were above `1e-9` (largest 0.877). In those draws the exact
  product is itself zero up to rounding (the waves of the two matrices do not meet), so the
  relative error divides rounding noise by rounding noise. The largest absolute error was
  `9e-11`. The stop rule should have been on the absolute error. The identity is not
  contradicted; the prediction is reported as failed.
- **U2 holds.** 0.9672, 0.9344, 0.8649, 0.7057, 0.4980 at `k` = 16, 32, 64, 128, 192, within
  0.0020 of `sqrt(1 - k / N)`.
- **U3 holds.** Median 0.9999.
- **U4 fails: the prediction was wrong.** The error was about `1.6e-15` at every `a`. The
  weights of a score that reads the gap are a diagonal in the frequency form, and the smooth
  factor lies inside the kept block, so their product stays inside it whatever high
  frequencies the softmax made. The high frequencies matter only when the other factor has
  them too. As an extra, not part of U4: weights times weights had errors 0.0004, 0.010,
  0.082 and 0.253 at `a` = 1, 2, 4, 8.
- **U5** (`k = 16`): the multiply is 4096 at every `N`; `N³` is `1.7e7`, `1.1e9`, `6.9e10`;
  forming the two transforms from tables is `2.1e6`, `4.2e7`, `8.1e8`; reading a context
  into 16 frequencies is 4096, 16384, 65536.
