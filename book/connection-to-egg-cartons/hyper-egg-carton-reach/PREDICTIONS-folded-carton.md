# Predictions: folding every input

Written before `folded_carton.ipynb` existed. The theorems are **proved** in
[`HyperEggCartonFold.lean`](../the-egg-carton/HyperEggCartonFold.lean); the notebook checks them
on the two-neuron tent layer computed with numbers. One seed. Inputs `d` in 1, 2, 3, 10, 100,
layers `L` from 1 to 8, 1000 random pairs of point and target for each.

- **F1.** The largest move of a coordinate is at most `1 / 2^L` for every `d` and `L`.
- **F2.** The network at the moved point is within `1e-9` of the target in every coordinate, and
  the product of the folded waves is within `1e-9` of the label.
- **F3 (control).** At the point itself, not moved, the median error of one coordinate is above 0.1.
