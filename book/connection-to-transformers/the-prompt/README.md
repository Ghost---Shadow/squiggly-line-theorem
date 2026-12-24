# The prompt: saying it again, and working in steps

**In the repository:**
[`LongContextBounds.lean`](../positions-that-carry-over/LongContextBounds.lean),
[`LongContextState.lean`](../keeping-what-was-computed/LongContextState.lean),
notes [`long-context-bounds.md`](../long-context-bounds/README.md) and
[`long-context-state.md`](../long-context-state/README.md),
source check [`long-context-sources.md`](../long-context-sources/README.md),
notebook [`long_context.ipynb`](../positions-that-carry-over/long_context.ipynb).
**You need:** the chapters [Attention](../../fundamentals-attention/attention/README.md) and [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md), and the chapter [Keeping what was computed](../keeping-what-was-computed/README.md) for the last statement.

> **Why it matters.** Habits of prompt writing are easy to believe and hard to prove. This page keeps
> apart the one with an exact result from the ones with none.
>
> **Where it fits.** The last of the long context chapters, after [A state instead of a
> context](../a-state-instead-of-a-context/README.md).

People who write prompts for language models have habits: say the important
thing twice, put the question after the long text, ask the model to work in
steps. This chapter, the last of the long-context part, asks what is proved
about them. One habit has a small exact result, a token written several times
in the context, and it is **proved**. The others have no Lean statement at all,
and the section "What is not shown" says so first.

Each statement is marked. **Proved**: checked by Lean in the files named above.
**Argued**: written out in plain English in a note, not in Lean. **Measured**:
the notebook's output only. **Open**: neither proved nor refuted here.
**Recollected**: the name of a method or paper, not proved here; the source check
of 2 Dec 2026 says which part of each paper it read.

## The idea

A language model reads its context through attention (the chapter [Attention](../../fundamentals-attention/attention/README.md)). At one
position, one head gives every token in the context a **score**, and the
**share** of a token is its softmax weight: `exp(score)` divided by the sum of
`exp(score)` over all tokens. The shares are positive and add to 1, and the
output of the head is the average of the values of the tokens with those
shares.

Now write one token several times, so that the context holds `copy_count`
copies of it. Every copy has its own share. Together they take more of the
average than a single copy would. How much more?

> A token repeated `copy_count` times, with the same score in every copy, takes
> in total the share that one copy would take if `log copy_count` were added to
> its score, and every other token keeps the share it has in that context. If
> the copies carry the same value, the head gives the same output in both.

(**Proved**, with the limits in "What is not shown". The proposal that listed
these habits called it "saying it again".)

Three other habits are named in this chapter, and none of them is proved.
**Repeating the whole prompt** (**recollected**: Leviathan, Kalman and Matias
2025, arXiv:2512.14982, "Prompt Repetition Improves Non-Reasoning LLMs" [@leviathan2025repetition]) is not
the statement above, and the paper gives a different reason. **Putting the
question where the model will find it** (**recollected**: Liu and others 2024,
"Lost in the Middle", arXiv:2307.03172 [@liu2024lost]) was measured on task accuracy, not on
attention. **Working in steps**, that is chain of thought and scratchpads, has
no Lean statement either. The last three sections come back to each.

## An example you can do by hand

Take a context of five tokens. The token A is written three times and each copy
has score 0, so each copy has weight `exp(0)` = 1. The token B has score
`log 2` = 0.69, weight 2. The token C has score `log 3` = 1.10, weight 3. The
total weight is `1 + 1 + 1 + 2 + 3` = 8.

- **Three copies.** The shares are 1/8, 1/8, 1/8, 2/8 and 3/8. The three copies
  together have `1/8 + 1/8 + 1/8` = 3/8.
- **One copy with the score raised.** Give A a single place, with score
  `0 + log 3` = 1.10. Its weight is `exp(log 3)` = 3, the total is
  `3 + 2 + 3` = 8, and its share is 3/8, the same as the three copies together.
  B and C keep 2/8 and 3/8.
- **The output.** Let the values be A = 10, B = 2 and C = 0. With three copies
  the output is `(3 × 10 + 2 × 2 + 3 × 0) / 8` = 34 / 8 = 4.25. With the one
  raised copy it is `3/8 × 10 + 2/8 × 2 + 3/8 × 0` = 3.75 + 0.5 + 0 = 4.25.
