# Predictions, follow-up: a small enough floor beats no floor

Written 22 Dec 2026, after `a_small_enough_floor_beats_no_floor` was added to the Lean and before
the new section of `bias_variance.ipynb` was run. The first predictions file is unchanged and its
verdicts stand. Not edited after the run.

**Check 8.** Ridge fits with 40 weights, signal along strength `s` with true term `a`, noise along
strength `n` with mean square `v`. The theorem's range is every floor with `0 < floor <= n` and
`2 a^2 n^3 floor < v s^2`. The noise is Gaussian, 200 000 draws taken in pairs `z, -z`, so that
their sample mean is exactly zero.

- **Pass:** for the four problems (s, n, a, v) = (3, 1, 2, 1), (1, 2, 2, 1), (2, 0.5, 3, 0.25),
  (10, 2, 1, 4), and for 300 random problems (s and n from 0.2 to 5, a from 0.2 to 3, v from 0.05 to
  4), the measured error at every one of 50 floors in the range is below the measured error at floor 0.
- **Control:** the same fits with no noise (`v = 0`, a hypothesis of the theorem broken). No floor in
  the four ranges has less error than floor 0.
- **Reported with no prediction:** for the four problems, the largest floor on the measured curve that
  still beats floor 0, beside the end of the theorem's range.
