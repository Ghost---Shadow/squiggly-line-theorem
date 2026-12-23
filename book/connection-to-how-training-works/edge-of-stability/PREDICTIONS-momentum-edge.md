# Predictions: momentum edge (written 23 Dec 2026, before the run)

**Claim.** With momentum and a rate under the edge `2 (1 + beta)` every state tends to zero, and over `learning_rate * label = 1` the balanced step swaps two points (`UnderAndOver.lean`).

**Prediction and threshold.** For beta in {0, 0.5, 0.9} at rate 0.99 of the edge, the state after 4,000 steps is below 1e-6 of its start. Control: at 1.01 of the edge it is above its start. For 100 values of `learning_rate * label` in (1, 2) one step swaps the two points to within 1e-12.

**Stop rule.** One run, one seed, on the processor. The threshold is not changed after the run.
