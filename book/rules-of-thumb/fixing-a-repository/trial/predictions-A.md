# Predictions for A (MNIST), written before the changed run

One seed (seed 1) for each run. The changes the report made: T3 (set data aside: the last 10,000 of the
60,000 training images; keep the weights of the epoch with the lowest loss on them), S1 (change the size:
fc1 from 128 to 256 units; the report gives no direction, larger was chosen because MNIST labels are
nearly clean, S4), A1 (He initialisation on conv1, conv2, fc1; all biases zero), A5 (leaky ReLU, leak 0.01,
PyTorch's default).

The rules give no size for the effect of any change on test loss or accuracy. They predict no difference
beyond the spread of seeds. With one seed the margin is chosen: **0.2 points of test accuracy** and
**0.004 of test loss**.

1. Final test accuracy of the changed run (kept weights) is within 0.2 points of the run as it was. Failure: a larger gap, either way.
2. Its test loss is within 0.004 of the run as it was. Failure: a larger gap, either way.
3. (A1) The loss after epoch 1 is not higher than that of the run as it was by more than 0.004. Failure: higher by more.
4. (T3) The kept weights have a test loss at most 0.004 above the lowest test loss of any epoch of the changed run. Failure: more.
5. (A1) The product of the three gains, measured again, is between 0.5 and 2. Failure: outside.
6. Steps: the changed run takes 10,948 steps (14 epochs of 782) against 13,132, and keeps weights from at most 10,948. This is arithmetic, not a test of a rule.
