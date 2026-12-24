# Attending to less: long context, part 2

**In the repository:**
[`LongContextBounds.lean`](../positions-that-carry-over/LongContextBounds.lean),
[`LongContext.lean`](LongContext.lean),
[`LongContextPositions.lean`](../positions-that-carry-over/LongContextPositions.lean),
notes [`long-context-bounds.md`](../long-context-bounds/README.md),
[`long-context.md`](../long-context/README.md) and
[`long-context-positions.md`](../long-context-positions/README.md),
with the source check [`long-context-sources.md`](../long-context-sources/README.md),
notebook [`long_context.ipynb`](../positions-that-carry-over/long_context.ipynb).
**You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md), [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md), [Averages](../../a-map/averages/README.md), [Attention](../../fundamentals-attention/attention/README.md) and [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md).

> **Why it matters.** Reading every earlier token is too costly, so models read fewer. This page asks
> which tokens can still matter and what an average loses.
>
> **Where it fits.** The second of the long context pages, an application of
> [Attention](../../fundamentals-attention/attention/README.md). [Long context: five more
> bounds](../long-context-bounds/README.md) adds more limits.

A head of attention compares a position with every position it may read. For
a context of a million tokens that is a lot of comparisons, so models read
fewer: a window, a window with gaps, a few special tokens, only the best
scores, or a trick with random waves. This chapter asks two plain questions of
each habit. Which positions can still change an output? And what does an
average lose when some of its tokens are left out? It is the second chapter
on long context. The proved results are exact and narrow, one of the
experiments missed its prediction, and the section "What is not shown" is part
of the result.

Each statement is marked. **Proved**: checked by Lean in the files named
above. **Argued**: written out in plain English in a note, not in Lean.
**Measured**: the notebook's output only. **Recollected**: a method or a paper
named from the source check of 2 Dec 2026, not read again here. **Open**:
neither proved nor refuted here.

## The idea

A **layer** here is a map from a sequence of tokens to a sequence. At each
position, one head averages the values of the tokens it reads, with the
**shares** of a softmax as weights (the chapter [Attention](../../fundamentals-attention/attention/README.md)). The set of positions a
position reads is its **pattern**. In this chapter a pattern is given in
advance: it does not depend on the tokens. The **reach** of a position, after
some number of layers, is the set of input positions it can depend on, found
by following the patterns down the layers. The position itself is always in
its own reach.

Five habits are named in the research (all **recollected**, from the source
check). A **sliding window**: each position reads itself and a few places
before it (Longformer, Beltagy and others 2020 [@beltagy2020longformer]; Mistral 7B, Jiang and others
2023). **Doubling gaps**: layer after layer, read twice as far back (the
schedule 1, 2, 4, up to 512 of WaveNet, van den Oord and others 2016 [@vandenoord2016wavenet], which
was built for audio and is a stack of convolutions, not of attention). A
**global token**: one position that reads everyone and that everyone reads
(Longformer; Big Bird, Zaheer and others 2020 [@zaheer2020bigbird]). **Top-k**: keep the `k` best
scores and set the rest aside (the Explicit Sparse Transformer, Zhao and others
2019). **Random features**: build the weights from random waves (the Performer,
Choromanski and others 2021 [@choromanski2021performers], which does not do what the last item of this
chapter proves, as "What it explains" says).

> A stack of layers that each read a few fixed positions has a reach that
> can be counted, and nothing outside it can change the output. A plain window
> adds one position of reach per layer. Doubling gaps make the reach `2 ^
> layer_count` positions. One global token puts every position within two
> layers of every other. When tokens are left out of an average, it moves by
> at most the dropped share times the range of the values. And for keys of one
> length, an attention weight is an average of random cosine waves of the
> distance, over the same for all keys.

(**Proved**. The reach is an upper bound on what can change the output. That a
position inside it does change the output is not proved.)

## An example you can do by hand

Take 8 positions, numbered 0 to 7, and look at the query at position 7. In a
**plain window of 2**, every layer lets a position read itself and the one
before it. In **doubling gaps**, layer 1 reads the position and 1 back, layer
2 reads it and 2 back, layer 3 reads it and 4 back. In the **global** pattern,
position 0 reads all 8 positions, and each other position reads itself and
position 0. Reach is found from the last layer back to the first.

