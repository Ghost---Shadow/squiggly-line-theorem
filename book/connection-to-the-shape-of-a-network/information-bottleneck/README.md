# The information bottleneck, by counting

**Proofs:** [`Bottleneck.lean`](../capacity-and-compression/Bottleneck.lean), [`MarkovChains.lean`](../../fundamentals-attention/attention-one-step-of-training/MarkovChains.lean) and, for skips, [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean); for bits, [`BitsOfALayer.lean`](BitsOfALayer.lean); for errors and entropy, [`PlacesAndEntropy.lean`](PlacesAndEntropy.lean).
**Experiments:** [`information_bottleneck.ipynb`](information_bottleneck.ipynb), with the predictions written before the first run in [`PREDICTIONS-information-bottleneck.md`](PREDICTIONS-information-bottleneck.md), before the second in [`PREDICTIONS-information-bottleneck-followup.md`](PREDICTIONS-information-bottleneck-followup.md) and before the check of Section 10 in [`PREDICTIONS-information-bottleneck-proved-theorems.md`](PREDICTIONS-information-bottleneck-proved-theorems.md).
**In the repository:** the short version of the counts is in the chapter [Compression: folds, code length and travel](../capacity-and-compression/README.md). What a code costs is on the page [code length](../code-length/README.md).

> **Why it matters.** What a layer throws away cannot be recovered later. Counting makes this exact.
>
> **Where it fits.** A companion to [Capacity and compression](../capacity-and-compression/README.md),
> on the side of what must be forgotten.

> A layer is a function, so it can put two inputs on the same place but can never
> separate them again. So the number of different places can only fall with
> depth, and a network that gets every label right cannot fall below the number
> of labels. This is **proved**. Whether *training* makes a network forget is a
> different question, and a disputed one. In our small networks the answer
> depended on how the forgetting was measured (**measured**).

**How to read this page.** Sections 1 and 2 give the idea and an example you can
do by hand. Sections 3 to 10 are eight theorems, each in plain words and in Lean,
with a measurement beside it. Section 11 is about the dispute: do networks
compress during training, and why. If you train models, read Sections 2 and 12.

**Prerequisites.** You can read Python and you know what a logarithm is. A
**layer** here is any function from places to places.

**Markers.** **Proved**: checked by Lean. **Measured**: a number from the
notebook. **Argued**: a reason in words. **Recollected**: from the literature,
not checked here. **Open**: not known. A prediction written before a run that
did not hold is reported as **failed**.

## 1. The idea

The information bottleneck view says a deep network does two things as data
passes through its layers. It throws away what the input says that the label
does not need, and it keeps what the label does need
(**recollected**: Tishby and Zaslavsky 2015 [@tishby2015deep]). Whether real
networks do compress in this way during training is disputed
(**recollected**: Saxe and others 2018 [@saxe2018information]).

The usual statement is in terms of **mutual information**, which is hard to
measure in a network. There is a plainer version that needs only counting.

Send a finite **flock** of inputs through the layers. After each layer, count
how many different **places** the flock occupies: how many different outputs
the layer gives. Two birds at the same place can never be told apart again. The
count is the plainest measure of how much the layer still knows about which
input it was given.

## 2. An example you can do by hand

Six inputs: -3, -2, -1, 1, 2, 3. The label is *white* when the size `|x|` is 1
and *black* when it is 2 or 3. So there are 2 labels.

- **Layer 1** takes the size, `|x|`. The places are 1, 2, 3: three places.
- **Layer 2** caps at 2, `min(t, 2)`. The places are 1 and 2: two places.
- The read-out says *black* when the place is 2. All six are right.

The count goes 6, 3, 2. It never goes up, it starts at the number of inputs, and
it stops at the number of labels. At 2 places, two inputs share a place exactly
when they share a label. That is **full compression**.

**The same in bits.** Let each input be equally likely and let `T` be the place
after a layer. The layer is a function, so `T` holds `H(T)` bits about the
input, where `H(T) = -Σ share × log2(share)`. The three values are

```
input    6 places, 1 input each             H = log2 6                      = 2.58 bits
layer 1  3 places, 2 inputs each            H = log2 3                      = 1.58 bits
layer 2  2 places, holding 2 and 4 inputs   H = (1/3) log2 3 + (2/3) log2 1.5 = 0.92 bits
```

