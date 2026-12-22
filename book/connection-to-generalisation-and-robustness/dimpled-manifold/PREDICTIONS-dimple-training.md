# Predictions for the notebook `dimple_training.ipynb`

Written on 22 Dec 2026, before the notebook was written or run. This file is not edited after
the run. A prediction that fails is reported as failed on the page.

The proofs are in [`DimpleTraining.lean`](DimpleTraining.lean) and
[`Dimple.lean`](../the-dimpled-manifold/Dimple.lean). Words: the **sheet** is the data manifold,
the **slope across** is the slope of the model in the directions off the sheet, the **slope
along** is its slope in the directions of the sheet.

## Checks of proved formulas

Each must hold to the stated tolerance (float64). A check that fails means the notebook or the
proof is wrong.

| | Claim | Tolerance |
|---|---|---|
| C1 | On real data the loss of `profile(position) + K × height` is the same for `K` in 0, 1, 10, 100 | largest difference at most 1e-12 |
| C2 | The slope of the loss in `K` on real data (autograd) is zero, and 200 steps of gradient descent leave `K` where it started | exactly 0 |
| C3 | With weight decay, `K` after `n` steps is `(1 − learning_rate × decay)^n × K₀`, and the adversarial step `error / K` is the first one over that factor | relative gap at most 1e-9 |
| C4 | The average squared loss at heights `+noise` and `−noise` is `miss² + K² × noise²` | at most 1e-12; with 100 000 Gaussian draws, within 2% |
| C5 | Over heights in `[−budget, budget]` the largest `|miss − K × height|` is `|miss| + |K| × budget`, for the four sign cases | at most 1e-12 |
| C6 | Two layers, `outer × (inner_along × position + inner_across × height)`, gradient descent on real data: `inner_across` does not move, and the slope across is multiplied by `outer after / outer before` | exactly 0, and at most 1e-12 |
| C7 | A circle of radius 2 in the plane and a sphere of radius 2 in 10 dimensions, model `profile(foot) + K × (length − radius)`: the loss on the sheet is the same for every `K`, the point `(1 + t / radius) × p` with `t = error / K` gets the label, and it is `|error| / K` from `p` | at most 1e-10 |
| C8 | A ReLU network 20, 64, 64, 1 on data whose last 18 coordinates are zero: with plain gradient descent, and with Adam, the 18 columns of the first weight matrix that read those coordinates do not move | exactly 0 |
| C9 | The same with AdamW: after `n` steps those columns are `(1 − learning_rate × decay)^n` times their start | relative gap at most 1e-9 |

C8 and C9 are the statement of `the_slope_of_the_loss_in_the_inner_weight_across_is_zero_on_real_data`
for a whole first layer; the Lean theorem is for one unit.

## Hypotheses about a trained network

These can fail. One seed each. The setting: inputs in 20 dimensions, the sheet is the first 2
coordinates (the other 18 are zero on real data), 1 000 training points uniform on `[−1, 1]²`,
label `sin(3 × p₁) + p₂`, squared loss, a ReLU network of 20, 64, 64, 1 units with the PyTorch
default start, Adam at 0.001, full batch, 5 000 steps, float64. At a point, the slope across is
the length of the gradient of the output in the 18 coordinates off the sheet, and the slope
along is its length in the 2 coordinates of the sheet. Medians are over the 1 000 training
points. Five ways of training: plain; AdamW with decay 0.1; Gaussian noise of standard
deviation 0.1 added to the 18 coordinates, new at every step; adversarial training off the
sheet (at every step each input is moved by 0.1 along its unit gradient of the loss in the 18
coordinates, then trained on); and the start, before any training.

| | Prediction | Stop rule |
|---|---|---|
| P1 | Plain training makes the slope across larger: the median slope across after training is more than 1.5 times the one at the start. Reason: the weights that read the 18 coordinates stay, and the layers after them grow. | one run |
| P2 | An adversarial input is the local error over the local slope across: for a wanted change of the output of 0.5, the smallest step along the unit gradient in the 18 coordinates (found by bisection) is within a factor 2 of `0.5 / slope across` for at least 80% of the training points. | one run, plain network |
| P3 | After plain training most of the slope is off the sheet: the median share of the squared gradient that lies in the 18 coordinates is above 0.5. | one run |
| P4 | Weight decay lowers the slope across: the median with AdamW at 0.1 is under 0.7 times the plain one. | one run |
| P5 | Noise off the sheet removes the dimple and real data does not notice: the median slope across is under 0.25 times the plain one, and the loss on 1 000 new real points is under 2 times the plain one plus 0.001. | one run |
| P6 | Adversarial training off the sheet lowers the slope across to under 0.5 times the plain one. | one run |

Also reported, with no prediction: the slope along for each way of training, the training
loss, and the median smallest step off the sheet for a change of 0.5.
