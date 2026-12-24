# Gated layers: SwiGLU, products and squiggles

**In the repository:**
[`SwiGLU.lean`](SwiGLU.lean),
[`SwiGLUTrade.lean`](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean),
notebook [`swiglu_trade.ipynb`](swiglu_trade.ipynb).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md), [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md) and [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md).

> **Why it matters.** A layer that multiplies two readouts of its input buys products cheaply and can be
> steeper. This page weighs the two.
>
> **Where it fits.** The Parameters claim for gated layers, after
> [Folds](../../connection-to-the-wind-tunnel/folds/README.md).

The usual layer of a network reads its input once per unit and bends the
result. A **gated layer** reads the input twice per unit and multiplies the two
readouts. This chapter asks what that does to the squiggly line: to how steep a
layer can be, to the cost of a product, and to how many times a layer can cross
a level. The proved results are narrow, and the measured ones are partly
negative. The section "What is not shown" is part of the result.

Each statement is marked. **Proved**: checked by Lean in the files named
above. **Argued**: written out in plain English in a note, not in Lean.
**Measured**: the notebook's output only. **Open**: neither proved nor
refuted here. **Recollected**: from memory, not checked against a source.

## The main claim

> One gated unit with the plain gate multiplies two inputs exactly, and so
> gives the parity of two bits. A product is steeper where its factors are
> large. A ReLU layer with one hidden layer needs more and more units to come
> close to a product, and a gated layer does not. But along a line a bilinear
> layer makes at most two squiggles however many units it has, and a SwiGLU
> layer makes at least the squiggles of a ReLU layer with the same units.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

