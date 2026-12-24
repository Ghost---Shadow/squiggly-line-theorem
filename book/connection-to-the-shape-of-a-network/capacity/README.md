# Storage capacity: what a network can memorise

**Proofs:** [`Capacity.lean`](../kernel-trick/Capacity.lean), [`DepthSeparation.lean`](../../connection-to-the-wind-tunnel/folds/DepthSeparation.lean), [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), [`TentCloser.lean`](../../connection-to-the-wind-tunnel/folds/TentCloser.lean), [`Mixtures.lean`](../capacity-and-compression/Mixtures.lean), [`Perceptron.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/Perceptron.lean), [`HardChoices.lean`](../../fundamentals-attention/attention-one-step-of-training/HardChoices.lean), [`StoringManyClasses.lean`](StoringManyClasses.lean), [`CoverAndRecall.lean`](CoverAndRecall.lean).
**Experiments:** [`capacity.ipynb`](capacity.ipynb), with the predictions written before the first run in [`PREDICTIONS-capacity.md`](PREDICTIONS-capacity.md), before the second in [`PREDICTIONS-capacity-followup.md`](PREDICTIONS-capacity-followup.md), and for the theorems proved after them in [`PREDICTIONS-capacity-proved-theorems.md`](PREDICTIONS-capacity-proved-theorems.md).
**In the repository:** the fuller chapter on the same counts is [Capacity and compression](../capacity-and-compression/README.md).

> **Why it matters.** The amount a network can memorise is often guessed from its parameter count. This
> page states what is actually known for small cases.
>
> **Where it fits.** The full page on storing, behind [Capacity and
> compression](../capacity-and-compression/README.md). [The information bottleneck, by
> counting](../information-bottleneck/README.md) is next.

> How much can a model store? For labels with no pattern, the answer is a
> count: one weight for each real number stored, one bit of weights for each
> yes or no, and `log2` of the number of classes in bits for each label. A
> line holds about two random yes-or-no labels for each weight.
> A small network in our run memorised 2 to 2.5 of them for each parameter.
> So if your examples are few beside your parameters, a training accuracy of
> 100 per cent says nothing about learning.

**How to read this page.** Section 1 shows what memorising looks like and
Section 2 fixes the words. Section 3 is an example you can do by hand.
Sections 4 to 13 state one result at a time: in plain words, in Lean, why it
is true, and a picture drawn with numbers. Section 14 is a measurement with
no theorem behind it, and Section 15 says what to do. Sections 4 to 6 are
about patterns with structure, which is not storage.

**Prerequisites.** The chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)
for the tent layers, and nothing else beyond matrices and their rank.

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (the notebook, one seed), **argued** (a reason in words),
**recollected** (from the literature, not checked here) or **open**.

These began as notes of 12 and 14 Nov 2026, written before the proofs and
updated once they were done.

## 1. The phenomenon

How much can a network store? The question is old. A single neuron with
`input_count` inputs can store about `2 × input_count` random yes-or-no answers (**recollected**: Cover
1965 [@cover1965geometrical]; Gardner 1988 [@gardner1988space]). Big modern networks can memorise their whole training
set, even with random labels (**recollected**: Zhang et al. 2017
[@zhang2017rethinking]). The rough rule is that capacity goes with the number
of parameters (**recollected** as a rule of thumb; measured in Section 14).

"Store" here means the hard case: labels with no pattern, so there is nothing
to learn and everything must be remembered.

Small networks with one hidden layer, given coin-flip labels on 20 random
inputs (**measured**, one seed, full-batch Adam, at most 4,000 steps):

| parameters | largest point count fitted to 99% | per parameter |
|---|---|---|
| 177 | 354 | 2.0 |
| 353 | 706 | 2.0 |
| 705 | 1,762 | 2.5 |
| 1,409 | 3,522 | 2.5 |

![Two panels for one-hidden-layer networks on random labels. Left: the largest point count fitted to 99 per cent against parameters, on log scales, lying about 2 to 2.5 times above the dashed line of one point per parameter, with one square for a three-layer network slightly below. Right: the share of labels missed against points per parameter, flat near zero up to about 2.5 and rising steeply after it.](memorised-against-parameters.png)

*Random labels memorised by networks with 177 to 1,409 parameters
(**measured**). The counts are floors: a longer run or another optimiser may
fit more. The square is a network of three layers (Section 14).*

## 2. Words

- **Weights** are the numbers training may change. A **data point** is an
  input with a **label**.
- A model is **linear in its weights** when doubling the weights doubles its
  outputs: `outputs = features @ weights`. The features may be anything fixed.
- To **memorise** (or **shatter**) a set of inputs is to be able to give every
  possible labelling of them. The largest such set is, for yes-or-no models,
  the **VC dimension**.
- The **capacity** of a memory is the number of patterns it can give back.

## 3. An example you can do by hand

**Four corners, three weights.** Take the inputs (0,0), (0,1), (1,0), (1,1)
and a flat score `a × first + b × second + c`. Read "yes" where the score is
positive. There are 16 labellings. A line gives 14 of them. The two it cannot
give are XOR (yes where the inputs differ) and its opposite.

Check it: XOR needs `c < 0`, `b + c > 0`, `a + c > 0`, `a + b + c < 0`. Add the
middle two: `a + b + 2c > 0`. Add the outer two: `a + b + 2c < 0`. Both cannot
hold. Add a fourth weight on the product `first × second`, and all 16 work:
`first + second - 2 × first × second - 1/2`.

**Ten bits.** A network whose weights are written in 10 bits has at most
`2^10 = 1024` settings. To memorise every yes-or-no labelling of 11 inputs it
would need `2^11 = 2048` different settings. So 10 inputs is the most.

**Twenty points, nineteen weights.** A model linear in 19 weights cannot fit
20 freely chosen real labels. With a 20th weight it can, if the features are
independent at the points. This is the threshold of the table in the chapter
[The kernel](../../why-networks-obey-it/the-kernel/README.md), and where the
peak sits in [double descent](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md).

![Left and middle: the four corners of a square labelled 0 or 1; a green line separates one labelling, and no line separates the XOR labelling. Right: bars of the labellings needed for 9, 10 and 11 points against the 1024 settings of 10 bits; only the bar for 11 points is above the line.](capacity-by-hand-diagram.png)

*Diagram of the two examples, a schematic drawn from the numbers above.*

**In plain words:** no straight boundary gives XOR, and one more feature does.

```lean
theorem no_flat_boundary_splits_xor
    (first_weight second_weight bias : ℝ) :
    let flat_score : ScoreFunction := fun first second =>
      first_weight * first + second_weight * second + bias  -- zero along a straight line
    ¬SEPARATES_XOR flat_score := by
```

```lean
theorem one_lifted_feature_splits_xor :
    let lifted_score : ScoreFunction := fun first second =>
      let product := first * second          -- the lifted feature: 1 only at (1, 1)
      first + second - 2 * product - 1 / 2   -- 0, 1, 1, 0 at the four corners, then 1/2 taken off
    SEPARATES_XOR lifted_score := by
```

*Read aloud:* no flat score is negative at (0,0) and (1,1) and positive at the
other two corners; a score that also uses the product is.

*Why it is true.* The two inequalities added above cancel to a contradiction.
For the second, put in the four corners and read off the signs.

![Two bars of the labellings of four corners that are realised: 14 for three weights and 16 for four, the line at 16.](square-corners-count.png)

*All 16 labellings tried with a linear program (**measured**): 14 with 3
weights, the missing two being XOR and its opposite, and 16 with the product.*

> **Key takeaway.** Three weights fall short of four points by exactly two labellings, and a fourth weight gets them.

## 4. One hidden layer: one unit for each turn

**In plain words:** a ReLU network with one hidden layer that goes up and comes
back down `turn_count` times has at least `turn_count` units. So `units` units
follow at most `units` turns.

```lean
theorem one_unit_per_turn
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    {checkpoints : ℕ → ℝ}
    (checkpoints_increase : StrictMono checkpoints)
    {turn_count : ℕ}
    (zigzags_at_checkpoints : ∀ i < turn_count,
      EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i))
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 1))
      ∧ EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 2))
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 1))) :
    let unit_count := units.card
    turn_count ≤ unit_count := by
