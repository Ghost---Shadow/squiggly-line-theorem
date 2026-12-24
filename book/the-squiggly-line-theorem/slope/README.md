# Slope

**Proofs:** [`Sandwich.lean`](Sandwich.lean), [`SqueezeRobustness.lean`](../any-function/SqueezeRobustness.lean), [`LabelNoiseScores.lean`](../../connection-to-double-descent/double-descent/LabelNoiseScores.lean).
**Experiments:** [`slope_sandwich.ipynb`](slope_sandwich.ipynb), with the predictions written before the runs in [`PREDICTIONS-slope.md`](PREDICTIONS-slope.md), [`PREDICTIONS-slope-followup.md`](PREDICTIONS-slope-followup.md) and [`PREDICTIONS-slope-followup-2.md`](PREDICTIONS-slope-followup-2.md).
**In the repository:** the files above are in the folder of this page and its neighbours.

> A model draws a curve. A data point can be far from that curve straight
> up or down, and still close to it sideways. That only happens if the
> curve is steep. This page proves how much steepness it takes: the
> vertical error is at most `√(1 + slope_limit²)` times the nearest
> distance. The same steepness can let a small change of the input change
> the answer. And a curve that is not allowed to be steep cannot fit two
> close inputs with very different labels.
>
> All of that is **proved** in Lean. What small trained networks do is only
> **measured**, on one seed, and three of the written predictions **failed**.

> **Why it matters.** It turns "closer" into a requirement. A curve that passes only as far away as its vertical error, the furthest it can be, can be flat: a flat line does that. A curve that passes 100 times closer than its vertical error must be steep somewhere, with a slope of about 100. So nearness can never be read alone. The slope always comes with it.
>
> **Where it fits.** The chapter [Nearness](../nearness/README.md) shows that a squiggly curve is close. This chapter says what being that close forces. The chapter [The theorem for sines](../the-sine/README.md) puts the two together.

**How to read this page.** Sections 1 and 2 give the idea and an example
you can do with a pencil. Sections 3 to 8 are one theorem each: plain
words, the Lean statement, why it is true, and a measured picture. Section
9 tries the ideas on small trained networks. Section 10 says what to do
with it. Read a theorem's plain words first. Read its Lean statement only
if you want the exact conditions.

**Prerequisites.** Pythagoras' theorem, and the chapters
[Two distances](../two-distances/README.md) and
[How to read a proof here](../../reading-the-proofs/reading-a-proof/README.md).
The words nearest distance, vertical error, slope and reach are drawn in
[Preliminaries: the words, with pictures](../../front-and-back-matter/preliminaries/README.md).

**Markers.** Each claim is marked **proved** (a Lean theorem, named),
**measured** (from the notebook), **argued** (a reason in words),
**recollected** (from the literature, not checked here) or **open**.

## 1. The idea

Think of the model's answer as a curve on paper. Across the page is the
input. Up the page is the answer. A data point is a dot: an input and the
right answer, called the **label**.

There are two ways to measure how far the dot is from the curve.

- The **vertical error**: straight up or down from the dot to the curve.
  This is how wrong the model is at that input.
- The **nearest distance**: to the closest point of the curve, in any
  direction.

The **slope** of a curve is how fast it climbs: how much the answer
changes for a change of 1 in the input. A **slope limit** is a number the
slope never goes above, up or down.

If the curve is flat, the closest point is straight up or down, and the
two distances are equal. If the curve is steep, you can step a little
sideways and find the curve right there. So a steep curve can be near a dot
that it gets badly wrong.

The page makes this exact. At every data point,

```
vertical_error / √(1 + slope_limit²)  ≤  nearest_distance  ≤  vertical_error
```

This is the **slope sandwich**. The number `√(1 + slope_limit²)` is called
the **stretch** here: it is the length of a step that goes 1 across and
`slope_limit` up.

## 2. An example you can do by hand

Take the line `answer = 3 × input`. Its slope is 3: the answer rises 3 for
every 1 of input. Take the dot with input 0 and label 1. Input and answer are
plain numbers here, with no physical unit. A length across is on the input
axis, a height up or down is on the output axis, and a slanted distance mixes
the two, counting 1 of input as long as 1 of answer.

