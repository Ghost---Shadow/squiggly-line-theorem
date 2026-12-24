# Three ways to combine slope

**In the repository:** the proofs and the notes of the parts that this page maps sit in the folders of the parts named in the contents.
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md) and [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md).
**The proofs, one by one:** the chapters [The slope of a network](../../connection-to-the-shape-of-a-network/the-slope-of-a-network/README.md) to [The landscape: connected fits and collapsed classes](../../connection-to-the-shape-of-a-network/the-landscape/README.md).

> **Why it matters.** Every network design has to answer what it does to slope, and there are only a few
> answers.
>
> **Where it fits.** A map page about slope, after [One factor, again and
> again](../one-factor/README.md). [Averages](../averages/README.md) takes one of the answers.

## Preliminaries

You need these words first:

- [slope](../../front-and-back-matter/preliminaries/README.md#slope): how much the output changes for each unit the input moves. A slope limit is a
  number no slope passes. In standard words it is a Lipschitz constant. See the chapter
  [Slope](../../the-squiggly-line-theorem/slope/README.md);
- the squeeze of an input, from
  [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md);
- a layer, a stack of layers, and a skip: a layer that adds its input to its branch.

## The idea

The chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) said nearness is bought with slope. So the question to ask of
any network design is: what does it do to slope? Across every result
about architecture in the repository there are only three answers.

> Stacking multiplies slope. Averaging never raises it. A skip adds one.

![Diagram of the three rules, a schematic drawn by a script from the chapter's numbers: stacking 8 layers of slope limit 1.3 gives 8.16, an average sits at or below its steepest member, and a skip with branch slope 0.3, 0.9 or 1.5 gives a layer slope between 0.7 and 1.3, 0.1 and 1.9, or minus 0.5 and 2.5.](../../connection-to-the-shape-of-a-network/the-lift/diagram-three-ways-to-combine.png)

*Diagram of the three rules, drawn by `book/connection-to-the-shape-of-a-network/the-lift/diagrams.ipynb`; it is
a schematic, not a measurement. The heights in the middle panel are
illustrative, the chapter gives no numbers for averaging. Look at the three
shapes: the stack climbs fast, the average stays under the steepest member,
and the skip stays near 1 until its branch slope passes 1, when the interval
reaches 0.*

## Stacking multiplies it

A network is no steeper than the product of the slopes of its layers,
and the gradient comes back through the same product
([`NetworkSlope`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean)).
Several known facts are this one fact.

- **Adversarial examples.** To flip a classifier whose slope is at most
  `slope_limit`, an input must move by at least
  `score / slope_limit`. A steep classifier can be fooled by a small
  nudge. This is the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) read backwards.
- **Vanishing and exploding gradients.** If each layer has gain `gain`,
  then `depth` layers have gain `gain ^ depth`. It dies below one and
  blows up above
  ([`VanishingGradients`](../../fundamentals-signals-through-depth/signals-through-depth/VanishingGradients.lean)).
  A sigmoid's slope is never above one quarter, so sigmoid layers fade
  fast
  ([`Activations`](../../fundamentals-signals-through-depth/signals-through-depth/Activations.lean)).
- **Initialisation.** A fold keeps exactly half the mean squared size of
  a signal that is as often negative as positive. The factor two in He
  initialisation puts it back
  ([`Gain`](../../fundamentals-signals-through-depth/signals-through-depth/Gain.lean)).
- **Convolution.** A convolution layer is no steeper than the summed
  sizes of its kernel weights. Reading every second position is a
  squeeze by two, so by the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) it doubles the slope
  ([`Convolution`](../../fundamentals-convolution/convolution/Convolution.lean)).
- **Temperature.** Dividing the scores by a temperature divides their
  slope and never changes their order.

## Averaging never raises it

An average of models is no steeper than the steepest of them
([`Averaging`](../../connection-to-transformers/test-time-compute/Averaging.lean)).
The same holds for the higher of two lines, which covers max-pooling,
and for a model averaged over shifted or turned copies of its input,
which covers augmentation. The chapter [Averages](../averages/README.md) is about what averages can and
cannot do.

## A skip adds one

