# Keeping what was computed

**In the repository:**
[`LongContext.lean`](../attending-to-less/LongContext.lean),
[`LongContextState.lean`](LongContextState.lean),
notes [`long-context.md`](../long-context/README.md) and
[`long-context-state.md`](../long-context-state/README.md),
notebook [`long_context.ipynb`](../positions-that-carry-over/long_context.ipynb).
**You need:** the chapters [Averages](../../a-map/averages/README.md) and [Attention](../../fundamentals-attention/attention/README.md), and the chapter [Positions that carry over](../positions-that-carry-over/README.md) for positions.

> **Why it matters.** A model writing one token at a time can avoid repeating its work. This page says
> when the shortcut is exact and where it stops being so.
>
> **Where it fits.** The third of the long context chapters. [Long context: the dropped share and the
> key-value cache](../long-context/README.md) has two of the proofs in plain words.

A language model that writes one token at a time looks at all the earlier
tokens again for every new one. This chapter is about two ways to avoid doing
that work twice. The first is to keep what was computed for the earlier
tokens. The second is to keep less of it: two stored tokens that carry the
same value can be stored as one. Both are exact in the model below, and both
have a limit that this chapter states with them.

Each statement is marked. **Proved**: checked by Lean in the files named
above. **Defined**: a definition, not a claim. **Argued**: written out in
plain English in a note, not in Lean. **Measured**: the notebook's output
only. **Open**: neither proved nor refuted here. **Recollected**: from memory,
not checked against a source in this book.

## The idea

When a model is run on a prompt it computes, at every layer, one row of
numbers for every token. A **causal** model gives a token only the tokens
before it and itself, never the ones after. So a row computed for a token
depends on the tokens up to it and on nothing later. If a new token comes at
the end, the old rows cannot have changed. The usual practice is to store them
and compute only the new row. The store is the **key-value cache**
(**recollected**: standard practice in the software that runs these models; no
paper is known that introduced it, so none is named here).

> If every layer of a stack reads only the earlier tokens and the token
> itself, then adding tokens at the end changes no earlier output. What was
> computed can be stored and reused, at no cost in accuracy. And stored tokens
> with the same value can be merged into one token that carries the sum of
> their weights, with no change in the output of a head.

(**Proved**, for the model in "What is not shown". The cache costs memory and
nothing in accuracy only if the positions are handled as that section says.)

## An example you can do by hand

Take five tokens with the values 1, 2, 3, 4 and 5, and set every score to 0.
Then every token has the same weight `exp(0)` = 1, so row `i` shares equally
among the `i + 1` tokens it reads, each with share `1 / (i + 1)`. The output
of a row is the plain average of the values it reads.

- **Four tokens.** The outputs are 1, then `(1 + 2) / 2` = 1.5, then
  `(1 + 2 + 3) / 3` = 2, then `(1 + 2 + 3 + 4) / 4` = 2.5.
- **A fifth token.** It adds one row, with shares 1/5 each and output
  `(1 + 2 + 3 + 4 + 5) / 5` = 15 / 5 = 3. Rows 0 to 3 read only tokens 0 to 3,
  so their shares and outputs are the same as before: 1, 1.5, 2, 2.5. They
  come from the cache.
- **A control.** If row 0 could read all five tokens, its output would be
  `15 / 5` = 3 and not 1, and the cache would be wrong. That is why the mask
  must be causal.
- **Merging.** Two stored tokens have the value 10 and weights 1 and 3, that
  is scores 0 and `log 3` = 1.10. A third has the value 2 and weight 4, score
  `log 4` = 1.39. The total weight is 1 + 3 + 4 = 8, the shares are 1/8, 3/8
  and 4/8, and the output is `(1 × 10 + 3 × 10 + 4 × 2) / 8` = 48 / 8 = 6.