- **How fast it grows.** Let the other tokens have total weight 5 and let one
  copy of A have weight 1. One copy has share 1/6 = 0.1667. Five copies have
  `5 / (5 + 5)` = 0.5, and `log 5` = 1.61 added to the score also gives weight
  `exp(1.61)` = 5. Ten copies have `10 / 15` = 0.6667 and 45 copies have
  `45 / 50` = 0.9. The share rises quickly at first and then slowly, and it
  never reaches 1.
- **Equal scores are needed.** Put the copies of the example at two places where
  a penalty takes 0.5 off the score of the second one (scores 0 and -0.5,
  weights 1 and 0.6065, sum 1.6065). Two copies with the same score would
  have weight 2, so the rule "add `log 2`" would be wrong by 0.39 in weight.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: a context with three copies of the token A, each with score 0 and share 1/8, next to the tokens B and C with shares 2/8 and 3/8, and below it a context with one copy of A with score 0 plus log 3, which is 1.10, whose share 3/8 equals the three copies added up, with B and C keeping 2/8 and 3/8 and the output 4.25 the same in both.](../positions-that-carry-over/diagram-the-prompt.png)

*Diagram of the example above, drawn from its numbers by the notebook [`diagrams_long_context.ipynb`](../positions-that-carry-over/diagrams_long_context.ipynb); it is a schematic, not a measurement. Look at the blue boxes: the three light blue bars above and the one wide bar below cover the same width, 3/8, and the orange and green bars are untouched.*

## The statement

`APPLY_SOFTMAX` is the share (the softmax weight) of a token among a list of
scores, and `ATTEND` is one head: the average of the values with those shares.
`TokensWithCopies` is the list of tokens `Fin copy_count ⊕ Others`: the
`copy_count` copies, then the other tokens. `TokensWithOneCopy` is
`Unit ⊕ Others`: one copy, then the same other tokens. `Others` is any finite
set of tokens, and the scores are any real numbers. `[NeZero copy_count]` says
`copy_count` is not 0.

The first statement is about shares.

```lean
/-- **A token repeated `copy_count` times.** The shares of the `copy_count`
copies, added up, equal the share of one copy whose score is raised by
`log copy_count`, in a context with the same other tokens. -/
theorem repeated_token_gets_the_share_of_one_copy_with_log_added
    (copy_count : ℕ)
    [NeZero copy_count]
    (repeated_score : ℝ)
    (other_scores : Others → ℝ) :
    let scores_with_copies   :=
      GET_SCORES_WITH_COPIES copy_count repeated_score other_scores
    let scores_with_one_copy :=
      GET_SCORES_WITH_ONE_COPY copy_count repeated_score other_scores
    let share_of_all_copies  :=
      ∑ copy, APPLY_SOFTMAX scores_with_copies (Sum.inl copy)
    let share_of_one_copy    :=
      APPLY_SOFTMAX scores_with_one_copy (Sum.inl ())
    share_of_all_copies = share_of_one_copy := by
```

*Read aloud:* in a context with `copy_count` copies of a token, all with the
score `repeated_score`, the shares of the copies add up to the share of a
single copy with the score `repeated_score + log copy_count`, in the context
with the same other tokens. `GET_SCORES_WITH_COPIES` gives every copy the score
`repeated_score`, and `GET_SCORES_WITH_ONE_COPY` gives the one copy that score
plus `log copy_count`. `Sum.inl copy` is "the token that is the copy `copy`".

The second statement is about what the head gives out.

```lean
/-- **The output is the same.** If all the copies carry the same value, one
attention head over the context with copies gives the same output as over the
context with one copy and the score raised by `log copy_count`. -/
theorem repeated_token_gives_the_output_of_one_copy_with_log_added
    {Values : Type*} [AddCommGroup Values] [Module ℝ Values]
    (copy_count : ℕ)
    [NeZero copy_count]
    (repeated_score : ℝ)
    (other_scores : Others → ℝ)
    (repeated_value : Values)
    (other_values : Others → Values) :
    let scores_with_copies   :=
      GET_SCORES_WITH_COPIES copy_count repeated_score other_scores
    let scores_with_one_copy :=
      GET_SCORES_WITH_ONE_COPY copy_count repeated_score other_scores
    let values_with_copies   : TokensWithCopies Others copy_count → Values :=
      Sum.elim (fun _ => repeated_value) other_values
    let values_with_one_copy : TokensWithOneCopy Others → Values :=
      Sum.elim (fun _ => repeated_value) other_values
    let output_with_copies   := ATTEND scores_with_copies values_with_copies
    let output_with_one_copy :=
      ATTEND scores_with_one_copy values_with_one_copy
    output_with_copies = output_with_one_copy := by
```

