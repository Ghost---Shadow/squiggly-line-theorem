# A state instead of a context

**In the repository:**
[`LongContextState.lean`](../keeping-what-was-computed/LongContextState.lean),
[`RecurrentRate.lean`](RecurrentRate.lean),
[`ChronoGate.lean`](ChronoGate.lean),
notebook [`recurrent_rate.ipynb`](recurrent_rate.ipynb),
note [`long-context-state.md`](../long-context-state/README.md),
notebook [`long_context.ipynb`](../positions-that-carry-over/long_context.ipynb).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md) and [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) (slope, and the memory cell), the chapter [Positions that carry over](../positions-that-carry-over/README.md)
for relative positions, and the chapters [Attending to less: long context, part 2](../attending-to-less/README.md) and [Keeping what was computed](../keeping-what-was-computed/README.md) for the reach and the cache.

> **Why it matters.** A fixed-size state forgets. This page says how a gate must be set to remember, in
> a simplified model.
>
> **Where it fits.** The fifth of the long context chapters. [The prompt: saying it again, and working
> in steps](../the-prompt/README.md) closes them.

This is the fifth chapter on long context. The chapters before it keep the
whole context and read less of it, or store it better. This one asks how a
model can carry the past forward instead of reading it again. There are two
ways here. A **state** is a fixed set of numbers that every step updates with
a gate. A **carried cache** hands the stored states of the segment before to
the next segment. The proofs are narrow, and each is for a simplified model.
The first says what a gate must be if the state is to remember anything. The
second says which positions a query can be influenced by.

Each statement is marked. **Proved**: checked by Lean in the files named
above. **Argued**: written out in plain English in the note, not in Lean.
**Measured**: the notebook's output only. **Open**: neither proved nor
refuted here. **Recollected**: from memory, not proved here.

## The idea

The memory cell of the chapter [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) is one number. At every step it is multiplied
by a **forget gate**, a number that is not negative, and a term from the input
is added: `forget_gate × cell + input_gate × candidate`. A gate of 1 keeps the
cell as it is, an open gate that is a skip through time. Take two memories
that start apart and give both the same inputs. The input terms are the same
for both, so they cancel in the difference, and the gap between the memories
is multiplied by the forget gate at every step. After `step_count` steps it is
multiplied by all the gates together. Say the cell **remembers a fraction
`threshold`** if the gap at the end is at least `threshold` times the gap at
the start.

Recurrent models and state-space models are built on a state like this
(**recollected**, no source named here). The question is how much a gate may
forget and still let the cell remember.

> If a memory cell remembers a fraction `threshold` of a difference over
> `step_count` steps, its forget gates fall short of 1 by at most
> `log(1 / threshold)` in all. With one gate for every step, that gate is at
> least `threshold ^ (1 / step_count)`, and no smaller gate works. The
> shortfall of that gate is between `log(1 / threshold) / (step_count +
> log(1 / threshold))` and `log(1 / threshold) / step_count`. For a carried
> cache, `layer_count` layers reach every position up to `layer_count ×
> segment_length` back, and none further than `(layer_count + 1) ×
> segment_length` back.

(**Proved**, with the limits in "What is not shown".)

## An example you can do by hand

- **A gate applied three times.** Let `forget_gate` be 1/2 and `input_gate`
  be 1, with the candidates 0.7, -0.3 and 0.2 on the three steps. One memory
  starts at 1 and one at 0. The first goes 1, 1.2, 0.3, 0.35. The second goes
  0, 0.7, 0.05, 0.225. The gaps are 1, 0.5, 0.25, 0.125, which is
  `1/2 × 1/2 × 1/2` = 1/8 of the start gap. Other inputs give the same gaps.
- **Gates that differ.** Take 10 steps, nine gates of 1 and one gate of 1/2.
  The product is 1/2, so half the gap is kept. The shortfalls add to 0.5, and
  `log(1 / (1/2))` = `log 2` = 0.6931 is not less than that.
