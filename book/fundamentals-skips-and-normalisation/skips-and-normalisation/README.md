# Skips and normalisation

**In the repository:**
[`SkipAndNorm.lean`](../../fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean),
[`Residual.lean`](Residual.lean),
[`BothPieces.lean`](BothPieces.lean),
note [`skip-and-norm.md`](../skip-and-norm/README.md).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md) and [Three ways to combine slope](../../a-map/combining-slope/README.md).
The words *slope* and *strength* also have pictures in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** Both tricks are used to make deep networks easier to train. This page
> says what each does to the slope of the line.
>
> **Where it fits.** A fundamental that joins the slope story to network design. [Skip connections and
> normalisation, as polarizers](../skip-and-norm/README.md) tells it in the polarizer picture.

## The main claim

> A plate with a bypass never dims the light, and a plate with an
> amplifier never loses it, unless the plate is crossed. A residual layer
> is no steeper than one plus its branch, and a stack of gentle ones
> stays gentle however deep.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Diagram of the example, a schematic drawn by a script from the chapter's numbers: light (3, 4) through plates with a bypass becomes (6, 4), (12, 4) and (24, 4) with squared lengths 52, 160 and 592; a crossed plate darkens light (0, 5) unless it has a bypass; and light (1, 0) meeting the axis (0.6, 0.8) leaves a shadow of length 0.6 that the amplifier brings back to full length.](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/diagram-bypass-and-amplifier.png)

In Lean, the part of the claim about a residual layer:

```lean
theorem residual_layer_slope_is_at_most_one_plus_branch
    (slope_is_bounded : LipschitzWith slope_limit branch) :
    let layer_slope_limit := 1 + slope_limit  -- the input passes through, the branch adds its own slope
    let layer             := ADD_SKIP branch
    LipschitzWith layer_slope_limit layer := by
```

The pages after this one are details, and optional:

- [Skip connections and normalisation, as polarizers](../skip-and-norm/README.md)

## The idea

Two tricks are used to train deep networks. With **skip connections** a
layer's input is added to its output; He and others showed that this eases
the training of much deeper networks, up to 152 layers on ImageNet
([@he2016deep], read in the paper). With **normalisation** numbers inside
the network are rescaled to a standard mean and size: across a batch, which
speeds up training (Ioffe and Szegedy 2015 [@ioffe2015batch], read in the
paper), or across one layer for one example (Ba, Kiros and Hinton 2016
[@ba2016layer], read in the paper). The chapter [Three ways to combine slope](../../a-map/combining-slope/README.md) said what a skip does to slope. This
chapter shows it twice: first in the polarizer picture of the chapter [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md),
then as a statement about slope.

In the picture, a layer is a plate. Light that meets a plate keeps only
its shadow on the plate's axis. A skip is a **bypass**: part of the beam
goes round the plate and joins the beam that went through. A
normalisation is an **amplifier** after the plate that brings the light
back to full brightness.

> A plate with a bypass never dims the light, and a plate with an
> amplifier never loses it, unless the plate is crossed. A residual layer
> is no steeper than one plus its branch, and a stack of gentle ones
> stays gentle however deep.

## An example you can do by hand

**Units.** The two coordinates of the light are amplitudes in one unit of
brightness. An axis of length one has no unit, so an overlap and a length are
amplitudes and a squared length is an amplitude squared. The amplifier divides
by the length, so what it gives out has no unit: "length 1" is the standard
brightness. A slope limit of a layer whose output has the unit of its input
has no unit. The same holds in Check yourself, where the gaps between inputs
and outputs are in one unit.

Take light in two dimensions, written `(across, up)`. Let the plate have
axis `(1, 0)`, and let the light be `(3, 4)`.

The overlap of the light with the axis is 3. The shadow is `3 × (1, 0)`,
which is `(3, 0)`. A bare plate gives `(3, 0)`: the length falls from 5
to 3.

With a bypass the output is the light plus the shadow: `(3, 4) + (3, 0)`
is `(6, 4)`. Its squared length is `36 + 16 = 52`. The squared length
before was `25`, and `25 + 3 × 3² = 52`. The part along the axis
doubled and the rest did not move. Send `(6, 4)` through a second
plate with a bypass and you get `(12, 4)`, then `(24, 4)`. The light leans
towards the axis at every plate and never lands on it.