- At input 0 the line says 0. The vertical error is 1, a height.
- The closest point of the line has input 0.3 and answer 0.9. From the dot
  that is 0.3 across (input) and 0.1 down (answer). By Pythagoras the slanted
  distance is `√(0.09 + 0.01) = √0.1`, about 0.316.
- The stretch is `√(1 + 9) = √10`, about 3.162, a ratio of two lengths with
  no unit. And `1 / 3.162 = 0.316`.

So the left side of the sandwich is met exactly. For a straight line it
always is (**proved**, Section 5:
`for_a_straight_line_the_nearest_distance_is_the_vertical_error_over_the_stretch`).

![A schematic diagram drawn by the notebook from the numbers of this example: the line y = 3 times input and the dot at (0, 1). Left panel: the orange vertical error of length 1 and the blue nearest distance of length 0.316. Right panel: the same, with the way from the dot to the point straight below it split into a short grey step up of 0.1 and a long green climb along the line of 0.9, which is 3 times the step across of 0.3.](stretch-diagram.png)

*Diagram drawn by the section "Diagrams" of the notebook from the numbers of
this example. Look at the right panel: the whole vertical error, 1, is the
grey 0.1 plus the green 0.9.*

**Now read it backwards.** Suppose a curve passes 100 times closer to a dot
than its vertical error. Then the stretch is at least 100, so the slope
limit is at least `√9999`, about 99.995 (**argued** from the theorem of
Section 3; this backwards form is not stated as its own Lean theorem). A
curve can be much nearer to a dot than its vertical error only if it is
steep somewhere.

## 3. The left side: how much closer a slope lets you be

**In plain words.** If the curve is never steeper than `slope_limit`, then
the vertical error is at most the stretch times the nearest distance. So
the nearest distance cannot be much smaller than the error unless the
slope is large.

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

*Read aloud:* a model with a slope limit is wrong, straight up or down, by
at most the stretch times its nearest distance.

`LipschitzWith slope_limit model` is how Lean says "the model's slope is
never more than `slope_limit`": two answers differ by at most
`slope_limit` times the distance between their inputs. A slope limit of
this kind is called a **Lipschitz constant**.

**Why it is true.** Pick any point of the curve. Say it is `across` to the
side of the dot and `up` above or below it. To get from the dot to the
curve at the dot's own input, go to that point and then follow the curve
back. Following the curve back over a distance `across` changes its height
by at most `slope_limit × across`. So

```
vertical_error ≤ up + slope_limit × across
```

For a step of a given length `√(across² + up²)`, the right side is largest
when the step points along `(slope_limit, 1)`. That is the Cauchy–Schwarz
inequality, and it gives

```
up + slope_limit × across ≤ √(1 + slope_limit²) × √(across² + up²)
```

This holds for every point of the curve, so it holds for the nearest one.
In the Lean file these are the last chain of steps and the small lemma
`cauchy_schwarz_in_the_plane`.

![Nearest distance divided by vertical error against the slope limit, both on log axes, for 720 trials on random sine models. All blue dots lie between the green floor one over the root of one plus the limit squared and 1. Orange crosses, from a jump wrongly claimed to have limit 10, include points far below the floor.](slope-sandwich.png)

**Measured** (one seed, 720 trials on 12 random sine models of 1, 3, 10 and
30 terms; the floor held in every trial, with a slack of `3e-4` for
sampling the curve). Three controls broke it, as they should. With the
limit set to 0 it failed in 715 of the 720 trials. With half the true limit
on steep lines it failed at all 80 points. A jump from 0 to 1 has no slope
limit, and with a claimed limit of 10 it failed at 2 of 302 points, the two
placed right beside the jump.

For a sum of sines the slope limit is the sum of frequency times size of
amplitude, and the floor with that limit is **proved**
(`nearest_distance_of_a_sine_model_is_at_least_the_slope_bound`).

**Key takeaway.** To be many times nearer than you are right, you must be
about that many times steep.

## 4. The right side: never further than straight up

**In plain words.** The nearest distance is never more than the vertical
error. This needs no slope limit. It holds for any model.

```lean
/-- The line is never further away than the vertical error. -/
theorem nearest_distance_is_at_most_vertical_distance
    (model : Model Inputs)
    (data_point : DataPoint Inputs) :
    let nearest_distance := GET_NEAREST_DISTANCE model data_point
    let vertical_error   := GET_VERTICAL_ERROR model data_point  -- straight up or down is one way to reach the line
    nearest_distance ≤ vertical_error := by
```