- **How near to 1.** Let `threshold` be 1/2 and `step_count` be 10, with one
  gate for every step. A gate of 0.9 keeps `0.9 ^ 10` = 0.3487, too little.
  The gate that keeps exactly 1/2 is `0.5 ^ (1 / 10)` = `exp(-0.6931 / 10)` =
  0.9330, a shortfall of 0.0670. The bounds of "The statement" are
  `0.6931 / 10.6931` = 0.0648 and `0.6931 / 10` = 0.0693, and 0.0648 is below
  0.0670, which is below 0.0693.
- **A carried cache.** Cut the positions into segments of
  `segment_length` = 4. The query at position 9 is in segment 2, since
  `9 / 4` rounds down to 2. A layer reads every earlier position of its own
  segment, itself included, and all of the segment before. One layer reads
  positions 4 to 9, which reach back 5. Two layers read positions 0 to 9,
  which reach back 9. For one layer `1 × 4 ≤ 5 < 2 × 4`, and for two layers
  `2 × 4 ≤ 9 < 3 × 4`. Positions 10 and 11 are later and are never read.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: a signal of size 1 shrinking to 1/2, 1/4 and 1/8 as a gate of 1/2 is applied three times, drawn as boxes with the factor between them; a number line of the shortfall, 1 minus the gate, for remembering half over 10 steps, where the needed shortfall 0.0670 lies between the limits 0.0648 and 0.0693; and 12 positions cut into segments of 4, where the query at position 9 reaches positions 4 to 9 after one layer and positions 0 to 9 after two.](../positions-that-carry-over/diagram-a-state-instead-of-a-context.png)

*Diagram of the example above, drawn from its numbers by the notebook [`diagrams_long_context.ipynb`](../positions-that-carry-over/diagrams_long_context.ipynb); it is a schematic, not a measurement. Look at the heights of the blue boxes: every step cuts them by the same factor. In the bottom panel look at where the coloured cells start: one more segment back for each layer.*

## The statement

`RUN_CELL` runs the memory cell for `step_count` steps, given the forget
gates, the input gates and the candidates as a number for each step. This is
the property of remembering.

```lean
def REMEMBERS_A_FRACTION
    (threshold : ℝ)
    (start_gap : ℝ)
    (end_gap : ℝ) : Prop :=
  threshold * |start_gap| ≤ |end_gap|
```

The first statement is for gates that may differ from step to step.

```lean
theorem remembering_a_difference_bounds_the_total_gate_shortfall
    (forget_gates : ℕ → ℝ)
    (input_gates : ℕ → ℝ)
    (candidates : ℕ → ℝ)
    (step_count : ℕ)
    {threshold : ℝ}
    (threshold_is_positive : 0 < threshold)
    (forget_gates_are_not_negative : ∀ step, 0 ≤ forget_gates step)
    {cell : ℝ}
    {other_cell : ℝ}
    (memories_differ : cell ≠ other_cell)
    (remembered : REMEMBERS_A_FRACTION threshold (cell - other_cell)
      (RUN_CELL forget_gates input_gates candidates step_count cell
        - RUN_CELL forget_gates input_gates candidates step_count
            other_cell)) :
    let total_shortfall := ∑ step ∈ Finset.range step_count,
      (1 - forget_gates step)
    let allowed_shortfall := log (1 / threshold)  -- the gates multiply to at least `threshold`; take logarithms
    total_shortfall ≤ allowed_shortfall := by
```

*Read aloud:* if two different memories keep at least `threshold` of their
gap over `step_count` steps, the shortfalls `1 - forget_gates step`, added
over the steps, are at most `log (1 / threshold)`.

`ℕ → ℝ` is a number for each step, `∑ step ∈ Finset.range step_count` adds
over the steps 0 to `step_count - 1`, and `log` is the natural logarithm. The
gates are given numbers. The Lean does not say how a model chooses them.

The second statement is for one gate used at every step. The quote leaves out
the hypotheses, which are those of the theorem above with `fun _ => gate` in
place of the gates, and `step_count` positive.

```lean
theorem a_constant_gate_must_be_at_least_the_root_of_the_threshold

    let smallest_gate := threshold ^ (1 / (step_count : ℝ))  -- gives exactly `threshold` after `step_count` steps
    smallest_gate ≤ gate := by
```

