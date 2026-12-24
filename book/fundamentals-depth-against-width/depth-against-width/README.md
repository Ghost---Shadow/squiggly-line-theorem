# Depth against width

**Proofs:** [`DepthSeparation.lean`](../../connection-to-the-wind-tunnel/folds/DepthSeparation.lean), [`Depth.lean`](../../connection-to-the-wind-tunnel/folds/Depth.lean), [`UniversalApproximation.lean`](../../connection-to-the-wind-tunnel/folds/UniversalApproximation.lean), [`SwiGLUTrade.lean`](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/SwiGLUTrade.lean), [`KolmogorovArnold.lean`](KolmogorovArnold.lean).
**Experiments:** [`depth_against_width.ipynb`](depth_against_width.ipynb), with the predictions written before the run in [`PREDICTIONS-depth-against-width.md`](PREDICTIONS-depth-against-width.md) and, for the second training design, [`PREDICTIONS-depth-against-width-followup.md`](PREDICTIONS-depth-against-width-followup.md).
**In the repository:** the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) has the tent layer; [Squiggles per parameter](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md) counts the same turns for other layers.

> **Why it matters.** Parameters can be spent on a wider layer or on another layer, and the two do not
> buy the same number of squiggles.
>
> **Where it fits.** The Parameters claim, after
> [Folds](../../connection-to-the-wind-tunnel/folds/README.md). [Signals through
> depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md) then asks whether a
> deep network can be trained at all.

> Go deeper, not only wider. A tent layer of two neurons can double the
> turns of a curve. A neuron in one hidden layer adds at most one. So a
> stack of `L` tent layers draws `2^L` straight pieces with `2 L` neurons,
> and one hidden layer needs at least `2^L − 1` units to follow it. Both
> are **proved**. In the other direction, one hidden layer can follow any
> function of bounded slope with about `4 × slope / error` units (also
> **proved**).
>
> That a deep network **can** draw the zigzag does not mean training
> **finds** it. In the notebook it did not: small deep networks trained by
> Adam did worse than shallow ones of the same size (**measured**, one
> seed).

**How to read this page.** Sections 1 and 2 give the idea and an example by
hand. Sections 3 to 14 are one theorem each: plain words, the Lean
statement, why it is true, and a measured picture. Sections 3 to 9 are
about what one hidden layer cannot do and a deep stack can; Sections 10 to
14 are about what one hidden layer can do. Section 15 asks whether
training finds the deep network. Section 16 says what to do with it. Read a
theorem's plain words first and its Lean statement only if you want the
exact hypotheses.

**Prerequisites.** The chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) and [Folds](../../connection-to-the-wind-tunnel/folds/README.md). A ReLU unit is `max(slope × input + bias, 0)`: flat on one side of a point, its **kink**, and straight on the other.

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (from the notebook), **argued** (a reason in words),
**recollected** (from the literature, not checked here) or **open**.

## The main claim

> A tent layer of two neurons can double the turns of a curve, and a neuron in one hidden layer
> adds at most one. So a stack of `L` tent layers draws `2^L` straight pieces with `2 L` neurons,
> and one hidden layer needs at least `2^L − 1` units to follow it.