```

*Read aloud:* if the network is higher at every odd checkpoint than at both
even checkpoints beside it, `turn_count` times over, then it has at least
`turn_count` units.

*Why it is true.* A sum of ReLU units is straight between its kinks, and a
straight piece cannot go up and come back down. So each up-and-down holds a
kink, the up-and-downs do not overlap, and each unit has one kink.

![Ups and downs against the number of ReLU units from 1 to 8. The green line of one per unit is the proved ceiling. Hand-built networks lie on the dashed line at about half of it, random networks on or below that, and a deep tent stack rises to 8 at 8 units.](turns-against-units.png)

*20,000 random one-layer networks: none had more turns than units
(**measured**). Hand-built networks reached 0, 1, 2, 2, 3, 3, 4, 4 turns for 1
to 8 units, which is `floor((units + 1) / 2)` for every count but one, and no
random network passed that. So the proved ceiling is loose by about a factor of
two. The sharp count is `floor((units + 1) / 2)` for three units or more (**proved** below; the case of two units is **argued**). The
control, a deep tent stack of 6 layers (12 units), made 32 turns.*

> **Key takeaway.** A wide shallow network pays at least one unit for each turn it follows.

**The sharp count** (**proved**). Each up-and-down needs a unit with a negative output weight, and
each dip between two needs a positive one.

```lean
theorem twice_the_turns_is_at_most_the_units_plus_one
    (units : Finset Index)
    (unit_gain unit_slope unit_bias : Index → ℝ)
    {checkpoints : ℕ → ℝ}
    (checkpoints_increase : StrictMono checkpoints)
    {turn_count : ℕ}
    (zigzags_at_checkpoints : ∀ i < turn_count,
      EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i))
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 1))
      ∧ EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 2))
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 1))) :
    2 * turn_count ≤ units.card + 1 := by
```

*Read aloud:* twice the number of turns is at most the number of units plus one.

*Why it is true.* Without a kink of a negative unit between them, the network is convex there and
cannot rise and then fall.

And for two turns or more, `2 × turns − 1` units suffice (**proved**):

```lean
theorem a_triangle_wave_with_one_unit_fewer_than_twice_the_turns
    (turn_count : ℕ)
    (two_or_more : 2 ≤ turn_count) :
    ∃ unit_gain unit_slope unit_bias : ℕ → ℝ,
      let units := Finset.range (2 * turn_count - 1)
      let network :=
        EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
      ∀ i < turn_count,
        network ((2 * i : ℕ) : ℝ) < network ((2 * i + 1 : ℕ) : ℝ)
          ∧ network ((2 * i + 2 : ℕ) : ℝ) < network ((2 * i + 1 : ℕ) : ℝ) := by
```

*Read aloud:* for every `turn_count ≥ 2` some network of `2 turn_count − 1` units is lower, higher,
lower at the checkpoints 0, 1, 2, ... that many times. One unit is monotone, so it makes no turn.

*Why it is true.* One unit facing left gives the first rise, and units with kinks at 1, 2, ...
turn the slope down and up again in turn.

## 5. Depth doubles the turns

**In plain words:** `layer_count` tent layers, of 2 ReLU units each, send an
evenly spaced grid of `2^layer_count + 1` inputs to 0, 1, 0, 1, ...

```lean
theorem tent_layers_zigzag_on_the_grid
    (layer_count : ℕ)
    (grid_index : ℕ)
    (index_is_on_grid : grid_index ≤ 2 ^ layer_count) :
    let grid_point : ℝ := (grid_index : ℝ) / 2 ^ layer_count    -- the grid cuts [0, 1] into 2 ^ layer_count equal steps
    let network_output := APPLY_TENT^[layer_count] grid_point   -- `^[layer_count]`: the tent, applied that many times
    let zigzag_value : ℝ := if Even grid_index then 0 else 1    -- 0, 1, 0, 1, ... along the grid
    network_output = zigzag_value := by
