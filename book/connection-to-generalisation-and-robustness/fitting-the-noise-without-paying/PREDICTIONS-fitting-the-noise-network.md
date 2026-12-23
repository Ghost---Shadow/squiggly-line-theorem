# Predictions for a network whose features move, written before the run

Written on 23 Dec 2026, before [`moving_features.ipynb`](moving_features.ipynb) was run. This file is not
edited after the run. Everything runs on the processor.

**Set-up, fixed here.** The setting of Frei, Chatterji and Bartlett (arXiv:2202.05928), with a leaky ReLU
in place of their smooth one. A point is `z + y μ`, `z` standard Gaussian in `d` dimensions, `y` a fair
sign, `μ = (‖μ‖, 0, …, 0)`; each training label is flipped with probability 0.1. 50 training points,
10 000 test points scored against the clean sign. Two layers, 512 hidden units with leaky ReLU of slope
0.2, output weights fixed at `±1/√512`, first layer from a Gaussian start of standard deviation 1e-4.
Full-batch gradient descent on the logistic loss, until every training label is fitted and the loss is
under 0.01 (at most 20 000 steps). Step size `0.5 / largest squared input length`. Five seeds.

- **B1 (benign in high dimension).** `d = 2000`, `‖μ‖ = 10`: in every seed all noisy labels are fitted and
  the clean test error is at most 0.02.
- **B2 (the features move).** In the same runs the first layer ends at least 10 times as far from its start
  as the length of the start, in every seed.
- **B3 (not benign in low dimension, the control).** `d = 2`, `‖μ‖ = 3` (the two clusters overlap with
  probability about 0.001): the clean test error is at least 0.05 in at least four of the five seeds,
  counting only runs that fit all labels; if a run cannot fit all labels it is reported and not counted.
