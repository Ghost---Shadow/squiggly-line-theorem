# Predictions for the notebook `spectral_bias.ipynb`

Written on 22 Dec 2026, before the notebook was written or run. This file is not edited after
the run. A prediction that fails is reported as failed on the page.

The proofs are in [`StoppingTime.lean`](StoppingTime.lean), [`Optimisers.lean`](Optimisers.lean),
[`SpectralBias.lean`](../../connection-to-double-descent/double-descent-as-the-travel-peak/SpectralBias.lean)
and [`KernelSpectrum.lean`](../strong-directions-first/KernelSpectrum.lean). Words: the
**strength** of a direction is its eigenvalue of the kernel; its **rate** is
`learning_rate × strength`; the **share left** is the part of the error along the direction
that is still there.

## Checks of proved formulas

Each compares a number measured from gradient descent on a least-squares model (float64) with
the formula. The model: 40 labels, 60 features, a kernel with chosen strengths.

| | Claim | Tolerance |
|---|---|---|
| C1 | After `t` steps the error along each direction of the kernel is `(1 − rate)^t` times its start, for 6 strengths and `t` up to 300 | relative gap at most 1e-9 |
| C2 | The share left is between `1 − t × rate` and `exp(−t × rate)` at every step, and a direction of strength zero keeps all its error | no violation; exactly 1 to 1e-12 |
| C3 | A stronger direction has a smaller share left at every step | no violation |
| C4 | Early stopping: for a signal rate of 0.5, a noise rate of 0.001 and every stopping step `t` up to 200, the noise fitted is at most `t × noise rate`, and the error at new inputs (squared signal left plus squared noise fitted, measured from the trained weights) is at most `signal² × exp(−t × signal rate)² + noise² × (t × noise rate)²` | no violation |
| C5 | Half-time: for 8 rates from 0.001 to 0.5, the first step with share left at most a half is between `1 / (2 × rate)` and `log 2 / rate + 1` | no violation |
| C6 | The weak direction while the strong one is learned: for strength ratios 10, 100, 1 000 and every step with `t × strong rate ≤ 5`, the weak share left is at least `1 − 5 × weak rate / strong rate` | no violation |
| C7 | Three clocks with rates 1, 1/2 and 1/10 and squared amounts one: the error at new inputs, measured from gradient descent, is 2 at step 0, 1.06 at step 1, about 1.31 at step 4 and about 1.0002 at step 40 | at most 1e-9 against the closed form |
| C8 | A schedule: with a step size that changes every step, the error along a direction is the product of the factors `1 − η_t × strength`; it never grows while every `η_t × strength` is between 0 and 2, and it grows when one is above 2 | 1e-9; no violation; grows |
| C9 | The condition number: with strengths between `m` and `M` and the step `2 / (m + M)`, every direction shrinks by at least `(M − m) / (M + m)` per step and the weakest by exactly that, for `M / m` in 2, 10, 100 | at most 1e-9 |
| C10 | Momentum: at `η × strength = 2 × (1 + β)` an error that flips sign every step keeps its size, for `β` in 0, 0.5, 0.9; just below it shrinks and just above it grows | 1e-9; shrinks; grows |
| C11 | The average of one step by each of 5 clients, weighted by their shares of the data, is one step on all the data; and the mean over the examples of a step on one example is the full step | at most 1e-10 |
| C12 | The Fourier model on 64 evenly spaced inputs with coefficient sizes `a_k = 1 / k`: the sampled wave of frequency `m` is only stretched by the kernel, with strength `N / 2 × a_m²`, for `m` from 1 to 20 | relative gap at most 1e-9 |

## Hypotheses

These can fail. One seed each unless said.

| | Prediction | Stop rule |
|---|---|---|
| P1 | A network learns the low frequency first. A ReLU network of 1, 256, 256, 1 units, Adam at 0.001, full batch, 256 inputs evenly spaced on `[−1, 1]`, target `sin(π x) + sin(8 π x)`. Project the error onto the two waves at every step. The low-frequency part falls to 10% of its start at least 5 times sooner (in steps) than the high-frequency part. | 20 000 steps; a part that has not reached 10% by then counts as 20 000 |
| P2 | Early stopping beats training to the end near the threshold. A least-squares model with 40 labels and 60 features, strengths falling as `1 / k²`, signal in the 3 strongest directions, label noise of variance 0.25, gradient descent to step 100 000. The lowest error at new inputs over the stopping steps is under 0.5 times the error at the last step, averaged over 50 draws of the noise. | 50 draws |
| P3 | The best stopping step is set by the noise. In the setting of P2, with the noise variance in 0.01, 0.0625, 0.25, 1, the best stopping step (median over 50 draws) goes down as the noise goes up, at every step of the four. | 50 draws |
| P4 | Test error goes down, up and down again in a model that was not built for it. Random features: 40 labels, strengths in three groups (3 at 1, 20 at 0.03, 17 at 0.001), the signal half in the first group and half in the third, noise of variance 0.25 in all directions. The mean error at new inputs over 50 draws has a local minimum, then a local maximum at least 5% above it, then ends at least 5% below that maximum. | 50 draws, 200 000 steps |
| P5 | A weak direction is learned late and suddenly on a log clock. In a least-squares model with a strong group (strength 1) that carries 95% of the training labels' energy and one weak direction (strength 0.001) that carries the part that matters at new inputs: the training loss is under 10% of its start before step 10, and the error at new inputs is still above 90% of its start at step 100 and under 10% by step 5 000 (learning rate 1). | one run |

Also reported, with no prediction: for the network of P1, the step at which each of the two
parts reaches 50% and 10%.
