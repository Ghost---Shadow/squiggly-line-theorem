# Third follow-up prediction for `spectral_bias.ipynb`

Written on 23 Dec 2026, after the second run of the follow-up cells stopped at M3, and before the
rerun. The earlier predictions files are not changed.

**What failed.** M3: the energy after a step over `momentum` times the energy before, to a relative
gap of 1e-6 over 200 steps. The largest gap was 7.4e-6. It stays on record as **failed**. The errors
are read from trained weights, so they carry rounding of about 1e-16, and the energy is a small
difference of their squares that itself shrinks towards zero.

**The corrected check.** M3b: the difference `energy after − momentum × energy before`, divided by
the energy at step 0 (not by the current energy), is at most 1e-12 at every one of the 200 steps,
for every direction. The control is the same: `now² + momentum × before²` misses by over 0.01.
