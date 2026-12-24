# Capacity and compression

**In the repository:**
[`Capacity.lean`](../kernel-trick/Capacity.lean),
[`Bottleneck.lean`](Bottleneck.lean),
[`CodeLength.lean`](../../fundamentals-batches-small-steps-and-budgets/compute-budget/CodeLength.lean),
[`Mixtures.lean`](Mixtures.lean),
notes [`capacity.md`](../capacity/README.md),
[`information-bottleneck.md`](../information-bottleneck/README.md) and
[`code-length.md`](../code-length/README.md).
**You need:** the chapters [Folds](../../connection-to-the-wind-tunnel/folds/README.md), [Travel](../../why-networks-obey-it/travel/README.md) and [Three ways to combine slope](../../a-map/combining-slope/README.md).

> **Why it matters.** A large network can memorise random labels. Counting says how much any model can
> store and how much it must throw away.
>
> **Where it fits.** A fundamental about limits on models, after the pages on slope. [Storage capacity:
> what a network can memorise](../capacity/README.md) and the two pages after it go further.

## Preliminaries

You need these words first:

- a weight, one number a model can set, and a label, the answer asked of one data point;
- [travel](../../front-and-back-matter/preliminaries/README.md#travel), how far the weights have to move, used in "What it explains";
- [the kernel](../../why-networks-obey-it/the-kernel/README.md), where one weight for each data point was the threshold;
- a fold, of the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md);
- a bit, one yes or no. `n` bits spell out `2 ^ n` different settings.

## The idea

People who train models know that a big enough network can memorise its
training set, even when the labels are random. They also know that a
network can learn a pattern far smaller than the data. Two questions sit
under this. How much can a network store? And how much does it have to
throw away on the way to an answer?

Both have answers that are only counting. The chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) showed that a stack of
folds draws a zigzag with exponentially many turns, so it is tempting to
think depth stores exponentially much. It does not. **Storing** arbitrary
answers costs one parameter, or one bit, for each. **Expressing** a
pattern with structure can be far cheaper.

> To memorise every possible set of labels, a model needs one weight for
> each data point, and a network needs one bit of weights for each answer.

## An example you can do by hand

Every number in this example is a count: of data points, weights, labels,
bits, settings, birds, colours, places or layers. None is a distance or a
height.

Take 20 data points and a model that is linear in its weights, with 19
weights. Some set of 20 labels cannot be fitted, whatever the weights.
Give it a 20th weight and every set of labels can be fitted, if the
features are independent enough. This is the threshold of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), where
the travel peaked.

Now count bits. A network whose weights are written in 10 bits has at most
`2 ^ 10 = 1024` settings. To memorise every yes-or-no labelling of 11
inputs it would need `2 ^ 11 = 2048` different settings. It has half that.
So 10 is the most inputs it can memorise, and it is the same for every
design of network.

A third count, for the squeezing of places, follows. Send 6 birds through
the layers of a network that tells 2 colours apart. After each layer the
birds occupy some number of places. That number can never go up, it starts
at no more than 6, and it can never fall below 2. If it did, two colours
would share a place and one of them would be wrong.