- **Plain window.** After 1 layer position 7 reaches {6, 7}: 2 positions.
  After 2 layers the position 6 adds 5, and the reach is {5, 6, 7}: 3. After 3
  layers it is {4, 5, 6, 7}: 4. One more position per layer.
- **Doubling gaps.** After 1 layer: {6, 7}, 2 positions, as before. After 2
  layers, the last layer reads 7 and 5, and the layer below lets 7 reach 6 and
  5 reach 4, so {4, 5, 6, 7}: 4 positions. After 3 layers, the last layer
  reads 7 and 3, the next one 7, 5, 3 and 1, and the first one adds 6, 4, 2
  and 0: all of {0, ..., 7}, 8 positions. The counts 2, 4, 8 are `2 ^ 1`,
  `2 ^ 2`, `2 ^ 3`. Each layer adds one binary digit of the gap: the gap 5 is
  4 + 1, the gap 6 is 4 + 2, the gap 7 is 4 + 2 + 1.
- **Global token at 0.** After 1 layer position 7 reaches {0, 7}: 2 positions.
  After 2 layers, the layer below lets position 0 read everyone, so the reach
  is all 8. After 3 layers it is still 8. A third position is not reached in
  one layer: position 3 is not in {0, 7}.
- **Top-k.** Here the pattern is not fixed. Give the query at row 7 the
  score `(3 × row + 5 × key + 3) mod 8` for each key (an illustrative choice
  with no ties). For row 7 that is `(24 + 5 × key) mod 8`, which is `5 × key
  mod 8`. For the keys 0 to 7: 0, 5, 2, 7, 4, 1, 6, 3. The best three scores
  are 7, 6 and 5, at the keys 3, 6 and 1. The query keeps 1, 3 and 6 and
  drops 0, 2, 4, 5 and 7. Another row keeps other keys, so the reach cannot be
  found from the layer alone.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: eight positions in three attention patterns drawn as matrices, a plain window of 2, a window with doubling gaps 1, 2 and 4, and a global token at position 0, each with the positions reached by the query at position 7 after 1, 2 and 3 layers, which are 2, 3 and 4 positions for the plain window, 2, 4 and 8 for the doubling gaps and 2, 8 and 8 for the global token; and a top 3 pattern in which the query at position 7 keeps the keys 1, 3 and 6 by their scores 5, 7 and 6 and drops the keys 0, 2, 4, 5 and 7.](../positions-that-carry-over/diagram-attending-to-less.png)

*Diagram of the example above, drawn from its numbers by the notebook [`diagrams_long_context.ipynb`](../positions-that-carry-over/diagrams_long_context.ipynb); it is a schematic, not a measurement. Look at the strip beside each pattern: after three layers the plain window has reached 4 positions and the doubling gaps all 8. Then look at the purple matrix: each row keeps different columns, because the pattern is chosen by the scores.*

Now the cost of dropping. Let the 8 tokens have the weights 0.3 on token 1,
0.3 on token 3, 0.2 on token 6 and 0.04 on each of the five dropped tokens
(0, 2, 4, 5, 7). The weights add to `0.3 + 0.3 + 0.2 + 5 × 0.04` = 1. They are
chosen for round sums and are not the softmax of the scores above. The kept
share is 0.8 and the dropped share is 0.2. Let the values lie in [0, 10], so
the range is 10, and let the dropped tokens all have the value 10 and the kept
tokens 2, 6 and 4.

- The full average is `0.3 × 2 + 0.3 × 6 + 0.2 × 4 + 0.2 × 10` =
  `0.6 + 1.8 + 0.8 + 2.0` = 5.2.
- The kept average divides by the kept share: `(0.6 + 1.8 + 0.8) / 0.8` =
  `3.2 / 0.8` = 4.
- The change is `5.2 - 4` = 1.2. The bound is `0.2 × 10` = 2. Second route:
  the change is the dropped weights times how far each value is from the
  kept average, `0.2 × (10 - 4)` = 1.2. The bound holds.
- It is reached when the kept values are all 0 and the dropped ones all 10:
  the full average is `0.2 × 10` = 2, the kept average is 0, the change is 2,
  and `0.2 × 10` = 2.

