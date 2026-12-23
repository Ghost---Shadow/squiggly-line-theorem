# Predictions for the open items of the page, 23 Dec 2026

Written before the runs they are about, and not edited after. One seed for every number. Every run on the
graphics card is capped at 5 minutes.

## Window attention, divided by the number the theorem gives (`window_attention_limit.ipynb`, CPU)

- **W1.** A frozen window block (q, k, v matrices of norm 1, window 16, values clipped to 1, match divided by
  the root of the channel count) divided by `sqrt(16) + 16 × sqrt(2)` has a largest found slope **at most 1**
  (gradient ascent on the ratio of two stream moves, 20 starts).
- **W2, control.** The same block not divided by anything has a largest found slope **above 1**.

## The cap on the solved matrix (`cap_on_characters.ipynb`)

Smaller than the run of section 9 so that both fits end in 5 minutes: 2048 features, a quarter of the
training windows. Capped (matrix divided by its norm, scale 1) and not capped (matrix used as solved,
shrinkage 1, so the budget is whatever the norms add to) on the same draws.

- **C1.** In every capped block the shrinkage is below **0.05**.
- **C2.** The best validation loss without the cap is at least **0.15 nats** below the best with it.
- **C3.** The best validation loss without the cap stays above **1.837 nats** (Adam with the limits, 1.337,
  plus 0.5): the cap is not the whole gap.

## A readout trained with cross-entropy (`readout_and_convolution.ipynb`)

The stream of the model of the page (input and prediction, with a constant) on MNIST; steps that solve the
quadratic bound, 300 of them, damping `1e-3 × mean diagonal` fixed beforehand.

- **R1.** The training loss falls at **every one** of the 300 steps.
- **R2.** Test accuracy after 300 steps is at least that of the model's own prediction (the squared-error
  readout).

## The largest singular value of a convolution (`readout_and_convolution.ipynb`, CPU)

- **V1.** For circular convolutions with random taps (5 cases, a 8 × 8 grid), the largest singular value of
  the symbols equals that of the full matrix to a relative **1e-10**.
- **V2.** The zero-padded convolution of the same taps is never above the circular one on a grid padded by
  the kernel.

## A look-up by key (`lookup_by_key.ipynb`)

A sequence of 16 pairs "key value" with 16 different keys out of 64 and values out of 16, followed by 8
queries "key value" that repeat pairs; scored is the value after a queried key. Chance is about 6 percent.
Five blocks, width 64, the same number of steps for every convolutional model.

- **L1.** The causal transformer is above **90 percent**.
- **L2.** The plain fold convolution stack with no limit stays below **60 percent**.
- **L3.** The stack whose blocks alternate convolution and window attention (keys, queries and values in
  channel groups, true product, softmax, no limit) is at least **20 points** above the plain stack.
- **L4.** The frozen stack with the proved attention block (gate, sparsemax, clipped values, divided by the
  number of the theorem) is **below** the unlimited attention stack.