*Read aloud:* the closest point of the curve is at least as close as the
point straight above or below.

**Why it is true.** The point straight above or below the dot is on the
curve. The closest point can be no further than that one.

![Nearest distance against vertical error on log axes. All blue dots from sine models and all purple crosses from a jump lie on or under the green diagonal; one cross lies far under it.](nearest-under-vertical.png)

**Measured** (one seed; 720 sine trials, where the point straight above or
below was left out of the samples so that the check could fail, and 302
points beside a jump): no point was above the diagonal. The smallest margin
was `3.21e-05` for the sines and exactly 0 for the jump. The control, the
reversed claim "vertical is at most nearest", broke in 715 of 720 trials.
The one cross far below the diagonal is a dot beside the jump: nearly on
the curve sideways, wrong by 1 straight down.

**Key takeaway.** Training on the vertical error also pushes down the
nearest distance. The reverse does not hold.

## 5. A straight line reaches the floor

**In plain words.** For a straight line the nearest distance is exactly the
vertical error divided by `√(1 + slope²)`. So the floor of Section 3 is
reached, and its constant cannot be made smaller.

**Rests on 2 theorems of the repository:** `vertical_error_is_at_most_stretch_times_nearest_distance`, `distance_between_data_points_is_by_pythagoras`.

```lean
/-- **For a straight line the nearest distance is the vertical error over
`√(1 + slope²)`.** -/
theorem for_a_straight_line_the_nearest_distance_is_the_vertical_error_over_the_stretch
    (slope intercept : ℝ)
    (data_point : DataPoint ℝ) :
    let line : Model ℝ   := fun input => slope * input + intercept
    let vertical_error   := GET_VERTICAL_ERROR line data_point
    let nearest_distance := GET_NEAREST_DISTANCE line data_point
    let stretch          := √(1 + slope ^ 2)  -- Pythagoras: 1 across, slope up
    nearest_distance = vertical_error / stretch := by
```

*Read aloud:* from any dot to a straight line, the shortest way is the
vertical error divided by the stretch.

**Why it is true.** Two halves. The line is never steeper than the size of
its slope, so Section 3 says the nearest distance is at least the vertical
error over the stretch. For the other half, find one point of the line that
close. Call the label minus the line's answer `error`. The point at the input
`input + slope × error / (1 + slope²)` is the **foot of the perpendicular**:
the way from the dot to it meets the line at a right angle. By Pythagoras its
distance is exactly the vertical error over the stretch.

![Left, a schematic: a line of slope 2, the dot at (0, 1), the orange vertical error straight down, the blue way at a right angle to the foot, and a small right triangle on the line with sides 1 and slope. Right: the nearest distance found by search against the vertical error over the root of one plus slope squared, on log axes. Blue dots of 500 random straight lines lie on the green diagonal; orange crosses of a sine lie above it.](straight-line-reaches-the-floor.png)

**Measured** (one seed, CPU; this section of the notebook was run on its own,
with its prediction in
[`PREDICTIONS-slope-followup-2.md`](PREDICTIONS-slope-followup-2.md)). The
nearest distance was found by searching points of the curve, without the
formula. On 500 random lines with slopes from −10 to 10 it matched the
formula to a relative `2.7e-14`. Two controls: with half the slope in the
formula it was off by more than 1 per cent in 493 of 500 cases. A sine,
`sin(3 × input)`, stayed between `vertical / √10` and the vertical error in
all 500 cases, and more than 1 per cent above `vertical / √10` in 489.

**Key takeaway.** No better constant than `√(1 + slope_limit²)` exists:
straight lines use all of it.

## 6. What it says about robustness

A slope that brings the curve near every label also makes the model easy
to fool. A model with a slope limit changes its answer by at most the limit
times the change of the input. So a steeper model **may** be moved to
another answer by a smaller change. Changes of an input, too small to
matter to a person, that change a network's answer are called
**adversarial examples** (**recollected** [@szegedy2014intriguing; @goodfellow2015explaining]).

"May" is the right word. A slope limit is only a ceiling. For one kind of
change to a model the trade is exact. **Squeeze** the model: give it
`squeeze_factor × input` in place of `input`. The curve is pressed sideways.

**In plain words.** The smallest change of the input that makes the squeezed
model give a chosen label is the smallest such change for the old model,
taken at the stretched input, divided by the squeeze factor.

