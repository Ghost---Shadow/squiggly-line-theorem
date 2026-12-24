# Attention: a weighted average, and one step of training

**Proofs:** [`Attention.lean`](../attention/Attention.lean), [`AttentionRate.lean`](../attention/AttentionRate.lean), [`HardChoices.lean`](HardChoices.lean), [`AttentionHeads.lean`](AttentionHeads.lean), [`Crossings.lean`](Crossings.lean), [`BestStep.lean`](BestStep.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean), and for single remarks [`MarkovChains.lean`](MarkovChains.lean), [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), [`SkipAndNorm.lean`](../../fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean).
**Experiments:** [`attention_one_step.ipynb`](attention_one_step.ipynb), with the [predictions](PREDICTIONS-attention-one-step.md) written before the first run, and [those for `AttentionHeads.lean`](PREDICTIONS-attention-one-step-proved-theorems.md) written before the second.
**In the repository:** the chapter [Attention](../attention/README.md) is the shorter telling of the first two thirds of this page.

> **Why it matters.** A step of training on an attention head can be followed by hand, which shows where
> the gradient pushes the scores.
>
> **Where it fits.** The full page behind [Attention](../attention/README.md). It opens the way to the
> long context pages, starting with [Positions that carry
> over](../../connection-to-transformers/positions-that-carry-over/README.md).

> One attention head gives every token a score, turns the scores into shares that add to one,
> and returns the values averaged with those shares. Two things follow. An average stays among
> the values it averages, so layers of attention alone pull the tokens together. And without the
> softmax, one head is one step of gradient descent on the examples in its prompt. A transformer
> that learns from its prompt can be doing exactly that; whether a trained one does is a
> question for experiments, not for these proofs.

**How to read this page.** Sections 1 to 3 give the head, the notation and an example you can
do by hand. Section 4 is the main theorem: how fast depth merges the tokens. Section 5 is what
an average cannot do, Section 6 is attention as learning, and Section 7 is layers that must
pick. Section 8 is how steep a head can be. Section 9 is what to do if you train a transformer. Read a theorem's plain words first
and its Lean statement only if you want the exact hypotheses.

**Prerequisites.** The chapters [The kernel](../../why-networks-obey-it/the-kernel/README.md)
(a gradient step on a model linear in its weights) and [Averages](../../a-map/averages/README.md).

**Markers.** **Proved** (a Lean theorem, named), **measured** (the notebook, one seed, on the
CPU), **argued** (a reason in words), **recollected** (from the literature, not checked here),
**open**.

## 1. One head

A transformer is built from attention heads (**recollected**: Vaswani and others 2017
[@vaswani2017attention]). One head does three things for each query.

- **Score.** Give every token a score against the query.
- **Share.** Turn the scores into shares with a softmax. The shares are positive and add to one.
- **Average.** Return the tokens' values, averaged with those shares.

![A diagram drawn by the notebook from the numbers of Section 3. Top: three rows, each a score (0.69, 0, 0), a share (0.50, 0.25, 0.25), a value (2, 4, 9) and their product (1, 1, 2.25), summed to the output 4.25. Bottom: two examples with overlaps 1 and 2 and labels 3 and 1; the products 3 and 2 sum to 5, times a learning rate 0.1 gives the prediction 0.5.](attention-head-and-gradient-step-diagram.png)

*A schematic, drawn from the numbers of Section 3. The top half is one head. The bottom half
is the same head with the softmax left out, and it is also one step of training.*

## 2. Setting and notation

| This page | In the Lean files | Standard name |
|---|---|---|
| token | `Tokens` | token |
| score of a token against a query | `score` | attention logit |
| share | `APPLY_SOFTMAX scores token` | attention weight |
| value | `value` | value |
| head with softmax | `ATTEND` | attention head |
| head without softmax | `ATTEND_LINEARLY` | linear attention |
| every token a query at once | `APPLY_ATTENTION_LAYER` | self-attention layer |
| `score_bound` | `score_bound` | a bound on the largest logit in size |
| spread | `upper_bound - lower_bound` | range |

In Python a head is `sum(softmax(score)[i] * value[i] for i in tokens)`. A layer of attention
here is attention **alone**: the new tokens are the heads' outputs, with no skip connection, no
value matrix and no feed-forward layer.

## 3. An example you can do by hand

**The head.** Three tokens carry the values 2, 4 and 9, with shares 0.5, 0.25 and 0.25. The
output is `0.5 × 2 + 0.25 × 4 + 0.25 × 9 = 4.25`. Change the shares however you like, keeping
them positive and adding to one: the output stays between 2 and 9. With equal scores every
share is a third and the output is the plain average, 5.

**Depth.** Say every score is at most 0.5 in size. One layer then keeps at most
`1 − exp(−1) = 0.632` of the spread. The spread starts at `9 − 2 = 7`. After one layer it is at
most 4.4, and after ten layers at most `0.632^10 × 7`, about 0.07. With scores up to size 3 the
factor is `1 − exp(−6) = 0.9975`, and after 100 layers the bound is still about 5.5.

**Learning.** A model linear in its weights has two examples with overlaps 1 and 2 with a new
input, and labels 3 and 1. The learning rate is 0.1. One gradient step from zero weights
predicts `0.1 × (1 × 3 + 2 × 1) = 0.5`. Read the overlaps as scores and the labels as values:
that is a head with no softmax.

**Picking one token.** To give one token out of 1,000 all but 1% of the share, a lead of
`ln(999 / 0.01)`, about 11.5, over every other score is enough (Theorem 18).

## 4. How fast depth merges the tokens

This is the theorem of the page that rests on the most others. The tokens are numbers: read
them as one coordinate of the tokens, or any one read-out of them. Sections 4.2 to 4.4 are its
three steps, and Section 4.5 is what a skip connection changes.

### 4.1 Theorem 1: depth merges the tokens at a geometric rate

**In plain words.** If no score is ever larger than `score_bound` in size, then after `L`
layers of attention alone any two tokens differ by at most `(1 − exp(−2 × score_bound))^L`
times the spread they started with (**proved**).

**Rests on 6 theorems of the repository:** `one_attention_layer_shrinks_the_spread`, `every_token_gets_a_share`, `two_weighted_averages_differ_by_at_most_the_spread`, `two_weighted_averages_are_close`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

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

*Read aloud:* after `layer_count` layers of attention alone, any two tokens are at most the
shrink factor, to the power of the number of layers, times their starting range apart.

*Why it is true.* Carry a band from the lowest to the highest token through the layers. Each
layer is one step of Theorem 4, so each layer shrinks the width of the band by the same factor.

![Spread of 8 tokens against the number of attention layers, on a log scale, for score bounds 0.5, 1 and 3. Each solid measured line lies under the dashed proved line of the same colour; the lines for bound 3 barely fall.](spread-falls-geometrically-with-depth.png)

*Measured: the largest spread over 300 starts, with scores arranged so that each token prefers
its own side of the middle. Over layers 1 to 30 the spread was at most 0.64, 0.77 and 0.88
times the bound for `score_bound` 0.5, 1 and 3. After 30 layers it was 5.4e-10, 0.0017 and
5.30, against bounds of 7.4e-6, 0.089 and 6.50. The control, scores of size 3 held to the bound
for 0.5, broke it by a factor of 7e5.*

> **Key takeaway.** With bounded scores, attention alone forgets the differences between its tokens geometrically in depth.