*Read aloud:* a constant gate that remembers a fraction `threshold` over
`step_count` steps is at least the `step_count`-th root of `threshold`.

`a_constant_gate_must_be_within_log_over_step_count_of_one` gives the shortfall
form, `1 - gate ≤ log (1 / threshold) / step_count`. The root is not only a
bound: by `the_root_gate_remembers_exactly_the_threshold` that gate leaves
exactly `threshold` times the start gap, so no gate below it remembers.

The third statement says what "about 1 over `step_count`" means.

```lean
theorem the_shortfall_of_the_root_gate_is_between_two_log_bounds
    {step_count : ℕ}
    (step_count_is_positive : 0 < step_count)
    {threshold : ℝ}
    (threshold_is_positive : 0 < threshold)
    (threshold_is_at_most_one : threshold ≤ 1) :
    let bound := log (1 / threshold)
    let shortfall := 1 - threshold ^ (1 / (step_count : ℝ))
    let lower_limit := bound / (step_count + bound)
    let upper_limit := bound / step_count
    let above_lower_limit := lower_limit ≤ shortfall
    let below_upper_limit := shortfall ≤ upper_limit
    above_lower_limit ∧ below_upper_limit := by
```

*Read aloud:* for a threshold of at most 1, the shortfall of the smallest
gate lies between `bound / (step_count + bound)` and `bound / step_count`.

**A common misunderstanding.** "The gates must be within about 1 over
`step_count` of 1" is a loose phrase, and the theorem is the sandwich above.
The two limits differ by the factor `1 + bound / step_count`, which is near 1
only when `step_count` is much larger than `bound`. For `step_count` 10 and
`threshold` 1/2 the factor is 1.0693. Also, these are conditions the gates
must meet. The Lean does not say that gates of this size are enough for any
task, only that without them the gap between two memories is gone.

The fourth statement is about a carried cache. `GET_SEGMENT_NUMBER` is the
segment of a position, the position divided by `segment_length` and rounded
down. `GET_CARRIED_CACHE_PATTERN` is the set of positions a layer reads: from
the start of the previous segment up to the position. `GET_REACHED_POSITIONS`
(the chapter [Attending to less: long context, part 2](../attending-to-less/README.md)) is the set of positions that an output can depend on after some
layers.

```lean
theorem carried_cache_reach_is_the_positions_at_most_layer_count_segments_back
    {segment_length : ℕ}
    (segment_length_is_positive : 0 < segment_length)
    (layer_count : ℕ)
    (query : ℕ)
    (other : ℕ) :
    let reads := fun _ : ℕ => GET_CARRIED_CACHE_PATTERN segment_length
    let query_segment := GET_SEGMENT_NUMBER segment_length query
    let other_segment := GET_SEGMENT_NUMBER segment_length other
    let is_reached :=
      other ∈ GET_REACHED_POSITIONS reads (layer_count + 1) query
    let is_not_later := other ≤ query
    let is_near :=
      query_segment ≤ other_segment + (layer_count + 1)  -- at most `layer_count + 1` segments back
    let is_earlier_and_near := is_not_later ∧ is_near
    is_reached ↔ is_earlier_and_near := by
```

*Read aloud:* after `layer_count + 1` layers that all read the carried
pattern, a position is reached exactly when it is not later than the query
and its segment is at most `layer_count + 1` segments before the query's.

The theorem is written for `layer_count + 1` layers so that there is at least
one. Two consequences are named in the Lean. Every position that is not later
and at most `layer_count × segment_length` back is reached
(`carried_cache_reaches_everything_within_layer_count_times_segment_length`),
and every reached position is fewer than `(layer_count + 1) × segment_length`
back (`carried_cache_reach_is_less_than_layer_count_plus_one_segments`), both
for `layer_count` of at least 1. So the reach is `layer_count` segments, up to
one segment more, depending on where the query sits in its segment.
`carried_cache_stack_reads_only_its_reach` says what this means for a stack:
change the input at any position outside the reach and the output at the
query does not change. One layer is `position_is_read_when_it_is_earlier_and_at_most_one_segment_back`.

