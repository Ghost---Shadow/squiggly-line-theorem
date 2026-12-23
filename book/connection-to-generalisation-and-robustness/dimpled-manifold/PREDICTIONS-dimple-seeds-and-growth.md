# Predictions: the two failed hypotheses with more seeds and a classifier, and why the later layers grow

Written on 23 Dec 2026, **before** [`dimple_seeds_and_growth.ipynb`](dimple_seeds_and_growth.ipynb)
was run. The page is [The dimpled manifold](README.md). Setting, network and training are those of
[`dimple_training.ipynb`](dimple_training.ipynb) (see
[`PREDICTIONS-dimple-training.md`](PREDICTIONS-dimple-training.md)): 20 inputs, 18 of them zero on
real data, a ReLU network of 20, 64, 64 and 1 units, Adam, 5 000 full-batch steps, float64, on the
processor.

## More seeds and a classifier (5 seeds; a seed sets the start and the training points)

The classifier has the labels `sign(sin(3 p1) + p2)` and the logistic loss. Its smallest step is the
smallest step off the sheet, against the sign of the output, that flips the class; the guess is
`|output| / slope across`. The thresholds are those of the first run.

- **P2r, P2c.** For regression (r) and for the classifier (c), in every seed, at least 80% of the
  training points have the measured smallest step within a factor 2 of the guess. (The first run
  failed with 70%, so the expectation is that P2r fails again.)
- **P3r, P3c.** In every seed the median share of the squared gradient that lies off the sheet is
  above 0.5. (The first run failed with 0.30.)

## Why the later layers grow (3 seeds)

The reading to be tested: the labels need a steeper function than the start, a gradient step shares
its growth between the layers so that the later ones grow with the first, and the later layers
multiply the slope across as much as the slope along.

- **W1 (growth is shared).** With plain gradient descent (rate 0.01, 5 000 steps), for the hidden
  units of the first and second layer, the sum over units of the change of
  `outgoing² − (incoming² + bias²)` is, in size, at most 0.1 of the sum of the changes of
  `outgoing²` in size. Every seed.
- **W2 (a steeper fit makes the later layers larger).** With the labels multiplied by 0.25, 1 and
  4, the product of the lengths of the second and third weight matrices after training increases
  with the factor, in every seed.
- **W3 (and so the slope across).** The median slope across after training increases with the
  factor, in every seed.
- **W4 (less slope needed, smaller slope across).** With the two sheet coordinates of the inputs
  multiplied by 4 and the labels unchanged, the median slope across is lower than without, in every
  seed.
