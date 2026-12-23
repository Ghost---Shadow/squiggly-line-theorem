# Waves fitted to the primes

**In the repository:** nothing yet. This page is a placeholder.

> **Placeholder.** This page names a model and the questions that are open about it. Nothing on it is
> proved or measured. It is here so that a question which cannot be asked of another model of the book
> has a row in [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) where it can be asked.

The chapter [The waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) takes its waves from the zeros of the zeta function.
Nothing is fitted there. This is a sum of waves fitted to the primes.

## The model

The data is the count of the primes up to `x`, with its smooth part taken away. The model is a sum of waves in
`log x`, and its frequencies and amplitudes are fitted to that data. The dial is the number of waves.

That the frequencies can be read off the primes is known: the Fourier transform of the primes has its peaks at
the zeros of the zeta function, which Mazur and Stein call the Riemann spectrum (Mazur and Stein 2016, *Prime
Numbers and the Riemann Hypothesis*; **recollected**).

## Why it is in the table

The waves of [the waves of the primes](../../connection-to-famous-problems/the-waves-of-the-primes/README.md) are given by the zeros, so there is nothing to train and
no question about training can be asked there. Here the waves are fitted, and it can. This row takes those cells
of the waves of the primes.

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

- Check the source, and say exactly what is fitted to what.
- A notebook: the fitted frequencies against the first zeros, and the error on primes not used in the fit.
- Whether the test error peaks where the number of waves meets the number of data points.

## Our contributions

Nothing new: this page is a placeholder that names a model and its open questions, and it states no result of its own.