![Diagram of the two counts of the example, a schematic drawn by a script from the chapter's numbers. Left: bars of 512, 1024 and 2048 labellings of 9, 10 and 11 inputs against the 1024 settings of 10-bit weights. Right: 6 birds, three orange and three blue, in 6, 4, 3 and 2 places over four layers, never going up and never below the 2 colours; the layers are illustrative round numbers.](diagram-counting-bits-and-places.png)

*Diagram of the counts above, drawn from their numbers by `book/fundamentals-convolution/convolution/diagrams.ipynb`; it is a schematic, not a measurement. Look at the dashed line on the left: 11 inputs need 2048 settings and 10 bits give 1024. On the right, birds of different colours never share a place, and once two birds share a place they stay together, so the count of places only falls. The text gives the walls (at most 6, at least 2); the layers drawn between them are an illustration.*

## The statement

The first count is for models that are linear in their weights.

```lean
theorem fitting_everything_needs_one_parameter_per_number
    (predict : Weights →ₗ[ℝ] Outputs)                              -- `→ₗ[ℝ]`: linear, so twice the weights give twice the outputs
    (fits_every_labels : ∀ labels, ∃ weights, predict weights = labels) :
    let label_count  := finrank ℝ Outputs                          -- one label for each data point: the number of data points
    let weight_count := finrank ℝ Weights                          -- `finrank`: how many numbers the weights hold
    label_count ≤ weight_count := by
```

*Read aloud:* if a model that is linear in its weights can fit every set
of labels, it has at least as many weights as data points.

`finrank` is the number of independent numbers a space holds: 19 weights
is a space with `finrank` 19. The theorem `too_few_weights_cannot_fit_something` is the same
fact turned round: with fewer weights than data points, some labels have no
fit.

**Measured**: the share of random label sets that a model linear in its
weights fits exactly, against the number of data points. It is 1 up to the
weight count and 0 after it. The grey curve has 21 weights but only 11
independent ones, and it stops at 11.

![Share of random label sets fitted exactly against the number of data points, for 9, 21 and 33 weights, each dropping from 1 to 0 at its weight count, and a grey control with 21 weights of rank 11 dropping at 11](fit-share-against-data.png)

The second count lets the weights be anything, but written in a fixed
number of bits.

```lean
theorem memorising_needs_one_bit_per_stored_bit
    (network : YesNoNetwork Settings Inputs)
    (chosen_inputs : Finset Inputs)
    {bit_count : ℕ}
    (settings_fit_in_bits : Fintype.card Settings ≤ 2 ^ bit_count)  -- `bit_count` bits spell out at most `2 ^ bit_count` settings
    (memorises_every_labelling :
      ∀ labelling : YesNoLabelling chosen_inputs,
        ∃ setting, ∀ input : chosen_inputs,
          network setting input = labelling input) :
    let input_count := chosen_inputs.card
    input_count ≤ bit_count := by
```

*Read aloud:* if a network whose weights take `bit_count` bits realises
every yes-or-no labelling of some inputs, there are at most `bit_count`
of them.

`Fintype.card Settings` is how many settings of the weights exist.
`YesNoLabelling chosen_inputs` is one yes or no for each chosen input.

**Measured** for the threshold networks: the most inputs that get every
yes-or-no labelling, against the bits that write the weights. They sit below
the ceiling. The lookup network sits on it by its construction, so those
points only show where the ceiling is.

![Most inputs given every yes-or-no labelling against bits, with the ceiling inputs equal to bits as a dashed line, lookup networks on it by construction and measured threshold networks below it](inputs-memorised-against-bits.png)

The third count is about places. In the repository a layer is a function
from places to places, and the theorem `bottleneck` says that for a flock
the network gets right, the count of places after any layer sits between
two walls.

```lean
    let places_after_early := flock.image (RUN_LAYERS early_layers)
    let label_count := (flock.image label).card
    let place_count := places_after_early.card
    let input_count := flock.card
    let at_least_labels := label_count ≤ place_count
    let at_most_inputs  := place_count ≤ input_count
    at_least_labels ∧ at_most_inputs := by
```

I left out the arguments above these lines. They are the layers, the
readout, the labels and the hypothesis `network_is_right`.

*Read aloud:* the number of labels is at most the number of places, which
is at most the number of inputs.

**Measured**: the share of flocks that occupy fewer places than they have
labels, after each layer. It is 0 at every layer for a network that is right.
For labels that have nothing to do with the network, the wall is crossed.

![Share of flocks with fewer places than labels against the number of layers run, flat at zero for a right network and rising to 0.0975 after 30 layers for labels unrelated to the network](places-through-layers.png)

## Why it is true

**One weight for each label.** A linear map cannot reach more dimensions
than it starts from. If the predictions reach every set of labels, then
the labels' space is no bigger than the weights' space. That is the whole
proof.

**One bit for each answer.** Every labelling must be produced by some
setting, and one setting produces only one labelling. So there are at least
as many settings as labellings, `2 ^ input_count`. There are at most
`2 ^ bit_count` settings. Compare the powers of two.

**The walls.** If two inputs land on
the same place at some layer, they stay together for every layer after it
(`merged_stays_merged`, in an earlier file). So they get the same answer.
If the network is right on both, they have the same label
(`different_labels_must_stay_apart`). That is the lower wall. The upper wall is that an
image of a finite set is no bigger than the set.

When a layer has squeezed all the way down to as many places as labels, two
inputs share a place exactly when they share a label (`full_compression_merges_exactly_equal_labels`).

## What it explains

**Memorisation.** Networks that fit random labels (Zhang et
al. 2017 [@zhang2017rethinking], read in the paper) do so because they have the room. The first count gives the
threshold for a model that is linear in its weights, and it is where the
peak of double descent sits in the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md).

