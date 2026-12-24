# Positions that carry over

**In the repository:**
[`LongContextBounds.lean`](LongContextBounds.lean),
[`LongContextPositions.lean`](LongContextPositions.lean),
notes [`long-context-bounds.md`](../long-context-bounds/README.md) and
[`long-context-positions.md`](../long-context-positions/README.md),
notebook [`long_context.ipynb`](long_context.ipynb).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md), [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) and [Attention](../../fundamentals-attention/attention/README.md).

> **Why it matters.** A model trained on short contexts meets new positions on long ones. This page says
> what can and cannot be promised there.
>
> **Where it fits.** The start of the long context pages, using the chapter on
> [Nearness](../../the-squiggly-line-theorem/nearness/README.md). [Long context: stretched positions,
> slow clocks, and attention as random waves](../long-context-positions/README.md) holds the plain
> English behind it.

A model is trained on contexts up to some length and then used on longer ones.
The tokens are the same kind of thing, but the positions and the gaps between
them are new inputs, and the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md) says what a model does on a new input: only
its slope limit is certain. This chapter takes three habits of people who
extend context and asks what is proved about each. The proved results are
small and exact, and the section "What is not shown" is part of the result.

Each statement is marked. **Proved**: checked by Lean in the files named above.
**Argued**: written out in plain English in a note, not in Lean. **Measured**:
the notebook's output only. **Open**: neither proved nor refuted here.
**Recollected**: the name of a method, not proved here.

## The main claim

> A head that reads only the gap gives the same output when every token is
> moved along, if the positions it reads move too. With a penalty per step the
> shares of all tokens beyond a distance limit add up to at most a geometric
> tail. Stretching every position by `trained_length / new_length` puts every
> gap of the longer context inside the trained range, and makes the code of
> position less steep, so a reader needs more slope to tell neighbours apart.
> A clock that turned once within the trained length has shown every phase.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: the four tokens the, cat, sat and on at positions 2 to 5 and again at positions 7 to 10, with the query reading the others at gaps 3, 2, 1 and 0 and getting the same scores, minus 3, 3, 0 and 2, in both windows; a number line of gaps 0 to 8 with the trained length 4, where the new gaps 5 to 8 become 5/2, 3, 7/2 and 4 after the stretch by 1/2; and three clock circles, a fast clock that shows every phase by position 4, a slow clock that shows phases never seen at positions 5, 6 and 7, and the same slow clock stretched, whose positions stay on the half circle already seen.](diagram-positions-that-carry-over.png)

In Lean, the first sentence of the claim, that a head reading only the gap does not change under a shift:

```lean
theorem relative_attention_layer_does_not_change_under_a_shift
    (score : Value → Value → ℤ → ℝ)
    (value : Value → Value)
    (reads : ℤ → Finset ℤ)
    (shift : ℤ)
    (reads_move_with_the_shift : ∀ position,
      reads (position + shift)
        = (reads position).image fun other => other + shift)
    (inputs : PositionedSequence Value)
    (position : ℤ) :
    let layer           := APPLY_ATTENTION_BY_GAP score value reads
    let shifted_output  := layer (SHIFT_TOKENS shift inputs) (position + shift)
    let plain_output    := layer inputs position
    shifted_output = plain_output := by
```

The pages after this one are details, and optional:

- [Long context: stretched positions, slow clocks, and attention as random waves](../long-context-positions/README.md)
- [Attending to less: long context, part 2](../attending-to-less/README.md)
- [Long context: five more bounds](../long-context-bounds/README.md)
- [Keeping what was computed](../keeping-what-was-computed/README.md)
- [Long context: the dropped share and the key-value cache](../long-context/README.md)
- [Putting less in](../putting-less-in/README.md)
- [Long context: putting less in, and carrying a state](../long-context-state/README.md)
- [A state instead of a context](../a-state-instead-of-a-context/README.md)
- [The prompt: saying it again, and working in steps](../the-prompt/README.md)
- [Long context: the recollected names checked against their sources](../long-context-sources/README.md)
- [The position-score transformer](../position-score-transformer/README.md)
- [A continuous Q, K and V: thinning the keys](../thinned-keys/README.md)
- [Looped transformers, as the wind tunnel in a loop](../looped-transformers/README.md)
- [Test-time compute: three ways to spend more on one question](../test-time-compute/README.md)

