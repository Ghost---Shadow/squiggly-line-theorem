# Long context: putting less in, and carrying a state

> **Why it matters.** Carrying a state forward avoids reading the past again, at a price. These notes
> set out what is and is not exact.
>
> **Where it fits.** The notes behind [Putting less in](../putting-less-in/README.md) and [A state
> instead of a context](../a-state-instead-of-a-context/README.md), a tool page.

Written on 2 Dec 2026, in the order of work of `CLAUDE.md`: this page is step 1 (plain English),
[`book/connection-to-transformers/keeping-what-was-computed/LongContextState.lean`](../keeping-what-was-computed/LongContextState.lean)
is step 2. The items are D3, D2 (twice), E1 and E2 of
[the proposal of 1 Dec 2026](../../proposals/proposal-20261201.md). It continues
[`../long-context/README.md`](../long-context/README.md) and [`../long-context-bounds/README.md`](../long-context-bounds/README.md) and
reuses their words: a **token sequence** is one value per position, a **layer** is a map from a
sequence to a sequence, a **share** is a softmax weight, the **reach** is the set of input
positions an output position can depend on (`GET_REACHED_POSITIONS`). Sources are checked in
[`../long-context-sources/README.md`](../long-context-sources/README.md); the rows used here are 12, 16, 17, 19, 20,
21, 22 and 23.

Each statement is marked **proved** (in Lean, no `sorry`, only the three standard axioms),
**argued** (a reading in words, not a theorem) or **open**.

## D3. Two stored tokens with the same value are one token that carries both weights

### The output of one attention head does not change when they are merged. **Proved.**

**Statement.** A head reads some stored tokens. Two of them (more is the same) carry the **same
value** `v`, with scores `s1` and `s2`, which may differ. Replace the two by one stored token with
value `v` and score `log(exp(s1) + exp(s2))`, and leave the other tokens as they are. The head's
output is the same, and the merged token's share is the sum of the two shares.

**Why.** The softmax weight of a token is `exp(score)` divided by the sum of all `exp(score)`.
The merged token has weight `exp(log(exp(s1) + exp(s2))) = exp(s1) + exp(s2)`: it carries both
weights. So the denominator is the same number, and the two terms `share1 * v + share2 * v` of the
average, which is `(share1 + share2) * v`, become the one term `merged share * v`. Every other
token's term is untouched.

**Lean:** `merging_tokens_with_the_same_value_keeps_the_output` (a group of any finite size, with
`GET_MERGED_SCORE` the score of the merged token), `merged_token_carries_the_weights_of_the_group`
(its weight is the sum of theirs), `merged_token_gets_the_shares_of_the_group` (the shares add),
and `two_tokens_with_the_same_value_merge_into_one` (the group has two tokens).
The merged context is `TokensWithOneCopy` of `LongContextBounds.lean`.

**What the Lean says exactly.** The tokens are `Group ⊕ Others` (a finite non-empty group of
tokens with the same value, then the others) and `Unit ⊕ Others`. The scores are any reals and the
values are any vectors, with `ATTEND` as the head. The one query's scores are given, so this is
one head at one position. The merge is **exact** and needs the values to be **equal**. When all the
scores in the group are equal to `s`, the merged score is `s + log(count)` (arithmetic, not a
separate theorem here), which is the statement of F1
(`repeated_token_gives_the_output_of_one_copy_with_log_added`); this page is that statement for
scores that may differ.

**What is not shown.**
- **Similar is not equal.** Merging tokens whose values are only close is an approximation, and
  the Lean has nothing on its size. Token Merging (Bolya et al., ICLR 2023, arXiv:2210.09461,
  `../long-context-sources/README.md` row 19) is for vision transformers, merges tokens by similarity, and
  adds `log s` (the number of tokens a token stands for) to the logit of a merged token. That
  added term is the equal-score case above, **argued**; the paper's construction (it averages the
  merged tokens' keys and values by size) is not what is proved.