**Compression.** The note `code-length.md` reads three earlier results as
statements about writing things down briefly. A code of `digit_count`
digits names at most `2 ^ digit_count` things (`digits_name_at_most_two_to_the_digits_things`).
A fold throws away one bit, and `fold_count` folds throw away at most
`fold_count` bits (`folds_throw_away_at_most_one_bit_each`). A layer is one
digit, and depth is code length. No model has average log-loss below the
entropy of the data (`gibbs`). And the travel of the chapter [Travel](../../why-networks-obey-it/travel/README.md), taken as a
description length, is shortest for gradient descent
(`gradient_descent_finds_the_cheapest_fit_to_describe`) and falls as the model grows
(`bigger_model_fit_is_cheaper_to_describe`). That the description length goes as
squared distance is a definition here, taken from Hinton
and van Camp 1993 [@hinton1993keeping] (read in the paper), where it holds
for weights coded with a Gaussian of fixed width.

**Gates and bottlenecks.** `Mixtures.lean` adds two more results.
Blending experts with a gate adds slope only through how far apart the
experts are (`gate_adds_slope_only_through_the_spread`). And the table of scores of a last
layer with `hidden_count` hidden numbers has rank at most that many
(`softmax_bottleneck`), so it cannot be every table.

**The information bottleneck.** The view that a network discards what the
label does not need is that of Tishby and Zaslavsky 2015 [@tishby2015deep] (read in the paper). The
counting version above is the part that is proved. Whether training moves
a real network to the lower wall is disputed: Saxe et al.
2018 [@saxe2018information] (read in the paper) found compression with
activations that level off on both sides, such as tanh, and not with ReLU.

## How this meets the squiggly line

A squiggly curve passes near every point, and it is tempting to read that
as "it can fit anything". The counts say otherwise. Nearness (the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md))
is about where the curve goes. Fitting chosen labels at chosen inputs is
about how many free numbers the curve has. The tent curve of the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)
comes within `1 / 2 ^ fold_count` of every point and has only a few
neurons to set. It has the folds of the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) and the travel of the chapter [Travel](../../why-networks-obey-it/travel/README.md),
and neither of them is storage.

## Run it yourself