**A common misunderstanding.** "A model with a carried cache uses every
position in its reach." The statement is an upper bound on what the output
can depend on. It says nothing about whether a trained model depends on the
far positions, and the Lean does not claim it.

## Why it is true

**The product of gates.** For two memories, the end gap is the start gap times
the product of the gates, because the input terms are the same and cancel
(`memory_gap_after_many_steps_is_product_of_gates`, the chapter [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md)). Remembering
says that product is at least `threshold`. So it is positive, and no gate is 0.
Take logarithms: the sum of the `log` of the gates is at least `log
threshold`. For any positive number, `1 - number ≤ -log(number)`, because the
line `number - 1` lies above the curve `log(number)`. So each shortfall is at
most minus the logarithm of its gate. Add them: the total shortfall is at most
minus the logarithm of the product, which is at most `-log threshold`, and
that is `log (1 / threshold)`.

**One gate.** If every gate is the same, remembering says `gate ^ step_count ≥
threshold`. Take the `step_count`-th root of both sides. For the gate that is
the root, the product is exactly `threshold`, so nothing smaller works.

**The sandwich.** Call `bound / step_count` the `ratio`. The root gate is
`exp(-ratio)`. The upper limit is `exp(-ratio) ≥ 1 - ratio`. For the lower
limit, `exp(ratio) ≥ 1 + ratio` gives `exp(-ratio) ≤ 1 / (1 + ratio)`, so the
shortfall is at least `ratio / (1 + ratio)`, which is
`bound / (step_count + bound)`.

**The reach.** One layer reads a position exactly when it is not later and
its segment is the query's or the one before. For more layers the proof is an
induction on the number of layers. If a position is reached after one more
layer, the last layer reads some position that reaches it after the others.
That position is in the query's segment or the one before, so the position is
at most one segment further back. In the other direction, take a position
exactly the right number of segments back. Go through the start of the
previous segment, which is read, and then the same number of segments back
minus one. The two bounds follow with whole-number division: the query is less
than one segment past the start of its own, and the other position is not
before the start of its own.

## How large a learning rate a recurrent weight allows

The sections above say what a gate must be. This one asks how large a step of
gradient descent may be when the weight that carries the state is trained. The
model is the smallest one that has the difficulty: **one weight**, used at
every step, `state = weight × state + input`, with the input 1 at the start and
nothing after. After `step_count` multiplications the state is
`weight ^ step_count`, and the loss is half the squared error to
`target_weight ^ step_count`.

By hand: take a target weight of 2 and 3 steps. The output is 8 (no unit). Its
slope in the weight is `3 × 2^2` = 12 output per unit of weight, the square of
that is 144, and the largest stable rate is `2 / 144` = 1/72. With 10 steps the
slope is `10 × 2^9` = 5120 and the rate falls to about 7.6e-8.

For a weight near the target, gradient descent closes in when the rate times
the squared slope is below 2 and moves away when it is above 2.

```lean
theorem a_recurrent_weight_is_stable_below_two_over_the_squared_slope_of_its_power_and_unstable_above
    (step_count : ℕ) (target_weight rate : ℝ)
    (rate_is_positive : 0 < rate)
    (slope_of_the_power_is_not_zero : (step_count : ℝ) * target_weight ^ (step_count - 1) ≠ 0) :
    let curvature := ((step_count : ℝ) * target_weight ^ (step_count - 1)) ^ 2
    let step := fun weight : ℝ =>
      weight - rate * (((step_count : ℝ) * weight ^ (step_count - 1))
        * (weight ^ step_count - target_weight ^ step_count))
    (2 < rate * curvature →
      ∀ᶠ weight in 𝓝[≠] target_weight, |weight - target_weight| < |step weight - target_weight|) ∧
    (rate * curvature < 2 →
      ∀ᶠ weight in 𝓝[≠] target_weight, |step weight - target_weight| < |weight - target_weight|) := by
```

