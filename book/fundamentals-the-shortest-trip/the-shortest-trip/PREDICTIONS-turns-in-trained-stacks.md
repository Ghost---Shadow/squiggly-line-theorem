# Predictions: do the layers of small trained stacks move together?

Written on 24 Dec 2026, before the run. CPU. Notebook: `turns_in_trained_stacks.ipynb`.

## T1: a deep linear network

Four layers, each a 4 by 4 matrix, fitted by full-batch gradient descent to the diagonal target
`diag(4, 3, 2, 1.5)`. Spread = (largest minus smallest of the layers' top singular values) divided by their
mean, at the end.

- Balanced start (every layer `0.9 × identity`): spread below 0.001.
- Control, unbalanced start (layers `1.3, 0.9, 0.7, 0.5 × identity`): spread above 0.1.

The claim fails if the balanced spread is 0.001 or more, or if the control spread is 0.1 or less.

## T2: a small residual stack

Eight layers `h + W2 tanh(W1 h)` on points of the unit circle, width 2 with 16 hidden units, fitted so that
the output is the input turned by a quarter turn. The turn of a layer is the mean over the inputs of the signed
angle from its input to its output. Evenness = standard deviation of the eight turns divided by their mean size.
Five seeds.

- Prediction: the median evenness over the seeds is below 0.25.
- It fails if the median is 0.25 or more. The number is reported either way.
