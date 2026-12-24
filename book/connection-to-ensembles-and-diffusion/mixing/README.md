# Mixing: graphs, noise schedules and guidance

**In the repository:**
[`Mixing.lean`](Mixing.lean),
[`OnAverage.lean`](OnAverage.lean),
note [`README.md`](../mixing-graphs-diffusion-augmentation/README.md).
**You need:** the chapters [Averages](../../a-map/averages/README.md), [Attention](../../fundamentals-attention/attention/README.md) and [Ensembles and the ideal denoiser](../ensembles-and-the-denoiser/README.md).

> **Why it matters.** Graph layers, noise schedules, data mixing and guidance look like separate tricks.
> Most are averages, and that fixes what they can do to slope.
>
> **Where it fits.** An application of [Averages](../../a-map/averages/README.md). [Mixing: graph
> networks, diffusion schedules, augmentation,
> guidance](../mixing-graphs-diffusion-augmentation/README.md) has the statements in full.

## Preliminaries

You need these words first:

- weighted average, or blend: see the chapter [Averages](../../a-map/averages/README.md);
- token, share and merging: see the chapter [Attention](../../fundamentals-attention/attention/README.md);
- model, label and prediction: a rule from inputs to outputs, the true number, and the model's guess;
- [slope](../../front-and-back-matter/preliminaries/README.md#slope): how much the output changes for each unit the input moves.

## The idea

The chapter [Attention](../../fundamentals-attention/attention/README.md) showed that tokens under attention are pulled together, and
the chapter [Ensembles and the ideal denoiser](../ensembles-and-the-denoiser/README.md) that an average of models is no steeper than they are. Many
other parts of modern models are averages under another name. This chapter
goes through five, then one that looks like an average and is not, then
two facts about averages themselves.

- A **graph network** replaces every node by a weighted sum of nodes.
- A diffusion **noising schedule** mixes the data with fresh noise.
- **Data augmentation** averages a model over shifts or flips of its input.
- A **baseline** in policy gradient is subtracted from every reward.
- **Classifier-free guidance** blends two predictions, with one weight
  negative. That is the one that is not an average.

> A layer that averages cannot add squiggle and pulls its inputs
> together. Guidance, with a negative weight, is the exception that
> shows the rule.

## An example you can do by hand

**Graph.** Three nodes. Every weight is a share, with no unit, at least `weight_floor` = 0.2, and
each row of weights adds to one, for instance 0.5, 0.3, 0.2. Each node holds a value, a number on
one scale, and the values range from 0 to 10. One layer leaves two nodes at most
`1 − 3 × 0.2 = 0.4` times the range apart, so 4 on the scale of the values. After three layers,
`0.4^3 = 0.064` times 10, so 0.64 on that scale.

**Noising.** The signal's share and the noise's share are parts of the variance, with no unit.
Each step keeps `1 − noise_rate` of the signal and adds
`noise_rate` of fresh noise. With `noise_rate` = 0.1, a share per step, after ten steps the
signal's share is `0.9^10`, about 0.35, and the noise's share is 0.65.

![Diagram of mixing, a schematic drawn by a script from the chapter's numbers. Left: a 3 by 3 table of weights whose rows add to 1 with every weight at least 0.2. Middle: the values of three nodes over three layers inside grey bars of 10, 4, 1.6 and 0.64, the bound 10 times 0.4 per layer. Right: the signal's share 0.9 to the power of the steps against the noise's share, 0.35 and 0.65 after ten steps. The node values and rows other than 0.5, 0.3, 0.2 are illustrative.](../../fundamentals-convolution/convolution/diagram-mixing-graph-and-noise.png)

*Diagram of the graph and noising examples above, drawn from their numbers by `book/fundamentals-convolution/convolution/diagrams.ipynb`; it is a schematic, not a measurement. The first row of the table, the weight floor, the range and the noise_rate are the text's; the node values 0, 5 and 10 and the other two rows are an illustration. Look at the middle panel: the nodes are pulled together and never leave the shrinking grey bar. On the right the signal's share falls by a factor of 0.9 per step.*

**Guidance.** The predictions are heights on the output axis. Without the prompt the model predicts 1,
with it 2, and the guidance strength is 1, a multiplier with no unit. The guided prediction is
`2 × 2 − 1 × 1 = 3`. The prompt alone moves the prediction by a height of 1, and guidance moves it
by 2, which is `1 + 1` times as far. And 3 is not between 1 and 2.

**Median.** Labels 1, 2 and 100, heights on the output axis. The mean is the height 34.3. A median
is the height 2. Squared error is least at 34.3, absolute error at 2.

## The statement

Graph networks. `APPLY_MESSAGE_PASSING` makes each node a weighted sum of
the nodes: `sum(node_weights[node][j] * node_values[j] for j in nodes)`.

```lean
/-- **A message-passing layer shrinks the spread.** If every row of weights
adds to one and every weight is at least `weight_floor`, two nodes end no
further apart than `1 - node_count * weight_floor` times the range of the
values. -/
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

*Read aloud:* if every node gives every node at least `weight_floor` of
its weight, then after one layer any two nodes differ by at most
`1 − node_count × weight_floor` times the range of the values.

After `layer_count` layers the factor is to that power
(`depth_blurs_the_nodes`). It is the same statement as the
merging of tokens in the chapter [Attention](../../fundamentals-attention/attention/README.md).

The curves are **measured**, the green line **proved**: the spread of the node values of 40 random graphs falls below the bound at every layer, while two groups that only listen to themselves (a case with zeros in the weights, no floor) do not shrink at all.

![Spread of node values against the number of mixing layers, for 40 random graphs with weight floor 0.1, under the proved bound 10 times 0.5 to the layers, and for a control with two disconnected groups that stays at 10](oversmoothing.png)

The noising schedule. A state is the pair (share of signal, share of
noise) of the variance.

```lean
/-- **The signal's share is the product of the factors `1 - noise_rate`.**
With the same `noise_rate` at every step it is `(1 - noise_rate) ^ step_count`
of what it was. -/
theorem signal_share_after_many_noising_steps
    (noise_rate : ℝ)
    (split : VarianceSplit)
    (step_count : ℕ) :
    let signal_after    :=
      ((TAKE_NOISING_STEP noise_rate)^[step_count] split).1
    let signal_expected := (1 - noise_rate) ^ step_count * split.1  -- one factor of 1 - noise_rate per step
    signal_after = signal_expected := by
```

*Read aloud:* after `step_count` noising steps the signal's share is
`(1 − noise_rate)^step_count` of what it was.

`.1` picks the first of the pair, the signal. The two shares keep adding
to one (`noising_step_keeps_total_variance_at_one`).

Guidance. `APPLY_GUIDANCE` is `(1 + strength) × with_prompt − strength ×
without_prompt`.

```lean
/-- **Guidance is not an average.** For a positive strength the guided
prediction is not on the stretch between the two predictions it is made
from. -/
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

*Read aloud:* with a positive strength and two different predictions,
the guided prediction lies off the stretch between them.

`segment` is the stretch between two points, and `∉` means "is not in".
The guided move is `1 + guidance_strength` times the plain one
(`guidance_moves_along_the_prompt_direction`, `guided_step_is_longer_by_one_plus_strength`).

The line is **from the formula**: the position of the guided prediction on the line through the two predictions, 0 for the prediction without the prompt and 1 for the one with it. For a positive strength it is above 1, off the stretch. For strengths from -1 to 0 the weights are both non-negative, an average, and it stays on the stretch.

![Position of the guided prediction on the line through the two predictions against guidance strength, rising above the shaded stretch from 0 to 1 for positive strength, with strengths from -1 to 0 inside it](guidance-off-the-stretch.png)

The rest are named. Averaging a model over moves of its input gives a
model that ignores the moves (`averaged_model_ignores_the_moves`) and is no steeper
if the moves keep distances (`averaged_model_is_no_steeper`). A baseline
pushes nothing on average (`baseline_pushes_nothing_on_average`), so subtracting one
changes no average push (`subtracting_a_baseline_keeps_the_average_push`). Absolute error is least
at a median (`absolute_error_is_least_at_a_median`). And a random direction with
uncorrelated coordinates, each of mean square `mean_square`, has overlap
with a fixed direction of mean square `mean_square` times its squared
length (`random_directions_are_nearly_at_right_angles`).

## Why it is true

**Graph layer.** Two weighted sums whose weights all sit above a floor
share `node_count × weight_floor` of their weight, and the shared part
cancels. The rest is `1 − node_count × weight_floor`, times the range of
the values. This is the lemma behind the chapter [Attention](../../fundamentals-attention/attention/README.md), `two_weighted_averages_differ_by_at_most_the_spread`.
Depth is the same induction on bands as there.

**Noising.** One step multiplies the signal by `1 − noise_rate`. Do it
`step_count` times: induction, with the factor pulled out each time.

**Guidance.** On the stretch, a point is the plain prediction plus a share
of the step, and that share is at most one. The guided point is the plain
prediction plus `1 + guidance_strength` of the step. Suppose the two
points were equal. Then `1 + guidance_strength − share` times the step
would be zero. The step is not zero, because the predictions differ, and
the factor is at least `guidance_strength`, which is positive. That is a
contradiction.

**Baseline.** The push on a softmax policy is "action taken minus share of
the action chosen". Averaged over the action taken, the first part is
the share of the action chosen, and the second takes the same share away:
zero. With two actions each of share
0.5 and the first chosen, `0.5 × (1 − 0.5) + 0.5 × (0 − 0.5) = 0`.

**Random directions.** Squaring the overlap gives a term for every pair of
coordinates. Uncorrelated means the average of every mixed pair is zero,
so only the squares survive. With a direction of length one in
`dimension` dimensions, `mean_square = 1 / dimension`: with 100 dimensions
the mean squared overlap is 0.01.

## What it explains

**Blurring in graph networks.** Deep graph networks make node features
alike. The proof gives that as a rate, the same as for attention.

**The forward process of diffusion.** The data is averaged with noise,
and the weight on the data shrinks geometrically.

**Guidance.** It is the one step of a diffusion sampler that can leave the
region the examples span, which is how it can push samples toward the
prompt harder than the model alone does.

**Medians.** A line trained on squared error goes through the mean of the
labels at each input, and one trained on absolute error through their
median. A few wild labels do not move a median. This is why a robust loss
is robust.

**Random features.** Random vectors in many dimensions hardly overlap. This
is the on-average form of the fact behind travel falling as the model grows.

## How this meets the squiggly line

Through **averages** (the chapter [Averages](../../a-map/averages/README.md)). A layer that averages cannot add
squiggle, and pulls its inputs together: the blurring of graph networks,
the fading of the signal in the schedule, and the gentleness of a model
averaged over moves. Guidance has one negative weight, so it is not an
average, and it can leave the region an average must stay in.

## Run it yourself

[`mixing.ipynb`](mixing.ipynb) checks each statement on small models with 21 `[PASS]` lines, with fixed seeds (one run of each). An experiment is
evidence, not a proof. Numbers marked **measured** came from running a model; **from the formula** means the chapter's own
formula was evaluated; two checks are by construction and are not evidence. Graph layer (**measured**): in 300 random graphs on 5 nodes with
floor 0.1, every layer through 8 left a spread at most `0.5^k` times the range, the worst spread being 0.724 of the
bound after a layer; a layer built by hand to be as bad as allowed reached the bound (5.0000 against 5.0000, which
shows that the bound cannot be lowered and follows from how the layer was built). With zeros in the
weights, in two groups that only listen to themselves, the spread stayed at 10.000 after 8 layers, where the bound would be 0.0391 (also true of
that layer by construction). Noising: the sampled noising
(**measured**, 400 000 draws) left a signal share of 0.3494 after ten steps at rate 0.1, against 0.9^10 = 0.3487.
Iterating the step's formula matched the closed form to 4.1e-16 (**from the formula**), and a schedule with rates 0.02
and 0.18 alternating left 0.3351, not 0.3487 (**from the formula**). Guidance (**from the formula**): in 12 000 cases with positive strength the
guided point was never on the stretch (nearest 0.119 away); strengths from -1 to 0 stayed on it. That the guided move is
`1 + strength` times the plain step is by construction. Averaging over shifts (**measured**) gave the same value at every shift
of an input, and a change per distance of at most 1.084, under the model's own constant 2; averaging over scalings,
which keep no distances, gave 1.831 where the model's constant was 1. A constant baseline changed the average push by at
most 2.2e-16; a baseline equal to the reward changed it by 0.078. Squared error was least at 34.33 and absolute error at 2
for the labels 1, 2, 100. The mean square overlap was exact to 3.0e-16 in 10 dimensions, and 0.00998 against 0.01
in 100 (standard error 3.1e-05); with two coordinates made equal it was 1.960 where the formula gives 0.980.

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-ensembles-and-diffusion/mixing/mixing.ipynb
```

## What is not shown

- **Graph networks on a sparse graph.** The rate needs every weight to have
  a floor. On a real graph that holds only after enough layers for every
  node to reach every other, and that step is not shown.
- **That training on augmented data pushes toward the averaged model.**
  Argued.
- **That a baseline lowers the noise** of the policy gradient.
- **The reverse process of diffusion**, and what guidance does over a
  whole sampling run.
- **That random directions hardly overlap with high chance**, and not just
  on average.

## Check yourself

1. A graph layer has `weight_floor` = 0.1 on 4 nodes, and the node values
   range over 20. By how much can two nodes differ after one layer?
2. Guidance strength 2, without prompt 3, with prompt 4. What is the
   guided prediction?
3. A diffusion schedule has `noise_rate` = 0.5. What share of the signal
   is left after three steps?

**Answers.** (1) At most `(1 − 4 × 0.1) × 20 = 12` (`message_passing_layer_shrinks_the_spread`).
(2) `3 × 4 − 2 × 3 = 6`. It is 3 away from 3, three times the plain step of
1 (`guidance_moves_along_the_prompt_direction`), and off the stretch from 3 to 4
(`guidance_is_not_an_average`). (3) `0.5^3 = 0.125`
(`signal_share_after_many_noising_steps`).

**Where it comes from** (each read in the paper): oversmoothing in graph networks, an exponential loss
of information with depth shown for graph convolutional networks under a condition on their weights
[@oono2020oversmoothing]; the noising process of diffusion [@ho2020denoising]; classifier-free
guidance, with the same two weights [@ho2022guidance]; and the baseline of policy gradients, which
leaves the average update unchanged [@williams1992reinforce].

## Our contributions

No new results on this page: the facts are known, and their proofs in Lean were written for this book.

- **New proof in Lean.** A row-stochastic layer with all weights above a floor contracts the spread of
  the node values, and classifier-free guidance with positive weight is not a convex combination; the
  proofs checked by Lean (`message_passing_layer_shrinks_the_spread`, `guidance_is_not_an_average`)
  were written for this book. **proved**.
- **Known.** Oversmoothing in graph networks as a contraction of averaging, the variance-preserving
  forward process of diffusion, classifier-free guidance, the policy-gradient baseline and the median as
  the least absolute error guess; these are textbook facts.

## Bibliography

- [@oono2020oversmoothing]
- [@ho2020denoising]
- [@ho2022guidance]
- [@williams1992reinforce]

Previous: [Ensembles and the ideal denoiser](../ensembles-and-the-denoiser/README.md) · Next: [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md)
