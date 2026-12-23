# The egg carton with no dominant term: closer, in distribution

**In the repository:**
[`HyperEggCartonReach.lean`](../the-egg-carton/HyperEggCartonReach.lean); the
egg carton is in the chapter [The egg carton](../the-egg-carton/README.md) and [`egg-carton.md`](../the-egg-carton/README.md);
the plan is "Priority 2" of [the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md).

> **Why it matters.** A squiggly surface might be close to its labels only because one large wave does
> the work. This page asks what is left when no wave dominates.
>
> **Where it fits.** The Geometry claim for many inputs. It takes up the question [The egg
> carton](../the-egg-carton/README.md) left open.

Written on 8 Dec 2026. It answers the first question the plan of 14 Nov 2026 left open: does
the closeness claim hold for `d` inputs beyond one dominant term? Each claim is marked
**proved** (in the Lean file above) or **open**.

> For any amplitudes and any number of inputs, squeezing an egg carton by a factor divides the
> whole distribution of its distance to a label by that factor. What a dominant term adds is
> only the guarantee that every draw reaches the label at all.

## What was known, and the gap

The chapter [The egg carton](../the-egg-carton/README.md) and the hyper egg carton prove "closer" for **every draw** when one term is larger
than all the others together: every label in the band is within half a wave, and a squeeze
divides that. With no dominant term a draw of the phases can cancel, so no band is reached by
every draw, and the chapter left the case open.

The gap closes if the question is asked about the **share of draws** instead of every draw.

## Notation

The surface is `value(phases, point)`, a sum of terms, each an amplitude times a product of one
sine per input. The phases are drawn uniformly and independently. Fix a point, a label and a
distance `reach`. A draw **reaches** the label if the surface takes that value somewhere within
`reach` of the point (the distance between two points is the largest difference of a
coordinate). The **share** is the probability of the draws that reach.

## Statement 1: moving the point shifts the phases (**proved**)

    value(phases, point + offset) = value(phases + frequency × offset, point)

*Why.* Each sine reads `frequency × input + phase`. Adding `offset` to the input adds
`frequency × offset` inside the sine, which is the same as adding it to the phase.

Lean: `moving_the_point_shifts_the_phases`.

## Statement 2: the share is the same at every point (**proved**)

The share of draws that reach a label within `reach` of a point does not depend on the point.

*Why.* By Statement 1, the draws that reach from a moved point are the draws whose shifted
phases reach from the original point. Shifting a uniform phase by a fixed angle leaves it
uniform, so the two sets of draws have the same probability.

Lean: `share_of_draws_that_reach_is_the_same_at_every_point`.

## Statement 3: a squeeze divides the reach and keeps the share (**proved**)

Multiply every frequency by a squeeze factor `s > 0`. The share of draws for which the squeezed
surface reaches the label within `reach / s` equals the share for which the plain surface
reaches it within `reach`.

*Why.* The squeezed surface at a point is the plain surface at `s` times the point. So the
squeezed surface reaches within `reach / s` of `point` exactly when the plain surface reaches
within `reach` of `s × point`. By Statement 2 the share at `s × point` is the share at `point`.

Lean:

```lean
theorem squeezing_divides_the_reach_and_keeps_the_share
    (amplitude : Model Term)
    (frequency : Term → Axis → ℝ)
    (point : Axis → ℝ)
    (reach label : ℝ)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor) :
    let plain_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude frequency
    let squeezed_carton := MAKE_RANDOM_HYPER_EGG_CARTON amplitude
      (fun term axis => squeeze_factor * frequency term axis)
    squeezed_carton.prior
        (GET_PHASES_THAT_REACH amplitude
          (fun term axis => squeeze_factor * frequency term axis)
          point (reach / squeeze_factor) label)
      = plain_carton.prior
        (GET_PHASES_THAT_REACH amplitude frequency point reach label) := by
```

