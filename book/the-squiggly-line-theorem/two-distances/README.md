# Two distances

**In the repository:**
[`Defs.lean`](Defs.lean),
[`Conjecture.lean`](Conjecture.lean).
**You need:** nothing.

The words nearest distance, residual and slope are drawn one diagram each in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** Training only ever sees the vertical error, so a model can look close to its data and still be far in the sense that the loss measures. Every result in the book is about the gap between the two distances.
>
> **Where it fits.** A detail of the chapter [The theorem for sines](../the-sine/README.md), which states the result. This page draws the picture behind it and states the squiggly line conjecture as three claims in a chain: Geometry (a squigglier curve is closer to its data), Parameters (more parameters give a squigglier curve) and Learning (closer means a smaller loss at the start). The chapter [The theorem for sines](../the-sine/README.md) settles Geometry and Learning for sines, the chapters [Slope](../slope/README.md) to [What the loss cannot see](../the-blind-loss/README.md) prove its pieces, and [Folds](../../connection-to-the-wind-tunnel/folds/README.md) takes up Parameters.

## The picture

Scatter some points on a sheet of paper. Without looking at them, draw two
curves from left to right: one smooth, one squiggly. The squiggly one
passes closer to the points, because it visits more of the paper.

A neural network computes a function, and the graph of that function is
such a curve. The points are the training data. So here is an idea about
why big networks learn fast:

> A network with more parameters draws a squigglier curve before training.
> So it starts closer to its data. So it learns faster.

This was the squiggly line conjecture. It is three claims in a chain, and
this book is about what happens to each of them.

## Two ways to be close

"Closer to the data" can mean two different things.

![Sixteen points beside a smooth curve and a squiggly curve, with the two distances drawn.](readme_two_distances.png)

- The **nearest distance** is the distance from a data point to the nearest
  point of the curve, in any direction. This is what your eye sees.
- The **vertical error** is the distance straight up or down from the data
  point to the curve. This is what training measures: the label minus the
  prediction.

However many dimensions the input has (1, 2, 3 or a million), the output is
one number, so the error, and the gradient of the loss with respect to the
output, has only one direction: the vertical one. Training never sees the
sideways distance. That is why the vertical line is the one that matters.

**An example.** The model is the straight line `y = 3x`, where the input
`x` and the output `y` are plain numbers with no physical unit and the slope,
3, is output per unit of input. The data point is `(0, 1)`. Straight down
from the point, the line is at height 0, so the vertical error is 1, a height
on the output axis. But the line is steep, and it passes much closer than
that off to the side: the nearest distance is `1 / √10`, about 0.32, a
slanted length that counts 1 of input as long as 1 of output.

![The line y = 3x and the point (0, 1). A solid orange line of length 1 goes straight down to the line. A dashed blue line of length 0.32 goes to the nearest point, at a right angle.](two-distances-line.png)

The whole theorem lives in the gap between these two numbers.

## The words the proofs use

The Lean files give each of these things a name. You will see them in
every chapter.

| Name | Meaning | In Python |
|---|---|---|
| `Model Inputs` | a function from inputs to real numbers | `Callable[[Input], float]` |
| `DataPoint Inputs` | a pair `(input, label)` | `tuple[Input, float]` |
| `GET_INPUT`, `GET_LABEL` | the two parts of a data point | `data_point[0]`, `data_point[1]` |
| `GET_GRAPH` | the squiggly line: every `(input, model(input))` | |
| `GET_NEAREST_DISTANCE` | distance from a data point to the line | |
| `GET_VERTICAL_ERROR` | `abs(label - model(input))` | |
| `GET_RESIDUAL_LOSS` | any loss that reads only `label - model(input)` | |

The names in capitals are functions and constants. Functions are verbs:
`GET_NEAREST_DISTANCE model data_point` returns a number.

## The conjecture, as three claims

