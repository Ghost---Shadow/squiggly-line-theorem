# A stack of sine layers

**In the repository:** nothing yet. This page is a placeholder.

> **Why it matters.** A question that cannot be asked of one sine needs a model with several sine
> layers.
>
> **Where it fits.** A placeholder page: nothing on it is established yet. It is listed with the other
> variants.

> **Placeholder.** This page names a model and the questions that are open about it. Nothing on it is
> proved or measured. It is here so that a question which cannot be asked of another model of the book
> has a row in [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants) where it can be asked.

The theorem for sines is about one sine. This is the model with several sine layers, one after another.

## The model

A layer takes its input `x` to `sin(W x + b)`, with a matrix of weights `W` and a vector `b`. The model is a few
such layers one after another and a linear read-out at the end. All the weights are trained. The dial is the
scale of `W` in the first layer, which is the frequency of the first sines. To start with, the input is one number.

The model is known as a sinusoidal representation network, or SIREN (Sitzmann, Martel, Bergman, Lindell and
Wetzstein 2020, "Implicit neural representations with periodic activation functions"
[@sitzmann2020implicit]).

## Why it is in the table

A sine, a sum of sines and a sum of waves each have one layer. So two questions cannot be asked of them: whether
depth buys what width cannot, and what skip connections and normalisation do. Here they can. This row takes those
two cells of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), [a model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md),
[sums of waves and fractal curves](../../connection-to-surfaces-and-waves/the-wave-series/README.md), [a trained wave series](../../connection-to-surfaces-and-waves/a-trained-wave-series/README.md) and
[waves fitted to the primes](../../connection-to-famous-problems/waves-fitted-to-the-primes/README.md).

## Depth against width, when the weights are bounded

Take the stack of one unit per layer, `sin(w × sin(w × ... sin(w × x)))`, and one hidden layer of sines whose
inner weights are at most `w` and whose outer weights are at most `outer_bound` in size. The one layer
needs at least `(1 − tolerance) × (2 × w / π) ^ depth / (outer_bound × w)` units to stay within `tolerance` of
the stack (**proved**, [`SineDepth.lean`](SineDepth.lean)). For `w` above `π / 2` this grows exponentially
with the depth. The reason is slope: each layer multiplies the slope at zero by `w`, and one layer of sines
can only be as steep as the sum of its outer weights times its inner weights. Without a bound on the weights
the statement is false in this form, since one sine with a large inner weight turns as often as wanted.

```lean
theorem one_sine_layer_needs_a_number_of_units_that_grows_exponentially_with_the_depth_of_the_stack
    {unit_count : ℕ}
    (outer inner phase : Fin unit_count → ℝ)
    (offset outer_bound weight tolerance : ℝ)
    (depth : ℕ)
    (weight_large : π / 2 ≤ weight)
    (outer_small : ∀ unit_index, |outer unit_index| ≤ outer_bound)
    (inner_small : ∀ unit_index, |inner unit_index| ≤ weight)
    (stays_close : ∀ input,
      |DRAW_SINE_LAYER outer inner phase offset input
        - DRAW_SINE_STACK weight depth input| ≤ tolerance) :
    (1 - tolerance) * (2 * weight / π) ^ depth
      ≤ unit_count * (outer_bound * weight) := by
```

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
| Squeezed | proved | With one input and whole-number weights in the first layer, the stack repeats after `2 × PI`, whatever the later weights are, so for a label it takes, the nearest distance is at least the vertical error over `√(1 + (squeeze × slope limit)²)` and at most the period over the squeeze (`a_curve_with_a_reach_and_a_slope_limit_is_squeezed_between_two_bounds` and `a_network_on_sines_at_whole_multiples_of_a_frequency_repeats`, [`SqueezedColumn.lean`](../../the-squiggly-line-theorem/any-function/SqueezedColumn.lean)). The squeeze multiplies the first weights. With first weights that are not whole multiples of one number no reach is known. |
| Vanishes | open | Not studied yet. |
| Flat | open | With a random phase in the first layer only, is the output distribution the same at every input? Not studied. |
| Warp | open | Not studied yet. |
| Learns faster | open | Not studied yet. |
| Double descent | open | Not studied yet. |
| Robustness | open | Not studied yet. |
| Spectral bias | open | Not studied yet. |
| Benign overfitting | open | Not studied yet. |
| Depth separation | proved | With weights bounded: one hidden layer needs at least `(1 − tolerance) × (2 × w / π) ^ depth / (outer_bound × w)` units to follow the stack of `depth` sine layers (`one_sine_layer_needs_a_number_of_units_that_grows_exponentially_with_the_depth_of_the_stack`, [above](#depth-against-width-when-the-weights-are-bounded)). With unbounded weights nothing is claimed. |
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

No new result: this page names a known model and proves one depth separation for it.

- **New proof in Lean.** With bounded weights, one layer of sines needs a number of units that grows
  exponentially with the depth of a stack of sine layers. The proof checked by Lean
  (`one_sine_layer_needs_a_number_of_units_that_grows_exponentially_with_the_depth_of_the_stack`) was written
  for this book. **proved**.
- **Known.** Depth separations for networks, shown through how fast the deep network oscillates or climbs
  (Telgarsky 2016).
- **Known.** The sinusoidal representation network, or SIREN (Sitzmann and others, 2020).

## Bibliography

- [@sitzmann2020implicit]