**The bound is not a speed limit from below.** It says how slowly merging *may* go. It does not
say that large scores make merging slow. With 8 tokens and scores of size 50 with random signs,
the median spread after 30 layers was 1.4e-13 of the start. With signs that sort the tokens by
side it was 0.63 (**measured**, 300 starts). Large scores allow slow merging; they do not force
it.

![Median spread against layers for scores of size 50. With random signs the spread falls to zero within about 13 layers; with signs that sort by side it drops once and then stays level.](sharp-scores-need-not-merge-slowly.png)

### 4.2 Theorem 2: every token gets a share

**In plain words.** With bounded scores no token can be ignored: each share is at least
`exp(−2 × score_bound)` divided by the number of tokens (**proved**).

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem every_token_gets_a_share
    {scores : Tokens → ℝ}
    {score_bound : ℝ}
    (scores_are_bounded : ∀ i, |scores i| ≤ score_bound)
    (token : Tokens) :
    let smallest_share := exp (-2 * score_bound) / Fintype.card Tokens  -- `exp (-B)` over `n * exp B`
    let share          := APPLY_SOFTMAX scores token
    smallest_share ≤ share := by
```

*Read aloud:* the smallest a share can be is `exp(−2 × score_bound)` over the number of tokens.

*Why it is true.* `exp(score)` lies between `exp(−score_bound)` and `exp(score_bound)`. A share
is one of these over the sum of all of them, and the sum is at most the number of tokens times
`exp(score_bound)`.

![Smallest share found against the number of tokens, on log scales, for score bounds 0.5, 1 and 3. Each measured line sits just above the dashed proved floor of the same colour and closes in on it as the tokens increase.](every-share-stays-above-the-floor.png)

*Measured: with 8 tokens and `score_bound` 0.5 the floor is 0.0460 and the worst share found
0.0499; over all sizes the smallest ratio of share to floor was 1.0025. The control, scores of
twice the bound, went down to 0.0025 of the floor.*

> **Key takeaway.** A head with small logits spreads its attention; it cannot switch a token off.

### 4.3 Theorem 3: two averages agree on what they share

**In plain words.** Two weighted averages of the same values, whose weights are all at least
`weight_floor`, differ by at most `1 − token_count × weight_floor` times the range of the
values (**proved**).

**Rests on 1 theorem of the repository:** `two_weighted_averages_are_close`.

```lean
theorem two_weighted_averages_differ_by_at_most_the_spread
    {weights other_weights values : Tokens → ℝ}
    {weight_floor lower_bound upper_bound : ℝ}
    (weights_above_floor : ∀ i, weight_floor ≤ weights i)
    (other_weights_above_floor : ∀ i, weight_floor ≤ other_weights i)
    (weights_sum_to_one : ∑ i, weights i = 1)
    (other_weights_sum_to_one : ∑ i, other_weights i = 1)
    (values_above_lower : ∀ i, lower_bound ≤ values i)
    (values_below_upper : ∀ i, values i ≤ upper_bound) :
    let average          := ∑ i, weights i * values i
    let other_average    := ∑ i, other_weights i * values i
    let gap_size         := |average - other_average|
    let disagreeable     := 1 - Fintype.card Tokens * weight_floor  -- `n * m` is shared, the rest can differ
    let value_range      := upper_bound - lower_bound
    gap_size ≤ disagreeable * value_range := by
```

*Read aloud:* the two averages can differ only through the weight they do not have in common.

*Why it is true.* Both averages give every token at least the floor. That common part cancels
in the difference. What is left is `1 − token_count × weight_floor` of the weight on each side,
and two averages of the same values lie within one range of each other.

![Gap between two random averages against the proved limit: all 10,000 dots lie on or below the diagonal, and the densest ones are far below it.](two-averages-differ-by-at-most-the-unshared-part.png)

*Measured on 10,000 random pairs: the largest gap over limit was 0.99998, and weights chosen to
be extreme reached 1.000. The control, weights below the claimed floor, reached 10 times the
limit.*

> **Key takeaway.** What two queries are forced to share is what makes their answers alike.

### 4.4 Theorem 4: one layer shrinks the spread

**In plain words.** Two queries whose scores are all at most `score_bound` in size give
answers at most `1 − exp(−2 × score_bound)` times the range of the values apart (**proved**).

**Rests on 4 theorems of the repository:** `every_token_gets_a_share`, `two_weighted_averages_differ_by_at_most_the_spread`, `softmax_shares_add_to_one`, `two_weighted_averages_are_close`.

```lean
theorem one_attention_layer_shrinks_the_spread
    {scores other_scores values : Tokens → ℝ}
    {score_bound lower_bound upper_bound : ℝ}
    (scores_are_bounded : ∀ i, |scores i| ≤ score_bound)
    (other_scores_are_bounded : ∀ i, |other_scores i| ≤ score_bound)
    (values_above_lower : ∀ i, lower_bound ≤ values i)
    (values_below_upper : ∀ i, values i ≤ upper_bound) :
    let answer        := ATTEND scores values
    let other_answer  := ATTEND other_scores values
    let disagreement  := |answer - other_answer|
    let shrink_factor := 1 - exp (-2 * score_bound)  -- `exp (-B)` is the smallest weight, `exp B` the largest
    let value_range   := upper_bound - lower_bound
    disagreement ≤ shrink_factor * value_range := by
```

*Read aloud:* two answers differ by at most the shrink factor times the range of the values.

*Why it is true.* Theorem 2 gives both queries the floor `exp(−2 × score_bound) / token_count`.
Put that floor into Theorem 3: `token_count × floor` is `exp(−2 × score_bound)`.

![The share of the range that one layer keeps, against the score bound. The measured curve for two opposite queries lies below the dashed proved factor; the curve with scores twice as large lies above it.](one-layer-keeps-at-most-this-share.png)

*Measured, two opposite queries on 8 tokens: at `score_bound` 0.5, 1 and 3 a layer kept 0.462,
0.762 and 0.9951 of the range, against proved factors of 0.632, 0.865 and 0.9975. Over these and
10,000 random draws the largest ratio to the factor was 0.9975. The control, scores twice the bound,
was above the factor in every case.*

> **Key takeaway.** The factor of one layer is fixed by the largest logit, not by the number of tokens.

### 4.5 Theorem 5: a halved skip slows the merging and does not stop it

**In plain words.** Let each layer return `(token + attention) / 2`: half of the token it had,
half of what attention gives. With scores at most `score_bound` in size, `L` such layers leave
at most `(1 − exp(−2 × score_bound) / 2)^L` of the spread (**proved**). That factor is below
one, so the tokens still merge.

**Rests on 6 theorems of the repository:** `one_attention_layer_shrinks_the_spread`, `every_token_gets_a_share`, `two_weighted_averages_differ_by_at_most_the_spread`, `two_weighted_averages_are_close`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem attention_with_a_halved_skip_still_merges_the_tokens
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
    let final_tokens  :=
      (APPLY_ATTENTION_LAYER_WITH_A_HALVED_SKIP score)^[layer_count] tokens
    let disagreement  := |final_tokens first_token - final_tokens second_token|
    let shrink_factor := 1 - exp (-2 * score_bound) / 2  -- half of the spread is kept, half is shrunk by attention
    let value_range   := upper_bound - lower_bound
    let shrunk_range  := shrink_factor ^ layer_count * value_range
    disagreement ≤ shrunk_range := by
```

