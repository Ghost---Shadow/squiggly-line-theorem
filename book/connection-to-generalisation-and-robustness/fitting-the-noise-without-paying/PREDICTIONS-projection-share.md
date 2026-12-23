# Predictions: projection share (written 23 Dec 2026, before the run)

**Claim.** A projection of rank `D` keeps the share `D / n` of even noise (`Shares.lean`).

**Prediction and threshold.** n = 50, D from 1 to 50, 20,000 draws of Gaussian noise: every mean kept share within 0.01 of `D / n`. Control: noise ten times larger along the first coordinate, projected on the first D coordinates, misses `D / n` by more than 0.1 at some D.

**Stop rule.** One run, one seed, on the processor. The threshold is not changed after the run.