A residual layer outputs its input plus a branch. If the branch has
slope at most `branch_slope`, the layer has slope between
`1 − branch_slope` and `1 + branch_slope`
([`Residual`](../../fundamentals-skips-and-normalisation/skips-and-normalisation/Residual.lean)).
That one line says a lot.

- With `branch_slope` below one, the lower bound is above zero. So the
  layer never merges two inputs, which answers question 3 of the chapter [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md).
- A stack of `depth` such layers, each with a branch of slope
  `budget / depth`, has total slope at most `e ^ budget`, however deep
  it is. Depth without explosion.
- The memory cell of an LSTM is the same thing. Its slope per step is
  the forget gate, and exactly one with the gate open.

In the optics picture of the chapter [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md), a skip is a beam that goes round
the plate and rejoins, and a normalisation is an amplifier after it
([`SkipAndNorm`](../../fundamentals-signals-through-depth/signals-through-depth/SkipAndNorm.lean)).
Both hold the factor of the chapter [One factor, again and again](../one-factor/README.md) at one.

## Gates, the one way round the rules

A gate blends several experts using weights that depend on the input.
Its output changes by at most what the experts change, **plus** the
spread between the experts times how fast the gate changes
([`Mixtures`](../../connection-to-the-shape-of-a-network/capacity-and-compression/Mixtures.lean)).
So a blend of gentle experts can still be steep where the gate switches
quickly between experts that disagree. Attention is such a gate.

## What follows

Squiggle can only come from stacking pieces that are steep or that fold
(the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md)). No amount of averaging makes it, and skips only carry it.

## Run it yourself

[`combining_slope.ipynb`](combining_slope.ipynb)
checks one thing per rule, on small random networks of `tanh`, sigmoid and
linear layers. The steepest slope of a network of one input is read off a grid
of 6001 inputs; the stacks with skips use 301 inputs and the exact derivative,
and the gate check uses its own random pairs of inputs. Slopes and gaps below
are **measured** (the networks were run); a number that comes from evaluating a
formula is called **from the formula**. An experiment is evidence, not a proof.
Of the lines the notebook prints, 19 are checks that could fail and passed, and
7 are printed as "by construction, cannot fail" and are not evidence.

![Three panels of measured steepest slope against the bound of each rule, stacking, averaging and adding a skip. All points lie on or below the diagonal; the orthogonal linear stacks and the aligned tanh stacks, built to meet the bound, lie on it, the random networks below](three-ways-to-combine.png)

- **Stacking.** Forty-eight random `tanh` stacks of 1 to 8 layers are never
  steeper than the product of their layer slope limits; the measured slope is
  between 5.6e-03 and 1.00 of the product. The depth-8 stack of orthogonal linear layers of gain 1.3
  has slope 8.16 against 1.3 for one layer: the slopes multiply. (That these
  layers reach the product exactly, relative gap 3.3e-16, holds by how they are
  built and shows only that the bound can be attained.) Sigmoid layers on orthogonal
  weights stay below `0.25 ^ depth`, at 0.70 to 1.00 of it. For a depth-3
  classifier with `slope_limit` 181.33 (its measured steepest slope is 25.06),
  the smallest input move that flipped it, over 300 inputs, was at least 11.50
  times `score / slope_limit`.
- **Averaging.** Over 400 trials of 2 to 6 networks with random shares, the
  average was never steeper than its steepest member (largest ratio 0.9946), and
  the pointwise maximum of two never steeper than the steeper (largest ratio
  1.0000). Averaged over 7 shifted copies of its input, a network was at most
  0.9460 of its own steepest slope. The control, adding the members instead of
  averaging them, was steeper than the steepest member in 215 of the 400 trials.
