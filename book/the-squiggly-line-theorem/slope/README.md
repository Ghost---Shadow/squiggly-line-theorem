# 3. Slope

**In the repository:**
[`Sandwich.lean`](Sandwich.lean).
**You need:** chapters 1 and 2.

## The idea

Chapter 1 had two distances, and an example where they differed: the line
`y = 3x` had vertical error 1 at the point `(0, 1)` and nearest distance
0.32. The line could pass that close only because it is steep.

This chapter makes that exact. If a model's slope is never more than
`slope_limit`, then at every data point

```
vertical_error / √(1 + slope_limit²)  ≤  nearest_distance  ≤  vertical_error
```

This is the **slope sandwich**. The right side says the curve is never
further than straight up or down. The left side says how much closer it
can be, and the answer depends on the slope and on nothing else.

**Check the example.** The line `y = 3x` has slope 3, and `√(1 + 3²)` is
`√10`, about 3.16. The sandwich says the nearest distance is at least
`1 / 3.16 = 0.32`. It is exactly that. A straight line is the case where
the left side is as tight as it can be.

**What it means.** Suppose a curve passes 100 times closer to its data
than its vertical error. Then `√(1 + slope_limit²)` is at least 100, so
the slope reaches about 100 somewhere. A curve buys nearness with slope.
There is no other currency.

**Is there a price?** Yes, and it is paid at the points you cannot see.

Take two training points, `(0, 0)` and `(1, 0)`, and a model that passes
through both, so its error on the training data is 0.

- If its slope is never more than 1, then at `x = 0.5` it is at most 0.5 high.
  It climbs at most 1 for each step of `x`, and it has 0.5 of `x` to climb.
- If its slope may reach 10, it can be 5 high at `x = 0.5`.

![Two training points at (0, 0) and (1, 0). Between them, a narrow region for slope limit 1, reaching 0.5 at the middle, and a wide region for slope limit 10, reaching 5.](slope-trade-tent.png)

The training loss cannot tell these two models apart, because both have error
0 at both points. The difference only shows between the points. In general, at
an input a distance `gap` from a data point, the model is off by at most its
error at that point plus `slope_limit × gap`. This follows from the definition
of `LipschitzWith` below. A bigger slope limit allows a bigger miss between the
points.

Two things this does not say. It is a limit, not a prediction: the model with
slope 10 may still be right between the points. And the slope is sometimes
needed: if the true curve really is steep or wavy, a model with a small slope
limit cannot follow it, and misses both at the points it saw and at the points
it did not. Slope that the true curve does not need is room for a dent
between the points (the dimple of chapter 16).

**Measured.** The same trade on noisy data. The target is `sin(6x)`, whose slope
reaches 6, with noise of size 0.3 on every label. For each slope limit, take the
curve with the smallest training error whose slope stays under the limit. The
graph shows the average of 20 random draws of 25 training points.

![Training error falls from 0.66 to 0.002 as the slope limit grows from 0.5 to 60. Validation error falls to 0.34 at a limit near 5 and then rises slowly to 0.39. The cap between the points, from the formula, rises steeply.](slope-trade.png)

- The training error (blue) only goes down as the slope limit goes up. That is
  what slope buys: nearness to the points the model sees.
- The validation error (orange) goes down until the limit is about the slope of
  the target, near 5 to 6, and then goes back up, from 0.34 to 0.39. That is the
  price in practice: with more slope than the target needs, the curve spends it
  on the noise in the labels.
- The cap between the points (green, from the formula) grows in proportion to the
  slope limit. The measured validation error rises far less than the cap allows.
  The cap is the worst case, and this curve does not reach it.

![Left: a curve with slope at most the slope limit stays inside a shaded wedge, so the nearest point cannot be closer than the wedge allows. Right: 720 measured points of nearest distance over vertical error, all between the lower bound and 1.](slope-sandwich.png)

## The statement

The right side of the sandwich is the theorem you read in chapter 2. This
is the left side.

```lean
/-- The vertical error is at most `√(1 + slope_limit²)` times the distance to
the line. -/
theorem vertical_error_is_at_most_stretch_times_nearest_distance
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (data_point : DataPoint Inputs) :
    let vertical_error   := GET_VERTICAL_ERROR model data_point
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let stretch          := √(1 + (slope_limit : ℝ) ^ 2)  -- Pythagoras: 1 across, slope_limit up
    vertical_error ≤ stretch * nearest_distance := by
```

