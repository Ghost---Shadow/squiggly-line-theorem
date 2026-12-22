# A denoiser that runs heat backwards

**In the repository:** nothing yet. This page is a placeholder.

> **Placeholder.** This page names a model and the questions that are open about it. Nothing on it is
> proved or measured. It is here so that a question which cannot be asked of another model of the book
> has a row in [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) where it can be asked.

The chapter [Smoothing](../../connection-to-heat-and-smoothing/heat/README.md) smooths a fixed curve, and trains nothing. This is a network trained to undo a
little heat.

## The model

Add noise from a bell curve to the points of a data set, more and more of it. The density of the points then
follows the heat equation. A network of a few ReLU layers is trained to take a noisy point back towards where it
came from, for each amount of noise. Run from much noise to none, the trained network turns noise into new
points. This is a diffusion model (Sohl-Dickstein et al. 2015; Song and Ermon 2019; Ho, Jain and Abbeel 2020;
all **recollected**). The best possible denoiser is on the page [ensembles and the denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md).
The dial is the amount of heat.

## Why it is in the table

Heat smooths a curve that is given, so no question about training can be asked of [Smoothing](../../connection-to-heat-and-smoothing/heat/README.md), and it
has no layers. Here a network of several layers is trained, and all of them can. This row takes those cells of Heat.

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
| Squeezed | open | Heat makes a curve less steep, and undoing it makes it steeper. What the slope tax says about how much heat can be undone is not studied. |
| Vanishes | open | Not studied yet. |
| Flat | open | Not studied yet. |
| Warp | open | Not studied yet. |
| Learns faster | open | Not studied yet. |
| Double descent | open | Not studied yet. |
| Robustness | open | Not studied yet. |
| Spectral bias | open | Not studied yet. |
| Benign overfitting | open | Not studied yet. |
| Depth separation | open | Not studied yet. |
| Skip and norm | open | Not studied yet. |
| Weight decay | open | Not studied yet. |
| Flat minima | open | Not studied yet. |
| Pruning | open | Not studied yet. |
| Forgetting | open | Not studied yet. |
| Edge of stability | open | Not studied yet. |
| Same kernel | open | Not studied yet. |

## What is to be done

The order of work of the book: the proof in plain English, then Lean, then a notebook with the prediction
written before the run, then this page, with a diagram and a graph.

- Say what the denoiser is in the words of [Smoothing](../../connection-to-heat-and-smoothing/heat/README.md): which curve is smoothed, and what is trained.
- A notebook: a small denoiser on points on a curve, with the error against the amount of heat.
- Whether undoing more heat needs a steeper network.