```

*Read aloud:* at grid point number `grid_index` the stack gives 0 when the
number is even and 1 when it is odd.

*Why it is true.* One tent layer folds the unit interval in half. The next
layer works on the folded line, so it folds both halves at once. Each layer
doubles the number of copies.

![Three panels of the tent stack with 1, 2 and 4 layers: 1, 2 and 8 peaks, with dots on the grid points at 0 and 1.](tent-turns-double.png)

*On the grid the outputs were exactly 0 and 1 for 1 to 20 layers
(**measured**, difference 0). On the grid of `3^layers` steps they were not.*

That looks like storing `2^layer_count` answers in `2 × layer_count` units. It
is not. The stack draws one pattern, the same zigzag at every scale. Write its
weights with a fixed number of bits each. In a deep stack that is far fewer
than `2^layer_count` bits in all, so it cannot be set to every pattern of that
length (**argued** from the count of Section 9).

> **Key takeaway.** Depth buys pattern, not storage.

## 6. The tent curve passes near every point

**In plain words:** for any input and any label between 0 and 1, the stack
takes that label at some input within `1 / 2^layer_count`.

```lean
theorem tent_layers_cover_within_one_over_two_to_the_layers
    (layer_count : ℕ)
    {input label : ℝ}
    (input_in_unit : input ∈ Set.Icc (0 : ℝ) 1)
    (label_in_unit : label ∈ Set.Icc (0 : ℝ) 1) :
    let unit_interval := Set.Icc (0 : ℝ) 1
    let max_gap := 1 / 2 ^ layer_count  -- each layer halves the gap, starting from 1
    let is_close := fun (other_input : ℝ) => |input - other_input| ≤ max_gap
    let hits_label := fun (other_input : ℝ) =>
      APPLY_TENT^[layer_count] other_input = label
    ∃ other_input ∈ unit_interval,
      is_close other_input ∧ hits_label other_input := by
```

*Read aloud:* some input close to yours hits your label exactly.

*Why it is true.* Fold the input once, ask the same question of the shorter
stack, and unfold the answer. Each unfolding halves the sideways gap.

![Sideways gap to an input that hits the label, on a log scale, against the number of tent layers from 1 to 12: the largest of 2,000 points sits just under the line 1 over 2 to the layers, and the median about three times lower.](tent-passes-near-every-point.png)

*2,000 random points for 1 to 12 layers (**measured**): the largest gap was
0.999 of the ceiling. The hits are solved for on each straight piece of the
zigzag, not found by running the network, so the bound and the control (a label
of 1.5 is hit by no input) are true by construction.*

> **Key takeaway.** Passing near every point is about where the curve goes, not about which labels you can choose.

## 7. Memories: what one update returns, and how many patterns

A **Hopfield network** stores patterns and, from a damaged copy, gives one
back. The modern version returns an attention-weighted average of the stored
patterns.

**In plain words:** one update of that memory is the ideal denoising step, if
all stored patterns have the same length.

```lean
theorem hopfield_recall_equals_ideal_denoiser_for_any_state
    {query : Space}
    {keys : Choices → Space}
    {key_length : ℝ}
    (keys_have_same_length : ∀ i, ‖keys i‖ = key_length)
    {temperature : ℝ}
    (temperature_nonneg : 0 ≤ temperature) :
    let recollected :=
      ATTEND (fun i => inner ℝ query (keys i) / temperature) keys
    let denoised := DENOISE_IDEALLY (√temperature) keys query
    recollected = denoised := by
```

*Read aloud:* attention over the stored patterns, at temperature `temperature`,
is the ideal denoiser at noise level `√temperature`.

*Why it is true.* A squared distance is two lengths less twice the overlap.
With all keys of one length, the lengths add the same number to every score,
and a softmax ignores that.

![Histogram on a log scale of the gap between recall and ideal denoiser over 2,000 draws each: patterns of one length give gaps near 1e-16, patterns of different lengths give gaps near 0.1 and above.](recall-is-denoising.png)

*2,000 draws (**measured**): largest gap 2.6e-14, true by construction (one
softmax written two ways). With patterns of different
lengths the median gap was 0.21.*

The theorem says what an update returns, not how many patterns come back. For
that there is a second theorem.

**In plain words:** if the right pattern's score leads every other by at least
`gap`, a cold softmax gives it almost all the weight.

```lean
theorem cold_softmax_picks_the_top_score
    [DecidableEq Choices] [Nonempty Choices]
    {scores : Choices → ℝ}
    {top : Choices}
    {gap temperature : ℝ}
    (temperature_pos : 0 < temperature)
    (top_leads : ∀ j, j ≠ top → scores j + gap ≤ scores top) :
    let cold_scores := fun j => scores j / temperature
    let top_miss    := 1 - APPLY_SOFTMAX cold_scores top
    let bound       :=
      (Fintype.card Choices - 1) * exp (-gap / temperature)  -- each of the other choices has share at most exp (-gap / temperature)
    top_miss ≤ bound := by