## The idea

Three habits, each with a name from the literature (all **recollected**, with the
source check of
[`long-context-sources.md`](../long-context-sources/README.md)).

- **Read only the gap.** In rotary embeddings (**recollected**: Su and others
  2021, RoFormer [@su2021roformer]) the score of a pair of tokens depends on how far apart they
  are. A relative bias (**recollected**: Raffel and others 2019, the T5 paper [@raffel2019t5]) adds
  one number per gap to the score. A **score that reads only the gap** gives
  the same number to a pair wherever the pair sits.
- **Charge for distance.** ALiBi (**recollected**: Press, Smith and Lewis 2021 [@press2021alibi])
  takes an amount off the score for each step of distance, with a slope fixed
  before training. A **penalty per step** makes far tokens score low.
- **Stretch the positions.** Position interpolation (**recollected**: Chen and
  others 2023 [@chen2023positional]) scales the position indices down to the length seen in
  training. YaRN (**recollected**: Peng and others 2023 [@peng2023yarn]) does it by parts and adds
  a temperature on the scores; none of that is proved here.

A **share** is a token's softmax weight (the chapter [Attention](../../fundamentals-attention/attention/README.md)): positive, and the shares
in one head add to 1. The **trained length** is the longest context seen in
training and the **new length** the longer one it is used on.

> A head that reads only the gap gives the same output when every token is
> moved along, if the positions it reads move too. With a penalty per step the
> shares of all tokens beyond a distance limit add up to at most a geometric
> tail. Stretching every position by `trained_length / new_length` puts every
> gap of the longer context inside the trained range, and makes the code of
> position less steep, so a reader needs more slope to tell neighbours apart.
> A clock that turned once within the trained length has shown every phase.

(**Proved**, with the limits in "What is not shown".)

## An example you can do by hand

- **A score that reads the gap.** Four tokens at positions 2 to 5: `the`,
  `cat`, `sat`, `on`. The query is `on` at position 5. Let the score be a
  bonus for the key token minus the gap, with the bonuses `the` 0, `cat` 5,
  `sat` 1, `on` 2 (illustrative). The gaps are 3, 2, 1, 0, so the scores are
  `0 - 3` = -3, `5 - 2` = 3, `1 - 1` = 0 and `2 - 0` = 2. Move the four tokens
  5 places along, to positions 7 to 10. The gaps are `10 - 7`, `10 - 8`, `10 - 9`,
  `10 - 10`: 3, 2, 1, 0 again, so the scores are the same. The shares are
  `exp(score)` over the sum 0.0498 + 20.0855 + 1 + 7.3891 = 28.5244:
  0.0017, 0.7042, 0.0351, 0.2590, in both windows.
- **A score that reads the position.** Use the bonus plus 0.2 for each place of
  the key. In the first window the scores are 0.4, 5.6, 1.8, 3.0, in the second
  1.4, 6.6, 2.8, 4.0. Each moved by `0.2 × 5` = 1.
- **A penalty per step.** Let `penalty_per_step` be `log 2` = 0.6931, so
  `exp(-penalty_per_step)` = 1/2, and let the rest of the score be 0. The
  weights of the tokens at distances 0, 1, 2, ... are 1, 1/2, 1/4, ... Take 8
  tokens and `distance_limit` 3. The sum of all weights is 255/128. The far
  tokens (distances 4 to 7) have `1/16 + 1/32 + 1/64 + 1/128` = 15/128. Their
  share is 15/255 = 1/17 = 0.0588. The limit of "The statement" is
  `(1/2) ^ 4 / (1 - 1/2)` = 1/8 = 0.125, so the share is below it. With
  endlessly many tokens the share would be `(1/8) / 2` = 1/16 = 0.0625.
