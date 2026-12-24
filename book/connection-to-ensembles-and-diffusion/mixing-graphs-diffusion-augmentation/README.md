# Mixing: graph networks, diffusion schedules, augmentation, guidance

**Proofs:** [`Averaging.lean`](../../connection-to-transformers/test-time-compute/Averaging.lean), [`Mixing.lean`](../mixing/Mixing.lean), [`OnAverage.lean`](../mixing/OnAverage.lean), and for mixup [`Regularisers.lean`](../../fundamentals-dropout-noise-and-other-regularisers/dropout-and-noise/Regularisers.lean).
**Experiments:** [`mixing_graphs_diffusion.ipynb`](mixing_graphs_diffusion.ipynb), with the predictions written before the first run in [`PREDICTIONS-mixing.md`](PREDICTIONS-mixing.md) and before the second in [`PREDICTIONS-mixing-followup.md`](PREDICTIONS-mixing-followup.md).
**In the repository:** the fuller chapter [Mixing: graphs, noise schedules and guidance](../mixing/README.md), and the chapter on [averages of models](../averaging/README.md), which shows that an average is never squigglier than what it averages.

> **Why it matters.** Knowing which operations are averages and which are not tells you what can make a
> line steeper.
>
> **Where it fits.** The full page behind [Mixing: graphs, noise schedules and
> guidance](../mixing/README.md). It closes the pages on ensembles and diffusion.

> Many parts of modern models are averages under another name: a layer of a graph
> network, a step of a diffusion noising schedule, a model averaged over shifts of its
> input. An average pulls its inputs together and cannot add squiggle. Classifier-free
> guidance looks like an average and is not one: one of its weights is negative, so it can
> go past what it was made from.
>
> Each of these statements is **proved** in Lean. The notebook measures each on small
> models: all 15 checks of theorems passed, though several are true by construction and are
> not evidence (Section 14). One of the 15 controls was designed wrongly and was repeated. Of ten hypotheses that no theorem covers, eight held and two
> **failed**: guidance did not push samples out of the region of the examples, and mixup did
> not lower the steepest slope.

**How to read this page.** Section 1 lists the averages. Section 2 fixes the notation and
Section 3 is an example you can do by hand. Sections 4 to 10 take one topic each: graph
networks, noise schedules, guidance, augmentation and mixup, baselines, losses, random
directions. Each theorem comes in plain words, then in Lean, then with the idea of the
proof and a graph of measured numbers. Section 11 says what to do with it. If you train a
graph network read Sections 4 and 11; for diffusion, Sections 5, 6 and 11.

**Prerequisites.** You need school mathematics and a little Python. The chapters
[Averages](../../a-map/averages/README.md) and
[Attention](../../fundamentals-attention/attention/README.md) help.

**Markers.** **Proved**: checked by Lean. **Measured**: a number from the notebook (one
seed, numpy on a CPU; the number of draws is given). **Argued**: a reason in words.
**Recollected**: from the literature, not checked here. **Open**: not known. A prediction
that did not hold is reported as **failed**.

## 1. The averages

A **weighted average** is a sum `w1 x1 + w2 x2 + …` whose weights add to one. When no weight
is negative, the result lies among the `x`: between the smallest and the largest, or, for
points, inside the region they span (its standard name is the **convex hull**).

| In the model | What is averaged | Is it an average? |
|---|---|---|
| A layer of a graph network | the values of the nodes | yes |
| A step of a diffusion noising schedule | the data and fresh noise (in variance) | yes, of variances |
| A model averaged over shifts or flips | its outputs on moved inputs | yes |
| The push of a policy gradient | "action taken minus prediction", over actions | yes, and it is zero |
| Classifier-free guidance | the predictions with and without the prompt | **no**: one weight is negative |

## 2. Setting and notation

- **Graph.** There are `n` nodes and one number per node. `W[i][j]` is the weight node `i`
  gives to node `j`; each row adds to one. A **layer** is `values = W @ values`. The
  **weight floor** `m` is a number that every weight is at least. The **spread** is
  `values.max() - values.min()`.
- **Noising.** `β` (`noise_rate`) is how much of the variance one step replaces with fresh
  noise. The **split** is the pair (share of signal, share of noise).
- **Guidance.** `u` is the prediction without the prompt, `c` with it, `w` the strength.
  The guided prediction is `(1 + w) c - w u`.
- **Stretch.** The segment between two points: the straight piece that joins them.

## 3. An example by hand

**Graph.** Three nodes hold 10, 5 and 0. The weights have floor 0.2:

```text
W = [[0.6, 0.2, 0.2],
     [0.2, 0.2, 0.6],
     [0.2, 0.6, 0.2]]
```

One layer gives 7, 3 and 5. The spread fell from 10 to 4, which is
`(1 - 3 × 0.2) × 10`. A second layer gives 5.8, 5.0 and 4.2: spread 1.6. A third leaves
0.64. This table is as bad as the floor allows: it meets the bound at every layer.

**Noising.** With `β = 0.1` each step keeps 0.9 of the signal's share. After ten steps the
signal's share is `0.9^10 = 0.35` and the noise's is 0.65.

**Guidance.** Without the prompt the model predicts 1, with it 2, and `w = 1`. The guided
prediction is `2 × 2 - 1 × 1 = 3`. It is not between 1 and 2. The prompt alone moved the
prediction by 1; guidance moved it by `(1 + w) × 1 = 2`.

**Mixup.** Two examples have labels 0 and 10. The blend 30% of the way from one to the
other gets label 3. A model that gets every such blend right is a straight line between
them.

**Median.** Labels 1, 2 and 100. The mean is 34.3 and the median is 2. Squared error is
least at 34.3, absolute error at 2.

![A schematic in four panels of the by-hand examples. Top left: three nodes start at 10, 5 and 0 and close in layer by layer inside bars of height 10, 4, 1.6 and 0.64. Top right: bars of signal and noise shares that always add to 1, signal falling to 0.35 after ten steps. Bottom left: predictions 1 and 2 joined by a green stretch, and the guided prediction 3 outside it. Bottom right: a straight line of labels from 0 to 10, with label 3 at share 0.3.](diagram-mixing-by-hand.png)

*A diagram drawn by the notebook from the numbers of this section; it is a schematic, not a measurement.*

## 4. Graph networks: depth blurs the nodes

A **message-passing** layer of a graph network replaces each node by a weighted sum of the
nodes. Stack many and the nodes come to hold nearly the same value. Its standard name is
**oversmoothing** (**recollected**).

### Theorem 1. Depth shrinks the spread geometrically

**In plain words.** If each row of weights adds to one and every weight is at least `m`,
then after `L` layers two nodes differ by at most `(1 - n m)^L` times the spread they
started with.

**Rests on 3 theorems of the repository:** `message_passing_layer_shrinks_the_spread`, `two_weighted_averages_differ_by_at_most_the_spread`, `two_weighted_averages_are_close`.