```

*Read aloud:* what the top share misses is at most
`(count - 1) × exp(-gap / temperature)`.

*Why it is true.* Each other share is at most the exponential of its
shortfall, and there are `count - 1` of them.

![Share not on the top pattern against the limit, on log scales, for random memories of 2 to 1,000 patterns: all dots on or below the diagonal.](cold-softmax-returns-the-leader.png)

*20,000 random score lists (**measured**): never above the limit (largest
ratio 1.000). Without the factor `count - 1` the limit was exceeded in
17,857 cases.*

The limit grows only in proportion to the number of patterns, and falls
exponentially with `gap / temperature`. So a memory with well separated
patterns and a low temperature can hold very many (**argued** from the
theorem; how large the gap stays for given patterns is not proved).

How many patterns come back is a measurement (**measured**, one seed):

![Two panels. Left: overlap after recall in a classical Hopfield network of 500 units against stored patterns per unit; it stays near 1 up to 0.12 and falls to 0.62 at 0.20 and 0.39 at 0.24. Right: share of patterns recalled exactly with 64 units, against stored patterns up to 4,000: a softmax memory at inverse temperature 50 stays at 1, Hebb weights fall from 1 to 0 by 16 patterns, a softmax at inverse temperature 1 is at 0.](how-many-patterns-a-memory-holds.png)

*Left: a classical Hopfield network with Hebb weights, run until it stops.
Right: 64 units, 6 signs flipped, one update. The Hebb network there is read
after one update, so it is a stricter test than on the left.*

- **Classical network.** The literature puts its capacity at about 0.138
  patterns per unit (**recollected**). Overlap was 0.998 at 0.10, 0.954 at
  0.14 and 0.848 at 0.16. The prediction "at most 0.60 at 0.20"
  **failed**: the overlap there was 0.621. The fall is slower at 500 units
  than the threshold I wrote.
- **Softmax memory.** With 64 units and 1,000 stored patterns, every one of
  the 300 tried came back at inverse temperature 50; so did 4,000 patterns. At
  inverse temperature 1 none did (**measured**). That such memories hold far
  more patterns than units is known (**recollected**).

> **Key takeaway.** A softmax memory's capacity depends on how far the right pattern leads and how cold the softmax is, not on the number of units alone.

**The output, not only the weights** (**proved**). With `width` the largest distance from the
leading key to another key, the output is within `width × (count − 1) × exp(−gap / temperature)` of
the leading key. The width cannot be left out (**argued**): far keys pull further with the same share.

```lean
theorem softmax_recall_is_close_to_the_leading_key
    {Choices Space : Type*} [Fintype Choices] [DecidableEq Choices]
    [Nonempty Choices] [NormedAddCommGroup Space] [NormedSpace ℝ Space]
    (keys : Choices → Space)
    {scores : Choices → ℝ}
    {top : Choices}
    {gap temperature width : ℝ}
    (temperature_pos : 0 < temperature)
    (top_leads : ∀ j, j ≠ top → scores j + gap ≤ scores top)
    (keys_are_within_the_width : ∀ j, ‖keys j - keys top‖ ≤ width) :
    let shares := APPLY_SOFTMAX fun j => scores j / temperature
    let output := ∑ j, shares j • keys j
    let bound := width * ((Fintype.card Choices - 1) * exp (-gap / temperature))
    ‖output - keys top‖ ≤ bound := by
```

*Read aloud:* the output is that close to the key with the top score.

*Why it is true.* The miss is the share-weighted sum of the offsets of the other keys from the
top key.

> **Key takeaway.** Little stray weight means an output near the right key, if the keys are not
> far apart.

## 8. One weight for each stored number

**In plain words:** a model linear in its weights that can fit every set of
labels has at least as many weights as data points.

```lean
theorem fitting_everything_needs_one_parameter_per_number
    (predict : Weights →ₗ[ℝ] Outputs)                              -- `→ₗ[ℝ]`: linear, so twice the weights give twice the outputs
    (fits_every_labels : ∀ labels, ∃ weights, predict weights = labels) :
    let label_count  := finrank ℝ Outputs                          -- one label for each data point: the number of data points
    let weight_count := finrank ℝ Weights                          -- `finrank`: how many numbers the weights hold
    label_count ≤ weight_count := by
```

```lean
theorem too_few_weights_cannot_fit_something
    (predict : Weights →ₗ[ℝ] Outputs)
    (too_few_weights : finrank ℝ Weights < finrank ℝ Outputs) :    -- fewer weights than data points
    ∃ labels : Outputs,
      let no_weights_fit_them := ∀ weights, predict weights ≠ labels
      no_weights_fit_them := by