*Read aloud:* with a halved skip, any two tokens after `layer_count` layers are at most the
shrink factor, to that power, times their starting range apart.

*Why it is true.* The layer keeps half of the old spread and adds half of the spread of the
attention outputs. Theorem 4 bounds the second half. So one layer keeps at most
`1/2 + (1 − exp(−2 × score_bound)) / 2`, and depth multiplies the factors.

![Spread of 8 tokens against halved-skip layers on a log scale for score bounds 0.5, 1 and 3. Each measured line stays under the dashed proved line of its colour. A dotted control line, the bound for attention without a skip, falls far below the measured line for 0.5.](a-halved-skip-still-merges.png)

*Measured, 300 starts, signs that sort by side and random signs, 30 layers: the spread was
never above 0.94 times the bound (layers 1 to 30). At `score_bound` 0.5 by side it went from 7
to 0.00051, against a bound of 0.016; at 3 it was 5.71, against 6.74. The control, the bound of
Theorem 1 without the halving, was broken by a factor of 69.*

> **Key takeaway.** A plain average with the old token buys depth, not safety: the merging is slower and still geometric.

This is the halved sum. A layer that returns `token + attention` without halving, followed by
normalisation, is a different map and is not covered (**open**).

## 5. What an average cannot do

### 5.1 Theorem 6: attention alone never spreads the tokens

**In plain words.** Stack any number of attention layers, with scores that may depend on the
tokens in any way. Every token stays inside any region with no dents that held all the tokens
at the start (**proved**). Here the tokens may be vectors. A region with no dents is a
**convex** region.

**Rests on 4 theorems of the repository:** `attention_stays_inside_a_region_with_no_dents`, `softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem attention_alone_never_spreads_the_tokens
    {region : Set Values}
    (region_is_convex : Convex ℝ region)
    (score : TokenScorer Tokens Values)
    {tokens : Tokens → Values}
    (tokens_in_region : ∀ i, tokens i ∈ region)
    (depth : ℕ)
    (query : Tokens) :
    let final_tokens := (APPLY_ATTENTION_LAYER score)^[depth] tokens
    final_tokens query ∈ region := by
```

*Read aloud:* depth of attention alone does not take any token out of the region the tokens
started in.

*Why it is true.* Induction on depth. One more layer makes each token an average of the tokens
one layer earlier, which are inside by the step before.

![Six tokens in the plane at the start, after one layer and after three layers, all inside the shaded region spanned at the start; by three layers they sit almost on one point.](tokens-never-leave-the-starting-region.png)

*Measured: 200 starts of 6 tokens, 50 layers: no token was outside the starting region by more
than 4.4e-16 (rounding). The control, a head returning 1.5 times a rotated token, left it by up
to 9.4.*

> **Key takeaway.** Depth does not help attention alone to move its tokens apart.

**How this is a Markov chain.** The shares of one layer form a table with positive rows that
each add to one. That is the table of a Markov chain on the tokens (**argued**: it is the
definition). A layer is one step of that chain, and such chains pull their states together.

**What is known for transformers.** A transformer made of attention alone loses the
differences between its tokens very fast with depth (**recollected**: Dong, Cordonnier and
Loukas 2021 [@dong2021attention]). In a small network of that kind (32 tokens in 16 dimensions,
random query and key matrices) the spread after 10 layers was 0 to machine precision
(**measured**, median of 50 draws). This is a toy; it does not test their statement about
trained transformers.

### 5.2 Theorem 7: the output lies among the values

**In plain words.** Whatever the scores, the output is a blend of the values (**proved**).

**Rests on 4 theorems of the repository:** `attention_stays_inside_a_region_with_no_dents`, `softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem attention_output_lies_among_the_values
    (score : Tokens → ℝ)
    (value : Tokens → Values) :
    let output := ATTEND score value
    let hull   := convexHull ℝ (Set.range value)
    output ∈ hull := by
```

*Read aloud:* the output is in the convex hull of the values.

*Why it is true.* The convex hull of the values is every blend of them, and it has no dents.
Apply Theorem 8 to it. The left panel of the figure under Theorem 8 shows outputs inside the
region spanned by the values, and outside it without the softmax.

> **Key takeaway.** Changing the scores moves the output within the values, never past them.

### 5.3 Theorem 8: and inside any region with no dents

```lean
theorem attention_stays_inside_a_region_with_no_dents
    {region : Set Values}
    (region_is_convex : Convex ℝ region)
    (score : Tokens → ℝ)
    {value : Tokens → Values}
    (values_in_region : ∀ i, value i ∈ region) :
    let output := ATTEND score value
    output ∈ region := by
```

*In plain words:* if every value is inside a region with no dents, so is the output
(**proved**).

*Read aloud:* values inside a convex region give an output inside it.

*Why it is true.* The shares are positive and add to one (Theorem 9), and a convex region is
closed under such blends.

![Three panels of outputs. Left: with softmax, outputs of a head fill the triangle-like region spanned by the values, while without it they scatter far outside. Middle: values in a disc give outputs inside the disc. Right: values in a ring give many outputs inside the hole of the ring.](outputs-stay-among-the-values.png)

*Measured over 10,000 draws each. With softmax no output left the hull of the values; without
it 99% did. From a disc, the longest output was 0.994. From a ring, which has a dent, 46% of
outputs fell into the hole.*

> **Key takeaway.** A head cannot answer outside the range of what it reads.

### 5.4 Theorem 9: the shares are positive and add to one

```lean
theorem softmax_share_is_greater_than_zero [Nonempty Classes]
    (scores : Classes → ℝ)
    (chosen_class : Classes) :
    let share := APPLY_SOFTMAX scores chosen_class
    0 < share := by
```

```lean
theorem softmax_shares_add_to_one [Nonempty Classes]
    (scores : Classes → ℝ) :
    let total_share := ∑ i, APPLY_SOFTMAX scores i
    total_share = 1 := by
```

*In plain words:* every share is above zero, and together they make one (**proved**).

*Read aloud:* each share is positive; the shares sum to one.

*Why it is true.* A share is an exponential, which is positive, divided by the sum of the
exponentials. The left panel of the figure under Theorem 12 shows four shares filling exactly one.

> **Key takeaway.** A head can only divide one unit of attention, so more for one token is less for the others.

### 5.5 Theorem 10: merged stays merged

```lean
theorem attention_keeps_merged_tokens_merged
    (score : Tokens → ℝ)
    (shared_value : Values) :
    let same_values : Tokens → Values := fun _ => shared_value
    let output                        := ATTEND score same_values
    output = shared_value := by
```

*In plain words:* if every token carries the same value, every query gets that value back,
whatever the scores (**proved**). The same rule holds for any layer that is a function of the
state: see [`MarkovChains.lean`](MarkovChains.lean).

*Read aloud:* attention on equal values returns the value.

*Why it is true.* The value comes out of the sum, and the shares add to one. The right panel of
the figure under Theorem 12 has the case of four equal values.

> **Key takeaway.** Once the values agree, no choice of scores tells the tokens apart again.

### 5.6 Theorem 11: equal scores give equal shares

```lean
theorem equal_scores_give_equal_shares
    (equal_score : ℝ)
    (chosen_token : Tokens) :
    let scores : Tokens → ℝ := fun _ => equal_score
    let share         := APPLY_SOFTMAX scores chosen_token
    let uniform_share := (Fintype.card Tokens : ℝ)⁻¹  -- one share out of `card` equal ones
    share = uniform_share := by
```

