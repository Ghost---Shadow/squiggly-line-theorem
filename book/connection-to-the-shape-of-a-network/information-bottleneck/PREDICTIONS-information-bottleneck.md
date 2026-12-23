# Predictions for `information_bottleneck.ipynb`, written before the first run

Written 23 Dec 2026, before any run. This file is not edited after the first run. A check that
fails is reported as failed.

## Set-up (all on the CPU)

- **Flock:** all 4096 inputs of 12 bits. **Label** for `K` classes: the number of ones cut into `K`
  groups of consecutive counts with about equal numbers of inputs (for `K = 2`: at least 7 ones or not).
- **Network:** hidden widths 10, 7, 5, 4, 3, then `K` scores. `tanh` or ReLU. Full-batch Adam,
  learning rate 0.01, 6000 steps, float64.
- **Seeds:** `K = 2`: seeds 0, 1, 2 for `tanh` and for ReLU. `K = 4` and `K = 8`: seed 0, `tanh`.
- **Quantised network:** the same weights, with the output of every hidden layer rounded to a grid of
  step `bin_width` and the rounded value passed on. These layers are exact functions, so the theorems
  about places apply to them. Steps: 0.01, 0.05, 0.1, 0.25, 0.5, 1, 2.
- **Right network:** every one of the 4096 inputs gets its label. Only then do the theorems with the
  hypothesis "the network is right" apply.
- **Place:** a distinct row of a layer's output (exact equality).
- **Binned afterwards:** the network runs unrounded and only the recorded activations are rounded.
  This is how mutual information is usually estimated. It is not a layer of the network.

## Checks of theorems (each must give zero violations; each control must fail)

1. `full_compression_merges_exactly_equal_labels`. In every right quantised network and every hidden
   layer with exactly `K` places: the number of pairs for which "same place" and "same label" disagree
   is 0. At least one such layer exists (otherwise the check is vacuous and counts as failed).
   *Control:* in quantised networks that are not right, at least one layer with `K` places or fewer has
   pairs that disagree.
2. `bottleneck`. In every right quantised network and every hidden layer:
   `K ≤ places ≤ 4096`. *Control:* at least one network that is not right has a layer with fewer than
   `K` places.
3. `every_layer_keeps_at_least_as_many_places_as_labels`. For `K` = 2, 4 and 8, the fewest places over
   all hidden layers of all right quantised networks is at least `K`. *Control:* for each `K`, at least
   one quantised network that is not right goes below `K`.
4. `different_labels_must_stay_apart`. In every right quantised network and every hidden layer, the
   number of places holding two different labels is 0. *Control:* at least one network that is not
   right has such a place.
5. `flock_never_spreads_over_more_places`. In every quantised network (right or not), the count of
   places never goes up from one hidden layer to the next: 0 rises. *Control:* the counts binned
   afterwards rise at least once.
6. `merged_stays_merged`. In every quantised network, every pair of inputs sharing a place after layer
   `k` shares one after layer `k + 1`: the share of merged pairs kept is 1. *Control:* binned
   afterwards, the share is below 1 at least once.
7. `residual_layer_merges_no_two_inputs`. A stack of 12 residual layers, `output = input + branch(input)`,
   with `branch = slope_limit × tanh(W input + b)`, `W` of spectral norm 1, `slope_limit` 0.5 and 0.9,
   seeds 0, 1, 2: 4096 places after every layer. *Control:* `branch = -relu(input)` (slope limit 1, so
   the hypothesis is broken) leaves fewer than 4096 places.

Also computed, not a test (it follows from check 4 by counting, and no Lean theorem states it):
`errors ≥ sum over places of (inputs there - inputs of the commonest label there)`.

## Hypotheses about what is only argued or recollected

All use `K = 2`, the networks **not** rounded, and `entropy_of_places` = the Shannon entropy in bits
of the binned-afterwards places with each input equally likely. The bin step is 2/30 unless said.
The **drop** of a layer is (largest entropy over the checkpoints) minus (entropy at the last step).

- **H1 (recollected, Shwartz-Ziv and Tishby 2017; Saxe and others 2018):** a `tanh` network compresses:
  in each of the 3 seeds, at least one hidden layer has a drop of 0.5 bit or more.
- **H2 (recollected, Saxe and others 2018):** a ReLU network does not: in each of the 3 seeds, every
  hidden layer has a drop below 0.5 bit.
- **H3 (recollected: saturation is the cause):** in each `tanh` seed, in the hidden layer with the
  largest drop, the share of activations with `|value| > 0.97` at the last step is at least twice the
  share at the checkpoint of the entropy peak.
- **H4 (argued: the verdict depends on the estimator):** for `tanh` seed 0, over bin steps 2/4, 2/10,
  2/30, 2/100 and 2/1000, the largest drop (over layers) of the best step is at least twice that of the
  worst.
- **H5 (argued):** the binned-afterwards count goes up from one layer to the next somewhere (this is
  the control of check 5).
- **H6 (argued):** without rounding, a `tanh` network merges almost nothing: every hidden layer of
  every seed and checkpoint keeps at least 99% of 4096 exact places.

The stop rule is the list above: one run, fixed steps and seeds, no retuning.
