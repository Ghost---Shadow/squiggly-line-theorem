# Predictions for flat minima, written before the run

Written on 22 Dec 2026, before [`flat_minima.ipynb`](flat_minima.ipynb) existed. This
file is not edited after the run. The results are in the notebook and on the page
[Flat minima: flatter is farther](README.md). The proofs are in
[`LayerRescaling.lean`](LayerRescaling.lean) and
[`Reparam.lean`](../symmetry/Reparam.lean).

## Words

The **sharpness** of a model at its weights is the largest eigenvalue of the Hessian of
the training loss in the weights. The **relative sharpness** is the largest eigenvalue of
`D H D`, where `H` is that Hessian and `D` is the diagonal matrix of the sizes `|w_i|` of
the weights: it is the sharpness for shifts measured as a share of each weight. The
**gap** of a trained network is its loss on new data minus its loss on the training data.
All runs use 64-bit floats.

## Checks of formulas

Each check has a threshold and a control that must fail it.

- **C1. A ReLU passes a positive scale through.** For 10 000 draws (`outer`, `inner`,
  `input` uniform in [−3, 3], `c` log-uniform in [0.01, 100]) the hidden unit
  `outer × relu(inner × input)` gives the same output with `outer / c` and `c × inner`,
  to a relative gap of 1e-9 (absolute 1e-12 where the output is zero). Control: with
  `−c` in place of `c` at least one draw changes its output by more than 1e-3.
- **C2. The strength after scaling the layers.** In the product model the strength
  `outer² + inner²` becomes `outer² / c² + c² × inner²` and the product is kept, same
  draws, relative gap 1e-9. Control: the formula `outer² / c + c × inner²`.
- **C3. As sharp as you like.** For `outer = 1.5`, `inner = 0.8` and the bounds 10, 1e3
  and 1e6, the scale `c = sqrt((bound + 1) / inner²)` keeps the product to 1e-9 relative
  and gives a strength above the bound. Control: the scale 1 does not pass the bound 10.
- **C4. Not flatter than twice the output.** For the draws of C1 the strength after the
  scaling is at least `2 × |outer × inner|` (allow 1e-12), and the balanced scale
  `c = sqrt(|outer| / |inner|)` reaches it to a relative gap of 1e-9. Control: the floor
  `3 × |outer × inner|` is broken by at least one draw.
- **C5. The mean cost of a shift.** A least-squares model with 40 examples and 8
  features (seed 0), at its best weights. Along each of the 8 eigenvectors of the Hessian
  and for shifts 0.01, 0.1 and 1, the mean of the loss at `weights + shift × direction`
  and at `weights − shift × direction`, minus the loss at the weights, is
  `strength / 2 × shift²`, where `strength` is the eigenvalue, to a relative gap of
  1e-9. Control: `strength × shift²`.
- **C6. The cost of a relative shift does not change under rescaling.** The same model
  written with rescaled parameters as in `Reparam.lean` (parameters `c × θ`, divided by
  `c` before use), for `c` of 0.1, 0.5, 2 and 10: the Hessian eigenvalues are the old
  ones divided by `c²` (1e-9 relative), the cost of a shift of 1% of the weights along
  the sharpest direction is the same as before (1e-9 relative), and the cost of a shift
  of the fixed size 0.01 is the old one divided by `c²`. Control: the cost of the fixed
  shift judged against "does not change" must fail.
- **C7. Flatter is farther, and rescaling is a change of step size.** For the same model
  and the same four values of `c`: (a) the outputs and the loss at `c × θ` are those of
  the old model at `θ` (1e-9); (b) the distance from a start `θ₀` (seed 1) to the nearest
  fit, measured for the rescaled model from `c × θ₀`, is `|c|` times the old one (1e-9);
  (c) for every direction, `strength × travel²` is the same for every `c` (1e-9
  relative); (d) 50 steps of gradient descent on the rescaled model with the learning
  rate `lr` give the same losses as 50 steps on the old model with `lr / c²` (1e-9
  relative), with `lr` set to half the edge of the rescaled model. Control for (d): the
  old model with `lr` itself gives different losses (more than 1e-3 relative) for
  `c = 2`.

## Hypotheses

- **P1. Scaling one layer of a trained network up and the next down keeps the function
  and changes the sharpness.** A ReLU network with 10, 64, 64 and 1 units (the default
  PyTorch initialisation, seed 0). Data: 512 training inputs and 2 000 new inputs, each
  10 standard normal numbers; the labels come from a teacher, a tanh network with 10, 16
  and 1 units (seed 1), divided by the standard deviation of its outputs on the training
  inputs, plus normal noise of standard deviation 0.3 (seed 2 for the training noise,
  seed 3 for the new inputs and their noise). The loss is the mean squared error. Train
  with full-batch gradient descent, learning rate 0.05, for 20 000 steps. Then multiply
  the weights and the biases of the first layer by `c` and divide the weights of the
  second layer by `c`, for `c` of 0.1, 0.3, 3 and 10.
  **Prediction:** (a) the outputs on the 2 000 new inputs change by less than 1e-9 times
  their largest size; (b) the sharpness at `c = 10` and at `c = 0.1` is each at least 10
  times the sharpness of the trained network; (c) the relative sharpness is the same for
  all five (`c = 1` included) to a relative gap of 1e-6. **It fails** if any part fails.
- **P2. With the units fixed, a flatter network has a smaller gap; with the units
  scrambled it does not; the relative sharpness is not fooled.** Twelve networks of the
  same shape and the same start (seed 0) on the data of P1, trained with plain
  stochastic gradient descent (no momentum, shuffled passes, seed 4 for the order) with
  the learning rates 0.02, 0.05, 0.1 and 0.2 and the batch sizes 16, 64 and 512 (all the
  data). Each is trained until its training loss on all the data, looked at every 500
  steps, is under 0.03, or for 200 000 steps. A network that does not get under 0.03 is
  left out and counted. For each network that is kept: the sharpness, the relative
  sharpness and the gap. Then scale the first two layers of each network as in P1 with
  its own `c`, log-uniform in [0.1, 10] (seed 5), and measure the sharpness again.
  **Prediction:** over the networks kept (at least 8 are needed, otherwise the
  hypothesis is reported as not testable) (a) the Spearman rank correlation of the
  sharpness with the gap is at least 0.3; (b) after the scaling the same correlation is
  lower than in (a) by at least 0.2; (c) the Spearman rank correlation of the relative
  sharpness with the gap is at least 0.3, and it is the same number before and after the
  scaling to 1e-6. **It fails** if any part fails. Twelve networks and one seed make
  this a weak test; the page says so.
- **P3. The learning rate limits the sharpness.** For the networks of P2 trained on all
  the data at once (batch size 512) the sharpness at the end is at most 1.05 times
  `2 / learning rate`. And over all networks kept, the Spearman rank correlation of the
  learning rate with the sharpness is at most −0.5. **It fails** if either part fails.

## What a failure means

Each hypothesis is reported as held or failed by the rule above, with the numbers. A
failed hypothesis stays on the page as failed.
