# Predictions: gradient descent from zero ends at the shortest weights that fit

Written before the first run of [`shortest_fit.ipynb`](shortest_fit.ipynb). The theorems are
in [`ShortestFit.lean`](ShortestFit.lean).

## Setup

The model of the page: the clock of 257 places, the first 128 waves (frequencies 1 to 64 in
two phases), every amplitude 1, orthonormal over the clock. 40 training places, labels made of
the first five waves plus noise of standard deviation 0.5. Seed 0, one draw. The step is that
of the theorem: `weights - rate × featuresᵀ (features weights - labels)`, with
`rate = 1 / largest eigenvalue of featuresᵀ features`. The number of steps is
`ceil(30 / (rate × smallest non-zero eigenvalue))`, at most 2 000 000. `shortest` is the
pseudoinverse solution. The unseen part of some weights is what is left after projecting onto
the row space of `features` (from its singular value decomposition).

## Checks

- **S1 (from zero).** At every recorded step the length of the unseen part is at most 1e-10
  times the length of `shortest`. The length of the weights never falls from one step to the
  next and never exceeds that of `shortest` (margin 1e-10, relative). The last weights are
  within 1e-8 of `shortest` (relative) and fit the labels within 1e-8 (relative).
- **S2 (control: a random start).** Start from standard normal weights scaled to the length of
  `shortest`. The length of the unseen part at every recorded step is its length at the start,
  within 1e-10 (relative). It is not at rounding (above 0.1 of the length of `shortest`). The
  last weights fit the labels within 1e-8 and are longer than `shortest`, with
  `last² = shortest² + unseen²` within 1e-8 (relative).
- **S3 (shortest among all that fit).** 1 000 other weights that fit (`shortest` plus a random
  unseen direction) are all longer than `shortest`. Control: 1 000 weights shorter than
  `shortest` by scaling (0.99 times) all fail to fit (relative residual above 1e-3).
