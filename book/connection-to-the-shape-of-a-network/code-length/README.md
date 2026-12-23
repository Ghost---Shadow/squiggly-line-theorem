# Compression: folds, code length and travel

**Proofs:** [`CodeLength.lean`](../../fundamentals-batches-small-steps-and-budgets/compute-budget/CodeLength.lean), which uses [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), and [`CodeLengthFacts.lean`](CodeLengthFacts.lean), [`CountingChances.lean`](CountingChances.lean).
**Experiments:** [`code_length.ipynb`](code_length.ipynb), with the [predictions](PREDICTIONS-code-length.md) written before the run, and [a second file](PREDICTIONS-code-length-proved-theorems.md) for Theorems 7 and 10.
**In the repository:** the chapter [Capacity and compression](../capacity-and-compression/README.md) is the shorter account of the same counting.

> **Why it matters.** A model that has found a pattern lets the labels be written in fewer bits, and the
> loss counts those bits.
>
> **Where it fits.** The last of the counting pages, linking folds, travel and compression. [The
> landscape: connected fits and collapsed classes](../the-landscape/README.md) follows.

> A model that has found a pattern lets you write the training labels down in
> fewer bits than the labels take as they are. The log-loss counts those bits,
> but only if the model pays for what it learned: a network can drive its
> training loss to almost nothing on random labels, and there is no pattern there
> to find. The honest count predicts each label before the model has seen it.

**How to read this page.** Section 1 says what compression means here. Section 2 fixes
the notation. Section 3 is an example you can do by hand with eight labels. Sections 4
to 8 are the theorems, one at a time: plain words, the Lean statement, why it is true,
and a graph of measured numbers. Section 9 is what has no theorem: predicting one label
at a time, and the bound on test error. Section 10 says what to do with it. If you train
models and have ten minutes, read Sections 3, 9 and 10.

