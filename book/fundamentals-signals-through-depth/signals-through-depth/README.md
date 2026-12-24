# Signals through depth

**Proofs:** [`VanishingGradients.lean`](VanishingGradients.lean), [`Gain.lean`](Gain.lean), [`Activations.lean`](Activations.lean), [`SkipAndNorm.lean`](SkipAndNorm.lean).
**Experiments:** [`signals_through_depth.ipynb`](signals_through_depth.ipynb), with the predictions written before the runs in [`PREDICTIONS-signals-through-depth.md`](PREDICTIONS-signals-through-depth.md).
**In the repository:** the chapter [Skips and normalisation](../../fundamentals-skips-and-normalisation/skips-and-normalisation/README.md) goes through `SkipAndNorm.lean`.

> **Why it matters.** A deep network is only worth having if something arrives at the other end of it, going
> forward and coming back.
>
> **Where it fits.** The page before asked how deep and how wide to make a network. This one asks what the
> starting weights must be so that the depth can be used.
>
> Start the weights so that the signal keeps its size from layer to layer. If every layer multiplies the
> size by the same **gain**, `n` layers multiply it by `gain ^ n`: below one it dies exponentially, above
> one it grows without limit. That arithmetic is **proved** in Lean, and so are facts about single pieces:
> a sigmoid's slope is at most one quarter, a plate never lengthens light, a stack of plates passes the
> gradient back through the same plates, a fold keeps half of a symmetric signal.
>
> What is **not** proved is that a real network layer has one gain. On real networks of width 512 the
> ReLU sizes and gradients followed the gain closely. A tanh network above gain one did **not** blow up
> going forward, because tanh saturates; its gradient did.
>
> Does gain one train where the others do not? In part. A 100-layer tanh network trained at gains 1 and 1.1
> and not at 0.9. A 100-layer ReLU network trained at **no** gain tried, though gain one got furthest. Those
> predictions that failed are reported as failed.

**How to read this page.** Sections 1 and 2 give the idea and an example by hand. Sections 3 to 14 are one
theorem, or one short chain of theorems, each: plain words, the Lean statement, why it is true, and a
measured picture with a control that fails. They are ordered by how many theorems of the repository they
rest on, most first. Sections 15 and 16 measure real networks. Section 17 says what to do with it, and a last section
has four more theorems from `Depth.lean`. Read a
theorem's plain words first and its Lean statement only if you want the exact hypotheses.

**Prerequisites.** Powers, and `exp`. The chapters
[Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md),
[One factor, again and again](../../a-map/one-factor/README.md) and
[The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md).
The words *slope* and *strength* also have pictures in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem, named), **measured** (from the notebook),
**argued** (a reason in words), **recollected** (from the literature, not checked here) or **open**.

## The main claim

> If every layer multiplies the size of a signal by the same gain, `n` layers multiply it by `gain
> ^ n`: below one it dies exponentially, and above one it grows without limit. So the starting
> weights should keep the size from layer to layer.