The label alone is 0.92 bits, and layer 2 is down to exactly that. So `H(T)` is
the mutual information between input and layer, and it falls as the bottleneck
view says (that `H(T)` is at most the log of the count and does not rise under a further layer
is **proved** in Section 7).

**A layer that loses too much.** Replace the two layers by one that asks only
whether `t = |x|` is 3. It also has two places, and also 0.92 bits. But one
place now holds two white inputs and two black ones, so at least 2 of the 6
must be answered wrongly, whatever comes after. The bits are the same and one
network is perfect while the other cannot be. A count of bits about the input
does not say *which* bits.

![A schematic of the by-hand example, drawn by the notebook from its own numbers. Three columns of dots: six inputs on six places holding 2.58 bits, then three places of two dots each holding 1.58 bits after taking the size, then two places holding two white dots and four black dots, 0.92 bits, after capping at 2. A separate panel on the right shows two dots inside one bin of width 0.5 in layer k and in two different bins after the next layer multiplies them by 10.](diagram-counting-places-by-hand.png)

*Left: the count falls 6, 3, 2 and colours never share a place. Right: the
reason for the warning of Section 8. Two numbers in one bin can be in two bins one layer later.*

## 3. Full compression

*In plain words.* Suppose the network is right on the whole flock and some layer
has exactly as many places as there are labels. Then two inputs share a place
there exactly when they share a label. That layer knows the label and nothing
else about the input.

**Rests on 4 theorems of the repository:** `different_labels_must_stay_apart`, `merged_stays_merged`, `labels_are_read_off_the_places`, `running_two_stacks_is_running_one_after_the_other`.

```lean
theorem full_compression_merges_exactly_equal_labels
    [DecidableEq State]
    [DecidableEq Label]
    (early_layers : LayerStack State)
    (late_layers : LayerStack State)
    (readout : State → Label)
    (label : State → Label)
    (flock : Finset State)
    (network_is_right : ∀ input ∈ flock,
      readout (RUN_LAYERS (early_layers ++ late_layers) input)
        = label input)
    (as_many_places_as_labels :
      (flock.image (RUN_LAYERS early_layers)).card = (flock.image label).card)
    {input : State}
    {other_input : State}
    (input_in_flock : input ∈ flock)
    (other_input_in_flock : other_input ∈ flock) :
    let merged     := RUN_LAYERS early_layers input
                        = RUN_LAYERS early_layers other_input
    let same_label := label input = label other_input
    merged ↔ same_label := by
```

*Read aloud:* if the network is right on the flock and a layer has as many
places as labels, then two inputs are merged there if and only if they have the
same label.

*Why it is true.* One direction is Section 6: different labels cannot merge. For
the other, the later layers and the read-out turn places into answers. There are
as many places as there are answers needed, so no two places can give the same
answer. Two inputs with the same label therefore stand on the same place.

**Measured.** The networks are small `tanh` and ReLU networks on all 4096 inputs
of 12 bits, with the output of every hidden layer rounded to a grid and passed
on. Such **quantised** layers are exact functions, so the theorem applies to
them when the rounded network is still right. Of 56 quantised networks, 18 were.
Among their layers, 2 had exactly 2 places, and on them 0 pairs disagreed
(several seeds and rounding steps, 4096 inputs each). In networks that were not
right, 51 layers had no more places than labels, and all 51 had disagreeing pairs.

The zeros for right networks, here and in Sections 4 to 8 and 10, are true by
construction: a rounded network is a composition of functions, so no run of it
could have broken them. They show that the code counts what the theorems speak
of, and are not evidence beyond the proofs. The networks that are not right, and
the record rounded afterwards, are the cases that could differ.

![Number of input pairs for which "same place" and "same label" disagree, against the number of places of a layer, both on log-like scales. Networks right on all inputs have a point at exactly zero where the layer has 2 places, the number of labels, and large counts elsewhere. Networks with some wrong inputs have large counts everywhere, including at 2 places.](disagreeing-pairs-at-full-compression.png)

*Only right networks reach zero disagreement, and only at 2 places (**measured**).*

**Key takeaway.** At the lower wall, the places of a right network are the
labels.

## 4. The two walls

*In plain words.* After any layer of a network that gets every label right, the
flock occupies at least as many places as there are labels and at most as many
as there are inputs.

**Rests on 3 theorems of the repository:** `every_layer_keeps_at_least_as_many_places_as_labels`, `labels_are_read_off_the_places`, `running_two_stacks_is_running_one_after_the_other`.

