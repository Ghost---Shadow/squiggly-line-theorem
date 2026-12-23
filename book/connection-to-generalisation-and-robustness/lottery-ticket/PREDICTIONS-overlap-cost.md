# Predictions: overlap cost (written 23 Dec 2026, before the run)

**Claim.** `H_qq * (H^-1)_qq >= 1`, and with equal strengths training from zero keeps the order of the sizes (`Overlap.lean`).

**Prediction and threshold.** 1,000 random positive definite Hessians of size 12: the smallest product is at least 1 - 1e-12. Order: 20 weights of equal strength, 200 steps: the ranking of the sizes equals the ranking of the best sizes at every step. Control: unequal strengths break the ranking at some step.

**Stop rule.** One run, one seed, on the processor. The threshold is not changed after the run.
