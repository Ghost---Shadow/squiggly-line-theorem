# Predictions for the page on compression and code length

Written before the first run of [`code_length.ipynb`](code_length.ipynb). This file is not edited after
that run. A check that fails is reported as failed and no threshold is changed.

The checks of the theorems are numbered C1 to C8 in the order of
[`CodeLength.lean`](../../fundamentals-batches-small-steps-and-budgets/compute-budget/CodeLength.lean).
H1 to H4 are claims that no Lean theorem covers. Seeds are fixed. One run of the whole notebook.

## Checks of the theorems

**C1. `digits_name_at_most_two_to_the_digits_things`.** For `digit_count` 1 to 12, the digit strings are
listed and counted: the count is `2 ^ digit_count`. This is by construction, cannot fail, and is not
evidence. The part that can fail is the control: a threshold "network" with one real weight,
`sign(sin(weight × input))`, on 8 inputs, must give more than `2 ^ 4 = 16` different yes/no labellings,
because its weight is not written in 4 digits.

**C2. `fold_merges_an_input_with_its_mirror`.** On 100,001 inputs from 0 to 1, the largest
`|tent(1 - input) - tent(input)|` is at most `1e-12`. Control: a tent with its fold at 0.4 must give a
largest gap of more than 0.1.

**C3. `fold_merges_nothing_else`.** On the inputs `k / 4096`, in exact integer arithmetic, inputs are
grouped by their tent output. Every group of two or more is an input and its mirror image: the count of
other groups is exactly 0. Control: after two folds, the count of such groups is greater than 0.

**C4. `folds_throw_away_at_most_one_bit_each`.** For 1 to 8 folds, on the inputs `k / 2 ^ 14` in exact
integers, the largest number of inputs with one common output is exactly `2 ^ fold_count`, and never
more. At the output 0 the number is `2 ^ (fold_count - 1) + 1`. Control: a zigzag with three pieces in
place of two, folded 6 times, sends more than `2 ^ 6 = 64` inputs to one output.

**C5. `gradient_descent_finds_the_cheapest_fit_to_describe`.** 10 training points, 30 features, one seed.
Plain gradient descent from a start until the largest error is below `1e-10`. Then 2000 other exact fits
(the trained weights plus a move that changes no output). None has a description length below the trained
one by more than one part in `1e-8`. Control: gradient descent with a different learning rate for each
weight reaches an exact fit whose description length is more than 1.05 times the trained one.

**C6. `bigger_model_fit_is_cheaper_to_describe`.** Features with `predict(adjoint(v)) = strength × v`,
for 8 values of the strength from 0.1 to 100. The squared travel over `2 × noise_scale ^ 2` equals
`‖residual‖² / (2 × noise_scale² × strength)` to one part in `1e-9`. Control: features that are not
orthogonal (independent random entries) miss the formula by more than 5 per cent.

**C7. `no_code_beats_the_entropy`.** 2000 random distributions on 2 to 64 outcomes. For each, the lengths
of a Huffman code, in natural units. Kraft's sum is at most `1 + 1e-12`, the average length is at least
the entropy (minus `1e-12`) in all 2000, and it is below entropy plus one digit in all 2000. Control:
lengths rounded down instead (which break Kraft's rule) give an average below the entropy in at least
half the cases.

**C8. `gibbs`.** 20,000 random pairs of data probabilities and model probabilities that add to 1. The
log-loss is never below the entropy (minus `1e-12`). Control: model probabilities that add to 1.5 go below
the entropy in more than 1,000 cases.

## Hypotheses with no theorem

**H1. A code that predicts one label at a time is a decodable code.** For 12 labels, over all 4,096
label strings, `sum 2 ^ -length` is 1 to `1e-9`, for Laplace's counting rule and for an average over
threshold rules. Control: a predictor that looks at the label it is about to code (it fits the share of
"yes" including that label) has a sum of more than 1.5.

**H2. Training loss hides what code length shows.** 256 inputs of 20 numbers. Structured labels
(`sign` of the sum of the first three numbers) and random labels. A network with one hidden layer of 256
ReLU units, trained with Adam. The prequential code length is measured in blocks (8, 8, 16, 32, 64, 128
labels; the first block costs one bit a label; each later block is coded by a new network trained on the
blocks before). Predictions: the training log-loss on all 256 labels is below 0.1 bits a label for
random labels; the prequential length for random labels is at least 1.0 bits a label; for structured
labels it is below 0.7 bits a label; accuracy on 5,000 fresh inputs is above 0.85 for structured and
below 0.6 for random.

**H3. Prequential length picks the better setting, training loss does not.** Six settings of the same
network on the structured labels: weight decay 0, 0.001, 0.01, 0.03, 0.1 and 0.3, three seeds each,
medians. The rank correlation (Spearman) between the prequential length and the test log-loss on fresh
inputs is at least 0.7. The rank correlation between the training log-loss and the test log-loss is
below 0.3.

**H4. A short description bounds the test error.** 1,024 rules that guess at random (true error one half
each), 100 training examples, the rule with the fewest training errors is kept, 2,000 draws. The bound
`training error + sqrt((ln(number of rules) + ln(1 / 0.05)) / (2 × examples))` is below the true error
in at most 5 per cent of draws. Control: the same bound without the `ln(number of rules)` term is below
the true error in more than 50 per cent of draws.
