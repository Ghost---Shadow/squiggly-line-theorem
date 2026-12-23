# Predictions for a real grokking run, written before the run

Written on 23 Dec 2026, before [`grokking.ipynb`](grokking.ipynb) was run. This file is not edited after
the run.

**Question.** Theorem 3 of the page [Spectral bias](README.md) gives the shape of grokking with a fixed
kernel: a weak direction with a long clock. Is a real grokking run that, or a change of the features?

**Set-up, fixed here.** Addition modulo 97. The input is two one-hot vectors, the output 97 scores. All
97² = 9 409 pairs; a random 40% are the training set, the rest the test set (seed 0). One hidden layer of
512 ReLU units, two weight matrices, no biases, PyTorch default start. Cross-entropy, full-batch AdamW with
learning rate 1e-3, weight decay 1.0, betas (0.9, 0.98), 20 000 steps. One seed.

**The test that separates the two explanations.** A long clock in a fixed kernel can be run to its end
without steps: the minimum-norm least-squares fit (ridge regression with a tiny penalty) of the one-hot
labels on fixed features is where gradient descent from zero ends after any number of steps. If that fit
does not generalise, no clock explains the test accuracy.

**Predictions.** The run fails a prediction when the number is on the other side of the threshold.

- **G1 (it groks).** The full network reaches 99% training accuracy at step `s_train`, reaches 95% test
  accuracy by step 20 000, and the first step with 95% test accuracy is at least 3 × `s_train`.
- **G2 (the start features never generalise).** Ridge regression on the hidden features of the untrained
  network has test accuracy at most 10% for every penalty of 1e-8, 1e-6, 1e-4, 1e-2 and 1.
- **G3 (the frozen kernel of the start does not generalise).** The network linearised at its start (all
  weights, `f0 + J δ`), trained with the same optimiser for the same number of steps, ends with test
  accuracy at most 10%.
- **G4 (the last features do).** The ridge fit on the hidden features at step 20 000 reaches at least 95%
  test accuracy for at least one of the same penalties.
- **G5 (the features at memorisation do not yet).** The ridge fit on the hidden features at step `s_train`
  has test accuracy at most 50% for every one of the penalties.

If G1 fails there is no grokking run and G2 to G5 say nothing about grokking.

**Reading fixed in advance.** G2, G3, G4 and G5 together: the run is a change of the features, not a long
clock of the kernel it started with. If G3 fails (the linearised network generalises), a long clock is
enough.