```lean
theorem depth_blurs_the_nodes
    [Nonempty Nodes]
    {node_weights : Nodes → Nodes → ℝ}
    {weight_floor lower_bound upper_bound : ℝ}
    (shrink_nonneg : 0 ≤ 1 - Fintype.card Nodes * weight_floor)
    (weights_above_floor : ∀ i j, weight_floor ≤ node_weights i j)
    (rows_sum_to_one : ∀ i, ∑ j, node_weights i j = 1)
    {node_values : Nodes → ℝ}
    (values_above_lower : ∀ j, lower_bound ≤ node_values j)
    (values_below_upper : ∀ j, node_values j ≤ upper_bound)
    (layer_count : ℕ)
    (node other_node : Nodes) :
    let passed       :=
      (APPLY_MESSAGE_PASSING node_weights)^[layer_count] node_values node
    let other_passed :=
      (APPLY_MESSAGE_PASSING node_weights)^[layer_count] node_values
        other_node
    let gap_size     := |passed - other_passed|
    let shrink       := 1 - Fintype.card Nodes * weight_floor  -- one layer's factor
    let value_range  := upper_bound - lower_bound
    gap_size ≤ shrink ^ layer_count * value_range := by
```

*Read aloud:* after `layer_count` layers, the gap between any two nodes is at most one
layer's factor to the power `layer_count`, times the range at the start.

**Why it is true.** By Theorem 2 one layer puts all the nodes into a band that is narrower
by the factor `1 - n m`. That band is the range for the next layer. Do it `L` times. The
theorem also asks for at least one node and for `n m ≤ 1`, which every table with rows
adding to one meets.

![Spread of node values against layers on a log scale for 40 random graphs with weight floor 0.1. Every blue curve is below the green proved bound 10 times 0.5 to the L. A grey dashed control with two groups that do not listen to each other stays at 10.](depth-blurs-the-nodes.png)

**Measured** on 500 random tables of 5 nodes with floor 0.1, 1 to 8 layers: the spread was
at most 0.898 of the bound. The control, two groups with zero weights between them, still
had spread 10.000 after 8 layers, where the bound would be 0.039.

> **Key takeaway.** With a weight floor, the difference between nodes falls by a fixed factor at every layer.

### Theorem 2. One layer

**In plain words.** One layer leaves any two nodes at most `1 - n m` times the range of the
values apart. This is the same statement as the merging of tokens under attention.

**Rests on 2 theorems of the repository:** `two_weighted_averages_differ_by_at_most_the_spread`, `two_weighted_averages_are_close`.

```lean
theorem message_passing_layer_shrinks_the_spread
    {node_weights : Nodes → Nodes → ℝ}
    {weight_floor lower_bound upper_bound : ℝ}
    (weights_above_floor : ∀ i j, weight_floor ≤ node_weights i j)
    (rows_sum_to_one : ∀ i, ∑ j, node_weights i j = 1)
    {node_values : Nodes → ℝ}
    (values_above_lower : ∀ j, lower_bound ≤ node_values j)
    (values_below_upper : ∀ j, node_values j ≤ upper_bound)
    (node other_node : Nodes) :
    let passed       := APPLY_MESSAGE_PASSING node_weights node_values node
    let other_passed :=
      APPLY_MESSAGE_PASSING node_weights node_values other_node
    let gap_size     := |passed - other_passed|
    let disagreeable := 1 - Fintype.card Nodes * weight_floor  -- `node_count * weight_floor` is shared, the rest can differ
    let value_range  := upper_bound - lower_bound
    gap_size ≤ disagreeable * value_range := by
```

*Read aloud:* the gap between two nodes after a layer is at most the part their weights
need not share, times the range.

**Why it is true.** Two rows of weights that all sit above `m` share `n m` of their weight.
The shared part is the same sum in both and cancels. What is left, `1 - n m` of the weight,
can differ by at most the range.

![A histogram of the gap after one layer for 2,000 random tables of 3 nodes with floor 0.2: all below 4. A green line at 4 is the proved bound, a dashed line on it is a worst-case table that reaches it, and a dotted grey line at 10 is a table with zero weights.](one-layer-reaches-the-bound.png)

**Measured:** the worst-case table of Section 3 reaches the bound (ratio 1.000) and 2,000
random tables stayed at most 0.885 of it. A table with zero entries, which breaks the floor,
left a gap of 10.

> **Key takeaway.** The bound cannot be improved: a table can meet it exactly.

### On a sparse graph

On a real graph a node gives weight only to its neighbours, so most weights are zero and
the theorems do not apply to one layer. After enough layers for every node to reach every
other, and if each node also gives weight to itself, the product of the tables has no
zeros, and the theorems apply to blocks of layers (**proved**, the two theorems after this
list). On a ring of 20 nodes, each giving a third to itself and each
neighbour (**measured**, one graph, both predictions held):

- **A slow start.** With 10 on one half and 0 on the other, the spread was still 10.000
  after 4 layers.
- **A loose bound.** Blocks of 10 layers give a floor of `3.4e-5`, and at 30 layers a bound
  of 9.98. The measured spread was 4.67. The bound is true and says little here.

#### Blocks of layers on a sparse graph

**In plain words.** Suppose that after `block_size` layers every node takes at least the
share `weight_floor` from every node. Then every further block of that many layers shrinks
the largest difference between two nodes by the same factor.

**Rests on Theorem 1** and on two helper theorems:
`several_layers_are_one_layer_of_the_matrix_power` (several layers are one layer whose table
is the matrix power) and `rows_of_a_power_still_add_to_one`. The file is
[`MixingLimits.lean`](../mixing/MixingLimits.lean).

```lean
theorem depth_blurs_a_sparse_graph_in_blocks_of_layers
    [Nonempty Nodes]
    {node_weights : Matrix Nodes Nodes ℝ}
    {block_size : ℕ}
    {weight_floor lower_bound upper_bound : ℝ}
    (shrink_nonneg : 0 ≤ 1 - Fintype.card Nodes * weight_floor)
    (block_above_floor : ∀ i j, weight_floor ≤ (node_weights ^ block_size) i j)
    (rows_sum_to_one : ∀ i, ∑ j, node_weights i j = 1)
    {node_values : Nodes → ℝ}
    (values_above_lower : ∀ j, lower_bound ≤ node_values j)
    (values_below_upper : ∀ j, node_values j ≤ upper_bound)
    (block_count : ℕ)
    (node other_node : Nodes) :
    let after := (APPLY_MESSAGE_PASSING node_weights)^[block_size * block_count] node_values
    let gap_size := |after node - after other_node|
    let shrink := 1 - Fintype.card Nodes * weight_floor
    let value_range := upper_bound - lower_bound
    gap_size ≤ shrink ^ block_count * value_range := by
```

*Read aloud:* if every entry of the `block_size`-th power of the table is at least the floor,
and the rows add to one, then after `block_count` blocks two nodes differ by at most
`(1 - n × floor)` to the `block_count`, times the range at the start.

**Why it is true.** A block of layers is one layer with the power of the table. That table
has no zeros, so Theorem 1 applies to it, one block at a time.

The left panel of the figure under "Two kinds of link" shows the measured spread on the ring
far below this bound.

> **Key takeaway.** A sparse graph blurs too, counted in blocks of layers and not in layers.

#### When such a block exists

