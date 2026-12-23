# Predictions for the follow-ups of a denoiser that runs heat backwards

Written on 23 Dec 2026, before the notebooks `heat_followups_decay_depth.ipynb` and
`heat_followups_copying.ipynb` were run. It is not edited after the run. A hypothesis that
fails is reported as failed, and no threshold is changed. "Excess" means the denoising loss
minus the loss of the ideal denoiser on the same noisy inputs.

## D. Weight decay on the last layer only (follows the failed P3)

The setting of P3 of `PREDICTIONS-linear-denoiser.md`: the same 8 points, tanh network, noise 0.5,
4 000 steps of SGD at rate 0.05, the same matched noise. Decay 0, 0.003, 0.01, 0.03 on the weights
and bias of the last layer only. Five seeds (0 to 4), medians over seeds.

- **D1.** (The criterion of P3.) The median matched noise does not fall from a decay to the next,
  and at 0.03 it is at least 1.2 times the matched noise at 0.
- **D2.** The same criterion with the decay on every layer, as in P3, five seeds: it fails again.

## E. Depth and normalisation, points in many dimensions

64 training points drawn from the standard bell curve in 16 dimensions (seed 0). ReLU networks
read the noisy point, one noise level per run: 0.7, 1, 1.5. One hidden layer of 512 units against
three hidden layers with the width chosen to give about the same number of parameters. Adam at
0.001, 6 000 steps, batch 1 024, three seeds, medians of the excess on 100 000 fresh inputs.

- **E1.** At every noise level the excess of three layers is below that of one layer.
- **E2.** At one noise level or more the excess of one layer is at least 2 times that of three.
- **E3.** Layer normalisation before each ReLU of the three-layer network changes the excess by at
  most a factor of 1.5 either way, at every noise level.

## F. `sin(12x)` with more training points and seeds (follows the failed P2c)

The setting of P2 of `PREDICTIONS-heat-backwards.md` (the network, training and sampler), with 64
and 1 024 training points, seeds 0, 1 and 2.

- **F1.** (The criterion of P2c.) At 64 points the median over seeds of the ratio of the median
  distance to the line, `sin(12x)` over `sin(3x)`, is at least 3.
- **F2.** At 1 024 points the median over seeds of the median vertical error of the `sin(12x)`
  samples is below 0.1 (it was 0.48 at 64 points).

## G. A network trained until it copies

Training sets of 8, 16, 32 and 64 points `(x, sin(3x))`, evenly spaced, the network and sampler
of P2, 30 000 steps, seeds 0, 1 and 2. A network copies if at least 90% of its samples are within
0.05 of a training point.

- **G1.** At 8 points the median share over seeds is at least 0.9.
- **G2.** The median share does not rise from 8 points to 16, to 32, to 64.

## H. The order of learning

The network and training of P1 (two points, three layers of 128 units), five seeds. The slope half
way is recorded every 100 steps at the noise levels 2, 1, 0.5, 0.2, 0.1. `t(σ)` is the first
recorded step from which the slope stays within 20% of its value at step 20 000.

- **H1.** The median of `t(σ)` over seeds does not fall as `σ` falls from 2 to 0.1.
- **H2.** The median `t(0.1)` is at least 3 times the median `t(2)`.

## G3. Longer training (added on 23 Dec 2026, after G1 failed and before this run)

G1 failed: at 8 points and 30 000 steps the median share was 0.655. This run uses the same 8 points,
network, batch and sampler with 90 000 steps, seeds 0, 1 and 2, and also 30 000 steps for comparison.
The threshold for "copies" stays at 0.9.

- **G3.** With 90 000 steps the median share over seeds is at least 0.9.

Reported with no prediction: the denoising loss of both networks on fresh points of the line
`(x, sin(3x))`, `x` uniform on `[-π, π]`, at the noise levels 0.05, 0.1 and 0.2.
