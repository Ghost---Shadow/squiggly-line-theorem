# Predictions for `forgetting_harder.ipynb`

Written on 23 Dec 2026, before the notebook was run. This file is not edited after the run. What came out is in
the page [Pruning and forgetting](README.md) and in `forgetting_harder_results.json`.

The network, the data, the learning rate 0.05, the batch size 64 and the 5 epochs per task are those of P2 and P3 in
[`PREDICTIONS-forgetting-remedies.md`](PREDICTIONS-forgetting-remedies.md). Five seeds (0 to 4); a seed sets the start,
the batch orders, the pixel permutation and the replay draws. Every verdict is on the median over the seeds.

**The harder pair.** Task A is unchanged: the first 10 000 MNIST training images. Task B is the same images with their
pixels permuted and every label moved up by one (class `k` becomes `k + 1 mod 10`), on the same ten outputs.

## The same two predictions again, on the harder pair

- **P2.** The forgetting at width 2 048 is at least half of the forgetting at width 32. Testable only if the median
  forgetting at width 32 is at least 5 points.
- **P3.** At width 256, each of replay, the diagonal penalty (strengths 100, 1 000, 10 000, judged at the one with the
  highest sum of the two validation accuracies) and projection leaves at most half of the plain forgetting, with the
  accuracy on B within 5 points of the plain run's. Testable only if the median plain forgetting is at least 5 points.

## Why a wider trained network forgets less (original pair and harder pair)

The linearised network is `f0(x) + J(x) d`, with `f0` the network after task A and `J` its slopes in the weights
there. `d` is trained on task B with the same batches. It has the starting kernel of task B and no change of features.

- **H1.** The starting kernel explains it: the forgetting of the linearised network at width 2 048 is at most 0.75 of
  its forgetting at width 32, on the original pair.
- **H2.** The features of task A move less in a wider network: the change of the last hidden layer on A's test images
  during task B (length of the change over the length before) at width 2 048 is at most half of that at width 32, on
  the original pair.

The same numbers are reported for the harder pair with no prediction.

## How much of the curvature the diagonal penalty keeps (width 256)

`F = (1/N) Σ g_n g_n'` with `g_n` the slope of the log-probability of the true label at 1 000 images of A. For a move
`d`, the **full curvature** is `d' F d` and the **diagonal curvature** is `d' diag(F) d`.

- **D1.** For the move that plain training on B makes (original pair), the full curvature is at least 3 times the
  diagonal curvature.
- **D2.** For the same move with the sign of every entry drawn at random (200 draws), the mean full curvature is within
  10% of the diagonal curvature. (The mean over all signs is the diagonal curvature, proved in
  `DiagonalPenalty.lean`; this is a check of the code.)

One run. No setting is changed after it.