```

*Read aloud:* with fewer weights than data points, some set of labels cannot
be fitted, whatever the weights.

*Why it is true.* A linear map cannot reach more dimensions than it starts
from. The second statement is the first turned round.

![Share of random label sets realised against the number of data points, for a model linear in 20 weights. Real labels: 1 up to 20 points and 0 from 21. Yes-or-no labels read from the sign: 1 up to 30, 0.72 at 35, 0.47 at 40.](labels-fitted-against-points.png)

*40 label sets for each point count (**measured**). Real labels were fitted
exactly up to 20 points and never from 21. The control reads only the sign, and
goes on far past 20: all 40 at 30 points, 0.47 at 40. So this count is about
real numbers, not about yes and no.*

> **Key takeaway.** For real targets and a linear model, examples beyond the number of weights cannot all be fitted by free choice.

## 9. One bit for each stored bit

**In plain words:** let the weights be anything at all, but written down in
`bit_count` bits. Then at most `bit_count` yes-or-no answers can be chosen
freely.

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

*Read aloud:* if a network whose weights take `bit_count` bits realises every
labelling of some inputs, there are at most `bit_count` of them.

*Why it is true.* `bit_count` bits spell at most `2^bit_count` settings. One
setting gives one labelling. So there are at least as many settings as
labellings (`memorising_needs_two_to_the_inputs_settings`).

No design gets around this: it says nothing about layers or widths.

![Most points with every labelling against bits of weights. Threshold units with 1, 2 and 3 inputs stay at 2, 3 and 4 points as bits grow, well under the line points equals bits. A star shows one real weight in a sine memorising 8 points.](points-memorised-against-bits.png)

*Threshold units with weights on a grid, 9 designs (**measured**, 300 point
sets each). Staying under the line is forced by counting, so it is not evidence.
The star is: one real weight in `sign(sin(weight × input))` gave all 256
labellings of 8 inputs, each weight built so that its digits spell the labels.
A real weight is not a few bits.*

**A line, yes or no.** For yes-or-no labels and a flat score, the count is
sharper. With `weights` weights, points in general position and `points`
points, the share of labellings realised by a boundary through the origin is (**proved** below:
Cover 1965)

```
2 × ( C(points-1, 0) + ... + C(points-1, weights-1) ) / 2^points
```

It is exactly one half at `points = 2 × weights`. By hand, with 2 weights and
3 points: `2 × (1 + 2) = 6` of 8. With 3 weights and 4 corners: `2 × (1 + 3 + 3)
= 14` of 16, which is Section 3.

![Share of labellings realised against points per weight. Formula curves for 5, 20 and 100 weights all cross one half at 2 points per weight and are steeper with more weights; dots measured with 20 weights lie on the middle curve; a cross for points in a subspace of 10 dimensions sits at one half at 1 point per weight.](cover-count.png)

*400 random labellings for each point count, 20 weights (**measured**): 1.000
at 20 points, 0.515 at 40, 0.003 at 60, never more than 0.036 from the formula.
Points kept in 10 dimensions reached one half already at 20 points, so the
count is of the directions the inputs span, not of the weights written down.*

> **Key takeaway.** Count about two random yes-or-no labels for each direction a linear classifier can use.

**Cover's count** (**proved**). `n ≥ 1` points in general position in `d` dimensions, meaning any
`d` or fewer of them are linearly independent, have exactly
`2 × (C(n−1, 0) + ... + C(n−1, d−1))` labellings made by a flat boundary through the origin. In the
plane, `d = 2`, that is `2n`.

```lean
theorem covers_count_of_the_labellings_a_boundary_through_the_origin_can_make
    (more_points : ℕ)
    {Space : Type*} [AddCommGroup Space] [Module ℝ Space]
    [FiniteDimensional ℝ Space]
    (points : Fin (more_points + 1) → Space)
    (general : ARE_IN_GENERAL_POSITION points) :
    (GET_LABELLINGS_MADE_THROUGH_THE_ORIGIN points).ncard
      = 2 * ∑ k ∈ Finset.range (finrank ℝ Space), more_points.choose k := by
```

*Read aloud:* here the number of points is `more_points + 1`.

*Why it is true.* A new point splits exactly those old labellings whose boundary can be drawn through
it, and those are labellings in one dimension less: Pascal's rule.

**Independent features fit any labels** (**proved**). If the feature rows at the points are linearly
independent, a linear model fits any real labels there.

```lean
theorem independent_feature_rows_fit_any_labels
    {Points Features : Type*} [Fintype Points] [Fintype Features]
    (feature_table : Matrix Points Features ℝ)
    (rows_are_independent : LinearIndependent ℝ feature_table.row)
    (labels : Points → ℝ) :
    ∃ weights : Features → ℝ, feature_table.mulVec weights = labels := by
```

*Why it is true.* Independent rows mean that no point's features are a mix of the others', so the
feature table reaches every list of labels.

> **Key takeaway.** Features that tell the points apart well enough can be fitted to any labels.

## 10. Many classes: each label costs log2 of the classes

**In plain words:** to store every way of giving one of `class_count` classes to
each of `input_count` inputs, a model needs `class_count^input_count` settings.
In bits, `class_count^input_count` can be at most `2^bit_count`, so each stored
label costs `log2(class_count)` bits.

```lean
theorem storing_every_labelling_needs_classes_to_the_inputs_settings
    {Settings : Type*} [Fintype Settings]
    (input_count class_count : ℕ)
    (labelling_of : Settings → Fin input_count → Fin class_count)
    (every_labelling_is_stored : Function.Surjective labelling_of) :
    class_count ^ input_count ≤ Fintype.card Settings := by
```

```lean
theorem storing_every_labelling_in_bits_needs_enough_bits
    (input_count class_count bit_count : ℕ)
    (labelling_of : (Fin bit_count → Bool) → Fin input_count → Fin class_count)
    (every_labelling_is_stored : Function.Surjective labelling_of) :
    class_count ^ input_count ≤ 2 ^ bit_count := by
```

*Read aloud:* if every labelling is produced by some setting, there are at least
as many settings as labellings; and `bit_count` bits give `2^bit_count`
settings.

`labelling_of` takes a setting to the labelling it produces.
`Function.Surjective` says that every labelling is produced by some setting.

*Why it is true.* There are `class_count^input_count` labellings. One setting
produces one labelling, so covering them all takes that many settings. Then put
`2^bit_count` for the number of settings. With two classes this is the count of
Section 9 (`memorising_needs_two_to_the_inputs_settings`).

![Most inputs with every labelling against bits from 1 to 16, for 2, 3 and 10 classes: the points sit on or just below three straight lines, bits divided by log2 of the classes, with 16 inputs for 2 classes, 10 for 3 and 4 for 10 at 16 bits.](stored-classes-against-bits.png)

*All settings enumerated, for 1 to 16 bits and 2 to 10 classes, with a model
that reads the bits as a number written in base `class_count` (**measured**; no
random numbers; true by construction for such a lookup, so it shows the limit
is reached and is no test of it). In all 144 cases it stored exactly the largest number of
inputs the bits allow. So the limit is reached, by a lookup of this kind. The
two controls, wrong versions of the claim, failed: "`class_count × input_count`
settings are enough", and "one bit for each label whatever the classes".*

By hand: 16 bits and 3 classes. `3^10 = 59,049` is at most `2^16 = 65,536`, and
`3^11 = 177,147` is not. So 10 labels, not 16.

> **Key takeaway.** A label with `class_count` choices costs `log2(class_count)` bits, and no design stores more.

## 11. A lookup table fits anything

**In plain words:** give each input its own feature, and the weights are the
labels.

```lean
theorem table_lookup_fits_anything
    {Inputs : Type*}
    [Fintype Inputs]
    [DecidableEq Inputs]
    (labels : Inputs → ℝ)
    (input : Inputs) :
    let one_hot_features : Inputs → ℝ := Pi.single input (1 : ℝ)  -- 1 at `input`, 0 at every other input
    let flat_output := ∑ i, labels i * one_hot_features i         -- weight `labels i` on feature `i`
    flat_output = labels input := by
