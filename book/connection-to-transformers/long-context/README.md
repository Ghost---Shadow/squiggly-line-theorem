# Long context: the dropped share and the key-value cache

> **Why it matters.** What a dropped token costs and what a cache may keep are two facts about averages
> and layers that need no new model.
>
> **Where it fits.** A companion page to [Keeping what was
> computed](../keeping-what-was-computed/README.md). [Putting less in](../putting-less-in/README.md)
> follows.

Written on 2 Dec 2026. Every proof below is in
[`book/connection-to-transformers/attending-to-less/LongContext.lean`](../attending-to-less/LongContext.lean).
The items are B4, C1 and D1 of [the proposal of 1 Dec 2026](../../proposals/proposal-20261201.md).
Both results need no new model: one is a fact about averages, the other about which tokens a
layer reads.

Each statement is marked **proved** (in Lean, no `sorry`, only the three standard axioms),
**argued** (a reading of the result in words, not a theorem) or **open**.

## Dropped tokens (B4, D1)

### Dropping tokens moves the average by at most the dropped share times the range. **Proved.**

**Statement.** Take weights that are not negative and add to 1, and values that all lie in a
range from `lower_bound` to `upper_bound`. The average is `sum of weight * value`. Keep some of
the tokens, add up their weights (the kept share), and average their values with their own
weights divided by the kept share. The dropped share is the weight of the tokens left out. Then

    |average - kept_average| <= dropped_share * (upper_bound - lower_bound)

**Why.** The kept average is itself between the bounds, because it is an average. The kept part
of the full average is `kept_share * kept_average`, and the dropped weights add to `1 - kept_share`. So

    average - kept_average = sum over dropped tokens of weight * (value - kept_average)

Each `value - kept_average` has size at most the range, since both lie between the bounds. The
size of the sum is at most the sum of the sizes, which is at most `dropped_share * range`.

**What the Lean says exactly.** `Tokens` is any finite type. `weights` and `values` are functions
on it. The hypotheses are: every weight is at least 0, the weights add to 1, every value is
at least `lower_bound` and at most `upper_bound`, and the kept share is greater than 0 (so the
division is by something that is not zero). The conclusion is the inequality above, with
`kept` a `Finset` and the dropped tokens its complement. Nothing about softmax is used, so it
holds for any weights, and the weights need not come from scores at all.

**Lean:** `dropping_tokens_moves_the_average_by_at_most_the_dropped_share`.

### How this meets the squiggly line

- **B4, top-k and sparse attention.** The weights are the softmax of the scores, the tokens
  kept are the ones with the largest scores, and the values are the head's values. The
  statement is then the claim of B4: the head's output moves by at most the dropped share times
  the range of the values. **Proved**, as a statement about weights; that the weights *are* a
  softmax is the reading, **argued**, and the Lean does not mention softmax.
- **D1, retrieval.** The passages are the tokens and the retrieved ones are the kept set. The
  same bound says that reading only the retrieved passages differs from reading everything by at
  most the share of the passages left out. **Proved** for averages; that retrieval is attention
  at zero temperature is **argued** (the two lemmas in the proposal, `cold_softmax_picks_the_top_score`
  and the cosine lemma, are proved and are used for that reading, not here).
- **The squiggly line.** A squiggly model is one whose weights are spread over many tokens.
  The bound is then weak: with `n` tokens of nearly equal weight, dropping all but a few leaves
  a dropped share near 1. A model whose attention is concentrated has a small dropped share and
  loses little. That is the same trade as in the main theorem, between a smooth fit and a fit
  that reads many places, but the connection is **argued**, not proved.

### What is not shown

- The bound is for one head at one position. It says nothing about the effect through many
  layers, where the error of one layer is the input of the next.
- It is a worst case over values in the range. For particular values the error can be smaller.
  It is sharp for general weights (put the dropped weight on the bound that is furthest from the
  kept average). For softmax weights the notebook `book/connection-to-transformers/positions-that-carry-over/long_context.ipynb`
  **measured** it sharp too: with the worst-case values (the dropped tokens on the end of the range
  furthest from the kept average) every softmax weight vector tried reached the bound, ratio
  1.000000. That is measured, not proved in Lean. (Corrected 2 Dec 2026: this paragraph said it was open.)
- That the dropped share is small is not proved. `every_token_gets_a_share` gives only that
  each token has at least `exp(-2B) / n` of the weight, so with bounded scores the dropped
  share is not small unless few tokens are dropped or the scores are spread out. **Open** for
  real models.
- The kept average is renormalised. Keeping the kept weights without renormalising is a
  different operation and its error is not bounded by this statement.

## The key-value cache (C1)

### A causal layer reads no later position. **Defined.**

A layer takes a sequence (one value per position) and gives a sequence. It is **causal** when
two inputs that agree up to a position `last` give outputs that agree up to `last`. In Python:
`layer(x[:n + 1])[i] == layer(x)[i]` for every `i <= n`.

**Lean:** `IS_CAUSAL`, with `TokenSequence` for a sequence and `SequenceLayer` for a layer.

### One causal attention layer is causal. **Proved.**

