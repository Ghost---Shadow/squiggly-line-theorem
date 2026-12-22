# Follow-up predictions: three theorems added after the first run

Written on 22 Dec 2026, before the sections J and K of `skip_and_norm.ipynb` were run. The first
file, `PREDICTIONS-skip-and-norm.md`, is not edited. The three theorems were added to
`Residual.lean` after the first run. Draws use random number generator seed 1, so the numbers of
the earlier sections do not move.

**J. The size of the signal**
(`a_skip_keeps_the_size_of_the_signal_within_the_slope_of_the_branch`). Branch
`slope × tanh(matrix × input)`, which sends zero to zero. 4 dimensions, matrices: minus the
identity, the identity and 4 random orthogonal ones, 4000 inputs each, lengths from 1e-4 to 10.
Slopes 0.1, 0.3, 0.5, 0.7, 0.9, 1.0.

- Smallest length ratio `|input + branch(input)| / |input|` is at least `1 - slope`, largest at
  most `1 + slope` (tolerance 1e-12).
- Control (must fail both bounds): slope 0.5 and a constant of length 1 added to the branch, so
  that `branch(0)` is not zero. Inputs include small ones and the input that the layer sends to
  zero. The largest ratio is above `1.5 + 0.1` and the smallest below `0.5 - 0.1`.

**K. Depth with and without the skip**
(`without_a_skip_the_gap_is_at_most_the_slope_to_the_depth`,
`with_a_skip_the_gap_is_at_least_the_kept_share_to_the_depth`). The same layer repeated 1 to 30
times, slope 0.5, the same matrices, 4000 pairs each.

- Without the skip the largest gap ratio is at most `0.5 ^ depth`; with the skip the smallest is
  at least `0.5 ^ depth` (relative tolerance 1e-9), at every depth.
- Controls (must fail): a layer of slope 1.5 without the skip passes `0.5 ^ depth`; a skip with a
  branch of slope 0.9 (steeper than the limit used in the bound) falls below `0.5 ^ depth`.
