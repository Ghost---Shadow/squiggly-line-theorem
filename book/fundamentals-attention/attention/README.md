# Attention

**In the repository:**
[`Attention.lean`](Attention.lean),
[`AttentionRate.lean`](AttentionRate.lean),
note [`README.md`](../attention-one-step-of-training/README.md).
**You need:** the chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md), [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) and [Averages](../../a-map/averages/README.md).

> **Why it matters.** Attention is a weighted average, and an average cannot leave the range of what it
> averages. Seeing this explains much of what one head can do.
>
> **Where it fits.** A fundamental about one layer type. [Attention: a weighted average, and one step of
> training](../attention-one-step-of-training/README.md) adds a step of training.

## Preliminaries

You need these words first:

- a token, one item of the input, and a value, the number or list of numbers it offers;
- a score and a share: the softmax turns scores into positive shares that add to one;
- [the kernel](../../front-and-back-matter/preliminaries/README.md#kernel-and-the-weakest-strength) and one step of gradient descent, of the chapter
  [The kernel](../../why-networks-obey-it/the-kernel/README.md);
- a model linear in its weights, and [the feature matrix](../../front-and-back-matter/preliminaries/README.md#the-feature-matrix-a);
- the spread of the tokens, the largest of their numbers less the smallest.

## The main claim

> Attention never leaves the region its values span. Stacked alone, it
> pulls the tokens together at a rate set by the size of the scores. And
> without its softmax, one head is one step of gradient descent.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of one attention head on the example, a schematic drawn by a script from the chapter's numbers: three tokens with values 2, 4 and 9 and shares 0.5, 0.25 and 0.25, whose products 1, 1 and 2.25 add to the output 4.25, with a number line showing the output and the plain average 5 inside the stretch from 2 to 9. The scores 0.69, 0 and 0 are chosen only to give those shares.](../../fundamentals-convolution/convolution/diagram-scores-shares-values.png)

In Lean, the first sentence of the claim:

```lean
theorem attention_output_lies_among_the_values
    (score : Tokens → ℝ)
    (value : Tokens → Values) :
    let output := ATTEND score value
    let hull   := convexHull ℝ (Set.range value)
    output ∈ hull := by
```

The pages after this one are details, and optional:

- [Attention: a weighted average, and one step of training](../attention-one-step-of-training/README.md)

## The idea

If you have read how a transformer works, you have met the attention
head: every token asks a question, every token offers an answer, and the
head returns a blend of the answers. This chapter takes that blend
literally. It is a weighted average, and the chapter [Averages](../../a-map/averages/README.md) told you what an
average cannot do.

One head does three things for each query. It gives every token a
**score**. It turns the scores into **shares** with a softmax, so that
the shares are positive and add up to one. It returns the tokens' values
averaged with those shares. In the Lean file this is `ATTEND`, and in
Python it is `sum(softmax(score)[i] * value[i] for i in tokens)`.

> Attention never leaves the region its values span. Stacked alone, it
> pulls the tokens together at a rate set by the size of the scores. And
> without its softmax, one head is one step of gradient descent.

## An example you can do by hand

Three tokens carry the values 2, 4 and 9. The values are plain numbers with no
unit, and an output is in the same terms. A share is a fraction of one, a score
and a factor have no unit, and tokens and layers are counts. Suppose the shares are 0.5,
0.25 and 0.25. The output is

```
0.5 × 2  +  0.25 × 4  +  0.25 × 9  =  1 + 1 + 2.25  =  4.25
```

Change the shares however you like, keeping them positive and adding to
one: the output stays between 2 and 9. With equal scores every share is a
third and the output is the plain average, 5.

![Diagram of one attention head on the example, a schematic drawn by a script from the chapter's numbers: three tokens with values 2, 4 and 9 and shares 0.5, 0.25 and 0.25, whose products 1, 1 and 2.25 add to the output 4.25, with a number line showing the output and the plain average 5 inside the stretch from 2 to 9. The scores 0.69, 0 and 0 are chosen only to give those shares.](../../fundamentals-convolution/convolution/diagram-scores-shares-values.png)

*Diagram of the example above, drawn from its numbers by `book/fundamentals-convolution/convolution/diagrams.ipynb`; it is a schematic, not a measurement. Follow one row from left to right: a score, the softmax that turns the three scores into shares, the share times the value, and the sum. The scores are not in the text; they are the round numbers that give its shares. On the line below, the output 4.25 sits inside the stretch of the values.*

Now stack layers. Say every score is at most `score_bound` = 0.5 in
size. One layer then keeps at most `1 − exp(−2 × 0.5)` of the spread,
which is `1 − 0.368 = 0.632`. The tokens start with range 9 − 2 = 7.
After one layer two tokens differ by at most `0.632 × 7`, about 4.4.
After ten layers they differ by at most `0.632^10 × 7`, about
`0.0101 × 7`, which is 0.07. With `score_bound` = 3 the factor is
`1 − exp(−6) = 0.9975`, and after 100 layers it is only about 0.78. Sharp
attention merges slowly.

Now the learning view. Overlaps and the learning rate are multipliers, and the
prediction is in the same terms as the labels. A model linear in its weights has two examples
with overlaps 1 and 2 with a new input, labels 3 and 1, and learning rate
0.1. One gradient step from zero weights predicts `0.1 × (1 × 3 + 2 × 1)`,
which is 0.5. Read the overlaps as scores and the labels as values: that
is an attention head with no softmax.

## The statement

First, the output of a head lies among its values.

```lean
/-- The output lies among the values. -/
theorem attention_output_lies_among_the_values
    (score : Tokens → ℝ)
    (value : Tokens → Values) :
    let output := ATTEND score value
    let hull   := convexHull ℝ (Set.range value)
    output ∈ hull := by
```

*Read aloud:* whatever the scores are, the output is a blend of the
values.

Here is, **from the formula**, what a head does. Six tokens carry the values
−2, −0.5, 1, 2.5, 4 and 7, and the scores are random. Every row of shares adds
to one, and every output sits inside the stretch from −2 to 7 (the
notebook prints this as by construction: an output is a blend of the values).

![Left, a heat map of the shares each of six queries gives the six tokens; right, the six token values on a line with the six outputs, all inside the band from the smallest to the largest value](weights-and-outputs.png)

The **convex hull** of some points is every blend of them. For numbers it
is the stretch from the smallest to the largest. The file also has `attention_stays_inside_a_region_with_no_dents`, for any region with
no dents, and `attention_alone_never_spreads_the_tokens`: through any number of layers,
with any scores, tokens stay inside the region they started in.

Second, the rate, with its comment left out. The tokens here are numbers:
read them as one coordinate of the tokens.

```lean
theorem depth_merges_the_tokens_at_a_geometric_rate
    (score : TokenScorer Tokens ℝ)
    {score_bound : ℝ}
    (scores_are_bounded :
      ∀ any_tokens query token,
        |score any_tokens query token| ≤ score_bound)
    {tokens : Tokens → ℝ}
    {lower_bound upper_bound : ℝ}
    (tokens_above_lower : ∀ i, lower_bound ≤ tokens i)
    (tokens_below_upper : ∀ i, tokens i ≤ upper_bound)
    (layer_count : ℕ)
    (first_token second_token : Tokens) :
    let final_tokens  := (APPLY_ATTENTION_LAYER score)^[layer_count] tokens
    let disagreement  := |final_tokens first_token - final_tokens second_token|
    let shrink_factor := 1 - exp (-2 * score_bound)  -- one layer keeps this much of the spread
    let value_range   := upper_bound - lower_bound
    let shrunk_range  := shrink_factor ^ layer_count * value_range
    disagreement ≤ shrunk_range := by
```

*Read aloud:* after `layer_count` layers of attention alone, any two
tokens are at most `(1 − exp(−2 × score_bound))^layer_count` times their
starting range apart.

The rate is also **measured** against the proved bound. The figure shows
the largest spread of eight tokens over 300 starts, with scores of exactly
`score_bound` in size arranged so that each token prefers tokens on its own
side of the middle, which is the arrangement that resists merging. It
stays under the proved line for every `score_bound`. Scores of
size 50 are a different parameter, which the `score_bound` 0.5 line does not cover;
their spread fell only from 7 to 5.97 in 30 layers.

![Spread of the tokens against attention layers for score_bound 0.5, 1 and 3, measured and the proved bound, plus scores of size 50, a different parameter, whose spread falls from 7 to 5.97 after 30 layers](spread-against-layers.png)

`APPLY_ATTENTION_LAYER` makes every token a query at once, with scores
that may depend on all the tokens. `f^[layer_count]` means applying `f`
that many times.

Third, attention as learning.

```lean
/-- **In-context learning.** Let the tokens be the examples. Score example `i`
by its overlap `predict query_features i` with the query, and let its value be
its label. Then one head of linear attention gives the prediction of one step
of gradient descent on those examples. -/
theorem one_gradient_step_is_a_linear_attention_head
    (predict : Weights →L[ℝ] ExampleScores Examples)
    (labels : ExampleScores Examples)
    (learning_rate : ℝ)
    (query_features : Weights) :
    let prediction :=
      inner ℝ query_features
        (TAKE_GRADIENT_STEP predict labels learning_rate 0)
    let head_output :=
      learning_rate * ATTEND_LINEARLY (predict query_features) labels
    prediction = head_output := by
```

*Read aloud:* the prediction after one gradient step from zero weights is
the learning rate times a head that scores each example by its overlap
with the query and returns the labels.

`ATTEND_LINEARLY` is attention without the softmax: the sum of score times
value. `TAKE_GRADIENT_STEP` is the step of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md), from weights `0`. A
second step does the same with each value replaced by the error still left
(`further_gradient_step_is_a_head_that_reads_the_errors`).

## Why it is true

**An average stays inside.** The shares are positive and add to one
(`softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one`), and a region with no dents is closed under
such blends. For layers, induct on depth: one more layer is an average of
the tokens one layer earlier, which are inside by the step before.

**The merging rate** has four steps, which are the names after `have` in
the proof.

First, a floor on every share. If every score is at most `score_bound` in
size, then `exp(score)` lies between `exp(−score_bound)` and
`exp(score_bound)`. A share is `exp(score)` over the sum of all of them,
and that sum is at most `token_count × exp(score_bound)`. So every share
is at least `exp(−2 × score_bound) / token_count`
(`every_token_gets_a_share`).

Second, two queries share that much. Two averages whose weights all sit
above a `floor` have `token_count × floor` of their weight in common, and
the common part cancels. What can differ is `1 − token_count × floor` of
the weights, times the range of the values
(`two_weighted_averages_differ_by_at_most_the_spread`). With the floor from the first step,
`token_count × floor` is `exp(−2 × score_bound)`.

Third, one layer. The new tokens are answers to queries, so two of them
differ by at most `1 − exp(−2 × score_bound)` times the old range
(`one_attention_layer_shrinks_the_spread`).

Fourth, depth. Carry a band from the lowest to the highest token through
the layers. Each layer shrinks its width by the factor, so after
`layer_count` layers it is the factor to that power times the first range.
This is the one-factor rule of the chapter [One factor, again and again](../../a-map/one-factor/README.md) again.

**Attention as learning.** From zero weights, a gradient step adds
`learning_rate × transpose × labels` to the weights (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)). Take the
inner product with the query's features: that is the overlap of each
example with the query, times its label (`one_gradient_step_from_zero_weights`). As a
sum over examples, it is `ATTEND_LINEARLY`.

## What it explains

**Why transformers need more than attention.** A transformer made of
attention alone is known to lose the differences between its tokens fast
(Dong, Cordonnier and Loukas 2021 [@dong2021attention], read in the paper). Their rate is
faster than the one proved here, doubly exponential in depth against geometric.
The proof here gives an upper limit for a simple case, with number-valued
tokens: it depends only on how large the scores may be. The cure
sits in skip connections and feed-forward layers (the chapter [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md)).

**In-context learning.** A stack of linear-attention heads can run one
gradient step per layer on the examples in its prompt, without changing
its own weights (von Oswald et al. 2023 [@vonoswald2023transformers], read in the paper,
where the weights are built by hand and the head has no softmax).

## How this meets the squiggly line

Through **averages** (the chapter [Averages](../../a-map/averages/README.md)). An average with fixed shares is no steeper
than what it averages, and the output of a head always lies between the
smallest and the largest of its values. The shares of a head are not fixed,
though: they move with the query. The slope of a head in its query is the size
of its scores times a covariance of scores and values, which is at most the
score size times a quarter of the two ranges (**proved**, on the page
[Attention: a weighted average, and one step of training](../attention-one-step-of-training/README.md)). So a head adds slope only through large scores,
and never takes its output outside its values. The rest of the squiggle has to
come from other layers.

The second half uses the **kernel** (the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md)): a token's score is the
overlap of its features with the query's. It also ties depth to **travel**
(the chapter [Travel](../../why-networks-obey-it/travel/README.md)): if each layer is one step of training on the prompt, depth is
the number of steps. That reading is **argued**, not proved.

