# Predictions for `mode_connectivity_seeds.ipynb`

Written on 23 Dec 2026, before the notebook was run. This file is not edited after the run. What came out is in the
page [Mode connectivity](README.md) and in `mode_connectivity_seeds_results.json`.

It repeats the failed hypothesis P3 of [`PREDICTIONS-mode-connectivity.md`](PREDICTIONS-mode-connectivity.md) (the
lined-up hill at width 512 was 0.51 of that at width 32, at most 0.5 predicted, one seed) with more seeds and more
widths. The network, the data, the training, the lining up and the barrier are those of that file. Widths 32, 64, 128,
256, 512, 1 024 and 2 048. Five pairs of networks per width: pair `p` (0 to 4) has start and batch-order seeds `2p`
and `2p + 1`. Verdicts are on the median over the five pairs.

- **P3 again.** The median lined-up barrier at width 512 is at most half of that at width 32.
- **P4.** The median lined-up barrier at width 2 048 is at most half of that at width 32.
- **P5.** The median lined-up barrier falls at every step of the seven widths.

Each is testable if the median lined-up barrier at width 32 is at least 0.01. One run. No setting is changed after it.
