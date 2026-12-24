# Folds

**In the repository:**
[`NarrowChain.lean`](NarrowChain.lean),
[`Depth.lean`](Depth.lean),
[`TentCloser.lean`](TentCloser.lean),
[`Bridge.lean`](Bridge.lean),
[`TentWave.lean`](TentWave.lean),
[`DepthSeparation.lean`](DepthSeparation.lean).
**You need:** the chapters [Nearness](../../the-squiggly-line-theorem/nearness/README.md) and [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md).

> **Why it matters.** Claim two, that parameters buy squiggliness, has to be true for networks before it
> means anything for them. This page shows the fold, the mechanism by which a network buys corners.
>
> **Where it fits.** The Parameters claim. It opens the part on networks, and [The wind tunnel, in plain
> words](../wind-tunnel-and-polarizers/README.md) gives the picture behind what follows.

The first question about networks is the
[Parameters claim](../../the-squiggly-line-theorem/two-distances/README.md#the-conjecture-as-three-claims) of the chapter Two distances: can a network buy
squiggliness, and with what?

## The main claim

> A stack of tent layers, each of two ReLU neurons, draws a zigzag whose turns double with every
> layer. So depth buys squiggle with few neurons, and the curve of `L` layers passes within `1 /
> 2^L` of every point of the unit square.

**The picture** is in [The idea](#the-idea), and **the Lean statement** is in [Folding is squeezing](#folding-is-squeezing).

![Tent layers drawing 2, 4, 8 and 16 pieces](tent-zigzag.png)

In Lean, the part of the claim about the unit square:

```lean
theorem nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers
    (layer_count : ℕ)
    (data_point : DataPoint ℝ)
    (input_in_unit : data_point.1 ∈ Set.Icc (0 : ℝ) 1)
    (label_in_unit : data_point.2 ∈ Set.Icc (0 : ℝ) 1) :
    let nearest_distance :=
      GET_NEAREST_DISTANCE (APPLY_TENT^[layer_count]) data_point
    let max_gap := 1 / 2 ^ layer_count  -- the gap found by `tent_layers_cover_within_one_over_two_to_the_layers`
    nearest_distance ≤ max_gap := by
```

The pages after this one are details, and optional:

- [The wind tunnel, in plain words](../wind-tunnel-and-polarizers/README.md)
- [The bridge between the Fourier model and the ReLU wind tunnel](../fourier-and-relu-bridge/README.md)
- [Tent waves and hinges: the two wave families with ReLUs](../relu-tent-families/README.md)
- [How many different features a ReLU layer has at the training points](../relu-rank/README.md)

## The idea

A ReLU neuron computes `max(value, 0)`. Its graph is flat and then
straight, with one corner. To draw a squiggly curve, a network has to
make many corners. In the examples below the inputs and the outputs are plain numbers, with no physical
unit: an input is a place on the input axis, an output a height, a slope a height per unit of input,
and layers, neurons and pieces are counts.

**One neuron per layer makes none that count.** A chain of single neurons,

```
relu(weight_1 × relu(weight_2 × relu(weight_3 × x + bias_3) + bias_2) + bias_1)
```

only ever rises, or only ever falls. Each layer does, and a chain of
such steps does too. It **never turns**, however deep it is.

**Two neurons per layer can fold.** This layer is called the tent:

```lean
noncomputable def APPLY_TENT
    (input : ℝ) : ℝ :=
  let first_neuron  := max input 0            -- ReLU: zero until the input passes 0
  let second_neuron := max (input - 1 / 2) 0  -- ReLU: zero until the input passes the fold at 1/2
  2 * first_neuron - 4 * second_neuron        -- slope 2 before the fold, and 2 - 4 = -2 after it
```

On the interval from 0 to 1 it goes up from 0 to 1 and back down to 0. It
folds the interval in half.

**Each new layer folds everything the earlier ones made.** Apply the tent
twice. At the inputs 0, 1/4, 1/2, 3/4 and 1 the output is 0, 1, 0, 1, 0.
Check one: the tent of 1/4 is 1/2, and the tent of 1/2 is 1. So two
layers draw four straight pieces. In general `layer_count` layers draw
`2 ^ layer_count` pieces with `2 × layer_count` neurons. The turns are
multiplied by depth and only added by width.

![Diagram of the tent layer folding the line, a schematic. Left: the graph of one tent layer on 0 to 1, rising with slope 2 to the fold at 1/2 and falling with slope 2 minus 4, minus 2, with the five inputs 0, 1/4, 1/2, 3/4, 1 marked at heights 0, 1/2, 1, 1/2, 0. Right: three copies of the unit line, the input, after one tent and after two tents, with the five inputs joined by lines: after one tent 1/4 and 3/4 land together at 1/2, and after two tents the five inputs sit at 0, 1, 0, 1, 0.](../../the-squiggly-line-theorem/two-distances/diagram-tent-fold.png)

*Diagram of the example above, drawn from its numbers by
`book/the-squiggly-line-theorem/two-distances/diagrams.ipynb`; it is a schematic. On the left,
look at the five marked inputs on one tent. On the right, follow one coloured
line down: one tent sends 1/4 and 3/4 to the same place, 1/2, and the second
tent sends that place to 1, so the five inputs end at 0, 1, 0, 1, 0.*

![Tent layers drawing 2, 4, 8 and 16 pieces](tent-zigzag.png)

### The zigzag is the side view of a spring

A zigzag drawn on paper can be read as a spring seen from the side. Add a second, hidden coordinate: the
same zigzag a quarter of a period later. The point then goes round as the input moves along, and seen along
the input axis it traces a **diamond**, the points with `|output| + |hidden| = 1` (the zigzag here is
recentred to run between −1 and 1). Squeezing winds the spring tighter: more turns in the same length of
axis, and the same diamond seen from the front, which is why the heights and the vertical error do not
change. This is a picture, not a claim about the network's inner workings. A sine gives a round spring in the
same way, with its cosine as the hidden coordinate, which is the winding of
[the lift](../../connection-to-the-shape-of-a-network/the-lift/README.md) and the turning of light on
[Polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md).

![Three panels of one spring. Left: in three dimensions, a winding along the input axis with the output up and a hidden coordinate in depth. Middle: the side view, a zigzag between -1 and 1 over two periods. Right: the front view along the input axis, a diamond, with one point marked and an arrow along the way it goes round.](spring-views.png)

*Diagram drawn by the section "The side view of a spring" of [`folds.ipynb`](folds.ipynb). Read the three
panels as one object. That the front view is a diamond, that a squeeze by 2, 4 and 8 leaves it and
multiplies the turns, and that a stack of `L` tent layers has `2^L` straight pieces where one layer of `n`
units has `n + 1`, are checked there by exact arithmetic on a grid, against predictions written first
([`PREDICTIONS-spring.md`](PREDICTIONS-spring.md)). They are identities of the zigzag and of ReLU units, so these
checks could only have failed through a bug.*

With the tent weights, depth sets how tightly the spring is wound, doubling the turns with every layer
(**proved**, the next section). Width adds turns too, one corner for each unit (**argued**: each ReLU unit
has one corner). Neither sets how long the spring is, which is the range of the inputs, nor how wide it is,
which is the range of the outputs. For random weights none of this is claimed
(see [what is not shown](#what-is-not-shown)).

## Folding is squeezing

Each fold halves the reach of the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md). After `layer_count` folds every
label between 0 and 1 is hit within `1 / 2 ^ layer_count` of every input
(`tent_layers_cover_within_one_over_two_to_the_layers`). So by the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md) the curve is that close to every
point of the unit square:

```lean
theorem nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers
    (layer_count : ℕ)
    (data_point : DataPoint ℝ)
    (input_in_unit : data_point.1 ∈ Set.Icc (0 : ℝ) 1)
    (label_in_unit : data_point.2 ∈ Set.Icc (0 : ℝ) 1) :
    let nearest_distance :=
      GET_NEAREST_DISTANCE (APPLY_TENT^[layer_count]) data_point
    let max_gap := 1 / 2 ^ layer_count  -- the gap found by `tent_layers_cover_within_one_over_two_to_the_layers`
    nearest_distance ≤ max_gap := by
```

`APPLY_TENT^[layer_count]` is the tent applied `layer_count` times: a
network that many layers deep. `Set.Icc 0 1` is the interval from 0 to 1.

So for this family the conjecture's chain "more layers, squigglier,
closer" holds, at an exponential rate. Ten layers pass within a
thousandth of every point.

![Largest distance to the curve against the number of tent layers](tent-closer.png)

And by the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) the price is slope: each fold
doubles it.

## An instance of the theorem for any function

Continue the tent past the unit interval as a wave: `GET_TENT_WAVE input = 2 × |input − round input|`. It repeats
every whole number, and on the unit interval it is the tent (`tent_wave_is_the_tent_on_the_unit_interval`). Then a
stack of tent layers is this one wave, read at a scaled input:

```lean
theorem tent_layers_are_the_tent_wave_at_a_scaled_input
    (layer_count : ℕ)
    {input : ℝ}
    (input_in_unit : input ∈ Set.Icc (0 : ℝ) 1) :
    let tent_network := APPLY_TENT^[layer_count + 1]
    let scaled_input := 2 ^ layer_count * input  -- each layer doubles the frequency
    tent_network input = GET_TENT_WAVE scaled_input := by
```

So depth is a squeeze: one more layer doubles the squeeze factor of the chapter
[The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md).

![Four panels, L = 1, 2, 3 and 4 tent layers, on inputs from -0.5 to 1.5, with the unit interval shaded. In each panel the stack of L tent layers lies exactly on the tent wave read at 2 to the L minus 1 times the input inside the unit interval, and leaves it outside: the stack stays flat at 0 or falls below it while the wave keeps oscillating.](tent-wave-stack.png)

**Measured** by the section "The tent wave" of [`folds.ipynb`](folds.ipynb): for 1 to 12 layers the largest gap on
[0, 1] between the stack and the wave at `2^(L-1)` times the input is exactly 0. With the scale `2^L` it is 1, and
outside [0, 1] it is 2 for one layer and 1 for more.

Give the wave a random shift, as the sine of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)
has a random phase. This random tent wave meets the three conditions of the theorem for any function: every draw
passes every label from 0 to 1 within half a period, every draw has slope at most 2, and the output has the same
distribution at every input (`the_tent_wave_meets_the_conditions_of_the_theorem`). So all four claims hold for it
(`a_model_that_meets_the_conditions_obeys_the_four_claims`).