## Run it yourself

[`attention.ipynb`](attention.ipynb) checks the
chapter on one head with `softmax` shares, in NumPy, and the learning claim on
a model linear in its weights with the gradient taken by autograd. The hand
numbers (4.25, 5, factor 0.632, 4.425 after one layer, 0.0713 after ten, and
0.7802 for `score_bound` 3 after 100 layers) are **from the formula**, not
measured; the notebook prints them as "by construction, cannot fail" and they
are not evidence. The notebook has 13 checks that could fail, all passing, and 8
lines that are not counted. In 20,000
random score vectors every output of the head on values 2, 4 and 9 stayed in
[2, 9], and 20,000 outputs on six 2-dimensional values stayed inside their
convex hull. Without the softmax, 0.915 of the outputs left [2, 9]. Through 60
layers whose scores change with the tokens, 200 starts never left their starting range;
that holds because each layer is a blend, so the notebook prints it as by construction and does not count it.
The rate held at every one of layers 1 to 30 (layer 0 is left out: the spread and the bound are both 7 there),
300 starts, for `score_bound` 0.5, 1 and 3, with random-sign scores and with the sorting arrangement (the slower
to merge at `score_bound` 1 and 3). The worst spread over the bound, for the sorting arrangement at `score_bound` 3,
was 0.848, 0.8, 0.787, 0.763 and 0.739 at layers 1, 5, 10, 20 and 30; at layer 30 every other setting was at most
0.0175 of its bound, and the ratio at layer 1 (0.909 for random signs at `score_bound` 3) comes from a layer where
little has moved. Scores of size 50 are a different parameter, to which the `score_bound` 0.5 bound does not apply:
their spread fell from 7 to 5.97 after 30 layers, against 7.4e-06 for that bound. One
autograd gradient step from zero weights matched `learning_rate` times a head
of linear attention to `1.1e-16` over 100 queries; with the softmax put back
the largest gap was 0.41. These are measurements, not proofs: the Lean files
are the proofs. To run it:

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-attention/attention/attention.ipynb
```

## What is not shown

- **That trained transformers do this.** The proofs show a head can be one
  gradient step, for a model linear in its weights and starting from zero.
  What stands in the way: it is a statement about where training ends up, and
  no theorem in this book follows the training of a head.
- **In-context learning with the softmax kept.** **Open** here. What stands in
  the way (**argued**): with the labels as values the statement is false. A
  head with a softmax stays between the labels
  (`attention_output_lies_among_the_values`), so the learning rate 0.1 times
  its output is at most 0.3, and the gradient step of the example predicts 0.5.
  A proof needs another choice of values or heads, and none is chosen here.
- **How fast tokens merge, for vector tokens and with skips.** The rate is
  proved for number-valued tokens and attention alone. A skip connection or
  a feed-forward layer can put the differences back, and that is not
  modelled. What stands in the way: the scorer of the theorem reads number
  tokens, so a statement for vector tokens has not been written. With a skip
  added to the average, the same argument gives a factor above one, which
  bounds no merging (**argued**).
- **A whole transformer.** Several heads and feed-forward layers are not
  modelled together with attention. What stands in the way (**argued**): a
  feed-forward layer with large weights can stretch the spread by any factor,
  so a rate needs a limit on those weights, and no such statement is written.

## Check yourself

1. Tokens carry the values 1 and 3. Can a head output 3.5?
2. Every score is at most 1 in size. By what factor does one layer shrink
   the spread of the tokens, at most? Give the formula and a number.
3. A model linear in its weights has one example with overlap 4 with a
   new input and label 2. The learning rate is 0.5. What does one gradient
   step from zero weights predict at the new input?

**Answers.** (1) No. By `attention_output_lies_among_the_values` the output lies between 1
and 3. (2) The factor is `1 − exp(−2 × score_bound)`
(`one_attention_layer_shrinks_the_spread`), here `1 − exp(−2)`, about
`1 − 0.135 = 0.865`. (3) By `one_gradient_step_is_a_linear_attention_head` it is
`0.5 × (4 × 2) = 4`.

## Our contributions

No new result: this page restates an attention head as a weighted average and as one step of gradient
descent. What is added here is a proof written in Lean.

- **New proof in Lean.** With bounded scores, attention alone shrinks the spread of number-valued
  tokens geometrically in depth; the proof checked by Lean
  (`depth_merges_the_tokens_at_a_geometric_rate`) was written for this book. **proved**.
- **Known.** The loss of rank of attention without skips or feed-forward layers, as depth grows
  (Dong, Cordonnier and Loukas 2021).
- **Known.** Linear attention as one step of gradient descent, the account of in-context learning
  by von Oswald and others (2023) [@vonoswald2023transformers].

## Bibliography

- [@dong2021attention]
- [@vonoswald2023transformers]

Previous: [Convolution](../../fundamentals-convolution/convolution/README.md) · Next: [Positions that carry over](../../connection-to-transformers/positions-that-carry-over/README.md)