**In plain words.** On a connected graph in which every node also listens to itself, some
number of layers takes every node's value to every other node.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem a_connected_graph_with_self_weights_has_a_power_with_no_zeros
    [Nonempty Nodes]
    {node_weights : Matrix Nodes Nodes ℝ}
    (weights_nonneg : ∀ i j, 0 ≤ node_weights i j)
    (self_weights_pos : ∀ i, 0 < node_weights i i)
    (every_node_reaches_every_other :
      ∀ i j, Relation.ReflTransGen (fun from_node to_node => 0 < node_weights from_node to_node) i j) :
    ∃ block_size : ℕ, ∀ i j, 0 < (node_weights ^ block_size) i j := by
```

*Read aloud:* if the weights are not negative, every node gives itself a positive weight and
every node reaches every other along positive weights, then some power of the table has no
zero entry.

**Why it is true.** Each pair is joined by a path, so some power has a positive entry there.
Thanks to the self weights a path can wait, so the entry stays positive in every later power.
Take the largest number needed over all pairs. The ring of the figure under "Two kinds of
link" is such a graph, and there the flat start of the left panel is the layers before the
power has no zeros (**argued**).

The floor is then the smallest entry of that power, which is positive because there are
finitely many (**argued**, not in Lean). The self weights are needed: two nodes that each
take the other's value reach each other, and keep their difference for ever.

```lean
theorem two_nodes_that_swap_their_values_never_blur
    (node_values : Bool → ℝ)
    (layer_count : ℕ) :
    let swap : Bool → Bool → ℝ := fun node other => if other = !node then 1 else 0
    let after := (APPLY_MESSAGE_PASSING swap)^[layer_count] node_values
    |after true - after false| = |node_values true - node_values false| := by
```

*Read aloud:* swapping two values any number of times keeps the size of their difference.

**Why it is true.** One layer swaps the two values, and a swap changes only the sign of the
difference.

> **Key takeaway.** Connected is not enough to blur: the self weights rule out a graph that only swaps.

### Two kinds of link

A common fix for oversmoothing adds a link that skips layers. Which link matters
(**measured**, the same ring, start spread 10):

| layers | spread |
|---|---|
| plain layers, after 200 | 0.017 |
| 0.9 layer + 0.1 previous value, after 400 | 0.000084 |
| 0.9 layer + 0.1 **input** value, after 200 | 8.84 |

A link to the previous layer is still an average of the previous values, so it only slows
the blur. A link to the input mixes the start back in at every layer, and the
spread settles at a positive level (**proved** that it does not vanish where the input
differs, the two theorems below; its size is **measured**).

![Two panels. Left: the spread on a ring of 20 nodes stays at 10 for the first few layers, then falls, far below a green dashed bound that hardly moves from 10. Right: on a log scale, the spread falls steadily for plain layers and for a link to the previous layer, and stays near 9 with a link to the input.](sparse-graph-and-links.png)

#### A link to the input has one fixed point

**In plain words.** Each layer keeps the share `link_share` of the averaged values and takes
the rest from the input. With a share below one there is one set of node values that the
layer leaves as it is, and stacking layers approaches it.

```lean
def APPLY_LAYER_WITH_INPUT_LINK
    (link_share : ℝ)
    (node_weights : Matrix Nodes Nodes ℝ)
    (input_values node_values : Nodes → ℝ) : Nodes → ℝ :=
  fun node => (1 - link_share) * input_values node
    + link_share * APPLY_MESSAGE_PASSING node_weights node_values node
```

*Read aloud:* one layer is `1 - link_share` of the input plus `link_share` of the averaged
values. The third row of the table above has `link_share = 0.9`.

```lean
theorem a_link_to_the_input_has_one_fixed_point_and_the_layers_approach_it
    {link_share : ℝ}
    (share_nonneg : 0 ≤ link_share)
    (share_lt_one : link_share < 1)
    {node_weights : Matrix Nodes Nodes ℝ}
    (weights_nonneg : ∀ i j, 0 ≤ node_weights i j)
    (rows_sum_to_one : ∀ i, ∑ j, node_weights i j = 1)
    (input_values : Nodes → ℝ) :
    let layer := APPLY_LAYER_WITH_INPUT_LINK link_share node_weights input_values
    ∃ fixed_values : Nodes → ℝ,
      layer fixed_values = fixed_values
        ∧ (∀ other, layer other = other → other = fixed_values)
        ∧ Tendsto (fun layer_count => layer^[layer_count] input_values) atTop (𝓝 fixed_values) := by
```

*Read aloud:* for a share from zero to below one, weights that are not negative and rows that
add to one, the layer has a fixed point, it has no other, and the layers approach it from the
input.

**Why it is true.** Averaging does not move two sets of values further apart, and the share
below one shrinks their difference at every layer. A map that shrinks all differences has one
fixed point (Banach). The curve that stays near 9 in the right panel of the figure above is
this approach.

#### And the spread stays there

**In plain words.** If the input differs between two nodes, the fixed point is not the same
number at every node.

```lean
theorem the_fixed_point_with_a_link_to_the_input_keeps_a_spread
    {link_share : ℝ}
    (share_lt_one : link_share < 1)
    {node_weights : Matrix Nodes Nodes ℝ}
    (rows_sum_to_one : ∀ i, ∑ j, node_weights i j = 1)
    {input_values fixed_values : Nodes → ℝ}
    (is_fixed : APPLY_LAYER_WITH_INPUT_LINK link_share node_weights input_values fixed_values
      = fixed_values)
    {node other_node : Nodes}
    (inputs_differ : input_values node ≠ input_values other_node) :
    ∃ first second, fixed_values first ≠ fixed_values second := by
```

*Read aloud:* if the values are fixed by the layer and the input differs somewhere, the fixed
values differ somewhere.

**Why it is true.** If the fixed values were all one number, the average would be that number
too, and the layer equation would then force the input to be that number at every node.

The theorem gives no size for the spread; the 8.84 of the table is **measured**.

> **Key takeaway.** A link to the input stops the collapse; a link to the previous layer only slows it (**measured**).

### A small spread is not yet lost information

The theorems bound the spread, not what a readout can recover from it. On 20 random graphs
of two communities of 100 nodes, features were smoothed `L` times and a logistic regression
was trained on 40 nodes with a fixed rate and step count (**measured**, medians):

| smoothing layers | 0 | 2 | 8 | 16 | 64 |
|---|---|---|---|---|---|
| spread left (share of the start) | 1 | 0.147 | 0.015 | 0.0015 | 1.6e-9 |
| accuracy, features as they are | 0.70 | 0.99 | 0.97 | 0.49 | 0.49 |
| accuracy, each column rescaled | 0.70 | 0.99 | 0.99 | 0.99 | 0.99 |

A little smoothing helps. From 16 layers on, the readout on the raw features is at chance,
because a fixed training budget cannot use differences that small. Rescaling each column
brings the accuracy back. So here the differences were still there and only small
(**measured**; for plain linear smoothing in 64-bit numbers. With less precision, or with
trained weights and nonlinearities between layers, it is **open** here).

![Two panels against smoothing layers. Left: test accuracy rises from 0.70 to about 0.99 at 2 layers for both readouts; on raw features it drops to 0.49 from 16 layers on, with rescaled columns it stays at 0.99. Right: the spread left falls on a log scale from 1 to about one billionth.](readout-with-depth.png)

## 5. Diffusion noise schedules

The forward process of a diffusion model repeats one step: shrink the data a little and add
fresh noise [@ho2020denoising]. Follow the variance. A step keeps `1 - β` of each share and
adds `β` of fresh noise.

### Theorem 3. The total stays one

**In plain words.** If the signal's and the noise's shares add to one before a step, they
add to one after it.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem noising_step_keeps_total_variance_at_one
    (noise_rate : ℝ)
    {split : VarianceSplit}
    (split_sums_to_one : split.1 + split.2 = 1) :
    let stepped       := TAKE_NOISING_STEP noise_rate split
    let stepped_total := stepped.1 + stepped.2
    let full_variance : ℝ := 1
    stepped_total = full_variance := by
```

