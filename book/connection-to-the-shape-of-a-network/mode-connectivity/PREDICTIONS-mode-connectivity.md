# Predictions for `mode_connectivity.ipynb`

Written on 22 Dec 2026, before the notebook was written or run. This file is not edited after the run. What came
out is in the page [Mode connectivity](README.md) and in `mode_connectivity_results.json`.

The proofs are in [`ModeConnectivity.lean`](../../connection-to-ensembles-and-diffusion/averaging/ModeConnectivity.lean)
and [`ShuffledUnits.lean`](ShuffledUnits.lean). The checks C1 to C8 measure each proved formula on numbers; each has a
control that must fail. The hypotheses P1 to P3 are about a trained network, are not proved, and can fail.

float64 for C1 to C7. One seed (0) unless a line says otherwise. "The line" between two settings of the weights is
`(1 − fraction) × first + fraction × second` for 21 evenly spaced fractions from 0 to 1.

## Checks of the proved formulas

**C1. A model linear in its weights has no hill.** 40 weights, 12 examples, features standard normal divided by
`√40`, labels standard normal. (a) 1 000 pairs of random weights: at every fraction the error vector is the same blend
of the two error vectors (relative gap under 1e-9), and its size is at most the larger of the two ends (allowance
1e-12). (b) 1 000 pairs of fits (the least-norm fit plus two different random vectors with their part along the rows of
the features removed): every point of the line fits, with an error under 1e-9. Control: for the model `outer × inner`
with target 1 and pairs of fits `(a, 1 / a)` with `a` drawn from `±[0.25, 4]`, the error on the line is above 1e-3 at
some fraction in at least 90% of 1 000 pairs.

**C2. The hill of two weights multiplied.** 10 000 pairs of fits of a random target by `outer × inner`. At every
fraction the output is `target − fraction × (1 − fraction) × (a₁ − a₂) × (b₁ − b₂)`, relative gap under 1e-9. Halfway
between a fit and its mirror image `(−a, −b)` the output is 0 (under 1e-12 in size). Control: the formula with
`(a₁ − a₂)²` in place of the product of the two differences is off by more than 1e-3 (relative) at the halfway point in
at least 90% of the pairs.

**C3. The hill between two wide fits is an inner product.** 10 000 draws: a number of hidden units from 2 to 50, two
pairs of weight vectors (standard normal), each inner vector scaled so that `outer · inner` is the target. At every
fraction the output `blended_outer · blended_inner` is
`target − fraction × (1 − fraction) × (outer₁ − outer₂) · (inner₁ − inner₂)`, relative gap under 1e-9. Control: with
the product of the two lengths `‖outer₁ − outer₂‖ × ‖inner₁ − inner₂‖` in place of the inner product it is off by more
than 1e-3 (relative) at the halfway point in at least 90% of the draws.

**C4. Shuffling the hidden units keeps the function.** 1 000 networks with one hidden layer of 2 to 64 units, one
input, the activations tanh and ReLU (500 each), random weights, a random shuffle of the units applied to the outer and
the inner weights. On 200 inputs from −3 to 3 the two networks agree to 1e-12 times the largest output. Control: with
only the inner weights shuffled the outputs differ by more than 1e-6 times the largest output in at least 99% of the
networks.

**C5. Halfway to a shuffled copy of a balanced fit.** 1 000 draws: 2 to 64 units, weights standard normal, both
layers holding the same weights, a random shuffle. The output halfway along the line to the shuffled copy is
`target − squared_distance / 4`, relative gap under 1e-9, and it is never above the target. Undoing the shuffle gives
back exactly the first weights (difference 0). Control: for a pair that is not balanced (outer and inner drawn
separately and scaled to the same target) the formula is off by more than 1e-3 (relative) in at least 90% of the draws.

**C6. Turning both layers keeps the output.** 1 000 draws of two outer and two inner weights (standard normal). For
181 angles from 0 to `π`, the output of the turned weights equals the output at angle 0, relative gap under 1e-9, and
at the angle `π` every weight is the negative of its start (to 1e-12). On the straight line between the same two end
points the output is 0 halfway. Control: with only the outer pair turned the output changes by more than 1e-3
(relative) at some angle in at least 99% of the draws.

**C7. With one hidden unit every path to the mirror image loses the target.** 1 000 random paths from a fit `(a, b)`
with `a > 0` to `(−a, −b)`: `outer(t) = (1 − 2t) × a + s₁ × sin(π t)`, `inner(t) = (1 − 2t) × b + s₂ × sin(π t)` with
`s₁` and `s₂` uniform in `[−3, 3]`. A zero of `outer(t)` found by bisection to 1e-13 exists on every path, and the
output there is under 1e-9 in size. Control: on the turned path of C6 with two hidden units the output stays within
1e-9 (relative) of the target at every angle.

## The network of C8 and P1 to P3

MNIST, read from the copy already in the repository
(`book/connection-to-exotic-hardware-light-and-rubber/polarizers/data`, no download): the first 10 000 training images
and the 10 000 test images, pixels in `[0, 1]`. A ReLU network 784-width-10 (one hidden layer) with the default PyTorch
start, plain stochastic gradient descent, `lr = 0.05`, batch size 64, cross-entropy, 5 epochs. Widths 32, 128 and 512.
Three networks per width: `N0` (start seed 0, batch-order seed 0), `N1` (start seed 1, batch-order seed 1), and `N2`
(start seed 0, batch-order seed 1).

The **barrier** between two networks is the largest, over the 21 fractions, of the training loss at the blended
weights minus the same blend of the two end losses. The training loss is the mean cross-entropy on the 10 000 training
images.

**Lining up** `N1` with `N0` (weight matching): for every pair of hidden units, one of each network, add the inner
product of their incoming weights, the product of their biases and the inner product of their outgoing weights. Choose
the one-to-one matching with the largest total (`scipy.optimize.linear_sum_assignment`) and shuffle the units of `N1`
by it.

**C8. Lining up keeps the function.** At every width the outputs of `N1` on the test set before and after the shuffle
agree to 1e-4 times the largest output (float32). Control: shuffling the incoming weights and biases only changes the
test accuracy by more than 5 points.

## Hypotheses

**P1. Lining the units up removes at least half of the hill.** At every width the barrier between `N0` and the
lined-up `N1` is at most half of the barrier between `N0` and `N1` as trained. A width is testable only if the barrier
as trained is at least 0.02. P1 holds if every testable width passes, and is not testable if none is.

**P2. Two runs from the same start have almost no hill.** At every width the barrier between `N0` and `N2` is at most
a quarter of the barrier between `N0` and `N1` as trained (same testability rule).

**P3. After lining up, a wider network has a smaller hill.** The lined-up barrier at width 512 is at most half of the
lined-up barrier at width 32. Testable only if the lined-up barrier at width 32 is at least 0.01.

Reported with no prediction: the test accuracy at every fraction of each line; the test accuracy halfway; and, halfway,
the training loss of the average of the two networks' outputs (an ensemble of the two) next to the training loss of
the network with the averaged weights.

## What is printed

For each check: the measured gap, pass or fail, and that its control failed as it should. For each hypothesis: each
width with its numbers and `held`, `failed` or `not testable`. Nothing else is concluded in the notebook.