- **Reading only the near tokens.** Give the near tokens the value 0 and the
  far ones the value 1, so the range is 1. The average over all tokens is the
  far share, 0.0588. The average over the near tokens alone is 0. They differ by
  0.0588, at most `0.125 × 1`.
- **The stretch.** Trained length 4, new length 8, stretch `4 / 8` = 1/2. The
  gaps 5, 6, 7, 8 are new. They become 2.5, 3, 3.5, 4, all at most 4.
- **The price.** Let a position code move by at most `code_slope` = 1 for a
  gap of 1, and let a reader have to separate two neighbours (gap 1) by at
  least 0.5. Without the stretch it needs slope at least `0.5 / (1 × 1)` = 0.5.
  With it, `0.5 / (1/2 × 1 × 1)` = 1: twice, which is `8 / 4`.
- **Clocks.** A clock turning 1/4 of a circle per step has turned once by
  position 4. One turning 1/8 per step has turned half a circle by position 4,
  and at position 5, 6, 7 it is at 5/8, 6/8, 7/8 of a circle, phases it never
  showed. Stretched by 1/2 it turns 1/16 per step, and position 8 is at 1/2.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: the four tokens the, cat, sat and on at positions 2 to 5 and again at positions 7 to 10, with the query reading the others at gaps 3, 2, 1 and 0 and getting the same scores, minus 3, 3, 0 and 2, in both windows; a number line of gaps 0 to 8 with the trained length 4, where the new gaps 5 to 8 become 5/2, 3, 7/2 and 4 after the stretch by 1/2; and three clock circles, a fast clock that shows every phase by position 4, a slow clock that shows phases never seen at positions 5, 6 and 7, and the same slow clock stretched, whose positions stay on the half circle already seen.](diagram-positions-that-carry-over.png)

*Diagram of the example above, drawn from its numbers by the notebook [`diagrams_long_context.ipynb`](diagrams_long_context.ipynb); it is a schematic, not a measurement. Look at the two rows of score boxes: they are equal because the gap from each token to the query is the same in both windows. Then look at the clocks: the red dots are positions whose phase the slow clock never showed within the trained length.*

The second item is a warning against a quick reading. Every score moved by the
same number, 1, and a softmax ignores a number added to every score (the
shares are the same). So this example shows that the scores change with
absolute position, not that the shares do. The chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) and the Lean say the
sharper thing: a learned table of positions ties no two positions together.

## The statement

The first statement is the shift. `PositionedSequence` is a value at every whole
number, so a shift has no edge. `SHIFT_TOKENS shift inputs` moves each token
`shift` places along. `score` reads the query token, the key token and the gap,
and nothing else.

```lean
theorem relative_attention_layer_does_not_change_under_a_shift
    (score : Value → Value → ℤ → ℝ)
    (value : Value → Value)
    (reads : ℤ → Finset ℤ)
    (shift : ℤ)
    (reads_move_with_the_shift : ∀ position,
      reads (position + shift)
        = (reads position).image fun other => other + shift)
    (inputs : PositionedSequence Value)
    (position : ℤ) :
    let layer           := APPLY_ATTENTION_BY_GAP score value reads
    let shifted_output  := layer (SHIFT_TOKENS shift inputs) (position + shift)
    let plain_output    := layer inputs position
    shifted_output = plain_output := by
```

*Read aloud:* if what a query reads moves with the shift, then the output of the
layer at `position + shift` on the moved tokens is its output at `position` on
the tokens as they were.

`reads` is the set of positions each query reads. `window_moves_with_the_shift`
says that the window of the `width` positions before a query, and the query,
satisfies the hypothesis, and `relative_head_does_not_change_under_a_shift` is
the same for one head. The reason is one line: the gap
`(position + shift) - (other + shift)` is `position - other`
(`rotary_score_depends_on_position_gap` of the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) says a rotary score reads
the gap, and `relative_bias_does_not_change_under_a_shift` says a bias on the
gap does).

