# Putting less in

**In the repository:**
[`LongContext.lean`](../attending-to-less/LongContext.lean),
[`LongContextState.lean`](../keeping-what-was-computed/LongContextState.lean),
notes [`long-context.md`](../long-context/README.md),
[`long-context-state.md`](../long-context-state/README.md) and
[`long-context-sources.md`](../long-context-sources/README.md),
notebook [`long_context.ipynb`](../positions-that-carry-over/long_context.ipynb).
**You need:** the chapters [Averages](../../a-map/averages/README.md), [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md) and [Attention](../../fundamentals-attention/attention/README.md), and the chapter [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md) for the last remark of
"What it explains".

> **Why it matters.** Retrieval and summaries shorten what a model reads. Each has a cost, and this page
> states what can be proved about it.
>
> **Where it fits.** The fourth of the long context chapters, after [Keeping what was
> computed](../keeping-what-was-computed/README.md). [Long context: putting less in, and carrying a
> state](../long-context-state/README.md) holds the plain English.

A long context is expensive to read, so people read less of it. They fetch a
few passages instead of the whole library, or they replace the whole history
by a short summary. This chapter asks what each costs. Two results are proved,
one about dropping and one about summaries. Neither says that the cost is
small. The section "What is not shown" is part of the result.

Each statement is marked. **Proved**: checked by Lean in the files named
above. **Argued**: written out in plain English in a note, not in Lean.
**Measured**: the notebook's output only. **Open**: neither proved nor
refuted here. **Recollected**: from memory, or from a source the sources page
checked, and not proved here.

## The idea

**Retrieval** fetches the few passages that match a question and reads only
those (**recollected**: retrieval-augmented generation, Lewis and others 2020 [@lewis2020rag];
its retriever scores passages with an inner product, keeps the top few, and
the model then averages over them). Keeping the passages with the largest
scores is **dropping by score**. Reading a long text through a **summary**
keeps a short thing in place of the text. The two look different. In the
model of this chapter they are both a way to read a smaller input.

> If you drop some tokens from an average and average the kept ones again, the
> answer moves by at most the dropped share times the range of the values. If
> an answer depends on a long context only through its summary, the summary
> loses nothing for that answer. But a summary with fewer values than there
> are contexts must give two different contexts the same summary, and then at
> most one context per summary can be recovered.

(**Proved**, with the limits in "What is not shown".)

## An example you can do by hand

**Passages.** Eight passages have weights 6, 5, 4, 2, 1, 1, 1, 0, which add up
to 20, and values 4, 7, 4, 8, 9, 2, 6, 3, all between `lower_bound` 0 and
`upper_bound` 10. The weights and values are chosen for the example.

- **The average over everything.** The products of weight and value are 24, 35,
  16, 16, 9, 2, 6, 0. They add up to 108, so the average is 108 / 20 = 5.4.
- **Retrieval keeps the top 3.** The passages with weights 6, 5 and 4. The
  kept share is 15 / 20 = 0.75 and the **dropped share** is 5 / 20 = 0.25. The
  kept average is `(24 + 35 + 16) / 15` = 75 / 15 = 5.
- **The error.** 5.4 - 5 = 0.4. A second route: the dropped passages have
  weights 2, 1, 1, 1, 0 and values 3, 4, -3, 1, -2 above or below the kept
  average 5, so `2 × 3 + 1 × 4 + 1 × -3 + 1 × 1 + 0 × -2` = 8, and 8 / 20 = 0.4.
- **The bound.** The range is 10 - 0 = 10, so the dropped share times the range
  is 0.25 × 10 = 2.5. The error 0.4 is under it.
- **The bound is not always reached.** With these kept values, the worst
  dropped values are all 10 or all 0. The average is then
  `0.75 × 5 + 0.25 × 10` = 6.25 or `0.75 × 5 + 0.25 × 0` = 3.75, an error of
  1.25. The full 2.5 needs the kept values at one end of the range: kept values
  0 and dropped values 10 give the average 2.5 against the kept average 0.

**Summaries.** A context is 3 tokens, each `a` or `b`, so there are
2 × 2 × 2 = 8 contexts. Let the summary be the first two tokens: 4 values,
`a a`, `a b`, `b a`, `b b`.

- The contexts `a a a` and `a a b` get the same summary `a a`.
- The answer "what was the first token?" depends only on the summary: read it
  off. The answer "what was the last token?" does not: `a a a` and `a a b`
  have the same summary and different answers.