The network itself has no random shift. Its weights are chosen, and it is the draw with shift zero, squeezed
(`tent_layers_are_the_tent_wave_squeezed`). Claims 1, 2 and 4 are about every draw, so they hold for the network.
Claim 3 is an average over the shift, so it is a statement about the random tent wave and not about the one network.
For claim 4 there is also a direct statement about the network, with no wave: every input of the unit interval can be
moved by at most `1 / 2 ^ layer_count`, staying in the interval, to where the network gives the target's value
(`tent_layers_fit_any_target_after_a_small_warp`).

![Largest smallest warp against the number of tent layers L from 1 to 12, on a log scale, for four targets: constant 1, a sine, a ramp and a bump. From L = 2 on all four lie on the bound 1 over 2 to the L; at L = 1 the sine and the bump are below it. A dotted control line at half the bound is below every point except the bump at L = 1.](tent-wave-warp.png)

**Measured** by the section "The tent wave" of [`folds.ipynb`](folds.ipynb), at 2001 inputs and `L` = 1 to 12: the
network hits the target at the warped input (largest error `2.3e-13`), and the largest warp needed is never above
`1 / 2^L`. It equals the bound at every `L` from 2 on for all four targets, so a smaller budget would not do. At
`L` = 1 the sine needs 0.605 of the bound and the bump 0.445. The prediction that the sine, ramp and bump always need
more than half the bound **failed**, on that one case (the bump at `L` = 1).