```lean
theorem bottleneck
    [DecidableEq State]
    [DecidableEq Label]
    (early_layers : LayerStack State)
    (late_layers : LayerStack State)
    (readout : State → Label)
    (label : State → Label)
    (flock : Finset State)
    (network_is_right : ∀ input ∈ flock,
      readout (RUN_LAYERS (early_layers ++ late_layers) input)
        = label input) :
    let places_after_early := flock.image (RUN_LAYERS early_layers)
    let label_count := (flock.image label).card
    let place_count := places_after_early.card
    let input_count := flock.card
    let at_least_labels := label_count ≤ place_count
    let at_most_inputs  := place_count ≤ input_count
    at_least_labels ∧ at_most_inputs := by
```

*Read aloud:* number of labels ≤ places after any layer ≤ number of inputs.

*Why it is true.* A function never gives more outputs than it has inputs, which
is the upper wall. The lower wall is Section 5.

**Measured.** Over 90 hidden layers of right quantised networks the places lay
between 2 and 4096, with none outside. In networks that were not right, 48
layers fell below 2.

![Places occupied by a hidden layer against the rounding step of the quantised network, for two labels, log scales. Filled dots, networks right on all inputs, all lie between the line at 2 labels and the line at 4096 inputs. Crosses, networks with some wrong inputs, spread down to 1 place, below the line at 2. Larger rounding steps give wrong networks and fewer places.](places-between-the-two-walls.png)

*Coarser rounding pushes the count down until the network can no longer be right
(**measured**).*

**Key takeaway.** The count slides between two walls. That is the bottleneck.

## 5. The lower wall

*In plain words.* No layer of a right network has fewer places than there are
labels.

**Rests on 2 theorems of the repository:** `labels_are_read_off_the_places`, `running_two_stacks_is_running_one_after_the_other`.

```lean
theorem every_layer_keeps_at_least_as_many_places_as_labels
    [DecidableEq State]
    [DecidableEq Label]
    (early_layers : LayerStack State)
    (late_layers : LayerStack State)
    (readout : State → Label)
    (label : State → Label)
    (flock : Finset State)
    (network_is_right : ∀ input ∈ flock,
      readout (RUN_LAYERS (early_layers ++ late_layers) input)
        = label input) :
    let places_after_early := flock.image (RUN_LAYERS early_layers)
    let label_count := (flock.image label).card
    let place_count := places_after_early.card
    label_count ≤ place_count := by
```

*Read aloud:* the number of labels is at most the number of places.

*Why it is true.* Each answer is computed from the place
(`labels_are_read_off_the_places`). So the set of labels is the image of the set
of places, and an image is never bigger than what it came from.

**Measured.** With 2 labels the fewest places in a right network was 2, and with
4 labels it was 14. Networks that were not right went down to 1 place in both.
With 8 labels the check **failed as written**: no network was right, so there
was nothing to test. The first network (widths 10, 7, 5, 4, 3) reached an
accuracy of 0.54. A wider one, planned in the second predictions file, reached
0.93 and failed the same way. So the wall at 8 labels is not measured here. It is
still proved.

![Fewest places over the hidden layers against the rounding step, in three panels for 2, 4 and 8 labels, log scales, one seed. In the panels for 2 and 4 labels the dots of right networks are on or above the line at the number of labels, and crosses of wrong networks fall below it (with 2 labels at every rounding step, with 4 labels only at the largest). In the panel for 8 labels there are only crosses.](fewest-places-and-the-number-of-labels.png)

*No right network goes under its line. For 8 labels there is no right network to
look at (**measured**, seed 0).*

**Key takeaway.** A layer must keep the labels apart, however it codes them.

## 6. Different labels must stay apart

*In plain words.* If a network is right on two inputs and any layer puts them on
the same place, they have the same label.

**Rests on 2 theorems of the repository:** `merged_stays_merged`, `running_two_stacks_is_running_one_after_the_other`.

```lean
theorem different_labels_must_stay_apart
    (early_layers : LayerStack State)
    (late_layers : LayerStack State)
    (readout : State → Label)
    (label : State → Label)
    {input : State}
    {other_input : State}
    (right_on_input :
      readout (RUN_LAYERS (early_layers ++ late_layers) input)
        = label input)
    (right_on_other_input :
      readout (RUN_LAYERS (early_layers ++ late_layers) other_input)
        = label other_input)
    (merged_after_early :
      RUN_LAYERS early_layers input = RUN_LAYERS early_layers other_input) :
    let input_label := label input
    let other_label := label other_input
    input_label = other_label := by
```