- Any rule that turns a summary back into a context is right for at most 4 of
  the 8 contexts. Each summary has 2 contexts, and the rule gives one of them.
  The contexts that share a summary make 4 confused pairs, one for each summary.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: eight passages with weights out of 20, the top 3 kept, and a bar showing the kept share 3/4 and the dropped share 1/4; a number line from lower_bound 0 to upper_bound 10 with the kept average 5, the average over everything 5.4 and the worst case 6.25, all inside a band of 2.5 on each side of the kept average, which is the dropped share 0.25 times the range 10; and 8 contexts of 3 tokens, each a or b, mapped by a summary of the first two tokens onto 4 summaries, where the contexts a a a and a a b get the same summary a a.](../positions-that-carry-over/diagram-putting-less-in.png)

*Diagram of the example above, drawn from its numbers by the notebook [`diagrams_long_context.ipynb`](../positions-that-carry-over/diagrams_long_context.ipynb); it is a schematic, not a measurement. Look at the shaded band on the number line: the bound only says that the average is inside it, and the real error, 0.4, is much smaller. In the last panel look at the two lines that end in the same summary box.*

## The statement

`Tokens` is any finite type, and `weights` and `values` give a number to each
token. `∑ i, weights i` is the sum over all tokens, `kept` is a finite set of
tokens, and `keptᶜ` is the tokens not in it. For retrieval, read each token as
a passage.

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

*Read aloud:* give every token a weight that is not negative, the weights
adding to 1, and a value in a range. Keep some tokens and average their values
with their weights divided by the kept share. Then this differs from the full
average by at most the dropped share times the range.

The Lean says nothing about softmax or about passages: the weights are any
numbers with those properties. That they are the softmax of scores, and that a
head with the top scores kept is this statement, is the book's reading
(**argued**). That retrieval is attention at zero temperature is also
**argued**; `cold_softmax_picks_the_top_score` is proved elsewhere and used
for that reading, not here.

**A common misunderstanding.** "So sparse attention moves the output by at
most the dropped share times the range." Only if the tokens are dropped by
score. Keeping the tokens with the largest scores before the softmax
(**recollected**: Zhao and others 2019, the explicit sparse transformer [@zhao2019explicit], which
keeps the largest scores and sets the rest to minus infinity) makes the kept
weights the renormalised ones above. A sliding window or a fixed stride
(**recollected**: Child and others 2019, sparse transformers [@child2019sparse]) keeps tokens by
position, whatever their score is, and can drop a token with a large share.
The bound does not cover that. For it, the chapter [Attending to less: long context, part 2](../attending-to-less/README.md) has the reach of the
pattern.

The second statement is about a summary. A summary is any function from
contexts to summaries, an answer is any function from contexts to answers,
and the answer depends only on the summary when some `read` turns the first
into the second.

```lean
def IS_ANSWERED_BY_SUMMARY
    (summarise : Contexts → Summaries)
    (answer : Contexts → Answers) : Prop :=
  ∃ read : Summaries → Answers,
    ∀ context, answer context = read (summarise context)
```

```lean
theorem summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps
    [Nonempty Answers]
    (summarise : Contexts → Summaries)
    (answer : Contexts → Answers) :
    let answered_by_summary := IS_ANSWERED_BY_SUMMARY summarise answer
    let no_confused_pair_differs := ∀ (context other_context : Contexts),
      summarise context = summarise other_context →
        answer context = answer other_context
    answered_by_summary ↔ no_confused_pair_differs := by
```

*Read aloud:* the answer is a function of the summary exactly when no two
contexts with the same summary have different answers. `[Nonempty Answers]`
says there is at least one possible answer. Say that `a a a` and `a a b` are a
**confused pair**: two contexts with one summary.

The third statement counts. `FixedContext Token context_length` is a context of
exactly `context_length` tokens, so there are `card Token ^ context_length`
of them.

```lean
theorem two_contexts_get_the_same_summary_when_there_are_too_few_summaries
    (context_length : ℕ)
    (summarise : FixedContext Token context_length → Summary)
    (too_few_summaries :
      Fintype.card Summary < Fintype.card Token ^ context_length) :
    let some_pair_is_confused := ∃ (context other_context :
        FixedContext Token context_length),
      context ≠ other_context ∧ summarise context = summarise other_context
    some_pair_is_confused := by
```

