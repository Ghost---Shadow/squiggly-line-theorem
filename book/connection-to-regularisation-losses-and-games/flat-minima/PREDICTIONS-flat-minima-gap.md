# Predictions for `flat_minima_gap.ipynb`

Written on 23 Dec 2026, before the notebook was run. This file is not edited after the run. What came out is in
the page [Flat minima](README.md) and in `flat_minima_gap_results.json`.

It repeats the failed hypothesis P2 of [`PREDICTIONS-flat-minima.md`](PREDICTIONS-flat-minima.md) (flatter
networks had the larger gap, rank correlation -0.73, twelve networks, one seed) with more seeds, training to a
loss of zero, and a task with a wider range of gaps.

## The setting

Inputs: 10 standard normal numbers. Labels: a teacher ReLU network 10-4-1, no noise, scaled to variance 1.
128 training inputs, 2 000 test inputs. Student: a ReLU network 10-64-64-1 with biases, loss half the mean
squared error. Five seeds; a seed sets the teacher, the data, the start and the order of the batches.

24 settings per seed: the start is PyTorch's default start times 0.5, 1, 1.5 or 2; batch 8 or 128 (all the
data); learning rate 0.02, 0.05 or 0.1. A network stops when its training loss is under 5e-5. It is left out if
it is not there after 60 000 steps or if its loss is not finite.

The sharpness is the largest eigenvalue of `J' J / 128` (the Gauss-Newton part of the Hessian, which is the whole
Hessian at a loss of zero), and the relative sharpness is that of `D J' J D / 128` with `D = diag(|weights|)`.

## Hypotheses

A seed is testable if at least 12 of its 24 networks are kept. Q1 and Q2 are judged only if at least 3 seeds are.
The bar is the one of P2.

- **Q0 (the range is wider).** In the median testable seed the largest gap is at least 3 times the smallest
  (in P2 the ratio was 1.26).
- **Q1.** The median over testable seeds of the rank correlation of the sharpness with the gap is at least +0.3.
- **Q2.** The same for the relative sharpness.

One run. No setting is changed after it.