*In plain words:* if all scores are equal, every token gets one share out of `n` (**proved**).

*Read aloud:* the share is one over the number of tokens.

*Why it is true.* All the exponentials are the same, so each is one `n`th of their sum. The left
panel of the figure under Theorem 12 shows equal quarters at score size zero.

> **Key takeaway.** Equal scores mean no token is preferred, whatever the common score is.

### 5.7 Theorem 12: with equal scores it is the plain average

```lean
theorem attention_with_equal_scores_is_the_plain_average
    (equal_score : ℝ)
    (value : Tokens → Values) :
    let scores : Tokens → ℝ := fun _ => equal_score
    let output        := ATTEND scores value
    let plain_average := (Fintype.card Tokens : ℝ)⁻¹ • ∑ i, value i
    output = plain_average := by
```

*In plain words:* with equal scores the head returns the plain average of the values
(**proved**). A fresh head with scores near zero is close to this (**argued**).

*Read aloud:* equal scores give the mean.

*Why it is true.* Put the equal shares of Theorem 11 into the sum.

![Two panels against the size of the scores. Left: four shares stacked, equal quarters at size 0 and one share taking almost all at size 4, always filling exactly one. Right: the head output starts at the plain average and moves away as scores grow; with all four values equal to 6 it stays at 6.](shares-equal-and-merged.png)

*Measured over 10,000 score vectors: the smallest share was 1.3e-15 and the largest error of the
sum 6.7e-16. Merged values came back within 1.3e-15, equal shares were exact, and the plain
average was matched within 8.9e-16. Controls: without the softmax, merged values were off by a
median of 5.2; unequal scores moved the output from the mean by a median of 0.83.*

> **Key takeaway.** A head whose scores are all equal is a plain average.

## 6. Attention is one step of training

Take a model linear in its weights, starting from zero. Give it some examples and one step of
gradient descent on the squared error.

### 6.1 Theorem 13: one gradient step is a linear attention head

**In plain words.** Score each example by its overlap with the query, let its value be its
label, and leave out the softmax. The head's output, times the learning rate, is the
prediction after one gradient step (**proved**).

**Rests on 2 theorems of the repository:** `one_gradient_step_from_zero_weights`, `gradient_step_moves_a_prediction_through_the_kernel`.

```lean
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

*Read aloud:* the prediction after one step from zero weights is the learning rate times a head
that scores each example by its overlap with the query and returns the labels.

*Why it is true.* Theorem 14 writes the prediction as the learning rate times
`overlap · labels`. Written as a sum over the examples, that is `ATTEND_LINEARLY`.

![Scatter of a head's output against the prediction after one gradient step, over 100 random prompts. The head without softmax lies exactly on the diagonal; with the softmax kept the dots scatter widely.](gradient-step-equals-linear-head.png)

*Measured on 100 random prompts with the step taken by autograd: the largest gap was 2.2e-16.
The control, the softmax put back, was off by a median of 0.38.*

> **Key takeaway.** Linear attention over labelled examples is gradient descent, run once.

### 6.2 Theorem 14: what one step predicts

**In plain words.** After one step from zero weights, the prediction at a new input is the
learning rate times the labels weighted by the kernel (the overlaps) between the data and that
input (**proved**).

**Rests on 1 theorem of the repository:** `gradient_step_moves_a_prediction_through_the_kernel`.

```lean
theorem one_gradient_step_from_zero_weights
    (predict : Weights →L[ℝ] Outputs)
    (labels : Outputs)
    (learning_rate : ℝ)
    (query_features : Weights) :
    let prediction :=
      inner ℝ query_features
        (TAKE_GRADIENT_STEP predict labels learning_rate 0)
    let kernel_weighted_labels :=
      learning_rate * inner ℝ (predict query_features) labels
    prediction = kernel_weighted_labels := by
```

*Read aloud:* the prediction is the learning rate times the overlap of the new input with each
example, times its label, summed.

*Why it is true.* From zero weights the step adds `learning_rate × transpose × labels` to the
weights. Take the inner product with the new input's features.

The figure of Theorem 13 shows this case too. **Measured:** the largest gap was 1.7e-16, and
starting from non-zero weights instead broke the formula by a median of 0.64.

> **Key takeaway.** The overlap used as the score is the [kernel](../../connection-to-the-shape-of-a-network/kernel-trick/README.md).

### 6.3 Theorem 15: further layers read the errors

**In plain words.** A further step changes the prediction by the same head, with each
example's value now the error still left on it (**proved**).

**Rests on 1 theorem of the repository:** `gradient_step_moves_a_prediction_through_the_kernel`.

```lean
theorem further_gradient_step_is_a_head_that_reads_the_errors
    (predict : Weights →L[ℝ] ExampleScores Examples)
    (labels : ExampleScores Examples)
    (learning_rate : ℝ)
    (weights : Weights)
    (query_features : Weights) :
    let new_prediction :=
      inner ℝ query_features
        (TAKE_GRADIENT_STEP predict labels learning_rate weights)
    let old_prediction := inner ℝ query_features weights
    let head_output :=
      learning_rate * ATTEND_LINEARLY (predict query_features) fun i =>
        GET_RESIDUAL (predict : Weights →ₗ[ℝ] ExampleScores Examples)
          labels weights i
    new_prediction = old_prediction + head_output := by
```

*Read aloud:* new prediction equals old prediction plus a head that reads the residuals.

*Why it is true.* A gradient step from any weights adds `learning_rate × transpose × errors`.
Take the inner product with the query's features.

![Prediction at a new input over 30 layers: the dots of gradient descent and the line of a stack of heads that read errors coincide, settling from about -0.34 to -0.68.](stacked-heads-follow-gradient-descent.png)

*Measured: 30 stacked heads against 30 gradient steps, largest gap 7.8e-16. The control, a head
reading the labels instead of the errors, was off by a median of 0.75.*

> **Key takeaway.** A stack of such heads can run gradient descent on its prompt, one step per layer.

A stack does this without changing any of its own weights (**argued** from Theorem 15: the
errors at the examples are themselves outputs of the same head, with each example as the
query). This is the simplest account of **in-context learning** (**recollected**: von Oswald
and others 2023 [@vonoswald2023transformers]).

**Does training find it?** One head with a trained query matrix and key matrix, trained on
fresh linear-regression prompts (5 input numbers, 20 examples), learned
`key.T @ query = 0.0384 × identity` almost exactly: cosine with the identity 0.99997
(**measured**, one seed, 4,000 Adam steps on the CPU). The best single step by calculation is
`1 / (20 + 5 + 1) = 0.0385`. The control, labels unrelated to the inputs, gave a product 0.0084
times as long. This is one linear head on the easiest task there is, not a transformer.

**The calculation is a theorem.** Let the `n` examples have `d` input numbers each, drawn
independently with mean 0, variance 1 and fourth moment 3 (the standard bell curve), let the
labels be a linear function of the inputs with no noise, and let the query and the weights of
that function have independent entries with mean 0 and variance 1. Then no rate has a lower
mean squared error than `1 / (n + d + 1)`:

```lean
theorem no_rate_of_a_linear_head_beats_one_over_examples_plus_width_plus_one
    (standard : IS_STANDARD_DRAW law) (examples width : ℕ) (rate : ℝ) :
    let best_rate : ℝ := 1 / (examples + width + 1)
    GET_HEAD_ERROR law examples width best_rate
        = width * (width + 1) / (examples + width + 1)
      ∧ GET_HEAD_ERROR law examples width best_rate
        ≤ GET_HEAD_ERROR law examples width rate := by