*Read aloud:* if a summary takes fewer values than there are contexts, two
different contexts have the same summary. With 2 tokens and 3 places there are
8 contexts, and 4 summaries are fewer.
`two_contexts_get_the_same_summary_when_the_summary_is_too_short_in_bits` says
the same for a summary of `bit_count` bits, `2 ^ bit_count` values, and
`confused_contexts_with_different_answers_cannot_both_be_answered` says no
`read` is right on both contexts of a confused pair when their answers differ.
The recovery count is the fourth statement.

```lean
theorem at_most_one_context_per_summary_can_be_recovered
    [Fintype Contexts] [Fintype Summaries] [DecidableEq Contexts]
    (summarise : Contexts → Summaries)
    (read : Summaries → Contexts) :
    let recovered := Finset.univ.filter fun context =>
      read (summarise context) = context
    let recovered_count := recovered.card
    let summary_count   := Fintype.card Summaries  -- `summarise` sends the recovered contexts to different summaries
    recovered_count ≤ summary_count := by
```

*Read aloud:* whatever `read` does, the contexts it gets back from their own
summary are no more than the summaries there are. This holds for any finite
set of contexts, not only the fixed-length ones. `Finset.univ.filter` is the
set of contexts for which the condition holds, and `.card` counts them.

**A common misunderstanding.** "A summary of fixed size cannot keep what a
question needs." The statements say two things only: some two contexts are
confused, and a question whose answer is "the context itself" is answered
right for at most `summary_count` contexts. If the two confused contexts have
the same answer to your question, the second statement says the summary loses
nothing for it. The Lean also says that there are two such contexts, not which,
and not how many pairs.

## Why it is true

**Dropping.** The kept average is itself an average, so it lies between
`lower_bound` and `upper_bound`. The full average splits into the kept part,
`kept_share × kept_average`, and the dropped part. The weights add to 1, so
`kept_average` is also `kept_average × (kept_share + dropped_share)`, and the
difference of the two averages is the sum over the dropped tokens of
`weights × (values - kept_average)`. Each `values - kept_average` is at most the
range in size, because both numbers lie in the range. The size of a sum is at
most the sum of the sizes, which is at most `dropped_share × value_range`.

**A summary.** If the answer is `read` of the summary, two contexts with the
same summary have the same `read`, so the same answer. Back: for a summary that
some context has, let `read` be the answer of any context with that summary.
All the contexts with it have the same answer, so the choice does not matter.
For a summary no context has, give any answer, which is why one answer must
exist.

**Counting.** There are `card Token ^ context_length` contexts and fewer
summaries, so two contexts fall in the same box: the pigeonhole principle,
`Fintype.exists_ne_map_eq_of_card_lt` in Mathlib. For the recovery count, the
contexts that `read` gets back each have a different summary: if two had the
same one, `read` would give the same context for both. So the recovered
contexts are matched one by one with different summaries, and there are at most
as many of them as summaries.

## What it explains

Fetching a few passages and reading only those is common practice. The proof
says what it costs in one model, the average: the change in the answer is at
most the weight of what was left out, times how far apart the values can be.
That is a number you can read off the weights before you decide. For top-k
selection it is the dropped share of the tokens not selected. A summary is the
same idea one level up: nothing is lost for the questions that depend on what
the summary keeps (the second statement), and for the others the loss is a
count, not a bound on size. Averaging the answers of several chunks of a long
text is a different thing, an ensemble, with its own bound
(`ensemble_error_is_at_most_average_member_error`, the chapter [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)).

Two names for summaries of long contexts: map-reduce, summarise each piece and
then the summaries (**recollected**: a pattern in the LangChain documentation,
named after Dean and Ghemawat 2004 [@dean2004mapreduce]), and compaction, summarising older content
as the context window fills (**recollected**: a feature of the Anthropic API
documentation). They are products and patterns. This chapter has no theorem
about them.

## How this meets the squiggly line

It uses averages (the chapter [Averages](../../a-map/averages/README.md)) and the range of the values. The squiggly line
theorem charged a model for being steep. Here the charge for reading less is the
dropped share, and a model whose weights are spread over many tokens has a large
one: with `token_count` tokens of nearly equal weight, keeping a few leaves a dropped
share near 1. A model with concentrated weights loses little. That this is the
same trade as in the main theorem, a smooth fit against a fit that reads many
places, is **argued**, not proved. The count of summaries is a counting
argument of the kind of the chapter [Capacity and compression](../../connection-to-the-shape-of-a-network/capacity-and-compression/README.md), which this proof does not use.