**Statement.** One head at a position `i` averages the values of the tokens `0..i` with the
softmax of their scores (the exponentials divided by their sum). The score of a pair and the
value of a token may be any functions. A layer applies this head at every position. Such a layer is causal.

**Why.** The output at `i` is a function of the input at `i` and the inputs at positions up to
`i`, and nothing else. If two inputs agree up to `last` and `i <= last`, every input that this
sum reads is the same, so the sums are the same.

**What the Lean says exactly.** `Value` is any real vector space (here: an additive commutative
group with a real module structure). `score` is any function of two values to the reals;
`value` is any function of values to values. The softmax is written as `exp(score) / sum of
exp(score)`, with the sum over the positions `0..i` only. There is no assumption that the sum is
positive; it is, because `exp` is, and the proof does not need it, since both sides use the same
sum. One head only: several heads, a mixing matrix at the end, and the residual and the
feed-forward block are not in this statement. They are covered by the next one, which takes any
layer that is known to be causal.

**Lean:** `causal_attention_layer_is_causal`, with `ATTEND_CAUSALLY` and `APPLY_CAUSAL_ATTENTION`.

### A stack of causal layers is causal. **Proved.**

**Statement.** Apply a list of layers one after the other. If every layer in the list is
causal, so is the stack.

**Why.** By induction on the list. The first layer sends two inputs that agree up to `last` to
outputs that agree up to `last`. The rest of the stack, causal by the induction, sends those to
outputs that agree up to `last`.

**What the Lean says exactly.** The layers are of any kind, not only attention: any map from a
sequence to a sequence that satisfies `IS_CAUSAL`. A feed-forward block that acts on each
position alone, a residual connection and a layer norm per position are causal and so can be
in the list, but that each is causal is not proved here; it is the hypothesis. The proof does
not use the vector-space structure.

**Lean:** `a_stack_of_causal_layers_is_causal`.

### The stored outputs stay right when tokens are added. **Proved.**

**Statement.** Take a stack of causal attention layers, with a list of scores and a list of
values (layer `k` uses the `k`-th score and the `k`-th value; the stack has as many layers as
the shorter of the two lists). Take two inputs that agree up to `last`: the second is the first
with later tokens changed, added or removed, as long as the first `last + 1` are the same. Then
the outputs of the stack agree at every position up to `last`.

**Why.** Each layer in the list is a causal attention layer, so causal, so the stack is causal
by the previous statement.

**So:** what the model computed for the first `last + 1` tokens can be stored (this is the
key-value cache) and used again when more tokens come. Nothing in accuracy is given up.

**What the Lean says exactly.** The layers are given as two lists, joined with `List.zipWith`.
Inputs are sequences indexed by the natural numbers, so "tokens added after `last`" is a second
sequence that agrees with the first up to `last` and is anything after it. The Lean states the
equality of the outputs of the stack, which is the statement that the stored outputs are
right.

**Lean:** `stored_outputs_stay_right_when_tokens_are_added`.

### How this meets the squiggly line

- **C1 is exact, not approximate.** There is no band, no reach and no tolerance: the cache
  returns the same numbers as recomputing. That is why the theorem has no distance in it, and
  why it is not a "squiggly" statement. It is on the list because it is the strategy that
  makes a long context affordable, and the proposal asked for it first.
- **The cost is memory, not accuracy.** **Argued**: the cache stores one key and one value per
  token per layer, which is what D3 of the proposal is about. Not proved here.

### What is not shown

- **Equal numbers, not equal floats.** The Lean works over the real numbers. A cached
  computation on a machine adds in a different order and rounds differently. The size of that
  rounding is not bounded here (**open**).
- **A cache that is only a function of the earlier tokens.** The theorem is about
  outputs. That a given implementation stores exactly the right keys and values, and uses them
  for the later positions, is a statement about code and not about the mathematics here.
- **Positions.** The layers see the position only by the index in the sequence, through
  `inputs position`. A model with positional encodings that depend on the length of the whole
  sequence (for example one that rescales positions by the total length) is not causal in this
  sense and the theorem does not apply to it. A model with encodings that depend on the
  position alone is covered by taking them as part of the value.
- **Dropped or evicted entries.** A cache that throws old entries away (sliding window) is a
  different computation. Its error is the dropped-share bound above, where the dropped tokens
  are the evicted ones, at one layer; through several layers it is **open**.
- **Other masks.** Only the mask "token `i` reads tokens `0..i`" is covered. A mask that lets a
  token read a later one (as in a model that reads a prefix both ways) is not causal.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Our contributions

No new result: this page proves two standard facts, one about averages and one about causal masks. What is added here is a proof written in Lean.

- **New proof in Lean.** The error of a renormalised top-k average and the correctness of the key-value
  cache under a causal mask; the proofs checked by Lean
  (`dropping_tokens_moves_the_average_by_at_most_the_dropped_share`,
  `stored_outputs_stay_right_when_tokens_are_added`) were written for this book. **proved**.
- **Known.** Sparse attention by top-k selection, retrieval, and the key-value cache of autoregressive
  decoding, for which no first paper is named.