*Read aloud:* the largest rate of one recurrent weight is 2 over the square of
`step_count × target_weight ^ (step_count - 1)`. (**Proved**, for weights near
the target.) Why it is true: at the target the error is zero, so the slope of
one step of gradient descent is 1 minus the rate times the squared slope of the
output, and a step with a slope above 1 in size pushes nearby weights away. For
a target weight above 1 the ceiling falls geometrically with the number of
steps, which is the "exploding gradient" of recurrent networks (**recollected**:
Bengio and others 1994, Pascanu and others 2013 [@pascanu2013difficulty]). For a target weight of 1 it
falls as 2 over `step_count` squared.

An LSTM does not train the gate itself. It trains a **bias**, and the gate is
`sigmoid(bias)`, between 0 and 1. For a cell whose gate depends on its bias
alone, every rate below 2 is stable, at every number of steps.

```lean
theorem the_bias_of_a_forget_gate_is_stable_at_every_rate_below_two_whatever_the_number_of_steps
    (step_count : ℕ) (step_count_is_positive : 0 < step_count)
    (target_bias rate : ℝ) (rate_is_positive : 0 < rate) (rate_is_below_two : rate < 2) :
    let gate := fun bias : ℝ => Real.sigmoid bias
    let output := fun bias : ℝ => gate bias ^ step_count
    let output_slope := fun bias : ℝ =>
      (step_count : ℝ) * gate bias ^ (step_count - 1) * (gate bias * (1 - gate bias))
    let step := fun bias : ℝ => bias - rate * (output_slope bias * (output bias - output target_bias))
    ∀ᶠ bias in 𝓝[≠] target_bias, |step bias - target_bias| < |bias - target_bias| := by
```

*Read aloud:* at any rate between 0 and 2, gradient descent on the forget bias
closes in on a target bias from nearby, however many steps the output is after.
(**Proved**.) Why it is true: the slope of `gate ^ step_count` in the bias is
`step_count × gate ^ step_count × (1 - gate)`, and that is at most 1
(`step_count_times_gate_power_times_one_minus_gate_is_at_most_one`).

**Measured** ([`recurrent_rate.ipynb`](recurrent_rate.ipynb), no randomness, the
predictions in [`PREDICTIONS-recurrent-rate.md`](PREDICTIONS-recurrent-rate.md),
all three held): with a target weight of 1.2 and 5, 10, 20 and 40 steps, 200
steps of gradient descent at 0.9 of the ceiling end at under 1e-9 of the
starting distance, and at 1.1 of it at more than 3000 times that distance. At
rate 1.9 the forget bias never ends further than it started, for gates 0.5, 0.9
and 0.99; for the gate 0.5 at 20 and 40 steps it hardly moves, because the
slope there is nearly zero (the "vanishing gradient").

![Two panels. Left: the largest stable rate of a recurrent weight on a log axis against the number of steps, falling steeply for target weight 1.2, slowly for 1.0, and for 0.9 first falling and then rising. Right: the distance to the target weight over 200 steps of gradient descent at 0.9 and 1.1 of the ceiling; the first falls and the second jumps up and stays up.](recurrent-rate.png)

What this does not say: nothing about a whole LSTM or RNN, where many weights
act together, the gates read the input and the inputs go on. The rate of such a
network is **open** here. If the recurrent weights are frozen and only the
read-out is trained, the model is linear in the trained weights and the ceiling
of the chapter on [the largest step](../../connection-to-how-training-works/the-largest-step/README.md)
is for that case (**argued**).

## What it explains

Models with a state of fixed size forget by a gate, and the question of how
long they can remember is common (**recollected**: recurrent and state-space
models). In this cell the proof says how near 1 a gate has to be: for one gate
and a threshold of 1/e, which is 0.37, within 1 over `step_count`. A gate that
forgets one part in ten leaves, after 10 steps, 0.3487 of the gap.

**Chrono initialisation** is a way of setting the forget gates at the start of
training (Tallec and Ollivier 2018, checked against the paper in
[`long-context-sources.md`](../long-context-sources/README.md), row
22). Its equation 16 sets the forget bias to the logarithm of a number drawn
uniformly between 1 and `expected_range - 1`, where `expected_range` is the
expected range of the long-term dependencies. The experiments of the paper
take it equal to the length of the sequence. A gate whose input is that bias
alone is `number / (1 + number)`, so its shortfall is `1 / (1 + number)`, which
lies between `1 / expected_range` and 1/2 (**proved**):

