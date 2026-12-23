# Predictions for the audit of the sine model (written before the run, 23 Dec 2026)

The notebook `sine_model_audit.ipynb` has one numerical check for every theorem of the audit table that
no other notebook names. Each check draws its own parameters at random (seeded; one seed per check) and
evaluates the statement of the theorem.

**Prediction.** Every check passes.

**Rules, fixed before the run.**

- An identity holds if both sides differ by at most `1e-7` (relative to `1 + size`).
- An inequality holds if it is violated by at most `1e-7`.
- A distance to a curve is found on a grid and then refined, so a lower bound on it may be read with the
  same slack.
- A statement "there is an input, a reach or a warp" is checked by finding one by search. A search that
  finds none is a failed check.
- A statement about a limit is checked only as a trend at large values: the gap at the largest value
  tried is below the threshold written in the check. This is weaker than the theorem and the table says
  so.
- A check that fails is reported as failed. No tolerance is changed after the run.

A check is a test of the statement at a few random instances. It is not a proof, and the Lean proof is
what shows the theorem.