The second statement is the penalty. The token `distance` steps back has the
score `other_part distance - penalty_per_step × distance`, with
`GET_SCORES_WITH_PENALTY`. `GET_FAR_TOKENS distance_limit` are the tokens more
than `distance_limit` steps back, and `APPLY_SOFTMAX` is the softmax of the chapter [Attention](../../fundamentals-attention/attention/README.md).
`GET_FAR_SHARE_LIMIT` is
`exp(2 × bound) × exp(-penalty × (distance_limit + 1)) / (1 - exp(-penalty))`.

```lean
theorem far_tokens_get_a_share_that_falls_geometrically
    {context_length : ℕ}
    (context_is_not_empty : 0 < context_length)
    (distance_limit : ℕ)
    (penalty_per_step : ℝ)
    (bound_on_other_part : ℝ)
    (penalty_is_positive : 0 < penalty_per_step)
    (other_part : Fin context_length → ℝ)
    (other_part_is_bounded : ∀ distance,
      |other_part distance| ≤ bound_on_other_part) :
    let scores    := GET_SCORES_WITH_PENALTY penalty_per_step other_part
    let far_share := ∑ token ∈ GET_FAR_TOKENS distance_limit,
      APPLY_SOFTMAX scores token
    let limit     :=
      GET_FAR_SHARE_LIMIT penalty_per_step bound_on_other_part distance_limit
    far_share ≤ limit := by
```

*Read aloud:* when each step takes `penalty_per_step` off the score and the rest of
the score is at most `bound_on_other_part` in size, all the tokens beyond
`distance_limit` together get a share of at most the limit, which falls by the
factor `exp(-penalty_per_step)` for each step of `distance_limit`.

`reading_only_near_tokens_is_close_to_reading_all` adds that averaging real
values in a range with these shares, and again with only the near tokens (their
shares scaled to add to 1), gives two numbers that differ by at most the limit
times the range of the values.

![Largest far share found by search, in solid lines, and the Lean limit from the formula, in dashed lines, against the distance limit, on a log axis, for the penalties 0.1, 0.25, 0.5, 1 and 2 per step, with the rest of the score at most 1 in size and 1500 tokens](long-context-far-share.png)

The graph is **measured**, and the dashed lines are **from the formula**. Look at
each solid line under the dashed line of the same colour, and at the purple pair
(penalty 1), which run almost together: the limit is close for a large penalty.
For penalty 0.1 the blue dashed line is above 1 at the left, where the limit
says nothing.

The third statement is the stretch. The stretched position is
`GET_STRETCHED_POSITION trained_length new_length position`, which is
`position × (trained_length / new_length)`.

```lean
theorem stretched_positions_put_every_gap_inside_the_trained_range
    {trained_length : ℝ}
    {new_length : ℝ}
    (trained_length_is_positive : 0 < trained_length)
    (new_length_is_at_least_trained : trained_length ≤ new_length)
    (position : ℝ)
    (other_position : ℝ)
    (gap_is_in_the_new_range : |position - other_position| ≤ new_length) :
    let stretched_position :=
      GET_STRETCHED_POSITION trained_length new_length position
    let other_stretched   :=
      GET_STRETCHED_POSITION trained_length new_length other_position
    let gap               := |position - other_position|
    let stretched_gap     := |stretched_position - other_stretched|
    let stretch           := trained_length / new_length
    let gap_is_scaled     := stretched_gap = gap * stretch  -- `stretch ≥ 0` comes out of `| |`
    let gap_is_trained    := stretched_gap ≤ trained_length
    gap_is_scaled ∧ gap_is_trained := by
```

*Read aloud:* two positions at most `new_length` apart are, after stretching,
`stretch` times as far apart, and so at most `trained_length` apart.

`stretched_positions_stay_inside_the_trained_range` says a position between 0 and
`new_length` goes to one between 0 and `trained_length`, and
`stretching_positions_slows_every_clock` says that stretching the positions and
keeping the frequency gives the same angle as keeping the positions and
multiplying the frequency by the stretch. This is the squeeze of the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md), on
positions. For the price,
`stretched_position_code_is_less_steep` says a position code with slope limit
`code_slope` has, once stretched, slope limit `stretch × code_slope`, and
`telling_neighbours_apart_takes_more_slope_after_stretching` turns that into a
**lower bound** on the slope of any reader that must tell two positions apart.
The "reader" is any function of the code with a slope limit (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)).