```

*Read aloud:* the mean squared error of the head at rate `1 / (n + d + 1)` is
`d (d + 1) / (n + d + 1)`, and no other rate does better.

**Why it is true.** The error of the head is `query · (rate × S − 1) weights`, where `S` adds up
`input × input` over the examples. Averaged over everything it is
`rate² × n d (n + d + 1) − 2 × rate × n d + d`, a parabola in the rate
(`the_mean_error_of_a_linear_head_is_a_parabola_in_its_rate`), lowest at `1 / (n + d + 1)`.
The theorem is about one rate, the same in every direction. It does not show that training
finds it, nor that no other 5 by 5 matrix does better.

![Two 5 by 5 heat maps of key transposed times query. Trained on linear prompts: 0.038 or 0.039 on the diagonal and zero elsewhere. Control with unrelated labels: zero everywhere.](trained-head-finds-the-gradient-step.png)

**With the softmax kept,** the head is a weighted average of the labels of the examples most
like the query. Statisticians call that **kernel smoothing** (**recollected**: Nadaraya 1964,
Watson 1964).

### 6.4 Theorem 16: the whole stack is gradient descent from zero

**In plain words.** Add up the outputs of `L` linear heads, the head of each layer reading the
errors that the layers before it left. The sum is the prediction of `L` steps of gradient
descent from zero weights (**proved**).

**Rests on 2 theorems of the repository:** `further_gradient_step_is_a_head_that_reads_the_errors`, `gradient_step_moves_a_prediction_through_the_kernel`.

```lean
theorem a_stack_of_linear_heads_is_gradient_descent_from_zero
    (predict : Weights →L[ℝ] ExampleScores Examples)
    (labels : ExampleScores Examples)
    (learning_rate : ℝ)
    (query_features : Weights)
    (layer_count : ℕ) :
    let weights_after := fun step_count : ℕ =>
      (TAKE_GRADIENT_STEP predict labels learning_rate)^[step_count] 0
    let prediction    := inner ℝ query_features (weights_after layer_count)
    let head_output   := fun layer : ℕ =>
      learning_rate * ATTEND_LINEARLY (predict query_features) fun i =>
        GET_RESIDUAL (predict : Weights →ₗ[ℝ] ExampleScores Examples)
          labels (weights_after layer) i
    prediction = ∑ layer ∈ Finset.range layer_count, head_output layer := by
```

*Read aloud:* the prediction after `layer_count` steps is the sum of the outputs of
`layer_count` heads.

*Why it is true.* Induction on the number of layers. With no layers both are zero. One more
step adds, by Theorem 15, the output of one more head that reads the current errors.

![Two panels over 30 layers. Left: what each layer's head outputs, alternating in sign and shrinking. Right: the running sum of the heads lies exactly on the dots of gradient descent and settles near 0.24; a control, heads that read the labels, climbs out of the frame.](head-outputs-add-up-to-gradient-descent.png)

*Measured on 100 random prompts, 30 layers, the descent taken by autograd: the largest gap was
7.1e-15. The control, heads that read the labels instead of the errors, was off by a median of
6.4 after 30 layers. The errors in this check are computed from the descent's weights, as the
theorem states them.*

> **Key takeaway.** Depth in such a stack is the number of gradient steps.

## 7. Layers that must pick

Some layers have to pick: round a number, or take the top score. A pick is a step, and a step
is the limit of a squiggle: all its slope is at the jump.

### 7.1 Theorem 17: a cold softmax picks the top score

**In plain words.** A softmax at a low **temperature** divides the scores by a small number.
If the top score leads every other by at least `gap`, its share falls short of one by at most
`(n − 1) × exp(−gap / temperature)` (**proved**).

**Rests on 2 theorems of the repository:** `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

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

*Read aloud:* what the top score misses shrinks exponentially as the temperature falls.

*Why it is true.* What the top score misses is what the others hold. Each other share is at
most `exp(−gap / temperature)`, and there are `n − 1` of them.

![Share the top score misses against temperature, on log scales, for five choices with lead 0.5. The measured curve falls steeply at low temperature and stays below the dashed proved bound everywhere.](cold-softmax-picks.png)

*Measured over 10,000 draws: the miss was never above the bound (largest ratio 1.000, to
rounding). The control, claiming twice the true lead, broke it. From the
formula, the lead that guarantees a miss of 1% at temperature 1 is 6.8 for 10 choices, 9.2 for
100, 11.5 for 1,000 and 16.1 for 100,000.*

> **Key takeaway.** To pick one of `n` with all but `miss` of the share, a lead of `ln((n − 1) / miss)` is enough.

Dividing the scores by the temperature multiplies their slope by one over it
([The slope of a network](../../connection-to-the-shape-of-a-network/network-slope/README.md)), so the nearer to a
pick, the steeper. That is the trade in Gumbel-softmax. The Gumbel noise, which makes the pick
a random draw from the softmax, is not shown. There is more in the chapter
[Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md).

### 7.2 Theorem 18: the lead that a pick needs

**In plain words.** If the top score leads every other by at least
`temperature × ln((choice_count − 1) / allowed_miss)`, its share is at least
`1 − allowed_miss` (**proved**).

**Rests on 3 theorems of the repository:** `cold_softmax_picks_the_top_score`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem a_lead_of_temperature_times_a_log_gives_the_top_score_all_but_the_miss
    [DecidableEq Choices] [Nonempty Choices]
    {scores : Choices → ℝ}
    {top : Choices}
    {temperature allowed_miss : ℝ}
    (temperature_pos : 0 < temperature)
    (allowed_miss_pos : 0 < allowed_miss)
    (at_least_two_choices : 2 ≤ Fintype.card Choices)
    (top_leads : ∀ j, j ≠ top →
      scores j
        + temperature * log ((Fintype.card Choices - 1) / allowed_miss)
        ≤ scores top) :
    let cold_scores := fun j => scores j / temperature
    let top_share   := APPLY_SOFTMAX cold_scores top
    1 - allowed_miss ≤ top_share := by
```

*Read aloud:* a lead of temperature times the log of rivals over allowed miss gives the top
score all but the miss.

*Why it is true.* It is Theorem 17 solved for the lead: put this lead into the bound and the
bound equals `allowed_miss`.

![Share the top score misses against the number of choices, from 3 to 100,000, on log scales. With the lead of the theorem the line stays just under the allowed 0.01; with half that lead it rises towards 1.](the-lead-that-a-pick-needs.png)

*Measured over 10,000 draws (2 to 1,000 choices, miss from 0.0001 to 0.8) with every rival
exactly at the lead: the top share was never below `1 − miss`, and the true miss was
`miss / (1 + miss)` to within 4e-15, so the lead is close to the smallest that works in the
worst case. The control, half the lead, fell short in every draw with more than two choices.*

> **Key takeaway.** The lead grows with the logarithm of the number of choices and of one over the miss.

### 7.3 Theorem 19: Hopfield recall is the ideal denoiser

**In plain words.** A modern Hopfield network stores patterns and updates its state to an
attention-weighted average of them, scored by overlap with the state. For patterns and a state
of length one, that update is the **ideal denoiser** of
[Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)
(**proved**).

**Rests on 3 theorems of the repository:** `softmax_of_cosine_equals_softmax_of_distance_for_unit_vectors`, `softmax_ignores_a_constant_added_to_every_score`, `overlap_of_unit_vectors_equals_one_minus_half_squared_distance`.

```lean
theorem hopfield_recall_equals_ideal_denoiser
    {query : Space}
    {keys : Choices → Space}
    (query_is_unit : ‖query‖ = 1)
    (keys_are_unit : ∀ i, ‖keys i‖ = 1)
    {temperature : ℝ}
    (temperature_nonneg : 0 ≤ temperature) :
    let recollected :=
      ATTEND (fun i => inner ℝ query (keys i) / temperature) keys
    let denoised := DENOISE_IDEALLY (√temperature) keys query
    recollected = denoised := by
