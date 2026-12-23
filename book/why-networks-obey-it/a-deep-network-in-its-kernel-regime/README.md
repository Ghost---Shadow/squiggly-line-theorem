# A deep network in its kernel regime

**In the repository:** the notebook [`tangent_kernel.ipynb`](tangent_kernel.ipynb), with the predictions written first in
[`PREDICTIONS.md`](PREDICTIONS.md). No Lean file.

> **Why it matters.** The kernel results are about models linear in their weights. This page asks how
> far a deep network trained gently behaves like one.
>
> **Where it fits.** An early page and an aside: little on it is established.

> **Early page.** One notebook has been run; nothing here is proved and most questions of the table below are
> open. The page is here so that a question which cannot be asked of another model of the book
> has a row in [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) where it can be asked.

The chapters [Travel](../../why-networks-obey-it/travel/README.md) and [The kernel](../../why-networks-obey-it/the-kernel/README.md) are about a model that is linear in its
weights. This is a network of several layers that is trained so gently that it behaves like one.

The case in which only the last layer of a deep stack is trained is not open: it is the page
[A tent stack on a clock](../a-tent-stack-on-a-clock/README.md), where the model is linear in its trained weights
exactly and every cell of the row is proved. This page is about the harder case, with every layer trained.

## The model

The model is a network of several ReLU layers, wide enough that training moves each weight only a little. Near
its starting weights the output is then close to linear in the change of the weights. The features of that
linear model are the derivatives of the output by each weight, and their kernel is called the neural tangent
kernel (Jacot, Gabriel and Hongler 2018; Lee et al. 2019, "Wide neural networks of any depth evolve as linear
models under gradient descent") [@jacot2018ntk; @lee2019wide]. Both results are limits of infinite width. The dial
is the depth.

## What depth and skips do to the strengths

The strength of a frequency is how much the tangent kernel stretches a wave of that frequency on a circle of 64 inputs;
a pattern with more strength is learned first ([The kernel](../the-kernel/README.md)). The numbers below have no unit:
each is the strength of frequency 8 over that of frequency 1, at width 2048, **measured** by
[`tangent_kernel.ipynb`](tangent_kernel.ipynb), one seed, all three predictions **held**.

| Network | Frequency 8 over frequency 1 |
|---|---|
| 1 ReLU layer | 0.0032 |
| 2 ReLU layers | 0.0067 |
| 4 ReLU layers | 0.0140 |
| 4 ReLU layers with skips | 0.0094 |

So in this setting depth lifts the high frequencies relative to the low one, and skips take part of that back. With a
target `sin(3t)` and 500 steps, the largest gap between a two-layer network and the linear model around its start was
0.24 at width 64, 0.17 at width 256 and 0.12 at width 1024 (in units of the output, for a target of size 1). The gap
falls with width and is not small at these widths.

![Two panels. Left: strength of the tangent kernel relative to frequency 1 against frequency from 1 to 16 on a log axis; all curves fall, depth 1 lowest, then depth 2, then depth 4 with skips, with depth 4 highest. Right: the largest gap to the linear model against width on log axes, falling from 0.24 at width 64 to 0.12 at width 1024.](tangent-kernel.png)

***Measured** by [`tangent_kernel.ipynb`](tangent_kernel.ipynb), one seed. Left: the strengths by frequency. Right: the
gap between the trained network and its linear model.*

## Why it is in the table

A model that is linear in its weights has one layer of weights. So the two questions about depth cannot be asked
of [Travel](../../why-networks-obey-it/travel/README.md), [The kernel](../../why-networks-obey-it/the-kernel/README.md), [Double descent](../../connection-to-double-descent/double-descent/README.md) and
[Double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). Here the kernel comes from a deep network, and they can.
This row takes those two cells of the four rows.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model; the cell then names the row where it is asked.

| Claim | Status | Why |
|---|---|---|
| Squeezed | open | A network of ReLU layers with finite weights has a slope limit, so the lower bound holds (`vertical_error_is_at_most_stretch_times_nearest_distance`). It does not repeat, and no reach is known. |
| Vanishes | open | Not studied yet. |
| Flat | open | Not studied yet. |
| Warp | open | Not studied yet. |
| Learns faster | open | Not studied yet. |
| Double descent | open | Not studied yet. |
| Robustness | open | Not studied yet. |
| Spectral bias | open | Not studied yet. |
| Benign overfitting | open | Not studied yet. |
| Depth separation | measured | At width 2048 on a circle, frequency 8 over frequency 1 in the tangent kernel was 0.0032, 0.0067 and 0.0140 at 1, 2 and 4 layers (one seed, "What depth and skips do to the strengths"). That no width of one layer can match the deeper kernel is not shown. |
| Skip and norm | measured | Skips at 4 layers lowered that ratio from 0.0140 to 0.0094 (one seed). Normalisation is not studied. |
| Weight decay | argued | For the linear model of the regime only: less decay on the change of the weights gives a longer fit in a loss at least as flat (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). How close the network stays to that model is recollected, not shown here. |
| Flat minima | argued | For the linear model of the regime only: the curvature along a move is the squared change of the outputs plus the decay times the squared move, and less decay is flatter and farther (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). How close the network stays to that model is recollected, not shown here. |
| Pruning | argued | For the linear model of the regime only: deleting one change of a weight from a fit has an exact price (`deleting_one_weight_of_a_fit_costs_its_square_times_the_cost_of_its_unit`, [the habits of a linear model](../the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). Deleting a weight of the network itself also moves the features, which this does not cover. How close the network stays to that model is recollected, not shown here. |
| Forgetting | argued | For the linear model of the regime only: a move away from a fit costs exactly its move cost (`the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost`, [the habits of a linear model](../the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). How close the network stays to that model is recollected, not shown here. |
| Edge of stability | argued | For the linear model of the regime only: with decay above zero, gradient descent converges exactly when the learning rate times the sharpness is under 2 in every eigendirection (`gradient_descent_reaches_the_fit_from_every_start_exactly_when_rate_times_sharpness_is_under_two`, [the habits of a linear model](../the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). How close the network stays to that model is recollected, not shown here. |
| Same kernel | argued | For the linear model of the regime only: two networks with the same tangent kernel train alike (`same_kernel_gives_same_training_path`). How wide a network must be for the linear model to hold is recollected, not shown here. |

## What is to be done

The order of work of the book: the proof in plain English, then Lean, then a notebook with the prediction
written before the run, then this page, with a diagram and a graph.

- State the linear model around the starting weights, and what is proved once it is assumed (the theorems of [the kernel](../../why-networks-obey-it/the-kernel/README.md)).
- Normalisation, more seeds, and how wide the network must be for the gap to its linear model to be small.

## Our contributions

No new mathematics is claimed; what belongs to this page is a small measurement of a known kernel.

- **New measurement.** Depth raised, and skips lowered, the strength of a high frequency of the tangent kernel relative to a low one, at width 2048 on a circle (one seed). **measured**.

- **Known.** The neural tangent kernel and the linear model of a wide network near its start (Jacot,
  Gabriel and Hongler 2018; Lee et al. 2019).

## Bibliography

- [@jacot2018ntk]
- [@lee2019wide]