*Read aloud:* one noising step keeps the total share equal to one.

**Why it is true.** `(1 - β) signal + (1 - β) noise + β = (1 - β) × 1 + β = 1`.

The two bars that always add to 1 in the figure of Section 3 are this statement, and the
figure under Theorem 4 shows the flat sum over many steps.

> **Key takeaway.** Noising moves share from the signal to the noise and adds none.

### Theorem 4. The signal's share is a product

**In plain words.** With the same `β` at every step, the signal's share after `n` steps is
`(1 - β)^n` of what it was.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem signal_share_after_many_noising_steps
    (noise_rate : ℝ)
    (split : VarianceSplit)
    (step_count : ℕ) :
    let signal_after    :=
      ((TAKE_NOISING_STEP noise_rate)^[step_count] split).1
    let signal_expected := (1 - noise_rate) ^ step_count * split.1  -- one factor of 1 - noise_rate per step
    signal_after = signal_expected := by
```

*Read aloud:* after `step_count` steps the signal's share is `(1 - noise_rate)` to that
power times what it was.

**Why it is true.** One step multiplies the signal by `1 - β` and adds nothing to it.
Induction on the steps.

![Two panels against noising steps at rate 0.1. Left: the signal share falls and the noise share rises, and their sum is a flat line at 1. Right: the proved curve 0.9 to the n, dots measured on a million Gaussian numbers that lie on it, and a dotted control with alternating rates 0.02 and 0.18 that is slightly different.](noising-shares.png)

**True by construction** (the code is the definition of the step): 1,000 random splits kept a
total within `1.1e-16` of 1, and a split summing to 0.5 did not (0.55 after one step). **Measured:** On 1,000,000 Gaussian numbers noised step by step the
signal's share after ten steps was 0.3478 against `0.9^10 = 0.3487`, within 0.0011 over 30
steps. Rates alternating 0.02 and 0.18, which breaks "the same `β`", gave 0.3351.

> **Key takeaway.** The weight on the data shrinks geometrically, and the two shares never stop adding to one.

### The last step of a schedule

With rates that change from step to step the share is the product of the `(1 - β)`
(**argued**: the same induction; the Lean theorem has one rate). Linear rates from 0.0001
to 0.02 over 1,000 steps [@ho2020denoising] (**recollected**) leave a signal share of `4.0e-5` at the end
(**from the formula**). The same two end rates over 100 steps leave **0.36**. Then the last
noised image is still a third signal, while the sampler starts from pure noise.

![Signal share against the part of the schedule done, on a log scale. With 1,000 steps it falls to about 4 in 100,000; with 100 steps and the same end rates it only falls to about 0.36.](schedule-last-step.png)

## 6. Classifier-free guidance is not an average

Guidance takes `(1 + w)` of the prediction with the prompt minus `w` of the prediction
without it. The weights add to one, but for `w > 0` one is negative.

### Theorem 5. The guided prediction is off the stretch

**In plain words.** For a positive strength, and two predictions that differ, the guided
prediction is not between them.

**Rests on 1 theorem of the repository:** `guidance_moves_along_the_prompt_direction`.

```lean
theorem guidance_is_not_an_average
    {guidance_strength : ℝ}
    (strength_pos : 0 < guidance_strength)
    {without_prompt with_prompt : Space}
    (predictions_differ : with_prompt ≠ without_prompt) :
    let guided  :=
      APPLY_GUIDANCE guidance_strength without_prompt with_prompt
    let stretch := segment ℝ without_prompt with_prompt
    guided ∉ stretch := by
```

*Read aloud:* with a positive strength the guided point is not on the segment from the
prediction without the prompt to the one with it.

**Why it is true.** A point of the stretch is `u` plus a share, at most one, of the step
`c - u`. The guided point is `u` plus `(1 + w)` of the step. The two would need
`1 + w - share = 0`, and that is at least `w > 0`.

The left panel of the figure under Theorems 6 and 7 shows the position leaving the stretch.

> **Key takeaway.** A positive guidance strength is an extrapolation, not a mix.

### Theorems 6 and 7. It moves along the prompt's direction, 1 + w times as far

**In plain words.** The guided move from `u` points the way the prompt points and is
`1 + w` times as long as the prompt's own move.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem guidance_moves_along_the_prompt_direction
    (guidance_strength : ℝ)
    (without_prompt with_prompt : Space) :
    let guided_move :=
      APPLY_GUIDANCE guidance_strength without_prompt with_prompt
        - without_prompt
    let scaled_move :=
      (1 + guidance_strength) • (with_prompt - without_prompt)
    guided_move = scaled_move := by
```

*Read aloud:* guided minus plain equals `(1 + w)` times (with prompt minus without).

**Rests on 1 theorem of the repository:** `guidance_moves_along_the_prompt_direction`.

```lean
theorem guided_step_is_longer_by_one_plus_strength
    {guidance_strength : ℝ}
    (strength_ok : 0 ≤ 1 + guidance_strength)
    (without_prompt with_prompt : Space) :
    let guided_length :=
      ‖APPLY_GUIDANCE guidance_strength without_prompt with_prompt
        - without_prompt‖
    let scaled_length :=
      (1 + guidance_strength) * ‖with_prompt - without_prompt‖
    guided_length = scaled_length := by
```

*Read aloud:* for a strength of at least -1, the guided step is `(1 + w)` times as long.

**Why it is true.** Expand: `(1 + w) c - w u - u = (1 + w)(c - u)`. Taking lengths brings out
`|1 + w|`, which is `1 + w` when `w ≥ -1`.

![Two panels against guidance strength. Left: the position of the guided prediction on the line through the two predictions rises through the shaded stretch from 0 to 1 and leaves it for positive strength. Right: the ratio of the guided step to the plain step for 10,000 random pairs lies on 1 plus w; for w below minus 1, where the theorem does not apply, it is the absolute value instead.](guidance-off-the-stretch-and-length.png)

**Measured** on 10,000 random pairs in 3 dimensions. Move: the two sides agreed within
`7e-15`, and a factor `w` in place of `1 + w` was off by up to 6.3. Length: within `5e-14`
(move and length are the same algebra written twice, so their agreement is true by construction);
at `w = -3` the two sides differed by four step lengths. Off the stretch: for `w` from 0.1 to
10 the guided point was never nearer than 0.092 to it; for `w` from -1 to 0 (an average) it
was on it within `1e-15`.

> **Key takeaway.** Guidance multiplies the prompt's step by `1 + w`, and for `w > 0` lands outside what it was made from.

