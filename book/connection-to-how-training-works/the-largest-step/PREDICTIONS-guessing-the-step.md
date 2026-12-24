# Predictions: can the theory guess the largest learning rate of a small ReLU network?

Written on 24 Dec 2026, before any run of `guessing_the_step.ipynb`. This file is not edited after the run. The plan
and the decision rule are those of the section "TODO: can the theory guess the hyperparameters" of
[`proposal-20261117.md`](../../proposals/proposal-20261117.md), set on 17 Nov 2026.

**The guess.** `2 / lambda_max`, where `lambda_max` is the largest eigenvalue of `J @ J.T / count` at the start: `J` has one
row per training example, the slopes of the output in every weight, and the loss is half the mean squared error. For a
model linear in its weights this is exactly the edge (`stable_exactly_below_two_over_strength`). No network here is linear.

**The measurement.** Full-batch plain gradient descent for 500 steps on 64 examples, on the CPU. A run **diverges** when
its loss is not finite or passes 1 000 times the starting loss at any step. The measured threshold is the largest rate
that does not diverge, by 14 rounds of bisection on a log scale between 0.01 and 1 000 times the guess.
The ratio is measured over guessed.

**Settings.** Dense ReLU: widths 16, 64, 256; hidden layers 1, 2, 4; seeds 0, 1, 2 (27 settings). Small transformer
(softmax attention and a ReLU block, mean over positions, one output): sizes 16, 32, 64; blocks 1, 2; seeds 0, 1, 2
(18 settings), plain gradient descent, then Adam.

**Decision rule.** A case succeeds if the ratio lies between 0.5 and 2 in at least 90 percent of its settings, and the
median ratio of the widest setting over that of the narrowest, and of the deepest over that of the shallowest, is
between 1/1.5 and 1.5. A failed case goes on the wishlist. The rule is not patched after the run.

**Expected.** G1, dense: fails, with ratios above 2 in some settings (runs above the edge come back), and no ratio
below 0.5. G2, transformer with plain gradient descent: fails. G3, transformer with Adam: fails, since the theory has no
rule for Adam. Reported with no verdict: the ratio of `lambda_max` after 10 steps at rate `1 / lambda_max` to the start's.

## A cut made before any result

The first runs did not finish inside the time allowed and produced no output, so nothing had been seen when this was
written. To fit one run of five minutes: seed 0 only (9 dense settings and 6 transformer settings), 10 rounds of
bisection instead of 14, and float32. The guesses G1 to G3 and the decision rule are unchanged.
