# Follow-up predictions, written after the first run and before the second

Written 23 Dec 2026. `PREDICTIONS.md` and its thresholds are unchanged. One seed (seed 0).

Why there is a follow-up:

- H2 held, but the depth 64 network with scale `1/64` ended at 0.1312 and the linear model at
  0.1314. Its branches added nothing, so H2 does not show that the scaled network trains.
- C3 was printed as failed by a fault in the code, not by a weight: the share was a mean of 11.7
  million booleans, which came out as 0.9999999999999999 while the worst gap was 1.1e-13. The code
  now asks whether all are inside. The threshold is unchanged.
- The control of C3 took step two with `eps=0`. A weight with a zero gradient then gets `0/0`, so
  the control may have failed because the weights were not numbers.
- H7 failed. One explanation is that the loss through the network prefers another change of the
  weights than the one closest to the needed one.

Predictions:

- **H13.** Same task, network, depth 64, 2000 steps and batch as H2. Each of these ends below half
  of the linear model's error: (a) scale `1/8`, the reciprocal of the square root of the depth, SGD
  0.05; (b) a learned scale per branch that starts at `1/64`, SGD 0.05; (c) a learned scale that
  starts at 0 (ReZero), SGD 0.05; (d) the fixed scale `1/64` with Adam at learning rate 1e-3.
- **H14.** After step one of Adam with `eps=0` on ResNet-18 some weights are not numbers (the
  control of C3 was void on that model). With `eps=1e-30` instead, no weight is not a number and
  the share inside 0.99 to 1.01 at step two is below 95 percent on both models.
- **H15.** For `r` = 1, 2, 4, the adapter trained through the network has a lower **output** error
  than the truncated singular value decomposition of the needed change (the best change in weight
  distance), although its weight error is higher.