```

*Read aloud:* with one feature per input, any labels are a flat function of the
features.

*Why it is true.* At your input one feature is 1 and the rest are 0, so the sum
returns your label.

![Largest miss over 100 points against the number of one-hot features: 1 up to 99 features and 0 at 100.](lookup-table-misses.png)

*The fit is exact with 100 features (forced by construction). With 99 some
label is missed by 1 (also by construction: that input has no feature).*

This is the sufficient side of Section 8: one weight for each point is enough,
when the features tell the points apart.

> **Key takeaway.** Memorising needs no cleverness, only a separate feature for each input.

## 12. A narrow last layer

The last layer of a language model scores each word by the overlap of the
context's `hidden_size` numbers with the word's `hidden_size` numbers.

**In plain words:** the table of scores has rank at most `hidden_size`, so with as many words as contexts, and
more contexts than that, some table cannot be made.

```lean
theorem softmax_bottleneck
    (context_vectors : HiddenVectors Context hidden_size)
    (word_vectors : HiddenVectors Word hidden_size) :
    let score_table := context_vectors * word_vectors.transpose
    let table_rank  := score_table.rank
    table_rank ≤ hidden_size := by
```

```lean
theorem some_score_table_cannot_be_matched
    {context_count : ℕ}
    (hidden_size_lt : hidden_size < context_count)
    (context_vectors : HiddenVectors (Fin context_count) hidden_size)
    (word_vectors : HiddenVectors (Fin context_count) hidden_size) :
    let score_table := context_vectors * word_vectors.transpose
    let identity_table : Matrix (Fin context_count) (Fin context_count) ℝ := 1  -- one on the diagonal, zero elsewhere
    score_table ≠ identity_table := by
```

*Read aloud:* one row per context and one column per word, the table's rank is
at most the number of hidden numbers; so it cannot be the table that scores
each context's own word one and the others zero.

*Why it is true.* The table is a product of two matrices, and a product has at
most the rank of its narrower side. The identity table has full rank.

![Two panels. Left: the rank of the score table equals the hidden size for 1 to 28, and the rank of the table of log probabilities is one higher each time. Right: the distance from the best table of a given rank to the identity table of 50 contexts, falling from about 6.9 at 2 hidden numbers to 0 at 50, on the line square root of 50 minus hidden.](score-table-rank.png)

*(**measured**) 40 contexts and 30 words; 50 contexts and 500 random tables for
each size. The rank of the scores and the distance of each fitted table are
true by construction (a product of that width, fitted by least squares). The log
probabilities had rank exactly one higher in all 28 sizes,
so the theorem is about scores, not log probabilities. That no table of that rank is
nearer than `√(50 - hidden_size)` is **proved** below.*

**A common misunderstanding.** "A model with 2 hidden numbers can only tell a
few words apart." Not for the top word. The theorem forbids exact scores, not
the right winner.

**In plain words:** give each stored point a score that is flat in the input,
with a term for the point's length. At each stored point, its own score is the
highest.

```lean
theorem anchor_scores_highest_at_itself
    {anchor other_anchor : Space}
    (anchors_differ : other_anchor ≠ anchor) :
    let score_of_other_anchor := GET_ANCHOR_SCORE other_anchor anchor  -- both scores are read at the point `anchor` itself
    let score_of_own_anchor   := GET_ANCHOR_SCORE anchor anchor
    score_of_other_anchor < score_of_own_anchor := by
```

*Read aloud:* at the point `anchor`, every other anchor scores lower than
`anchor` itself.

*Why it is true.* The score is the squared length of the input less its squared
distance to the anchor. That distance is zero only for the point's own anchor.
The space may have 2 numbers, and there may be any number of anchors.

![Share of points that score highest at themselves, against the number of points, each with 2 numbers: 1.0 up to 1,000 points with the length term, falling from 0.4 to near 0 without it.](top-score-names-the-point.png)

*200 points on a circle and 200 with uneven lengths: all 200 named
(**measured**). Without the length term, 12 of 200. The term is a bias for each
word.*

> **Key takeaway.** A narrow layer cannot produce every table of scores, yet it can still name the right word.

**How far from the identity** (**proved**). A table of rank `d` differs from the `n` by `n` identity
by at least `√(n − d)`, the root of the summed squared differences.

```lean
theorem a_table_of_low_rank_is_far_from_the_identity
    {size hidden_size : ℕ}
    (table : Matrix (Fin size) (Fin size) ℝ)
    (rank_is_low : table.rank ≤ hidden_size) :
    let distance := √(∑ i, ∑ j, ((1 : Matrix (Fin size) (Fin size) ℝ) i j
      - table i j) ^ 2)
    √((size : ℝ) - hidden_size) ≤ distance := by
```

*Read aloud:* rank at most `hidden_size` forces a distance of at least `√(size − hidden_size)`.

*Why it is true.* The table sends `n − d` orthogonal directions of length one to zero, and the
identity moves each by its length. The right panel above measures this distance.

## 13. Gates and codes

Two more counts of what a part of a network can carry.

**In plain words:** a mixture of experts blends experts with shares from a
gate. Between two inputs the output changes by at most the most any expert
changes, plus the spread of the experts times the total change of the shares.

```lean
theorem gate_adds_slope_only_through_the_spread
    {gates : Expert → ℝ}
    {other_gates : Expert → ℝ}
    {outputs : Expert → ℝ}
    {other_outputs : Expert → ℝ}
    {max_expert_change : ℝ}
    {low : ℝ}
    {high : ℝ}
    (gates_nonneg : ∀ i, 0 ≤ gates i)
    (gates_sum_to_one : ∑ i, gates i = 1)
    (other_gates_sum_to_one : ∑ i, other_gates i = 1)
    (experts_change_little :
      ∀ i, |outputs i - other_outputs i| ≤ max_expert_change)
    (outputs_above_low : ∀ i, low ≤ other_outputs i)
    (outputs_below_high : ∀ i, other_outputs i ≤ high) :
    let blend         := ∑ i, gates i * outputs i
    let other_blend   := ∑ i, other_gates i * other_outputs i
    let blend_change  := |blend - other_blend|
    let spread        := high - low
    let gate_change   := ∑ i, |gates i - other_gates i|
    let change_limit  := max_expert_change + spread * gate_change
    blend_change ≤ change_limit := by
