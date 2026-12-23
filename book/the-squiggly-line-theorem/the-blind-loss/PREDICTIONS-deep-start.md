# Predictions: deep start (written 23 Dec 2026, before the run)

**Claim.** A ReLU network with He Gaussian weights and no bias has `mean(output^2) * d_in / |x|^2 = 2` at every depth (the theorem of `DeepStart.lean`).

**Prediction and threshold.** For depths 0 to 6, width 32, input width 4, 100,000 draws of the weights: every ratio within 5% of 2. Control: weight variance `1 / width` instead of `2 / width`: the ratio at depth 4 is below 0.25.

**Stop rule.** One run, one seed, on the processor. The threshold is not changed after the run.
