# Predictions for the ReLU rank notebook (R1)

Written on 8 Dec 2026 by the manager session, **before** `../../book/connection-to-the-wind-tunnel/relu-rank/relu_rank.ipynb` exists and before any
run. The claims are those of
[`book/connection-to-the-wind-tunnel/relu-rank/README.md`](../../book/connection-to-the-wind-tunnel/relu-rank/README.md). The bounds below
are fixed here and are not moved after the run. A prediction that fails is reported as failed.
No number below was computed: the only measured numbers known are the median ranks of the
removed runs of 6 Dec 2026 (spread start: 8, 14, 18, 19, 20 at `P` = 9, 20, 41, 65, 97).

## Setup

- 300 data sets. In each, 20 training inputs uniform on `[-1, 1]`, and `P` units.
- **Spread start:** slope standard normal, bend uniform on `[-1, 1]`;
  `P` in `3, 5, 9, 13, 17, 19, 20, 21, 23, 25, 29, 33, 37, 41, 49, 57, 65, 97, 129, 257, 513`.
- **Standard start:** `relu(a x + b)`, `a` and `b` standard normal, bend `-b / a`;
  `P` in `3, 5, 9, 13, 17, 19, 20, 21, 22, 23, 25, 29, 33, 49, 65, 129, 257, 513`.
- **Measured rank:** `numpy.linalg.matrix_rank` of the `20 × P` feature matrix in float64, with
  its default tolerance. Also report the rank with the tolerance 100 times larger; if the two
  differ in more than 2% of the draws, say so.
- **Counted from the bends and the facings only** (no feature matrix), as on the page:
  `chain_count`, `straight_units`, `spare_links` (with the two tidying steps of Statement 4),
  `estimate`, and the proposal's count
  `per_orientation = min(20, sum over gap and facing of min(units there, 2, points on the live
  side))`.

## N1. The bounds of Statement 4, draw by draw

In every draw, for both starts and every `P`:
`chain_count <= measured rank <= min(20, chain_count + 2)`. Stop rule: one draw outside the
bounds (with both tolerances) means Statement 3 or 4 is wrong, and the page says which.

## N2. The estimate, draw by draw

In every draw the measured rank is at most `estimate`, and it equals `estimate` in at least 90%
of the draws for each start (over all `P` together); where it differs it is lower by exactly 1.
Stop rule: a rank above `estimate`, or agreement below 90%, means the count of straight lines on
the page is wrong, and the page says so.

## N3. The medians

The median of `estimate` is within 1 of the median measured rank for every `P` of both grids.
Stop rule (the proposal's): off by more than 2 anywhere means the rank is not this count.

## N4. The proposal's count overshoots

For the spread start at `P = 20`, the median of `per_orientation` is more than 2 above the
median measured rank. Stop rule: if it is within 2, the correction on the page is wrong and is
taken out.

## Reported without a prediction

For each `P`: the share of dead units, the share of straight-line units, the mean number of
inner points with no link, and the first `P` at which the median rank is 20.

## Verdict (8 Dec 2026, after the run)

From `../../book/connection-to-the-wind-tunnel/relu-rank/relu_rank.ipynb` and `results/relu_rank.json`. Nothing above was changed after the run.

| item | measured | verdict |
|---|---|---|
| N1 bounds | 0 draws outside the bounds, of 6300 (spread) and 5400 (standard), at both tolerances | holds |
| N2 estimate | never above the estimate; equal in 99.79% of the spread draws (13 lower by exactly 1) and in 100% of the standard draws | holds |
| N3 medians | the median estimate equals the median rank at every `P` of both grids | holds |
| N4 the proposal's count | median 17 against a median rank of 14 at `P = 20`, spread start | holds |

The two rank tolerances agreed in all 11,700 draws. The median rank first reaches 20 at 97 units
(spread) and 257 units (standard), as in the removed runs of 6 Dec 2026.