**The picture** is in [2. An example you can do by hand](#2-an-example-you-can-do-by-hand), and **the Lean statement** is in [3. One unit for every inner grid point](#3-one-unit-for-every-inner-grid-point).

![A schematic diagram in three panels drawn by the notebook from the numbers of the example. One, two and three stacked tent layers, with 2, 4 and 6 neurons, make zigzags that cross the dashed level one half 2, 4 and 8 times, marked by orange crosses; black dots are the grid values 0 and 1. Under each panel is the proved floor for a network with one hidden layer: 1, 3 and 7 units.](tent-stack-by-hand.png)

In Lean, the part of the claim about how many units one hidden layer needs:

```lean
theorem depth_separation
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    (layer_count : ℕ)
    (follows_zigzag : ∀ grid_index : ℕ, grid_index ≤ 2 ^ (layer_count + 1) →
      |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          ((grid_index : ℝ) / 2 ^ (layer_count + 1))
        - APPLY_TENT^[layer_count + 1]
          ((grid_index : ℝ) / 2 ^ (layer_count + 1))|
        < 1 / 2) :
    let units_needed := 2 ^ layer_count  -- one unit per turn; the zigzag has 2 ^ layer_count turns
    let unit_count := units.card
    units_needed ≤ unit_count := by
```

The rest of this page is the detail.

## 1. The idea

"A network with one hidden layer can approximate any continuous function."
This is the universal approximation theorem (Cybenko 1989 [@cybenko1989approximation];
Hornik 1991 [@hornik1991approximation]; Leshno et al. 1993
[@leshno1993multilayer], read in the papers). Each speaks of a closed and
bounded set of inputs and puts a condition on the activation: continuous and
sigmoidal (Cybenko), bounded and not constant, and continuous for the largest
vertical error (Hornik), or not a polynomial (Leshno and others, the one of
the three that covers ReLU). It is often quoted as "a network can learn
anything". It says less. It says a good network exists. It does not say how
big it is, or that training finds it.

This page puts a price on it, from two sides. The words used:

- A **turn** is one up-and-down.
- A **squiggle** is one step of a run of inputs at which the curve is below a
  level, then above it, then below it, and so on.

| | What is proved | Theorem |
|---|---|---|
| A deep stack **can** | with `2 L` neurons in `L` layers, take the values 0, 1, 0, 1 on `2^L + 1` grid points | `tent_layers_zigzag_on_the_grid` |
| One hidden layer **cannot** | follow that within one half at the grid points with fewer than `2^L − 1` units | `depth_separation_one_unit_per_inner_grid_point` |
| One hidden layer **cannot** | make more than `units + 1` squiggles, for any weights | `relu_layer_makes_at_most_unit_count_plus_one_squiggles` |
| One hidden layer **can** | follow a function of slope at most `s` to within `2 s / N` with `2 N` units | `relu_network_close` |

That depth buys exponentially many turns is a known result
(Telgarsky 2016 [@telgarsky2016benefits], read in the paper).

Both sides of "one hidden layer pays slope over error" are theorems: the upper side for every
function of bounded slope, the lower side for one zigzag of each slope (Section 5).

## 2. An example you can do by hand

In this example an input is a position on the input axis, from 0 to 1, and
an output is a height on the output axis. Neurons, units, pieces and turns
are counts. A slope is output per unit of input, and a tolerance is a height.

**The tent layer** is `2 × relu(input) − 4 × relu(input − 1/2)`: two
neurons. It sends `input` to `2 × input` up to one half and to
`2 − 2 × input` after. Stack three of them. At `1/8` the first gives `1/4`,
the second `1/2`, the third `1`. At `2/8` the values are `1/2`, `1`, `0`. On
the nine grid points `0, 1/8, ..., 1` the stack gives
`0, 1, 0, 1, 0, 1, 0, 1, 0`. That is four turns and eight squiggles from six
neurons. Ten tent layers use 20 neurons and make 512 turns.

**One hidden layer** must cross the level one half eight times to follow
those values. Between two crossings it has to bend, and only a kink bends it.
There are seven gaps between eight crossings. So it needs at least 7 units.
For ten tent layers it needs at least `2^10 − 1 = 1023`.

![A schematic diagram in three panels drawn by the notebook from the numbers of the example. One, two and three stacked tent layers, with 2, 4 and 6 neurons, make zigzags that cross the dashed level one half 2, 4 and 8 times, marked by orange crosses; black dots are the grid values 0 and 1. Under each panel is the proved floor for a network with one hidden layer: 1, 3 and 7 units.](tent-stack-by-hand.png)

*Diagram drawn by the section "Diagrams" of [`depth_against_width.ipynb`](depth_against_width.ipynb). Look at the crosses: each new layer doubles them.*

**The price of a slope.** Let `model` have slope at most 2, which is 2 of output per unit of input. Cut the interval
from 0 to 1 into `piece_count` pieces. The ramp network of Section 13 has
`2 × piece_count` units and is within `4 / piece_count` of `model`. For a
tolerance of 0.1 in height you need 40 pieces, so 80 units.

## 3. One unit for every inner grid point

**In plain words.** Take `layer_count + 1` tent layers. A network with one
hidden layer that stays within one half of them at every grid point has at
least `2^(layer_count + 1) − 1` units.

```lean
theorem depth_separation_one_unit_per_inner_grid_point
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    (layer_count : ℕ)
    (follows_zigzag : ∀ grid_index : ℕ, grid_index ≤ 2 ^ (layer_count + 1) →
      |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          ((grid_index : ℝ) / 2 ^ (layer_count + 1))
        - APPLY_TENT^[layer_count + 1]
          ((grid_index : ℝ) / 2 ^ (layer_count + 1))|
        < 1 / 2) :
    let units_needed := 2 ^ (layer_count + 1) - 1   -- one unit for every grid point strictly inside
    let unit_count := units.card
    units_needed ≤ unit_count := by
```

*Read aloud:* to stay within one half of the stacked tents at every grid
point, one hidden layer needs a unit for every grid point strictly inside.

`EVALUATE_SHALLOW_NETWORK` is the Python `sum(gain[j] × max(slope[j] ×
input + bias[j], 0) for j in units)`. It adds no constant at the output.
`Finset Index` is the set of unit names and `units.card` is how many there
are. `APPLY_TENT^[layer_count + 1]` is the tent layer applied
`layer_count + 1` times.

**Why it is true.** At the even grid points the stack is 0, so the network is
below one half. At the odd ones it is 1, so the network is above. The network
therefore crosses one half once in every step of the grid
(`one_unit_per_crossing_less_one`, Section 5). Between two crossings it must
leave one half and come back, so it must bend there.

![Best largest vertical error at the grid points against the number of kinks in one hidden layer, for stacks of 2, 3 and 4 tent layers. Each stays at one half until the dotted line at 3, 7 or 15 kinks, then drops to zero. A grey line at 0.51 and a star at one kink show the control.](fewest-units-for-the-stack.png)

**Measured** (linear programs, no chance for 2 and 3 layers, where all
candidate kink positions were tried; a random then local search for 4): with
fewer than `2^L − 1` kinks the best error was never below 0.5. With one kink
at each inner grid point it was 0. The fit was given a free constant and a
free slope, which only helps it. The control, a tolerance of 0.51, is met by
one constant unit for every stack up to 8 layers: the number one half in the
theorem is needed.

**Are that many units enough?** The theorem does not say. The notebook built
networks with no added constant: 7, 15 and 31 units followed stacks of 3, 4
and 5 layers with largest grid errors 0.114, 0.370 and 0.115, all below 0.5
(**measured**). Each had one kink at each inner grid point, with some units
facing left (`max(kink − input, 0)`). For 2 layers, 3 units with kinks at the
grid points reached only 0.6 in any facing (**measured**). So "exactly
`2^L − 1` in every case" is not true of this recipe at the smallest size.

**Key takeaway.** Wide and shallow pays one unit for every crossing, less one.

## 4. Depth separation

**In plain words.** The weaker and older form: at least `2^layer_count` units.

```lean
theorem depth_separation
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    (layer_count : ℕ)
    (follows_zigzag : ∀ grid_index : ℕ, grid_index ≤ 2 ^ (layer_count + 1) →
      |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          ((grid_index : ℝ) / 2 ^ (layer_count + 1))
        - APPLY_TENT^[layer_count + 1]
          ((grid_index : ℝ) / 2 ^ (layer_count + 1))|
        < 1 / 2) :
    let units_needed := 2 ^ layer_count  -- one unit per turn; the zigzag has 2 ^ layer_count turns
    let unit_count := units.card
    units_needed ≤ unit_count := by
```

*Read aloud:* if a one-hidden-layer ReLU network stays within one half of
the stacked tents at every grid point, then it has at least
`2 ^ layer_count` units.

**Why it is true.** The stack has `2^layer_count` turns on the grid. A
network within one half must go up and down at each, and each turn needs its
own unit (Section 7).

![Units or neurons against the number of tent layers on a log scale. The deep stack's neurons, 2 L, grow slowly. The two floors for one hidden layer, 2 to the L minus 1 and 2 to the L, minus 1, are straight lines that double with each layer. Black stars mark the constructed networks for 3, 4 and 5 layers, on the higher floor. A grey line at one unit is the control.](depth-separation-floors.png)

**Measured:** in the same fits, fewer than `2^(L−1)` kinks never got below
0.5, for `L` = 2, 3, 4 layers. The floor of this theorem is not tight: the
networks that do the job sit on the floor of Section 3, about twice as high.

**Key takeaway.** Two more neurons in depth; twice as many units in width.

## 5. One unit per crossing, less one

**In plain words.** Take inputs in increasing order, numbered 0 to
`step_count`. If the network is below a level at every even one and above it
at every odd one, it has at least `step_count − 1` units.

```lean
theorem one_unit_per_crossing_less_one
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    {checkpoints : ℕ → ℝ}
    (checkpoints_increase : StrictMono checkpoints)
    {level : ℝ}
    {step_count : ℕ}
    (is_low_at_even : ∀ i ≤ step_count, Even i →
      EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
        (checkpoints i) < level)
    (is_high_at_odd : ∀ i ≤ step_count, ¬ Even i →
      level < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
        (checkpoints i)) :
    let units_needed := step_count - 1
    let unit_count   := units.card
    units_needed ≤ unit_count := by
```

*Read aloud:* a network that crosses a level `step_count` times has at least
`step_count − 1` units.

**Why it is true.** The network is continuous, so it takes the level once in
every step. Between two such places it leaves the level and returns, so some
unit has its kink there (`two_crossings_hold_a_kink_between_them`). The
stretches do not overlap and a unit has one kink.

**What it says about slope over error (proved).** Take any number of steps `n` with
`2 × error × n` below the slope `s`. The zigzag with slope `s` and `n` straight pieces on `[0, 1]`
is then higher than `2 × error`, so a network within `error` of it at every input is below half
the height at the low points and above it at the high ones, and by the theorem above it has at
least `n − 1` units.

[`SlopeOverError.lean`](SlopeOverError.lean)

```lean
theorem for_every_slope_some_function_needs_slope_over_twice_the_error_units
    (slope : ℝ≥0)
    (tolerance : ℝ)
    (step_count : ℕ)
    (the_error_is_small : 2 * tolerance * step_count < slope) :
    ∃ target : ℝ → ℝ, LipschitzWith slope target ∧
      ∀ {Index : Type*} (units : Finset Index)
        (unit_gain unit_slope unit_bias : Index → ℝ) (offset : ℝ),
        (∀ input ∈ Set.Icc (0 : ℝ) 1,
          |EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias input + offset
              - target input| ≤ tolerance) →
        step_count - 1 ≤ units.card := by
```

So the worst function of slope `s` costs about `s / (2 × error)` units, and `relu_network_close`
pays at most about `4 × s / error`: the two agree up to a factor of about 8. It is a statement
about the worst function of that slope, not about every function.

![Units against one over the tolerance on log axes, for zigzags of slope 8. The proved ceiling is highest, the unit count of the ramp recipe lies in the middle, and the floor n minus 1, proved, lies about a factor of two below it. All three rise as straight lines of the same slope. The control, a zigzag of height 1.5 times the tolerance, is already fitted by a constant (true by construction, drawn at one unit).](units-for-a-slope.png)

**Measured** (tolerances 0.2, 0.1, 0.05, 0.02): the floor was 18, 37, 75 and
189 units, and the recipe needed 38, 76, 152 and 380. A search with 17 kinks
on the first zigzag found no fit within 0.2 (best 0.210; a search cannot
prove it). The control, a zigzag of height `1.5 × tolerance`, is followed by
a constant.

**Key takeaway.** For the worst function, slope over error is the price from
both sides (**proved**).

## 6. A neuron in one hidden layer adds one squiggle

**In plain words.** Take any one-hidden-layer ReLU layer, with any number of
inputs and any weights, and walk along any straight line of inputs. It makes
at most `unit_count + 1` squiggles.

```lean
theorem relu_layer_makes_at_most_unit_count_plus_one_squiggles
    {input_count : ℕ}
    {unit_count : ℕ}
    (gains : Fin unit_count → ℝ)
    (weights : Fin unit_count → Fin input_count → ℝ)
    (biases : Fin unit_count → ℝ)
    (output_bias : ℝ)
    (start : Fin input_count → ℝ)
    (direction : Fin input_count → ℝ)
    {checkpoints : ℕ → ℝ}
    {level : ℝ}
    {squiggle_count : ℕ}
    (makes_squiggles : MAKES_SQUIGGLES
      (fun fraction => GET_RELU_LAYER gains weights biases output_bias
        (GET_POINT_ON_LINE start direction fraction))
      checkpoints level squiggle_count) :
    squiggle_count ≤ unit_count + 1 := by
```

*Read aloud:* squiggles are at most units plus one.

`MAKES_SQUIGGLES` says: along an increasing run of inputs the curve is below
the level at every even one and above it at every odd one. This is proved on
the page [Squiggles per parameter](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md).

**Why it is true.** Along a line the layer is a network with one input, and
Section 5 applies.

![Most squiggles found against neurons on a log scale. Blue dots, 960 random one-hidden-layer networks, stay under the dashed ceiling of units plus one, mostly far under. Orange diamonds, the deep tent stack, cross the ceiling at 6 neurons and reach 4096 squiggles at 24 neurons.](squiggles-against-units.png)

**Measured** (960 random networks of 1 to 24 units, 41 levels each, one
seed): no network went over the ceiling. Random networks stayed far under it.
The control is the deep stack, which is not one hidden layer: 4096 squiggles
from 24 neurons.

**Key takeaway.** In one layer, every extra squiggle must be paid for with a
unit.

## 7. One unit per turn

**In plain words.** If the network goes up and comes back down `turn_count`
times along an increasing run of inputs, it has at least `turn_count` units.

```lean
theorem one_unit_per_turn
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    {checkpoints : ℕ → ℝ}
    (checkpoints_increase : StrictMono checkpoints)
    {turn_count : ℕ}
    (zigzags_at_checkpoints : ∀ i < turn_count,
      EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i))
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 1))
      ∧ EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 2))
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          (checkpoints (2 * i + 1))) :
    let unit_count := units.card
    turn_count ≤ unit_count := by
```

*Read aloud:* turns are at most units.

**Why it is true.** Each turn holds a kink (Section 8). The turns do not
overlap, and a unit has only one kink.

![Most turns found against neurons on a log scale. Blue dots, random one-hidden-layer networks, stay under the dashed ceiling equal to the number of units. Orange diamonds, the deep tent stack, pass above it.](turns-against-units.png)

**Measured** (the same 960 networks): none had more turns than units. The
control, the tent stack, has more turns than neurons from 5 layers on.

**Key takeaway.** A unit buys at most one turn.

## 8. Every up-and-down holds a kink

**In plain words.** If the network is lower at both ends of a stretch than at
a point inside, some unit has its kink strictly inside the stretch.

```lean
theorem every_up_and_down_holds_a_kink
    (units : Finset Index)
    (unit_gain : Index → ℝ)
    (unit_slope : Index → ℝ)
    (unit_bias : Index → ℝ)
    {left middle right : ℝ}
    (left_lt_middle : left < middle)
    (middle_lt_right : middle < right)
    (left_below_middle :
      EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias left
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias middle)
    (right_below_middle :
      EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias right
        < EVALUATE_SHALLOW_NETWORK units unit_gain unit_slope unit_bias
          middle) :
    let is_after_left   := fun (crossing : ℝ) => left < crossing
    let is_before_right := fun (crossing : ℝ) => crossing < right
    let is_kink_of      := fun (unit : Index) (crossing : ℝ) =>
      unit_slope unit * crossing + unit_bias unit = 0  -- the unit switches on or off here
    let has_slope       := fun (unit : Index) => unit_slope unit ≠ 0
    let has_kink_inside := fun (unit : Index) =>
      ∃ crossing, is_after_left crossing ∧ is_before_right crossing
        ∧ is_kink_of unit crossing
    ∃ unit ∈ units, has_slope unit ∧ has_kink_inside unit := by
```

*Read aloud:* no kink inside means no up-and-down.

**Why it is true.** With no kink inside, every unit is a straight line on the
stretch (`relu_unit_is_straight_away_from_its_kink`), so their sum is, and a
straight line cannot be lower at both ends than in the middle
(`not_zigzag`).

![Left: the output of a network with 6 units, a broken line with orange dots at its kinks and black stars at its two turning points, both of which sit at kinks. Right: the share of 832 up-and-down stretches that hold a kink, 1.00 for the network's own kinks and 0.96 for the kinks of another random network.](kink-in-every-up-and-down.png)

**Measured** (832 stretches from the same networks): every one held a kink of
its own network. The control was weaker than predicted. The kinks of
*another* network fell inside 0.959 of the stretches, not under 0.9 as
written beforehand: **that prediction failed**. The stretches are long and
the networks have many kinks, so a stretch rarely misses all of them. The
pass above is not strong evidence on its own; the proof is.

**Key takeaway.** A ReLU network can only turn where it has a kink.

## 9. Depth doubles the turns

**In plain words.** `layer_count` tent layers send grid point number
`grid_index` of `2^layer_count + 1` to 0 when the number is even and to 1
when it is odd.

```lean
theorem tent_layers_zigzag_on_the_grid
    (layer_count : ℕ)
    (grid_index : ℕ)
    (index_is_on_grid : grid_index ≤ 2 ^ layer_count) :
    let grid_point : ℝ := (grid_index : ℝ) / 2 ^ layer_count    -- the grid cuts [0, 1] into 2 ^ layer_count equal steps
    let network_output := APPLY_TENT^[layer_count] grid_point   -- `^[layer_count]`: the tent, applied that many times
    let zigzag_value : ℝ := if Even grid_index then 0 else 1    -- 0, 1, 0, 1, ... along the grid
    network_output = zigzag_value := by
```

*Read aloud:* the stack counts even, odd, even, odd along the grid.

**Why it is true.** The first layer folds the grid onto a grid half as fine,
keeping even numbers even and odd ones odd. The other layers then zigzag
there.

This theorem speaks of the grid points. It is what Sections 3 and 4 need.

![Largest vertical gap between the stack and the pattern 0, 1, 0, 1 against the number of tent layers, from 1 to 12. With the weights 2 and 4 the gap is zero everywhere. With 1.9 and 3.8 it grows and levels off near 0.95.](tent-zigzag-on-the-grid.png)

**Measured** (the formula evaluated; no chance in it): the gap was exactly 0
for 1 to 12 layers. The control, weights 5% smaller, is wrong by 0.948 at 10
layers. The deep construction is exact and also delicate.

**Key takeaway.** Each tent layer doubles the turns, if its weights are right.

## 10. Folds needed for a Kolmogorov–Arnold node

**In plain words.** A node of a Kolmogorov–Arnold network adds one learnable
curve for each input. For any tolerance there is a number of ReLU pieces per
curve that brings a plain ReLU version within it, everywhere on the unit
cube.

```lean
theorem folds_needed_go_as_slope_over_error
    {curve : Inputs → RealFunction}
    {slope_limit : Inputs → ℝ}
    (slopes_are_bounded :
      ∀ i input other_input,
        |curve i input - curve i other_input|
          ≤ slope_limit i * |input - other_input|)
    {tolerance : ℝ}
    (tolerance_pos : 0 < tolerance) :
    let are_nonneg := fun (inputs : Inputs → ℝ) => ∀ i, 0 ≤ inputs i
    let are_le_one := fun (inputs : Inputs → ℝ) => ∀ i, inputs i ≤ 1
    let is_within_tolerance :=
      fun (piece_count : ℕ) (inputs : Inputs → ℝ) =>
      |∑ i, INTERPOLATE_WITH_RELU (curve i) piece_count piece_count (inputs i)
          - ∑ i, curve i (inputs i)|
        ≤ tolerance
    ∃ needed_piece_count : ℕ, ∀ inputs : Inputs → ℝ,
      are_nonneg inputs → are_le_one inputs →
        is_within_tolerance needed_piece_count inputs := by
```

*Read aloud:* for every tolerance, some number of pieces is enough.

The name says "go as slope over error". The statement says only that a number
exists. The number the proof picks is
`ceil(2 × (sum of slope limits) / tolerance) + 1`.

**Why it is true.** Take that many pieces and use Section 11.

![Pieces per edge against total slope over tolerance on log axes. The smallest number found lies far under the dashed number used in the proof. A grey cross marks the control, a step curve for which no number up to 2000 was found.](folds-for-the-node.png)

**Measured** (edges `sin x`, `sin 2x`, `sin 3x`; tolerances 0.3 to 0.003):
the smallest numbers were 3, 5, 8, 13 and 24 pieces, under the proof's 41 to
4001. Smooth curves need far fewer than the bound. The control, a step on one
edge (no slope limit), was never within 0.3 up to 2000 pieces.

**Key takeaway.** A learnable curve on an edge is some folds in disguise.

## 11. An edge curve is a few folds

**In plain words.** Replace every edge curve by its ramp network with
`piece_count` pieces. The node changes by at most
`2 × (sum of slope limits) / piece_count`.

```lean
theorem edge_curve_is_a_few_folds
    {curve : Inputs → RealFunction}
    {slope_limit : Inputs → ℝ}
    (slopes_are_bounded :
      ∀ i input other_input,
        |curve i input - curve i other_input|
          ≤ slope_limit i * |input - other_input|)
    {piece_count : ℕ}
    (piece_count_pos : (0 : ℝ) < piece_count)
    {inputs : Inputs → ℝ}
    (inputs_nonneg : ∀ i, 0 ≤ inputs i)
    (inputs_le_one : ∀ i, inputs i ≤ 1) :
    let relu_node   :=
      ∑ i, INTERPOLATE_WITH_RELU (curve i) piece_count piece_count (inputs i)
    let kan_node    := ∑ i, curve i (inputs i)
    let node_error  := |relu_node - kan_node|
    let error_bound := 2 * (∑ i, slope_limit i) / piece_count  -- `2 * slope_limit i / piece_count` per edge, from `relu_network_close`
    node_error ≤ error_bound := by
```

*Read aloud:* the errors of the edges add up, and no more.

**Why it is true.** Each edge is within `2 × slope_limit / piece_count`
(Section 13), and the size of a sum is at most the sum of the sizes.

![Largest vertical error of the node against the number of pieces on each edge, log axes. The three slow edges fall well under the dashed bound. The control with edges ten times faster goes above it at 10 pieces.](edge-curves-as-folds.png)

**Measured:** for 1 to 640 pieces the error stayed under `12 / N`; the
largest `error × N` was 1.375. The control, edges ten times faster judged
with the old slope limits, reached 1.43 times the bound.

**Key takeaway.** Budget folds by the total slope of the curves.

## 12. Universal approximation

**In plain words.** A function on `[0, 1]` with bounded slope is within any
tolerance of a ReLU network with one hidden layer.

```lean
theorem universal_approximation
    (slope_is_bounded :
      ∀ input other_input,
        |model input - model other_input|
          ≤ slope_limit * |input - other_input|)
    {tolerance : ℝ}
    (tolerance_pos : 0 < tolerance) :
    let unit_interval := Set.Icc (0 : ℝ) 1
    let is_within_tolerance := fun (pieces_used : ℕ) (input : ℝ) =>
      |INTERPOLATE_WITH_RELU model pieces_used pieces_used input - model input|
        ≤ tolerance
    ∃ needed_piece_count : ℕ, ∀ input ∈ unit_interval,
      is_within_tolerance needed_piece_count input := by
```

*Read aloud:* for every positive tolerance there is such a network.

**Why it is true.** Choose more than `2 × slope_limit / tolerance` pieces and
use Section 13.

![Smallest number of pieces against one over the tolerance, log axes, for sin 3x, 2 times the distance to 0.33, and sin 10x, each under its dotted ceiling. A grey cross marks the control, a step function, for which no number up to 2000 was found.](pieces-for-a-tolerance.png)

**Measured** (tolerances 0.3 to 0.003): a number of pieces was found every
time, at most the ceiling. For `sin 10x` it was 7, 12, 21, 36 and 65. The
control, a step, stayed at an error of at least 0.453 up to 2000 pieces.

**Key takeaway.** Existence is cheap to prove and says nothing about training.

## 13. A ramp network of `2 × piece_count` units

**In plain words.** A function of slope at most `slope_limit` is within
`2 × slope_limit / piece_count` of a network with `2 × piece_count` units
built by a recipe.

```lean
theorem relu_network_close
    (slope_is_bounded :
      ∀ input other_input,
        |model input - model other_input|
          ≤ slope_limit * |input - other_input|)
    (piece_count_pos : (0 : ℝ) < piece_count)
    {input : ℝ}
    (input_nonneg : 0 ≤ input)
    (input_le_one : input ≤ 1) :
    let approximation_error :=
      |INTERPOLATE_WITH_RELU model piece_count piece_count input - model input|
    let error_bound := 2 * slope_limit / piece_count  -- from `ramps_follow_the_function_piece_by_piece`
    approximation_error ≤ error_bound := by
```

*Read aloud:* twice the slope over the number of pieces.

`INTERPOLATE_WITH_RELU model piece_count piece_count` is that network. It
includes the constant `model(0)`.

**Why it is true.** A ramp is flat, then rises across one piece, then is flat
again. It is two ReLU units. Scale each ramp to the rise of `model` over its
piece and add them (Section 14).

![Largest vertical error of the ramp network against the number of pieces on log axes, for sin 3x, 2 times the distance to 0.33 and three tent layers, each under its bound. The tent stack drops to rounding error, off the bottom of the picture, when the pieces line up with its corners. The control, sin 30x judged with slope limit 3, crosses above that bound.](error-against-pieces.png)

**Measured** (1 to 640 pieces): every error was under its bound. The largest
`error × N / slope_limit` was 0.31, 0.48 and 0.50, where the bound allows 2,
so the bound is loose by at least four here. For the tent stack the error is
rounding error when `N` is a multiple of 8. The control broke the bound, by
1.62 times.

**Key takeaway.** Error falls at least as one over the number of units.

## 14. Piece by piece

**In plain words.** After `ramp_count` ramps the network is close to `model`
on the first `ramp_count` pieces, and flat beyond them, at exactly the value
`model` has where the covered stretch ends.

```lean
theorem ramps_follow_the_function_piece_by_piece
    (slope_is_bounded :
      ∀ input other_input,
        |model input - model other_input|
          ≤ slope_limit * |input - other_input|)
    (piece_count_pos : (0 : ℝ) < piece_count)
    (ramp_count : ℕ) :
    let network_value := INTERPOLATE_WITH_RELU model piece_count ramp_count
    let covered_is_close := ∀ input : ℝ, 0 ≤ input →
      input ≤ ramp_count / piece_count →
      |network_value input - model input|
        ≤ 2 * slope_limit / piece_count  -- two errors of `slope_limit * piece width`
    let rest_is_flat := ∀ input : ℝ, (ramp_count : ℝ) / piece_count ≤ input →
      network_value input = model (ramp_count / piece_count)
    covered_is_close ∧ rest_is_flat := by
```

*Read aloud:* close where covered, flat elsewhere.

**Why it is true.** One ramp at a time. Before its piece a ramp adds nothing,
so earlier stretches stay as they were. After its piece it adds its full
rise, which lands the network exactly on `model` again. Inside the piece the
network and `model` can each move only a slope limit times a piece width.

![Left: sin 5x and the ramp networks after 6 and after 13 of 20 ramps, which follow the curve and then run flat. Right: the largest error on the covered stretch stays near zero for every number of ramps and under the dashed bound, while the error beyond it, the control, is far above the bound until most ramps are added.](ramps-piece-by-piece.png)

**Measured** (`sin 5x`, 20 pieces): the covered error was at most 0.0078
against a bound of 0.5, and the flat part was `model(k / 20)` to `2.2e-16`.
The control, the error beyond the covered stretch, was at least 1.0 for 0 to
10 ramps.

**Key takeaway.** Each pair of units fixes one piece and leaves the others be.

## 15. Does training find the deep network?

The deep stack fits its zigzag exactly. The question here is whether
gradient descent gets there from a random start. No theorem on this page
says anything about it.

**Set-up.** Targets: the zigzag with `K` = 2 to 128 straight pieces. A deep
and a shallow ReLU network with about the same number of parameters, Adam,
30 000 steps, the best of three learning rates, one seed. The control sets
the deep weights by hand and reaches an error below `1e-5` for up to 64
pieces, so the deep network **can** represent the target.

![Three panels. Left and middle: best root mean square error against the number of straight pieces in the target, on log axes, for deep and shallow networks with about 112 and 301 parameters, with a dashed line for a constant and green triangles for hand-set deep weights far below. Right: the zigzag with 16 pieces, the deep network of width 4 drawing a flat line, and the shallow network following most teeth but missing a few.](gradient-descent-and-depth.png)

**Measured** (one seed; root mean square error, a constant scores 0.289):

| pieces `K` | deep, width 4 (113) | shallow, 37 units (112) | deep, width 7 (302) | shallow, 100 units (301) |
|---|---|---|---|---|
| 2 | 0.0001 | 0.0000 | 0.0000 | 0.0000 |
| 4 | 0.169 | 0.0000 | 0.0002 | 0.0000 |
| 8 | 0.207 | 0.0000 | 0.0007 | 0.0000 |
| 16 | 0.289 | 0.133 | 0.120 | 0.0044 |
| 32 | 0.289 | 0.265 | 0.231 | 0.217 |
| 64 | 0.289 | 0.282 | 0.278 | 0.281 |
| 128 | 0.289 | 0.288 | 0.284 | 0.288 |

(Numbers in brackets are parameters. The largest vertical error of every
network that missed was 0.50 to 0.59.)

What was written before the runs, and what happened:

- **H1, failed.** Both networks were to fit `K` = 2 and 4 below 0.05. The
  deep network of width 4 scored 0.169 at `K` = 4.
- **H2, failed, as expected.** The deep error was to be below half the
  shallow one at `K` = 32 and 64. It was 0.289 against 0.265, and 0.289
  against 0.282.
- **H3, held** (the follow-up, written after H1 failed). The deep network of
  width 7 fitted `K` = 4 and 8 (0.0002 and 0.0007).
- **H4, failed, as expected.** At `K` = 32 it was 0.231 against 0.217, and at
  `K` = 64 0.278 against 0.281.

So the deep network's advantage was never found. At `K` = 16 the shallow
network did better than the deep one at both sizes. That the width 4 network
failed because its units died is **argued** at most: dead units were not
counted.

**Key takeaway.** A construction is a proof that a network exists. It is not
a promise that training will find it.

## 16. What to do with it

- A target that turns many times is expensive for one hidden layer: a unit
  for every crossing (**proved** for the grid zigzag and along any line).
- Depth can be exponentially cheaper (**proved** for the tent stack, a
  made-up target). Whether your data is such a target is **open**.
- Do not expect training to discover a clever deep construction by itself
  (**measured** in small ReLU networks, one seed). If you know the structure,
  build it in, or start from it.
- A very narrow deep network can fail to train at all (**measured**: width 4
  gave a constant from 16 pieces on). Why is not tested here.
- For a smooth, gentle target one hidden layer is enough, at most about
  `4 × slope / error` units (**proved**).

## 17. How this meets the squiggly line

Through **slope** (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) and **folds** (the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)). A fold is how a
layer buys a turn. Squiggliness is what parameters buy, and this page says
how the price depends on where they are put: in width, one squiggle per unit;
in depth, double the turns per tent layer. By the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) a
squigglier line starts closer to the data (**argued** for these networks).

For layers with several inputs there is also a floor against a smooth target:
a ReLU layer needs more units as the error on a product of two inputs falls
(`relu_layer_needs_more_units_as_the_error_falls`, on [Squiggles per parameter](../../connection-to-the-shape-of-a-network/squiggles-per-parameter/README.md)).

## The four claims on this page

The model of this page is a ReLU network with one input. Its units sit in one hidden layer, or in a stack of tent
layers, and the dial is the number of units or the number of layers. The four claims of
[the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average
nearest distance vanishes, the loss is flat, and a small warp fits any target. Here is what this page says about each,
and about the questions the theorem does not ask: does the model learn faster, does it show double descent, and do the
habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models) hold for it. The
strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem),
**open**, and **refuted** (measured, and the prediction failed). **n/a** means the question cannot be asked of the
model. The theorems train nothing; the only training is in Section 15.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | For the stack of tent layers, on the unit square, the nearest distance is at least the vertical error over `√(1 + 4^layer_count)` and at most `1 / 2^layer_count` (`the_tent_stack_is_squeezed_between_two_bounds`, [`SqueezedColumn.lean`](../../the-squiggly-line-theorem/any-function/SqueezedColumn.lean)). For a wide network of one layer the slope side holds, and its reach is not written here (`one_unit_per_turn`). |
| Vanishes | proved | for the stack of tent layers: it passes within `1 / 2^L` of every point of the unit square (`nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers`, [Folds](../../connection-to-the-wind-tunnel/folds/README.md)). Not shown for a network with one hidden layer. |
| Flat | proved | for the stack of tent layers read as a tent wave with a random shift, which meets the conditions of [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) (`the_tent_wave_meets_the_conditions_of_the_theorem`). No theorem here has random ReLU weights. |
| Warp | proved | for the stack of tent layers: each input of the unit interval is moved by at most `1 / 2^L` to fit any target in range (`tent_layers_fit_any_target_after_a_small_warp`). `relu_network_close` fits by choosing the weights, which is another thing. |
| Learns faster | open | Section 15 compares the errors reached, not the speed, and only for one seed. |
| Double descent | open | No test error is computed on this page ([Double descent](../../connection-to-double-descent/double-descent/README.md) is the place). |
| Robustness | proved | for the stack: it moves by at most `2^L` per unit of input (`a_stack_of_tent_layers_has_slope_limit_two_to_the_layers`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). |
| Spectral bias | open | The order in which turns are learned was not recorded ([spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) proves an order for a fixed kernel). |
| Benign overfitting | open | No noisy label is fitted on this page ([benign overfitting](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) is the place). |
| Depth separation | proved | `depth_separation_one_unit_per_inner_grid_point`: a network with one hidden layer that stays within one half of `layer_count + 1` tent layers at the grid points has at least `2 ^ (layer_count + 1) - 1` units. The stack uses `2 × (layer_count + 1)` neurons. |
| Skip and norm | open | The stack of tent layers has no skip and no normalisation ([skips and norms as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) is the place). |
| Weight decay | open | No decay is applied ([Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) states its floor for a model linear in its weights with a fixed kernel). |
| Flat minima | open | No loss landscape is studied on this page ([flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) is the place). |
| Pruning | open | The theorems of depth separation are a floor on the units of a wide network that follows the stack. What dropping weights does to training is not studied here ([lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) is the place). |
| Forgetting | open | No second task is trained on this page ([pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) is the place). |
| Edge of stability | open | Step sizes are not studied on this page ([the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) is the place). |
| Same kernel | open | No kernel is computed for these networks ([same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) is the place). |

