# A trained wave series

**In the repository:** nothing yet. This page is a placeholder.

> **Placeholder.** This page names a model and the questions that are open about it. Nothing on it is
> proved or measured. It is here so that a question which cannot be asked of another model of the book
> has a row in [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) where it can be asked.

The chapter [Sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md) draws a sum of waves whose frequencies grow by a
fixed ratio, and trains nothing. This is the same sum with its amplitudes and phases trained.

## The model

The model is `sum over k of a_k × sin(r^k × x + p_k)`: the frequencies are the powers of a ratio `r`, and the
amplitudes `a_k` and phases `p_k` are trained by gradient descent. The dial is the ratio `r`. It differs from
[a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md), whose frequencies are the whole numbers 1 to `n`.

Waves at frequencies that grow by a fixed ratio are the position signal of the transformer (Vaswani et al. 2017)
and the input features of neural radiance fields (Mildenhall et al. 2020; Tancik et al. 2020, "Fourier features
let networks learn high frequency functions in low dimensional domains"). All three are **recollected**.

## Why it is in the table

The sums of waves of [the wave series](../../connection-to-surfaces-and-waves/the-wave-series/README.md) have nothing to train. So every question about training
(does it learn faster, double descent, spectral bias and the habits of training) cannot be asked there. Here
it can. This row takes those cells of the wave series.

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
| Squeezed | open | The lower bound of the wave series holds for any amplitudes and phases, so it holds after training (`geometric_series_pays_the_slope_tax`); it is not stated for this model. No reach is known. |
| Vanishes | open | Not studied yet. |
| Flat | open | Not studied yet. |
| Warp | open | Not studied yet. |
| Learns faster | open | Not studied yet. |
| Double descent | open | Not studied yet. |
| Robustness | open | Not studied yet. |
| Spectral bias | open | Not studied yet. |
| Benign overfitting | open | Not studied yet. |
| Depth separation | n/a | The model has one layer. The question is asked of [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page), where it is open. |
| Skip and norm | n/a | The model has one layer. The question is asked of [a stack of sine layers](../../connection-to-surfaces-and-waves/a-stack-of-sine-layers/README.md#the-four-claims-on-this-page), where it is open. |
| Weight decay | open | Not studied yet. |
| Flat minima | open | Not studied yet. |
| Pruning | open | Not studied yet. |
| Forgetting | open | Not studied yet. |
| Edge of stability | open | Not studied yet. |
| Same kernel | open | Not studied yet. |

## What is to be done

The order of work of the book: the proof in plain English, then Lean, then a notebook with the prediction
written before the run, then this page, with a diagram and a graph.

- The model with the phases held fixed is linear in its weights: say which theorems of [the kernel](../../why-networks-obey-it/the-kernel/README.md) then apply as they stand.
- A notebook: the model trained at ratios 1.2, 2 and 3, the amplitude held fixed, with the steps to a given loss.
- Whether the low frequencies are learned first.

## Our contributions

Nothing new: this page is a placeholder that names a known model and the questions left open about it.

- **Known.** Sums of waves at frequencies in a fixed ratio, as in the position signal of the transformer (Vaswani and others, 2017) and Fourier features (Tancik and others, 2020).