**By hand.** Take `answer = input`, at input 0. To make the answer 0.5 (a
height) you must move the input by 0.5 (a distance on the input axis).
Squeezed by 10 (a factor, no unit), the model is `answer = 10 × input`, and a
move of the input by 0.05 does it.

```lean
/-- **Squeezing divides the smallest move by the factor, exactly.** The
smallest change of the input that makes the squeezed model give a label is the
smallest change that makes the model give it at the stretched input, divided by
the squeeze factor. -/
theorem squeezing_divides_the_smallest_move_to_a_label_by_the_factor
    (model : Model Inputs)
    {squeeze_factor : ℝ}
    (squeeze_pos : 0 < squeeze_factor)
    (input : Inputs)
    (label : ℝ) :
    let squeezed_model  := COMPRESS squeeze_factor model
    let stretched_input := squeeze_factor • input        -- the input the model reads
    let move_after      := GET_SMALLEST_MOVE_TO_LABEL squeezed_model input label
    let move_before     :=
      GET_SMALLEST_MOVE_TO_LABEL model stretched_input label
    move_after = move_before / squeeze_factor := by
```

*Read aloud:* squeeze a model ten times, and the change needed to reach a
given answer is ten times smaller.

**Why it is true.** The squeezed model gives the label at an input exactly
when the old model gives it at `squeeze_factor` times that input. So the
places with the label are the old places, each divided by the factor. All
distances between them are divided too.

Read the conditions. The squeeze factor is positive. No slope limit is
needed. The old model's move is taken at `squeeze_factor • input`, not at
`input`. And if the model never gives the label, Lean counts the move as 0
on both sides. The theorem says nothing about two models that were trained
separately.