## Run it yourself

The notebook `book/connection-to-transformers/positions-that-carry-over/long_context.ipynb` is made of small
models written in NumPy, with random weights from seeded generators, in float64.
Experiment 1 draws softmax weights and values, Experiment 7 lists contexts and
summaries exactly, and the last section draws the graph below. Its predictions
and stop rules are in its cells, written before each run, and it says that no
pilot was run before them. It tests mathematics only: nothing in it is a test of
a retrieval system or of a published method. This is evidence and not a proof:
the Lean proves, the notebook measures. "From the formula" marks a formula of
the Lean evaluated, not a measurement.

| Claim | Measured |
|---|---|
| Dropping tokens | 20,000 draws, softmax weights over 3 to 40 tokens, half keeping the largest scores and half a random subset: 0 violations of the bound. With random values the largest error over the bound is 0.976164. |
| The bound is attained | Values at `lower_bound` on the kept tokens and at `upper_bound` on the dropped ones, and the other way round: error over bound from 0.9999999959 to 1.0000000044 in every draw, that is 1.000000 up to rounding. This is **measured** for softmax weights, not proved in Lean. |
| Control, wrong renormalisation | With the kept sum multiplied by the kept share where it should be divided, the error is above the bound in 100.00 % of draws (median error over bound 81.3). With the kept sum not renormalised, in 100.00 % (median 49.1). The true kept average still obeys the bound on the same values shifted by 100. |
| The graph, left | 2500 draws, dropped share from 1.12e-06 to 1.000: no point above the bound. Random values: largest error over bound 0.8851, median 0.1629. Worst-case values: 1.0000000000 to 1.0000000011. |
| A summary and an answer | All 81 contexts of length 4 over 3 tokens, 5 summaries and 4 answers (20 pairs) and 300 random pairs: "there is a `read`" and "no confused pair differs", decided by two separate computations, agree on all 320. Exactly 4 of the 20 pairs have an answer that depends only on the summary: (counts, sum mod 3), (counts, distinct tokens), (sum mod 3, sum mod 3), (last two tokens, last token). Best `read` wrong on 0 contexts for these; smallest wrong count for the other 16: 24. |
| Counting | Every summary function listed. Fewest confused pairs: 28, 12, 7 for 8 contexts with 1, 2, 3 summaries; 36, 16, 9 for 9 contexts; 6, 2, 1 for 4 contexts. All 9 equal the predictions. No `read` recovers more than `summary_count` contexts (at most 1, 2, 3). Control: 4 contexts with 4 and 5 summaries have 24 and 120 summary functions with no confused pair, and a `read` recovers all 4. |
| Counting, a table | 180 cases of alphabet size, length and bits: the most balanced summary confuses a pair exactly when `2 ^ bit_count` is below the number of contexts. For 2 tokens, length 5 and 3 bits: 48 of the 496 pairs. |

![Two panels. Left: the error of reading only the kept tokens, divided by the range, against the dropped share from 0 to 1, for 2500 random draws (blue, below the line) and for worst-case values (orange, on the line), with the Lean bound dropped share times range as a dashed green diagonal. Right: the fewest confused pairs over all summary functions against the number of summaries, for 4, 8 and 9 contexts, falling to 0 only when the summaries are as many as the contexts.](../positions-that-carry-over/long-context-dropped-share.png)

The graph is **measured**, from the first and the fifth rows, with the Lean
line **from the formula**. On the left, look at the blue cloud under the dashed
diagonal and at the orange points on it: random values fall well below the
bound, the worst-case values reach it. On the right, look at where each curve
meets the 0 on the vertical axis: only at as many summaries as contexts, 4, 8
and 9. Before that every curve is at 1 or more, as the third statement says.

Run it with `jupyter nbconvert --to notebook --execute --inplace
book/connection-to-transformers/positions-that-carry-over/long_context.ipynb`.

## What is not shown

- **A worst case over values.** The Lean bound is for values anywhere in the
  range. For particular values the error is smaller, 0.4 against 2.5 in the
  example. It is sharp for general weights. For softmax weights its sharpness is
  **measured** (ratio 1.000000 in every draw with the worst-case values), not
  proved in Lean.