[`capacity_and_compression.ipynb`](capacity_and_compression.ipynb)
checks six counts with models small enough to enumerate. For a model linear
in its weights (cosines and sines of fixed frequencies), the share of 40
random label sets fitted exactly was 1 for every data count up to the weight
count and 0 for every data count after it, for 9, 21 and 33 weights. At one
data point too many the smallest relative residual was 0.017, 0.001 and
0.002. The control, 21 weights of rank 11, fitted everything up to 11 points
and nothing at 12. For networks with weights on a finite grid (19 threshold networks of
2 to 12 bits), the most inputs memorised was at most one more than the
dimension, and below the bit count for most. (That it never exceeds the bit
count is forced for these networks, and the lookup network reaches the bit
count by construction: both are printed as "by construction, cannot fail"
and are not evidence.) The control, one real weight in
`sin(weight * input)`, memorised all 256 labellings of 8 inputs.
For 400 random stacks of 30 layers on 40 states, with a flock of 12 and 2
labels, the number of places stayed between the label count and 12 at every
layer, never went up, and was equal to the label count in 965 prefixes, in
all of which two birds shared a place exactly when they shared a label.
With labels unrelated to the network the places fell below the label count in
250 of 12 400 prefixes. The tent map sent exactly `2 ^ fold_count` inputs to
each output between 0 and 1, for 1 to 8 folds, and never more. A triple
zigzag sent `3 ^ fold_count`, 729 at 6 folds against 64. A score table of
`hidden_size` hidden numbers had rank `min(hidden_size, 25)` in 30 sizes.
The best approximation of a random full-rank table had relative error 0.133
at `hidden_size` 19. A gated blend of 5 experts in 20 000 cases, with
outputs clipped to the interval of the hypothesis, never exceeded its limit
(largest ratio 0.948), and without the gate term the bound failed in 6737. Log-loss was never below the entropy, and a
model adding to 1.5 went below it in 4553 of 20 000 cases. The share of flocks below the label
count after 30 layers was 0 for a right network and 0.0975 for unrelated labels. These are
measurements, not proofs: they check small cases, not the theorems. Run it
with

```
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/capacity-and-compression/capacity_and_compression.ipynb
```

## What is not shown

- **Networks that are not linear in their weights, with exact real
  weights.** The first count is for models linear in their weights. The
  second needs weights of finite precision. For ReLU networks with real
  weights the known bounds are of another kind: the VC dimension, the most
  inputs that can be given every labelling, is at most of the order of
  `weights × layers × log(weights)` (Bartlett et al. 2019
  [@bartlett2019nearly], read in the paper). **open** here.
- **Random labels are the worst case.** Capacity for labels with structure
  is a different and harder question. **open**
- **Counting is not Shannon information.** The count of places ignores how
  many birds sit at each place, and layers here are exact functions with no
  noise. **open**
- **That training compresses.** Nothing here says gradient descent moves a
  network to the lower wall. **open**
- **Huffman's method and Kraft's inequality itself.** Kraft's inequality is
  an assumption in `no_code_beats_the_entropy`.

## Check yourself

1. A model linear in its weights has 50 weights. What is the most data
   points it can fit with every possible set of labels?
2. Weights written in 20 bits. What is the most inputs the network can be
   made to label in every possible yes-or-no way?
3. A flock has 12 inputs and 3 labels, and the network gets all of them
   right. How many places can the flock occupy after the third layer?

**Answers.** (1) At most 50, by `fitting_everything_needs_one_parameter_per_number`. (2) At most 20,
by `memorising_needs_one_bit_per_stored_bit`. (3) At least 3 and at most 12, by
`bottleneck`. The count could be anywhere in that range, and it can only
fall as the layers go on.

## Our contributions

Nothing new: this page restates counting arguments for memorisation and compression, which
the pages [Storage capacity](../capacity/README.md) and
[The information bottleneck, by counting](../information-bottleneck/README.md) treat in full.

- **Known.** A linear model needs one weight for each freely chosen real label, and weights
  of a fixed number of bits can realise at most that many yes-or-no answers freely (linear
  algebra and counting; Zhang and others 2017 [@zhang2017rethinking] for networks that fit random labels).
- **Known.** A deterministic layer can merge inputs and never separate them, the counting
  form of the data processing view of the information bottleneck (Tishby and Zaslavsky 2015).

## Bibliography

- [@saxe2018information]
- [@zhang2017rethinking]
- [@tishby2015deep]
- [@bartlett2019nearly]
- [@hinton1993keeping]

Previous: [The distance field](../the-distance-field/README.md) · Next: [The landscape: connected fits and collapsed classes](../the-landscape/README.md)
