# Predictions for the notebook `junk_features.ipynb`

Written on 22 Dec 2026, before the notebook was written or run. This file is not edited after
the run. A prediction that fails is reported as failed on the page.

The proofs are in [`JunkFeatures.lean`](JunkFeatures.lean) and
[`BenignOverfitting.lean`](../../fundamentals-bias-and-variance/bias-variance/BenignOverfitting.lean).
Words: **junk** features are features that have nothing to do with the labels; the **damage**
is the mean square, over new inputs, of what the fitted noise adds to the answer; the **junk
count** `D` is the number of junk features; `n` is the number of training points.

## Checks of proved formulas

| | Claim | Tolerance |
|---|---|---|
| C1 | A kernel with a floor: for 1 000 random positive definite matrices of size 50 (a strong part plus uneven junk), with `floor` the smallest eigenvalue, the weights that fit a random noise vector have length at most `|noise| / floor`, and the damage at a random overlap is at most `|overlap| × |noise| / floor`. With the noise and the overlap along the weakest direction, the two sides are equal. | no violation; equal to 1e-9 |
| C2 | Noise of variance 0.25 in 50 entries, 200 000 draws: the mean square along each of 5 random directions of length one is the variance. | within 2% |
| C3 | The same noise in the directions of a kernel with 3 strong directions out of 50: the share of the squared noise in the 3 strong directions, averaged over 20 000 draws, is `3 / 50`. | within 5% |
| C4 | The junk of a new input against the junk of a training input, for `D` in 50, 200, 800, 3200, with variance `1 / D` and the training junk scaled to squared length 1: the mean square of the overlap over 20 000 draws is `variance × squared length`, and over the squared junk strength it is `1 / D`. | within 3% |

## Hypotheses

These can fail. Setting: `n = 50` training points, labels that are pure Gaussian noise of
variance 1 unless said otherwise, `D` junk features with independent Gaussian entries, the fit
with the smallest weights that fits every label exactly (`numpy.linalg.pinv`), the damage
measured on 2 000 new inputs and averaged over 200 draws of the training set.

| | Prediction | Stop rule |
|---|---|---|
| P1 | With many junk features the damage is `n / (D − n − 1)` (the textbook value for Gaussian features, **recollected**): for `D` in 100, 200, 400, 800, 1600, 3200 the measured damage is within 15% of it, and it falls at every step. | 200 draws |
| P2 | Near `D = n` it is the opposite: the damage at `D = 55` is more than 10 times the damage at `D = 200`. | 200 draws |
| P3 | The signal is kept. Add one signal feature of squared length 100 over the training set, labels equal to that feature plus noise, junk of total strength 1 (variance `1 / D`). For `D` in 200, 800, 3200 the slope of the fitted answers against the true signal over the new inputs is above 0.95. | 200 draws |
| P4 | Uneven junk does more damage than even junk of the same total strength, and less than five times as much: with the variances of the junk features drawn from a lognormal of sigma 1 and scaled to the same total, the damage at `D = 800` is between 1.5 and 5 times the damage with even junk. | 200 draws |
| P5 | Junk that is related between nearby inputs is not harmless. Inputs in one dimension, uniform on `[−1, 1]`, and `D = 3200` random ReLU features `relu(a × x + b)` with `a` and `b` standard Gaussian in place of Gaussian junk: the damage is above 0.2, where Gaussian junk of the same count gives about 0.016. | 200 draws |

Also reported, with no prediction: the damage for random ReLU features of inputs in 20
dimensions (uniform on the sphere), for the same counts.
