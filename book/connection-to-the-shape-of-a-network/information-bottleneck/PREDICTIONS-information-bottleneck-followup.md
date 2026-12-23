# Follow-up predictions, written after the first run and before the second

Written 23 Dec 2026. The first run's verdicts stand. Its check 3 for 8 labels **failed because it was
vacuous**: the network with widths 10, 7, 5, 4, 3 reached an accuracy of 0.54, so there was no right
network and no layer to check. The design, not the theorem, was at fault.

## Corrected design for check 3 with 8 labels

The same data, labels, optimiser, 6000 steps and seed 0, with a wider network: hidden widths
12, 12, 12, 12, 8, `tanh`. Quantisation steps as before.

- **Prediction:** the unrounded network and at least one quantised network are right on all 4096
  inputs, and the fewest places over the hidden layers of the right ones is at least 8.
- **Control:** at least one quantised network that is not right has a layer with fewer than 8 places.

Nothing else is changed. One run.
