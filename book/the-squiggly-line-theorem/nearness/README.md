# Nearness

**In the repository:**
[`Oscillation.lean`](Oscillation.lean),
[`Coverage.lean`](Coverage.lean).
**You need:** the chapters [Two distances](../two-distances/README.md) to [Slope](../slope/README.md).

The words reach, nearest distance and slope are drawn one diagram each in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

> **Why it matters.** "Squigglier curves start closer" is only a picture until "squiggly" is a number. The reach is that number, and with it the first claim of the conjecture can be proved.
>
> **Where it fits.** The Geometry claim: a squigglier curve is closer to its data. It is the other half of the chapter [Slope](../slope/README.md), which says what that closeness forces in slope.

## The idea

"Squiggly" is a picture. A proof needs a number. The number used here is
how far you have to walk sideways before the curve has passed every
height.

Say a model **covers** a range of labels **within `reach`** when this
holds: stand at any input, name any label in the range, and some input no
further than `reach` away is sent exactly to that label.

**An example.** The curve `sin(x)` goes through every height between −1
and 1 once on the way up and once on the way down, and it repeats every
`2π`. Stand anywhere. The inputs within `π` of you make up one full
wave, so every height in the band is hit. So `sin(x)` covers the band
from −1 to 1 within `π`. Here −1 and 1 are heights on the output axis, and
`π` and `2π` are distances on the input axis.

Now take `sin(8x)`. Its waves are eight times narrower, so it covers the
same band within `π / 8`, about 0.39. A squigglier curve has a smaller
reach. That is the definition doing its job.

A flat line covers only its own height. A straight sloping line covers
every label, but only with a reach as large as the labels are far away.

![Two sines, sin(x) above and sin(8x) below, with the label 0.55 marked as a dashed line. From a black input, the shaded window reaches the reach to the left and the reach to the right, so it is twice as wide as the reach, and it always holds an input that hits the label. The blue arrow runs from the black input to the nearest such input, the nearest hit. The reach is eight times smaller for the second curve.](covers-within-reach.png)

## The definition

```lean
def COVERS_WITHIN
    (model : Model Inputs)
    (reach : ℝ)
    (label_range : Set ℝ) : Prop :=
  ∀ input, ∀ label ∈ label_range, ∃ other_input,
    let is_near        := dist input other_input ≤ reach
    let hits_the_label := model other_input = label
    is_near ∧ hits_the_label
```

Read aloud: *for every input and every label in the range, there is
another input that is near, and where the model hits the label.* The
smallest reach that works is called the **oscillation scale** of the
model.

## Three things that follow

**1. The curve is near the data.** If the model covers the labels within
`reach`, the nearest distance at every data point is at most `reach`.

```lean
theorem nearest_distance_is_at_most_reach
    (model_covers : COVERS_WITHIN model reach label_range)
    (data_point : DataPoint Inputs)
    (label_in_range : GET_LABEL data_point ∈ label_range) :
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    nearest_distance ≤ reach := by
```

Why: stand at the data point's input and name its label. Covering gives
an input within `reach` where the model is exactly at that label. That
point of the curve is at the same height as the data point and at most
`reach` to the side.

![Diagram of fact 1, a schematic. The curve sin(x), a shaded label range from minus 1 to 1, and a data point at input 2 with label 0.5. A window of reach π, about 3.14, is drawn round the input. A green segment of length 0.618 runs sideways to the nearest input where the model says 0.5; the blue nearest distance 0.367 and the orange vertical error 0.409 are both drawn too. The title reads nearest distance 0.367 is at most 0.618, which is at most π.](../two-distances/diagram-reach-step.png)

*Diagram of the step above, drawn by `book/the-squiggly-line-theorem/two-distances/diagrams.ipynb`;
it is a schematic. Look at the green segment: it is the sideways move to a
point of the curve at the label's own height, and it lies inside the window of
width `reach`. The blue segment, the nearest distance, cannot be longer than
the green one.*

**2. A small shift of the inputs fits anything.** Take any target
function whose values stay in the range. Then there is a way to move each
input by at most `reach` so that the model, read at the moved input,
equals the target.

```lean
theorem covering_model_fits_any_target_after_a_small_warp
    (model_covers : COVERS_WITHIN model reach label_range)
    (target : Model Inputs)
    (target_in_range : ∀ input, target input ∈ label_range) :
    ∃ warp : WarpOver Inputs,
      let moves_each_input_a_little :=
        ∀ input, dist input (warp input) ≤ reach
      let hits_the_target :=
        ∀ input, model (warp input) = target input
      moves_each_input_a_little ∧ hits_the_target := by
```

Why: at each input, name the label the target wants there. Covering hands
back a nearby input that hits it. The `warp` sends each input to the one
it was handed.