## What is not shown

- **The constant between the two sides.** The lower side asks `s / (2 × error)` units and the
  recipe pays `4 × s / error`. What stands in the way of closing the factor of 8: the recipe
  switches on two units for each piece and covers the error with a margin, and the lower bound
  counts only one bend per crossing.
- **That `2^L − 1` units are enough** for every `L`. Built for 3, 4 and 5
  layers (**measured**); **open** in general. What stands in the way of a
  proof: the networks were found one size at a time, with no rule for which
  units face left or what their gains are, and the natural rule, one kink at
  each inner grid point, did not work at 2 layers (**measured**).
- **Two hidden layers against three.** The depth result compares one hidden
  layer with many (**open**). What stands in the way (**argued**): the proof
  counts one kink for each unit, which holds in the first hidden layer only,
  and with one input the piece count of a network of fixed depth grows like a
  power of its width, so counting pieces gives no exponential gap between two
  fixed depths.
- **Functions that matter.** The stacked tent is a made-up target. Whether
  real data needs this many turns is not addressed (**open**). What stands in
  the way is that there is no statement to prove until a class of functions is
  named that real data is assumed to come from.
- **Functions that are only continuous.** The approximation proof is for
  bounded slope. A continuous function on a closed interval can be handled
  with a little more care (**recollected**), and that is not done here.
