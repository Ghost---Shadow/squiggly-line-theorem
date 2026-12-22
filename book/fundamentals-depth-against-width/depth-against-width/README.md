# Depth against width

**In the repository:**
[`DepthSeparation.lean`](../../connection-to-the-wind-tunnel/folds/DepthSeparation.lean),
[`UniversalApproximation.lean`](../../connection-to-the-wind-tunnel/folds/UniversalApproximation.lean),
[`KolmogorovArnold.lean`](KolmogorovArnold.lean),
notes [`README.md`](README.md) and
[`README.md`](README.md).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) and [Folds](../../connection-to-the-wind-tunnel/folds/README.md).

## The idea

"A network with one hidden layer can approximate any continuous
function." This is the universal approximation theorem (**recollected**:
Cybenko 1989; Hornik 1991; Leshno et al. 1993), and it is often quoted as
"a network can learn anything". It says less. It says a good network
exists. It does not say how big it is, or that training finds it.

This chapter puts a price on it, from two sides. From above: a ReLU
network with one hidden layer follows a function of slope at most
`slope_limit` to within `tolerance` with about `slope_limit / tolerance`
units. From below: a function with many turns costs one unit per turn
when the network is wide and shallow, and only a few neurons when it is
deep (**recollected**: Telgarsky 2016 [@telgarsky2016benefits], "Benefits of depth in neural
networks" [@telgarsky2016benefits]). The chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) met the second result. Here you see both together,
and a third result that follows from the first.

> Wide and shallow pays one unit per turn. Deep pays one layer per
> doubling of turns. One hidden layer pays slope over error to follow
> any gentle function.

## An example you can do by hand

**Depth.** The tent layer of the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) is `2 × relu(input) − 4 × relu(input −
1/2)`: two neurons. It sends `input` to `2 × input` up to one half and to `2 − 2 × input`
after. Stack three of them. At `1/8` the first gives `1/4`, the second
`1/2`, the third `1`. At `2/8` the values are `1/2`, `1`, `0`. On the
nine grid points `0, 1/8, ..., 1` the stack gives `0, 1, 0, 1, 0, 1, 0,
1, 0`. That is four peaks from six neurons. Ten tent layers use 20
neurons and make 512 peaks.

**Width.** A one-hidden-layer network follows those four peaks only if
it has at least four units: the theorem below says `2 ^ 2`, which is 4.
For ten tent layers it says at least `2 ^ 9`, which is 512 units, against
20.

**The price of a slope.** Let `model` have slope at most 2. Cut the
interval from 0 to 1 into `piece_count` pieces. The network of this
chapter has `2 × piece_count` units and is within
`2 × 2 / piece_count` of `model`. For a tolerance of 0.1 you need
`4 / piece_count ≤ 0.1`, so 40 pieces, so 80 units.