### Over a whole sampling run

The theorems are about one prediction. What happens to the samples? Two classes of 30
points in the plane, the **ideal denoiser** (the weighted average of the training points,
the best guess of the clean point) for the class and for all points, 500 samples, 200
noise levels (**measured**).

- The prediction that at `w = 3` at least 10% of the samples end outside the convex hull of
  the class's examples **failed**: none did, at any `w`. Every sample ended on a training
  example of the class. Larger `w` chose different examples: the mean distance to the other
  class's centre rose from 1.88 (`w = 0`) to 2.21 (`w = 1`) to 2.53 (`w = 3`), as predicted.
- A second run used a denoiser that does not memorise (each example a small Gaussian of
  spread 0.3). The prediction that `w = 3` puts at least 10 points more of the samples
  outside the hull than `w = 0` **failed** too: 28% at `w = 0`, 18% at `w = 1`, 24% at
  `w = 3`. The unguided samples already leave the hull, because the denoiser blurs. The
  distance to the other class rose again: 1.87, 2.25, 2.60.

So in these runs guidance **moved the samples away from the other class**, and whether they
left the region of the examples depended on the denoiser, not on `w`. Each output of an
ideal denoiser is an average, so it stays in the hull, and the guided combination need not
(**argued**). A trained network is not an average and can leave the hull without guidance.

![Six scatter plots, samples at guidance strength 0, 1 and 3, for two denoisers. Top row, the ideal denoiser of the examples: all samples sit on training points inside the green hull of the class, 0% outside, and at strength 3 they avoid the side near the other class. Bottom row, a smoothed denoiser: samples form a cloud, partly outside the hull at every strength (28%, 18%, 24%), and shift away from the other class as strength grows.](guided-sampler.png)

## 7. Data augmentation and mixup

### Theorem 8. The averaged model ignores the moves

**In plain words.** Average a model over a finite group of moves of its input, such as all
cyclic shifts. The average gives the same answer before and after any of the moves.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem averaged_model_ignores_the_moves
    (model : Model Inputs)
    (move : Moves)
    (input : Inputs) :
    let averaged_after_move := AVERAGE_OVER_MOVES Moves model (move • input)
    let averaged            := AVERAGE_OVER_MOVES Moves model input
    averaged_after_move = averaged := by
```

*Read aloud:* the averaged model at a moved input equals the averaged model at the input.

**Why it is true.** Moving first and then applying every move of a group gives every move of
the group once, in another order. The sum is the same.

The flat line in the left panel of the figure under Theorem 9 is this theorem.

> **Key takeaway.** Averaging over every move of a group removes all dependence on the move.

### Theorem 9. And it is no steeper

**In plain words.** If the moves do not stretch distances, the average is no steeper than
the model it was made from.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem averaged_model_is_no_steeper
    [PseudoMetricSpace Inputs]
    {model : Model Inputs}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (moves_keep_distances :
      ∀ (move : Moves) (input other_input : Inputs),
        dist (move • input) (move • other_input) ≤ dist input other_input) :
    let averaged_model : Model Inputs := AVERAGE_OVER_MOVES Moves model
    LipschitzWith slope_limit averaged_model := by
```

*Read aloud:* if the model has a slope limit and no move increases a distance, the averaged
model has the same slope limit.

**Why it is true.** Each moved copy has the slope limit, because the move brings the two
inputs no further apart. An average of functions with a slope limit has it too.

![Two panels. Left: the model's output on the 8 cyclic shifts of one input jumps up and down; averaged over all 8 shifts it is a flat line; averaged over 3 shifts it still varies. Right: the steepest slope of sin of 3 times the first coordinate is 3, of its average over shifts below 1; for a move that stretches distances the average of the first coordinate has slope 1.8, above the model's 1.](averaged-model.png)

**Measured:** over all 8 shifts the output varied by `1.3e-15` (the plain model by 17.1);
over shifts 0, 1 and 2, which are not a group, by 9.06. The averaged `sin(3 x0)` had slope at
most 0.85 against the limit 3. The first control of Theorem 9 **failed** because it was
designed wrongly: the model chosen averaged to zero. Repeated with the first coordinate as
the model, the stretching move `[[1, 3], [0, -1]]` gave slope 1.80 against the model's 1.

> **Key takeaway.** Averaging over moves that keep distances gives invariance at no cost in slope.

### Training on augmented data

Training on moved copies of the data is not the same as averaging the model. That it pushes
toward the average was only argued before. One test (**measured**, ridge regression on 1,000
random ReLU features, 40 training inputs of length 8, a target that ignores cyclic shifts,
medians of 20 draws, all predictions held):

| | plain | augmented | averaged |
|---|---|---|---|
| spread of the output over shifts (lower is better) | 0.099 | 0.026 | 0.000 |
| squared vertical test error (lower is better) | 0.032 | 0.020 | 0.021 |

The augmented model was nearer to the averaged one (root mean square gap 0.078) than the
plain model was (0.108). It still changed under shifts, by 27% as much as the plain one.

![Two bar charts for the plain, augmented and averaged model. Spread over shifts: about 0.1, 0.026 and zero. Squared test error: about 0.032, 0.020 and 0.021.](augmentation-against-averaging.png)

### Theorem 10. Mixup asks for a straight line

**In plain words.** A model that gets every blend of two examples right is straight between
them: its output changes by the gap in labels, in step with the distance travelled.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem mixup_asks_for_the_least_slope
    {model : Model Space}
    {start_point end_point : Space}
    {start_label end_label : ℝ}
    (model_fits_blends :
      ∀ fraction : ℝ, 0 ≤ fraction → fraction ≤ 1 →
      model (start_point + fraction • (end_point - start_point))
        = start_label + fraction * (end_label - start_label))
    {first_fraction second_fraction : ℝ}
    (first_fraction_nonneg : 0 ≤ first_fraction)
    (first_fraction_le_one : first_fraction ≤ 1)
    (second_fraction_nonneg : 0 ≤ second_fraction)
    (second_fraction_le_one : second_fraction ≤ 1) :
    let first_blend : Space :=
      start_point + first_fraction • (end_point - start_point)
    let second_blend : Space :=
      start_point + second_fraction • (end_point - start_point)
    let output_gap     := |model first_blend - model second_blend|
    let span           := ‖end_point - start_point‖
    let label_gap      := |end_label - start_label|
    let blend_distance := dist first_blend second_blend
    output_gap * span = label_gap * blend_distance := by