## Depth is the logarithm of frequency

There is an exact link between this network and the sine of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md).
Look at the tent's output through the fixed lens `sin²(PI/2 × y)`. One
fold doubles the angle inside the sine (`one_fold_doubles_the_angle`), so `layer_count`
folds give a single wave of frequency `2 ^ layer_count`
(`folds_are_one_fourier_term`). A fold is a frequency doubling.

## Width cannot keep up

A network with one hidden layer of ReLU neurons gets one corner per
neuron. To stay within one half of what `L + 1` tent layers draw, it
needs `2 ^ L` neurons (**proved** in
[`DepthSeparation.lean`](DepthSeparation.lean)).
Depth pays for squiggle exponentially better than width.

Width is still enough for gentle targets. A one-hidden-layer network
with `2n` neurons comes within `2 × slope / n` of any function on the
unit interval with that slope
([`UniversalApproximation.lean`](UniversalApproximation.lean)).
The cost in neurons goes as slope over error. Slope again.

## The same layer, used again

A stack need not have new weights at every level. Run one layer `T` times and the result is a
stack of `T` copies of it (**proved**):

```lean
theorem loop_is_a_stack_of_copies_of_one_layer
    (layer : Layer State)
    (loop_count : ℕ) :
    let stack_of_copies : LayerStack State := List.replicate loop_count layer
    RUN_LAYERS stack_of_copies = RUN_LOOP layer loop_count := by
```