- **More than one input.** The approximation recipe is for one input. In many
  dimensions the count of pieces grows very fast (**recollected**).
- **Training.** Nothing is proved about what gradient descent finds. Section
  15 is one seed, one kind of target and small networks. Other
  initialisations, widths, optimisers or longer runs may do better
  (**open**). What stands in the way: the training theorems of this book are
  for models linear in their weights, and a deep ReLU network is not one.
- **Other activations.** The counting uses the fact that a ReLU unit has one
  kink.

## Run it yourself

[`depth_against_width.ipynb`](depth_against_width.ipynb) has the checks of
Sections 3 to 15. It has 45 checks and controls; 39 passed. The six that failed are
one control of Section 8, H1, and H2 and H4 at two sizes each (all reported
above). The results are saved in
[`depth_against_width_results.json`](depth_against_width_results.json). It takes about 55 minutes, almost
all of it training on the processor.

```bash
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base book/fundamentals-depth-against-width/depth-against-width/depth_against_width.ipynb
```

## Check yourself

1. Five tent layers are stacked. How many neurons are there? What is the
   fewest units a one-hidden-layer network can have if it stays within
   one half of the stack at the grid points?
2. A function on the interval from 0 to 1 has slope at most 3. How many
   units does `relu_network_close` use to get within 0.1, and why?
