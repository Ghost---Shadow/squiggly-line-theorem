# Predictions for `linear_denoiser.ipynb`

Written on 22 Dec 2026, before the notebook was written or run. This file is not edited after the run. What came
out is in the page [A denoiser that runs heat backwards](README.md) and in `linear_denoiser_results.json`.

The proofs are in [`LinearDenoiser.lean`](LinearDenoiser.lean): a denoiser that multiplies the noisy point by one
number, the gain, in each direction. The checks C1 to C10 measure each proved formula on numbers; each has a control
that must fail. The hypotheses P1 to P4 are about fits on few points and about small networks, are not proved, and can
fail.

Words: `spread` is the mean square of the clean points in a direction, `noise` the standard deviation of the kicks,
`loss(gain) = (gain − 1)² × spread + gain² × noise²`, `best_gain = spread / (spread + noise²)`,
`sharpness = 2 × (spread + noise²)`. float64 for C1 to C10. One seed (0) unless a line says otherwise.

## Checks of the proved formulas

**C1. The loss is a parabola in the gain.** 1 000 draws: 200 clean points (standard normal times a random scale in
`[0.2, 3]`), 200 kicks (standard normal times a random noise in `[0.1, 3]`) with their part along the clean points
removed, so that the cross term is zero, a random gain in `[−1, 2]`. The mean squared error of `gain × (clean + kick)`
against `clean` equals `loss(gain)` with the sample spread and the sample mean square of the kicks (relative gap under
1e-10). Control: with the kicks left as drawn (correlated by chance) the formula is off by more than 1e-6 (relative) in
at least 95% of the draws.

**C2. The best gain and the completed square.** 1 000 draws of spread in `[0.05, 10]`, noise in `[0.1, 3]` and a gain.
`loss(gain) = spread × noise² / (spread + noise²) + (spread + noise²) × (gain − best_gain)²` (relative gap under 1e-12);
a numerical minimisation of the loss (`scipy.optimize.minimize_scalar`) returns `best_gain` to 1e-6; `best_gain` is at
least 0 and below 1 in every draw. Control: the gain `spread / noise²` (which can exceed 1) has a strictly higher loss
than `best_gain` in every draw.

**C3. A step, many steps, and the edge of stability.** 1 000 draws of spread, noise, a start gain and a learning rate
with `learning_rate × sharpness` in `[0.05, 1.95]`. After one step and after 50 steps of gradient descent the gap to
the best gain is `factor` and `factor ^ 50` times the start gap, `factor = 1 − learning_rate × sharpness` (relative gap
under 1e-9). With `learning_rate × sharpness = 1.9` the gap after 200 steps is under 1e-6 of the start gap, and with
`2.1` it is over 1e6 times the start gap, in every draw. Control: with the factor `1 − learning_rate × spread` (the
noise left out) the one-step formula is off by more than 1e-6 (relative) in at least 95% of the draws.

**C4. More noise is nearer and faster; strong directions first; noise evens the clocks.** 1 000 draws of a spread,
two noises, a learning rate, and a second, smaller spread. With more noise the best gain is smaller and the factor is
smaller. The direction with more spread has the smaller factor. `sharpness(strong) / sharpness(weak)` is below
`strong / weak`. All in every draw. Also by running gradient descent from a gain of 0 with `learning_rate = 0.01`: the
number of steps until the gap is under 1% of the best gain is no larger with the larger noise, in every draw (the
factor is kept positive by the draw: `learning_rate × sharpness < 1`). Control: the same count of steps against the
spread at a fixed noise is not constant (it changes in at least 95% of the draws).

**C5. Weight decay is more noise.** 1 000 draws of spread, noise, decay in `[0, 5]` and a gain. The loss plus
`decay × gain²` equals the loss at the noise `√(noise² + decay)` (relative gap under 1e-12), and the minimiser of the
loss with decay, found numerically, is `spread / (spread + noise² + decay)` to 1e-6. Control: the loss at the noise
`noise + decay` is off by more than 1e-6 (relative) in at least 95% of the draws.

**C6. Pruning a direction.** 1 000 draws: `loss(0) − loss(best_gain)` equals `best_gain × spread` (relative gap under
1e-12) and is at most `spread² / noise²`. Control: the claim "pruning costs nothing"
(a cost under 1e-6 of the spread) is false in at least 95% of the draws.

**C7. Two noise levels and one gain.** 1 000 draws of a spread and two noises. The mean of the two losses equals the
loss at the noise `√((noise₁² + noise₂²) / 2)` (relative gap under 1e-12); the gain that minimises the mean of the two
losses, found numerically, is `spread / (spread + (noise₁² + noise₂²) / 2)` to 1e-6; and the loss at the first noise,
at the best gain of the second, exceeds its lowest value by `(spread + noise₁²) × (best₂ − best₁)²` (relative gap under
1e-9). Control: the shared gain `spread / (spread + ((noise₁ + noise₂) / 2)²)` (the mean of the noises, not of their
squares) has a strictly higher mean loss whenever the two noises differ by more than 0.1.