**A common misunderstanding.** "After the stretch the model has seen every gap,
so it is as good on the long context as on the short." The statement says that no
gap is new. It does not say the model was good on the old gaps, that it was trained
on every gap up to the trained length, or that the stretched neighbours are still
told apart: that is the price above.

The fourth statement is about clocks. `LIFT_BY_FOURIER frequency position` is the
lift of the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md): the angle `frequency × position`, as a point of the circle,
which is its **phase**.

```lean
theorem slow_clock_misses_a_phase_inside_the_trained_range
    {trained_length : ℝ}
    {new_length : ℝ}
    {frequency : ℝ}
    (frequency_is_positive : 0 < frequency)
    (trained_length_is_positive : 0 < trained_length)
    (clock_is_slow_in_the_trained_length :
      frequency * trained_length < 2 * π)
    (clock_turns_once_in_the_new_length :
      2 * π ≤ frequency * new_length) :
    ∃ position ∈ Set.Icc 0 new_length,
      ∀ trained_position ∈ Set.Icc 0 trained_length,
        LIFT_BY_FOURIER frequency trained_position
          ≠ LIFT_BY_FOURIER frequency position := by
```

*Read aloud:* a clock that has not turned once within the trained length, but does
within the new length, shows at some position of the longer context a phase
that no trained position shows.

The other side is `fast_clock_shows_every_phase_inside_the_trained_range`: if
`frequency × trained_length` is at least `2 × π`, the phase at every position,
however far, is the phase at some trained position.
`stretched_clock_shows_only_phases_seen_in_training` says that after the stretch
no clock, fast or slow, shows a new phase. `fast_clock_covers_its_band_within_the_trained_length`
is the coverage form, with the threshold `π` (the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), `COVERS_WITHIN`).
In the example a quarter turn per step is the frequency `π / 2`, and `π / 2 × 4`
= `2 × π`: fast. An eighth of a turn is `π / 4`, with `π / 4 × 4` = `π` below
`2 × π` and `π / 4 × 8` = `2 × π`: slow, and the hypotheses hold exactly.

## Why it is true

**The shift.** Both outputs are a sum over the tokens read, weighted by
`exp(score)`. The tokens read at `position + shift` are the tokens read at
`position`, carried along (the hypothesis, through `Finset.image`, which is injective for
a shift). Each pair keeps its gap, so each score, each weight and each value is the
same. Nothing else enters.

**The tail.** Each far token has a weight of at most `exp(bound) × exp(-penalty × distance)`,
and the far distances are `distance_limit + 1`, `distance_limit + 2`, ..., a
geometric series with ratio `exp(-penalty)`, which adds up, even without end, to
`exp(-penalty × (distance_limit + 1)) / (1 - exp(-penalty))`. The softmax
denominator is at least the weight of the token at distance 0, which is at least
`exp(-bound)`. Dividing gives the factor `exp(bound) / exp(-bound)` = `exp(2 × bound)`.
For reading only the near tokens, the dropped share of an average
(`dropping_tokens_moves_the_average_by_at_most_the_dropped_share`) is replaced by this
limit.

**The stretch.** The stretched gap is `gap × stretch`, because `stretch` is not
negative. With the gap at most `new_length` this is at most
`new_length × (trained_length / new_length)` = `trained_length`. For the price,
the code of two stretched positions is at most `code_slope` times their gap
apart, and that gap is `stretch` times the gap before. The reader's outputs differ
by at most `reader_slope` times the distance of the codes. So the needed difference
is at most `reader_slope × stretch × code_slope × gap`, and solving for
`reader_slope` gives the bound.