The tent is the sharpest case, because every layer of the stack on this page is the same two
neurons. Looped, those six numbers draw `2^T` straight pieces (**proved**):

```lean
theorem tent_loop_zigzags_on_the_grid
    (loop_count : ℕ)
    (grid_index : ℕ)
    (index_is_on_grid : grid_index ≤ 2 ^ loop_count) :
    let grid_point : ℝ := (grid_index : ℝ) / 2 ^ loop_count       -- the grid cuts [0, 1] into 2 ^ loop_count equal steps
    let loop_output := RUN_LOOP APPLY_TENT loop_count grid_point  -- the same tent layer, run loop_count times
    let zigzag_value : ℝ := if Even grid_index then 0 else 1      -- 0, 1, 0, 1, ... along the grid
    loop_output = zigzag_value :=
```

![The tent layer looped 1, 2, 3 and 4 times: 2, 4, 8 and 16 straight pieces, each panel from the same 6 parameters.](../../connection-to-transformers/looped-transformers/looped-tent-folds.png)

So the count of parameters says nothing about how squiggly a loop is: the loop count does.

A loop need not fold. If each pass shrinks the distance between two states by a factor `K < 1`
and the input is fed in at every pass, the loop walks to an answer that depends on the input,
and each pass takes the same fraction off the distance to it (**proved**):

```lean
theorem each_loop_multiplies_the_distance_to_the_answer_by_the_shrink_factor
    {layer : Layer State}
    {shrink_factor : ℝ}
    {answer : State}
    (shrink_factor_is_not_negative : 0 ≤ shrink_factor)
    (layer_shrinks :
      ∀ state other, dist (layer state) (layer other)
          ≤ shrink_factor * dist state other)
    (layer_keeps_the_answer : layer answer = answer)
    (start : State)
    (loop_count : ℕ) :
    let state_after_loops := RUN_LOOP layer loop_count start
    dist state_after_loops answer
        ≤ shrink_factor ^ loop_count * dist start answer := by
```

Which of the two a trained layer does decides what one more loop buys: more squiggles, or a
smaller distance to the same answer. **Measured**: a tanh layer built with `K = 0.5` and
`K = 0.9` closed in faster than `K^T`.

![The distance to the answer against loops on a log scale for K = 0.5 and K = 0.9, with the proved bound K^T dashed far above and the stopping-rule estimate dotted just above the measured line.](../../connection-to-transformers/looped-transformers/looped-shrinking-distance.png)