![Median smallest move against the squeeze factor on log axes. The purple measured dots and the black crosses of the formula coincide and fall from 0.47 at factor 1 to 0.0079 at factor 32. The grey control, which takes the old model's move at the unstretched input, lies above them.](squeeze-smallest-move.png)

**Measured** (one seed, one sine model of 5 terms, 40 inputs, factors 1 to
32). The move of the squeezed model and the formula, each found on its own
grid, agreed to `8.7e-15` in all 240 cases. The control, the old model's
move at the unstretched input, was off by more than a tenth in 182 of 200
cases. The median move fell from 0.47 to 0.0079. It does not fall by exactly
the factor at each step, because the stretched input changes with the
factor.

**Key takeaway.** Squeezing makes a model nearer and easier to move, by the
same factor. The page
[The dimpled manifold](../../connection-to-generalisation-and-robustness/dimpled-manifold-under-training/README.md)
asks where a trained network puts its slope.

## 7. The smallest move, between two bounds

**In plain words.** To change the answer by some amount, you must move the
input by at least that amount divided by the slope limit. And if the model
takes every label somewhere within a distance `reach` of every input, you
never need to move more than `reach`.

```lean
/-- **The smallest move is between two bounds.** For a model with slope at most
`slope_limit` that covers the labels within `reach`: the smallest change of the
input that changes the answer to a label in range is at least the change of the
output over the slope limit, and at most the reach. -/
theorem smallest_move_to_a_label_is_between_the_gap_over_the_slope_and_the_reach
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (model_covers : COVERS_WITHIN model reach label_range)
    (input : Inputs)
    {label : ℝ}
    (label_in_range : label ∈ label_range) :
    let smallest_move := GET_SMALLEST_MOVE_TO_LABEL model input label
    let output_gap    := |label - model input|            -- how far the answer has to change
    let lower_bound   := output_gap / slope_limit         -- a slope of at most slope_limit needs at least this run
    let upper_bound   := reach                            -- the label is somewhere within reach
    lower_bound ≤ smallest_move ∧ smallest_move ≤ upper_bound := by
```

*Read aloud:* the smallest change that reaches a label is at least the
change of answer over the slope limit, and at most the reach.

**Why it is true.** An answer that changes by at most `slope_limit` per
unit of input needs a run of at least `output_gap / slope_limit` to change
by `output_gap`. The other bound is the meaning of the reach.

The condition `COVERS_WITHIN model reach label_range` does two jobs. It
gives the upper bound. It also makes sure that the label is reached at all,
which the lower bound needs, because of the "move counts as 0" rule above.
For a squeezed model both bounds are divided by the factor (**proved**:
`smallest_move_to_a_label_of_a_squeezed_model_is_between_two_bounds_divided_by_the_factor`),
since its slope limit is multiplied by the factor
(`squeezing_multiplies_the_slope_limit`).

![Smallest move times frequency against the change of answer wanted, on log axes, for 2800 cases of sine models with frequencies 1 to 64. All points lie on or above the green floor and below the orange ceiling. Many lie below the grey dashed floor of half the slope limit and many above the grey dotted quarter ceiling.](move-between-bounds.png)

**Measured** (one seed; `sin(frequency × input)`, frequencies 1 to 64, labels
in [−0.9, 0.9], 400 pairs each; limit `frequency`, reach `π / frequency`):
both bounds held in all 2800 cases. The controls broke them: half the limit
in 96.4% of cases, a quarter of the reach in 48.7%.

**Key takeaway.** A slope limit is a guarantee of safety: no change shorter
than `gap / slope_limit` can move the answer by `gap`.

### When the label is only known to be attained

Covering every label is more than the lower bound needs. It is enough that the
model gives this one label somewhere.

```lean
theorem the_smallest_move_to_an_attained_label_is_at_least_the_gap_over_the_slope
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (input : Inputs)
    {label : ℝ}
    {attaining_input : Inputs}
    (the_label_is_attained : model attaining_input = label) :
    let smallest_move := GET_SMALLEST_MOVE_TO_LABEL model input label
    let output_gap    := |label - model input|
    let lower_bound   := output_gap / slope_limit
    let upper_bound   := dist input attaining_input
    lower_bound ≤ smallest_move ∧ smallest_move ≤ upper_bound := by
```

*Read aloud:* if some input gives the label, the smallest change that reaches it
is at least the change of answer over the slope limit, and at most the distance
to that input (**proved**).

**Why it is true.** Every input with the label is at least that far away, by the
slope limit, and there is at least one of them. With none, the smallest move
counts as 0 by the convention above, and the lower bound would be false.

## 8. Too little slope costs accuracy

Why not keep the slope limit small, then? Because some data need slope.

**In plain words.** Take two inputs close together with very different
labels. If the labels differ by more than the slope limit times the
distance between the inputs, plus twice a tolerance, the model must miss at
least one of them by more than the tolerance.

**By hand.** Inputs 0 and 0.1 (places on the input axis), labels 0 and 1 and
tolerance 0.1 (heights on the output axis). A model with slope limit 4
(answer per unit of input) can change its answer by at most 0.4 between the
two inputs. It has 0.6 of the gap of 1 left over, so one of its errors, a
height, is at least 0.3.

```lean
/-- **With a slope limit, two labels too far apart cannot both be nearly
right.** If the true curve has slope limit `slope_limit`, and two labels differ
by more than the limit allows over the distance between their inputs plus
twice the tolerance, then at least one of them is off by more than the
tolerance. -/
theorem two_labels_too_far_apart_for_the_slope_limit_cannot_both_be_nearly_right
    (true_curve : ℝ → ℝ)
    {slope_limit : ℝ}
    (curve_is_gentle :
      ∀ input other_input,
        |true_curve input - true_curve other_input|
            ≤ slope_limit * |input - other_input|)
    (input other_input label other_label tolerance : ℝ)
    (labels_are_too_far_apart :
      slope_limit * |input - other_input| + 2 * tolerance
          < |label - other_label|) :
    tolerance < |label - true_curve input|
      ∨ tolerance < |other_label - true_curve other_input| := by
```

*Read aloud:* a gentle curve cannot be nearly right on two close inputs
with far-apart labels.

**Why it is true.** Go from one label to the other in three hops: label to
curve, along the curve, curve to label. If both end hops were within the
tolerance, the middle one would have to be longer than the slope limit
allows.

The Lean file calls the curve `true_curve`, because it uses the theorem
about noisy labels. The condition on it is only the slope limit, so it
holds for a model too. It is for one input number. The next two theorems are for inputs
from any metric space, and give the floor its exact value.

```lean
theorem the_larger_error_on_two_labels_is_at_least_half_of_what_the_slope_cannot_span
    {model : Points → ℝ}
    {slope_limit : SlopeLimit}
    (slope_is_bounded : LipschitzWith slope_limit model)
    (input other_input : Points)
    (label other_label : ℝ) :
    let span := slope_limit * dist input other_input
    let floor := (|label - other_label| - span) / 2
    floor ≤ max |label - model input| |other_label - model other_input| := by
```

```lean
theorem some_model_with_the_slope_limit_reaches_the_floor_on_two_labels
    (slope_limit : SlopeLimit)
    (input other_input : Points)
    (label other_label : ℝ) :
    let span := slope_limit * dist input other_input
    let floor := max ((|label - other_label| - span) / 2) 0
    ∃ model : Points → ℝ, LipschitzWith slope_limit model
      ∧ |label - model input| ≤ floor ∧ |other_label - model other_input| ≤ floor := by
```

*Read aloud:* one of the two errors is at least half of what the slope limit
cannot span, and some model with that limit has both errors at most that, or
zero when the labels are within reach (**proved**).

**Why it is true.** Three hops again for the floor. For the model that reaches
it, move each label towards the other by the floor. The two values are then close
enough. Rise from the first value with the distance from the first input, and
stop at the second value: that function keeps the slope limit on the whole
space.

![The larger of the two vertical errors against the slope limit of a trained network. Orange dots at limits 1, 2, 4 and 8 sit on the green floor, one minus limit times 0.1, halved. At limit 0 the dot is at 1, above the floor. At limits 16 and 32 the error is 0, as it is for the network with no limit, the grey dashed line.](two-labels-error.png)

**Measured** (one seed; a network of two hidden layers whose weights are
divided by their largest singular value, then multiplied by the limit):

| slope limit | floor | larger vertical error | nearest distances |
|---|---|---|---|
| 1 | 0.45 | 0.450 | 0.320, 0.321 |
| 2 | 0.40 | 0.400 | 0.180, 0.181 |
| 4 | 0.30 | 0.300 | 0.073, 0.073 |
| 8 | 0.10 | 0.101 | 0.0125, 0.0125 |

The nearest distance shrinks much faster than the vertical error, as the
sandwich allows. No network went below the floor. The control, a network
with no limit, got both errors to 0.0000. The extra hypothesis, that
training reaches the floor to within 0.02 at every limit, **failed**: at
limit 0 the error was 1.0 against a floor of 0.5. That network multiplies
its whole output by the limit, so it can only answer 0. The design was
wrong there, not the theorem. At the other limits the gap was below 0.001.

**Key takeaway.** When the data are steeper than the limit, robustness is
paid for in error on those data.

## 9. Small trained networks

The theorems speak about slope limits. Does the slope you can measure on a
trained network predict how easily it is moved? This section only
**measures** it.

The network is the input times a factor, then 64 sines, two layers of 64
tanh units and one output. It is trained on 16 points,
`sin(3 × input)` plus noise. All runs fit the training points with a mean
vertical error below 0.002, except decay 3. The "slope" is the steepest step
found on a fine grid. The "move" is the smallest change of the input that
changes the answer by 0.2, median over 200 inputs. Nearness is measured on
400 random probe dots. One seed everywhere.

**The first design did not spread the slopes.** Factors 1 to 32 gave slopes
between 12 and 16. Weight decay from 0 to 3 gave slopes between 13 and 16.
Only factor 64 was far off, at 40. The predictions:

| | prediction | result | verdict |
|---|---|---|---|
| H1 | factor family: move against slope is a line of slope −1 (between −1.25 and −0.75) | −0.99 | pass, but mostly through one model |
| H2a | steepest model's median nearest distance at most half the flattest's | ratio 0.44 | pass |
| H2b | nearest distance ranks with slope (correlation at most −0.8) | −0.14 | **fail** |
| H2c | median vertical errors within a factor of 1.5 | 1.28 | pass |
| H3a | decay family: move against slope between −1.25 and −0.75 | −0.59 | **fail** |
| H3b | decay 3 has a larger training error than decay 0 | 0.077 against 0.000 | pass |
| H4 | steepest model has a larger test error than the flattest | 0.367 against 0.210 | pass |

So a second design was written down before it ran: factors 16, 64, 128,
256 and 512.

| factor | slope | median move | median nearest distance | median vertical error | error against sin(3 × input) |
|---|---|---|---|---|---|
| 16 | 16 | 0.056 | 0.181 | 0.655 | 0.20 |
| 64 | 40 | 0.017 | 0.086 | 0.527 | 0.37 |
| 128 | 91 | 0.0076 | 0.028 | 0.597 | 0.75 |
| 256 | 154 | 0.0044 | 0.029 | 0.520 | 0.70 |
| 512 | 289 | 0.0025 | 0.014 | 0.485 | 0.70 |

| | prediction | result | verdict |
|---|---|---|---|
| F0 | the largest slope is at least 8 times the smallest | 18 times | pass |
| F1 | move against slope is a line of slope between −1.25 and −0.75 | −1.07 | pass |
| F2 | correlation at most −0.8, nearest ratio at most 0.5, vertical errors within 1.5 | −0.90, 0.079, 1.35 | pass |

The control for the slope −1 line was to multiply one network's answer and
the amount 0.2 by the same number. The slope grows and the move does not
change: the fitted slope was 0.000. This is true by algebra. It shows that
a steeper curve is only easier to move when the amount of change that
matters stays the same.

![Median smallest move against the steepest slope measured, on log axes. Points for the factor family, the decay family and the follow-up; the follow-up diamonds fall nearly parallel to a green line of slope minus one. All points lie above a black dotted floor, 0.2 divided by the slope. The grey control crosses lie on a flat line.](move-against-slope.png)

![Two panels against the steepest slope. Left, log axes: the median nearest distance over 400 probe dots falls from about 0.18 to 0.014 as the slope grows, while the median vertical error stays between about 0.5 and 0.67. Right: the training error is zero for every network, and the error against sin of 3 times input rises from about 0.2 to about 0.7.](nearness-against-slope.png)

The sandwich held at all probe dots of all the networks of the first run,
4800 of them, with the grid slope. That is a measurement with a measured
slope, not a proved limit.

**What this shows** (**measured**, one seed). When the slope really
differs, the steeper network is easier to move, roughly in proportion: the
slope went up 18 times and the move went down 22 times. It is also nearer to
random dots, 13 times nearer, while its vertical error to them changed
little. And it did worse on the curve the data came from, although all five
fit the training points.

Looking at the numbers after the run (not predicted): without factor 64 the
first factor family has a fitted slope of +0.27, so H1 alone would be weak
evidence. Over all the networks the median move was between 2.9 and 4.9
times `0.2 / slope`. A typical input is that much safer than the steepest
place allows.

## 10. What to do with it

- **Never report nearness without the slope** (**proved**, Section 3: a
  small nearest distance with a large error needs a large slope).
- **To promise that no change shorter than some size changes the answer by
  some amount, bound the slope** (**proved**, Section 7). A measured slope
  on samples is not a bound.
- **Do not squeeze the input, or raise the input frequencies, without
  counting the cost** (**proved** for squeezing one model, Section 6).
- **Before capping the slope, look for close inputs with far-apart labels**
  (**proved**, Section 8). They set the price of the cap. They may also be
  wrong labels.
- **Do not assume that weight decay or an input factor sets the slope** of a
  trained network. Measure it (**measured**, one seed, one small task: in
  Section 9 decay from 0 to 3 and factors from 1 to 32 barely moved it, and
  factors from 64 to 512 raised it a lot).
- **Making a model robust by training on changed inputs** is the common
  method (**recollected** [@madry2018towards]). This page proves nothing
  about it.

## How this meets the squiggly line

<!-- reuse:begin vertical_error_is_at_most_stretch_times_nearest_distance -->
This is the most reused theorem in the repository. Eighteen other files call it, in 21 places, and the next most used theorem is called in 18.
<!-- reuse:end -->

Every time a later chapter says "that takes slope", this sandwich is the
reason. The chapter [Nearness](../nearness/README.md) shows that a very
squiggly curve passes near every label. This page says that it must then be
steep. Sections 6 and 7 say what the steepness costs.

## What is not shown

- That a curve many times nearer than its error must have that slope is
  only **argued** here, as the theorem read backwards.
- A large slope limit does **not** prove that a model is easy to fool. The
  limit is a ceiling over all inputs. The exact statement is only for
  squeezing one model.
- "Robustness costs accuracy" is **proved** only in the form of Section 8:
  error on two given points, on any metric space, with the floor reached. Nothing here is about error on new data. In
  Section 9 the flatter networks did better on new data (**measured**, one
  seed). The wider claim is **recollected** and **open** here.
- Adversarial examples of real image classifiers: nothing here is about
  them.
- The slopes of Section 9 are measured on a grid. The curve has one input
  number. With many inputs the largest slope cannot be found by a grid.
- That training, decay or a factor gives any particular slope is **open**.

## Run it yourself

[`slope_sandwich.ipynb`](slope_sandwich.ipynb) checks each theorem with a
control, trains the small networks and draws every picture of this page. It
needs PyTorch. With a shared graphics card the last run took about 50 minutes, most of it
training and the nearest distances. The two predictions files say what was
expected.
From the folder of this page:

```
jupyter nbconvert --to notebook --execute --inplace --ExecutePreprocessor.kernel_name=conda-base slope_sandwich.ipynb
```

The section for the straight line (page section 5) was added later and run
on its own, on the CPU, with the setup cell of the notebook.

The numbers are saved to [`slope_sandwich_results.json`](slope_sandwich_results.json).

## Check yourself

1. A model has slope limit 0. What does the sandwich say?
2. A model has slope at most 1 and vertical error 1 at a dot. How close can
   the curve pass?
3. Near a dot the vertical error is 0.5 and the nearest distance is 0.005.
   What can you say about the slope?
4. A model has slope limit 5. How large a change of input is certainly too
   small to change its answer by 1?
5. Inputs 0 and 0.5 have labels 0 and 3. The slope limit is 2. Can both
   errors be below 0.5?

The slopes below are in answer per unit of input, the errors and labels are
heights on the output axis, and moves and gaps between inputs are lengths on
the input axis.

**Answers.** (1) `√(1 + 0) = 1`, so the two distances are equal. A flat
line is nearest straight up or down. (2) No closer than `1 / √2`, about
0.71. (3) `√(1 + slope_limit²)` is at least 100, so the slope reaches at
least 99.99 somewhere. (4) Any change shorter than `1 / 5 = 0.2`
(Section 7). (5) The limit times the distance is 1, plus twice the
tolerance is 2. The labels differ by 3, which is more. So no (Section 8).

## Key takeaways

- The vertical error is at most `√(1 + slope_limit²)` times the nearest
  distance, and the nearest distance is at most the vertical error
  (**proved**).
- To be much nearer to a label than its vertical error, a curve has to be
  steep.
- For a straight line the nearest distance is exactly the vertical error over
  `√(1 + slope²)`, so the constant cannot be improved (**proved**).
- Squeezing a model divides the smallest change that reaches a label by the
  squeeze factor (**proved**).
- A slope limit protects against small changes, and costs error where the
  data are steeper than the limit (**proved**, for one input number).
- What a given training setting does to the slope has to be measured.

## Our contributions

No new theorem: the bounds are standard facts about Lipschitz functions; three written
predictions failed and one trade is measured on small networks.

- **Negative result.** For trained networks whose slopes barely differed, the predictions that
  the nearest distance ranks with the slope (correlation −0.14, at most −0.8 predicted) and
  that the smallest move against the slope under weight decay has a log-log slope between −1.25
  and −0.75 (it was −0.59) did not hold (one seed). **failed**.
- **Negative result.** The prediction that training reaches the error floor of a slope limit to
  within 0.02 at every limit: at limit 0 the error was 1.0 against a floor of 0.5, because that
  network could only answer 0. **failed**.
- **New measurement.** In a second design, written down before it ran, the steepest slope of a
  small network rose 18 times, its median smallest move fell 22 times and it came 13 times
  nearer to random dots, while its error on the true curve grew (one seed). **measured**.
- **New proof in Lean.** A function with Lipschitz constant `L` has vertical error at most
  `√(1 + L²)` times the distance to its graph; the proof checked by Lean
  (`vertical_error_is_at_most_stretch_times_nearest_distance`) was written for this book.
  **proved**.
- **Known.** The extension of a Lipschitz function from two points to the whole space
  (McShane's extension), used to reach the floor on two labels
  (`some_model_with_the_slope_limit_reaches_the_floor_on_two_labels`).
- **Known.** A Lipschitz bound limits how much a small change of the input can change the
  output, which is the standard way to speak about adversarial examples (Szegedy and others,
  2014 [@szegedy2014intriguing]; Goodfellow and others, 2015 [@goodfellow2015explaining]).

## Bibliography

- [@goodfellow2015explaining]
- [@madry2018towards]
- [@szegedy2014intriguing]

Previous: [Two distances](../two-distances/README.md) · Next: [Nearness](../nearness/README.md)
