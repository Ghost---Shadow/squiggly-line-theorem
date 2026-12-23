# A stack of sine layers

**In the repository:** nothing yet. This page is a placeholder.

> **Placeholder.** This page names a model and the questions that are open about it. Nothing on it is
> proved or measured. It is here so that a question which cannot be asked of another model of the book
> has a row in [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) where it can be asked.

The theorem for sines is about one sine. This is the model with several sine layers, one after another.

## The model

A layer takes its input `x` to `sin(W x + b)`, with a matrix of weights `W` and a vector `b`. The model is a few
such layers one after another and a linear read-out at the end. All the weights are trained. The dial is the
scale of `W` in the first layer, which is the frequency of the first sines. To start with, the input is one number.

The model is known as a sinusoidal representation network, or SIREN (Sitzmann, Martel, Bergman, Lindell and
Wetzstein 2020, "Implicit neural representations with periodic activation functions"; **recollected**, the
paper was not read again for this page).

## Why it is in the table

A sine, a sum of sines and a sum of waves each have one layer. So two questions cannot be asked of them: whether
depth buys what width cannot, and what skip connections and normalisation do. Here they can. This row takes those
two cells of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md),
[sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md), [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md) and
[waves fitted to the primes](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md).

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
| Squeezed | open | A sine of a sine is not a sine. The slope limit of a stack is at most the product of the slope limits of its layers, so the lower bound should carry over; no reach is known. |
| Vanishes | open | Not studied yet. |
| Flat | open | With a random phase in the first layer only, is the output distribution the same at every input? Not studied. |
| Warp | open | Not studied yet. |
| Learns faster | open | Not studied yet. |
| Double descent | open | Not studied yet. |
| Robustness | open | Not studied yet. |
| Spectral bias | open | Not studied yet. |
| Benign overfitting | open | Not studied yet. |
| Depth separation | open | A sine layer folds its input many times, where a ReLU layer folds it once ([Folds](../../connection-to-the-wind-tunnel/folds/README.md)). How many units one layer needs to follow a stack of sine layers is not studied. |
| Skip and norm | open | The stack as stated has no skip connection and no normalisation. What each does to it is not studied. |
| Weight decay | open | Not studied yet. |
| Flat minima | open | Not studied yet. |
| Pruning | open | Not studied yet. |
| Forgetting | open | Not studied yet. |
| Edge of stability | open | Not studied yet. |
| Same kernel | open | Not studied yet. |

## What is to be done

The order of work of the book: the proof in plain English, then Lean, then a notebook with the prediction
written before the run, then this page, with a diagram and a graph.

- The slope limit of the stack, and whether a reach survives the second layer.
- Whether one layer of sines can follow two, and at what width.
- A notebook: the stack trained on the targets of [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), with and without skips.

## Our contributions

Nothing new: this page is a placeholder that names a known model and the questions left open about it.

- **Known.** The sinusoidal representation network, or SIREN (Sitzmann and others, 2020).