**C8. A skip connection.** 1 000 draws: the trip from zero to the best model is `spread / (spread + noise²)` without a
skip and `noise² / (spread + noise²)` with one; they add to 1; the skip is the shorter trip exactly when
`noise² < spread`. Also by running: 100 steps of gradient descent with `learning_rate × sharpness = 0.02` from a start
at zero, on the gain and on the residual gain; the one with the shorter trip has the lower loss after the 100 steps in
every draw where the two trips differ by more than 0.05. Control: at `noise² = spread` exactly the two losses after 100
steps agree to 1e-9.

**C9. Less noise is flatter and farther; the same steps under another scale.** 1 000 draws: with less noise the
sharpness is smaller and the best gain larger. For a scale in `±[0.2, 5]`: 50 steps of gradient descent on the weight
of `gain = scale × weight` with the learning rate divided by `scale²` give the same gains as 50 steps on the gain
(largest gap under 1e-9). Control: with the learning rate not divided the gains differ by more than 1e-6 in at least
95% of the draws with `|scale|` not within 0.05 of 1.

**C10. A bell with noise is a wider bell, and for a bell the ideal denoiser is the linear one.** (a) 200 000 clean
points from a bell of variance 1.5 plus kicks from a bell of variance 0.64: the variance of the sum is within 1% of
2.14, and a Kolmogorov-Smirnov test against the bell of variance 2.14 has a p-value above 0.01. (b) For 1 000 draws of
spread, noise and input: the input plus `noise²` times a centred difference (step 1e-5) of the logarithm of the bell of
variance `spread + noise²` equals `best_gain × input` to 1e-6 (relative to `|input| + 1`). (c) For the 200 000 points
of (a), the mean of the clean point in each of 40 equal-count bins of the noisy point lies within 0.03 of
`best_gain × (mean of the bin)`. Control for (c): for clean points that are −1 or 1 with equal chance and the same
kicks, the bin means are further than 0.03 from the best straight line through them in at least 10 of the 40 bins
(the ideal denoiser there is a tanh, `HeatBackwards.lean`).

## Hypotheses

**P1. Noise puts a floor under every strength, so the fitted linear denoiser has no double descent peak.** Clean
points in 40 dimensions, standard normal. Noise 0.1. A linear denoiser is a 40 × 40 matrix. For
`n = 5, 10, 15, ..., 200` training points and 20 repeats (new points each time):
- **one kick per point**: the matrix with the smallest weights that minimises the squared error from the `n` noisy
  points to their clean points (`numpy.linalg.lstsq`);
- **all kicks**: the matrix that minimises the same error averaged over every possible kick,
  `S (S + noise² I)⁻¹` with `S` the mean of `x xᵀ` over the `n` clean points.
The test loss is the mean squared error on 5 000 new noisy points, per dimension. Curves are medians over the 20
repeats. P1 holds if all of: (a) for one kick per point, the largest median test loss is at an `n` between 30 and 50
and is at least 3 times the median test loss at `n = 200`; (b) for all kicks, the median test loss at `n = 40` is
under 1.5 times the median test loss at `n = 200`; (c) for all kicks, the largest singular value of the matrix is below
1 in every repeat at every `n`.

**P2. A network learns a noisier denoising task in fewer steps.** Training set: 8 points on a line, evenly spaced
from −1.75 to 1.75. A tanh network 1-64-64-1, default PyTorch start (seed 0), plain
gradient descent (`torch.optim.SGD`, no momentum) on a fresh batch of 4 096 noisy points per step (each a random training point plus a kick),
`lr = 0.05`, 4 000 steps, at each of the noises 0.25, 0.5, 1 and 2. Every 20 steps the loss is measured on a fixed
set of 20 000 noisy points and compared with the loss of the ideal denoiser (the weighted mean of the training
points, `HeatBackwards.lean`) on the same set. The step count is the first measurement at which the loss is within
10% of the ideal loss (4 000 if never). P2 holds if the step count does not rise from any noise to the next larger
one, and the count at the noise 2 is at most half the count at the noise 0.25.

**P3. In a network, weight decay acts like more noise.** Same training set and network. Noise 0.5, 4 000 steps as in
P2, with weight decay 0, 0.003, 0.01 and 0.03 (the `weight_decay` of `torch.optim.SGD`). For each trained network,
find the noise in a grid of 200 values from 0.2 to 3 (evenly spaced in the logarithm) at which the ideal denoiser is
closest to the network (mean squared difference over 2 000 inputs evenly spaced in `[−3, 3]`). P3 holds if that
matched noise does not fall from any decay to the next larger one, and at the decay 0.03 it is at least 1.2 times the
matched noise at the decay 0.

**P4. A skip helps at low noise and hurts at high noise, early in training.** Same training set. Two networks from
the same start: the plain one, and one whose output is the input plus the network. Plain gradient descent as in P2,
`lr = 0.02`, for 200 steps only. At the noise 0.1 the network with the skip has the lower loss on the fixed set after
the 200 steps, and at the noise 3 the plain network has the lower loss. P4 holds if both do. (The spread of the
training set is 1.31, so 0.1² is far below it and 3² far above.)

Reported with no prediction: for P2, the whole loss curves; for P3, the mean squared difference at the matched noise;
for P4, the two losses every 20 steps at both noises and the same two runs at the noise 1.14 (where `noise²` is about
the spread).

## What is printed

For each check: the measured gap, pass or fail, and what its control did. For each hypothesis: its numbers and `held`,
`failed` or `not testable`. Nothing else is concluded in the notebook.