**An example by hand.** Two inputs, two terms of amplitude 1 each (no dominant term), every
frequency 1, label 1.5. Suppose that for 40% of the draws the surface reaches 1.5 within
distance 2 of the origin (the number is made up for the example; the notebook measures such
shares). Squeeze by 4. Then for exactly 40% of the draws the squeezed surface reaches 1.5
within distance 0.5, of the origin or of any other point.

## What it means

Read Statement 3 for every `reach` at once: the distance from a point to the nearest place
where the surface takes the label, as a random quantity, is divided by `s`. Its mean, its
median and every other summary shrink by the squeeze, with **no condition on the amplitudes
and for any number of inputs**. The draws that never reach the label (the cancelling draws)
stay exactly as likely as before.

So the three parts of the squiggly line theorem for the egg carton now stand as follows.

| part | one dominant term | no dominant term |
|---|---|---|
| steeper | every draw | every draw |
| no better | in distribution | in distribution |
| closer | every draw, within half a wave over the squeeze | in distribution: the reach is divided by the squeeze; the share of draws that reach at all is unchanged |

The answer to the plan's second question, whether the number of terms needed depends on the
number of inputs: for this statement no term count is needed at all.

## More than two inputs

Nothing in [The egg carton](../the-egg-carton/README.md) needs exactly two inputs. A term can be a product of one wave per
input, for any finite number of inputs, and every statement carries over: the
distribution of the output at one input is still the same at every input
(`hyper_egg_carton_output_is_the_base_at_uniform_phases`), the slope limit is
now the sum over the terms of `|amplitude|` times the sum over the inputs of
`|frequency|` (`every_hyper_egg_carton_has_bounded_slope`), and with one
dominant term the surface covers the same band within any reach that is at
least the half wave of that term along every input
(`dominant_term_hyper_egg_carton_covers_its_band`). The four claims together
are `squiggly_line_theorem_for_the_hyper_egg_carton`.

The one new step is in the slope. A product of numbers that are at most 1 in
size changes by at most the sum of the changes of its factors. You can see it
for two factors: `u × v` against `u' × v'` changes by at most `|u - u'|` plus
`|v - v'|`. For more factors, add one at a time.

The notebook checks three inputs
([`egg_carton.ipynb`](../the-egg-carton/egg_carton.ipynb), experiment 6).

**Measured** (predictions committed before the run): the KS statistic between two inputs is 0.0028 and between squeeze 1
and squeeze 4 is 0.0035; the control gives 0.090, above the line of 0.05 but
with less margin than for two inputs. No draw exceeds its slope limit, and the
median slope at squeeze 4 over squeeze 1 is 4.04. With a dominant term the
worst reach is at most 0.347 of the half-wave bound, the ratio of the worst
reach at squeeze 1 to squeeze 2 is 1.99 on average, and a label above main
plus others is never hit. For 120 data points the smallest slack in the slope
tax is +0.0920.


## The four claims for more than two inputs