![Diagram of the example, a schematic drawn by a script from the chapter's numbers: one, two and three stacked tent layers make 1, 2 and 4 peaks from 2, 4 and 6 neurons, with the values 0, 1, 0, 1, 0, 1, 0, 1, 0 on the nine grid points; a network with one hidden layer needs at least 4 units for the three layers and 512 for ten, against 6 and 20 neurons; and the price of a slope of 2 at tolerance 0.1 is 40 pieces and 80 units.](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/diagram-deep-narrow-vs-wide.png)

*Diagram of the example above, drawn from its numbers by
`book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/diagrams.ipynb`; it is a schematic, not a measurement. Look at the bottom panel: the red line, the units a wide and shallow network needs, doubles with every tent layer, and the blue line, the neurons of the deep stack, only grows by two.*

## The statement

The cost of wide and shallow, from below.

```lean
/-- **Depth separation.** `layer_count + 1` tent layers use
`2 (layer_count + 1)` neurons. A network with one hidden layer that stays
within one half of them at the `2 ^ (layer_count + 1) + 1` grid points has at
least `2 ^ layer_count` units. -/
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

`EVALUATE_SHALLOW_NETWORK` is the Python `sum(gain[j] × max(slope[j] ×
input + bias[j], 0) for j in units)`: a sum of ReLU units. `Finset Index`
is the set of unit names, and `units.card` is how many there are.
`APPLY_TENT^[layer_count + 1]` is the tent layer applied `layer_count +
1` times. The network has to be within one half only at the grid points,
which is a weak demand: below one half where the stack is 0, above where
it is 1.

The cost from above.

```lean
/-- **A network of `2 * piece_count` units is within
`2 * slope_limit / piece_count` of `model`.** -/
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

*Read aloud:* on the interval from 0 to 1, a function of slope at most
`slope_limit` is within `2 × slope_limit / piece_count` of the ReLU
network with `2 × piece_count` units that follows it piece by piece.

`INTERPOLATE_WITH_RELU model piece_count piece_count` is that network.
From it, `universal_approximation` says that for any `tolerance > 0` some
number of pieces is enough. And `edge_curve_is_a_few_folds` says the same for a
node that adds one learnable curve per input: its ReLU version is within
`2 × (sum of the slope limits) / piece_count` of it. `folds_needed_go_as_slope_over_error` turns that into a count: the folds
needed go as slope over error. The statement is a
sum over the inputs, so it needs the sum of the slope limits of the
curves.

## Why it is true

**Below.** A ReLU unit is flat on one side of a point, its kink, and a
straight slope on the other (`relu_unit_is_straight_away_from_its_kink`). So on any stretch with
no kink in it, every unit is a straight line, and so is their sum. A
straight line cannot be lower at both ends of a stretch than in the
middle (`not_zigzag`). So a stretch where the network goes up and then
down holds the kink of some unit (`every_up_and_down_holds_a_kink`). A zigzag with
`turn_count` ups and downs has that many stretches that do not overlap,
and a unit has one kink. So each needs a different unit
(`one_unit_per_turn`). The stacked tent has `2 ^ layer_count` turns on
the grid, and the network is allowed an error of one half, so it must go
up and down at each (`depth_separation`).

The left panel counts the straight pieces of the stack of tent layers (**from the
formula**: the stack evaluated) and of sampled one-hidden-layer networks with every kink
inside the interval (**measured**), against neurons. The right panel shows the best
largest error at the grid points that a fitted one-hidden-layer network can reach
(**measured**), against its number of kinks, for stacks of two and three tent layers.

![Pieces against neurons for the tent stack and for one hidden layer with the bound units plus one, and the best grid error of one hidden layer against its kinks for two and three tent layers, which stays at one half until every grid point has a kink](pieces-against-neurons.png)

**Above.** A ramp is flat, then rises across one piece, then is flat at
full height. It is two ReLU units: one switches the rise on, one switches
it off (`EVALUATE_RAMP`). Scale each ramp to match the rise of `model`
across its piece and add them. Before a piece, its ramp adds nothing.
After it, its ramp adds the full rise, so the network sits exactly on
`model` at the end of each piece. Inside a piece the network runs
straight between two values of `model`, and `model` cannot stray far
from either end, because its slope is at most `slope_limit`. Going
piece by piece along the interval gives the bound `ramps_follow_the_function_piece_by_piece`.

**From the formula**: the largest error of the ramp network (built by the theorem's recipe, not fitted) against the number of pieces,
for two targets, with the bound of the theorem. The control, `sin(30 x)` judged
with the wrong slope limit 3, lies above the bound.

![Largest error of the ramp network against the number of pieces on log axes, for sin(3x) and 2|x-0.33| under their bounds, and a control with a wrong slope limit that crosses above the slope 3 bound at some piece counts](error-against-pieces.png)

## What it explains

That the universal approximation theorem is true and is not the comfort it
sounds like. The proof here is for one input, and it gives the size: the
number of units goes as `slope_limit / tolerance`. This is the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)
again. A squigglier target is a steeper one, and a steeper one costs
units in proportion.

That depth is worth having. A wide and shallow network pays one unit per
turn. A deep one doubles the turns at every layer. The result is for a
chosen target, the stacked tent, so it says depth can be exponentially
cheaper for some functions. It does not say real data needs it
(**open**).

That a learnable curve on an edge of a Kolmogorov–Arnold network is a few
folds. How many is set by total slope over the error allowed, as
everywhere in this chapter.

## How this meets the squiggly line

Through **slope** (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)) and **folds** (the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)). A fold is how a
layer buys a turn. Squiggliness is what parameters buy, and this chapter
says how the price depends on where they are put: in width, one turn per
unit; in depth, double the turns per layer. By the theorem of the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) a
squigglier line starts closer to the data.

## The four claims on this page