| # | Claim | What happens to it |
|---|---|---|
| 1 | **Geometry.** A squigglier curve has a smaller nearest distance. | True. The chapters [The theorem for sines](../the-sine/README.md), [Nearness](../nearness/README.md) and [The theorem for any function](../any-function/README.md). |
| 2 | **Parameters.** More parameters give a squigglier curve. | Mixed. True for depth, the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md). Open for random weights, the chapter [What is not here](../../what-is-not-here/what-is-not-here/README.md). |
| 3 | **Learning.** A smaller nearest distance means a smaller loss at the start. | False for any loss that reads one input at a time, on average over the random start. The chapter [What the loss cannot see](../the-blind-loss/README.md). |

So the picture is right and the conclusion is wrong. The nearness is real,
but the loss cannot see it. What the nearness does buy is a short distance
to move, and the chapter [Travel](../../why-networks-obey-it/travel/README.md) measures that distance.

## What the nearness does buy: the warp

The loss cannot see the nearness, but a small move can use it. Say you
want the model to output a target at every input. Instead of changing the
model, change where you read it. The **warp** sends each input to a nearby
input at which the model already outputs what the target wants there. A
model that passes near every label in position, even when it is far in
height, can be read this way.

**An example.** The model is `sin(x)` and the target is the constant `0.5`.
The values of the model and the target are heights on the output axis. The
inputs, the moves and the bounds `π` and `π / 8` are places and distances on
the input axis. The 8 in `sin(8x)` is a frequency, the number of waves in a
stretch of `2π` of input.
At input `0` the model says `0`, which is wrong by `0.5`. Move the input to
`0.5236` (that is `π / 6`) and the model says exactly `0.5`. At input `2`
the model says `0.909`. Move the input to `2.618` (that is `5π / 6`) and it
says `0.5`, a move of `0.618`. Every input has such a place within `π`, one
full wave, so no input moves further than `π`. For `sin(8x)` the waves are
eight times narrower and no move is longer than `π / 8`, about `0.39`.

![Diagram of the warp example, a schematic and not a measurement. Top: the curve sin(x) and the target 0.5 as a dashed line. At input 0 the model says 0 and the moved input is 0.5236; at input 2 the model says 0.909 and the moved input is 2.618, a move of 0.618. Bottom: the curve sin(8x) with the same two inputs, where the moves are 0.065 and 0.102, inside the shaded reach of π / 8.](diagram-warp.png)

*Diagram of the example above, drawn from its numbers by
`book/the-squiggly-line-theorem/two-distances/diagrams.ipynb`; it is a schematic. Look
at the black segments along the dashed target: each is the move of one input
to a place where the model already says 0.5. In the top panel they are 0.5236
and 0.618, well inside π. In the bottom panel the waves are eight times
narrower and the moves are short, inside the shaded window of π / 8.*

So a warp is a way to move each input by at most `reach` so that the model,
read at the moved input, equals the target. The chapter [Nearness](../nearness/README.md) states it in Lean and
proves that one exists. A warp is not a new model, and the book does not
claim that training finds it.

## Run it yourself

[`two_distances.ipynb`](two_distances.ipynb)
checks this chapter in PyTorch. It measures the example (nearest distance 0.31623,
and `1 / √10` is 0.31623), the flat-line answer, and, on 1200 random points
and sine models, that the nearest distance was never larger than the
vertical error. The measurement does not use the point straight above or
below the data point as a sample, so it could have failed. This is a
check by measurement, not a proof. The chapter [Slope](../slope/README.md) proves it.

## Check yourself

1. The model is the flat line `y = 0` and the data point is `(2, 5)`. What
   are the two distances?
2. Can the nearest distance be larger than the vertical error?
3. Which of the two does a regression loss measure?

**Answers.** (1) Both are 5: the nearest point of a flat line is straight
below. (2) No. Straight up or down is one way to reach the curve, so the
nearest way is no longer. The chapter [Slope](../slope/README.md) proves it. (3) The vertical error.

**Where it comes from** (recollected): fitting by the distance straight to the line, in place of the vertical residual, is total least squares [@golub1980total].

## Our contributions

Nothing new: this page draws the two distances and states the conjecture that other pages test.

- **Known.** The vertical residual of ordinary least squares against the orthogonal distance of
  total least squares.

## Bibliography

- [@golub1980total]

Previous: [The theorem for sines](../the-sine/README.md) · Next: [Slope](../slope/README.md)