**The clocks.** A phase is an angle up to whole turns. Fast: the angle at any
position is some whole turns plus a rest below `2 × π`, and the trained position
`rest / frequency` is at most `2 × π / frequency`, at most `trained_length`, and has the
same phase. Slow: take the angle halfway between `frequency × trained_length` and
`2 × π`, a position in the new range that no trained angle matches. If one did, the
cosine of the difference of the two angles would be 1, but the difference lies strictly
between `-2 × π` and 0, and the cosine is 1 only at whole turns.

## What it explains

Each habit has a reason in these terms, in a simplified model. A score that reads
only the gap is the reason people can say that a pattern learned near the start of a
context is the same pattern anywhere (**argued**, from the proved shift). A penalty
per step trades reach for stability: the far tokens get almost no share, so a longer
context changes the output by little, and for the same reason the head cannot
read far (**argued**). Stretching puts the gaps back inside what was trained. And the
clocks say which frequencies need it: a clock that has turned once within the
trained length shows nothing new, so it is natural to leave it alone and to squeeze
the slow ones (**argued**; the proof is that a fast clock shows no new phase, not that
leaving it alone works). YaRN's rule is a ramp in the number of turns
`trained_length / wavelength`, with no change above one end of the ramp and full
interpolation below the other end (**recollected**: Peng and others 2023, from the
source check [@peng2023yarn]), and `2 × π ≤ frequency × trained_length` is the edge at which that
number is 1.

## How this meets the squiggly line

The stretch is the squeeze of the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) applied to positions: sideways, so that
the slope limit is multiplied (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)), here as `stretch × code_slope`. The price
is the one the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md)'s squeeze already had, a steeper reader. The clocks are the lift
of the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md), and a slow clock is a low frequency, the kind of wave that a squeezed
sine becomes. The shift theorem is about new inputs (the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md)): it removes one kind of
newness, the place, and leaves the other, the gap. The head is an average (the chapter [Attention](../../fundamentals-attention/attention/README.md)).
Nothing here concerns the other two claims of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), closer to every label and no
better in expected loss.

## Run it yourself

The notebook `book/connection-to-transformers/positions-that-carry-over/long_context.ipynb` builds the scores and
shares of one head from random numbers (seeded), and compares them with the Lean
formulas. It trains nothing. Its predictions and stop rules are in its cells, written
before each run. It has 57 `[PASS]` lines and 2 `[MISS]` lines. One `[MISS]` is this page's,
described below. The other and most of the `[PASS]` lines
belong to other chapters (the reach of Experiment 6 is the chapter [Attending to less: long context, part 2](../attending-to-less/README.md)). This is evidence
and not a proof: the Lean proves, the notebook measures. No experiment was run for the
stretch or the clocks (A3): the diagram of this chapter is a schematic.

| Claim | Measured |
|---|---|
| The shift (A1) | Window of 6 positions, 300 tokens, 40 queries against 80 nonzero shifts, 3200 pairs: largest difference 0.0, all 3200 exactly equal. Control, a code per absolute position added to each token: the output differs by more than 1e-6 in 100.0 % of the pairs (median difference 4.54). |
| The tail (A2) | 864 settings (9 penalties, 4 bounds, 8 distance limits, 3 context lengths), 121 score lists each: largest measured far share over the limit 0.997521, never above 1. The adversarial scores (rest of the score at the bound beyond the limit, at minus the bound before it) give the largest share, and equal `(1 - exp(-penalty)) / (1 + q × (exp(2 × bound) - 1))` with `q` = `exp(-penalty × (distance_limit + 1))` (excess 1.3e-14). Control: without the factor `exp(2 × bound)` the limit is exceeded in 357 of 864 settings, by up to 54.5 times. |
| The tail, by penalty | Largest ratio at penalty 0.01, 0.05, 0.1, 0.25, 0.5, 1, 2, 3, 6: 0.00995, 0.04877, 0.09516, 0.22120, 0.39347, 0.63212, 0.86466, 0.95021, 0.99752, equal to `1 - exp(-penalty)` at every one. |
| Reading only the near tokens | Penalty 1, bound 1, 200 tokens, distance limits 2, 5, 10, 20: largest error over `limit × range` 0.6321, over `far share × range` 1.000000 (never above). Control, near tokens not renormalised and values moved up by 100: above the limit in 2003 of 2004 draws. |
| The graph | 305 points, 5 penalties, distance limit 0 to 60: the largest far share found is below the Lean limit at all 305 (largest ratio 0.8647). At 65 points the limit is above 1. |

