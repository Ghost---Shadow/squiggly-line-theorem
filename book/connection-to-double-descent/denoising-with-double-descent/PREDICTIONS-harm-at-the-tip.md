# Predictions: the hard sample exactly at the tip of the bump

Written on 23 Dec 2026, **before** the notebook [`harm_at_the_tip.ipynb`](harm_at_the_tip.ipynb) was run.

The run of 18 Dec ([predictions](PREDICTIONS-harm-of-a-sample.md), [notebook](harm_of_a_sample.ipynb))
predicted that for a narrow bump (width 0.01) a correct sample on the bump counts as harmful in at
least 80% of the data sets (item P4). It **failed**: 32%. That run put the sample at `c + U(−0.02, 0.02)`
for a bump centred at `c`, which for width 0.01 is up to two widths from the tip, where the bump has
almost no height. So the sample often did not carry the feature it was meant to carry. Here the sample is
put at `c` exactly. Everything else is as in the run of 18 Dec, with the same seeds
(`numpy.random.default_rng([18, 12, 11, width_index, data_set])`, 300 data sets per width), so the two
placements differ in the position of sample 0 only.

The right model is 513 waves scaled by `1/k`, fitted with smallest weights. Harm is the sum of squared
errors on 1000 clean held-out points with the sample minus without it; "counts as harmful" means harm
above zero.

## Items (one seed, CPU, numpy only)

- **T1 (prediction).** Width 0.01: the hard sample at the tip counts as harmful in at least 80% of
  the data sets (the threshold of P4, unchanged).
- **T2 (prediction).** Widths 0.08 and 0.16: it counts as harmful in at most 20% of the data sets (the
  thresholds of P5, unchanged).
- **T3 (prediction).** At each of the widths 0.01, 0.02 and 0.04 the share at the tip is at least the
  share with the jittered position of 18 Dec.

Stop rule: one run. A failed item is reported as failed.
