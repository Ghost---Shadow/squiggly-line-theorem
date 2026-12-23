# Predictions: samples from a network, not a linear fit

Written on 23 Dec 2026, before the run of `ttc_network_samples.ipynb`. Not changed afterwards.

**Setting.** A network with two hidden layers of 100 tanh units, trained by full batch Adam (4000 steps,
learning rate 0.01) on 40 noisy points (noise 0.2) of `0.8 sin(1.5 pi x)` with dropout (keep 0.8) on both
hidden layers. A sample is one pass with a fresh mask. 400 test inputs, 2000 samples per input, one data set,
3 training seeds. Numpy on the CPU.

- **N1.** Unlike the linear fit, the average of the samples is not the model with dropout off: the mean
  squared difference is more than 5% of the mean sample variance, in every seed.
- **N2 (check of a proved statement).** The error of the average of k samples is `bias² + v / k`, with the
  bias of the sample average, within 10% at k = 1, 4, 16, 64.
- **N3.** With an exact checker the best of 64 samples has a mean absolute error below a third of the error of
  the average of the 64, in every seed.
- **N4.** The vote of 101 samples on the sign of the target agrees with the sign of the average sample on at
  least 95% of the test inputs, in every seed.