Now a crossed plate. Let the light be `(0, 5)`. The overlap is 0, so a
bare plate gives `(0, 0)`: dark. With a bypass the light comes out
as `(0, 5)`, unchanged.

For the amplifier, light of length 1 along `(1, 0)` meets a plate with
axis `(0.6, 0.8)`. The overlap is 0.6, the shadow is
`0.6 × (0.6, 0.8) = (0.36, 0.48)`, and its length is 0.6. The amplifier
divides by that length and gives `(0.6, 0.8)`. That is the axis, at full
length. Without it, the light would be at 0.6 of its length after one
plate, `0.6 × 0.6 = 0.36` after two plates that turn the same way, and so
on.

![Diagram of the example, a schematic drawn by a script from the chapter's numbers: light (3, 4) through plates with a bypass becomes (6, 4), (12, 4) and (24, 4) with squared lengths 52, 160 and 592; a crossed plate darkens light (0, 5) unless it has a bypass; and light (1, 0) meeting the axis (0.6, 0.8) leaves a shadow of length 0.6 that the amplifier brings back to full length.](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/diagram-bypass-and-amplifier.png)

*Diagram of the example above, drawn from its numbers by
`book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/diagrams.ipynb`; it is a schematic, not a measurement. Look at the top panel: each plate with a bypass doubles the part of the light along the axis and leaves the rest alone, so the light leans towards the axis and never gets shorter.*

## The statement

The first statement says what the bypass does to length.

```lean
/-- The squared length after a plate with a bypass. -/
theorem squared_length_after_a_plate_with_bypass
    (axis_has_length_one : ‖axis‖ = 1)
    (light : Space) :
    let overlap                 := inner ℝ axis light
    let squared_strength_before := ‖light‖ ^ 2
    let squared_strength_after  :=
      ‖PASS_THROUGH_SKIP_PLATE axis light‖ ^ 2
    squared_strength_after
      = squared_strength_before + 3 * overlap ^ 2 := by            -- the part along the axis doubles: `2 ^ 2 - 1 ^ 2 = 3`
```

*Read aloud:* after a plate with a bypass, the squared strength of the
light is what it was, plus three times the squared overlap.

`Space` is any space of vectors with lengths and dot products, so the
statement holds for a flock of any number of activations. `inner ℝ axis
light` is the dot product. `‖light‖` is the length. Because the extra
term is never negative, `plate_with_bypass_never_dims` follows: a plate with a
bypass never dims the light. `crossed_plate_with_bypass_does_nothing` says a crossed plate
with a bypass does nothing.

The second statement is about the amplifier.

```lean
/-- **A plate and an amplifier turn the light without loss.** For any turn
short of a right angle, the light comes out along the axis at full
strength. -/
theorem plate_and_amplifier_turn_without_loss
    (axis_has_length_one : ‖axis‖ = 1)
    (turn_is_under_a_right_angle : 0 < inner ℝ axis light) :       -- a positive overlap: less than 90 degrees from the axis
    let light_after_plate     := PASS_THROUGH_PLATE axis light
    let light_after_amplifier := RENORMALIZE light_after_plate
    light_after_amplifier = axis := by
```

*Read aloud:* if the light has a positive overlap with the axis, then
after the plate and the amplifier it is exactly the axis.

`RENORMALIZE light` is the light divided by its own length. The theorem
`amplified_plates_lose_nothing` stacks this: with an amplifier after each plate,
full-strength light comes out along the last axis, whatever the sizes of
the turns. And `amplifier_cannot_raise_the_dead` says the amplifier cannot revive
light that a crossed plate blocked.

The third statement leaves the picture. It is about slope.

```lean
/-- A residual layer is no steeper than one plus its branch. -/
theorem residual_layer_slope_is_at_most_one_plus_branch
    (slope_is_bounded : LipschitzWith slope_limit branch) :
    let layer_slope_limit := 1 + slope_limit  -- the input passes through, the branch adds its own slope
    let layer             := ADD_SKIP branch
    LipschitzWith layer_slope_limit layer := by
```

*Read aloud:* if the branch has slope at most `slope_limit`, the layer
`input + branch(input)` has slope at most `1 + slope_limit`.

`ADD_SKIP branch input` is the Python `input + branch(input)`. The
matching lower bound is `skip_keeps_points_apart`: two outputs are at least
`1 − slope_limit` times as far apart as their inputs. When `slope_limit`
is below one, `residual_layer_merges_no_two_inputs` says no two inputs give the same
output, and `residual_layer_never_turns` says a one-input layer never turns. That a branch
of slope below one makes the layer invertible is the idea of invertible
residual networks (Behrmann and others 2019 [@behrmann2019invertible], read in
the paper).

The fourth statement is depth.

```lean
/-- **Depth does not blow up the slope.** If each of `layer_count` branches has
slope at most `exponent / layer_count`, the whole stack has slope at most
`e ^ exponent`, whatever `layer_count` is. -/
theorem depth_does_not_blow_up_the_slope
    {branches : ℕ → Space → Space}
    {exponent : ℝ≥0}
    {layer_count : ℕ}
    (slopes_are_bounded :
      ∀ layer_index,
        LipschitzWith (exponent / layer_count) (branches layer_index))
    (input : Space)
    (other_input : Space) :
    let stack        := RUN_RESIDUAL_LAYERS branches layer_count
    let output_gap   := dist (stack input) (stack other_input)
    let input_gap    := dist input other_input
    let growth_limit := Real.exp exponent  -- the most that `layer_count` layers can stretch a gap
    output_gap ≤ growth_limit * input_gap := by
```

*Read aloud:* if you share a fixed slope budget, `exponent`, equally
among the branches of `layer_count` residual layers, then the whole stack
stretches any gap by at most `e` to the power `exponent`, however many
layers there are.

`Real.exp exponent` is `e ^ exponent`, where `e` is about 2.718.

## Why it is true

**The bypass.** The plate keeps the shadow of the light on the axis. The
skip adds it back. So the part of the light along the axis is counted
twice and the part across the axis is counted once. The squared length
is the squared length of the across part plus four times the squared
along part. That is the old squared length plus three times the squared
overlap, which is `squared_length_after_a_plate_with_bypass`. A repeat of the plates doubles
the along part each time and leaves the across part alone
(`part_along_the_axis_after_many_bypass_plates`, `bypass_plates_get_closer_and_never_arrive`).

**Measured**, the length of light through 30 plates, each axis turned 0.5
radian from the last: a bare plate loses light, a plate with a bypass never
does, and a plate with an amplifier holds it at 1 by construction.

![Length of the light against the number of plates, for a bare plate falling, a plate with a bypass growing, and a plate with an amplifier flat at 1](light-through-plates.png)

**The amplifier.** After a plate the light is the overlap times the axis,
and its length is the size of the overlap. The amplifier divides by that
length. If the overlap is positive, what is left is the axis itself. This
is one line in the Lean proof, and `amplified_plates_lose_nothing` is an
induction on it: the light arrives on the last axis, so one more plate
and amplifier put it on the next.

**The slope.** The layer's gap is the input gap plus the branch gap. The
branch gap is at most `slope_limit` times the input gap, so the total is
at most `1 + slope_limit` times it. For the lower bound, the branch can
undo at most `slope_limit` of the input gap, and the skip keeps all of
it.

**The depth.** One layer with branch slope `exponent / layer_count`
stretches a gap by at most `1 + exponent / layer_count`. The stack
stretches by at most that, raised to the power `layer_count`. The proof
`compound_growth_is_at_most_the_exponential` shows that this is never more than
`e ^ exponent`. A plain stack of layers with slope `exponent /
layer_count` each would multiply to a power of a number that can be far
below one.

**Measured**, the largest stretch of a small gap for a stack with slope budget
2, against the number of layers: skip stacks stay under `e ^ 2`, the same
branches without skips collapse, and branches 1.5 times over budget pass the
bound.

![Largest stretch of a small gap against the number of layers, on log axes: skip stacks flat under the bound e squared, a stack without skips falling away, and an over-budget stack above the bound](stretch-against-depth.png)

## What it explains

Why networks with skips can be deep. In the picture, no single plate can
kill the signal, and the light leans towards each axis a little at a
time instead of snapping onto it. That is the kind of path the chapter [The shortest trip](../../fundamentals-the-shortest-trip/the-shortest-trip/README.md)
found to lose least. In slope, a gentle branch cannot merge points, and
a deep stack has bounded slope.

Why networks use normalisation as well. A bypass alone lets the light
grow, since each plate can only add length. An amplifier alone is helpless
after a crossed plate. Together they keep a signal alive and keep its
size fixed. That is proved in the plate model
([below](#one-piece-alone-and-both-together)). That this is why designers
chose both is a reading (**argued**).

The same fact holds through time. The memory cell of an LSTM keeps a share
of itself at every step. Its slope per step is that share, never above
one (`gate_never_moves_two_memories_apart`), and exactly one with the gate fully open
(`open_gate_is_a_skip_through_time`). An open gate is a skip through time.

## One piece alone, and both together

In the plate model, with the branch at full strength, each piece fails alone and the two together
do not. **Proved**:

```lean
theorem a_skip_alone_and_an_amplifier_alone_each_fail_and_together_keep_the_size
    (axes : PlateAxes Space)
    (axes_have_length_one : ∀ plate_index, ‖axes plate_index‖ = 1)
    (crossed_at : ℕ)
    (one_plate_is_crossed :
      inner ℝ (axes (crossed_at + 1))
        (PASS_THROUGH_NORMED_PLATES axes crossed_at) = 0)
    (plate_count : ℕ) :
    let skip_alone :=
      (PASS_THROUGH_SKIP_PLATE (axes 0))^[plate_count] (axes 0)
    let amplifier_alone :=
      PASS_THROUGH_NORMED_PLATES axes (crossed_at + 1 + plate_count)
    let both := PASS_THROUGH_NORMED_SKIP_PLATES axes plate_count
    ‖skip_alone‖ = 2 ^ plate_count
      ∧ amplifier_alone = 0
      ∧ ‖both‖ = 1 := by
```

*Read aloud:* a bypass alone on aligned plates doubles the light at every plate. An amplifier alone,
once a plate is crossed, passes on nothing at any later plate. A bypass with an amplifier keeps
full-strength light at full strength after any number of plates. The bypass keeps the light from
dying and the amplifier keeps it from growing.

This does not show that depth needs both pieces. A bypass whose branch is turned down needs no
amplifier. **Proved**:

```lean
theorem a_skip_turned_down_to_one_over_the_depth_keeps_the_size_with_no_amplifier
    (axes : PlateAxes Space)
    (axes_have_length_one : ∀ plate_index, ‖axes plate_index‖ = 1)
    (depth plate_count : ℕ)
    (the_depth_is_positive : 0 < depth)
    (within_the_stack : plate_count ≤ depth) :
    let branch : ℝ := 1 / depth
    let strength :=
      ‖PASS_THROUGH_GENTLE_SKIP_PLATES branch axes plate_count‖
    1 ≤ strength ∧ strength ≤ Real.exp 1 := by
```

*Read aloud:* with each branch at one over the number of plates, the light keeps a size between 1
and `e`, about 2.72, at every point of the stack, whatever the axes. So "both are needed" is false as
a general statement and true for branches at full strength. Both statements are about the size of the
light, not about training.

## How this meets the squiggly line

Through **slope** (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) and the picture of **layers as polarizers**
(the chapter [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md)). A skip adds one to the slope of its branch, and a stack of
them stays inside `e ^ exponent`. A fold merges points, as the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)
showed. A skip with a gentle branch cannot, so squiggle has to be bought
in the branch, where the slope is above one. That is the third answer of
the chapter [Three ways to combine slope](../../a-map/combining-slope/README.md): a skip adds one.

## Run it yourself

[`skips_and_normalisation.ipynb`](skips_and_normalisation.ipynb)
runs plates in two to eight dimensions and branches
`slope × tanh(orthogonal matrix × input)`, which have slope at most `slope`.
Nothing is trained. Several lines of the notebook are printed as "by
construction, cannot fail" and are not evidence: the squared-length identity
for the bypass (worst relative error `2.2e-15` over 3000 random (axis, light)
pairs), the hand arithmetic `(6, 4)`, `(12, 4)`, `(24, 4)`, the amplifier's
length of 1, and the two memory-cell identities. The checks that could fail
are these. Over 40 plates in three dimensions the amplified light equalled the
plate's axis every time (worst error `2.5e-16`). Through 30 plates turned 0.5
radian each, the bare length was `1.99e-02`, equal to `cos(0.5)^30`, and the
bypass length was `3.553e+04`, never lower than the step before. For a
residual layer with branch slope 0.5, 20 000 random pairs (a third very close
together) had a gap ratio between 0.564 and 1.467, inside `[0.5, 1.5]`: the
ratio came within 0.064 of the lower bound and 0.033 of the upper bound, and
reached neither. With 2 as the slope budget the largest stretch of a skip stack
up to 512 layers was 7.360, under `e ^ 2 = 7.389`, and it matched
`(1 + 2 / layer_count) ^ layer_count`, which is the per-layer product from the
formula. The same branches without skips stretched by `1.53e-05` at 8 layers
and `4.68e-97` at 64 layers; deeper stacks underflow to 0 in 64-bit floats and
are not used.

Controls break the hypothesis. A bypass axis of length 1.5 broke the
squared-length identity, with a mean relative error of 0.69. A branch of slope
2 gave a smallest gap ratio of 0.0004 over 20 000 random pairs, far below 0.5.
Branches at 1.5 times the budget reached a stretch of 19.91 at 512 layers, 2.69
times `e ^ 2`. A forget gate of 1.1 grew a gap of 1.1 to 129.1 in 50 steps.
These are checks by measurement, not proofs. The Lean theorems are the proofs.
The notebook says nothing about batch normalisation, ReLU layers or training,
as the next section says.

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-skips-and-normalisation/skips-and-normalisation/skips_and_normalisation.ipynb
```

## What is not shown

- **Which normalisation.** The amplifier rescales one example to a
  standard length. That is closest to layer normalisation and RMSNorm.
  Batch normalisation rescales each feature across a batch. It is a
  different operation and it is not modelled here (**open**).
- **ReLU.** A plate keeps the shadow on a line. A ReLU layer keeps the
  nearest point in a quadrant. The statements here are for plates.
- **Real optics.** Joining two beams and amplifying light both have
  costs that the picture leaves out. It is a picture of the arithmetic,
  not a design (**open**).
- **Training.** Nothing here is about how these tricks change gradient
  descent (**open**).

## Check yourself

1. Light `(1, 2)` meets a plate with axis `(1, 0)` and a bypass. What
   comes out, and what is its squared length?
2. A residual layer has a branch of slope at most 0.5. Two inputs are 4
   apart. Between what values must the outputs be?
3. Four residual layers share a slope budget `exponent` of 2, so each
   branch has slope at most 0.5. How far apart can the outputs of the
   stack be, if the inputs are 1 apart?

**Answers.** (1) The overlap is 1, the shadow is `(1, 0)`, so the output
is `(2, 2)`. Its squared length is 8, and `‖(1, 2)‖² + 3 × 1² = 5 + 3 =
8`, as `squared_length_after_a_plate_with_bypass` says. (2) By `residual_layer_slope_is_at_most_one_plus_branch` and
`skip_keeps_points_apart` the gap is between `0.5 × 4 = 2` and `1.5 × 4 = 6`.
(3) At most `e ^ 2`, about 7.39, by `depth_does_not_blow_up_the_slope`. (The
plain product bound is `1.5 ^ 4`, about 5.06, which is smaller here:
the theorem gives a bound that holds for every `layer_count`, not the best
one for four.)

## Our contributions

No new result: this page restates residual connections and length normalisation in the picture of
plates used by this book. What is added here is a proof written in Lean.

- **New proof in Lean.** A stack of residual layers whose branches share a fixed slope budget has
  a Lipschitz constant at most the exponential of the budget at any depth; the proof checked by
  Lean (`depth_does_not_blow_up_the_slope`) was written for this book. **proved**.
- **New proof in Lean.** In the plate model a full-strength bypass alone doubles the light at each aligned plate, an amplifier alone cannot revive blocked light and the two keep it at full strength, while a bypass turned down to one over the depth needs no amplifier (`a_skip_alone_and_an_amplifier_alone_each_fail_and_together_keep_the_size`, `a_skip_turned_down_to_one_over_the_depth_keeps_the_size_with_no_amplifier`). **proved**.
- **Known.** Residual connections, and normalisation of one example to a standard size (He and
  others 2016 [@he2016deep]; Ioffe and Szegedy 2015; Ba, Kiros and Hinton 2016).
- **Known.** A residual layer whose branch has Lipschitz constant below one merges no two inputs,
  the fact behind invertible residual networks (Behrmann and others 2019 [@behrmann2019invertible]).

## Bibliography

- [@behrmann2019invertible]
- [@ioffe2015batch]
- [@ba2016layer]
- [@he2016deep]

Previous: [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md) · Next: [Convolution](../../fundamentals-convolution/convolution/README.md)