```

*Read aloud:* the blend changes by at most
`max_expert_change + (high - low) × gate_change`.

*Why it is true.* Split the change into experts moving under fixed shares and
shares moving over fixed experts. In the second part, subtracting `low` from
every expert costs nothing, since both sets of shares add to one.

![Change of the blend against the limit for 3,000 random blends of 5 experts: all below the diagonal.](gate-blend-within-limit.png)

*20,000 random blends (**measured**): never above the limit (largest ratio
0.829). Without the gate term the limit failed in 12,562.*

So a gate adds slope only through how far apart the experts are. Where they
agree it adds none, however fast it switches. Attention with scores that depend
on the input is a gate of this kind (**argued**).

**The penalty of a variational autoencoder.** The encoder gives each input a
code drawn from a bell curve with a centre and a width. The penalty on that
code has the closed form `(centre² + width² - 1 - log(width²)) / 2`
(**recollected**: Kingma and Welling 2014 [@kingma2014variational]; here it is taken as the definition).

**In plain words:** the penalty is at least half the squared distance of the
centre from the origin, never negative, and zero only for the code that ignores
its input.

```lean
theorem code_penalty_charges_for_travel
    (centre : ℝ)
    {width : ℝ}
    (width_ne_zero : width ≠ 0) :
    let half_squared_centre := centre ^ 2 / 2
    let penalty             := GET_CODE_PENALTY centre width
    half_squared_centre ≤ penalty := by
```

```lean
theorem code_penalty_is_at_least_zero
    (centre : ℝ)
    {width : ℝ}
    (width_ne_zero : width ≠ 0) :
    let penalty := GET_CODE_PENALTY centre width
    let no_penalty : ℝ := 0
    no_penalty ≤ penalty := by
```

```lean
theorem code_penalty_is_zero_exactly_for_the_code_that_ignores_its_input
    (centre : ℝ)
    {width : ℝ}
    (width_ne_zero : width ≠ 0) :
    let penalty            := GET_CODE_PENALTY centre width
    let penalty_is_zero    := penalty = 0
    let centre_is_zero     := centre = 0
    let width_is_one       := width ^ 2 = 1
    let code_ignores_input := centre_is_zero ∧ width_is_one
    penalty_is_zero ↔ code_ignores_input := by