- **One query.** The scores of a different query would give a different merged score (the merged
  score is `log(exp(s1) + exp(s2))` for each query). A cache that serves many queries must keep the
  two scores, or merge only tokens whose scores agree for every query that will come. Not
  covered, **open**.
- **Later layers.** The merge changes what is stored at this layer. That the tokens in the next
  layer are the same is not proved here.
- **Quantising a cache** (KIVI, row 18) snaps values to a table; the bound for that is the slope
  times the distance moved (`snapping_moves_output_at_most_slope_times_distance`), not this page.
- No paper introduced the key-value cache (row 12). The page cites none for it.

## D2. Chunk and summarise

### A summary loses nothing when the answer depends only on what it keeps. **Proved.**

**Statement.** There are contexts, summaries and answers. A **summary** is a function from
contexts to summaries. An **answer** is a function from contexts to answers. Say the answer
**depends on the context only through the summary** when some function `read` from summaries to
answers has `answer(context) = read(summary(context))` for every context. Then two contexts with
the same summary have the same answer. The converse also holds (given at least one possible
answer): if no two contexts with the same summary have different answers, there is a `read`.

**Why.** If the answer is `read` of the summary, the same summary gives the same `read`. Back: for
a summary that some context has, define `read` as the answer of any context with that summary; the
answers of all contexts with it agree, so the choice does not matter. For other summaries, give any
answer.

**Lean:** `summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps`, with
`IS_ANSWERED_BY_SUMMARY` for "depends only on the summary".

**What the Lean says exactly.** The three types are any types, the summary and the answer any
functions. The Lean proves an equivalence between two ways of saying the same thing; it is the
definition of "a function that factors through another". The proposal's sentence is the "if"
half, the converse is added.

**What is not shown.**
- **Whether a language model's summary keeps what the answer needs** is not touched. This is a
  statement about functions on sets; "summarise the chat" is only an example of a function.
  Map-reduce summarising (row 16, a pattern in the LangChain documentation, named after Dean and
  Ghemawat 2004 [@dean2004mapreduce]) and compaction (row 17, an Anthropic API feature) are products and patterns with no
  theorem here.
- **A chain of summaries** (summarise, then summarise the summaries) is a summary of a summary,
  and the same statement applies to the composite; not stated separately.
- **Averaging the answers of chunks** is the ensemble bound
  `ensemble_error_is_at_most_average_member_error`, **proved** elsewhere.

### A summary of fixed size gives two contexts the same summary once there are too many contexts. **Proved.**

**What is counted.** A **context** is a sequence of exactly `n` tokens, each one of `v` possible
tokens (`FixedContext`: in Lean `Fin n → Token`), so there are exactly `v ^ n` contexts. A
**summary** is a function from contexts to a set with `m` elements (a summary of `b` bits is
`m = 2 ^ b`). Contexts of other lengths are not counted.

**Statement.** If `m < v ^ n`, two **different** contexts have the same summary. So no function
from summaries to answers can answer a question on which these two differ correctly for both.
More exactly, in the question "which context was it?" (the answer is the context itself) any
function `read` from summaries back to contexts is right for **at most `m` contexts**.

**Why.** The pigeonhole principle: `v ^ n` objects in `m < v ^ n` boxes. For the count: the contexts
that `read` recovers each have a different summary (if two had the same summary, `read` would give
the same context for both, which is one of them at most), so there are at most as many of them as
summaries.

**Lean:** `two_contexts_get_the_same_summary_when_there_are_too_few_summaries`,
`two_contexts_get_the_same_summary_when_the_summary_is_too_short_in_bits` (summary of `b` bits,
`2 ^ b < v ^ n`), `confused_contexts_with_different_answers_cannot_both_be_answered`, and
`at_most_one_context_per_summary_can_be_recovered`.

