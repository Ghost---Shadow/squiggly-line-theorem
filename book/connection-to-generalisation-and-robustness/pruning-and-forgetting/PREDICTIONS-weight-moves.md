# Predictions: weight moves (written 23 Dec 2026, before the run)

**Claim.** With `learning_rate * ||A||^2 <= 1`, gradient descent on a linear model is never farther from the start than the nearest fit, at any step (`Moves.lean`).

**Prediction and threshold.** 200 random problems (5 equations, 20 weights), 400 steps: the largest `distance / travel` is at most 1 + 1e-9. Control: `learning_rate * ||A||^2 = 1.9` gives a ratio above 1 in at least one problem.

**Stop rule.** One run, one seed, on the processor. The threshold is not changed after the run.