3. A Kolmogorov–Arnold node has three edge curves with slope limits 1, 2
   and 3. With `piece_count` equal to 100, how far can its ReLU version be
   from it?

**Answers.** (1) Ten neurons. Here `layer_count + 1` is 5, so
`layer_count` is 4, and by `depth_separation_one_unit_per_inner_grid_point`
at least `2 ^ 5 − 1 = 31` units (the older `depth_separation` gives 16). And
31 are enough: the notebook builds such a network, with a largest grid error
of 0.115 (**measured**). (2) The error bound is
`2 × 3 / piece_count = 6 / piece_count`. For this to be at most 0.1 you need
`piece_count` of at least 60, which means `2 × 60 = 120` units. (3) At most
`2 × (1 + 2 + 3) / 100 = 0.12`, by `edge_curve_is_a_few_folds`.

## Key takeaways

- A tent layer doubles the turns with two neurons (**proved** on the grid).
- One hidden layer: at most `units + 1` squiggles (**proved**).
- Following `L` tent layers takes at least `2^L − 1` units (**proved**).
- One hidden layer follows any function of slope `s` to within `2 s / N` with
  `2 N` units (**proved**).
- A node of learnable curves is a plain ReLU layer to any tolerance
  (**proved**).
- Training did not find the deep zigzag (**measured**, one seed).