- **A skip.** One residual layer with a random branch of slope 0.3 had output
  gap over input gap between 0.933 and 1.093 (allowed, from the formula, 0.7 to
  1.3), and with slope 0.9 between 0.720 and 1.217 (allowed 0.1 to 1.9). In one
  dimension a branch of slope 0.9 never merged two inputs (smallest difference
  quotient 0.100), while one of slope 1.5 turned (smallest -0.500); its root, found by
  bisection, is 1.2878, where the output is again the output at 0 (found by
  construction, not a check). Stacks of 1 to 100 layers, with budgets 0.5, 1 and
  2, were never steeper than `(1 + budget / depth) ^ depth` (at most 0.700 of
  it) or than `e ^ budget` (at most 0.9988 of it). Stacks of aligned `tanh`
  branches reach the bound (relative gap 9.8e-15), but they are built so that
  the slope is the formula: attainment by construction, not evidence. With a
  hundred branches of slope 0.01 the bound from the formula is 2.7048; random
  branches measured 1.0040 and aligned branches 2.7048. Without skips, the
  measured slope was at most `(budget / depth) ^ depth` in 18 of the 21 stacks
  (largest ratio 4.79e-01); the three stacks of 100 layers (one per budget) were
  left out, because the measured slope underflowed to 0.0 and the check tests
  nothing there. For a hundred layers of slope 0.01 the bound from the formula
  is `1e-200`; no claim is made about the measured 0.0. Over all the random-branch
  skip stacks the measured slope was between 0.953 and 1.591, where the bound
  from the formula reaches 7.245. The LSTM cell multiplied the gap between two
  memories by the product of the forget gates, which is an identity of the
  recurrence and not a check.
- **The gate.** With three gentle experts (slope at most 0.17) and a sharp
  softmax gate, 20 000 pairs of inputs all changed the blend by at most the
  stated limit (largest ratio 1.000), and the blend's steepest slope was 5.75.
  With the gate made constant the blend's slope was 0.087, below the
  experts' 0.167.

The seven lines printed as "by construction, cannot fail" are not evidence: the
orthogonal linear stacks reaching the product, the root of the branch of slope
1.5, the aligned `tanh` stacks reaching the bound, the LSTM forget-gate
product, the LSTM with open gates keeping the gap, and a branch that is 0.9
times the identity giving the ends 1.900 and 0.100 (two lines). The control
for averaging (adding the members) was first written as 70 percent of the
trials; the first run measured 54 percent, so the threshold was set to half
after that run, as the notebook says. In the random networks the
bounds are usually far from tight. That the real slope is that much gentler is
not proved here.

Not run: convolution, initialisation, temperature, attention, rotated copies of
the input, and the vanishing-gradient table beyond the product of layers.

Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/a-map/combining-slope/combining_slope.ipynb
```

## What is not shown

These are upper limits on slope. A real network is usually far gentler
than the product of its layers allows, and how much gentler is not
proved here. What stands in the way: no smaller limit holds for every choice
of weights, since weights lined up layer by layer reach the product (the
notebook builds such stacks, **measured**). A smaller limit has to use facts
about the weights of a particular network: a law for random weights, with how
products of random matrices concentrate, or a theorem about where training
leaves them. Neither is in the repository.

## Check yourself

A slope is output per unit of input. A score has no unit, and a move of
the input is a distance on the input axis.

1. A network has five layers, each with slope at most 2. How steep can
   it be?
2. A classifier has slope at most 10 (score per unit of input), and gives a
   score of 0.5 to its answer. What is the smallest move of the input that
   could flip it?
3. A hundred residual layers each have a branch of slope 0.01. How steep
   can the stack be? What if the same branches were stacked without
   skips?

**Answers.** (1) At most 32, output per unit of input. (2) At least 0.05, a distance
on the input axis. (3) At most `e`, about
2.72 output per unit of input. Without skips the slope is at most `0.01 ^ 100`: the signal is
gone.

**Where it comes from** (recollected): the product of layer constants as a bound for a network is used in [@bartlett2017spectrally], and the residual layer is [@he2016deep].

## Our contributions

Nothing new: this page restates how Lipschitz constants combine.

- **Known.** The Lipschitz constant of a composition is at most the product of the constants, an average is at most as steep as its steepest member, and a residual layer whose branch has constant L has slope between 1 − L and 1 + L.
- **Known.** A mixture with an input-dependent gate can be steeper than its experts.

## Bibliography

- [@bartlett2017spectrally]
- [@he2016deep]

Previous: [One factor, again and again](../one-factor/README.md) · Next: [Averages](../averages/README.md)
