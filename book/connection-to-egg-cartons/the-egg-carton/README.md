# The egg carton

**In the repository:**
[`EggCarton.lean`](EggCarton.lean),
notebook [`egg_carton.ipynb`](egg_carton.ipynb).
**You need:** the chapters [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), [Slope](../../the-squiggly-line-theorem/slope/README.md), [Nearness](../../the-squiggly-line-theorem/nearness/README.md) and [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md).

> **Why it matters.** The book's curves have one input and real models have many. This chapter shows
> which parts of the story survive when the line becomes a surface, and which do not yet.
>
> **Where it fits.** All three claims again, for two inputs and more. It builds on [The theorem for
> sines](../../the-squiggly-line-theorem/the-sine/README.md), and the pages after it ask harder
> questions about the same surface.

Every curve in this book has one input. This chapter gives the model a
second input, so that its graph is a surface, and asks which parts of the
squiggly line theorem survive. Two of the three parts do, in full. The
third does for one term, under a squeeze, and for a sum with one dominant
term, and is open for a sum with none. The section "What is not shown" is
part of the result.

Each statement is marked. **Proved**: checked by Lean in the file named
above. **Measured**: the notebook's output only. **Open**: neither proved
nor refuted here.

## The main claim

> Squeezing an egg carton makes it steeper by the squeeze, leaves the
> distribution of its output at any one input unchanged, and, for one term,
> under a squeeze, or with one dominant term, makes it closer to every
> label in its band.

**The picture** is in [An example you can do by hand](#an-example-you-can-do-by-hand), and **the Lean statement** is in [The statement](#the-statement).

The pages after this one are details, and optional:

- [The egg carton with no dominant term: closer, in distribution](../hyper-egg-carton-reach/README.md)
- [The egg carton transformer](../the-egg-carton-transformer/README.md)
- [Double descent for the egg carton](../double-descent-egg-carton/README.md)

## The idea

The chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) drew a sine with a random phase. Its three claims were that a
squeezed sine is **closer** to every label in its band, **steeper**, and
**no better** in expected loss.

Now take two inputs, `x` and `y`. One term of the **egg carton** is a
wave across times a wave up:

```
amplitude × sin(frequency_x × x + phase_x) × sin(frequency_y × y + phase_y)
```

One term alone looks like the inside of an egg carton: rows of bumps and
dips. The model is a sum of such terms. The amplitudes and the frequencies
are chosen. Each phase is drawn on its own, uniformly on the circle. The
sine of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) is the same idea with one input.

> Squeezing an egg carton makes it steeper by the squeeze, leaves the
> distribution of its output at any one input unchanged, and, for one term,
> under a squeeze, or with one dominant term, makes it closer to every
> label in its band.