```lean
theorem chrono_gates_are_within_one_over_the_span_of_one
    {longest u step_count : ℝ} (u_at_least_one : 1 ≤ u) (u_at_most : u ≤ longest - 1)
    (span_pos : 0 < step_count) :
    (1 / longest ≤ 1 - GATE_AT_THE_START u ∧ 1 - GATE_AT_THE_START u ≤ 1 / 2) ∧
      (1 - GATE_AT_THE_START u ≤ 1 / step_count ↔ step_count - 1 ≤ u) := by
```

The shortfall is at most `1 / step_count` exactly for the draws from `step_count − 1` on, a stretch of
length `expected_range − step_count` out of `expected_range − 2`
(`the_draws_that_remember_form_a_stretch_of_known_length`, **proved**). The unit drawn at
`step_count − 1` keeps between `exp(−step_count / (step_count − 1))` and `1/e` of a memory after
`step_count` steps (**proved**):

```lean
theorem the_chrono_gate_for_a_span_keeps_about_one_over_e_after_that_many_steps
    (step_count : ℕ) (at_least_two : 2 ≤ step_count) :
    let kept := GATE_AT_THE_START ((step_count : ℝ) - 1) ^ step_count
    Real.exp (-((step_count : ℝ) / ((step_count : ℝ) - 1))) ≤ kept ∧ kept ≤ Real.exp (-1) := by
```

So chrono initialisation and the bound above agree in scale: for every span up to `expected_range`
some units start with a gate within `1 / span` of one. This is about the start of training with a
zero input and state. The paper's reason for the method is another one, and nothing here proves
that the method works.

The cache part belongs to Transformer-XL and models like it (**recollected**): the
stored states of the segment before are read by the next one, and the reach of
the model grows with the number of layers. The proof says what the growth is
in the model below: `layer_count` segments for `layer_count` layers, up to
one more. A state of fixed size is also the bottleneck of the chapter [Putting less in](../putting-less-in/README.md): the
counting of contexts against summaries applies to the state.

## How this meets the squiggly line

It uses slope (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) and the way slopes multiply through layers (the chapter [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md)). The slope of the memory cell in its own earlier value is the forget gate
(`cell_slope_is_the_forget_gate`, the chapter [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md)), and over `step_count` steps
the slopes multiply: the product of the gates is how much of a difference
survives. Remembering is a lower bound on that product, so the proof is the
slope idea turned round. A gate that forgets a little at each step has a small
slope through time. The reach is the other end: an output that does not
change when an input is changed has slope 0 in that input. Nothing here
concerns the other two claims of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), closer to every label and no
better in expected loss.

## Run it yourself

The notebook `book/connection-to-transformers/positions-that-carry-over/long_context.ipynb` (its Experiment 8
and Graph 4) runs the memory cell as a loop on two start values with the same
random inputs, finds the smallest gate by bisection on the loop, and finds the
reach of the carried cache by boolean products of the read matrices. It
trains nothing. Its predictions are written in its cells before each run. Every
number below is printed by the notebook. This is evidence and not a proof: the
Lean proves, the notebook measures.

| Claim | Measured |
|---|---|
| The product of gates | 8 pairs of a constant gate (0.5 to 0.999) and a step count (1 to 1000), random inputs: largest gap between the measured fraction and `gate ^ step_count` 3.2e-15. Control: the guess `1 - step_count × (1 - gate)` is off by up to 4.01. |
| The total shortfall | 2000 random lists of gates, some above 1: the sum of the shortfalls is at most `log(1 / fraction kept)` in all, smallest slack 2.261e-06; the fraction kept equals the product of the gates to a relative gap of 1.3e-11. Control: with a claimed threshold ten times too high the inequality fails in 2000 of 2000. |
| The smallest gate | Found by bisection on the loop in 54 cases (9 step counts, 6 thresholds): equal to `threshold ^ (1 / step_count)` to 1.8e-15, and inside the sandwich in all 54 (largest violation 0.0). The shortfall times `step_count` over `bound` is 0.9954 to 0.9999 at 1000 steps. Control: a gate with shortfall `2 × bound / step_count` keeps less than the threshold in 40 of 40 cases. |
| The reach of a carried cache | 8 segment lengths (1 to 8) and 6 layer counts, 90 positions: the reach equals the set of the statement at all 48 pairs, and both inequalities hold. The farthest distance is exactly `layer_count × segment_length + query % segment_length`, so it takes every value from `layer_count × segment_length` to `(layer_count + 1) × segment_length - 1`. The example, segment length 4 and query 9: 4 to 9 after one layer, 0 to 9 after two. Control: without the cache, 6 layers reach at most 3 back, not 24. |
| The reach in a random stack | Segment length 4, 1 to 3 layers, 40 positions: changing the input outside the reach changes the output by at most 0.0e+00. Inside the reach (6, 10 and 14 of 40 positions) it changes the output in at least 99 % of the weight draws (smallest fraction 1.0000). |