For random waves, take one query and two keys of one length, at distances 0
and 2 from the query, with temperature 1. The **bump** of a distance is
`exp(-distance ^ 2 / 2)`: 1 at distance 0 and `exp(-2)` = 0.135335 at distance
2. The weights are `1 / 1.135335` = 0.880797 and `0.135335 / 1.135335` =
0.119203. Second route: the softmax of two scores is a sigmoid of their
difference, and the sigmoid of 2 is 0.880797. The Lean statement of "The
statement" says the bump of a distance is the average of `cos(frequency ×
distance)` over a bell curve of frequencies, so each weight is such an average
over their total.

## The statement

The definitions are `GET_REACHED_POSITIONS reads layer_count position` (the
reach), `GET_DOUBLING_PATTERN layer position` (the positions that layer
number `layer` lets `position` read: itself, and `2 ^ layer` before it when
there is such a position), `GLOBAL_PATTERN length global_position position`
and `RUN_MASKED_STACK` (a stack of attention layers that each read a given
pattern, with any scores and values). A pattern `reads layer position` is a
`Finset ℕ`, a finite set of positions, which is a set of whole numbers.
Layer number 0 is the first applied.

The first statement is the doubling gaps. **Proved.**

```lean
theorem doubling_gaps_reach_exactly_a_power_of_two
    (layer_count : ℕ)
    (query : ℕ)
    (other : ℕ) :
    let reach := GET_REACHED_POSITIONS GET_DOUBLING_PATTERN layer_count query
    other ∈ reach ↔
      other ≤ query ∧ query - other < 2 ^ layer_count := by
```

*Read aloud:* after `layer_count` layers of doubling gaps, the positions
`query` can depend on are exactly those at or before it and fewer than
`2 ^ layer_count` places before it. So the reach is `2 ^ layer_count`
positions, itself included, when the sequence is long enough.
`doubling_gap_stack_reads_only_its_window` says that nothing outside this
window changes the output of that stack.

The second statement is the global token. **Proved.**

```lean
theorem global_token_reaches_every_position_in_two_layers
    (length : ℕ)
    (global_position : ℕ)
    (global_is_in_the_context : global_position < length)
    (position : ℕ)
    (other : ℕ)
    (other_is_in_the_context : other < length) :
    let reads := fun _ : ℕ => GLOBAL_PATTERN length global_position
    other ∈ GET_REACHED_POSITIONS reads 2 position := by
```

*Read aloud:* with a global token in every layer, any position of the context
is in the reach of any other after two layers. The partner statement says one
layer is not enough:

```lean
theorem one_layer_does_not_reach_a_third_position
    (length : ℕ)
    (global_position : ℕ)
    (position : ℕ)
    (other : ℕ)
    (position_is_not_global : position ≠ global_position)
    (other_is_not_global : other ≠ global_position)
    (other_is_not_the_position : other ≠ position) :
    let reads := fun _ : ℕ => GLOBAL_PATTERN length global_position
    other ∉ GET_REACHED_POSITIONS reads 1 position := by
```

*Read aloud:* if the three positions are different, one layer does not carry
`other` to `position`.

**A common misunderstanding.** "So with a global token every position depends
on every other after two layers." The Lean says that every position is in the
**reach**, which is an upper bound on what can matter. It does not say that the
output depends on the position. Whether it does depends on the scores and the
values: if the values that a chain reads are equal, nothing passes along it.
The notebook met this (see "Run it yourself").

The third statement is why the reach is a bound at all, for any stack of
masked layers. **Proved.**

```lean
theorem masked_stack_reads_only_its_reach
    (scores : ℕ → Value → Value → ℝ)
    (values : ℕ → Value → Value)
    (reads : ℕ → ℕ → Finset ℕ)
    (layer_count : ℕ) :
    ∀ (position : ℕ) (inputs other_inputs : TokenSequence Value),
      let inputs_agree :=
        ∀ other ∈ GET_REACHED_POSITIONS reads layer_count position,
          inputs other = other_inputs other
      let stack := RUN_MASKED_STACK scores values reads layer_count
      inputs_agree → stack inputs position = stack other_inputs position := by
