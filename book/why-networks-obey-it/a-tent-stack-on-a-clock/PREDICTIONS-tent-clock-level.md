# Predictions: why the nearest distance is level, and the squeeze through the whitening

Written before the first run of [`level_and_whitening.ipynb`](level_and_whitening.ipynb).

## The level of the nearest distance (argued, not proved in Lean)

The model on a clock of `n` places is `n` points of the plane, `(place / n, raw_1(s × place))`.
The part of the plane within `r` of them has area at most `n π r²`, so the mean nearest
distance of a target drawn uniformly from the unit square is at least
`2 / (3 √(π n))`, about `0.376 / √n`, at every squeeze.

The three numbers already on the page (0.0419, 0.0131, 0.0042 for 101, 1 009 and 10 007
places) are about 1.11 times this bound. That was read after they were measured. It is not a
test. The test is on two clock sizes not used before, 499 and 4 001 (both prime), measured as
in the sections C7 and P1 of the first notebook: 2 000 random targets (seed 0), all squeezes
1 to 40 and 30 more on a geometric grid up to `(n − 1) / 2`.

- **L1 (the bound).** The smallest mean nearest distance over the squeezes is at least
  `0.376 / √n`, for both sizes.
- **L2 (a guess).** It is at most `1.25 × 0.376 / √n`, for both sizes.
- **L3 (a guess).** It is reached at a squeeze between `√(n / 2) / 2` and `2 √(n / 2)`, for
  both sizes.

## The squeeze through the whitening (`a_squeeze_commutes_with_the_whitening`)

- **W1.** On the clock of 257 places, for every squeeze 1 to 256: whitening the squeezed raw
  waves (256 columns, centred) differs from squeezing the whitened raw waves by at most 1e-9
  in any entry.
- **W1 control.** On a clock of 255 places, at the squeezes 3, 5, 15 and 17 (which share a
  factor with 255 and so reorder nothing), the largest entry of the difference is above 1e-3.
