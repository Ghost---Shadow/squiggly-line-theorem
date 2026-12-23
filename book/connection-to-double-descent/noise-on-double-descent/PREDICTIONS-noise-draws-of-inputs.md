# Predictions: the noise numbers over many draws of the inputs, and the residual estimate

Written on 23 Dec 2026, before the run of `noise_over_input_draws.ipynb`. Not changed afterwards.

**Setting.** As on the page: 20 inputs, target `0.8 sin(1.5 pi x)`, noise 0.2 on every label (variance
0.04), wave features taken in the order constant, cos 1, sin 1, ..., 400 test inputs. Over the draws of the
inputs: 200 draws of 20 uniform inputs on [-1, 1], seed `[23, 12]`. Numpy on the CPU.

- **M1.** The median over input draws of the amplification (mean over the test inputs) at 513 features,
  `1/k` waves, is between 0.3 and 1.5.
- **M2.** At 20 features the amplification spreads widely: its 95th percentile over input draws is more
  than 100 times its 5th.
- **M3.** At 9 features the median amplification is between 0.5 and 5.
- **M4.** In at least 90% of the draws the amplification at 20 features is more than 100 times that at
  513 features (`1/k` waves).

**The residual estimate** of the noise variance: the squared length of the training residual of the least
squares fit with `p` features, over `20 - p`. It reads no test error.

- **R1.** For the page's inputs (seed 9), `p = 10`, 2000 noise draws: the 95th percentile of the estimate is
  less than 30 times the 5th (the threshold that the test error estimate failed).
- **R2.** For the page's inputs the bias `|clean residual|^2 / (20 - p)` at `p = 10` is under half of 0.04.
- **R3.** Over the 200 input draws the median of that bias at `p = 10` is under half of 0.04.
