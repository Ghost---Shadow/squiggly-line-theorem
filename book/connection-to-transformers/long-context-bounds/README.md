# Long context: five more bounds

> **Why it matters.** Some shortcuts for long context have limits that no training can remove. This page
> states five of them.
>
> **Where it fits.** A companion to the long context chapters, after [Attending to less: long context,
> part 2](../attending-to-less/README.md). [Keeping what was
> computed](../keeping-what-was-computed/README.md) is next.

Written on 2 Dec 2026, in the order of work of `CLAUDE.md`: this page is step 1 (plain English),
[`book/connection-to-transformers/positions-that-carry-over/LongContextBounds.lean`](../positions-that-carry-over/LongContextBounds.lean)
is step 2. The items are F1, A2, A1, B3 and B2 of
[the proposal of 1 Dec 2026](../../proposals/proposal-20261201.md). It continues
[`../long-context/README.md`](../long-context/README.md) and reuses its words: a **token sequence** is one value per
position, a **layer** is a map from a sequence to a sequence.

Each statement is marked **proved** (in Lean, no `sorry`, only the three standard axioms),
**argued** (a reading in words, not a theorem) or **open**.

Three words are fixed once, because the statements below depend on them.

- **Share.** The share of a token in one head at one position is its softmax weight:
  `exp(score) / sum of exp(score) over the tokens the head reads`. In Lean this is
  `APPLY_SOFTMAX scores token` (`Supporting/Training/CrossEntropy.lean`). Shares are positive and
  add to 1.
- **Layer.** A map from a sequence to a sequence. The attention layers here are one head at every
  position: the output at a position is the values of the tokens it reads, averaged with their
  shares. The set of positions a position reads is a **pattern**, given in advance and not computed
  from the tokens. Scores and values are any functions; the Lean says nothing about training.
- **Reach.** The set of input positions that an output position can depend on after some number of
  layers, found by following the patterns: the output at `q` after `L` layers reads the outputs of
  the layer below at the positions that `q` reads, and at `q` itself (the query's own value is in
  every score), and so on down to the input. In Lean: `GET_REACHED_POSITIONS`. The Lean proves
  that two inputs which agree on the reach give the same output (the reach is an **upper** bound
  on what can change the output). That a position in the reach really does change the output
  for a given model is not proved, and is false for some scores and values.

## F1. A token repeated `k` times

### The copies together get the share of one copy with `log k` added to the score. **Proved.**

**Statement.** A context holds `k >= 1` copies of one token, each with score `s`, and other
tokens with any scores. Give the context to a softmax. The shares of the `k` copies, added up,
equal the share of a single copy with score `s + log k` in a context where the other tokens are
the same and there is only that one copy.

**Why.** The denominator of the first softmax is `k * exp(s) + (the others)`. The denominator of
the second is `exp(s + log k) + (the others)`. Since `exp(log k) = k` these are the same number.
The numerators agree too: the copies' numerators add to `k * exp(s)`, which is `exp(s + log k)`.
So every other token also has the same share in the two contexts.

**A second statement, proved.** If all the copies carry the same value `v`, the output of the
attention head over the context with `k` copies equals the output over the context with one
copy and the score raised by `log k`. This is the statement above applied to the average: the copies'
shares add to the single copy's, and they all multiply `v`.

**Lean:** `repeated_token_gets_the_share_of_one_copy_with_log_added`,
`repeated_token_gives_the_output_of_one_copy_with_log_added`, with
`copies_and_one_raised_copy_have_the_same_total` (the denominators are equal).

**What the Lean says exactly.** The tokens are `Fin k ⊕ Others` (the copies, then the others) and
`Unit ⊕ Others` (one copy, then the others), with `k` not zero. `Others` is any finite type, the
scores are any reals. The softmax is `APPLY_SOFTMAX`. Nothing is said about where the scores come
from, and the copies must have the **same** score (a repeated token at different positions has
the same score only if the score ignores position; with a penalty on distance (A2) the copies
get different scores and the statement does not apply as it stands).

**What is not shown.**
- **Repeating a whole prompt is a different setting.** The published work on prompt repetition
  (Leviathan, Kalman, Matias, 2025, arXiv:2512.14982, according to the source check in
  [`../long-context-sources/README.md`](../long-context-sources/README.md), row 24) repeats the whole prompt and
  gives another reason: a causal model cannot let early tokens read later ones, and a second copy
  lets every prompt token read every other. The `log k` statement is this project's own
  mechanism for a single repeated token. It does not explain that paper, and the Lean does
  not mention repetition of a prompt.
