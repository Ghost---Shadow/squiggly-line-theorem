# Predictions for the theorems proved after the first run

Written on 23 Dec 2026, before the run that adds these checks to `capacity.ipynb`. The theorems are in
[`StoringManyClasses.lean`](StoringManyClasses.lean). Not edited after the run. No random numbers are used.

The model: the `bit_count` bits are read as a whole number, written in base `class_count`, and digit `i`
is the class of input `i`. All `2^bit_count` settings are enumerated.

| Check | Theorem | Prediction | Control that must fail |
|---|---|---|---|
| C15 | `storing_every_labelling_needs_classes_to_the_inputs_settings` | For 1 to 16 bits and 2 to 10 classes, the number of inputs at which every labelling is realised never has `class_count^inputs` above the number of settings. | The wrong claim "storing `n` inputs needs only `class_count × n` settings" predicts that every labelling is realised at `floor(settings / class_count)` inputs; the enumeration contradicts it. |
| C16 | `storing_every_labelling_in_bits_needs_enough_bits` | The largest number of inputs stored is exactly the largest `n` with `class_count^n ≤ 2^bit_count`, that is `floor(bit_count / log2 class_count)`, in all 144 cases. | The wrong claim "each label costs one bit, whatever the number of classes" (`bit_count` inputs stored) fails for every class count above 2. |