**What the Lean says exactly.** The tokens and summaries are finite types. The counts are `Fintype.card`. The recovery count
holds for any finite set of contexts, not only the fixed-length ones.
The pigeonhole statement says **there are** two contexts, not which; nothing is said of how many
pairs, or how likely a random pair is to collide.

**What is not shown.**
- **The proposal says "memorising_needs_one_bit_per_stored_bit and bottleneck, proved"** for related
  counts: these are about the weights of a network and about the places a flock of inputs occupies.
  The statement here is the one the proposal marks "to prove", for a sequence of tokens, and does not
  use them.
- **Compaction and written notes** are the same case only as far as their summary has a fixed size.
  A summary that grows with the context is not covered. Real contexts are not all equally likely, so
  a summary can keep nearly all of the likely ones; the Lean counts all contexts alike.
- That a particular question needs the two confused contexts to be told apart is not proved. If the
  answer is the same for both, the summary loses nothing for it (the first statement above).

## E1. Remembering across `n` steps needs gates within about `1/n` of one

### The forget gates must leave a total shortfall of at most `log(1/threshold)`. **Proved.**

**Setting.** The memory cell of `UPDATE_CELL` (`Supporting/NetworkShape/Residual.lean`): one number,
each step multiplied by a **forget gate** and increased by an input term. `RUN_CELL` runs it for
`n` steps with given gates, input gates and candidates, and
`memory_gap_after_many_steps_is_product_of_gates` says the difference between two memories is multiplied
by the product of all the forget gates. The gates are any numbers at least 0 (not necessarily
fixed from step to step, and possibly chosen by the input; they are given).

**Remembering.** Two starting memories differ, and after `n` steps their difference is still at
least a **threshold** (a number above 0) times what it was at the start: the cell
**remembers a fraction `threshold`** of the difference. The input terms are the same for both
memories, so they cancel, and what is left is the product of the gates.

**Statement.** If the cell remembers a fraction `threshold` over `n` steps, the **shortfalls**
`1 - gate` of the `n` forget gates, **added up**, are at most `log(1/threshold)`.
For gates all equal to one number `g` this says `n * (1 - g) <= log(1/threshold)`, that is

    1 - g  <=  log(1/threshold) / n.

The gate must be within `log(1/threshold)/n` of one: for threshold 1/e (about 0.37) within `1/n`.

**Why.** Remembering means `product of gates >= threshold`. Take logarithms: the sum of
`log(gate)` is at least `log(threshold)`. Each `1 - gate <= -log(gate)` (the line `x - 1` lies above
`log x`). Add up: the sum of shortfalls is at most `-log(product) <= -log(threshold) = log(1/threshold)`.
No gate can be 0, because the product is positive.

### The same, in the form `g >= threshold^(1/n)`, and what "about" means. **Proved.**

For a constant gate `g`, remembering is `g^n >= threshold`, so, taking the `n`-th root,
`g >= threshold^(1/n)`. This is **exact**: the gate `threshold^(1/n)` gives exactly
`threshold` after `n` steps, so no smaller gate remembers, and the bound cannot be improved for
any `n`.

"About `1/n`" means: with `L = log(1/threshold)` (at least 0 for a threshold at most 1),
the smallest possible shortfall `1 - threshold^(1/n)` lies between

    L / (n + L)   and   L / n.

The upper bound is the statement above. The lower bound follows from `exp(x) >= 1 + x`. The
two differ by the factor `1 + L/n`, which tends to 1 as `n` grows, so for `n` much larger than
`L` the shortfall needed is `L/n` up to a small relative error. Nothing in the Lean says "about"
without these two numbers.

**Lean:** `REMEMBERS_A_FRACTION` (the property), `remembering_a_difference_bounds_the_total_gate_shortfall`
(any gates),
`a_constant_gate_must_be_within_log_over_step_count_of_one`,
`a_constant_gate_must_be_at_least_the_root_of_the_threshold`,
`the_root_gate_remembers_exactly_the_threshold`,
`the_shortfall_of_the_root_gate_is_between_two_log_bounds`.