- **A share is not an effect on the output.** More share on a token matters only if its value
  differs from the others'. Whether a model's answer improves is not touched.
- **"The last tokens get the largest shares with a penalty on distance"** is **argued** from A2
  (the penalty makes nearer tokens score higher, other things equal), and is not in the Lean.
- **Position in a long context.** The proposal also notes that accuracy is lower for facts in
  the middle of a long context than at its ends. That is a measurement of task accuracy, not
  of attention weights (Liu et al. 2024 [@liu2024lost], `../long-context-sources/README.md` row 26). Nothing here explains
  it. **Open.**
- The same `log` appears in the "proportional attention" of token merging for vision models
  (Bolya et al. 2023 [@bolya2023tome], row 43 of the source check): a token that stands for `k` merged ones gets
  `log k` added to its score. That is a reading of the same identity, **argued**, not used.

## A2. A penalty on distance

### The tokens further than `D` steps together get a share that falls geometrically. **Proved.**

**Statement.** A head reads `n >= 1` tokens, numbered by distance `d = 0, 1, ..., n - 1` (the
token `d` steps back; `d = 0` is the query's own position). The score of the token at distance
`d` is `other(d) - m * d`, where `m > 0` is the penalty per step and `|other(d)| <= B` for every
`d`. Then the shares of all the tokens at distance greater than `D`, added up, are at most

    exp(2B) * exp(-m (D + 1)) / (1 - exp(-m))

**Check (2 Dec 2026, before the proof).** Python, random `n <= 60`, `D <= 20`, `m` in
`[0.01, 3]`, `B` in `[0, 2]`, with `other` random and with the adversarial choice `other = +B`
beyond `D` and `-B` before: the share of the far tokens divided by the formula never exceeded
0.951 in 20 000 draws. The formula is correct in that range. It is **loose when the penalty is small**: the notebook
`book/connection-to-transformers/positions-that-carry-over/long_context.ipynb` measures the largest far share over the formula at 0.00995
at penalty 0.01, about a hundred times below it, and about 0.95 for penalty 3 or more; the slack is the
factor 1 / (1 - exp(-penalty)). (Corrected 2 Dec 2026: this sentence said it was not loose by a large
factor.)
(It is above 1, hence empty, when `m (D + 1)` is small compared to `2B`.)

**Why.** Each far token's exponential is at most `exp(B) * exp(-m d)`. The far distances are
`D + 1, D + 2, ...`, a geometric series with ratio `r = exp(-m) < 1`, whose sum, even to infinity,
is `r^(D+1) / (1 - r)`. The denominator of the softmax is at least the term of the token at
distance 0, which is `exp(other(0)) >= exp(-B)`. Dividing gives the bound.

**What the Lean says exactly.** The tokens are `Fin n` read as distances, `n` not zero. The
shares are `APPLY_SOFTMAX` of the scores above. The conclusion is the inequality, for
the sum over the tokens with index greater than `D`.

**Lean:** `far_tokens_get_a_share_that_falls_geometrically` (the bound is
`GET_FAR_SHARE_LIMIT`).

**A consequence, proved.** Reading only the tokens at distances `0..D`, with their shares scaled to
add to 1, differs from reading all `n` tokens by at most the bound times the range of the values
(this is `dropping_tokens_moves_the_average_by_at_most_the_dropped_share`, with the dropped share
replaced by the bound above). The values are real numbers in a given range.
**Lean:** `reading_only_near_tokens_is_close_to_reading_all`.

**What is not shown.**
- **Not that the penalty is learned or small.** `m` is given. The bound has nothing to say for a
  model whose `m` is near 0 (the bound is then above 1).
- **The factor `exp(2B)`.** It is the price of the other part of the score. It is not shown that
  it is needed; the random check reached 0.95 of the bound, so it cannot be cut by much in
  general, but that was a search, not a proof. **Open** whether a sharper form exists.
- **Reach is given up** (**argued**): the same bound says the head cannot attend far when `m` is
  large. The method trades reach for stability.
- **One head, one position, one layer.** Nothing is said about the error through many layers.
- Distance here is measured from the query to the key. How the distance is computed from positions
  in a real sequence (and so that the first token of a causal context is at distance `position`)
  is the matter of A1 and is not used here: the statement takes the tokens already numbered by
  distance.

## A1. Relative scores and a shift

### A layer whose scores read only the gap gives the same outputs when every position is shifted. **Proved.**

**Statement.** A layer has, for each position `q`, a finite set of positions `reads(q)` (integers).
The output at `q` is the average of the values of the tokens at `reads(q)`, with the softmax of the
scores, where the score of the token at `p` is `score(token at q, token at p, q - p)`: the two
tokens and the gap, and nothing else. Suppose the pattern moves with the shift: `reads(q + s)` is
`reads(q)` with `s` added to each position (true of a causal window of width `w`, which is
`q - w .. q`). Move every token `s` places along (the token at `p` is now at `p + s`). Then the output at
`q + s` of the moved sequence equals the output at `q` of the original.

**Why.** The tokens read at `q + s` are the same tokens as those read at `q`, carried along. The
gap between a pair is unchanged: `(q + s) - (p + s) = q - p` (this is
`relative_bias_does_not_change_under_a_shift`). So every score, and so every share and every
value in the sum, is the same.

**What the Lean says exactly.** Sequences are indexed by the integers, so that a shift has no
edge. `score` is any function of two values and a gap; `value` any function of values. `reads` is
any function from positions to finite sets of positions that satisfies the shift hypothesis. The
statement is for one attention layer. The window `q - w .. q` is proved to satisfy the hypothesis.

**Lean:** `relative_attention_layer_does_not_change_under_a_shift` (one head:
`relative_head_does_not_change_under_a_shift`; the window: `window_moves_with_the_shift`).

**What is not shown.**
- **The start of a sequence.** On the natural numbers a causal head reads `0 .. q`, and
  shifting a sequence by `s` adds `s` new tokens in front, which the head then reads. The pattern
  `0 .. q` does not move with the shift, so the statement does not apply to it. It applies to a
  window, or to a context that begins at a marked token whose position is taken as 0.
- **Absolute positions in the values.** If a position code is added to the tokens before the layer
  (a learned table or a sinusoid), the layer sees absolute positions and the statement does not
  apply. That is the contrast the library proves in `learned_table_ties_no_two_positions`.
- **A stack.** Not stated. It follows when each layer has this property and the next layer's
  input is the previous layer's output, but it is not in the Lean.
- **Gaps longer than any seen in training.** Still new inputs, as the proposal says. **Open**.
- Rotary scores are covered through `rotary_score_depends_on_position_gap`, as a score that reads
  the gap; this is the reading, **argued**, and no Lean here mentions rotary.

## B3. A global token

### With one global token, a position can reach any other in two layers. **Proved** (as reach).

**Statement.** Take `length` positions and a global position `g`. In every layer the global
position reads all positions, and every other position reads itself and `g`. Then for any two
positions `a` and `b`, the position `a` is in the reach of `b` after two layers. One layer is
not enough in general: if `a`, `b` and `g` are three different positions, `a` is not in the reach
of `b` after one layer.

**Why.** In the first layer `g` reads `a`. In the second layer `b` reads `g`. The reach is
found by following the patterns, so `a` is in it. After one layer `b` reads only `b` and `g`.

**And the reach is a real bound** (proved with the statement above, for any such masked stack):
the output at `b` after `L` layers does not change when the input is changed at positions outside the
reach. That is the reading of "reach" fixed at the top of this page.

**Lean:** `masked_stack_reads_only_its_reach` (the reach bounds the output, for any stack),
`global_token_reaches_every_position_in_two_layers`, `one_layer_does_not_reach_a_third_position`.

**What the Lean says exactly.** The layer is `APPLY_MASKED_ATTENTION`, one head over the positions
of a pattern (`ATTEND_OVER`; the causal head of `LongContext.lean` is the case of the positions
`0 .. q`), with any scores and values and any pattern; layers are stacked by `RUN_MASKED_STACK`.
`GET_REACHED_POSITIONS` follows the pattern down the layers. The global pattern is `GLOBAL_PATTERN`,
with the global position inside the context. The scores and values may differ from layer to layer.

**What is not shown.**
- **Reached is not influenced.** That the output at `b` depends on the input at `a` for
  a given model is not proved; it depends on the scores and values. The Lean shows that no
  other position can matter, and that the chain exists. **Argued**: softmax shares are all
  positive, so no read on the chain is shut off, but a positive share does not make a difference
  to the output when the values read are equal.
- **The hub is an average and a bottleneck.** The hub's output lies among its values
  (`attention_output_lies_among_the_values`) and a hub of fixed size passes on a fixed amount
  (`bottleneck`). Both are proved elsewhere, not here.
- No claim about causal masks: a global token that reads later tokens is not causal, and the
  statement is for a mask in which it does.
- **Cost.** The hub reads `length` tokens: the pattern is sparse overall but not for that
  row. Not counted here.

## B2. Windows with doubling gaps

### The reach of `L` layers, each reading its own position and the position `2^l` back, is exactly `2^L` positions. **Proved.**

**Statement.** Layer number `l` (0 for the first applied) lets position `q` read `q` itself
and `q - 2^l`, when `q >= 2^l`. After `L` layers the reach of `q` is exactly the positions
`p` with `p <= q` and `q - p < 2^L`. So the reach is `2^L - 1` positions back, and every position
inside it is reached.

**Why.** By induction on `L`. A position `p` is in the reach after `L + 1` layers when the last
layer reads some `r` (`q` or `q - 2^L`) and `p` is in the reach of `r` after `L` layers. If
`q - p < 2^L`, take `r = q`. If `2^L <= q - p < 2^(L+1)`, take `r = q - 2^L`: then `q - p - 2^L < 2^L`.
Conversely, both choices of `r` give `q - p < 2^(L+1)`. This is the binary
expansion of the distance `q - p`: one bit for each layer.

**Lean:** `doubling_gaps_reach_exactly_a_power_of_two` (the reach is exactly the positions
`p <= q` with `q - p < 2^L`) and `doubling_gap_stack_reads_only_its_window` (nothing outside it
changes the output).

**What the Lean says exactly.** The pattern is `GET_DOUBLING_PATTERN`, used in
`APPLY_MASKED_ATTENTION` layers, and the soundness theorem of B3 gives that nothing outside the
reach changes the output. The pattern has
two taps per layer. A layer with more taps, or other gaps, is not covered.

**Compared with a plain window.** A stack of `L` layers with a plain window of 2 positions (the
position and the one before) reaches `L` positions back; this one reaches `2^L - 1`. That is the same
count as `convolution_stack_reads_only_its_exact_window` for a kernel of width 2 (a different
layer, so a comparison and not a use).

**What is not shown.**
- **The source of the schedule.** Doubling dilations `1, 2, 4, ...` is the design of WaveNet
  (van den Oord et al. 2016 [@vandenoord2016wavenet], arXiv:1609.03499; see `../long-context-sources/README.md`, row 7, for the
  check). Other sparse-attention designs (for instance Longformer's dilated window) grow the
  reach by a fixed amount per layer, and are not what is proved here.
- **The price.** `stride_doubles_the_slope` gives the cost of striding by two, for convolution.
  That a doubling gap costs slope in attention is **argued**, not proved.
- **Reach is not use.** As in B3: the reach is where information can come from, not where it does.
- Layers always use the same two taps at every position; a pattern that depends on the tokens is
  not covered.

## What is not shown, all five

- Everything here is for the reals and for one head at a time, or for patterns fixed beforehand.
  Nothing says how a trained model at a million tokens behaves.
- No numerical experiment on a real model was done for these statements. The only numbers are the
  random check of A2 above.
- The proofs use only `exp`, sums and induction; no bound is given on floating-point error.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Our contributions

No new result: this page proves five known facts about attention, softmax and reach in a small model. What is added here is a proof written in Lean.

- **New proof in Lean.** The `log k` identity for repeated tokens (the proportional attention of token
  merging) and the reach of layers with doubling gaps; the proofs checked by Lean
  (`repeated_token_gets_the_share_of_one_copy_with_log_added`,
  `doubling_gaps_reach_exactly_a_power_of_two`) were written for this book. **proved**.
- **Known.** Proportional attention (Bolya and others 2023), a linear penalty on distance in the scores,
  relative position scores, global tokens (Longformer, BigBird) and dilated connections with doubling
  gaps (WaveNet, van den Oord and others 2016 [@vandenoord2016wavenet]).

## Bibliography

- [@liu2024lost]
- [@bolya2023tome]
- [@vandenoord2016wavenet]
