# Predictions for editing in weight space (written before the run, 23 Dec 2026)

Notebook: `weight_space_editing.ipynb`. A network of two hidden layers of 64 tanh units fitted to
`sin(3x) + 0.3 sin(11x)` at 40 points of `[-2, 2]`. numpy and torch on the CPU, one seed.

- **E1.** The change of the output under an edit of the last layer, of a hidden row, or of a hidden
  layer in a random direction, never exceeds its bound (slack `1e-9`).
- **E2.** One weight, one row and one random direction of the same length 0.5 in the first hidden layer:
  the largest change over `[-2, 2]` differs between the three by at least a factor 2 between the
  smallest and the largest.
- **E3.** The smallest edit of the last layer that moves the output at `x = 0.013` up by 1 reaches it
  within `1e-9`, and moves the output at distance 1 from `0.013` by less than 0.5.
- **E4.** The same edit kept at right angles to the features of the 40 training inputs, where the
  features allow it (66 weights, 40 conditions), changes no training output by more than `1e-6`, reaches
  the target, and has a length more than 10 times that of the unconstrained edit.
- **E5.** The largest slope on a fine grid after an edit is at most the bound built from the slope of the
  features, and after the edit of E4 it is larger than before.

A prediction that fails is reported as failed. No threshold is changed after the run.