**What the Lean says exactly.** The cell is a single real number with `UPDATE_CELL`. "Remembers" is
`threshold * |start_gap| <= |end_gap|` with the start gap not zero, the end gap after `RUN_CELL`
for the given number of steps. The theorems say what the gates must be, **necessarily**; they say
nothing about whether gates of that size are *enough* for any task beyond leaving a fraction of
the difference between two memories.

**What is not shown.**
- **Not a statement about a trained model.** A recurrent model has many cells, the gates come
  from the input, and what has to be remembered is not "the difference between two memories".
  Remembering a fraction of one difference is the property proved to need these gates; that a
  task requires it is **argued**.
- **Mamba and S4** (rows 21): Mamba's recurrence in its Theorem 1 case is
  `h = (1 - g) * h_previous + g * x` with `g = sigmoid(Linear(x))`, so the *keep* factor is
  `1 - g`, and it plays the part of the forget gate here. S4 has a fixed decay per step (it is
  time-invariant), which is the constant-gate case; it is not gated. A model with many state
  numbers gets one bound for each.
- **Chrono initialisation** (Tallec and Ollivier, ICLR 2018, arXiv:1804.11188, row 22) sets the
  forget bias to `log u` with `u` drawn uniformly from `1 .. Tmax - 1`, where Tmax is the
  expected range of long-term dependencies (the experiments take it equal to the sequence length,
  but it is not defined as that). Since `sigmoid(log u) = u/(1+u)`, the gate is `1 - 1/(1+u)`, so
  its shortfall lies between `1/Tmax` and `1/2`. That the smallest shortfall is of the order `1/Tmax`
  agrees with the scale of the bound above, **argued** (arithmetic, not in the Lean). The paper's
  reason for the initialisation is invariance to time warping, not this bound, and nothing here
  proves its method works.
- **The forget gate** was added by Gers, Schmidhuber and Cummins in 2000, not in the 1997 LSTM
  (row 20).
- **A state of fixed size** is also the bottleneck of D2: the second half of "what it gives up".
  The counting statement of D2 applies to the state; it is not repeated here.

## E2. A cache carried between segments

### The reach of `n` layers is the last `n` segments and the part of the current one up to the query. **Proved.**

**Model.** Positions are 0, 1, 2, ... and are cut into **segments** of `S` positions each
(`S >= 1`): position `p` is in segment `p // S` (`GET_SEGMENT_NUMBER`). A layer lets a position read
every earlier position (itself included) of its own segment and **all of the segment before**: in
Lean `GET_CARRIED_CACHE_PATTERN`, the positions from the start of the previous segment up to `p`.
This is the reading of Transformer-XL (Dai et al., ACL 2019, arXiv:1901.02860, row 23): the layer
below has stored its states for the segment before, and the layer above reads them. It is a
stack of masked layers (`RUN_MASKED_STACK`) whose pattern is this one in every layer. The stored
states are the numbers the stack itself has at those positions; nothing is stored that the stack
does not compute (this identification of the cache with the pattern is **argued**, see below).

**Statement.** With `n >= 1` layers, a position `o` is in the reach of the query `q` exactly when
`o <= q` and `q // S <= o // S + n`: it is at most `n` segments before the query's segment. Hence

- every `o <= q` with `q - o <= n * S` is in the reach (it reaches back at least `n * S`
  positions), and
- every position in the reach has `q - o < (n + 1) * S` (at most `n * S` plus the query's offset in its
  segment, at most `(n+1) * S - 1` positions back).

So the reach is `n * S` positions, up to one segment more. Together with
`masked_stack_reads_only_its_reach`: the output at `q` after `n` layers does not change when the
input is changed at any position outside that set.

Example. `S = 4` and the query at position 9 (segment 2, second place). One layer reads
positions 4 to 9, two layers read 0 to 9 (checked for all `S <= 5`, `n <= 4`, `q < 40` by a
direct computation, as well as proved).

