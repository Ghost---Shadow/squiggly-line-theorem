# Predictions for the theorem added after the first two runs, written before its run

Written 23 Dec 2026. Not edited after the run. The earlier verdicts stand.

Theorem: `a_right_network_has_no_more_labels_than_its_layer_has_codes` in `BitsOfALayer.lean`.

## Set-up (CPU, seed 0, one run for each setting)

- Flock: all 4096 inputs of 12 bits. Label: the number written by the first `k` bits, `k` = 1, 2, 3, 4,
  so `K` = 2, 4, 8, 16 labels, all equally common.
- Network: 12 inputs, 32 ReLU units, a code layer of `width` numbers (1, 2, 4), 64 ReLU units, `K`
  scores. Each number of the code is a sigmoid rounded to one of `2^bits` equally spaced levels
  (`bits` = 1, 2, 4), and the rounded value is passed on. Training treats the rounding as the identity
  for the gradient. Adam, learning rate 0.01, 3000 steps, full batch.
- 36 settings. "Right" means all 4096 inputs get their label with the rounding in place.

## Checks

1. **The theorem.** In every right network `K <= 2^(width × bits)`: 0 violations. So that the check is
   not empty, at least 10 of the 36 networks are right, and at least one of them has `K` equal to
   `2^(width × bits)`.
2. **Control, a wrong version of the claim:** "a layer of `width` numbers carries at most `2^width`
   labels". It must fail: at least one right network has `K > 2^width`.

Also printed, argued from the same counting and not a separate theorem: where `K > 2^(width × bits)`,
errors are at least `4096 × (1 - 2^(width × bits) / K)`.