The model of this page is a ReLU network with one input. Its units sit in one hidden layer, or in a stack of tent
layers, and the dial is the number of units or the number of layers. The four claims of
[the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average
nearest distance vanishes, the loss is flat, and a small warp fits any target. Here is what this page says about each,
and about the questions the theorem does not ask: does the model learn faster, does it show double descent, and do the
habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models) hold for it. The
strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem),
**open**, and **refuted** (measured, and the prediction failed). **n/a** means the question cannot be asked of the
model. No weight on this page is trained by gradient descent, so every question about training is **open** here.

| Claim | Status | Why |
|---|---|---|
| Squeezed | argued | In width a network buys one turn per unit, and no more: `one_unit_per_turn`. In depth it doubles the turns with each layer. By [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) a squigglier line is closer to the data ([How this meets the squiggly line](#how-this-meets-the-squiggly-line)). The reach of a network of `units` units is not written here. For the stack of tent layers it is proved in the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md). |
| Vanishes | open | The page has no bound on the average nearest distance of a network with one hidden layer. It would follow from a reach that holds at every point, as it does for the tent layers in the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md). |
| Flat | open | No network on this page has random weights, and no loss at the start is computed. [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md) is the place. |
| Warp | open | The page fits a target by choosing the weights: `relu_network_close` puts the network within `2 × slope_limit / piece_count` of any function with a slope limit. It does not fit a target by a small shift of the input. |
| Learns faster | open | Nothing is trained here. The tent layers are chosen, the ramp network is built by a recipe, and the fitted networks come from a linear program. Whether gradient descent finds any of them is **open** ([What is not shown](#what-is-not-shown)). |
| Double descent | open | No test error is computed on this page ([Double descent](../../connection-to-double-descent/double-descent/README.md) is the place). |
| Robustness | open | The page counts units against slope: about `slope_limit / tolerance` of them. It does not say how far a small change of the input moves the output ([the dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold/README.md) is the place). |
| Spectral bias | open | Nothing is trained, so the order in which the turns are learned is not seen ([spectral bias](../../fundamentals-strong-directions-first/spectral-bias/README.md) proves an order for a fixed kernel). |
| Benign overfitting | open | No noisy label is fitted on this page ([benign overfitting](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) is the place). |
| Depth separation | proved | `depth_separation`: a network with one hidden layer that stays within one half of `layer_count + 1` tent layers at the grid points has at least `2 ^ layer_count` units. `depth_separation_one_unit_per_inner_grid_point` raises that to `2 ^ (layer_count + 1) - 1`. The stack uses `2 × (layer_count + 1)` neurons ([The statement](#the-statement)). The fitted networks needed 3 and 7 kinks for `layer_count` 1 and 2 (**measured**, [Run it yourself](#run-it-yourself)). |
| Skip and norm | open | The stack of tent layers has no skip and no normalisation, and the page does not ask what either would do to it ([skips and norms as polarizers](../../fundamentals-skips-and-normalisation/skip-and-norm/README.md) is the place). |
| Weight decay | open | Nothing is trained here, so no decay is applied. [Weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md) states its floor for a model linear in its weights with a fixed kernel. |
| Flat minima | open | No loss landscape is studied on this page ([flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md) is the place). |
| Pruning | open | The two theorems of depth separation are a floor on the units of a wide network that follows the stack: with fewer than `2 ^ (layer_count + 1) - 1` units it cannot. What dropping weights does to training is not studied here ([lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md) is the place). |
| Forgetting | open | No second task is trained on this page ([pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md) is the place). |
| Edge of stability | open | No step size appears on this page ([the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md) is the place). |
| Same kernel | open | No kernel is computed for these networks ([same kernel, same predictions](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md) is the place). |

## Run it yourself

[`depth_against_width.ipynb`](depth_against_width.ipynb)
checks the claims on stacked tent layers and one-hidden-layer ReLU networks.
Numbers are **measured** where a network was sampled or fitted, and **from the formula** where the chapter's
formula or construction was evaluated. An experiment is evidence, not a proof.

- **By hand** (**from the formula**: the stack evaluated, not trained). Three tent layers give `1/4, 1/2, 1` at `1/8` and `1/2, 1, 0`
  at `2/8`, and 0, 1, 0, 1, 0, 1, 0, 1, 0 on the nine grid points. Ten layers
  alternate the same way on 1025 grid points. The peak counts (4 and 512) and the
  neuron counts (6 and 20) are by construction and are not checks.
- **One kink per unit** (**measured**, sampled networks). In 960 random one-hidden-layer networks of 1 to 24
  units no network had more than `units + 1` pieces, and with every kink placed
  inside the interval the count `units + 1` was reached at all 24 unit counts.
  Control (the tent stack, **from the formula**): it has `2 ^ layer_count` pieces from `2 * layer_count`
  neurons, so from 6 neurons on it beats `units + 1`; at 24 neurons it has 4096
  pieces against at most 25.
- **Depth separation** (**measured**, fitted). For the best fit (a linear program over the gains, with
  free constant and slope), fewer than `2 ^ layer_count` kinks never got below an
  error of one half, for `layer_count` 1 and 2 (exhaustive over the candidate
  kink positions described in the notebook) and for 3 (a random then a local search,
  which cannot prove it: best error found 0.5000 with 7 kinks). Control: one kink
  at every interior grid point fits exactly, with 3, 7 and 15 kinks for
  `layer_count` 1, 2 and 3. The theorem `depth_separation` is **not tight** in these runs: the fewest
  kinks found within one half were 3 and 7 for `layer_count` 1 and 2, against
  the bounds 2 and 4. A straight piece crosses the level one half once, and the
  grid values alternate around it, so every interior grid point needs a kink. This explanation was **argued** when the notebook was written. It is now **proved**: `depth_separation_one_unit_per_inner_grid_point` says that a network with one hidden layer that stays within one half of `layer_count + 1` tent layers at the grid points has at least `2 ^ (layer_count + 1) - 1` units, one for every grid point strictly inside. For `layer_count` 1 and 2 that is 3 and 7, the numbers found. The proof counts the places where the network crosses one half and finds a kink between every two of them (`one_unit_per_crossing_less_one`). The fewest kinks found for 4 to 6 kinks come from a coarser candidate grid than those for 0 to 3, so they are the fewest *found*, not proved needed.
- **Closeness** (the ramp network is built by the theorem's recipe, so it is **from the formula**; the errors are measured on it). It stayed within `2 * slope_limit / piece_count`
  for 1 to 640 pieces for `sin(3 x)`, `2 |x - 0.33|` and the three-layer tent
  stack. The largest `error × piece_count / slope_limit` was 0.31, 0.48 and
  0.50 (the bound allows 2), so the bound is loose by a factor of about four.
  Control: `sin(30 x)` with the slope limit 3 wrongly assumed reaches 1.62 times
  the claimed bound.
- **Check-yourself numbers** (same construction). Slope limit 2, 40 pieces, 80 units: error 0.016
  against 0.1. Slope limit 3, 60 pieces, 120 units: error 0.0003 against 0.1.
  A Kolmogorov–Arnold node with three sine edges, slope limits 1, 2, 3 and 100
  pieces: error 0.0002 against 0.12.

To run it:

```bash
jupyter nbconvert --to notebook --execute --inplace book/fundamentals-depth-against-width/depth-against-width/depth_against_width.ipynb
```

## What is not shown

- **Two hidden layers against three.** The depth result compares one
  hidden layer with many (**open**).
- **Functions that matter.** The stacked tent is a made-up target.
  Whether real data needs this many turns is not addressed (**open**).
- **Functions that are only continuous.** The approximation proof is for
  bounded slope. A continuous function on a closed interval can be handled
  with a little more care (**recollected**), and that is not done here.
- **More than one input.** The construction is for one input. In many
  dimensions the count of pieces grows very fast (**recollected**).
- **Training.** That a network exists does not mean gradient descent finds
  it (**open**).
- **Other activations.** The counting uses the fact that a ReLU unit has
  one kink.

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
`layer_count` is 4, and by `depth_separation` at least `2 ^ 4 = 16`
units. (2) The error bound is `2 × 3 / piece_count = 6 / piece_count`.
For this to be at most 0.1 you need `piece_count` of at least 60, which
means `2 × 60 = 120` units. (3) At most `2 × (1 + 2 + 3) / 100 = 0.12`, by
`edge_curve_is_a_few_folds`.

## Bibliography

- [@telgarsky2016benefits]

Previous: [Classification](../../fundamentals-classification/classification/README.md) · Next: [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md)