```

*Read aloud:* recall with temperature `T` is denoising at noise level `√T`.

*Why it is true.* The squared distance to a key is `‖query‖² + ‖key‖² − 2 × overlap`. The first
two are the same for every key, and a softmax does not see a constant added to every score.

So recall is denoising: patterns nearer to the state get larger shares (**argued** from the
formula), and the state never leaves the region the patterns span (Theorem 8). The classic
network of 1982, with its energy that only falls, is not shown. The left panel of the figure
under Theorem 20 plots recall against the denoiser for keys of length one.

> **Key takeaway.** Looking up stored patterns by attention is the same calculation as removing noise from the state.

### 7.4 Theorem 20: the state may have any length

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

*In plain words:* it is enough that the stored patterns all have the same length; the state can
have any length (**proved**).

*Read aloud:* with keys of equal length, recall and denoising are the same.

*Why it is true.* The key's length is still the same for every key, and the state's length does
not depend on the key at all.

![Three scatter plots of Hopfield recall against the ideal denoiser: with unit keys and with keys of length 2.5 every dot is on the diagonal; with keys of mixed lengths the dots scatter around it.](hopfield-recall-equals-denoiser.png)

*Measured over 1,000 draws each: the largest gap was 7.5e-16 (unit) and 7.9e-15 (length 2.5).
The control, keys of mixed lengths, was off by a median of 0.20.*

> **Key takeaway.** If your keys all have one length (cosine or normalised keys), a softmax over overlaps is a softmax over distances.

### 7.5 Theorems 21 to 23: a hard step and the straight-through trick

**In plain words.** A hard step has slope zero away from its jump, so no gradient comes back
through it to the right of the jump; the left side works the same way (**argued**). Write `(hard - soft).detach() + soft`, where `soft` is a gentle stand-in and
`detach` means "treat as a fixed number". Forward, this is the hard step. Backward, it has the
slope of the stand-in (the slope to the right of the jump, the forward value and the backward
slope are **proved**).

**Each rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem hard_step_sends_no_gradient_back
    {point : ℝ}
    (point_pos : 0 < point) :
    let step : RealFunction := fun input => if 0 ≤ input then 1 else 0  -- jumps from 0 to 1 at the origin
    let slope : ℝ := 0
    HasDerivAt step slope point := by
```

*Read aloud:* right of the jump the step has derivative zero.

*Why it is true.* Near any point right of the jump the step is the constant one.

```lean
theorem straight_through_forward_is_the_hard_step
    (hard soft : RealFunction)
    (anchor : ℝ) :
    let forward    := APPLY_STRAIGHT_THROUGH hard soft anchor anchor
    let hard_value := hard anchor
    forward = hard_value := by
```

*Read aloud:* at the point it is evaluated, the trick gives the hard value.

*Why it is true.* `hard − soft + soft = hard`.

```lean
theorem straight_through_backward_has_the_stand_in_slope
    (hard : RealFunction)
    {soft : RealFunction}
    {slope anchor : ℝ}
    (soft_has_slope : HasDerivAt soft slope anchor) :
    let through := APPLY_STRAIGHT_THROUGH hard soft anchor
    HasDerivAt through slope anchor := by
```

*Read aloud:* the trick has the derivative of the stand-in.

*Why it is true.* It is the stand-in plus a fixed number, and a fixed number has slope zero.

![Two panels. Forward: the hard step jumps from 0 to 1 and the stand-in is a smooth S curve. Backward: the slope of the hard step is zero away from the jump, and the straight-through slope is a bell with height 0.25.](straight-through-value-and-slope.png)

*Measured with torch: the step's difference quotient was exactly 0 at 1,000 points (sigmoid:
at least 0.045). The trick matched the hard value and the stand-in's gradient exactly; the
stand-in alone missed the value by a median of 0.19.*

> **Key takeaway.** Straight-through keeps the value of the step and borrows the slope of the stand-in. That gradient is not the gradient of the hard step, which is zero away from the jump.

## 8. How steep a head can be

A head's output stays among its values (Theorem 7). How fast it moves as the query moves is a
different question. Here the score of token `i` is `score_size × key_i × query`, with one query
number.

### 8.1 Theorem 24: the slope is at most a quarter of the ranges, times the score size

**In plain words.** The slope of the head's output against the query is at most
`score_size × key_range × value_range / 4` in size (**proved**). The statement's `slope` is
`score_size` times the covariance, which Theorem 25 shows to be the derivative.

**Rests on 5 theorems of the repository:** `covariance_of_two_bounded_lists_is_at_most_a_quarter_of_the_ranges`, `the_smaller_of_two_crossed_products_is_at_most_a_quarter`, `softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one`, `sum_of_exponentials_is_greater_than_zero`.

```lean
theorem slope_of_a_head_is_at_most_score_size_times_a_quarter_of_the_ranges
    {keys values : Tokens → ℝ}
    {key_lower key_upper value_lower value_upper : ℝ}
    (keys_above_lower : ∀ i, key_lower ≤ keys i)
    (keys_below_upper : ∀ i, keys i ≤ key_upper)
    (values_above_lower : ∀ i, value_lower ≤ values i)
    (values_below_upper : ∀ i, values i ≤ value_upper)
    (score_size query : ℝ) :
    let shares      := APPLY_SOFTMAX fun i => score_size * keys i * query
    let slope       := score_size * GET_WEIGHTED_COVARIANCE shares keys values
    let key_range   := key_upper - key_lower
    let value_range := value_upper - value_lower
    |slope| ≤ |score_size| * (key_range * value_range / 4) := by
```

*Read aloud:* the slope is at most the score size times a quarter of the key range times the
value range.

*Why it is true.* The shares are positive and add to one (Theorem 9). A covariance of two
bounded lists under such shares is at most a quarter of the product of their ranges
(`covariance_of_two_bounded_lists_is_at_most_a_quarter_of_the_ranges`). That lemma bounds the
covariance by two crossed products of the distances of the two averages from their ends, and
`the_smaller_of_two_crossed_products_is_at_most_a_quarter` finishes it. The right panel of the
figure under Theorem 25 shows the steepest slope found staying under this bound.

> **Key takeaway.** The ceiling on a head's slope is set by three numbers you can log: the score size, the key range and the value range.

### 8.2 Theorem 25: the slope is a covariance

**In plain words.** The slope of the head in the query is `score_size` times the covariance of
the keys and the values under the head's shares (**proved**).

**Rests on no other theorem of the repository**, only on Mathlib.

