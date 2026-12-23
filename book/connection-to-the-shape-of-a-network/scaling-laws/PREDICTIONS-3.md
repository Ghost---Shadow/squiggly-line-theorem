# Scaling laws: random inputs, the width of a solved readout, and why the digits fall faster

Written before the run of [`scaling_limits.ipynb`](scaling_limits.ipynb) (23 Dec 2026).

## Random inputs (checks a theorem)

- **C5.** For dimensions 1 to 3, grid sizes 2 to 8 and several counts, the share of 2000 drawn training sets
  that leave some small cube empty is at most `cells × (1 - 1/cells) ^ count`, plus three standard errors.
  Control: the same limit with `count` replaced by `2 × count` is broken somewhere.

## The width of a solved readout (checks a theorem)

- **C6.** A target that is an average of random cosine features, 500 training inputs in 20 dimensions, widths
  10 to 640, 200 draws of the features each. The mean squared training error of the least squares readout is
  at most `bound² / width` at every width. Control: the limit `bound² / (1000 × width)` is broken at every width.
- **H6.** The fitted exponent of the mean squared error against the width is at least 1.

## Why the digits fall faster than one over fifteen

The same 2000 test digits, the same nearest training digit, 1000 to 60,000 training digits, Euclidean distance.
Two quantities are compared: the share of wrong class labels, and the mean size of the miss of a target with a
slope limit of one in that distance (the projection on a random unit vector; the distance to a fixed image;
mean over 20 of each).

- **H7.** The miss of both Lipschitz targets falls with an exponent from 0.03 to 0.15, near one over the
  measured dimension (0.067).
- **H8.** The share of wrong labels falls with an exponent from 0.25 to 0.40.

If H7 fails, the account "the theorem's quantity falls as slowly as the dimension says, and the share of wrong
labels is a different quantity" is not supported.