The graph is **measured**, and from the formula where it says so. On the left,
look at the three curves and the grey line at 0.1: each falls below it at 22,
230 and 2302 steps for the gates 0.9, 0.99 and 0.999. On the middle panel, look
at the dots against the shaded band: every dot is inside it, and from 300 steps
on each is at least 0.996 of the upper line, so the shortfall times `step_count`
over `bound` is close to 1. On the right, look at the filled and hollow marks
against the dashed lines: the smallest and the largest farthest distance
sit on the dashed lines at `layer_count × segment_length` and just under
`(layer_count + 1) × segment_length`, and the crosses at 3 are the control
without the cache.

![Three panels. Left: the fraction of the difference between two memories kept by a constant forget gate of 0.9, 0.99 and 0.999 against the number of steps on a log axis, with the threshold 0.1 as a grey line. Middle: the shortfall of the smallest workable gate times steps over bound for the threshold 0.1 against the number of steps, with the Lean sandwich as a shaded band. Right: the farthest position reached by a carried cache against the number of layers for segment lengths 4 and 8, with the control that stays at 3.](../positions-that-carry-over/long-context-gates.png)

Run it with `jupyter nbconvert --to notebook --execute
--inplace book/connection-to-transformers/positions-that-carry-over/long_context.ipynb`.

## What is not shown

- **A cell of one number.** The Lean is about the memory cell `UPDATE_CELL`:
  one number, a forget gate, an input gate and a candidate for each step. A
  recurrent model has many cells, the gates come from the input, and what the
  model has to remember is not "the difference between two memories". That a
  task needs this kind of remembering is **argued**.
- **Necessary, not enough.** The theorems say what the gates must be for the
  gap between two memories to survive. Whether gates of that size are enough
  for any task is not shown.
- **State-space models.** Mamba has a gate that comes from the input, and S4
  has one fixed decay per step, the constant-gate case (**recollected**; the
  note says so for Mamba and S4 and no theorem here is about either model).
  A model with many state numbers gets one bound for each.
- **Chrono initialisation.** The agreement of scale at the start is proved. That the method helps
  training is not: the obstacle is that no theorem here follows the gates of many cells through
  training, only the one weight and the one bias of "How large a learning rate a recurrent weight
  allows".
- **The rate of a whole recurrent network.** Open. The obstacle: with many
  weights the curvature at a fit is a matrix built from products of the state
  matrix at every position, and with gates that read the input those products
  depend on the data. No bound for it is proved here.
- **The cache is the pattern.** The Lean stack has scores and values that are
  functions of the token values, with no position in them, and the same
  pattern in every layer. A real cache stores the states of the segment
  before. That it is the same function as this stack holds only if those
  stored states are what the stack computes at the same positions, with
  nothing in a score that depends on absolute position. That is why relative
  positions matter (the chapter [Positions that carry over](../positions-that-carry-over/README.md)). That a model with absolute positions breaks
  it is **argued**.
- **Reach is not use.** The reach is where information can come from, an
  upper bound. Whether a trained model uses a position that far back is not
  claimed.
- **One segment of cache.** The pattern keeps the one segment before. A longer
  cache is a different pattern and is not covered. Nor is the gradient stop
  of training, or any count of memory or time.
