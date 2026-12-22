# Predictions for `forgetting_remedies.ipynb`

Written on 22 Dec 2026, before the notebook was written or run. This file is not edited after the run. What came
out is in the chapter [Pruning and forgetting](README.md) and in `forgetting_remedies_results.json`.

The proofs are in [`ForgettingRemedies.lean`](ForgettingRemedies.lean). They are about a model that is linear in its
weights. The checks C1 to C8 measure each proved formula on numbers; each has a control that must fail. The hypotheses P1
to P3 are not proved and can fail.

Losses in the linear model are `0.5 × ‖labels − features @ weights‖²`. float64 everywhere. One seed (0) unless a line
says otherwise.

## The linear setting (C1, C2, C4)

60 weights. The old task has 15 examples: `OLD` is a 15 × 60 matrix of standard normal numbers divided by `√60`. The
new task has 10 examples: `NEW = G + 0.5 × R @ OLD`, where `G` is 10 × 60 standard normal divided by `√60` and `R` is
10 × 15 standard normal divided by `√15`, so the two tasks overlap. Labels are standard normal.

## Checks of the proved formulas

**C1. A move the old features cannot see forgets nothing.** 1 000 draws of weights and of a move (standard normal).
Project the move: `move − pinv(OLD) @ OLD @ move`. The old errors after the projected move equal the old errors before,
with a gap under 1e-9 of the size of the old errors. Control: the move without the projection changes the old errors by
more than 1e-3 of their size in at least 99% of the draws.

**C2. A replay step.** 1 000 draws of weights and of a learning rate in `[0.01, 1]`. After one gradient step on the sum
of the two losses, the old errors equal
`old_error − lr × (OLD @ OLD.T) @ old_error − lr × (OLD @ NEW.T) @ new_error`, with a relative gap under 1e-9. Control:
the formula without the middle term is off by more than 1e-3 (relative) in at least 99% of the draws.

**C3. The old loss is its lowest value plus a penalty on the move.** An old task with more examples than weights, so
that its lowest loss is not zero: 80 examples, 60 weights, features standard normal divided by `√60`, labels standard
normal. `best` is the least-squares solution. For 1 000 draws of weights,
`‖labels − F @ w‖² = ‖labels − F @ best‖² + ‖F @ (w − best)‖²` with a relative gap under 1e-9. Control: with `best`
moved by 0.1 along a random unit direction the relative gap is over 1e-6 in at least 99% of the draws.

**C4. A step with the penalty is a replay step.** The linear setting, started at a fit of the old task (`best`, the
least-norm fit). 200 gradient steps with `lr = 0.2` on (i) the new loss plus the old loss, which needs the old data,
and (ii) the new loss plus `0.5 × (w − best) @ (OLD.T @ OLD) @ (w − best)`, which needs only the matrix `OLD.T @ OLD`
and `best`. The weights of the two runs agree at every step, with a gap under 1e-9 of the size of the weights. Control:
with the matrix replaced by `trace(OLD.T @ OLD) / 60` times the identity (a plain pull towards `best`) the weights
differ by more than 1e-3 (relative) at step 200. Reported with no prediction: the same run with only the diagonal of
`OLD.T @ OLD`, which is what elastic weight consolidation keeps; and the plain run with no remedy.

**C5. Fitting one new input changes an old output by the similarity ratio.** 10 000 draws: a dimension from 2 to 50, an
old and a new feature vector (standard normal, each times its own scale drawn from `[0.5, 2]`), a new error (standard
normal). The move `(new_error / ‖new‖²) × new` changes the new output by `new_error` and the old output by
`(old · new) / ‖new‖² × new_error`, both with a gap under 1e-9 (relative, or absolute where the value is under 1e-6).
Control: with `‖old‖²` in the denominator the second formula is off by more than 1e-3 (relative) in at least 90% of the
draws.

**C6. No move that fits the new input is shorter.** The 10 000 draws of C5. Another move: the nearest move plus a
random vector with its part along `new` removed. It changes the new output by `new_error` (gap under 1e-9), and its
length is at least the length of the nearest move (allowance 1e-12 relative) in every draw. Control: 0.9 times the
nearest move is shorter and misses the new output by 10% of `new_error`.

**C7. Inputs at right angles forget nothing.** The 10 000 draws of C5 with the part of `new` along `old` removed. The
old output changes by less than 1e-9 times `|new_error| × ‖old‖ / ‖new‖` in every draw. Control: before the removal it
changes by more than 1e-6 times that in at least 99% of the draws.