(**Proved**, with the limits in ["What is not shown"](#what-is-not-shown).)

### Try it

<div id="egg-carton-widget"><p><em>On the website this is an interactive figure: drag the input point, turn the two frequencies,
and press the button to squeeze both by 2. The purple square is how far you must move to change the label; the green dashed
square is the bound. Without scripts, see the diagrams below.</em></p></div>
<script src="egg-carton-widget.js"></script>

## An example you can do by hand

Take one term with `amplitude` 2, `frequency_x` 2 and `frequency_y` 1. Its
band is every value from −2 to 2.

- **Slope.** The slope limit is `2 × (2 + 1)` = 6. Moving one unit across
  or up changes the output by at most 6.
- **Reach.** Stand at the input (0, 0) with both phases zero, where the
  output is 0, and ask for the label 2. Move up to `y = π/2`, where the
  wave up is at its top, which is about 1.571. Move across to `x = π/4`,
  where the wave across is at its top, about 0.785. The output there is
  `2 × 1 × 1` = 2. The distance is the larger of the two moves, about
  1.571, which is at most `π / frequency_y` = π, about 3.14.
- **Squeeze by 4.** The frequencies become 8 and 4. The slope limit is
  `2 × (8 + 4)` = 24, four times larger. The reach bound is
  `max(π/8, π/4)` = π/4, about 0.785, four times smaller.

![Diagram of the example: from the input (0, 0), move up 1.571 to the top of the wave up, then across 0.785 to the top of the wave across, where the output is 2; the dashed box is the reach bound.](egg-carton-by-hand.png)

*Diagram of the example above, drawn from its numbers by
the `## Diagrams` section of `book/connection-to-egg-cartons/the-egg-carton/egg_carton.ipynb`. Look at the two moves:
each is in its own coordinate, so the distance is the larger, 1.571, well
inside the dashed box of the bound.*

## The statement

The statements are about the random model
`MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y`. Each of its
three arguments gives one number for each term.

- **No phases are passed in.** The phases are the randomness. Each term has
  two, one across and one up, drawn independently and uniformly on the
  circle. Their distribution is the model's `prior`, and `eval phases` is
  the surface of one draw.
- **One amplitude for each term, not one across and one up.** A term is one
  number times a wave across times a wave up. Two amplitudes would only
  ever appear multiplied together, as that one number.
- **`egg_carton.marginal point`** is the distribution of the output at the
  input `point` over the random phases: draw the phases, evaluate the
  surface at `point`, and ask how the number that comes out is spread.

The first statement says this distribution does not depend on the input or
on the frequencies.

```lean
theorem egg_carton_output_is_the_base_at_uniform_phases
    (amplitude frequency_x frequency_y : Model Term)
    (point : SurfaceInput) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let output_distribution := egg_carton.marginal point
    let base_at_uniform_phases :=
      Measure.map (GET_EGG_CARTON_BASE amplitude) egg_carton.prior
    output_distribution = base_at_uniform_phases := by
```

*Read aloud:* at any input, the output is distributed as the sum with every
`frequency × input` removed, so only the amplitudes and the random phases
are left.

Here `Term` is any finite type of terms. The statements `egg_carton_has_the_same_output_distribution_at_every_input`
and `squeezing_an_egg_carton_changes_no_one_point_distribution` follow.

The second statement is the slope limit.

```lean
theorem every_egg_carton_has_bounded_slope
    (amplitude frequency_x frequency_y : Model Term)
    (phases : EggCartonPhases Term) :
    let egg_carton := MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y
    let slope_limit : SlopeLimit :=  -- a term climbs at most amplitude * (both frequencies)
      ∑ term, ‖amplitude term‖₊ * (‖frequency_x term‖₊ + ‖frequency_y term‖₊)
    LipschitzWith slope_limit (egg_carton.eval phases) := by
```

*Read aloud:* every draw of the egg carton changes by at most the slope
limit times the distance moved, where the distance in the plane is the
larger of the two coordinate distances.

With it, `egg_carton_pays_the_slope_tax` gives the sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md):
the vertical error is at most `√(1 + slope_limit ^ 2)` times the nearest
distance to the surface.

The third statement is the first half of "closer".

```lean
theorem squeezed_egg_carton_covers_its_band_within_a_shorter_reach
    (amplitude frequency_x frequency_y : Model Term)
    (phases : EggCartonPhases Term)
    {reach : ℝ} {band : Set ℝ} {squeeze_factor : ℝ}
    (covers : COVERS_WITHIN
      ((MAKE_RANDOM_EGG_CARTON amplitude frequency_x frequency_y).eval phases)
      reach band)
    (squeeze_pos : 0 < squeeze_factor) :
    COVERS_WITHIN
      ((MAKE_RANDOM_EGG_CARTON amplitude
        (fun term => squeeze_factor * frequency_x term)
        (fun term => squeeze_factor * frequency_y term)).eval phases)
      (reach / squeeze_factor) band := by
```

*Read aloud:* if a draw takes every label of a band within some reach of
every input, then the same draw squeezed by a positive factor does so within
the reach divided by the factor.

`COVERS_WITHIN` is the nearness of the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md). The other halves are
`one_term_egg_carton_covers_its_band_within_half_a_wave`: with one term,
every draw covers the band from minus to plus its amplitude within the
larger of a half wave across and a half wave up; and
`dominant_term_egg_carton_covers_its_band_within_half_a_wave`: pick one
term, and let `main` be the size of its amplitude and `others` the sum of
the sizes of all the other amplitudes. Every draw covers the band from
`-(main - others)` to `main - others` within the same reach, the half wave of
the picked term. If `main` is not larger than `others`, the band is empty
and the statement says nothing.

All four claims of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)'s theorem hold together, for the squeezed egg
carton with one dominant term, in `squiggly_line_theorem_for_the_egg_carton`.
The distance to the nearest point is between the vertical error divided by
`√(1 + (squeeze × slope_limit) ^ 2)` and the half wave of the main term divided
by the squeeze. The average distance goes to zero as the squeeze grows. The
average loss, for every regression loss, is the same at every squeeze. And any
target with values in the band is fitted exactly after moving each input by at
most the half wave divided by the squeeze. Its proof is four calls to the
statements above, one per claim.