This is the honest form of "the squiggly curve is close to the data". It
is close in the sense that a small move of the inputs makes it exact. It
is a distance to move.

**A common misunderstanding.** The warp looks like a soft prompt: a
learned input that steers a frozen model. It is not one. The warp gives
each input its own move. A soft prompt is one extra input, shared by
every question. One shift shared by all the inputs fits the target only
when the target is the model itself, shifted. What the warp does have is
the shape of an adversarial example: a small move of one input that
changes the answer at that input. **argued**

![The curve 0.8 sin(8x) in light purple and a target in black. For each of seventeen inputs, an arrow runs sideways to the input where the model equals the target there. No arrow is longer than pi over 8.](the-warp.png)

**3. The slope tax.** Put the chapter [Slope](../slope/README.md) after fact 1:

```
vertical_error ≤ √(1 + slope_limit²) × reach
```

This is `vertical_error_is_at_most_stretch_times_reach`. A model with a
small reach whose vertical error is not small has to be steep.

## What is not shown

- **That the warp is nice.** The theorem gives some way to move the
  inputs. It does not say the moved inputs vary smoothly. What stands in
  the way: the proof picks, at each input on its own, one input that hits
  the label, and nothing ties the picks together. The stronger statement is
  also false in general. For the model `sin(x)` and the target that is 0.5
  everywhere, the inputs that hit are separate points, so a warp that varies
  continuously stays at one of them, and it then moves far inputs further
  than any fixed reach (**argued**).
- **That training finds it.** Whether gradient descent discovers this
  shift is an open question. What stands in the way: no theorem on this
  page speaks of gradient descent, and the warp is one move for each input,
  not a set of weights. There is nothing to train until a family of warps
  with parameters is chosen, and by the example above a family that is
  continuous in the input cannot always be exact (**open**).

## A side road: the tube identity

[`Coverage.lean`](Coverage.lean) proves a
fact about any set, such as a curve. Put a tube of some radius round the
set. The average distance from a random point to the set equals the
share of points the tube has not reached yet, added up over all radii. So
"closer on average" and "covers more at every radius" are the same
statement. Nothing later depends on it.

![Bars before and after the warp, for sines of frequency 2, 8 and 20. Left: the gap between model and target is 0.36 to 0.57 before the warp and 2e-15 to 2e-14 after it. Right: the largest move of an input stays below the bound of pi over the frequency.](before-and-after-warp.png)

## Run it yourself

[`nearness.ipynb`](nearness.ipynb) computes the
reach of a sine exactly, because the inputs that hit a label are known in
closed form. The measured reach of `sin(x)`, `sin(8x)` and `sin(20x)` is
3.1416, 0.3927 and 0.1571: exactly `π` over the frequency. The warp
moves every input by at most `π` over the frequency and makes the model
equal the target to within `2e-14`. The slope tax says the vertical error is
at most `√(1 + slope_limit²)` times the nearest distance. In 90 random data
points on sines it reached 0.997 of that, measured without using the point
straight above or below the data point as a sample, so the check could have
failed. The version with `reach` in place of the nearest distance is weaker:
the vertical error went up to 0.55 of `√(1 + slope_limit²) × reach`, but for
a sine that room is built in, so it is a consequence and not evidence. These are checks of the sine case by
measurement. The Lean theorems cover any model that covers its labels.

## Check yourself

1. What reach does `sin(20x)` need to cover the band from −1 to 1?
2. A model covers the labels within 0.01 and never has slope above 2. How
   large can its vertical error be at a data point with a label in range?
3. The model is the constant 0. Which label ranges does it cover?

**Answers.** (1) `π / 20`, about 0.16, a distance on the input axis. (2) The
reach 0.01 is a distance on the input axis and the slope 2 is output per unit
of input, taken here as plain numbers: the error, a height on the output
axis, is at most `√5 × 0.01`, about 0.022. (3) Only the range holding the
single label 0.

**Where it comes from** (recollected): the mean of a non-negative quantity as the mass above each level, added over all levels, is the layer cake representation [@lieb2001analysis].

## Our contributions

No new result: the reach is close to the covering radius, and the facts that follow from it are
short.

- **New proof in Lean.** The mean distance from a random point to a set equals the uncovered
  mass added up over all radii; the proof checked by Lean
  (`mean_distance_equals_uncovered_mass_over_all_radii`) was written for this book. **proved**.
- **Known.** The idea of a covering radius or fill distance, applied to the inputs at which a
  model gives a wanted label.
- **Known.** The layer-cake formula for the mean of a non-negative quantity, which is what the
  tube identity is.

## Bibliography

- [@lieb2001analysis]

Previous: [Slope](../slope/README.md) · Next: [What the loss cannot see](../the-blind-loss/README.md)
