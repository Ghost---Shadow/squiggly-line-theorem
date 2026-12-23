# A deep network in its kernel regime

**In the repository:** nothing yet. This page is a placeholder.

> **Placeholder.** This page names a model and the questions that are open about it. Nothing on it is
> proved or measured. It is here so that a question which cannot be asked of another model of the book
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
models under gradient descent"). Both are **recollected**. The dial is the depth.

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
| Squeezed | open | Not studied yet. |
| Vanishes | open | Not studied yet. |
| Flat | open | Not studied yet. |
| Warp | open | Not studied yet. |
| Learns faster | open | Not studied yet. |
| Double descent | open | Not studied yet. |
| Robustness | open | Not studied yet. |
| Spectral bias | open | Not studied yet. |
| Benign overfitting | open | Not studied yet. |
| Depth separation | open | What depth does to the tangent kernel, and so to which patterns are strong, is not studied here. |
| Skip and norm | open | What a skip connection or a normalisation does to the tangent kernel is not studied here. |
| Weight decay | open | Not studied yet. |
| Flat minima | open | Not studied yet. |
| Pruning | open | Not studied yet. |
| Forgetting | open | Not studied yet. |
| Edge of stability | open | Not studied yet. |
| Same kernel | open | If the linear model holds, two networks with the same tangent kernel train alike (`same_kernel_gives_same_training_path`). How wide a network must be for that is recollected, not shown here. |

## What is to be done

The order of work of the book: the proof in plain English, then Lean, then a notebook with the prediction
written before the run, then this page, with a diagram and a graph.

- State the linear model around the starting weights, and what is proved once it is assumed (the theorems of [the kernel](../../why-networks-obey-it/the-kernel/README.md)).
- A notebook: the strengths of the tangent kernel of a small ReLU network against its depth, with and without skips.
- How far a trained network of the book's sizes is from its linear model.

## Our contributions

Nothing new: this page is a placeholder and proves and measures nothing.

- **Known.** The neural tangent kernel and the linear model of a wide network near its start (Jacot,
  Gabriel and Hongler 2018; Lee et al. 2019).