- **One token instead of two.** Store the first two as one token of value 10
  and weight 1 + 3 = 4, score `log 4`. The total is still 8, the shares are
  4/8 and 4/8, the share of the merged token is 1/8 + 3/8, and the output is
  `(4 × 10 + 4 × 2) / 8` = 48 / 8 = 6. Three stored tokens became two.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: a causal mask as a lower triangular matrix of shares for 4 tokens with outputs 1, 1.5, 2 and 2.5, then the same matrix after a fifth token with value 5 is appended, where the four old rows are greyed out as cached and unchanged and only the new row, with shares 1/5 each and output 3, is worked out; and two stored tokens with weights 1 and 3 and the same value 10 merged into one token with weight 4 and score log 4, which is 1.39, whose share 4/8 is the sum of the shares 1/8 and 3/8 and which leaves the output 6 unchanged.](../positions-that-carry-over/diagram-keeping-what-was-computed.png)

*Diagram of the example above, drawn from its numbers by the notebook [`diagrams_long_context.ipynb`](../positions-that-carry-over/diagrams_long_context.ipynb); it is a schematic, not a measurement. Look at the grey cells: they hold the same numbers before and after the new token, and the hatched column shows that no old row reads it. In the right panel compare the two outputs: both are 6.*

## The statement

A **sequence** holds one value per position, and a **layer** turns a sequence
into a sequence (`TokenSequence` and `SequenceLayer`). The definition says what
causal means. `∀ position ≤ last` reads "for every position up to `last`".

```lean
def IS_CAUSAL (layer : SequenceLayer Value) : Prop :=
  ∀ (inputs : TokenSequence Value)
    (other_inputs : TokenSequence Value)
    (last : ℕ),
    (∀ position ≤ last, inputs position = other_inputs position) →
    ∀ position ≤ last, layer inputs position = layer other_inputs position
```

(**Defined.**) *Read aloud:* a layer is causal if two inputs that agree up to
`last` give outputs that agree up to `last`.

The first statement is about one layer of attention. `APPLY_CAUSAL_ATTENTION`
is one head at every position, and the head at a position averages the values
of the tokens up to and including it, with the softmax of their scores
(`ATTEND_CAUSALLY`). `score` and `value` may be any functions.

```lean
theorem causal_attention_layer_is_causal
    (score : Value → Value → ℝ)
    (value : Value → Value) :
    let attention_layer := APPLY_CAUSAL_ATTENTION score value
    IS_CAUSAL attention_layer := by
```

(**Proved.**) *Read aloud:* a layer of causal attention is causal, whatever
the score and the value. `a_stack_of_causal_layers_is_causal` says that layers
of any kind, one after the other, form a causal stack if each layer is causal.
There the causality of each layer is a hypothesis, not something proved.

The second statement is the cache.

```lean
theorem stored_outputs_stay_right_when_tokens_are_added
    (scores : List (Value → Value → ℝ))
    (values : List (Value → Value))
    (inputs : TokenSequence Value)
    (longer_inputs : TokenSequence Value)
    (last : ℕ)
    (same_up_to_last :
      ∀ position ≤ last, inputs position = longer_inputs position) :
    let layers : List (SequenceLayer Value) :=  -- layer number k uses scores[k] and values[k]
      List.zipWith APPLY_CAUSAL_ATTENTION scores values
    let stack : SequenceLayer Value :=
      layers.foldr (fun layer rest => rest ∘ layer) id
    let outputs_are_unchanged : Prop :=
      ∀ position ≤ last, stack inputs position = stack longer_inputs position
    outputs_are_unchanged := by
```

(**Proved.**) *Read aloud:* take a stack of causal attention layers. If a
second input agrees with the first up to `last`, and is anything after it, the
two outputs of the stack agree at every position up to `last`.

`layer.foldr` runs the first layer first. The "longer" input may have tokens
added, changed or removed after `last`, so this is the cache: the outputs for
the first `last + 1` tokens are the same whatever comes later.

**A common misunderstanding.** "A cache never changes an answer, for any
model." The statement is for layers that see a token only through its value
and its place in the sequence. A model whose positions are rescaled by the
length of the whole sequence is not causal in the sense above, and the proof
does not cover it. Reusing a stored piece at a different position is also not
what is proved, only a stored start of the sequence at the same positions.
"What is not shown" says more.

