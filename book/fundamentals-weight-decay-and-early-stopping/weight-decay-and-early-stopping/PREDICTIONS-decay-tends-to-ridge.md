# Predictions: decay tends to ridge (written 23 Dec 2026, before the run)

**Claim.** Descent with decay tends to the ridge fit from any start, and the kept share lies between half of and all of `min(strength / decay, 1)` (`DecayAndSpare.lean`).

**Prediction and threshold.** 20 random problems (30 weights, 8 equations, so there are directions of strength zero), rate `1.9 / (||A||^2 + decay)`: the distance to the ridge fit falls below 1e-8 of its start within 100,000 steps. Kept share: 1,000 ratios between 1e-3 and 1e3 all inside the two bounds.

**Stop rule.** One run, one seed, on the processor. The threshold is not changed after the run.
