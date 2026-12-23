# Predictions: layers of norm g (written 23 Dec 2026, before the run)

**Claim.** A stack of layers of spectral norm at most `g` grows the gradient by at most `g^depth` (`Depth.lean`).

**Prediction and threshold.** 200 random stacks of depth 1 to 20 (width 16, each matrix scaled to norm g = 1.2, random ReLU gates): no gradient ratio above `g^depth * (1 + 1e-9)`. Control: matrices scaled to norm 1.5 break the bound of g = 1.2 in at least one stack.

**Stop rule.** One run, one seed, on the processor. The threshold is not changed after the run.