```

*Read aloud:* for any two blends of the two examples, the gap in output times the length of
the pair equals the gap in labels times the distance between the blends.

**Why it is true.** By assumption both outputs are known: `start_label` plus a fraction of
the label gap. Their difference is the difference of the fractions times the label gap, and
the distance between the blends is the difference of the fractions times the length.

![The model output along the way from one example to the other. A model that fits every blend lies on the straight green line; a model that fits only the two ends is wavy.](mixup-straight-between.png)

**True by construction:** on 1,000 pairs of blends the identity held within `7e-15` for a model
built to be straight along the segment and curved away from it, so this cannot fail; a model that fits only the two ends broke it by up to 2.6.

> **Key takeaway.** Fitting every blend of a pair fixes the model on the whole segment, at the smallest slope that joins the two labels.

The theorem is about one pair and a model that fits its blends exactly. With many pairs and
a small model (**measured**: 10 inputs in 5 dimensions, 500 random tanh features, 500 added
blends, medians of 20 draws):

- The first run **failed** badly. The 510 rows against 500 features sit at the threshold of
  [double descent](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md):
  the gap to the straight lines went from 0.20 to 0.57 and the largest gradient length from
  2.2 to 596.
- With a ridge penalty of `1e-6` in both fits the gap to the straight lines fell from 0.196 to
  0.032, but the largest gradient length rose from 2.2 to 11.5 and the error at the examples
  from `2e-5` to 0.012. The prediction of a smaller slope **failed**.

So mixup made the model straighter **between** the examples, which is what the theorem is
about, and here did not make it less steep in other directions.

![Six small bar charts on log scales comparing a plain fit and a mixup fit. Top row, nearest fit with 510 rows: mixup is worse on the gap to the line, on the steepest slope and on the error at the examples. Bottom row, with a ridge penalty: mixup has a much smaller gap to the line, a larger steepest slope and a larger error at the examples.](mixup-measured.png)

## 8. Policy gradient baselines

In policy gradient the push on the score of an action is "action taken minus its share",
times the reward. A **baseline** is a number subtracted from every reward.

### Theorem 11. A baseline pushes nothing on average

**In plain words.** "Action taken minus its share", averaged over the action taken, is zero.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem baseline_pushes_nothing_on_average
    {policy : Actions → ℝ}
    (policy_sums_to_one : ∑ i, policy i = 1)
    (chosen_action : Actions) :
    let average_push :=
      ∑ i, policy i *
        ((if i = chosen_action then 1 else 0) - policy chosen_action)  -- the push of a softmax policy: indicator minus its share
    let no_push : ℝ := 0
    average_push = no_push := by
```

*Read aloud:* the average over actions of "was it the chosen one, minus the chosen one's
share" is zero.

**Why it is true.** The first part averages to the share of the chosen action, and the second
takes the same share away. With two actions of share 0.5: `0.5 × 0.5 + 0.5 × (-0.5) = 0`.

The figure under Theorem 12 shows the errors near rounding when this holds.

> **Key takeaway.** "Taken minus share" has average zero, so anything constant times it has too.

### Theorem 12. So subtracting one changes no average push

**In plain words.** The average push is the same with any one baseline as with none.

**Rests on 1 theorem of the repository:** `baseline_pushes_nothing_on_average`.

```lean
theorem subtracting_a_baseline_keeps_the_average_push
    {policy : Actions → ℝ}
    (policy_sums_to_one : ∑ i, policy i = 1)
    (rewards : Actions → ℝ)
    (baseline : ℝ)
    (chosen_action : Actions) :
    let push_with_baseline :=
      ∑ i, policy i * (rewards i - baseline) *
        ((if i = chosen_action then 1 else 0) - policy chosen_action)
    let push_without_baseline :=
      ∑ i, policy i * rewards i *
        ((if i = chosen_action then 1 else 0) - policy chosen_action)
    push_with_baseline = push_without_baseline := by
```

*Read aloud:* the average push with the baseline equals the average push without it.

**Why it is true.** The difference is the baseline times the average of Theorem 11, which is
zero. The baseline must be the same number for every action.