```

*Read aloud:* two inputs that agree on the reach of a position give the same
output at it, whatever the scores, the values and the inputs elsewhere. A
`TokenSequence Value` is one value per position.

The fourth statement is the cost of dropping tokens. **Proved.**

```lean
theorem dropping_tokens_moves_the_average_by_at_most_the_dropped_share
    (weights : Tokens → ℝ)
    (values : Tokens → ℝ)
    (kept : Finset Tokens)
    {lower_bound : ℝ}
    {upper_bound : ℝ}
    (weights_not_negative : ∀ i, 0 ≤ weights i)
    (weights_sum_to_one : ∑ i, weights i = 1)
    (values_above_lower : ∀ i, lower_bound ≤ values i)
    (values_below_upper : ∀ i, values i ≤ upper_bound)
    (kept_share_is_positive : 0 < ∑ i ∈ kept, weights i) :
    let average          := ∑ i, weights i * values i
    let kept_share       := ∑ i ∈ kept, weights i
    let dropped_share    := ∑ i ∈ keptᶜ, weights i  -- the tokens that are left out
    let kept_average     := (∑ i ∈ kept, weights i * values i) / kept_share  -- the kept tokens, averaged again
    let value_range      := upper_bound - lower_bound
    let change_of_average := |average - kept_average|
    let change_bound     := dropped_share * value_range  -- the dropped share can move the average across the whole range
    change_of_average ≤ change_bound := by
```

*Read aloud:* keep some tokens and average them again with their own weights
divided by the kept share. That moves the average by at most the dropped share
times the range of the values. `keptᶜ` is the tokens not in `kept`. Nothing
about the softmax is used: any weights that are not negative and add to 1 will
do. `reading_only_near_tokens_is_close_to_reading_all` puts a bound on the far
tokens of a penalty on distance in place of the dropped share.

The fifth statement is random waves. **Proved**, for the sine and cosine
construction only.

```lean
theorem attention_weight_is_the_average_of_random_waves_of_the_distance_over_their_total
    {query : Space}
    {keys : Examples → Space}
    {key_length : ℝ}
    (keys_have_same_length : ∀ key, ‖keys key‖ = key_length)
    {temperature : ℝ}
    (temperature_is_positive : 0 < temperature)
    (chosen_key : Examples) :
    let attention_weights :=
      APPLY_SOFTMAX fun key => inner ℝ query (keys key) / temperature
    let bell_curve   :=
      gaussianReal 0 (1 / temperature).toNNReal  -- variance is 1 / temperature
    let wave_average := fun key =>
      ∫ frequency, Real.cos (frequency * ‖query - keys key‖) ∂bell_curve
    let total        := ∑ key, wave_average key
    let weight_of_chosen := attention_weights chosen_key
    let share_of_chosen  := wave_average chosen_key / total
    weight_of_chosen = share_of_chosen := by
