# The dimpled manifold

**In the repository:**
[`Dimple.lean`](Dimple.lean),
note [`dimpled-manifold.md`](../dimpled-manifold-under-training/README.md).
**You need:** the chapters [Two distances](../../the-squiggly-line-theorem/two-distances/README.md), [Slope](../../the-squiggly-line-theorem/slope/README.md) and [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md).

> **Why it matters.** A tiny change to a picture can change a model's answer. This page gives one
> geometric reason why.
>
> **Where it fits.** Nearness to a boundary applied to adversarial examples. [The dimpled manifold: what
> training does to the slope off the data](../dimpled-manifold-under-training/README.md) asks what training does.

## Preliminaries

You need these words first:

- [nearest distance and vertical error](../../front-and-back-matter/preliminaries/README.md#nearest-distance-and-vertical-error): the
  straight-line distance from a data point to the curve, and the gap between them straight up or down;
- [slope](../../front-and-back-matter/preliminaries/README.md#slope): how much the output changes for each unit the input moves. A slope limit is a
  number no slope passes, a Lipschitz constant in standard words;
- loss: the number training makes small, computed from the vertical errors, as in
  [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md).

## The idea

A well-known puzzle: take a photo that a model labels correctly, change
each pixel by an amount too small to see, and the model gives a different
label. These are **adversarial examples**.

Here is a picture of why. Real photos do not fill the space of all pixel
grids. They lie on a thin sheet inside it, called the **data manifold**.
In the dimpled manifold model of Shamir, Melamed and BenShmuel (2021), a trained
classifier draws its boundary along the sheet, and dips a little to one
side or the other, in shallow **dimples**, to put each training example on
the right side. An adversarial example is then a small step straight off
the sheet, across a dimple (Shamir, Melamed and BenShmuel 2021
[@shamir2021dimpled], read in the paper).

This chapter proves the part of that picture which fits the squiggly
line. Split an input into a `position` on the sheet and a `height` off it.
Real data has height zero. Take a function that does something gentle on
the sheet and has a steep slope across it.

> The loss on real data does not depend on the slope across the sheet. Yet
> that slope decides how far you must step to change any label: the error
> divided by the slope.

This is the chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md) again. The loss sees the vertical error. The nearest
distance is something else, and here the loss cannot see it at all.

## An example you can do by hand

Let the function along the sheet have the value 2 at a data point, so
`profile position = 2`. Let the slope across the sheet be 10. The values of
the function and the labels are heights on the output axis, the height off
the sheet is a distance on the input axis, and a slope is output units per
input unit. The function is

```
profile position + slope × height  =  2 + 10 × height
```

At height 0 it gives 2, whatever the slope is. Suppose the label at that
point is 5, so the vertical error is 3 output units.

- Step off the sheet by `(5 − 2) / 10 = 0.3` input units. The function gives
  `2 + 10 × 0.3 = 5`. You hit the label exactly.
- With slope 100 the step is `3 / 100 = 0.03` input units.
- With slope 1 the step is 3 input units.

The step is along the height only. It does not move along the sheet. And
the loss at the data point is the same for all three slopes, because the
height there is 0.

![Diagram of the example, a schematic drawn by a notebook from the chapter's numbers: a data point on the sheet at height 0 with function value 2 and label 5, and the steps straight off the sheet that reach the label, 3, 0.3 and 0.03 for slopes 1, 10 and 100, beside bars showing the vertical error 3 that the loss sees is the same for all three slopes.](../../fundamentals-bias-and-variance/bias-and-variance/diagram-step-off-the-sheet.png)

*Diagram of the example above, drawn from its numbers by the notebook [`diagrams.ipynb`](../../fundamentals-bias-and-variance/bias-and-variance/diagrams.ipynb); it is a schematic, not a measurement. Look at the right panel: the grey bars, which are all the loss sees, are equal, and the coloured bars, which are the steps, shrink as the slope grows.*

**From the formula** (the steps) and **measured** (the nearest distances): a
cross-section at one position of a real profile with a label 1.2 above it. The
lines are the function at three slopes, and the blue dots are the steps off the
sheet that reach the label, at heights 1.2, 0.12 and 0.012, computed from the
formula `(label − profile) / slope`.

![Output against height off the sheet at slopes 1, 10 and 100, each line crossing the label at the dimple height given by the formula, 1.2, 0.12 and 0.012](step-off-the-sheet.png)

## The statement

```lean
theorem loss_on_the_manifold_does_not_see_the_dimple_slope
    (loss_fn : RealFunction)
    (profile : Model Position)
    (slope : ℝ)
    (position : Position)
    (label : ℝ) :
    let dimpled_model := EVALUATE_DIMPLED_MODEL profile slope
    let data_point : DataPoint (DimpledInput Position) :=
      (PLACE_ON_MANIFOLD position, label)
    let loss_of_dimpled := GET_RESIDUAL_LOSS loss_fn dimpled_model data_point
    let loss_of_profile := loss_fn (label - profile position)
    loss_of_dimpled = loss_of_profile := by
```

*Read aloud:* on a real data point, any loss of the dimpled function is
the loss of `profile`, whatever `slope` is.

Here `DimpledInput Position` is a position together with a height.
`PLACE_ON_MANIFOLD position` is a real input: that position at height
zero. `EVALUATE_DIMPLED_MODEL profile slope` is the function
`profile position + slope × height`. `loss_fn` is any loss, as in
the chapter [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md).

```lean
theorem any_label_is_one_step_off_the_manifold
    (slope_ne_zero : slope ≠ 0)
    (position : Position)
    (label : ℝ) :
    let dimpled_model := EVALUATE_DIMPLED_MODEL profile slope
    let dimple        := MAKE_DIMPLE profile slope position label
    dimpled_model dimple = label := by
```

*Read aloud:* for any data point and any label, the input obtained by
stepping straight off the sheet makes the function give that label.

`MAKE_DIMPLE profile slope position label` is that input: the same
position, at height `(label − profile position) / slope`. The theorems
`dimple_does_not_move_along_the_manifold` and `length_of_dimple_step_equals_error_over_slope` say that it does not move along
the sheet and that the step has length `|label − profile position| / slope`.

```lean
theorem nearest_distance_of_dimpled_model_is_between_two_bounds
    {profile_slope_limit : SlopeLimit}
    {dimple_slope : SlopeLimit}
    (profile_is_lipschitz : LipschitzWith profile_slope_limit profile)
    (dimple_slope_pos : 0 < (dimple_slope : ℝ))
    (position : Position)
    (label : ℝ) :
    let dimpled_model := EVALUATE_DIMPLED_MODEL profile dimple_slope
    let data_point : DataPoint (DimpledInput Position) :=
      (PLACE_ON_MANIFOLD position, label)
    let vertical_error   := GET_VERTICAL_ERROR dimpled_model data_point
    let nearest_distance := GET_NEAREST_DISTANCE dimpled_model data_point
    let total_slope_limit := profile_slope_limit + dimple_slope
    let stretch          := √(1 + (total_slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, the total slope up
    let lower_bound      := vertical_error / stretch
    let upper_bound      := vertical_error / dimple_slope  -- the dimple step reaches the line after error / slope
    let is_above_lower   := lower_bound ≤ nearest_distance
    let is_below_upper   := nearest_distance ≤ upper_bound
    is_above_lower ∧ is_below_upper := by
```

*Read aloud:* at a real data point, the nearest distance is at least the
vertical error over `√(1 + total_slope_limit²)` and at most the vertical
error over the slope across the sheet.

The function `dimpled_model_slope_is_at_most_profile_slope_plus_dimple_slope` says that the dimpled function has
slope at most `profile_slope_limit + dimple_slope`, which is what the lower
bound needs.

**Which distance.** An input here is a pair: a position on the sheet and a
height off it. The distance between two inputs is the larger of the gap in
position and the gap in height. That is how Lean measures a pair unless
told otherwise, and the theorems are stated for it. The distance between
two points with labels is then by Pythagoras, as in the chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md): the square
root of the input gap squared plus the label gap squared. With the
straight-line distance on the pair in its place, no distance changes by
more than a factor of `√2`, because the larger of two gaps and the
straight-line length of the two differ by at most that factor
(**argued**, not in Lean). The step off the sheet moves only in height,
so its length is the same in both.

## Why it is true

**The loss cannot see the slope.** At a real input the height is zero, so
`slope × height` is zero and the function equals `profile`. The loss is a
function of the error, and the error is the same.

**Any label is one step away.** Choose the height
`(label − profile position) / slope`. Then `slope × height` is exactly
`label − profile position`, and adding `profile position` gives `label`.
The input moved only in height, and the distance from the real input is
that height.

**The upper bound.** The nearest point of the curve is no further than any
point of the curve. The point at the end of the step is on the curve, and
its distance is the error divided by the slope.

**The lower bound.** This is the slope sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md). A function
that is gentle along the sheet, with slope at most `profile_slope_limit`,
and has slope `dimple_slope` across it, has total slope at most their sum.
The sandwich then gives the lower bound with that total.

