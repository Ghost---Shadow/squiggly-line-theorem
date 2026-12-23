# Follow-up predictions for the symmetries page

Written after the first run of `symmetries_of_the_weights.ipynb` and before the second. The first
run's numbers stay in the notebook and keep their verdicts.

**What went wrong.** The read-out layer is not scale invariant, and it was trained with the same
learning rate as the normalised layer. At learning rates 0.2, 0.4 (training runs) and 10 (check
C5) the read-out diverged, and the numbers became infinite or not numbers. So in the first run:
C5 fails at learning rate 10; H1 and H2 fail; H3 passes its threshold only because the run
diverged, so it is void. The other settings of H1, seen before this file was written, matched the
formula within 1%.

**Corrected design.** Only the step size of the read-out changes; thresholds and settings do not.

- **C5b.** C5 with the read-out held fixed. Same threshold (no change of length below -1e-12), and
  every length finite. Same control.
- **H1b, H2b, H3b.** The read-out and offset are trained with learning rate 0.02 and no decay in
  every run. The weights that feed the normalisation use the learning rate and decay of the
  setting. Same settings, windows and thresholds as H1, H2, H3, and every length finite.
