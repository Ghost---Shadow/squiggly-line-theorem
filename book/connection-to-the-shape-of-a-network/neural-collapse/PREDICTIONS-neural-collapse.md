# Predictions for the neural collapse page

Written before any run of `neural_collapse.ipynb`. Not edited after the first run.
A check that fails is reported as failed. One random seed for each number unless said.

## Theorem checks

**T1. No arrangement beats the simplex** (`simplex_is_as_far_apart_as_arrows_get`).
A gradient search (scipy, 20 starts) for `K` unit arrows in `K` dimensions with the lowest
largest overlap, for `K` = 2 to 10. Pass: the lowest value found is never below
`-1/(K-1) - 1e-9`, and is within `2e-3` of it for every `K`.
Control (must go below the limit): arrows of length 1.5 placed on a simplex, so the
unit-length assumption is broken.

**T1b. The limit needs room (hypothesis, not a theorem).** For `K` = 4, 6, 10 the same search
in `K-1` dimensions reaches `-1/(K-1)` within `2e-3`, and in `K-2` dimensions stays at or
above `-0.01`.

**T2. Among evenly spread arrows, the limit is reached exactly when they add to zero**
(`farthest_apart_arrangement_is_the_centred_one`). Evenly spread unit arrows with a chosen
overlap `c`, built from the Cholesky factor of their table of overlaps, for `K` = 3, 4, 10 and
21 values of `c` from `-1/(K-1)` to 0.9. Pass: the length of the sum is below `1e-6` at
`c = -1/(K-1)` and above `0.05` at every other `c` of the grid.
Control (the equivalence must fail): the four arrows `(1,0), (0,1), (-1,0), (0,-1)`, not
evenly spread: they add to zero and their overlaps are not at the limit.

**T3. Squared length of the sum of evenly spread arrows**
(`squared_length_of_sum_of_evenly_spread_arrows`). Same arrows as T2. Pass: measured squared
length and `K (1 + (K-1) c)` differ by less than `1e-8` everywhere.
Control (must miss by more than 0.1): unevenly spread random arrows with the largest overlap
put in place of `c`.

**T4. Squared length of a sum is the sum of overlaps**
(`squared_length_of_a_sum_is_the_sum_of_overlaps`). 1000 random sets of arrows of any length.
Pass: relative gap below `1e-10`.
Control (must miss by more than 1 percent in the median): leave out each arrow's overlap with
itself.

**T5. Full compression** (`full_compression_merges_exactly_equal_labels`). 20000 random draws
of an early table on 12 states, a late table and a read-out, 3 labels. Among the draws where the
network is right on the flock and the early layer has exactly as many places as there are
labels: pass if two inputs share a place exactly when they share a label in all of them (at
least 20 such draws).
Control (must fail): among right networks with more places than labels, two inputs with one
label are somewhere not merged.

## Hypotheses about a small trained network

Data: 4 classes in 6 dimensions, 40 training points and 500 test points each. Class centres 0
and 1 are close to each other, the others far. Network 6-16-8-4 (284 weights), ReLU then tanh
features, cross-entropy, full-batch SGD with momentum 0.9 and learning rate 0.1, 30000 steps.
Run A: weight decay 5e-3. Run B: the same with no weight decay. Run C: run A with a feature
layer of width 2. Seeds 0, 1, 2; a hypothesis holds only if it holds for all three.

`M_c` is the mean feature of class `c` on the training set minus the mean of the four class
means. `spread` = (mean squared distance of a feature to its class mean) / (mean squared
length of the `M_c`). "Zero-error step" is the first logged step with no training error.

- **H1 (one point per class).** Run A: the training set is fitted; final spread is at most
  0.05 and at most one tenth of the spread at the zero-error step.
- **H2 (equal lengths and angles).** Run A, end: standard deviation over mean of the four
  lengths `|M_c|` at most 0.1, and all six cosines within 0.1 of `-1/3`.
- **H3 (classifier lines up with the means).** Run A: with `W` the last layer's weights with
  the mean row removed, the distance between `W/|W|` and `M/|M|` is at most 0.3 at the end, and
  smaller than at the zero-error step.
- **H4 (nearest class mean).** Run A, end: the nearest training class mean gives the same
  answer as the network on at least 99 percent of the test points.
- **H5 (collapse is a fact about the training set).** Run A, end: the spread of the test
  features around the training class means is at least 5 times the training spread.
- **H6 (weight decay matters).** Final spread of run B is at least 3 times that of run A.
- **H7 (width 2 cannot hold the shape).** Run C, end: the largest of the six cosines is at
  least `-0.01`.
- **H8 (the simplex hides which classes are alike).** Run A: at the zero-error step the pair
  (0,1) has the largest of the six cosines; at the end its cosine is within 0.1 of `-1/3`
  while at least half of the test errors are confusions between classes 0 and 1.
