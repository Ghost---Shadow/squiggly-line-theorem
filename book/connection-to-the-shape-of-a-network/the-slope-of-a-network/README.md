# The slope of a network

**In the repository:**
[`NetworkSlope.lean`](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/NetworkSlope.lean),
note [`network-slope.md`](../network-slope/README.md).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md) and [Three ways to combine slope](../../a-map/combining-slope/README.md).
The words *slope*, *nearest distance* and *vertical error* also have pictures in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** Nearness is bought with slope, so the first thing to ask of a network is how steep
> it can be.
>
> **Where it fits.** The Parameters claim for whole networks. [How steep a network can be, and what that
> slope costs](../network-slope/README.md) adds what the slope costs.

## The idea

The chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) said a curve is near its data only by being steep. So the
first thing to ask of a network is how steep it can be. A network is a
stack of layers, and a stack is easy to measure: if you know how much
each layer can stretch a distance, you know how much the whole stack can.

Think of a photocopier chain. The first copier enlarges by 2, the second
reduces by half, the third enlarges by 3. Two points one centimetre
apart on the original end up at most `2 × 0.5 × 3 = 3` centimetres apart
on the last copy. The stretches multiply.

> A stack of layers is no steeper than the product of the slopes of its
> layers. The gradient coming back is held down by the same product.

## An example you can do by hand

**Units.** A slope limit is units of output for each unit of input, so the
slope of a layer that keeps the unit (the photocopier: centimetres in,
centimetres out) has no unit. The vertical error is in units of output. The
formula `1 / √(1 + 3²)` measures across and up together, so it takes the
input and the output in the same unit. A score is in score units, so score
over slope is a move in input units. A weight of the linear model is score
units for each input unit, and the nudge is in input units. The same holds in
Check yourself: the answers are a slope limit, a move in input units and a
change of score.

A network has three layers with slopes at most 2, 0.5 and 3, and a
readout of slope at most 1. The product is `2 × 0.5 × 3 × 1 = 3`.

At a data point the vertical error is 1. By the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) the nearest
distance is at least `1 / √(1 + 3²) = 1 / √10`, which is about 0.32. This
network cannot pass closer to that point than 0.32 unless its slope is
larger than 3.

Now use the same slope bound on a classifier. Its score at an input is
0.6. To make the score zero or negative, the input must move by at least
`0.6 / 3 = 0.2`. A smaller move cannot do it, because a move of size 0.2
changes the score by at most `3 × 0.2 = 0.6`.

Last, a linear model with three weights 2, −3 and 1. Add up their sizes:
`2 + 3 + 1 = 6`. Move each input by 0.05, in the direction of the sign of
its weight: up, down, up. The score changes by
`2 × 0.05 + (−3) × (−0.05) + 1 × 0.05 = 0.1 + 0.15 + 0.05 = 0.3`. That is
`0.05 × 6`. No nudge of at most 0.05 per input does more.