## Our contributions

No new result: universal approximation and depth separation are known; the failed training predictions belong to this book.

- **Negative result.** Deep ReLU networks were predicted to fit zigzags of 2 and 4 pieces below 0.05 and to beat shallow ones at 32 and 64 pieces. At 4 pieces the width 4 network scored 0.169, and at 32 and 64 pieces neither deep width had half the shallow error (0.289 against 0.265 at 32 for width 4; one seed). **failed**.
- **New measurement.** At 16 pieces a constant scores 0.289: the deep network of width 4 scored 0.289 and the shallow one of the same size 0.133, although weights set by hand fit the target (Adam, 30 000 steps, best of three rates, one seed). **measured**.
- **New proof in Lean.** Depth separation for stacked tent maps, with one unit for every inner grid point; the proofs checked by Lean (`depth_separation_one_unit_per_inner_grid_point`, `one_unit_per_crossing_less_one`) were written for this book. **proved**.
- **Known.** That one hidden layer needs a number of units of the order of slope over error for some function of each slope, checked by Lean for this page (`for_every_slope_some_function_needs_slope_over_twice_the_error_units`). **proved**.
- **Known.** The universal approximation theorem (Cybenko, 1989; Hornik, 1991; Leshno and others, 1993) and depth separation by counting turns (Telgarsky, 2016).

## Bibliography

- [@cybenko1989approximation]
- [@hornik1991approximation]
- [@leshno1993multilayer]
- [@telgarsky2016benefits]

Previous: [Classification](../../fundamentals-classification/classification/README.md) · Next: [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md)