**C8. The example of the page.** Two weights. Old feature `(1, 0)`, old label 1. New feature `(1, 1)`, new label 3.
Start at `(1, 0)`, which fits the old task. Gradient descent with `lr = 0.1` for 2 000 steps, three ways:
- on the new loss alone it ends at `(2, 1)`: the old output is 2, the old error is −1, the move has length `√2`;
- on the new loss with each step projected onto moves the old feature cannot see it ends at `(1, 2)`: the old error
  is 0, the move has length 2;
- on the sum of the two losses it ends at `(1, 2)`.
Each end point is within 1e-9 of the stated one. The similarity ratio is `1 / 2` and the new error is 2, so the
forgetting of the first run is `1 / 2 × 2 = 1` in size. Control: the first run does not end within 0.5 of `(1, 2)`.

## Hypotheses

**P1. More parameters cut forgetting only when they make the two inputs less alike.** The proved statement is that the
forgetting from fitting one new input is the similarity ratio `(old · new) / ‖new‖²` of the two feature vectors. Two
ways to add parameters:

(a) A wider layer of random ReLU features with no bias, `features(x) = relu(W @ x) / √width`, `W` standard normal,
inputs of length 1 in 20 dimensions, widths 16, 64, 256, 1 024 and 4 096, 200 draws of `W` per width. For two inputs
at a right angle the ratio of the limit of infinite width is `1 / π = 0.3183`, and for two inputs with cosine 0.9 it
is `(sin θ + (π − θ) cos θ) / π = 0.9095` with `θ = arccos 0.9` (the arc-cosine kernel of Cho and Saul 2009).
Prediction: the mean ratio is within 25% of the limit at every width and within 5% at width 4 096, for both pairs; and
the spread over draws (standard deviation) at width 4 096 is at most 0.25 of the spread at width 64. So widening does
not send the ratio to zero.

(b) More independent directions in the input: `features(x) = x` in dimension 16, 64, 256, 1 024 and 4 096, the old and
the new input independent standard normal vectors, 2 000 pairs per dimension. Prediction: the mean of `|ratio|` times
`√dimension` is between 0.6 and 1.0 at every dimension (the value for large dimensions is `√(2 / π) = 0.798`), so the
mean of `|ratio|` at 4 096 is under 0.1 of its value at 16.

P1 holds if every part holds.

**The network of P2 and P3.** MNIST, read from the copy already in the repository
(`book/connection-to-exotic-hardware-light-and-rubber/polarizers/data`, no download). Task A: the first 10 000 training
images. Task B: the same images with their 784 pixels permuted by one fixed permutation (seed 0). Test sets: the 10 000
test images, plain for A and permuted for B. A ReLU network 784-width-width-10 with the default PyTorch start, plain
stochastic gradient descent, `lr = 0.05`, batch size 64, cross-entropy, 5 epochs on A and then 5 epochs on B. Seed 0.
"Forgetting" is the accuracy on A's test set after A minus the same after B, in points of accuracy.

**P2. A wider network still forgets.** Widths 32, 128, 512 and 2 048. By P1 (a) a wider layer does not make two inputs
less alike, so the prediction is that width does not cure forgetting: the forgetting at width 2 048 is at least half of
the forgetting at width 32. Testable only if the forgetting at width 32 is at least 5 points. Mirzadeh et al. (2022)
report that wide networks forget less, so this can fail; if the forgetting at 2 048 is under half of that at 32 it
failed.

**P3. Each of the three remedies cuts the forgetting at least by half.** Width 256. Four runs of task B from the same
weights after task A:
- plain: as above;
- replay: each step uses a batch of 64 images of B and a batch of 64 drawn from 1 000 stored training images of A, and
  the loss is the sum of the two mean losses;
- penalty (elastic weight consolidation): the loss on B plus `strength / 2 × Σ F × (w − w_A)²`, where `F` is the mean
  over 1 000 training images of A of the squared slope of the log-probability of the true label, for the strengths 100,
  1 000 and 10 000. All three are reported. The one judged is the one with the highest sum of the two accuracies on a
  validation set (the training images 10 000 to 11 999, plain for A and permuted for B);
- projection (orthogonal gradient descent): the slopes of the logit of the true label at 200 training images of A are
  stored and made orthonormal, and every step on B has its parts along them removed.

Prediction: for each of the three remedies the forgetting is at most half of the plain run's, and the accuracy on B's
test set is within 5 points of the plain run's. Testable only if the plain forgetting is at least 5 points. P3 holds if
all three remedies pass; each is printed.

Reported with no prediction: the distance the weights moved during task B in each run.

## What is printed

For each check: the measured gap, pass or fail, and that its control failed as it should. For each hypothesis: each part
with its numbers and `held`, `failed` or `not testable`. Nothing else is concluded in the notebook.
