# Follow-up predictions, written after the first run of the new checks and before the rerun

Written 22 Dec 2026. `PREDICTIONS-weight-decay.md` is unchanged and its verdicts stand. The first
run held 37 of 38 checks. Two things were wrong with the design.

1. **C7 places failed.** The largest gap for 50 to 2000 steps came out as 0.1911 to 0.2088, below the
   predicted 0.200. The likely cause: the rates were spaced 0.001 apart, while for many steps the
   largest gap sits at a rate near 2.5 / steps (about 0.001), so the grid missed it.
   **C7b.** The same quantities with 4000 rates spaced on a log scale from 1e-4 to 1: 0.5 at one step
   and rate 1; 2 steps between 0.34 and 0.36; 50 to 2000 steps between 0.200 and 0.210; rates at most
   0.1 between 0.21 and 0.22.
2. **The network's weight-decay runs were not all at rest** (largest gradient left 6.5), and the first
   notebook did not say which. **N1.** Print the gradient left for every run; every run with more than
   0.01 is trained again at a quarter of the learning rate for four times as many steps. Predicted:
   the runs concerned are mostly controls with the largest decays; after retraining, H1, H2 and H4
   keep their verdicts and H3 still holds for at least 9 of 12 step counts (called H1b to H4b).