## What it explains

The squiggly line theorem said that being close to the data has a price,
and the price is slope. That sounded as if a function near its data must
be a badly behaved one.

The dimpled picture shows where the price can be paid: off the sheet. A
function can be gentle everywhere real data lives and steep where real
data never goes. It then passes within a hair of every data point in the
nearest sense, and that is what having adversarial examples means. For a
large slope across the sheet, the two bounds agree up to a constant, so
the adversarial distance is the vertical error divided by that slope.

**Measured**, for 60 data points at seven slopes: the nearest distance (found by a search that does not use the bounds)
falls between the two bounds, which are from the formula. The vertical error
is drawn as 1 because the axis is divided by it.

![Nearest distance divided by the vertical error against the slope across the sheet, as the median and range over 60 points, between the upper and lower bounds, which come close together at large slopes](distance-against-slope.png)

Two functions can agree on every real input, have the same loss on every
data set, and differ without limit in how fragile they are. This also
answers an old question of the project: why should the nearest distance
matter if the loss cannot see it? Because it is the distance to the
nearest adversarial example.

## How this meets the squiggly line

It uses slope and nearness, from the chapters [Slope](../../the-squiggly-line-theorem/slope/README.md) and [Nearness](../../the-squiggly-line-theorem/nearness/README.md). The sandwich of the chapter [Slope](../../the-squiggly-line-theorem/slope/README.md) gives the lower bound. The two distances of the chapter [Two distances](../../the-squiggly-line-theorem/two-distances/README.md) are the whole
story: the loss counts the vertical one, and the step off the sheet is the
nearest one. That the loss is blind to the slope across the sheet is the
point of the chapter [What the loss cannot see](../../the-squiggly-line-theorem/the-blind-loss/README.md).

