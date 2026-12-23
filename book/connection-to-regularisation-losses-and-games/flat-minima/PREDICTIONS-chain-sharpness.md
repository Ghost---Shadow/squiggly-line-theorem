# Predictions: chain sharpness (written 23 Dec 2026, before the run)

**Claim.** The sharpness of a fit of `L` weights in a row is at least `L (y^(2(L-1)) x^2)^(1/L)`, with equality for weights of equal size (`HessianScale.lean`).

**Prediction and threshold.** 10,000 random fits for each L in 2..6: no sharpness below the bound times (1 - 1e-9), and fits with equal sizes within 1e-9 of it.

**Stop rule.** One run, one seed, on the processor. The threshold is not changed after the run.