- **That the dropped share is small is not proved.** It needs a statement about
  the scores. `every_token_gets_a_share` only gives each token at least
  `exp(-2 × score_bound) / token_count` of the weight, for scores of size at
  most `score_bound`, so with bounded
  scores the dropped share is not small unless few tokens are dropped or the
  scores are spread out. For a real retriever it is **open**.
- **Dropping by score, not by position.** The bound fits top-k selection and
  retrieval. It does not fit windows, strides or global tokens.
- **The kept average is renormalised.** Keeping the kept weights without
  dividing by the kept share is a different operation, and its error is not
  bounded by this statement. The notebook's control breaks the bound in every
  draw.
- **One head at one position.** It says nothing about many layers, where the
  error of one layer is the input of the next.
- **Retrieval is attention at zero temperature** is a reading (**argued**). The
  Lean has no softmax, no embeddings and no search. A real retriever finds the
  passages approximately, and its scores need not be the weights of a model.
- **A summary here is a function on sets.** Whether a language model's summary
  keeps what its answers need is not touched. Map-reduce and compaction have no
  theorem here. A summary of a summary is a summary of the original, and the
  same statements apply to the composite, but that is not stated separately.
- **Fixed size and equal weight.** The counting is for contexts of exactly
  `context_length` tokens, with all contexts counted alike. A summary that
  grows with the context is not covered. Real contexts are not equally likely,
  so a summary can keep nearly all of the likely ones.
- **That a question needs the two confused contexts told apart is not proved.**
  If the answer is the same for both, the summary loses nothing for it.
- **The model is a simplified one.** Weights and values are given, nothing is
  trained, and no real model was run. The notebook's models are small and
  random.

## Check yourself

1. Four passages have weights 0.5, 0.3, 0.1, 0.1 and values 8, 2, 6, 4, in the
   range 0 to 10. Keep the first two. What are the kept average, the average
   over everything, the error and the bound?
2. Contexts are 4 tokens from 3 possible tokens, and a summary takes 64 values
   (6 bits). Must two contexts share a summary? How many contexts can a `read`
   from summaries back to contexts get right at most?
3. Contexts are 3 tokens, each `a` or `b`, and the summary is the number of
   `a`s. Does the summary lose anything for the answer "the number of `b`s"?
   For the answer "the first token"?

**Answers.** (1) The kept share is 0.5 + 0.3 = 0.8 and the dropped share is
0.2. The kept average is `(0.5 × 8 + 0.3 × 2) / 0.8` = `4.6 / 0.8` = 5.75. The
average is `4 + 0.6 + 0.6 + 0.4` = 5.6, so the error is 0.15. A second route:
`0.1 × (6 - 5.75) + 0.1 × (4 - 5.75)` = 0.025 - 0.175 = -0.15. The bound is
`0.2 × 10` = 2, by `dropping_tokens_moves_the_average_by_at_most_the_dropped_share`.
(2) There are `3 ^ 4` = 81 contexts and 64 is fewer, so by
`two_contexts_get_the_same_summary_when_there_are_too_few_summaries` two
different contexts share a summary. By `at_most_one_context_per_summary_can_be_recovered`
a `read` gets at most 64 of the 81 right. (3) The number of `b`s is 3 minus
the number of `a`s, so there is a `read`, and by
`summary_loses_nothing_when_the_answer_depends_only_on_what_it_keeps` nothing
is lost. For the first token, `a a b` and `b a a` both have two `a`s and
different first tokens, so there is a confused pair with different answers, and
no `read` exists.

## Our contributions

No new result: this chapter states a bound for top-k averaging and a counting argument for summaries. What is added here is a proof written in Lean.

- **New proof in Lean.** The dropped-share bound and the pigeonhole bound on recovering contexts from
  summaries; the proofs checked by Lean
  (`dropping_tokens_moves_the_average_by_at_most_the_dropped_share`,
  `at_most_one_context_per_summary_can_be_recovered`) were written for this book. **proved**.
- **Known.** The error of truncating and renormalising a weighted average, as in top-k sparse attention
  (Zhao and others 2019) and retrieval (Lewis and others 2020), and the pigeonhole principle.

## Bibliography

- [@lewis2020rag]
- [@zhao2019explicit]
- [@child2019sparse]
- [@dean2004mapreduce]

Previous: [Keeping what was computed](../keeping-what-was-computed/README.md) · Next: [A state instead of a context](../a-state-instead-of-a-context/README.md)