Attention in a loop, training a looped layer, and keeping the output of every loop are on
[Looped transformers](../../connection-to-transformers/looped-transformers/README.md), with the notebooks and the failed predictions.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model, or is asked of its trained form in another row.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | `L` layers of two neurons make `2^L` pieces and pass within `1 / 2^L` of every point (`nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers`); the lower bound is the slope sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md). |
| Vanishes | proved | the same bound `1 / 2^L` holds at every point of the unit square, so its average goes to zero as the depth grows. |
| Flat | proved | for the tent wave with a random shift, which is the model the claim is about: it meets the three conditions of [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) (`the_tent_wave_meets_the_conditions_of_the_theorem`), and the network with its chosen weights is the draw with shift zero, squeezed by `2^(L-1)` (`tent_layers_are_the_tent_wave_squeezed`). For a ReLU network with random weights it is measured ([what the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md), two hidden layers, widths 4 to 1024) and proved only for one hidden layer. |
| Warp | proved | for the network itself: each input of the unit interval can be moved by at most `1 / 2^L`, staying in the interval, to where `L` tent layers give the target's value (`tent_layers_fit_any_target_after_a_small_warp`). |
| Learns faster | open | the weights of the tent are chosen, not trained. A first answer for tied weights is on the page [looped transformers](../../connection-to-transformers/looped-transformers/README.md): a looped tent layer trained by Adam from near the tent did not fit from three loops on. A stack with weights of its own in each layer, trained from random weights, is not run. |
| Double descent | open | nothing is trained here. The page [looped transformers](../../connection-to-transformers/looped-transformers/README.md) measures a peak against the loop count when the output of every loop is kept and a read-out is trained; whether the test error of a trained ReLU network peaks where its number of pieces equals the number of points is not run. |
| Robustness | proved | `L` tent layers move by at most `2^L` per unit of input (`a_stack_of_tent_layers_has_slope_limit_two_to_the_layers`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). The bound grows with the depth, as claim 1 says it must. |
| Spectral bias | open | not studied on this page: whether the model learns its low frequencies before its high ones ([spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) does it for a fixed kernel). |
| Benign overfitting | open | The weights of the tent are chosen, not trained, and a ReLU network is not linear in its weights, so the theorems for a fixed kernel do not cover it. A trained ReLU network is not a row of the table yet. The page of the habit is [fitting the noise without paying](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md). |
| Depth separation | proved | a network with one hidden layer needs `2^L` units to stay within one half of what `L + 1` tent layers draw (`depth_separation`; [width cannot keep up](#width-cannot-keep-up)). |
| Skip and norm | open | the tent stack has no skip connection and no normalisation. [Skip and norm](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) proves that a stack of residual layers with gentle branches never turns; a tent layer has slope 2, so it is not one of those, and what a skip does to a folding stack is not studied. |
| Weight decay | open | The weights of the tent are chosen, not trained, and a ReLU network is not linear in its weights, so the theorems for a fixed kernel do not cover it. A trained ReLU network is not a row of the table yet. The page of the habit is [weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md). |
| Flat minima | open | The weights of the tent are chosen, not trained, and a ReLU network is not linear in its weights, so the theorems for a fixed kernel do not cover it. A trained ReLU network is not a row of the table yet. The page of the habit is [flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md). |
| Pruning | open | The weights of the tent are chosen, not trained, and a ReLU network is not linear in its weights, so the theorems for a fixed kernel do not cover it. A trained ReLU network is not a row of the table yet. The page of the habit is [lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md). |
| Forgetting | open | The weights of the tent are chosen, not trained, and a ReLU network is not linear in its weights, so the theorems for a fixed kernel do not cover it. A trained ReLU network is not a row of the table yet. The page of the habit is [pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md). |
| Edge of stability | open | The weights of the tent are chosen, not trained, and a ReLU network is not linear in its weights, so the theorems for a fixed kernel do not cover it. A trained ReLU network is not a row of the table yet. The page of the habit is [the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md). |
| Same kernel | open | The weights of the tent are chosen, not trained, and a ReLU network is not linear in its weights, so the theorems for a fixed kernel do not cover it. A trained ReLU network is not a row of the table yet. The page of the habit is [same kernel](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md). |

## Run it yourself

[`folds.ipynb`](folds.ipynb) checks the claims on
ReLU networks: a one-neuron chain, the tent layer, and random networks. All
numbers below are **measured**. An experiment is evidence, not a proof.

- **No turns.** 10000 random one-neuron chains, depth 1 to 40, were all
  monotone (644 were not constant). Control: random networks with two neurons
  per layer turned in 104 of 250 draws.
- **Zigzag.** For 1 to 12 tent layers the output on the grid `k / 2 ^ layer_count`
  is exactly 0, 1, 0, 1, and the curve has `2 ^ layer_count` pieces (4096 for
  12 layers, with 24 neurons).
- **Closeness.** The exact distance from 4004 random points of the unit square
  to the curve, never clamped, stayed within `1 / 2 ^ layer_count` for 1 to 10
  layers. The largest distance reaches 0.89, 0.97 and 0.99 of the bound for 1,
  2 and 3 layers, and about 1.00 of it from 4 layers on, so the bound is tight.
  Control: the unfolded line `output = input` has a point 0.71 away.
- **Doubling.** `sin²(PI/2 × tent^n(input))` equals `sin²(2^n × PI/2 × input)`
  to `1e-13` for 1 to 10 folds. It fails for negative inputs, as the hypothesis
  says.
- **Random weights.** The arc length of the curve on [-1, 1], averaged over 60
  networks. **Width** is flat: from width 8 to width 512 it changes by -4% to
  +3% (about 2.6 to 2.9 in every setting). **Depth** does not bear the
  chapter's sentence out. With He scaling of the weights, depth 1 to 16 at
  width 32 changed the length by -14%, -3% and -11% at bias scales 0, 0.5 and 1:
  no growth. With weights 1.5 times He's variance it grows, and not "a little":
  from 3.0 at depth 1 to 27 at depth 16.

![Arc length of random networks against width and depth](random-arc-length.png)

The section "The tent wave" checks the 13 theorems of [`TentWave.lean`](TentWave.lean), one by one, against
predictions written before the run ([`PREDICTIONS-tent-wave.md`](PREDICTIONS-tent-wave.md)). **Measured** (seed 8):
13 of 13 checks passed and all 13 controls failed as they should. Among them: the steepest slope of the wave is 2,
the shifted wave needs a reach of 1/2 and no less, and with a shift uniform on only [0, 1/2) the output's
distribution at two inputs differs by 0.5. The one extra hypothesis, stated above with the second figure, failed.

To run it:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-wind-tunnel/folds/folds.ipynb
```

## What is not shown

The weights of the tent are **chosen**. A network with **random** weights
is another matter. **Measured**: with random weights, more width does
not make the curve longer. What depth does turns on the scale of the
weights. At the standard scale the notebook above finds no growth from 1
to 16 layers. With weights of one and a half times that variance the
curve grows about ninefold. An older script in this repository, with a
different setup, found a modest growth. So "depth makes a random network
squigglier" is not a safe sentence without naming the scale. Nothing
about random weights is proved here.

A **trained** ReLU network is not a row of the tables. **open**. A row needs its own page with a claim and a
measurement for each column, the habits included (learning speed, double descent, benign overfitting, weight
decay, pruning, forgetting, the edge of stability, the shared kernel). The theorems for a fixed kernel do not
cover it, because a ReLU network is not linear in its weights, so most of those cells can only come from
training runs with predictions written first, which have not been made.

## Check yourself

1. What does the tent do to the input 0.3? And two tents in a row?
2. How many straight pieces do 5 tent layers draw, with how many
   neurons? How many neurons would one hidden layer need for the same
   number of pieces?
3. How many tent layers bring the curve within 0.01 of every point of
   the unit square?

**Answers.** (1) The output 0.6, and then 0.8, heights with no unit. (2) 32 pieces with 10 neurons, all
counts. One hidden layer needs about 31, one per corner. (3) Seven layers, since `2 ^ 7` is
128, and `1/128` is below the distance 0.01.

**Where it comes from** (recollected): that depth can make exponentially more pieces than width is [@telgarsky2016benefits].

## Our contributions

One failed prediction and one set of measurements are original here; the theorems about folding are known.

- **Negative result.** The prediction that the sine, ramp and bump targets always need more than half of the warp bound of 1 / 2^L failed in one case: the bump at one layer needs 0.445 of it. **failed**.
- **New measurement.** The arc length of random ReLU networks of width 32 changed by -14%, -3% and -11% from depth 1 to 16 with He scaling (three bias scales), and grew from 3.0 to 27 with 1.5 times that variance. Averages over 60 networks. **measured**.
- **New proof in Lean.** Covering by composed tent maps and depth separation; the proofs checked by Lean (`nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers`, `depth_separation`) were written for this book. **proved**.
- **Known.** The composed tent map makes 2^L pieces, and a shallow network needs exponentially many units to follow it (Telgarsky, 2016).
- **Known.** The tent map is conjugate to angle doubling through the squared sine, a classical fact about the tent and logistic maps.

## Bibliography

- [@telgarsky2016benefits]

Previous: [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) · Next: [Double descent](../../connection-to-double-descent/double-descent/README.md)