**Prerequisites.** Logarithms. To send one of `2` equally likely things takes 1 bit, one of
`k` takes `log2 k` bits. The words *travel* and *residual* are drawn in
[Preliminaries](../../front-and-back-matter/preliminaries/README.md). Sections 4 and 6 use the tent of the chapter
[Folds](../../connection-to-the-wind-tunnel/folds/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured** (in the
notebook), **argued** (a reason in words), **recollected** (from the literature, not checked
here) or **open**.

## 1. What compression means here

There is an old view that learning is compression: to predict data well is to be able to
write it down briefly (**recollected**: Shannon 1948 [@shannon1948communication]; Rissanen 1978 [@rissanen1978shortest], the *minimum description
length* principle). The setting is a message. You and a friend both hold the training
inputs. You hold the labels and the friend does not. How many bits must you send?

- **As they are.** A yes or no label costs 1 bit. That is the number to beat.
- **With a model.** If you both hold a model that gives the true label probability `p`, the
  label costs `-log2 p` bits (**recollected**: arithmetic coding achieves this to within a
  couple of bits for the whole message). The total is the model's summed log-loss, in bits.
- **But the friend needs the model.** Either you send it too (a **two-part code**: model
  first, then the labels with its help), or you both build it as you go, from the labels
  already sent (a **prequential** code, Section 9).

A model **compresses** the training set if the whole message is shorter than the labels as
they are. Three parts of this view are tied to the squiggly line: counting, loss and distance.

Huffman coding is not among them. It builds the best code, one symbol at a time, when some
outcomes are likelier than others (**recollected**: Huffman 1952 [@huffman1952codes]). The floor it approaches is
Theorem 6. The method is not formalised here.

## 2. Setting and notation

- **Bits and nats.** A length in bits uses `log2`. The Lean statements about entropy use the
  natural logarithm, whose unit is the **nat**. Divide nats by `ln 2` for bits.
- **Entropy** of the data: `sum of data_prob × -log(data_prob)`, the average cost per item
  with the true probabilities. **Log-loss** (cross-entropy) of a model: the same sum with
  `-log(model_prob)`.
- **Kraft's inequality.** A code in which no codeword starts another has
  `sum over words of 2^(-length) ≤ 1` (**recollected**: Kraft 1949 [@kraft1949device]). The Lean takes it as an
  assumption, in natural units: `sum of exp(-length) ≤ 1`.
- **A tent** `APPLY_TENT` doubles its input up to `1/2` and comes back down after. A **fold**
  is one tent layer.
- **Travel** is the distance in weight space from the start to the nearest weights that fit,
  and `GET_RESIDUAL` is what is still missing at the start, `labels - predict(start)`.

## 3. An example you can do by hand

Eight inputs, `1, 2, …, 8`, with labels `0 0 1 1 1 1 1 1`. Raw, that is **8 bits**.

**The share of each label.** Six of eight are ones. If the friend knew the share, each label
would cost `-log2(3/4) = 0.415` bits for a one and `-log2(1/4) = 2` bits for a zero:

```
6 × 0.415 + 2 × 2 = 6.49 bits
```

That is the least any single probability can do on these labels (**proved** for one input
with contradicting labels, `cross_entropy_of_contradicting_labels_is_least_at_the_share_of_each_label`,
on the page [Contradicting labels](../../connection-to-double-descent/contradicting-labels/README.md)). But it is not a
saving yet. The friend does not know the share. There are 9 possible counts of ones (0 to 8),
so naming it costs `log2 9 = 3.17` bits, and 9.66 is worse than 8.

**Do it properly.** Send the count, then which arrangement. With six ones among eight there are
28 arrangements:

```
log2 9 + log2 28 = 3.17 + 4.81 = 7.98 bits
```

You can get the same number one label at a time, with Laplace's rule: after `seen` labels with
`ones` ones among them, say the next is a one with probability `(ones + 1) / (seen + 2)`. The
probabilities given to the true labels are `1/2, 2/3, 1/4, 2/5, 3/6, 4/7, 5/8, 6/9`. Their
product is `1/252`, and `252 = 9 × 28`. So 7.98 bits. A 6 to 2 split among 8 labels is hardly
any evidence of anything.

**A rule that uses the inputs.** "Yes above a threshold" or its opposite, thresholds 0 to 8:
18 rules. Only "yes above 2" fits these labels. Send its number, `log2 18 = 4.17` bits, and the
labels cost nothing more. **4.17 bits against 8.** That is compression: the message got short
because a rule from a small family explains the labels.

![Schematic diagram of the example, drawn by the notebook from its numbers: eight boxes labelled 0 0 1 1 1 1 1 1 with a threshold line after the second, and three bars: the labels as they are, 8 bits; the count of ones then which arrangement, 3.17 plus 4.81, 7.98 bits; one rule of 18, 4.17 bits.](three-codes-for-eight-labels-diagram.png)

*The three codes, drawn from the numbers above. Look at the middle bar: paying for the share
eats almost all of the saving the share seemed to give.*

> **Key takeaway.** Count every bit the receiver needs, the model's as well as the labels'.

## 4. Theorem 1: each fold throws away at most one bit

*In plain words:* after `fold_count` folds, at most `2 ^ fold_count` inputs between 0
and 1 can end on the same output. To know which input you started from, `fold_count` bits are enough.

**Rests on 4 theorems of the repository:** `fold_merges_nothing_else`, `tent_keeps_the_unit_interval`, `tent_rises_left_of_the_fold`, `tent_falls_right_of_the_fold`.

```lean
theorem folds_throw_away_at_most_one_bit_each
    (fold_count : ℕ)
    (inputs : Finset ℝ)
    (inputs_in_unit : ∀ input ∈ inputs, input ∈ Set.Icc (0 : ℝ) 1)
    (common_output : ℝ)
    (all_same_output :
      ∀ input ∈ inputs, APPLY_TENT^[fold_count] input = common_output) :
    let input_count := inputs.card
    let input_limit := 2 ^ fold_count  -- each fold at most halves the inputs
    input_count ≤ input_limit := by
```

*Read aloud:* if a set of inputs between 0 and 1 all give the same output after `fold_count`
tents, the set has at most `2 ^ fold_count` members.

*Why it is true.* One fold sends at most two inputs, an input and its mirror image, to one
output (Theorem 5). So folding a set at most halves its size. Do that `fold_count` times and
one point is left.

**The limit is reached.** On a grid of 16,385 inputs the largest set with one output was
exactly 2, 4, …, 256 for 1 to 8 folds (**measured**). At the output 0 it is smaller,
`2 ^ (fold_count - 1) + 1`, from 2 to 129. These are the even grid points that
`tent_layers_zigzag_on_the_grid` sends to 0. The control, a zigzag of three
pieces, merged 729 inputs after 6 folds against the tent's 64.

![Most inputs sharing one output against the number of folds, log scale: the tent's dots lie on the line 2 to the folds, the inputs with output 0 lie below it, and the three-piece control lies far above, reaching 729 at 6 folds.](folds-merge-at-most-two-to-the-folds.png)

*Measured in exact integer arithmetic. The dots sit on the bound and never above it.*

> **Key takeaway.** A fold layer is at most one binary digit of forgetting.

That makes "a layer is one digit, depth is code length" a fair picture for a stack of tents
(**argued**). It is not a statement about layers in general: the three-piece control throws away
more than one bit each time.

### The exact number of folded inputs

The limit of Theorem 1 is reached exactly (**proved**). The set below is built backwards, each fold
taking an input `y` to its two sources `y/2` and `1 − y/2`, and it is every input of the unit
interval with that output (`the_set_built_backwards_is_every_input_with_that_output`).

```lean
theorem exactly_two_to_the_folds_inputs_reach_a_level_between_zero_and_one
    {level : ℝ}
    (level_pos : 0 < level)
    (level_below_one : level < 1)
    (fold_count : ℕ) :
    let inputs := GET_INPUTS_THAT_FOLD_TO level fold_count
    inputs.card = 2 ^ fold_count := by
```

*Read aloud:* exactly `2^L` inputs fold to a level strictly between 0 and 1.

```lean
theorem exactly_half_as_many_plus_one_inputs_fold_to_zero
    (folds_after_the_first : ℕ) :
    let inputs := GET_INPUTS_THAT_FOLD_TO 0 (folds_after_the_first + 1)
    inputs.card = 2 ^ folds_after_the_first + 1 := by
```

*Read aloud:* for `L ≥ 1` folds, exactly `2^(L−1) + 1` inputs fold to zero.

*Why it is true.* The two sources of `y` are one only when `y = 1`. A level between 0 and 1 never
meets 1 on the way back; the level 0 meets it at every step after the first. The figure above
shows both counts.

> **Key takeaway.** The one-bit limit is met exactly.

## 5. Describing a trained model: distance as bits

To send someone a trained model you could send its weights. If they already have the starting
weights, you need only the change. In the standard account the cost of that, at a precision
`noise_scale`, goes as the squared distance over `2 × noise_scale²` (**recollected**: Hinton and
van Camp 1993 [@hinton1993keeping]; it is the divergence between two Gaussians of the same width, and it is the
quantity in PAC-Bayes bounds). Here the formula is a **definition**, not a theorem:

```lean
noncomputable def GET_DESCRIPTION_LENGTH
    {Weights : Type*} [NormedAddCommGroup Weights]
    (noise_scale : ℝ)
    (start_weights weights : Weights) : ℝ :=
  ‖weights - start_weights‖ ^ 2 / (2 * noise_scale ^ 2)  -- Gaussian code: squared distance over 2 variances
```

With it, two results about the travel read as statements about compression. Both are for models
linear in their weights.

### Theorem 2. Gradient descent finds the fit that is cheapest to describe

*In plain words:* among all weights that fit the training set exactly, the ones plain gradient
descent reaches take the fewest bits.

**Rests on 3 theorems of the repository:** `gradient_descent_fit_is_the_nearest_fit`, `gradient_descent_stays_in_the_directions_of_the_features`, `moving_along_the_features_is_moving_least`.

```lean
theorem gradient_descent_finds_the_cheapest_fit_to_describe
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (start_weights : Weights)
    (step_count : ℕ)
    (trained_fits :
      predict ((TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count]
        start_weights) = labels)
    {other_weights : Weights}
    (other_fits : predict other_weights = labels)
    (noise_scale : ℝ) :
    let trained_weights :=
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count]
        start_weights
    let trained_length :=
      GET_DESCRIPTION_LENGTH noise_scale start_weights trained_weights
    let other_length :=
      GET_DESCRIPTION_LENGTH noise_scale start_weights other_weights
    trained_length ≤ other_length := by
```

*Read aloud:* if gradient descent from the start fits the labels after `step_count` steps, no
other weights that fit them have a shorter description.

*Why it is true.* Every step of gradient descent adds a combination of the features. So the
total move lies in the directions of the features, and among all fits that is the nearest one
(the chapter [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md)). The description length grows with distance.

The hypothesis `trained_fits` asks for an exact fit after finitely many steps. In the experiment
the fit is exact to a largest vertical error of `9.4e-11`: 453.1 nats, and none of 2,000 other
exact fits was cheaper (smallest ratio 1.000001). The control, a different learning rate for each
weight, also fitted (vertical error `9.9e-11`) but ended at 738.6 nats, 1.63 times dearer
(**measured**, one seed, 10 points, 30 features).

![Two panels against the training step. Left: the largest vertical error of plain gradient descent and of unequal rates both fall to 1e-10. Right: the description length of plain descent levels at about 453 nats, on the cheapest of 2000 other fits, and unequal rates level at about 739.](gradient-descent-finds-the-cheapest-description.png)

*Both runs fit the labels. Only one is cheap. The loss cannot tell them apart.*

> **Key takeaway.** Plain gradient descent from the start picks the short message among the fits; an optimiser with other rates need not.

### Theorem 3. Stronger features give a shorter description

*In plain words:* if the features are orthogonal on the training points, each of the same
strength, the cost of the nearest fit is the squared error at the start divided by
`2 × noise_scale² × strength`.

**Rests on 3 theorems of the repository:** `travel_equals_residual_over_root_of_squared_length`, `outputs_change_at_most_root_of_squared_length_times_step`, `pulling_back_scales_the_squared_length`.

```lean
theorem bigger_model_fit_is_cheaper_to_describe
    {predict : Weights →L[ℝ] Outputs}
    {strength : ℝ}
    (features_are_tight : HAS_TIGHT_FEATURES predict strength)
    (strength_pos : 0 < strength)
    (labels : Outputs)
    (start_weights : Weights)
    (noise_scale : ℝ) :
    let travel := GET_TRAVEL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights
    let residual :=
      GET_RESIDUAL (predict : Weights →ₗ[ℝ] Outputs) labels start_weights
    let travel_cost := travel ^ 2 / (2 * noise_scale ^ 2)
    let error_cost  := ‖residual‖ ^ 2 / (2 * noise_scale ^ 2 * strength)
    travel_cost = error_cost := by
```

*Read aloud:* travel squared over twice the precision squared equals error squared over twice
the precision squared times the strength.

*Why it is true.* With orthogonal features, `predict(adjoint(v)) = strength × v`, so a unit of weight change moves the outputs by
at most `√strength`, and by exactly that along the features. The travel is the residual over `√strength`.

The theorem's Lean name speaks of a bigger model, but its statement has only the strength. That
strength grows with the number of features when each has a fixed size is an extra step
(**argued**). The measured costs equal the formula to `8e-16` over 8 strengths from 0.1 to 100.

**One prediction failed.** The control, random features of the same average size, was predicted
to miss the formula by more than 5 per cent at every strength. Its smallest miss was 3.1 per cent
(largest 259 per cent). The formula does need orthogonal features, but a random draw can land
near it by chance.

![Description length against the strength of the features on log scales: measured dots for orthogonal features lie on the falling formula line from about 7000 nats to 200; crosses for random features of the same scale scatter above and below it.](stronger-features-give-a-shorter-description.png)

*Dots: orthogonal features, on the line (true by construction, an identity for such features).
Crosses: the control, each drawn at the line times its own ratio of cost to formula, so its
height shows the miss and not its own length in nats.*

> **Key takeaway.** For a linear model the nearest fit is cheaper to describe when its features are orthogonal, equally strong, and stronger.

This is the squiggly line theorem's "distance to move", counted in bits. In the description
length view it is why a bigger model can generalise better: it needs less weight change, so it
takes fewer bits to say what it learned (**argued**; no bound on test error is derived from
this length).

## 6. What a fold forgets

These are two facts about one tent. Theorem 1 uses the second; the first is its converse.

### Theorem 4. A fold gives an input and its mirror image the same output

*In plain words:* the tent cannot tell `input` from `1 - input`.

**Rests on 2 theorems of the repository:** `tent_rises_left_of_the_fold`, `tent_falls_right_of_the_fold`.

```lean
theorem fold_merges_an_input_with_its_mirror
    {input : ℝ}
    (input_nonneg : 0 ≤ input)
    (input_le_one : input ≤ 1) :
    let mirror_output := APPLY_TENT (1 - input)  -- the mirror image of the input
    let output        := APPLY_TENT input
    mirror_output = output := by
```

*Read aloud:* for an input between 0 and 1, the tent of its mirror is the tent of the input.

*Why it is true.* On the left the tent doubles the input. On the right it is `2 - 2 × input`.
Swapping the input for its mirror swaps the two formulas. The bit that is lost is "which half
was I in".

On 100,001 inputs the largest gap was `1.1e-16`, rounding (true by
construction: the tent that was coded is symmetric). A tent with its fold at 0.4, the
control, had a gap of up to 0.333 (**measured**).

![The tent and the tent of the mirror input drawn on top of each other, with a gap line at zero for the fold at 0.5, and a two-humped gap up to 0.33 for the fold at 0.4.](a-fold-gives-the-mirror-the-same-output.png)

*The dashed line covers the tent. The orange control shows what a fold in the wrong place does.*

> **Key takeaway.** A centred fold forgets which half the input was in.

### Theorem 5. It merges nothing else

*In plain words:* two inputs with the same output are equal or are mirror images.

**Rests on 2 theorems of the repository:** `tent_rises_left_of_the_fold`, `tent_falls_right_of_the_fold`.

```lean
theorem fold_merges_nothing_else
    {input other_input : ℝ}
    (input_mem : input ∈ Set.Icc (0 : ℝ) 1)
    (other_input_mem : other_input ∈ Set.Icc (0 : ℝ) 1)
    (same_output : APPLY_TENT other_input = APPLY_TENT input) :
    let are_equal  := other_input = input
    let are_mirror := other_input = 1 - input
    are_equal ∨ are_mirror := by
```

*Read aloud:* if two inputs between 0 and 1 give the same tent output, one is the other or its
mirror.

*Why it is true.* There are four cases: each input left or right of the fold. In each, the
formulas are linear, and solving them gives equality or the mirror.

On 4,097 grid inputs, one fold had no shared output other than mirror pairs. Two folds, the
control, had 1,024 (**measured**).

![Number of outputs against how many grid inputs share them: one fold has 2048 outputs shared by two inputs and one output with a single input; two folds have 1023 outputs shared by four inputs.](only-the-mirror-shares-an-output.png)

*One fold: groups of two. Two folds: groups of four.*

> **Key takeaway.** One fold loses exactly the mirror, and nothing more.

## 7. The loss as a number of bits

### Theorem 6. No code is shorter than the entropy

*In plain words:* whatever code you invent, if it can be decoded, its average length is at least
the entropy of the data.

**Rests on 1 theorem of the repository:** `gibbs`.

```lean
theorem no_code_beats_the_entropy
    (data_prob : Outcomes → ℝ)
    (code_length : Outcomes → ℝ)
    (data_prob_nonneg : ∀ i, 0 ≤ data_prob i)
    (data_total_is_one : ∑ i, data_prob i = 1)
    (kraft_holds : ∑ i, Real.exp (-code_length i) ≤ 1) :
    let entropy         := ∑ i, data_prob i * -Real.log (data_prob i)
    let expected_length := ∑ i, data_prob i * code_length i
    entropy ≤ expected_length := by
```

*Read aloud:* for code lengths that satisfy Kraft's inequality, the average length is at least
the entropy.

*Why it is true.* Read `exp(-length)` as the probabilities of a model. Kraft says they add to at
most one. The average length is then that model's log-loss, and Theorem 8 applies.

On 2,000 random distributions of 2 to 64 outcomes, Huffman's code was always above the entropy
(smallest excess 0.0014 bits) and always below entropy plus one bit (largest excess 0.999). The
control, ideal lengths rounded down, breaks Kraft's rule and went below the entropy in all 2,000
(**measured**).

![Average code length against the entropy of 2000 distributions: Huffman codes lie between the entropy line and the line one bit above; rounded-down lengths lie below the entropy line.](no-code-is-shorter-than-the-entropy.png)

*Nothing decodable is below the green line.*

> **Key takeaway.** There is a floor on compression, and it is a property of the data.

### Theorem 7. A code shortens only a small share of the strings

*In plain words:* fix the model before you see the labels. Among all possible lists of labels, at
most one in `2^k` can be written `k` bits shorter than by the uniform code, however large the model.

**Rests on 1 theorem of the repository:** `few_strings_get_a_short_code`. That first statement
rests only on Mathlib. Both are shown.

```lean
theorem few_strings_get_a_short_code
    (chance : Strings → ℝ)
    (chance_nonneg : ∀ string, 0 ≤ chance string)
    (chances_add_to_at_most_one : ∑ string, chance string ≤ 1)
    {threshold : ℝ}
    (threshold_pos : 0 < threshold) :
    let strings_with_a_short_code :=
      Finset.univ.filter fun string => threshold ≤ chance string
    (strings_with_a_short_code.card : ℝ) ≤ 1 / threshold := by
```

```lean
theorem a_code_shortens_only_a_small_share_of_the_strings
    [Nonempty Strings]
    (chance : Strings → ℝ)
    (chance_nonneg : ∀ string, 0 ≤ chance string)
    (chances_add_to_at_most_one : ∑ string, chance string ≤ 1)
    {saving : ℝ}
    (saving_pos : 0 < saving) :
    let string_count := (Fintype.card Strings : ℝ)
    let strings_with_a_shorter_code :=
      Finset.univ.filter fun string => saving / string_count ≤ chance string
    (strings_with_a_shorter_code.card : ℝ) / string_count ≤ 1 / saving := by
```

*Read aloud:* at most `1 / threshold` strings have chance `threshold` or more; and the strings
whose chance is `saving` times the uniform chance or more are at most the share `1 / saving`.

*Why it is true.* The chances add to at most one. If more than `1 / threshold` strings each had
`threshold` or more, their sum would pass one. For the second statement, take `threshold` to be
`saving / string_count`. With two labels, `saving = 2^k` is a code `k` bits shorter. A uniformly
random list is any one of them with equal chance, so the share is also a probability.

**Measured** on all 65,536 lists of 16 labels, with nothing sampled. For Laplace's rule and for an
average over threshold rules (chances adding to 1), the limit held at every threshold and every
`k`. Laplace saves 4 bits or more on 274 lists, a share of 0.0042 against a limit of 0.0625, as
predicted. The control picks the threshold rule after seeing the labels and does not pay for it.
Its "chances" add to 32, it breaks the first limit at threshold 1 with 32 lists, and it breaks the
second for `k` from 12 to 16.

![Share of all lists of 16 labels that save k bits or more, log scale: Laplace's rule and the average of threshold rules stay below the line 2 to the minus k; the unpaid rule is a level line at 2 to the minus 11 that crosses it after 11 bits.](short-codes-are-rare.png)

*Honest predictors stay under the green line. A rule chosen for free crosses it.*

> **Key takeaway.** A short code is rare by luck, provided everything the model learned from these labels is paid for.

The chance here is a chance for the whole list, fixed in advance. A model trained on the labels it
then scores is not one (Section 9).

### Theorem 8. No model's log-loss is below the entropy

*In plain words:* the average log-loss of any model is at least the entropy of the data.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem gibbs
    (data_prob : Outcomes → ℝ)
    (model_prob : Outcomes → ℝ)
    (data_prob_nonneg : ∀ i, 0 ≤ data_prob i)
    (model_prob_pos : ∀ i, 0 < model_prob i)
    (model_total_le : ∑ i, model_prob i ≤ ∑ i, data_prob i) :
    let entropy  := ∑ i, data_prob i * -Real.log (data_prob i)
    let log_loss := ∑ i, data_prob i * -Real.log (model_prob i)
    entropy ≤ log_loss := by
```

*Read aloud:* for model probabilities that are positive and add to no more than the data's,
log-loss is at least entropy.

*Why it is true.* `log x ≤ x - 1`. Apply it to `model_prob / data_prob`, multiply by
`data_prob`, and add up. This is **Gibbs' inequality**.

So "maximum compression" has an exact meaning for a model: the lowest loss any model can reach.
In 20,000 random cases the smallest excess over the entropy was `8e-9` nats. The control,
probabilities that add to 1.5, went below the entropy in 15,979 (**measured**).

![Histogram of log-loss minus entropy: models whose probabilities add to 1 are all at or above zero; those adding to 1.5 are mostly below zero.](no-model-beats-the-entropy.png)

*Left of the dashed line only the control appears.*

> **Key takeaway.** An expected log-loss below the entropy means something is wrong: probabilities that do not add to one, or labels that leaked.

The leak is Section 9's subject. The entropy here is that of the true label given what the model
is told. The training set's own share of labels is not it.

## 8. Counting names, and a cap on each label

### Theorem 9. Digits name at most 2 to the digits things

*In plain words:* with `digit_count` binary digits you can tell apart at most `2 ^ digit_count`
things.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem digits_name_at_most_two_to_the_digits_things
    {Items : Type*}
    (items : Finset Items)
    {digit_count : ℕ}
    (code : Items → Fin digit_count → Bool)
    (code_is_injective : Set.InjOn code items) :
    let item_count := items.card
    let name_count := 2 ^ digit_count  -- each digit is one of two values
    item_count ≤ name_count := by
```

*Read aloud:* if each item has its own string of digits, there are no more items than strings.

*Why it is true.* Different items have different strings, and there are `2 ^ digit_count` strings.
To tell `k` things apart you need at least `log2 k` digits. With every outcome equally likely,
that is the whole theory of compression.

The count of strings (2 to 4,096 for 1 to 12 digits) is **by construction, cannot fail**, and is
not evidence. What can fail is the idea that "one weight" means "few bits". The control, one
**real** weight in `sign(sin(weight × input))`, gave all 256 labellings of 8 inputs
(**measured**; each weight was built so that its digits spell the labels). A real number holds any number of digits. Count bits, not parameters.

![Number of things that can be named against the number of binary digits, a doubling line; a dashed level line at 256 shows one real weight producing as many labellings as 8 digits.](digits-name-at-most-two-to-the-digits.png)

*The line is counted, not measured. The dashed line is the control: one weight, worth 8 digits here, and more for more inputs.*

> **Key takeaway.** Parameters are not bits; only weights of fixed precision can be counted.

The same counting says a network of `bit_count` bits cannot memorise every labelling
of more than `bit_count` inputs (**proved**, `memorising_needs_one_bit_per_stored_bit`, in the chapter
[Capacity and compression](../capacity-and-compression/README.md)). Networks with room do memorise random
labels (**recollected**: Zhang et al. 2017 [@zhang2017rethinking]).

### Theorem 10. A little uniform guess caps the cost of a label

*In plain words:* mix every prediction with a uniform guess over the classes, with a small share
`mix`. Then no label can cost more than `log2(class_count / mix)` bits, however wrong the model is.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem mixing_in_a_uniform_guess_caps_the_cost_of_a_label
    {model_chance mix class_count : ℝ}
    (model_chance_nonneg : 0 ≤ model_chance)
    (mix_pos : 0 < mix)
    (mix_le_one : mix ≤ 1)
    (class_count_pos : 0 < class_count) :
    let mixed_chance := mix / class_count + (1 - mix) * model_chance
    let cost_in_bits := -logb 2 mixed_chance
    cost_in_bits ≤ logb 2 (class_count / mix) := by
```

*Read aloud:* minus the base-two logarithm of the mixed chance is at most the base-two logarithm
of the class count over the share.

*Why it is true.* The mixed chance of any label is at least `mix / class_count`, the uniform part.
The logarithm only grows with its argument.

**Measured.** By formula, over model chances from 0 to 1, four shares and 2, 10 and 1,000 classes,
no cost passed the cap, and at a model chance of 0 it equalled it (7.644 bits for 2 classes and
share 0.01). The control, the cap `log2(1 / mix)` that forgets the classes, was passed by up to
9.97 bits. On the network of Section 9 with random labels (one seed, share 0.1, cap 4.32 bits), 110
of 248 unmixed labels cost more than the cap, the worst 39.7 bits. Mixed, none did (true by construction), and the
prequential cost fell from 6.17 to 2.17 bits a label.

![Left: cost of a label against the chance the model gave, the unmixed cost rising without limit and the mixed costs levelling at dashed caps. Right: per-label costs of a network on random labels sorted, unmixed reaching 40 bits and mixed levelling at 4.32 bits.](mixing-caps-the-cost-of-a-label.png)

*The dashed lines are the caps. The mixed curves stop there.*

> **Key takeaway.** A predictor scored by code length should never say zero.

The theorem caps each label. It does not say that mixing lowers the total: a label the model gets
right costs a little more, at most `-log2(1 - mix)` bits (**argued**).

## 9. Predicting one label at a time, and test error

### The prequential code

Predict label 1 with no data. Send it. Train on it, predict label 2, send it. Continue. The
friend runs the same training and reads each label off your bits, so no model has to be sent
(**recollected**: Dawid's prequential principle, 1984 [@dawid1984prequential]). The total length is

```
sum over n of  -log2 (probability the model trained on labels 1..n-1 gives to label n)
```

In practice you train a new network after each block of labels, not after each label.

**It is a decodable code.** The product of the one-step probabilities is a probability for the
whole string, so the lengths satisfy Kraft with equality (**argued**). For 12 labels, over all
4,096 strings, `sum 2^(-length)` was (true by construction, a product of conditional
probabilities) 1.000000000000 for Laplace's rule and for an average over
threshold rules. A predictor that looks at the label it is about to code, the control, summed to
5.00: it "compresses" by cheating (**measured**).

Its chances add to one over all strings, and the length of Laplace's rule is exact (**proved**).

```lean
theorem chances_of_a_next_label_predictor_add_to_one_over_all_strings
    {Labels : Type*} [Fintype Labels]
    (predict : List Labels → Labels → ℝ)
    (next_chances_add_to_one : ∀ seen, ∑ label, predict seen label = 1)
    (length : ℕ)
    (seen : List Labels) :
    ∑ string : Fin length → Labels,
      GET_CHANCE_OF_STRING predict seen (List.ofFn string) = 1 := by
```

*Read aloud:* if each next-label chance adds to one over the labels, the products add to one over all
strings of any length.

*Why it is true.* Sum over the last label first: its chances add to one, which leaves the same sum
for strings one label shorter.

```lean
theorem code_length_of_laplaces_rule
    (string : List Bool) :
    let chance := GET_CHANCE_OF_STRING PREDICT_BY_LAPLACE [] string
    let length := string.length
    let ones := string.count true
    let bits := -logb 2 chance
    bits = logb 2 (length + 1) + logb 2 (length.choose ones) := by
```

*Read aloud:* Laplace's rule costs `log₂(n + 1) + log₂ C(n, ones)` bits.

*Why it is true.* The product of the one-step chances is `ones! × zeros! / (n + 1)!`
(`laplaces_rule_gives_a_string_one_over_length_plus_one_times_choose`).

> **Key takeaway.** Predicting in turn gives an honest code: no model has to be sent.

### Training loss against code length

A network with 256 hidden units, 256 training inputs of 20 numbers, trained with Adam and no
weight decay (**measured**, one seed; blocks of 8, 8, 16, 32, 64, 128 labels):

| labels | training loss, bits a label | prequential, bits a label | accuracy on 5,000 new inputs |
|---|---|---|---|
| structured (sign of three of the numbers) | 0.00006 | 0.94 | 91% |
| random | 0.0003 | 6.17 | 50% |

The training loss says both are memorised almost free. The code length says the structured
labels carry something and the random ones carry nothing. Past 64 training labels, the
structured blocks cost 0.61 and then 0.56 bits a label.

**A prediction failed.** The structured labels were predicted to cost below 0.7 bits a label.
They cost 0.94: the early blocks are expensive, because an unregularised network is sure and
wrong on small data. For the same reason random labels cost 6 bits, six times more than
refusing to guess. Mixing in a uniform guess with share 0.1 brings it to 2.17 bits (Theorem 10, **measured**).

![Left: bits per label in each block against labels seen, structured labels falling below one bit after 64, random labels rising to about 6. Right: training loss near zero for both kinds, prequential 0.94 for structured and 6.17 for random.](training-loss-hides-what-code-length-shows.png)

*Left, the block costs. Right, the same two networks judged two ways.*

### Choosing a setting

Six weight decays, structured labels, medians of three seeds (**measured**):

| weight decay | 0 | 0.001 | 0.01 | 0.03 | 0.1 | 0.3 |
|---|---|---|---|---|---|---|
| prequential, bits a label | 0.88 | 0.45 | **0.40** | 0.41 | 0.56 | 0.98 |
| training loss, bits a label | **0.00006** | 0.0074 | 0.073 | 0.18 | 0.42 | 1.00 |
| test log-loss, bits a label | 0.44 | 0.21 | **0.19** | 0.25 | 0.47 | 1.00 |
| test error, share wrong | 0.087 | 0.065 | 0.055 | **0.054** | 0.063 | 0.51 |

The shortest code picked the setting with the lowest test log-loss. The lowest training loss
picked no weight decay at all, which tests at 0.44 against 0.19. The rank correlation with test
log-loss was 0.89 for the code length, as predicted (at least 0.7). **The other half failed:** the
training loss had 0.60, not below 0.3, because the largest decay is bad on both.

![Two scatter plots of test log-loss against prequential bits per label and against training loss, one point for each of six weight decays. Against code length the points rise together; against training loss the setting with the smallest loss is not the best on test.](choosing-a-setting-by-code-length.png)

*Six settings on one task: enough to show how the two measures differ, not how often.*

### A short description bounds the test error

Suppose each rule of a finite family, fixed before seeing the data, has a yes-or-no description, and
no description starts another. Then with probability at least `1 - failure_chance` over `example_count` examples drawn independently from
the distribution that defines the true error, every rule has, with `description_bits` the length of its own description
(**proved** below; the Occam bound of Blumer and others, 1987 [@blumer1987occam])

```
true error ≤ training error
             + sqrt((description_bits × ln 2 + ln(1 / failure_chance)) / (2 × example_count))
```

This is why compression and generalisation go together. A rule that takes few bits was one of few
candidates, so it could not have fitted the examples by luck.

```lean
theorem occam_bound_with_training_errors_for_prefix_free_descriptions
    {Examples Rules : Type*} [Fintype Examples] [DecidableEq Examples]
    [Fintype Rules]
    (chance : Examples → ℝ)
    (chance_nonneg : ∀ x, 0 ≤ chance x)
    (chances_add_to_one : ∑ x, chance x = 1)
    (is_wrong : Rules → Examples → Prop)
    [∀ rule, DecidablePred (is_wrong rule)]
    (description : Rules → List Bool)
    (no_description_starts_another : ∀ rule other,
      description rule <+: description other → rule = other)
    {sample_size : ℕ}
    (sample_size_pos : 0 < sample_size)
    {failure : ℝ}
    (failure_pos : 0 < failure)
    (failure_le_one : failure ≤ 1) :
    let true_error := fun rule =>
      ∑ x ∈ Finset.univ.filter (is_wrong rule), chance x
    let training_error := fun rule (sample : Fin sample_size → Examples) =>
      ((Finset.univ.filter fun i => is_wrong rule (sample i)).card : ℝ)
        / sample_size
    let allowance := fun rule =>
      √(((description rule).length * log 2 + log (1 / failure))
        / (2 * sample_size))
    let misleading_samples := Finset.univ.filter
      fun sample : Fin sample_size → Examples =>
        ∃ rule, training_error rule sample + allowance rule < true_error rule
    ∑ sample ∈ misleading_samples, ∏ i, chance (sample i) ≤ failure := by
```

*Read aloud:* the total chance of the samples on which some rule's true error is above its training
error plus the allowance is at most the failure chance.

*Why it is true.* Hoeffding's lemma bounds the chance for one rule by the failure chance times
`2^(−length)`, and by Kraft's inequality those powers add to at most one
(`the_kraft_sum_of_prefix_free_descriptions_is_at_most_one`). For rules that get the whole sample
right the bound is sharper, `(length ln 2 + ln(1/failure_chance)) / example_count`, without the
square root (**proved**, `occam_bound_for_prefix_free_rule_descriptions`).

**Measured** with rules that guess at random, so every rule's true error is one half (100
examples, 2,000 draws): the best of 1,024 rules had a training error of 0.34. The bound with the
rule count in it fell below 0.5 in 0.3% of draws (allowed: 5%). The control, the same bound
without the count, fell below 0.5 in 99.75%, and already in 8.8% for 16 rules.

![Error against the bits that name the rule: training error of the best rule falls from 0.50 to 0.34; the bound that pays for the count stays above the true error of 0.5; the bound that does not pay crosses below 0.5 after about 6 bits.](short-descriptions-bound-the-test-error.png)

*The training error falls only because more rules were tried. The paid-for bound is not fooled.*

> **Key takeaway.** Pay for the name of the rule you pick.

## 10. What to do with it

- **Read your loss in bits, against a baseline.** Sum the log-loss over the items and divide by
  `ln 2`. Compare with what the label shares alone would cost. No gain over that means the model
  has learnt nothing about the inputs that you can show (**argued**; the floor is **proved**,
  `gibbs`).
- **A code shorter than the uniform code is evidence.** For a predictor fixed before the labels, saving
  `k` bits by luck happens for at most one labelling in `2^k` (**proved**, Theorem 7). This is against
  the uniform code, not against the label shares.
- **Never read compression off the training loss.** Here it was 0.0003 bits a label on labels
  with nothing in them (**measured**).
- **Report a prequential code length.** Split the training set, in a random order, into blocks
  that double. For each block, train from scratch on everything before it, then add up `-log2 p`
  on the block. Charge the first block `log2 (number of classes)` a label. Divide by the number of
  labels. It needs no held-out set, and it chose the best weight decay here (**measured**, six
  settings, three seeds). If training time grows with the data, all the blocks together cost
  about as much as one full run (**argued**).

```python
ends = [8, 16, 32, 64, 128, 256]
bits = ends[0] * math.log2(class_count)
for start, end in zip(ends, ends[1:]):
    model = train(inputs[:start], labels[:start])      # fresh model each time
    bits += cross_entropy(model(inputs[start:end]), labels[start:end], reduction="sum") / math.log(2)
bits_per_label = bits / ends[-1]
```

- **A cost above the baseline means overconfidence.** 6.17 bits against 1 (**measured**). Use
  weight decay or stop early.
- **Mix a little uniform guess into each prediction** when you score by code length. It caps the cost
  of one label at `log2(class_count / mix)` bits (**proved**, Theorem 10). Choose the share before you
  see the labels you score (**argued**).
- **Pay for every choice made on the same data.** If you pick the best of 1,000 settings on a
  validation set of 10,000 items, the optimism can reach about
  `sqrt((ln 1000 + ln 20) / 20000) = 0.022` in error (**proved**, Section 9, with 10-bit names; the effect
  **measured** on random rules).
- **Count the model too.** A two-part code that leaves out the model is not a saving (Section 3:
  6.49 bits looked like a gain, 9.66 was the true cost).
- **Do not read a parameter count as a bit count.** One real weight labelled 8 inputs in every way
  (**measured**). Weights stored in `b` bits can be counted (**proved**,
  `digits_name_at_most_two_to_the_digits_things`).
- **For a linear model, plain gradient descent gives the cheapest fit to describe**
  (**proved**, Theorem 2). Per-weight rates, as in Adam, give up that guarantee (**measured**,
  1.63 times dearer for one set of rates; whether Adam itself does is **open** here).
- **Treat a log-loss below the entropy as a bug** (**proved** that it cannot happen with honest
  probabilities).

## How this meets the squiggly line

The squiggly line theorem measures how far a model must move to pass through the data. Here that
distance, squared and divided by a precision, is a number of bits (a definition). Theorem 2 says
gradient descent takes the shortest such message and Theorem 3 says stronger features shorten it.
The folds of the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md), which make a curve squiggly,
forget at most a bit each.

## What is not shown

- **Kraft's inequality itself**, and Huffman's method. Kraft's is assumed in Theorem 6.
- **That log-loss is a code length.** The floor is proved. The coding method that turns a model
  into a message of that length is recollected.
- **The Gaussian formula.** That description length goes as squared distance is a definition.
  Proving it needs Gaussian measures. It also does not count `noise_scale` or the starting weights.
- **PAC-Bayes, and a bound from Theorem 2's length.** The Occam bound of Section 9 is for a finite
  family with yes-or-no descriptions. The squared distance of Theorem 2 is not such a description:
  it needs a prior over real weights and PAC-Bayes, which is not written. **open** here.
- **The prequential code**: its chances add to one and Laplace's rule has the stated length
  (**proved**, Section 9). The coding method that writes a message of that length is recollected.
- **The best single probability for many classes** being the class shares: only two classes are **proved**.
- **Gradient descent in the limit.** Theorem 2 needs an exact fit after finitely many steps.
- **Theorem 7 compares with the uniform code only.** It says nothing about beating the label shares.
  Theorem 10 caps one label and says nothing about the average.
- **Theorems 2 and 3 are about models linear in their weights.** Theorem 2 also needs an exact fit
  after a finite number of steps. Theorem 3 needs orthogonal features of equal strength and says
  nothing about model size. Networks trained in every layer are **open**.
- **One task.** The network experiments use one synthetic task, 256 labels, and one to three seeds.
- **Three predictions failed:** the random-features control of Theorem 3 (3.1% against over 5%),
  the structured prequential cost (0.94 against below 0.7), and the training loss correlation
  (0.60 against below 0.3).
- **Units.** The entropy theorems are in natural units. Divide by `ln 2` for bits.

## Run it yourself

```
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/code-length/code_length.ipynb
```

[`code_length.ipynb`](code_length.ipynb) runs on a CPU in about two minutes. It prints 40 checks,
37 of which passed (some of them cannot fail, as said where they are quoted), saves its numbers in `code_length_results.json` and draws the figures above.

## Check yourself

1. A stack of 5 tent layers gives the same output for 40 different inputs between 0 and 1. Can it?
2. A binary classifier has a summed training log-loss of 3 nats on 1,000 items. Does it compress
   the labels to about 4 bits?
3. You choose one of 64 checkpoints by its error on 500 validation items. Roughly how optimistic
   can that error be, with a 5% failure chance?
4. A predictor was fixed before seeing 100 yes/no labels. On how large a share of all possible labellings
   can it save 10 bits or more over the uniform code?
5. With 10 classes and a mixing share of 0.01, what is the most one label can cost?

**Answers.** (1) No. At most `2^5 = 32`, by `folds_throw_away_at_most_one_bit_each`. (2) Not shown.
Three nats is `3 / ln 2 = 4.3` bits for the labels given the model, but the model has to be sent or
built as you go. The prequential length is the number to report. (3) About
`sqrt((ln 64 + ln 20) / 1000) = sqrt(7.15 / 1000) = 0.085`, by the proved bound of Section 9.
(4) At most `2^-10`, under one in a thousand, by `a_code_shortens_only_a_small_share_of_the_strings`.
(5) `log2(10 / 0.01) = 9.97` bits, by `mixing_in_a_uniform_guess_caps_the_cost_of_a_label`.

## Key takeaways

- **Theorem 1.** A fold layer forgets at most one bit.
- **Theorem 2.** If plain gradient descent reaches an exact fit, that fit is the cheapest to describe.
- **Theorem 3.** Stronger orthogonal features make that description shorter.
- **Theorems 4 and 5.** A fold forgets the mirror and nothing else.
- **Theorem 6.** No decodable code beats the entropy.
- **Theorem 7.** A code saves `k` bits by luck on at most one labelling in `2^k`.
- **Theorem 8.** No model's log-loss beats the entropy.
- **Theorem 9.** `b` bits name at most `2^b` things; a real weight is not a few bits.
- **Theorem 10.** Mixing in a uniform guess caps the cost of every label.
- **The practice.** Measure compression by predicting each label before the model has seen it.

## Our contributions

Three failed predictions on this page are original findings of its own runs; the theorems
are known.

- **Negative result.** Random features of the same average size were predicted to miss the
  formula for orthogonal features by more than 5 per cent at every strength. The smallest miss
  was 3.1 per cent. **failed**.
- **Negative result.** Structured labels were predicted to cost below 0.7 bits a label in the
  prequential code. They cost 0.94 (one seed). **failed**.
- **Negative result.** The training loss was predicted to have a rank correlation below 0.3
  with the test log-loss across six weight decays. It was 0.60 (medians of 3 seeds).
  **failed**.
- **New measurement.** On random labels the training loss was 0.0003 bits a label and the
  prequential code length 6.17 bits a label (one seed). **measured**.
- **New proof in Lean.** Gradient descent on a model linear in its weights gives, when it fits exactly,
the fit with the shortest description under a squared-distance cost, and no code beats the
  entropy; the proofs checked by Lean (`gradient_descent_finds_the_cheapest_fit_to_describe`,
  `no_code_beats_the_entropy`) were written for this book. **proved**.
- **New proof in Lean.** The Occam bound for prefix-free descriptions, the length of Laplace's rule,
  and the exact number of inputs that fold to one level; the proofs checked by Lean
  (`occam_bound_with_training_errors_for_prefix_free_descriptions`,
  `exactly_half_as_many_plus_one_inputs_fold_to_zero`) were written for this book. **proved**.
- **Known.** Source coding and Gibbs' inequality (Shannon 1948; Kraft 1949), and minimum
  description length (Rissanen 1978).
- **Known.** Prequential coding (Dawid 1984), the description length of weights (Hinton and
  van Camp 1993) and the Occam bound (Blumer and others 1987).

## Bibliography

- [@zhang2017rethinking]
- [@shannon1948communication]
- [@rissanen1978shortest]
- [@huffman1952codes]
- [@kraft1949device]
- [@hinton1993keeping]
- [@dawid1984prequential]
- [@blumer1987occam]
