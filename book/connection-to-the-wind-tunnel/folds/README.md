# Folds

**In the repository:**
[`NarrowChain.lean`](NarrowChain.lean),
[`Depth.lean`](Depth.lean),
[`TentCloser.lean`](TentCloser.lean),
[`Bridge.lean`](Bridge.lean),
[`DepthSeparation.lean`](DepthSeparation.lean).
**You need:** the chapters [Nearness](../../the-squiggly-line-theorem/nearness/README.md) and [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md).

Part I was about curves. Part II is about networks. The first question is
the "parameters" claim of the chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md): can a network buy squiggliness, and
with what?

## The idea

A ReLU neuron computes `max(value, 0)`. Its graph is flat and then
straight, with one corner. To draw a squiggly curve, a network has to
make many corners.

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

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, and about two questions
the theorem does not ask: does the model learn faster, and does it show double descent. The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the page trains nothing.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | `L` layers of two neurons make `2^L` pieces and pass within `1 / 2^L` of every point (`nearest_distance_of_tent_layers_is_at_most_one_over_two_to_the_layers`); the lower bound is the slope sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md). |
| Vanishes | proved | the same bound `1 / 2^L` holds at every point, so its average goes to zero as the depth grows. |
| Flat | measured | with random weights the loss at the start does not change with width or depth in the notebooks of [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) (two hidden layers, widths 4 to 1024); proved there only for one hidden layer. |
| Warp | argued | the tent network covers every label within `1 / 2^L`, so `covering_model_fits_any_target_after_a_small_warp` gives a warp of at most that size; not written for the tent network. |
| Learns faster | open | TODO: the weights of the tent are chosen, not trained. Train a network of the same depth from random weights and ask whether a start with more folds reaches a loss in fewer steps. |
| Double descent | open | TODO: nothing is trained here. Ask whether the test error of a trained ReLU network peaks where its number of pieces equals the number of points. |
| Robustness | argued | the slope tax: a squeezed model is nearer to a label only by being steeper, so a small change of the input can move its output by the slope limit times the change. Read this way the sandwich is the robustness cost of squeezing; [the dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md) says it for networks. |
| Spectral bias | open | not studied on this page: whether the model learns its low frequencies before its high ones ([spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) does it for a fixed kernel). |

## Habits of training (TODO)

The table "If you train models" in the [README](../../../README.md#if-you-train-models) lists habits of practitioners, and each has a page of the book. Each is a column of the variants table, and for this page it is **open** unless the row says otherwise. TODO: for each, state whether it holds for the model of this page, with a result or a reason:

- TODO: **Benign overfitting**: a fit to noisy labels does no harm to new inputs, for this model? ([page](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md))
- TODO: **Depth separation**: depth gives turns that width cannot match, for this model? ([page](../../fundamentals-depth-against-width/depth-against-width/README.md))
- TODO: **Skip and norm**: skips and normalisation keep the signal alive in a deep model, for this model? ([page](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md))
- TODO: **Weight decay**: weight decay and early stopping raise a floor under every direction, for this model? ([page](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md))
- TODO: **Flat minima**: what flatness means for this model, for this model? ([page](../../connection-to-regularisation-losses-and-games/flat-minima/README.md))
- TODO: **Pruning**: how many weights can be dropped, for this model? ([page](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md))
- TODO: **Forgetting**: how far fine-tuning moves what was learned, for this model? ([page](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md))
- TODO: **Edge of stability**: the largest stable step size, for this model? ([page](../../connection-to-how-training-works/edge-of-stability/README.md))
- TODO: **Same kernel**: models with the same kernel predict alike, for this model? ([page](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md))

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

## Check yourself

1. What does the tent do to the input 0.3? And two tents in a row?
2. How many straight pieces do 5 tent layers draw, with how many
   neurons? How many neurons would one hidden layer need for the same
   number of pieces?
3. How many tent layers bring the curve within 0.01 of every point of
   the unit square?

**Answers.** (1) 0.6, and then 0.8. (2) 32 pieces with 10 neurons. One
hidden layer needs about 31, one per corner. (3) Seven, since `2 ^ 7` is
128.

Previous: [The egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md) · Next: [Double descent](../../connection-to-double-descent/double-descent/README.md)