```

*Read aloud:* half the squared centre is at most the penalty; the penalty is at
least zero; it is zero exactly when the centre is zero and the width squared is
one.

*Why it is true.* `log x` is at most `x - 1`, with equality only at 1. Put
`x = width²`.

![Penalty against the centre of the code for widths 0.1, 1 and 3, all above or on the dashed half squared centre; only width 1 touches zero.](code-penalty-and-travel.png)

*A grid of 160,400 codes (**measured**): the penalty was never below half the
squared centre beyond rounding (`-8.9e-16`), and the only zero was at centre 0,
width 1. At width 0, outside the hypothesis, Lean's `log 0 = 0` gives -0.5.*

In the terms of [code length](../code-length/README.md), the penalty charges
the code for its travel from the origin, and a code that travels nowhere says
nothing (**argued**).

> **Key takeaway.** A code is charged for how far it goes from the one code that carries no information.

## 14. Memorising with a real network

There is no theorem for this section. It is what the small runs of Section 1
show (**measured**, one seed, 20 Gaussian inputs, coin-flip labels).

- **Capacity goes with parameters.** The slope of `log(points)` against
  `log(parameters)` was 1.13 (predicted 0.8 to 1.2), with 2.0 to 2.5 points per
  parameter (predicted 0.3 to 4).
- **Labels with a rule are easier.** Labels from a linear rule were fitted to
  99.9 per cent at 5 points per parameter.
- **Depth did not add storage here.** At about 700 parameters, one layer held
  1,762 points and three layers 1,458, a ratio of 0.83 (predicted between 0.67
  and 1.5). One size, one seed.

These are floors for one optimiser and one step budget. For ReLU networks with
real weights the known bounds grow with weights times layers (**recollected**:
Bartlett et al. 2019 [@bartlett2019nearly]), which is a ceiling that precise
weights and contrived settings approach, not what training reached here.

## 15. What to do with it

1. **Count before you trust a training accuracy.** Divide your number of
   examples by your number of parameters. Well under 2, a network like the ones
   above can memorise coin flips, so 100 per cent on the training set shows
   nothing. Use a held-out set. (**measured** for small one-layer networks on
   random inputs; **argued** elsewhere.)
2. **Run the shuffled-label control.** Train the same model, same settings, on
   shuffled labels. If it also reaches 100 per cent, your model has the room to
   memorise your data set, and only held-out data tells the two apart
   (**recollected**: [@zhang2017rethinking]).
3. **Hold a linear probe to the two counts.** A probe on features with `rank`
   independent directions can fit any real targets on `rank` examples whose
   feature rows are independent (**proved**,
Section 9),
   and random yes-or-no labels on about `2 × rank` of them (**measured**, not
   proved). Use many more examples than that, and report the same probe on
   shuffled labels.
4. **Count the rank, not the width.** Repeated or dependent features add no
   capacity (**measured**, Section 9).
5. **Check the bit budget, but do not expect it to bind.** Examples ×
   log2(classes) against parameters × bits per weight. If the first is larger,
   arbitrary labels cannot all be stored (**proved** for any number of classes,
   Section 10). A million 8-bit weights are 8 million bits; 50,000
   labels in 10 classes are about 166,000. So quantising seldom stops
   memorising.
6. **For a softmax memory or an attention lookup, watch the gap and the
   temperature.** The weight lost to wrong entries is at most
   `(count - 1) × exp(-gap / temperature)` (**proved**). Ten times more entries
   cost only `temperature × log 10` of extra gap for the same limit
   (**argued** from the formula).
7. **For a narrow last layer, ask what you need.** Exact scores for every
   context and word are out of reach when there are as many words as contexts and more contexts than hidden numbers
   (**proved**). The right top word is not ruled out (**proved** for a score
   with a bias per word).

## How this meets the squiggly line

A squiggly curve passes near every point, and it is tempting to read that as
"it can fit anything". The counts say otherwise. Passing near points is about
where the curve goes. Fitting chosen labels at chosen inputs is about how many
free numbers, or bits, the curve has. The tent curve passes within
`1 / 2^layer_count` of every point (**proved**) and has only `2 × layer_count`
units to set.

So a network does two separate things. **Storing** arbitrary answers costs one
number, or one bit, for each. **Expressing** a pattern with structure can be
exponentially cheaper with depth. A network generalises when its data has the
second kind of regularity and it is forced to use it. It memorises when it has
the room and nothing stops it (**argued**).

**Audit of the connection (8 Dec 2026).** Tools only. The Lean statements here
are about another idea in a simplified model, and none of them has a slope
limit, a nearest distance, a squeeze or the travel in it, apart from the tent
curve of Section 6. The page shares methods with the book and is not evidence
for the squiggly line conjecture. See [the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## What is not shown

- **Networks that are not linear in their weights, with exact real weights.**
  Section 8 is for models linear in their weights, Section 9 for weights of
  finite precision. Nothing here bounds a ReLU network with real weights
  (**open** here).
- **Cover's count with a free offset.** Proved is the count for boundaries through the origin. A
  boundary with an offset is the same count with one dimension more, after adding a coordinate that
  is always one; that step is **argued**, not written.
- **How many patterns a memory holds.** The theorems give one update and the
  softmax limit. No capacity is proved, for the classical or the modern
  Hopfield network.
- **That a real network of a given size memorises a given data set.** Section
  14 is a measurement on random inputs. Images and text differ (**open**).
- **Random labels are the worst case.** Capacity for labels with structure is a
  different and harder question (**open**).
- **That the penalty is the coding distance** between two bell curves, and the
  bottleneck for log probabilities, where the rank can be one higher
  (**measured**), are not proved.

## Run it yourself

```
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/capacity/capacity.ipynb
```

The notebook runs on a CPU in a few minutes, mostly the network training. It
writes the figures and `capacity_results.json`. Of 42 checks and
hypotheses, 41 passed; several of the 41 cannot fail, as said where they are
quoted. The one failure is the classical Hopfield
prediction of Section 7.

## Check yourself

1. A model linear in its weights has 50 weights. What is the most data points
   on which it can fit every possible set of real labels?
2. Weights written in 20 bits. What is the most inputs the network can label in
   every possible yes-or-no way?
3. A linear classifier sees 100 examples with coin-flip labels in 80
   independent directions. Would 100 per cent training accuracy surprise you?

4. Weights written in 16 bits. What is the most inputs the network can label in
   every possible way with 3 classes?

**Answers.** (1) At most 50, by
`fitting_everything_needs_one_parameter_per_number`. (2) At most 20, by
`memorising_needs_one_bit_per_stored_bit`. (3) No. 100 is below `2 × 80`, so
almost every labelling is realised (Cover's count, proved in Section 9 for points in general position). (4) At
most 10, since `3^10` is at most `2^16` and `3^11` is not, by
`storing_every_labelling_in_bits_needs_enough_bits`.

## Key takeaways

- A wide shallow ReLU network pays at least one unit for each turn.
- Depth doubles the turns, and the tent curve comes near every point, but
  neither is storage.
- Real labels cost one weight each in a linear model; yes-or-no answers cost
  one bit each in any network.
- A label with `class_count` choices costs `log2(class_count)` bits.
- A linear classifier holds about two random yes-or-no labels for each
  direction.
- A softmax memory can hold many more patterns than units.
- Small networks here memorised 2 to 2.5 random labels per parameter, so run
  the shuffled-label control.

## Our contributions

One failed prediction on this page is an original finding of its own run; the theorems and
the effects measured are known.

- **Negative result.** A classical Hopfield network of 500 units was predicted to have an
  overlap of at most 0.60 at 0.20 patterns per unit. It was 0.621 (one seed). **failed**.
- **New measurement.** One-hidden-layer ReLU networks of 177 to 1,409 parameters fitted
  coin-flip labels on 20 inputs at 2.0 to 2.5 points per parameter (one seed). **measured**.
- **New proof in Lean.** The counting bound for weights of finite precision and the rank
  bound of a narrow last layer (the softmax bottleneck); the proofs checked by Lean
  (`memorising_needs_one_bit_per_stored_bit`, `softmax_bottleneck`) were written for this
  book. **proved**.
- **New proof in Lean.** Cover's count for boundaries through the origin, the sharp count of turns of
  a one-hidden-layer network and the distance of a narrow table from the identity; the proofs
  checked by Lean (`covers_count_of_the_labellings_a_boundary_through_the_origin_can_make`,
  `twice_the_turns_is_at_most_the_units_plus_one`) were written for this book. **proved**.
- **Known.** Capacity of a linear classifier, about two random labels per weight (Cover 1965;
  Gardner 1988), and memorisation of random labels (Zhang and others 2017 [@zhang2017rethinking]).
- **Known.** A softmax memory (modern Hopfield network) as attention over stored patterns,
  which equals the ideal denoiser when the patterns have one length.

## Bibliography

- [@zhang2017rethinking]
- [@bartlett2019nearly]
- [@cover1965geometrical]
- [@gardner1988space]
- [@kingma2014variational]