*Read aloud:* two inputs that are merged and both answered rightly have the same
label.

*Why it is true.* Once merged they stay merged (Section 8), so they get the same
answer. If their labels differed, one answer would be wrong.

**Measured.** Right networks had 0 places holding two labels. In networks that
were not right, 177 layers had such a place. Turning this round gives a floor on
the errors: in each place, at least the inputs that do not carry the commonest
label there are answered wrongly. That sum is a floor on the errors (**proved**):

```lean
theorem errors_are_at_least_the_inputs_that_share_a_place_with_a_commoner_label
    [DecidableEq Labels] [Fintype Labels] [Fintype Places]
    (layer : Inputs → Places)
    (label : Inputs → Labels)
    (decoder : Places → Labels) :
    let errors := (Finset.univ.filter fun x => decoder (layer x) ≠ label x).card
    let floor := ∑ place, COUNT_OUTVOTED_AT_PLACE layer label place
    floor ≤ errors := by
```

*Read aloud:* whatever reads the layer, it errs on at least the sum over places of the inputs there
less the count of the commonest label there.

Answering the commonest label at every place errs on exactly that many
(`answering_the_commonest_label_at_each_place_reaches_the_floor`), so the floor cannot be raised.

In the measurement it was never above the errors (280 layers compared, as it must be). For the last
hidden layer it reached at least half the errors in 35 of the 38 wrong networks,
and equalled them in 16.

![Errors of the whole network against the fewest errors allowed by the mixed places of one hidden layer, log scales, one dot for each layer of 56 quantised networks. No dot is below the diagonal. Many dots sit on or near it, some far above, where the network loses accuracy later than the layer measured.](errors-against-merged-labels.png)

*Labels merged in a layer are paid for in errors. The floor is often close
(**measured**).*

**Key takeaway.** One place with two labels means at least one error.

## 7. The count never goes up

*In plain words.* A later layer cannot occupy more places than an earlier one.

**Rests on 1 theorem of the repository:** `running_two_stacks_is_running_one_after_the_other`.

```lean
theorem flock_never_spreads_over_more_places
    [DecidableEq State]
    (early_layers : LayerStack State)
    (late_layers : LayerStack State)
    (flock : Finset State) :
    let all_layers := early_layers ++ late_layers
    let places_after_all   := flock.image (RUN_LAYERS all_layers)
    let places_after_early := flock.image (RUN_LAYERS early_layers)
    let count_after_all    := places_after_all.card
    let count_after_early  := places_after_early.card
    count_after_all ≤ count_after_early := by
```

*Read aloud:* running more layers never gives more places.

*Why it is true.* Running the later layers is one more function applied to the
places you already have. A function cannot create new places.

**Measured.** In all 56 quantised networks, right or wrong, the count rose 0
times in 224 steps from a layer to the next. Then the same networks were run
*unrounded* and only the record was rounded, which is how mutual information is
usually estimated. Those counts rose 9 times, by at most 15.

![Places occupied against hidden layer number for one tanh network, log scale, three rounding steps. Solid lines, rounding inside the network, and dashed lines, rounding only the record, both fall with depth here, with the dashed lines mostly lower.](places-never-go-up-through-layers.png)

*Solid: real layers, the theorem applies. Dashed: a record, where it does not.
This seed shows no rise; 9 rises happen elsewhere in the set (**measured**).*

**Key takeaway.** Depth can only remove distinctions, if the thing you count is
really what is passed on.

**The same in bits** (**proved**). `H(T)`, the entropy of the place of an input drawn evenly from
the flock, is at most `log₂` of the number of places used, and a further layer cannot raise it.

```lean
theorem entropy_of_a_layer_is_at_most_the_log_of_its_places [Nonempty Inputs]
    (layer : Inputs → Places) :
    let place_count := (Finset.univ.image layer).card
    GET_ENTROPY_OF_PLACES layer ≤ logb 2 place_count := by
```

*Read aloud:* the entropy of the places is at most the log of their number.

```lean
theorem entropy_does_not_rise_under_a_further_layer
    {Further : Type*} [DecidableEq Further] [Nonempty Inputs]
    (layer : Inputs → Places)
    (further : Places → Further) :
    GET_ENTROPY_OF_PLACES (further ∘ layer) ≤ GET_ENTROPY_OF_PLACES layer := by
```

