# Predictions: thinning the keys of a head with continuous Q and K

Written on 8 Dec 2026, before the notebook `../../book/connection-to-transformers/thinned-keys/thinned_keys.ipynb` exists. The page is
[`thinned-keys.md`](../../book/connection-to-transformers/thinned-keys/README.md) and the Lean file is
[`ThinnedKeys.lean`](../../book/connection-to-transformers/thinned-keys/ThinnedKeys.lean).

## The setting

One head whose score reads positions only: `score(i, j) = Q(i) @ K(j)`, a sum over 8 channels
of `amplitude × sin(query_frequency × i + query_phase) × sin(key_frequency × j + key_phase)`.
Phases uniform; amplitudes uniform in `[0, 1]`, then scaled so that they add to 2.
**Slow head:** key frequencies uniform in `[0, π / 32]`, query frequencies in `[0, π / 64]`.
`n = 256` keys at positions 0 to 255, queries at 64 positions spread over the same range.
Values `V(j)`: one number per key. Two kinds: **smooth** (`0.5 + 0.5 × sin(2π j / n + phase)`)
and **random** (uniform in `[0, 1]`). 200 draws for every setting.

Thinning by `factor`: the keys in runs of `factor`, each run at its mean position with its mean
value and `log(factor)` added to its score. The **change** is the largest
`|full output - thinned output|` over the queries. The **bound** is
`(exp(2 × L × spacing) - 1) × range`, with `L` the sum of
`amplitude × (query frequency + key frequency)`, `spacing = (factor - 1) / 2` and `range` the
largest value minus the smallest.

## Predictions, with the stop rule for each

- **N1 (merging is exact, Theorem 1).** Put the keys of each run at the run's mean position
  first, then compare the head over all 256 moved keys with the merged head. The difference is
  below `1e-9` in every draw, for factors 2, 4, 8, 16. *Fails if* any draw is above.
- **N2 (the bound holds, Theorem 3).** With the values left on their keys (moved, not averaged):
  the change is at most the bound in every draw, for factors 2, 4, 8, 16, both kinds of values.
  *Fails if* any draw is above the bound by more than `1e-9`.
- **N3 (the bound is loose).** At factor 4 on the slow head the median of change / bound is
  below 0.5, for both kinds of values. *Fails if* it is 0.5 or more for either.
- **N4 (stretch and thin together, Corollary 4).** For `m` = 1, 2, 4, 8: `256 × m` keys, every
  frequency divided by `m`, factor `2 × m`, smooth values with one period over the whole
  context. The bound differs between the four by less than 30% (the spacing is
  `(2m - 1) / 2`, not exactly proportional to `m`), and the median change at `m = 8` is
  within a factor 3 of the one at `m = 1`. *Fails if* either is outside.
- **N5 (a fast channel breaks it).** Add one channel with key frequency `π / 2` and
  amplitude 2 to the slow head. At factor 2 with random values the median change is more than
  5 times the slow head's median change at factor 2. *Fails if* it is 5 times or less.
- **N6 (thin without stretching).** On the slow head with smooth values, the median change
  rises with the factor over 2, 4, 8, 16, 32. *Fails if* any step falls.

Reported beside every change: the mean change over the queries (not only the largest), and the
number of scores computed (`queries × kept keys`).

## Diagrams and graphs to draw

- Diagram: 16 keys on a line, the kept positions for factor 4, arrows from each key to its kept
  position, and the merged key with `log 4` written on it.
- Diagram: a slow score row and a fast score row over the keys, with the kept positions, to
  show why the slow one survives.
- Graph: change and bound against the factor (N2, N3, N6), logarithmic axes.
- Graph: change and bound against `m` (N4).
- Graph: slow head against slow head plus fast channel (N5).

## Verdict (8 Dec 2026, from `results/thinned_keys.json`)

- **N1 holds.** Largest difference `4.4e-16` in all eight settings.
- **N2 holds.** No draw above the bound; the nearest was 0.076 below it (factor 2).
- **N3 holds.** Median change / bound at factor 4: 0.00009 (smooth), 0.0012 (random).
- **N4 fails on its first half.** The median bound was 0.156, 0.243, 0.289, 0.312 at
  `m` = 1, 2, 4, 8: a spread of 100%, not under 30%. The prediction was wrong, not the
  theorem: with factor `2m` the spacing is `(2m - 1) / 2`, so `L × spacing` is
  `L × (1 - 1/(2m))`, which rises from `L / 2` towards `L`. The second half holds: the
  median change at `m = 8` was 1.35 times the one at `m = 1`.
- **N5 holds.** 0.0154 against 0.00030, a ratio of 52. The file did not say what query
  frequency the added channel has; the notebook drew it from `[0, π / 64]`, and with
  `π / 2` the ratio was 53.
- **N6 holds.** 0.0000094, 0.000047, 0.00020, 0.00086, 0.0066: no step falls.