## Why it is true

**No better.** Adding `frequency × input` to a phase that is uniform on the
circle leaves it uniform on the circle. The phases are independent, so the
whole set of them is unchanged. The input and the frequencies only ever
enter as such a shift, so they drop out of the distribution. This is the
argument of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), run once per phase.

**Steeper.** One term is a product of two sines. A sine changes by at most
the change of its angle, and every sine is at most 1 in size, so a product
of two sines changes by at most the sum of the two angle changes
(`product_of_sines_changes_by_at_most_the_angle_changes`). The angle across
changes by `frequency_x` times the move across, and the angle up by
`frequency_y` times the move up. Each of the two moves is at most the
distance in the plane, which is the larger of them. Add up the terms, each
weighted by its amplitude, and you have the slope limit.

**Closer, under a squeeze.** A squeeze multiplies every frequency
(`squeezing_an_egg_carton_scales_its_frequencies`), which is the same as
squeezing the plane. Squeezing the plane by a factor brings every point
that factor closer to every other. A hit at distance `reach` becomes a hit
at distance `reach / squeeze_factor`. It is the squeeze theorem of the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md),
used on the plane.

**Closer, for one term.** Move up until the wave up is at its top. Now the
term is the amplitude times the wave across, so move across until the wave
across gives the label. The moves are in different coordinates, so the
distance is the larger of the two, not their sum.

**Closer, with one dominant term.** Find the same position across for two
points, one where the main term is at its top and one where it is at its
bottom, each within a half wave of the input. The segment between them is
vertical, so all of it is within the reach. The other terms move the surface
by at most `others`, so it is at least `main - others` at one end and at most
minus that at the other. The surface has no jumps, because it has a slope
limit, so it takes every label between, somewhere on the segment.

![Left: a draw with three terms, the input as a dot, and a vertical segment between a point where the main term is at its top and one where it is at its bottom, inside the dashed half-wave box. Right: the surface along that segment, above the band edge at one end and below it at the other, crossing a label in between.](egg-carton-segment.png)

*Diagram of the dominant-term argument, on a seeded draw with amplitudes 2.0,
0.4 and 0.5 (band edge 1.1). The points are placed by the closed form of the
main term's waves, not found by search. On the right, look at the two ends of
the walk: one is above the band edge, the other below its negative, so the
surface crosses every label in the band somewhere between.*

## What it explains

The squiggly line theorem is a statement about a line, and a model with
many inputs is not a line. This chapter does not say what real networks do.
It checks that the three ideas, steeper, closer and no better, are not an
accident of having one input. The two that are about slope and about the
distribution of the output carry over to a surface with no change to the
argument. The one about nearness needs a dominant term once there are many.

## How this meets the squiggly line

It uses slope (the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)), nearness (the chapter [Nearness](../../the-squiggly-line-theorem/nearness/README.md)) and the sine theorem
(the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md)), and the squeeze of the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md). The plane takes the place of
the line, and its distance is the larger of the two coordinate distances.

In Lean the egg carton is an instance of that last chapter's theorem. With one dominant term it meets the theorem's
three conditions (`the_egg_carton_meets_the_conditions_of_the_theorem`), and squeezing it is multiplying its
frequencies (`squeezed_egg_carton_is_the_egg_carton_with_scaled_frequencies`). So the four claims below need no
proof of their own, although `squiggly_line_theorem_for_the_egg_carton` also proves them directly.

## More than two inputs