![Diagram of the example, a schematic drawn by a script from the chapter's numbers: a gap of 1 cm stretched by layers of slope 2, 0.5, 3 and 1 becomes at most 2, 1, 3 and 3 cm; a score of 0.6 under slope limit 3 cannot reach zero before a move of 0.2; and a linear model with weights 2, minus 3 and 1 changes by 0.15 plus 0.1 plus 0.05 equals 0.3 under a nudge of 0.05.](../../fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/diagram-slopes-multiply.png)

*Diagram of the example above, drawn from its numbers by
`book/fundamentals-the-perceptron-xor-and-no-free-lunch/the-perceptron/diagrams.ipynb`; it is a schematic, not a measurement. Look at the top row: the slopes multiply along the chain, so the last gap is at most 3 times the first.*

## The statement

```lean
/-- **A network is no steeper than the product of its layers.** -/
theorem network_slope_is_at_most_product_of_layer_slopes
    {layers : LayerStack State}
    {slopes : List SlopeLimit}
    (each_layer_has_its_slope :
      List.Forall₂ (fun layer slope => LipschitzWith slope layer)
        layers slopes) :
    let network       := RUN_LAYERS layers
    let slope_product := slopes.prod  -- slopes multiply when functions are composed
    LipschitzWith slope_product network := by
```

*Read aloud:* if every layer in a list has its own slope limit, then
running all the layers one after another has a slope limit equal to the
product of those limits.

`RUN_LAYERS` feeds a state through a list of layers in order, as in
the chapter [Layers as polarizers](../../connection-to-exotic-hardware-light-and-rubber/polarizers/README.md). `List.Forall₂` says the list of layers and the list of
slopes match up one to one. `slopes.prod` is the product of the list.

**Measured.** The steepest slope found in 96 random ReLU networks of 1 to 8 layers, against the product of their layers' slope limits. Every network is below the line where measured equals the bound, and the gap widens with depth.

![Steepest slope found against the product of the layers' slope limits, for random ReLU networks of 1 to 8 layers, coloured by depth; every point lies below the line measured = bound, and deeper networks lie further below](measured-against-product.png)

```lean
/-- **Flipping a classifier takes a move of at least score over slope.** If the
score at `input` is positive and the score at `other_input` is not, then
`other_input` is at least `score / slope_limit` away. -/
theorem flipping_a_classifier_needs_a_move_of_score_over_slope
    {Inputs : Type*} [PseudoMetricSpace Inputs]
    {model : Inputs → ℝ}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    {input other_input : Inputs}
    (score_has_flipped : model other_input ≤ 0) :
    let score         := model input
    let allowed_score : ℝ := slope_limit * dist input other_input  -- the score cannot change faster than the slope
    score ≤ allowed_score := by
```

*Read aloud:* if a score of slope at most `slope_limit` has fallen to
zero or below at `other_input`, then the score at `input` was at most
`slope_limit` times the distance between the two inputs.

Dividing both sides by `slope_limit` gives the move of at least
`score / slope_limit`.

**Measured.** The distance moved to flip a random ReLU network's answer, against score over the product of its slopes. Left: with the right slope bound, every flip found lies above the line. Right, a control: with a slope-2 activation but the weight-norm product still claimed as the bound, the flips fall below the line.

![Two panels of the distance moved to flip an answer against score over the slope bound. Left: random ReLU networks, all flips above the line distance = score over bound. Right: a network with a slope-2 activation and a too-small claimed bound, flips below the line](flip-distance.png)

The rest of the file is named here. `relu_slope_is_at_most_one` says a ReLU has
slope at most one. `layer_slope_is_at_most_weight_size` says a layer made of
weights followed by such an activation is no steeper than the size of its
weights. `vertical_error_of_network_is_at_most_stretch_times_nearest_distance` is the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) sandwich with the
product of slopes in place of the slope limit. `backpropagation_runs_the_layers_in_reverse`
says the transpose of a two-step map is the two transposes in reverse
order. `gradient_coming_back_is_at_most_the_same_product` says its size is at most the product of
the two sizes. `GET_LINEAR_SCORE` is the score of a linear model, and
`worst_small_nudge_moves_the_score_by_size_times_summed_weights` and `no_nudge_moves_the_score_by_more` are the nudge result of the
example. `larger_score_has_larger_share` and `temperature_never_changes_the_ranking` are
about temperature, and `critic_of_slope_one_reports_at_most_the_distance` is about a critic of slope
one. The chapter [Hard choices and temperature](../../connection-to-similarity-and-counting/hard-choices-and-temperature/README.md) comes back to temperature.

## Why it is true

**The product.** The proof is by induction on the list of layers. With no
layers the network is the identity, which has slope one, and one is the
product of an empty list. With one more layer in front, the new network is
the old network after that layer. If the old network stretches by at most
`slope_product` and the new layer by at most its own slope, then the pair
stretches by at most their product. That is the rule for composing
slope limits, and it is all the proof uses.

**The ReLU.** `max input 0` changes by at most the input changes. The
weights change a distance by at most their size. So weights then ReLU
change it by at most the size of the weights.

**The flip.** The score changes by at most `slope_limit` times the
distance between the inputs. Going from `input` to `other_input` it
falls from `score` to at most zero, so it falls by at least `score`. So
`score` is at most `slope_limit × dist`.

**The way back.** Backpropagation sends the error through the layers in
reverse, each layer applying its transpose. Taking the transpose of a
two-step map swaps the order of the two steps. The size of a two-step map
is at most the product of the two sizes, and a map and its transpose
have the same size. So the gradient is held down by the same product as
the signal going forward.

**The nudge.** Each term of the score is a weight times an input. Moving
an input by the nudge in the direction of the sign of its weight adds the
size of the weight times the nudge. Any other nudge of the same limit adds
no more.

## What it explains

The product explains several habits. Weight decay shrinks every factor of
the product. Spectral normalisation holds every factor at one, which is
what Miyato et al. 2018 do to the discriminator of a GAN ([@miyato2018spectral], read in the paper); the chapter [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md) says more about it. A
well-known test-error bound for deep networks is written in this product
times a correction factor (Bartlett, Foster and Telgarsky 2017
[@bartlett2017spectrally], read in the paper). The proof here is the
product itself, not that bound.

The flip result is the usual account of adversarial examples: a steep
classifier can be flipped by a small move. For a linear model the nudge
result makes it exact. With a thousand inputs and every weight of size
0.01, the sum of sizes is 10, so a nudge of 0.01 per input moves the score
by 0.1. Each input moved a little, and the total is large. That is the
account that Goodfellow, Shlens and Szegedy 2015 give of why images can be
changed invisibly ([@goodfellow2015explaining], read in the paper).

The gradient result says slope and gradient share one fate. A product well
below one is a flat network and a vanishing gradient. A product well above
one is a squiggly network and an exploding gradient. The chapter [Signals through depth](../../fundamentals-signals-through-depth/signals-through-depth/README.md) follows
that through depth.

## How this meets the squiggly line

This chapter is the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) applied to a stack. The idea used is **slope**,
and the new fact is that slopes multiply when layers are stacked, which is
the first of the three answers of the chapter [Three ways to combine slope](../../a-map/combining-slope/README.md). The fold of the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md) enters
through the ReLU, whose slope is at most one: a fold costs no slope, and
the slope of a network comes from its weights.

