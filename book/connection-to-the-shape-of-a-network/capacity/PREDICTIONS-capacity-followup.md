# Follow-up predictions for the capacity notebook

Written on 23 Dec 2026, after the first run of `capacity.ipynb` and before the rerun. The first file,
[`PREDICTIONS-capacity.md`](PREDICTIONS-capacity.md), is unchanged and its verdicts stand, including the
failed hypothesis H2. The page now also states `cold_softmax_picks_the_top_score`, so it needs a check.
The figures were redrawn for legibility in the same rerun; the earlier checks and their thresholds are
not changed.

| Check | Theorem | Prediction | Control that must fail |
|---|---|---|---|
| C14 | `cold_softmax_picks_the_top_score` | 20,000 random score lists of 2 to 1,000 entries whose top leads by at least a gap: what the top share misses is at most `(count - 1) × exp(-gap / temperature)`. | The same limit without the factor `count - 1` is exceeded. |
