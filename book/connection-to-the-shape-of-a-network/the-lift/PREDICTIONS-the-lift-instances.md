# Predictions: is one bump an instance of the theorem for any function?

Written before the run. Not edited after it. CPU, no random numbers.

Bump `exp(-(x/width)²/2)`. Widths 1, 0.5, 0.25, 0.1, 0.05, 0.025, 0.01, 0.005.

1. **Reach from the centre** (`a_bump_reaches_each_label_from_its_centre_within_width_times_the_unit_reach`).
   Labels 0.1, 0.25, 0.5, 0.75, 1: the first offset where the bump takes the label, found by bisection,
   equals `width × (the unit bump's offset)` to 1e-9 in relative terms.
2. **A data point at the centre** with label 0.5 (not 1: at label 1 the distance is 0 at every width).
   Nearest distance to the graph is at most `1.1774 × width`; for width ≤ 0.1, distance / width is in
   [1.06, 1.1774].
3. **A data point far from the centre** (`one_bump_does_not_cover_the_whole_line`): label 1 at distance
   d = 0.5 and d = 2. Hypothesis: as the width shrinks the nearest distance tends to `min(d, 1)`, not 0:
   within 0.02 of it at width 0.005.
4. **Remedy.** Bumps of height 1 spaced 3 widths apart. Data points with label 1 at 500 places: the largest
   nearest distance is at most `1.5 × width + 1e-3` at every width.
   Control: one bump alone breaks `1.5 × width` for every width ≤ 0.25.