*Read aloud:* running one more function on the places does not raise the entropy.

*Why it is true.* The log bends down, which gives the first. A further layer only adds shares
together, and `−s log s` of a sum is at most the sum of `−t log t`.

A layer that is one to one on the places keeps the count and the entropy (**proved**):

```lean
theorem a_one_to_one_layer_keeps_every_place_apart
    {Further : Type*} [DecidableEq Further]
    (layer : Inputs → Places)
    (further : Places → Further)
    (one_to_one : Function.Injective further) :
    let places_after := (Finset.univ.image (further ∘ layer)).card
    let places_before := (Finset.univ.image layer).card
    places_after = places_before
      ∧ GET_ENTROPY_OF_PLACES (further ∘ layer) = GET_ENTROPY_OF_PLACES layer := by
```

## 8. Merged stays merged

*In plain words.* Two inputs that share a place after some layers share a place
after any further layers.

**Rests on 1 theorem of the repository:** `running_two_stacks_is_running_one_after_the_other`.

```lean
theorem merged_stays_merged
    (early_layers : LayerStack State)
    (late_layers : LayerStack State)
    {bird : State}
    {other_bird : State}
    (merged_after_early :
      RUN_LAYERS early_layers bird = RUN_LAYERS early_layers other_bird) :
    let all_layers := early_layers ++ late_layers
    let place       := RUN_LAYERS all_layers bird
    let other_place := RUN_LAYERS all_layers other_bird
    place = other_place := by
```

*Read aloud:* birds at one place stay at one place.

*Why it is true.* The same input to a function gives the same output.

**Measured.** In the quantised networks every merged pair stayed merged: share
1 at every step. When only the record was rounded, the share fell below 1 in 148
of 224 steps, and in some to 0: all pairs that shared a bin in one layer were in
different bins in the next.

![The share of merged pairs still merged one layer later, one dot per step between layers. For rounding inside the network every dot is at 1. For rounding only the record the dots spread from 0 to 1.](merged-pairs-stay-merged.png)

*"Same bin" is not "same input to the next layer" (**measured**).*

**Key takeaway.** Binned activations are not the network's places.

## 9. A skip with a small branch forgets nothing

*In plain words.* A residual layer is `input + branch(input)`. If the branch has
slope below 1, two different inputs never give the same output.

**Rests on 1 theorem of the repository:** `skip_keeps_points_apart`.

```lean
theorem residual_layer_merges_no_two_inputs
    (slope_is_bounded : LipschitzWith slope_limit branch)
    (slope_limit_lt_one : slope_limit < 1) :
    let layer := ADD_SKIP branch
    Function.Injective layer := by
```

*Read aloud:* a skip plus a branch that is less steep than 1 is one to one.

*Why it is true.* The skip keeps the two inputs as far apart as they were. The
branch can pull them together by at most `slope_limit` times that distance,
which is less than all of it.

So a stack of such layers keeps the count at the upper wall for ever. It can
still be right, because a read-out only has to separate the labels. Compression
in the sense of merging is therefore not needed to fit (**argued** from the
theorem). The literature reports invertible networks that classify well
(**recollected**: Jacobsen and others 2018 [@jacobsen2018revnet]).

**Measured.** Twelve residual layers with random branches of slope 0.5 and 0.9
(3 seeds each) kept 4096 places after every layer. With `branch = -relu(x)`,
slope exactly 1, one layer put all 4096 inputs on 1 place.

![Places occupied against the number of residual layers run, log scale. The lines for slope limits 0.5 and 0.9 stay flat at 4096 places. The line for the branch minus relu, slope 1, falls to 1 place after one layer and stays there.](residual-layers-merge-nothing.png)

*The thick blue line lies under the thinner one for slope 0.9 (**measured**).*

**Key takeaway.** In a residual network, do not expect the places to merge.

## 10. A real bottleneck is a count of bits, not a width

*In plain words.* A layer of `width` numbers, each stored with `bits` bits, can
take at most `2^(width × bits)` different values, its **codes**. If a readout of
that layer is right on the whole flock, the flock has at most that many labels.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem a_right_network_has_no_more_labels_than_its_layer_has_codes
    {Inputs Labels : Type*} [DecidableEq Labels]
    (width bits : ℕ)
    (flock : Finset Inputs)
    (layer : Inputs → Fin width → Fin (2 ^ bits))
    (readout : (Fin width → Fin (2 ^ bits)) → Labels)
    (label : Inputs → Labels)
    (network_is_right : ∀ input ∈ flock, readout (layer input) = label input) :
    let labels_that_occur := flock.image label
    labels_that_occur.card ≤ 2 ^ (width * bits) := by