A term can be a product of one wave per input, for any finite number of inputs: the **hyper egg
carton**. The one-point distribution, the slope limit and the dominant-term reach all carry over, and
without a dominant term the squeeze still divides the distance across in distribution. The
statements and the measurement are in their own chapter,
[the egg carton with no dominant term](../hyper-egg-carton-reach/README.md#more-than-two-inputs).

## Inside a transformer

The score of an attention head with sinusoidal positions, read as a surface over the query's position
and the key's position, is an egg carton (`sinusoidal_score_is_an_egg_carton`); with rotary positions
it is one wave in the gap. The statements, what was measured and the two predictions that failed are
in their own chapter, [the egg carton transformer](../the-egg-carton-transformer/README.md).

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each, for its own model.
The rows after the first four are questions the theorem does not ask: four about learning and robustness, and then
the nine habits of the table "If you train models" in the [README](../../../README.md#if-you-train-models).
The strongest status is **proved** (in Lean), then **measured**, **argued** (a reason in words, or a theorem for
a wider class of models that is applied here in words), **open**, and **refuted** (measured, and the prediction
failed). **n/a** means the question cannot be asked of this model, or is asked of its trained form in another row.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | `egg_carton_pays_the_slope_tax` for the lower bound; `squeezed_egg_carton_covers_its_band_within_a_shorter_reach` for the upper one (one term or a dominant term). |
| Vanishes | proved | with one dominant term it is the second claim of `squiggly_line_theorem_for_the_egg_carton`: the expected nearest distance is at most `reach / squeeze`, so it goes to zero. The same follows from [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md), whose three conditions the egg carton meets (`the_egg_carton_meets_the_conditions_of_the_theorem`). With no dominant term it holds for the share of the draws ([closer, in distribution](../hyper-egg-carton-reach/README.md)). |
| Flat | proved | `egg_carton_has_the_same_output_distribution_at_every_input` and `squeezing_an_egg_carton_changes_no_one_point_distribution`. |
| Warp | proved | with one dominant term it is the fourth claim of `squiggly_line_theorem_for_the_egg_carton`: a warp of at most `reach / squeeze` fits any target in the band. |
| Learns faster | n/a | the surface of this page is drawn, not trained. The question is asked of a trained head whose score is this surface, and there it is **refuted**: the head did not travel less from a more squeezed start, and at squeeze 8 it did not learn in 2000 steps on any of 5 seeds ([the egg carton transformer](../the-egg-carton-transformer/README.md#the-four-claims-on-this-page)). |
| Double descent | n/a | nothing is fitted on this page. For a read-out fitted on egg-carton features it is **measured**: the test error peaks where the model has as many parameters as training points ([double descent for the egg carton](../double-descent-egg-carton/README.md)). |
| Robustness | proved | a product of sines moves by at most the frequency times the total change of its inputs (`a_product_of_sines_moves_at_most_the_frequency_times_the_total_change`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). The limit grows with the squeeze. |
| Spectral bias | n/a | the surface of this page is drawn, not trained. The question is asked of its trained forms: [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md), a read-out on egg-carton features, and [the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md). |
| Benign overfitting | n/a | the surface of this page is drawn, not trained. The question is asked of its trained forms: [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md), a read-out on egg-carton features, and [the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md). |
| Depth separation | n/a | The model has one layer, so there is no depth to compare with width. The question is asked of [the position-score transformer](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page), which is a trained stack of layers; the cell is open there. |
| Skip and norm | n/a | The model has no stack of layers to skip or to normalise. The question is asked of [the position-score transformer](../../connection-to-transformers/position-score-transformer/README.md#the-four-claims-on-this-page), which is a trained stack of layers; the cell is open there. |
| Weight decay | n/a | the surface of this page is drawn, not trained. The question is asked of its trained forms: [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md), a read-out on egg-carton features, and [the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md). |
| Flat minima | n/a | the surface of this page is drawn, not trained. The question is asked of its trained forms: [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md), a read-out on egg-carton features, and [the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md). |
| Pruning | n/a | the surface of this page is drawn, not trained. The question is asked of its trained forms: [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md), a read-out on egg-carton features, and [the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md). |
| Forgetting | n/a | the surface of this page is drawn, not trained. The question is asked of its trained forms: [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md), a read-out on egg-carton features, and [the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md). |
| Edge of stability | n/a | the surface of this page is drawn, not trained. The question is asked of its trained forms: [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md), a read-out on egg-carton features, and [the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md). |
| Same kernel | n/a | the surface of this page is drawn, not trained. The question is asked of its trained forms: [double descent for the egg carton](../../connection-to-egg-cartons/double-descent-egg-carton/README.md), a read-out on egg-carton features, and [the egg carton transformer](../../connection-to-egg-cartons/the-egg-carton-transformer/README.md). |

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

## Run it yourself

The notebook `book/connection-to-egg-cartons/the-egg-carton/egg_carton.ipynb` samples the random
egg carton and searches grids of draws. Nothing is trained. The predictions
were committed before the first run, in commit `9daf4b6`. Every number below
is printed by the notebook. Two runs print the same lines.

| Claim | Measured |
|---|---|
| No better | Two-sample KS statistic between 200 000 draws at two inputs: 0.0022. Between the unsqueezed carton and the 8-fold squeezed one: 0.0034. Control, with phases from a quarter of the circle: 0.864. |
| Steeper | No draw of 20, at squeezes 1, 2, 4 and 8, exceeds its slope limit. Measured slope is 0.29 to 0.64 of the limit. Median slope at squeeze 8 over squeeze 1: 8.00. |
| Closer, three terms, no dominant term | Worst reach at squeeze 1 over worst reach at squeeze 8, mean of 5 draws: 8.09. The theorem says 8. |
| Closer, dominant term | Amplitudes 2.0, 0.4 and 0.5, so the band edge is 1.1, over 10 draws: the worst measured reach is at most 0.648 of the half-wave bound of the main term. Ratio of the worst reach at squeeze 1 to squeeze 4, mean: 3.99. A label above main plus others is never hit. |
| No dominant term | Two equal terms of opposite sign: the largest size of the surface on a grid is 3.68e-15. |
| Closer, one term | Worst measured reach is at most 0.922 of the half-wave bound over 20 draws. A label outside the band is never hit. |
| Slope tax | For 200 data points, the vertical error is never above the stretch times the nearest distance. Smallest slack: +0.0376. |

The notebook prints the vertical error next to the nearest distance for
every data point. The one-term check uses labels at 98 percent of the
amplitude, because a label exactly at the edge of the band touches the
surface only at its peaks, and a grid search cannot see a touch.

![One draw of the egg carton, squeezed by 1 and by 4, and the worst reach against the squeeze](egg-carton-squeeze.png)

The picture on the right is the measured worst reach, with the reach at
squeeze 1 divided by the squeeze drawn beside it.

Run it with `jupyter nbconvert --to notebook --execute --inplace
book/connection-to-egg-cartons/the-egg-carton/egg_carton.ipynb`.

## What is not shown

- **Closer with no dominant term is open.** Without one term larger than
  all the others together, no band holds for every draw: two equal terms of
  opposite sign cancel, and the surface is flat. A statement for most draws,
  with a band that depends on the amplitudes and the phases, is not proved.
  Proved are one term, one dominant term, and a squeeze of any draw that
  already covers a band. The notebook measures the reach for three terms with
  no dominant term and finds it divides by the squeeze, as the proved half
  says, but that is not a statement about which band is covered. What is
  proved without a dominant term is about the share of the draws
  ([closer, in distribution](../hyper-egg-carton-reach/README.md)).
- **The one statement needs a dominant term.** The theorem for the egg carton
  as one statement is proved only for a sum with one term larger than all the
  others together, and for data whose labels lie in the band that term
  guarantees.
- **The model is a simplified one.** The phases are independent and
  uniform, the frequencies are chosen and not trained, and the amplitudes
  are fixed. Nothing here is about training a surface.
- **The distance in the plane is the larger of the two coordinate
  distances.** The slope limit and the reach are for that distance.

## Check yourself

1. A term has `amplitude` 1, `frequency_x` 3 and `frequency_y` 2. What is
   its slope limit, and what is it after a squeeze by 2?
2. For the same term, what reach bound does the one-term statement give,
   and what after the squeeze by 2?
3. Why does the output at one input have the same distribution before and
   after a squeeze?

**Answers.** (1) The slope limit is `1 × (3 + 2)` = 5, by
`every_egg_carton_has_bounded_slope`. After a squeeze by 2 the frequencies
are 6 and 4, so the limit is `1 × (6 + 4)` = 10, twice as large. (2) The
bound is `max(π/3, π/2)` = π/2, about 1.571. After the squeeze it is
`max(π/6, π/4)` = π/4, about 0.785, half as large, as
`squeezed_egg_carton_covers_its_band_within_a_shorter_reach` says. (3) The
distribution at any input is the one with only the amplitudes and the random
phases left, by `egg_carton_output_is_the_base_at_uniform_phases`. A squeeze
only changes the frequencies, which do not appear in it.

## Our contributions

No new theorem: the surface is a sum of products of sines with random phases, and what is added
is its Lean proofs.

- **New proof in Lean.** The theorem for sines for a random-phase sum of products of two sines with
  one dominant term; the proof checked by Lean (`squiggly_line_theorem_for_the_egg_carton`) was
  written for this book. **proved**.
- **Known.** Sinusoidal features with random phases keep the same one-point distribution at
  every input.