```

*Read aloud:* when all keys have one length, the attention weight of a key is
the average of `cos(frequency × distance)` over a bell curve of variance
`1 / temperature`, divided by the sum of those averages over all keys.
`gaussianReal 0 variance` is the bell curve of mean 0 and the given variance,
`∫ ... ∂bell_curve` is the average over it, and `‖...‖` is a length.
`attention_weight_is_the_average_of_random_query_and_key_waves_over_their_total`
is the same with a random wave of the query times a random wave of the key,
which is the form that random features want.

**A common misunderstanding.** "So this is how the Performer works." It is
not. The Performer authors analyse these sine and cosine features and reject
them for softmax attention: they can be negative, which breaks the sum that
renormalises the weights, and the authors report that training fails or gives
poor models. They use positive random features (called FAVOR+). The Lean
statement is only the mathematical joining of the bump kernel (the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md)) and
the softmax of one length of keys. It says nothing about the Performer's
features, their error or their cost (**recollected**: Choromanski and others
2021, section 2.3, from the source check [@choromanski2021performers]).

## Why it is true

**Reach is a bound.** The output of one masked layer at a position is a
function of the inputs at the positions it reads, and of nothing else, since
the scores and the values are given. By induction on the layers, the output
after `layer_count + 1` layers at a position depends on the outputs below at
the positions it reads, and each of these depends on the input at its own
reach. So the input outside the union of these reaches does not matter. That is
the reach by the recursion of `GET_REACHED_POSITIONS`
(`masked_stack_reads_only_its_reach`).

**Doubling gaps.** Also by induction on `layer_count`. A position is in the
reach after one more layer when the last layer reads some position `reads_at`
(the query itself or the one `2 ^ layer_count` before it), and the position
is in the reach of `reads_at` after the layers below. If the gap `query -
other` is below `2 ^ layer_count`, take the query itself. If it is at least
`2 ^ layer_count` and below the double, take the position `2 ^ layer_count`
back: the rest of the gap is below `2 ^ layer_count`. Conversely, each choice
gives a gap below `2 ^ (layer_count + 1)`. This is the binary expansion of the
gap, one digit for each layer.

**The global token.** In the first layer the global position reads `other`. In
the second, `position` reads the global position. After one layer a position
that is not global reads only itself and the global position, so it cannot
reach a third one.

**Dropping.** The kept average is an average, so it lies between the bounds.
The dropped weights add to 1 minus the kept share, so the average minus the
kept average is the sum, over the dropped tokens, of weight times (value minus
kept average). Each of these differences has size at most the range, since both
numbers lie between the bounds. The size of the sum is at most the sum of the
sizes, and that is at most the dropped share times the range.

**Random waves.** Two proved facts. First, for keys of one length the overlap
with the query and the squared distance differ by a number that is the same for
every key, and a softmax ignores such a number, so the weights are the softmax
of `-distance ^ 2 / (2 × temperature)`
(`softmax_of_overlap_equals_softmax_of_distance`). Second, the average of the
cosine under the bell curve of variance `1 / temperature` is
`exp(-distance ^ 2 / (2 × temperature))`, the bump kernel
(`random_fourier_kernel_is_the_bump_kernel`). Put the second inside the first.

## What it explains

It gives exact counts for habits that people already use, in a simplified
model. **Windows.** A stack of plain windows reads `layer_count` positions
further back (here the window counts the position itself and one before it).
Longformer counts its window on both sides, so its receptive field is `layer_count
× window`, and Mistral 7B counts `window` places back, so its reach is `layer_count
× window` (**recollected**, from the source check). Say which convention you mean,
as the numbers differ by one. **Doubling gaps.** The reach grows by a factor of
2 for each layer, against one fixed step for the plain window. The schedule 1,
2, 4, up to 512 is WaveNet's (**recollected**: van den Oord and others 2016 [@vandenoord2016wavenet]). The
dilated window of Longformer uses one fixed gap, and its reach grows by a fixed
amount per layer, so it is not what is proved here. **Global tokens.** The
Lean puts any two positions two layers apart, whatever the length, which is the
star graph that the Big Bird authors use in their argument (**recollected**:
Zaheer and others 2020 [@zaheer2020bigbird]). **Top-k.** Zhao and others keep the `k` largest scores
in each row (**recollected**: Explicit Sparse Transformer, 2019 [@zhao2019explicit]), which drops
tokens by score, and the dropped-share bound is about that case. Sparse
patterns that drop tokens by position, such as sliding windows, the patterns of
Child and others 2019 (**recollected**) and the global tokens above, are covered
by the reach theorems and not by the dropped-share bound.

It adds what each habit gives up. A window gives up everything beyond its
reach. Doubling gaps give up slope: the price of striding by two for a
convolution is `stride_doubles_the_slope`, and that a doubling gap costs slope
in attention is **argued**, not proved. A global token is an average of
everything, which lies among its values (`attention_output_lies_among_the_values`)
and a hub of fixed size is a bottleneck (`bottleneck`); both are proved
elsewhere. Top-k gives up the shares of the dropped tokens, and `every_token_gets_a_share`
gives each token only at least `exp(-2 × bound) / token_count` of the weight,
so with many tokens and bounded scores the dropped share is not small unless
the scores are spread out. For random features, the Lean has the average over
all frequencies, and a fixed number of waves only estimates it.

## How this meets the squiggly line

Attention weights are averages (the chapter [Averages](../../a-map/averages/README.md)), and the bound on dropping is the
same trade as the main theorem: a weight spread over many tokens, as a
squiggly fit spreads over many places, loses a lot when tokens are dropped,
and a concentrated weight loses little. That reading is **argued**, not
proved. The bump kernel and the random waves are the kernel and the lift of
the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md) and [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md). The price of doubling gaps is slope, as in the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md).

## Run it yourself

The notebook `book/connection-to-transformers/positions-that-carry-over/long_context.ipynb` checks the reach by
boolean matrix products, measures the dropped-share bound on random softmax
weights, and runs small masked stacks with random weights, all in NumPy with a
seeded generator. Every number below is printed by the notebook. It tests
mathematics and no published system. No pilot was run: the predictions were
written before the first run. Its summary cell prints `checks passed 47;
predictions missed 2; run time 32.7 s` for all its experiments, which also
cover other chapters. There is no experiment for the random waves: the
notebook leaves B5 out. This is evidence and not a proof: the Lean proves, the
notebook measures.

| Claim | Measured |
|---|---|
| Doubling gaps | The reach found by boolean matrix products equals the Lean set for 600 queries and layer counts 0 to 9: 0 entries differ. Last query, 6 layers: doubling gaps reach 64 positions, a plain window of 2 reaches 7 (control). |
| Global token | Global positions 0, 5 and 23 of 24: after 2 layers every position reaches every position; after 1 layer a position reaches only itself and the global one (1518 third-position pairs not reached). |
| Reach is a bound | 7 random masked stacks: the largest change of the output when the input is changed outside the reach is 0.0. A position one beyond the doubling reach never changes the output (0.0). The last position inside it changes the output in a fraction 1.0000 of the weight draws at the worst. |
| Dropped share | 20,000 draws of softmax weights over 3 to 40 tokens: no violation; largest error over bound 0.976164 with random values. With the lower bound on the kept values and the upper one on the dropped, the ratio runs from 0.9999999959 to 1.0000000044. Controls: the kept sum multiplied by the kept share, instead of divided, breaks the bound in 100.00 % of draws (median ratio 81.34); not renormalising breaks it in 100.00 % (median 49.11). |

![The number of input positions that can influence the last of 600 positions, against the number of layers from 0 to 9, on a log scale. The plain window has 1, 2, up to 10 positions, the doubling gaps 1, 2, 4, up to 512, and the global token 1, 2, then 600 from the second layer. Markers measured by matrix products lie on dashed lines of the Lean statements.](../positions-that-carry-over/long-context-reach.png)

The graph is **measured**, with the Lean statements **from the formula**, and
the notebook asserts that every marker is on its line (largest difference 0
positions). Look at the orange squares: on the log axis they climb in a
straight line, 512 positions after 9 layers, while the blue circles reach 10.
Look at the purple triangles: they stay at 2 after the first layer and jump
to all 600 at the second.

**The sharpness.** The dropped-share bound is reached for every softmax weight
vector tried, with the worst-case values, with ratio 1.000000 to within the
float rounding. That is **measured**, for softmax weights; the Lean proves
the bound only, and that it is sharp for softmax weights is not proved.

**The miss.** The prediction was that at every position inside the reach, the
output changes by more than 1e-12 in at least 99 % of the weight draws. The
notebook printed `[MISS]`: the smallest fraction was 0.9167, for the global
token with 2 layers, where the smallest change inside the reach printed is
0.00e+00. The notebook counts that as a miss and does not stop, because the
claim depends on random weights and not on a Lean statement. The Lean never
said the prediction would hold: reach is an upper bound, and the note says
that a position in the reach need not change the output. The explanation of
the authors is float rounding, changes of 1e-14 to 1e-16 against a threshold
of 1e-12, and not a structural zero. The stored output prints only the fraction
and the smallest change, so that explanation is not in it and is not
re-checked here.

Run it with `jupyter nbconvert --to notebook --execute
--inplace book/connection-to-transformers/positions-that-carry-over/long_context.ipynb`.

## What is not shown

- **Reached is not influenced.** The Lean shows that no position outside the
  reach can matter, and that the chain from `other` to `position` exists. For a
  given model, whether the output depends on `other` is not proved, and the
  notebook found random models where it did not (**measured**, the miss above).
- **Fixed patterns.** The patterns are given beforehand and are the same at
  every position and in every layer of the stack. A pattern that depends on
  the tokens, or a layer with more taps, is not covered. The stack of the Lean
  is masked attention layers with any scores and values, and has no statement
  about training.
- **Doubling gaps.** Only the reach is proved. That the price is slope is
  **argued**. The schedule belongs to WaveNet, not to Longformer.
- **The hub.** A global token that reads later tokens is not causal. The cost
  of its row, which reads every token, is not counted.
- **Dropping.** The bound is for one head at one position and one layer. The
  effect through many layers, where one error is the input of the next, is
  **open**. It is a worst case over the values, and that the dropped share is
  small is not proved. The kept average is renormalised: without that the
  statement does not apply. That the weights are a softmax, and that the
  dropped tokens are the lowest scores, is the reading of top-k, **argued**; the
  Lean does not mention the softmax. The note says the bound is sharp for general
  weights, and the notebook measured it sharp for softmax weights, both for
  worst-case values.
- **Random waves.** This is not the Performer, as the misunderstanding above
  says. The statements are about the average over all frequencies. How near an
  average of a finite number of random waves is to it is **open**, and so is
  the sign problem: with finitely many waves an estimated weight can be
  negative, and the sum can be zero or negative. The claim that it saves
  comparing every pair of tokens is not shown, and no cost is counted. The
  keys must have exactly the same length. No notebook checks this item.
- **The model.** Everything is for the real numbers and for one head at a time.
  Nothing says how a trained model at a million tokens behaves.

## Check yourself

1. A stack of 6 layers with doubling gaps reads at the query at position 100.
   Which input positions can change its output, and how many are there?
2. A global token sits at position 5 of 20 positions. Can position 3 change the
   output at position 12 after one layer? After two? If it can, does the Lean
   say that it does?
3. Four tokens have the weights 0.6, 0.2, 0.1, 0.1 and the values 1, 5, 9, 7.
   Keep the first two. What are the average and the kept average, how much is the
   change, and what does the bound say? For the random waves, two keys of one
   length are at distances 1 and 3 from the query, with temperature 2. What
   are the weights?

**Answers.** (1) By `doubling_gaps_reach_exactly_a_power_of_two`, the
positions `other ≤ 100` with `100 - other < 2 ^ 6` = 64, so 37 to 100: 64
positions. `masked_stack_reads_only_its_reach` says that no other position
changes the output. (2) The positions 3, 5 and 12 are all different, so by
`one_layer_does_not_reach_a_third_position` position 3 is not in the reach of
12 after one layer. After two layers it is, by
`global_token_reaches_every_position_in_two_layers`. The Lean says only that it
is in the reach, which is a bound, and not that the output changes. (3) The
average is `0.6 × 1 + 0.2 × 5 + 0.1 × 9 + 0.1 × 7` = `0.6 + 1 + 0.9 + 0.7` =
3.2. The kept share is 0.8 and the kept average is `(0.6 + 1) / 0.8` = 2. The
change is `3.2 - 2` = 1.2. The dropped share is 0.2 and the range is
`9 - 1` = 8, so the bound is `0.2 × 8` = 1.6, by
`dropping_tokens_moves_the_average_by_at_most_the_dropped_share`, and 1.2 is
below it. For the weights, the bumps are `exp(-1 / 4)` = 0.7788 and `exp(-9 /
4)` = 0.1054, which add to 0.8842, so the weights are 0.8808 and 0.1192, by
`attention_weight_is_the_average_of_random_waves_of_the_distance_over_their_total`.
They are the same as in the example, because only the gap of the exponents,
`(9 - 1) / 4` = 2, matters.

## Our contributions

Nothing here is a new method: the page counts the reach of known sparse attention patterns, and
reports one failed prediction.

- **Negative result.** The prediction, written before the run, that every position inside the reach
  would change the output by more than 1e-12 in at least 99 per cent of weight draws **failed**:
  the smallest fraction was 0.9167, for a global token with 2 layers.
- **New proof in Lean.** Doubling gaps reach exactly a power of two positions, and dropping tokens
  moves an average by at most the dropped share times the range of the values; the proofs checked
  by Lean (`doubling_gaps_reach_exactly_a_power_of_two`,
  `dropping_tokens_moves_the_average_by_at_most_the_dropped_share`) were written for this book.
  **proved**.
- **Known.** Sliding window, dilated, global token and top-k attention, with their receptive
  fields (Beltagy and others 2020; van den Oord and others 2016 [@vandenoord2016wavenet]; Zaheer and others 2020; Zhao and
  others 2019).
- **Known.** Random feature attention (Choromanski and others 2021), whose positive features are
  not what the page proves about.

## Bibliography

- [@beltagy2020longformer]
- [@vandenoord2016wavenet]
- [@zaheer2020bigbird]
- [@choromanski2021performers]
- [@zhao2019explicit]

Previous: [Positions that carry over](../positions-that-carry-over/README.md) · Next: [Keeping what was computed](../keeping-what-was-computed/README.md)