```lean
theorem slope_of_a_head_is_the_score_size_times_a_covariance
    (keys values : Tokens → ℝ)
    (score_size query : ℝ) :
    let head_output := fun any_query : ℝ =>
      ATTEND (fun i => score_size * keys i * any_query) values
    let shares := APPLY_SOFTMAX fun i => score_size * keys i * query
    let slope  := score_size * GET_WEIGHTED_COVARIANCE shares keys values
    HasDerivAt head_output slope query := by
```

*Read aloud:* the derivative of the head in its query is the score size times the covariance of
keys and values.

*Why it is true.* The output is one sum of exponentials over another. Differentiate the ratio;
what comes out is the average of key times value minus the product of the two averages.

![Two panels. Left: the measured slope of 200 heads against score size times covariance for sizes 1, 5, 20 and 100, every dot on the diagonal. Right: the steepest slope found against score size on log scales, rising with the size and staying under the dashed bound.](slope-is-a-covariance-under-the-bound.png)

*Measured: a central difference matched `size × covariance` to within 1.5e-9 times the size,
over 200 heads, 50 queries and four sizes. The control, the covariance without the factor
`size`, was off by a median of 80, 95 and 99 per cent at sizes 5, 20 and 100. The slope was
never above the bound (largest ratio 0.9999999); two tokens with keys and values −1 and 1 at
query 0 reach it (ratio 1.000), and an eighth in place of the quarter is broken there.*

> **Key takeaway.** A head can be as steep as its score size and its ranges allow, and no steeper.

## 9. What to do with it

For someone who trains transformers. The toy models here are small, so treat the measured
numbers as illustrations.

1. **Do not expect depth of attention alone to keep tokens different.** It cannot spread them
   (**proved**) and with bounded logits it merges them geometrically (**proved**, for number-valued tokens). Something
   else must put differences back.
2. **A plain average-style skip is not enough on its own.** With each layer
   `(tokens + attention(tokens)) / 2` and values equal to the tokens, the spread was 0.0011 after
   10 layers, against 0 without the skip, and 1e-6 after 20 (**measured**, median of 50 draws).
   It slows the merging and does not stop it: for number-valued tokens and bounded scores this is
   **proved** (Theorem 5). Residual stacks keep tokens apart if the branch
   has slope below one
   (**proved**: `with_a_skip_the_gap_is_at_least_the_kept_share_to_the_depth`, in
   [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean)),
   but attention with values equal to the tokens does not meet this: on merged tokens it is the
   identity (**proved**: Theorem 10), with slope one (**argued**). What a value matrix and a
   feed-forward layer do here is **open**. Log the spread of the token vectors by layer.

![Spread over its start against layers on a log scale. Attention alone falls to zero within about five layers; with a skip and halving it falls steadily and reaches rounding level near layer 55.](a-skip-slows-merging.png)

3. **Log the largest logit of each head.** It bounds how much a head can ignore
   (**proved**: Theorem 2) and how fast a stack of such heads is at least bound to merge
   (**proved**: Theorem 1). A small one means the head is close to a plain average
   (**argued**). A large one permits sharp selection but does not show it (**measured**, the
   scores of size 50 above).
4. **If a head must select one of many tokens, give its logits room.** A lead of
   `temperature × ln((n − 1) / miss)` is enough (**proved**: Theorem 18). If you clip logits or normalise
   queries and keys, check the cap against your context length: two logits within `±B` differ by
   at most `2B` (**argued**).
5. **Do not ask a softmax head to extrapolate.** Its output lies among its values (**proved**:
   Theorem 7). On the linear prompts above, 9.5% of true answers lay outside the range of the 20
   labels in the prompt, with a median overshoot of 0.67 (**measured**). Another layer has to
   produce those.
6. **In-context learning: put the prompt's features on equal footing.** If layers act as
   gradient steps, a direction of the examples with small strength needs many more of them.
   With strengths 16 and 1, one percent of the error was reached after 44 and 735 layers, a ratio
   of 16.7 (from the formula: the stack of heads of Theorem 15 iterated, nothing fitted). That trained transformers behave
   like this is **argued**. That the stack of heads is
   gradient descent is **proved** (Theorem 16).

![Error left against layers on a log scale for two directions: the direction of strength 16 falls through the 1% line at 44 layers, the direction of strength 1 only at 735.](weak-directions-need-more-layers.png)

7. **Rounding and top-1 layers: use straight-through, and remember what it is.** The gradient is
   the stand-in's (**proved**: Theorem 23), so test that the stand-in's slope is not zero where
   your inputs are (**argued**).
8. **To know how sharply a head can react to its query, look at the score size and the ranges.**
   The slope is at most `score_size × key_range × value_range / 4` (**proved**: Theorem 24, one
   query number). Raising the score size or lowering the temperature raises that ceiling.

## 10. How this meets the squiggly line

The squiggly line theorem says a line gets near its data by being steep. Three statements about
attention belong next to it.

**A head cannot leave the range of its values** (**proved**). So in the height of the curve it
adds nothing that was not in its values.

**A head can still be steep in its query** (**proved**: Theorems 24 and 25). An earlier version of this page said
that an average is never steeper than what it averages, so attention cannot supply the slope.
That holds for fixed shares; it is **false** for shares that depend on the query. The slope is `score_size` times a covariance, so it is not zero in general and its ceiling grows
with the score size. With one
query number, 6 fixed tokens and the score `size × key × query`, the median over 200 heads of
the steepest slope was 0.58 at size 5 and 11.6 at size 100, a factor of 20, while the output
stayed among the values.