```

*Read aloud:* if a readout of the layer is right on every input, the number of
labels is at most two to the power of width times bits. In other words,
`log2(number of labels) ≤ width × bits`.

*Why it is true.* A right readout turns each layer value into one label. So there
are no more labels than values the layer takes, and it can take only
`2^(width × bits)` of them.

**Measured.** 36 small networks on the 4096 inputs, each with a narrow code layer
rounded to `bits` bits (width 1, 2 or 4; bits 1, 2 or 4; 2, 4, 8 or 16 labels;
1 seed). 26 were right on all inputs. None of those had more than
`2^(width × bits)` labels, and 3 had exactly that many. The wrong claim "at most
`2^width` labels", which forgets the bits, **failed** as it should: 6 right
networks carried more. (That none broke the right bound is true by
construction.) One layer of 1 number with 4 bits carried 8 labels. The
bound is not a promise: with 16 labels, which it allows, the same layer still got
6 inputs wrong.

![Number of labels against the size of the code layer, two panels, dots for networks right on all inputs and crosses for networks with some wrong inputs, log scales. Left, against width times bits: no dot lies above the line 2 to the power of width times bits, and the crosses include every point above it. Right, against width alone: dots lie well above the dashed line 2 to the power of width, for example 8 labels at width 1.](labels-against-bits-of-a-layer.png)

*Count bits and the bound holds. Count numbers and it does not (**measured**).*

**Key takeaway.** A real bottleneck is a count of bits, not a width.

## 11. Do networks compress during training?

The theorems say what a *finished* network's layers may do. They say nothing
about training. Here is the dispute, all **recollected** and not checked here:

- Shwartz-Ziv and Tishby (2017 [@shwartzziv2017blackbox]) reported that training has two phases: the
  network first fits, then **compresses**, lowering `I(X; T)`. The networks used
  `tanh`, and `I` was estimated by binning the activations.
- Saxe and others (2018) reported that ReLU networks need not compress, that the
  compression of `tanh` networks comes from the activation **saturating** (values
  pushed to -1 and 1 fall into two bins), and that networks can generalise
  without it.
- Later work argued that a deterministic network's mutual information is either
  constant or infinite, so what binning measures is a kind of clustering, and
  studied networks with noise added (Goldfeld and others 2019 [@goldfeld2019information]). The argument is
  not settled, as far as this page knows (**open**).

**Measured.** 3 seeds each of `tanh` and ReLU (widths 10, 7, 5, 4, 3; 6000 Adam
steps), entropy of the binned places with 30 bins per 2 units. The **drop** of a
layer is its largest entropy during training minus its last.

| Prediction, written before the run | Result |
|---|---|
| `tanh` compresses: a drop of 0.5 bit or more in each seed | **held**: largest drops 4.56, 5.11, 4.30 bits |
| ReLU does not: every drop below 0.5 bit in each seed | **failed**: largest drops 0.00, 0.85, 0.46 |
| saturation at least doubles from the peak to the end | **held**: from 0.000 to 1.000, 0.484, 1.000. Weak, since twice zero is zero |
| the best bin count shows at least twice the drop of the worst | **held**: 2.26 bits with 4 bins, 9.59 with 1000 |
| the binned count rises somewhere with depth | **held**: 9 rises |
| exact places of `tanh` layers stay at least 99% of 4096 | **held**: they stayed at 4096, always |

The ReLU seed with drop 0.00 never learned: it ended at an accuracy of 0.61, the
share of the commoner label, and its last layer was dead. Seeds 1 and 2 did
learn, and they are what speaks to the claim. Their drops are far smaller than
those of `tanh` but not all under the threshold.

![Entropy of the binned places against training step on a log scale, six panels: tanh seeds 0 to 2 above, ReLU seeds 0 to 2 below, one line for each of the five hidden layers. In the tanh panels of seeds 0 and 2 the narrow layers rise to a peak near step 30 and fall by step 100. Seed 1 collapses to near zero and recovers. The ReLU lines of seeds 1 and 2 mostly rise and then level off, and seed 0 is flat.](entropy-of-places-during-training.png)

*The narrow `tanh` layers of seeds 0 and 2 lose bits after about step 30 (seed 1
earlier, and it partly recovers); the ReLU layers mostly gain
them (**measured**). The last `tanh` layer ends at 0.96 or 0.97 bits in all
three seeds. The entropy of the label is 0.96 bits.*

![Left: entropy of one tanh layer against training step for 4, 10, 30, 100 and 1000 bins; all rise to a peak near step 30 and fall, to different heights and by different amounts. Right: the share of activations beyond 0.97 in size against training step for three tanh seeds, zero until about step 30 and then rising to 1, 0.5 and 1.](bin-count-and-saturation.png)

*Left: the size of the drop depends on the bins. Right: the fall begins when the
activations begin to saturate (**measured**, 3 seeds).*

**And the exact count?** A `tanh` network in floating point merged nothing at
all: 4096 places at every layer, at every checkpoint. So the compression in the
graphs above is compression *of the record at a chosen resolution*. That is a
real property, how tightly the outputs cluster, but it depends on the
resolution you pick (**argued** from the measurements). ReLU is different: it
can merge exactly, because it sends every negative value to 0.

**Is `H(T)` going up in ReLU layers meaningful?** Its activations are unbounded
and the bin width is fixed. Growing weights spread the values over more bins, so
the entropy rises without anything new being kept (**argued**, not tested).

## 12. What to do with it

- **After you quantise, prune or narrow a layer, count its collisions.** Run a
  labelled set, group the inputs by the layer's output, and count the groups
  holding two labels. Each forces at least one error (**proved** for any two
  inputs). The sum below is a floor on the errors (**proved**:
  `errors_are_at_least_the_inputs_that_share_a_place_with_a_commoner_label`;
  **measured** in Section 6).

  ```python
  _, place = np.unique(layer_output, axis=0, return_inverse=True)
  table = np.zeros((place.max() + 1, label_count), dtype=int)
  np.add.at(table, (place, labels), 1)
  fewest_errors = (table.sum(1) - table.max(1)).sum()
  ```

  It is cheap, it needs no training, and it points to the first layer where the
  damage is done. A zero floor does not mean the network is right.
- **Size a bottleneck in bits, not in width.** A layer of `width` numbers with
  `bits` bits each, read by a right readout, needs
  `width × bits ≥ log2(number of labels)` (**proved**, Section 10). One 32-bit
  number passes the bound for four thousand million labels, so a narrow layer of
  floating-point numbers is hardly a bottleneck by this count. After
  quantisation it can be. The bound is a floor: meeting it does not mean
  training will find the code (**measured**, Section 10).
- **Never read a compression curve without its estimator.** Ask for the bin
  width or the noise level, the activation, and whether the rounding is inside
  the network. In our runs the size of the drop went from 2.3 to 9.6 bits with
  the bin count alone (**measured**, 1 seed).
- **Do not use "it compresses" as a sign that training went well.** A residual
  stack with small branches cannot merge (**proved**). Whether a smaller binned
  entropy goes with better test accuracy was not tested here (**open**).
- **A count of places that collapses in a ReLU layer is worth a look.** It may be
  dead units. Our failed seed had a layer at 1 place (**measured**, one run).
- **To know what a layer keeps that you can use,** fit a linear probe on it
  ([@alain2016understanding], **recollected**). A count of places cannot tell a
  useful code from a scrambled one: a hash keeps every place (**argued**).
- **If you want a bottleneck, ask for it in the loss or the noise.** A penalty
  on the code, as in a variational autoencoder, is at least half the squared
  distance of the code's centre from zero (**proved**:
  `code_penalty_charges_for_travel`).
  The variational information bottleneck uses it for this (**recollected**:
  Alemi and others 2017 [@alemi2017bottleneck]). Whether that helps your task is **open**.

## How this meets the squiggly line

In the wind tunnel a layer that merges birds is a pigeon coop: black birds in
one, white in another. This page says what the coops are allowed to do. They
may merge birds of one colour. They may never merge birds of two colours. And
the fewest coops that can work is one for each colour.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

Since 23 Dec 2026 the page also quotes `residual_layer_merges_no_two_inputs`, which has a slope
limit on the branch. It is about not merging, not about nearness. The verdict above was not
reviewed again.

## What is not shown

- **Counting is not Shannon information.** The count ignores how many birds sit
  at each place; the entropy of Section 7 does not.
- **Noise.** Layers here are exact functions. With noise, two nearby places may
  be as good as merged, which the count does not see (**open**).
- **That training compresses.** Nothing here says gradient descent moves a
  network towards the lower wall (**open**).
- **Generalisation.** The networks were trained and tested on all 4096 inputs.
  Nothing here says whether compression helps on new inputs (**open**).
- **Scale.** Networks of five narrow layers on 12-bit inputs, 1 to 3 seeds.
  Nothing about large networks or real data.
- **The lower wall at 8 labels** was not measured: no network fitted.
- **With every label right,** the further facts `H(labels) ≤ H(T)`, and equality
  when the places are as many as the labels, are not in Lean (**argued**).
- **A layer that merges nothing,** such as a stack of the residual layers of Section 9: a one-to-one
  layer keeps the count (**proved**, Section 7), and Section 9 proves that one residual layer with
  a small branch is one to one; a stack of them is then one to one too (**argued**). The two are not
  joined in one Lean statement: Section 9 is about a whole space of inputs and the count about a
  finite flock, and the joining was not written.
- **The claims of the literature** in Section 11 are recollected. None of them
  was checked against its paper.

## Run it yourself

From the repository root, CPU only, a few minutes:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/information-bottleneck/information_bottleneck.ipynb
```