**Why.** One layer reads from the start of the previous segment. If a position is reached after
`n` layers, the last layer reads a position `r` (or the query itself) that reaches it after
`n - 1` layers; `r` is in the query's segment or the one before, so the position is at most one
segment further back than `r` is. Conversely, a position exactly `n` segments back is reached by
first taking `r` at the start of the previous segment (which is read) and then going `n - 1`
segments back from `r`. By induction on the number of layers.

**Lean:** `GET_SEGMENT_NUMBER`, `GET_CARRIED_CACHE_PATTERN`,
`position_is_read_when_it_is_earlier_and_at_most_one_segment_back` (one layer),
`carried_cache_reach_is_the_positions_at_most_layer_count_segments_back`,
`carried_cache_reaches_everything_within_layer_count_times_segment_length`,
`carried_cache_reach_is_less_than_layer_count_plus_one_segments`, and
`carried_cache_stack_reads_only_its_reach`.

**What the Lean says exactly.** The layers are `APPLY_MASKED_ATTENTION` with the pattern above. The
scores and values are any functions of the token values, with no position in them. The theorem is
about which inputs can change an output, that is, an **upper** bound on what the output
depends on.

**What is not shown.**
- **The cache is the pattern: argued.** A real implementation stores the layer states of the
  previous segment and reads them. It is the same function as this stack only when those stored
  states are what the stack would compute at the same positions: the weights the same, and nothing
  in a score that depends on absolute position. Transformer-XL says this is why it needs relative
  positional encodings (row 23). In the Lean no score sees a position, so this is built in. That a model
  with absolute positions breaks it is **argued** from the paper, not proved; `LongContextBounds.lean`
  has the relative-position theorem for one layer
  (`relative_attention_layer_does_not_change_under_a_shift`).
- **Reach is not use.** As elsewhere on these pages, the reach is where information **can** come from.
  Whether a trained model uses a position that far back is not claimed. Transformer-XL measures a
  longer effective context in its experiments; this page proves only the bound.
- **One segment of cache.** Training in the paper caches one segment, as here. A longer cache
  (more than one segment kept at test time) is a different pattern and is not covered.
- **The gradient stop** (the cache is not trained through) is about training and absent here.
- **No cost count.** Nothing is said about memory or time.
- **The query's own segment is read in full only up to the query** (the mask is causal). A
  position near the start of its segment still reads all of the segment before.

## What is not shown, all of it

- The statements are for one head or one cell, or for patterns and gates given beforehand. Nothing
  says how a trained model at a million tokens behaves.
- No numerical experiment on a real model was done. The only direct computation is the check of the
  E2 example and the reach formula on small cases.
- The proofs use only `exp`, `log`, sums, counting and induction; no bound on floating-point error.

## Audit of the connection (8 Dec 2026)

**Tools only.** The Lean statements of this page are about the other idea in a simplified model,
and none of them has a slope limit, a nearest distance, a squeeze or the travel in it. The page
shares methods with the book and is not evidence for the squiggly line conjecture. See
[the audit](../../what-is-not-here/an-audit-of-the-connections/README.md).

## Our contributions

No new result: this page proves known facts about merged tokens, summaries, forget gates and segment caches. What is added here is a proof written in Lean.

- **New proof in Lean.** The smallest forget gate that keeps a given fraction of a difference, and the
  reach of a cache carried between segments; the proofs checked by Lean
  (`a_constant_gate_must_be_at_least_the_root_of_the_threshold`,
  `carried_cache_reach_is_the_positions_at_most_layer_count_segments_back`) were written for this book.
  **proved**.
- **Known.** The forget gate of the LSTM (Gers and others 2000) and the decay of a memory through time,
  segment recurrence with a reach of layers times segment length (Transformer-XL, Dai and others 2019),
  Token Merging (Bolya and others 2023) and the pigeonhole principle.