## The four claims on this page

The four claims of [the theorem for sines](../../the-squiggly-line-theorem/the-sine/README.md) are the distance is squeezed, the average nearest distance vanishes,
the loss is flat, and a small warp fits any target. Here is what this page says about each for the dimpled function, with the slope across the sheet as the dial,
and about the other columns of the [table of variants](../../the-squiggly-line-theorem/the-sine/README.md#variants). The strongest status is
**proved** (in Lean), then **measured**, **argued** (a reason in words, not yet a Lean theorem), **open**, and **refuted**
(measured, and the prediction failed). **n/a** means the question cannot be asked of this model.

| Claim | Status | Why |
|---|---|---|
| Squeezed | proved | at a real data point the nearest distance is between the vertical error over `√(1 + (total slope limit)²)` and the vertical error over the slope across the sheet (`nearest_distance_of_dimpled_model_is_between_two_bounds`, [the statement](#the-statement)). |
| Vanishes | proved | the same theorem: at every data point the nearest distance is at most the vertical error over the slope, so its average goes to zero as the slope grows. **Measured**: the median falls from 0.2784 at slope 1 to 0.00791 at slope 100 ([Run it yourself](#run-it-yourself)). |
| Flat | proved | `loss_on_the_manifold_does_not_see_the_dimple_slope`: on real data every loss is the same at every slope. This is more than the claim asks. The loss is the same at each data point, not only on average. |
| Warp | proved | `any_label_is_one_step_off_the_manifold` and `length_of_dimple_step_equals_error_over_slope`: a step of length error over slope, straight off the sheet, makes the function give any label. The step does not move along the sheet (`dimple_does_not_move_along_the_manifold`). |
| Learns faster | open | nothing is trained here. The page says only that the loss leaves the slope free ([What is not shown](#what-is-not-shown)). |
| Double descent | open | nothing is fitted, and no test error is computed. |
| Robustness | proved | this is the subject of the page. A step off the sheet of length error over slope changes the output to any label (`any_label_is_one_step_off_the_manifold`), and no point of the curve is nearer to the data point than the error over `√(1 + (total slope limit)²)` (`nearest_distance_of_dimpled_model_is_between_two_bounds`). So a steep slope across the sheet means a short adversarial step. **Measured**: the nearest distance is 35.2 times smaller at slope 100 than at slope 1, with the same loss. |
| Spectral bias | open | nothing is trained, so there is no order of learning to ask about yet. |
| Benign overfitting | open | nothing is fitted to noisy labels here. |
| Depth separation | n/a | the model has no layers. It is a profile plus the slope times the height. The question is asked of [folds](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page), a stack of ReLU layers. |
| Skip and norm | n/a | no layers, so no skips and no normalisation. The question is asked of [folds](../../connection-to-the-wind-tunnel/folds/README.md#the-four-claims-on-this-page), a stack of ReLU layers. |
| Weight decay | proved | on real data weight decay is the only force on the slope across the sheet: each step multiplies it by `1 − learning_rate × decay`, and the adversarial step grows by the inverse factor (`weight_decay_lengthens_the_adversarial_step_by_the_inverse_factor`, on the page [The dimpled manifold: what training does to the slope off the data](../dimpled-manifold-under-training/README.md)). |
| Flat minima | open | not studied here. The loss on real data is the same at every slope, but the page does not ask what a flat minimum says about the fit. |
| Pruning | open | nothing is trained or pruned. |
| Forgetting | open | there is one task, and nothing is trained. |
| Edge of stability | open | no gradient step is taken, so no step size is studied. |
| Same kernel | open | the page does not write the model with a kernel. |

## Run it yourself

[`the_dimpled_manifold.ipynb`](the_dimpled_manifold.ipynb)
uses the dimpled function of the theorems, with the profile
`sin(3 position) + 0.5 sin(position)` (slope limit 3.5), and distances taken
as in the Lean file: the larger of the position gap and the height gap, then
Pythagoras with the label gap. The nearest distance is found by a numerical
search that does not use the bounds, so the checks of it are **measured**.
The random points have fixed seeds (one run of each).
All 420 pairs of 60 data points and 7 slopes lie between the two bounds.
The median vertical error is 0.8013. The median nearest distance is 0.2784 at
slope 1 and 0.00791 at slope 100, which is 35.2 times smaller with the same
loss. At slope 100, nearest distance times slope over vertical error is between
0.9661 and 0.9984; the lower bound allows 0.9661. The smallest value is at
position −0.0051, where the profile has slope 3.4996, almost its limit, so the
lower bound is nearly reached. As a control, understating the profile's slope
limit as 0 puts the nearest distance below the claimed lower bound in all 420
pairs. Putting the same points at height 0.1 changes the squared loss from
48.40 at slope 0.5 to 6018.34 at slope 100. The function at the step reaches
the label to within `8.9e-16` at 1000 random points, and a step of 90 percent
of the length misses by 10 percent of the error (by construction, since the
function is linear in the height).

Some things the notebook prints are **by construction, cannot fail**, and are
not evidence: that the loss at height 0 is the same at every slope (squared
total 48.399008), and that the step moves only in height and has length error
over slope. The step heights in the first figure are **from the formula**.
These are checks of one profile, not proofs. The Lean theorems cover any
Lipschitz profile.

```
jupyter nbconvert --to notebook --execute --inplace book/connection-to-generalisation-and-robustness/the-dimpled-manifold/the_dimpled_manifold.ipynb
```

## What is not shown

- **That training produces dimples.** The model says training first
  pulls the boundary onto the sheet and then dimples it. The page
  [The dimpled manifold: what training does to the slope off the data](../dimpled-manifold-under-training/README.md)
  proves what training does to the slope across the sheet: plain training
  on real data does not move it, weight decay shrinks it, and noise off the
  sheet or an adversary charges it. That a boundary is first pulled onto
  the sheet is still **open**.
- **Curved sheets.** The model here has a flat sheet and one direction off
  it. The same statements are **proved** for any sheet with a foot, a
  height and a way to place an input, and a sphere is one, on that page.
  Sheets with sharp bends are **argued** only.
- **Why the slope ends up large.** With two layers the slope across grows
  by exactly the factor by which the outer weight grows (**proved** on
  that page). Why the outer weights grow is **open**.

## Check yourself

1. The function along the sheet has value 4 at a data point, the label is
   10, and the slope across the sheet is 3. How far off the sheet must you
   step to make the function give 10?
2. Two functions have the same `profile` and different slopes across the
   sheet. Does their loss on real data differ?
3. The slope across the sheet is 10, the slope along it is at most 1, and
   the vertical error is 3. Between what two numbers is the nearest
   distance?

**Answers.** (1) `(10 − 4) / 3 = 2` units of height off the sheet, on the input axis, from `any_label_is_one_step_off_the_manifold` and
`length_of_dimple_step_equals_error_over_slope`. (2) No, from `loss_on_the_manifold_does_not_see_the_dimple_slope`.
(3) The total slope limit is 11, so the lower bound is `3 / √(1 + 11²)`,
which is `3 / √122`, about 0.27. The upper bound is `3 / 10 = 0.3`. Both are
distances in the plane of inputs and labels. That
is `nearest_distance_of_dimpled_model_is_between_two_bounds`.

## Our contributions

The model and its picture are known; the chapter adds a tie to the nearest distance of this book and proofs in Lean.

- **New link.** The adversarial step straight off the data sheet, read through the squiggly line: at
  a data point the nearest distance to the curve lies between the vertical error over
  `√(1 + (total slope limit)²)` and the vertical error over the slope across the sheet. **proved**.
- **New proof in Lean.** The loss on the sheet does not depend on the slope across it, and a step of
  length error over slope gives any label; the proofs checked by Lean
  (`loss_on_the_manifold_does_not_see_the_dimple_slope`,
  `any_label_is_one_step_off_the_manifold`) were written for this book. **proved**.
- **Known.** Adversarial examples and the dimpled manifold model (Shamir, Melamed and BenShmuel
  2021).

## Bibliography

- [@shamir2021dimpled]

Previous: [Pruning and forgetting](../pruning-and-forgetting/README.md) · Next: [Ensembles and the ideal denoiser](../../connection-to-ensembles-and-diffusion/ensembles-and-the-denoiser/README.md)
