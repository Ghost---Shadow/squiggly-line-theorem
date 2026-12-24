# Layers as polarizers

**In the repository:**
[`Polarizer.lean`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/Polarizer.lean),
[`ThreePolarizers.lean`](../../fundamentals-batches-small-steps-and-budgets/small-steps/ThreePolarizers.lean),
[`MarkovChains.lean`](../../fundamentals-attention/attention-one-step-of-training/MarkovChains.lean),
[`RubberDisc.lean`](RubberDisc.lean),
notes
[`wind-tunnel-and-polarizers.md`](../../connection-to-the-wind-tunnel/wind-tunnel-and-polarizers/README.md) and
[`rubber-disc-plate.md`](../rubber-disc-plate/README.md).
**You need:** the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md). This chapter is a picture, and nothing later in the
book depends on its proofs.

> **Why it matters.** A layer turns its input and keeps a part of it, as a polarizer does with light.
> The picture shows why depth can be gentle.
>
> **Where it fits.** A tool of the map and an aside into hardware. [A trained plate between two
> polarizers](../polarizer-classifier/README.md) builds a classifier from it.

## Preliminaries

You need very little first:

- a ReLU layer and its folds, from the chapter [Folds](../../connection-to-the-wind-tunnel/folds/README.md);
- a linear map, a table of numbers that multiplies a list, as in
  [the feature matrix](../../front-and-back-matter/preliminaries/README.md#the-feature-matrix-a);
- the cosine and sine of an angle.

The words of optics are fixed here. The **amplitude** or length of light is the size of its vibration, and
this page also calls it the strength. The **brightness** is the square of the amplitude. An **axis** is the
direction a polarizer lets through. This is not the strength of a pattern in the chapter
[The kernel](../../why-networks-obey-it/the-kernel/README.md).

## The main claim

> A layer of a network turns its input and keeps a part of it, as a polarizer does with light. A
> deep stack of layers that each turn the signal a little loses very little.

**The picture** is in [Three polarizers](#three-polarizers), and **the Lean statement** is in [Three polarizers](#three-polarizers).

![Diagram of light through plates, a schematic drawn by a script from the chapter's numbers: one plate at 90 degrees passes nothing, two turns of 45 degrees keep 0.5, and ten turns of 9 degrees keep 0.883, above the bound 0.877.](diagram-plates-turning-light.png)

The pages after this one are details, and optional:

- [A trained plate between two polarizers](../polarizer-classifier/README.md)
- [Squeezed rubber discs as plates you can set by hand](../rubber-discs/README.md)
- [A plate of squeezed rubber discs: how one disc works](../rubber-disc-plate/README.md)
- [Rubber discs packed in a frame: the pressure comes from the walls](../packed-discs/README.md)

## The idea

A layer of a network does two things. It turns its input, and then it
keeps part of it. A polarizer does the same to light: it keeps only the
part of the light that lines up with its axis.

**ReLU is a wide polarizer.** Take a point in the plane and apply ReLU to
both coordinates. The result is the nearest point of the positive
quadrant (`relu_is_a_projection_onto_the_quadrant`). So ReLU is a projection: it presses each
point onto a region. A polarizer presses each arrow of light onto a line.

**Malus's law.** Light of strength `amplitude` meets a polarizer whose
axis is turned by an angle from the light. What passes has strength
`amplitude × cos(angle)` (`malus_law`). At 90° nothing passes
(`crossed_polarizer_blocks`).

## Three polarizers

Here is the surprise that makes the picture useful. Two plates at 90° to
each other block everything. Slip a third plate between them at 45° and
light gets through: each of the two 45° turns keeps `cos(45°)`, and
`cos(45°) × cos(45°)` is one half (`three_polarizers`).

Adding a plate let **more** light through. One big turn loses
everything. Two smaller turns lose half. And many small turns lose
almost nothing:

```lean
theorem quarter_turn_arrives
    {plate_count : ℕ}
    (at_least_two_plates : 2 ≤ plate_count) :                -- then each plate turns by at most 45°, small enough for the bound
    let turn_angle     := PI / (2 * plate_count)             -- a quarter turn is PI / 2, cut into equal steps
    let incoming_light := MAKE_LIGHT 1 0                     -- strength 1, pointing across
    let outgoing_light :=
      PASS_THROUGH_PLATES turn_angle plate_count incoming_light
    let kept_fraction  := cos turn_angle ^ plate_count       -- Malus's law, once per plate
    let light_pointing_up : LightArrow := (0, kept_fraction)
    let lower_bound    := 1 - PI ^ 2 / (8 * plate_count)     -- plate_count * turn_angle ^ 2 / 2, worked out
    let arrives_pointing_up      := outgoing_light = light_pointing_up
    let keeps_most_of_its_length := lower_bound ≤ kept_fraction
    arrives_pointing_up ∧ keeps_most_of_its_length := by
```

Read aloud: *turn light a quarter turn using `plate_count` plates. It
arrives pointing up, and it keeps at least `1 − PI² / (8 × plate_count)`
of its strength.* With 10 plates that is at least 87%. With 100, at
least 98.7%.

![Diagram of light through plates, a schematic drawn by a script from the chapter's numbers: one plate at 90 degrees passes nothing, two turns of 45 degrees keep 0.5, and ten turns of 9 degrees keep 0.883, above the bound 0.877.](diagram-plates-turning-light.png)

*Diagram of the quarter turn, drawn from the chapter's numbers by
`book/connection-to-the-shape-of-a-network/the-lift/diagrams.ipynb`; it is a schematic, not a measurement. Look at the orange path of the
light after each plate: the more plates, the closer it stays to the dashed
quarter circle of strength 1, so the arrow that comes out pointing up is
longer.*

**Measured**, from the notebook below:

![Fraction of the light kept in a quarter turn against the number of plates](quarter-turn.png)

## The photon's path is a squiggly line

The photon flies straight through the plates. The line that squiggles is the route of its
vibration. Draw the vibration as an arrow on a sheet of paper, its direction the direction
of vibration and its length the strength. Each plate moves the tip of the arrow to a new
place. Join the places, plate after plate, and you have a path on the paper.

- **Two plates, crossed.** The arrow points right, then drops to nothing: one straight
  stroke into the origin.
- **Three plates.** The arrow points right, then at 45° and shorter, then straight up and
  shorter again. The path has a corner.
- **Many plates, each turned a little.** The arrow swings round in short strokes, losing
  very little each time, and the path hugs a quarter circle.

So the plates are layers, the arrow is the bird, and the path of its tip is the bird's
route through the wind tunnel. Put the distance along the beam on one axis and the arrow's
tip on the other two, and the photon's state traces one curve through that space. With the
plates smoothed out it is a quarter turn of a helix around the beam: the same kind of line
as in the squiggly line theorem, with the graph of the state against depth in place of the
graph of the output against the input (**argued**). A twisted liquid-crystal cell, as in
older LCD screens, is that limit built as a device (**recollected**).

Split the 90° turn into `plate_count` equal steps. The length that arrives is
`cos(90° / plate_count) ^ plate_count`, and the path gets longer as plates are added:

The turns are a count. The length that arrives is a share of the incoming amplitude, the brightness a
share of the incoming brightness, and the path is measured with the incoming amplitude as one unit.

| Turns | Length that arrives | Brightness that arrives | Length of the path |
|---|---|---|---|
| 1 | 0 | 0 | 1.00 |
| 2 | 0.50 | 0.25 | 1.21 |
| 3 | 0.65 | 0.42 | 1.31 |
| 5 | 0.78 | 0.61 | 1.40 |
| 10 | 0.88 | 0.78 | 1.48 |
| 30 | 0.96 | 0.92 | 1.54 |
| 90 | 0.986 | 0.973 | 1.56 |

(**checked** by a calculation, for these seven counts.) The path climbs towards `π / 2 =
1.571`, the length of the quarter circle, which is the turn with no loss at all. This is the
one place in the project where the original conjecture is simply true: a longer, squigglier
path ends closer to the target, and the shortfall falls at the known rate of
`quarter_turn_arrives`.

For a single photon the numbers are the same and the story is told differently. Each plate
is a measurement. The photon passes with probability `cos² angle`, and if it passes, its
vibration lies exactly along that plate's axis. With many plates, each turned a little, it
almost always passes every one and is dragged round by being looked at often, the quantum
Zeno effect (**recollected**).

One difference decides everything. A polarizer casts a shadow on a line, which is linear, so
a stack of them is one linear map and computes nothing a single plate could not. ReLU casts
a shadow on a wedge, which leaves a quarter of all directions untouched and folds the rest.
That is not linear, and it is why depth adds something.

## Why it matters for networks

- **Depth is affordable.** A deep stack of layers that each turn the
  signal a little loses very little. A shallow stack that turns it all
  at once can lose it all.
- **Change things gradually.** The same sum explains warm-up, small
  learning rates and easy examples first: if the cost of a step goes as
  the square of its size, `N` small steps cost `1 / N` of one big one
  ([`SmallSteps.lean`](../../fundamentals-batches-small-steps-and-budgets/batches-steps-and-budgets/SmallSteps.lean)).
- **A layer has no memory.** What comes out of a layer depends only on
  what went in. So two inputs that land on the same place after some
  layer stay together for good (`merged_stays_merged`), and a state that
  every layer leaves alone is never left (`dead_stays_dead`). The second
  is the "dying ReLU" problem.

**A common misunderstanding.** More plates do not make a deeper network.
Each plate is a linear map, so a stack of any number of plates is one
linear map. A plate with a different angle at each point still treats
each point by itself, so light from two points never meets inside the
stack. It meets only if it spreads in a gap between plates. A detector
reads brightness, which is the square of the light. So a stack with gaps
and a detector computes, at most, sums of products of two inputs.
**argued**

## A chain of chains

Training has the same shape one level up. Each training step runs the
chain of layers, and the steps themselves form a chain: the next weights
depend only on the current ones. For tight features (the chapter [Travel](../../why-networks-obey-it/travel/README.md)) the
outer chain is the one-factor rule of the chapter [The kernel](../../why-networks-obey-it/the-kernel/README.md): after `step_count`
steps the error is `(1 − learning_rate × squared_length) ^ step_count`
times what it was (`HAS_TIGHT_FEATURES.residual_after_many_gradient_steps`).

## A plate you can train

Go back to the three plates: horizontal, 45°, vertical. Now let the middle
plate have a different angle at every point, like a picture drawn in angles.
At a point where its angle is 0° or 90° nothing gets through the three
plates. At 45° the most gets through. In between, the angle sets how much:

```lean
theorem plate_between_crossed_polarizers
    (amplitude : ℝ)
    (axis_angle : ℝ) :
    let incoming_light := MAKE_LIGHT amplitude 0             -- pointing across
    let after_plate    := PASS_THROUGH_POLARIZER axis_angle incoming_light
    let vertical_axis  := PI / 2                             -- 90°: at right angles to the light that came in
    let outgoing_light := PASS_THROUGH_POLARIZER vertical_axis after_plate
    let mask_value     := sin (2 * axis_angle) / 2           -- between -1/2 and 1/2, set by the angle of the plate
    let expected_light : LightArrow := (0, amplitude * mask_value)
    outgoing_light = expected_light := by
```

Read aloud: *horizontal light of strength `amplitude` goes through a plate
at `axis_angle` and then through a vertical plate. What comes out points up
and has `sin(2 × axis_angle) / 2` of the strength.* At 45° that is one half,
the three-polarizer experiment again. At 135° it is minus one half: the same
brightness, with the wave turned upside down. Light from a 45° point and a
135° point cancels where the two meet.

So the three plates are a **mask**: a number between `−½` and `½` at every
point, set by the angle there, which multiplies the light. A mask with fine
stripes bends light, as a diffraction grating does. The angle at each point
is a weight, and the weights can be trained: write the plates and the travel
of the light as a program, and run gradient descent on the angles.

This was done in a simulation
([`book/connection-to-exotic-hardware-light-and-rubber/polarizer-classifier/README.md`](../polarizer-classifier/README.md)).
The notebooks are
[`polarizer_classifier.ipynb`](../polarizer-classifier/polarizer_classifier.ipynb)
and, for plates that could be made,
[`plates_that_can_be_made.ipynb`](../polarizer-classifier/plates_that_can_be_made.ipynb).
A handwritten digit is the shape of the light. Behind the plates the light
travels to a screen with ten marks, and the brightest mark is the answer.
**Measured**, on the 10,000 MNIST test digits, mean of three runs:

| what the light passes | digits read correctly |
|---|---|
| one trained plate between crossed polarizers | 87.9% |
| three trained plates with gaps between them | 97.5% |
| the same three plates, never trained | 9.1% |

Here are the three trained plates at work on the first test image of each
digit from 0 to 9. On the left is the light going in. On the right is the
light on the screen, with the ten windows drawn and the brightest one
outlined. Nine of the ten are read correctly. The 5 is read as a 6
(**measured**).

<p><img src="optical-digits.gif" alt="An animation that loops over the digits 0 to 9. For each digit the left panel shows the digit as light going in and the right panel shows the light on the screen, with the brightest of the ten windows outlined."></p>

![The first test image of each digit from 0 to 9, each beside the light it makes on the screen. The brightest window is outlined in green. It is the correct window for nine of the ten. For the 5 it is window 6.](optical-digits.png)

The picture above is all ten at once. [The animation](optical-digits.gif)
steps through them one at a time, and is made by
[`optical_digits.ipynb`](optical_digits.ipynb).

![Top: the trained angle map of one plate, for crossed linear polarizers on the left. Under the digit it is made of two angles, near 45 and 135 degrees. Bottom: the screen for one digit, with ten windows drawn and the correct one marked and brightest.](../polarizer-classifier/optics_plate.png)

Two things the simulation showed are worth keeping. The gap between the
plates matters as much as the plates: with gaps twenty times shorter the
same stack read 79.7%, because light from different parts of the digit has
to meet, and it needs room to spread. And the price is light. The three
plates put less than 1% of the light into the ten marks. A plate made of
polarizers computes by throwing light away.

**Could such a plate be made?** A made plate has a few angle levels, not
any angle, and it sits a little off. Both were tried in the simulation
(**measured**, three runs each). With only four angles (0°, 45°, 90°, 135°)
and trained that way, the three plates read 96.6%, against 97.5% with free
angles. An error of 5° in every angle costs almost nothing. Position is
the hard part: moving the second and third plates sideways by 2 pixels
(4 wavelengths) drops the reading to between 67% and 82%. A stack that was
trained with the plates shaken a little at every step reads 94% at the
same shift. With all three faults at once (four angles, plates 2 pixels
off, 5° of error) a stack trained for them reads about 91%. Three of my
seven predictions for these runs were wrong, and the note says which.

**Does it need a laser?** Yes. Everything above is for light from one
source, where waves from different parts of the digit can cancel. Under an
ordinary lamp each point of the digit glows on its own and brightness adds.
The device is then a plain linear classifier whose weights cannot be
negative (**derived** in the note). **Measured**: three plates trained for a
lamp read 81%, a single plate reads no better than chance, and plates
trained for a laser read at chance under a lamp.

## How the plate is trained

The training happens in a computer, on a simulation of the light. When it
is done the angles are fixed, and a plate made with those angles would do
the same job with no computer. Here is every part of it. The code is
[`book/connection-to-exotic-hardware-light-and-rubber/polarizers/optics.py`](optics.py).

**The input is the digit, as light.** A digit is a picture of 28 × 28
pixels, each a number from 0 (black) to 1 (white). That number is the
**strength** of the light at that point: black is no light and white is
full light. All of it vibrates horizontally, as if it had passed a
horizontal polarizer. The picture is not turned into a list. A pixel on
the left of the digit is light on the left of the plate. Each digit pixel
covers 2 × 2 plate pixels, so the digit is 56 plate pixels wide, in the
middle of a plate 96 pixels wide. A plate pixel is 2 wavelengths wide.

**The weights are the angles.** Each plate has one angle per pixel:
96 × 96 = 9,216 angles. Three plates have 27,648. They start as random
angles between 0° and 180°. There is nothing else to train.

**The output is ten patches of brightness.** The light leaves the last
plate and travels 636 wavelengths to a screen. The screen reads
brightness, the square of the strength, at every point. Ten square
windows are marked on it, 12 pixels wide, in three rows:

```
 0   1   2
3   4   5   6
 7   8   9
```

Add up the brightness inside each window. That gives ten numbers, and the
largest is the answer. Light that lands between the windows counts for
nothing.

**The loss.** It has two parts.

```python
shares    = window_sums / window_sums.sum()         # ten numbers that add up to 1
scores    = 100 * shares                            # the temperature
mistake   = cross_entropy(scores, correct_digit)    # small when the correct window has the largest share
delivered = window_sums.sum() / light_from_digit    # how much of the light reached any window
loss      = mistake - delivered
```

The first part is the usual loss for choosing one of ten (the chapter [Classification](../../fundamentals-classification/classification/README.md)):
turn the ten scores into ten chances with softmax, and take minus the
logarithm of the chance given to the correct digit. The shares are divided
by their total first, so a brighter lamp changes nothing. They are
multiplied by 100 because shares differ by only a few hundredths, and
softmax barely reacts to differences that small.

An example by hand. Say the correct window holds a share of 0.12 of the light in the
windows and the other nine hold the rest equally, a share of 0.098 each. The scores,
which have no unit, are 12 and 9.8. The chance softmax gives the correct digit is
`1 / (1 + 9 × exp(9.8 − 12))`, a probability of about 0.51, and the loss is `−ln(0.51)`,
about 0.68 (a number with no unit). Move the correct share up to 0.20 and the chance is 0.9999.
So the plate does not need to put most of the light in the correct
window. It needs that window to be a little ahead.

The second part rewards light in the windows. Without it a plate can be
right and nearly dark.

**The step.** Every operation between the angles and the loss has a
slope: the shadow on an axis (`cos` and `sin` of the angle), the travel
across the gap (a fixed linear map), the square, the sums, the division
and the softmax. So the computer can work out, for every one of the
angles, how the loss changes when that angle changes a little. This is
backpropagation, the same as for any network. The slope is carried
backwards through the gaps, from the screen to the plates.

For one plate between crossed polarizers the slope at one plate pixel is
a product of three things (**derived**, by the chain rule; on a small
made-up example it agreed with the computer's own slopes):

```
slope of the loss in θ  =  (strength of the digit's light at that pixel)
                         × cos(2θ)
                         × (how much the loss wants more light from that pixel at the screen)
```

`cos(2θ)` is how fast the mask value `sin(2θ)/2` changes with the angle.
The first factor explains something **measured**: plate pixels that no
digit lights have slope zero, so they never move. Outside the digit the
trained plate still has its random starting angles.

Then each angle takes a step downhill:

```python
angle = angle - step_size * slope
```

The runs here used Adam (the chapter [Adam, AdamW and clipping](../../fundamentals-adam-adamw-and-clipping/adam-and-clipping/README.md)), which divides each angle's step by
the usual size of its recent slopes. The other numbers: 100 digits per
step, 550 steps to pass once over 55,000 training digits, 4 passes, so
2,200 steps. The step size starts at 0.1 radians, about 6°, and falls
smoothly to zero by the last step. The step size, the 100 and the weight
of the light term were chosen once on 5,000 held-out digits.

## What a gap can and cannot do

Between the plates and the screen the light crosses a gap. The simulation
uses one particular rule for that. But some things are true for **any** gap,
as long as it has two properties:

- It is **linear**: the light from two sources is the sum of their lights.
- It is **the same at every place**: move the light one point sideways, and
  what arrives moves one point sideways.

These are proved in
[`TravellingLight.lean`](TravellingLight.lean).

**A wave stays the same wave.** Light that leaves a plate in one direction
is a wave across the plate: each point is the point before it, times one
fixed number, called `step` below. A different `step` is a different
direction.

```lean
theorem wave_keeps_its_direction
    (gap : LightOnLine →ₗ[ℂ] LightOnLine)
    (gap_is_same_at_every_place : IS_SAME_AT_EVERY_PLACE gap)
    (step : ℂ)
    (step_ne_zero : step ≠ 0) :
    let wave           := MAKE_WAVE step
    let wave_after_gap := gap wave
    let gap_factor     := wave_after_gap 0                   -- what arrives at point 0 sets the factor for every point
    wave_after_gap = gap_factor • wave := by
```

Read aloud: *send a wave across a gap that is the same at every place. What
arrives is the same wave, multiplied by one number.* The number can make the
wave fainter or shift it. It cannot turn it into a different wave.

Light made of several waves is handled one wave at a time, because the gap
is linear (`beams_stay_beams`). So **a gap never creates a new direction.
Only a plate can.** A plate whose axis turns steadily makes exactly three
waves from horizontal light: one half straight on, a quarter to one side
and a quarter to the other (`turning_plate_makes_three_waves`). From
circular light it makes a single wave, to one side only
(`turning_plate_makes_one_wave_of_circular_light`). At the screen they are
still those waves (`three_waves_arrive_as_three_waves`). This is why the plates do the steering and the gaps only
give the light room to get there.

**Can a plate send several rays to the same spot?** Yes, and that is how
the trained plates work. A "wave" here is not one ray. It is light across
the whole plate that all leaves in one direction. A plate can give the
light a different direction at each place: rightward from its left part,
leftward from its right part. That is many waves at once. Each crosses the
gap unchanged, and at the far side they pile up at one spot. The plate
chooses the directions and the gap carries the light there.

**A brighter lamp changes no answer.** Whatever the plates and gaps are, a
lamp `lamp_factor` times stronger puts `lamp_factor ^ 2` times the light in
every window (`brighter_lamp_scales_every_window`). All ten windows grow by
the same factor, so the brightest one stays the brightest
(`brighter_lamp_keeps_the_brightest_window`).

**Under an ordinary lamp, one plate cannot steer.** With a lamp, each point
of the digit glows on its own. Its light meets the plate at one point only,
so the plate can do one thing to it: dim it. In every window the light of
that point changes by the same factor (`one_plate_only_dims_a_glowing_point`),
so the way it is split between two windows is the same with the plate as
without it (`one_plate_cannot_steer_a_glowing_point`). That is why the
single plate read no better than chance under a lamp. Three plates can
steer, because the light of one point reaches the second plate already
spread over many pixels, and it is still one wave there.

**Everything in the file.**

| theorem | what it says |
|---|---|
| `wave_keeps_its_direction` | a wave crosses a gap and stays the same wave |
| `beams_stay_beams` | light made of several waves arrives as the same waves |
| `turning_plate_makes_three_waves` | a turning plate makes three waves from horizontal light: 1/2 straight on, 1/4 to each side |
| `turning_plate_makes_one_wave_of_circular_light` | from circular light it makes one wave, to one side |
| `three_waves_arrive_as_three_waves` | behind any gap, the turning plate's light is still those three waves |
| `brighter_lamp_scales_every_window` | a lamp `c` times stronger puts `c²` times the light in every window |
| `brighter_lamp_keeps_the_brightest_window` | so the brightest window stays the brightest |
| `one_plate_only_dims_a_glowing_point` | under a lamp, one plate changes a point's light by one factor, the same in every window |
| `one_plate_cannot_steer_a_glowing_point` | so it cannot move that light from one window to another |

**What is not proved.** The gap of the simulation itself. So the angle a
grating bends light by, the shares of light in each beam and the length of
gap that is needed are worked out by hand and checked against the
simulation, and are not in Lean. Also not in Lean: the up part of the
light behind a turning plate, that a lamp turns the device into a plain
linear classifier, and plates as surfaces (the file has light along a line).
The file ends with the list of what is planned, under "To do".

What stood in the way. The work was planned and not attempted: no step of it
is known to be false, and no missing piece of Mathlib has been identified.
The gap needs its own definition first, a factor for each spatial frequency
of the wave, and it is the largest item of the list. The shares of light need
a definition of the brightness of one wave at a point. The lamp needs a
definition of light in which brightness adds. Surfaces need the shifts in two
directions.

## Rubber discs instead of a printed plate

*The idea of this section comes from [Steve Mould's video on photoelastic discs](https://www.youtube.com/watch?v=FaxbxdI64UM).*

A printed plate is fixed once it is made. A plate you could set again
would be a layer you can retrain. One way: put a rubber disc where each
pixel of the plate was, and squeeze it. Squeezed rubber slows light that
shakes along the squeeze less than light that shakes across it. That is
photoelasticity, the effect that makes stressed plastic show coloured
fringes between two polarizers. So a squeezed disc is a **wave plate**:
its axis is the direction of the squeeze, and its `delay`, how far it
holds back the light across the axis, grows with the force.

**An example you can do by hand.** Light shaking sideways goes in, and an
upright polarizer sits behind the plate, so only the up part reaches the
screen. Take the axis at 22.5°.

- A printed polarizer plate at 22.5° passes an up part of
  `cos(22.5°) × sin(22.5°) = 0.354` of the incoming amplitude, so a share of
  `0.354² = 0.125` of the incoming brightness.
- A disc squeezed to half a wave (`delay = PI` radians) at the same axis passes
  `sin(2 × 22.5°)² × sin(PI / 2)² = 0.5` of the incoming brightness.

The disc puts four times the light on the screen.

![Diagram, a schematic drawn from the two formulas, not a measurement: the light on the screen between crossed polarizers against axis_angle from 0 to 180 degrees, for a half-wave disc (peaks of 1 at 45 and 135 degrees) and a printed polarizer plate (peaks of 0.25). At 22.5 degrees the disc gives 0.500 and the plate 0.125.](diagram-rubber-disc.png)

Look at the two curves: they have the same shape, and the disc's is four
times as tall at every angle.

**The statement.** The file
[`RubberDisc.lean`](RubberDisc.lean)
writes the disc as `PASS_THROUGH_WAVE_PLATE axis_angle delay`, the textbook
rule for a wave plate (Jones calculus), and proves nine facts about it.
Two of them:

```lean
theorem disc_between_crossed_polarizers
    (axis_angle : ℝ)
    (delay : ℝ) :
    let passed_light := (PASS_THROUGH_WAVE_PLATE axis_angle delay ((1, 0) : ComplexLight)).2
    Complex.normSq passed_light = sin (2 * axis_angle) ^ 2 * sin (delay / 2) ^ 2 := by
```

*Read aloud:* between crossed polarizers, a disc passes
`sin(2 × axis_angle)² × sin(delay / 2)²` of the light. (`ComplexLight` is
light with a phase as well as a size, and `Complex.normSq` is its
brightness.)

```lean
theorem half_wave_disc_is_twice_a_polarizer_plate
    (axis_angle : ℝ) :
    let disc_up_part := (PASS_THROUGH_WAVE_PLATE axis_angle π ((1, 0) : ComplexLight)).2
    let plate_up_part := (PASS_THROUGH_POLARIZER axis_angle (MAKE_LIGHT 1 0)).2
    disc_up_part = 2 * (plate_up_part : ℂ) := by
```

*Read aloud:* a disc squeezed to half a wave passes exactly twice the up
part of a printed plate at the same angle.

**Why it is true.** A polarizer at an angle keeps the part of the light
along its axis and throws the rest away. A half-wave disc throws nothing
away: it flips the sign of the part across its axis, which mirrors the
light about the axis. Mirroring sideways light about 22.5° turns it to
45°, and its up part is `sin(45°)`, twice the plate's
`cos(22.5°) × sin(22.5°)`. Twice the size is four times the light. The
other facts of the file: a disc keeps all the light
(`disc_keeps_all_the_light`), a relaxed disc changes nothing, one more
whole wave of squeeze changes nothing, and a squeeze across the axis
acts as a negative squeeze.

**What it means for training.** So a plate of half-wave discs, with only
the direction of each squeeze to set, can do everything a printed plate
can, with more light. Turning the force as well gives each pixel two
settings. Twelve runs on the digits, the same recipe as the printed plate
(4 passes, 3 seeds), measured on the 10,000 test digits:

| plate | settings per pixel | test accuracy (mean) | light in the ten windows |
|---|---|---|---|
| printed plate | 1 angle | 0.879 | 0.020 |
| half-wave discs | 1 direction | 0.869 | 0.100 |
| diagonal discs | 1 force | 0.890 | 0.014 |
| free discs | direction and force | 0.923 | 0.052 |

![Graph of measured test accuracy against the share of the light in the ten windows, one point per seed, for the printed plate and three plates of rubber discs. Half-wave discs sit near 0.87 with about 0.10 of the light; free discs are highest, near 0.92.](rubber-discs-accuracy-and-light.png)

Look at the orange points: about the printed plate's accuracy, five times
its light. The predictions were written before the run
([`PREDICTIONS-discs.md`](PREDICTIONS-discs.md)), and
all three held. One thing was not predicted: the diagonal discs, with only
a force to set, beat the printed plate while passing less light.

[The animation of the free discs](rubber-discs-digits.gif) shows one plate of
free discs at work on the first test image of each digit: the digit lights
only the discs under it, and the brightest window is the right one for all
ten. The free discs have one clamp each.

**These plates cannot be built as trained.** Each trained plate sets every
disc's squeeze on its own, as if each disc had its own clamp. Nobody can
squeeze one disc in the middle of a plate (the author's correction,
3 Dec 2026). In a real plate the discs are packed in a frame, only the
walls of the frame are pressed, and the force reaches each disc through
its neighbours, in chains. What can be set is then a handful of wall
pressures, not one or two settings per pixel. Every setting such a
plate can reach, the free discs can reach too (as long as each disc
still acts as one wave plate). So read the table as a **ceiling** to
compare with, not as a device: a plate pressed from the walls searches
a small part of what the free discs search, and how far below their
0.923 it lands was measured next.

A plate that is pressed only from its walls is modelled on the page
[Rubber discs packed in a frame](../packed-discs/README.md). The animation
shows one such plate: square packing, the polarizers at 45 degrees to the
frame, only the 192 wall pushes trained (seed 0, test accuracy 0.56; the
mean of three seeds is 0.54; **measured** in simulation). It reads six of the
ten digits shown. The middle panel shows the frame, the pistons that press
it, the packed discs (with 8 by 8 of them close up) and the chains of force
through their contacts, which in a square packing run straight along the rows
and columns. The animation is drawn by
[`wall_pressed_discs_animation.ipynb`](wall_pressed_discs_animation.ipynb).

<p><img src="rubber-discs-walls-digits.gif" alt="An animation that loops over the digits 0 to 9, from the simulation. The left panel shows the digit as light going in. The middle panel shows discs packed in a square frame, two grey fixed walls, two walls of red pistons whose lengths are the pushes, pale straight lines through the contacts that carry force, and a close-up of a few round discs in one corner. The right panel shows the light on the screen with the brightest of the ten windows outlined."></p>

**What is not shown.** The packed plate is a linear model of springs with no
friction, and it is simulated, not built. The link between a
force and the `delay` is taken as given: any `delay` from 0 to one whole
wave can be set. The measured numbers come from the simulation, not from
rubber. No proof removes these limits: they are statements about a material,
and only an experiment on real discs can test them.

## Run it yourself

[`polarizers.ipynb`](polarizers.ipynb) checks the
six claims on exact small models: ReLU on the plane, polarizers as 2 by 2
projection matrices, random layers on a finite set of states, and a linear model
with tight features. All numbers below are **measured**. An experiment is
evidence, not a proof.

- **ReLU is a projection.** For 200 random points, the ReLU point is no further
  than any of 90 000 grid points of the quadrant (largest excess `4e-16`), and
  the best grid point is within 0.006 of it.
- **Malus's law.** At 721 angles and three amplitudes the passed length matches
  `amplitude × cos(angle)` to `2e-15`. A crossed plate passes `6e-17`, which is
  nothing.
- **Three polarizers.** 90° alone passes 0. 45° then 90° passes 0.500000.
- **Many small turns.** For 2 to 300 plates the light arrives pointing up with
  length `cos(turn_angle) ^ plate_count`, and the bound `1 − PI² / (8 × plate_count)`
  holds every time. Kept against bound: 0.5000 against 0.3831 at 2 plates, 0.8835
  against 0.8766 at 10, and 0.9877 against 0.9877 at 100 (the gap is 0.00008).
- **No memory.** Over 300 random stacks of 12 layers on 30 states, 311 390 merged
  pairs stayed merged (0 broken), and a state every layer fixes never moved.
  Controls: 530 138 pairs that were apart did merge later, and without the fixing
  state 0 moved in 293 of 300 stacks.
- **A chain of chains.** With tight features (8 points, 40 weights, squared
  length 5) the residual after 20 steps matches
  `(1 − learning_rate × squared_length) ^ step_count` times the start to `2e-15`
  for four learning rates, and one step with the rate one over `squared_length`
  leaves `9e-16`. With rows of different lengths the law fails (gap 0.17).

Run it with

```bash
jupyter nbconvert --to notebook --execute --inplace book/connection-to-exotic-hardware-light-and-rubber/polarizers/polarizers.ipynb
```

The rubber discs have their own notebook,
[`rubber_discs.ipynb`](rubber_discs.ipynb). It loads the
twelve training runs (24 minutes on a graphics card) from a results file,
scores the predictions and draws both pictures of the rubber-disc section.
`test_discs.py`, beside it, checks the disc code against the Lean formulas.

## What is not shown

This is a way of seeing layers, with the arithmetic checked. A stack of
real polarizers is one linear map, so it is a network with no activation
function, and nothing has been built. What is missing is the nonlinearity, as the next sections say.

The trained plate is a simulation of ideal plates and light of one colour
from one source. The only step that is not linear is the screen, which reads
brightness, the square of the light. The theorem above is about one point of
the plate. For light that travels, Lean has the facts in
[What a gap can and cannot do](#what-a-gap-can-and-cannot-do), which hold
for any gap. The gap of the simulation itself, and so every measured number
here, is not in Lean. What stands in the way: the gap of the simulation has
not been written in Lean, and the measured accuracies are outcomes of training
runs, which no theorem about the optics predicts. The missing nonlinearity
needs a device (a material that answers to brightness), not a proof.

## Left as an exercise for the reader

The plate above is trained on MNIST as a plain classifier. Four other
networks are left as an exercise for the reader (or as homework, if you are
in a class). Try each one yourself first. Then check your answer with an
LLM: give it your design and this chapter, and ask it to find what is wrong.
They are listed from the easiest to the hardest:

1. **CNN.** Let the plate act on small patches of the image, with one set of
   stripes shared by every patch.
2. **RNN.** Feed the image one row at a time, and let the light left over from
   one row enter the plate with the next.
3. **VAE.** Make the plate an encoder that gives a mean and a spread, and
   add a second plate to decode.
4. **Transformer.** Let the light of each patch choose how much of the light of
   every other patch to take in.

A fifth exercise is a different kind of device: an **analog comparator**. It
takes two inputs, A and B, each of which can be any number in a range, and
its output says which one is larger. Design one with the technique of this
chapter: plates, gaps, polarizers and a screen with windows. Three questions
to settle on the way:

- What carries A and B? The brightness of two spots of light is one choice.
  The push on a rubber disc is another.
- The screen reads brightness, which is a square, and a square forgets the
  sign. How does the screen learn the sign of A − B?
- In the range of pressures used here, a plate cannot add light: it only
  dims and delays it. (Press a disc hard enough to glow and it gives off
  light of its own, which is outside the model.) An electronic comparator
  snaps to "yes" or "no" even when A and B are nearly equal. How much of that can a plate do, and
  which part of the device has to do the rest?

Nothing here was run on this exercise, and no answer is given in the book.
As with the four above, work it out yourself first and then check your
design with an LLM.

## Check yourself

1. Light passes a plate turned 60° from it. How much of its strength is
   kept?
2. A quarter turn in 2 plates keeps one half. What does the bound in the
   theorem promise for 2 plates, and is it consistent?
3. Two inputs give the same values after layer 3 of a network. Can layer
   7 tell them apart?
4. The middle plate of three is at 30° at one point and at 150° at
   another. How much of the strength leaves the three plates at each
   point, and what happens where light from the two points meets?

**Answers.** (1) `cos(60°)`, one half of the incoming amplitude. (2) At least `1 − PI² / 16`,
about 0.38 of the incoming amplitude. One half is more than that, so yes. (3) No, unless a skip
connection carries something round layers 3 to 7. The chapter [Three ways to combine slope](../../a-map/combining-slope/README.md).
(4) `sin(60°) / 2`, about 0.43 of the incoming amplitude, at the first, and `sin(300°) / 2`, about
−0.43, at the second. Equal strength and opposite sign, so they cancel.

**Where it comes from** (recollected): stacks of plates trained by gradient descent to classify images are diffractive optical networks [@lin2018diffractive].

## Our contributions

No new optics is claimed here: the page reads a stack of polarizers as layers, and adds a simulated plate of rubber discs.

- **New measurement.** In simulation, a plate of squeezed discs read the MNIST digits at 0.869 with a direction per disc, 0.890 with a force per disc and 0.923 with both, against 0.879 for a printed polarizer plate (means of 3 seeds). The page says that these plates cannot be built as trained. **measured**.
- **New proof in Lean.** A quarter turn made in many equal steps keeps at least 1 − π²/(8N) of the light, and under a lamp one plate cannot steer the light of one point. The proofs checked by Lean (`quarter_turn_arrives`, `one_plate_cannot_steer_a_glowing_point`) were written for this book. **proved**.
- **Known.** Malus's law, the three polarizer experiment and the quantum Zeno effect.
- **Known.** Diffractive optical networks trained by gradient descent (Lin and others 2018).

## Bibliography

- [@lin2018diffractive]

Previous: [Gated layers: SwiGLU, products and squiggles](../../connection-to-gated-layers/gated-layers/README.md) · Next: [One factor, again and again](../../a-map/one-factor/README.md)