The third statement is the merge. `GET_MERGED_SCORE` is the score of the one
token that stands for a group, and `exp (merged score)` is the sum of the
weights of the group.

```lean
noncomputable def GET_MERGED_SCORE (group_scores : Group → ℝ) : ℝ :=
  log (∑ token, exp (group_scores token))
```

```lean
theorem merging_tokens_with_the_same_value_keeps_the_output
    (group_scores : Group → ℝ)
    (shared_value : Values)
    (other_scores : Others → ℝ)
    (other_values : Others → Values) :
    let scores_before :=
      Sum.elim group_scores other_scores
    let values_before : Group ⊕ Others → Values :=
      Sum.elim (fun _ => shared_value) other_values
    let scores_merged : TokensWithOneCopy Others → ℝ :=
      Sum.elim (fun _ => GET_MERGED_SCORE group_scores) other_scores
    let values_merged : TokensWithOneCopy Others → Values :=
      Sum.elim (fun _ => shared_value) other_values
    let output_before := ATTEND scores_before values_before
    let output_merged := ATTEND scores_merged values_merged
    output_before = output_merged := by
```

(**Proved.**) *Read aloud:* if some stored tokens carry the same value, and
you replace them by one token with that value and the score
`GET_MERGED_SCORE`, one attention head gives the same output.

`Group ⊕ Others` is the group followed by the other tokens, and `ATTEND` is the
head of the chapter [Attention](../../fundamentals-attention/attention/README.md). The group can have any finite size. The Lean also has
`merged_token_carries_the_weights_of_the_group` (the weight of the merged token
is the sum of theirs) and `two_tokens_with_the_same_value_merge_into_one` (the
group of two, as in the example, with `log (exp first_score + exp second_score)`).

**A common misunderstanding.** "Tokens that are nearly alike can be merged for
nothing." The statement needs the values to be **equal**. Tokens with close
values give an approximation, and the Lean has nothing on its size. Token
Merging (**recollected**: Bolya and others 2023, for vision transformers [@bolya2023tome]) merges
tokens by similarity and adds the log of the number of tokens a merged token
stands for to its score. That added term is the equal-score case of the
statement above (**argued**); the paper's other steps are not what is proved.

## Why it is true

**One causal layer.** The output at a position is a function of the token at
that position and of the tokens before it, and of nothing else: the two sums
of the head run over the positions up to the position. If two inputs agree up
to `last` and the position is at most `last`, every term that the sums read is
the same in both, so the sums are the same.

**A stack.** By induction on the list of layers. The first layer sends two
inputs that agree up to `last` to two outputs that agree up to `last`. The
rest of the stack, causal by the induction, sends those to outputs that agree
up to `last`.

**The cache.** Each layer of the list is a causal attention layer, so it is
causal, so the stack is. The statement is the stack theorem applied to those
layers.

**The merge.** The weight of a token is `exp(score)`, and its share is its
weight over the total weight. The merged token has the weight
`exp(log(sum of the weights))`, which is the sum of the weights. So the total
is the same number before and after. The terms of the group in the average,
`share × shared_value` for each token, add to `(sum of the shares) ×
shared_value`, which is the one term of the merged token. Every other token
keeps its weight, its share and its term.

## What it explains

The cache is common practice (**recollected**). The proof says why it is exact in
this model: a token is never read by the tokens before it, so the work done for
those tokens cannot depend on the new one. It also gives the cost. The cache
holds one key and one value for every token at every layer, so it grows with
the length of the context. **Argued** in the note, and not proved here: the
price of the cache is memory and not accuracy.

That price is where the merge comes in. Fewer stored tokens mean less memory,
and the statement says when fewer tokens give the same output: when the
tokens that are merged have the same value. The score of the merged token
carries the weight of the group, as the weight of one repeated token does in
the chapter [The prompt: saying it again, and working in steps](../the-prompt/README.md).

## How this meets the squiggly line