*Read aloud:* if every copy carries the same value, the head over the context
with `copy_count` copies gives exactly the output of the head over the context
with one copy whose score is `repeated_score + log copy_count`.

`Values` is any set of vectors that can be added and scaled. The third name of
the file, `copies_and_one_raised_copy_have_the_same_total`, says the two softmax
denominators are the same number. That is the whole reason, see the next
section. The statement needs every copy to have **the same** score.

The third statement is the same idea for scores that may differ, found in
`LongContextState.lean`. It is the merge of the chapter [Keeping what was computed](../keeping-what-was-computed/README.md). A group of stored
tokens with the same value is replaced by one token with that value and the
score `GET_MERGED_SCORE`, whose `exp` is the sum of the `exp` of the group's
scores.

```lean
/-- **Merging tokens with the same value.** Some stored tokens carry the same
value `shared_value`, with any scores. Replace them by one token with that
value and the score `GET_MERGED_SCORE`, and keep the other tokens. One
attention head gives the same output on both. -/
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

*Read aloud:* stored tokens with one shared value, whatever their scores, can
be replaced by one token that carries the sum of their weights, and one head
gives the same output. When every score of the group is `repeated_score`, the
merged score is `repeated_score + log` of the size of the group, which is the
statement above. By hand: two tokens with value 10 and weights 1 and 2, and one
token with value 0 and weight 3. The total is 6 and the output is
`(1 × 10 + 2 × 10 + 3 × 0) / 6` = 5. The merged token has weight `1 + 2` = 3,
score `log 3` = 1.10, total `3 + 3` = 6, share 3/6, and output `3/6 × 10` = 5.

**A common misunderstanding.** "Repeat a token and the model pays more
attention to it, so the answer improves." The Lean says only what the softmax
does with the scores. It gives the copies more share, and a share changes the
output only if the value of the copies differs from the values of the others.
It does not say where the scores come from, whether a trained model gives the
copies the same score, or whether the answer gets better.

## Why it is true

**The denominator.** The softmax share of a token is its weight over the total
weight. With `copy_count` copies of weight `exp(repeated_score)` the total is
`copy_count × exp(repeated_score)` plus the weights of the others. With one
copy of score `repeated_score + log copy_count` the weight of that copy is
`exp(repeated_score) × exp(log copy_count)`, and `exp(log copy_count)` is
`copy_count`. So the two totals are the same number. That is
`copies_and_one_raised_copy_have_the_same_total`.

**The shares.** The numerators of the copies add up to
`copy_count × exp(repeated_score)`, which is the numerator of the one raised
copy. Same numerator, same total, same share. Every other token has the same
numerator and the same total in both contexts, so it has the same share.

**The output.** The output is the sum of share times value. The copies all
multiply the same value, so their terms add up to the sum of their shares times
that value, which is the one raised copy's share times that value. The other
terms agree. That is the second statement.

**Different scores.** The merge does the same with the weights of the group
added, which is why the merged score is the log of the sum of the weights.

## What it explains

It gives an exact account of a small piece of a habit, in a simplified model. If
a token is written several times with the same score, the softmax treats the
copies as one token with `log copy_count` added to its score, so the effect
grows slowly, as the example and the graph show. It also says why merging
stored copies into one is safe: one token with the summed weight does the same
work (the chapter [Keeping what was computed](../keeping-what-was-computed/README.md)). The same `log` appears in the "proportional attention" of
token merging for vision models (**recollected**: Bolya and others 2023,
arXiv:2210.09461 [@bolya2023tome]; the source check read its full text): a token that stands for
a number of merged ones has the logarithm of that number added to its logit.
That is a reading of the same identity and is **argued**, not proved here.

With a penalty on distance (the chapter [Positions that carry over](../positions-that-carry-over/README.md)) the copies of a token that sit at
different distances have different scores, and the first statement does not
apply as it stands. That the last tokens of a context then get the largest
shares is **argued** from the penalty, in the plain-English page, and is not in
the Lean.

## How this meets the squiggly line

It is an average (the chapters [Attention](../../fundamentals-attention/attention/README.md) and [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)): the head returns an
average of values, and the shares are the weights. A repeated token moves a
weight and so moves the average inside the range of the values. The chapters
of the squiggly line about slope and distance (the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md) and [Nearness](../../the-squiggly-line-theorem/nearness/README.md)) do not enter.
Nothing here concerns the three claims of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md).

## Run it yourself

The notebook `book/connection-to-transformers/positions-that-carry-over/long_context.ipynb` draws softmax weights
of random scores from a seeded generator, in float64, in NumPy. It trains
nothing and it does not touch a language model. Its predictions and stop rules
are written before each run, in its cells. This is evidence and not a proof:
the Lean proves, the notebook measures. Experiment 3 and Experiment 7 are the
ones of this chapter.

| Claim | Measured |
|---|---|
| A token repeated `copy_count` times | Experiment 3, 3,000 draws, `copy_count` 1 to 40, 1 to 8 other tokens, vector values of 3 numbers: largest gap 1.8e-15 for the outputs (7.77e-16 for the share of the copies, 3.33e-16 for the shares of the others), against the stop rule 1e-12. Control: one copy with the score not raised has a different share in 99.9 % of the draws (median gap 0.409). Control: copies with different scores (a penalty of 0.5 per step on distance) break the identity in 99.9 % of the draws (median gap 0.264). |
| The merge | Experiment 7, 3,000 draws, groups of 2 to 6 tokens: largest gap 8.9e-16 for the output; the shares of the group and of the others agree to 4.4e-16 and 2.2e-16. Control: merging with the mean of the scores changes the output in 100.0 % of the draws (median change 0.425). Control: merging tokens whose values differ changes it in 100.0 % (median change 0.519). |
| The graph | 51 copy counts, 4 scores of the repeated token, 6 other tokens: the total share of the copies against the share of one copy with `log copy_count` added, largest gap 8.9e-16. Control: the one copy with the score not raised differs by more than 1e-3 at 100.0 % of the points with 2 or more copies. |

![The total share of the copies of one token in a softmax over 6 other tokens, against the number of copies from 1 to 300 on a log axis, for four scores of the repeated token (-2.0, -0.5, 1.0 and 2.5). Solid lines are measured, hollow circles are the share of one copy with log of the number of copies added to its score, dotted lines are one copy with its score not raised.](../positions-that-carry-over/long-context-repeat-share.png)

The graph is **measured**, and the circles are from the formula of the Lean
statement. Look at each solid line and its circles: they lie on each other at
every number of copies, and the dotted line of the same colour, one copy with
its score not raised, does not move. For the score -2.0 the share of one copy is
0.0094, of 10 copies 0.0864 and of 300 copies 0.7393. For the score 1.0 it is
0.1596, 0.6550 and 0.9827. The higher the score of the token, the sooner the
copies take nearly everything. The graph is the mathematics of repetition only:
it says what a softmax does with copies of one token, and it does not test
whether repeating a prompt helps or hurts a real model.

Run it with `jupyter nbconvert --to notebook --execute --inplace
book/connection-to-transformers/positions-that-carry-over/long_context.ipynb`.

## What is not shown

- **Repeating the whole prompt is a different setting, and it is not shown.**
  The published prompt repetition (**recollected**: Leviathan, Kalman and Matias
  2025, arXiv:2512.14982; the source check read the full text [@leviathan2025repetition]) repeats the
  whole input prompt, not one token, and gives another reason: a causal model
  cannot let early tokens read later ones, and a second copy lets every prompt
  token read every other. It does not say that a repeated token gets `log
  copy_count` added. The Lean statement does not explain that paper and does
  not mention a repeated prompt. The `log` result is this project's own
  mechanism for one repeated token with equal scores. Whether the measured gain
  of that paper has anything to do with it is **open**.
- **A share is not an effect on the output.** More share matters only if the
  values differ. Whether a model's answer improves is not touched.
- **Equal scores.** A repeated token at different distances has different
  scores when a penalty on distance is used (the control of the notebook breaks
  the identity at 99.9 %). Then only the merge of the third statement applies,
  and it needs equal **values**, which is exact. Similar values are an
  approximation and the Lean has nothing on its size.
- **One head, one position, one query.** The merged score is for one query. A
  different query would give a different one. Nothing is said about many layers
  or many heads. **Open.**
- **Putting the question last, and the middle of a context.** There is no Lean
  statement. Liu and others 2024 (**recollected**: "Lost in the Middle",
  arXiv:2307.03172; the source check read the full text [@liu2024lost]) measured **task
  accuracy**: it is highest when the relevant passage is at the start or the end
  of the input and falls when it is in the middle. They did **not** measure
  attention, so that paper does not show that attention falls in the middle.
  They also tried the question both before and after the documents, which
  helped on one task (retrieving a key's value) and not substantially on
  another (multi-document question answering). Nothing in this library
  explains the effect. **Open.**
- **Working in steps.** The proposal's item "working in steps" (chain of
  thought, a scratchpad) has **no Lean statement** in this chapter. Its
  reading is that each written token sends the context through the layers once
  more, so many passes of a shallow model are a deep model. That reading is
  **argued** and not proved. What is proved is in the chapter [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md): a deep narrow
  network computes parity, `deep_narrow_network_computes_parity`, and a network
  with one hidden layer needs one unit for each bit less one,
  `shallow_network_needs_one_unit_per_bit_less_one`. Those are statements about
  networks of different depth, not about a model that reads back what it has
  written, and nothing in the Lean connects them. The papers are **recollected**,
  and the source check read only their abstract pages: chain of thought
  (Wei and others 2022, arXiv:2201.11903) and scratchpads (Nye and others 2021,
  arXiv:2112.00114) are measurements, and Li and others 2024
  (arXiv:2402.12875), Feng and others 2023 (arXiv:2305.15408) and Merrill and
  Sabharwal 2024 [@merrill2024expresspower] (arXiv:2310.07923) are theorems about bounded-depth
  transformers with steps of reasoning. That is a different claim from the
  parity theorem, so the book does not cite them in its place.
- **The model is a simplified one.** One softmax over scores that are given, in
  the reals. Nothing is said about how a trained model at a million tokens
  behaves, and no bound is given on floating-point error.

## Check yourself

1. A token has the score `log 2` and is written 4 times. The other tokens have
   weights 4 and 2. What is the total share of the copies, and what score would
   one copy need to have the same share?
2. Two stored tokens have the same value 4 and the weights 3 and 5. One other
   token has weight 8 and value 12. What are the output before the merge, the
   score and the weight of the merged token, and the output after it?
3. Two copies of a token sit at one step and two steps back, and a penalty
   takes 0.5 off the score for each step. Both have the score 0 apart from the
   penalty. Does the first statement apply? What weight do the two copies have
   together, and what weight would the rule "add `log 2` to one copy" give?

**Answers.** (1) Each copy has weight `exp(log 2)` = 2, so the four copies have
weight 8. The total weight is `8 + 4 + 2` = 14, and the share of the copies is
8/14 = 4/7 = 0.5714. One copy with score `log 2 + log 4` = `log 8` = 2.079 has
weight 8, the total is also 14, and the share is the same, by
`repeated_token_gets_the_share_of_one_copy_with_log_added`. (2) Before the
merge the total weight is `3 + 5 + 8` = 16 and the output is
`(3 × 4 + 5 × 4 + 8 × 12) / 16` = `(12 + 20 + 96) / 16` = 8. The merged token
has weight `3 + 5` = 8, so its score is `log 8` = 2.079. The total is
`8 + 8` = 16 and the output is `(8 × 4 + 8 × 12) / 16` = `(32 + 96) / 16` = 8,
by `merging_tokens_with_the_same_value_keeps_the_output`. (3) No: the scores
are 0 minus 0.5 and 0 minus 1, which differ, so the first statement does not
apply (the control of the notebook is of this kind). The weights are
`exp(-0.5)` = 0.6065 and `exp(-1)` = 0.3679, together 0.9744. The rule "add
`log 2` to the score of one copy" would give `2 × 0.6065` = 1.2131, which is
wrong. If the two copies have the same value, the merge is right with the
weight 0.9744, by `merging_tokens_with_the_same_value_keeps_the_output`.

## Our contributions

No new result: this chapter states what a softmax does with repeated copies of one token. What is added here is a proof written in Lean.

- **New proof in Lean.** The `log k` identity for repeated tokens and the merging of tokens with one
  value; the proofs checked by Lean (`repeated_token_gets_the_share_of_one_copy_with_log_added`,
  `merging_tokens_with_the_same_value_keeps_the_output`) were written for this book. **proved**.
- **Known.** A softmax identity used as proportional attention in Token Merging (Bolya and others 2023).
  It is not the explanation of prompt repetition given by Leviathan, Kalman and Matias (2025).

## Bibliography

- [@leviathan2025repetition]
- [@liu2024lost]
- [@bolya2023tome]
- [@merrill2024expresspower]

Previous: [A state instead of a context](../a-state-instead-of-a-context/README.md) · Next: [The largest step](../../connection-to-how-training-works/the-largest-step/README.md)