The same table for the hyper egg carton of [More than two inputs](#more-than-two-inputs): a term is a product of one wave
for each input, for any finite number of inputs. It is a row of its own in [the variants table](../../the-squiggly-line-theorem/the-sine/README.md#variants).
The notebook checks three inputs.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | with one dominant term, the first claim of `squiggly_line_theorem_for_the_hyper_egg_carton`: the nearest distance is between the vertical error over `√(1 + (squeeze × slope limit)²)` and `reach / squeeze`. The slope limit is `every_hyper_egg_carton_has_bounded_slope` and the reach is `dominant_term_hyper_egg_carton_covers_its_band`. |
| Vanishes | proved | the second claim of the same theorem. With no dominant term, the share of the draws that reach a label within `reach / squeeze` is the share that reached it within `reach` (`squeezing_divides_the_reach_and_keeps_the_share`). |
| Flat | proved | the third claim: the output has the same distribution at every input (`hyper_egg_carton_output_is_the_base_at_uniform_phases`), so no loss that reads one input at a time changes. |
| Warp | proved | the fourth claim: a warp of at most `reach / squeeze` fits any target in the band. |
| Learns faster | open | Nothing with more than two inputs is trained in the book. For two inputs the question is asked of [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). |
| Double descent | open | measured for two inputs only ([double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md)). |
| Robustness | proved | the same slope limit for any number of inputs (`a_product_of_sines_moves_at_most_the_frequency_times_the_total_change`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). |
| Spectral bias | open | Nothing with more than two inputs is trained in the book. For two inputs the question is asked of [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). |
| Benign overfitting | open | Nothing with more than two inputs is trained in the book. For two inputs the question is asked of [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). The page of the habit is [fitting the noise without paying](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md). |
| Depth separation | n/a | The model has one layer, so there is no depth to compare with width. The question is asked of [the position-score transformer](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page), which is a trained stack of layers for two inputs; the cell is open there. |
| Skip and norm | n/a | The model has no stack of layers to skip or to normalise. The question is asked of [the position-score transformer](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page), which is a trained stack of layers for two inputs; the cell is open there. |
| Weight decay | open | Nothing with more than two inputs is trained in the book. For two inputs the question is asked of [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). The page of the habit is [weight decay and early stopping](../../fundamentals-weight-decay-and-early-stopping/weight-decay-and-early-stopping/README.md). |
| Flat minima | open | Nothing with more than two inputs is trained in the book. For two inputs the question is asked of [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). The page of the habit is [flat minima](../../connection-to-regularisation-losses-and-games/flat-minima/README.md). |
| Pruning | open | Nothing with more than two inputs is trained in the book. For two inputs the question is asked of [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). The page of the habit is [lottery tickets](../../connection-to-generalisation-and-robustness/lottery-ticket/README.md). |
| Forgetting | open | Nothing with more than two inputs is trained in the book. For two inputs the question is asked of [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). The page of the habit is [pruning and forgetting](../../connection-to-generalisation-and-robustness/pruning-and-forgetting/README.md). |
| Edge of stability | open | Nothing with more than two inputs is trained in the book. For two inputs the question is asked of [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). The page of the habit is [the edge of stability](../../connection-to-how-training-works/edge-of-stability/README.md). |
| Same kernel | open | Nothing with more than two inputs is trained in the book. For two inputs the question is asked of [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md). The page of the habit is [same kernel](../../connection-to-similarity-and-counting/same-kernel-early-access/README.md). |

## What is not shown

- **How large the share is.** Nothing here says how likely a draw is to reach a given label
  with no dominant term. That depends on the amplitudes and on the label, and is measured, not
  proved (P5 of the egg carton transformer notebook).
- **The distance to the graph.** The statement is about the distance across, in the inputs.
  The nearest distance of the book's main theorem also counts the distance up, which a squeeze
  does not divide.
- **Three inputs were measured.** The statements are proved for any finite
  number of inputs, and the notebook checks three. The reach bound is for
  the worst input and axis, and the measured reach for three inputs is far
  below it.
- **Measurability.** The Lean statement is an equality of the measures of two sets of draws,
  and holds for the outer measure whether or not the sets are measurable. It does not say the
  nearest distance is a measurable function of the draw.
- **The plan's third question,** whether a folding construction fills a `d`-cube, is still
  **open**.

## Our contributions

No new theorem: stationarity and rescaling of random-phase waves are applied to the egg carton,
and the statements for any number of inputs are checked in Lean.

- **New proof in Lean.** The theorem for sines for a random-phase sum of products of sines with one
  dominant term, for any finite number of inputs; the proof checked by Lean
  (`squiggly_line_theorem_for_the_hyper_egg_carton`) was written for this book. **proved**.
- **Known.** A sum of waves with independent uniform phases has the same distribution at every point (stationarity), and multiplying every frequency by a factor divides every distance across by that factor. Both are textbook facts about random-phase fields, checked here in Lean. **proved**.
