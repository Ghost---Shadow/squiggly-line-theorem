# Follow-up predictions for the trained network

Written after the first run of section H and before the second. The first file and its
verdicts stand.

**What the first run showed.** With 40 training points per class and weight decay 5e-3, run A
did not fit the training set for two of three seeds, and no run reached the simplex. H1 to H6
and H8 failed. The reading (argued, not tested): 160 points are too many for 284 weights to
place every feature freely, which is the setting the reports are about.

**The corrected design.** Only three numbers change: 10 training points per class (not 40),
weight decay 1e-3 in runs A and C (not 5e-3), and 50000 steps (not 30000). The data centres,
noise, network, optimiser, seeds 0, 1, 2 and test set size are the same.

**Hypotheses and thresholds.** H1 to H8 exactly as in
[PREDICTIONS-neural-collapse.md](PREDICTIONS-neural-collapse.md). No threshold is changed.
No further design change will be made to obtain a pass: whatever this run gives is reported.