The notebook writes its numbers to
[`information_bottleneck_results.json`](information_bottleneck_results.json).

## Check yourself

1. 100 inputs, 10 labels, a right network. A middle layer has 7 places. Possible?
2. Two inputs with the same label stand on different places in the last layer.
   Is the network wrong?
3. A layer has as many places as labels. Is the network right?
4. A paper shows `I(X; T)` falling during training. What do you ask first?
5. A layer has 3 numbers of 2 bits each. Can a right network have 100 labels?

**Answers.**

1. No. A right network has at least 10 places after every layer (Section 5).
2. No. Full compression is allowed, not required. At 2 places or more than the
   labels, equal labels may stand apart (Section 3 needs exactly as many places
   as labels).
3. Not necessarily. The by-hand layer that asks "is `|x|` equal to 3" has 2
   places and mixes the colours (Section 2).
4. How `I` was estimated: bin width or noise, and the activation. Without those
   the number is not defined for a deterministic network (**recollected**).
5. No. The layer has `2^6 = 64` codes, fewer than 100 (Section 10).

## Key takeaways

- A layer is a function, so places only merge (**proved**).
- A right network keeps at least one place for each label, and at exactly that
  number its places are its labels (**proved**).
- A skip with a branch of slope below 1 merges nothing (**proved**).
- A right network needs `width × bits ≥ log2(number of labels)` at every
  layer: a bottleneck is a count of bits (**proved**).
