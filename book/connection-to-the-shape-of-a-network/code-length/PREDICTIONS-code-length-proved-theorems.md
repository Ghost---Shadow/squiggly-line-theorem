# Predictions for the theorems of `CodeLengthFacts.lean`

Written after the theorems were proved and before their checks were run. This file is not edited after the
run. The earlier files and verdicts stand.

**P1. `few_strings_get_a_short_code`.** All 65,536 lists of 16 yes/no labels. For Laplace's rule and for an
average over noisy threshold rules, and for every `threshold = 2 ^ -k` with `k` from 0 to 20, the number of
lists with chance at least `threshold` is at most `1 / threshold`. Expected number: for Laplace's rule at
`threshold = 2 ^ -10`, 34 lists. Control (a wrong version: the chances need not add to at most one): pick the
threshold rule after seeing the labels and do not pay for it, so that each list some rule fits has chance 1.
The bound must break at `threshold = 1`.

**P2. `a_code_shortens_only_a_small_share_of_the_strings`.** The same lists and the same two predictors. For
every `k` from 0 to 16, the share of lists whose code is at least `k` bits shorter than 16 bits is at most
`2 ^ -k`. Expected number: for Laplace's rule and `k = 4`, a share of `274 / 65536 = 0.00418` against a
limit of 0.0625. Control: the unpaid threshold rule breaks the limit `2 ^ -k` for some `k`.

**P3. `mixing_in_a_uniform_guess_caps_the_cost_of_a_label`.** Model chances from 0 to 1, mixing shares
0.001, 0.01, 0.1 and 1, class counts 2, 10 and 1000: no cost above `log2(class_count / mix)` by more than
`1e-9` bits, and at a model chance of 0 the cost equals it. Expected number: for 2 classes and share 0.01
the cap is 7.644 bits. Control: the wrong cap `log2(1 / mix)`, which forgets the classes, must be exceeded.

**P4. The same theorem on the network of section H2** (random labels, 256 inputs, one seed, prequential
blocks, share 0.1 fixed here, cap 4.322 bits a label). No label after the first block costs more than the
cap once mixed. Control: without mixing, at least one label costs more than the cap. Expected: the mixed
prequential length is below 4.322 bits a label.