**The picture** is in [2. An example you can do by hand](#2-an-example-you-can-do-by-hand), and **the Lean statement** is in [5. A gain below one dies](#5-a-gain-below-one-dies).

![A diagram in three parts drawn by the notebook from the numbers of the example. Top: a dot of size 1 passing through layers 0 to 50 in steps of ten at gains 1.1, 1 and 0.9, ending at 117, 1 and 0.00515. Bottom left: bars showing that the fold keeps 9 of the square of 3 and its mirror image keeps 4 of the square of minus 2. Bottom right: 100 inputs with weights of variance 0.02 entering one unit, then a fold, with gain 100 times 0.02 times one half equals 1.](gain-diagram.png)

In Lean, the part of the claim about a gain below one:

```lean
theorem gain_below_one_dies
    {gain : ℝ}
    (gain_nonneg : 0 ≤ gain)
    (layer_count : ℕ) :
    let signal_after_layers := gain ^ layer_count
    let decay_bound := Real.exp (-(layer_count * (1 - gain)))  -- 1 - gain <= exp (-gain), raised to the depth
    signal_after_layers ≤ decay_bound := by
```

The rest of this page is the detail.

## 1. The idea

For a long time deep networks were hard to train. The signal died on its way through the layers, or it
blew up, and the gradient did the same on its way back (Pascanu, Mikolov and Bengio study this for
recurrent networks, through time [@pascanu2013difficulty], read in the paper). Among the cures are careful
starting weights ([@glorot2010understanding; @he2015delving], read in the papers), skip connections and
normalisation ([@he2016deep; @ioffe2015batch], read in the papers).

In the picture of [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md)
this is one piece of arithmetic. Suppose each layer multiplies the size of the signal by a **gain**. After
`layer_count` layers the signal has been multiplied by `gain ^ layer_count`.

> Below a gain of one the signal dies exponentially with depth. Above one it grows without limit. Only a
> gain of one survives every depth.

(That is **proved** for a number raised to a power: Sections 5 and 14. That a layer of a network *is* such a
number is an assumption, tested in Section 15.)

## 2. An example you can do by hand

**Units.** A gain is a size after over a size before, so it has no unit, and
so has `gain ^ layers`. A signal and its square are in the unit of an
activation and that unit squared. A weight turns one activation into another
of the same unit, so a weight and its variance have no unit, and
`inputs × variance × 1/2` is a pure number. The answers in Check yourself are
shares, slope limits and variances, so none of them has a unit.

A gain of 0.9 sounds harmless. Over 50 layers it gives `0.9 ^ 50`, about 0.0052. The proved bound is
`exp(−50 × 0.1) = exp(−5)`, about 0.0067, and 0.0052 is below it. A gain of 1.1 over 50 layers gives
`1.1 ^ 50`, about 117. The proved floor is `1 + 50 × 0.1 = 6`, and 117 is above it.

A fold (ReLU) keeps the positive part. For a signal of 3 it keeps 3, with square 9. For −2 it keeps 0, and
the mirror image (the fold of the negated signal) keeps 2, with square 4. In both cases the two kept
squares add up to the square of the signal: `9 + 0 = 9` and `0 + 4 = 4`. So a fold of a signal that is as
often negative as positive keeps half the mean squared size.

A unit adds up 100 inputs. Give each weight variance `2 / 100 = 0.02`. The gain is
`100 × 0.02 × 1/2 = 1`.

![A diagram in three parts drawn by the notebook from the numbers of the example. Top: a dot of size 1 passing through layers 0 to 50 in steps of ten at gains 1.1, 1 and 0.9, ending at 117, 1 and 0.00515. Bottom left: bars showing that the fold keeps 9 of the square of 3 and its mirror image keeps 4 of the square of minus 2. Bottom right: 100 inputs with weights of variance 0.02 entering one unit, then a fold, with gain 100 times 0.02 times one half equals 1.](gain-diagram.png)

*Diagram of the example, drawn by the section "Diagrams" of the notebook. It is arithmetic, not a
measurement. Look at the top: the same multiplication at every layer.*

## 3. The gradient comes back through the same plates

**In plain words.** A polarizer plate keeps the part of the light along its axis. A stack of plates is a
linear network. Read the output along any direction `other_light`. You get the same number if you send
`other_light` back through the plates in the opposite order and read it against the input. That backward
trip is how a gradient travels.

```lean
theorem plate_acts_the_same_forwards_and_backwards
    (axis light other_light : Space) :
    let plate_on_left  := inner ℝ (PASS_THROUGH_PLATE axis light) other_light
    let plate_on_right := inner ℝ light (PASS_THROUGH_PLATE axis other_light)
    plate_on_left = plate_on_right := by
```

```lean
theorem gradient_comes_back_through_the_same_plates
    (axes : List Space)
    (light other_light : Space) :
    let forward_plates  := axes.map PASS_THROUGH_PLATE
    let backward_plates := axes.reverse.map PASS_THROUGH_PLATE
    let forward_reading :=
      inner ℝ (RUN_LAYERS forward_plates light) other_light
    let backward_reading :=
      inner ℝ light (RUN_LAYERS backward_plates other_light)
    forward_reading = backward_reading := by
```

*Read aloud:* the forward reading of the stack equals the backward reading of the reversed stack.

**Why it is true.** A plate acts the same way read from either side. One plate at a time is moved across
the inner product, and each move swaps the order.

**What this does and does not say.** It is the whole proved content of "the gradient follows the signal".
The hypotheses: the layers are plates (projections onto one direction, linear, with no weights and no
fold; the axes need not have length one). It says the gradient passes through the same operators
backwards. It does **not** give the size of a gradient. For layers with a fold, the backward pass must also
switch off where the forward pass was zero, and no theorem here covers that. That the gradient of a ReLU
network shrinks at the same rate as the signal is **measured**, in Section 15.

![Two scatter plots. Left, 300 stacks of 8 plates: reading with the plates reversed lies exactly on the diagonal against the forward reading, while the same order scatters off it. Right, 300 ReLU stacks of 4 layers: the backward reading with the forward switches lies on the diagonal, without the switches it scatters widely.](gradient-comes-back.png)

**Measured** (300 random stacks): reversed order matched to `6.9e-18`; the same order (control) was off by up
to `0.039`. For ReLU stacks, reading back through the transposed weights *without* the forward switches
(control) was off by a median of 7.0 times the value.

> **Key takeaway.** For a linear stack the gradient goes back through the same layers in reverse order. A
> fold adds switches that must be carried back too.

**Rests on 2 theorems of the repository:** `plate_acts_the_same_forwards_and_backwards`,
`running_two_stacks_is_running_one_after_the_other`.

## 4. Sigmoid layers shrink differences

**In plain words.** A sigmoid never has slope above one quarter. So a stack of `n` of them, with nothing in
between, has slope at most `(1/4) ^ n`. Ten layers: at most one over 1 048 576.

```lean
theorem sigmoid_slope_is_at_most_one_quarter
    (input : ℝ) :
    let slope   := sigmoid input * (1 - sigmoid input)
    let quarter : ℝ := 1 / 4  -- the product `s * (1 - s)` peaks at `s = 1 / 2`
    slope ≤ quarter := by
```

```lean
theorem sigmoid_is_no_steeper_than_one_quarter :
    let slope_limit : SlopeLimit := 1 / 4  -- the biggest value of the sigmoid's slope
    LipschitzWith slope_limit sigmoid := by
```

```lean
theorem sigmoid_layers_shrink_differences
    (layer_count : ℕ) :
    let stack_slope_limit : SlopeLimit := (1 / 4) ^ layer_count  -- each sigmoid shrinks by at least 4
    let stack := sigmoid^[layer_count]
    LipschitzWith stack_slope_limit stack := by
```

*Read aloud:* a stack of sigmoids has a slope limit of one quarter to the power of the number of layers.

**Why it is true.** The slope of a sigmoid is `output × (1 − output)`, largest at `output = 1/2`, where it
is `1/4`. A stack multiplies the slopes, as in
[The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md).

**The hypothesis to watch.** The proved stack has **no weights**. With a weight `w` in front of every
sigmoid the same product gives at most `(|w|/4) ^ n` (**proved**, [below](#also-proved-one-unit-layers-of-norm-g-and-weighted-sigmoid-stacks)). It is only an upper bound:
a large weight also pushes the next sigmoid into its flat part.

![Three panels. Left: the slope of one sigmoid peaks at exactly one quarter. Middle: the output gap over input gap of 100000 random pairs never passes 0.25. Right: on a log axis, the largest slope of 1 to 10 stacked sigmoids lies under the one quarter to the n line, and a stack with weight 8 lies above it for three layers and far below it from four layers on.](sigmoid-stack-slope.png)

**Measured:** one sigmoid's slope peaked at 0.25; 100 000 random pairs had gap ratios up to 0.25000; ten
layers had slope `3.9e-07` against the limit `9.5e-07`. The predicted control was that a weight of 8 in
every layer breaks `(1/4) ^ n` at every depth.

**That control failed.** A weight of 8 broke `(1/4) ^ n` only up to three layers: ten layers had slope
`3.6e-12`, far below the unweighted stack, because every sigmoid after the first is saturated. The argued
upper bound `(w/4) ^ n` held for `w` = 2, 4 and 8. A [follow-up](PREDICTIONS-signals-through-depth-followup.md),
written after this failure, shifts each sigmoid to `sigmoid(w h − w/2)`, which keeps `h = 1/2` fixed. Then
weight 8 gave slope 1024 after ten layers, which is `(8/4) ^ 10`, and weight 2 stayed below `(1/2) ^ n`.

![Largest slope against depth on a log axis for centred sigmoid stacks: weight 8 grows like two to the n, weight 2 shrinks, and the proved one quarter to the n line for weight 1 lies lowest.](sigmoid-weighted-stack.png)

> **Key takeaway.** Unweighted sigmoid layers lose at least a factor of four of slope each. Large weights with
> the right shifts can undo that; large weights alone need not.

**Rests on 2 theorems of the repository:** `sigmoid_slope_is_at_most_one_quarter`,
`sigmoid_is_no_steeper_than_one_quarter`.

## 5. A gain below one dies

**In plain words.** A gain that is not negative and is raised to the number of layers is at most
`exp(−layers × (1 − gain))`. For plates turned by the same angle each time the gain is the cosine of the
turn.

```lean
theorem gain_below_one_dies
    {gain : ℝ}
    (gain_nonneg : 0 ≤ gain)
    (layer_count : ℕ) :
    let signal_after_layers := gain ^ layer_count
    let decay_bound := Real.exp (-(layer_count * (1 - gain)))  -- 1 - gain <= exp (-gain), raised to the depth
    signal_after_layers ≤ decay_bound := by
```

```lean
theorem plates_vanish
    {turn_angle : ℝ}
    (cos_nonneg : 0 ≤ Real.cos turn_angle)
    (layer_count : ℕ) :
    let pass_fraction := Real.cos turn_angle
    let signal_after_layers := pass_fraction ^ layer_count
    let decay_bound := Real.exp (-(layer_count * (1 - pass_fraction)))
    signal_after_layers ≤ decay_bound := by
```

*Read aloud:* a gain raised to the number of layers is at most `exp` of minus the number of layers times one
minus the gain.

**Why it is true.** `1 − gain ≤ exp(−gain)` for any number. Write the gain as one minus `1 − gain`, raise to
the depth and use that step.

**The hypothesis to watch.** The gain is the factor by which each layer multiplies **the size** of the
signal. It is not the largest eigenvalue of the layer.

![Two panels on log axes. Left: the size after up to 300 layers of gain times an orthogonal matrix, for gains 0.5, 0.9 and 0.99, lies under the dashed bound, while a shearing matrix with eigenvalues 0.9 rises above it before falling. Right: the length of light through plates with fixed turns 0.1, 0.3 and 1.0 lies under the dashed bounds.](gain-below-one.png)

**Measured:** layers of gain times a random orthogonal matrix (gains 0.5, 0.9, 0.99, up to 300 layers) and
plates at turns 0.1, 0.3, 1.0 all stayed under the bound. Two controls broke it. The matrix
`[[0.9, 1], [0, 0.9]]` has both eigenvalues 0.9, yet reached size 3.89. Plates turned by π (cosine
below zero) left light of length 1.

> **Key takeaway.** A per-layer size factor below one loses the signal exponentially in the depth.

**Rests on 2 theorems of the repository:** `learning_does_run_out` (for both), `gain_below_one_dies` (for
`plates_vanish`).

## 6. Plates with a bypass blow up

**In plain words.** A plate with a bypass gives out the light plus what the plate passes. After `n` of them
on one axis the light is at least `2 ^ n` times as long as its first overlap with that axis. This is a skip
connection with nothing to hold it.

```lean
theorem bypass_plates_blow_up
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space)
    (plate_count : ℕ) :
    let overlap_size := |inner ℝ axis light|
    let light_after  := (PASS_THROUGH_SKIP_PLATE axis)^[plate_count] light
    let growth_bound : ℝ := 2 ^ plate_count * overlap_size  -- each bypass plate doubles the overlap
    growth_bound ≤ ‖light_after‖ := by
```

*Read aloud:* each bypass plate doubles the part along the axis.

**Why it is true.** The part along the axis goes through once and is added once, so it doubles. The
overlap is a lower bound for the length (Cauchy–Schwarz).

![Length of the light divided by two to the number of plates times the first overlap, for 200 lights. With the bypass it stays at or above 1. Without the bypass it falls like two to the minus n.](bypass-plates.png)

**Measured** (200 lights, up to 40 plates): the ratio of length to `2 ^ n × |first overlap|` was never below
1.000000. Without the bypass (control) it fell far below one.

> **Key takeaway.** A skip connection that only adds makes the gain larger than one.

**Rests on 2 theorems of the repository:** `part_along_the_axis_after_many_bypass_plates`,
`part_along_the_axis_doubles`.

## 7. A bypass and an amplifier: nothing is lost

**In plain words.** Put an amplifier after each plate that brings the light back to length one, and start the
light along the first axis. If each axis
is less than a right angle from the last, the light comes out along the last axis at full length, however
many plates there are.

```lean
theorem amplified_plates_lose_nothing
    {axes : PlateAxes Space}
    (axes_have_length_one : ∀ plate_index, ‖axes plate_index‖ = 1)
    (each_turn_is_under_a_right_angle :
      ∀ plate_index,
        0 < inner ℝ (axes (plate_index + 1)) (axes plate_index))
    (plate_count : ℕ) :
    let light_after_plates := PASS_THROUGH_NORMED_PLATES axes plate_count
    let last_axis          := axes plate_count
    light_after_plates = last_axis := by
```

*Read aloud:* amplified plates turn the light without loss.

**Why it is true.** The plate keeps a positive multiple of its axis. The amplifier turns that multiple into
exactly the axis. Repeat.

![Two panels for 200 random stacks in eight dimensions. Left: the median length of the light stays at 1 with amplifiers and falls exponentially without. Right: the distance of the output from the last axis is about 1e-16 when all turns are under 90 degrees and 2 when the last axis is flipped.](amplifier-holds.png)

**Measured:** the output was at most `2.5e-16` from the last axis. Controls: without amplifiers the length
after 60 plates was at most `4.4e-33`; with the last axis flipped (a turn above a right angle) the output
was at distance 2.0.

> **Key takeaway.** Holding the gain at exactly one, by rescaling at every layer, survives any depth.

**Rests on 2 theorems of the repository:** `plate_and_amplifier_turn_without_loss`,
`plate_keeps_length_of_the_overlap`.

The three rows of plates side by side (**proved**, for plates):

| layer | gain | what happens with depth | theorem |
|---|---|---|---|
| plate | at most one | cannot grow; with a fixed turn it dies | `plate_never_lengthens_the_light`, `plates_vanish` |
| plate with a bypass | two along the axis | blows up | `bypass_plates_blow_up` |
| plate with an amplifier | held at one | survives | `amplified_plates_lose_nothing` |

## 8. The fold keeps half, and He's factor two

**In plain words.** The part a fold keeps and the part it would keep of the mirror image add up to the
whole squared size. So if a signal is as often negative as positive, the fold keeps half. A unit that adds
`input_count` inputs with weights of variance `2 / input_count` then has a gain of one.

```lean
theorem fold_splits_the_squared_size_in_two
    (signal : ℝ) :
    let kept_square   := max signal 0 ^ 2                          -- a fold lets the signal through if positive, else gives 0
    let mirror_square := max (-signal) 0 ^ 2                       -- the same fold on the mirror image keeps the negative part
    let whole_square  := signal ^ 2
    kept_square + mirror_square = whole_square := by               -- one of the two parts is always 0
```

```lean
theorem fold_keeps_half_of_a_symmetric_signal
    {signal : RandomSignal Outcomes}
    (kept_square_has_mean :                                        -- `Integrable`: its average exists
      Integrable (fun outcome => max (signal outcome) 0 ^ 2)
        outcome_distribution)
    (mirror_square_has_mean :
      Integrable (fun outcome => max (-signal outcome) 0 ^ 2)
        outcome_distribution)
    (mirror_keeps_as_much :                                        -- as often negative as positive
      ∫ outcome, max (-signal outcome) 0 ^ 2 ∂outcome_distribution
        = ∫ outcome, max (signal outcome) 0 ^ 2 ∂outcome_distribution) :
    let mean_square_after_fold :=
      ∫ outcome, max (signal outcome) 0 ^ 2 ∂outcome_distribution  -- `∫ ... ∂`: the average over the random outcome
    let mean_square_before :=
      ∫ outcome, signal outcome ^ 2 ∂outcome_distribution
    mean_square_after_fold = mean_square_before / 2 := by          -- two equal parts that add up to the whole: each is half
```

```lean
theorem he_gain
    {input_count : ℝ}
    (input_count_ne_zero : input_count ≠ 0) :
    let weight_variance : ℝ := 2 / input_count                     -- He's choice: the 2 is there to pay for the fold
    let kept_by_fold : ℝ    := 1 / 2                               -- a fold keeps half: `fold_keeps_half_of_a_symmetric_signal`
    let gain := input_count * weight_variance * kept_by_fold       -- each input adds its variance, then the fold halves it
    gain = 1 := by
```

*Read aloud:* with weights of variance two over the number of inputs, and a fold that keeps half, the gain
is one.

**Why it is true.** A positive signal is kept whole and its mirror gives zero; a negative one the other way
round. Under the symmetry assumption the two average to the same number.

**Read the hypotheses.** `he_gain` is arithmetic: `input_count × (2 / input_count) × (1/2) = 1`. It does not
use the fold theorem, and it takes two facts on trust: that the variances of the inputs add (independent
weights of mean zero) and that the fold keeps half. The first is **proved** for one unit and the second
for symmetric weights ([below](#also-proved-one-unit-layers-of-norm-g-and-weighted-sigmoid-stacks)).
**Variance** is the mean squared size of a random weight about its mean. This is He initialisation
([@he2015delving], read in the paper; [@glorot2010understanding], read in the paper, is the version
without a fold).

![Three panels. Left: the relative error of kept plus mirror against the square is zero for a fold and large for a leaky fold. Middle: the kept share is one half for normal, uniform, coin and Laplace signals and about 0.92 for a shifted signal. Right: the gain of a ReLU unit against its number of inputs is 1 at variance 2 over n, one half at 1 over n, and close to n when all weights are one shared number.](fold-and-he.png)

**Measured:** the identity held to `1e-12` on a million numbers. The kept share was 0.5002, 0.5002, 0.5006, 0.4994 for normal,
uniform, coin and Laplace signals (2 million each), and 0.963 for the shifted signal `x + 1` (control).
Over 20 000 weight draws a unit's gain was 0.973 to 1.016 at variance `2 / n` for `n` = 10 to 1000, and 0.496 to 0.514 at
`1 / n` (control). With one weight shared by all inputs (control for "variances add") the gain was close to
`n`, not 1.

**The symmetry assumption.** For one unit with zero-mean random weights and the all-positive input
`(1, …, 1)`, the kept share was 0.4974 over 100 000 draws; with weights of mean 0.1 (control) it was
0.961 (**measured**). So the symmetry comes from the weights, not from the input (**argued**). Deeper in
a network with fixed weights it need not hold input by input.

> **Key takeaway.** Weight variance `2 / inputs` pays for the half that ReLU throws away.

**Rests on 1 theorem of the repository:** `fold_splits_the_squared_size_in_two` (for the fold; `he_gain`
rests on none).

## 9. A plate never lengthens the light

**In plain words.** With an axis of length one, what comes out of a plate is no longer than what went in.

```lean
theorem plate_never_lengthens_the_light
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space) :
    let strength_after  := ‖PASS_THROUGH_PLATE axis light‖
    let strength_before := ‖light‖
    strength_after ≤ strength_before := by
```

*Read aloud:* the strength after a plate is at most the strength before.

**Why it is true.** The output is as long as the overlap with the axis, and by Cauchy–Schwarz an overlap is
at most the length of the light.

![Histogram of length after over length before for 100000 random plates and lights: all at or below 1 for axes of length 1, spreading up to about 4 for axes of length 2.](plate-never-lengthens.png)

**Measured** (100 000 random cases in R^5): the largest ratio was 0.9978. With an axis of length 2 (control)
it reached 3.99.

> **Key takeaway.** A projection can only lose size. Depth made of projections needs something that puts it
> back.

**Rests on 1 theorem of the repository:** `plate_keeps_length_of_the_overlap`.

## 10. The leaky fold

**In plain words.** A leaky ReLU passes the positive part, and a share `leak` of the negative part. For a
leak between 0 and 1 its slope is between `leak` and one, so it never merges two inputs when the leak is
positive.

```lean
theorem leaky_relu_slope_is_at_most_one
    (leak_le_one : leak ≤ 1)
    {input : ℝ}
    {other_input : ℝ}
    (input_le_other : input ≤ other_input) :
    let output_gap := APPLY_LEAKY_RELU leak other_input
                      - APPLY_LEAKY_RELU leak input
    let input_gap  := other_input - input
    output_gap ≤ input_gap := by
```

```lean
theorem leaky_relu_slope_is_at_least_its_leak
    (leak_le_one : leak ≤ 1)
    {input : ℝ}
    {other_input : ℝ}
    (input_le_other : input ≤ other_input) :
    let input_gap  := other_input - input
    let least_gap  := leak * input_gap  -- the leaky side still passes a `leak` share
    let output_gap := APPLY_LEAKY_RELU leak other_input
                      - APPLY_LEAKY_RELU leak input
    least_gap ≤ output_gap := by
```

```lean
theorem leaky_relu_always_rises
    (leak_pos : 0 < leak)
    (leak_le_one : leak ≤ 1) :
    let layer := APPLY_LEAKY_RELU leak
    StrictMono layer := by
```

*Read aloud:* the output gap lies between the leak times the input gap and the input gap, and with a
positive leak the function is strictly rising.

**Why it is true.** Each side of zero is a line, of slope 1 or `leak`; the two meet at zero.

![Three panels. Left: the leaky fold with leak 0.1 rises everywhere, leak 0 is flat on the left, leak minus 0.2 falls on the left. Middle: the smallest and largest gap ratios over 200000 pairs for leaks from minus 0.2 to 1.5; inside 0 to 1 they sit between the leak and 1, outside they do not. Right: the share of pairs merged into one output is zero at leak 0.1 and about a quarter at leak 0.](leaky-relu.png)

**Measured** (200 000 pairs): the ratios stayed within `[leak, 1]` for leaks 0.01, 0.1, 0.5 and 1. Controls:
leak 1.5 went above 1, leak −0.2 had falling pairs, and leak 0 merged 25% of the pairs.

> **Key takeaway.** A positive leak cannot go dead: no two inputs give one output.

**Rests on 1 theorem of the repository:** `leaky_relu_slope_is_at_least_its_leak` (for
`leaky_relu_always_rises`; the other two rest on none).

## 11. A layer divided by its own size

**In plain words.** Divide a linear layer by its own size (the most it stretches any input, its largest
singular value). The result has size at most one, exactly one if the layer is not zero, and slope at most
one. This is spectral normalisation: a cap on the gain put in by hand, as Miyato and others do for the
discriminator of a GAN ([@miyato2018spectral], read in the paper).

```lean
theorem normalised_layer_size_is_at_most_one
    (weights : Inputs →L[ℝ] Outputs) :
    let size := ‖NORMALIZE_SPECTRALLY weights‖  -- kept whole: naming the layer first changes how Lean reads the norm
    let unit_size : ℝ := 1
    size ≤ unit_size := by
```

```lean
theorem normalised_layer_size_equals_one
    {weights : Inputs →L[ℝ] Outputs}
    (weights_ne_zero : weights ≠ 0) :
    let size := ‖NORMALIZE_SPECTRALLY weights‖  -- kept whole: naming the layer first changes how Lean reads the norm
    let unit_size : ℝ := 1
    size = unit_size := by
```

```lean
theorem normalised_layer_slope_is_at_most_one
    (weights : Inputs →L[ℝ] Outputs) :
    let slope_limit : SlopeLimit := 1
    LipschitzWith slope_limit (NORMALIZE_SPECTRALLY weights) := by
```

*Read aloud:* a normalised layer has slope limit one.

**Why it is true.** The size scales with the multiplier, so dividing by the size gives size one. The size of
a linear map is its slope limit.

![Two panels over 500 random matrices. Left: divided by the largest singular value every size is 1; divided by the largest eigenvalue magnitude the sizes scatter above 1. Right: the largest stretch of 1000 random vectors is at most 1.](normalised-layer.png)

**Measured** (500 matrices): size one to `1e-10`; stretch of random vectors at most 1. Controls:
dividing by the largest eigenvalue magnitude gave a size above 1 in 100% of the matrices (median
1.74), and the zero matrix has size 0, so "not zero" is needed.

> **Key takeaway.** A cap of one on each layer stops growth. It does not stop dying.

**Rests on 1 theorem of the repository:** `normalised_layer_size_is_at_most_one` (for the slope).

## 12. A gain below one on purpose: sweeps of value updates

**In plain words.** In reinforcement learning a sweep of updates replaces each state's value by the reward
now plus the discount, below one, times the average value of where you go next. Two guesses at the values
differ after one sweep by at most the discount times what they did, so after `n` sweeps by `discount ^ n`.
Every starting guess is pulled to the same answer, the solution of the Bellman equation (Bellemare, Dabney
and Munos 2017 state this contraction [@bellemare2017distributional, section 2], read in the paper). The update forgets
where it started at the rate a signal dies. The slope here is in the space of value tables, not of inputs.

```lean
theorem sweep_slope_is_at_most_the_discount
    (chances_nonneg :
      ∀ state next_state, 0 ≤ move_chances state next_state)
    (chances_add_up_to_one :
      ∀ state, ∑ next_state, move_chances state next_state = 1)
    (discount : ℝ≥0)                                               -- `ℝ≥0`: a real number that is not negative
    (rewards : NumberPerState States) :
    let sweep := APPLY_BELLMAN_SWEEP rewards move_chances discount
    LipschitzWith discount sweep := by                             -- a gap between two guesses shrinks by the factor `discount`
```

```lean
theorem repeated_sweeps_pull_every_guess_to_one_answer
    (chances_nonneg :
      ∀ state next_state, 0 ≤ move_chances state next_state)
    (chances_add_up_to_one :
      ∀ state, ∑ next_state, move_chances state next_state = 1)
    (discount : ℝ≥0)
    (rewards : NumberPerState States)
    (sweep_count : ℕ)
    (values other_values : NumberPerState States) :
    let sweep := APPLY_BELLMAN_SWEEP rewards move_chances discount
    let gap_at_start := dist values other_values                   -- `dist` of two tables: their largest disagreement
    let gap_after_sweeps :=
      dist (sweep^[sweep_count] values)
        (sweep^[sweep_count] other_values)                         -- `sweep^[sweep_count]`: the sweep applied that many times
    let shrink_factor := (discount : ℝ) ^ sweep_count              -- one factor `discount` for each sweep
    gap_after_sweeps ≤ shrink_factor * gap_at_start := by
```

*Read aloud:* after `n` sweeps the gap is at most the discount to the power `n` times the first gap.

**Why it is true.** The rewards cancel. What is left is the discount times an average of the disagreements,
and an average is at most the largest.

![Two panels on log axes, the worst of 200 random chains for discounts 0.5, 0.9 and 0.99. Left, rows adding up to 1: each gap ratio lies under the dashed discount to the n line. Right, rows adding up to 1.3: the gaps rise far above the lines.](bellman-sweeps.png)

**Measured** (200 chains for each discount, up to 100 sweeps): no gap passed the bound. With rows that add
up to 1.3 (control: not chances) it was broken. The sweep that takes the **best** action is not in the
theorem (it is a contraction too, as the same section of [@bellemare2017distributional] states, read in the
paper). It held in 200 of 200 random decision processes, and
half the factor was broken in all 200 (control).

> **Key takeaway.** A discount is a gain below one chosen on purpose.

**Rests on 1 theorem of the repository:** `sweep_slope_is_at_most_the_discount`.

## 13. Pooling never steepens

**In plain words.** Take the higher of two functions, each with slope at most `slope_limit`. The result has
slope at most `slope_limit`.

```lean
theorem pooling_never_steepens
    {Inputs : Type*} [PseudoEMetricSpace Inputs]
    {slope_limit : SlopeLimit}
    {model : Model Inputs}
    {other_model : Model Inputs}
    (model_is_bounded : LipschitzWith slope_limit model)
    (other_is_bounded : LipschitzWith slope_limit other_model) :
    let pooled_model : Model Inputs :=
      fun input => max (model input) (other_model input)
    LipschitzWith slope_limit pooled_model := by
```

*Read aloud:* the maximum of two functions with a slope limit has the same slope limit.

**Why it is true.** Where one of them is higher the maximum follows it, and where they cross it still cannot
move faster than the faster of the two.

![Histogram of the largest slope divided by the larger limit for 2000 pairs: the maximum of two tanh functions never passes 1, while their sum spreads up to 2.](pooling.png)

**Measured** (2000 pairs of increasing `tanh` functions): the largest ratio for the maximum was 1.0000. The
sum (control) was steeper in 99% of the pairs.

> **Key takeaway.** Max pooling of two cannot add slope. More than two follows by repeating it (**argued**).

**Rests on no other theorem of the repository**, only on Mathlib.

## 14. A gain above one blows up

**In plain words.** A gain of at least one, raised to the number of layers, is at least
`1 + layers × (gain − 1)`.

```lean
theorem gain_above_one_blows_up
    {gain : ℝ}
    (gain_at_least_one : 1 ≤ gain)
    (layer_count : ℕ) :
    let growth_bound : ℝ := 1 + layer_count * (gain - 1)  -- Bernoulli's inequality
    let signal_after_layers := gain ^ layer_count
    growth_bound ≤ signal_after_layers := by
```

*Read aloud:* growth is at least linear in the depth (in truth it is exponential).

**Why it is true.** Bernoulli's inequality: `(1 + extra) ^ n ≥ 1 + n × extra`.

**The hypothesis to watch.** The gain must be the factor on the size at **every** layer. A network that
saturates does not have one.

![Size against depth on a log axis. Layers of gain times an orthogonal matrix for gains 1.01, 1.1 and 1.5 rise above the dashed floors. A tanh network with weight gain 1.5 stays flat below one.](gain-above-one.png)

**Measured:** orthogonal layers times 1.01, 1.1 and 1.5 stayed above the floor for 100 layers. Control: a
`tanh` network of width 512 whose weights have gain 1.5 had size 0.605 at layer 100, far below `1 + 100 × 0.5`.

> **Key takeaway.** Growth is certain only when the layer really multiplies the size. Saturation stops it.

**Rests on no other theorem of the repository**, only on Mathlib.

## 15. Measured on real networks: the signal and the gradient against depth

No theorem covers a random network. Here the gain is set by the starting weights: weight variance
`gain² × c / width`, with `c = 2` for ReLU and `c = 1` for tanh. Width 512, 100 layers, a batch of 64 inputs,
20 draws of the weights for each gain (**measured**).

![Four panels on log axes, forward signal size on top and gradient size below, ReLU left and tanh right, for gains 0.8 to 1.5. ReLU follows gain to the power of the layers in both directions. Tanh below one falls the same way; tanh above one levels off going forward while its gradient grows going backward along the dashed mean field lines.](signal-and-gradient-against-depth.png)

**ReLU.** The forward slope of `log(size)` against the layer, and the backward slope of the gradient, matched
`log(gain)` at all six gains:

| gain | `log(gain)` | ReLU forward slope | ReLU backward slope |
|---|---|---|---|
| 0.8 | -0.2231 | -0.2256 | -0.2253 |
| 0.9 | -0.1054 | -0.1104 | -0.1050 |
| 1.0 | +0.0000 | -0.0009 | -0.0015 |
| 1.1 | +0.0953 | +0.0922 | +0.0936 |
| 1.3 | +0.2624 | +0.2580 | +0.2609 |
| 1.5 | +0.4055 | +0.4029 | +0.4042 |

(Slopes over layers 30 to 100. The prediction for the forward slope was `log(gain) − 5 / (4 width)`, which is 0.0024 below `log(gain)`; all six passed within 0.005 forward and 0.008 backward, and the slope at another gain was rejected.)

The gradient follows the signal here: **measured**, not proved.

**tanh, below one.** At gains 0.8 and 0.9 both slopes were close to `log(gain)`.

**tanh, above one.** The forward signal did **not** blow up. It levelled off at the fixed point `q*` of
`q = gain² × E[tanh(√q z)²]`, with `z` standard normal. The gradient did grow, at the rate
`√χ`, `χ = gain² × E[(1 − tanh²(√q* z))²]`. The fixed point and `χ` are the mean field theory of Poole and
others ([@poole2016exponential], read in the paper), and that the squared gradient grows by `χ` for each layer
going back, in layers of equal width, is from Schoenholz and others ([@schoenholz2017deep], read in the paper).
The numbers here are computed by quadrature:

| gain | output size at layer 100 | `sqrt(q*)` | `sqrt(q*) / gain` | backward slope | `log √χ` |
|---|---|---|---|---|---|
| 1.1 | 0.304 | 0.336 | 0.305 | +0.0019 | +0.0051 |
| 1.3 | 0.492 | 0.640 | 0.492 | +0.0306 | +0.0312 |
| 1.5 | 0.593 | 0.891 | 0.594 | +0.0648 | +0.0652 |

**A prediction failed here.** The written prediction was that the size measured at layer 100 is `sqrt(q*)`, within 10%. It failed at gains 1.3 and 1.5 (and passed at 1.1). `q*` is the variance of the sum *before* the tanh, and the notebook measures the output *after* it, whose size is `sqrt(q*) / gain`. That explanation was found from these numbers, so it was tested again on new gains and new draws ([follow-up predictions](PREDICTIONS-signals-through-depth-followup.md)):

| gain | measured | `sqrt(q*) / gain` | `sqrt(q*)` |
|---|---|---|---|
| 1.2 | 0.417 | 0.416 | 0.500 |
| 1.4 | 0.548 | 0.549 | 0.768 |
| 2.0 | 0.728 | 0.728 | 1.457 |


So "above one it blows up" is true of the gradient and not of the tanh signal.

**tanh, at gain one.** Nothing is exponential, but the signal is not constant either: `log(size)` against
`log(layer)` had slope -0.517 (predicted −0.5), and the gradient 100 layers back was 0.083 of the
size at the output (the recursion said 0.084).

**The drift at gain one.** A width 512 ReLU network at He's variance does not sit exactly at size 1. The
reason is not a fault in the gain. The **average** squared size stays 1, but each layer's factor is random,
and the average of a product is larger than the typical product. To first order the mean of `log(size)`
after `L` layers is `−5L / (4 width)` (**argued**: each layer's squared size factor has mean 1 and variance
`5 / width`). One input, 50 layers, 400 draws:

| width | mean squared size after 50 layers (predicted 1) | mean of `log(size)` | predicted `−250 / (4 width)` | median size |
|---|---|---|---|---|
| 64 | 1.080 ± 0.248 | -0.992 | -0.977 | 0.367 |
| 128 | 0.941 ± 0.114 | -0.520 | -0.488 | 0.612 |
| 256 | 0.959 ± 0.062 | -0.256 | -0.244 | 0.785 |
| 512 | 0.977 ± 0.034 | -0.116 | -0.122 | 0.908 |

![Left: the mean log size after 50 layers against width follows the predicted minus 250 over 4 width curve below zero, while the log of the root mean square size sits near zero. Right: histograms of the size after 50 layers for widths 64 and 512; width 64 spreads over orders of magnitude.](size-drift.png)

All the drift predictions passed, and at every width the measured mean of the log was far from 0 (the control). The ± is one standard error.

## 16. Does a network at gain one train where the others do not?

One seed: one draw of the data and one of the weights. 2000 inputs in R^32, ten classes from a random
teacher network. Networks of width 128 with no normalisation and no skips, plain gradient descent, 1500
steps, the same seven learning rates for every setting. A setting **trains** if its best rate reaches at
least 0.9 times the training accuracy of the 5-layer, gain 1 network of the same activation.

![Four panels. Top: training accuracy at the best learning rate against depth for gains 0.5, 0.9, 1, 1.1 and 2, ReLU left and tanh right. Bottom: the batch loss of the 100 layer networks against the step.](training-at-depth.png)

| activation | depth | gain 0.5 | gain 0.9 | gain 1 | gain 1.1 | gain 2 |
|---|---|---|---|---|---|---|
| ReLU | 5 | **1.00** | **1.00** | **1.00** | **1.00** | **1.00** |
| ReLU | 20 | 0.14 | **1.00** | **1.00** | **1.00** | 0.11 |
| ReLU | 50 | 0.14 | 0.23 | 0.66 | 0.27 | 0.11 |
| ReLU | 100 | 0.14 | 0.14 | 0.23 | 0.11 | 0.11 |
| tanh | 5 | **1.00** | **1.00** | **1.00** | **1.00** | **1.00** |
| tanh | 20 | 0.14 | **1.00** | **1.00** | **1.00** | **1.00** |
| tanh | 50 | 0.14 | 0.56 | **1.00** | **1.00** | 0.22 |
| tanh | 100 | 0.14 | 0.14 | 0.68 | 0.88 | 0.14 |

(Training accuracy at the best learning rate, 1500 steps, one seed. Bold: trains. Guessing the largest class gives about 0.14.)

**What held and what failed** (first run, [predictions](PREDICTIONS-signals-through-depth.md)):

- Held: at depth 5 every gain from 0.9 to 1.1 trained. At depth 100 gains 0.5 and 2 did not train, ReLU did
  not train at 0.9 or 1.1, and tanh did not train at 0.9.
- **Failed:** gain 1 did not train 100 layers within 1500 steps (ReLU 0.23, tanh 0.68).
- **Failed:** tanh at gain 1.1 was predicted to train 100 layers. It reached 0.88, under the 0.9 asked.

**Follow-up, four times as many steps** ([predictions](PREDICTIONS-signals-through-depth-followup.md), written
after the first run; learning rates 0.001 to 0.03; one seed):

| | gain 0.9 | gain 1 | gain 1.1 |
|---|---|---|---|
| ReLU, 100 layers, 6000 steps | 0.14 | 0.49 | 0.11 |
| tanh, 100 layers, 6000 steps | 0.14 | **1.00** | **1.00** |

![Training accuracy against step for 100 layer networks over 6000 steps. ReLU: gain 1 rises to about one half while 0.9 and 1.1 stay at guessing. tanh: gains 1 and 1.1 reach about 1 while 0.9 stays at guessing.](training-longer.png)

So tanh was slow, not stuck: with 6000 steps it trained at gains 1 and 1.1 and not at 0.9, as predicted.
**The prediction for ReLU at gain 1 failed again:** it reached 0.49, short of 0.9. It was still the only ReLU
gain that moved at all. For ReLU this page does **not** show that the critical gain is enough to train 100
layers; it shows that the other gains tried did worse.

## 17. What to do with it

- **Set the variance to `2 / inputs` for ReLU and `1 / inputs` for tanh.** The factor two is **proved** as
  arithmetic (`he_gain`); that this gives gain one in a real layer is **measured** (Section 15).
- **Do not use unweighted sigmoids in a deep stack.** Each loses a factor of four or more of slope
  (**proved**, `sigmoid_layers_shrink_differences`).
- **In a deep tanh network watch the gradient, not only the activations.** Above gain one the activations
  look healthy while the gradient grows going back (**measured**, Section 15).
- **A wide network drifts less.** At gain one the typical size is off by a factor near
  `exp(−5 × layers / (4 × width))` (**argued**, **measured** for ReLU).
- **A skip that only adds needs something that holds the gain.** Plates with a bypass blow up
  (**proved**, `bypass_plates_blow_up`); with an amplifier nothing is lost (**proved**,
  `amplified_plates_lose_nothing`).
- **Start near gain one, and do not expect that to be enough.** In one 100-layer test, plain gradient descent
  trained tanh and did not finish training ReLU even at gain one (**measured**, one seed). Skips and
  normalisation were not tried here.

## Also proved: one unit, layers of norm g, and weighted sigmoid stacks

In [`Depth.lean`](Depth.lean) (**proved**).

### A unit with uncorrelated weights

**In plain words.** A unit with uncorrelated weights of mean square `v` has mean square `v × |x|²`. Independent weights of mean zero and variance `v` are uncorrelated. This is the step "the variances add" of Section 8.

```lean
theorem a_unit_with_uncorrelated_weights_has_mean_square_variance_times_squared_input_length
    (weights_are_uncorrelated : HAS_UNCORRELATED_WEIGHTS law weight variance)
    (input : Index → ℝ) :
    let unit := fun draw => ∑ i, weight i draw * input i
    let squared_input_length := ∑ i, input i ^ 2
    ∫ draw, unit draw ^ 2 ∂law = variance * squared_input_length := by
```

**Why it is true.** The terms with two different weights average to zero. The picture is the right panel of the figure of [Section 8](#8-the-fold-keeps-half-and-hes-factor-two): the mean squared output of a unit over weight draws (**measured**).

> **Key takeaway.** The mean square of a unit is the weight variance times the squared length of its input.

### A ReLU halves it

**In plain words.** After a ReLU the mean square is half of that, if the law of the weights does not change under a change of sign.

```lean
theorem a_relu_unit_with_symmetric_uncorrelated_weights_has_half_that_mean_square
    (weight_is_measurable : ∀ i, Measurable (weight i))
    (weights_are_uncorrelated : HAS_UNCORRELATED_WEIGHTS law weight variance)
    (weights_are_symmetric :
      law.map (fun draw i => -weight i draw) = law.map (fun draw i => weight i draw))
    (input : Index → ℝ) :
    let unit := fun draw => ∑ i, weight i draw * input i
    let folded_unit := fun draw => max (unit draw) 0
    let squared_input_length := ∑ i, input i ^ 2
    ∫ draw, folded_unit draw ^ 2 ∂law = variance * squared_input_length / 2 := by
```

**Why it is true.** The unit is then as often `t` as `−t`, and `max(t, 0)² + max(−t, 0)² = t²`. The picture is the middle panel of the figure of [Section 8](#8-the-fold-keeps-half-and-hes-factor-two): the kept share of a symmetric signal is one half (**measured**).

> **Key takeaway.** Symmetric weights give the fold its half, whatever the input.

### Layers of norm at most g

**In plain words.** Layers of norm at most `g` grow the output and the gradient by at most `g ^ depth`. A layer of norm at most `g` here is one that moves two inputs apart at most `g` times. For the output itself each layer must send zero to zero.

```lean
theorem the_output_of_the_stack_is_at_most_gain_to_the_depth_times_the_input
    (layer : ∀ k, Space k → Space (k + 1)) (gain : ℝ≥0)
    (each_layer_stretches_at_most_gain : ∀ k, LipschitzWith gain (layer k))
    (each_layer_keeps_zero : ∀ k, layer k 0 = 0)
    (depth : ℕ) (input : Space 0) :
    ‖RUN_STACK layer depth input‖ ≤ (gain : ℝ) ^ depth * ‖input‖ := by
```

```lean
theorem the_gradient_through_the_stack_is_at_most_gain_to_the_depth_times_the_gradient_at_the_top
    (layer : ∀ k, Space k → Space (k + 1)) (gain : ℝ≥0)
    (each_layer_stretches_at_most_gain : ∀ k, LipschitzWith gain (layer k))
    (depth : ℕ) (input : Space 0) (at_the_output : Space depth) :
    let derivative := fderiv ℝ (RUN_STACK layer depth) input
    let at_the_input := derivative.adjoint at_the_output
    ‖at_the_input‖ ≤ (gain : ℝ) ^ depth * ‖at_the_output‖ := by
```

**Why it is true.** Slopes multiply, and the gradient comes back through the transpose of the derivative, which has the same norm. At a kink, where there is no derivative, Lean takes it to be zero.

![Gradient at the input over gradient at the top against depth, on a log axis. Random matrices of norm 1.2 with ReLU gates stay far under the line 1.2 to the depth, rotations of norm 1.2 lie on it, and random matrices of norm 1.5 with gates (the control) also stay under it.](layers-of-norm-g.png)

**Measured** ([`layers_of_norm_g.ipynb`](layers_of_norm_g.ipynb), depths 1 to 20, one seed, [prediction](PREDICTIONS-layers-of-norm-g.md)). No random stack of norm 1.2 passed the bound, as the proof says it cannot: the largest reached 0.65 of it. Rotations of norm 1.2 lie on the line, which is by construction. **The control failed.** The prediction said that random matrices of norm 1.5 with ReLU gates break the bound of 1.2 in at least one stack. They broke it at no depth from 1 to 20 (200 stacks at each); the largest reached 0.84 of the bound, at depth 1. The gates and the random directions lose more than the extra norm adds, so these draws do not show that the check can reject a stack of too large a norm.

> **Key takeaway.** A norm cap on each layer caps the growth of signal and gradient; it gives no floor.

### Weighted sigmoid stacks

**In plain words.** A stack of sigmoid layers with weights of size at most `w` has slope at most `(w / 4) ^ depth`.

```lean
theorem a_stack_of_sigmoid_layers_has_slope_at_most_quarter_weight_bound_to_the_depth
    (weight bias : ℕ → ℝ) (weight_bound : ℝ≥0)
    (each_weight_is_bounded : ∀ k, ‖weight k‖₊ ≤ weight_bound)
    (depth : ℕ) :
    let stack_slope_limit : SlopeLimit := (weight_bound / 4) ^ depth
    LipschitzWith stack_slope_limit (RUN_SIGMOID_STACK weight bias depth) := by
```

**Why it is true.** Each layer is a sigmoid, of slope at most one quarter, after a multiplication by at most `w`, and slopes multiply. The picture is the figure of the centred stacks in [Section 4](#4-sigmoid-layers-shrink-differences), where weight 2 and weight 8 lie on or below this bound (**measured**).

> **Key takeaway.** The bound is above one only for `w` above 4, and it is a ceiling, not the slope.

## How this meets the squiggly line

A squiggly function needs a model that can bend often. Depth is one way to get bends, and width is another
(see [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md)). When the
bends come from depth, the signal and the gradient must survive the layers, and the gain decides whether
they do (**argued**). The tool is the **product of slopes** of
[The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md), read
as one gain per layer, and the **fold** of
[Folds](../../connection-to-the-wind-tunnel/folds/README.md), which costs half the squared size.

## What is not shown

- **That a network layer has one gain.** The gain theorems are about a number raised to a power. That a
  random layer multiplies the size by such a number is not proved here; the variances adding is
  **proved** for one unit, and the mean square through ReLU layers on the page
  [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md#also-proved-two-moments-any-depth-and-the-output-bias).
- **The gradient for ReLU or tanh.** Only the backward pass through plates is proved. The ReLU switches, the
  size of any gradient, and the rate at which it shrinks are measured, not proved.
- **The symmetry of the signal** is assumed by `fold_keeps_half_of_a_symmetric_signal`.
- **The finite width drift** (`−5L / (4 width)`) is argued and measured.
- **The mean field rates for tanh** are taken from the two papers and measured, not proved here.
- **Pooling over more than two lines** is argued.
- **Recurrent networks.** The same count applies to steps in time. It is written out for the memory cell of
  an LSTM in [`Residual.lean`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean)
  and not for a plain recurrent network.
- **The best action** in a sweep of values is taken from the literature and measured, not proved here.
  **Value updates with a network** in place of a table can fail when they also learn from their own guesses
  and from data of another policy, the "deadly triad" of Sutton and Barto (as told by van Hasselt and others
  [@vanhasselt2018deadly], read in the paper). **Open** here.
- **Training.** One seed, one task, one width, plain gradient descent. No statement about other optimisers,
  normalisation or skips.

## Run it yourself

[`signals_through_depth.ipynb`](signals_through_depth.ipynb) runs the older checks (`[PASS]` lines of
"Claim 1" to "Claim 7") and then the predicted checks, and saves a
[results file](signals_through_depth_results.json). Of the predicted checks and
controls, 96 of 102 of the first run and 13 of 14 of the follow-up passed. A graphics card is needed for the last sections to run in reasonable time.

Some of the passed checks are true by construction and could not have failed: the fold identity
`relu(x)² + relu(−x)² = x²` in floating point, the flipped last axis of Section 7 (the output is minus the
axis, at distance 2), the zero matrix of Section 11, and the control of the best action in Section 12 (tables
that differ by a constant shrink by exactly the discount).

```bash
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base --ExecutePreprocessor.timeout=6000 book/fundamentals-signals-through-depth/signals-through-depth/signals_through_depth.ipynb
```

## Check yourself

1. Each of 10 layers has gain 0.8. What does `gain_below_one_dies` bound the signal by?
2. Four sigmoid layers are stacked with no weights. What is the largest slope the stack can have?
3. A unit adds up 200 inputs, followed by a fold. What weight variance makes the gain one?
4. A layer has both eigenvalues equal to 0.9. Must the signal die as `0.9 ^ n`?
5. A tanh network has weight gain 1.5. Does its forward signal blow up?

**Answers.** (1) At most `exp(−10 × 0.2) = exp(−2)`, about 0.14. The true value `0.8 ^ 10` is about 0.107,
below that. (2) By `sigmoid_layers_shrink_differences`, `(1/4) ^ 4 = 1/256`. (3) By `he_gain`,
`2 / 200 = 0.01`: `200 × 0.01 × 1/2 = 1`. (4) No. The gain is the factor on the size, and a shearing layer can
grow the signal for a while (Section 5, the control). (5) No: it saturates. Its gradient grows going back
(Section 15, **measured**).

## Key takeaways

- One gain per layer gives `gain ^ layers`: below one it dies, above one it grows (**proved** as arithmetic).
- Variance `2 / inputs` for ReLU pays for the fold (**proved** as arithmetic, **measured** in networks).
- "The gradient follows the signal" is proved only as: a linear stack of plates passes it back through the
  same plates in reverse. Its size is measured.
- tanh above gain one does not blow up forward; its gradient does (**measured**).
- Away from gain one, 100-layer networks did not train in this test, except tanh slightly above it. At gain
  one tanh trained with enough steps and ReLU did not finish (**measured**, one seed).

## Our contributions

No new result: vanishing and exploding signals, their cures and the mean field rates are known; the failed predictions belong to this book.

- **Negative result.** Gain one was predicted to train 100 layers within 1 500 steps; ReLU reached 0.23 and tanh 0.68, and ReLU reached only 0.49 with 6 000 steps. Tanh at gain 1.1 reached 0.88 where 0.9 was asked (one seed). **failed**.
- **Negative result.** The size of the tanh output at layer 100 was predicted to be the square root of the mean field fixed point, within 10 per cent; it failed at gains 1.3 and 1.5. **failed**.
- **New measurement.** At width 64 and 50 ReLU layers with He's variance the mean of the log of the signal size was -0.992, against an argued -0.977 (400 draws). **measured**.
- **New proof in Lean.** That a sweep of value updates has slope at most the discount, and that taking the maximum of two functions adds no slope; the proofs checked by Lean (`sweep_slope_is_at_most_the_discount`, `pooling_never_steepens`) were written for this book. **proved**.
- **New proof in Lean.** The mean square of one unit, before and after a ReLU; the bound
  `g ^ depth` on output and gradient for layers of norm at most `g`; and the bound `(w / 4) ^ depth`
  for weighted sigmoid stacks. All are textbook facts. **proved**.
- **Known.** Vanishing and exploding gradients (Pascanu and others, 2013 [@pascanu2013difficulty]), the initialisations of Glorot and Bengio (2010) and He and others (2015), mean field signal propagation (Poole and others, 2016) and the contraction of the Bellman update.

## Bibliography

- [@bellemare2017distributional]
- [@glorot2010understanding]
- [@he2015delving]
- [@he2016deep]
- [@ioffe2015batch]
- [@miyato2018spectral]
- [@pascanu2013difficulty]
- [@poole2016exponential]
- [@schoenholz2017deep]
- [@vanhasselt2018deadly]

Previous: [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md) · Next: [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md)
