# The lift

**In the repository:**
[`Lift.lean`](Lift.lean),
[`FourierLift.lean`](FourierLift.lean),
[`RadialBasis.lean`](RadialBasis.lean),
[`RandomFourier.lean`](RandomFourier.lean),
[`Positions.lean`](Positions.lean),
note [`kernel-trick.md`](../kernel-trick/README.md).
**You need:** the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md), [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md) and [The kernel](../../why-networks-obey-it/the-kernel/README.md).

> **Why it matters.** A model that is linear in its weights can still draw a squiggly line, by first
> making more features of the input.
>
> **Where it fits.** A tool of the map that joins the slope of the line to the travel of the weights.
> [Squiggly below, flat above: the kernel trick](../kernel-trick/README.md) has it in full.

## Preliminaries

You need these words first:

- [slope](../../front-and-back-matter/preliminaries/README.md#slope), a height per unit of input, and [nearest distance and vertical error](../../front-and-back-matter/preliminaries/README.md#nearest-distance-and-vertical-error),
  from the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md);
- the covering condition and the squeeze, from
  [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md);
- [the feature matrix](../../front-and-back-matter/preliminaries/README.md#the-feature-matrix-a), [travel](../../front-and-back-matter/preliminaries/README.md#travel) and
  [the kernel](../../front-and-back-matter/preliminaries/README.md#kernel-and-the-weakest-strength), from [The kernel](../../why-networks-obey-it/the-kernel/README.md).

## The main claim

> A model that is linear in its weights lifts the input to a longer list of features and takes a
> dot product with the weights. The line it draws can be squiggly in the input while it is flat in
> the features.

**The picture** is in [The Fourier lift](#the-fourier-lift), and **the Lean statement** is Theorem 1 on [Squiggly below, flat above: the kernel trick](../kernel-trick/README.md#4-the-theorems).

![Diagram of the Fourier lift, a schematic drawn by a script from the chapter's formulas: on the left a wave downstairs with two inputs marked, on the right the same two inputs wound onto a circle upstairs, the weights as a direction, the output as the shadow of each lifted point on it, and the overlap of the two lifts equal to cosine of frequency times gap.](diagram-lift-and-kernel.png)

In Lean, Theorem 1 of that page, which limits the vertical error of such a line by the stretch times the nearest distance:

```lean
theorem vertical_error_of_lifted_model_is_at_most_stretch_times_nearest_distance
    {Inputs : Type*}
    [SeminormedAddCommGroup Inputs]
    {features : FeatureMap Inputs Weights}
    {lift_slope_limit : SlopeLimit}
    (lift_slope_is_bounded : LipschitzWith lift_slope_limit features)
    (weights : Weights)
    (data_point : DataPoint Inputs) :
    let model            := EVALUATE_LIFTED_MODEL features weights
    let vertical_error   := GET_VERTICAL_ERROR model data_point
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let slope_limit      := ‖weights‖ * lift_slope_limit  -- tilt of the plane times stretch of the lift
    let stretch          := √(1 + slope_limit ^ 2)        -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * nearest_distance := by
```

The pages after this one are details, and optional:

- [Squiggly below, flat above: the kernel trick](../kernel-trick/README.md)
- [The Fourier lift: Fourier features, position signals and convolution](../fourier-lift/README.md)
- [Radial basis functions: the width of a bump is its slope](../radial-basis/README.md)
- [Position embeddings](../position-embeddings/README.md)
- [The slope of a network](../the-slope-of-a-network/README.md)
- [How steep a network can be, and what that slope costs](../network-slope/README.md)
- [The distance field](../the-distance-field/README.md)
- [Signed distance functions](../signed-distance/README.md)
- [Capacity and compression](../capacity-and-compression/README.md)
- [Storage capacity: what a network can memorise](../capacity/README.md)
- [The information bottleneck, by counting](../information-bottleneck/README.md)
- [Compression: folds, code length and travel](../code-length/README.md)
- [The landscape: connected fits and collapsed classes](../the-landscape/README.md)
- [Mode connectivity: when two fits are joined by a straight line](../mode-connectivity/README.md)
- [Neural collapse: why the classes end up on a simplex](../neural-collapse/README.md)
- [Real architectures: questions the proofs answer](../real-architectures/README.md)
- [A network with a slope budget](../a-network-with-a-slope-budget/README.md)
- [Scaling laws: which exponents are known before a run](../scaling-laws/README.md)
- [Squiggles per parameter: steps, ramps, leaky ramps, folds and waves](../squiggles-per-parameter/README.md)

## The idea

The first pages of the book, from [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), were about how squiggly the line is. The chapters [Travel](../../why-networks-obey-it/travel/README.md) and [The kernel](../../why-networks-obey-it/the-kernel/README.md) were about
how far the weights move. This chapter is the bridge between the two.

A model that is linear in its weights works in two steps. First it
**lifts** the input to a list of features, usually a much longer list
than the input. Then it takes the dot product of that list with the
weights.

Upstairs, in the space of features, the model is a flat plane. Downstairs,
seen as a function of the input, it is a squiggly line.

> Squiggly below, flat above.

| Name | Meaning |
|---|---|
| `FeatureMap` | the lift: an input to its list of features |
| `EVALUATE_LIFTED_MODEL` | the model: lift, then dot with the weights |
| `GET_LIFT_KERNEL` | the overlap of two inputs upstairs |

## Four facts about any lift

1. **A point is on the squiggly line exactly when its lift is on the
   plane** (`point_is_on_the_line_exactly_when_its_lift_is_on_the_plane`).
2. **The slope downstairs is at most the size of the weights times the
   stretch of the lift** (`lifted_model_slope_is_at_most_tilt_times_stretch`). The stretch is how
   much the lift can pull two nearby inputs apart. So the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md)'s price
   of nearness can be paid in two ways: big weights, or a lift that
   stretches.
3. **The kernel trick** (`kernel_trick`). If the weights have
   moved from their start only along the lifted data points, then the
   prediction at a new input is the starting prediction plus a sum over
   the data: a number for each data point, times the kernel between that
   point and the new input. The features themselves never have to be
   written down. Gradient descent only ever moves the weights that way.
4. **A warning** (`any_function_is_flat_in_some_lift`). Any function at all is flat in some
   lift. So "it is flat upstairs" says something only when the lift is
   fixed before the data is seen.

## The Fourier lift

Wind the input round a circle:

```
lift(input) = (cos(frequency × input), sin(frequency × input))
```

A flat plane over that circle is, downstairs, a wave:
`cosine_weight × cos(...) + sine_weight × sin(...)`. This is the sine of
the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md), seen as a lifted model.

![Diagram of the Fourier lift, a schematic drawn by a script from the chapter's formulas: on the left a wave downstairs with two inputs marked, on the right the same two inputs wound onto a circle upstairs, the weights as a direction, the output as the shadow of each lifted point on it, and the overlap of the two lifts equal to cosine of frequency times gap.](diagram-lift-and-kernel.png)

*Diagram of the Fourier lift, drawn by `book/connection-to-the-shape-of-a-network/the-lift/diagrams.ipynb`
with frequency 2 (radians per unit of input) and weights 0.6 and 0.8 (in units of the output), chosen
for the picture; it is a
schematic, not a measurement. Look at the two coloured points: each has the
same colour on the wave and on the circle, the height on the wave is the
shadow on the weights' direction, and the angle between the two lifts is
frequency × gap, which sets the kernel.*

- The kernel of two inputs is `cos(frequency × gap)`, where `gap` is
  how far apart they are (`fourier_kernel_is_cosine_of_the_gap`). It sees only the
  gap. So shifting the data and the question together changes no answer.
- The lift stretches distances by at most `frequency`
  (`fourier_lift_stretches_at_most_by_its_frequency`). So by fact 2 the wave is no steeper than
  the size of its weights times its frequency. The frequency is the
  squeeze factor of the chapter [The theorem for any function](../../the-squiggly-line-theorem/any-function/README.md), now appearing as the stretch of a lift.

![Slope of Fourier models against weights times stretch](slope-bound.png)

## Bumps

A radial basis network is a sum of bell-shaped bumps, one centred at each
of some chosen places, all of one width.

A width is a distance on the input axis, and the height of a bump is a height on the output axis.
A bump of width `width` is the unit bump squeezed sideways by
`1 / width` (`bump_is_the_unit_bump_squeezed`). So from its centre a narrower bump reaches each label
sooner. It does **not** make one bump an instance of [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md): that theorem
asks for every label within a fixed distance of **every** input, and one bump fails this ([Is one bump an instance?](#is-one-bump-an-instance-of-the-theorem-for-any-function)).
Narrow bumps are steep, with slope up to `1 / width`. Once the bumps hardly overlap, a network with a bump
at each data point fits any labels exactly (`bumps_fit_when_narrower_than_the_gap`). Wide bumps of modest
height are gentle and cannot follow labels that change quickly. They can still
fit them, but only with very large heights (**measured**, below).

![Bump networks fitting the same labels at three widths, and the slope limit they need](bump-width.png)

## Is one bump an instance of the theorem for any function?

Half of the way. One half is proved and the other is proved false.

```lean
/-- **One bump does not reach every label from far away.** The bump is 1 only
at its centre. So for any reach, an input further than the reach from the
centre has no input within the reach where the bump is 1: one bump does not
meet the covering condition of the theorem for any function on the whole
line. -/
theorem one_bump_does_not_cover_the_whole_line
    {width : ℝ}
    (width_ne_zero : width ≠ 0)
    (reach : ℝ)
    {label_range : Set ℝ}
    (one_is_a_label : (1 : ℝ) ∈ label_range) :
    ¬ COVERS_WITHIN (GET_BUMP width) reach label_range := by
```

*Read aloud:* for any reach, one bump of a width that is not zero does **not** reach every label of a range
that holds 1 within that distance of every input.

**Why it is true.** The bump is 1 only at its centre. Take an input further from the centre than the reach:
no input within the reach of it is the centre, so none has the value 1.

```lean
/-- **From its centre, a narrower bump reaches each label sooner.** If the unit
bump takes the value `label` within `reach` of its centre, the bump of width
`width` takes it within `width * reach` of its centre. -/
theorem a_bump_reaches_each_label_from_its_centre_within_width_times_the_unit_reach
    {width reach label : ℝ}
    (width_pos : 0 < width)
    (unit_bump_reaches :
      ∃ unit_offset, |unit_offset| ≤ reach ∧ GET_BUMP 1 unit_offset = label) :
    let squeezed_reach := width * reach  -- the squeeze is `1 / width`
    ∃ offset, |offset| ≤ squeezed_reach ∧ GET_BUMP width offset = label := by
```

*Read aloud:* if the bump of width 1 takes the value `label` within `reach` of its centre, the bump of width
`width` takes it within `width * reach` of its centre.

**Why it is true.** Multiply the offset found for the unit bump by `width`.

**The distance itself does not vanish.** The failure of the covering condition is a failure of the claim, not
only of the route to it:

```lean
/-- **The distance to one bump does not vanish as the bump narrows.** Once the
width is at most a quarter of the distance from the centre to the data point,
the nearest distance is at least the smaller of half that distance and
`1 - exp (-2)`, which is about 0.86, whatever the width. -/
theorem the_distance_to_one_bump_does_not_vanish_as_the_bump_narrows
    {width : ℝ}
    (width_pos : 0 < width)
    {place : ℝ}
    (bump_is_narrow : 4 * width ≤ place) :
    let data_point : DataPoint ℝ := (place, 1)
    let nearest_distance := GET_NEAREST_DISTANCE (GET_BUMP width) data_point
    min (place / 2) (1 - exp (-2)) ≤ nearest_distance := by
```

*Read aloud:* take a data point with label 1 at the place `place`, and a bump centred at 0 whose width is at
most a quarter of `place`. The nearest distance from the point to the curve of the bump is at least the smaller
of `place / 2` and `1 - exp (-2)`, about 0.86, whatever the width.

**Why it is true.** A point of the curve is over an input within `place / 2` of the centre, and then it is at
least `place / 2` to the side of the data point; or it is over an input further out, where the bump is at most
its value half way to the point, and then it is at least 1 minus that value below the data point
(`one_bump_stays_away_from_a_data_point_off_its_centre`, which holds for every width). For a narrow bump the
value half way is at most `exp (-2)`.

The bound is not the best one: **measured**, the distance tends to the smaller of `place` and 1 (0.499 at
`place = 0.5`, 1.000 at `place = 2`), and the theorem gives 0.25 and 0.86.

**Rests on** the definition of the bump (`GET_BUMP`) and, for the second statement of the failure, on
`COVERS_WITHIN`, the first of the three conditions of [the theorem for any function](../../the-squiggly-line-theorem/any-function/README.md).

**What to do about it.** Put a bump on or near every data point, which is what the fit theorem
(`bumps_fit_when_narrower_than_the_gap`) assumes. A bump far from the data gives nothing, however narrow.

**Key takeaway:** narrowness brings a bump closer only to the data near its centre.

![Two panels against the width of the bumps, both on log scales. Left: for a data point at the centre the nearest distance falls in proportion to the width, along the line 1.18 width, while for data points 0.5 and 2 from the centre with label 1 it rises towards 0.5 and 1 as the bump narrows, and the vertical error rises to 1. Right: with a row of bumps 3 widths apart the largest distance stays under 1.5 width and falls with it, while with one bump it stays near 1.](bump-near-and-far.png)

**Measured** (a section of [`the_lift.ipynb`](the_lift.ipynb), no random numbers; predictions in
[`PREDICTIONS-the-lift-instances.md`](PREDICTIONS-the-lift-instances.md), all held):

- The offset where the bump of width `width` takes a label was `width` times that of the unit bump.
- A data point at the centre with label 0.5: the nearest distance was 1.177 times the width at small widths
  (0.0059 at width 0.005).
- A data point with label 1 at 0.5 from the centre: the distance **rose** to 0.499 as the bump narrowed, and
  at 2 from the centre it was 1.000. The vertical error rose to 1 in both. The limit is the smaller of the
  distance to the centre and 1.
- With bumps of height 1 spaced 3 widths apart, the largest distance from label 1 over places 0 to 2 was at
  most 1.5 widths (0.0063 at width 0.005). Control: one bump alone stayed near 1.

## A row of bumps with a random shift

One bump is not an instance of the theorem for any function. A row of them is. Put a bump of one width at every
multiple of `2π`, add them all up, shift the row by a uniformly random amount and squeeze it by `frequency`, so
the centres are `2π / frequency` apart. **This meets the three conditions of the theorem** (**proved**, in
[`RowOfBumpsInstance.lean`](../../the-squiggly-line-theorem/the-sine/RowOfBumpsInstance.lean)), with reach half
the spacing and the labels between the value half way and the value at a centre.

```lean
theorem the_random_row_of_bumps_meets_the_conditions_of_the_theorem
    {width frequency : ℝ}
    (width_pos : 0 < width)
    (frequency_pos : 0 < frequency) :
    ∃ slope_limit : SlopeLimit,
      let random_row := MAKE_RANDOM_ROW_OF_BUMPS width_pos frequency
      let half_spacing := π / frequency
      let labels :=
        Set.uIcc (GET_ROW_OF_BUMPS width π) (GET_ROW_OF_BUMPS width 0)
      MEETS_THE_CONDITIONS_OF_THE_THEOREM random_row half_spacing slope_limit labels := by
```

It is true because the row repeats, so every label is taken within half a spacing of any input; the slopes of
the bumps add up to one finite limit; and a uniformly random shift gives every input the same distribution of
outputs. The slope limit is shown to exist, without a formula for its size.

![Log-log plot of the largest and the average nearest distance to a random row of bumps against the squeeze. Both lie under the dashed line of half the spacing at every squeeze and fall as the squeeze grows, slowly at first.](a-random-row-of-bumps-gets-closer.png)

**Measured** (the section on the random row in [`the_lift.ipynb`](the_lift.ipynb), one seed, bumps a third of the
spacing wide): the largest nearest distance was 0.12 to 0.82 of half the spacing at squeezes 1 to 64. It fell
from 0.37 to 0.040 (average 0.145 to 0.013), but the vertical error at the same data points did not fall: the
largest stayed between 0.36 and 0.37 and the average between 0.13 and 0.15. The squeezed row passes close to a
data point sideways; at the data point's own input it is as far off as before.
Predictions in [`PREDICTIONS-the-lift-random-row.md`](PREDICTIONS-the-lift-random-row.md), held.

## The wave and the bump are one thing

Use many frequencies at once, drawn from a bell curve with variance
`variance`. The Fourier kernel, averaged over that draw, is

```
exp(−variance × gap² / 2)
```

which is the bump (`random_fourier_kernel_is_the_bump_kernel`). So a wide layer of
random waves and a radial basis network have the same kernel on
average, and by the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) they are then the same learner. This is the
idea behind random Fourier features.

**A common misunderstanding.** Frequencies drawn at random do not space
themselves out. Some land almost on top of each other. The even spacing
shrinks like one over how many frequencies there are. The smallest gap
between two random ones shrinks like one over the square of that number.
For the average above this does no harm. It matters when the waves have
to be told apart, because two waves of nearly the same frequency are
nearly the same function. **argued**

![Averaged random waves against the bump, and the error against the number of frequencies](random-fourier.png)

## Telling a transformer where a token is

The same reasoning covers position embeddings
([`Positions.lean`](Positions.lean)). The
overlap of the sinusoidal signals of two positions is a sum of cosines of
the gap between them, so it depends only on the gap. Rotary positions
turn the query and the key so that the score depends on the positions
only through the gap, and no vector changes length. A learned table ties
no two positions together.

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each for its own model,
a model that is linear in its weights over a fixed lift. Its two examples are the Fourier lift, where the dial is
`frequency`, and the bump network, where the dial is `1 / width`.
The rows after the four claims are the further questions of the tables of the variants: does the model learn faster,
does it show double descent, and what does each habit of training do to it. The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the question cannot be asked of this model, and the row says why.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved+proved-false | **Proved:** the slope is at most the size of the weights times the stretch of the lift (`lifted_model_slope_is_at_most_tilt_times_stretch`), the Fourier lift stretches by at most `frequency` (`fourier_lift_stretches_at_most_by_its_frequency`), and from its centre a bump of width `width` reaches each label at `width` times the unit reach, so the reach from the centre is divided by the squeeze `1 / width` (`a_bump_reaches_each_label_from_its_centre_within_width_times_the_unit_reach`). **Proved false:** that one bump reaches every label from every input within a fixed reach (`one_bump_does_not_cover_the_whole_line`). **Measured**: in 2000 random models the largest ratio of the slope to its bound was 1.000. See [Is one bump an instance?](#is-one-bump-an-instance-of-the-theorem-for-any-function). |
| Vanishes | argued+proved-false | **Proved false** for one bump away from the data: the nearest distance to a data point with label 1 off the centre stays above the smaller of half its distance to the centre and 0.86, however narrow the bump (`the_distance_to_one_bump_does_not_vanish_as_the_bump_narrows`). **Argued** for bumps at the data: narrow bumps at the data reach every label. What is proved is a fit, not an average: once the bumps hardly overlap, they fit any labels exactly (`bumps_fit_when_narrower_than_the_gap`). **Measured**: with 10 inputs 0.5 apart, bumps of widths 0.02, 0.05 and 0.1 fit random labels to `1e-17`. The covering condition is proved false for one bump (`one_bump_does_not_cover_the_whole_line`), so the general theorem does not give this claim. |
| Flat | proved, proved false | **Proved** for the Fourier lift with random weights (mean zero, no correlation, one variance for the sine and the cosine of a frequency): the same average squared miss at every input (`average_squared_miss_of_random_sine_and_cosine_pairs_is_the_same_at_every_input`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). **Proved false** for one bump: with a random weight the average miss differs where the bump differs in height (`average_squared_miss_differs_where_the_feature_differs_in_size`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). |
| Warp | open | No warp of the input is stated for a lifted model. With one frequency the model is the sine, and the warp of the chapter [The theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) is the one that applies. The covering condition is proved false for one bump, so the general theorem gives no warp for it; what is proved for bumps is the exact fit (`bumps_fit_when_narrower_than_the_gap`). |
| Learns faster | open | The weights are trained here only to check the kernel trick: 300 gradient steps on 8 data points and 40 weights, with a match to `2e-14`. No run compares the speed of training across frequencies or widths ([A model that learns](../../the-squiggly-line-theorem/a-model-that-learns/README.md) is the place). |
| Double descent | open | No test error is computed here ([Double descent](../../connection-to-double-descent/double-descent/README.md) is the place). |
| Robustness | proved | a model linear in features with slope limits moves by at most the sum of weight size times feature slope, per unit of input (`a_model_linear_in_features_with_slope_limits_moves_at_most_the_weighted_slopes`, [`VariantRows.lean`](../../the-squiggly-line-theorem/any-function/VariantRows.lean)). Narrow bumps have large slopes, up to `1 / width`. **Measured**: the steepest slope of one bump is `0.6065 / width`, and wide bumps fit the same labels only with total height 81.7 at width 0.5 and `4.7e5` at width 1.0, against 6.6 for the narrow ones. |
| Spectral bias | open | Which frequencies of a lift are learned first is not studied here ([Spectral bias: strong directions first](../../fundamentals-strong-directions-first/spectral-bias/README.md) is the place). |
| Benign overfitting | open | The bumps fit the labels exactly, and no test error is computed for that fit ([Benign overfitting: fitting the noise without paying for it](../../connection-to-generalisation-and-robustness/fitting-the-noise-without-paying/README.md) is the place). |
| Depth separation | n/a | The model is one fixed lift and one layer of weights, so there is no depth to set against width. A lift that is learned by earlier layers is in "What is not shown". The question is asked of [folds](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page), a stack of ReLU layers. |
| Skip and norm | n/a | There is no stack of layers to skip or to normalise. The question is asked of [folds](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page), a stack of ReLU layers. |
| Weight decay | proved | The model is linear in its weights over fixed features, so with a decay on the weights less decay gives a longer fit and a loss at least as flat (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). No run with weight decay is measured here. |
| Flat minima | proved | The model is linear in its weights, and the curvature of its loss along a move is `‖predict move‖² + decay × ‖move‖²`. Less decay is flatter and farther (`less_decay_gives_a_longer_fit_in_a_flatter_loss`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). A rescaling of the weights changes the curvature and no output, so the units of the weights have to be fixed first (`flatter_is_farther`). |
| Pruning | proved | At a fit, deleting one weight raises the training loss by its square times what one unit of it costs (`deleting_one_weight_of_a_fit_costs_its_square_times_the_cost_of_its_unit`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). The cost on new inputs is not part of the statement. |
| Forgetting | proved | At a fit, any move of the weights costs exactly the squared change of the outputs on the data plus the decay times the squared move (`the_loss_after_a_move_from_a_fit_is_the_fit_loss_plus_the_move_cost`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). |
| Edge of stability | proved | With weight decay above zero, gradient descent converges to the fit from every start exactly when the learning rate times the sharpness is under 2 along every eigendirection (`gradient_descent_reaches_the_fit_from_every_start_exactly_when_rate_times_sharpness_is_under_two`, [the habits of a linear model](../../why-networks-obey-it/the-kernel/README.md#the-habits-of-training-for-any-model-linear-in-its-weights)). The case without decay is not part of the statement. |
| Same kernel | proved | After gradient descent the prediction is the starting prediction plus a sum over the data of a number times the kernel (`kernel_trick`), so the features never have to be written down. The Fourier kernel is `cos(frequency × gap)` (`fourier_kernel_is_cosine_of_the_gap`). Averaged over frequencies drawn from a bell curve it is the bump kernel (`random_fourier_kernel_is_the_bump_kernel`), so a wide layer of random waves and a radial basis network have the same kernel on average, and by the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md) they are then the same learner. **Measured**: the root mean squared error of the average fell from 0.139 with 10 frequencies to 0.0014 with 100 000. |

## Run it yourself

[`the_lift.ipynb`](the_lift.ipynb) checks the
claims on a Fourier lift whose cosine and sine coefficients are the weights
(linear in the weights), and on Gaussian bumps. All numbers below are
**measured**. An experiment is evidence, not a proof.

- **Slope.** In 2000 random models with 1 to 8 frequencies, the steepest chord
  never passed the size of the weights times the stretch (largest ratio 1.000,
  so the bound is tight). Half the bound was broken in 1730 of 2000. For one
  frequency the stretch of the lift came within 0.01% of the frequency.
- **Kernel trick.** With 8 data points, 40 weights and a random start, after 300
  gradient steps the prediction at 50 new inputs matched the starting prediction
  plus coefficients times kernel, computed without the features, to `2e-14`. The
  prediction had moved by 6.7. A 1% change to one coefficient, or leaving out
  the starting prediction, breaks the match.
- **Fourier kernel.** The overlap of the lifts matched `cos(frequency × gap)` to
  `2e-14`. Shifting data and question together (by up to 1000) changed the
  kernel matrix and the predictions by under `1e-11`. The product kernel
  `x × y` changed by at least 2.3 under the same shifts.
- **Bumps.** The steepest slope of one bump was `0.6065 / width`, below
  `1 / width`. In 200 random networks the slope stayed under total height over
  width (largest ratio 0.57). With 10 inputs 0.5 apart, bumps of widths 0.02,
  0.05 and 0.1, where the theorem's condition holds, fit random labels to
  `1e-17`, with total height 6.6, the size of the labels. The wider bumps also
  fit, since the solve is exact, but needed total height 81.7 at width 0.5 and
  `4.7e5` at width 1.0.
- **Bell curve.** The kernel averaged over frequencies from a normal draw
  matched `exp(−variance × gap² / 2)`. The root mean squared error for variance 2
  fell from 0.139 with 10 frequencies to 0.0014 with 100 000, a log-log slope of
  −0.50 (−0.52 and −0.51 for variances 0.5 and 9). Uniform frequencies of the
  same variance missed it by 0.12.

The last section of the notebook, on one bump near and far from its centre, has its own predictions
and is reported in [Is one bump an instance?](#is-one-bump-an-instance-of-the-theorem-for-any-function).

One claim needed correcting. An earlier wording of this chapter said wide
bumps cannot fit the labels. In exact arithmetic they can, because the bump
matrix stays invertible. What the experiment shows is the price: the heights, and so the
slope limit, explode. The Lean theorem only promises a fit when the bumps are
narrow.

Run it with:

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-the-shape-of-a-network/the-lift/the_lift.ipynb
```

## What is not shown

A lift that is **learned**. In a deep network the earlier layers are the
lift, and training changes them. Everything here holds for the lift as
it stands at one moment.

The average distance and the warp for bump networks. One bump does not meet the covering condition, and its
distance to a data point off its centre is proved not to vanish. A row of bumps with a random shift does meet the
conditions (**proved** above); the average distance and the warp for it are not stated separately here.

## Check yourself

1. A Fourier lift has frequency 10 (radians per unit of input). Two
   inputs are 0.01 apart on the input axis. At most how far apart are their
   lifts?
2. Its weights have size 3 (in units of the output). What is the most its
   slope can be?
3. Bumps of width 0.1 against bumps of width 1 (widths are distances on the
   input axis): which can fit labels that change quickly, and what do they pay?

**Answers.** (1) 0.1, a distance between two points on circles of radius 1,
so it has no unit. (2) 30, output per unit of input. (3) The narrow ones can,
at modest heights (output units). They pay in slope: up to ten times steeper
for the same heights. The wide ones can only with very large heights.

**Where it comes from** (recollected): random Fourier features are [@rahimi2007random].

## Our contributions

No new results on this page: the facts about feature maps are known, and it adds proofs in Lean, including that one bump does not meet the book's covering condition.

- **Negative result.** The claim that a single Gaussian bump is an instance of the theorem for any
  function is proved false: it does not reach every label from far away, and the distance from a data
  point off its centre does not vanish as the bump narrows (it stays at least the smaller of half the
  offset and about 0.86). **proved**.
- **New proof in Lean.** The kernel trick for a model linear in its weights and the Gaussian kernel as
  the average of random Fourier features; the proofs checked by Lean (`kernel_trick`,
  `random_fourier_kernel_is_the_bump_kernel`) were written for this book. **proved**.
- **New proof in Lean.** A row of bumps with a random shift meets the three conditions of the theorem for any
  function; the proof checked by Lean
  (`the_random_row_of_bumps_meets_the_conditions_of_the_theorem`) was written for this book. **proved**.
- **Known.** Feature maps and the kernel trick, random Fourier features (Rahimi and Recht 2007),
  radial basis function networks and sinusoidal and rotary position signals.

## Bibliography

- [@rahimi2007random]

Previous: [Parity is a zigzag](../../connection-to-famous-problems/parity-is-a-zigzag/README.md) · Next: [The slope of a network](../the-slope-of-a-network/README.md)