The graph in "The statement" comes from the tail rows. The table shows how close
the limit is: the ratio is `1 - exp(-penalty)` (and lower with a larger bound),
so for a small penalty the limit is far above the measured share. At penalty 0.01 it
is about a hundred times above, `1 / 0.00995` = 100.5.

**The miss.** One prediction failed.

- *The prefix pattern.* The prediction, written before the run, was that a head
  reading the positions `0 .. query` (the start of the sequence, which does not move
  with the shift) would give a different output after the shift in at least 99 % of
  the 3200 pairs. **Measured**: 98.3 % (0.9831), median difference 0.12. The notebook
  prints it as a `[MISS]` line, with the threshold left at 99 %. (The stop rule of the
  first run halted the notebook here; since 23 Dec 2026 the cell records the miss and
  goes on, so that the whole notebook runs.)
  The Lean says nothing about this case, so the miss does not touch a theorem. It
  says that for this head, in 1.7 % of the pairs, the shift did not change the
  output by more than 1e-6.

Run it with `jupyter nbconvert --to notebook --execute --inplace
book/connection-to-transformers/positions-that-carry-over/long_context.ipynb`.

## What is not shown

- **A1 holds on a window that moves with the shift.** The theorem needs the
  positions read at `position + shift` to be those at `position` moved along. A window
  does. The prefix `0 .. query` of a causal head on the natural numbers does not:
  shifting the sequence adds tokens in front, which the head then reads. So the theorem
  does not apply to it, and the measured control agrees only in 98.3 % of the pairs,
  below the 99 % predicted. A context that starts at a marked token taken as position 0 is
  covered.