## Run it yourself

[`the_slope_of_a_network.ipynb`](the_slope_of_a_network.ipynb)
builds random ReLU networks (width 64, input dimension 64, Gaussian weights) and
takes each layer's slope as the spectral norm of its weight matrix. In 96
networks of 1 to 8 layers, the largest gradient norm found over 3000 inputs
was never above the product, and neither was the largest ratio over 3000 pairs
of inputs. The largest ratio of gradient norm to product was 0.54 (**measured**).
Its median fell from 0.51 at one layer to 0.001 at eight, so the bound is far
from reached by a random network (the gradient norms are a sample, a lower
bound on the true steepest slope). As controls, 12 identity-weight networks
(depths 2 to 5, three readouts each) on positive inputs reach the bound to
1e-16, and the same 12 with a slope-2 activation, the old product still
claimed, have a measured slope 4 to 32 times the claim. That family is one
kind of network, so this shows the hypothesis matters, not that it fails for
every network. For flips, 100 starts were tried and a gradient attack with
random directions found a flip for all 100; each was at least `score / bound`
away, by a factor of 2.4 to 163 (median 11). The attack is weak and finds
only some flips, so this check has low power. In the slope-2 control, 36
flips from 36 starts came at 0.04 to 0.35 of the claimed limit. For the
linear nudge, the arithmetic of the examples and the value of the sign nudge
are identities of the formula and are **not** evidence. The evidence is two
searches: the best of 20 000 random nudges in 100 dimensions reached 0.31 of
the bound, and over all 4096 corners of the box in 12 dimensions none passed
it. These are measurements of random networks, not a proof; the proofs are in
`NetworkSlope.lean`. Run it with
`jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/the-slope-of-a-network/the_slope_of_a_network.ipynb`.