![Two histograms of the size of the average push error on a log scale, for 1,000 random policies. When the theorem's assumptions hold the errors are around 1e-16; with shares summing to 0.9 (left) or a different baseline for each action (right) they are around 0.01 to 1.](baseline-average-push.png)

**Measured** on 1,000 random policies of 6 actions: the average push was zero within
`1.5e-16` and a constant baseline changed it by at most `1.6e-15`. With shares summing to 0.9
the push was up to 0.072; a baseline that depends on the action changed it by up to 0.85.

> **Key takeaway.** A constant baseline is free on average, whatever its value.

### What it does to the noise

The theorems say nothing about the variance. For 5 actions with rewards 11 to 15 and a
uniform policy (**from the formula**, computed exactly over the actions):

| baseline | variance of the one-sample push |
|---|---|
| 0 (none) | 136.4 |
| the mean reward, 13 | 1.2 |
| minus the mean reward | 542 |

So a good baseline lowers the noise a lot, and a bad one raises it. The table is one case.
The shape behind it is a theorem.

#### The variance is a parabola in the baseline

**In plain words.** The noise of the push, as the baseline changes, is its value at the best
baseline plus a multiple of the squared distance from that baseline. The best baseline is the
mean reward with each action weighted by the size of its push.

**Rests on Theorem 12**, `subtracting_a_baseline_keeps_the_average_push`.

```lean
theorem a_baseline_changes_the_variance_of_the_push_by_a_square_around_the_best_baseline
    {Actions : Type*} [Fintype Actions] [DecidableEq Actions]
    {policy : Actions → ℝ}
    (policy_sums_to_one : ∑ i, policy i = 1)
    (rewards : Actions → ℝ)
    (baseline : ℝ) :
    let score_step : Actions → Actions → ℝ := fun taken i =>
      (if i = taken then 1 else 0) - policy i
    let average_push : ℝ → Actions → ℝ := fun any_baseline i =>
      ∑ a, policy a * ((rewards a - any_baseline) * score_step a i)
    let variance_of_push : ℝ → ℝ := fun any_baseline =>
      ∑ a, policy a *
        ∑ i, ((rewards a - any_baseline) * score_step a i - average_push any_baseline i) ^ 2
    let step_size : Actions → ℝ := fun a => ∑ i, score_step a i ^ 2
    let mean_step_size := ∑ a, policy a * step_size a
    let best_baseline := (∑ a, policy a * (rewards a * step_size a)) / mean_step_size
    mean_step_size ≠ 0 →
    variance_of_push baseline
      = variance_of_push best_baseline + mean_step_size * (baseline - best_baseline) ^ 2 := by
```

*Read aloud:* when the mean step size is not zero, the total variance at a baseline is the
variance at the best baseline plus the mean step size times the squared distance between the
two.

**Why it is true.** The average push does not move with the baseline (Theorem 12), so only
the mean square moves. The mean square is a quadratic in the baseline, and a quadratic is its
value at the bottom plus a square.

For the case above the mean step size is 0.8 and the best baseline is 13, so the variance is
`1.2 + 0.8 × (baseline - 13)²`, which gives the three rows of the table (arithmetic). With
chances that are not negative the step size is not negative, so the best baseline is the
lowest point (**argued**).

![Variance of the one-sample push against the baseline, on a log scale: lowest at the mean reward, higher with no baseline, higher still with minus the mean reward.](baseline-noise.png)

> **Key takeaway.** A baseline helps by how near it is to the best one; a baseline far on the wrong side is worse than none.

## 9. Which average a loss picks

### Theorem 13. Absolute error is least at a median

**In plain words.** A centre with at most half the points below it and at most half above has
the least summed absolute error.

**Rests on 1 theorem of the repository:** `moving_a_centre_away_from_the_median_does_not_help`.

```lean
theorem absolute_error_is_least_at_a_median
    (values : Points → ℝ)
    {centre : ℝ}
    (few_below :
      2 * (Finset.univ.filter fun i => values i < centre).card
        ≤ Fintype.card Points)  -- at most half the points lie below the centre
    (few_above :
      2 * (Finset.univ.filter fun i => centre < values i).card
        ≤ Fintype.card Points)  -- at most half the points lie above the centre
    (other_centre : ℝ) :
    let centre_error := ∑ i, |values i - centre|
    let other_error  := ∑ i, |values i - other_centre|
    centre_error ≤ other_error := by
```

*Read aloud:* no other centre has a smaller summed absolute error than a median.

**Why it is true.** Move the centre up from a median by a step. The points at or below it,
at least half, each get one step further away. The others, at most half, get at most one
step nearer. The sum cannot fall. Downwards is the same.

The left panel of the figure under Theorem 14 shows the minimum at the median.

> **Key takeaway.** Under absolute error the best constant guess is a median.

### Theorem 14. Squared error is least at the mean

**In plain words.** The weighted mean has a smaller weighted sum of squared distances than any
other point. The weights must add to one.

**Rests on 1 theorem of the repository:** `weighted_squared_distance_splits_at_the_mean`.

```lean
theorem weighted_mean_is_the_best_single_guess
    {shares : Examples → ℝ}
    (shares_sum_to_one : ∑ i, shares i = 1)
    (points : Examples → Space)
    (target : Space) :
    let mean                := GET_WEIGHTED_MEAN shares points
    let spread_about_mean   := ∑ i, shares i * ‖points i - mean‖ ^ 2
    let spread_about_target := ∑ i, shares i * ‖points i - target‖ ^ 2
    spread_about_mean ≤ spread_about_target := by
```

*Read aloud:* the spread about the mean is at most the spread about any target.

**Why it is true.** The spread about a target is the spread about the mean plus the squared
distance from the mean to the target.

![Two panels of summed error against a constant guess, for 18 ordinary labels and two wild ones. Absolute error is least at the median, -0.21; squared error is least at the mean, 6.22.](median-and-mean.png)

**Measured:** on those 20 labels no centre on a grid of 19,001 beat the median (summed absolute
error 144.6; at the mean 235.1). Among 1,000 random targets none beat the weighted mean. With
weights summing to 2, the weighted sum was beaten (7.20 against 6.26).

> **Key takeaway.** The loss chooses the average: squared error the mean, absolute error the median.

So a model free to choose one value per input goes through the mean of the labels there when
trained on squared error, and through their median on absolute error (**argued**). With 10 of
100 labels set to 100, the mean moved by 10.0 and the median by 0.13 (**measured**, 200 draws).

![Two bars: how far the fit moves when 10 of 100 labels are wild. The mean moves about 10, the median about 0.13.](wild-labels.png)

## 10. Random directions

### Theorem 15. Random directions are nearly at right angles, on average

**In plain words.** A random vector whose coordinates are uncorrelated, each with mean square
`s`, has an overlap with a fixed vector whose mean square is `s` times that vector's squared
length. For vectors of length one in `d` dimensions, `s = 1/d`.

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem random_directions_are_nearly_at_right_angles
    {chance : Outcomes → ℝ}
    {vector : RandomVector Outcomes Coordinates}
    {mean_square : ℝ}
    (uncorrelated :
      ∀ i j, ∑ outcome, chance outcome * (vector outcome i * vector outcome j)
        = if i = j then mean_square else 0)  -- each coordinate has mean square `mean_square`; distinct ones average to zero
    (direction : Coordinates → ℝ) :
    let overlap_mean_square :=
      ∑ outcome, chance outcome
        * (∑ i, direction i * vector outcome i) ^ 2
    let predicted := mean_square * ∑ i, direction i ^ 2
    overlap_mean_square = predicted := by
```

*Read aloud:* the mean square of the overlap is `mean_square` times the squared length of
`direction`.

**Why it is true.** Squaring the overlap gives a term for every pair of coordinates. The mixed
pairs average to zero, so only the squares are left.

![Two panels. Left: mean square overlap against dimension on log scales, measured dots on the line 1 over dimension. Right: a histogram of overlaps of 100,000 random unit vectors in 100 dimensions, almost all between -0.3 and 0.3.](random-directions.png)

**Measured:** over all 1,024 sign vectors in 10 dimensions the two sides agreed to rounding
(0.8996); with two coordinates made equal they were 0.4 and 0.2. A hypothesis beyond the
theorem held: of 100,000 random unit vectors in 100 dimensions only 0.22% had an overlap
above 0.3.

> **Key takeaway.** In many dimensions a random direction hardly overlaps a fixed one, on average.

#### Large overlaps are rare

**In plain words.** The chance of an overlap of size at least `limit` is at most the mean
square of the overlap divided by `limit²`.

**Rests on Theorem 15**, `random_directions_are_nearly_at_right_angles`.

```lean
theorem random_directions_overlap_beyond_a_limit_with_small_chance
    {Coordinates Outcomes : Type*} [Fintype Coordinates] [Fintype Outcomes]
    [DecidableEq Coordinates]
    {chance : Outcomes → ℝ}
    (chances_nonneg : ∀ outcome, 0 ≤ chance outcome)
    {vector : RandomVector Outcomes Coordinates}
    {mean_square : ℝ}
    (uncorrelated :
      ∀ i j, ∑ outcome, chance outcome * (vector outcome i * vector outcome j)
        = if i = j then mean_square else 0)
    (direction : Coordinates → ℝ)
    {limit : ℝ}
    (limit_pos : 0 < limit) :
    let overlap : Outcomes → ℝ := fun outcome => ∑ i, direction i * vector outcome i
    let chance_of_large :=
      ∑ outcome ∈ Finset.univ.filter (fun outcome => limit ≤ |overlap outcome|), chance outcome
    let chance_limit := mean_square * (∑ i, direction i ^ 2) / limit ^ 2
    chance_of_large ≤ chance_limit := by
```

*Read aloud:* under the conditions of Theorem 15, with chances that are not negative, the
chance that the size of the overlap reaches `limit` is at most
`mean_square × |direction|² / limit²`.

**Why it is true.** This is Chebyshev's inequality: every outcome with a large overlap adds at
least `limit²` times its chance to the mean square, which Theorem 15 gives.

For 100 dimensions, a direction of length one and `limit = 0.3`, the bound is
`0.01 / 0.09`, about 11%. The measured 0.22% of the figure above is far below it, so the bound
holds and is loose. The theorem is about a random vector with finitely many values, such as
random signs; for the continuous random unit vectors of the figure it is **argued**.

> **Key takeaway.** The chance of a large overlap falls at least as fast as one over the dimension.

This is the on-average form of the fact behind travel falling as a model grows: random
features in many dimensions hardly overlap (**argued**).

## 11. What to do with it

**Graph networks**

- **Keep them shallow unless a test says otherwise.** With a weight floor the spread falls by
  a fixed factor per layer (**proved**). In the two-community test 2 to 4 layers were best and
  more added nothing (**measured**).
- **Log the spread of node features layer by layer**, divided by its value at the input. It is
  one line of code (**argued**).
- **If the spread collapses, rescale or normalise before the readout.** Under plain smoothing
  this brought accuracy from 0.49 back to 0.99 (**measured**; trained deep networks: **open**).
- **If you need depth, link every layer to the input**, not only to the previous layer
  (**measured**: spread 8.84 against 0.000084).

**Diffusion**

- **Compute the signal share at your last step** as the product of `(1 - β)`, and do it again
  whenever you change the number of steps. 1,000 linear steps left `4e-5`, 100 steps with the
  same end rates 0.36 (**from the formula**; the constant-rate case is **proved**).
- **Read the guidance strength as a multiplier.** The prompt's step is scaled by `1 + w`
  (**proved**), so `w = 7` is eight times the plain step. If outputs saturate or leave the
  data's range, check this first (**argued**).
- **Do not expect `w` alone to tell you whether samples leave the data.** In the toy runs that
  depended on the denoiser (**measured**). Measure what you care about, such as distance to
  the other class, at several `w`.

**Augmentation**

- **If the model must ignore a move exactly, average over the whole group of moves at test
  time** (**proved**: invariant, and no steeper when the moves keep distances). Part of a group
  does not give invariance (**measured**). It costs one forward pass per move.
- **Augmentation in training gets you part of the way** (**measured**: a quarter of the change
  under shifts was left). Test the invariance, do not assume it.
- **With mixup, check where your augmented set puts you.** Blends added near the number of
  parameters gave a wild fit (**measured**). Mixup straightens the model between examples
  (**proved** for a pair it fits exactly), not in every direction (**measured**).

**Other**

- **Use a baseline near the mean reward.** It is free on average (**proved**) and here cut the
  variance from 136 to 1.2 (**from the formula**). A badly chosen one raises it.
- **With wild labels, try absolute error.** It targets the median (**proved** for a constant
  guess).

## 12. How this meets the squiggly line

Through **averages**. A layer that averages cannot add squiggle and pulls its inputs
together: the blurring of graph networks, the fading of the signal in the noising schedule,
and the gentleness of a model averaged over moves. Guidance is the exception that shows the
rule: with one weight negative it can leave the region an average must stay in. A model that
fits every blend of two examples has the least slope that joins them.

## 13. What is not shown

- **A rate on a sparse graph that says much.** Blocks of layers are **proved**, but the floor
  of a block can be tiny, and on the ring the bound was 9.98 against a measured 4.67.
- **The size of the spread that a link to the input keeps.** That it does not vanish is
  **proved**; how large it is, only **measured**.
- **Trained graph networks**, with weights and nonlinearities between layers: **open** here.
- **Noise schedules with changing rates.** The product formula is **argued**.
- **The reverse process of diffusion**, and what guidance does over a whole sampling run.
  The two hypotheses about samples leaving the hull **failed**.
- **That training on augmented data gives the averaged model.** **Measured** on one small
  model: nearer to it, not equal.
- **That mixup lowers the slope** for many pairs. It **failed** here.
- **Which baseline to use in training.** The best one depends on the rewards, which training
  does not know in advance (**argued**).
- **A sharp chance of overlap.** The bound proved in Section 10 is Chebyshev's, far above the
  measured share.

## 14. Run it yourself

[`mixing_graphs_diffusion.ipynb`](mixing_graphs_diffusion.ipynb) runs every check on small
models with numpy, in about a minute on a CPU, with one seed. The results are saved in
[`mixing_results.json`](mixing_results.json). A measurement is evidence, not a proof.

Some checks of theorems compare two ways of writing the same arithmetic and cannot fail: the
total of a noising step, the iterated product against the power, the two policy-gradient
averages, the guided move and its length, and the mixup identity. Their controls show what
would be different; they are not evidence for the theorems.

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-ensembles-and-diffusion/mixing-graphs-diffusion-augmentation/mixing_graphs_diffusion.ipynb
```

## 15. Check yourself

1. A graph layer has weight floor 0.1 on 4 nodes, and the values range over 20. By how much
   can two nodes differ after two layers?
2. Guidance strength 2, without the prompt 3, with it 4. What is the guided prediction, and
   how many plain steps did it move?
3. A schedule has `β = 0.5`. What share of the signal is left after three steps?
4. Your policy gradient uses a different baseline for each action. Do Theorems 11 and 12 say
   the average push is unchanged?

**Answers.** (1) At most `(1 - 4 × 0.1)^2 × 20 = 7.2` (Theorem 1). (2)
`3 × 4 - 2 × 3 = 6`: three plain steps of 1 (Theorem 6). (3) `0.5^3 = 0.125` (Theorem 4).
(4) No. The baseline must be one number for all actions; the control with one per action
changed the push.

## Key takeaways

- **Depth.** With a weight floor, node differences fall by a fixed factor per layer.
- **Sparse graphs and links.** A connected graph with self weights blurs in blocks of layers;
  a link to the input keeps a spread.
- **One layer.** The factor is `1 - n m`, and a table can meet it exactly.
- **Noising.** The shares always add to one, and the signal's share is a product.
- **Guidance.** It moves `1 + w` times as far as the prompt and lands off the stretch.
- **Augmentation.** Averaging over a group gives invariance, and no extra slope if distances
  are kept.
- **Mixup.** Fitting every blend of a pair means being straight between them.
- **Baselines.** A constant one changes no average push, and the variance is a parabola in it.
- **Losses.** Squared error picks the mean, absolute error a median.
- **Random directions.** In many dimensions they hardly overlap, on average, and large
  overlaps are rare.

## Our contributions

No new results on this page: the theorems are known, and what it adds is proofs in Lean, two failed predictions and a small measurement.

- **Negative result.** The prediction that guidance at strength 3 pushes samples of an ideal denoiser
  out of the region of the examples **failed**: none of the samples left the convex hull. With a smoothed
  denoiser the prediction of at least 10 points more outside than without guidance also **failed**:
  28% at strength 0 against 24% at strength 3.
- **Negative result.** The prediction that mixup lowers the steepest slope of a small random-feature
  model **failed**: with a ridge penalty the largest gradient length rose from 2.2 to 11.5.
- **New measurement.** After 16 and more smoothing layers on two-community graphs, a readout on the raw
  features fell to 0.49 accuracy and rescaling each column brought it back to 0.99 (medians over 20
  random graphs, one seed). **measured**.
- **New proof in Lean.** The geometric contraction of node values over many layers and the fact that
  fitting every mixup blend of a pair makes the model straight between them; the proofs checked by Lean
  (`depth_blurs_the_nodes`, `mixup_asks_for_the_least_slope`) were written for this book. **proved**.
- **New proof in Lean.** Blocks of layers on a connected graph with self weights, the fixed point of a
  link to the input and its spread, the variance of a policy gradient as a parabola in the baseline, and a
  Chebyshev bound for random directions (`depth_blurs_a_sparse_graph_in_blocks_of_layers`,
  `the_fixed_point_with_a_link_to_the_input_keeps_a_spread`,
  `a_baseline_changes_the_variance_of_the_push_by_a_square_around_the_best_baseline`); the facts are
  known. **proved**.
- **Known.** Oversmoothing (**recollected** by the page), the forward process of diffusion (Ho and others
  2020), classifier-free guidance, group averaging for invariance, mixup, policy-gradient baselines, and
  mean against median as the best guess under squared and absolute error.

## Bibliography

- [@ho2020denoising]