This chapter has no slope and no distance, and it is not a squiggly line
statement. Both results are exact: the cache returns the same numbers as
recomputing, and the merge returns the same output. That is the average
(the chapters [Averages](../../a-map/averages/README.md) and [Attention](../../fundamentals-attention/attention/README.md)) used as an identity, not a bound. Where a cache
is made coarser by moving values and not by merging equal ones, the price is a
slope times a distance, as in `snapping_moves_output_at_most_slope_times_distance`
(the chapter [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md)). That is a different statement, and it is not proved here for a
cache.

## Run it yourself

The notebook `book/connection-to-transformers/positions-that-carry-over/long_context.ipynb` builds random stacks
and random merges in numpy. It trains nothing. Its predictions and stop rules
are written in its cells before each run. It is evidence and not a proof: the
Lean proves, the notebook measures. Its layers each have one head, a residual
connection and a feed-forward step on each position, so they are more than the
attention layers of the Lean statement. The stack theorem covers them only if
each step is known to be causal, and the code reads only positions up to the
query.

| Claim | Measured |
|---|---|
| The cache (Experiment 2) | Stacks of 1 to 6 layers, 30 random draws of weights each, two ways to change the input (append 1 to 5 tokens to 12, or change the tokens after position 7 of 12): 360 runs, largest difference at the earlier positions 0.0, and exactly 0.0 in all 360. Control, a head that reads every position: the earlier outputs change in all 360 runs, smallest change 2.244e-02, median 2.479, largest 13.92. |
| The cache, by tokens appended (graph) | 180 stacks, 1 to 8 tokens appended to 12: the causal change is 0.0 at every count. Control: median change 0.62, 1.26, 1.87, 2.10, 2.33, 2.49, 2.60, 2.58 for 1 to 8 tokens; smallest 1.8e-02 at one token, and non-zero in every stack at every count. |
| Merging (Experiment 7) | 3000 draws, groups of 2 to 6 tokens with the same value and different scores, 1 to 6 other tokens: largest gap 8.88e-16 in the output, 4.44e-16 in the merged share, 2.22e-16 in the other shares. When the scores are equal, the merged score is the score plus `log` of the group size, gap 0.0. |
| Merging, controls | The mean of the scores in place of `GET_MERGED_SCORE`: the output changes in 100.0 % of the draws, median change 0.425. Tokens with different values merged into one: 100.0 % of the draws, median change 0.519. |

![Largest change in the 12 earlier outputs against the number of tokens appended, on a symmetric log axis: the causal stack is at 0.0 at every count from 1 to 8, on the dashed green line of the Lean statement, and the non-causal control has a median between 0.62 and 2.60 with a grey band from about 1e-2 to about 10](../positions-that-carry-over/long-context-cache-causal.png)

The graph is **measured**, from the second row. Look at the blue squares and
the dashed green line: the causal stack changes by exactly 0 at every number
of tokens appended, as the Lean statement says. Look at the grey line and its
band: the control, where every position reads every position, changes the
earlier outputs by orders of magnitude more, in every one of the 180 stacks.
The control is what lets the check fail.

The numbers are 0.0 and not "within rounding" because the code does the same
sums on the same numbers in the same order for each position. That is a
property of this code. On a machine that adds in another order, a cached
computation would differ from a recomputed one by rounding, and the notebook
does not bound that (**open**).

Run it with the command in the last cell of the notebook, which holds the
experiments of the chapters [Positions that carry over](../positions-that-carry-over/README.md) to [The prompt: saying it again, and working in steps](../the-prompt/README.md).

## What is not shown

- **The model.** The Lean statement is for a stack of attention layers with a
  **causal mask only**: one head per layer, no mixing of heads, no residual
  connection and no feed-forward block in the statement. The score is a
  function of the token of the query and the token it reads, and the value a
  function of the token. The layers are over the real numbers. Another kind of
  layer can be put in the stack, but its causality is then a hypothesis.
