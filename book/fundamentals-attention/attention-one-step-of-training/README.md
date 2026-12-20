# Attention: a weighted average, and one step of training

**Proofs:** [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), [`MarkovChains.lean`](MarkovChains.lean), [`Attention.lean`](../attention/Attention.lean), [`AttentionRate.lean`](../attention/AttentionRate.lean), [`HardChoices.lean`](HardChoices.lean), [`SkipAndNorm.lean`](../../fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean), [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean).

Notes from 12 Nov 2026. Written before the proofs, then updated once they were
done. Each statement is marked **proved** (in
[`book/fundamentals-attention/attention/Attention.lean`](../attention/Attention.lean) unless another file is named),
**argued**, **recollected**, or **open**.

## The idea

A transformer is built from attention heads. One head does three things for
each query.

- **Score.** Give every token a score against the query.
- **Share.** Turn the scores into shares with a softmax. The shares are
  positive and add up to one (**proved**: `softmax_share_is_greater_than_zero`, `softmax_shares_add_to_one` in
  [`CrossEntropy.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/perceptron/CrossEntropy.lean)).
- **Average.** Return the tokens' values, averaged with those shares.

Two things can be said about this with the tools already here. Attention on
its own cannot make anything squigglier. And one head, read the right way, is
one step of training.

## Attention is an average

A weighted average of some values lies among them. So if every value sits
inside a region with no dents, the output sits inside it too (**proved**:
`attention_stays_inside_a_region_with_no_dents`, `attention_output_lies_among_the_values`).

Three consequences.

- **Merged stays merged.** If every token carries the same value, every query
  gets that value back, whatever the scores (**proved**: `attention_keeps_merged_tokens_merged`).
  This is the rule of [`MarkovChains.lean`](MarkovChains.lean) again.
- **At the start it is the plain average.** With equal scores every token
  gets the same share (**proved**: `equal_scores_give_equal_shares`, `attention_with_equal_scores_is_the_plain_average`).
  A fresh head with scores near zero is close to this.
- **Depth does not help.** Stack any number of attention layers, with scores
  that may depend on the tokens in any way. Every token stays inside any
  dent-free region that held all the tokens at the start (**proved**:
  `attention_alone_never_spreads_the_tokens`).

The shares in one layer form a table with positive rows that each add up to
one. That is the table of a Markov chain on the tokens (**argued**: it is the
definition). An attention layer is one step of that chain, and chains of this
kind pull their states together. A transformer made of attention alone is
known to lose the differences between its tokens very fast with depth
(**recollected**: Dong, Cordonnier and Loukas 2021 [@dong2021attention]).

## How fast the tokens merge

Notes from 13 Nov 2026. Proofs in
[`book/fundamentals-attention/attention/AttentionRate.lean`](../attention/AttentionRate.lean). The tokens
here are numbers: read them as one coordinate of the tokens, or as any one
read-out of them.

"Cannot spread" has a rate when the scores are bounded.

- **Every token gets a share.** If every score is at most `B` in size, every
  share of the softmax is at least `exp(-2B) / n`, for `n` tokens
  (**proved**: `every_token_gets_a_share`).
- **Two queries agree on that much.** Two averages whose weights all sit
  above a floor `m` differ by at most `1 - n * m` times the range of the
  values (**proved**: `two_weighted_averages_differ_by_at_most_the_spread`). The floor is the part of
  the two averages that is the same.
- **One layer shrinks the spread.** With the floor `exp(-2B) / n`, two
  queries give answers that differ by at most `1 - exp(-2B)` times the range
  of the values (**proved**: `one_attention_layer_shrinks_the_spread`).
- **Depth merges at a geometric rate.** After `L` layers of attention alone,
  any two tokens differ by at most `(1 - exp(-2B))^L` times the range they
  started in (**proved**: `depth_merges_the_tokens_at_a_geometric_rate`).

So attention alone loses the differences between its tokens geometrically
in depth. The rate depends only on how large the scores are allowed to be.
Sharp attention (large scores) merges slowly; flat attention merges at once.

## Attention is one step of training

Take a model linear in its weights, starting from zero. Give it some examples
and one step of gradient descent. Its prediction at a new input is

```
step size × Σ (overlap of example i with the new input) × (label of example i)
```

(**proved**: `one_gradient_step_from_zero_weights`.) Now read that as an attention head.
The tokens are the examples. The score of a token is its overlap with the
query. Its value is its label. Leave out the softmax. Then the head's output
is that prediction (**proved**: `one_gradient_step_is_a_linear_attention_head`).

A second step does the same with one change: each example's value is the
error still left on it (**proved**: `further_gradient_step_is_a_head_that_reads_the_errors`).

So a stack of such heads can run gradient descent on the examples in its
prompt, one step per layer, without changing any of its own weights. This is
the simplest account of in-context learning (**recollected**: von Oswald et al.
2023 [@vonoswald2023transformers]). The overlap used as the score is the kernel of
`book/connection-to-the-shape-of-a-network/kernel-trick/README.md`.

With the softmax kept, the head is a weighted average of the labels of the
examples most like the query. Statisticians call that kernel smoothing
(**recollected**: Nadaraya 1964, Watson 1964).

## Hard choices: straight-through, a cold softmax, Hopfield recall

Notes from 14 Nov 2026. Proofs in
[`book/fundamentals-attention/attention-one-step-of-training/HardChoices.lean`](HardChoices.lean).

Some layers have to pick: round a number, or take the top score. A pick is
a step, and a step is the limit of a squiggle: all its slope is at the jump.

- **A hard step sends no gradient back.** Away from its jump the step
  function has slope zero (**proved**: `hard_step_sends_no_gradient_back`). Training
  by gradient cannot see through it.
- **The straight-through trick.** Write
  `(hard - soft).detach() + soft`, where `soft` is a gentle stand-in for the
  hard step and `detach` means "treat as a fixed number". Forward, this is
  the hard step (**proved**: `straight_through_forward_is_the_hard_step`). Backward, it has the
  slope of the stand-in (**proved**: `straight_through_backward_has_the_stand_in_slope`). The
  value of a step is kept and the slope of a line is borrowed.
- **A cold softmax picks.** A softmax at temperature `τ` is the usual
  stand-in for taking the top score. If the top score leads the rest by
  `gap`, its share is within `(n - 1) * exp(-gap / τ)` of one (**proved**:
  `cold_softmax_picks_the_top_score`). So as `τ` falls the softmax tends to the pick
  itself. Dividing the scores by `τ` multiplies their slope by `1 / τ`
  (`../../connection-to-the-shape-of-a-network/network-slope/README.md`), so the nearer to a pick, the steeper. That is the
  trade in Gumbel-softmax. The Gumbel noise, which makes the pick a random
  draw from the softmax, is not shown.
- **Hopfield recall.** A modern Hopfield network stores patterns and
  updates its state to an attention-weighted average of them, scored by
  overlap with the state. For patterns and a state of length one that
  update is the ideal denoiser of `averaging.md` (**proved**:
  `hopfield_recall_equals_ideal_denoiser`). Recall is denoising: the state moves toward the
  stored patterns nearest to it and never leaves the region they span. The
  classic network of 1982, with its energy that only falls, is not shown.

## How this meets the squiggly line

The theorem says a line gets near the data by being steep. An average is
never steeper than what it averages, so attention cannot supply the slope.
In a transformer the squiggle has to come from the other parts: the
feed-forward layers, which are the ReLU folds of [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), and the skip
connections, which keep the tokens apart ([`SkipAndNorm.lean`](../../fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean)).

The second half ties depth to travel. If each layer is one step of training
on the prompt, then the number of layers is the number of steps, and how well
the prompt can be fitted is set by the travel to its nearest fit. A prompt
whose examples lie along weak directions of the kernel needs more layers.
(**argued**)

## What is not shown

- **That trained transformers do this.** The proofs show a head *can* be one
  gradient step. That training finds such heads is reported for linear
  attention (**recollected**: von Oswald et al. 2023 [@vonoswald2023transformers]; Zhang, Frei and Bartlett
  2024 [@vonoswald2023transformers]) and is not shown here.
- **In-context learning with the softmax kept.** **open** here.
- **How fast the tokens merge, for vector tokens and with skips.** The rate
  is proved for number-valued tokens and attention alone. A skip connection
  or a feed-forward layer can put the differences back, and that is not
  modelled.
- **A whole transformer.** Several heads and the feed-forward layers are not
  modelled together with attention. The parts are in other notes: position
  signals in `book/connection-to-the-shape-of-a-network/position-embeddings/README.md`, normalisation in
  `book/connection-to-regularisation-losses-and-games/symmetries-of-the-weights/README.md`, and skips in `../../fundamentals-skips-and-normalisation/skip-and-norm/README.md`.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Bibliography

- [@dong2021attention]
- [@vonoswald2023transformers]