- **A1 and absolute positions.** If a code of absolute position is added to the tokens
  before the layer, the theorem does not apply (the notebook's control).
  A stack of such layers is not stated: it is **argued** to follow when each layer has
  the property. Rotary scores are covered only through the chapter [The lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) statement
  `rotary_score_depends_on_position_gap`, read as a score of the gap (**argued**), and
  no Lean here mentions rotary. Gaps longer than any seen in training are new inputs, **open**.
- **A2 is loose for a small penalty.** The bound is above 1 when
  `penalty × (distance_limit + 1)` is small beside `2 × bound`, and it is about a hundred
  times above the measured share at penalty 0.01. The note's first version said it was
  not loose by a large factor, and it was corrected on 2 Dec 2026. The penalty is given,
  not learned. That `exp(2 × bound)` is needed is **open**: the search reached 0.95021 of
  the limit for penalties up to 3, a search and not a proof. One head, one position, one
  layer, with the tokens already numbered by distance.
- **A3's price is a lower bound on a reader's slope.** It says that a reader who must
  tell two stretched positions apart by `needed_difference` cannot have a slope below
  `needed_difference / (stretch × code_slope × gap)`. It does not say a reader needs
  that much, that a trained model gets it, or fails to. The bound is not shown to be
  reached, and the slope `code_slope` of the rotary code is not computed.
- **A3 clocks.** That a fast clock shows no new phase is proved. That a model whose fast
  clocks are left alone does well, and that the methods that squeeze only the slow clocks
  work for this reason, is **argued**. One run has since been made on a small trained model
  ([Stretched positions and slow clocks](../long-context-positions/README.md), 3 seeds): stretching
  only the slow clocks gave 0.998 of the answers at twice the trained length and stretching every
  clock gave 0.992 (**measured**), so the predicted advantage of leaving the fast clocks alone
  **failed** there. YaRN's ramp and temperature are not in the Lean and
  the formulas were not checked here. A clock sees one position at a time, while a score
  uses a gap. The training positions are the whole interval of real numbers, not whole
  numbers seen with some frequency.
- **The same Lean file** also proves that attention weights for keys of one length are an
  average of random cosines (`attention_weight_is_the_average_of_random_waves_of_the_distance_over_their_total`).
  It is another item and not in this chapter, and it is not how the Performer works.
- **The model is a simplified one.** Scores and values are given, not trained. Everything
  is for the reals, one head at a time, with patterns fixed beforehand. Nothing here says
  how a trained model behaves at a million tokens, and there is no bound on rounding error.

## Check yourself

1. Tokens `x`, `y`, `z` sit at positions 10, 11, 12, with the bonuses 1, 4, 2. The
   query is `z`, and the score is the bonus of the key minus the gap. What are the
   three scores, and what are they after moving everything 100 places along?
2. Let `penalty_per_step` be `log 2`, the rest of the score 0, and `distance_limit`
   5. What is the limit of the far share, and what is the exact far share for 8
   tokens?
3. Trained length 100 and new length 400. What does the stretch do to a gap of 300?
   A clock turns 1/50 of a circle per step, another 1/200: which can show a new phase in the
   longer context, and what changes after the stretch?

**Answers.** (1) The gaps are 2, 1, 0, so the scores are `1 - 2` = -1, `4 - 1` = 3 and
`2 - 0` = 2. At positions 110, 111, 112 the gaps are the same, so the scores are
-1, 3, 2 again, by `relative_attention_layer_does_not_change_under_a_shift` (the window of
3 positions moves with the shift, by `window_moves_with_the_shift`). (2) The limit is
`exp(0) × (1/2) ^ 6 / (1 - 1/2)` = `(1/64) / (1/2)` = 1/32 = 0.03125, by
`far_tokens_get_a_share_that_falls_geometrically`. The weights are 1, 1/2, ..., 1/128 for
distances 0 to 7, summing to 255/128. The far tokens are at distances 6 and 7, with
`1/64 + 1/128` = 3/128. The share is 3/255 = 1/85 = 0.0118, below 0.03125. (3) The stretch
is `100 / 400` = 1/4, so the gap 300 becomes 75, at most 100, by
`stretched_positions_put_every_gap_inside_the_trained_range`. The clock of 1/50 turn
per step has `100 / 50` = 2 turns within the trained length, at least one, so it shows no
new phase, by `fast_clock_shows_every_phase_inside_the_trained_range`. The clock of 1/200
turn has a half turn within the trained length and `400 / 200` = 2 turns within the new
one, so by `slow_clock_misses_a_phase_inside_the_trained_range` some position of the
longer context shows a phase never seen. After the stretch it turns 1/800 per step and
shows none, by `stretched_clock_shows_only_phases_seen_in_training`.

## Our contributions

Nothing here is a new method: the page proves small exact facts about three known habits for long
contexts, and reports one failed prediction.

- **Negative result.** The prediction, written before the run, that a head reading the fixed prefix
  of a sequence would give a different output after a shift in at least 99 per cent of 3200 pairs
  **failed**: it did in 98.3 per cent.
- **New proof in Lean.** With a penalty per step of distance, all tokens beyond a limit get a share
  that falls geometrically in the limit; and a clock that has not turned once in the trained
  length shows a new phase in a long enough context. The proofs checked by Lean
  (`far_tokens_get_a_share_that_falls_geometrically`,
  `slow_clock_misses_a_phase_inside_the_trained_range`) were written for this book. **proved**.
- **Known.** Relative and rotary position scores, which read only the gap (Raffel and others 2019;
  Su and others 2021), and the distance penalty of ALiBi (Press, Smith and Lewis 2021).
- **Known.** Position interpolation and YaRN, which rescale positions to the trained range (Chen
  and others 2023; Peng and others 2023).

## Bibliography

- [@su2021roformer]
- [@raffel2019t5]
- [@press2021alibi]
- [@chen2023positional]
- [@peng2023yarn]

Previous: [Attention](../../fundamentals-attention/attention/README.md) · Next: [Attending to less: long context, part 2](../attending-to-less/README.md)