`LipschitzWith slope_limit model` is how Lean says "the model's slope is
never more than `slope_limit`": two outputs differ by at most
`slope_limit` times the distance between their inputs. Chapter 2 explains
this line and the bracketed `Inputs` line above it. The claim is the
left side of the sandwich with the square root moved across.

## Why it is true

**The right side.** The point of the curve directly above or below the
data point is one point of the curve. The nearest point is no further
than that one.

**The left side.** Pick any point of the curve. Say it is `across` to the
side of the data point and `up` above or below it. To go from the data
point straight to the curve, you can go to that point and then follow the
curve back to where you started sideways. Following the curve back over
a distance `across` changes its height by at most `slope_limit × across`.
So

```
vertical_error ≤ up + slope_limit × across
```

The right side is largest, for a fixed distance `√(across² + up²)`, when
the step `(across, up)` points along `(slope_limit, 1)`. That is the
Cauchy–Schwarz inequality, and it gives

```
up + slope_limit × across ≤ √(1 + slope_limit²) × √(across² + up²)
```

This holds for every point of the curve, so it holds for the nearest one.

![Diagram of the two steps of the left side of the sandwich, drawn for the line y = 3x and the data point (0, 1); a schematic. On the left, the vertical error 1 is split into up 0.1 plus slope_limit times across, 3 times 0.3 equals 0.9, with the nearest distance 0.32 shown as the blue segment. On the right, the three steps written with these numbers: 1 is at most 0.1 plus 0.9, which is at most 3.162 times 0.3162, which is 1.](../two-distances/diagram-slope-triangle.png)

*Diagram of the two steps above, drawn from the numbers of the example of
this chapter by `book/the-squiggly-line-theorem/two-distances/diagrams_ch01_to_08.ipynb`; it is a schematic.
Look at the green path from the curve's point back to the foot of the vertical
error: its height 0.9, plus the short black step `up` of 0.1, adds up to the
whole vertical error, 1. Here the two sides of the last inequality are equal,
because a straight line leaves no room.*

In the Lean proof these are the `calc` chain at the end of the file and
the small lemma `cauchy_schwarz_in_the_plane` just above it.

## Where it goes next

This is the most reused theorem in the repository. Eight other files call
it. Every time a later chapter says "that takes slope", this sandwich is
the reason.

## Run it yourself

[`ch03_slope_sandwich.ipynb`](ch03_slope_sandwich.ipynb)
measures the sandwich in PyTorch. For straight lines the left side is an
equality, and the measured gap from it is at most `4e-16`. For 720 trials on 12 random
sine models of 1, 3, 10 and 30 terms (the slope limit is the sum of
frequency times the size of the amplitude) and 60 random data points each, both
sides held every time. The upper side is measured without using the point
straight above or below the data point as a sample, so it could have
failed. The picture above is drawn from those 720 points.
The nearest distance is measured on a fine polyline, so the check allows
a slack of `3e-4`. This is a measurement. The Lean proof is the proof.

The same notebook measures the trade of the section "Is there a price?": 20 draws of 25
noisy training points, curves with the smallest training error under 22 slope limits from
0.5 to 60. The training error never rose with the limit in any draw (a check that could
fail). Its mean fell from 0.662 to 0.002. The mean validation error had its minimum, 0.337,
at limit 4.9, and was 0.391 at limit 60, which is above the minimum by the 10% the notebook
asked for before the run. The cap in the graph is from the formula, not measured. Run it
with `jupyter nbconvert --to notebook --execute --inplace book/the-squiggly-line-theorem/slope/ch03_slope_sandwich.ipynb`.

## Check yourself

1. A model has slope limit 0. What does the sandwich say?
2. A model has slope at most 1 and vertical error 1 at a data point. How
   close can the curve pass?
3. Near a data point the vertical error is 0.5 and the nearest distance
   is 0.005. What can you say about the slope?

**Answers.** (1) `√(1 + 0) = 1`, so the two distances are equal. A flat
line is nearest straight up or down. (2) No closer than `1 / √2`, about
0.71. (3) `√(1 + slope_limit²)` is at least 100, so the slope reaches at
least 99.99 somewhere.

Previous: [1. Two distances](../two-distances/README.md) · Next: [4. Nearness](../nearness/README.md)