## What is not shown

- **That networks reach the bound.** The product of the sizes of the
  layers is an upper limit. On small trained ReLU networks Jordan and
  Dimakis 2020 computed the exact Lipschitz constant and found the product
  bound several times too large or more ([@jordan2020exactly], read in the
  paper; their bound also carries a factor for a change of norm). *In the
  way:* "every network reaches the bound" is false. A first layer that keeps
  only the first coordinate and a second that keeps only the second have
  slope one each, and together they give zero (**argued**). What is left is
  how steep a random or a trained network is. That needs a statement about
  products of random matrices with ReLU switches between them, and no such
  statement is proved here (**open**).
- **Tightness of the adversarial bound** for networks that are not
  linear. For a linear model the nudge result is exact. For a stack of
  layers only the flip bound is proved. *In the way:* the product is not the
  true steepest slope, as the two layers above show, so tightness cannot hold
  for every stack. A true version needs a condition that makes the stretched
  directions of the layers line up, and that condition has not been stated.
- **That the best slope-one critic gives a distance between
  distributions.** Only the easy direction is proved. *In the way:* the other
  direction is the Kantorovich and Rubinstein duality theorem, and a search of
  the Mathlib copy used here for the name Kantorovich found nothing.
- **Test-error bounds.** Not proved here. *In the way:* the bound of
  Bartlett and others is a statement about random samples, proved through a
  count of how many networks of bounded spectral norms are really different
  (covering numbers). Neither that count nor the step from it to the test
  error is written in this repository.

## Check yourself

1. Three layers have slope limits 0.5, 4 and 2. What slope limit does the
   stack have?
2. A classifier has slope at most 4 and a score of 2 at an input. How far
   must the input move to flip the score?
3. A linear model has 100 inputs and every weight has size 0.02. Each
   input is nudged by 0.01 in the worst direction. By how much does the
   score move?

**Answers.** (1) By `network_slope_is_at_most_product_of_layer_slopes` the product, `0.5 × 4 × 2`,
which is 4. (2) By `flipping_a_classifier_needs_a_move_of_score_over_slope`, `2 ≤ 4 × dist`, so at least
0.5. (3) By `worst_small_nudge_moves_the_score_by_size_times_summed_weights`, the nudge times the sum of the sizes of the
weights: `0.01 × (100 × 0.02) = 0.01 × 2 = 0.02`. By `no_nudge_moves_the_score_by_more`
no nudge of that size does more.

## Our contributions

Nothing new: this page is the short account of known bounds on the slope of a network, told
in full on the page [How steep a network can be, and what that slope costs](../network-slope/README.md).

- **Known.** The Lipschitz constant of a composition is at most the product of the Lipschitz
  constants of its layers, so a ReLU network is bounded by the product of its spectral norms
  (Szegedy and others 2013 [@szegedy2014intriguing], read in the paper; Bartlett, Foster and Telgarsky 2017).
- **Known.** The margin certificate (a classifier cannot be flipped by a move shorter than its
  score over its Lipschitz constant) and the worst sign nudge of a linear model (Goodfellow,
  Shlens and Szegedy 2015 [@goodfellow2015explaining]).

## Bibliography

- [@bartlett2017spectrally]
- [@goodfellow2015explaining]
- [@jordan2020exactly]
- [@miyato2018spectral]
- [@szegedy2014intriguing]

Previous: [The lift](../the-lift/README.md) · Next: [The distance field](../the-distance-field/README.md)