- **Positions.** The layers see a position only through its place in the
  sequence. The cache statement costs memory and nothing in accuracy only
  when the model has no absolute positions, or carries them unchanged
  (**argued**, as `long-context.md` says). A model whose position codes depend
  on the length of the whole sequence is not causal here. Reusing a stored
  piece at another position is not exact; this is the position dependence
  that Prompt Cache works on (**recollected**: Gim and others, MLSys 2024 [@gim2024promptcache]). The
  stored start of a sequence, kept at the same positions, is the safe case.
  the chapter [Positions that carry over](../positions-that-carry-over/README.md) is about positions that carry over.
- **Floats.** Equal real numbers are not equal floats. A cache on a machine
  rounds differently from a recomputation, and the size is **open**.
- **Code.** That a given program stores the right keys and values and uses them
  for the later positions is a statement about code, not about this
  mathematics.
- **A cache that throws entries away.** A sliding window is another
  computation. For one layer its error is the dropped-share bound of the chapter [Putting less in](../putting-less-in/README.md), where the dropped tokens are the evicted ones. Through several layers it
  is **open**.
- **Other masks.** Only "token `i` reads tokens 0 to `i`" is covered. A mask that
  lets a token read a later one is not causal.
- **The merge is for equal values at one head and one query.** It is exact for
  the scores that were given. A cache that serves many queries would need the
  merged score for each, or only merge tokens whose scores agree for every
  query that will come. That is **open**. That the tokens of the next layer
  stay the same after a merge is not proved either, and an exact merge needs
  equal values, which similar tokens do not have.
- **The memory claim.** That the cost is memory and not accuracy is **argued**.
  Neither the size of the cache nor the saving from a merge is computed in
  Lean.
- **The notebook** tests mathematics on random small models. It says nothing
  about a published system.

## Check yourself

1. Four tokens have the values 2, 4, 6 and 8, and all scores are 0. What are
   the four outputs of a causal head? A fifth token with the value 10 is
   appended. Which outputs are the same, and what is the new one?
2. Two stored tokens have the same value 5, with weights 2 and 6. A third has
   the value 1 and weight 8. What is the output of the head, and what are the
   weight and the score of the merged token for the first two?
3. A stack of causal layers is fed two inputs that agree up to position 3. At which positions
   must the outputs agree, and what about position 4?

**Answers.** (1) Each row averages the values it reads. The outputs are 2,
`(2 + 4) / 2` = 3, `(2 + 4 + 6) / 3` = 4 and `(2 + 4 + 6 + 8) / 4` = 5. After
the fifth token the first four are the same, by
`stored_outputs_stay_right_when_tokens_are_added`, and the new output is
`(2 + 4 + 6 + 8 + 10) / 5` = 30 / 5 = 6. (2) The total weight is
2 + 6 + 8 = 16, so the output is `(2 × 5 + 6 × 5 + 8 × 1) / 16` = 48 / 16 = 3.
The merged token has weight 2 + 6 = 8, by
`merged_token_carries_the_weights_of_the_group`, so its score is `log 8` =
2.08. With it the total is 8 + 8 = 16 and the output is
`(8 × 5 + 8 × 1) / 16` = 48 / 16 = 3, as
`merging_tokens_with_the_same_value_keeps_the_output` says. (3) They agree at
the positions 0, 1, 2 and 3, by `a_stack_of_causal_layers_is_causal`. The
statement says nothing about position 4: the inputs may differ there, and the
outputs may or may not.

## Our contributions

No new result: this chapter states the key-value cache and the merging of equal tokens for a small model. What is added here is a proof written in Lean.

- **New proof in Lean.** Causality of a stack of causal attention layers and the merging of stored tokens
  with one value; the proofs checked by Lean (`stored_outputs_stay_right_when_tokens_are_added`,
  `merging_tokens_with_the_same_value_keeps_the_output`) were written for this book. **proved**.
- **Known.** The key-value cache, standard practice in the software that runs these models, and the
  `log` of the count added to a merged token in Token Merging (Bolya and others 2023).

## Bibliography

- [@bolya2023tome]
- [@gim2024promptcache]

Previous: [Attending to less: long context, part 2](../attending-to-less/README.md) · Next: [Putting less in](../putting-less-in/README.md)