![Left: one head's output against its query for score sizes 1, 5 and 100; the largest size makes a near jump but never leaves the range of the values. Right: the median steepest slope grows in proportion to the score size on log scales.](a-head-can-be-steep.png)

**It cannot squiggle without limit, though.** With one query number and `n` tokens, the output
equals a level only where a sum of `n` exponentials of the query is zero, and such a sum has at
most `n − 1` zeros (Descartes' rule of signs for exponential sums). So a head whose score is
`steepness × query + offset` crosses a level at most `n − 1` times:

```lean
theorem a_one_head_layer_crosses_a_level_fewer_times_than_it_has_tokens
    {Tokens : Type*} [Fintype Tokens] [Nonempty Tokens]
    (steepness offset values : Tokens → ℝ)
    (level : ℝ)
    (the_output_is_not_the_level_everywhere :
      ∃ query : ℝ, ATTEND (fun i => steepness i * query + offset i) values ≠ level)
    (crossings : Finset ℝ)
    (each_gives_the_level :
      ∀ query ∈ crossings, ATTEND (fun i => steepness i * query + offset i) values = level) :
    crossings.card < Fintype.card Tokens := by
```

*Read aloud:* unless the output equals the level for every query, fewer queries than there are
tokens give the level.

**Why it is true.** Divide the sum by one of its exponentials and take the derivative: one term
is gone, and between two zeros of the sum there is a zero of the derivative. By induction the
zeros are fewer than the terms (`a_sum_of_exponentials_has_fewer_zeros_than_terms`).

Over 2,000 random heads with 6 tokens no output crossed a level more than 4
times; scores that are waves of the query gave 22 (**measured**). So many squiggles need many
tokens, or other layers, such as the ReLU folds of
[`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean)
(**proved** there: `tent_layers_zigzag_on_the_grid`).

**Depth and travel.** If each layer is one step of training on the prompt, then the number of
layers is the number of steps, and how well the prompt can be fitted depends on the travel to
its nearest fit. Examples along weak directions of the kernel need more layers (**argued**;
that gradient descent learns strong directions first is **proved**, `strong_directions_first`,
on the page [Double descent, as the travel peak](../../connection-to-double-descent/double-descent-as-the-travel-peak/README.md)).

**Audit (8 Dec 2026). Tools only.** The Lean statements of this page are about a simplified
model, and none of them has a slope limit, a nearest distance, a squeeze or the travel in it.
The page shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

*Note.* Theorems 24 and 25 and the crossing theorem of this section do bound how steep and how
squiggly one head can be, in its query. The audit's finding is about the statements on merging,
ranges and training; these three have not been audited.

## What is not shown

- **That trained transformers do this.** The proofs show a head *can* be one gradient step.
  That training finds such heads is reported for linear attention (**recollected**: von Oswald
  and others 2023 [@vonoswald2023transformers]; Zhang, Frei and Bartlett 2023 [@zhang2023trained]). The one-head
  run of Section 6 is the simplest case only.
- **In-context learning with the softmax kept.** **Open** here.
- **How fast the tokens merge, for vector tokens, with value matrices and with skips.** The rate
  is proved for number-valued tokens, for attention alone and with the halved skip.
- **That a skip or a feed-forward layer keeps the tokens of a real transformer apart.**
  **Open** here.
- **That training finds the step `1 / (examples + width + 1)`.** It is proved to be the best
  single rate (Section 6), and measured that a trained head comes within 0.0001 of it. That it
  is the best of all 5 by 5 matrices `keyᵀ query`, and that gradient training reaches it, are not
  proved: the first needs the mean of `S A S` for a general matrix `A`, the second an argument
  about the descent on the two matrices together.
- **The slope of a head with vector queries** and trained query and key matrices. Theorems 24
  and 25 are for one query number.
- **A whole transformer.** Several heads and the feed-forward layers are not modelled together
  with attention. Parts are on other pages:
  [position embeddings](../../connection-to-the-shape-of-a-network/position-embeddings/README.md),
  [symmetries of the weights](../../connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md)
  and [skips and normalisation](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md).
- **Gumbel noise and the classic Hopfield network.**

## Run it yourself

[`attention_one_step.ipynb`](attention_one_step.ipynb) has one check for each theorem, with a
control that must fail, and eight hypotheses, all predicted in
[`PREDICTIONS-attention-one-step.md`](PREDICTIONS-attention-one-step.md) before the first run.
All 20 checks passed and all 20 controls failed as said; all eight hypotheses held (H7 was that
the old sentence about slope is false). A second set, P1 to P5, checks the theorems of `AttentionHeads.lean`, predicted in
[`PREDICTIONS-attention-one-step-proved-theorems.md`](PREDICTIONS-attention-one-step-proved-theorems.md):
all five passed and their controls failed as said. Some of this is true by construction and is
not evidence: C1 and C4 to C6 (the code's softmax divides by its own sum), C15 and C16
(arithmetic), P2 (its scores are built at the lead, so the share is a closed formula), and H4
(a calculation). So are the controls of C9, C17 (zeros written by hand), P4 (the gap is
`1 − 1/size`) and P5 (twice the two-token ratio). One seed. It runs on a CPU in about a minute. These are
measurements, not proofs.

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-attention/attention-one-step-of-training/attention_one_step.ipynb
```

## Check yourself

1. Tokens carry the values 1 and 3. Can a head output 3.5?
2. Every score is at most 1 in size. By what factor, at most, does one layer shrink the spread?
3. A model linear in its weights has one example with overlap 4 with a new input, and label 2.
   The learning rate is 0.5. What does one gradient step from zero weights predict?
4. A head must give one token of 101 at least 99% of the share. What lead in score is enough at
   temperature 1?
5. Does `(hard - soft).detach() + soft` give the gradient of the hard step?
6. With a halved skip and scores at most 1 in size, what factor does one layer keep, at most?
7. Two linear heads in a stack read the labels, then the errors left. What is their sum?
8. What lead gives one of 11 choices all but 0.1 of the share at temperature 2?
9. Keys lie in [0, 2], values in [0, 1], and the score size is 10. How steep can the head be?

**Answers.** (1) No: by Theorem 7 the output lies between 1 and 3. (2) `1 − exp(−2)`, about
0.865 (Theorem 4). (3) `0.5 × 4 × 2 = 4` (Theorem 13). (4) `ln(100 / 0.01) = ln(10,000)`, about
9.2 (Theorem 18). (5) No. The hard step's gradient is zero (Theorem 21). The trick gives the
stand-in's (Theorem 23). (6) `1 − exp(−2) / 2`, about 0.932 (Theorem 5). (7) The
prediction after two gradient steps from zero weights (Theorem 16). (8) `2 × ln(10 / 0.1) =
2 × ln(100)`, about 9.2 (Theorem 18). (9) At most `10 × 2 × 1 / 4 = 5` (Theorem 24).

## Key takeaways

- **Depth.** With bounded scores, attention alone merges its tokens geometrically (Theorems 1 to 4), and a halved skip only slows this (Theorem 5).
- **Range.** A head's output stays among its values, at any depth (Theorems 6 to 8).
- **Start.** With equal scores a head is a plain average (Theorems 9 to 12).
- **Learning.** Without the softmax, a head is a gradient step, and further heads are further steps (Theorems 13 to 16).
- **Picking.** A lead of `ln((n − 1) / miss)` picks the top score (Theorems 17 and 18); Hopfield recall is denoising (Theorems 19 and 20); straight-through borrows a slope (Theorems 21 to 23).
- **Steepness.** A head's slope in its query is its score size times a covariance, at most a quarter of the ranges times the score size (Theorems 24 and 25).

## Our contributions

Nothing here is a new result: this page restates known facts on attention, softmax and in-context
learning, with Lean proofs written for this book.

- **New proof in Lean.** A stack of linear attention heads that read the remaining errors is
  gradient descent from zero weights, and the slope of a softmax head in a one-number query is the
  score size times a covariance; the proofs checked by Lean
  (`a_stack_of_linear_heads_is_gradient_descent_from_zero`,
  `slope_of_a_head_is_the_score_size_times_a_covariance`) were written for this book. **proved**.
- **New measurement.** One head with trained query and key matrices, trained on linear regression
  prompts with 5 inputs and 20 examples, learned 0.0384 times the identity, against a best single
  step of 0.0385 (one seed, a linear head). **measured**.
- **New proof in Lean.** A one-head layer with one query number crosses a level fewer times than it
  has tokens, and no rate of a linear head beats `1 / (examples + width + 1)` on linear regression
  prompts with standard inputs; the proofs checked by Lean
  (`a_one_head_layer_crosses_a_level_fewer_times_than_it_has_tokens`,
  `no_rate_of_a_linear_head_beats_one_over_examples_plus_width_plus_one`) were written for this
  book. **proved**.
- **Known.** Attention as a weighted average that merges tokens with depth, related to Markov chain
  mixing (Vaswani and others 2017; Dong, Cordonnier and Loukas 2021).
- **Known.** In-context learning as gradient descent, and softmax attention as kernel smoothing
  (von Oswald and others 2023 [@vonoswald2023transformers]; Nadaraya 1964; Watson 1964).
- **Known.** Modern Hopfield recall as a denoiser, the straight-through estimator, and the softmax
  gradient as a covariance.

## Bibliography

- [@vaswani2017attention]
- [@dong2021attention]
- [@vonoswald2023transformers]
- [@zhang2023trained]
