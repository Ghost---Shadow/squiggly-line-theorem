# The egg carton with no dominant term: closer, in distribution

**In the repository:**
[`HyperEggCartonReach.lean`](../the-egg-carton/HyperEggCartonReach.lean); the
egg carton is in the chapter [The egg carton](../the-egg-carton/README.md) and [`egg-carton.md`](../the-egg-carton/README.md);
the plan is "Priority 2" of [the proposal of 8 Dec 2026](../../proposals/proposal-20261208.md).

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

Lean: `squeezing_divides_the_reach_and_keeps_the_share`.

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

## What is not shown

- **How large the share is.** Nothing here says how likely a draw is to reach a given label
  with no dominant term. That depends on the amplitudes and on the label, and is measured, not
  proved (P5 of the egg carton transformer notebook).
- **The distance to the graph.** The statement is about the distance across, in the inputs.
  The nearest distance of the book's main theorem also counts the distance up, which a squeeze
  does not divide.
- **Measurability.** The Lean statement is an equality of the measures of two sets of draws,
  and holds for the outer measure whether or not the sets are measurable. It does not say the
  nearest distance is a measurable function of the draw.
- **The plan's third question,** whether a folding construction fills a `d`-cube, is still
  **open**.

## Our contributions

Nothing new: this page applies stationarity and rescaling of random-phase waves to the egg carton.

- **Known.** A sum of waves with independent uniform phases has the same distribution at every point (stationarity), and multiplying every frequency by a factor divides every distance across by that factor. Both are textbook facts about random-phase fields, checked here in Lean. **proved**.