- **The model is a simplified one.** Weights, gates and patterns are given and
  nothing is trained. No experiment on a real model was done.

## Check yourself

1. A constant forget gate of 0.8 is used for 4 steps. What fraction of the gap
   between two memories does it keep, and can it remember a fraction 1/2?
2. The segment length is 5 and a stack has 3 layers that carry the cache. Which
   positions can the query at position 23 depend on, and can position 3?
3. A cell must remember a fraction 1/e over 200 steps with one gate. What must
   the gate be at least, and between which two numbers is its shortfall?

**Answers.** (1) The fraction is `0.8 ^ 4` = 0.4096. For a fraction 1/2 the
gate must be at least `0.5 ^ (1 / 4)` = 0.8409, by
`a_constant_gate_must_be_at_least_the_root_of_the_threshold`, and 0.8 is
below that. The same follows from the shortfall: 0.2 is more than
`log 2 / 4` = 0.1733, by
`a_constant_gate_must_be_within_log_over_step_count_of_one`. So it keeps
0.4096 and cannot remember 1/2. (2) With 3 layers, `layer_count` is 2 in
`carried_cache_reach_is_the_positions_at_most_layer_count_segments_back`. The
query is in segment `23 / 5` = 4, so a position `other` is reached when it
is not later than 23 and 4 is at most `other / 5 + 3`, that is `other / 5` is
at least 1, so `other` is at least 5. The positions 5 to 23 are reached,
19 positions, which reach back at most 18, between `3 × 5` = 15 and
`4 × 5` = 20. Position 3 is in segment 0 and is not reached, so by
`carried_cache_stack_reads_only_its_reach` changing the input there does not
change the output at 23. (3) Here `bound` is `log(1 / (1/e))` = 1, so by
`a_constant_gate_must_be_at_least_the_root_of_the_threshold` the gate is at
least `exp(-1 / 200)` = 0.99501. By
`the_shortfall_of_the_root_gate_is_between_two_log_bounds` the shortfall is
between `1 / 201` = 0.004975 and `1 / 200` = 0.005. (It is 0.0049875.)

**Where it comes from** (recollected): the forget gate [@gers2000forget], chrono initialisation [@tallec2018warp] and the segment recurrence of Transformer-XL [@dai2019transformerxl].

## Our contributions

No new result: this chapter states how near one a forget gate must be, how far a carried cache reaches, and how large a learning rate one recurrent weight allows. What is added here are proofs written in Lean.

- **New proof in Lean.** The bound on the total shortfall of forget gates and the reach of a carried
  cache; the proofs checked by Lean (`remembering_a_difference_bounds_the_total_gate_shortfall`,
  `carried_cache_reach_is_the_positions_at_most_layer_count_segments_back`) were written for this book.
  **proved**.
- **New proof in Lean.** The largest stable rate of one recurrent weight, and that the bias of a
  forget gate is stable at every rate below 2
  (`a_recurrent_weight_is_stable_below_two_over_the_squared_slope_of_its_power_and_unstable_above`,
  `the_bias_of_a_forget_gate_is_stable_at_every_rate_below_two_whatever_the_number_of_steps`).
  **proved**. That gradients through time grow or vanish geometrically is known.
- **New proof in Lean.** The shortfall of a chrono-initialised forget gate lies between one over the span and
  one half, and the share of units that start within one over `n` of one; the proofs checked by Lean
  (`chrono_gates_are_within_one_over_the_span_of_one`,
  `the_draws_that_remember_form_a_stretch_of_known_length`) were written for this book. **proved**. The
  facts are elementary.
- **Known.** Decay through a forget gate as a product of gates (the LSTM with a forget gate, Gers and
  others 2000), chrono initialisation (Tallec and Ollivier 2018) and the segment recurrence of
  Transformer-XL (Dai and others 2019).

## Bibliography

- [@gers2000forget]
- [@tallec2018warp]
- [@dai2019transformerxl]
- [@pascanu2013difficulty]

Previous: [Putting less in](../putting-less-in/README.md) · Next: [The prompt: saying it again, and working in steps](../the-prompt/README.md)