![Left: a gated unit with weights (1, 0) in the gate and (0, 1) in the value reading the input (3, -2) and giving 3 times -2 = -6. Middle: the four cases of two bits, with their signs, the unit's output and the parity (1 - output) / 2. Right: the product of two factors on the box of size 2, with the move of one factor from 1 to 1.5 (change 1) and the move of both from (2, 2) to (1.5, 1.5) (change 1.75). A schematic of the example.](gated-layers-by-hand.png)

In Lean, the first sentence of the claim, for the product:

```lean
theorem one_gated_unit_computes_the_product_of_two_inputs
    {input_count : ℕ}
    (first : Fin input_count)
    (second : Fin input_count)
    (input : Fin input_count → ℝ) :
    let gate_weights : Fin input_count → ℝ := Pi.single first 1  -- a 1 at `first`
    let value_weights : Fin input_count → ℝ := Pi.single second 1  -- a 1 at `second`
    let unit_output := GET_GATED_UNIT gate_weights value_weights input
    let product := input first * input second
    unit_output = product := by
```

The rest of this page is the detail.

## The idea

Many recent language models replace the usual feed-forward layer, a sum of ReLU
units, by a gated one called SwiGLU (**recollected**: Shazeer 2020 for the form,
Ramachandran and others 2017 for the swish, not checked against the papers [@shazeer2020glu; @ramachandran2017searching]).
One **gated unit** is

```
gain × gate_function(gate_weights · input + gate_bias) × (value_weights · input + value_bias)
```

where `·` is the sum of weight times input, a **readout**. The **swish** is
`input × sigmoid(input)`, a ReLU with its corner rounded. A **SwiGLU layer** uses
the swish as `gate_function`. A **bilinear layer** uses no function at all, so its
gate is the **plain gate**. A **squiggle** is one crossing of a level, counted
along a line through the input space, as in the chapter [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md).

> One gated unit with the plain gate multiplies two inputs exactly, and so
> gives the parity of two bits. A product is steeper where its factors are
> large. A ReLU layer with one hidden layer needs more and more units to come
> close to a product, and a gated layer does not. But along a line a bilinear
> layer makes at most two squiggles however many units it has, and a SwiGLU
> layer makes at least the squiggles of a ReLU layer with the same units.

(**Proved**, with the limits in "What is not shown".)

## An example you can do by hand

Take two inputs, `input_count` = 2.

- **A product.** Gate weights (1, 0), value weights (0, 1), no biases, gain 1.
  At the input (3, -2) the gate readout is `1 × 3 + 0 × -2` = 3, the value
  readout is `0 × 3 + 1 × -2` = -2, and the output is `3 × -2` = -6, the
  product of the two inputs. The unit has `1 × (2 × 2 + 3) + 1` = 8 parameters.
- **Parity of two bits.** Write an off bit as +1 and an on bit as -1. The
  same unit reads the signs. Bits 0, 0: signs +1, +1, output +1, and
  `(1 - 1) / 2` = 0. Bits 0, 1: signs +1, -1, output -1, and `(1 + 1) / 2` = 1.
  Bits 1, 0: the same, 1. Bits 1, 1: signs -1, -1, output +1, so 0. These are the
  parities 0, 1, 1, 0.
- **The swish near zero.** At input 0.1, `sigmoid(0.1)` = 0.524979, so the swish
  is 0.0524979. Half the input plus a quarter of its square is
  `0.05 + 0.0025` = 0.0525. The gap is 2.08e-06. The bound
  `0.1 ^ 4 / 48` = 2.083e-06 is just above it.
- **A product on a box.** Let `box_size` be 2, so both factors have size at
  most 2. Move one factor from 1 to 1.5 while the other stays at 2: the product
  goes from 2 to 3, a change of 1 = 2 × 0.5, exactly `box_size` times the move.
  Move both from (2, 2) to (1.5, 1.5): the product goes from 4 to 2.25, a change
  of 1.75. That is 3.5 per unit of the larger move, which is `2 × box_size` minus
  the move, 4 - 0.5, below `2 × box_size` = 4.
- **Units for a product.** Take `box_size` 1 and `tolerance` 0.01. The bound of
  "The statement" asks for `8 × 0.01 × (unit_count + 1) ^ 2` at least 1, so
  `(unit_count + 1) ^ 2` is at least 12.5, and `unit_count + 1` is at least 3.54.
  Two units give `8 × 0.01 × 9` = 0.72, too small. Three give
  `8 × 0.01 × 16` = 1.28. So at least 3 ReLU units. One gated unit needs none of
  this, because it is exact.
- **Squiggles along a line.** One gated unit with gate readout `position` and
  value readout `2 - position` is `position × (2 - position)`. At the checkpoints 0, 1, 2 it is 0, 1, 0, so
  below the level 0.75, above, below: 2 squiggles, crossings at
  `1 ± √(1 - 0.75)` = 0.5 and 1.5. A ReLU layer with 3 units, gains 1, -2, 2 and
  kinks at 0, 1, 2, is 0, 1, 0, 1 at the checkpoints 0, 1, 2, 3: 3 squiggles. One
  swish unit `swish(position) × (position - 2)` is 0.1187, 0.8068, -0.7311, 2.8577 at the
  checkpoints -6, -1, 1, 3. Against the level 0.5 that is below, above, below,
  above: 3 squiggles from 1 unit and 8 parameters. The ReLU bound below says a
  ReLU layer with 3 squiggles has at least `(3 - 1) × (2 + 2) + 1` = 9.

![Left: a gated unit with weights (1, 0) in the gate and (0, 1) in the value reading the input (3, -2) and giving 3 times -2 = -6. Middle: the four cases of two bits, with their signs, the unit's output and the parity (1 - output) / 2. Right: the product of two factors on the box of size 2, with the move of one factor from 1 to 1.5 (change 1) and the move of both from (2, 2) to (1.5, 1.5) (change 1.75). A schematic of the example.](gated-layers-by-hand.png)

*Diagram of the first, second and fourth items, drawn from their numbers by
the `## Diagrams` section of `book/connection-to-gated-layers/gated-layers/swiglu_trade.ipynb`; it is a schematic, not
a measurement. On the left, look at the two arrows with weight 0, which add
nothing. In the middle, look at the two orange squares: the parity is 1
exactly where the output is -1. On the right, look at the short purple arrow
and the longer red one: moving both factors at the corner changes the product
more than moving one.*

![Three panels of output against position along a line, with a level and the checkpoints below and above it. Left: the quadratic position times (2 - position) crosses the level 0.75 twice. Middle: the ReLU saw with three units crosses the level 0.5 three times. Right: the swish unit swish(position) times (position - 2) crosses the level 0.5 three times. A schematic of the example.](gated-layers-squiggles.png)

*Diagram of the last item, drawn by the same script, with the number of
crossings counted on a fine grid and asserted; it is a schematic, not a
measurement. Look at the black crosses: each is one squiggle. The quadratic
has two and cannot have a third, however many units are added. The saw and the
swish unit each have three.*

## The statement

The definitions are `GET_SWISH`, `GET_GATED_UNIT` (the plain gate),
`GET_GATED_LAYER` and `GET_RELU_LAYER`, with `GET_GATED_PARAMETER_COUNT` =
`unit_count × (2 × input_count + 3) + 1` and `GET_RELU_PARAMETER_COUNT` =
`unit_count × (input_count + 2) + 1`. `Fin input_count → ℝ` is a list of
`input_count` numbers, and `Pi.single first 1` is the list with a 1 at `first`
and 0 elsewhere.

The first statement is the product.

```lean
theorem one_gated_unit_computes_the_product_of_two_inputs
    {input_count : ℕ}
    (first : Fin input_count)
    (second : Fin input_count)
    (input : Fin input_count → ℝ) :
    let gate_weights : Fin input_count → ℝ := Pi.single first 1  -- a 1 at `first`
    let value_weights : Fin input_count → ℝ := Pi.single second 1  -- a 1 at `second`
    let unit_output := GET_GATED_UNIT gate_weights value_weights input
    let product := input first * input second
    unit_output = product := by
```

*Read aloud:* with a 1 at `first` in the gate and a 1 at `second` in the value,
the plain gated unit outputs the product of those two inputs. It holds when
`first` and `second` are the same position too, and then it is the square.

The second statement is the parity of two bits.

```lean
theorem one_gated_unit_computes_the_parity_of_two_bits
    (bits : BitString 2) :
    let signs : Fin 2 → ℝ := fun position => GET_BIT_SIGN (bits position)
    let gate_weights : Fin 2 → ℝ := Pi.single 0 1  -- reads the first sign
    let value_weights : Fin 2 → ℝ := Pi.single 1 1  -- reads the second sign
    let unit_output := GET_GATED_UNIT gate_weights value_weights signs
    let parity := GET_PARITY bits
    let parity_from_unit := (1 - unit_output) / 2  -- +1 maps to 0 and -1 maps to 1
    parity = parity_from_unit := by
```

*Read aloud:* the parity of two bits is `(1 - output) / 2`, where the output is
the plain gated unit reading the two signs. `BitString 2` is a list of two
bits, and `GET_PARITY` is the parity of the chapter [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md). The chapter [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md) shows that a
ReLU network pays for parity with bends. For two bits the gated unit pays with
one product.

The third statement is the swish near zero.

```lean
theorem swish_is_half_input_plus_a_quarter_square_up_to_a_fourth_power
    (input : ℝ) :
    let swish_value := GET_SWISH input
    let bilinear_part := input / 2 + input ^ 2 / 4
    let error := |swish_value - bilinear_part|
    let fourth_power_bound := input ^ 4 / 48  -- input times the cube bound
    error ≤ fourth_power_bound := by
```

*Read aloud:* for every input, the swish is within `input ^ 4 / 48` of half the
input plus a quarter of its square.

`swish_error_near_zero_is_below_three_millionths` is the case `|input| ≤ 1 / 10`.
`swiglu_unit_is_a_bilinear_unit_plus_small_terms` puts a gate and a value in:
`swish(gate) × value` is within `gate ^ 4 × |value| / 48` of
`(gate / 2 + gate ^ 2 / 4) × value`. The swish also has a slope between -1/10 and
11/10 for every input (`swish_slope_is_at_most_one_point_one`,
`swish_slope_is_at_least_minus_one_tenth`, `swish_is_no_steeper_than_one_point_one`).
A ReLU has slopes 0 and 1.

**A common misunderstanding.** "Near zero a SwiGLU unit is the plain gated
unit." It is not. The line above gives `(gate / 2) × value + (gate ^ 2 / 4) ×
value`: the product of the plain unit halved, plus a term with the square of the
gate. Only the plain gate multiplies two readouts exactly. The Lean states the
line above and nothing about the plain gate being a limit of the swish layer.

The fourth statement is the slope of a product. A SwiGLU layer has slopes that
depend on how large its inputs are.

```lean
theorem product_is_no_steeper_than_twice_the_box_size_on_a_box
    (box_size : ℝ≥0) :
    let box := GET_SQUARE_BOX box_size
    let product := fun pair : ℝ × ℝ => pair.1 * pair.2
    let slope_limit : SlopeLimit := 2 * box_size  -- one box size per factor
    LipschitzOnWith slope_limit product box := by
```

*Read aloud:* on the points whose two entries both have size at most
`box_size`, the product has slope limit `2 × box_size`.

`LipschitzOnWith` is the slope limit of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md), held only on a set. For one
factor the limit is `box_size` itself
(`product_slope_in_one_factor_is_at_most_the_box_size`), and it is reached
(`product_slope_in_one_factor_can_reach_the_box_size`). For both factors the change
is at most `box_size` times the sum of the two changes
(`product_changes_by_at_most_the_box_size_times_both_changes`), which is the
`2 × box_size` above when the distance is the larger change. A SwiGLU unit on
the box has slope at most `1.1 × box_size` in the gate and `box_size` in the
value (`swiglu_unit_changes_by_at_most_its_slope_in_each_factor`). A ReLU layer
is no steeper than its weights, on every input
(`relu_layer_is_no_steeper_than_its_weights`). The chapter [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md) multiplies slopes
across layers, so a gated layer can make that product larger where its input is
large. Whether a trained network does is **open**.

To use the sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) the slope has to hold everywhere, so the input
is first clipped to the box (`CLIP_TO_BOX`, `clipped_swiglu_layer_is_no_steeper_than_its_box_times_its_weights`).
`sandwich_for_the_relu_layer_and_the_clipped_swiglu_layer` puts both layers
into the sandwich, and `swiglu_bound_is_smaller_exactly_below_the_turning_size`
says when the SwiGLU bound is the smaller. Both are bounds, and the second is
algebra about two upper bounds, with the advantage that the squiggles buy as a
free number, so it does not say where the real errors cross.

The fifth statement is the price of a product for a ReLU layer.

```lean
theorem relu_layer_needs_more_units_as_the_error_falls

    {box_size : ℝ}
    {tolerance : ℝ}
    (box_size_pos : 0 < box_size)
    (is_within_on_the_box : ∀ input : Fin input_count → ℝ,
      (∀ position, |input position| ≤ box_size) →
        |GET_RELU_LAYER gains weights biases output_bias input
          - input first * input second| ≤ tolerance) :
    let box_area := box_size ^ 2
    let error_room := 8 * tolerance * ((unit_count : ℝ) + 1) ^ 2  -- plain-English page, Part 1, steps 2 to 4
    box_area ≤ error_room := by
```

The lines that name `gains`, `weights`, `biases`, `output_bias`, and the two
different positions `first` and `second` are left out of this quote.

*Read aloud:* if a ReLU layer with one hidden layer of `unit_count` units, any
weights and gains, is within `tolerance` of `input first × input second` on the
box, then `box_size ^ 2 ≤ 8 × tolerance × (unit_count + 1) ^ 2`.

So `unit_count + 1` is at least `box_size / √(8 × tolerance)`: the units grow like
one over the root of the error. No layer is exactly the product
(`relu_layer_is_never_exactly_a_product`), and for every number there is an error
below which more units are needed (`units_needed_are_unbounded_as_the_error_falls`).
Beside it stand the gated layers. One bilinear unit is exactly the product
(`one_bilinear_unit_is_exactly_a_product`), with `2 × input_count + 4`
parameters. A ReLU layer with no more parameters has at most one unit, and misses
the product by `box_size ^ 2 / 32`
(`relu_layer_with_the_parameters_of_one_gated_unit_misses_the_product`). A SwiGLU
layer is not exact, but four units reach any error, with
`4 × (2 × input_count + 3) + 1` parameters
(`four_swiglu_units_make_a_product_to_any_error`, using
`swish_and_its_mirror_make_half_a_square`). So for a product on a box the trade
does not turn: the ReLU side grows without bound, the gated side does not.

**A common misunderstanding.** "A ReLU network needs `1 / √tolerance` units for
a product." The theorem is for one hidden layer. A deep ReLU network squares a
number with about `log(1 / tolerance)` units (**recollected**: Yarotsky 2017, not
checked [@yarotsky2017error]), by the folds of the chapter [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md). The notebook builds such a network and
measures it below the bound (see "Run it yourself").

The sixth statement is about squiggles. A model **makes** `squiggle_count`
squiggles along a line if it is below a level at the even checkpoints and above
it at the odd ones up to the checkpoint `squiggle_count` (`MAKES_SQUIGGLES`).

```lean
theorem bilinear_layer_makes_at_most_two_squiggles

    (makes_squiggles : MAKES_SQUIGGLES
      (fun fraction => GET_GATED_LAYER id gains gate_weights gate_biases
        value_weights value_biases output_bias
        (GET_POINT_ON_LINE start direction fraction))
      checkpoints level squiggle_count) :
    squiggle_count ≤ 2 := by
```

The lines that name the weights, biases and gains are left out.

*Read aloud:* a bilinear layer, along any line, with any number of units and any
input size, makes at most two squiggles. `id` is the plain gate, and
`GET_POINT_ON_LINE` is the point at a fraction of the way along the line.

For a ReLU layer, `relu_layer_makes_at_most_unit_count_plus_one_squiggles` says at
most `unit_count + 1`, `saw_layer_makes_unit_count_squiggles` says `unit_count`
are reached, and `relu_layer_squiggles_need_parameters` says that
`squiggle_count` squiggles need at least `(squiggle_count - 1) × (input_count + 2) + 1`
parameters. For the tent zigzag of the chapter [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md),
`bilinear_layer_cannot_follow_a_tent_zigzag_of_two_layers` says no bilinear layer
follows it, and `relu_layer_following_the_tent_zigzag_needs_these_parameters` gives
the ReLU count. The SwiGLU statement goes the other way, and only one way:

```lean
/-- **A SwiGLU layer makes the squiggles of a ReLU layer.** If a ReLU layer
makes `squiggle_count` squiggles along a line, there is a SwiGLU layer with
the same number of units, the same gains and the same output bias that makes
them too. -/
theorem swiglu_layer_makes_the_squiggles_of_a_relu_layer
```

The hypotheses and the conclusion, a list of gate and value weights, are left
out of this quote. *Read aloud:* whatever squiggles a ReLU layer makes along a
line, a SwiGLU layer with the same units makes too. It is a lower bound. An
upper bound on the squiggles of a SwiGLU layer is **open**.

**A common misunderstanding.** "So SwiGLU makes more squiggles per parameter
than ReLU", or "fewer". The Lean proves neither. A lower bound cannot show that
a layer makes more than another. Per parameter, a SwiGLU unit costs
`2 × input_count + 3` against `input_count + 2`, so the same units cost more.
What the notebook measured is mixed, and it is **measured, not proved**
(see "Run it yourself"). An earlier version of the note said that what is proved
gives SwiGLU fewer squiggles per parameter. That was wrong, and the note has
been corrected.

## Why it is true

**One gated unit.** A readout with a single weight 1 at a position reads that
input (`readout_of_a_single_weight_is_that_input`). The unit is the product of two
readouts. For parity there are four cases, as in the example, and each is a
product of two signs.

**The swish near zero.** Three steps. The sigmoid minus `1/2` minus `input / 4`
never rises, because the slope of the sigmoid is at most 1/4, so the sigmoid is
within `|input| / 4` of 1/2 (`sigmoid_slope_is_at_most_one_quarter`). Add
`input ^ 3 / 48` and it never falls, so the sigmoid is within `|input| ^ 3 / 48` of
the line `1/2 + input / 4` (`sigmoid_is_a_quarter_line_up_to_a_cube`). The swish
minus half the input minus a quarter of its square is the input times that gap,
so it is at most `|input| × |input| ^ 3 / 48`. The constant 1/48 is the leading
term of the true error, so it cannot be lowered (**argued**).

**The slope of the swish.** The slope is `sigmoid + input × sigmoid × (1 - sigmoid)`
(`swish_has_the_slope_it_is_given`). The upper bound 11/10 is an inequality
in the exponential function, with its extreme near input 2.4. The slope at `-input` is 1
minus the slope at `input` (`swish_slope_and_its_mirror_add_to_one`), so the lower
bound is `1 - 11/10` = -1/10. The place of the extremes is numerical only.

**A product on a box.** The change of the product is
`first_factor × (second change) + (first change) × other_second_factor`. Each part
is at most `box_size` times a change. That gives one factor, both factors, and
the factor 2 for the larger change.

**Units for a product.** Four steps. Put both inputs equal to `fraction`, and every
other input 0: the product is `fraction ^ 2`, and the layer is a one-variable ReLU
network with the same units (`relu_layer_along_a_line_is_a_shallow_network`). Cut
`[0, box_size]` into `unit_count + 1` equal stretches. A unit has one kink, so
some stretch has no kink inside, by counting
(`some_stretch_of_an_even_cut_has_no_kink`). There the layer is a straight line
(`network_with_no_kink_inside_is_a_straight_line`). On a straight line, the value at the two ends of a stretch minus twice the value
at its middle is 0. For `fraction ^ 2` it is the stretch squared over 2. The three values are each within `tolerance`, so the stretch squared over 2
is at most `4 × tolerance`. With the stretch `box_size / (unit_count + 1)` that is
the statement. The constant is the right one for this argument, since the best
line is off by exactly the stretch squared over 8 somewhere (**argued**,
standard). Whether `box_size / √(8 × tolerance)` units are also enough is **open**.

**Squiggles.** Along a line every readout is a number times `fraction` plus a number. A gated
unit is a product of two of these, a quadratic in `fraction`, and a sum of quadratics is a
quadratic (`bilinear_layer_along_a_line_is_a_quadratic`). The slope of
`quadratic_term × fraction ^ 2 + linear_term × fraction + constant_term` between two
positions `first_position < second_position` is
`quadratic_term × (first_position + second_position) + linear_term`. Four checkpoints that are
below, above, below, above would need this positive, negative, positive. Comparing
the first two slopes gives `quadratic_term < 0`, the last two give
`quadratic_term > 0`
(`quadratic_makes_at_most_two_squiggles`). For ReLU, the layer along a line is a
shallow network with `unit_count` units, so it has at most `unit_count` kinks,
and between two crossings of the level there is a kink.

**SwiGLU follows ReLU.** The swish is within 1 of the ReLU
(`swish_is_within_one_of_relu`), so scaling the input by `scale` brings it within
`1 / scale` (`scaled_swish_is_within_one_over_scale_of_relu`). The SwiGLU layer with
gate weights `scale × weights`, value weights 0 and value bias `1 / scale` is
within `(sum of |gain|) / scale` of the ReLU layer
(`swiglu_layer_follows_relu_layer`). The checkpoints of a ReLU layer that makes
`squiggle_count` squiggles are a positive distance from the level
(`squiggles_survive_a_small_change`), so a large `scale` keeps them.

## What it explains

It gives a reason, in a simplified model, for something people already do:
gating is a cheap way to multiply. One unit does what a one-hidden-layer ReLU
layer needs more and more units for, and for two bits it does what the chapter [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md)
pays for with bends. It adds that the swish is a smooth ReLU that a SwiGLU layer
can imitate, with a bounded slope of 11/10, and that the extra power has a price
in slope: a product is steeper where its inputs are large. It also removes a
tempting guess. A bilinear layer, the layer without the swish, makes at most two
squiggles along a line however large it is, so more units do not buy more
squiggles there. The reported advantage of SwiGLU over ReLU at equal parameters
(**recollected**, not checked here) is not explained by anything in this chapter.

## How this meets the squiggly line

It uses slope and the sandwich (the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md) and [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md)) and the crossing counts of
folds (the chapters [Folds](../../connection-to-the-wind-tunnel/folds/README.md), [Depth against width](../../fundamentals-depth-against-width/depth-against-width/README.md) and [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md)). The slope of a layer is a product of the slopes of
its parts, and a gated unit has parts whose slope depends on the input size.
Squiggles are the crossings that the theorem of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) asks of a model that
passes close to wavy data. Nothing here concerns the other two claims of
the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), closer to every label and no better in expected loss.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each for its own model,
one hidden layer of gated units, with the plain gate (a bilinear layer) or the swish (a SwiGLU layer), set beside a
ReLU layer of one hidden layer. The dials are `unit_count` and `box_size`.
The rows after the four claims are the further questions of the tables of the variants: does the model learn faster,
does it show double descent, and what does each habit of training do to it. The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the question cannot be asked of this model, and the row says why.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | Only the slope side. For every data point the vertical error is at most `√(1 + slope_limit²)` times the nearest distance, for the ReLU layer and for the SwiGLU layer with its input clipped to the box (`sandwich_for_the_relu_layer_and_the_clipped_swiglu_layer`, with the slope limit of `clipped_swiglu_layer_is_no_steeper_than_its_box_times_its_weights`). **Measured**: it held at all 120 points of each kind. No reach that falls with `unit_count` is proved, so the upper bound of the claim is open. |
| Vanishes | open | The section "How this meets the squiggly line" says that nothing on this page concerns "closer to every label". |
| Flat | open | The same sentence: nothing on this page concerns "no better in expected loss". |
| Warp | open | No warp of the input is stated for a gated layer. |
| Learns faster | open | "Whether gradient descent finds the product unit" is listed as open in "What is not shown". One measurement is about training, for the ReLU layer: the best fits found by Adam fall like `unit_count` to the power -1.239, and the constructed layer like the power -2.000. So Adam did not find the layers that exist. That prediction is one of the two misses of the notebook. |
| Double descent | open | No test error is computed here ([Double descent](../../connection-to-double-descent/double-descent/README.md) is the place). |
| Robustness | argued | The page says that "the extra power has a price in slope: a product is steeper where its inputs are large". On a box a product is no steeper than twice `box_size` (`product_is_no_steeper_than_twice_the_box_size_on_a_box`), and the slope in one factor reaches `box_size` (`product_slope_in_one_factor_can_reach_the_box_size`). How the slope of a trained gated layer behaves is open, and so is its robustness ([the dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md) is the place). |
| Spectral bias | open | Not studied on this page ([Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md) is the place). |
| Benign overfitting | open | Not studied on this page ([Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) is the place). |
| Depth separation | proved | For the two layers set beside SwiGLU, not for SwiGLU. A bilinear layer makes at most two squiggles along a line (`bilinear_layer_makes_at_most_two_squiggles`), so no bilinear layer of any size follows the tent zigzag of two or more layers (`bilinear_layer_cannot_follow_a_tent_zigzag_of_two_layers`). A ReLU layer of one hidden layer needs more units as the error on a product falls (`relu_layer_needs_more_units_as_the_error_falls`). **Measured**: a deep network, the tent folded 4 times with 8 units, goes below that bound, at 0.0791 against 0.125. For the SwiGLU layer the question is open: every gated layer here has one hidden layer, and comparing a deep ReLU network with a SwiGLU layer is listed as open. |
| Skip and norm | n/a | The layers here have one hidden layer and one output, so there is no stack to skip or to normalise. The question is asked of [folds](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page), a stack of ReLU layers, where it is open. |
| Weight decay | open | Not studied on this page ([Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) is the place). |
| Flat minima | open | Not studied on this page ([Flat minima: flatter is farther](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) is the place). |
| Pruning | open | Not studied on this page ([Lottery tickets: what pruning costs](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) is the place). |
| Forgetting | open | Not studied on this page ([Pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) is the place). |
| Edge of stability | open | Not studied on this page ([The edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) is the place). |
| Same kernel | open | Not studied on this page ([Same kernel, same predictions (early access)](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) is the place). |

## Run it yourself

The notebook `book/connection-to-gated-layers/gated-layers/swiglu_trade.ipynb` evaluates the swish and
the three layers on grids and along lines, fits ReLU layers to a product by Adam,
and searches for the fewest units that follow a tent zigzag. Every number below
is printed by the notebook. It has 51 `[PASS]` lines and 2 `[MISS]` lines. This
is evidence and not a proof: the Lean proves, the notebook measures. A search
that finds no layer shows a limit of the search and not that none exists. The run
takes 56 seconds.

**What was run before the predictions.** The notebook's first cell says that its
authors ran pilots of two experiments before writing the predictions: the
training code of Experiment 3 (the fit of ReLU layers to a product) and the
search of Experiment 4b (the layers that follow the tent zigzag), to choose the
number of steps and the starting points and to see the run time. For Experiment
4b the prediction that SwiGLU needs fewer units than ReLU for `squiggle_count` 4
and 8 was already visible in a pilot, as success counts, so that prediction is
not blind. The other predictions come from the proofs and the notes.

| Claim | Measured |
|---|---|
| The swish near zero | 2,400,001 grid points of `[-12, 12]`: no violation of `input ^ 4 / 48`; largest error over the bound 0.999990 for `0.01 ≤ |input| ≤ 12`; largest error on `[-0.1, 0.1]` 2.0813e-06. Control: with 1/60 in place of 1/48, 316679 points fail. |
| The slope of the swish | Range `[-0.09984, 1.09984]` on 2,000,001 points of `[-10, 10]`, extremes at ±2.39936; slope and its mirror add to 1 to 1.6e-15. Control: against the ReLU's range `[0, 1]`, 872154 points are above 1 and 872154 below 0. |
| One unit, parity | All 36 pairs of positions, 1000 inputs each: largest error 0. Control: a gate with weight 0.5 at two positions, error 38.83. The four pairs of bits give the parities 0, 1, 1, 0. Control: the same unit on three bits is wrong on 4 of 8 strings. |
| A product on a box | `box_size` in 0.5, 1, 2, 5: one factor, largest ratio 1.0000 `box_size`; both factors, at most 0.9995, 0.9984, 0.9980, 0.9971 of `box_size` times the sum of the changes; the larger change 1.9999 `box_size`. Control: "`box_size` when both move" fails, at 2.0 `box_size`. SwiGLU unit at `box_size` 5: 0.99985 with the constant 1.1, 1.09984 with 1.0. |
| Units for a product | 224 fits of a ReLU layer to `input first × input second` on `[-1, 1] ^ 2`, `unit_count` 1 to 32: none below the bound. The smallest `tolerance × (unit_count + 1) ^ 2` over `box_size ^ 2 / 8` is 19.736 (`unit_count` 4). Best fitted `tolerance`: 1.00000 at 1 unit, 0.17646 at 3, 0.00987 at 24, 0.00904 at 32. |
| A constructed layer | The sum of two squares, `unit_count` = 8, 12, ..., 32 (`unit_count` is 4 times the number of pieces): `tolerance` 0.0625, 0.02778, 0.01562, 0.01 (20 units), 0.00694, 0.0051, 0.00391; its `tolerance × (unit_count + 1) ^ 2` is 4.254 at 32. |
| Control, a deep network | The tent folded 4 times, 8 units: `tolerance × (unit_count + 1) ^ 2` = 0.0791, below `box_size ^ 2 / 8` = 0.125 (0.5625, 0.3906, 0.1914 for 1, 2, 3 folds). |
| Four SwiGLU units | `scale` 0.3, 0.1, 0.01, 0.001: `tolerance` 2.896e-02, 3.320e-03, 3.333e-05, 3.333e-07; the exponent is 1.999. Smallest 5.46e-11 at `scale` 1e-05; at 1e-06 it is 2.55e-10, float rounding. One bilinear unit: 0, with 8 parameters; four SwiGLU units, 29. ReLU at 1, 8, 16, 32 units: 5, 33, 65, 129 parameters, best `tolerance` 1.0, 0.0381, 0.017, 0.009. |
| Squiggles, search | `unit_count` 1, 2, 4, 8: ReLU 1, 2, 4, 6 (the saw reaches 1, 2, 4, 8); bilinear 2, 2, 2, 2; SwiGLU 3, 5, 6, 6. One swish unit `swish(position) × (position - 2)`: 3 crossings at the level 0.4864. The ReLU counts never exceed `unit_count + 1`. Counts on a grid are lower bounds. |
| SwiGLU follows ReLU | 300 random ReLU layers, `scale` 1e6: largest difference 0.071 of `(sum of |gain|) / scale`; 298 compared, 0 differ in crossings. Control, `scale` 1: 25 of 300 differ. |
| The tent zigzag | Fewest units found, `squiggle_count` 2, 4, 8: ReLU 2, 3, 7 (parameters 9, 13, 29); SwiGLU 1, 2, 4 (8, 15, 29); bilinear 1, none, none (128 starts per size, up to 8 units). ReLU never below `squiggle_count - 1`. |
| The sandwich | 4 random ReLU layers: slope limit 2.578 to 3.803, measured slope 1.335 to 3.310; 4 SwiGLU layers on the box: slope limit 2.512 to 5.525, measured 0.302 to 1.179. At all 120 points of each kind, the nearest distance is at most the vertical error, which is at most the stretch times it. Controls: slope claimed as 2, 42 of 80 points fail (none with 8); value readout outside the box, measured slope 4.56 against the formula 1.10. |

![The largest error times (unit_count + 1) squared for ReLU layers fitted to a product on the box of size 1, against the number of units, with the Lean bound 0.125 as a horizontal line and four SwiGLU units, for three scales, drawn at 4 units below it](swiglu-relu-units.png)

The graph is **measured**, from the unit rows. Look at the purple line of best
ReLU fits and the grey dots of every fit: all lie above the green line, the Lean
bound `box_size ^ 2 / 8` = 0.125. The red diamonds are four SwiGLU units at
the scales 0.1, 0.01 and 0.001. They lie below the line, which does not
contradict the bound, because the bound is for ReLU layers with one hidden
layer.

**The two misses.** Both are predictions that depend on a search and not on a
theorem, so the notebook did not stop.

- *The rate of the fitted layers.* The prediction was that the best fitted
  `tolerance` falls like `unit_count` to the power -p, with p between 1.5 and 2.6,
  for `unit_count` 8 to 32. **Measured**: p = 1.239 for the best fit. For the
  constructed layer p = 2.000. At `unit_count` 8 the best fit, 0.03805, beats the
  constructed layer, 0.0625. So Adam did not find the layers that fall like
  `1 / unit_count ^ 2`, though they exist. The Lean bound is a lower bound and says
  nothing about how well training does.
- *The ratio of vertical to nearest distance in the sandwich.* The prediction
  was that the largest ratio for random layers would be above 1.5 for both
  kinds. **Measured**: 3.46 for ReLU and 1.35 for SwiGLU. The four SwiGLU layers
  stayed close to flat on the box (mean nearest distance 0.676, mean vertical
  error 0.689), so the vertical error and the nearest distance almost agree,
  and the sandwich, which held at every point, was far from tight. The notebook
  does not say whether SwiGLU layers are flatter in general.

Run it with `jupyter nbconvert --to notebook --execute --inplace
book/connection-to-gated-layers/gated-layers/swiglu_trade.ipynb`.

## What is not shown

- **One hidden layer only.** The bound for a ReLU layer is for one hidden
  layer. A deep ReLU network squares a number with about `log(1 / tolerance)`
  units (**recollected**: Yarotsky 2017, not checked [@yarotsky2017error]), and the notebook's tent
  network goes below the bound at 4 folds. Comparing a deep ReLU network with a
  SwiGLU layer is **open**.
- **The bound is far from tight.** The smallest `tolerance × (unit_count + 1) ^ 2`
  over `box_size ^ 2 / 8` among the 224 fits was 19.7. That `box_size / √(8 × tolerance)`
  units are enough is **open**: the construction here has `tolerance` about 4
  over `unit_count ^ 2`, and the Lean has 0.125 over it. The proof's constant is
  the right one for its argument (**argued**).
- **For a product the trade does not turn**, in the sense above: one bilinear
  unit is exact, four SwiGLU units reach any error, a ReLU layer needs more
  and more. The turning size of `swiglu_bound_is_smaller_exactly_below_the_turning_size`
  compares two upper bounds on error through the slope, with a free
  advantage from the squiggles, and no value is computed for it.
- **Squiggles per parameter.** The Lean has a lower bound for SwiGLU and an upper
  bound for ReLU. That SwiGLU makes more or fewer squiggles per parameter is
  **open** as a theorem, and the notebook's measurement is mixed: one swish unit
  gives 3 squiggles with 8 parameters at two inputs where ReLU needs at least 9, and
  for the tent zigzag the parameters found are 8 against 9, 15 against 13 and
  29 against 29. These are the results of a search.
- **Whether `unit_count + 1` squiggles are reached.** `unit_count` squiggles are reached by the saw
  (`saw_layer_makes_unit_count_squiggles`, with `saw_gains_add_up_to_plus_or_minus_one` and
  `saw_alternates_between_zero_and_one` behind it). That the upper bound `unit_count + 1` is itself reached
  only from 3 units on, not for 1 or 2, is **argued** by a count of slopes (a ReLU unit changes the slope on
  one side of its kink only, and with two units three pieces of alternating slope are impossible). It is
  not in Lean.
- **A gradient through a negative input.** The slope of the swish is negative for an input below about
  -1.2785 and positive above it, so a unit with a negative input still passes a gradient, which a ReLU does
  not (**argued**, from a root search and a grid; not from Lean).
- **The gate as a choice made by the input** is a reading, not a statement.
- **Parity of many bits.** Only two bits are proved. The parity of `bit_count`
  bits for a gated layer is **open**.
- **The swish.** The place of the slope extremes, ±2.39936, is numerical, and so
  is the claim that the swish slope vanishes at one point only (**argued**, with a
  numerical check).
- **Training.** Whether gradient descent finds the product unit, why SwiGLU is
  reported to beat ReLU, and how the slope of a trained gated layer behaves, are
  **open**. Nothing here is about language models.
- **The model is a simplified one.** Weights are given, not trained. The layers
  have one hidden layer and one output, and squiggles are counted along one line.

## Check yourself

1. A gated unit has gate weights (0, 1, 0) and value weights (0, 0, 1), with no
   biases. What does it output at the input (2, 5, -3)?
2. Let `box_size` be 4. What slope limit has the product on the box in one
   factor, and in both factors? What slope has a SwiGLU unit in its gate and in
   its value?
3. A ReLU layer with one hidden layer is within `tolerance` 0.045 of a product on
   the box of `box_size` 3. How many units does it have at least? And how
   many squiggles does a bilinear layer of 100 units make along a line at most,
   and how many parameters does a ReLU layer need at least for 5 squiggles with
   `input_count` 3?

**Answers.** (1) The gate reads position 1 and the value reads position 2, so by
`one_gated_unit_computes_the_product_of_two_inputs` the output is `5 × -3` = -15.
(2) One factor: `box_size` = 4, by `product_slope_in_one_factor_is_at_most_the_box_size`.
Both: `2 × 4` = 8, by `product_is_no_steeper_than_twice_the_box_size_on_a_box`.
The SwiGLU unit: `1.1 × 4` = 4.4 in the gate and 4 in the value, by
`swiglu_unit_changes_by_at_most_its_slope_in_each_factor`. (3) The bound says
`3 ^ 2` = 9 is at most `8 × 0.045 × (unit_count + 1) ^ 2` = `0.36 × (unit_count + 1) ^ 2`,
so `(unit_count + 1) ^ 2` is at least 25, `unit_count + 1` at least 5, and
`unit_count` at least 4, by `relu_layer_needs_more_units_as_the_error_falls`. A
bilinear layer makes at most 2, however many units, by
`bilinear_layer_makes_at_most_two_squiggles`. A ReLU layer needs at least
`(5 - 1) × (3 + 2) + 1` = 21 parameters, by `relu_layer_squiggles_need_parameters`.

## Our contributions

No new result is claimed here: the facts about gated layers are elementary, and this page adds proofs checked by Lean and one failed prediction.

- **Negative result.** The prediction that the best fitted error of a ReLU layer on a product falls like the unit count to the power -p, with p between 1.5 and 2.6. The measured p was 1.239, although a constructed layer reaches 2.000. **failed**.
- **New proof in Lean.** Two standard facts: a ReLU layer with one hidden layer needs more units to come closer to a product, and a bilinear layer is a quadratic along every line, so it crosses a level at most twice. The proofs checked by Lean (`relu_layer_needs_more_units_as_the_error_falls`, `bilinear_layer_makes_at_most_two_squiggles`) were written for this book. **proved**.
- **Known.** Gated linear units and SwiGLU (Shazeer 2020; Ramachandran and others 2017).
- **Known.** One multiplication gate computes a product and the parity of two bits, while a shallow ReLU network only approximates a product; deep ones do it with far fewer units (Yarotsky 2017 [@yarotsky2017error]).

## Bibliography

- [@shazeer2020glu]
- [@ramachandran2017searching]
- [@yarotsky2017error]

Previous: [Smoothing: what blurring a curve buys and what it costs](../../connection-to-heat-and-smoothing/heat/README.md) · Next: [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md)