- Exact merging and binned "compression" are different things. In our `tanh`
  networks there was none of the first and much of the second (**measured**).
- What to do: size bottlenecks in bits, and count the places that hold two
  labels after you shrink a layer.

## Our contributions

One failed prediction on this page is an original finding of its own run; the theorems are
known.

- **Negative result.** ReLU networks were predicted not to compress, with every drop of the
  binned entropy below 0.5 bit in each seed. The largest drops were 0.00, 0.85 and 0.46 bits
  (3 seeds; the seed with no drop never learned). **failed**.
- **New measurement.** The measured size of the compression depended on the estimator: the
  drop was 2.26 bits with 4 bins and 9.59 bits with 1,000 bins. **measured**.
- **New proof in Lean.** A right network keeps at least one output for each label and, with
  exactly that many, merges inputs exactly when their labels agree; the proofs checked by Lean
  (`full_compression_merges_exactly_equal_labels`,
  `a_right_network_has_no_more_labels_than_its_layer_has_codes`) were written for this book.
  **proved**.
- **New proof in Lean.** The floor on the errors of a layer that mixes labels, and that the entropy
  of its places is at most the log of their number and does not rise under further layers; the
  proofs checked by Lean
  (`errors_are_at_least_the_inputs_that_share_a_place_with_a_commoner_label`,
  `entropy_does_not_rise_under_a_further_layer`) were written for this book. **proved**.
- **Known.** The information bottleneck view of deep networks (Tishby and Zaslavsky 2015) and
  the dispute over whether training compresses (Saxe and others 2018).
- **Known.** Invertible networks that classify without merging inputs (Jacobsen and others
  2018).

## Bibliography

- [@tishby2015deep]
- [@alain2016understanding]
- [@saxe2018information]
- [@jacobsen2018revnet]
- [@shwartzziv2017blackbox]
- [@goldfeld2019information]
- [@alemi2017bottleneck]
